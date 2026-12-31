// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Write Google
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

// MARK: - 1. BACKEND
@MainActor
final class CalendarGoogleBackend: CalendarWriteBackend {
    private let http: CalendarWriteHTTP
    private let calendar: CalendarAccountCalendar
    /// Waits between the looks at a meeting link that is still being made.
    private let pause: () async -> Void
    private let timeZone: TimeZone
    private let base = "https://www.googleapis.com/calendar/v3"
    private static let linkLooks = 3

    let splitsNatively = false

    init(
        calendar: CalendarAccountCalendar, transport: @escaping CalendarHTTPTransport,
        token: @escaping (Bool) async throws -> String, timeZone: TimeZone = .current,
        pause: @escaping () async -> Void = { try? await Task.sleep(for: .seconds(1)) }
    ) {
        self.calendar = calendar
        http = CalendarWriteHTTP(provider: .google, transport: transport, token: token)
        self.timeZone = timeZone
        self.pause = pause
    }

    private func url(_ id: String? = nil, _ suffix: String = "", _ query: [(String, String)] = []) -> String {
        var path = "\(base)/calendars/\(CalendarWriteHTTP.pathEncode(calendar.id))/events"
        if let id { path += "/\(CalendarWriteHTTP.pathEncode(id))" }
        var components = URLComponents(string: path + suffix)!
        if !query.isEmpty { components.queryItems = query.map { URLQueryItem(name: $0.0, value: $0.1) } }
        return components.url!.absoluteString
    }

    private static func updates(_ mail: Bool) -> (String, String) { ("sendUpdates", mail ? "all" : "none") }

    func read(_ ref: CalendarWriteRef) async throws -> CalendarFields? {
        let response = try await http.send("GET", url(ref.id))
        if response.statusCode == 404 || response.statusCode == 410 { return nil }
        let item = try http.readObject(response)
        // Google still answers for a deleted event.
        return item["status"] as? String == "cancelled" ? nil : item
    }

    // MARK: - 2. ENCODING

    func encode(
        _ draft: CalendarEventDraft, _ fields: Set<CalendarWriteField>, before: CalendarFields?, key: UUID
    ) throws -> CalendarFields {
        var body: CalendarFields = [:]
        // The zone the moments are written in, worked out once so a patch that carries both the
        // times and the zone writes one word: a zone change writes the draft's zone, or this
        // Mac's when the draft names none; an ordinary edit keeps the zone the event holds.
        let writeZone = fields.contains(.timeZone) ? (draft.timeZone ?? timeZone) : draft.timeZone
        // A focus time or an out of office shows as busy, whatever the show-as field says.
        if CalendarScreenFormModel.isQuietType(draft.eventType),
           fields.contains(.eventType) || fields.contains(.availability) {
            body["transparency"] = "opaque"
        } else if fields.contains(.availability) {
            body["transparency"] = draft.availability == .free ? "transparent" : "opaque"
        }
        for field in fields {
            switch field {
            case .title: body["summary"] = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
            case .time:
                body["start"] = moment(draft.start, draft.isAllDay, held: before?["start"] as? CalendarFields, isNew: before == nil, zone: writeZone)
                body["end"] = moment(draft.end, draft.isAllDay, held: before?["end"] as? CalendarFields, isNew: before == nil, zone: writeZone)
            case .timeZone:
                // The zone rides with the times; a zone-only change rewrites them.
                body["start"] = moment(draft.start, draft.isAllDay, held: before?["start"] as? CalendarFields, isNew: before == nil, zone: writeZone)
                body["end"] = moment(draft.end, draft.isAllDay, held: before?["end"] as? CalendarFields, isNew: before == nil, zone: writeZone)
            case .eventType:
                if let type = draft.eventType {
                    body["eventType"] = type
                    // Google wants the type's own properties beside it, even when they are empty.
                    if type == "focusTime" { body["focusTimeProperties"] = CalendarFields() }
                    if type == "outOfOffice" { body["outOfOfficeProperties"] = CalendarFields() }
                }
            case .location: if before != nil || !draft.location.isEmpty { body["location"] = draft.location }
            case .notes: if before != nil || !draft.notes.isEmpty { body["description"] = draft.notes }
            case .guests: body["attendees"] = try attendees(draft.guests ?? [], before: before)
            case .repeats:
                if case .rule(let rule) = draft.repeats {
                    try checkKept(before)
                    body["recurrence"] = [CalendarRuleWords.line(rule, isAllDay: draft.isAllDay)]
                } else {
                    try checkKept(before)
                    body["recurrence"] = [String]()
                }
            case .availability:
                // Written once above, with the type's busy rule, so the two fields never race.
                break
            case .visibility: body["visibility"] = draft.isPrivate == true ? "private" : "default"
            case .reminders:
                body["reminders"] = [
                    "useDefault": false,
                    "overrides": (draft.reminders ?? []).map {
                        ["method": $0.byEmail ? "email" : "popup", "minutes": $0.minutesBefore] as CalendarFields
                    },
                ] as CalendarFields
            case .meetingLink:
                body["conferenceData"] = ["createRequest": [
                    "requestId": key.uuidString,
                    "conferenceSolutionKey": ["type": "hangoutsMeet"],
                ] as CalendarFields]
            }
        }
        return body
    }

