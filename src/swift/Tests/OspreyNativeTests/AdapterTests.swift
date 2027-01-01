import XCTest
@testable import OspreyNative

// Implements [UI-EFFECTS] and [UI-TESTING]: adapters return raw facts within
// the bounds Osprey named and refuse what exceeds them.
final class AdapterTests: XCTestCase {
    private var folder: URL!
    private let slices = SliceStore()

    override func setUpWithError() throws {
        folder = FileManager.default.temporaryDirectory.appendingPathComponent("osprey-native-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    }

    override func tearDownWithError() throws {
        try FileManager.default.removeItem(at: folder)
    }

    private func request(_ kind: String, _ members: [String: JSONValue]) -> Request {
        Request(ticket: "t", kind: kind, members: members)
    }

    private func write(_ name: String, _ text: String) throws -> String {
        let url = folder.appendingPathComponent(name)
        try Data(text.utf8).write(to: url)
        return url.path
    }

    func testListDirectoriesReportsFlagsMissingPathsAndLimits() async throws {
        _ = try write(".hidden", "")
        _ = try write("visible.txt", "x")
        try FileManager.default.createDirectory(at: folder.appendingPathComponent("sub"), withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(at: folder.appendingPathComponent("link"), withDestinationURL: folder.appendingPathComponent("visible.txt"))
        _ = try await ListDirectoriesAdapter().perform(request("list-directories", ["paths": .array([.string(folder.path), "/definitely/missing"]), "limit": 10, "slice": "work/listing"]), slices: slices)
        let paths = JSONValue.parse(slices.text("work/listing"))?.object?["paths"]?.array
        let entries = Dictionary(uniqueKeysWithValues: (paths?[0].object?["entries"]?.array ?? []).map { ($0.object?["name"]?.string ?? "", $0.object ?? [:]) })
        XCTAssertEqual(entries[".hidden"]?["hidden"], true)
        XCTAssertEqual(entries["sub"]?["directory"], true)
        XCTAssertEqual(entries["link"]?["link"], true)
        XCTAssertEqual(entries["visible.txt"]?["directory"], false)
        XCTAssertEqual(paths?[1].object?["missing"], true)
        _ = try await ListDirectoriesAdapter().perform(request("list-directories", ["paths": .array([.string(folder.path)]), "limit": 1, "slice": "work/listing"]), slices: slices)
        XCTAssertEqual(JSONValue.parse(slices.text("work/listing"))?.object?["paths"]?.array?[0].object?["entries"]?.array?.count, 1)
    }

    func testPropertyListsSelectKeysAndSuffixesAndReportUnreadableFiles() async throws {
        let plist = try write("Info.plist", "<?xml version=\"1.0\"?><plist version=\"1.0\"><dict><key>CFBundleIdentifier</key><string>x.y</string><key>NSCameraUsageDescription</key><string>why</string><key>Other</key><integer>3</integer></dict></plist>")
        _ = try await ReadPropertyListsAdapter().perform(request("read-plists", ["paths": .array([.string(plist), "/missing.plist"]), "keys": .array(["CFBundleIdentifier"]), "suffixes": .array(["UsageDescription"]), "limit": 100000, "slice": "work/plists"]), slices: slices)
        let files = JSONValue.parse(slices.text("work/plists"))?.object?["files"]?.array
        XCTAssertEqual(files?[0].object?["values"], .object(["CFBundleIdentifier": "x.y"]))
        XCTAssertEqual(files?[0].object?["suffixed"], .array(["NSCameraUsageDescription"]))
        XCTAssertNotEqual(files?[1].object?["error"]?.string, "")
    }

    // [SECURITY-COLLECTORS-RECEIPTS]: EACCES must not be reported as a missing root.
    func testAnInaccessibleDirectoryIsAnErrorRatherThanEvidenceOfAbsence() async throws {
        let parent = folder.appendingPathComponent("blocked")
        let child = parent.appendingPathComponent("root")
        try FileManager.default.createDirectory(at: child, withIntermediateDirectories: true)
        XCTAssertEqual(chmod(parent.path, 0), 0)
        defer { _ = chmod(parent.path, 0o700) }
        _ = try await ListDirectoriesAdapter().perform(request("list-directories", ["paths": .array([.string(child.path)]), "limit": 10, "slice": "work/listing"]), slices: slices)
        let row = JSONValue.parse(slices.text("work/listing"))?.object?["paths"]?.array?.first?.object
        XCTAssertEqual(row?["missing"], false)
        XCTAssertNotEqual(row?["error"]?.string, "")
        XCTAssertEqual(row?["entries"]?.array?.count, 0)
    }

    // [SECURITY-COLLECTORS-RECEIPTS]: a clipped result must disclose incompleteness.
    func testDirectoryReceiptsDistinguishClippingFromAnExactLimit() async throws {
        for index in 0..<3 { _ = try write("entry-\(index)", "") }
        for limit in [2, 3] {
            _ = try await ListDirectoriesAdapter().perform(request("list-directories", ["paths": .array([.string(folder.path)]), "limit": .number(Double(limit)), "slice": "work/listing"]), slices: slices)
            let row = JSONValue.parse(slices.text("work/listing"))?.object?["paths"]?.array?.first?.object
            XCTAssertEqual(row?["entries"]?.array?.count, limit)
            XCTAssertEqual(row?["truncated"], .bool(limit == 2))
            XCTAssertEqual(row?["missing"], false)
            XCTAssertEqual(row?["error"], "")
        }
    }

    // [UI-EFFECTS-BOUNDED-READ]: rejecting a FIFO must not wait for its writer.
    func testFingerprintRejectsSpecialFileWithoutWaitingForWriter() async throws {
        let path = folder.appendingPathComponent("special.fifo").path
        XCTAssertEqual(mkfifo(path, 0o600), 0)
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
            let descriptor = open(path, O_WRONLY | O_NONBLOCK)
            if descriptor >= 0 { close(descriptor) }
        }
        let started = ProcessInfo.processInfo.systemUptime
        await XCTAssertThrowsErrorAsync(try await FingerprintAdapter().perform(request("fingerprint", ["path": .string(path), "limit": 1000]), slices: slices)) {
            guard case .notAllowed = $0 as? CapabilityError else { return XCTFail("Expected refusal of a special file") }
        }
        XCTAssertLessThan(ProcessInfo.processInfo.systemUptime - started, 1)
    }

    func testFingerprintIsExactSHA256AndRefusesLinksAndOversize() async throws {
        let path = try write("plain.txt", "abc")
        let result = try await FingerprintAdapter().perform(request("fingerprint", ["path": .string(path), "limit": 1000]), slices: slices)
        XCTAssertEqual(result.object?["sha256"], "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
        XCTAssertEqual(result.object?["bytes"], 3)
        try FileManager.default.createSymbolicLink(at: folder.appendingPathComponent("alias"), withDestinationURL: URL(fileURLWithPath: path))
        await XCTAssertThrowsErrorAsync(try await FingerprintAdapter().perform(request("fingerprint", ["path": .string(folder.appendingPathComponent("alias").path), "limit": 1000]), slices: slices))
        await XCTAssertThrowsErrorAsync(try await FingerprintAdapter().perform(request("fingerprint", ["path": .string(path), "limit": 2]), slices: slices)) { XCTAssertEqual($0 as? CapabilityError, .tooLarge(3, 2)) }
    }

    // [UI-EFFECTS-BOUNDED-READ]: reject limits which cannot support a bounded sentinel read.
    func testBoundedReaderRejectsInvalidLimits() throws {
        let path = try write("bounded.txt", "abc")
        for limit in [-1, Int.max] {
            XCTAssertThrowsError(try Bounded.read(path, limit: limit)) {
                guard case .invalidArgument = $0 as? CapabilityError else { return XCTFail("Expected an invalid byte limit") }
            }
        }
    }

    // [UI-EFFECTS-BOUNDED-READ]: a cancelled task must not return a successful observation.
    func testBoundedReaderHonorsCancellationBeforeReading() async throws {
        let path = try write("cancelled.txt", "abc")
        let task = Task<Data, Error> {
            while !Task.isCancelled { await Task.yield() }
            return try Bounded.read(path, limit: 1000)
        }
        task.cancel()
        await XCTAssertThrowsErrorAsync(try await task.value) { XCTAssertTrue($0 is CancellationError) }
    }

    private func lockedStore(_ operation: (StoreAdapter) async throws -> Void) async throws {
        let locked = folder.appendingPathComponent("locked", isDirectory: true)
        try FileManager.default.createDirectory(at: locked, withIntermediateDirectories: true)
        let value = locked.appendingPathComponent("value.json")
        try Data("stored value".utf8).write(to: value)
        try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: locked.path)
        defer { try? FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: locked.path) }
        XCTAssertThrowsError(try Data(contentsOf: value))
        try await operation(StoreAdapter(root: folder))
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: locked.path)
        XCTAssertEqual(try Data(contentsOf: value), Data("stored value".utf8))
    }

