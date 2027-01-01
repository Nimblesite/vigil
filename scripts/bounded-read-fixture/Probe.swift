import Foundation

// [UI-EFFECTS-BOUNDED-READ]: run the real platform reader, not a substitute reader.
@main
struct BoundedReadProbe {
    static func main() async throws {
        let path = CommandLine.arguments[1]
        if ProcessInfo.processInfo.environment["VIGIL_BOUNDED_MODE"] == "replace" {
            return try await replacement(path)
        }
        try growth(path)
    }

    private static func growth(_ path: String) throws {
        do {
            let data = try Bounded.read(path, limit: 4)
            fputs("FAIL: a file grew after stat; read returned \(data.count) bytes for a 4-byte limit\n", stderr)
            exit(1)
        } catch CapabilityError.tooLarge(let bytes, let limit) {
            let size = try FileManager.default.attributesOfItem(atPath: path)[.size] as? Int
            guard bytes > 4, limit == 4, size == 12 else { exit(2) }
            print("BOUNDED_FILE_GROWTH_OK")
        }
    }

    private static func replacement(_ path: String) async throws {
        let request = Request(ticket: "probe", kind: "fingerprint", members: ["path": .string(path), "limit": 4])
        do {
            let result = try await FingerprintAdapter().perform(request, slices: SliceStore())
            fputs("FAIL: replaced path returned a successful fingerprint: \(result.object?["sha256"]?.string ?? "missing")\n", stderr)
            exit(1)
        } catch CapabilityError.platform(let problem) {
            guard problem.contains("changed"), try String(contentsOfFile: path, encoding: .utf8) == "bad",
                  try String(contentsOfFile: path + ".before", encoding: .utf8) == "abc" else { exit(2) }
            print("BOUNDED_FILE_REPLACEMENT_OK")
        }
    }
}
