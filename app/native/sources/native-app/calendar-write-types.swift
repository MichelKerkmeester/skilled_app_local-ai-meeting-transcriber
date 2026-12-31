// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Write Types
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the Calendar page asks of a provider and what it hears back.
import Foundation

/// A guest as the form names one.
struct CalendarDraftGuest: Equatable, Sendable {
    var email: String
    var isOptional = false
    /// The name the page shows. No provider is sent it.
    var name: String? = nil
}

/// What a draft says about repeating.
enum CalendarDraftRepeat: Equatable, Sendable {
    case unchanged
    case never
    case rule(CalendarRepeatRule)
}

/// Which part of a repeating event a write reaches.
enum CalendarWriteSpan: Equatable, Sendable {
    case occurrence, following, series
}

enum CalendarWriteAction: Equatable {
    case create(CalendarEventDraft)
    case change(UnifiedCalendarEvent, CalendarEventDraft)
    case delete(UnifiedCalendarEvent)
    case answer(UnifiedCalendarEvent, CalendarEventResponse)
}

/// One write someone asked for. Trying it again with the same `id` makes no second event and
/// mails nobody twice.
struct CalendarWriteChange: Equatable, Identifiable {
    var id = UUID()
    var action: CalendarWriteAction
    /// Nil for a calendar of the Mac.
    var account: CalendarAccount? = nil
    var calendar: CalendarAccountCalendar
    /// Set to move the event to another calendar of the same account.
    var moveTo: CalendarAccountCalendar? = nil
    var span = CalendarWriteSpan.occurrence
    /// The caller's own choice to let guests be mailed.
    var sendsMail = false

    var provider: CalendarProvider { account?.provider ?? .apple }

    var event: UnifiedCalendarEvent? {
        switch action {
        case .create: nil
        case .change(let event, _), .delete(let event), .answer(let event, _): event
        }
    }
}

extension CalendarWriteChange {
    /// The write a proposal of the page stands for. Nil is a proposal that lacks what its kind needs.
    /// The proposal's id carries over, so submitting it again is a retry of the same write.
    init?(
        proposal: CalendarEditProposal, account: CalendarAccount?, calendar: CalendarAccountCalendar,
        moveTo: CalendarAccountCalendar? = nil, span: CalendarWriteSpan = .occurrence, sendsMail: Bool = false
    ) {
        func placed(_ draft: CalendarEventDraft) -> CalendarEventDraft {
            guard let slot = proposal.new else { return draft }
            var draft = draft
            draft.start = slot.start
            draft.end = slot.end
            draft.isAllDay = slot.isAllDay
            return draft
        }
        let action: CalendarWriteAction
        switch proposal.kind {
        case .create:
            guard let draft = proposal.draft else { return nil }
            var copy = draft
            if proposal.isCopy {
                copy.guests = nil
                if proposal.event?.isPrivate == true, account != nil { copy.isPrivate = true }
            }
            action = .create(copy)
        case .move, .resize:
            guard let event = proposal.event, proposal.new != nil else { return nil }
            // A copy is a new event of one's own, so nobody is invited to it.
            var draft = placed(CalendarEventDraft(event))
            if proposal.isCopy, event.isPrivate == true, account != nil { draft.isPrivate = true }
            action = proposal.isCopy ? .create(draft) : .change(event, draft)
        case .edit:
            guard let event = proposal.event, let draft = proposal.draft else { return nil }
            action = .change(event, draft)
        case .delete:
            guard let event = proposal.event else { return nil }
            action = .delete(event)
        case .answer:
            guard let event = proposal.event, let response = proposal.response else { return nil }
            action = .answer(event, response)
        }
        self.init(
            id: proposal.id, action: action, account: account, calendar: calendar, moveTo: moveTo, span: span,
            sendsMail: sendsMail)
    }
}

/// Every way a write does not succeed. None of them is ever turned into a success.
enum CalendarWriteError: LocalizedError, Equatable {
    /// Nothing was sent.
    case refused(String)
    /// The provider answered that it did not do it. The calendar is as it was.
    case failed(String)
    /// The answer was lost or unreadable, so the change may or may not have been made.
    case unclear(String)
    /// The first part was made and the second was not.
    case partial(done: String, reason: String)
    /// An earlier try of this change landed; a second one must not be made over it. The event the
    /// earlier try made comes along, so the page can turn its draft into an edit of it; nil when
    /// the event cannot be read.
    case alreadyMade(UnifiedCalendarEvent?)

    var errorDescription: String? {
        switch self {
        case .refused(let reason), .failed(let reason): reason
        case .unclear(let reason): CalendarCopy.Write.unclear(reason)
        case .partial(let done, let reason): "\(done) \(reason)"
        case .alreadyMade(_): CalendarCopy.Write.alreadyMade
        }
    }
}

struct CalendarWriteReceipt: Equatable {
    /// The event as the provider has it now. Nil after a delete.
    var event: UnifiedCalendarEvent?
    var removed: UnifiedCalendarEvent?
    var eventID: String?
    /// Set when the event lives on under a new id, so what is stored by id can follow it.
    var replacedEventID: String?
    /// A sentence the person should see beside the success.
    var note: String?
}
