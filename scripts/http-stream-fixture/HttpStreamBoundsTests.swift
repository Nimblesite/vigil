// [UI-EFFECTS-HTTP-BOUNDS]: disposable loopback TLS only, never device data.
import XCTest
@testable import OspreyNative

// Pins only the disposable loopback server's exact certificate. Production
// HttpAdapter uses its own unchanged system trust delegate.
final class FixtureTrust: NSObject, URLSessionTaskDelegate {
    func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        NoRedirects().urlSession(session, task: task, willPerformHTTPRedirection: response, newRequest: request, completionHandler: completionHandler)
    }
    func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        urlSession(session, didReceive: challenge, completionHandler: completionHandler)
    }
    func urlSession(_ session: URLSession, didReceive challenge: URLAuthenticationChallenge, completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        guard challenge.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust else { completionHandler(.performDefaultHandling, nil); return }
        guard challenge.protectionSpace.host == "127.0.0.1", let trust = challenge.protectionSpace.serverTrust,
              let path = ProcessInfo.processInfo.environment["VIGIL_FIXTURE_CERT"], let expected = try? Data(contentsOf: URL(fileURLWithPath: path)),
              let chain = SecTrustCopyCertificateChain(trust) as? [SecCertificate], let leaf = chain.first,
              SecCertificateCopyData(leaf) as Data == expected else { print("FIXTURE_CERTIFICATE_REJECTED"); completionHandler(.cancelAuthenticationChallenge, nil); return }
        SecTrustSetAnchorCertificates(trust, [leaf] as CFArray)
        SecTrustSetAnchorCertificatesOnly(trust, true)
        guard SecTrustEvaluateWithError(trust, nil) else { print("FIXTURE_TRUST_EVALUATION_FAILED"); completionHandler(.cancelAuthenticationChallenge, nil); return }
        print("FIXTURE_CERTIFICATE_PIN_MATCHED")
        completionHandler(.useCredential, URLCredential(trust: trust))
    }
}

final class HttpStreamBoundsTests: XCTestCase {
    private func transport() -> URLSession { URLSession(configuration: .ephemeral, delegate: FixtureTrust(), delegateQueue: nil) }
    private func request(_ path: String) -> Request {
        httpFixtureRequest(ProcessInfo.processInfo.environment["VIGIL_FIXTURE_URL"] ?? "", path,
            limit: path == "/trickle" ? 64 : 4, timeout: path == "/trickle" ? 150 : 10000)
    }
    func testOversizedStreamFailsBeforeServerFinishesWithoutReplacingEvidence() async {
        let session = transport()
        defer { session.invalidateAndCancel() }
        await assertHttpRejected(self, request("/oversized"), session: session, expected: .tooLarge(5, 4))
    }
    func testExactLimitPublishesCompleteResponseAndStatus() async throws {
        let session = transport()
        defer { session.invalidateAndCancel() }
        try await assertHttpExact(request("/exact"), session: session)
    }
    func testTrickleCannotResetTheTotalResourceDeadline() async {
        let session = transport()
        defer { session.invalidateAndCancel() }
        await assertHttpRejected(self, request("/trickle"), session: session, expected: .timedOut(150))
    }
    func testInvalidUtf8IsRejectedWithoutReplacingEvidence() async {
        let session = transport()
        defer { session.invalidateAndCancel() }
        await assertHttpRejected(self, request("/invalid-utf8"), session: session, expected: .invalidArgument("Not UTF-8 text"))
    }
    func testValidMultibyteUtf8IsPublishedWithoutAlteration() async throws {
        let session = transport()
        defer { session.invalidateAndCancel() }
        try await assertHttpUnicode(request("/unicode"), session: session)
    }
    func testStreamingKeepsTheRedirectResponseWithoutFollowingIt() async throws {
        let session = transport()
        defer { session.invalidateAndCancel() }
        let slices = SliceStore()
        let result = try await HttpAdapter(session: session).perform(request("/redirect"), slices: slices)
        XCTAssertEqual(result.object?["status"], 302)
        XCTAssertEqual(slices.text("result"), "")
    }
}
