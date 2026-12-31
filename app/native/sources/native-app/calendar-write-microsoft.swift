// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Write Microsoft
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

// MARK: - 1. BACKEND
@MainActor
final class CalendarMicrosoftBackend: CalendarWriteBackend {
    private let http: CalendarWriteHTTP
    private let calendar: CalendarAccountCalendar
    private let accountEmail: String
    private let timeZone: TimeZone
    private let base = "https://graph.microsoft.com/v1.0"
    private static let select = "id,iCalUId,subject,body,start,end,isAllDay,isCancelled,location,locations,attendees,"
        + "organizer,isOrganizer,responseStatus,onlineMeeting,isOnlineMeeting,webLink,showAs,type,seriesMasterId,"
        + "sensitivity,isReminderOn,reminderMinutesBeforeStart,recurrence,originalStartTimeZone,originalEndTimeZone"
    private static let graphDays = ["sunday", "monday", "tuesday", "wednesday", "thursday", "friday", "saturday"]
    private static let restorable = [
        "subject", "body", "start", "end", "isAllDay", "location", "locations", "showAs", "sensitivity",
        "isReminderOn", "reminderMinutesBeforeStart", "recurrence",
    ]

    let splitsNatively = false

    init(
        calendar: CalendarAccountCalendar, accountEmail: String, transport: @escaping CalendarHTTPTransport,
        token: @escaping (Bool) async throws -> String, timeZone: TimeZone = .current
    ) {
        self.calendar = calendar
        self.accountEmail = accountEmail
        self.timeZone = timeZone
        http = CalendarWriteHTTP(
            provider: .microsoft, transport: transport, token: token,
            // The body comes as it is stored, so a write can keep what is in it.
            headers: ["Prefer": "outlook.timezone=\"UTC\", outlook.body-content-type=\"html\""])
    }

    private func url(_ id: String, _ suffix: String = "") -> String {
        "\(base)/me/events/\(CalendarWriteHTTP.pathEncode(id))\(suffix)"
    }

    private var calendarURL: String { "\(base)/me/calendars/\(CalendarWriteHTTP.pathEncode(calendar.id))/events" }

    func read(_ ref: CalendarWriteRef) async throws -> CalendarFields? {
        let response = try await http.send("GET", url(ref.id, "?$select=\(Self.select)"))
        if response.statusCode == 404 || response.statusCode == 410 { return nil }
        let item = try http.readObject(response)
        return item["isCancelled"] as? Bool == true ? nil : item
    }

    // MARK: - 2. ENCODING

    func encode(
        _ draft: CalendarEventDraft, _ fields: Set<CalendarWriteField>, before: CalendarFields?, key: UUID
    ) throws -> CalendarFields {
        var body: CalendarFields = [:]
        // The zone words the moments are written with, worked out once so a patch that carries
        // both the times and the zone writes one word per moment: a zone change writes the
        // draft's zone, or this Mac's when the draft names none; an ordinary edit keeps the word
        // the event holds where this Mac can read it.
        let changing = fields.contains(.timeZone)
        let startWord: String? = changing
            ? (draft.timeZone?.identifier ?? timeZone.identifier)
            : (draft.timeZone?.identifier ?? before?["originalStartTimeZone"] as? String)
        let endWord: String? = changing
            ? (draft.timeZone?.identifier ?? timeZone.identifier)
            : (draft.timeZone?.identifier ?? before?["originalEndTimeZone"] as? String)
        for field in fields {
            switch field {
            case .title: body["subject"] = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
            case .time:
                body["start"] = moment(draft.start, draft.isAllDay, zone: startWord)
                body["end"] = moment(draft.end, draft.isAllDay, zone: endWord)
                body["isAllDay"] = draft.isAllDay
            case .timeZone:
                body["start"] = moment(draft.start, draft.isAllDay, zone: startWord)
                body["end"] = moment(draft.end, draft.isAllDay, zone: endWord)
            case .location:
                if before != nil || !draft.location.isEmpty { body["location"] = ["displayName": draft.location] }
            case .notes:
                if let before { body["body"] = try notes(draft.notes, before: before) }
                else if !draft.notes.isEmpty { body["body"] = ["contentType": "text", "content": draft.notes] }
            case .guests:
                body["attendees"] = attendees(draft.guests ?? [], before: before)
            case .repeats:
                if let held = before?["recurrence"] as? CalendarFields, heldRule(held) == nil {
                    throw CalendarWriteError.refused(CalendarCopy.Write.keptRule)
                }
                if case .rule(let rule) = draft.repeats {
                    body["recurrence"] = try recurrence(rule, start: draft.start)
                } else {
                    body["recurrence"] = NSNull()
                }
            case .availability: body["showAs"] = draft.availability == .free ? "free" : "busy"
            case .visibility: body["sensitivity"] = draft.isPrivate == true ? "private" : "normal"
            case .reminders:
                let first = draft.reminders?.first
                body["isReminderOn"] = first != nil
                if let first { body["reminderMinutesBeforeStart"] = first.minutesBefore }
            case .meetingLink:
                body["isOnlineMeeting"] = true
                body["onlineMeetingProvider"] = calendar.onlineMeetingProvider
            case .eventType:
                throw CalendarWriteError.refused(CalendarCopy.Write.noEventType)
            }
        }
        return body
    }

