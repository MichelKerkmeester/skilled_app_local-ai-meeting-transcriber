// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Writer
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one write layer of the new Calendar page. It asks the capability table, reads the event as
// it stands, writes only what changed and keeps the way back.
import Foundation

// MARK: - 1. BACKEND CONTRACT
/// An event in the words of its provider.
typealias CalendarFields = [String: Any]

struct CalendarWriteRef: Equatable {
    var id: String
    /// Names one occurrence where an id stands for the whole series, as on the Mac.
    var occurrence: Date? = nil
    var span = CalendarWriteSpan.occurrence
    var etag: String? = nil
}

enum CalendarWriteField: CaseIterable {
    case title, time, location, notes, guests, repeats, availability, visibility, reminders, meetingLink, timeZone, eventType
}

/// One provider's side of the writes, bound to one calendar. Every method that changes something
/// throws `CalendarWriteError`, so a lost answer is never taken for a yes.
@MainActor
protocol CalendarWriteBackend: AnyObject {
    var splitsNatively: Bool { get }
    /// Nil when the event is gone.
    func read(_ ref: CalendarWriteRef) async throws -> CalendarFields?
    func encode(
        _ draft: CalendarEventDraft, _ fields: Set<CalendarWriteField>, before: CalendarFields?, key: UUID
    ) throws -> CalendarFields
    /// The old values of what `patch` writes.
    func inverse(of patch: CalendarFields, before: CalendarFields) -> CalendarFields
    func write(_ ref: CalendarWriteRef, _ patch: CalendarFields, mail: Bool) async throws -> CalendarFields
    func insert(_ fields: CalendarFields, key: UUID, mail: Bool) async throws -> (CalendarWriteRef, CalendarFields)
    /// The event an earlier try of `key` made, where the provider lets it be asked for.
    func inserted(key: UUID) async throws -> (CalendarWriteRef, CalendarFields)?
    func remove(_ ref: CalendarWriteRef, before: CalendarFields, mail: Bool) async throws
    /// Returns the id the event lives on under.
    func restore(_ ref: CalendarWriteRef, before: CalendarFields, key: UUID, mail: Bool) async throws -> CalendarWriteRef
    func answer(_ ref: CalendarWriteRef, _ response: CalendarEventResponse, before: CalendarFields, mail: Bool) async throws
    func response(in fields: CalendarFields) -> CalendarEventResponse?
    func move(_ ref: CalendarWriteRef, to calendarID: String, mail: Bool) async throws -> CalendarWriteRef
    func startDate(of fields: CalendarFields) -> Date?
    /// The series cut off before `date`.
    func trim(_ series: CalendarFields, before date: Date) throws -> CalendarFields
    /// A new series that goes on from the changed occurrence.
    func continuation(of series: CalendarFields, draft: CalendarEventDraft, changes: CalendarFields) throws -> CalendarFields
    func event(_ ref: CalendarWriteRef, _ fields: CalendarFields) -> UnifiedCalendarEvent?
    /// Says why this event as it stands has no exact way back after a delete.
    func restoreGap(_ before: CalendarFields) -> String?
}

extension CalendarWriteBackend {
    func restoreGap(_ before: CalendarFields) -> String? { nil }
}

// MARK: - 2. WRITER
@MainActor
final class CalendarWriter {
    typealias Factory = (CalendarAccount?, CalendarAccountCalendar) throws -> any CalendarWriteBackend

    private struct Attempt {
        var before: CalendarFields = [:]
        var patch: CalendarFields = [:]
        var ref: CalendarWriteRef
        /// The parts already made, with their way back.
        var steps: [CalendarUndoStep] = []
        var moved = false
    }

    private let backend: Factory
    /// The zone of this Mac, as the page reads it. One source for the writer and the backends:
    /// the form hands the same zone to the draft, so a comparison never names another zone.
    let macZone: TimeZone
    /// Off until this and following has been tried on real accounts.
    var allowsSplit = false
    private(set) var journal = CalendarWriteJournal()
    private var done: [UUID: CalendarWriteReceipt] = [:]
    private var attempts: [UUID: Attempt] = [:]
    private var running: [UUID: Task<CalendarWriteReceipt, Error>] = [:]
    private var undoing: Task<CalendarWriteReceipt, Error>?

    init(macZone: TimeZone = .current, backend: @escaping Factory) {
        self.macZone = macZone
        self.backend = backend
    }

    func capabilities(provider: CalendarProvider, calendar: CalendarAccountCalendar) -> CalendarWriteCapabilities {
        CalendarWriteCapabilities(provider: provider, calendar: calendar, allowsSplit: allowsSplit)
    }

    /// Makes the change once. A second call for the same change waits for the first or returns what
    /// it returned.
    func perform(_ change: CalendarWriteChange) async throws -> CalendarWriteReceipt {
        if let receipt = done[change.id] { return receipt }
        if let task = running[change.id] { return try await task.value }
        let task = Task { @MainActor in try await self.run(change) }
        running[change.id] = task
        defer { running[change.id] = nil }
        let receipt = try await task.value
        done[change.id] = receipt
        attempts[change.id] = nil
        return receipt
    }

