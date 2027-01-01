import XCTest
@testable import OspreyNative

// Implements [UI-PROTOCOL] and [UI-TESTING]: the decoder accepts exactly the
// framework's encoding and refuses what it does not know.
final class ProtocolTests: XCTestCase {
    private let envelope = """
    {"version":1,"state":"opaque","slices":[{"key":"section/apps","text":"{}"}],"patches":[{"key":"root","revision":2,"node":{"kind":"stack","axis":"vertical","children":[{"kind":"text","text":"Hello","role":"title","tone":"primary"},{"kind":"button","label":"Go","symbol":"play","role":"prominent","enabled":true,"event":0},{"kind":"rows","selected":"a","rows":[{"key":"a","symbol":"app","group":"Evidence","child":{"kind":"badge","label":"Available","symbol":"checkmark","tone":"good"}}],"event":1}]}}],"removed":["old"],"requests":[{"ticket":"load:1","kind":"store-read","name":"findings.json","limit":100,"slice":"saved/findings"}],"diagnostics":[],"theme":{"tokens":[{"name":"canvas","light":"#F5F5F0","dark":"#101715"}],"spacing":[4,8],"feedback":120,"settle":220}}
    """

    func testEnvelopeDecodesTypedNodesRequestsAndTheme() throws {
        let decoded = try Envelope.decode(envelope)
        XCTAssertEqual(decoded.state, "opaque")
        XCTAssertEqual(decoded.slices, [SliceText(key: "section/apps", text: "{}")])
        XCTAssertEqual(decoded.removed, ["old"])
        XCTAssertEqual(decoded.requests.first?.kind, "store-read")
        XCTAssertEqual(try decoded.requests.first?.text("name"), "findings.json")
        XCTAssertEqual(try decoded.requests.first?.number("limit"), 100)
        XCTAssertEqual(decoded.theme?.settle, 220)
        guard case let .stack(.vertical, children) = decoded.patches[0].node else { return XCTFail("root is a stack") }
        XCTAssertEqual(children[0], .text("Hello", .title, .primary))
        XCTAssertEqual(children[1], .button(label: "Go", symbol: "play", role: .prominent, enabled: true, event: 0))
        guard case let .rows(rows, "a", 1) = children[2] else { return XCTFail("rows carry their ordinal") }
        XCTAssertEqual(rows[0].child, .badge(label: "Available", symbol: "checkmark", tone: .good))
        XCTAssertEqual([rows[0].symbol, rows[0].group], ["app", "Evidence"])
    }

    func testAsideIconAndDividerDecode() throws {
        let json = """
        {"kind":"aside","side":"trailing","width":420,"least":260,"most":640,"keep":340,"event":3,"pane":{"kind":"empty","symbol":"tray","title":"None","detail":"D"},"aside":{"kind":"section","title":"Inspector","footer":"","children":[{"kind":"icon","symbol":"info"},{"kind":"divider"},{"kind":"text","text":"T","role":"callout","tone":"secondary"}]}}
        """
        let node = try JSONDecoder().decode(Node.self, from: Data(json.utf8))
        XCTAssertEqual(node, .aside(pane: .empty(symbol: "tray", title: "None", detail: "D"), side: .trailing, aside: .section(title: "Inspector", footer: "", [.icon("info"), .divider, .text("T", .callout, .secondary)]), splitter: Splitter(width: 420, least: 260, most: 640, keep: 340, event: 3)))
        XCTAssertThrowsError(try JSONDecoder().decode(Node.self, from: Data(json.replacingOccurrences(of: "trailing", with: "above").utf8)))
    }

    func testLayerDisclosureLabelAndSpacerDecode() throws {
        let json = """
        {"kind":"layer","children":[{"kind":"disclosure","title":"Limits","expanded":true,"event":0,"children":[{"kind":"label","label":"Scope","symbol":"info"},{"kind":"spacer"},{"kind":"pair","label":"Source","value":"NVD"},{"kind":"image","source":"brand","alt":"Vigil","width":0,"height":0},{"kind":"text","text":"T","role":"eyebrow","tone":"secondary"}]}]}
        """
        let node = try JSONDecoder().decode(Node.self, from: Data(json.utf8))
        XCTAssertEqual(node, .layer([.disclosure(title: "Limits", expanded: true, event: 0, [.label("Scope", symbol: "info"), .spacer, .evidence(label: "Source", value: "NVD"), .brand, .text("T", .eyebrow, .secondary)])]))
    }

    /// A link opens only a secure web page; any other address would hand the browser something Osprey did not mean.
    func testLinkDecodesAnHTTPSAddressAndRefusesAnyOther() throws {
        let json = #"{"kind":"link","label":"Apple guide","url":"https://support.apple.com/102445"}"#
        let node = try JSONDecoder().decode(Node.self, from: Data(json.utf8))
        XCTAssertEqual(node, .link(label: "Apple guide", url: try XCTUnwrap(URL(string: "https://support.apple.com/102445"))))
        for address in ["http://support.apple.com/102445", "file:///etc/hosts", "x-apple.systempreferences:", "https://", "not a url"] {
            XCTAssertThrowsError(try JSONDecoder().decode(Node.self, from: Data(json.replacingOccurrences(of: "https://support.apple.com/102445", with: address).utf8))) { error in
                XCTAssertEqual(error as? ProtocolError, .unknownValue("link", address), address)
            }
        }
    }

    func testUnknownKindToneAndVersionAreRefused() {
        XCTAssertThrowsError(try JSONDecoder().decode(Node.self, from: Data("{\"kind\":\"webview\"}".utf8)))
        XCTAssertThrowsError(try JSONDecoder().decode(Node.self, from: Data("{\"kind\":\"image\",\"source\":\"remote\",\"alt\":\"\",\"width\":0,\"height\":0}".utf8))) { error in
            XCTAssertEqual(error as? ProtocolError, .unknownValue("image", "remote"))
        }
        XCTAssertThrowsError(try JSONDecoder().decode(Node.self, from: Data("{\"kind\":\"text\",\"text\":\"x\",\"role\":\"body\",\"tone\":\"pink\"}".utf8)))
        XCTAssertThrowsError(try Envelope.decode(envelope.replacingOccurrences(of: "\"version\":1", with: "\"version\":2"))) { error in
            XCTAssertEqual(error as? ProtocolError, .unsupportedVersion(2))
        }
    }

    func testJSONValueRoundTripsAndQuotesThroughFoundation() {
        let value = JSONValue.object(["kind": "ui", "value": .string("a \"quoted\" line\nnext"), "n": 3, "ok": true, "none": .null])
        XCTAssertEqual(JSONValue.parse(value.text), value)
        XCTAssertEqual(JSONValue.quote("tab\t"), "\"tab\\t\"")
        XCTAssertEqual(JSONValue.parse("[1, 2.5, \"x\"]")?.array?.count, 3)
        XCTAssertNil(JSONValue.parse("{not json"))
    }
}