    /// A rule with a part the repeat value cannot hold is never written over.
    private func checkKept(_ before: CalendarFields?) throws {
        guard let lines = before?["recurrence"] as? [String], !lines.isEmpty,
              CalendarRepeatRule(recurrence: lines) == nil else { return }
        throw CalendarWriteError.refused(CalendarCopy.Write.keptRule)
    }

    private func moment(_ date: Date, _ allDay: Bool, held: CalendarFields?, isNew: Bool,
                        zone: TimeZone? = nil) -> CalendarFields {
        var value: CalendarFields
        if allDay {
            value = ["date": CalendarRuleWords.day(date)]
            if !isNew { value["dateTime"] = NSNull(); value["timeZone"] = NSNull() }
        } else {
            // A series repeats in its own zone, which a move must not swap for this Mac's.
            value = [
                "dateTime": ISO8601DateFormatter().string(from: date),
                "timeZone": zone?.identifier ?? held?["timeZone"] as? String ?? timeZone.identifier,
            ]
            if !isNew { value["date"] = NSNull() }
        }
        return value
    }

    /// Google replaces the whole list, so every guest who stays goes back as read.
    private func attendees(_ guests: [CalendarDraftGuest], before: CalendarFields?) throws -> [CalendarFields] {
        if before?["attendeesOmitted"] as? Bool == true {
            throw CalendarWriteError.refused(CalendarCopy.Write.hiddenGuests)
        }
        let held = before?["attendees"] as? [CalendarFields] ?? []
        let byEmail = Dictionary(
            held.compactMap { entry in (entry["email"] as? String).map { ($0.lowercased(), entry) } },
            uniquingKeysWith: { first, _ in first })
        var list = held.filter {
            $0["self"] as? Bool == true || $0["organizer"] as? Bool == true || $0["resource"] as? Bool == true
        }
        var listed = Set(list.compactMap { ($0["email"] as? String)?.lowercased() })
        for guest in guests where listed.insert(guest.email.lowercased()).inserted {
            var entry = byEmail[guest.email.lowercased()] ?? ["email": guest.email]
            if guest.isOptional { entry["optional"] = true } else { entry["optional"] = nil }
            list.append(entry)
        }
        return list
    }

    func inverse(of patch: CalendarFields, before: CalendarFields) -> CalendarFields {
        var old: CalendarFields = [:]
        for key in patch.keys {
            switch key {
            case "start", "end":
                var value = before[key] as? CalendarFields ?? [:]
                if value["date"] == nil { value["date"] = NSNull() }
                if value["dateTime"] == nil { value["dateTime"] = NSNull() }
                if value["timeZone"] == nil { value["timeZone"] = NSNull() }
                old[key] = value
            case "summary", "location", "description": old[key] = before[key] ?? ""
            case "attendees", "recurrence": old[key] = before[key] ?? [Any]()
            case "transparency": old[key] = before[key] ?? "opaque"
            case "visibility": old[key] = before[key] ?? "default"
            case "reminders":
                var value = before[key] as? CalendarFields ?? ["useDefault": true]
                // A patch merges into the object, so the written overrides are cleared by name.
                if value["overrides"] == nil { value["overrides"] = [Any]() }
                old[key] = value
            case "conferenceData": old[key] = before[key] ?? NSNull()
            default: old[key] = before[key] ?? NSNull()
            }
        }
        return old
    }

    // MARK: - 3. WRITING

    func write(_ ref: CalendarWriteRef, _ patch: CalendarFields, mail: Bool) async throws -> CalendarFields {
        var query = [Self.updates(mail)]
        if patch["conferenceData"] != nil { query.append(("conferenceDataVersion", "1")) }
        let item = try http.object(await http.send("PATCH", url(ref.id, "", query), body: patch, matching: ref.etag))
        return await withLink(item, ref)
    }

    /// The id of a new event comes from the write itself, so a second try cannot make a second one.
    static func eventID(_ key: UUID) -> String {
        key.uuidString.replacingOccurrences(of: "-", with: "").lowercased()
    }

