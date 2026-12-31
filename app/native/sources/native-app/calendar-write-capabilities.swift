// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Write Capabilities
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What each provider can do on one calendar, and the sentence to show where it cannot.
import Foundation

/// Whether a write can be made without anybody getting mail.
enum CalendarMailRule: Equatable {
    /// Nobody to mail, or the provider takes the choice.
    case chosen
    case always(String)
    case possibly(String)

    var sentence: String? {
        switch self {
        case .chosen: nil
        case .always(let text), .possibly(let text): text
        }
    }
}

struct CalendarWriteCapabilities: Equatable {
    let provider: CalendarProvider
    let calendar: CalendarAccountCalendar
    /// This and following is two writes on Google and Outlook that no real account has tried yet.
    var allowsSplit = false

    var canWrite: Bool { calendar.canWrite }
    var takesGuests: Bool { provider != .apple }
    var takesAnswers: Bool { provider != .apple }
    var canMove: Bool { provider != .microsoft }
    var canBePrivate: Bool { provider != .apple }
    var takesFollowing: Bool { provider == .apple || allowsSplit }
    /// Every provider writes the event's own zone beside its clock times.
    var takesTimeZone: Bool { true }
    /// Google knows focusTime and outOfOffice as eventType, only on the primary calendar of some
    /// company accounts, and the type cannot change after the event is made.
    var takesEventType: Bool { provider == .google && calendar.isPrimary }
    var makesMeetingLink: Bool {
        switch provider {
        case .google: calendar.onlineMeetingProvider == "hangoutsMeet"
        case .microsoft: calendar.onlineMeetingProvider != nil
        case .apple: false
        }
    }
    var reminderLimit: (count: Int, sentence: String)? {
        switch provider {
        case .google: (5, CalendarCopy.Write.fiveReminders)
        case .microsoft: (1, CalendarCopy.Write.oneReminder)
        case .apple: nil
        }
    }

    /// `changesGuests` includes making an event with guests.
    func mailRule(
        for action: CalendarWriteAction, hasGuests: Bool, changesGuests: Bool, wholeSeries: Bool,
        isOrganizer: Bool
    ) -> CalendarMailRule {
        guard hasGuests || changesGuests else { return .chosen }
        switch provider {
        case .google:
            return .chosen
        case .apple:
            return .possibly(CalendarCopy.Write.mayMail)
        case .microsoft:
            switch action {
            case .create: return .always(CalendarCopy.Write.outlookMails)
            case .answer: return .chosen
            case .delete: return isOrganizer ? .always(CalendarCopy.Write.outlookMails) : .chosen
            case .change:
                return changesGuests || wholeSeries
                    ? .always(CalendarCopy.Write.outlookMails) : .possibly(CalendarCopy.Write.mayMail)
            }
        }
    }

    /// The sentence for a quiet write that may still not reach everyone.
    var quietLimit: String? { provider == .google ? CalendarCopy.Write.quietLimit : nil }
}
