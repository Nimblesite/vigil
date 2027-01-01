import XCTest

// [UI-HOST] [UI-EVENTS-ISSUED-REVISION]: a separate XCTest process clicks
// real rendered controls and reads the resulting ABI receipts.
@MainActor
final class NativeControlUITests: XCTestCase {
    private let folder = FileManager.default.temporaryDirectory.appendingPathComponent("NativeControl-\(UUID().uuidString)")
    private var receipt: URL { folder.appendingPathComponent("receipts.json") }

    override func tearDownWithError() throws {
        if FileManager.default.fileExists(atPath: folder.path) { try FileManager.default.removeItem(at: folder) }
    }

    private func application() throws -> XCUIApplication {
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let script = folder.appendingPathComponent("script.json")
        try JSONEncoder().encode((1...4).map(ControlFixture.envelope)).write(to: script)
        let app = XCUIApplication(bundleIdentifier: "org.vigil.NativeUITestHost")
        app.launchEnvironment["NATIVE_TEST_SCRIPT"] = script.path
        app.launchEnvironment["NATIVE_TEST_RECEIPTS"] = receipt.path
        return app
    }

    private func document() throws -> [String: Any] {
        try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: receipt)) as? [String: Any])
    }

    private func calls() throws -> [[String: String]] {
        try XCTUnwrap(document()["calls"] as? [[String: String]])
    }

    private func expectDispatch(_ count: Int, ordinal: Int, value: Any) throws {
        let deadline = ProcessInfo.processInfo.systemUptime + 5
        var actual = try calls()
        while actual.count < count && ProcessInfo.processInfo.systemUptime < deadline {
            Thread.sleep(forTimeInterval: 0.01)
            actual = try calls()
        }
        XCTAssertEqual(actual.count, count)
        let call = try XCTUnwrap(actual.last)
        XCTAssertEqual(call["state"], "s\(count)")
        let event = try JSONSerialization.jsonObject(with: Data(try XCTUnwrap(call["event"]).utf8))
        let expected: [String: Any] = ["kind": "ui", "region": "root", "revision": count, "ordinal": ordinal, "value": value, "now": 42]
        XCTAssertEqual(try XCTUnwrap(event as? NSDictionary), expected as NSDictionary)
        XCTAssertTrue(try document()["failure"] is NSNull)
    }

    private func submit(_ app: XCUIApplication) throws {
        let button = app.buttons["Submit"]
        XCTAssertTrue(button.waitForExistence(timeout: 5))
        XCTAssertTrue(try document()["failure"] is NSNull)
        button.click()
        try expectDispatch(1, ordinal: 1, value: NSNull())
        XCTAssertFalse(button.isEnabled)
        button.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).click()
        XCTAssertEqual(try calls().count, 1)
    }

    // [UI-HOST-FOREGROUND] Controls must be reachable before XCTest can click them.
    func testLaunchMakesFixtureControlsForegroundAndHittable() throws {
        let app = try application()
        app.launch()
        defer { app.terminate() }
        XCTAssertEqual(app.state, .runningForeground)
        XCTAssertTrue(app.buttons["Submit"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Submit"].isHittable)
    }

    func testRenderedControlsSendIssuedEventsAndRespectDisabledState() throws {
        let app = try application()
        app.launch()
        defer { app.terminate() }
        try submit(app)
        let toggle = app.checkBoxes["Option"]
        XCTAssertTrue(toggle.exists)
        toggle.click()
        try expectDispatch(2, ordinal: 0, value: true)
        let disclosure = app.disclosureTriangles["More"]
        XCTAssertTrue(disclosure.exists)
        disclosure.click()
        try expectDispatch(3, ordinal: 2, value: true)
        XCTAssertTrue(try document()["failure"] is NSNull)
    }
}
