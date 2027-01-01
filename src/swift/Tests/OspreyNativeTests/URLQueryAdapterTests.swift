import XCTest
@testable import OspreyNative

// [UI-EFFECTS-URL-QUERY]: hostile prompt text is data, not URL parameters or shell.
final class URLQueryAdapterTests: XCTestCase {
    private func request(_ base: String, _ name: String, _ text: String) -> Request {
        Request(ticket: "fixture", kind: "host-call", members: ["arguments": .object([
            "base": .string(base), "parameter": .string(name), "text": .string(text)
        ])])
    }

    func testOpaqueContextRoundTripsWithoutCreatingOtherParameters() throws {
        let prompt = "Explain + \"quoted\" &cwd=/bad#fragment\n$(touch /bad); 🚨"
        for (base, name) in [("codex://new", "prompt"), ("claude-cli://open", "q")] {
            let url = try URLQueryAdapter.destination(request(base, name, prompt))
            let parts = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false))
            XCTAssertEqual(parts.queryItems, [URLQueryItem(name: name, value: prompt)])
            XCTAssertFalse(parts.percentEncodedQuery?.contains("+") ?? true)
            XCTAssertNil(parts.fragment)
            XCTAssertNil(parts.user)
            XCTAssertEqual(parts.scheme, URLComponents(string: base)?.scheme)
        }
    }

    func testRejectsAmbiguousDestinationsAndOversizePrompts() {
        for base in ["/relative", "codex://new?existing=1", "codex://new#fragment", "codex://user:secret@new"] {
            XCTAssertThrowsError(try URLQueryAdapter.destination(request(base, "prompt", "fixture")))
        }
        XCTAssertThrowsError(try URLQueryAdapter.destination(request("codex://new", "prompt", String(repeating: "x", count: 5001))))
        XCTAssertThrowsError(try URLQueryAdapter.destination(request("codex://new", "", "fixture")))
    }

    func testUnknownHostOperationCannotOpenAnApplication() async {
        let request = Request(ticket: "fixture", kind: "host-call", members: ["namespace": "unknown", "operation": "open-url-query"])
        do {
            _ = try await URLQueryAdapter().perform(request, slices: SliceStore())
            XCTFail("Unknown host operation must be refused")
        } catch {
            XCTAssertEqual(error as? CapabilityError, .notAllowed("Unsupported host operation"))
        }
    }

    func testMissingExpectedApplicationIsRejectedBeforeOpening() async {
        let query = request("codex://new", "prompt", "Synthetic context")
        var members = query.members
        members["namespace"] = "macos.navigation"
        members["operation"] = "open-url-query"
        do {
            _ = try await URLQueryAdapter().perform(Request(ticket: query.ticket, kind: query.kind, members: members), slices: SliceStore())
            XCTFail("A selected application is required")
        } catch {
            XCTAssertEqual(error as? CapabilityError, .invalidArgument("An expected application identifier is required"))
        }
    }

    func testCancelledHandoffIsRefusedBeforeResolvingAHandler() async {
        var members = request("codex://new", "prompt", "Synthetic context").members
        members["namespace"] = "macos.navigation"
        members["operation"] = "open-url-query"
        let invocation = Request(ticket: "fixture", kind: "host-call", members: members)
        let task = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            return try await URLQueryAdapter().perform(invocation, slices: SliceStore())
        }
        do {
            _ = try await task.value
            XCTFail("Cancellation must precede handler lookup or launch")
        } catch {
            XCTAssertTrue(error is CancellationError)
        }
    }

    func testRejectsEmptyAndExcessiveOpaqueQueryValues() {
        for text in ["", String(repeating: "e\u{301}\u{302}\u{303}\u{304}", count: 5000)] {
            XCTAssertThrowsError(try URLQueryAdapter.destination(request("codex://new", "prompt", text)))
        }
        XCTAssertThrowsError(try URLQueryAdapter.destination(request("codex://new", String(repeating: "q", count: 65), "fixture")))
    }
}