    // MARK: - 3. CHECKS
    static func changedFields(_ draft: CalendarEventDraft, from event: UnifiedCalendarEvent?,
                              macZone: TimeZone = .current) -> Set<CalendarWriteField> {
        let old = event.map { normalized(CalendarEventDraft($0)) } ?? CalendarEventDraft()
        let draft = normalized(draft)
        var fields = Set<CalendarWriteField>()
        if event == nil || draft.title != old.title { fields.insert(.title) }
        if event == nil || draft.start != old.start || draft.end != old.end || draft.isAllDay != old.isAllDay {
            fields.insert(.time)
        }
        if draft.location != old.location { fields.insert(.location) }
        if draft.notes != old.notes { fields.insert(.notes) }
        if let guests = draft.guests {
            let wanted = Set(guests.map { "\($0.email.lowercased())|\($0.isOptional)" })
            let held = Set((event?.guests ?? []).map { "\($0.email.lowercased())|\($0.isOptional)" })
            if wanted != held { fields.insert(.guests) }
        }
        switch draft.repeats {
        case .unchanged: break
        case .never: if event?.isRecurring == true { fields.insert(.repeats) }
        case .rule(let rule): if rule != event?.repeatRule { fields.insert(.repeats) }
        }
        if let availability = draft.availability, availability != event?.availability { fields.insert(.availability) }
        if let isPrivate = draft.isPrivate, isPrivate != (event?.isPrivate ?? false) { fields.insert(.visibility) }
        if let reminders = draft.reminders, reminders != event?.reminders { fields.insert(.reminders) }
        if draft.addMeet, event?.meetingURL == nil { fields.insert(.meetingLink) }
        // The zone is written when it differs from the event's own, both read against this Mac's.
        // Nil in the draft is this Mac's zone, so going back to it is a change like any other.
        if (draft.timeZone?.identifier ?? macZone.identifier) != (old.timeZone?.identifier ?? macZone.identifier) {
            fields.insert(.timeZone)
        }
        // The type is written only when a new event is made; it cannot change afterwards.
        if event == nil, draft.eventType != nil { fields.insert(.eventType) }
        return fields
    }

    /// An all day draft ends at the midnight after its last day, as an all day event does.
    nonisolated static func normalized(_ draft: CalendarEventDraft, calendar: Calendar = .current) -> CalendarEventDraft {
        guard draft.isAllDay else { return draft }
        var draft = draft
        let first = calendar.startOfDay(for: draft.start)
        let last = max(first, calendar.startOfDay(for: draft.end.addingTimeInterval(-1)))
        draft.start = first
        draft.end = calendar.date(byAdding: .day, value: 1, to: last) ?? last.addingTimeInterval(86_400)
        return draft
    }

    private func hasGuests(_ event: UnifiedCalendarEvent) -> Bool {
        event.source == .eventKit ? !event.attendees.isEmpty : event.hasOtherGuests
    }

    private func check(_ change: CalendarWriteChange, _ fields: Set<CalendarWriteField>) throws {
        let table = capabilities(provider: change.provider, calendar: change.calendar)
        func refuse(_ sentence: String) throws -> Never { throw CalendarWriteError.refused(sentence) }
        if case .answer(let event, let response) = change.action {
            if !table.takesAnswers { try refuse(CalendarCopy.Write.noAnswer) }
            if change.provider == .microsoft, response == .needsAction { try refuse(CalendarCopy.Write.noUnanswer) }
            if event.myResponse == nil { try refuse(CalendarCopy.Write.noAnswer) }
        } else {
            if !table.canWrite { try refuse(CalendarCopy.Write.readOnly) }
            if let event = change.event, !event.canModify { try refuse(CalendarCopy.Write.notYours) }
        }
        if change.span == .following, change.event?.isRecurring == true, !table.takesFollowing {
            try refuse(CalendarCopy.Write.noFollowing)
        }
        if let target = change.moveTo {
            if !table.canMove { try refuse(CalendarCopy.Write.noMove) }
            if !target.canWrite { try refuse(CalendarCopy.Write.readOnly) }
        }
        if fields.contains(.repeats), change.event?.isRecurring == true, change.span == .occurrence {
            try refuse(CalendarCopy.Write.repeatsNeedSeries)
        }
        if fields.contains(.guests), !table.takesGuests { try refuse(CalendarCopy.Write.noGuests) }
        if fields.contains(.meetingLink), !table.makesMeetingLink { try refuse(CalendarCopy.Write.noMeetingLink) }
        if fields.contains(.visibility), !table.canBePrivate { try refuse(CalendarCopy.Write.noPrivate) }
        if fields.contains(.timeZone), !table.takesTimeZone { try refuse(CalendarCopy.Write.noTimeZone) }
        if fields.contains(.eventType), !table.takesEventType { try refuse(CalendarCopy.Write.noEventType) }
        if case .create(let draft) = change.action {
            try checkReminders(draft, table)
        } else if case .change(_, let draft) = change.action, fields.contains(.reminders) {
            try checkReminders(draft, table)
        }

        let invites: Bool
        if case .create(let draft) = change.action {
            invites = !(draft.guests ?? []).isEmpty
        } else {
            invites = fields.contains(.guests)
        }
        if let sentence = quietRefusalSentence(for: change, invites: invites), !change.sendsMail {
            try refuse(sentence)
        }
    }