    private func notes(_ text: String, before: CalendarFields) throws -> CalendarFields {
        let held = before["body"] as? CalendarFields
        let old = held?["content"] as? String ?? ""
        let isHTML = (held?["contentType"] as? String)?.lowercased() == "html"
        let isMeeting = before["isOnlineMeeting"] as? Bool == true
        guard let body = CalendarOutlookBody.rewritten(
            held, isMeeting: isMeeting, from: isHTML ? CalendarOutlookBody.plain(old) : old, to: text
        ) else { throw CalendarWriteError.refused(CalendarCopy.Write.keptBody) }
        return body
    }

    /// Times are wall clock times in the event's own zone where Outlook's name for it is one this
    /// Mac reads, and in UTC otherwise, so the same instant is written either way. The
    /// name of a zone this Mac cannot read never goes beside a UTC clock: Outlook reads the clock
    /// in the zone named beside it, and the Prefer header only sets the zone of its answers.
    private func moment(_ date: Date, _ allDay: Bool, zone: String?) -> CalendarFields {
        let held = zone.flatMap { TimeZone(identifier: $0) }
        let named = (held == nil ? nil : zone) ?? (allDay ? timeZone.identifier : "UTC")
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        // An all day date is the day this Mac shows, whatever zone it is filed under.
        formatter.timeZone = allDay ? Calendar.current.timeZone : held ?? TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return ["dateTime": formatter.string(from: date), "timeZone": named]
    }

    private func attendees(_ guests: [CalendarDraftGuest], before: CalendarFields?) -> [CalendarFields] {
        let held = before?["attendees"] as? [CalendarFields] ?? []
        let byEmail = Dictionary(
            held.compactMap { entry in
                ((entry["emailAddress"] as? CalendarFields)?["address"] as? String).map { ($0.lowercased(), entry) }
            },
            uniquingKeysWith: { first, _ in first })
        return guests.map { guest in
            var entry = byEmail[guest.email.lowercased()] ?? ["emailAddress": ["address": guest.email]]
            entry["type"] = guest.isOptional ? "optional" : "required"
            return entry
        }
    }

    private func heldRule(_ value: CalendarFields) -> CalendarRepeatRule? {
        guard let data = try? JSONSerialization.data(withJSONObject: value),
              let decoded = try? JSONDecoder().decode(MicrosoftGraphEvent.Recurrence.self, from: data) else { return nil }
        return CalendarRepeatRule(graph: decoded)
    }

