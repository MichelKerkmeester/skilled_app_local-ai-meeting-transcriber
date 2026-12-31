// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Panel Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// What the right panel says, worked out from the inputs the grid reads. Nothing here draws,
// reads a store or writes a calendar, so a test reaches every state without a window.
import Foundation
import TranscriberCore

// MARK: - 1. INPUT
/// Everything the panel's rules read.
struct CalendarPanelSource {
    var inputs: CalendarPageInputs
    var allDayEvents: [UnifiedCalendarEvent] = []
    /// The events the app holds for the days to come, which reach past the shown range.
    var comingEvents: [UnifiedCalendarEvent] = []
    /// The accounts that may change events.
    var consentedAccounts: Set<String> = []
    var now: Date
    var calendar: Calendar = .current

    var rangeEvents: [UnifiedCalendarEvent] { inputs.events + allDayEvents }

    /// The keys of the events no meeting stands behind: the range's own marks, extended to the
    /// coming events the range's read does not reach, so an event without a meeting is marked
    /// everywhere the panel reads, also beyond the shown range.
    var plainKeys: Set<String> {
        let named = CalendarScreenEventRules.namedKeys(meetings: inputs.recorded + inputs.seriesMeetings)
        return inputs.plainEventKeys.union(
            CalendarScreenEventRules.plainEventKeys(events: comingEvents, namedKeys: named))
    }
}

// MARK: - 2. CHOSEN ITEM
struct CalendarPanelDetail: Equatable {
    enum Kind: Equatable { case recorded, live, coming, past }

    var id: TodayCardID
    var title: String
    var kind: Kind
    var facts: String
    var event: UnifiedCalendarEvent? = nil
    var meetingID: Int64? = nil
    var recordingPath: String? = nil
    /// The people of a meeting on one line, with how many of the guests accepted.
    var people: String? = nil
    var accepted = 0
    var folderName: String? = nil
    var summary: String? = nil
    var tasks: [CalendarTaskLine] = []
    /// The join that the split button runs, then the other ways. Empty without a link.
    var joins: [MeetingJoinDefaultAction] = []
    var canAdd = false
    var canAnswer = false
    var canEdit = false
    var canCopy = false
    /// A quiet Add to meetings stands at the foot: the event has no meeting behind it.
    var addsToMeetings = false
    /// The account may not change events.
    var viewOnly = false

    var summaryTitle: String {
        kind == .recorded || kind == .live ? CalendarCopy.DetailPane.summary : CalendarCopy.DetailPane.lastTime
    }

    var answer: CalendarEventResponse? { canAnswer ? event?.myResponse : nil }

    var answerSentence: String? {
        switch answer {
        case .needsAction:
            let organizer = event?.guests.first { $0.isOrganizer && !$0.isSelf }
            return organizer.map { CalendarScreenPanelCopy.invited(by: $0.displayName) }
                ?? CalendarScreenPanelCopy.notAnswered
        case .declined: return CalendarScreenPanelCopy.declined
        default: return nil
        }
    }

    /// The word at the left of the foot, for an item that has an event behind it.
    var footLabel: String {
        answer == nil || answer == .accepted ? CalendarScreenPanelCopy.event : CalendarScreenPanelCopy.invitation
    }
}

// MARK: - 3. IDLE
struct CalendarPanelLive: Equatable {
    let meetingID: Int64
    let title: String
    let start: Date
}

struct CalendarPanelNext: Equatable {
    let id: TodayCardID
    let event: UnifiedCalendarEvent
    let heading: String
    let time: String
    var people: String? = nil
    var summary: String? = nil
    var joins: [MeetingJoinDefaultAction] = []
}

struct CalendarPanelTaskGroup: Equatable, Identifiable {
    let id: TodayCardID
    let title: String
    let tasks: [CalendarTaskLine]
}

struct CalendarPanelWeek: Equatable {
    let title: String
    let facts: String
}

struct CalendarPanelIdle: Equatable {
    var live: CalendarPanelLive? = nil
    var next: CalendarPanelNext? = nil
    var taskGroups: [CalendarPanelTaskGroup] = []
    var week: CalendarPanelWeek? = nil

    var openTaskCount: Int { taskGroups.reduce(0) { $0 + $1.tasks.count } }
}

