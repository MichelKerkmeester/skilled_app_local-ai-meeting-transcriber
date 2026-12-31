// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Write Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Every account, event and address here is invented. The provider is a fake behind the transport
// and the Mac's store is a fake too, so no test reaches a network or a calendar.
import EventKit
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

// MARK: Fakes

/// Holds invented events and answers as a provider would, or drops or refuses on demand.
@MainActor
final class FakeCalendarProvider {
    struct Request {
        let method: String
        let path: String
        let query: String
        let body: CalendarFields
        let ifMatch: String?
        let prefer: String?
    }

    var events: [String: CalendarFields] = [:]
    private(set) var requests: [Request] = []
    /// The next write is made and its answer is lost.
    var losesNextAnswer = false
    /// The next write is turned down with this status, and nothing is made.
    var refusesNext: Int?
    /// The error code that goes with a refusal.
    var refusalCode: String?
    /// Gives every Google write a new version, as the provider does.
    var incrementsETag = false
    private var version = 0
    private var transactions: [String: String] = [:]

    var writes: [Request] { requests.filter { $0.method != "GET" } }

    var transport: CalendarHTTPTransport {
        { [self] request in try await answer(request) }
    }

    private func reply(_ status: Int, _ object: CalendarFields = [:]) -> CalendarHTTPResponse {
        CalendarHTTPResponse(data: (try? JSONSerialization.data(withJSONObject: object)) ?? Data(), statusCode: status)
    }

    private func answer(_ request: URLRequest) throws -> CalendarHTTPResponse {
        let url = request.url!
        let body = request.httpBody.flatMap { try? JSONSerialization.jsonObject(with: $0) as? CalendarFields } ?? [:]
        let method = request.httpMethod ?? "GET"
        requests.append(Request(
            method: method, path: url.path, query: url.query ?? "", body: body,
            ifMatch: request.value(forHTTPHeaderField: "If-Match"),
            prefer: request.value(forHTTPHeaderField: "Prefer")))
        if method != "GET", let status = refusesNext {
            refusesNext = nil
            var error: CalendarFields = ["message": "Turned down"]
            error["code"] = refusalCode
            return reply(status, ["error": error])
        }
        var response = apply(method, url, body)
        if method != "GET", incrementsETag, url.path.hasPrefix("/calendar/") {
            version += 1
            var object = (try? JSONSerialization.jsonObject(with: response.data) as? CalendarFields) ?? [:]
            object["etag"] = "v\(version)"
            if let id = object["id"] as? String { events[id]?["etag"] = object["etag"] }
            response = reply(response.statusCode, object)
        }
        if method != "GET", losesNextAnswer {
            losesNextAnswer = false
            throw URLError(.networkConnectionLost)
        }
        return response
    }

    private func apply(_ method: String, _ url: URL, _ body: CalendarFields) -> CalendarHTTPResponse {
        let parts = url.path.split(separator: "/").map(String.init)
        guard let at = parts.lastIndex(of: "events") else { return reply(404) }
        let id = parts.count > at + 1 ? parts[at + 1] : nil
        let action = parts.count > at + 2 ? parts[at + 2] : nil
        let isGoogle = parts.first == "calendar"
        guard let id else {
            var item = body
            let key = body["transactionId"] as? String
            if let key, let made = transactions[key], let held = events[made] { return reply(201, held) }
            let newID = body["id"] as? String ?? "evt-\(events.count + 1)"
            if events[newID] != nil { return reply(409) }
            item["id"] = newID
            if isGoogle {
                item["status"] = "confirmed"
                item["organizer"] = ["self": true]
            } else {
                item["isOrganizer"] = true
            }
            events[newID] = item
            if let key { transactions[key] = newID }
            return reply(201, item)
        }
        guard var item = events[id] else { return reply(404) }
        switch (method, action) {
        case ("GET", _): return reply(200, item)
        case ("PATCH", _):
            if body["attendeesOmitted"] as? Bool == true {
                let change = (body["attendees"] as! [CalendarFields])[0]
                item["attendees"] = (item["attendees"] as! [CalendarFields]).map { entry in
                    entry["email"] as? String == change["email"] as? String
                        ? entry.merging(change) { _, new in new } : entry
                }
            } else {
                item = Self.merged(item, body)
            }
        case ("DELETE", _):
            if isGoogle { item["status"] = "cancelled" } else {
                events[id] = nil
                return reply(204)
            }
        case ("POST", "cancel"):
            events[id] = nil
            return reply(202)
        case ("POST", "accept"), ("POST", "decline"), ("POST", "tentativelyAccept"):
            let word = ["accept": "accepted", "decline": "declined"][action!] ?? "tentativelyAccepted"
            item["responseStatus"] = ["response": word]
        default: break
        }
        events[id] = item
        return reply(method == "DELETE" ? 204 : 200, item)
    }

    private static func merged(_ old: CalendarFields, _ patch: CalendarFields) -> CalendarFields {
        var result = old
        for (key, value) in patch {
            if value is NSNull {
                result[key] = nil
            } else if let inner = value as? CalendarFields, let held = result[key] as? CalendarFields {
                result[key] = merged(held, inner)
            } else {
                result[key] = value
            }
        }
        return result
    }
}

@MainActor
final class FakeMacStore: CalendarMacEventStore {
    var events: [String: CalendarFields] = [:]
    private(set) var saves: [(fields: CalendarFields, id: String?, span: EKSpan)] = []
    private(set) var removals: [(id: String, span: EKSpan)] = []
    var refuses = false

    func event(id: String, occurrence: Date?) -> CalendarFields? { events[id] }

    func save(_ fields: CalendarFields, id: String?, occurrence: Date?, span: EKSpan) throws -> String {
        if refuses { throw CalendarWriteError.failed("The store said no") }
        saves.append((fields, id, span))
        let newID = id ?? "mac-\(saves.count)"
        events[newID] = (events[newID] ?? [:]).merging(fields) { _, new in new }
        return newID
    }

    func remove(id: String, occurrence: Date?, span: EKSpan) throws {
        removals.append((id, span))
        events[id] = nil
    }
}

// MARK: Fixtures