    private func recurrence(_ rule: CalendarRepeatRule, start: Date) throws -> CalendarFields {
        let calendar = Calendar.current
        var pattern: CalendarFields = ["interval": rule.interval]
        let names = rule.weekdays.map { Self.graphDays[$0.day - 1] }
        let ordinal = rule.weekdays.compactMap(\.ordinal).first
        let index = ordinal.flatMap { [1: "first", 2: "second", 3: "third", 4: "fourth", -1: "last"][$0] }
        // Outlook holds one monthly day, or one weekday with its place in the month.
        if rule.daysOfMonth.count > 1 || rule.months.count > 1 || (ordinal != nil && (index == nil || names.count != 1)) {
            throw CalendarWriteError.refused(CalendarCopy.Write.keptRule)
        }
        let day = rule.daysOfMonth.first ?? calendar.component(.day, from: start)
        switch rule.frequency {
        case .daily: pattern["type"] = "daily"
        case .weekly:
            pattern["type"] = "weekly"
            pattern["daysOfWeek"] = names.isEmpty ? [Self.graphDays[calendar.component(.weekday, from: start) - 1]] : names
        case .monthly, .yearly:
            let yearly = rule.frequency == .yearly
            if let index {
                pattern["type"] = yearly ? "relativeYearly" : "relativeMonthly"
                pattern["daysOfWeek"] = names
                pattern["index"] = index
            } else {
                pattern["type"] = yearly ? "absoluteYearly" : "absoluteMonthly"
                pattern["dayOfMonth"] = day
            }
            if yearly { pattern["month"] = rule.months.first ?? calendar.component(.month, from: start) }
        }
        var range: CalendarFields = ["type": "noEnd", "startDate": CalendarRuleWords.day(start)]
        if let until = rule.until {
            range["type"] = "endDate"
            range["endDate"] = CalendarRuleWords.day(until)
        } else if let count = rule.count {
            range["type"] = "numbered"
            range["numberOfOccurrences"] = count
        }
        return ["pattern": pattern, "range": range]
    }

    func inverse(of patch: CalendarFields, before: CalendarFields) -> CalendarFields {
        var old: CalendarFields = [:]
        for key in patch.keys {
            switch key {
            case "start", "end":
                let zone = before[key == "start" ? "originalStartTimeZone" : "originalEndTimeZone"] as? String
                old[key] = restated(before[key] as? CalendarFields, zone: zone)
            case "location":
                // Writing one place replaces all of them, so all of them go back.
                if let all = before["locations"] as? [Any], !all.isEmpty { old["locations"] = all }
                else { old[key] = before[key] ?? ["displayName": ""] }
            case "body": old[key] = before[key] ?? ["contentType": "text", "content": ""]
            case "attendees": old[key] = before[key] ?? [Any]()
            case "isOnlineMeeting", "onlineMeetingProvider": continue
            default: old[key] = before[key] ?? NSNull()
            }
        }
        return old
    }

    /// A time read in UTC, said again in the event's own zone.
    private func restated(_ value: CalendarFields?, zone: String?) -> CalendarFields {
        guard let value, let zone, let held = TimeZone(identifier: zone),
              let time = value["dateTime"] as? String else { return value ?? [:] }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        guard let date = formatter.date(from: String(time.prefix(19))) else { return value }
        formatter.timeZone = held
        return ["dateTime": formatter.string(from: date), "timeZone": zone]
    }

    // MARK: - 3. WRITING

    func write(_ ref: CalendarWriteRef, _ patch: CalendarFields, mail: Bool) async throws -> CalendarFields {
        try http.object(await http.send("PATCH", url(ref.id), body: patch))
    }

    func insert(_ fields: CalendarFields, key: UUID, mail: Bool) async throws -> (CalendarWriteRef, CalendarFields) {
        var body = fields
        body["transactionId"] = key.uuidString
        let item = try http.object(await http.send("POST", calendarURL, body: body))
        guard let id = item["id"] as? String else { throw CalendarWriteError.unclear(CalendarCopy.Write.unreadable) }
        return (CalendarWriteRef(id: id), item)
    }

    /// Outlook has no way to ask for it. Sending the same `transactionId` again makes no second one.
    func inserted(key: UUID) async throws -> (CalendarWriteRef, CalendarFields)? { nil }

    func remove(_ ref: CalendarWriteRef, before: CalendarFields, mail: Bool) async throws {
        let hasGuests = !((before["attendees"] as? [Any]) ?? []).isEmpty
        let response = before["isOrganizer"] as? Bool != false && hasGuests && mail
            ? try await http.send("POST", url(ref.id, "/cancel"), body: ["comment": ""])
            : try await http.send("DELETE", url(ref.id))
        try http.check(response)
    }