    /// The sentence that refuses a quiet write of this change, nil when quiet is allowed.
    private func quietRefusalSentence(for change: CalendarWriteChange, invites: Bool) -> String? {
        let table = capabilities(provider: change.provider, calendar: change.calendar)
        let rule = table.mailRule(
            for: change.action, hasGuests: change.event.map(hasGuests) ?? false, changesGuests: invites,
            wholeSeries: change.event?.isRecurring == true && change.span != .occurrence,
            isOrganizer: change.event?.isOrganizer ?? true)
        return rule.sentence
    }

    /// The sentence that refuses a quiet write of this change, nil when the provider allows it.
    /// The foot of the form reads this to offer no way to save without mail where it is refused.
    func quietRefusal(for change: CalendarWriteChange) -> String? {
        let invites: Bool
        switch change.action {
        case .create(let draft): invites = !(draft.guests ?? []).isEmpty
        case .change(let event, let draft): invites = Self.changedFields(draft, from: event, macZone: macZone).contains(.guests)
        case .delete, .answer: invites = false
        }
        return quietRefusalSentence(for: change, invites: invites)
    }

    private func checkReminders(_ draft: CalendarEventDraft, _ table: CalendarWriteCapabilities) throws {
        guard let limit = table.reminderLimit, (draft.reminders?.count ?? 0) > limit.count else { return }
        throw CalendarWriteError.refused(limit.sentence)
    }

    // MARK: - 4. WRITES
    private func run(_ change: CalendarWriteChange) async throws -> CalendarWriteReceipt {
        let fields: Set<CalendarWriteField>
        switch change.action {
        case .create(let draft): fields = Self.changedFields(draft, from: nil, macZone: macZone)
        case .change(let event, let draft): fields = Self.changedFields(draft, from: event, macZone: macZone)
        case .delete, .answer: fields = []
        }
        try check(change, fields)
        let backend = try backend(change.account, change.calendar)
        switch change.action {
        case .create(let draft):
            return try await create(change, draft, fields, backend)
        case .change(let event, let draft):
            if change.span == .following, event.isRecurring, !backend.splitsNatively {
                return try await split(change, event, draft, fields, backend)
            }
            return try await update(change, event, draft, fields, backend)
        case .delete(let event):
            return try await delete(change, event, backend)
        case .answer(let event, let response):
            return try await answer(change, event, response, backend)
        }
    }

    private func ref(for event: UnifiedCalendarEvent, _ change: CalendarWriteChange) throws -> CalendarWriteRef {
        let span = event.isRecurring ? change.span : .occurrence
        let seriesID = event.calendarOccurrence?.seriesID
        guard var id = event.providerEventID else { throw CalendarWriteError.refused(CalendarCopy.Write.gone) }
        var occurrence: Date? = change.provider == .apple && event.isRecurring
            ? event.calendarOccurrence?.originalStartTime ?? event.startDate : nil
        if span == .series {
            // On the Mac the id alone finds the first occurrence, from which the rest follows.
            if change.provider != .apple, let seriesID { id = seriesID }
            occurrence = nil
        }
        return CalendarWriteRef(id: id, occurrence: occurrence, span: span)
    }

    private func standing(
        _ ref: CalendarWriteRef, _ backend: any CalendarWriteBackend
    ) async throws -> CalendarFields {
        guard let fields = try await backend.read(ref) else { throw CalendarWriteError.refused(CalendarCopy.Write.gone) }
        return fields
    }

    /// Pin the version read before the first attempt, including across a lost response.
    private func prepare(
        _ attempt: inout Attempt, _ event: UnifiedCalendarEvent, _ backend: any CalendarWriteBackend
    ) async throws {
        let current = try await standing(attempt.ref, backend)
        attempt.before = current
        guard event.source == .googleCalendar else { return }
        attempt.ref.etag = current["etag"] as? String
        if attempt.ref.id == event.providerEventID, let seen = event.googleETag, seen != attempt.ref.etag {
            throw CalendarWriteError.refused(CalendarCopy.Write.changedWhileSaving)
        }
        // An exception and its master may have different invitees.
        if current["attendeesOmitted"] as? Bool == true, event.canModify {
            throw CalendarWriteError.refused(CalendarCopy.Write.hiddenGuests)
        }
        if event.canModify, let latest = backend.event(attempt.ref, current),
           Set(latest.guests.map(\.id)) != Set(event.guests.map(\.id)) || latest.hasHiddenGuests != event.hasHiddenGuests {
            throw CalendarWriteError.refused(CalendarCopy.Write.changedWhileSaving)
        }
    }