// MARK: - 4. DAY LIST
struct CalendarPanelDayRow: Equatable, Identifiable {
    let id: TodayCardID
    let time: String
    let title: String
}

struct CalendarPanelDay: Equatable {
    let day: Date
    let title: String
    let facts: String
    let rows: [CalendarPanelDayRow]
}

// MARK: - 5. RULES
enum CalendarScreenPanelModel {
    static func detail(of id: TodayCardID, in source: CalendarPanelSource) -> CalendarPanelDetail? {
        switch id {
        case .meeting(let meetingID):
            let meetings = source.inputs.recorded + source.inputs.seriesMeetings
            guard let meeting = meetings.first(where: { $0.id == meetingID }) else { return nil }
            return detail(of: meeting, in: source)
        case .event(let key):
            let events = source.rangeEvents + source.comingEvents
            guard let event = events.first(where: { CalendarAnswers.key($0) == key }) else { return nil }
            return detail(of: event, in: source)
        }
    }

    private static func detail(of meeting: MeetingRecord, in source: CalendarPanelSource) -> CalendarPanelDetail? {
        guard let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { return nil }
        let isLive = meeting.status == .recording && start <= source.now
        let end = isLive ? source.now : start.addingTimeInterval(max(0, meeting.durationSeconds))
        let event = event(of: meeting, in: source)
        var detail = CalendarPanelDetail(
            id: .meeting(meeting.id), title: meeting.title, kind: isLive ? .live : .recorded,
            facts: facts(start: start, end: end, isAllDay: false, source: source), meetingID: meeting.id)
        detail.people = CalendarPageModel.firstNamesLine(source.inputs.attendeesByMeeting[meeting.id] ?? [])
        detail.accepted = event?.guests.filter { $0.response == .accepted }.count ?? 0
        detail.folderName = meeting.folderID.flatMap { source.inputs.folderNamesByID[$0] }
        detail.summary = CalendarPageModel.summary(of: meeting.formattedNotes)
        detail.tasks = CalendarPageModel.openTasks(of: meeting)
        // A recording that is gone earns no Play button.
        if !isLive { detail.recordingPath = source.inputs.playableRecordingPaths[meeting.id] }
        if let event { allow(event, into: &detail, source: source) }
        return detail
    }

    private static func detail(of event: UnifiedCalendarEvent, in source: CalendarPanelSource) -> CalendarPanelDetail {
        let hasEnded = event.endDate <= source.now
        var words = facts(start: event.startDate, end: event.endDate, isAllDay: event.isAllDay, source: source)
        if !event.isAllDay, event.startDate.timeIntervalSince(source.now) <= 24 * 3_600,
           let soon = CalendarPageModel.relativeLabel(start: event.startDate, now: source.now) {
            // The relative phrase never breaks after "in": non-breaking spaces keep it whole.
            words += " · \(soon.replacingOccurrences(of: " ", with: "\u{00A0}"))"
        }
        var detail = CalendarPanelDetail(
            id: .event(CalendarAnswers.key(event)), title: event.title, kind: hasEnded ? .past : .coming,
            facts: words)
        if let last = lastMeeting(of: event, in: source) {
            detail.folderName = last.folderID.flatMap { source.inputs.folderNamesByID[$0] }
            detail.summary = CalendarPageModel.summary(of: last.formattedNotes)
            detail.tasks = CalendarPageModel.openTasks(of: last)
        }
        if event.guests.isEmpty {
            detail.people = CalendarPageModel.firstNamesLine(event.attendees.map(\.displayName))
        }
        if !hasEnded, !event.isAllDay {
            detail.joins = joins(for: event, inputs: source.inputs)
            // Add to meetings is not pushed as the main action of an event no meeting stands
            // behind; it stays in the event's menu.
            detail.canAdd = !Self.isPlain(event, in: source)
            // The quiet way at the foot stands for an event no meeting stands behind.
            detail.addsToMeetings = Self.isPlain(event, in: source)
        }
        allow(event, into: &detail, source: source)
        return detail
    }

    /// Whether the page treats one event as an event without a meeting.
    private static func isPlain(_ event: UnifiedCalendarEvent, in source: CalendarPanelSource) -> Bool {
        CalendarScreenEventRules.isPlain(event, plainKeys: source.plainKeys)
    }

