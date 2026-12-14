import BankCore
@main struct Demo {
    static func main() async throws {
        let bank = try Bank(accounts: [Account(id: "001", owner: "Hades", balance: 500_000), Account(id: "002", owner: "Alice", balance: 1_000_000)])
        let results = await bank.batch([Transaction("T1", .deposit("001", 100_000)), Transaction("T2", .withdraw("001", 25_000)), Transaction("T3", .transfer("001", "002", 50_000)), Transaction("T4", .withdraw("001", 999_999)), Transaction("T3", .deposit("001", 100)), Transaction("T5", .deposit("001", 0))])
        for result in results { print("\(result.id) | \(result.error.map { String(describing: $0) } ?? "OK")") }
        for id in ["001", "002"] { if let account = await bank.account(id) { print("\(account.owner): \(formatMoney(account.balance)) | \(account.email ?? "sem email")") } }
        print("Aceitas: \(results.acceptedCount)/\(results.count) | RC=\(results.returnCode)")
        let concurrent = await withTaskGroup(of: Audit.self, returning: [Audit].self) { group in
            for i in 1...20 { group.addTask { await bank.process(Transaction("C\(i)", .deposit("001", 100))) } }
            var all: [Audit] = []; for await result in group { all.append(result) }; return all
        }
        print("Concorrentes: \(concurrent.acceptedCount)/20")
        if let account = await bank.account("001") { print("Saldo final: \(formatMoney(account.balance))") }
        let policies: [any FeePolicy] = [StandardFee(), PremiumFee()]
        print("Tarifas POP (centavos): \(policies.map { $0.fee() })")
        let plans: [Plan] = [Plan(), PremiumPlan()]
        print("Tarifas POO (centavos): \(plans.map { $0.fee() })")
    }
}
