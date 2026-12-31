// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Monitor
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import EventKit
import Foundation
import TranscriberCore
import ObjectiveC.runtime

/// A local attendee snapshot of an event, from EventKit or from a connected account.
struct CalendarAttendee: Identifiable, Equatable, Sendable {
    let id: String
    let displayName: String
    let emailAddress: String?

    init?(identifier: String?, displayName: String?, emailAddress: String?) {
        let normalizedEmail = Self.normalizedEmail(emailAddress ?? identifier)
        let normalizedName = displayName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let fallbackIdentifier = identifier?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let resolvedName = normalizedName.isEmpty ? (normalizedEmail ?? "") : normalizedName
        guard !resolvedName.isEmpty else { return nil }

        let identity = normalizedEmail.map { "email:\($0)" }
            ?? (fallbackIdentifier.isEmpty ? nil : "calendar:\(fallbackIdentifier.lowercased())")
        guard let identity else { return nil }
        self.id = identity
        self.displayName = resolvedName
        self.emailAddress = normalizedEmail
    }

    var participantDraft: MeetingParticipantDraft {
        MeetingParticipantDraft(
            participantIdentifier: id,
            displayName: displayName,
            emailAddress: emailAddress
        )
    }

    static func deduplicated(_ attendees: [CalendarAttendee]) -> [CalendarAttendee] {
        var seen = Set<String>()
        return attendees.filter { seen.insert($0.id).inserted }
    }

    static func normalizedEmail(_ candidate: String?) -> String? {
        var value = candidate?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if value.lowercased().hasPrefix("mailto:") {
            value.removeFirst("mailto:".count)
        }
        guard value.contains("@") else { return nil }
        return value.lowercased()
    }
}

struct UpcomingMeetingEvent {
    let id: String
    let title: String
    let startDate: Date
    var calendarOccurrence: CalendarOccurrenceReference? = nil
    var meetingURL: URL? = nil
}

/// A calendar exposed by EventKit (iCloud, On-My-Mac, Exchange, an Internet
/// Account–linked Google calendar, etc.). Used by Settings to show which
/// calendars Transcriber is reading from and to drive per-calendar enable/disable.
struct AvailableCalendar: Identifiable, Equatable, Sendable {
    // EKCalendar.calendarIdentifier
    let id: String
    let title: String
    // e.g. "iCloud", "spencer@dockstreet.com"
    let sourceTitle: String
    let colorHex: String?
    let typeLabel: String
}

/// Where the app reads calendars and their events: EventKit, or invented ones in the screenshot
/// harness, so no picture shows this Mac's real calendars, accounts or meetings.
struct CalendarReader: Sendable {
    var availableCalendars: @Sendable () -> [AvailableCalendar]
    var upcomingEvents: @Sendable (_ daysAhead: Int, _ hoursAhead: Int?, _ disabledCalendarIDs: Set<String>,
                                   _ now: Date) -> [UnifiedCalendarEvent]
    /// Where the events are now that an answer left out. One that is gone is left out here as well.
    var currentEvents: @Sendable (_ missing: [UnifiedCalendarEvent], _ now: Date) -> [UnifiedCalendarEvent] = { _, _ in [] }
    /// The events of one shown range, in either direction of the present day. The Calendar page
    /// reads its own range here and never writes the upcoming lists the reminders act on.
    var eventsInRange: @Sendable (_ range: DateInterval, _ disabledCalendarIDs: Set<String>) -> [UnifiedCalendarEvent] = { _, _ in [] }
    /// What macOS lets the app read. Reading it never prompts.
    var accessStatus: @Sendable () -> EKAuthorizationStatus = { .notDetermined }
    var requestAccess: @Sendable () async throws -> Bool = { false }

    static let eventKit = CalendarReader(
        availableCalendars: { CalendarMonitor.availableCalendars() },
        upcomingEvents: { daysAhead, hoursAhead, disabledCalendarIDs, now in
            CalendarMonitor.upcomingEvents(daysAhead: daysAhead, hoursAhead: hoursAhead,
                                           disabledCalendarIDs: disabledCalendarIDs, now: now)
        },
        currentEvents: { missing, now in CalendarMonitor.currentEvents(missing, now: now) },
        eventsInRange: { range, disabledCalendarIDs in
            CalendarMonitor.events(in: range, disabledCalendarIDs: disabledCalendarIDs)
        },
        accessStatus: {
            #if DEBUG
            if CalendarMonitor.refusesBotRead("accessStatus") { return .notDetermined }
            #endif
            return EKEventStore.authorizationStatus(for: .event)
        },
        requestAccess: {
            #if DEBUG
            if CalendarMonitor.refusesBotRead("requestAccess") { return false }
            #endif
            return try await EKEventStore().requestFullAccessToEvents()
        }
    )
}

