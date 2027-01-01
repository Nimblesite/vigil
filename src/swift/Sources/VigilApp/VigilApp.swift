import OspreyApp
import OspreyNative
import SwiftUI

// Implements [UI-HOST] and [UI-PROTOCOL]: the entry point. It binds the
// library's exports, answers the slice import and shows the root region.
// No application state, screen or policy lives here.

/// Answers Osprey's `vigil_slice` import with the host-held slice `key`. The
/// ABI v1 copies it before the enclosing call ends ([UI-BOUNDARY-IMPORTED-SLICES]).
@_cdecl("vigil_slice")
func vigilSlice(_ key: UnsafePointer<CChar>?) -> UnsafePointer<CChar>? {
    SliceStore.shared.pointer(key.map { String(cString: $0) } ?? "")
}

@main
struct VigilApp: App {
    @StateObject private var store = VigilApp.makeStore()

    var body: some Scene {
        WindowGroup("Vigil") {
            RootView(store: store)
                .environment(\.ospreyBrand, BrandMark(name: "vigil", image: Image("VigilIcon", bundle: .module)))
                #if os(macOS)
                .frame(minWidth: 1000, minHeight: 640)
                #endif
        }
        #if os(macOS)
        .defaultSize(width: 1360, height: 900)
        #endif
    }

    @MainActor
    private static func makeStore() -> RegionStore {
        #if os(macOS)
        let platform = "macos"
        #else
        let platform = "ios"
        #endif
        let entry = LibraryEntry(main: osprey_main, start: osprey_app_start, dispatch: osprey_app_dispatch,
                                 releaseString: osprey_release_string, hostABIVersion: osprey_host_abi_version)
        let bundle = Bundle.main.bundleIdentifier ?? "local.vigil.security"
        let runner = CapabilityRunner(adapters: Adapters.standard(store: StoreAdapter.standard(bundle: bundle)))
        return RegionStore(library: Library(entry: entry), context: HostContext(platform: platform, home: NSHomeDirectory(), arguments: Array(CommandLine.arguments.dropFirst())), capabilities: runner)
    }
}
