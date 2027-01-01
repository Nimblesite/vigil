#if os(iOS)
import XCTest
@testable import OspreyNative

// [UI-EFFECTS-DOCUMENT-LIFETIME]: a rejected native export cannot retain staged evidence.
final class DocumentLifetimeTests: XCTestCase {
    private func stagingDirectories() throws -> Set<URL> {
        Set(try FileManager.default.contentsOfDirectory(at: FileManager.default.temporaryDirectory,
            includingPropertiesForKeys: nil).filter { $0.lastPathComponent.hasPrefix("osprey-share-") })
    }

    @MainActor
    func testRejectedExportWithoutWindowLeavesNoStagedEvidence() async throws {
        let before = try stagingDirectories()
        let slices = SliceStore()
        slices.write("fixture/export", "Synthetic private export")
        let request = Request(ticket: "fixture", kind: "save-file", members: ["name": "report.json", "slice": "fixture/export"])
        do {
            _ = try await PanelAdapter().perform(request, slices: slices)
            XCTFail("An export needs a presentation window")
        } catch {
            XCTAssertEqual(error as? CapabilityError, .platform("No window to present from"))
        }
        let leftovers = try stagingDirectories().subtracting(before)
        addTeardownBlock { for folder in leftovers { try FileManager.default.removeItem(at: folder) } }
        XCTAssertTrue(leftovers.isEmpty, "An export rejected without a presentation window must not leave staged evidence")
    }
}
#endif