@MainActor
enum WriteFixture {
    static let google = CalendarAccount(id: "google:me@example.com", email: "me@example.com", provider: .google)
    static let outlook = CalendarAccount(id: "ms:me@example.com", email: "me@example.com", provider: .microsoft)
    static let utc = TimeZone(identifier: "UTC")!

    static func calendar(_ account: String, role: String = "writer", meeting: String? = nil) -> CalendarAccountCalendar {
        CalendarAccountCalendar(
            id: "primary", accountID: account, name: "Sample", isPrimary: true, colorHex: nil, accessRole: role,
            onlineMeetingProvider: meeting)
    }

    static func date(_ text: String) -> Date { ISO8601DateFormatter().date(from: text)! }

    static func writer(_ provider: FakeCalendarProvider, mac: FakeMacStore? = nil) -> CalendarWriter {
        let store = mac ?? FakeMacStore()
        return CalendarWriter { account, calendar in
            switch account?.provider {
            case .google?:
                CalendarGoogleBackend(
                    calendar: calendar, transport: provider.transport, token: { _ in "token" }, timeZone: utc,
                    pause: {})
            case .microsoft?:
                CalendarMicrosoftBackend(
                    calendar: calendar, accountEmail: "me@example.com", transport: provider.transport,
                    token: { _ in "token" }, timeZone: utc)
            default:
                CalendarMacBackend(calendar: calendar, store: store)
            }
        }
    }

    static func googleEvent(guests: Bool = false, extra: CalendarFields = [:]) -> CalendarFields {
        var item: CalendarFields = [
            "id": "evt1", "status": "confirmed", "summary": "Sample review", "location": "Room 1",
            "description": "Agenda", "transparency": "opaque", "visibility": "default",
            "reminders": ["useDefault": true],
            "start": ["dateTime": "2027-01-11T10:00:00Z", "timeZone": "Europe/Oslo"],
            "end": ["dateTime": "2027-01-11T10:30:00Z", "timeZone": "Europe/Oslo"],
            "organizer": ["email": "me@example.com", "self": true],
        ]
        if guests {
            item["attendees"] = [
                ["email": "me@example.com", "self": true, "organizer": true, "responseStatus": "accepted"],
                ["email": "guest@example.com", "responseStatus": "tentative", "comment": "Late"],
            ]
        }
        return item.merging(extra) { _, new in new }
    }

    static func outlookEvent(guests: Bool = false, extra: CalendarFields = [:]) -> CalendarFields {
        var item: CalendarFields = [
            "id": "evt1", "subject": "Sample review", "isAllDay": false, "isOrganizer": true,
            "location": ["displayName": "Room 1"], "body": ["contentType": "html", "content": "<body><p>Agenda</p></body>"],
            "start": ["dateTime": "2027-01-11T10:00:00", "timeZone": "UTC"],
            "end": ["dateTime": "2027-01-11T10:30:00", "timeZone": "UTC"],
            "originalStartTimeZone": "UTC", "originalEndTimeZone": "UTC",
        ]
        if guests { item["attendees"] = [["emailAddress": ["address": "guest@example.com"], "type": "required"]] }
        return item.merging(extra) { _, new in new }
    }

    static func unified(google item: CalendarFields) -> UnifiedCalendarEvent {
        var event = GoogleCalendarClient().parseEvent(item, calendarID: "primary")!
        event.accountID = google.id
        return event
    }

    static func unified(outlook item: CalendarFields) -> UnifiedCalendarEvent {
        let data = try! JSONSerialization.data(withJSONObject: item)
        let decoded = try! JSONDecoder().decode(MicrosoftGraphEvent.self, from: data)
        var event = UnifiedCalendarEvent(
            msEvent: decoded, calendar: calendar(outlook.id), accountEmail: "me@example.com")!
        if (item["body"] as? CalendarFields)?["contentType"] as? String == "html" { event.notes = "Agenda" }
        return event
    }

    static func change(
        _ action: CalendarWriteAction, _ account: CalendarAccount = google, mail: Bool = false,
        span: CalendarWriteSpan = .occurrence, id: UUID = UUID()
    ) -> CalendarWriteChange {
        CalendarWriteChange(
            id: id, action: action, account: account, calendar: calendar(account.id), span: span, sendsMail: mail)
    }

    static func moved(_ event: UnifiedCalendarEvent, by seconds: TimeInterval = 3600) -> CalendarWriteAction {
        var draft = CalendarEventDraft(event)
        draft.start = event.startDate.addingTimeInterval(seconds)
        draft.end = event.endDate.addingTimeInterval(seconds)
        return .change(event, draft)
    }

    static func edited(_ event: UnifiedCalendarEvent, _ edit: (inout CalendarEventDraft) -> Void) -> CalendarWriteAction {
        var draft = CalendarEventDraft(event)
        edit(&draft)
        return .change(event, draft)
    }

    static func newDraft(guests: [String] = []) -> CalendarEventDraft {
        var draft = CalendarEventDraft()
        draft.title = "Sample review"
        draft.start = date("2027-01-11T10:00:00Z")
        draft.end = date("2027-01-11T10:30:00Z")
        if !guests.isEmpty { draft.guests = guests.map { CalendarDraftGuest(email: $0) } }
        return draft
    }

    static func same(_ a: CalendarFields, _ b: CalendarFields) -> Bool {
        NSDictionary(dictionary: a).isEqual(to: b)
    }

    static func failure(_ work: () async throws -> CalendarWriteReceipt) async -> CalendarWriteError? {
        do {
            _ = try await work()
            return nil
        } catch {
            return error as? CalendarWriteError
        }
    }
}

private func isUnclear(_ error: CalendarWriteError?) -> Bool {
    if case .unclear? = error { true } else { false }
}

private func isFailed(_ error: CalendarWriteError?) -> Bool {
    if case .failed? = error { true } else { false }
}

// MARK: Requests

@Suite("Calendar write requests")
@MainActor
struct CalendarWriteRequestTests {
    @Test("a move across the spring clock change shifts a series by a civil day")
    func seriesClock() async throws {
        let service = FakeCalendarProvider()
        service.events["root"] = WriteFixture.googleEvent(extra: ["id": "root", "recurrence": ["RRULE:FREQ=DAILY"]])
        let event = WriteFixture.unified(google: WriteFixture.googleEvent(extra: [
            "recurringEventId": "root", "start": ["dateTime": "2027-03-27T10:00:00Z"],
            "end": ["dateTime": "2027-03-27T10:30:00Z"]]))
        let action = WriteFixture.moved(event, by: 23 * 3600)
        _ = try await WriteFixture.writer(service).perform(WriteFixture.change(action, span: .series))
        let start = try #require(service.writes.first?.body["start"] as? CalendarFields)
        #expect(start["dateTime"] as? String == "2027-01-12T10:00:00Z")
    }