    // [UI-EFFECTS-STORAGE-ACCURACY] Inaccessible storage is not an absent file.
    func testDeniedStoreReadIsAnErrorAndPreservesPriorSlice() async throws {
        try await lockedStore { store in
            self.slices.write("result", "prior observation")
            await XCTAssertThrowsErrorAsync(try await store.perform(self.request("store-read", ["name": "locked/value.json", "limit": 100, "slice": "result"]), slices: self.slices))
            XCTAssertEqual(self.slices.text("result"), "prior observation")
            let missing = try await store.perform(self.request("store-read", ["name": "absent.json", "limit": 100, "slice": "result"]), slices: self.slices)
            XCTAssertEqual(missing.object?["found"], false)
            XCTAssertEqual(self.slices.text("result"), "prior observation")
        }
    }

    func testDeniedStoreListIsAnErrorWhileMissingFolderIsEmpty() async throws {
        try await lockedStore { store in
            await XCTAssertThrowsErrorAsync(try await store.perform(self.request("store-list", ["name": "locked/child"]), slices: self.slices))
            let missing = try await store.perform(self.request("store-list", ["name": "absent-folder"]), slices: self.slices)
            XCTAssertEqual(missing.object?["names"], .array([]))
        }
    }

    func testDeniedStoreDeleteCannotReportSuccessWhileMissingDeleteIsIdempotent() async throws {
        try await lockedStore { store in
            await XCTAssertThrowsErrorAsync(try await store.perform(self.request("store-delete", ["name": "locked/value.json"]), slices: self.slices))
            let missing = try await store.perform(self.request("store-delete", ["name": "absent.json"]), slices: self.slices)
            XCTAssertEqual(missing, .object([:]))
        }
    }

