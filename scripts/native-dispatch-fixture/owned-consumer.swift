// [UI-BOUNDARY-IMPORTED-SLICES] Exercise the real generic adapter and app ABI.
// Only opaque fixture transport lives here; all assessment assertions are Osprey.
import Foundation

@_cdecl("vigil_slice")
func fixtureSlice(_ key: UnsafePointer<CChar>?) -> UnsafePointer<CChar>? {
    SliceStore.shared.pointer(key.map { String(cString: $0) } ?? "")
}

enum FixtureError: Error { case malformed, retainedImports }

@main
struct OwnedConsumer {
    @MainActor
    static func main() throws {
        let data = FileHandle.standardInput.readDataToEndOfFile()
        guard let fixture = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let state = fixture["state"] as? String, let event = fixture["event"] as? String,
              let slices = fixture["slices"] as? [[String: String]] else { throw FixtureError.malformed }
        try load(slices)
        let entry = LibraryEntry(main: osprey_main, start: osprey_app_start, dispatch: osprey_app_dispatch,
                                 releaseString: osprey_release_string, hostABIVersion: osprey_host_abi_version)
        let output = try Library(entry: entry).dispatch(state: state, event: event)
        guard SliceStore.shared.borrowedBytes == 0 else { throw FixtureError.retainedImports }
        FileHandle.standardOutput.write(Data((output + "\n").utf8))
    }

    static func load(_ slices: [[String: String]]) throws {
        for slice in slices {
            guard let key = slice["key"], let text = slice["text"] else { throw FixtureError.malformed }
            SliceStore.shared.write(key, text)
        }
    }
}
