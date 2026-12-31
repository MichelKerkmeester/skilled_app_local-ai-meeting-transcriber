// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Mac Writer
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Writes the calendars of the Mac under the full access the app already holds.
import EventKit
import Foundation

// MARK: - 1. STORE CONTRACT
/// The event store as the writer sees it. Fields are plain values, so a test can stand in for
/// EventKit. `start` and `end` are seconds since 1970 and an all day end is the midnight after.
@MainActor
protocol CalendarMacEventStore: AnyObject {
    func event(id: String, occurrence: Date?) -> CalendarFields?
    /// A nil id makes a new event. Only the keys present are set. Returns the id it has now.
    func save(_ fields: CalendarFields, id: String?, occurrence: Date?, span: EKSpan) throws -> String
    func remove(id: String, occurrence: Date?, span: EKSpan) throws
}

// MARK: - 2. BACKEND
@MainActor
final class CalendarMacBackend: CalendarWriteBackend {
    private let store: any CalendarMacEventStore
    private let calendar: CalendarAccountCalendar
    /// The zone of this Mac, as the writer reads it; a change back to it writes this word.
    private let timeZone: TimeZone
    /// Stands in a repeat rule field for a rule that the repeat value cannot hold.
    static let unheldRule = "unheld"

    let splitsNatively = true

    init(calendar: CalendarAccountCalendar, store: any CalendarMacEventStore, timeZone: TimeZone = .current) {
        self.calendar = calendar
        self.store = store
        self.timeZone = timeZone
    }

    private static func span(_ ref: CalendarWriteRef) -> EKSpan {
        ref.span == .occurrence ? .thisEvent : .futureEvents
    }

    func read(_ ref: CalendarWriteRef) async throws -> CalendarFields? {
        store.event(id: ref.id, occurrence: ref.occurrence)
    }

    func encode(
        _ draft: CalendarEventDraft, _ fields: Set<CalendarWriteField>, before: CalendarFields?, key: UUID
    ) throws -> CalendarFields {
        var body: CalendarFields = before == nil ? ["calendarID": calendar.id] : [:]
        for field in fields {
            switch field {
            case .title: body["title"] = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
            case .time:
                body["start"] = draft.start.timeIntervalSince1970
                body["end"] = draft.end.timeIntervalSince1970
                body["isAllDay"] = draft.isAllDay
            case .location: body["location"] = draft.location
            case .notes: body["notes"] = draft.notes
            case .availability: body["availability"] = draft.availability == .free ? "free" : "busy"
            case .reminders: body["alarms"] = (draft.reminders ?? []).map { Double(-$0.minutesBefore * 60) }
            case .repeats:
                if before?["recurrence"] as? String == Self.unheldRule {
                    throw CalendarWriteError.refused(CalendarCopy.Write.keptRule)
                }
                if case .rule(let rule) = draft.repeats {
                    body["recurrence"] = CalendarRuleWords.line(rule, isAllDay: draft.isAllDay)
                } else {
                    body["recurrence"] = ""
                }
            case .guests: throw CalendarWriteError.refused(CalendarCopy.Write.noGuests)
            case .visibility: throw CalendarWriteError.refused(CalendarCopy.Write.noPrivate)
            case .meetingLink: throw CalendarWriteError.refused(CalendarCopy.Write.noMeetingLink)
            case .timeZone:
                // Nil in the draft is this Mac's zone, so a change back to it writes this word
                // rather than leaving the event's old zone standing over a moved moment.
                body["timeZone"] = (draft.timeZone ?? timeZone).identifier
            case .eventType: throw CalendarWriteError.refused(CalendarCopy.Write.noEventType)
            }
        }
        return body
    }

    func inverse(of patch: CalendarFields, before: CalendarFields) -> CalendarFields {
        var old: CalendarFields = [:]
        for key in patch.keys {
            old[key] = before[key] ?? (key == "alarms" ? [Double]() as Any : "" as Any)
        }
        return old
    }