    private func create(
        _ change: CalendarWriteChange, _ draft: CalendarEventDraft, _ fields: Set<CalendarWriteField>,
        _ backend: any CalendarWriteBackend
    ) async throws -> CalendarWriteReceipt {
        var made: (CalendarWriteRef, CalendarFields)?
        let body = try backend.encode(Self.normalized(draft), fields, before: nil, key: change.id)
        let isRetry = attempts[change.id] != nil
        if isRetry { made = try await backend.inserted(key: change.id) }
        if made == nil {
            attempts[change.id] = Attempt(ref: CalendarWriteRef(id: ""))
            made = try await clearingAttempt(change.id) {
                try await backend.insert(body, key: change.id, mail: change.sendsMail)
            }
        }
        if isRetry, let made {
            // An earlier try of this change may have landed: what stands under its id, found
            // before the insert or answered by it, must be the event this change meant, and a
            // second one is never made over it.
            if !Self.sameCreate(made.1, body: body, provider: change.provider) {
                // The draft was edited after the lost answer. The event the first try made is
                // handed over, so the page turns its draft into an edit of it instead of
                // refusing every later try; the attempt is resolved with it.
                attempts[change.id] = nil
                throw CalendarWriteError.alreadyMade(backend.event(made.0, made.1))
            }
        }
        guard let (ref, after) = made else { throw CalendarWriteError.unclear(CalendarCopy.Write.unreadable) }
        let invited = !(draft.guests ?? []).isEmpty
        journal.record(CalendarWriteRecord(
            changeID: change.id, steps: [.remove(backend, ref, expected: after)], hasGuests: invited,
            mailed: invited && change.sendsMail, removed: nil, provider: change.provider))
        return CalendarWriteReceipt(event: backend.event(ref, after), eventID: ref.id)
    }

    /// Whether the event standing under a change's id is the one the change meant to make.
    /// Providers answer a retried create with the event they hold, in their own words.
    private static func sameCreate(_ landed: CalendarFields, body: CalendarFields, provider: CalendarProvider) -> Bool {
        if provider == .google {
            do {
                try CalendarGoogleBackend.verifyInsert(landed, fields: body)
                return true
            } catch {
                return false
            }
        }
        return CalendarWriteValues.matches(landed, body)
    }

    /// A clear refusal leaves nothing behind to check on the next try.
    private func clearingAttempt<T>(_ id: UUID, _ write: () async throws -> T) async throws -> T {
        do {
            return try await write()
        } catch let error as CalendarWriteError {
            if case .unclear = error {} else if attempts[id]?.steps.isEmpty != false { attempts[id] = nil }
            throw error
        }
    }

    private func update(
        _ change: CalendarWriteChange, _ event: UnifiedCalendarEvent, _ draft: CalendarEventDraft,
        _ fields: Set<CalendarWriteField>, _ first: any CalendarWriteBackend
    ) async throws -> CalendarWriteReceipt {
        var backend = first
        var attempt: Attempt
        let isRetry = attempts[change.id] != nil
        if let held = attempts[change.id] {
            attempt = held
        } else {
            attempt = try Attempt(ref: ref(for: event, change))
            try await prepare(&attempt, event, backend)
            var target = Self.normalized(draft)
            if attempt.ref.span == .series, fields.contains(.time), let start = backend.startDate(of: attempt.before) {
                // The series moves by as much as the occurrence was moved.
                let length = target.end.timeIntervalSince(target.start)
                if fields.contains(.timeZone) {
                    // A zone change keeps the wall clock of every occurrence, also across a
                    // daylight saving change, so the master moves through the zones rather than
                    // by the occurrence's shift, which differs between the two days.
                    let from = event.timeZone ?? macZone
                    let to = target.timeZone ?? macZone
                    target.start = CalendarScreenFormModel.moveToZone(start, from: from, to: to)
                    target.end = target.start.addingTimeInterval(length)
                } else if change.provider == .google {
                    var clock = Calendar(identifier: .gregorian)
                    if !target.isAllDay, let moment = attempt.before["start"] as? CalendarFields,
                       let name = moment["timeZone"] as? String, let zone = TimeZone(identifier: name) {
                        clock.timeZone = zone
                    }
                    let shift = clock.dateComponents([.day, .hour, .minute, .second], from: event.startDate, to: target.start)
                    let days = clock.dateComponents([.day], from: target.start, to: target.end)
                    guard let moved = clock.date(byAdding: shift, to: start) else {
                        throw CalendarWriteError.refused(CalendarCopy.Write.unreadable)
                    }
                    target.start = moved
                    target.end = target.isAllDay
                        ? clock.date(byAdding: days, to: moved) ?? moved : moved.addingTimeInterval(length)
                } else {
                    target.start = start.addingTimeInterval(target.start.timeIntervalSince(event.startDate))
                    target.end = target.start.addingTimeInterval(length)
                }
            }
            attempt.patch = fields.isEmpty ? [:] : try backend.encode(target, fields, before: attempt.before, key: change.id)
        }

        if let target = change.moveTo, target.id != change.calendar.id {
            let destination = try self.backend(change.account, target)
            if !attempt.moved {
                var moved: CalendarWriteRef?
                if isRetry, let landed = try await destination.read(attempt.ref) {
                    var found = attempt.ref
                    found.etag = landed["etag"] as? String
                    moved = found
                }
                if moved == nil {
                    attempts[change.id] = attempt
                    moved = try await clearingAttempt(change.id) {
                        try await backend.move(attempt.ref, to: target.id, mail: change.sendsMail)
                    }
                }
                attempt.ref = moved ?? attempt.ref
                attempt.moved = true
                attempt.steps.append(.moveBack(destination, attempt.ref, calendarID: change.calendar.id))
                attempts[change.id] = attempt
            }
            backend = destination
        }

        var after: CalendarFields
        if attempt.patch.isEmpty {
            after = try await standing(attempt.ref, backend)
        } else {
            var landed: CalendarFields?
            if isRetry, let current = try await backend.read(attempt.ref),
               CalendarWriteValues.matches(current, attempt.patch),
               CalendarWriteValues.sameConferenceRequest(current, attempt.patch) {
                landed = current
            }
            if let landed {
                after = landed
            } else {
                attempts[change.id] = attempt
                do {
                    after = try await clearingAttempt(change.id) {
                        try await backend.write(attempt.ref, attempt.patch, mail: change.sendsMail)
                    }
                } catch {
                    // A move that was made stays undoable when the edit after it fails.
                    record(change, event, attempt.steps, readVersions: readVersions(for: attempt))
                    if attempt.moved, case CalendarWriteError.failed(let reason) = error {
                        throw CalendarWriteError.partial(done: CalendarCopy.Write.movedOnly, reason: reason)
                    }
                    throw error
                }
            }
            attempt.steps.append(.revert(
                backend, attempt.ref, inverse: backend.inverse(of: attempt.patch, before: attempt.before),
                expected: after))
        }
        record(change, event, attempt.steps, patch: attempt.patch, readVersions: readVersions(for: attempt))
        let replaced = attempt.ref.id != (try ref(for: event, change)).id ? event.providerEventID : nil
        return CalendarWriteReceipt(
            event: backend.event(attempt.ref, after), eventID: attempt.ref.id, replacedEventID: replaced,
            note: note(change, event))
    }

