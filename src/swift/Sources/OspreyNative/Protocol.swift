import Foundation

// Implements [UI-PROTOCOL] and [UI-COMPONENTS]: the envelope and the typed
// node tree Osprey returns. Unknown kinds, roles and tones are decoding
// errors, never a drawn fallback. Nothing here knows what a node means.

public enum ProtocolError: Error, Equatable {
    case unknownKind(String)
    case unknownValue(String, String)
    case unsupportedVersion(Int)
    case missingMember(String, String)
}

public enum TextRole: String, Decodable, Sendable { case display, large, title, heading, lead, headline, body, callout, caption, eyebrow, mono }
public enum Tone: String, Decodable, Sendable { case primary, secondary, accent, good, caution, danger }
public enum ButtonRole: String, Decodable, Sendable { case prominent, plain, destructive }
public enum Axis: String, Decodable, Sendable { case vertical, horizontal }
public enum Side: String, Decodable, Sendable { case leading, trailing }
public enum Commit: String, Decodable, Sendable { case edit, submit }

extension Commit {
    /// An edit commit sends each change that differs from the committed value.
    public func edited(_ next: String, from value: String) -> Bool { self == .edit && next != value }

    /// A submit commit sends only on submission, and only a change.
    public func submitted(_ draft: String, from value: String) -> Bool { self == .submit && draft != value }
}

public struct Choice: Decodable, Sendable, Equatable {
    public let key: String
    public let label: String
}

public struct TabEntry: Decodable, Sendable, Equatable {
    public let key: String
    public let label: String
    public let symbol: String
    public let child: Node
}

public struct RowEntry: Decodable, Sendable, Equatable {
    public let key: String
    public let symbol: String
    public let group: String
    public let child: Node
}

/// A control's binding: the depth-first ordinal the framework issued for it.
public typealias Ordinal = Int

/// An aside's splitter ([UI-COMPONENTS-SPLITTER]): the column's width in points, the limits Osprey keeps it
/// within, the least width the pane beside it keeps, and the ordinal that receives a dragged width.
public struct Splitter: Equatable, Sendable {
    public let width: Int
    public let least: Int
    public let most: Int
    public let keep: Int
    public let event: Ordinal
}

public indirect enum Node: Sendable, Equatable {
    case text(String, TextRole, Tone)
    case evidence(label: String, value: String)
    case badge(label: String, symbol: String, tone: Tone)
    case label(String, symbol: String)
    case icon(String)
    case link(label: String, url: URL)
    case spacer
    case divider
    case segments([Tone], label: String)
    case empty(symbol: String, title: String, detail: String)
    case progress(label: String, detail: String)
    case swatch(name: String, light: String, dark: String)
    case slot(String)
    case brand
    case button(label: String, symbol: String, role: ButtonRole, enabled: Bool, event: Ordinal)
    case field(label: String, value: String, prompt: String, secure: Bool, multiline: Bool, commit: Commit, event: Ordinal)
    case toggle(label: String, on: Bool, event: Ordinal)
    case picker(label: String, choices: [Choice], selected: String, event: Ordinal)
    case alert(title: String, message: String, visible: Bool, event: Ordinal)
    case disclosure(title: String, expanded: Bool, event: Ordinal, [Node])
    case stack(Axis, [Node])
    case section(title: String, footer: String, [Node])
    case screen(title: String, subtitle: String, toolbar: [Node], [Node])
    case split([Node])
    case layer([Node])
    case aside(pane: Node, side: Side, aside: Node, splitter: Splitter)
    case tabs([TabEntry], selected: String, event: Ordinal)
    case rows([RowEntry], selected: String, event: Ordinal)
}

extension Node: Decodable {
    private enum Key: String, CodingKey {
        case kind, text, role, tone, label, value, symbol, tones, title, detail, name, light, dark, key, enabled, event
        case prompt, secure, multiline, commit, on, choices, selected, message, visible, axis, footer, children, subtitle, toolbar, tabs, rows, expanded
        case side, pane, aside, url, width, least, most, keep, source
    }

