import XCTest
@testable import OspreyNative

// [UI-BOUNDARY-EXPORTED-RESULTS]: this mock runtime owns its allocations. Only its declared
// ABI release callback may overwrite/free them; Library must copy first.
@MainActor
private enum OwnedEntry {
    static var buffers: [UnsafeMutablePointer<CChar>] = []
    static var released: [String] = []
    static var reply = ""
    static var status: Int32 = 0
    static var missing = false
    static var dispatches = 0
    static var mains = 0
    static var version: Int32 = 1
    static var onMain: (() -> Void)?
    static var onCall: (() -> Void)?

    static func reset() {
        for buffer in buffers { free(buffer) }
        buffers = []
        released = []
        reply = ""
        status = 0
        missing = false
        dispatches = 0
        mains = 0
        version = 1
        onMain = nil
        onCall = nil
    }

    static func returned() -> UnsafePointer<CChar>? {
        guard !missing, let buffer = strdup(reply) else { return nil }
        buffers.append(buffer)
        return UnsafePointer(buffer)
    }

    static func release(_ pointer: UnsafePointer<CChar>?) {
        guard let pointer, let index = buffers.firstIndex(where: { UnsafePointer($0) == pointer }) else {
            XCTFail("Released a null, foreign or previously released pointer")
            return
        }
        released.append(String(cString: pointer))
        let buffer = buffers.remove(at: index)
        memset(buffer, 0x5a, strlen(buffer))
        free(buffer)
    }

    static func entry(owned: Bool, version: Int32? = nil) -> LibraryEntry {
        OwnedEntry.version = version ?? 1
        let release: ReleaseStringFunction = { OwnedEntry.release($0) }
        let marker: MainFunction = { OwnedEntry.version }
        return LibraryEntry(main: { OwnedEntry.mains += 1; OwnedEntry.onMain?(); return OwnedEntry.status },
                            start: { _ in OwnedEntry.onCall?(); return OwnedEntry.returned() },
                            dispatch: { _, _ in OwnedEntry.dispatches += 1; OwnedEntry.onCall?(); return OwnedEntry.returned() },
                            releaseString: owned ? release : nil, hostABIVersion: version == nil ? nil : marker)
    }
}

// [UI-BOUNDARY-IMPORTED-SLICES]: buffers remain live through each call,
// copied-import ABIs return all C bytes afterwards; legacy borrows never expire.
@MainActor
final class SliceImportOwnershipTests: XCTestCase {
    private func probe(_ slices: SliceStore, sequence: Int) {
        let previous = slices.text("fixture")
        let borrowed = slices.pointer("fixture")
        let next = "v\(sequence):" + String(repeating: "é→", count: 1638)
        slices.write("fixture", next)
        XCTAssertEqual(String(cString: borrowed), previous)
        XCTAssertEqual(String(cString: slices.pointer("fixture")), next)
        XCTAssertGreaterThanOrEqual(slices.retainedBytes, previous.utf8.count + 1)
        XCTAssertGreaterThanOrEqual(slices.borrowedBytes, next.utf8.count + 1)
    }

    func testCopiedImportsRetireAllBuffersAfterInitializationStartAndRepeatedDispatch() throws {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        let slices = SliceStore()
        slices.write("fixture", "seed")
        var sequence = 0
        OwnedEntry.onMain = { self.probe(slices, sequence: sequence); sequence += 1 }
        OwnedEntry.onCall = { self.probe(slices, sequence: sequence); sequence += 1 }
        OwnedEntry.reply = "frame"
        let library = Library(entry: OwnedEntry.entry(owned: true, version: 1), slices: slices)
        try library.initialize()
        XCTAssertEqual(slices.borrowedBytes, 0)
        XCTAssertEqual(try library.start(context: "{}"), "frame")
        XCTAssertEqual(slices.borrowedBytes, 0)
        try replay(library)
        verified(slices, sequence: sequence)
    }

    private func verified(_ slices: SliceStore, sequence: Int) {
        XCTAssertEqual(sequence, 130)
        XCTAssertEqual(slices.borrowedBytes, 0)
        XCTAssertEqual(OwnedEntry.released.count, 129)
        XCTAssertTrue(slices.text("fixture").hasPrefix("v129:"))
        XCTAssertEqual(slices.text("missing"), "")
        XCTAssertTrue(slices.publications().isEmpty)
    }

    private func replay(_ library: Library) throws {
        for _ in 0..<128 { XCTAssertEqual(try library.dispatch(state: "s", event: "{}"), "frame") }
    }