    private func saving(_ fields: CalendarFields, _ ref: CalendarWriteRef?) throws -> String {
        do {
            return try store.save(
                fields, id: ref?.id, occurrence: ref?.occurrence, span: ref.map(Self.span) ?? .thisEvent)
        } catch {
            // EventKit commits a save whole or not at all.
            throw CalendarWriteError.failed(error.localizedDescription)
        }
    }

    func write(_ ref: CalendarWriteRef, _ patch: CalendarFields, mail: Bool) async throws -> CalendarFields {
        let id = try saving(patch, ref)
        // A moved occurrence is found at its new start.
        let start = (patch["start"] as? Double).map { Date(timeIntervalSince1970: $0) } ?? ref.occurrence
        return store.event(id: id, occurrence: ref.occurrence == nil ? nil : start) ?? patch
    }

    func insert(_ fields: CalendarFields, key: UUID, mail: Bool) async throws -> (CalendarWriteRef, CalendarFields) {
        let id = try saving(fields, nil)
        return (CalendarWriteRef(id: id), store.event(id: id, occurrence: nil) ?? fields)
    }

    func inserted(key: UUID) async throws -> (CalendarWriteRef, CalendarFields)? { nil }

    func remove(_ ref: CalendarWriteRef, before: CalendarFields, mail: Bool) async throws {
        do {
            try store.remove(id: ref.id, occurrence: ref.occurrence, span: Self.span(ref))
        } catch {
            throw CalendarWriteError.failed(error.localizedDescription)
        }
    }

    func restore(
        _ ref: CalendarWriteRef, before: CalendarFields, key: UUID, mail: Bool
    ) async throws -> CalendarWriteRef {
        var fields = before
        // One occurrence comes back as an event of its own, beside the series that stayed.
        if ref.span == .occurrence, ref.occurrence != nil { fields["recurrence"] = nil }
        fields["id"] = nil
        return CalendarWriteRef(id: try saving(fields, nil))
    }

    func restoreGap(_ before: CalendarFields) -> String? {
        before["recurrence"] as? String == Self.unheldRule || before["hasUnheldParts"] as? Bool == true
            ? CalendarCopy.Write.lostRule : nil
    }

    func answer(
        _ ref: CalendarWriteRef, _ response: CalendarEventResponse, before: CalendarFields, mail: Bool
    ) async throws {
        throw CalendarWriteError.refused(CalendarCopy.Write.noAnswer)
    }

    func response(in fields: CalendarFields) -> CalendarEventResponse? { nil }

    func move(_ ref: CalendarWriteRef, to calendarID: String, mail: Bool) async throws -> CalendarWriteRef {
        var moved = ref
        moved.id = try saving(["calendarID": calendarID], ref)
        return moved
    }

    func startDate(of fields: CalendarFields) -> Date? {
        (fields["start"] as? Double).map { Date(timeIntervalSince1970: $0) }
    }

    // EventKit splits a series itself, through the span of a save.
    func trim(_ series: CalendarFields, before date: Date) throws -> CalendarFields { [:] }
    func continuation(
        of series: CalendarFields, draft: CalendarEventDraft, changes: CalendarFields
    ) throws -> CalendarFields { changes }

