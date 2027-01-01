import OSLog
import XCTest
@testable import OspreyNative

// Implements [UI-REGIONS], [UI-EVENTS], [UI-DIAGNOSTICS] and [UI-VERIFICATION]
// item 2: the store republishes only patched cells, returns Osprey's state
// unchanged, sends events with the region, revision and ordinal the framework
// issued, and logs Osprey's diagnostics and its own failures.

@MainActor
final class RegionStoreTests: XCTestCase {
    private func envelope(state: String, patches: String, removed: String = "[]", requests: String = "[]", diagnostics: String = "[]") -> String {
        "{\"version\":1,\"state\":\"\(state)\",\"slices\":[],\"patches\":\(patches),\"removed\":\(removed),\"requests\":\(requests),\"diagnostics\":\(diagnostics),\"theme\":null}"
    }

    private let root = "{\"key\":\"root\",\"revision\":1,\"node\":{\"kind\":\"slot\",\"key\":\"note\"}}"
    private let note = "{\"key\":\"note\",\"revision\":1,\"node\":{\"kind\":\"toggle\",\"label\":\"On\",\"on\":false,\"event\":0}}"

    private func makeStore() -> RegionStore {
        let runner = CapabilityRunner(adapters: [], slices: SliceStore())
        return RegionStore(library: Library(entry: ScriptedLibrary.entry), context: HostContext(platform: "macos", home: "/tmp", clock: { Date(timeIntervalSince1970: 42) }), capabilities: runner, slices: SliceStore())
    }

    func testOnlyPatchedCellsChangeAndStateRoundTrips() {
        ScriptedLibrary.reset([envelope(state: "s1", patches: "[\(root),\(note)]"), envelope(state: "s2", patches: "[{\"key\":\"note\",\"revision\":2,\"node\":{\"kind\":\"toggle\",\"label\":\"On\",\"on\":true,\"event\":0}}]")])
        let store = makeStore()
        store.start()
        let rootCell = store.cell("root")
        XCTAssertEqual(store.cell("note")?.revision, 1)
        store.send(region: "note", revision: 1, ordinal: 0, value: .bool(true))
        XCTAssertEqual(ScriptedLibrary.calls.count, 1)
        XCTAssertEqual(ScriptedLibrary.calls[0].state, "s1")
        XCTAssertEqual(JSONValue.parse(ScriptedLibrary.calls[0].event), .object(["kind": "ui", "region": "note", "revision": 1, "ordinal": 0, "value": true, "now": 42]))
        XCTAssertTrue(store.cell("root") === rootCell, "an unpatched region keeps its cell")
        XCTAssertEqual(store.cell("root")?.revision, 1)
        XCTAssertEqual(store.cell("note")?.revision, 2)
        XCTAssertEqual(store.cell("note")?.node, .toggle(label: "On", on: true, event: 0))
    }

    func testRemovedRegionsDisappearAndDiagnosticsAreKept() {
        ScriptedLibrary.reset([envelope(state: "s1", patches: "[\(root),\(note)]"), envelope(state: "s2", patches: "[]", removed: "[\"note\"]", diagnostics: "[\"Stale control\"]")])
        let store = makeStore()
        store.start()
        store.send(region: "note", revision: 0, ordinal: 0, value: .null)
        XCTAssertNil(store.cell("note"))
        XCTAssertEqual(store.diagnostics, ["Stale control"])
    }

    func testUnknownCapabilityCompletesWithAnError() async {
        ScriptedLibrary.reset([envelope(state: "s1", patches: "[\(root)]", requests: "[{\"ticket\":\"t1\",\"kind\":\"teleport\"}]"), envelope(state: "s2", patches: "[]")])
        let store = makeStore()
        store.start()
        XCTAssertEqual(ScriptedLibrary.calls.count, 1)
        let event = JSONValue.parse(ScriptedLibrary.calls[0].event)?.object
        XCTAssertEqual(event?["kind"], "completed")
        XCTAssertEqual(event?["ticket"], "t1")
        XCTAssertEqual(event?["ok"], false)
        XCTAssertEqual(event?["error"], "Unknown capability teleport")
    }

    func testDiagnosticsAndFailuresReachTheUnifiedLog() throws {
        let log = try OSLogStore(scope: .currentProcessIdentifier)
        let since = log.position(date: Date())
        ScriptedLibrary.reset([envelope(state: "s1", patches: "[\(root),\(note)]"), envelope(state: "s2", patches: "[]", diagnostics: "[\"Stale control: region note revision 0 is not current\"]"), "not json"])
        let store = makeStore()
        store.start()
        store.send(region: "note", revision: 0, ordinal: 0, value: .null)
        store.send(region: "note", revision: 1, ordinal: 0, value: .null)
        let written = try log.getEntries(at: since).compactMap { $0 as? OSLogEntryLog }.filter { $0.subsystem == Log.subsystem && $0.category == "regions" }
        XCTAssertTrue(written.contains { $0.level == .error && $0.composedMessage == "Osprey: Stale control: region note revision 0 is not current" })
        XCTAssertTrue(written.contains { $0.level == .fault && $0.composedMessage.hasPrefix("Osprey could not handle an event") })
    }

    func testLibraryFailureIsVisibleNotHidden() {
        ScriptedLibrary.reset(["not json"])
        let store = makeStore()
        store.start()
        XCTAssertNotNil(store.failure)
        XCTAssertNil(store.root)
    }
}