final class CalendarMonitor {
    private enum State {
        case stopped
        case requesting(Int)
        case running(Int)
    }

    private let store: EKEventStore?
    private let authorizationStatus: () -> EKAuthorizationStatus
    private let requestAccess: (@escaping @Sendable (Bool, Error?) -> Void) -> Void
    private let notificationCenter: NotificationCenter

    init(
        store: EKEventStore? = EKEventStore(),
        authorizationStatus: @escaping () -> EKAuthorizationStatus = { EKEventStore.authorizationStatus(for: .event) },
        requestAccess: ((@escaping @Sendable (Bool, Error?) -> Void) -> Void)? = nil,
        notificationCenter: NotificationCenter = .default
    ) {
        self.store = store
        self.authorizationStatus = authorizationStatus
        self.requestAccess = requestAccess ?? { completion in
            guard let store else { completion(false, nil); return }
            store.requestFullAccessToEvents(completion: completion)
        }
        self.notificationCenter = notificationCenter
    }
    #if DEBUG
    static func refusesBotRead(_ operation: String) -> Bool {
        #if DEBUG
        if BotSafetyCore.isActive {
            BotSafetyCore.record(.calendarRead, operation,
                                 action: "would read the system calendar for \(operation); refused in bot mode",
                                 refused: true)
            return true
        }
        #endif
        return false
    }
    #endif

    private var changeObserver: NSObjectProtocol?
    private var generation = 0
    private var state: State = .stopped

    /// Called when EventKit detects a calendar change (event added, moved, deleted).
    /// Delivered via NotificationCenter — immune to App Nap timer suspension.
    var onCalendarChanged: (() -> Void)?

    func start() {
        #if DEBUG
        if Self.refusesBotRead("start") { return }
        #endif
        // Permission is requested explicitly by onboarding or Settings. In particular,
        // choosing “Not now” must not trigger a prompt from the background monitor.
        guard canConfirmMissingEvents else { return }
        guard case .stopped = state else { return }

        generation += 1
        let token = generation
        state = .requesting(token)

        requestAccess { [weak self] granted, error in
            DispatchQueue.main.async {
                guard let self else { return }
                guard case .requesting(let activeToken) = self.state, activeToken == token else { return }

                if !granted || !self.canConfirmMissingEvents {
                    self.state = .stopped
                    fputs("[calendar] calendar access denied: \(error?.localizedDescription ?? "none")\n", stderr)
                    return
                }

                self.registerForChanges(token: token)
                self.state = .running(token)
            }
        }
    }

    func stop() {
        generation += 1
        state = .stopped
        removeObserver()
    }

    var canConfirmMissingEvents: Bool {
        #if DEBUG
        if Self.refusesBotRead("accessStatus") { return false }
        #endif
        switch authorizationStatus() {
        case .fullAccess, .authorized:
            return true
        case .notDetermined, .restricted, .denied, .writeOnly:
            return false
        @unknown default:
            return false
        }
    }

    private func registerForChanges(token: Int) {
        guard changeObserver == nil else { return }
        guard case .requesting(let activeToken) = state, activeToken == token else { return }
        guard let store else { return }

        // EKEventStoreChangedNotification fires whenever any calendar event
        // is added, modified, or deleted — including synced changes from
        // Google Calendar, iCloud, Exchange, etc. This is push-based and
        // works regardless of App Nap or LSUIElement status.
        changeObserver = notificationCenter.addObserver(
            forName: .EKEventStoreChanged,
            object: store,
            queue: .main
        ) { [weak self] _ in
            self?.onCalendarChanged?()
        }
    }

    private func removeObserver() {
        if let changeObserver {
            notificationCenter.removeObserver(changeObserver)
            self.changeObserver = nil
        }
    }

