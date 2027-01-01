import XCTest
@testable import OspreyNative

// [UI-BOUNDARY]: mechanical entry-point failures cannot become successful calls.
@MainActor
private enum BoundaryEntry {
    static var status: Int32 = 0
    static var mainCalls = 0
    static var startCalls = 0
    static var dispatchCalls = 0
    static var eventBytes = 0
    static var savedState = ""

    static func reset(status: Int32 = 0) {
        self.status = status
        mainCalls = 0
        startCalls = 0
        dispatchCalls = 0
        eventBytes = 0
        savedState = ""
    }

    static let entry = LibraryEntry(
        main: { mainCalls += 1; return status },
        start: { _ in startCalls += 1; return nil },
        dispatch: { state, event in
            dispatchCalls += 1
            savedState = state.map { String(cString: $0) } ?? ""
            eventBytes = event.map { strlen($0) } ?? 0
            return nil
        }
    )
}

@MainActor
final class LibraryBoundaryTests: XCTestCase {
    func testInitializationFailureRefusesBothEntriesAndCanRetry() throws {
        BoundaryEntry.reset(status: 7)
        let library = Library(entry: BoundaryEntry.entry)
        XCTAssertThrowsError(try library.start(context: "{}")) { XCTAssertEqual($0 as? LibraryError, .initialization(7)) }
        XCTAssertThrowsError(try library.dispatch(state: "saved", event: "{}")) { XCTAssertEqual($0 as? LibraryError, .initialization(7)) }
        XCTAssertEqual(BoundaryEntry.mainCalls, 2)
        XCTAssertEqual(BoundaryEntry.startCalls, 0)
        XCTAssertEqual(BoundaryEntry.dispatchCalls, 0)
        BoundaryEntry.status = 0
        try library.initialize()
        try library.initialize()
        XCTAssertEqual(BoundaryEntry.mainCalls, 3)
    }

    func testMissingResultsAreErrorsAndInitializationRunsOnlyOnce() {
        BoundaryEntry.reset()
        let library = Library(entry: BoundaryEntry.entry)
        XCTAssertThrowsError(try library.start(context: "{}")) { XCTAssertEqual($0 as? LibraryError, .noResult) }
        XCTAssertThrowsError(try library.dispatch(state: "saved → state", event: "{}")) { XCTAssertEqual($0 as? LibraryError, .noResult) }
        XCTAssertEqual(BoundaryEntry.mainCalls, 1)
        XCTAssertEqual(BoundaryEntry.startCalls, 1)
        XCTAssertEqual(BoundaryEntry.dispatchCalls, 1)
        XCTAssertEqual(BoundaryEntry.savedState, "saved → state")
        XCTAssertEqual(BoundaryEntry.eventBytes, 2)
    }

    func testUTF8EventLimitRefusesOversizeBeforeDispatchAndAllowsExactBoundary() {
        BoundaryEntry.reset()
        let library = Library(entry: BoundaryEntry.entry)
        let boundary = String(repeating: "é", count: Library.eventLimit / 2)
        XCTAssertEqual(boundary.utf8.count, Library.eventLimit)
        XCTAssertThrowsError(try library.dispatch(state: "prior", event: boundary + "é")) {
            XCTAssertEqual($0 as? LibraryError, .eventTooLarge(Library.eventLimit + 2))
        }
        XCTAssertEqual(BoundaryEntry.dispatchCalls, 0)
        XCTAssertEqual(BoundaryEntry.savedState, "")
        XCTAssertThrowsError(try library.dispatch(state: "current", event: boundary)) { XCTAssertEqual($0 as? LibraryError, .noResult) }
        XCTAssertEqual(BoundaryEntry.dispatchCalls, 1)
        XCTAssertEqual(BoundaryEntry.savedState, "current")
        XCTAssertEqual(BoundaryEntry.eventBytes, Library.eventLimit)
        XCTAssertEqual(BoundaryEntry.mainCalls, 1)
    }
}