    public init(from decoder: Decoder) throws {
        let box = try decoder.container(keyedBy: Key.self)
        let kind = try box.decode(String.self, forKey: .kind)
        switch kind {
        case "text", "evidence", "pair", "badge", "segments", "empty", "progress", "swatch", "slot", "brand", "image", "label", "icon", "link", "spacer", "divider": self = try Node.leaf(kind, box)
        case "button", "field", "toggle", "picker", "alert", "disclosure", "tabs", "rows": self = try Node.control(kind, box)
        case "stack": self = .stack(try box.decode(Axis.self, forKey: .axis), try box.decode([Node].self, forKey: .children))
        case "section": self = .section(title: try box.decode(String.self, forKey: .title), footer: try box.decode(String.self, forKey: .footer), try box.decode([Node].self, forKey: .children))
        case "screen": self = .screen(title: try box.decode(String.self, forKey: .title), subtitle: try box.decode(String.self, forKey: .subtitle), toolbar: try box.decode([Node].self, forKey: .toolbar), try box.decode([Node].self, forKey: .children))
        case "split": self = .split(try box.decode([Node].self, forKey: .children))
        case "layer": self = .layer(try box.decode([Node].self, forKey: .children))
        case "aside": self = .aside(pane: try box.decode(Node.self, forKey: .pane), side: try box.decode(Side.self, forKey: .side), aside: try box.decode(Node.self, forKey: .aside), splitter: try Node.splitter(box))
        default: throw ProtocolError.unknownKind(kind)
        }
    }

    private static func leaf(_ kind: String, _ box: KeyedDecodingContainer<Key>) throws -> Node {
        switch kind {
        case "text": return .text(try box.decode(String.self, forKey: .text), try box.decode(TextRole.self, forKey: .role), try box.decode(Tone.self, forKey: .tone))
        case "evidence", "pair": return .evidence(label: try box.decode(String.self, forKey: .label), value: try box.decode(String.self, forKey: .value))
        case "badge": return .badge(label: try box.decode(String.self, forKey: .label), symbol: try box.decode(String.self, forKey: .symbol), tone: try box.decode(Tone.self, forKey: .tone))
        case "segments": return .segments(try box.decode([Tone].self, forKey: .tones), label: try box.decode(String.self, forKey: .label))
        case "empty": return .empty(symbol: try box.decode(String.self, forKey: .symbol), title: try box.decode(String.self, forKey: .title), detail: try box.decode(String.self, forKey: .detail))
        case "progress": return .progress(label: try box.decode(String.self, forKey: .label), detail: try box.decode(String.self, forKey: .detail))
        case "swatch": return .swatch(name: try box.decode(String.self, forKey: .name), light: try box.decode(String.self, forKey: .light), dark: try box.decode(String.self, forKey: .dark))
        case "slot": return .slot(try box.decode(String.self, forKey: .key))
        case "brand": return .brand
        case "image":
            let source = try box.decode(String.self, forKey: .source)
            guard source == "brand" else { throw ProtocolError.unknownValue("image", source) }
            return .brand
        case "label": return .label(try box.decode(String.self, forKey: .label), symbol: try box.decode(String.self, forKey: .symbol))
        case "icon": return .icon(try box.decode(String.self, forKey: .symbol))
        case "link": return .link(label: try box.decode(String.self, forKey: .label), url: try secure(try box.decode(String.self, forKey: .url)))
        case "spacer": return .spacer
        case "divider": return .divider
        default: throw ProtocolError.unknownKind(kind)
        }
    }

    /// Only a secure web page with a host: a link must not open a local file, another app or a settings pane.
    private static func secure(_ address: String) throws -> URL {
        guard let url = URL(string: address), url.scheme == "https", url.host?.isEmpty == false else { throw ProtocolError.unknownValue("link", address) }
        return url
    }

    private static func splitter(_ box: KeyedDecodingContainer<Key>) throws -> Splitter {
        Splitter(width: try box.decode(Int.self, forKey: .width), least: try box.decode(Int.self, forKey: .least), most: try box.decode(Int.self, forKey: .most), keep: try box.decode(Int.self, forKey: .keep), event: try box.decode(Int.self, forKey: .event))
    }