    /// Returns the current calendar event if one is happening right now.
    func currentEvent() -> UpcomingMeetingEvent? {
        #if DEBUG
        if Self.refusesBotRead("currentEvent") { return nil }
        #endif
        guard let store else { return nil }
        let now = Date()
        let predicate = store.predicateForEvents(withStart: now.addingTimeInterval(-3600), end: now.addingTimeInterval(60), calendars: nil)
        let events = store.events(matching: predicate)
        for event in events {
            guard !event.isAllDay else { continue }
            guard let startDate = event.startDate, let endDate = event.endDate else { continue }
            if startDate <= now && endDate > now {
                let eventID = event.eventIdentifier ?? ""
                return UpcomingMeetingEvent(
                    id: eventID,
                    title: event.title ?? "Meeting",
                    startDate: startDate,
                    calendarOccurrence: Self.occurrenceReference(
                        for: event,
                        eventID: eventID,
                        startDate: startDate
                    ),
                    meetingURL: Self.extractMeetingURL(from: event)
                )
            }
        }
        return nil
    }

    /// Returns the current or recently started event (within 15 minutes)
    /// for meeting detection. Prefers currently active events over nearby ones.
    func currentOrNearbyEvent() -> CalendarEventContext? {
        #if DEBUG
        if Self.refusesBotRead("currentOrNearbyEvent") { return nil }
        #endif
        guard let store else { return nil }
        let now = Date()
        let searchStart = now.addingTimeInterval(-15 * 60)
        let searchEnd = now.addingTimeInterval(5 * 60)
        let predicate = store.predicateForEvents(withStart: searchStart, end: searchEnd, calendars: nil)
        let events = store.events(matching: predicate)

        var nearby: CalendarEventContext?
        for event in events {
            guard !event.isAllDay else { continue }
            guard let startDate = event.startDate, let endDate = event.endDate else { continue }
            let ctx = CalendarEventContext(
                id: event.eventIdentifier ?? UUID().uuidString,
                title: event.title ?? "Meeting",
                calendarOccurrence: Self.occurrenceReference(
                    for: event,
                    eventID: event.eventIdentifier ?? "",
                    startDate: startDate
                )
            )
            // Currently active — return immediately
            if startDate <= now && endDate > now {
                return ctx
            }
            // Recently started (within 15 min) or about to start (within 5 min)
            if nearby == nil {
                nearby = ctx
            }
        }
        return nearby
    }

    /// Returns upcoming timed events from the local macOS calendar (EventKit) for the selected calendar-day window.
    /// All-day events are excluded — they're not useful for meeting recording.
    /// Events from calendars listed in `disabledCalendarIDs` are filtered out.
    static func upcomingEvents(
        daysAhead: Int = UpcomingMeetingsWindow.defaultDayCount,
        hoursAhead: Int? = nil,
        disabledCalendarIDs: Set<String> = [],
        now: Date = Date()
    ) -> [UnifiedCalendarEvent] {
        #if DEBUG
        if refusesBotRead("upcomingEvents") { return [] }
        #endif
        // Create a fresh EKEventStore each time to avoid stale cache.
        // EKEventStore instances cache calendar data and don't automatically
        // reflect external changes (e.g., events moved in Google Calendar).
        // Uses a local instance to avoid racing with currentEvent()/currentOrNearbyEvent().
        let freshStore = EKEventStore()
        guard let future = UpcomingMeetingsWindow.endDate(from: now, dayCount: daysAhead, hourCount: hoursAhead) else { return [] }
        let predicate = freshStore.predicateForEvents(withStart: now, end: future, calendars: nil)
        let events = freshStore.events(matching: predicate)
        return UnifiedCalendarEvent
            .filter(events.compactMap { Self.unified($0) }, disabledCalendarIDs: disabledCalendarIDs)
            .filter { $0.endDate > now && $0.startDate < future }
            .sorted { $0.startDate < $1.startDate }
    }

    /// The calendars a read may take, by identifier. Nil when none may be taken: EventKit
    /// reads every calendar for a nil or empty list, so a read that may take none must return
    /// early instead of asking.
    static func allowedCalendarIDs(available: [String], disabled: Set<String>) -> [String]? {
        let allowed = available.filter { !disabled.contains($0) }
        return allowed.isEmpty ? nil : allowed
    }