    /// What the account and the provider let a person do with an event.
    private static func allow(_ event: UnifiedCalendarEvent, into detail: inout CalendarPanelDetail,
                              source: CalendarPanelSource) {
        detail.event = event
        // A Mac calendar takes changes and copies, and no answer: it cannot change a participant.
        guard event.source != .eventKit else {
            detail.canEdit = event.canModify
            detail.canCopy = event.canModify
            return
        }
        let consented = event.accountID.map(source.consentedAccounts.contains) ?? false
        detail.viewOnly = !consented
        detail.canAnswer = consented && event.myResponse != nil
        detail.canEdit = consented && event.canModify
        detail.canCopy = consented
    }

    private static func event(of meeting: MeetingRecord, in source: CalendarPanelSource) -> UnifiedCalendarEvent? {
        let events = source.rangeEvents
        let names = source.inputs.knownAs.values.reduce(into: Set(events.map(CalendarAnswers.key))) { $0.formUnion($1) }
        return events.first { $0.id == meeting.calendarEventID }
            ?? events.first {
                CalendarMeetings.isStored(meeting, for: $0, knownAs: source.inputs.knownAs[CalendarAnswers.key($0)] ?? [],
                                          among: names, at: source.now, calendar: source.calendar)
            }
    }

    private static func lastMeeting(of event: UnifiedCalendarEvent, in source: CalendarPanelSource) -> MeetingRecord? {
        CalendarPageModel.lastSeriesMeeting(
            of: event, in: source.inputs.seriesMeetings + source.inputs.recorded, knownAs: source.inputs.knownAs)
    }

    /// The ways into a call, the person's own default first. While a recording runs only the
    /// plain join is safe.
    static func joins(for event: UnifiedCalendarEvent, inputs: CalendarPageInputs) -> [MeetingJoinDefaultAction] {
        guard case .join(let first) = TodayEventPrimary.resolve(
            hasMeetingURL: event.meetingURL != nil, joinDefault: inputs.joinDefault,
            isRecordingBusy: inputs.isRecordingBusy) else { return [] }
        guard !inputs.isRecordingBusy else { return [first] }
        return [first] + MeetingJoinDefaultAction.allCases.filter { $0 != first }
    }

    // MARK: Idle

    static func idle(anchor: Date, running: CalendarPanelLive?, in source: CalendarPanelSource) -> CalendarPanelIdle {
        idle(anchor: anchor, running: running, next: nextEvent(in: source), in: source)
    }

    /// The idle panel from a next event already worked out, so a drawing that holds it never
    /// scans the coming events a second time for the same answer.
    static func idle(anchor: Date, running: CalendarPanelLive?, next: UnifiedCalendarEvent?,
                     in source: CalendarPanelSource) -> CalendarPanelIdle {
        var idle = CalendarPanelIdle()
        idle.live = running ?? source.inputs.recorded.first { $0.status == .recording }.flatMap { meeting in
            MeetingBrowserLogic.parseDate(meeting.startTime).map {
                CalendarPanelLive(meetingID: meeting.id, title: meeting.title, start: $0)
            }
        }
        var groups: [CalendarPanelTaskGroup] = []
        var grouped: Set<Int64> = []
        if let event = next {
            let id = TodayCardID.event(CalendarAnswers.key(event))
            let soon = event.startDate.timeIntervalSince(source.now) <= 24 * 3_600
                && source.calendar.isDate(event.startDate, inSameDayAs: source.now)
            let relative = soon ? CalendarPageModel.relativeLabel(start: event.startDate, now: source.now) : nil
            let clock = CalendarPageModel.clockLabel(event.startDate, calendar: source.calendar)
            var next = CalendarPanelNext(
                id: id, event: event,
                heading: relative.map(CalendarScreenPanelCopy.nextIn) ?? CalendarScreenPanelCopy.next,
                time: soon ? clock : "\(dayWords(event.startDate, source: source)) · \(clock)")
            next.people = CalendarPageModel.firstNamesLine(
                event.guests.isEmpty ? event.attendees.map(\.displayName)
                    : event.guests.filter { !$0.isSelf }.map(\.displayName))
            next.joins = joins(for: event, inputs: source.inputs)
            if let last = lastMeeting(of: event, in: source) {
                next.summary = CalendarPageModel.summary(of: last.formattedNotes)
                let tasks = CalendarPageModel.openTasks(of: last)
                if !tasks.isEmpty {
                    groups.append(CalendarPanelTaskGroup(id: .meeting(last.id), title: event.title, tasks: tasks))
                    grouped.insert(last.id)
                }
            }
            idle.next = next
        }
        let recorded = source.inputs.recorded
            .compactMap { meeting in MeetingBrowserLogic.parseDate(meeting.startTime).map { (meeting, $0) } }
            .filter { !grouped.contains($0.0.id) && $0.0.status != .recording }
            .sorted { $0.1 > $1.1 }
        for (meeting, start) in recorded {
            let tasks = CalendarPageModel.openTasks(of: meeting)
            guard !tasks.isEmpty else { continue }
            groups.append(CalendarPanelTaskGroup(
                id: .meeting(meeting.id), title: "\(meeting.title) · \(dayWords(start, source: source))", tasks: tasks))
        }
        idle.taskGroups = groups
        idle.week = week(anchor: anchor, source: source)
        return idle
    }