    func testStoreRoundTripsStaysPrivateAndRefusesEscapes() async throws {
        let store = StoreAdapter(root: folder.appendingPathComponent("store"))
        slices.write("out/findings", "[1]")
        _ = try await store.perform(request("store-write", ["name": "history/a.json", "slice": "out/findings"]), slices: slices)
        let listed = try await store.perform(request("store-list", ["name": "history"]), slices: slices)
        XCTAssertEqual(listed.object?["names"], .array(["a.json"]))
        let read = try await store.perform(request("store-read", ["name": "history/a.json", "limit": 100, "slice": "saved/findings"]), slices: slices)
        XCTAssertEqual(read.object?["found"], true)
        XCTAssertEqual(slices.text("saved/findings"), "[1]")
        let attributes = try FileManager.default.attributesOfItem(atPath: folder.appendingPathComponent("store/history/a.json").path)
        XCTAssertEqual((attributes[.posixPermissions] as? Int), 0o600)
        let missing = try await store.perform(request("store-read", ["name": "none.json", "limit": 100, "slice": "x"]), slices: slices)
        XCTAssertEqual(missing.object?["found"], false)
        await XCTAssertThrowsErrorAsync(try await store.perform(request("store-read", ["name": "../escape", "limit": 1, "slice": "x"]), slices: slices))
        _ = try await store.perform(request("store-delete", ["name": "history/a.json"]), slices: slices)
        XCTAssertFalse(FileManager.default.fileExists(atPath: folder.appendingPathComponent("store/history/a.json").path))
    }

