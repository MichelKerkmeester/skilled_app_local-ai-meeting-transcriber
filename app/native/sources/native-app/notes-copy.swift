// ───────────────────────────────────────────────────────────────
// MODULE: Notes Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The visible words of the notes pages and their editor, grouped by the part that speaks them.
enum NotesCopy {
    /// The outline beside a finished meeting's notes and its proof pane.
    enum Outline {
        static let title = "In this note"
        static let openWholeTranscript = "Open the whole transcript"
        static let play = "Play"
        static let pause = "Pause"

        static func saidAt(_ timeLabel: String) -> String { "Said at \(timeLabel)" }

        static func playFrom(_ timeLabel: String) -> String { "Play from \(timeLabel)" }

        static func linesAround(_ timeLabel: String) -> String { "Lines said around \(timeLabel)" }

        static func turnLabel(speaker: String, time: String?, text: String) -> String {
            "\(speaker)\(time.map { ", \($0)" } ?? ""): \(text)"
        }
    }

    /// The writing skills and the suggestion card of the notes editor.
    enum Suggestions {
        static let improveWriting = "Improve writing"
        static let proofread = "Proofread"
        static let shorten = "Shorten"
        static let regenerateSummary = "Regenerate summary"
        static let onThisMac = "Ask · On this Mac"
        static let pending = "Writing a suggestion"
        static let failedTitle = "No suggestion this time"
        static let emptyReason = "The model gave no text back."
        static let stop = "Stop"
        static let discard = "Discard"
        static let stopWriting = "Stop writing this suggestion"
        static let closeAndKeep = "Close the suggestion and keep your text"
        static let tryAgain = "Try again"
        static let askAgain = "Ask for the suggestion again"
        static let accept = "Accept"
        static let acceptHelp = "Put the suggestion in place of your text"
        static let missingConnection = "Choose a model for meeting AI in Settings first."
        static let invalidEndpoint = "The address of the model in Settings is not right."
        static let lengthLimit = "The text is too long for this model."
        static let stoppedEarly = "The model stopped before the text was finished."
        static let refused = "The model service refused the request. Check its connection in Settings."
        static let offline = "This Mac is offline."
        static let timedOut = "The model took too long to answer."
        static let unreachable = "The model could not be reached. Your text did not change."

        static func provider(_ name: String) -> String { "Ask · \(name)" }

        static func cardLabel(skill: String, provider: String) -> String { "\(skill), \(provider)" }
    }

    /// The notes block editor, its menus and its action item rows.
    enum Editor {
        static let saved = "Saved on this Mac"
        static let saving = "Saving"
        static let meetingNotes = "Meeting notes"
        static let emptyHint = "Write a note, or type / for a list"
        static let addActionItem = "Add action item"
        static let markDone = "Mark as done"
        static let markNotDone = "Mark as not done"
        static let orderByOwner = "Group the action items by owner"
        static let orderInNote = "Show the action items in the order of the note"
        static let copiedBlockLink = "Copied a link to this block"
        static let turnInto = "Turn into"
        static let insertBelow = "Insert below"
        static let bullet = "•"
        static let unassigned = "Unassigned"
        static let edit = "Edit"
        static let actionItem = "Action item"
        static let dueDate = "Due date"
        static let removeDate = "Remove date"
        static let noMatchingTypes = "No matching types"
        static let noMatchingBlocks = "No matching blocks"
        static let searchBlocks = "Search blocks"
        static let searchBlockTypes = "Search block types"
        static let blockType = "Block type"
        static let textColor = "Text color"
        static let chooseWordsFirst = "Choose words first"
        static let formatting = "Formatting"
        static let searchFormatting = "Search formatting"
        static let applyLink = "Apply link"
        static let cancel = "Cancel"
        static let linkURL = "Link URL"
        static let linkPlaceholder = "Paste or type a link"
        static let owner = "Owner"
        static let searchPeople = "Search people"
        static let noMatchingPeople = "No matching people"
        static let today = "Today"
        static let tomorrow = "Tomorrow"
        static let nextWeek = "Next week"
        static let editInNote = "Edit in the note"

        static func assignTo(_ name: String) -> String { "Assign to \(name)" }

        static func position(_ number: Int) -> String { "Position \(number)" }

        static func addItemFor(_ name: String) -> String { "Add item for \(name)" }

        static func groupCount(name: String, count: Int) -> String { "\(name), \(count) items" }

        static func taskLabel(checked: Bool, text: String) -> String {
            "Task, \(checked ? "checked" : "unchecked"), \(text)"
        }
    }
}