    private static func control(_ kind: String, _ box: KeyedDecodingContainer<Key>) throws -> Node {
        let event = try box.decode(Int.self, forKey: .event)
        switch kind {
        case "button": return .button(label: try box.decode(String.self, forKey: .label), symbol: try box.decode(String.self, forKey: .symbol), role: try box.decode(ButtonRole.self, forKey: .role), enabled: try box.decode(Bool.self, forKey: .enabled), event: event)
        case "field": return .field(label: try box.decode(String.self, forKey: .label), value: try box.decode(String.self, forKey: .value), prompt: try box.decode(String.self, forKey: .prompt), secure: try box.decode(Bool.self, forKey: .secure), multiline: try box.decode(Bool.self, forKey: .multiline), commit: try box.decode(Commit.self, forKey: .commit), event: event)
        case "toggle": return .toggle(label: try box.decode(String.self, forKey: .label), on: try box.decode(Bool.self, forKey: .on), event: event)
        case "picker": return .picker(label: try box.decode(String.self, forKey: .label), choices: try box.decode([Choice].self, forKey: .choices), selected: try box.decode(String.self, forKey: .selected), event: event)
        case "alert": return .alert(title: try box.decode(String.self, forKey: .title), message: try box.decode(String.self, forKey: .message), visible: try box.decode(Bool.self, forKey: .visible), event: event)
        case "disclosure": return .disclosure(title: try box.decode(String.self, forKey: .title), expanded: try box.decode(Bool.self, forKey: .expanded), event: event, try box.decode([Node].self, forKey: .children))
        case "tabs": return .tabs(try box.decode([TabEntry].self, forKey: .tabs), selected: try box.decode(String.self, forKey: .selected), event: event)
        default: return .rows(try box.decode([RowEntry].self, forKey: .rows), selected: try box.decode(String.self, forKey: .selected), event: event)
        }
    }
}

public struct Patch: Decodable, Sendable, Equatable {
    public let key: String
    public let revision: Int
    public let node: Node
}

public struct SliceText: Decodable, Sendable, Equatable {
    public let key: String
    public let text: String
}

public struct ThemeToken: Decodable, Sendable, Equatable {
    public let name: String
    public let light: String
    public let dark: String
}

public struct Theme: Decodable, Sendable, Equatable {
    public let tokens: [ThemeToken]
    public let spacing: [Int]
    public let feedback: Int
    public let settle: Int
}

/// A capability request as Osprey encoded it. Adapters read the members they need; the kind is exhaustive in `Capabilities`.
public struct Request: Sendable, Equatable {
    public let ticket: String
    public let kind: String
    public let members: [String: JSONValue]

    public func text(_ key: String) throws -> String {
        guard case let .string(value)? = members[key] else { throw ProtocolError.missingMember("string", key) }
        return value
    }

    public func number(_ key: String) throws -> Int {
        guard case let .number(value)? = members[key], value.isFinite, abs(value) < 9e15 else { throw ProtocolError.missingMember("number", key) }
        return Int(value)
    }

    public func flag(_ key: String) throws -> Bool {
        guard case let .bool(value)? = members[key] else { throw ProtocolError.missingMember("bool", key) }
        return value
    }

    public func texts(_ key: String) throws -> [String] {
        guard case let .array(items)? = members[key] else { throw ProtocolError.missingMember("array", key) }
        return try items.map { item in
            guard case let .string(value) = item else { throw ProtocolError.missingMember("string", key) }
            return value
        }
    }
}

extension Request: Decodable {
    public init(from decoder: Decoder) throws {
        let raw = try JSONValue(from: decoder)
        guard case let .object(members) = raw, let ticket = members["ticket"]?.string, let kind = members["kind"]?.string else {
            throw ProtocolError.unknownKind("request")
        }
        self.init(ticket: ticket, kind: kind, members: members)
    }
}

public struct Envelope: Decodable, Sendable {
    public static let version = 1
    public let version: Int
    public let state: String
    public let slices: [SliceText]
    public let patches: [Patch]
    public let removed: [String]
    public let requests: [Request]
    public let diagnostics: [String]
    public let theme: Theme?

    /// Decodes one library result; a protocol version this backend does not speak is refused.
    public static func decode(_ text: String) throws -> Envelope {
        let envelope = try JSONDecoder().decode(Envelope.self, from: Data(text.utf8))
        guard envelope.version == Envelope.version else { throw ProtocolError.unsupportedVersion(envelope.version) }
        return envelope
    }
}