    /// The events that overlap one range, all day ones included, with the disabled calendars left
    /// out. It reads a fresh store, as the upcoming read does, so a moved event is read at its
    /// new time.
    static func events(
        in range: DateInterval,
        disabledCalendarIDs: Set<String> = []
    ) -> [UnifiedCalendarEvent] {
        #if DEBUG
        if refusesBotRead("events") { return [] }
        #endif
        let freshStore = EKEventStore()
        // EventKit reads every calendar for a nil or empty list, so the read asks for the
        // calendars it may take by name and returns early when it may take none.
        let available = freshStore.calendars(for: .event)
        guard let allowedIDs = Self.allowedCalendarIDs(
            available: available.map(\.calendarIdentifier), disabled: disabledCalendarIDs)
        else { return [] }
        let allowed = available.filter { allowedIDs.contains($0.calendarIdentifier) }
        let predicate = freshStore.predicateForEvents(withStart: range.start, end: range.end, calendars: allowed)
        let events = freshStore.events(matching: predicate)
        return UnifiedCalendarEvent
            .filter(
                events.compactMap { Self.unified($0, includingAllDay: true, markingChangeable: true) },
                disabledCalendarIDs: disabledCalendarIDs)
            .filter { $0.endDate > range.start && $0.startDate < range.end }
            .sorted { $0.startDate < $1.startDate }
    }

    /// All day events come only to a caller that asks: the reads behind reminders, recording and
    /// Settings act on timed meetings.
    static func unified(
        _ event: EKEvent, includingAllDay: Bool = false, markingChangeable: Bool = false
    ) -> UnifiedCalendarEvent? {
        guard let startDate = event.startDate, var endDate = event.endDate else { return nil }
        if event.isAllDay {
            guard includingAllDay else { return nil }
            // EventKit ends an all day event inside its last day. The connected accounts end it
            // at the midnight after, and one rule has to hold for both.
            let calendar = Calendar.current
            let lastDay = calendar.startOfDay(for: max(startDate, endDate.addingTimeInterval(-1)))
            endDate = calendar.date(byAdding: .day, value: 1, to: lastDay) ?? endDate
        }
        let eventID = event.eventIdentifier ?? UUID().uuidString
        var unified = UnifiedCalendarEvent(
            id: eventID,
            title: event.title ?? "Meeting",
            startDate: startDate,
            endDate: endDate,
            isAllDay: event.isAllDay,
            source: .eventKit,
            calendarID: event.calendar?.calendarIdentifier,
            calendarOccurrence: Self.occurrenceReference(
                for: event,
                eventID: eventID,
                startDate: startDate
            ),
            meetingURL: Self.extractMeetingURL(from: event),
            joinAccount: MeetingJoinLink.macCalendarAccount(
                ownGuestAddress: (event.attendees ?? []).first(where: \.isCurrentUser)?.url.absoluteString
                    ?? event.organizer.flatMap { $0.isCurrentUser ? $0.url.absoluteString : nil },
                calendarTitle: event.calendar?.title,
                sourceTitle: event.calendar?.source?.title
            ),
            attendees: Self.attendees(from: event),
            availability: CalendarAvailability(event.availability),
            reminders: CalendarReminder.eventKit(event.alarms, start: startDate),
            repeatRule: CalendarRepeatRule(event.recurrenceRules?.first)
        )
        // The event carries its calendar's name and colour, as an account event does, so every
        // reader that draws it shows the calendar it stands on.
        unified.calendarName = event.calendar?.title
        unified.calendarColorHex = Self.hexString(from: event.calendar?.cgColor)
        // And its own zone, so a form opens with the clock times and the zone word the event
        // was made in, not with this Mac's zone over them.
        unified.timeZone = event.timeZone
        // Only the Calendar page offers to change a Mac event. The other reads leave it closed,
        // since no editor of theirs can write it.
        if markingChangeable {
            unified.calendarUID = event.calendarItemExternalIdentifier
            unified.canModify = isChangeable(
                calendarAllowsChanges: event.calendar?.allowsContentModifications ?? false,
                organizerIsMe: event.organizer?.isCurrentUser)
        }
        return unified
    }

    /// An event without an organizer is the person's own.
    static func isChangeable(calendarAllowsChanges: Bool, organizerIsMe: Bool?) -> Bool {
        calendarAllowsChanges && (organizerIsMe ?? true)
    }

    /// Finds events that left the read window. An occurrence of a series has no ID of its own, so it
    /// is looked for in the weeks around it.
    static func currentEvents(_ missing: [UnifiedCalendarEvent], now: Date) -> [UnifiedCalendarEvent] {
        #if DEBUG
        if refusesBotRead("currentEvents") { return [] }
        #endif
        guard !missing.isEmpty else { return [] }
        let store = EKEventStore()
        let isSeries = { (event: UnifiedCalendarEvent) in event.resolvedCalendarOccurrence.seriesID != nil }
        let single = missing.filter { !isSeries($0) }.compactMap { event in
            store.event(withIdentifier: event.id).flatMap { Self.unified($0) }
        }
        let wanted = Set(missing.filter(isSeries).map(CalendarAnswers.key))
        guard !wanted.isEmpty else { return single }
        let weeks: TimeInterval = 60 * 86_400
        let nearby = store.predicateForEvents(withStart: now.addingTimeInterval(-weeks), end: now.addingTimeInterval(weeks), calendars: nil)
        return single + store.events(matching: nearby).compactMap { Self.unified($0) }.filter { wanted.contains(CalendarAnswers.key($0)) }
    }