    func event(_ ref: CalendarWriteRef, _ fields: CalendarFields) -> UnifiedCalendarEvent? {
        guard let start = startDate(of: fields), let end = fields["end"] as? Double else { return nil }
        let isRecurring = !(fields["recurrence"] as? String ?? "").isEmpty
        var event = UnifiedCalendarEvent(
            id: ref.id, title: fields["title"] as? String ?? "", startDate: start,
            endDate: Date(timeIntervalSince1970: end), isAllDay: fields["isAllDay"] as? Bool ?? false,
            source: .eventKit)
        event.calendarID = fields["calendarID"] as? String ?? calendar.id
        event.location = (fields["location"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        event.notes = (fields["notes"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        event.canModify = true
        event.isRecurring = isRecurring
        event.calendarName = calendar.name
        event.calendarColorHex = calendar.colorHex
        event.timeZone = (fields["timeZone"] as? String).flatMap { $0.isEmpty ? nil : TimeZone(identifier: $0) }
        return event
    }
}

// MARK: - 3. EVENTKIT STORE
/// The Mac's own store. It is made only when a write is asked for.
@MainActor
final class EventKitCalendarStore: CalendarMacEventStore {
    private lazy var store = EKEventStore()

    private func find(_ id: String, _ occurrence: Date?) -> EKEvent? {
        guard let first = store.event(withIdentifier: id) else { return nil }
        guard let occurrence else { return first }
        // The id of a series finds its first occurrence, so the others are looked for by date.
        let predicate = store.predicateForEvents(
            withStart: occurrence.addingTimeInterval(-86_400), end: occurrence.addingTimeInterval(86_400),
            calendars: nil)
        return store.events(matching: predicate).first {
            $0.eventIdentifier == id && ($0.occurrenceDate == occurrence || $0.startDate == occurrence)
        }
    }

    func event(id: String, occurrence: Date?) -> CalendarFields? {
        store.reset()
        guard let event = find(id, occurrence), let start = event.startDate, var end = event.endDate else { return nil }
        if event.isAllDay {
            let calendar = Calendar.current
            let last = calendar.startOfDay(for: max(start, end.addingTimeInterval(-1)))
            end = calendar.date(byAdding: .day, value: 1, to: last) ?? end
        }
        var rule = ""
        if let first = event.recurrenceRules?.first {
            rule = CalendarRepeatRule(first).map { CalendarRuleWords.line($0, isAllDay: event.isAllDay) }
                ?? CalendarMacBackend.unheldRule
        }
        var fields: CalendarFields = [
            "title": event.title ?? "", "start": start.timeIntervalSince1970, "end": end.timeIntervalSince1970,
            "isAllDay": event.isAllDay, "location": event.location ?? "", "notes": event.notes ?? "",
            "url": event.url?.absoluteString ?? "", "timeZone": event.timeZone?.identifier ?? "",
            "calendarID": event.calendar?.calendarIdentifier ?? "",
            "availability": event.availability == .free ? "free" : "busy",
            "alarms": (event.alarms ?? []).map { alarm in
                alarm.absoluteDate.map { $0.timeIntervalSince(start) } ?? alarm.relativeOffset
            },
            "recurrence": rule,
        ]
        // A place reminder or a mapped place is more than these fields can carry back.
        if (event.alarms ?? []).contains(where: { $0.proximity != .none }) || event.structuredLocation?.geoLocation != nil {
            fields["hasUnheldParts"] = true
        }
        return fields
    }

    func save(_ fields: CalendarFields, id: String?, occurrence: Date?, span: EKSpan) throws -> String {
        let event: EKEvent
        if let id {
            guard let found = find(id, occurrence) else { throw CalendarWriteError.refused(CalendarCopy.Write.gone) }
            event = found
        } else {
            event = EKEvent(eventStore: store)
            event.calendar = store.defaultCalendarForNewEvents
        }
        if let calendarID = fields["calendarID"] as? String {
            guard let calendar = store.calendar(withIdentifier: calendarID), calendar.allowsContentModifications else {
                throw CalendarWriteError.refused(CalendarCopy.Write.readOnly)
            }
            event.calendar = calendar
        }
        if let title = fields["title"] as? String { event.title = title }
        if let isAllDay = fields["isAllDay"] as? Bool { event.isAllDay = isAllDay }
        if let start = fields["start"] as? Double { event.startDate = Date(timeIntervalSince1970: start) }
        if let end = fields["end"] as? Double {
            // EventKit ends an all day event inside its last day.
            event.endDate = Date(timeIntervalSince1970: event.isAllDay ? end - 1 : end)
        }
        if let zone = fields["timeZone"] as? String {
            // An empty word clears the zone, as the way back of a zone change asks; a word this
            // Mac cannot read leaves the event's zone alone rather than making it float.
            if zone.isEmpty { event.timeZone = nil }
            else if let read = TimeZone(identifier: zone) { event.timeZone = read }
        }
        if let location = fields["location"] as? String { event.location = location }
        if let notes = fields["notes"] as? String { event.notes = notes }
        if let url = fields["url"] as? String { event.url = url.isEmpty ? nil : URL(string: url) }
        if let availability = fields["availability"] as? String,
           event.calendar?.supportedEventAvailabilities.isEmpty == false {
            event.availability = availability == "free" ? .free : .busy
        }
        if let alarms = fields["alarms"] as? [Double] { event.alarms = alarms.map { EKAlarm(relativeOffset: $0) } }
        if let line = fields["recurrence"] as? String, line != CalendarMacBackend.unheldRule {
            event.recurrenceRules = CalendarRepeatRule(recurrence: [line]).map { [Self.rule($0)] }
        }
        try store.save(event, span: span, commit: true)
        return event.eventIdentifier
    }

    func remove(id: String, occurrence: Date?, span: EKSpan) throws {
        guard let event = find(id, occurrence) else { throw CalendarWriteError.refused(CalendarCopy.Write.gone) }
        try store.remove(event, span: span, commit: true)
    }

    private static func rule(_ rule: CalendarRepeatRule) -> EKRecurrenceRule {
        let frequency: EKRecurrenceFrequency
        switch rule.frequency {
        case .daily: frequency = .daily
        case .weekly: frequency = .weekly
        case .monthly: frequency = .monthly
        case .yearly: frequency = .yearly
        }
        let days = rule.weekdays.compactMap { day in
            EKWeekday(rawValue: day.day).map { EKRecurrenceDayOfWeek($0, weekNumber: day.ordinal ?? 0) }
        }
        let end = rule.count.map { EKRecurrenceEnd(occurrenceCount: $0) } ?? rule.until.map { EKRecurrenceEnd(end: $0) }
        return EKRecurrenceRule(
            recurrenceWith: frequency, interval: rule.interval,
            daysOfTheWeek: days.isEmpty ? nil : days,
            daysOfTheMonth: rule.daysOfMonth.isEmpty ? nil : rule.daysOfMonth.map(NSNumber.init(value:)),
            monthsOfTheYear: rule.months.isEmpty ? nil : rule.months.map(NSNumber.init(value:)),
            weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: nil, end: end)
    }
}

// MARK: - 4. APP WRITER

extension TranscriberController {
    /// The page's write layer over the accounts of this app. The caller keeps it, since the way
    /// back of a write lives in it. `macZone` is the one zone the writer and its backends read
    /// this Mac's zone from, the same zone the page's form hands to the draft.
    func makeCalendarWriter(macStore: (any CalendarMacEventStore)? = nil, macZone: TimeZone = .current) -> CalendarWriter {
        let mac = macStore ?? EventKitCalendarStore()
        return CalendarWriter(macZone: macZone) { [weak self] account, calendar in
            guard let account else { return CalendarMacBackend(calendar: calendar, store: mac, timeZone: macZone) }
            guard let self else { throw CalendarWriteError.refused(CalendarCopy.Write.notConfigured) }
            guard self.calendarWriteConsentStore.isConsented(account.id) else {
                throw CalendarWriteError.refused(CalendarClientError.writeNotConsented.localizedDescription)
            }
            switch account.provider {
            case .google:
                return CalendarGoogleBackend(
                    calendar: calendar, transport: self.calendarHTTPTransport,
                    token: { [weak self] fresh in
                        let token = try await GoogleCalendarAuthManager.shared.validAccessToken(
                            forceRefresh: fresh, editing: true, expected: account.email)
                        guard let self, self.calendarWriteConsentStore.isConsented(account.id),
                              self.calendarAccountStore.load().contains(where: { $0.id == account.id && $0.isEnabled }) else {
                            throw CalendarClientError.writeNotConsented
                        }
                        return token
                    },
                    timeZone: macZone
                )
            case .microsoft:
                return CalendarMicrosoftBackend(
                    calendar: calendar, accountEmail: account.email, transport: self.calendarHTTPTransport,
                    token: { fresh in
                        try await MicrosoftCalendarAuth.shared.accessToken(for: account, editing: true, forceRefresh: fresh)
                    },
                    timeZone: macZone
                )
            case .apple:
                return CalendarMacBackend(calendar: calendar, store: mac, timeZone: macZone)
            }
        }
    }
}
