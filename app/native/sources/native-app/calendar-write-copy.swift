// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Write Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The sentences of the Calendar page's writes, apart from the present page's copy.
import Foundation

extension CalendarCopy {
    enum Write {
        static let readOnly = "This calendar is view only."
        static let notYours = "Only the organizer can change this event."
        static let gone = "This event is no longer in the calendar."
        static let noGuests = "Guests of a Mac calendar event can only be changed in Calendar."
        static let noAnswer = "Answer this invitation in Calendar."
        static let noMeetingLink = "This calendar cannot make a meeting link."
        static let meetingLinkStays = "Outlook keeps the meeting link once it is added."
        static let outlookMails = "Outlook always mails your guests."
        static let mayMail = "Your guests may get mail."
        static let quietLimit = "Without mail, guests outside Google may not see this."
        static let noFollowing = "This and following is not available for this calendar yet."
        static let noMove = "Outlook cannot move an event to another calendar."
        static let noPrivate = "A Mac calendar has no private events."
        static let oneReminder = "Outlook keeps one reminder."
        static let fiveReminders = "Google keeps at most five reminders."
        static let keptRule = "This repeat rule can only be changed in the calendar it came from."
        static let keptBody = "Outlook keeps this description formatted. Change it in Outlook."
        static let hiddenGuests = "The guest list is hidden, so it can't be changed here."
        static let noUnanswer = "Outlook can't un-answer an invitation."
        static let undoNewEvent = "Undo makes a new event without guests."
        static let undoMails = "Undo mails your guests again."
        static let changedSince = "This event changed since, so undo would write over that change."
        static let changedWhileSaving = "This event changed in your calendar, so nothing was saved."
        static let foundToEdit = "This event was already made, so this draft now edits it. Save again to write your change."
        static let nothingToUndo = "There is nothing to undo."
        static let notConfigured = "This calendar account cannot be written to."
        static let seriesEnded = "The series now ends before this event."
        static let newSeriesMissing = "The new series was not made."
        static let movedOnly = "The event moved to the other calendar."
        static let repeatsNeedSeries = "Choose all events to change how it repeats."
        static let linkStays = "The meeting link stays on the event."
        static let lostRule = "Undo can't bring back this repeating event exactly."
        static let occurrenceOrder = "Outlook does not let one event of a series pass the one before or after it."
        static let noAnswerToRead = "The service did not answer."
        static let unreadable = "The service returned an unreadable answer."
        static let alreadyMade = "This event was already made, so this try wrote nothing."
        static let noEventType = "This calendar does not take an event type."
        static let noTimeZone = "This calendar does not take its own time zone."

        static func unclear(_ reason: String) -> String {
            "The calendar may or may not have changed. \(reason)"
        }
        static func refused(_ provider: String, _ message: String) -> String { "\(provider) refused: \(message)" }
    }
}
