// ───────────────────────────────────────────────────────────────
// MODULE: Terminal Drop Text
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

/// What a drag or an insert puts into the shell: the meeting number, or its title as one quoted word.
enum TerminalInsertChoice: Equatable, Sendable {
    case number
    case title
}

/// The one rule that turns a meeting into text a shell can only read as words. A title is sanitized
/// before it is quoted, and no text the rule makes ends with a newline, so nothing inserted here can
/// run a command by itself. The person presses Return when they mean it.
enum TerminalDropText {
    /// The control characters a title may not carry into a shell: the C0 range, DEL and the C1 range.
    /// A newline or escape inside a title would press keys the person never pressed.
    static func isControlScalar(_ scalar: UnicodeScalar) -> Bool {
        scalar.value < 0x20 || (0x7F...0x9F).contains(scalar.value)
    }

    /// Every control character becomes a space, so the word count of the title never changes.
    static func sanitized(_ title: String) -> String {
        var scalars = String.UnicodeScalarView()
        for scalar in title.unicodeScalars {
            scalars.append(isControlScalar(scalar) ? " " : scalar)
        }
        return String(scalars)
    }

    /// The meeting number in digits only. The "#" the list draws starts a comment in some shells, so
    /// it never travels with the number.
    static func numberText(id: Int64) -> String {
        String(String(id).filter { $0.isNumber })
    }

    /// The title between single quotes, with each single quote inside closed, escaped and reopened.
    /// Everything else stays as written inside the quotes, where zsh, bash and sh read it back as
    /// exactly the title. An empty title becomes two single quotes.
    static func quotedTitle(_ title: String) -> String {
        "'" + sanitized(title).replacingOccurrences(of: "'", with: "'\\''") + "'"
    }

    /// The text one choice of one meeting inserts.
    static func text(for choice: TerminalInsertChoice, id: Int64, title: String,
                     sharing: MeetingSharingState = .open) -> String {
        let named = switch choice {
        case .number: numberText(id: id)
        case .title: quotedTitle(title)
        }
        // The terminal's AI reads the rule with the meeting it was handed.
        return MeetingSharingNote(sharing).map { named + " [\(MeetingSharing.label): \($0.rule)]" } ?? named
    }

    /// The bytes to send, inside bracketed paste when the program in the terminal asked for it.
    /// The paste brackets are the only control bytes a send can hold, and only when the program
    /// turned them on, so the program reads the words as pasted text rather than as keys.
    static func insertionBytes(for choice: TerminalInsertChoice, id: Int64, title: String, bracketedPaste: Bool,
                               sharing: MeetingSharingState = .open) -> [UInt8] {
        let text = text(for: choice, id: id, title: title, sharing: sharing)
        var bytes: [UInt8] = []
        if bracketedPaste {
            bytes.append(contentsOf: [0x1B, 0x5B, 0x32, 0x30, 0x30, 0x7E])
        }
        bytes.append(contentsOf: text.utf8)
        if bracketedPaste {
            bytes.append(contentsOf: [0x1B, 0x5B, 0x32, 0x30, 0x31, 0x7E])
        }
        return bytes
    }
}