    private func readVersions(for attempt: Attempt) -> [String: String] {
        guard let tag = attempt.before["etag"] as? String else { return [:] }
        return [attempt.ref.id: tag]
    }

    private func record(
        _ change: CalendarWriteChange, _ event: UnifiedCalendarEvent, _ steps: [CalendarUndoStep],
        patch: CalendarFields = [:], readVersions: [String: String] = [:]
    ) {
        guard !steps.isEmpty else { return }
        let guests = hasGuests(event) || !((patch["attendees"] as? [Any]) ?? []).isEmpty
        // Newest first, so a move is undone after the edit that followed it.
        journal.record(CalendarWriteRecord(
            changeID: change.id, steps: steps.reversed(), hasGuests: guests, mailed: guests && change.sendsMail,
            removed: nil, provider: change.provider, readVersions: readVersions))
    }

    private func note(_ change: CalendarWriteChange, _ event: UnifiedCalendarEvent) -> String? {
        guard hasGuests(event), !change.sendsMail else { return nil }
        return capabilities(provider: change.provider, calendar: change.calendar).quietLimit
    }

    private func split(
        _ change: CalendarWriteChange, _ event: UnifiedCalendarEvent, _ draft: CalendarEventDraft,
        _ fields: Set<CalendarWriteField>, _ backend: any CalendarWriteBackend
    ) async throws -> CalendarWriteReceipt {
        var seriesChange = change
        seriesChange.span = .series
        var attempt: Attempt
        if let held = attempts[change.id] {
            attempt = held
        } else {
            attempt = try Attempt(ref: ref(for: event, seriesChange))
            try await prepare(&attempt, event, backend)
        }
        let original = event.calendarOccurrence?.originalStartTime ?? event.startDate
        // Cutting at the first occurrence would leave an empty series, so that is the whole series.
        if attempt.steps.isEmpty, backend.startDate(of: attempt.before) == original {
            return try await update(seriesChange, event, draft, fields, backend)
        }
        if attempt.steps.isEmpty {
            attempt.patch = try backend.trim(attempt.before, before: original)
            var landed: CalendarFields?
            if attempts[change.id] != nil, let current = try await backend.read(attempt.ref),
               CalendarWriteValues.matches(current, attempt.patch) {
                landed = current
            }
            let after: CalendarFields
            if let landed {
                after = landed
            } else {
                attempts[change.id] = attempt
                after = try await clearingAttempt(change.id) {
                    try await backend.write(attempt.ref, attempt.patch, mail: change.sendsMail)
                }
            }
            attempt.steps = [.revert(
                backend, attempt.ref, inverse: backend.inverse(of: attempt.patch, before: attempt.before),
                expected: after)]
            attempts[change.id] = attempt
        }
        var made = try await backend.inserted(key: change.id)
        if made == nil {
            do {
                let encoded = try backend.encode(Self.normalized(draft), fields, before: attempt.before, key: change.id)
                let body = try backend.continuation(of: attempt.before, draft: Self.normalized(draft), changes: encoded)
                made = try await backend.insert(body, key: change.id, mail: change.sendsMail)
            } catch {
                record(change, event, attempt.steps, readVersions: readVersions(for: attempt))
                throw CalendarWriteError.partial(
                    done: CalendarCopy.Write.seriesEnded,
                    reason: "\(CalendarCopy.Write.newSeriesMissing) \(error.localizedDescription)")
            }
        }
        guard let (ref, after) = made else { throw CalendarWriteError.unclear(CalendarCopy.Write.unreadable) }
        record(
            change, event, attempt.steps + [.remove(backend, ref, expected: after)],
            readVersions: readVersions(for: attempt))
        return CalendarWriteReceipt(
            event: backend.event(ref, after), eventID: ref.id, replacedEventID: event.providerEventID,
            note: note(change, event))
    }

