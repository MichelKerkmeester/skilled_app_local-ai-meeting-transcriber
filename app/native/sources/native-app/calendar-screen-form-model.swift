// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Form Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The rules of the event form: which fields a calendar supports, how typed words become a draft
// and what is sent to the gate. Nothing here draws or writes, so a test reaches every rule.
import Foundation
import TranscriberCore

// MARK: - 1. FIELDS
/// What the chosen calendar lets the form show, from the capability table.
struct CalendarFormFields: Equatable {
    enum MeetingLink: Equatable {
        case hidden
        case offer(String)
        /// The event has a link already, and the sentence says it stays.
        case fixed(String)
    }

    var guests = false
    var meetingLink = MeetingLink.hidden
    var visibility = false
    var reminderLimit: (count: Int, sentence: String)? = nil
    /// False for an event whose calendar cannot be changed.
    var choosesCalendar = true

    static func == (a: CalendarFormFields, b: CalendarFormFields) -> Bool {
        a.guests == b.guests && a.meetingLink == b.meetingLink && a.visibility == b.visibility
            && a.reminderLimit?.count == b.reminderLimit?.count && a.choosesCalendar == b.choosesCalendar
    }

    static func make(
        provider: CalendarProvider, calendar: CalendarAccountCalendar, original: UnifiedCalendarEvent? = nil
    ) -> CalendarFormFields {
        let table = CalendarWriteCapabilities(provider: provider, calendar: calendar)
        var fields = CalendarFormFields(guests: table.takesGuests, visibility: table.canBePrivate)
        fields.reminderLimit = table.reminderLimit
        fields.choosesCalendar = original == nil || table.canMove
        if original?.meetingURL != nil, provider != .apple {
            fields.meetingLink = .fixed(
                provider == .microsoft ? CalendarCopy.Write.meetingLinkStays : CalendarCopy.Write.linkStays)
        } else if table.makesMeetingLink {
            let label: String
            switch calendar.onlineMeetingProvider {
            case "teamsForBusiness": label = CalendarCopy.EventEditor.addTeamsMeeting
            case "skypeForConsumer", "skypeForBusiness": label = CalendarCopy.EventEditor.addSkypeMeeting
            default: label = CalendarCopy.EventEditor.addGoogleMeet
            }
            fields.meetingLink = .offer(label)
        }
        return fields
    }
}

// MARK: - 2. REPEAT
struct CalendarFormRepeat: Equatable {
    let title: String
    let value: CalendarDraftRepeat
}

// MARK: - 3. FORM
enum CalendarScreenFormModel {
    /// The draft of an event under edit, with the folder already chosen for it.
    static func editing(_ event: UnifiedCalendarEvent, folderID: Int64?) -> CalendarScreenDraft {
        var draft = CalendarScreenDraft(
            slot: CalendarEditSlot(start: event.startDate, end: event.endDate, isAllDay: event.isAllDay))
        draft.event = CalendarEventDraft(event)
        draft.original = event
        draft.folderID = folderID
        return draft
    }

    /// The last day an all day draft names, whose end is the midnight after it.
    static func lastDay(of draft: CalendarEventDraft, calendar: Calendar = .current) -> Date {
        max(calendar.startOfDay(for: draft.start), calendar.startOfDay(for: draft.end.addingTimeInterval(-1)))
    }

    static func setAllDay(_ on: Bool, in draft: inout CalendarEventDraft, calendar: Calendar = .current) {
        guard on != draft.isAllDay else { return }
        if on {
            draft.isAllDay = true
            draft = CalendarWriter.normalized(draft, calendar: calendar)
        } else {
            let day = calendar.startOfDay(for: draft.start)
            draft.isAllDay = false
            draft.start = CalendarTimeEntry.date(day, at: (9, 0), calendar: calendar)
            draft.end = draft.start.addingTimeInterval(1800)
        }
    }

    enum Problem: Equatable, Error {
        case unreadable, endsTooEarly

        var sentence: String {
            switch self {
            case .unreadable: CalendarCopy.CalendarTypedCopy.unreadable
            case .endsTooEarly: CalendarCopy.EventEditor.endAfterStart
            }
        }
    }

    /// The longest length the field takes: fourteen days. A longer event is no length the field
    /// can hold, and a number too large for an Int is refused before it overflows.
    static let maxLengthMinutes = 14 * 24 * 60

