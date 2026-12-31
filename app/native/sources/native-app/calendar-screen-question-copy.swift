// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Question Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The words of the questions before a write, and of what the page says after one.

enum CalendarQuestionCopy {
    static let cancel = "Cancel"
    static let proceed = "Continue"
    static let delete = "Delete"
    static let thisEvent = "This event"
    static let following = "This and following events"
    static let allEvents = "All events"
    static let saveWithoutMail = "Save without mail"
    static let noMail = "No mail is sent."
    static let sendInvite = "Send invite"
    static let sendUpdate = "Send update"
    static let answerWithoutMail = "Answer without mail"
    static let sendAnswer = "Send answer"
    static let deleteWithoutMail = "Delete without mail"
    static let deleteAndMail = "Delete and send mail"
    static let changeSeries = "Change a repeating event"
    static let deleteSeries = "Delete a repeating event"
    static let answerSeries = "Answer a repeating event"
    static let fileSeries = "File a repeating event"
    static let answerTitle = "Send your answer?"
    static let noQuietWayBack = "There is no quiet way back."
    static let seriesMoves = "Only the whole series can move to another calendar."
    static let privateSeries = "This changes every event of the series."
    static let changedOneByOne = "Events of the series that were changed by themselves send their own mail."
    static let undoTitle = "Undo and mail your guests?"
    static let undoSend = "Undo and send mail"
    static let undoNewTitle = "Make the event again?"
    static let undoNew = "Make new event"
    static let saved = "Event saved."
    static let added = "Event added."
    static let deleted = "Event deleted."
    static let answered = "Answer saved."
    static let undone = "Change undone."
    static let undo = "Undo"
    static let tryAgain = "Try again"
    static let notSaved = "The change was not saved."
    static let notUndone = "The change was not undone."
    static let changedWhileAsked = "This event changed while you were deciding. Nothing was saved."
    static let noCalendar = "No calendar takes this event."
    static let discardTitle = "Discard this event?"
    static let keepEditing = "Keep editing"
    static let discard = "Discard"
    static let mayAlreadyBeInCalendar = "It may already be in your calendar."

    static func invitations(_ count: Int) -> String { "Send invitations to \(guests(count))?" }
    static func update(_ count: Int) -> String { "Send the update to \(guests(count))?" }
    static func tellDelete(_ count: Int) -> String { "Delete and tell \(guests(count))?" }
    static func deleteTitle(_ title: String) -> String { "Delete \(title)?" }
    static func deleteMessage(_ calendar: String) -> String { "It is removed from \(calendar)." }
    static func repeats(_ title: String, _ words: String) -> String {
        "\(title) repeats \(words.prefix(1).lowercased() + words.dropFirst())."
    }
    static func repeatsPlain(_ title: String) -> String { "\(title) is a repeating event." }
    static func moves(_ title: String, _ when: String) -> String { "\(title) moves to \(when)." }
    static func changes(_ title: String) -> String { "\(title) changes." }
    static func starts(_ title: String, _ when: String) -> String { "\(title), \(when)." }
    static func goes(_ title: String) -> String { "\(title) is removed from your calendar." }
    static func answers(_ title: String, _ answer: String) -> String { "\(answer) to \(title)." }

    static func invited(_ names: [String]) -> String {
        switch names.count {
        case 0: return ""
        case 1: return "\(names[0]) is invited."
        case 2: return "\(names[0]) and \(names[1]) are invited."
        case 3: return "\(names[0]), \(names[1]) and \(names[2]) are invited."
        default: return "\(names[0]), \(names[1]) and \(names.count - 2) others are invited."
        }
    }

    static func told(_ names: [String]) -> String {
        switch names.count {
        case 0: return ""
        case 1: return "\(names[0]) will be told."
        case 2: return "\(names[0]) and \(names[1]) will be told."
        case 3: return "\(names[0]), \(names[1]) and \(names[2]) will be told."
        default: return "\(names[0]), \(names[1]) and \(names.count - 2) others will be told."
        }
    }

    private static func guests(_ count: Int) -> String { count == 1 ? "1 guest" : "\(count) guests" }
}

extension CalendarQuestion {
    /// The card a drop of a draft that holds work asks, once: Keep editing stands first and
    /// Return takes it, and Discard is the destructive answer.
    static var discardDraft: CalendarQuestion {
        CalendarQuestion(
            title: CalendarQuestionCopy.discardTitle,
            choices: [
                .init(answer: .cancel, title: CalendarQuestionCopy.keepEditing, role: .cancel, isDefault: true),
                .init(answer: .delete, title: CalendarQuestionCopy.discard, role: .destructive),
            ])
    }
}
