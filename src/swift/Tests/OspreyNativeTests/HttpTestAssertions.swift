import XCTest
@testable import OspreyNative

// [UI-EFFECTS-HTTP-BOUNDS]: shared assertions for mock and real TLS transports.
func httpFixtureRequest(_ base: String, _ path: String, limit: JSONValue = 4, timeout: JSONValue = 10000) -> Request {
    Request(ticket: "fixture", kind: "http", members: ["method": "GET", "url": .string(base + path), "headers": .array([]), "body": "", "limit": limit, "timeout": timeout, "slice": "result"])
}

// Shared isolated transport setup; no real DNS or TLS is involved.
func httpFixtureTransport(_ fixture: AnyClass) -> URLSession {
    let configuration = URLSessionConfiguration.ephemeral
    configuration.protocolClasses = [fixture]
    return URLSession(configuration: configuration, delegate: NoRedirects(), delegateQueue: nil)
}

func assertHttpRejected(_ test: XCTestCase, _ request: Request, session: URLSession, expected: CapabilityError) async {
    let slices = SliceStore()
    slices.write("result", "previous evidence")
    let finished = test.expectation(description: "requested transfer bound enforced")
    let operation = Task {
        do {
            _ = try await HttpAdapter(session: session).perform(request, slices: slices)
            XCTFail("Response was accepted despite the requested bound")
        } catch {
            if !Task.isCancelled { XCTAssertEqual(error as? CapabilityError, expected) }
        }
        finished.fulfill()
    }
    await test.fulfillment(of: [finished], timeout: 1)
    operation.cancel()
    _ = await operation.result
    XCTAssertEqual(slices.text("result"), "previous evidence")
}

func assertHttpExact(_ request: Request, session: URLSession) async throws {
    let slices = SliceStore()
    let result = try await HttpAdapter(session: session).perform(request, slices: slices)
    XCTAssertEqual(result.object?["status"], 200)
    XCTAssertEqual(slices.text("result"), "AAAA")
}

func assertHttpUnicode(_ request: Request, session: URLSession) async throws {
    let slices = SliceStore()
    let response = try await HttpAdapter(session: session).perform(request, slices: slices)
    XCTAssertEqual(response.object?["status"], 200)
    XCTAssertEqual(slices.text("result"), "\"é\"")
}