    func insert(_ fields: CalendarFields, key: UUID, mail: Bool) async throws -> (CalendarWriteRef, CalendarFields) {
        var body = fields
        body["id"] = Self.eventID(key)
        let response = try await http.send(
            "POST", url(nil, "", [("conferenceDataVersion", "1"), Self.updates(mail)]), body: body)
        if response.statusCode == 409, let made = try await inserted(key: key) {
            try Self.verifyInsert(made.1, fields: fields)
            return made
        }
        let item = try http.object(response)
        guard let id = item["id"] as? String else { throw CalendarWriteError.unclear(CalendarCopy.Write.unreadable) }
        let ref = CalendarWriteRef(id: id)
        return (ref, await withLink(item, ref))
    }

    static func verifyInsert(_ item: CalendarFields, fields: CalendarFields) throws {
        var current = item
        current["attendees"] = (item["attendees"] as? [CalendarFields])?.filter {
            $0["organizer"] as? Bool != true || $0["self"] as? Bool != true
        }
        var wanted = fields
        if wanted["attendees"] == nil { wanted["attendees"] = [CalendarFields]() }
        guard CalendarWriteValues.matches(current, wanted) else {
            throw CalendarWriteError.refused(CalendarCopy.Write.changedWhileSaving)
        }
    }

    func inserted(key: UUID) async throws -> (CalendarWriteRef, CalendarFields)? {
        let ref = CalendarWriteRef(id: Self.eventID(key))
        return try await read(ref).map { (ref, $0) }
    }

    /// A new meeting link is made after the answer, so the event is read again while it is pending.
    private func withLink(_ item: CalendarFields, _ ref: CalendarWriteRef) async -> CalendarFields {
        var item = item
        for _ in 0..<Self.linkLooks {
            let request = (item["conferenceData"] as? CalendarFields)?["createRequest"] as? CalendarFields
            guard (request?["status"] as? CalendarFields)?["statusCode"] as? String == "pending" else { break }
            await pause()
            // The event is written. A failed look only leaves the link to the next read.
            guard let next = try? await read(ref) else { break }
            item = next
        }
        return item
    }

    func remove(_ ref: CalendarWriteRef, before: CalendarFields, mail: Bool) async throws {
        let response = try await http.send("DELETE", url(ref.id, "", [Self.updates(mail)]), matching: before["etag"] as? String)
        if response.statusCode == 410 { return }
        try http.check(response)
    }

    func restore(
        _ ref: CalendarWriteRef, before: CalendarFields, key: UUID, mail: Bool
    ) async throws -> CalendarWriteRef {
        let current = try http.readObject(await http.send("GET", url(ref.id)))
        guard current["status"] as? String == "cancelled" else {
            throw CalendarWriteError.refused(CalendarCopy.Write.changedSince)
        }
        let status = before["status"] as? String ?? "confirmed"
        let restored = try http.object(await http.send(
            "PATCH", url(ref.id, "", [Self.updates(mail)]), body: ["status": status],
            matching: current["etag"] as? String))
        var result = ref
        result.etag = restored["etag"] as? String
        return result
    }

    func answer(
        _ ref: CalendarWriteRef, _ response: CalendarEventResponse, before: CalendarFields, mail: Bool
    ) async throws {
        guard let mine = (before["attendees"] as? [CalendarFields])?.first(where: { $0["self"] as? Bool == true }),
              let email = mine["email"] as? String else {
            throw CalendarWriteError.refused(CalendarCopy.Write.noAnswer)
        }
        // With the others omitted, Google changes only this entry.
        let body: CalendarFields = [
            "attendeesOmitted": true,
            "attendees": [["email": email, "responseStatus": response.rawValue]],
        ]
        _ = try http.object(await http.send("PATCH", url(ref.id, "", [Self.updates(mail)]), body: body, matching: before["etag"] as? String))
    }

    func response(in fields: CalendarFields) -> CalendarEventResponse? {
        let mine = (fields["attendees"] as? [CalendarFields])?.first { $0["self"] as? Bool == true }
        return (mine?["responseStatus"] as? String).flatMap(CalendarEventResponse.init(rawValue:))
    }

    func move(_ ref: CalendarWriteRef, to calendarID: String, mail: Bool) async throws -> CalendarWriteRef {
        let query = [("destination", calendarID), Self.updates(mail)]
        let moved = try http.object(await http.send("POST", url(ref.id, "/move", query), matching: ref.etag))
        var result = ref
        result.id = moved["id"] as? String ?? ref.id
        result.etag = moved["etag"] as? String
        return result
    }

    // MARK: - 4. SERIES