    private func delete(
        _ change: CalendarWriteChange, _ event: UnifiedCalendarEvent, _ backend: any CalendarWriteBackend
    ) async throws -> CalendarWriteReceipt {
        let guests = hasGuests(event)
        var noUndo: String?
        var steps: [CalendarUndoStep] = []
        var versionsRead: [String: String] = [:]
        if change.span == .following, event.isRecurring, !backend.splitsNatively {
            var seriesChange = change
            seriesChange.span = .series
            let held = attempts[change.id]
            var attempt = try held ?? Attempt(ref: ref(for: event, seriesChange))
            if held == nil {
                try await prepare(&attempt, event, backend)
                let original = event.calendarOccurrence?.originalStartTime ?? event.startDate
                if backend.startDate(of: attempt.before) != original {
                    attempt.patch = try backend.trim(attempt.before, before: original)
                }
            }
            // Cutting at the first occurrence would leave an empty series, so the series goes.
            if attempt.patch.isEmpty { return try await delete(seriesChange, event, backend) }
            var after: CalendarFields?
            if held != nil, let current = try await backend.read(attempt.ref),
               CalendarWriteValues.matches(current, attempt.patch) {
                after = current
            }
            if after == nil {
                attempts[change.id] = attempt
                after = try await clearingAttempt(change.id) {
                    try await backend.write(attempt.ref, attempt.patch, mail: change.sendsMail)
                }
            }
            steps = [.revert(
                backend, attempt.ref, inverse: backend.inverse(of: attempt.patch, before: attempt.before),
                expected: after ?? [:])]
            versionsRead = readVersions(for: attempt)
        } else {
            let held = attempts[change.id]
            var attempt = try held ?? Attempt(ref: ref(for: event, change))
            if held == nil { try await prepare(&attempt, event, backend) }
            let isGone = held == nil ? false : try await backend.read(attempt.ref) == nil
            if !isGone {
                attempts[change.id] = attempt
                try await clearingAttempt(change.id) {
                    try await backend.remove(attempt.ref, before: attempt.before, mail: change.sendsMail)
                }
            }
            noUndo = backend.restoreGap(attempt.before)
            steps = [.restore(backend, attempt.ref, before: attempt.before, key: change.id)]
            versionsRead = readVersions(for: attempt)
        }
        journal.record(CalendarWriteRecord(
            changeID: change.id, steps: steps, hasGuests: guests, mailed: guests && change.sendsMail,
            removed: event, provider: change.provider, noUndo: noUndo, readVersions: versionsRead))
        return CalendarWriteReceipt(removed: event, note: noUndo ?? note(change, event))
    }

    private func answer(
        _ change: CalendarWriteChange, _ event: UnifiedCalendarEvent, _ response: CalendarEventResponse,
        _ backend: any CalendarWriteBackend
    ) async throws -> CalendarWriteReceipt {
        let held = attempts[change.id]
        var attempt = try held ?? Attempt(ref: ref(for: event, change))
        if held == nil { try await prepare(&attempt, event, backend) }
        var landed = false
        if held != nil, let current = try await backend.read(attempt.ref) {
            landed = backend.response(in: current) == response
        }
        if !landed {
            attempts[change.id] = attempt
            try await clearingAttempt(change.id) {
                try await backend.answer(attempt.ref, response, before: attempt.before, mail: change.sendsMail)
            }
        }
        let previous = backend.response(in: attempt.before) ?? event.myResponse ?? .needsAction
        let after = try? await backend.read(attempt.ref)
        attempt.ref.etag = after?["etag"] as? String
        journal.record(CalendarWriteRecord(
            changeID: change.id, steps: [.answer(backend, attempt.ref, previous: previous)], hasGuests: true,
            mailed: change.sendsMail, removed: nil, provider: change.provider,
            noUndo: change.provider == .microsoft && previous == .needsAction ? CalendarCopy.Write.noUnanswer : nil,
            readVersions: readVersions(for: attempt)))
        // The answer is in. A failed read after it only leaves the event as last seen.
        var updated = after.flatMap { backend.event(attempt.ref, $0) } ?? event
        updated.myResponse = response
        return CalendarWriteReceipt(event: updated, eventID: attempt.ref.id)
    }

    // MARK: - 5. UNDO
    var undoNeed: CalendarUndoNeed {
        guard let record = journal.last else { return .nothing }
        if let reason = record.noUndo { return .unavailable(reason) }
        let restores = record.steps.contains { if case .restore = $0 { true } else { false } }
        // Only Google brings a deleted event back, guests and all. The others get a new one.
        if restores, record.provider != .google {
            return record.hasGuests ? .newEvent(CalendarCopy.Write.undoNewEvent) : .ready
        }
        return record.mailed ? .mail(CalendarCopy.Write.undoMails) : .ready
    }