    func testLegacyImportsRemainLiveAcrossTheSameForeignCalls() throws {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        let slices = SliceStore()
        slices.write("fixture", "legacy é")
        let borrowed = slices.pointer("fixture")
        OwnedEntry.onCall = { self.probe(slices, sequence: 1) }
        OwnedEntry.reply = "frame"
        let library = Library(entry: OwnedEntry.entry(owned: true), slices: slices)
        XCTAssertEqual(try library.start(context: "{}"), "frame")
        XCTAssertEqual(String(cString: borrowed), "legacy é")
        XCTAssertEqual(slices.retainedBytes, "legacy é".utf8.count + 1)
        XCTAssertGreaterThan(slices.borrowedBytes, slices.retainedBytes)
        XCTAssertEqual(OwnedEntry.released, ["frame"])
    }

    private func refused(version: Int32, owned: Bool, error: LibraryError) {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        OwnedEntry.reply = "frame"
        let slices = SliceStore()
        let library = Library(entry: OwnedEntry.entry(owned: owned, version: version), slices: slices)
        XCTAssertThrowsError(try library.start(context: "{}")) { XCTAssertEqual($0 as? LibraryError, error) }
        XCTAssertEqual(OwnedEntry.mains, 0)
        XCTAssertEqual(OwnedEntry.dispatches, 0)
        XCTAssertTrue(OwnedEntry.released.isEmpty)
        XCTAssertTrue(OwnedEntry.buffers.isEmpty)
        XCTAssertEqual(slices.borrowedBytes, 0)
    }

    func testUnsupportedABIAndMissingResultReleaseRefuseBeforeAnyForeignCall() {
        refused(version: 2, owned: true, error: .unsupportedABI(2))
        refused(version: 1, owned: false, error: .missingStringRelease)
    }

    func testExistingLegacyPointersCannotBeUpgradedToShortLivedImports() {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        let slices = SliceStore()
        slices.write("fixture", "legacy")
        let borrowed = slices.pointer("fixture")
        slices.write("fixture", "replacement")
        let library = Library(entry: OwnedEntry.entry(owned: true, version: 1), slices: slices)
        XCTAssertThrowsError(try library.start(context: "{}")) { XCTAssertEqual($0 as? LibraryError, .incompatibleImportLifetime) }
        XCTAssertEqual(OwnedEntry.mains, 0)
        XCTAssertEqual(String(cString: borrowed), "legacy")
        XCTAssertEqual(slices.retainedBytes, 7)
        XCTAssertTrue(OwnedEntry.released.isEmpty)
    }

    func testCopiedImportPoolCannotBeReusedWithALegacyEntry() throws {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        let slices = SliceStore()
        let current = Library(entry: OwnedEntry.entry(owned: true, version: 1), slices: slices)
        try current.initialize()
        let legacy = Library(entry: OwnedEntry.entry(owned: true), slices: slices)
        XCTAssertThrowsError(try legacy.start(context: "{}")) { XCTAssertEqual($0 as? LibraryError, .incompatibleImportLifetime) }
        XCTAssertEqual(OwnedEntry.mains, 1)
        XCTAssertTrue(OwnedEntry.released.isEmpty)
        XCTAssertEqual(slices.borrowedBytes, 0)
    }

    private func refuseReentry(_ library: Library) {
        XCTAssertThrowsError(try library.dispatch(state: "nested", event: "{}")) { XCTAssertEqual($0 as? LibraryError, .reentrantCall) }
    }

    private func nested(_ slices: SliceStore, outer: Library, other: Library) {
        OwnedEntry.onCall = nil
        let borrowed = slices.pointer("fixture")
        slices.write("fixture", "new")
        refuseReentry(outer)
        refuseReentry(other)
        XCTAssertEqual(String(cString: borrowed), "outer")
        XCTAssertGreaterThan(slices.retainedBytes, 0)
    }

    func testReentrantEntriesCannotExpireTheOuterCallsBorrowedPointers() throws {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        let slices = SliceStore()
        slices.write("fixture", "outer")
        let entry = OwnedEntry.entry(owned: true, version: 1)
        let outer = Library(entry: entry, slices: slices), other = Library(entry: entry, slices: slices)
        OwnedEntry.reply = "frame"
        OwnedEntry.onCall = { self.nested(slices, outer: outer, other: other) }
        XCTAssertEqual(try outer.start(context: "{}"), "frame")
        XCTAssertEqual(OwnedEntry.dispatches, 0)
        XCTAssertEqual(OwnedEntry.mains, 1)
        XCTAssertEqual(OwnedEntry.released, ["frame"])
        XCTAssertEqual(slices.borrowedBytes, 0)
    }

