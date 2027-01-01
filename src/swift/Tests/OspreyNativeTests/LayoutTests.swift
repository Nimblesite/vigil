import SwiftUI
import XCTest
@testable import OspreyNative

#if os(macOS)
typealias HostingController = NSHostingController
#else
typealias HostingController = UIHostingController
#endif

// Implements [UI-HOST], [UI-COMPONENTS], [UI-TESTING] and [DESIGN-VERIFICATION]:
// a page never needs more room than its window, on the Mac and on iPhone. The
// Mac's disclosure measures what it reveals at zero width, so long paths without
// spaces wrapped one glyph per line; the detail column's minimum height then
// outgrew the window, which centred the whole workspace off-screen and left the
// window looking empty.
@MainActor
final class LayoutTests: XCTestCase {
    private let drawing = Drawing(region: "page", revision: 1) { _, _ in }
    private let window = CGSize(width: 1280, height: 800)

    /// Collection limits as an area reports them: long paths without spaces.
    private let limits = Array(repeating: "Invalid startup definition: /Users/someone/Library/LaunchAgents/com.example.agent.plist", count: 6).joined(separator: "; ")

    private let splitter = Splitter(width: 340, least: 260, most: 640, keep: 340, event: 9)

    private func cards(_ count: Int) -> Node {
        .rows((0..<count).map { RowEntry(key: "\($0)", symbol: "", group: "", child: .text("Entry \($0)", .headline, .primary)) }, selected: "", event: 0)
    }

    /// A page whose list and inspector fill the window beneath `heading`.
    private func page(_ heading: [Node]) -> PageView {
        let inspector = Node.section(title: "Observed evidence", footer: "", [.empty(symbol: "doc.text.magnifyingglass", title: "Inspect the evidence", detail: "Select an entry.")])
        return PageView(subtitle: "", children: heading + [.aside(pane: cards(40), side: .trailing, aside: inspector, splitter: splitter)], drawing: drawing)
    }

    private func coverage(expanded: Bool) -> Node {
        .section(title: "Collection coverage", footer: "", [.text("2 entries", .title, .primary), .disclosure(title: "Scope and collection limits", expanded: expanded, event: 1, [.text(limits, .caption, .secondary)])])
    }

    private func size(_ view: some View, proposing proposal: CGSize) -> CGSize {
        HostingController(rootView: view).sizeThatFits(in: proposal)
    }

    #if os(macOS)
    /// The content height of a window asked to be `window` high once it shows `panes` in a split view.
    private func hosted(_ panes: [Node]) -> CGFloat {
        let host = NSWindow(contentRect: CGRect(origin: .zero, size: window), styleMask: [.titled, .resizable], backing: .buffered, defer: false)
        host.isReleasedWhenClosed = false
        defer { host.close() }
        host.contentViewController = NSHostingController(rootView: SplitView(panes: panes, drawing: drawing))
        host.setContentSize(window)
        host.layoutIfNeeded()
        return host.contentLayoutRect.height
    }

    func testExpandedLimitsKeepTheWorkspaceInsideItsWindow() {
        let sidebar = Node.screen(title: "", subtitle: "", toolbar: [], [.text("vigil", .title, .primary), cards(16)])
        let empty = Node.screen(title: "Startup", subtitle: "", toolbar: [], [.text("Startup", .large, .primary)])
        let workspace = Node.screen(title: "Startup", subtitle: "", toolbar: [], page([coverage(expanded: true)]).children)
        XCTAssertEqual(hosted([sidebar, workspace]), hosted([sidebar, empty]), accuracy: 0.5, "content taller than its window is centred off-screen")
    }
    #endif

    func testHeadingTallerThanTheWindowScrollsTheWholePage() {
        let heading = (0..<80).map { Node.text("Heading line \($0)", .body, .primary) }
        XCTAssertEqual(size(page(heading), proposing: window).height, window.height, accuracy: 0.5)
    }

    /// On a scrolling page an aside's columns keep their natural heights, so an inspector's empty state sits at
    /// its top instead of centred down the length of the list beside it. Without a theme every token is clear,
    /// so the empty state's system-drawn symbol and text are the only ink.
    func testInspectorBesideALongListKeepsItsNaturalHeightOnAScrollingPage() throws {
        let inspector = Node.section(title: "", footer: "", [.empty(symbol: "doc.text.magnifyingglass", title: "Inspect the evidence", detail: "Select an entry.")])
        let aside = AsideView(pane: cards(30), side: .trailing, aside: inspector, splitter: splitter, drawing: drawing).frame(width: 900).fixedSize(horizontal: false, vertical: true)
        let image = try XCTUnwrap(ImageRenderer(content: aside).cgImage)
        XCTAssertGreaterThan(image.height, 1000, "the list beside the inspector is long")
        #if os(macOS)
        XCTAssertLessThan(try XCTUnwrap(firstInkedRow(image)), 400, "the empty state sits at the top of the inspector")
        #else
        XCTAssertGreaterThan(try XCTUnwrap(firstInkedRow(image)), 1000, "on a phone the inspector follows the list ([UI-COMPONENTS-SPLITTER])")
        #endif
    }

    private func firstInkedRow(_ image: CGImage) -> Int? {
        let width = image.width
        var pixels = [UInt8](repeating: 0, count: width * image.height * 4)
        let context = CGContext(data: &pixels, width: width, height: image.height, bitsPerComponent: 8, bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)
        context?.draw(image, in: CGRect(x: 0, y: 0, width: width, height: image.height))
        return (0..<image.height).first { row in (0..<width).contains { pixels[(row * width + $0) * 4 + 3] > 0 } }
    }

    /// [UI-COMPONENTS-SPLITTER] While a splitter is dragged the column follows it within the limits Osprey sent,
    /// and never so wide that the pane beside it falls below the width Osprey asked it to keep.
    func testADraggedSplitterPreviewsWithinTheLimitsOspreySent() {
        XCTAssertEqual(splitter.preview(from: 340, dragged: -100, side: .trailing, total: 1200), 440, "a trailing column widens as its splitter moves left")
        XCTAssertEqual(splitter.preview(from: 340, dragged: 60, side: .leading, total: 1200), 400, "a leading column widens as its splitter moves right")
        XCTAssertEqual(splitter.preview(from: 340, dragged: 500, side: .trailing, total: 1200), 260)
        XCTAssertEqual(splitter.preview(from: 340, dragged: -2000, side: .trailing, total: 1200), 640)
        XCTAssertEqual(splitter.preview(from: 340, dragged: -2000, side: .trailing, total: 800), 460, "the pane keeps its width")
        XCTAssertEqual(splitter.preview(from: 340, dragged: -2000, side: .trailing, total: 500), 260, "a narrow window keeps the column's least width")
    }

    func testPageThatFitsAsksForItsHeadingAndTheFillingShareOnly() {
        let heading = [Node.text("Startup", .large, .primary), coverage(expanded: true)]
        let ideal = size(page(heading).fixedSize(horizontal: false, vertical: true), proposing: window)
        XCTAssertLessThan(ideal.height, window.height, "the list's length must not decide whether the page fills")
        XCTAssertGreaterThan(ideal.height, Page.fill)
        XCTAssertEqual(size(page(heading), proposing: window), window)
    }
}