    /// The first timed event still to start that the person has not declined. An event no
    /// meeting stands behind is no next meeting, also beyond the shown range, where the
    /// range's own marks do not reach.
    static func nextEvent(in source: CalendarPanelSource) -> UnifiedCalendarEvent? {
        let plainKeys = source.plainKeys
        return (source.inputs.events + source.comingEvents)
            .filter {
                !$0.isAllDay && $0.startDate > source.now && !$0.isDeclined
                    && !CalendarScreenEventRules.isPlain($0, plainKeys: plainKeys)
            }
            .min { ($0.startDate, $0.title) < ($1.startDate, $1.title) }
    }

    private static func week(anchor: Date, source: CalendarPanelSource) -> CalendarPanelWeek? {
        var inputs = source.inputs
        // An event no meeting stands behind is not counted as a meeting in the week facts.
        let plainKeys = source.plainKeys
        inputs.events = inputs.events.filter { !CalendarScreenEventRules.isPlain($0, plainKeys: plainKeys) }
        let week = CalendarPageModel.weekSnapshot(
            anchor: anchor, now: source.now, inputs: inputs, calendar: source.calendar)
        var parts: [String] = []
        if week.recordedCount > 0 {
            parts.append("\(week.recordedCount) recorded")
            if week.recordedSeconds > 0 { parts.append(CalendarPageModel.durationLabel(seconds: week.recordedSeconds)) }
        }
        if week.liveCount > 0 { parts.append("\(week.liveCount) live") }
        if week.upcomingCount > 0 { parts.append("\(week.upcomingCount) to come") }
        guard !parts.isEmpty else { return nil }
        let isNow = week.weekStart == CalendarPageModel.weekStart(of: source.now, calendar: source.calendar)
        return CalendarPanelWeek(
            title: isNow ? CalendarScreenPanelCopy.thisWeek : CalendarScreenPanelCopy.weekNumber(
                TranscriberCalendarLogic.weekNumber(of: week.weekStart, calendar: source.calendar)),
            facts: parts.joined(separator: " · "))
    }

    // MARK: Day list