    func startDate(of fields: CalendarFields) -> Date? {
        let start = fields["start"] as? CalendarFields
        if let time = start?["dateTime"] as? String { return ISO8601DateFormatter().date(from: time) }
        return (start?["date"] as? String).flatMap(CalendarRuleWords.date)
    }

    func trim(_ series: CalendarFields, before date: Date) throws -> CalendarFields {
        guard let lines = series["recurrence"] as? [String],
              let rule = CalendarRepeatRule(recurrence: lines), rule.count == nil else {
            throw CalendarWriteError.refused(CalendarCopy.Write.keptRule)
        }
        let allDay = (series["start"] as? CalendarFields)?["date"] != nil
        let until = CalendarRuleWords.until(before: date, isAllDay: allDay)
        return ["recurrence": lines.map { line in
            guard line.hasPrefix("RRULE:") else { return line }
            let parts = line.dropFirst("RRULE:".count).split(separator: ";").filter { !$0.hasPrefix("UNTIL=") }
            return "RRULE:" + (parts.map(String.init) + ["UNTIL=\(until)"]).joined(separator: ";")
        }]
    }

    func continuation(
        of series: CalendarFields, draft: CalendarEventDraft, changes: CalendarFields
    ) throws -> CalendarFields {
        var body: CalendarFields = [:]
        for key in ["summary", "location", "description", "transparency", "visibility", "reminders", "recurrence",
                    "conferenceData"] {
            body[key] = series[key]
        }
        body["attendees"] = (series["attendees"] as? [CalendarFields])?.map { entry in
            entry.filter { ["email", "optional", "displayName"].contains($0.key) }
        }
        let isAllDay = draft.isAllDay
        body["start"] = moment(draft.start, isAllDay, held: series["start"] as? CalendarFields, isNew: true, zone: draft.timeZone)
        body["end"] = moment(draft.end, isAllDay, held: series["end"] as? CalendarFields, isNew: true, zone: draft.timeZone)
        for (key, value) in changes where key != "start" && key != "end" { body[key] = value }
        return body
    }

    func event(_ ref: CalendarWriteRef, _ fields: CalendarFields) -> UnifiedCalendarEvent? {
        guard var event = GoogleCalendarClient().parseEvent(fields, calendarID: calendar.id, canWrite: calendar.canWrite)
        else { return nil }
        event.accountID = calendar.accountID
        event.calendarName = calendar.name
        event.calendarColorHex = calendar.colorHex
        return event
    }
}

// MARK: - 5. RULE WORDS
/// Repeat rules and days as the providers write them.
enum CalendarRuleWords {
    private static let days = ["SU", "MO", "TU", "WE", "TH", "FR", "SA"]

    private static func formatter(_ format: String, _ zone: TimeZone? = nil) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        if let zone { formatter.timeZone = zone }
        formatter.dateFormat = format
        return formatter
    }

    static func day(_ date: Date) -> String { formatter("yyyy-MM-dd").string(from: date) }
    static func date(_ day: String) -> Date? { formatter("yyyy-MM-dd").date(from: day) }

    static func line(_ rule: CalendarRepeatRule, isAllDay: Bool) -> String {
        var parts = ["FREQ=\(rule.frequency.rawValue.uppercased())"]
        if rule.interval > 1 { parts.append("INTERVAL=\(rule.interval)") }
        if !rule.weekdays.isEmpty {
            parts.append("BYDAY=" + rule.weekdays.map { "\($0.ordinal.map(String.init) ?? "")\(days[$0.day - 1])" }
                .joined(separator: ","))
        }
        if !rule.daysOfMonth.isEmpty { parts.append("BYMONTHDAY=" + rule.daysOfMonth.map(String.init).joined(separator: ",")) }
        if !rule.months.isEmpty { parts.append("BYMONTH=" + rule.months.map(String.init).joined(separator: ",")) }
        if let count = rule.count { parts.append("COUNT=\(count)") }
        if let until = rule.until {
            parts.append("UNTIL=" + (isAllDay ? formatter("yyyyMMdd").string(from: until) : stamp(until)))
        }
        return "RRULE:" + parts.joined(separator: ";")
    }

    private static func stamp(_ date: Date) -> String {
        formatter("yyyyMMdd'T'HHmmss'Z'", TimeZone(identifier: "UTC")).string(from: date)
    }

    /// The last moment, or day, a series may reach so that `date` falls outside it.
    static func until(before date: Date, isAllDay: Bool) -> String {
        isAllDay
            ? formatter("yyyyMMdd").string(from: date.addingTimeInterval(-1))
            : stamp(date.addingTimeInterval(-1))
    }
}