    func testFailedInitializationAndNullResultsStillEndTheImportBorrowScope() {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        let slices = SliceStore()
        slices.write("fixture", "seed")
        var sequence = 0
        OwnedEntry.onMain = { self.probe(slices, sequence: sequence); sequence += 1 }
        OwnedEntry.onCall = { self.probe(slices, sequence: sequence); sequence += 1 }
        OwnedEntry.status = 7
        let library = Library(entry: OwnedEntry.entry(owned: true, version: 1), slices: slices)
        XCTAssertThrowsError(try library.initialize()) { XCTAssertEqual($0 as? LibraryError, .initialization(7)) }
        XCTAssertEqual(slices.borrowedBytes, 0)
        OwnedEntry.status = 0
        OwnedEntry.missing = true
        XCTAssertThrowsError(try library.start(context: "{}")) { XCTAssertEqual($0 as? LibraryError, .noResult) }
        XCTAssertEqual(slices.borrowedBytes, 0)
        XCTAssertTrue(OwnedEntry.released.isEmpty)
    }
}

@MainActor
final class LibraryOwnershipTests: XCTestCase {
    func testOwnedResultsAreCopiedBeforeExactlyOneReleasePerSuccessfulCall() throws {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        let library = Library(entry: OwnedEntry.entry(owned: true))
        OwnedEntry.reply = "first é →"
        let first = try library.start(context: "{}")
        XCTAssertEqual(first, "first é →")
        XCTAssertEqual(OwnedEntry.released, ["first é →"])
        XCTAssertTrue(OwnedEntry.buffers.isEmpty)
        try subsequent(library)
        XCTAssertEqual(first, "first é →")
    }

    private func subsequent(_ library: Library) throws {
        OwnedEntry.reply = ""
        XCTAssertEqual(try library.dispatch(state: "s1", event: "{}"), "")
        XCTAssertEqual(OwnedEntry.released, ["first é →", ""])
        XCTAssertTrue(OwnedEntry.buffers.isEmpty)
        let large = String(repeating: "é→", count: 4096)
        OwnedEntry.reply = large
        let copied = try library.dispatch(state: "s2", event: "{}")
        XCTAssertEqual(copied, large)
        XCTAssertEqual(OwnedEntry.released, ["first é →", "", large])
        XCTAssertTrue(OwnedEntry.buffers.isEmpty)
        XCTAssertEqual(OwnedEntry.dispatches, 2)
    }

    func testLegacyResultsAreNotReleasedWithoutTheDeclaredABI() throws {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        let library = Library(entry: OwnedEntry.entry(owned: false))
        OwnedEntry.reply = "legacy result"
        XCTAssertEqual(try library.start(context: "{}"), "legacy result")
        XCTAssertEqual(try library.dispatch(state: "s1", event: "{}"), "legacy result")
        XCTAssertTrue(OwnedEntry.released.isEmpty)
        XCTAssertEqual(OwnedEntry.buffers.count, 2)
        XCTAssertEqual(OwnedEntry.dispatches, 1)
    }

    func testFailedInitializationNullResultsAndRefusedEventsReleaseNothing() {
        OwnedEntry.reset()
        defer { OwnedEntry.reset() }
        let library = Library(entry: OwnedEntry.entry(owned: true))
        OwnedEntry.status = 7
        XCTAssertThrowsError(try library.start(context: "{}")) { XCTAssertEqual($0 as? LibraryError, .initialization(7)) }
        OwnedEntry.status = 0
        OwnedEntry.missing = true
        XCTAssertThrowsError(try library.start(context: "{}")) { XCTAssertEqual($0 as? LibraryError, .noResult) }
        XCTAssertThrowsError(try library.dispatch(state: "s1", event: "{}")) { XCTAssertEqual($0 as? LibraryError, .noResult) }
        let oversized = String(repeating: "x", count: Library.eventLimit + 1)
        XCTAssertThrowsError(try library.dispatch(state: "s2", event: oversized)) { XCTAssertEqual($0 as? LibraryError, .eventTooLarge(Library.eventLimit + 1)) }
        XCTAssertTrue(OwnedEntry.released.isEmpty)
        XCTAssertTrue(OwnedEntry.buffers.isEmpty)
        XCTAssertEqual(OwnedEntry.dispatches, 1)
    }
}
