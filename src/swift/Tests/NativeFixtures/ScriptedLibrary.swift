import Foundation
@testable import OspreyNative

/// A scripted library: records every call and answers with the next envelope.
@MainActor
final class ScriptedLibrary {
    static var calls: [(state: String, event: String)] = []
    static var answers: [String] = []
    static var observed: (() -> Void)?

    static func reset(_ script: [String]) {
        calls = []
        answers = script
        observed = nil
    }

    static let entry = LibraryEntry(
        main: { 0 },
        start: { _ in ScriptedLibrary.next() },
        dispatch: { state, event in
            guard let state, let event else { return nil }
            ScriptedLibrary.calls.append((String(cString: state), String(cString: event)))
            ScriptedLibrary.observed?()
            return ScriptedLibrary.next()
        }
    )

    private static func next() -> UnsafePointer<CChar>? {
        guard !answers.isEmpty else { return nil }
        return UnsafePointer(strdup(answers.removeFirst()))
    }
}

