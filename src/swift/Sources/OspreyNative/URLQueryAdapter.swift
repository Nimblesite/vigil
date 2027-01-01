import Foundation
#if os(macOS)
import AppKit
#endif

// [UI-EFFECTS-URL-QUERY]: encode one opaque query value without shell evaluation.
// The core owns destination, disclosure and text; this adapter only opens URLs.
public struct URLQueryAdapter: CapabilityAdapter {
    public let kinds = ["host-call"]
    public init() {}

    public func perform(_ request: Request, slices: SliceStore) async throws -> JSONValue {
        guard try request.text("namespace") == "macos.navigation",
              try request.text("operation") == "open-url-query" else {
            throw CapabilityError.notAllowed("Unsupported host operation")
        }
        let url = try Self.destination(request)
        try Task.checkCancellation()
        guard let application = request.members["arguments"]?.object?["application"]?.string, !application.isEmpty else {
            throw CapabilityError.invalidArgument("An expected application identifier is required")
        }
        #if os(macOS)
        let handler = try await registeredHandler(url, application: application)
        let result = try await Launch(executable: "/usr/bin/open", arguments: ["-a", handler.path, url.absoluteString], timeout: request.number("timeout"), limit: request.number("limit")).run()
        guard result.status == 0 else { throw CapabilityError.platform("The application did not accept the link") }
        return .object(["opened": true])
        #else
        throw CapabilityError.platform("Desktop URL handoff requires macOS")
        #endif
    }

    static func destination(_ request: Request) throws -> URL {
        guard let arguments = request.members["arguments"]?.object,
              let base = arguments["base"]?.string, let name = arguments["parameter"]?.string,
              let text = arguments["text"]?.string, !name.isEmpty, name.utf8.count <= 64,
              !text.isEmpty, text.count <= 5000, text.utf8.count <= 20000,
              var parts = URLComponents(string: base), parts.scheme != nil, parts.host != nil,
              parts.query == nil, parts.fragment == nil, parts.user == nil, parts.password == nil else {
            throw CapabilityError.invalidArgument("Invalid URL query handoff")
        }
        parts.queryItems = [URLQueryItem(name: name, value: text)]
        parts.percentEncodedQuery = parts.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        guard let url = parts.url else { throw CapabilityError.invalidArgument("Invalid destination URL") }
        return url
    }

    @MainActor
    private func registeredHandler(_ url: URL, application: String) throws -> URL {
        #if os(macOS)
        guard let handler = NSWorkspace.shared.urlForApplication(toOpen: url) else {
            throw CapabilityError.platform("No installed application handles \(url.scheme ?? "this URL") links")
        }
        guard Bundle(url: handler)?.bundleIdentifier == application else {
            throw CapabilityError.notAllowed("The registered handler does not match the selected application")
        }
        try Task.checkCancellation()
        return handler
        #else
        throw CapabilityError.platform("Desktop URL handoff requires macOS")
        #endif
    }
}