    @Test("a master with additional guests cannot be cancelled from a quiet exception")
    func seriesGuests() async throws {
        let service = FakeCalendarProvider()
        service.events["root"] = WriteFixture.googleEvent(guests: true, extra: ["id": "root"])
        let event = WriteFixture.unified(google: WriteFixture.googleEvent(extra: ["recurringEventId": "root"]))
        let error = await WriteFixture.failure {
            try await WriteFixture.writer(service).perform(WriteFixture.change(.delete(event), span: .series))
        }
        #expect(error == .refused(CalendarCopy.Write.changedWhileSaving))
        #expect(service.writes.isEmpty)
    }

    @Test("Google rejects stale edits, conditional failures and a changed undo target")
    func conditionalWrites() async throws {
        let service = FakeCalendarProvider()
        let writer = WriteFixture.writer(service)
        let item = WriteFixture.googleEvent(extra: ["etag": "v1"])
        let event = WriteFixture.unified(google: item)
        service.events["evt1"] = item
        service.events["evt1"]?["etag"] = "v2"
        let stale = await WriteFixture.failure { try await writer.perform(WriteFixture.change(.delete(event))) }
        #expect(stale == .refused(CalendarCopy.Write.changedWhileSaving))
        #expect(service.writes.isEmpty)
        service.events["evt1"] = item
        service.refusesNext = 412
        let conflict = await WriteFixture.failure {
            try await writer.perform(WriteFixture.change(WriteFixture.moved(event)))
        }
        #expect(conflict == .refused(CalendarCopy.Write.changedSince))
        #expect(service.writes.last?.ifMatch == "v1")
        _ = try await writer.perform(WriteFixture.change(WriteFixture.moved(event)))
        service.events["evt1"]?["etag"] = "v3"
        let undo = await WriteFixture.failure { try await writer.undo() }
        #expect(undo == .refused(CalendarCopy.Write.changedSince))
    }

    @Test("Google keeps room bookings when a person joins")
    func keepRoom() async throws {
        let service = FakeCalendarProvider()
        let room: CalendarFields = ["email": "sample-room", "resource": true, "responseStatus": "accepted"]
        let item = WriteFixture.googleEvent(extra: ["attendees": [room]])
        service.events["evt1"] = item
        let event = WriteFixture.unified(google: item)
        #expect(event.hasOtherGuests)
        let action = WriteFixture.edited(event) { $0.guests = [CalendarDraftGuest(email: "sample-guest")] }
        _ = try await WriteFixture.writer(service).perform(WriteFixture.change(action, mail: true))
        let list = try #require(service.writes.first?.body["attendees"] as? [CalendarFields])
        #expect(list.contains { WriteFixture.same($0, room) })
    }

