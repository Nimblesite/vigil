import XCTest
@testable import OspreyNative

// [UI-EFFECTS-HTTP-HEADERS] Synthetic transport receipts; no DNS or device data.
final class HeaderReceiptFixture: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { request.url?.host == "vigil-headers.invalid" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        guard let url = request.url else { return }
        let path = url.lastPathComponent
        let headers = Self.headers(path)
        guard let response = HTTPURLResponse(url: url, statusCode: path == "paged" ? 429 : 200, httpVersion: "HTTP/1.1", headerFields: headers) else { return }
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: Data("[]".utf8))
        client?.urlProtocolDidFinishLoading(self)
    }
    private static func headers(_ path: String) -> [String: String] {
        switch path {
        case "paged": return ["Link": "<https://api.github.com/advisories?after=fixture>; rel=\"next\"", "Retry-After": "120"]
        case "large": return ["X-Fixture": String(repeating: "x", count: 16385)]
        case "many", "hundred": return Dictionary(uniqueKeysWithValues: (0..<(path == "many" ? 101 : 100)).map { ("X-\($0)", "v") })
        case "ascii-exact", "ascii-over": return ["X": String(repeating: "x", count: path == "ascii-exact" ? 16383 : 16384)]
        case "unicode-exact": return ["X": String(repeating: "é", count: 8191) + "a"]
        case "unicode-over": return ["X": String(repeating: "é", count: 8192)]
        default: return [:]
        }
    }
    override func stopLoading() {}
}

final class HttpHeaderReceiptTests: XCTestCase {
    private func request(_ path: String) -> Request {
        httpFixtureRequest("https://vigil-headers.invalid/", path, limit: 100, timeout: 1000)
    }
    func testResponseRetainsPaginationAndRetryEvidenceWithBodyAndStatus() async throws {
        let session = httpFixtureTransport(HeaderReceiptFixture.self)
        defer { session.invalidateAndCancel() }
        let slices = SliceStore()
        let result = try await HttpAdapter(session: session).perform(request("paged"), slices: slices)
        XCTAssertEqual(result.object?["status"], 429)
        XCTAssertEqual(slices.text("result"), "[]")
        let entries = result.object?["headers"]?.array ?? []
        let header = { (name: String) in entries.first { $0.object?["name"]?.string?.lowercased() == name }?.object?["value"]?.string }
        XCTAssertEqual(header("link"), "<https://api.github.com/advisories?after=fixture>; rel=\"next\"")
        XCTAssertEqual(header("retry-after"), "120")
    }
    func testNoResponseHeadersRemainExplicitlyEmpty() async throws {
        let session = httpFixtureTransport(HeaderReceiptFixture.self)
        defer { session.invalidateAndCancel() }
        let slices = SliceStore()
        let result = try await HttpAdapter(session: session).perform(request("empty"), slices: slices)
        XCTAssertEqual(result.object?["status"], 200)
        XCTAssertEqual(result.object?["headers"], .array([]))
        XCTAssertEqual(slices.text("result"), "[]")
    }
    private func rejected(_ path: String, bytes: Int? = nil) async {
        let session = httpFixtureTransport(HeaderReceiptFixture.self)
        defer { session.invalidateAndCancel() }
        let slices = SliceStore()
        slices.write("result", "previous evidence")
        do {
            _ = try await HttpAdapter(session: session).perform(request(path), slices: slices)
            XCTFail("Oversized response metadata was accepted")
        } catch {
            guard case .tooLarge(let actual, let limit) = error as? CapabilityError else { return XCTFail("Expected bounded-metadata error, received \(error)") }
            if let bytes { XCTAssertEqual(actual, bytes); XCTAssertEqual(limit, 16384) }
        }
        XCTAssertEqual(slices.text("result"), "previous evidence")
    }
    func testOversizedResponseHeadersDoNotPublishTheBody() async { await rejected("large") }
    func testExcessiveResponseHeaderCountDoesNotPublishTheBody() async { await rejected("many") }
}

// The limit counts platform-returned header names plus values in UTF-8, not wire framing.
extension HttpHeaderReceiptTests {
    private func accepted(_ path: String, count: Int, bytes: Int? = nil) async throws {
        let session = httpFixtureTransport(HeaderReceiptFixture.self)
        defer { session.invalidateAndCancel() }
        let slices = SliceStore()
        let result = try await HttpAdapter(session: session).perform(request(path), slices: slices)
        let entries = try XCTUnwrap(result.object?["headers"]?.array)
        XCTAssertEqual(result.object?["status"], 200)
        XCTAssertEqual(entries.count, count)
        XCTAssertEqual(slices.text("result"), "[]")
        let total = entries.reduce(0) { $0 + ($1.object?["name"]?.string?.utf8.count ?? 0) + ($1.object?["value"]?.string?.utf8.count ?? 0) }
        if let bytes { XCTAssertEqual(total, bytes) }
    }
    func testExactlyOneHundredHeaderFieldsRemainAccepted() async throws { try await accepted("hundred", count: 100) }
    func testExactly16384AsciiNameValueBytesRemainAccepted() async throws { try await accepted("ascii-exact", count: 1, bytes: 16384) }
    func testExactly16384MultibyteNameValueBytesRemainAccepted() async throws { try await accepted("unicode-exact", count: 1, bytes: 16384) }
    func testOneByteOverAsciiAndMultibyteLimitsPreservesPriorBody() async {
        await rejected("ascii-over", bytes: 16385)
        await rejected("unicode-over", bytes: 16385)
    }
}