    /// The length beside the times as typed words, in seconds: "45m", "1h", "90", "1:30" and
    /// "1h 30m" all read as minutes. Nil for anything that is not a length, for no length, and
    /// for a length above fourteen days or a number that does not fit.
    static func parseLength(_ text: String) -> TimeInterval? {
        let cleaned = text.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleaned.isEmpty else { return nil }
        // "1:30" reads as one hour and thirty minutes.
        if cleaned.contains(":") {
            let parts = cleaned.split(separator: ":", omittingEmptySubsequences: false)
            guard parts.count == 2,
                  let hours = Int(parts[0]), let minutes = Int(parts[1]),
                  hours >= 0, (0..<60).contains(minutes) else { return nil }
            let total = hours * 60 + minutes
            guard total > 0, total <= maxLengthMinutes else { return nil }
            return TimeInterval(total * 60)
        }
        // "1h 30m", "1h30m", "45m" and "1h": every number takes the unit after it.
        if cleaned.contains("h") || cleaned.contains("m") {
            var total = 0
            var index = cleaned.startIndex
            while index < cleaned.endIndex {
                while index < cleaned.endIndex, cleaned[index] == " " { index = cleaned.index(after: index) }
                let start = index
                while index < cleaned.endIndex, cleaned[index].isNumber { index = cleaned.index(after: index) }
                guard start < index, let value = Int(cleaned[start..<index]), index < cleaned.endIndex else { return nil }
                let unit = cleaned[index]
                guard unit == "h" || unit == "m" else { return nil }
                // A value that would overflow Int, or push the total past the limit, is no length.
                let addValue: Int
                let addOverflow: Bool
                if unit == "h" {
                    let product = value.multipliedReportingOverflow(by: 60)
                    addValue = product.partialValue
                    addOverflow = product.overflow
                } else {
                    addValue = value
                    addOverflow = false
                }
                guard !addOverflow else { return nil }
                let sum = total.addingReportingOverflow(addValue)
                guard !sum.overflow, sum.partialValue <= maxLengthMinutes else { return nil }
                total = sum.partialValue
                index = cleaned.index(after: index)
            }
            return total > 0 ? TimeInterval(total * 60) : nil
        }
        // A bare number reads as minutes: "90".
        guard let minutes = Int(cleaned), minutes > 0, minutes <= maxLengthMinutes else { return nil }
        return TimeInterval(minutes * 60)
    }

