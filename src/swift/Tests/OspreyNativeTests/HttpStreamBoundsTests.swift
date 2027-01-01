// [UI-EFFECTS-HTTP-BOUNDS]: no real network or device data.
import XCTest
@testable import OspreyNative

// [UI-EFFECTS-HTTP-BOUNDS]: synthetic streams; no DNS, TLS or device data.
final class HttpStreamFixture: URLProtocol {
    override class func canInit(with request: URLRequest) -> Bool { request.url?.host == "vigil-http-fixture.invalid" }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func startLoading() {
        guard let url = request.url, let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1", headerFields: ["Content-Type": "application/json"]) else { return }
        let path = url.lastPathComponent
        let finished = ["exact", "invalid-utf8", "unicode"].contains(path)
        let body = path == "invalid-utf8" ? Data([0x22, 0xff, 0x22]) : path == "unicode" ? Data([0x22, 0xc3, 0xa9, 0x22]) : Data(repeating: 65, count: path == "exact" ? 4 : 5)
        print("CONTROLLED_HTTP_STREAM_STARTED")
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        client?.urlProtocol(self, didLoad: body)
        if finished { client?.urlProtocolDidFinishLoading(self) }
    }
    override func stopLoading() {}
}

final class HttpStreamBoundsTests: XCTestCase {
    func testDefaultTransportHasNoCookieStorageOrDiskCacheAndDeclinesRedirects() {
        let configuration = HttpAdapter.session.configuration
        XCTAssertNil(configuration.httpCookieStorage)
        XCTAssertNil(configuration.urlCache)
        XCTAssertFalse(configuration.httpShouldSetCookies)
        XCTAssertTrue(HttpAdapter.session.delegate is NoRedirects)
    }
    func testOversizedStreamFailsBeforeServerFinishesWithoutReplacingEvidence() async {
        let session = httpFixtureTransport(HttpStreamFixture.self)
        defer { session.invalidateAndCancel() }
        await assertHttpRejected(self, httpFixtureRequest("https://vigil-http-fixture.invalid/", "oversized"), session: session, expected: .tooLarge(5, 4))
    }
    func testExactLimitPublishesCompleteResponseAndStatus() async throws {
        let session = httpFixtureTransport(HttpStreamFixture.self)
        defer { session.invalidateAndCancel() }
        try await assertHttpExact(httpFixtureRequest("https://vigil-http-fixture.invalid/", "exact"), session: session)
    }
    func testInvalidUtf8IsRejectedWithoutReplacingEvidence() async {
        let session = httpFixtureTransport(HttpStreamFixture.self)
        defer { session.invalidateAndCancel() }
        await assertHttpRejected(self, httpFixtureRequest("https://vigil-http-fixture.invalid/", "invalid-utf8"), session: session, expected: .invalidArgument("Not UTF-8 text"))
    }
    func testValidMultibyteUtf8IsPublishedWithoutAlteration() async throws {
        let session = httpFixtureTransport(HttpStreamFixture.self)
        defer { session.invalidateAndCancel() }
        try await assertHttpUnicode(httpFixtureRequest("https://vigil-http-fixture.invalid/", "unicode"), session: session)
    }
}
