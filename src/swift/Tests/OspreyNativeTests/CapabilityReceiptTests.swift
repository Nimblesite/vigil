// [UI-EFFECTS-RECEIPT-OWNERSHIP]: cancelled work cannot overwrite fresh evidence.
import XCTest
@testable import OspreyNative

private actor ReceiptLatch {
    private var released = false
    private var waiters: [CheckedContinuation<Void, Never>] = []
    func wait() async {
        if released { return }
        await withCheckedContinuation { waiters.append($0) }
    }
    func release() {
        released = true
        let pending = waiters
        waiters = []
        pending.forEach { $0.resume() }
    }
}

private struct LateReceiptAdapter: CapabilityAdapter {
    let kinds = ["receipt-fixture"]
    let started: XCTestExpectation
    let latch: ReceiptLatch
    func perform(_ request: Request, slices: SliceStore) async throws -> JSONValue {
        let value = try request.text("value")
        if value == "stale" {
            started.fulfill()
            // Deliberately model an OS operation that returns after cancellation.
            await latch.wait()
        }
        slices.write("work/fixture", value == "copy-input" ? slices.text("input") : value)
        if value == "failed" { throw CapabilityError.invalidArgument("fixture failure") }
        return .object([:])
    }
}

final class CapabilityReceiptTests: XCTestCase {
    @MainActor
    func testCancelledLateResultCannotOverwriteTheNewRequestsEvidence() async {
        let slices = SliceStore(), latch = ReceiptLatch()
        let started = expectation(description: "old operation entered")
        let oldDone = expectation(description: "cancelled operation completed")
        let freshDone = expectation(description: "current operation completed")
        let runner = CapabilityRunner(adapters: [LateReceiptAdapter(started: started, latch: latch)], slices: slices)
        runner.run(Request(ticket: "old", kind: "receipt-fixture", members: ["value": "stale"])) { outcome in
            XCTAssertEqual(outcome, .failure(.cancelled))
            oldDone.fulfill()
        }
        await fulfillment(of: [started], timeout: 5)
        cancel(runner, "old")
        fresh(runner, slices, "fresh", freshDone)
        await fulfillment(of: [freshDone], timeout: 5)
        await released(latch, oldDone, slices)
    }

    @MainActor
    private func released(_ latch: ReceiptLatch, _ done: XCTestExpectation, _ slices: SliceStore) async {
        await latch.release()
        await fulfillment(of: [done], timeout: 5)
        XCTAssertEqual(slices.text("work/fixture"), "fresh")
    }

    @MainActor
    private func cancel(_ runner: CapabilityRunner, _ ticket: String) {
        runner.run(Request(ticket: "cancel", kind: "cancel", members: ["target": .string(ticket)])) { outcome in
            XCTAssertEqual(outcome, .success(.object([:])))
        }
    }

    @MainActor
    private func fresh(_ runner: CapabilityRunner, _ slices: SliceStore, _ ticket: String, _ done: XCTestExpectation) {
        runner.run(Request(ticket: ticket, kind: "receipt-fixture", members: ["value": "fresh"])) { outcome in
            XCTAssertEqual(outcome, .success(.object([:])))
            XCTAssertEqual(slices.text("work/fixture"), "fresh")
            done.fulfill()
        }
    }

    @MainActor
    func testReusedTicketCannotPublishTheSupersededOperationsResult() async {
        let slices = SliceStore(), latch = ReceiptLatch()
        let started = expectation(description: "superseded operation entered")
        let oldDone = expectation(description: "superseded operation completed")
        let freshDone = expectation(description: "replacement operation completed")
        let runner = CapabilityRunner(adapters: [LateReceiptAdapter(started: started, latch: latch)], slices: slices)
        runner.run(Request(ticket: "same", kind: "receipt-fixture", members: ["value": "stale"])) { outcome in
            XCTAssertEqual(outcome, .failure(.cancelled))
            oldDone.fulfill()
        }
        await fulfillment(of: [started], timeout: 5)
        fresh(runner, slices, "same", freshDone)
        await fulfillment(of: [freshDone], timeout: 5)
        await released(latch, oldDone, slices)
    }

    @MainActor
    func testFailuresCannotPublishPartialWritesAndSuccessfulRequestsReceiveTheirInputs() async {
        let slices = SliceStore(), latch = ReceiptLatch()
        slices.write("work/fixture", "previous")
        slices.write("input", "exact input bytes")
        let unused = XCTestExpectation(description: "unblocked operations do not use the latch")
        let runner = CapabilityRunner(adapters: [LateReceiptAdapter(started: unused, latch: latch)], slices: slices)
        let failed = expectation(description: "failed operation completed")
        runner.run(Request(ticket: "failed", kind: "receipt-fixture", members: ["value": "failed"])) { outcome in
            XCTAssertEqual(outcome, .failure(.invalidArgument("fixture failure")))
            XCTAssertEqual(slices.text("work/fixture"), "previous")
            failed.fulfill()
        }
        await fulfillment(of: [failed], timeout: 5)
        await copyInput(runner, slices)
    }

    @MainActor
    private func copyInput(_ runner: CapabilityRunner, _ slices: SliceStore) async {
        let done = expectation(description: "input copied")
        runner.run(Request(ticket: "copy", kind: "receipt-fixture", members: ["value": "copy-input"])) { outcome in
            XCTAssertEqual(outcome, .success(.object([:])))
            XCTAssertEqual(slices.text("work/fixture"), "exact input bytes")
            XCTAssertEqual(slices.text("input"), "exact input bytes")
            done.fulfill()
        }
        await fulfillment(of: [done], timeout: 5)
    }

}
