import Foundation
public typealias Cents = Int64
public enum BankError: Error, Equatable, Sendable { case invalidAmount, missingAccount, insufficientFunds, sameAccount, overflow, duplicateID, invalidID, invalidAccount }
public struct Account: Sendable, Equatable {
    public let id: String
    public let owner: String
    public let email: String?
    public fileprivate(set) var balance: Cents
    public init(id: String, owner: String, email: String? = nil, balance: Cents) throws {
        guard !id.isEmpty, !owner.isEmpty, balance >= 0 else { throw BankError.invalidAccount }
        self.id = id; self.owner = owner; self.email = email; self.balance = balance
    }
}
public enum Operation: Sendable, Equatable {
    case deposit(String, Cents), withdraw(String, Cents), transfer(String, String, Cents)
    public var amount: Cents { switch self { case .deposit(_, let a), .withdraw(_, let a), .transfer(_, _, let a): return a } }
}
public struct Transaction: Sendable { public let id: String; public let operation: Operation; public init(_ id: String, _ operation: Operation) { self.id = id; self.operation = operation } }
public struct Audit: Sendable { public let id: String; public let operation: Operation; public let error: BankError?; public var accepted: Bool { error == nil } }
public protocol TransactionProcessor: Sendable { func process(_ transaction: Transaction) async -> Audit }
public extension TransactionProcessor {
    func batch(_ transactions: [Transaction]) async -> [Audit] {
        var results: [Audit] = []
        for transaction in transactions { results.append(await process(transaction)) }
        return results
    }
}
public extension Collection where Element == Audit {
    var acceptedCount: Int { filter { $0.accepted }.count }
    var returnCode: Int { allSatisfy { $0.accepted } ? 0 : 4 }
}
public actor Bank: TransactionProcessor {
    private var accounts: [String: Account] = [:]
    private var processed: Set<String> = []
    private var history: [Audit] = []
    public init(accounts: [Account]) throws {
        for account in accounts { guard self.accounts[account.id] == nil else { throw BankError.invalidAccount }; self.accounts[account.id] = account }
    }
    public func account(_ id: String) -> Account? { accounts[id] }
    public func audit() -> [Audit] { history }
    public func process(_ transaction: Transaction) -> Audit {
        let failure: BankError?
        do {
            guard !transaction.id.isEmpty else { throw BankError.invalidID }
            guard processed.insert(transaction.id).inserted else { throw BankError.duplicateID }
            try apply(transaction.operation)
            failure = nil
        } catch let error as BankError { failure = error }
        catch { preconditionFailure("Unexpected error: \(error)") }
        let event = Audit(id: transaction.id, operation: transaction.operation, error: failure)
        history.append(event); return event
    }
    private func apply(_ op: Operation) throws {
        let amount = op.amount
        guard amount > 0 else { throw BankError.invalidAmount }
        switch op {
        case .deposit(let id, _):
            guard var account = accounts[id] else { throw BankError.missingAccount }
            let (sum, overflow) = account.balance.addingReportingOverflow(amount)
            guard !overflow else { throw BankError.overflow }; account.balance = sum; accounts[id] = account
        case .withdraw(let id, _):
            guard var account = accounts[id] else { throw BankError.missingAccount }
            guard account.balance >= amount else { throw BankError.insufficientFunds }
            account.balance -= amount; accounts[id] = account
        case .transfer(let from, let to, _):
            guard from != to else { throw BankError.sameAccount }
            guard var source = accounts[from], var target = accounts[to] else { throw BankError.missingAccount }
            guard source.balance >= amount else { throw BankError.insufficientFunds }
            let (sum, overflow) = target.balance.addingReportingOverflow(amount)
            guard !overflow else { throw BankError.overflow }
            source.balance -= amount; target.balance = sum; accounts[from] = source; accounts[to] = target
        }
    }
}
public protocol FeePolicy { func fee() -> Cents }
public extension FeePolicy { func fee() -> Cents { 1000 } }
public struct StandardFee: FeePolicy { public init() {} }
public struct PremiumFee: FeePolicy { public init() {}; public func fee() -> Cents { 0 } }
// Separate OOP exercise: tariff policies using inheritance.
open class Plan { public init() {}; open func fee() -> Cents { 1000 } }
public final class PremiumPlan: Plan { public override func fee() -> Cents { 0 } }
public struct Repository<Key: Hashable, Value> {
    private var items: [Key: Value] = [:]
    public init() {}
    public mutating func save(_ value: Value, for key: Key) { items[key] = value }
    public func find(_ key: Key) -> Value? { items[key] }
}
public func formatMoney(_ cents: Cents) -> String {
    let magnitude = cents.magnitude
    return "\(cents < 0 ? "-" : "")R$ \(magnitude / 100),\(String(format: "%02llu", magnitude % 100))"
}