    /// The draft with what is still being typed. An all day draft takes the typed last day and
    /// keeps its end at the midnight after it.
    static func typedIn(
        _ draft: CalendarEventDraft, _ typed: CalendarTypedDates, calendar: Calendar = .current
    ) -> Result<CalendarEventDraft, Problem> {
        var named = draft
        if draft.isAllDay { named.end = lastDay(of: draft, calendar: calendar) }
        guard var read = typed.applied(to: named) else { return .failure(.unreadable) }
        if read.isAllDay {
            guard calendar.startOfDay(for: read.end) >= calendar.startOfDay(for: read.start) else {
                return .failure(.endsTooEarly)
            }
            read.end = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: read.end)) ?? read.end
            read.start = calendar.startOfDay(for: read.start)
        } else if read.end <= read.start {
            return .failure(.endsTooEarly)
        }
        return .success(read)
    }

    /// What the form sends: typed words read, and nothing the calendar cannot hold.
    static func submission(
        _ draft: CalendarScreenDraft, typed: CalendarTypedDates, fields: CalendarFormFields,
        calendar: Calendar = .current
    ) -> Result<CalendarScreenDraft, Problem> {
        typedIn(draft.event, typed, calendar: calendar).map { event in
            var sent = draft
            sent.event = event
            if !fields.guests { sent.event.guests = nil }
            if !fields.visibility { sent.event.isPrivate = nil }
            if case .offer = fields.meetingLink {} else { sent.event.addMeet = false }
            if let limit = fields.reminderLimit, let reminders = sent.event.reminders, reminders.count > limit.count {
                sent.event.reminders = Array(reminders.prefix(limit.count))
            }
            return sent
        }
    }

    static func repeatChoices(
        for draft: CalendarScreenDraft, calendar: Calendar = .current
    ) -> [CalendarFormRepeat] {
        let start = draft.event.start
        let weekday = calendar.component(.weekday, from: start)
        let monthDay = calendar.component(.day, from: start)
        func words(_ format: String) -> String {
            CalendarScreenPanelModel.words(start, format: format, calendar: calendar)
        }
        var choices: [CalendarFormRepeat] = []
        if let original = draft.original, original.isRecurring {
            choices.append(CalendarFormRepeat(
                title: CalendarScreenPanelModel.repeatWords(original, calendar: calendar)
                    ?? CalendarCopy.EventEditor.repeats,
                value: .unchanged))
            choices.append(CalendarFormRepeat(title: CalendarScreenFormCopy.never, value: .never))
        } else {
            choices.append(CalendarFormRepeat(title: CalendarScreenFormCopy.never, value: .unchanged))
        }
        let rules: [(String, CalendarRepeatRule)] = [
            (CalendarScreenFormCopy.daily, CalendarRepeatRule(frequency: .daily)),
            (CalendarScreenFormCopy.weekly(words("EEEE")),
             CalendarRepeatRule(frequency: .weekly, weekdays: [.init(day: weekday)])),
            (CalendarScreenFormCopy.weekdays,
             CalendarRepeatRule(frequency: .weekly, weekdays: (2...6).map { .init(day: $0) })),
            (CalendarScreenFormCopy.monthly(monthDay),
             CalendarRepeatRule(frequency: .monthly, daysOfMonth: [monthDay])),
            (CalendarScreenFormCopy.yearly(words("d MMM")), CalendarRepeatRule(frequency: .yearly)),
        ]
        choices += rules.map { CalendarFormRepeat(title: $0.0, value: .rule($0.1)) }
        return choices
    }

    static let reminderMinutes = [0, 5, 10, 15, 30, 60, 1_440]

    static func reminderTitle(_ minutes: Int) -> String {
        minutes == 0 ? CalendarScreenPanelCopy.atStart : CalendarScreenPanelCopy.before(minutes: minutes)
    }

    /// The folders in tree order, each named with the folders above it.
    static func folderChoices(_ folders: [MeetingFolder]) -> [(id: Int64, path: String)] {
        let byParent = Dictionary(grouping: folders, by: \.parentID)
        var choices: [(id: Int64, path: String)] = []
        var seen = Set<Int64>()
        func add(_ parent: Int64?, _ prefix: String) {
            for folder in byParent[parent] ?? [] where seen.insert(folder.id).inserted {
                choices.append((folder.id, prefix + folder.name))
                add(folder.id, prefix + folder.name + " / ")
            }
        }
        add(nil, "")
        return choices
    }
}

// MARK: - 4. GUESTS
enum CalendarScreenGuestModel {
    static func isAddress(_ text: String) -> Bool {
        let parts = text.split(separator: "@", omittingEmptySubsequences: false)
        return parts.count == 2 && !parts[0].isEmpty && parts[1].contains(".") && !parts[1].hasPrefix(".")
            && !parts[1].hasSuffix(".") && !text.contains(where: { $0.isWhitespace || $0 == "," || $0 == ";" })
    }

    /// The guest list as it stands: what the form changed, else the event's own.
    static func list(_ draft: CalendarScreenDraft) -> [CalendarDraftGuest] {
        draft.event.guests ?? (draft.original?.guests ?? []).map {
            CalendarDraftGuest(email: $0.email, isOptional: $0.isOptional, name: $0.displayName)
        }
    }

    /// The addresses the list does not show: the person's own and the organizer's.
    static func hidden(_ draft: CalendarScreenDraft) -> Set<String> {
        Set((draft.original?.guests ?? []).filter { $0.isSelf || $0.isOrganizer }.map { $0.email.lowercased() })
    }

    static func shown(_ draft: CalendarScreenDraft) -> [CalendarDraftGuest] {
        let hidden = hidden(draft)
        return list(draft).filter { !hidden.contains($0.email.lowercased()) }
    }

    /// Adds each guest whose address is not listed yet. An address typed twice stands once.
    static func add(_ guests: [CalendarDraftGuest], to draft: inout CalendarScreenDraft) {
        var list = list(draft)
        var known = Set(list.map { $0.email.lowercased() })
        for guest in guests where known.insert(guest.email.lowercased()).inserted {
            list.append(guest)
        }
        draft.event.guests = list
    }