    #if os(macOS)
    func testRunSeparatesOutputReportsStatusAndBoundsTimeAndSize() async throws {
        let ran = try await RunAdapter().perform(request("run", ["executable": "/bin/sh", "arguments": .array(["-c", "echo out; echo err 1>&2; exit 3"]), "timeout": 5000, "limit": 1000, "plist": false, "slice": "work/run"]), slices: slices)
        XCTAssertEqual(ran.object?["status"], 3)
        XCTAssertEqual(ran.object?["stderr"], "err\n")
        XCTAssertEqual(slices.text("work/run"), "out\n")
        await XCTAssertThrowsErrorAsync(try await RunAdapter().perform(request("run", ["executable": "/bin/sleep", "arguments": .array(["5"]), "timeout": 200, "limit": 1000, "plist": false, "slice": "work/run"]), slices: slices)) { XCTAssertEqual($0 as? CapabilityError, .timedOut(200)) }
        await XCTAssertThrowsErrorAsync(try await RunAdapter().perform(request("run", ["executable": "/usr/bin/yes", "arguments": .array([]), "timeout": 5000, "limit": 4096, "plist": false, "slice": "work/run"]), slices: slices)) { XCTAssertTrue(($0 as? CapabilityError).map { if case .tooLarge = $0 { return true } else { return false } } ?? false) }
        await XCTAssertThrowsErrorAsync(try await RunAdapter().perform(request("run", ["executable": "sh", "arguments": .array([]), "timeout": 100, "limit": 10, "plist": false, "slice": "x"]), slices: slices))
    }

    func testRunConvertsPropertyListOutputToJSON() async throws {
        _ = try await RunAdapter().perform(request("run", ["executable": "/bin/echo", "arguments": .array(["<plist version=\"1.0\"><dict><key>com.apple.security.app-sandbox</key><true/></dict></plist>"]), "timeout": 5000, "limit": 10000, "plist": true, "slice": "work/run"]), slices: slices)
        XCTAssertEqual(JSONValue.parse(slices.text("work/run")), .object(["com.apple.security.app-sandbox": true]))
    }
    #endif

    #if os(iOS)
    /// The document picker and share sheet need a window to present from; without one the request fails visibly.
    @MainActor
    func testDocumentSheetsNeedAWindowToPresentFrom() async {
        await XCTAssertThrowsErrorAsync(try await PanelAdapter().perform(request("choose-file", ["types": .array(["json"]), "limit": 100, "slice": "work/import"]), slices: slices)) { XCTAssertEqual($0 as? CapabilityError, .platform("No window to present from")) }
        slices.write("out/latest", "{}")
        await XCTAssertThrowsErrorAsync(try await PanelAdapter().perform(request("save-file", ["name": "report.json", "slice": "out/latest"]), slices: slices)) { XCTAssertEqual($0 as? CapabilityError, .platform("No window to present from")) }
        await XCTAssertThrowsErrorAsync(try await PanelAdapter().perform(request("choose-folder", [:]), slices: slices)) { XCTAssertEqual($0 as? CapabilityError, .platform("Choosing a folder is unsupported on this platform")) }
    }
    #endif

    func testHttpRefusesPlainHTTP() async {
        await XCTAssertThrowsErrorAsync(try await HttpAdapter().perform(request("http", ["method": "GET", "url": "http://example.invalid/", "headers": .array([]), "body": "", "limit": 10, "timeout": 100, "slice": "x"]), slices: slices)) { XCTAssertEqual($0 as? CapabilityError, .notAllowed("Only https URLs are allowed")) }
    }

    @MainActor
    func testCancelStopsAnInflightRequest() async {
        let runner = CapabilityRunner(adapters: [SlowAdapter()], slices: slices)
        let finished = expectation(description: "completion")
        runner.run(request("slow", [:])) { outcome in
            XCTAssertEqual(outcome, .failure(.cancelled))
            finished.fulfill()
        }
        runner.run(Request(ticket: "c", kind: "cancel", members: ["target": "t"])) { _ in }
        await fulfillment(of: [finished], timeout: 5)
    }
}

struct SlowAdapter: CapabilityAdapter {
    let kinds = ["slow"]
    func perform(_ request: Request, slices: SliceStore) async throws -> JSONValue {
        try await Task.sleep(nanoseconds: 10_000_000_000)
        return .null
    }
}

func XCTAssertThrowsErrorAsync<T>(_ expression: @autoclosure () async throws -> T, _ check: (Error) -> Void = { _ in }, file: StaticString = #filePath, line: UInt = #line) async {
    do {
        _ = try await expression()
        XCTFail("No error was thrown", file: file, line: line)
    } catch {
        check(error)
    }
}