    /// Takes back the last write. A write that mailed guests is taken back only with `sendsMail`.
    func undo(sendsMail: Bool = false) async throws -> CalendarWriteReceipt {
        if let undoing { return try await undoing.value }
        switch undoNeed {
        case .nothing: throw CalendarWriteError.refused(CalendarCopy.Write.nothingToUndo)
        case .unavailable(let reason): throw CalendarWriteError.refused(reason)
        case .mail(let sentence): if !sendsMail { throw CalendarWriteError.refused(sentence) }
        case .ready, .newEvent: break
        }
        let task = Task { @MainActor in try await self.runUndo(sendsMail: sendsMail) }
        undoing = task
        defer { undoing = nil }
        return try await task.value
    }

    private func runUndo(sendsMail: Bool) async throws -> CalendarWriteReceipt {
        guard var record = journal.last else { throw CalendarWriteError.refused(CalendarCopy.Write.nothingToUndo) }
        var receipt = CalendarWriteReceipt()
        // A step that succeeds leaves the record, so a retry goes on where the last try stopped.
        while let step = record.steps.first {
            try await apply(step, mail: sendsMail && record.mailed, into: &receipt)
            record.steps.removeFirst()
            journal.replaceLast(record)
            // Every undo gives the event a new version. Hand it on only while the older
            // record's write produced the version this undo read; an outside change breaks
            // that chain and keeps the older version check in place.
            if let newTag = receipt.event?.googleETag {
                journal.passVersion(newTag, forEvent: step.ref.id, undoing: record)
            }
        }
        journal.removeLast()
        return receipt
    }

    private func checkVersion(_ tag: String?, _ current: CalendarFields) throws {
        if let tag, tag != current["etag"] as? String {
            throw CalendarWriteError.refused(CalendarCopy.Write.changedSince)
        }
    }

    private func apply(_ step: CalendarUndoStep, mail: Bool, into receipt: inout CalendarWriteReceipt) async throws {
        switch step {
        case .revert(let backend, let ref, let inverse, let expected):
            var current = try await standing(ref, backend)
            // An added Outlook meeting link has no way back.
            if inverse.isEmpty {
                receipt.note = CalendarCopy.Write.linkStays
            } else if !CalendarWriteValues.comparable(inverse) || !CalendarWriteValues.matches(current, inverse) {
                guard CalendarWriteValues.matches(current, expected.filter { inverse[$0.key] != nil }) else {
                    throw CalendarWriteError.refused(CalendarCopy.Write.changedSince)
                }
                try checkVersion(expected["etag"] as? String, current)
                var pinned = ref
                pinned.etag = current["etag"] as? String
                current = try await backend.write(pinned, inverse, mail: mail)
            }
            receipt.event = backend.event(ref, current)
            receipt.eventID = ref.id
        case .remove(let backend, let ref, let expected):
            if let current = try await backend.read(ref) {
                try checkVersion(expected["etag"] as? String, current)
                guard CalendarWriteValues.matches(current, expected.filter { ["start", "end", "subject", "summary", "title"].contains($0.key) }) else {
                    throw CalendarWriteError.refused(CalendarCopy.Write.changedSince)
                }
                receipt.removed = backend.event(ref, current)
                try await backend.remove(ref, before: current, mail: mail)
            }
        case .restore(let backend, let ref, let before, let key):
            let restored = try await backend.restore(ref, before: before, key: key, mail: mail)
            receipt.eventID = restored.id
            receipt.replacedEventID = restored.id == ref.id ? nil : ref.id
            receipt.event = backend.event(restored, before)
            receipt.event?.googleETag = restored.etag
        case .answer(let backend, let ref, let previous):
            let current = try await standing(ref, backend)
            if backend.response(in: current) != previous {
                try checkVersion(ref.etag, current)
                try await backend.answer(ref, previous, before: current, mail: mail)
            }
            receipt.eventID = ref.id
            if let updated = try? await backend.read(ref) { receipt.event = backend.event(ref, updated) }
        case .moveBack(let backend, let ref, let calendarID):
            var pinned = ref
            if let tag = receipt.event?.googleETag { pinned.etag = tag }
            let moved = try await backend.move(pinned, to: calendarID, mail: mail)
            receipt.event = nil
            receipt.eventID = moved.id
        }
    }
}

// MARK: - 6. VALUE COMPARISON
/// Providers give a value back in other words than it was sent in, so the two are compared by
/// what they say.
enum CalendarWriteValues {
    private static let unread: Set = [
        "id", "transactionId", "conferenceData", "onlineMeetingProvider", "isOnlineMeeting", "status", "calendarID",
    ]

    /// False where nothing in `fields` can be read back to compare.
    static func comparable(_ fields: CalendarFields) -> Bool {
        fields.keys.contains { !unread.contains($0) }
    }

    static func sameConferenceRequest(_ current: CalendarFields, _ patch: CalendarFields) -> Bool {
        func requestID(_ fields: CalendarFields) -> String? {
            let conference = fields["conferenceData"] as? CalendarFields
            let request = conference?["createRequest"] as? CalendarFields
            return request?["requestId"] as? String
        }
        guard let wanted = requestID(patch) else { return true }
        return requestID(current) == wanted
    }