    func restore(
        _ ref: CalendarWriteRef, before: CalendarFields, key: UUID, mail: Bool
    ) async throws -> CalendarWriteRef {
        var body: CalendarFields = [:]
        for field in Self.restorable {
            if let value = before[field], !(value is NSNull) { body[field] = value }
        }
        body["start"] = restated(before["start"] as? CalendarFields, zone: before["originalStartTimeZone"] as? String)
        body["end"] = restated(before["end"] as? CalendarFields, zone: before["originalEndTimeZone"] as? String)
        // A new id of its own, since the deleted event was made under the old one.
        let restoreKey = CalendarWriteKeys.restore(of: key)
        return try await insert(body, key: restoreKey, mail: false).0
    }

    func answer(
        _ ref: CalendarWriteRef, _ response: CalendarEventResponse, before: CalendarFields, mail: Bool
    ) async throws {
        let action: String
        switch response {
        case .accepted: action = "accept"
        case .tentative: action = "tentativelyAccept"
        case .declined: action = "decline"
        case .needsAction: throw CalendarWriteError.refused(CalendarCopy.Write.noUnanswer)
        }
        try http.check(await http.send("POST", url(ref.id, "/\(action)"), body: ["sendResponse": mail]))
    }

    func response(in fields: CalendarFields) -> CalendarEventResponse? {
        ((fields["responseStatus"] as? CalendarFields)?["response"] as? String)
            .map { CalendarEventResponse(graph: $0) }
    }

    func move(_ ref: CalendarWriteRef, to calendarID: String, mail: Bool) async throws -> CalendarWriteRef {
        throw CalendarWriteError.refused(CalendarCopy.Write.noMove)
    }

    // MARK: - 4. SERIES

    func startDate(of fields: CalendarFields) -> Date? {
        guard let time = (fields["start"] as? CalendarFields)?["dateTime"] as? String else { return nil }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(identifier: "UTC")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return formatter.date(from: String(time.prefix(19)))
    }

    func trim(_ series: CalendarFields, before date: Date) throws -> CalendarFields {
        guard var held = series["recurrence"] as? CalendarFields, let rule = heldRule(held), rule.count == nil,
              var range = held["range"] as? CalendarFields else {
            throw CalendarWriteError.refused(CalendarCopy.Write.keptRule)
        }
        range["type"] = "endDate"
        range["endDate"] = CalendarRuleWords.day(date.addingTimeInterval(-86_400))
        held["range"] = range
        return ["recurrence": held]
    }

    func continuation(
        of series: CalendarFields, draft: CalendarEventDraft, changes: CalendarFields
    ) throws -> CalendarFields {
        var body: CalendarFields = [:]
        for key in Self.restorable { body[key] = series[key] }
        body["locations"] = nil
        body["attendees"] = series["attendees"]
        if var held = series["recurrence"] as? CalendarFields, var range = held["range"] as? CalendarFields {
            range["startDate"] = CalendarRuleWords.day(draft.start)
            held["range"] = range
            body["recurrence"] = held
        }
        body["start"] = moment(draft.start, draft.isAllDay, zone: series["originalStartTimeZone"] as? String)
        body["end"] = moment(draft.end, draft.isAllDay, zone: series["originalEndTimeZone"] as? String)
        body["isAllDay"] = draft.isAllDay
        for (key, value) in changes where key != "start" && key != "end" { body[key] = value }
        return body
    }

    func event(_ ref: CalendarWriteRef, _ fields: CalendarFields) -> UnifiedCalendarEvent? {
        var fields = fields
        fields["id"] = ref.id
        if let body = fields["body"] as? CalendarFields, (body["contentType"] as? String)?.lowercased() == "html" {
            fields["body"] = ["content": CalendarOutlookBody.plain(body["content"] as? String ?? "")]
        }
        guard let data = try? JSONSerialization.data(withJSONObject: fields),
              let decoded = try? JSONDecoder().decode(MicrosoftGraphEvent.self, from: data) else { return nil }
        return UnifiedCalendarEvent(msEvent: decoded, calendar: calendar, accountEmail: accountEmail)
    }
}

// MARK: - 5. CREATE KEYS
/// A second create id that follows from the first, so trying a restore again makes no second copy.
enum CalendarWriteKeys {
    static func restore(of key: UUID) -> UUID {
        var bytes = key.uuid
        bytes.15 ^= 0xFF
        return UUID(uuid: bytes)
    }
}