    @Test("Google waits only for quota refusals")
    func quota() {
        let body = Data(#"{"error":{"errors":[{"reason":"rateLimitExceeded"}]}}"#.utf8)
        #expect(CalendarWriteHTTP.limited(403, body))
        #expect(CalendarWriteHTTP.limited(429, Data()))
        #expect(!CalendarWriteHTTP.limited(403, Data()))
        #expect(!CalendarWriteHTTP.limited(409, body))
    }

    @Test("a new Google event carries an id of its own and names the mail choice")
    func googleCreate() async throws {
        let provider = FakeCalendarProvider()
        let change = WriteFixture.change(.create(WriteFixture.newDraft(guests: ["guest@example.com"])), mail: true)
        _ = try await WriteFixture.writer(provider).perform(change)

        let sent = try #require(provider.writes.first)
        #expect(sent.method == "POST")
        #expect(sent.path == "/calendar/v3/calendars/primary/events")
        #expect(sent.query == "conferenceDataVersion=1&sendUpdates=all")
        #expect(WriteFixture.same(sent.body, [
            "id": CalendarGoogleBackend.eventID(change.id), "summary": "Sample review",
            "start": ["dateTime": "2027-01-11T10:00:00Z", "timeZone": WriteFixture.utc.identifier],
            "end": ["dateTime": "2027-01-11T10:30:00Z", "timeZone": WriteFixture.utc.identifier],
            "attendees": [["email": "guest@example.com"]],
        ]))
    }

    @Test("a moved event sends only its times and keeps the zone of its series")
    func googleMove() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent()
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        _ = try await WriteFixture.writer(provider).perform(WriteFixture.change(WriteFixture.moved(event)))

        let sent = try #require(provider.writes.first)
        #expect(sent.query == "sendUpdates=none")
        #expect(sent.body.keys.sorted() == ["end", "start"])
        #expect((sent.body["start"] as? CalendarFields)?["timeZone"] as? String == "Europe/Oslo")
    }

    @Test("a Google answer changes only the own guest entry")
    func googleAnswer() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent(guests: true)
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        _ = try await WriteFixture.writer(provider).perform(WriteFixture.change(.answer(event, .declined)))

        #expect(WriteFixture.same(try #require(provider.writes.first).body, [
            "attendeesOmitted": true,
            "attendees": [["email": "me@example.com", "responseStatus": "declined"]],
        ]))
        let guests = provider.events["evt1"]?["attendees"] as? [CalendarFields]
        #expect(guests?.last?["comment"] as? String == "Late")
    }

    @Test("an added guest keeps what Google holds about the others")
    func googleGuests() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent(guests: true)
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        let action = WriteFixture.edited(event) { draft in
            draft.guests = ["me@example.com", "guest@example.com", "new@example.com"].map { CalendarDraftGuest(email: $0) }
        }
        _ = try await WriteFixture.writer(provider).perform(WriteFixture.change(action))

        let sent = try #require(provider.writes.first?.body["attendees"] as? [CalendarFields])
        #expect(sent.compactMap { $0["email"] as? String } == ["me@example.com", "guest@example.com", "new@example.com"])
        #expect(sent[1]["comment"] as? String == "Late")
    }

    @Test("each field of an edit sends only its own keys")
    func googleFields() async throws {
        let cases: [(String, (inout CalendarEventDraft) -> Void, [String])] = [
            ("title", { $0.title = "A different title" }, ["summary"]),
            ("place", { $0.location = "Room 2" }, ["location"]),
            ("notes", { $0.notes = "A different agenda" }, ["description"]),
            ("repeat", { $0.repeats = .rule(CalendarRepeatRule(frequency: .daily)) }, ["recurrence"]),
        ]
        for (field, edit, keys) in cases {
            let provider = FakeCalendarProvider()
            provider.events["evt1"] = WriteFixture.googleEvent()
            let event = WriteFixture.unified(google: provider.events["evt1"]!)
            _ = try await WriteFixture.writer(provider).perform(WriteFixture.change(WriteFixture.edited(event, edit)))
            let sent = try #require(provider.writes.first, "no write for \(field)")
            #expect(sent.body.keys.sorted() == keys, "\(field)")
        }
        // A video link of its own, on a calendar that makes one.
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent()
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        var change = WriteFixture.change(WriteFixture.edited(event) { $0.addMeet = true })
        change.calendar = WriteFixture.calendar(WriteFixture.google.id, meeting: "hangoutsMeet")
        _ = try await WriteFixture.writer(provider).perform(change)
        let sent = try #require(provider.writes.first)
        #expect(sent.body.keys.sorted() == ["conferenceData"])
    }

    @Test("a change of calendar moves the event and patches nothing else")
    func googleMoveCalendar() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent()
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        var change = WriteFixture.change(WriteFixture.edited(event) { _ in })
        change.moveTo = CalendarAccountCalendar(
            id: "second", accountID: WriteFixture.google.id, name: "Second", isPrimary: false,
            colorHex: nil, accessRole: "writer", onlineMeetingProvider: nil)
        _ = try await WriteFixture.writer(provider).perform(change)
        let moved = try #require(provider.writes.first)
        #expect(moved.method == "POST" && moved.path.hasSuffix("/evt1/move"))
        #expect(moved.query == "destination=second&sendUpdates=none")
        #expect(provider.writes.count == 1, "a move patches no field")
    }

    @Test("a pending meeting link is read again")
    func pendingLink() async throws {
        let provider = FakeCalendarProvider()
        var draft = WriteFixture.newDraft()
        draft.addMeet = true
        var change = WriteFixture.change(.create(draft))
        change.calendar = WriteFixture.calendar(WriteFixture.google.id, meeting: "hangoutsMeet")
        let pending: CalendarFields = ["createRequest": ["status": ["statusCode": "pending"]]]
        _ = try await WriteFixture.writer(provider).perform(change)
        let id = CalendarGoogleBackend.eventID(change.id)
        #expect(provider.events[id]?["conferenceData"] != nil)

        provider.events[id]?["conferenceData"] = pending
        let backend = CalendarGoogleBackend(
            calendar: change.calendar, transport: provider.transport, token: { _ in "token" }, pause: {})
        let before = provider.requests.count
        _ = try await backend.write(CalendarWriteRef(id: id), ["summary": "Again"], mail: false)
        #expect(provider.requests.count - before == 4)
    }

    @Test("a calendar that names no Meet makes no meeting link")
    func noMeet() async {
        let provider = FakeCalendarProvider()
        var draft = WriteFixture.newDraft()
        draft.addMeet = true
        let error = await WriteFixture.failure { try await WriteFixture.writer(provider).perform(WriteFixture.change(.create(draft))) }
        #expect(error == .refused(CalendarCopy.Write.noMeetingLink))
        #expect(provider.requests.isEmpty)
        let entry: [String: Any] = [
            "id": "primary", "conferenceProperties": ["allowedConferenceSolutionTypes": ["hangoutsMeet"]],
        ]
        #expect(GoogleCalendarClient.parseCalendarListEntry(entry)?.meetingProvider == "hangoutsMeet")
    }

    @Test("an all day event of one day ends on the next")
    func allDay() async throws {
        let provider = FakeCalendarProvider()
        var draft = WriteFixture.newDraft()
        draft.isAllDay = true
        draft.start = Calendar.current.startOfDay(for: draft.start)
        draft.end = draft.start
        _ = try await WriteFixture.writer(provider).perform(WriteFixture.change(.create(draft)))

        let body = try #require(provider.writes.first).body
        #expect((body["start"] as? CalendarFields)?["date"] as? String == CalendarRuleWords.day(draft.start))
        #expect((body["end"] as? CalendarFields)?["date"] as? String
            == CalendarRuleWords.day(draft.start.addingTimeInterval(86_400)))
    }

    @Test("an Outlook change sends only what changed, to the event alone")
    func outlookKeeps() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.outlookEvent()
        let event = WriteFixture.unified(outlook: provider.events["evt1"]!)
        let action = WriteFixture.edited(event) { $0.title = "Sample planning" }
        _ = try await WriteFixture.writer(provider).perform(WriteFixture.change(action, WriteFixture.outlook))

        let sent = try #require(provider.writes.first)
        #expect(sent.method == "PATCH")
        #expect(sent.path == "/v1.0/me/events/evt1")
        #expect(WriteFixture.same(sent.body, ["subject": "Sample planning"]))
        #expect(provider.requests.first?.prefer?.contains("body-content-type=\"html\"") == true)
    }

    @Test("a new Outlook event carries a transaction id")
    func outlookCreate() async throws {
        let provider = FakeCalendarProvider()
        let change = WriteFixture.change(.create(WriteFixture.newDraft()), WriteFixture.outlook)
        _ = try await WriteFixture.writer(provider).perform(change)

        let sent = try #require(provider.writes.first)
        #expect(sent.path == "/v1.0/me/calendars/primary/events")
        #expect(sent.body["transactionId"] as? String == change.id.uuidString)
    }

    @Test("text added to a formatted Teams description leaves what stood there")
    func outlookBody() async throws {
        let teams = "<html><body><p><b>Agenda</b></p><div>Join the meeting</div></body></html>"
        let held: CalendarFields = ["contentType": "html", "content": teams]
        let written = CalendarOutlookBody.rewritten(
            held, isMeeting: true, from: CalendarOutlookBody.plain(teams),
            to: "Agenda Join the meeting\nBring the plan")
        #expect((written?["content"] as? String)
            == teams.replacingOccurrences(of: "</body>", with: "<p>Bring the plan</p></body>"))
        #expect(CalendarOutlookBody.rewritten(held, isMeeting: true, from: "Agenda Join the meeting", to: "Other") == nil)

        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.outlookEvent(extra: ["body": held, "isOnlineMeeting": true])
        var event = WriteFixture.unified(outlook: provider.events["evt1"]!)
        event.notes = "Agenda Join the meeting"
        let action = WriteFixture.edited(event) { $0.notes = "Other" }
        let error = await WriteFixture.failure {
            try await WriteFixture.writer(provider).perform(WriteFixture.change(action, WriteFixture.outlook))
        }
        #expect(error == .refused(CalendarCopy.Write.keptBody))
        #expect(provider.writes.isEmpty)
    }

    @Test("a Mac event is saved with the span asked for")
    func mac() async throws {
        let store = FakeMacStore()
        let start = WriteFixture.date("2027-01-11T10:00:00Z")
        store.events["mac-1"] = [
            "title": "Sample review", "start": start.timeIntervalSince1970,
            "end": start.timeIntervalSince1970 + 1800, "isAllDay": false, "recurrence": "RRULE:FREQ=WEEKLY",
        ]
        var event = UnifiedCalendarEvent(
            id: "mac-1", title: "Sample review", startDate: start, endDate: start.addingTimeInterval(1800),
            isAllDay: false, source: .eventKit)
        event.calendarOccurrence = CalendarOccurrenceReference(
            provider: .eventKit, calendarID: nil, eventID: "mac-1", originalStartTime: start)
        event.canModify = true
        event.isRecurring = true
        var change = WriteFixture.change(WriteFixture.moved(event), span: .following)
        change.account = nil
        _ = try await WriteFixture.writer(FakeCalendarProvider(), mac: store).perform(change)

        let save = try #require(store.saves.first)
        #expect(save.span == .futureEvents)
        #expect(save.fields.keys.sorted() == ["end", "isAllDay", "start"])
        #expect(CalendarMonitor.isChangeable(calendarAllowsChanges: true, organizerIsMe: nil))
        #expect(!CalendarMonitor.isChangeable(calendarAllowsChanges: true, organizerIsMe: false))
        #expect(!CalendarMonitor.isChangeable(calendarAllowsChanges: false, organizerIsMe: true))
    }

    @Test("a dragged copy is a new event without guests")
    func copyProposal() throws {
        let event = WriteFixture.unified(google: WriteFixture.googleEvent(guests: true, extra: ["visibility": "private"]))
        let slot = CalendarEditSlot(start: event.startDate, end: event.endDate)
        let proposal = CalendarEditProposal(kind: .move, event: event, new: slot, isCopy: true)
        let change = try #require(CalendarWriteChange(
            proposal: proposal, account: WriteFixture.google, calendar: WriteFixture.calendar(WriteFixture.google.id)))
        #expect(change.id == proposal.id)
        guard case .create(let draft) = change.action else {
            Issue.record("A copy has to create")
            return
        }
        #expect(draft.guests == nil)
        #expect(draft.isPrivate == true)
    }
}

