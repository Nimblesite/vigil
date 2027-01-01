import AppKit
import SwiftUI
@testable import OspreyNative

// [UI-HOST] Test-only protocol host. All nodes and replies come from the
// external test fixture; this entry contains no Vigil application policy.
@MainActor
final class NativeFixtureDelegate: NSObject, NSApplicationDelegate {
    private var window: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        let environment = ProcessInfo.processInfo.environment
        let script = environment["NATIVE_TEST_SCRIPT"] ?? (Bundle.main.object(forInfoDictionaryKey: "NativeTestScriptPath") as? String)
        let output = environment["NATIVE_TEST_RECEIPTS"] ?? (Bundle.main.object(forInfoDictionaryKey: "NativeTestReceiptPath") as? String)
        guard let script, let output else { return }
        do { try start(URL(fileURLWithPath: script), output: URL(fileURLWithPath: output)) }
        catch { print("NATIVE_FIXTURE_FAILURE \(error)"); NSApplication.shared.terminate(nil) }
    }

    private func start(_ script: URL, output: URL) throws {
        ScriptedLibrary.reset(try JSONDecoder().decode([String].self, from: Data(contentsOf: script)))
        let slices = SliceStore()
        let store = RegionStore(library: Library(entry: ScriptedLibrary.entry), context: HostContext(platform: "macos", home: "/fixture", clock: { Date(timeIntervalSince1970: 42) }), capabilities: CapabilityRunner(adapters: [], slices: slices), slices: slices)
        ScriptedLibrary.observed = { DispatchQueue.main.async { self.capture(store, output: output) } }
        store.start()
        try write(store, output: output)
        let window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 700, height: 600), styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentViewController = NSHostingController(rootView: RootView(store: store))
        window.setContentSize(CGSize(width: 700, height: 600))
        self.window = window
        window.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate()
    }

    private func capture(_ store: RegionStore, output: URL) {
        do { try write(store, output: output) }
        catch { print("NATIVE_FIXTURE_RECEIPT_FAILURE \(error)"); NSApplication.shared.terminate(nil) }
    }

    private func write(_ store: RegionStore, output: URL) throws {
        let calls = ScriptedLibrary.calls.map { ["state": $0.state, "event": $0.event] }
        let failure: Any = store.failure.map { $0 as Any } ?? NSNull()
        let data = try JSONSerialization.data(withJSONObject: ["calls": calls, "failure": failure])
        try data.write(to: output, options: .atomic)
    }
}

@main
struct NativeUITestHost {
    @MainActor static func main() {
        let application = NSApplication.shared
        let delegate = NativeFixtureDelegate()
        // [UI-HOST-FOREGROUND] Real control input requires a foreground application.
        _ = application.setActivationPolicy(.regular)
        application.delegate = delegate
        withExtendedLifetime(delegate) { application.run() }
    }
}
