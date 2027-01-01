import XCTest
@testable import OspreyNative

// [UI-EVENTS-ISSUED-REVISION]: delayed controls keep the context they were drawn with.
@MainActor
final class DrawingRevisionTests: XCTestCase {
    private func envelope(_ revision: Int) -> String {
        "{\"version\":1,\"state\":\"s\(revision)\",\"slices\":[],\"patches\":[{\"key\":\"root\",\"revision\":\(revision),\"node\":{\"kind\":\"toggle\",\"label\":\"Control\",\"on\":false,\"event\":0}}],\"removed\":[],\"requests\":[],\"diagnostics\":[],\"theme\":null}"
    }

    private func store() -> RegionStore {
        let slices = SliceStore()
        return RegionStore(library: Library(entry: ScriptedLibrary.entry), context: HostContext(platform: "macos", home: "/fixture", clock: { Date(timeIntervalSince1970: 42) }), capabilities: CapabilityRunner(adapters: [], slices: slices), slices: slices)
    }

    private func event(_ index: Int, revision: Int, value: Bool) throws {
        let call = try XCTUnwrap(ScriptedLibrary.calls.dropFirst(index).first)
        XCTAssertEqual(call.state, index == 0 ? "s1" : "s2")
        XCTAssertEqual(JSONValue.parse(call.event), .object(["kind": "ui", "region": "root", "revision": .number(Double(revision)), "ordinal": 0, "value": .bool(value), "now": 42]))
    }

    func testDelayedDrawingRetainsIssuedRevisionWhileFreshDrawingUsesNewRevision() throws {
        ScriptedLibrary.reset([envelope(1), envelope(2), envelope(2), envelope(2)])
        let store = store()
        store.start()
        let cell = try XCTUnwrap(store.root)
        let issued = CellView(cell: cell, store: store).drawing
        issued.send(0, .bool(true))
        XCTAssertTrue(store.root === cell)
        XCTAssertEqual(cell.revision, 2)
        let fresh = CellView(cell: cell, store: store).drawing
        issued.send(0, .bool(false))
        fresh.send(0, .bool(true))
        XCTAssertEqual(issued.revision, 1)
        XCTAssertEqual(fresh.revision, 2)
        XCTAssertEqual(ScriptedLibrary.calls.count, 3)
        try event(0, revision: 1, value: true)
        try event(1, revision: 1, value: false)
        try event(2, revision: 2, value: true)
    }
}