    static func occurrenceReference(
        for event: EKEvent,
        eventID: String,
        startDate: Date
    ) -> CalendarOccurrenceReference {
        let isRecurring = event.hasRecurrenceRules || event.isDetached
        return CalendarOccurrenceReference(
            provider: .eventKit,
            calendarID: event.calendar?.calendarIdentifier,
            eventID: eventID,
            seriesID: isRecurring
                ? (event.calendarItemExternalIdentifier ?? eventID)
                : nil,
            originalStartTime: isRecurring
                ? (event.occurrenceDate ?? startDate)
                : startDate
        )
    }

    private static func attendees(from event: EKEvent) -> [CalendarAttendee] {
        let participants = [event.organizer].compactMap { $0 } + (event.attendees ?? [])
        let attendees = participants.compactMap { participant -> CalendarAttendee? in
            guard participant.participantType != .resource,
                  participant.participantType != .room else { return nil }
            return CalendarAttendee(
                identifier: participant.url.absoluteString,
                displayName: participant.name,
                emailAddress: participant.url.absoluteString
            )
        }
        return CalendarAttendee.deduplicated(attendees)
    }

    /// Resolves participants at the persistence boundary so recording entry
    /// points only need to carry the existing occurrence identity.
    static func attendees(for occurrence: CalendarOccurrenceReference) -> [CalendarAttendee] {
        #if DEBUG
        if refusesBotRead("attendees") { return [] }
        #endif
        guard occurrence.provider == .eventKit else { return [] }

        let freshStore = EKEventStore()
        if let event = freshStore.event(withIdentifier: occurrence.eventID) {
            return Self.attendees(from: event)
        }

        let start = occurrence.originalStartTime.addingTimeInterval(-60)
        let end = occurrence.originalStartTime.addingTimeInterval(60)
        let predicate = freshStore.predicateForEvents(withStart: start, end: end, calendars: nil)
        guard let event = freshStore.events(matching: predicate).first(where: {
            Self.occurrenceReference(
                for: $0,
                eventID: $0.eventIdentifier ?? "",
                startDate: $0.startDate
            ).identityKey == occurrence.identityKey
        }) else {
            return []
        }
        return Self.attendees(from: event)
    }

    /// Enumerate every event calendar EventKit exposes — iCloud, On-My-Mac,
    /// Exchange, and any Google account linked via System Settings > Internet
    /// Accounts. Used by Settings to surface which calendars Transcriber is reading
    /// from and to power per-calendar enable/disable.
    /// Produces a value-only snapshot so EventKit objects never cross the
    /// background boundary used by Settings and calendar-monitor refreshes.
    static func availableCalendars() -> [AvailableCalendar] {
        #if DEBUG
        if refusesBotRead("availableCalendars") { return [] }
        #endif
        let freshStore = EKEventStore()
        return freshStore.calendars(for: .event)
            .map { cal in
                AvailableCalendar(
                    id: cal.calendarIdentifier,
                    title: cal.title,
                    sourceTitle: cal.source.title,
                    colorHex: Self.hexString(from: cal.cgColor),
                    typeLabel: Self.typeLabel(for: cal.type)
                )
            }
            .sorted { lhs, rhs in
                if lhs.sourceTitle != rhs.sourceTitle { return lhs.sourceTitle < rhs.sourceTitle }
                return lhs.title < rhs.title
            }
    }

    private static func hexString(from cgColor: CGColor?) -> String? {
        guard let cgColor, let nsColor = NSColor(cgColor: cgColor)?.usingColorSpace(.sRGB) else { return nil }
        let r = Int(round(nsColor.redComponent * 255))
        let g = Int(round(nsColor.greenComponent * 255))
        let b = Int(round(nsColor.blueComponent * 255))
        return String(format: "%02x%02x%02x", r, g, b)
    }

    private static func typeLabel(for type: EKCalendarType) -> String {
        switch type {
        case .local: return "Local"
        case .calDAV: return "CalDAV"
        case .exchange: return "Exchange"
        case .subscription: return "Subscription"
        case .birthday: return "Birthday"
        @unknown default: return "Calendar"
        }
    }