    static func matches(_ current: CalendarFields, _ wanted: CalendarFields) -> Bool {
        wanted.keys.filter { !unread.contains($0) }.allSatisfy {
            text($0, current[$0]) == text($0, wanted[$0])
        }
    }

    static func text(_ key: String, _ value: Any?) -> String {
        if value == nil || value is NSNull || (value as? String) == "" || (value as? [Any])?.isEmpty == true {
            switch key {
            case "transparency": return "opaque"
            case "visibility": return "default"
            default: return ""
            }
        }
        guard let value else { return "" }
        let object = value as? CalendarFields
        switch key {
        case "start", "end":
            if let object { return moment(object) }
        case "body":
            if let object { return CalendarOutlookBody.plain(object["content"] as? String ?? "") }
        case "description":
            return (value as? String ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        case "location":
            if let object { return object["displayName"] as? String ?? "" }
        case "attendees":
            let entries = value as? [CalendarFields] ?? []
            return entries.compactMap {
                if let email = $0["email"] as? String {
                    return email.lowercased() + ($0["optional"] as? Bool == true ? "|optional" : "")
                }
                return (($0["emailAddress"] as? CalendarFields)?["address"] as? String)?.lowercased()
            }.sorted().joined(separator: ",")
        case "recurrence":
            if let object {
                let pattern = object["pattern"] as? CalendarFields ?? [:]
                let range = object["range"] as? CalendarFields ?? [:]
                return json([
                    pattern["type"] ?? "", pattern["interval"] ?? 1, pattern["daysOfWeek"] ?? [],
                    range["type"] ?? "", range["type"] as? String == "endDate" ? range["endDate"] ?? "" : "",
                ])
            }
        default:
            break
        }
        return json([value])
    }

    private static func moment(_ value: CalendarFields) -> String {
        if let day = value["date"] as? String { return "day \(day)" }
        guard let time = value["dateTime"] as? String else { return "" }
        let zoned = ISO8601DateFormatter()
        if let date = zoned.date(from: time) { return "\(date.timeIntervalSince1970)" }
        let local = DateFormatter()
        local.locale = Locale(identifier: "en_US_POSIX")
        local.timeZone = TimeZone(identifier: value["timeZone"] as? String ?? "UTC") ?? TimeZone(identifier: "UTC")
        local.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        return local.date(from: String(time.prefix(19))).map { "\($0.timeIntervalSince1970)" } ?? time
    }

    private static func json(_ value: [Any]) -> String {
        guard JSONSerialization.isValidJSONObject(value),
              let data = try? JSONSerialization.data(withJSONObject: value, options: [.sortedKeys]) else {
            return "\(value)"
        }
        return String(decoding: data, as: UTF8.self)
    }
}

// MARK: - 7. OUTLOOK BODY
/// Outlook keeps a formatted description, and a Teams meeting keeps its join block inside it.
enum CalendarOutlookBody {
    static func plain(_ html: String) -> String {
        html.replacingOccurrences(of: "(?is)<(head|style)\\b.*?</\\1>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&amp;", with: "&")
            .split(whereSeparator: \.isWhitespace).joined(separator: " ")
    }

    private static func escaped(_ text: String) -> String {
        "<p>" + text.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\n", with: "<br>") + "</p>"
    }

    private static func holdsFormatting(_ html: String) -> Bool {
        html.range(
            of: "<(?!/?(html|head|body|meta|div|p|br|span)\\b)[a-z]", options: [.regularExpression, .caseInsensitive])
            != nil
    }

    /// The body to write so that the notes read `new`. Nil when no write can do that without
    /// losing formatting or the meeting block.
    static func rewritten(_ body: CalendarFields?, isMeeting: Bool, from old: String, to new: String) -> CalendarFields? {
        let content = body?["content"] as? String ?? ""
        let isHTML = (body?["contentType"] as? String)?.lowercased() == "html"
        if !isMeeting, !isHTML || !holdsFormatting(content) { return ["contentType": "text", "content": new] }
        guard isHTML else { return nil }
        let held = old.split(whereSeparator: \.isWhitespace)
        let words = new.split(whereSeparator: \.isWhitespace)
        guard words.count >= held.count else { return nil }
        func added(_ part: Substring) -> String {
            escaped(part.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        // Text added at either end goes around what stands there, which stays byte for byte.
        if words.prefix(held.count).elementsEqual(held) {
            let from = held.isEmpty ? new.startIndex : words[held.count - 1].endIndex
            let text = added(new[from...])
            var written = content
            if let end = written.range(of: "</body>", options: [.caseInsensitive, .backwards]) {
                written.insert(contentsOf: text, at: end.lowerBound)
            } else {
                written += text
            }
            return ["contentType": "html", "content": written]
        }
        if words.suffix(held.count).elementsEqual(held) {
            let to = words[words.count - held.count].startIndex
            let text = added(new[..<to])
            var written = content
            if let start = written.range(of: "<body[^>]*>", options: [.regularExpression, .caseInsensitive]) {
                written.insert(contentsOf: text, at: start.upperBound)
            } else {
                written = text + written
            }
            return ["contentType": "html", "content": written]
        }
        return nil
    }
}