// MARK: Mail

@Suite("Calendar write mail")
@MainActor
struct CalendarWriteMailTests {
    @Test("Outlook refuses to invite or cancel without the choice to mail")
    func outlookRefuses() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.outlookEvent(guests: true)
        let event = WriteFixture.unified(outlook: provider.events["evt1"]!)
        let writer = WriteFixture.writer(provider)
        let create = WriteFixture.change(.create(WriteFixture.newDraft(guests: ["guest@example.com"])), WriteFixture.outlook)
        let delete = WriteFixture.change(.delete(event), WriteFixture.outlook)

        #expect(await WriteFixture.failure { try await writer.perform(create) } == .refused(CalendarCopy.Write.outlookMails))
        #expect(await WriteFixture.failure { try await writer.perform(delete) } == .refused(CalendarCopy.Write.outlookMails))
        #expect(provider.requests.isEmpty)

        var chosen = delete
        chosen.sendsMail = true
        _ = try await writer.perform(chosen)
        #expect(provider.writes.first?.path == "/v1.0/me/events/evt1/cancel")
    }

    @Test("an Outlook answer says whether to mail")
    func outlookAnswer() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.outlookEvent(
            guests: true, extra: ["isOrganizer": false, "responseStatus": ["response": "notResponded"]])
        let event = WriteFixture.unified(outlook: provider.events["evt1"]!)
        _ = try await WriteFixture.writer(provider).perform(WriteFixture.change(.answer(event, .accepted), WriteFixture.outlook))
        #expect(WriteFixture.same(try #require(provider.writes.first).body, ["sendResponse": false]))
    }

    @Test("a Mac event with guests is left alone without the choice")
    func macRefuses() async {
        let store = FakeMacStore()
        var event = UnifiedCalendarEvent(
            id: "mac-1", title: "Sample", startDate: Date(), endDate: Date().addingTimeInterval(1800),
            isAllDay: false, source: .eventKit)
        event.canModify = true
        event.attendees = [CalendarAttendee(
            identifier: "guest@example.com", displayName: "Guest", emailAddress: "guest@example.com")!]
        var change = WriteFixture.change(.delete(event))
        change.account = nil
        let error = await WriteFixture.failure { try await WriteFixture.writer(FakeCalendarProvider(), mac: store).perform(change) }
        #expect(error == .refused(CalendarCopy.Write.mayMail))
        #expect(store.saves.isEmpty && store.removals.isEmpty)
    }

    @Test("a quiet Google change says who may miss it")
    func googleQuiet() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent(guests: true)
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        let receipt = try await WriteFixture.writer(provider).perform(WriteFixture.change(WriteFixture.moved(event)))
        #expect(provider.writes.first?.query == "sendUpdates=none")
        #expect(receipt.note == CalendarCopy.Write.quietLimit)
    }

    @Test("this and following stays off until it is tried")
    func followingOff() async {
        let provider = FakeCalendarProvider()
        var event = WriteFixture.unified(google: WriteFixture.googleEvent())
        event.isRecurring = true
        let error = await WriteFixture.failure {
            try await WriteFixture.writer(provider).perform(WriteFixture.change(WriteFixture.moved(event), span: .following))
        }
        #expect(error == .refused(CalendarCopy.Write.noFollowing))
        #expect(provider.requests.isEmpty)
    }
}