    // MARK: - 1. MEETING URL EXTRACTION

    /// Extract a meeting join URL from an EventKit event.
    /// Checks the event URL, location, and notes for known meeting link patterns.
    private static let meetingURLPattern: NSRegularExpression? = {
        let patterns = [
            "https://[a-z0-9.-]*zoom\\.us/j/[^\\s\"<>]+",
            "https://meet\\.google\\.com/[a-z]{3}-[a-z]{4}-[a-z]{3}[^\\s\"<>]*",
            "https://teams\\.microsoft\\.com/l/meetup-join/[^\\s\"<>]+",
            "https://teams\\.microsoft\\.com/meet/[^/?#\\s\"<>][^\\s\"<>]*",
            "https://teams\\.live\\.com/meet/[^/?#\\s\"<>][^\\s\"<>]*",
            "https://[a-z0-9.-]*webex\\.com/[^\\s\"<>]+/j\\.php[^\\s\"<>]*",
            "https://[a-z0-9.-]*chime\\.aws/[^\\s\"<>]+",
            "https://facetime\\.apple\\.com/join[^\\s\"<>]*",
            "https://app\\.slack\\.com/huddle/[A-Z0-9]+/[A-Z0-9]+[^\\s\"<>]*",
        ]
        return try? NSRegularExpression(pattern: "(\(patterns.joined(separator: "|")))", options: .caseInsensitive)
    }()

    static func extractMeetingURL(from event: EKEvent) -> URL? {
        // 1. Explicit event URL (set by calendar provider)
        if let url = event.url, isMeetingURL(url) {
            return url
        }

        // 2. Calendar's separate video-call field, when available.
        if let url = meetingURLFromCalendarVideoCall(event) {
            return url
        }

        // 3. Search location field
        if let location = event.location, let url = findMeetingURL(in: location) {
            return url
        }

        // 4. Search notes/description
        if let notes = event.notes, let url = findMeetingURL(in: notes) {
            return url
        }

        return nil
    }

    /// EventKit does not publicly expose an event's separate Calendar video-call
    /// field. This undocumented accessor is best effort: verify its signature
    /// and return nil when it disappears or returns an unsupported value.
    static func meetingURLFromCalendarVideoCall(_ object: NSObject) -> URL? {
        if let url = calendarObjectValue(object, selectorName: "conferenceURL") as? URL, isMeetingURL(url) {
            return url
        }
        guard let conference = calendarObjectValue(object, selectorName: "virtualConference") as? NSObject,
              let methods = calendarObjectValue(conference, selectorName: "joinMethods") as? [NSObject] else { return nil }
        for method in methods {
            if let url = calendarObjectValue(method, selectorName: "URL") as? URL, isMeetingURL(url) {
                return url
            }
        }
        return nil
    }

    private static func calendarObjectValue(_ object: NSObject, selectorName: String) -> AnyObject? {
        let selector = NSSelectorFromString(selectorName)
        guard let cls = object_getClass(object),
              let method = class_getInstanceMethod(cls, selector),
              method_getNumberOfArguments(method) == 2,
              let signature = method_getTypeEncoding(method), signature.pointee == 64 else { return nil }
        return object.perform(selector)?.takeUnretainedValue()
    }

    private static func isMeetingURL(_ url: URL) -> Bool {
        guard let host = url.host?.lowercased() else { return false }
        // Slack: only huddle URLs are meetings; app.slack.com/client/... etc. are not.
        if host == "app.slack.com" {
            return url.path.hasPrefix("/huddle/")
        }
        // Teams free: only /meet/<id> links are meetings, matching the text patterns.
        if host == "teams.live.com" {
            let parts = url.path.split(separator: "/", omittingEmptySubsequences: false)
            return parts.count > 2 && parts[1] == "meet" && !parts[2].isEmpty
        }
        let meetingHosts = ["zoom.us", "meet.google.com", "teams.microsoft.com", "webex.com", "chime.aws", "facetime.apple.com"]
        return meetingHosts.contains(where: { host.hasSuffix($0) })
    }

    static func findMeetingURL(in text: String) -> URL? {
        guard let regex = meetingURLPattern else { return nil }
        let range = NSRange(text.startIndex..., in: text)
        guard let match = regex.firstMatch(in: text, range: range) else { return nil }
        guard let matchRange = Range(match.range, in: text) else { return nil }
        return URL(string: String(text[matchRange]))
    }

}
