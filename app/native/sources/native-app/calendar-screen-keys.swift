// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Keys
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What each key of the new Calendar page does. The keys it shares with the present page keep
// that page's rules; this adds the page's own. Nothing here fires while a field is being typed in.
import Foundation

/// What a key asks of the new page.
enum CalendarScreenKeyAction: Equatable {
    case shared(CalendarPageKeyAction)
    case newEvent
    /// One press of the back or forward arrow of the head.
    case step(Int)
    /// A run of one to nine days.
    case days(Int)
    case search
    /// The list of every command with its key.
    case shortcuts
    case toggleColumn, togglePanel
    case delete
    /// The block before or after the chosen one.
    case chooseBlock(forward: Bool)
    /// The chosen event starts this much later.
    case move(minutes: Int, days: Int)
    /// The chosen event ends this much later.
    case lengthen(minutes: Int)
}

enum CalendarScreenKeyLogic {
    /// The step of a move or a change of length, as a drag snaps.
    static let snapMinutes = 15

    /// The marks the page takes beside letters and digits.
    static let typedSymbols: Set<String> = ["?", "/", "[", "]"]

    /// A letter, digit or mark typed while nothing holds the keyboard. The picker keeps its own
    /// keys while it stands open, so only T passes then.
    static func action(typedText: String, mode: CalendarScreenMode, pickerOpen: Bool) -> CalendarScreenKeyAction? {
        if let shared = CalendarPageKeyLogic.action(
            typedText: typedText, segment: mode.keySegment, pickerOpen: pickerOpen) {
            return .shared(shared)
        }
        guard !pickerOpen else { return nil }
        // N chooses the next block, and B or shift-N the one before.
        switch typedText {
        case "n": return .chooseBlock(forward: true)
        case "N", "b", "B": return .chooseBlock(forward: false)
        default: break
        }
        switch typedText.lowercased() {
        case "c": return .newEvent
        case "j": return .step(-1)
        case "k": return .step(1)
        case "/": return .search
        case "?": return .shortcuts
        case "[": return .toggleColumn
        case "]": return .togglePanel
        case let digit where digit.count == 1:
            return Int(digit).flatMap { (1...9).contains($0) ? .days($0) : nil }
        default: return nil
        }
    }

    static func action(
        command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus, mode: CalendarScreenMode,
        pickerOpen: Bool, paneOpen: Bool
    ) -> CalendarScreenKeyAction? {
        // A field keeps every key that edits text. Escape and the bar's own keys still answer.
        if focus != .none {
            switch command {
            case .escape: break
            case .shortcut(let shortcut) where shortcut == MeetingsBottomEdge.actionsShortcut
                || shortcut == MeetingsBottomEdge.askShortcut || shortcut == TranscriberShortcut("t", .command):
                break
            default: return nil
            }
        }
        if !pickerOpen {
            switch command {
            case .shortcut(let shortcut):
                if shortcut.key == .delete { return shortcut.modifiers.isEmpty || shortcut.modifiers == .command ? .delete : nil }
                if let own = arrow(shortcut) { return own }
            case .moveUp where mode != .month: return .chooseBlock(forward: false)
            case .moveDown where mode != .month: return .chooseBlock(forward: true)
            default: break
            }
        }
        return CalendarPageKeyLogic.action(
            command: command, segment: mode.keySegment, pickerOpen: pickerOpen, paneOpen: paneOpen)
            .map { .shared($0) }
    }

    /// Command and an arrow move the chosen event, and with Shift change where it ends.
    private static func arrow(_ shortcut: TranscriberShortcut) -> CalendarScreenKeyAction? {
        if shortcut.modifiers == .command {
            switch shortcut.key {
            case .upArrow: return .move(minutes: -snapMinutes, days: 0)
            case .downArrow: return .move(minutes: snapMinutes, days: 0)
            case .leftArrow: return .move(minutes: 0, days: -1)
            case .rightArrow: return .move(minutes: 0, days: 1)
            default: return nil
            }
        }
        if shortcut.modifiers == [.command, .shift] {
            switch shortcut.key {
            case .upArrow: return .lengthen(minutes: -snapMinutes)
            case .downArrow: return .lengthen(minutes: snapMinutes)
            default: return nil
            }
        }
        return nil
    }
}