// MARK: Undo

@Suite("Calendar write undo")
@MainActor
struct CalendarWriteUndoTests {
    @Test("Google undo restores the optional flag even if the addresses stayed the same")
    func optionalGuest() async throws {
        let service = FakeCalendarProvider()
        let writer = WriteFixture.writer(service)
        let item = WriteFixture.googleEvent(guests: true)
        service.events["evt1"] = item
        let event = WriteFixture.unified(google: item)
        let action = WriteFixture.edited(event) {
            $0.guests = event.guests.map { CalendarDraftGuest(email: $0.email, isOptional: !$0.isSelf) }
        }
        _ = try await writer.perform(WriteFixture.change(action))
        _ = try await writer.undo()
        #expect(service.writes.count == 2)
        #expect(WriteFixture.same(try #require(service.events["evt1"]), item))
    }

    @Test("undo of delete leaves an outside restore alone")
    func restoredElsewhere() async throws {
        let service = FakeCalendarProvider()
        let writer = WriteFixture.writer(service)
        let item = WriteFixture.googleEvent(extra: ["status": "tentative"])
        service.events["evt1"] = item
        _ = try await writer.perform(WriteFixture.change(.delete(WriteFixture.unified(google: item))))
        service.events["evt1"] = item
        let error = await WriteFixture.failure { try await writer.undo() }
        #expect(error == .refused(CalendarCopy.Write.changedSince))
        #expect(service.writes.count == 1)
    }

    @Test("undo of a move and of an edit gives back exactly what stood there")
    func revert() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent()
        let original = provider.events["evt1"]!
        let writer = WriteFixture.writer(provider)
        let event = WriteFixture.unified(google: original)

        _ = try await writer.perform(WriteFixture.change(WriteFixture.moved(event)))
        _ = try await writer.undo()
        #expect(WriteFixture.same(provider.events["evt1"]!, original))

