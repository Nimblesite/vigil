// [UI-BOUNDARY]: borrowed host strings remain valid without duplicating identical values.
import XCTest
@testable import OspreyNative

final class SliceLifetimeTests: XCTestCase {
    func testMissingSliceReturnsStableEmptyBytesWithoutCreatingEvidence() {
        let slices = SliceStore()
        let missing = slices.pointer("missing")
        XCTAssertEqual(missing.pointee, 0)
        XCTAssertEqual(String(cString: missing), "")
        XCTAssertTrue(slices.keys().isEmpty)
        slices.write("fixture", "observed value")
        XCTAssertEqual(String(cString: slices.pointer("fixture")), "observed value")
        XCTAssertEqual(slices.pointer("missing"), missing)
        XCTAssertEqual(String(cString: missing), "")
        XCTAssertEqual(slices.keys(), ["fixture"])
        XCTAssertEqual(slices.retainedBytes, 0)
    }

    func testIdenticalWriteKeepsTheBorrowedPointerWithoutRetainingDuplicateBytes() {
        let slices = SliceStore()
        slices.write("fixture", "unchanged evidence")
        let first = slices.pointer("fixture")
        slices.write("fixture", "unchanged evidence")
        let second = slices.pointer("fixture")
        XCTAssertEqual(String(cString: first), "unchanged evidence")
        XCTAssertEqual(String(cString: second), "unchanged evidence")
        XCTAssertEqual(first, second)
        XCTAssertEqual(slices.retainedBytes, 0)
    }
    func testChangedValueKeepsPreviouslyBorrowedBytesValidForTheProcess() {
        let slices = SliceStore()
        slices.write("fixture", "prior evidence")
        let first = slices.pointer("fixture")
        slices.write("fixture", "new evidence")
        let second = slices.pointer("fixture")
        XCTAssertEqual(String(cString: first), "prior evidence")
        XCTAssertEqual(String(cString: second), "new evidence")
        XCTAssertNotEqual(first, second)
        XCTAssertEqual(slices.retainedBytes, "prior evidence".utf8.count + 1)
    }
    func testCanonicallyEquivalentButByteDifferentTextReplacesTheBorrowedValue() {
        let slices = SliceStore()
        slices.write("fixture", "\u{00e9}")
        let first = slices.pointer("fixture")
        slices.write("fixture", "e\u{0301}")
        let second = slices.pointer("fixture")
        XCTAssertEqual(Array(String(cString: first).utf8), [0xc3, 0xa9])
        XCTAssertEqual(Array(String(cString: second).utf8), [0x65, 0xcc, 0x81])
        XCTAssertEqual(Array(slices.text("fixture").utf8), [0x65, 0xcc, 0x81])
        XCTAssertNotEqual(first, second)
        XCTAssertEqual(slices.retainedBytes, 3)
    }

}