    static func remove(_ email: String, from draft: inout CalendarScreenDraft) {
        draft.event.guests = list(draft).filter { $0.email.lowercased() != email.lowercased() }
    }

    static func toggleOptional(_ email: String, in draft: inout CalendarScreenDraft) {
        draft.event.guests = list(draft).map {
            var guest = $0
            if guest.email.lowercased() == email.lowercased() { guest.isOptional.toggle() }
            return guest
        }
    }

    /// People with an address who are not on the list yet and whose name or address contains the
    /// query, so a suggestion always belongs to the text that stands in the field now. A person
    /// without an address cannot be invited.
    static func suggestions(
        _ people: [MeetingParticipantDraft], draft: CalendarScreenDraft, query: String, limit: Int = 5
    ) -> [CalendarDraftGuest] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        var taken = Set(list(draft).map { $0.email.lowercased() })
        var found: [CalendarDraftGuest] = []
        for person in people {
            guard let email = person.emailAddress ?? person.emailAddresses.first, isAddress(email),
                  !taken.contains(email.lowercased()) else { continue }
            let name = person.displayName
            guard needle.isEmpty || name.lowercased().contains(needle) || email.lowercased().contains(needle) else {
                continue
            }
            taken.insert(email.lowercased())
            found.append(CalendarDraftGuest(email: email, name: name))
        }
        return Array(found.prefix(limit))
    }

    /// What Return in the guest field adds: the row chosen with an arrow key or the pointer,
    /// else a full typed address, else the first suggestion that belongs to the text. Nil when
    /// there is nothing to add, and the field says so.
    static func onReturn(
        typed: String, suggestions: [CalendarDraftGuest], chosenEmail: String?
    ) -> CalendarDraftGuest? {
        if let chosenEmail, let chosen = suggestions.first(where: { $0.email == chosenEmail }) {
            return chosen
        }
        let cleaned = typed.trimmingCharacters(in: .whitespacesAndNewlines)
        if isAddress(cleaned) { return CalendarDraftGuest(email: cleaned) }
        return suggestions.first
    }
}

// MARK: - 5. WORDS
enum CalendarScreenFormCopy {
    static let editEvent = "Edit event"
    static let never = "Does not repeat"
    static let daily = "Every day"
    static let weekdays = "Every weekday"
    static let titlePlaceholder = "Title"
    static let repeatLabel = "Repeat"
    static let guestPlaceholder = "Add guests from People or by address"
    static let shortGuestPlaceholder = "Add guests"
    static let guestLabel = "Guests"
    static let badAddress = "Type a full address, or pick a person."
    /// The quiet line under the guest field while an address stands there not added yet.
    static let guestTyping = "Press Return to add this guest, or clear it to send."
    static let addLastTime = "Add everyone from last time"
    static let placePlaceholder = "Add a place or room"
    static let descriptionPlaceholder = "Add a description"
    static let descriptionLabel = "Description"
    static let folderLabel = "Folder"
    static let noFolder = "No folder"
    static let busy = "Busy"
    static let free = "Free"
    static let showAs = "Show as"
    static let defaultVisibility = "Default visibility"
    static let privateEvent = "Private"
    static let visibility = "Visibility"
    static let defaultReminders = "The calendar's own reminders"
    static let addReminder = "Add reminder"
    static let reminder = "Reminder"
    static let removeReminder = "Remove reminder"
    /// The quiet caption at the left of the foot of a form without guests.
    static let savesWhenYouLeave = "Saves when you leave"
    /// The name of the arrow menu beside the send button, for tooltips and VoiceOver.
    static let moreWaysToSave = "More ways to save"
    static let optional = "optional"
    static let lengthLabel = "Length"

    static func weekly(_ day: String) -> String { "Every week on \(day)" }
    static func monthly(_ day: Int) -> String { "Every month on day \(day)" }
    static func yearly(_ date: String) -> String { "Every year on \(date)" }
    static func folder(_ path: String) -> String { "Folder: \(path)" }
    static func remove(_ name: String) -> String { "Remove \(name)" }
    static func makeOptional(_ name: String) -> String { "Mark \(name) optional" }
    static func makeRequired(_ name: String) -> String { "Mark \(name) required" }
}