        let edit = WriteFixture.edited(event) {
            $0.title = "Other"
            $0.location = ""
            $0.notes = "New"
            $0.availability = .free
            $0.isPrivate = true
            $0.reminders = [CalendarReminder(minutesBefore: 5)]
        }
        _ = try await writer.perform(WriteFixture.change(edit))
        #expect(!WriteFixture.same(provider.events["evt1"]!, original))
        _ = try await writer.undo()
        #expect(provider.events["evt1"]?["summary"] as? String == "Sample review")
        #expect(provider.events["evt1"]?["location"] as? String == "Room 1")
        #expect(provider.events["evt1"]?["description"] as? String == "Agenda")
        #expect(provider.events["evt1"]?["transparency"] as? String == "opaque")
        #expect(provider.events["evt1"]?["visibility"] as? String == "default")
        #expect((provider.events["evt1"]?["reminders"] as? CalendarFields)?["useDefault"] as? Bool == true)
        #expect(writer.undoNeed == .nothing)
    }

    @Test("undo of an Outlook move gives back the times")
    func outlookRevert() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.outlookEvent()
        let original = provider.events["evt1"]!
        let writer = WriteFixture.writer(provider)
        _ = try await writer.perform(WriteFixture.change(WriteFixture.moved(WriteFixture.unified(outlook: original)), WriteFixture.outlook))
        _ = try await writer.undo()
        #expect(WriteFixture.same(provider.events["evt1"]!, original))
    }

    @Test("undo of a create removes the event")
    func create() async throws {
        let provider = FakeCalendarProvider()
        let writer = WriteFixture.writer(provider)
        let change = WriteFixture.change(.create(WriteFixture.newDraft()))
        _ = try await writer.perform(change)
        _ = try await writer.undo()
        #expect(provider.events[CalendarGoogleBackend.eventID(change.id)]?["status"] as? String == "cancelled")
    }

    @Test("Google restores a deleted event and Outlook makes a new one without guests")
    func delete() async throws {
        let google = FakeCalendarProvider()
        google.events["evt1"] = WriteFixture.googleEvent()
        let writer = WriteFixture.writer(google)
        _ = try await writer.perform(WriteFixture.change(.delete(WriteFixture.unified(google: google.events["evt1"]!))))
        #expect(google.events["evt1"]?["status"] as? String == "cancelled")
        _ = try await writer.undo()
        #expect(WriteFixture.same(google.events["evt1"]!, WriteFixture.googleEvent()))

        let outlook = FakeCalendarProvider()
        outlook.events["evt1"] = WriteFixture.outlookEvent(guests: true)
        let other = WriteFixture.writer(outlook)
        let event = WriteFixture.unified(outlook: outlook.events["evt1"]!)
        _ = try await other.perform(WriteFixture.change(.delete(event), WriteFixture.outlook, mail: true))
        #expect(other.undoNeed == .newEvent(CalendarCopy.Write.undoNewEvent))
        let receipt = try await other.undo()
        let made = try #require(receipt.eventID)
        #expect(receipt.replacedEventID == "evt1")
        #expect(outlook.events[made]?["subject"] as? String == "Sample review")
        #expect(outlook.events[made]?["attendees"] == nil)
    }

    @Test("a write that mailed guests is not undone without asking again")
    func mailed() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent(guests: true)
        let writer = WriteFixture.writer(provider)
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        _ = try await writer.perform(WriteFixture.change(WriteFixture.moved(event), mail: true))
        #expect(writer.undoNeed == .mail(CalendarCopy.Write.undoMails))
        let count = provider.requests.count
        #expect(await WriteFixture.failure { try await writer.undo() } == .refused(CalendarCopy.Write.undoMails))
        #expect(provider.requests.count == count)
        _ = try await writer.undo(sendsMail: true)
        #expect(provider.writes.last?.query == "sendUpdates=all")
    }

    @Test("undo does not write over a change made elsewhere")
    func changedElsewhere() async throws {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent()
        let writer = WriteFixture.writer(provider)
        _ = try await writer.perform(
            WriteFixture.change(WriteFixture.moved(WriteFixture.unified(google: provider.events["evt1"]!))))
        provider.events["evt1"]?["start"] = ["dateTime": "2027-01-12T09:00:00Z"]
        let error = await WriteFixture.failure { try await writer.undo() }
        #expect(error == .refused(CalendarCopy.Write.changedSince))
        #expect(provider.writes.count == 1)
    }

    @Test("an outside change between two writes still stops the older undo")
    func outsideChangeBreaksTheVersionChain() async throws {
        let provider = FakeCalendarProvider()
        provider.incrementsETag = true
        let item = WriteFixture.googleEvent(extra: ["etag": "v0"])
        provider.events["evt1"] = item
        let writer = WriteFixture.writer(provider)
        let first = WriteFixture.unified(google: item)
        _ = try await writer.perform(WriteFixture.change(WriteFixture.edited(first) { $0.title = "Mine 1" }))

        provider.events["evt1"]?["etag"] = "theirs"
        provider.events["evt1"]?["location"] = "Their room"
        let second = WriteFixture.unified(google: provider.events["evt1"]!)
        _ = try await writer.perform(WriteFixture.change(WriteFixture.edited(second) { $0.title = "Mine 2" }))
        _ = try await writer.undo()

        let error = await WriteFixture.failure { try await writer.undo() }
        #expect(error == .refused(CalendarCopy.Write.changedSince))
        #expect(provider.writes.count == 3, "the older undo wrote over the outside change")
    }

    @Test("two of our writes undo one after the other while the version chain is unbroken")
    func unbrokenVersionChainUndoesTwice() async throws {
        let provider = FakeCalendarProvider()
        provider.incrementsETag = true
        let item = WriteFixture.googleEvent(extra: ["etag": "v0"])
        provider.events["evt1"] = item
        let writer = WriteFixture.writer(provider)
        let first = WriteFixture.unified(google: item)
        _ = try await writer.perform(WriteFixture.change(WriteFixture.edited(first) { $0.title = "Mine 1" }))
        let second = WriteFixture.unified(google: provider.events["evt1"]!)
        _ = try await writer.perform(WriteFixture.change(WriteFixture.edited(second) { $0.title = "Mine 2" }))

        _ = try await writer.undo()
        _ = try await writer.undo()
        #expect(provider.events["evt1"]?["summary"] as? String == "Sample review")
        #expect(writer.undoNeed == .nothing)
        #expect(provider.writes.count == 4)
    }

    @Test("a repeat rule the value cannot hold is never written")
    func keptRule() async throws {
        let rule = ["RRULE:FREQ=MONTHLY;BYDAY=MO,TU;BYSETPOS=1"]
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent(extra: ["recurrence": rule])
        var event = WriteFixture.unified(google: provider.events["evt1"]!)
        event.isRecurring = true
        let writer = WriteFixture.writer(provider)
        let change = WriteFixture.edited(event) { $0.repeats = .rule(CalendarRepeatRule(frequency: .daily)) }
        let error = await WriteFixture.failure { try await writer.perform(WriteFixture.change(change, span: .series)) }
        #expect(error == .refused(CalendarCopy.Write.keptRule))
        #expect(provider.writes.isEmpty)

        _ = try await writer.perform(WriteFixture.change(WriteFixture.edited(event) { $0.title = "Other" }, span: .series))
        #expect(provider.writes.first?.body.keys.sorted() == ["summary"])
        #expect(provider.events["evt1"]?["recurrence"] as? [String] == rule)
    }

    @Test("a split series that fails half way is reported and can be taken back")
    func halfSplit() async throws {
        let rule = ["RRULE:FREQ=WEEKLY"]
        let series = WriteFixture.googleEvent(extra: ["id": "series1", "recurrence": rule])
        let provider = FakeCalendarProvider()
        provider.events["series1"] = series
        var event = WriteFixture.unified(google: WriteFixture.googleEvent(extra: [
            "id": "series1_2", "recurringEventId": "series1",
            "start": ["dateTime": "2027-01-18T10:00:00Z"], "end": ["dateTime": "2027-01-18T10:30:00Z"],
        ]))
        event.isRecurring = true
        let change = WriteFixture.change(WriteFixture.moved(event), span: .following)

        // The first write goes through and the create after it is turned down.
        var refused = false
        let failing = CalendarWriter { _, calendar in
            CalendarGoogleBackend(calendar: calendar, transport: { request in
                if request.httpMethod == "POST", !refused {
                    refused = true
                    return CalendarHTTPResponse(data: Data(), statusCode: 400)
                }
                return try await provider.transport(request)
            }, token: { _ in "token" }, pause: {})
        }
        failing.allowsSplit = true
        let error = await WriteFixture.failure { try await failing.perform(change) }
        guard case .partial(let done, _)? = error else {
            Issue.record("Expected a partial result")
            return
        }
        #expect(done == CalendarCopy.Write.seriesEnded)
        #expect(provider.events["series1"]?["recurrence"] as? [String] == ["RRULE:FREQ=WEEKLY;UNTIL=20270118T095959Z"])

        _ = try await failing.perform(change)
        #expect(provider.writes.filter { $0.method == "PATCH" }.count == 1)
        #expect(provider.events.count == 2)
        _ = try await failing.undo()
        #expect(provider.events["series1"]?["recurrence"] as? [String] == rule)
        #expect(provider.events[CalendarGoogleBackend.eventID(change.id)]?["status"] as? String == "cancelled")
    }
}

// MARK: Failure and retry

@Suite("Calendar write retry")
@MainActor
struct CalendarWriteRetryTests {
    @Test("an unmade Meet link is not a successful retry")
    func retryLink() async throws {
        let service = FakeCalendarProvider()
        service.events["evt1"] = WriteFixture.googleEvent()
        let event = WriteFixture.unified(google: service.events["evt1"]!)
        var change = WriteFixture.change(WriteFixture.edited(event) { $0.addMeet = true })
        change.calendar = WriteFixture.calendar(WriteFixture.google.id, meeting: "hangoutsMeet")
        let writer = WriteFixture.writer(service)
        service.refusesNext = 500
        _ = await WriteFixture.failure { try await writer.perform(change) }
        _ = try await writer.perform(change)
        #expect(service.writes.count == 2)
        #expect(service.events["evt1"]?["conferenceData"] != nil)
    }

