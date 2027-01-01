import XCTest
@testable import OspreyNative

// [UI-EFFECTS-REQUEST-VALIDATION]: malformed requests have no process effects.
#if os(macOS)
final class RunValidationTests: XCTestCase {
    func testMalformedOutputOptionsAreRejectedBeforeLaunchingTheExecutable() async throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        for field in ["plist", "slice"] {
            for value: JSONValue? in [nil, .number(1), .null] {
                try await refused(folder, field, value)
            }
        }
        try await accepted(folder)
    }

    private func fields(_ marker: URL) -> [String: JSONValue] {
        ["executable": "/usr/bin/touch", "arguments": .array([.string(marker.path)]),
         "timeout": 1000, "limit": 100, "plist": false, "slice": "work/run"]
    }

    private func refused(_ folder: URL, _ field: String, _ value: JSONValue?) async throws {
        let marker = folder.appendingPathComponent(UUID().uuidString)
        var members = fields(marker)
        members[field] = value
        let slices = SliceStore()
        slices.write("work/run", "previous evidence")
        let request = Request(ticket: "invalid", kind: "run", members: members)
        await XCTAssertThrowsErrorAsync(try await RunAdapter().perform(request, slices: slices)) {
            XCTAssertEqual($0 as? ProtocolError, .missingMember(field == "plist" ? "bool" : "string", field))
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: marker.path), "Invalid \(field) launched the process")
        XCTAssertEqual(slices.text("work/run"), "previous evidence")
    }

    private func accepted(_ folder: URL) async throws {
        let marker = folder.appendingPathComponent("valid")
        let slices = SliceStore()
        let request = Request(ticket: "valid", kind: "run", members: fields(marker))
        let result = try await RunAdapter().perform(request, slices: slices)
        XCTAssertEqual(result.object?["status"], 0)
        XCTAssertEqual(result.object?["stderr"], "")
        XCTAssertTrue(FileManager.default.fileExists(atPath: marker.path))
        XCTAssertEqual(slices.text("work/run"), "")
    }
}
#endif