    static func dayList(_ date: Date, in source: CalendarPanelSource) -> CalendarPanelDay {
        let calendar = source.calendar
        let day = calendar.startOfDay(for: date)
        let snapshot = CalendarPageModel.snapshot(day: day, now: source.now, inputs: source.inputs, calendar: calendar)
        let blocks = snapshot.blocks.filter { calendar.isDate($0.start, inSameDayAs: day) }
        var rows = blocks.map {
            (start: $0.start, row: CalendarPanelDayRow(
                id: $0.id, time: CalendarPageModel.clockLabel($0.start, calendar: calendar), title: $0.title))
        }
        // The page model leaves out what has ended, and this page still shows it.
        let shown = Set(blocks.compactMap { $0.event.map(CalendarAnswers.key) })
        let meetings = source.inputs.recorded
        let names = source.inputs.knownAs.values.reduce(into: Set(source.inputs.events.map(CalendarAnswers.key))) {
            $0.formUnion($1)
        }
        for event in source.inputs.events where !event.isAllDay && calendar.isDate(event.startDate, inSameDayAs: day) {
            let key = CalendarAnswers.key(event)
            guard !shown.contains(key), event.endDate <= source.now, !meetings.contains(where: {
                CalendarMeetings.isStored($0, for: event, knownAs: source.inputs.knownAs[key] ?? [],
                                          among: names, at: source.now, calendar: calendar)
            }) else { continue }
            rows.append((event.startDate, CalendarPanelDayRow(
                id: .event(key), time: CalendarPageModel.clockLabel(event.startDate, calendar: calendar),
                title: event.title)))
        }
        let allDay = source.allDayEvents
            .filter { $0.startDate < (calendar.date(byAdding: .day, value: 1, to: day) ?? day) && $0.endDate > day }
            .map { CalendarPanelDayRow(id: .event(CalendarAnswers.key($0)), time: CalendarScreenPanelCopy.allDay,
                                       title: $0.title) }
        let recorded = blocks.filter { $0.kind != .upcoming }.count
        var parts: [String] = []
        if recorded > 0 { parts.append("\(recorded) recorded") }
        let coming = rows.count - recorded
        if coming > 0 { parts.append(coming == 1 ? "1 event" : "\(coming) events") }
        return CalendarPanelDay(
            day: day, title: words(day, format: "EEEE d MMM", calendar: calendar),
            facts: parts.joined(separator: " · "),
            rows: allDay + rows.sorted { $0.start < $1.start }.map(\.row))
    }

    // MARK: Words

    static func words(_ date: Date, format: String, calendar: Calendar) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = format
        return formatter.string(from: date)
    }

    private static func dayWords(_ date: Date, source: CalendarPanelSource) -> String {
        source.calendar.isDate(date, inSameDayAs: source.now)
            ? CalendarScreenPanelCopy.today : words(date, format: "EEE d MMM", calendar: source.calendar)
    }

    static func facts(start: Date, end: Date, isAllDay: Bool, source: CalendarPanelSource) -> String {
        facts(start: start, end: end, isAllDay: isAllDay, calendar: source.calendar)
    }

    static func facts(start: Date, end: Date, isAllDay: Bool, calendar: Calendar) -> String {
        let day = words(start, format: "EEE d MMM", calendar: calendar)
        guard !isAllDay else { return "\(day) · \(CalendarScreenPanelCopy.allDay)" }
        let times = "\(CalendarPageModel.clockLabel(start, calendar: calendar))–"
            + CalendarPageModel.clockLabel(end, calendar: calendar)
        return "\(day) · \(times) · \(CalendarPageModel.durationLabel(seconds: end.timeIntervalSince(start)))"
    }

    static func keptTime(start: Date, end: Date, calendar: Calendar) -> String {
        "\(words(start, format: "EEE d MMM", calendar: calendar)), "
            + "\(CalendarPageModel.clockLabel(start, calendar: calendar))–"
            + CalendarPageModel.clockLabel(end, calendar: calendar)
    }

    /// The call service a link belongs to, by its host.
    static func callName(_ url: URL) -> String {
        let host = url.host?.lowercased() ?? ""
        if host.hasSuffix("meet.google.com") { return CalendarScreenPanelCopy.googleMeet }
        if host.hasSuffix("teams.microsoft.com") || host.hasSuffix("teams.live.com") {
            return CalendarScreenPanelCopy.teams
        }
        if host.hasSuffix("zoom.us") { return CalendarScreenPanelCopy.zoom }
        return CalendarScreenPanelCopy.videoCall
    }

    static func repeatWords(_ event: UnifiedCalendarEvent, calendar: Calendar) -> String? {
        guard event.isRecurring else { return nil }
        if let rule = event.repeatRule, rule.frequency == .weekly, rule.interval == 1, rule.weekdays.count == 1 {
            return CalendarScreenPanelCopy.every(words(event.startDate, format: "EEEE", calendar: calendar))
        }
        return CalendarCopy.EventEditor.repeats
    }

    static func reminderWords(_ reminders: [CalendarReminder]?) -> String? {
        let words = (reminders ?? []).filter { $0.minutesBefore >= 0 }.map {
            $0.minutesBefore == 0 ? CalendarScreenPanelCopy.atStart : CalendarScreenPanelCopy.before(minutes: $0.minutesBefore)
        }
        return words.isEmpty ? nil : words.joined(separator: ", ")
    }
}
