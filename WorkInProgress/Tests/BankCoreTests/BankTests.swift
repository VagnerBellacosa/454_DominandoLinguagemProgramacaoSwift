import XCTest
@testable import BankCore
final class BankTests: XCTestCase {
    func makeBank(_ target: Cents = 100) throws -> Bank { try Bank(accounts: [Account(id: "A", owner: "A", balance: 1000), Account(id: "B", owner: "B", balance: target)]) }
    func testDeposit() async throws { let b = try makeBank(); let r = await b.process(Transaction("1", .deposit("A", 200))); let a = await b.account("A"); XCTAssertTrue(r.accepted); XCTAssertEqual(a?.balance, 1200) }
    func testWithdrawal() async throws { let b = try makeBank(); let r = await b.process(Transaction("1", .withdraw("A", 1000))); let a = await b.account("A"); XCTAssertTrue(r.accepted); XCTAssertEqual(a?.balance, 0) }
    func testTransfer() async throws { let b = try makeBank(); let r = await b.process(Transaction("1", .transfer("A", "B", 300))); let a = await b.account("A"); let c = await b.account("B"); XCTAssertTrue(r.accepted); XCTAssertEqual(a?.balance, 700); XCTAssertEqual(c?.balance, 400) }
    func testInsufficient() async throws { let b = try makeBank(); let r = await b.process(Transaction("1", .withdraw("A", 1001))); XCTAssertEqual(r.error, .insufficientFunds); let a = await b.account("A"); XCTAssertEqual(a?.balance, 1000) }
    func testMissingTarget() async throws { let b = try makeBank(); let r = await b.process(Transaction("1", .transfer("A", "X", 1))); XCTAssertEqual(r.error, .missingAccount); let a = await b.account("A"); XCTAssertEqual(a?.balance, 1000) }
    func testSameAccount() async throws { let b = try makeBank(); let r = await b.process(Transaction("1", .transfer("A", "A", 1))); XCTAssertEqual(r.error, .sameAccount) }
    func testInvalidAmount() async throws { let b = try makeBank(); let r = await b.process(Transaction("1", .deposit("A", 0))); XCTAssertEqual(r.error, .invalidAmount) }
    func testOverflow() async throws { let b = try makeBank(.max); let r = await b.process(Transaction("1", .transfer("A", "B", 1))); XCTAssertEqual(r.error, .overflow); let a = await b.account("A"); XCTAssertEqual(a?.balance, 1000) }
    func testDuplicate() async throws { let b = try makeBank(); let t = Transaction("1", .deposit("A", 100)); _ = await b.process(t); let r = await b.process(t); XCTAssertEqual(r.error, .duplicateID); let a = await b.account("A"); XCTAssertEqual(a?.balance, 1100) }
    func testBatch() async throws { let b = try makeBank(); let r = await b.batch([Transaction("1", .deposit("A", 10)), Transaction("2", .deposit("A", -1))]); XCTAssertEqual(r.acceptedCount, 1); XCTAssertEqual(r.returnCode, 4); let log = await b.audit(); XCTAssertEqual(log.count, 2) }
    func testConcurrency() async throws { let b = try makeBank(); await withTaskGroup(of: Audit.self) { g in for i in 0..<100 { g.addTask { await b.process(Transaction("T\(i)", .deposit("A", 1))) } }; for await r in g { XCTAssertTrue(r.accepted) } }; let a = await b.account("A"); XCTAssertEqual(a?.balance, 1100) }
    func testConcurrentDuplicate() async throws { let b = try makeBank(); let t = Transaction("same", .deposit("A", 1)); async let x = b.process(t); async let y = b.process(t); let results = await [x,y]; XCTAssertEqual(results.acceptedCount, 1); let a = await b.account("A"); XCTAssertEqual(a?.balance, 1001) }
    func testPolicies() { let p: [any FeePolicy] = [StandardFee(), PremiumFee()]; XCTAssertEqual(p.map { $0.fee() }, [1000,0]); let plans: [Plan] = [Plan(),PremiumPlan()]; XCTAssertEqual(plans.map { $0.fee() }, [1000,0]) }
    func testRepository() { var r = Repository<String,Int>(); XCTAssertNil(r.find("X")); r.save(2, for: "X"); XCTAssertEqual(r.find("X"), 2) }
    func testAccountValidation() { XCTAssertThrowsError(try Account(id: "A", owner: "A", balance: -1)) }
    func testInvalidID() async throws { let b = try makeBank(); let r = await b.process(Transaction("", .deposit("A", 1))); XCTAssertEqual(r.error, .invalidID) }
}