    @Test("an unrelated event with the proposed id cannot become an undo target")
    func collision() async throws {
        let service = FakeCalendarProvider()
        let writer = WriteFixture.writer(service)
        let change = WriteFixture.change(.create(WriteFixture.newDraft()))
        let id = CalendarGoogleBackend.eventID(change.id)
        service.events[id] = WriteFixture.googleEvent(extra: ["id": id, "summary": "Other"])
        let failure = await WriteFixture.failure { try await writer.perform(change) }
        #expect(failure == .refused(CalendarCopy.Write.changedWhileSaving))
        #expect(writer.undoNeed == .nothing)
    }

    @Test("a lost optional guest change must really have landed before retry is skipped")
    func optionalRetry() async throws {
        let service = FakeCalendarProvider()
        let writer = WriteFixture.writer(service)
        let item = WriteFixture.googleEvent(guests: true)
        service.events["evt1"] = item
        let event = WriteFixture.unified(google: item)
        let action = WriteFixture.edited(event) {
            $0.guests = event.guests.map { CalendarDraftGuest(email: $0.email, isOptional: !$0.isSelf) }
        }
        let change = WriteFixture.change(action)
        service.refusesNext = 500
        _ = await WriteFixture.failure { try await writer.perform(change) }
        _ = try await writer.perform(change)
        #expect(service.writes.count == 2)
    }

    @Test("a refused write fails with the reason and leaves the event as it was")
    func refused() async {
        let provider = FakeCalendarProvider()
        provider.events["evt1"] = WriteFixture.googleEvent()
        provider.refusesNext = 403
        let writer = WriteFixture.writer(provider)
        let event = WriteFixture.unified(google: provider.events["evt1"]!)
        let error = await WriteFixture.failure { try await writer.perform(WriteFixture.change(WriteFixture.moved(event))) }
        #expect(error == .failed(CalendarCopy.Write.refused("Google", "Turned down")))
        #expect(WriteFixture.same(provider.events["evt1"]!, WriteFixture.googleEvent()))
        #expect(writer.undoNeed == .nothing)
    }

    @Test("a server error and a lost Mac save are never a success")
    func unclear() async {
        let provider = FakeCalendarProvider()
        provider.refusesNext = 500
        let error = await WriteFixture.failure {
            try await WriteFixture.writer(provider).perform(WriteFixture.change(.create(WriteFixture.newDraft())))
        }
        #expect(isUnclear(error))

        let store = FakeMacStore()
        store.refuses = true
        var change = WriteFixture.change(.create(WriteFixture.newDraft()))
        change.account = nil
        let mac = await WriteFixture.failure { try await WriteFixture.writer(provider, mac: store).perform(change) }
        #expect(isFailed(mac))
    }

    @Test("a lost answer to a create makes one event on Google and on Outlook")
    func createOnce() async throws {
        for account in [WriteFixture.google, WriteFixture.outlook] {
            let provider = FakeCalendarProvider()
            provider.losesNextAnswer = true
            let writer = WriteFixture.writer(provider)
            let change = WriteFixture.change(.create(WriteFixture.newDraft(guests: ["guest@example.com"])), account, mail: true)
            #expect(isUnclear(await WriteFixture.failure { try await writer.perform(change) }))
            _ = try await writer.perform(change)
            #expect(provider.events.count == 1)
            let ids = provider.writes.compactMap { ($0.body["id"] ?? $0.body["transactionId"]) as? String }
            #expect(Set(ids).count == 1)
            // Google is asked for the event first, so nothing is sent twice there.
            if account.provider == .google { #expect(provider.writes.count == 1) }
        }
    }

    @Test("a changed create after a lost answer hands the event it made over and never makes a second one")
    func changedCreateAfterLostAnswer() async throws {
        for account in [WriteFixture.google, WriteFixture.outlook] {
            let provider = FakeCalendarProvider()
            provider.losesNextAnswer = true
            let writer = WriteFixture.writer(provider)
            let first = WriteFixture.change(.create(WriteFixture.newDraft()), account)
            #expect(isUnclear(await WriteFixture.failure { try await writer.perform(first) }))
            #expect(provider.events.count == 1)

            // The same id with other words: the first try made the event, so the event found
            // under the id is handed over for the page to edit, and no second one is made.
            var changed = WriteFixture.newDraft()
            changed.title = "Other words"
            let second = WriteFixture.change(.create(changed), account, id: first.id)
            let failure = await WriteFixture.failure { try await writer.perform(second) }
            if case .alreadyMade(let found?)? = failure {
                #expect(found.title == "Sample review", "\(account.provider) handed over the wrong event")
            } else {
                Issue.record("\(account.provider) did not hand the found event over: \(String(describing: failure))")
            }
            #expect(provider.events.count == 1, "\(account.provider) made a second event")

            // The same id with the same words is the one event, answered again.
            let same = WriteFixture.change(.create(WriteFixture.newDraft()), account, id: first.id)
            _ = try await writer.perform(same)
            #expect(provider.events.count == 1, "\(account.provider) made a second event on the same words")
        }
    }

    @Test("a lost answer to a change, a delete or an answer is not sent again once it landed")
    func landed() async throws {
        let event = WriteFixture.unified(google: WriteFixture.googleEvent(guests: true))
        for action in [WriteFixture.moved(event), .delete(event), .answer(event, .declined)] {
            let provider = FakeCalendarProvider()
            provider.events["evt1"] = WriteFixture.googleEvent(guests: true)
            provider.losesNextAnswer = true
            let writer = WriteFixture.writer(provider)
            let change = WriteFixture.change(action, mail: true)
            #expect(isUnclear(await WriteFixture.failure { try await writer.perform(change) }))
            _ = try await writer.perform(change)
            #expect(provider.writes.count == 1)
            #expect(writer.undoNeed != .nothing)
        }
    }

    @Test("the same change asked twice at once or again later writes once")
    func twice() async throws {
        let provider = FakeCalendarProvider()
        let writer = WriteFixture.writer(provider)
        let change = WriteFixture.change(.create(WriteFixture.newDraft()))
        async let first = writer.perform(change)
        async let second = writer.perform(change)
        _ = try await (first, second)
        _ = try await writer.perform(change)
        #expect(provider.writes.count == 1)
    }
}
