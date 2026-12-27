// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Page Model Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Calendar page model")
struct CalendarPageModelTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }

    private func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private func iso(_ date: Date) -> String { ISO8601DateFormatter().string(from: date) }

    private func meeting(
        _ id: Int64, _ title: String, day: Int, hour: Int, minute: Int = 0, minutes: Double = 25,
        notes: String = "", eventID: String? = nil, occurrence: CalendarOccurrenceReference? = nil,
        status: MeetingStatus = .completed
    ) -> MeetingRecord {
        MeetingRecord(
            id: id, title: title, startTime: iso(date(day, hour, minute)), durationSeconds: minutes * 60,
            rawTranscript: "", formattedNotes: notes, wordCount: 0, folderID: nil,
            calendarEventID: eventID, calendarOccurrence: occurrence, micAudioPath: nil,
            systemAudioPath: nil, status: status)
    }

    private func event(
        _ id: String, _ title: String, day: Int, hour: Int, minute: Int = 0, minutes: Double = 30,
        source: UnifiedCalendarEvent.CalendarSource = .googleCalendar, calendarID: String? = "work",
        occurrence: CalendarOccurrenceReference? = nil, url: URL? = URL(string: "https://meet.example.com/fixture"),
        attendees: [String] = [], allDay: Bool = false
    ) -> UnifiedCalendarEvent {
        UnifiedCalendarEvent(
            id: id, title: title, startDate: date(day, hour, minute),
            endDate: date(day, hour, minute).addingTimeInterval(minutes * 60),
            isAllDay: allDay, source: source, calendarID: calendarID, calendarOccurrence: occurrence,
            meetingURL: url,
            attendees: attendees.compactMap { CalendarAttendee(identifier: $0, displayName: $0, emailAddress: nil) })
    }

    private func occurrence(_ series: String?, _ eventID: String = "occurrence-event", provider: CalendarOccurrenceReference.Provider = .googleCalendar) -> CalendarOccurrenceReference {
        CalendarOccurrenceReference(provider: provider, calendarID: "work", eventID: eventID, seriesID: series, originalStartTime: date(3, 14))
    }

    private var quilletNotes: String {
        """
        ## Summary
        We chose the second layout.

        ## Action items
        - [ ] Send the second layout to Jordan {owner=Jordan Vale, due=2026-12-11}
        - [ ] Cut one line from the header
        - [x] Draft the first layout
        - [ ] Check the header in a small window
        """
    }

    private func todayInputs() -> CalendarPageInputs {
        let recorded = [
            meeting(1, "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 25),
            meeting(2, "Halvik launch standup", day: 10, hour: 11, minute: 3, minutes: 24),
        ]
        let series = [
            meeting(11, "Quillet weekly sync", day: 3, hour: 14, minutes: 30, notes: quilletNotes, occurrence: occurrence("quillet-weekly")),
            meeting(12, "Silparth hiring loop", day: 3, hour: 16, minutes: 45,
                    notes: "## Summary\nTwo people made it to round two.\n\n## Action items\n- [ ] Agree on the questions for round two\n",
                    occurrence: occurrence("silparth-loop")),
            meeting(13, "Telodo roadmap sync", day: 3, hour: 17, minutes: 30,
                    notes: "## Summary\nSearch comes before sharing.\n\n## Action items\n- [ ] Ask for the export numbers\n",
                    occurrence: occurrence("telodo-roadmap")),
        ]
        let events = [
            event("quillet-10", "Quillet weekly sync", day: 10, hour: 14, minutes: 30,
                  occurrence: occurrence("quillet-weekly", "quillet-10"), attendees: ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
            event("silparth-10", "Silparth hiring loop", day: 10, hour: 16, minutes: 45,
                  occurrence: occurrence("silparth-loop", "silparth-10"), attendees: ["Jordan Vale"]),
            event("telodo-10", "Telodo roadmap sync", day: 10, hour: 17, minutes: 45,
                  occurrence: occurrence("telodo-roadmap", "telodo-10"), attendees: ["Avery Quinn", "Sam Ortega"]),
        ]
        return CalendarPageInputs(recorded: recorded, seriesMeetings: series, events: events)
    }

    @Test("Today draws five blocks, the facts line and only the next card joins")
    func todaySnapshot() throws {
        let snapshot = CalendarPageModel.snapshot(day: date(10, 0), now: date(10, 13, 35), inputs: todayInputs(), calendar: calendar)
        #expect(snapshot.relation == .today)
        #expect(snapshot.factsLine == "Week 50 · 2 recorded · 49 min · 3 to come · Next at 14:00")
        #expect(snapshot.blocks.map(\.title) == ["Zorvane quarterly planning", "Halvik launch standup", "Quillet weekly sync", "Silparth hiring loop", "Telodo roadmap sync"])
        #expect(snapshot.blocks.map(\.kind) == [.recorded, .recorded, .upcoming, .upcoming, .upcoming])
        #expect(snapshot.firstHour == 9 && snapshot.lastHour == 18)
        #expect(snapshot.blocks[2].trailing == "in 25 minutes")
        #expect(snapshot.blocks[3].trailing == "Jordan Vale")
        #expect(snapshot.blocks[4].trailing == "Avery and Sam")
        #expect(snapshot.blocks[0].trailing == "25 min")
        #expect(snapshot.cards.count == 3)
        #expect(snapshot.openTaskCount == 5)
        #expect(snapshot.cards[0].tasks.count == 3)
        #expect(snapshot.cards[0].footerLine == "Last time: We chose the second layout.")
        #expect(snapshot.cards[1].footerLine == "Last time: Two people made it to round two.")
        #expect(snapshot.cards[0].primary == .join(.joinAndRecord))
        #expect(snapshot.cards[1].primary == .none && snapshot.cards[2].primary == .none)
        #expect(snapshot.finishedCards.map(\.id) == [.meeting(1), .meeting(2)])
        #expect(snapshot.nextJoinID == .event("quillet-10"))
        #expect(snapshot.recordedCount == 2 && snapshot.upcomingCount == 3)
    }

    @Test("Yesterday shows what it left open, with owner and due words, and Yesterday in the facts")
    func yesterdaySnapshot() throws {
        let recorded = [
            meeting(21, "Quillet design review", day: 9, hour: 9, minute: 53, minutes: 30,
                    notes: "## Summary\nWe chose the second layout. Shorten the header by one line.\n\n## Action items\n- [ ] Send the second layout to Jordan {owner=Sam Ortega, due=2026-12-11}\n- [ ] Cut one line from the header {owner=Jordan Vale}\n- [ ] Check the header in a small window {owner=Sam Ortega}\n"),
            meeting(22, "Vantor budget review", day: 9, hour: 14, minutes: 41,
                    notes: "## Summary\nTravel is within budget. Tools move to January.\n"),
        ]
        let snapshot = CalendarPageModel.snapshot(day: date(9, 0), now: date(10, 13, 35), inputs: CalendarPageInputs(recorded: recorded), calendar: calendar)
        #expect(snapshot.relation == .past)
        #expect(snapshot.factsLine == "Week 50 · 2 recorded · 1h 11m · Yesterday")
        #expect(snapshot.cards.count == 2)
        #expect(snapshot.openTaskCount == 3)
        #expect(snapshot.cards[0].tasks.map(\.title) == ["Send the second layout to Jordan", "Cut one line from the header", "Check the header in a small window"])
        #expect(snapshot.cards[0].tasks[0].owner == "Sam Ortega")
        #expect(snapshot.cards[0].tasks[0].dueLabel == "11.12.2026")
        #expect(snapshot.cards[0].summaryLine == "Summary: We chose the second layout. Shorten the header by one line.")
        #expect(snapshot.cards[1].footerLine == "Nothing left open.")
        #expect(snapshot.cards[1].summaryLine == "Summary: Travel is within budget. Tools move to January.")
        #expect(snapshot.cards.allSatisfy { $0.primary == .openMeeting })
        #expect(snapshot.blocks.allSatisfy { $0.kind == .recorded })
    }

    @Test("An event already recorded shows once as its meeting, and a past event never recorded does not show")
    func storedAndPastEvents() {
        var inputs = todayInputs()
        inputs.events.append(event("quillet-10-copy", "Quillet weekly sync", day: 10, hour: 14, occurrence: occurrence("quillet-weekly", "quillet-10")))
        inputs.recorded.append(meeting(3, "Quillet weekly sync", day: 10, hour: 14, minutes: 30, occurrence: occurrence("quillet-weekly", "quillet-10")))
        inputs.events.append(event("old-one", "Old thing", day: 9, hour: 10))
        let snapshot = CalendarPageModel.snapshot(day: date(10, 0), now: date(10, 13, 35), inputs: inputs, calendar: calendar)
        #expect(!snapshot.blocks.contains { $0.id == .event("quillet-10") })
        #expect(snapshot.blocks.contains { $0.id == .meeting(3) })
        let yesterday = CalendarPageModel.snapshot(day: date(9, 0), now: date(10, 13, 35), inputs: inputs, calendar: calendar)
        #expect(!yesterday.blocks.contains { $0.title == "Old thing" })
    }

    @Test("Two meetings at one time stand side by side, and odd hours widen the column")
    func overlapsAndOddHours() {
        let inputs = CalendarPageInputs(events: [
            event("a", "Alpha", day: 11, hour: 7, minute: 30, minutes: 60),
            event("b", "Beta", day: 11, hour: 7, minute: 45, minutes: 60),
            event("c", "Gamma", day: 11, hour: 19, minute: 15, minutes: 30),
        ])
        let snapshot = CalendarPageModel.snapshot(day: date(11, 0), now: date(10, 13), inputs: inputs, calendar: calendar)
        let alpha = snapshot.blocks.first { $0.title == "Alpha" }
        let beta = snapshot.blocks.first { $0.title == "Beta" }
        #expect(alpha?.columns == 2 && beta?.columns == 2)
        #expect(alpha?.column != beta?.column)
        #expect(snapshot.firstHour == 7)
        #expect(snapshot.lastHour == 20)
    }

    @Test("A meeting across midnight shows on its start day, and a one-off event says nothing from before")
    func acrossMidnightAndOneOff() {
        let inputs = CalendarPageInputs(
            recorded: [meeting(31, "Late wrap", day: 9, hour: 23, minute: 30, minutes: 60)],
            events: [event("solo", "Solo call", day: 11, hour: 10, url: nil)])
        let ninth = CalendarPageModel.snapshot(day: date(9, 0), now: date(10, 9), inputs: inputs, calendar: calendar)
        let tenth = CalendarPageModel.snapshot(day: date(10, 0), now: date(10, 9), inputs: inputs, calendar: calendar)
        #expect(ninth.blocks.map(\.title) == ["Late wrap"])
        #expect(tenth.blocks.isEmpty)
        let eleventh = CalendarPageModel.snapshot(day: date(11, 0), now: date(10, 9), inputs: inputs, calendar: calendar)
        #expect(eleventh.cards.first?.footerLine == "Nothing from before")
        #expect(eleventh.cards.first?.primary == .addToMeetings)
    }

    @Test("An empty day and a failed source keep the recorded meetings and name the failure")
    func emptyAndFailed() {
        let empty = CalendarPageModel.snapshot(day: date(12, 0), now: date(10, 9), inputs: CalendarPageInputs(), calendar: calendar)
        #expect(empty.blocks.isEmpty && empty.cards.isEmpty)
        #expect(empty.factsLine == "Week 50")
        var inputs = todayInputs()
        inputs.failures = ["jordan@example.com: unreachable"]
        let snapshot = CalendarPageModel.snapshot(day: date(10, 0), now: date(10, 13, 35), inputs: inputs, calendar: calendar)
        #expect(snapshot.blocks.count == 5)
        #expect(snapshot.failures == ["jordan@example.com: unreachable"])
    }

    @Test("The merge keeps one entry per meeting and the filters the views apply")
    func merger() {
        let google = event("shared", "Shared meeting", day: 10, hour: 14, attendees: ["Sam Ortega"])
        var microsoft = event("shared", "Shared meeting", day: 10, hour: 14, source: .microsoftCalendar, calendarID: "ms-work", attendees: ["Jordan Vale"])
        microsoft.meetingURL = URL(string: "https://meet.example.com/shared")
        let macCopy = event("mac-1", "Shared meeting", day: 10, hour: 14, source: .eventKit, calendarID: "mac-work", attendees: ["Avery Quinn"])
        let sameCalendarTwin = event("mac-2", "Shared meeting", day: 10, hour: 14, source: .eventKit, calendarID: "mac-work")
        let hidden = event("hidden-one", "Hidden", day: 10, hour: 15)
        let merged = CalendarRangeMerger.merge([[macCopy], [google, hidden], [microsoft, sameCalendarTwin]], hiddenIDs: ["hidden-one"])
        #expect(merged.count == 2)
        #expect(merged.first?.attendees.map(\.displayName) == ["Avery Quinn", "Sam Ortega", "Jordan Vale"])
        #expect(merged.first?.meetingURL?.absoluteString == "https://meet.example.com/fixture")
        let linksOnly = CalendarRangeMerger.merge([[event("no-link", "No link", day: 10, hour: 9, url: nil)]], linksOnly: true)
        #expect(linksOnly.isEmpty)
        let allDay = CalendarRangeMerger.merge([[event("day", "Day", day: 10, hour: 9, allDay: true)]])
        #expect(allDay.isEmpty)
    }

    @Test("The sidebar count reads only the coming meetings of today the app already holds")
    func upcomingTodayCount() {
        let future = event("future", "Future", day: 10, hour: 15)
        let storedEvent = event("stored", "Stored", day: 10, hour: 16)
        let meetings = [meeting(41, "Stored", day: 10, hour: 16, minutes: 30, eventID: "stored")]
        let count = CalendarPageModel.upcomingTodayCount(
            events: [future, storedEvent, event("past", "Past", day: 10, hour: 9, minutes: 30)],
            meetings: meetings, knownAs: [:], now: date(10, 13, 35), calendar: calendar)
        #expect(count == 1)
    }

    @Test("The page keys move by day, bring today back, join and open, and the picker takes the arrows")
    func pageKeys() {
        #expect(CalendarPageKeyLogic.action(command: .shortcut(.leftArrow), pickerOpen: false) == .previousDay)
        #expect(CalendarPageKeyLogic.action(command: .shortcut(.rightArrow), pickerOpen: false) == .nextDay)
        #expect(CalendarPageKeyLogic.action(command: .shortcut(.leftArrow), pickerOpen: true) == .movePicker(days: -1))
        #expect(CalendarPageKeyLogic.action(command: .moveDown, pickerOpen: true) == .movePicker(days: 7))
        #expect(CalendarPageKeyLogic.action(command: .moveDown, pickerOpen: false) == nil)
        #expect(CalendarPageKeyLogic.action(command: .activate, pickerOpen: false) == .openChosen)
        #expect(CalendarPageKeyLogic.action(command: .activate, pickerOpen: true) == .commitPicker)
        #expect(CalendarPageKeyLogic.action(command: .escape, pickerOpen: true) == .closePicker)
        #expect(CalendarPageKeyLogic.action(command: .escape, pickerOpen: false) == nil)
        #expect(CalendarPageKeyLogic.action(command: .shortcut(TranscriberShortcut("t", .command)), pickerOpen: false) == .joinNext)
        #expect(CalendarPageKeyLogic.action(command: .shortcut(MeetingsBottomEdge.actionsShortcut), pickerOpen: false) == .toggleActions)
        #expect(CalendarPageKeyLogic.action(command: .shortcut(MeetingsBottomEdge.askShortcut), pickerOpen: false) == .ask)
        #expect(CalendarPageKeyLogic.action(command: .shortcut(MeetingsBottomEdge.actionsShortcut), pickerOpen: true) == nil)
        #expect(CalendarPageKeyLogic.action(typedText: "t", pickerOpen: false) == .goToday)
        #expect(CalendarPageKeyLogic.action(typedText: "T", pickerOpen: true) == .goToday)
        #expect(CalendarPageKeyLogic.action(typedText: "x", pickerOpen: false) == nil)
    }

    @Test("The layout stacks below 760 unzoomed points and the hour column stays in its length at every zoom")
    func layoutSweep() {
        for factor in [CGFloat(1), CGFloat(1.5), CGFloat(2)] {
            for width in stride(from: CGFloat(520), through: CGFloat(1_920), by: 40) {
                #expect(CalendarPageLayout.isStacked(pageWidth: width, factor: factor) == (width < 760 * factor))
                let column = CalendarPageLayout.hourColumnWidth(pageWidth: width, factor: factor)
                #expect(column >= 319 * factor && column <= 441 * factor)
            }
        }
        #expect(CalendarPageLayout.pageBarWraps(pageWidth: 520, controls: 600, factor: 1))
        #expect(!CalendarPageLayout.pageBarWraps(pageWidth: 1_120, controls: 600, factor: 1))
    }

    @Test("The page draws no motion of its own, so Reduce Motion changes nothing on it")
    func noMotionOfItsOwn() throws {
        let source = try readSource("native/sources/native-app/calendar-page-view.swift")
        #expect(!source.contains(".animation("))
        #expect(!source.contains(".transition("))
    }

    @Test("Reading a range for the page leaves the upcoming lists untouched")
    func upcomingListsUntouched() throws {
        let appState = AppState()
        let upcoming = [event("soon", "Soon", day: 10, hour: 15)]
        let later = [event("later", "Later", day: 12, hour: 9)]
        appState.upcomingCalendarEvents = upcoming
        appState.laterCalendarEvents = later
        _ = CalendarRangeMerger.merge([upcoming, later])
        _ = CalendarPageModel.snapshot(day: date(10, 0), now: date(10, 13), inputs: todayInputs(), calendar: calendar)
        #expect(appState.upcomingCalendarEvents == upcoming)
        #expect(appState.laterCalendarEvents == later)
        let rangeSource = try readSource("native/sources/native-app/calendar-range-query.swift")
        #expect(!rangeSource.contains("publishUpcomingCalendarEvents"))
        #expect(!rangeSource.contains("calendarAnswers"))
        let controller = try readSource("native/sources/native-app/controller.swift")
        let pageRead = try #require(controller.range(of: "func calendarPageEvents(in range:").map { controller[$0.lowerBound...] })
        let joined = pageRead.split(separator: "func joinCalendarEvent", maxSplits: 1).first.map(String.init) ?? ""
        #expect(!joined.contains("publishUpcomingCalendarEvents"))
        #expect(!joined.contains("calendarAnswers"))
        #expect(!joined.contains("upcomingCalendarEvents ="))
    }

    @Test("A ticked task flips its line in the notes of its own store")
    func tickedTaskPersists() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("calendar-page-test-\(UUID().uuidString).db")
        let store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
        let id = try store.insertMeeting(
            title: "Fixture review", calendarEventID: nil, startTime: date(9, 9, 53),
            endTime: date(9, 10, 23), rawTranscript: "", formattedNotes: quilletNotes,
            micAudioPath: nil, systemAudioPath: nil)
        let stored = try #require(try store.meeting(id: id))
        let tasks = CalendarPageModel.openTasks(of: stored)
        let first = try #require(tasks.first)
        let toggled = try #require(CalendarPageModel.toggledNotes(stored.formattedNotes, line: first.line))
        try store.updateMeetingNotes(id: id, formattedNotes: toggled, expected: stored.formattedNotes)
        let after = try #require(try store.meeting(id: id))
        #expect(CalendarPageModel.openTasks(of: after).map(\.title) == ["Cut one line from the header", "Check the header in a small window"])
        #expect(try store.meeting(id: id)?.formattedNotes.contains("- [x] Send the second layout to Jordan") == true)
    }

    @Test("The Google range query asks for the range and holds no window state")
    func googleRangeQuery() {
        let range = DateInterval(start: date(9, 0), end: date(11, 0))
        let items = GoogleCalendarClient.rangeQueryItems(in: range)
        #expect(items.map(\.name) == ["timeMin", "timeMax", "singleEvents", "orderBy", "maxResults"])
        #expect(items.first?.value?.contains("2026-12-09") == true)
        #expect(GoogleCalendarClient.rangeQueryItems(in: range, pageToken: "p1").map(\.name) == ["pageToken"])
    }

    @Test("The store reads the meetings that start inside one range")
    func storeRangeRead() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("calendar-page-range-\(UUID().uuidString).db")
        let store = DictationStore(databaseURL: url)
        try store.migrateIfNeeded()
        _ = try store.insertMeeting(title: "Before", calendarEventID: nil, startTime: date(8, 23), endTime: date(9, 0), rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
        _ = try store.insertMeeting(title: "Inside", calendarEventID: nil, startTime: date(9, 9), endTime: date(9, 10), rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
        _ = try store.insertMeeting(title: "After", calendarEventID: nil, startTime: date(10, 0), endTime: date(10, 1), rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil)
        let rows = try store.meetings(startingFrom: date(9, 0), to: date(10, 0))
        #expect(rows.map(\.title) == ["Inside"])
    }

    @Test("A block grows with its length at the hour scale less a two point gap, stands thirty at the least and stops at the last hour")
    func blockHeights() {
        #expect(CalendarPageLayout.blockHeight(durationSeconds: 45 * 60, remainingPoints: 504) == 40)
        #expect(CalendarPageLayout.blockHeight(durationSeconds: 30 * 60, remainingPoints: 504) == 30)
        #expect(CalendarPageLayout.blockHeight(durationSeconds: 25 * 60, remainingPoints: 504) == 30)
        #expect(CalendarPageLayout.blockHeight(durationSeconds: 60 * 60, remainingPoints: 504) == 54)
        #expect(CalendarPageLayout.blockHeight(durationSeconds: 120 * 60, remainingPoints: 50) == 50)
    }

    @Test("A week block stands two name lines tall when free, grows with an hour, and stops before the next block in its lane")
    func weekBlockHeights() {
        #expect(CalendarPageLayout.weekBlockHeight(durationSeconds: 30 * 60, remainingPoints: 504, nextStartPoints: nil) == 54)
        #expect(CalendarPageLayout.weekBlockHeight(durationSeconds: 25 * 60, remainingPoints: 504, nextStartPoints: 168) == 54)
        #expect(CalendarPageLayout.weekBlockHeight(durationSeconds: 60 * 60, remainingPoints: 504, nextStartPoints: nil) == 54)
        #expect(CalendarPageLayout.weekBlockHeight(durationSeconds: 45 * 60, remainingPoints: 504, nextStartPoints: 56) == 54)
        #expect(CalendarPageLayout.weekBlockHeight(durationSeconds: 30 * 60, remainingPoints: 504, nextStartPoints: 42) == 40)
        #expect(CalendarPageLayout.weekBlockHeight(durationSeconds: 30 * 60, remainingPoints: 504, nextStartPoints: 28) == 26)
        #expect(CalendarPageLayout.weekBlockHeight(durationSeconds: 30 * 60, remainingPoints: 40, nextStartPoints: nil) == 40)
    }

    @Test("The facts line reads week 53 for the last week of 2026")
    func weekFiftyThreeFacts() {
        let snapshot = CalendarPageModel.snapshot(day: date(28, 0), now: date(10, 13, 35),
                                                  inputs: CalendarPageInputs(), calendar: calendar)
        #expect(snapshot.factsLine == "Week 53")
    }

    @Test("On the drawn day the hour label centre stands on its block, the tasks stand under the titles, the same length blocks stand the same height and the bar is there")
    func drawnDayAlignment() async throws {
        func localDate(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
            Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
        }
        func localMeeting(_ id: Int64, _ title: String, _ day: Int, _ hour: Int, _ minute: Int,
                          _ minutes: Double, notes: String = "") -> MeetingRecord {
            MeetingRecord(id: id, title: title,
                          startTime: ISO8601DateFormatter().string(from: localDate(day, hour, minute)),
                          durationSeconds: minutes * 60, rawTranscript: "", formattedNotes: notes,
                          wordCount: 0, folderID: nil, calendarEventID: nil, calendarOccurrence: nil,
                          micAudioPath: nil, systemAudioPath: nil, status: .completed)
        }
        func localEvent(_ id: String, _ title: String, _ hour: Int, _ minutes: Double,
                        _ series: String, _ attendees: [String]) -> UnifiedCalendarEvent {
            UnifiedCalendarEvent(id: id, title: title, startDate: localDate(10, hour),
                                 endDate: localDate(10, hour).addingTimeInterval(minutes * 60),
                                 isAllDay: false, source: .googleCalendar, calendarID: "work",
                                 calendarOccurrence: occurrence(series, id),
                                 meetingURL: URL(string: "https://meet.example.com/fixture"),
                                 attendees: attendees.compactMap {
                                     CalendarAttendee(identifier: $0, displayName: $0, emailAddress: nil)
                                 })
        }
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("calendar-page-probe-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = DictationStore(databaseURL: root.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore())
        let appState = controller.appState
        appState.calendarPageDay = localDate(10, 0)
        let input = CalendarPageRenderInput(
            now: localDate(10, 13, 35),
            recorded: [
                localMeeting(101, "Zorvane quarterly planning", 10, 9, 53, 25),
                localMeeting(102, "Halvik launch standup", 10, 11, 3, 24),
            ],
            seriesMeetings: [
                meeting(111, "Quillet weekly sync", day: 3, hour: 14, minutes: 30, notes: quilletNotes,
                        occurrence: occurrence("quillet-weekly", "quillet-3")),
                meeting(112, "Silparth hiring loop", day: 3, hour: 16, minutes: 45,
                        notes: "## Summary\nTwo people made it to round two.\n\n## Action items\n- [ ] Agree on the questions for round two\n",
                        occurrence: occurrence("silparth-loop", "silparth-3")),
                meeting(113, "Telodo roadmap sync", day: 3, hour: 17, minutes: 30,
                        notes: "## Summary\nSearch comes before sharing.\n\n## Action items\n- [ ] Ask for the export numbers\n",
                        occurrence: occurrence("telodo-roadmap", "telodo-3")),
            ],
            events: [
                localEvent("quillet-10", "Quillet weekly sync", 14, 30, "quillet-weekly",
                           ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
                localEvent("silparth-10", "Silparth hiring loop", 16, 45, "silparth-loop", ["Jordan Vale"]),
                localEvent("telodo-10", "Telodo roadmap sync", 17, 45, "telodo-roadmap", ["Avery Quinn", "Sam Ortega"]),
            ])
        let view = AnyView(CalendarPageView(appState: appState, controller: controller)
            .environment(\.calendarPageNow, localDate(10, 13, 35))
            .environment(\.calendarPageRenderInput, input))
        let probe = RenderedViewProbe(view, width: rem(924), height: rem(640))
        defer { probe.close() }
        await probe.settle()
        // The shared bar of the list pages stands at the top with its actions.
        #expect(probe.node(label: "Calendar") != nil)
        #expect(probe.node(containing: CalendarCopy.Page.moveByDay) != nil)
        #expect(probe.node(containing: "Join only") != nil)
        #expect(probe.node(containing: "Actions") != nil)
        // Today carries the side padding of the regular control, so its words clear the edge.
        let todayButton = try #require(probe.node(label: CalendarCopy.Page.backToToday))
        #expect(todayButton.frame.width >= rem(68))
        // The 14:00 gutter label is centred on the line the 14:00 block stands on.
        let hourLabel = try #require(probe.nodes.filter { $0.label == "14:00" || $0.value == "14:00" }
                                        .min { $0.frame.minX < $1.frame.minX })
        let block = try #require(probe.node(containing: "Quillet weekly sync, 14:00 to"))
        #expect(abs(hourLabel.frame.midY - block.frame.maxY) <= rem(4))
        // Two blocks of forty five minutes stand the same height, at the drawn block height.
        let silparth = try #require(probe.node(containing: "Silparth hiring loop, 16:00 to"))
        let telodo = try #require(probe.node(containing: "Telodo roadmap sync, 17:00 to"))
        #expect(abs(silparth.frame.height - telodo.frame.height) <= rem(2))
        #expect(abs(silparth.frame.height - rem(40)) <= rem(3))
        // Tasks and the last time line stand under the card title, one fixed column in.
        let quilletCard = try #require(probe.node(containing: "Quillet weekly sync, 14:00, with"))
        let task = try #require(probe.nodes.first {
            $0.label == "Send the second layout to Jordan" || $0.value == "Send the second layout to Jordan" })
        let lastTime = try #require(probe.nodes.first {
            $0.label == "Last time: We chose the second layout." || $0.value == "Last time: We chose the second layout." })
        // The task words stand past the tick face, the last time line at the body edge.
        #expect(abs((task.frame.minX - quilletCard.frame.minX) - rem(94)) <= rem(6))
        #expect(abs((lastTime.frame.minX - quilletCard.frame.minX) - rem(64)) <= rem(6))
        let silparthCard = try #require(probe.node(containing: "Silparth hiring loop, 16:00, with"))
        let silparthTask = try #require(probe.nodes.first {
            $0.label == "Agree on the questions for round two" || $0.value == "Agree on the questions for round two" })
        #expect(abs((silparthTask.frame.minX - silparthCard.frame.minX) - rem(94)) <= rem(6))
        // The block titles stand inside their blocks, so the blocks share one left edge.
        let zorvaneBlock = try #require(probe.node(containing: "Zorvane quarterly planning, 9:53 to"))
        let halvikBlock = try #require(probe.node(containing: "Halvik launch standup, 11:03 to"))
        let telodoBlock = try #require(probe.node(containing: "Telodo roadmap sync, 17:00 to"))
        let silparthBlock = silparth
        #expect(abs(halvikBlock.frame.minX - zorvaneBlock.frame.minX) <= rem(1))
        #expect(abs(silparthBlock.frame.minX - zorvaneBlock.frame.minX) <= rem(1))
        #expect(abs(telodoBlock.frame.minX - zorvaneBlock.frame.minX) <= rem(1))
        // The task words take the smaller step, so the line keeps the width of that step.
        #expect(task.frame.width <= rem(200))
        // The finished disclosure chevron stands on the line of the card times.
        let finished = try #require(probe.node(label: CalendarCopy.Page.finishedLabel(2)))
        #expect(abs((finished.frame.minX - quilletCard.frame.minX) - rem(12)) <= rem(2))
        // The heading shares the card edges, and the smaller type roles stand in the three places.
        let viewSource = try readSource("native/sources/native-app/calendar-page-view.swift")
        #expect(viewSource.contains("horizontalInset: 0"))
        func segment(from start: String, to end: String) throws -> String {
            let lower = try #require(viewSource.range(of: start)?.lowerBound)
            let upper = try #require(viewSource.range(of: end, range: lower..<viewSource.endIndex)?.lowerBound)
            return String(viewSource[lower..<upper])
        }
        let hoursText = try segment(from: "private func hoursColumn", to: "private func blockView")
        #expect(hoursText.contains(".font(TranscriberTheme.metadata())"))
        #expect(hoursText.contains(".font(TranscriberTheme.sectionHeading())"))
        let blockText = try segment(from: "private func blockView", to: "// MARK: Cards")
        #expect(blockText.components(separatedBy: ".font(TranscriberTheme.metadata())").count == 3)
        // The first line stands at the top edge of a long block, six points down.
        #expect(blockText.contains("HStack(alignment: .top"))
        #expect(blockText.contains(".padding(.top, TranscriberTheme.spacing6)"))
        let taskText = try segment(from: "private func taskRow", to: "private func finishedDisclosure")
        #expect(taskText.contains(".font(TranscriberTheme.caption())"))
        #expect(!taskText.contains(".font(TranscriberTheme.callout())"))
    }

    @Test("A long day in a low window scrolls to its last hour, stacked it stands in the outer scroll, and the picker columns fill the panel")
    func longDayScrollingAndPicker() async throws {
        func localDate(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
            Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
        }
        func localMeeting(_ id: Int64, _ title: String, _ day: Int, _ hour: Int, _ minute: Int,
                          _ minutes: Double, notes: String = "") -> MeetingRecord {
            MeetingRecord(id: id, title: title,
                          startTime: ISO8601DateFormatter().string(from: localDate(day, hour, minute)),
                          durationSeconds: minutes * 60, rawTranscript: "", formattedNotes: notes,
                          wordCount: 0, folderID: nil, calendarEventID: nil, calendarOccurrence: nil,
                          micAudioPath: nil, systemAudioPath: nil, status: .completed)
        }
        func localEvent(_ id: String, _ title: String, _ day: Int, _ hour: Int, _ minutes: Double,
                        _ series: String, _ attendees: [String]) -> UnifiedCalendarEvent {
            UnifiedCalendarEvent(id: id, title: title, startDate: localDate(day, hour),
                                 endDate: localDate(day, hour).addingTimeInterval(minutes * 60),
                                 isAllDay: false, source: .googleCalendar, calendarID: "work",
                                 calendarOccurrence: occurrence(series, id),
                                 meetingURL: URL(string: "https://meet.example.com/fixture"),
                                 attendees: attendees.compactMap {
                                     CalendarAttendee(identifier: $0, displayName: $0, emailAddress: nil)
                                 })
        }
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("calendar-page-scroll-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let store = DictationStore(databaseURL: root.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: root, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore())
        let appState = controller.appState
        appState.calendarPageDay = localDate(10, 0)
        func makeView(_ input: CalendarPageRenderInput, now: Date? = nil) -> AnyView {
            AnyView(CalendarPageView(appState: appState, controller: controller)
                .environment(\.calendarPageNow, now ?? localDate(10, 13, 35))
                .environment(\.calendarPageRenderInput, input))
        }
        func scroll(_ scrollView: NSScrollView, to part: CGFloat, in probe: RenderedViewProbe<AnyView>) {
            guard let document = scrollView.documentView else { return }
            for _ in 0..<10 {
                let before = document.frame.height
                let end = max(0, before + scrollView.contentInsets.bottom - scrollView.contentView.bounds.height)
                let y = document.isFlipped ? end * part : end * (1 - part)
                scrollView.contentView.scroll(to: NSPoint(x: scrollView.contentView.bounds.origin.x, y: y))
                scrollView.reflectScrolledClipView(scrollView.contentView)
                probe.window.contentView?.layoutSubtreeIfNeeded()
                if document.frame.height == before { break }
            }
        }
        // A day from 9:00 to 22:00 in a low window beside the cards.
        let longInput = CalendarPageRenderInput(
            now: localDate(10, 13, 35),
            events: [
                localEvent("quillet-10", "Quillet weekly sync", 10, 14, 30, "quillet-weekly", ["Sam Ortega"]),
                localEvent("late-21", "Late wrap", 10, 21, 45, "late", ["Jordan Vale"]),
            ])
        let longProbe = RenderedViewProbe(makeView(longInput), width: rem(924), height: rem(500))
        defer { longProbe.close() }
        await longProbe.settle()
        let hoursScroll = try #require(longProbe.scrollViews.min { $0.frame.minX < $1.frame.minX })
        let hoursDocument = try #require(hoursScroll.documentView)
        #expect(hoursDocument.frame.height > hoursScroll.contentView.bounds.height)
        func gutterLabel(_ hour: String) -> RenderedAccessibilityNode? {
            longProbe.nodes.filter { $0.label == hour || $0.value == hour }
                .min { $0.frame.minX < $1.frame.minX }
        }
        // The present time stands in view when the page opens, between its hour labels.
        let window = longProbe.window.frame
        let presentHour = try #require(gutterLabel("13:00")).frame
        #expect(presentHour.minY >= window.minY && presentHour.maxY <= window.maxY)
        let afternoon = try #require(gutterLabel("14:00")).frame
        #expect(afternoon.minY >= window.minY && afternoon.maxY <= window.maxY)
        // At the top of the scroll the first label keeps its margin above its line.
        scroll(hoursScroll, to: 0, in: longProbe)
        await longProbe.settle()
        let firstLabel = try #require(gutterLabel("9:00")).frame
        let firstLocal = try #require(hoursScroll.superview).convert(longProbe.window.convertFromScreen(firstLabel), from: nil)
        #expect(abs((hoursScroll.frame.maxY - firstLocal.midY) - rem(26)) <= rem(3))
        // At the end of the scroll the last hour stands whole in the window.
        scroll(hoursScroll, to: 1, in: longProbe)
        await longProbe.settle()
        let lastLabel = try #require(gutterLabel("22:00")).frame
        #expect(lastLabel.minY >= window.minY && lastLabel.maxY <= window.maxY)
        longProbe.close()
        // Late in the day the present time stands below the first screen, so the page opens scrolled to it.
        let lateProbe = RenderedViewProbe(makeView(CalendarPageRenderInput(
            now: localDate(10, 20, 35),
            events: [localEvent("late-21", "Late wrap", 10, 21, 45, "late", ["Jordan Vale"])]), now: localDate(10, 20, 35)),
                                          width: rem(924), height: rem(500))
        await lateProbe.settle()
        let lateScroll = try #require(lateProbe.scrollViews.min { $0.frame.minX < $1.frame.minX })
        #expect(lateScroll.contentView.bounds.origin.y > 0)
        let evening = try #require(lateProbe.nodes.filter { ($0.label ?? $0.value) == "21:00" }
                                    .min { $0.frame.minX < $1.frame.minX }).frame
        #expect(evening.minY >= lateProbe.window.frame.minY && evening.maxY <= lateProbe.window.frame.maxY)
        lateProbe.close()
        // Stacked, the hours stand in the one outer scroll and the last hour is reached there.
        let stackedProbe = RenderedViewProbe(makeView(longInput), width: rem(520), height: rem(600))
        defer { stackedProbe.close() }
        await stackedProbe.settle()
        #expect(stackedProbe.scrollViews.count == 1)
        let outerScroll = try #require(stackedProbe.scrollViews.first)
        scroll(outerScroll, to: 1, in: stackedProbe)
        await stackedProbe.settle()
        let stackedLast = try #require(stackedProbe.nodes.first {
            $0.label == "22:00" || $0.value == "22:00" }).frame
        let stackedWindow = stackedProbe.window.frame
        #expect(stackedLast.minY >= stackedWindow.minY && stackedLast.maxY <= stackedWindow.maxY)
        stackedProbe.close()
        // The picker day columns fill the panel width, and the coming dots stand on the fixture days.
        var pickerInput = CalendarPageRenderInput(
            now: localDate(10, 13, 35),
            recorded: [
                localMeeting(101, "Zorvane quarterly planning", 10, 9, 53, 25),
                localMeeting(102, "Halvik launch standup", 10, 11, 3, 24),
            ],
            events: [localEvent("quillet-10", "Quillet weekly sync", 10, 14, 30, "quillet-weekly", ["Sam Ortega"])])
        pickerInput.showsPicker = true
        pickerInput.monthRecorded = pickerInput.recorded + [
            localMeeting(198, "Halvik launch standup", 1, 11, 0, 24),
            localMeeting(199, "Quillet weekly sync", 3, 14, 0, 30),
            localMeeting(200, "Beta release check", 4, 15, 0, 30),
            localMeeting(201, "Fen-Karu launch retro", 7, 10, 0, 45),
            localMeeting(202, "Brennix Labs onboarding", 8, 9, 53, 35),
            localMeeting(121, "Quillet design review", 9, 9, 53, 30),
        ]
        pickerInput.monthEvents = pickerInput.events + [
            localEvent("beta-11", "Beta check", 11, 15, 30, "beta-check", ["Riley Park"]),
            localEvent("z-14", "Zorvane planning", 14, 10, 30, "zorvane", ["Sam Ortega"]),
            localEvent("s-15", "Silparth hiring loop", 15, 16, 30, "silparth-loop", ["Jordan Vale"]),
            localEvent("t-17", "Telodo roadmap sync", 17, 9, 30, "telodo-roadmap", ["Avery Quinn"]),
            localEvent("b-18", "Beta check", 18, 15, 30, "beta-check", ["Riley Park"]),
            localEvent("h-21", "Halvik launch standup", 21, 11, 30, "halvik", ["Casey Moreno"]),
            localEvent("q-22", "Quillet weekly sync", 22, 14, 30, "quillet-weekly", ["Sam Ortega"]),
        ]
        let pickerProbe = RenderedViewProbe(makeView(pickerInput), width: rem(924), height: rem(640))
        defer { pickerProbe.close() }
        await pickerProbe.settle()
        func pickerCell(_ day: Int) -> RenderedAccessibilityNode? {
            pickerProbe.nodes.first { node in
                let text = node.label ?? node.value ?? ""
                return text.contains("December \(day), 2026") || text.contains(", \(day) December 2026")
            }
        }
        let panel = try #require(pickerProbe.node(label: CalendarCopy.Page.chooseADay)).frame
        let sunday = try #require(pickerCell(20)).frame
        #expect(abs((panel.maxX - sunday.maxX) - rem(12)) <= rem(2))
        for (day, upcoming) in [(14, true), (15, true), (16, false), (17, true), (18, true), (21, true), (22, true)] {
            let cell = try #require(pickerCell(day))
            #expect((cell.value ?? "").contains("Upcoming meeting") == upcoming, "day \(day) carries an upcoming dot")
        }
        let first = try #require(pickerCell(1))
        #expect((first.value ?? "").contains("Recorded meeting"))
    }

    /// A Monday-first calendar, as the drawn week reads. The week and month builders take the
    /// first weekday of the calendar they are given, so the tests name it.
    private var mondayCalendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        calendar.locale = Locale(identifier: "en_US")
        calendar.firstWeekday = 2
        return calendar
    }

    private func decemberInputs() -> CalendarPageInputs {
        let recorded = [
            meeting(1, "Quillet weekly sync", day: 1, hour: 13, minutes: 30),
            meeting(2, "Silparth hiring loop", day: 3, hour: 11, minutes: 50),
            meeting(3, "Fen-Karu launch retro", day: 4, hour: 15, minute: 15, minutes: 45),
            meeting(4, "Telodo roadmap sync", day: 7, hour: 16, minute: 45, minutes: 40),
            meeting(5, "Brennix Labs onboarding", day: 8, hour: 10, minute: 30, minutes: 35),
            meeting(6, "Quillet design review", day: 9, hour: 9, minute: 53, minutes: 30,
                    notes: "## Summary\nWe chose the second layout. Shorten the header by one line.\n\n## Action items\n- [ ] Send the second layout to Jordan {owner=Sam Ortega, due=2026-12-11}\n- [ ] Cut one line from the header {owner=Jordan Vale}\n- [ ] Check the header in a small window {owner=Sam Ortega}\n"),
            meeting(7, "Vantor budget review", day: 9, hour: 14, minutes: 41,
                    notes: "## Summary\nTravel is within budget. Tools move to January.\n"),
            meeting(8, "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 25),
            meeting(9, "Halvik launch standup", day: 10, hour: 11, minute: 3, minutes: 24),
        ]
        let series = [
            meeting(101, "Quillet weekly sync", day: 3, hour: 14, minutes: 30, notes: quilletNotes, occurrence: occurrence("quillet-weekly")),
            meeting(102, "Silparth hiring loop", day: 3, hour: 16, minutes: 45,
                    notes: "## Summary\nTwo people made it to round two.\n\n## Action items\n- [ ] Agree on the questions for round two\n",
                    occurrence: occurrence("silparth-loop")),
            meeting(103, "Telodo roadmap sync", day: 3, hour: 17, minutes: 30,
                    notes: "## Summary\nSearch comes before sharing.\n\n## Action items\n- [ ] Ask for the export numbers\n",
                    occurrence: occurrence("telodo-roadmap")),
        ]
        let events = [
            event("quillet-10", "Quillet weekly sync", day: 10, hour: 14, minutes: 30,
                  occurrence: occurrence("quillet-weekly", "quillet-10"), attendees: ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
            event("silparth-10", "Silparth hiring loop", day: 10, hour: 16, minutes: 45,
                  occurrence: occurrence("silparth-loop", "silparth-10"), attendees: ["Jordan Vale"]),
            event("telodo-10", "Telodo roadmap sync", day: 10, hour: 17, minutes: 45,
                  occurrence: occurrence("telodo-roadmap", "telodo-10"), attendees: ["Avery Quinn", "Sam Ortega"]),
            event("brennix-11", "Brennix Labs training", day: 11, hour: 10, minutes: 60,
                  occurrence: occurrence("brennix-training", "brennix-11"), attendees: ["Jordan Vale", "Sam Ortega"]),
            event("beta-11", "Beta release check", day: 11, hour: 15, minutes: 30,
                  occurrence: occurrence("beta-check", "beta-11"), attendees: ["Avery Quinn", "Jordan Vale"]),
            event("halvik-14", "Halvik launch standup", day: 14, hour: 11, minutes: 30,
                  attendees: ["Avery Quinn", "Jordan Vale"]),
            event("brennix-15", "Brennix Labs training", day: 15, hour: 10, minutes: 60,
                  attendees: ["Jordan Vale", "Sam Ortega"]),
            event("quillet-15", "Quillet weekly sync", day: 15, hour: 13, minutes: 30,
                  occurrence: occurrence("quillet-weekly", "quillet-15"), attendees: ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
            event("vantor-17", "Vantor budget review", day: 17, hour: 14, minutes: 45,
                  attendees: ["Avery Quinn"]),
            event("beta-18", "Beta feedback round", day: 18, hour: 15, minutes: 30,
                  attendees: ["Avery Quinn", "Sam Ortega"]),
            event("telodo-21", "Telodo roadmap sync", day: 21, hour: 16, minute: 45, minutes: 40,
                  occurrence: occurrence("telodo-roadmap", "telodo-21"), attendees: ["Avery Quinn", "Sam Ortega"]),
            event("review-22", "Year in review", day: 22, hour: 10, minutes: 45,
                  attendees: ["Avery Quinn", "Jordan Vale", "Sam Ortega"]),
        ]
        return CalendarPageInputs(
            recorded: recorded, seriesMeetings: series, events: events,
            attendeesByMeeting: [
                1: ["Sam Ortega", "Jordan Vale", "Avery Quinn"], 4: ["Avery Quinn", "Sam Ortega"],
                6: ["Sam Ortega", "Jordan Vale"], 8: ["Avery Quinn", "Jordan Vale", "Sam Ortega"],
                9: ["Avery Quinn", "Jordan Vale"],
            ],
            playableRecordingPaths: [6: "/fixture/quillet-design-review.wav"])
    }

    @Test("The drawn week holds seven columns, its counts and facts, and opens on the next meeting to come")
    func weekSnapshotDrawn() {
        let snapshot = CalendarPageModel.weekSnapshot(
            anchor: date(10, 0), now: date(10, 13, 35), inputs: decemberInputs(), calendar: mondayCalendar)
        #expect(snapshot.weekStart == date(7, 0))
        #expect(snapshot.columns.map(\.blocks.count) == [1, 1, 2, 5, 2, 0, 0])
        #expect(snapshot.columns.map(\.isWeekend) == [false, false, false, false, false, true, true])
        #expect(snapshot.today == date(10, 0))
        #expect(snapshot.factsLine == "Week 50 · 07.12.2026 to 13.12.2026 · 6 recorded · 3h 15m · 5 to come")
        #expect(snapshot.recordedCount == 6 && snapshot.upcomingCount == 5)
        #expect(snapshot.firstHour == 9 && snapshot.lastHour == 18)
        #expect(snapshot.nextJoinID == .event("quillet-10"))
        #expect(snapshot.defaultChosenID == .event("quillet-10"))
        #expect(snapshot.allBlocks.count == 11)
    }

    @Test("The week holds what its days hold, starts on the first weekday of its calendar and stands empty when nothing falls in it")
    func weekHoldsItsDays() {
        let inputs = decemberInputs()
        let week = CalendarPageModel.weekSnapshot(
            anchor: date(10, 0), now: date(10, 13, 35), inputs: inputs, calendar: mondayCalendar)
        var recorded = 0
        var upcoming = 0
        for column in week.columns {
            let day = CalendarPageModel.snapshot(day: column.day, now: date(10, 13, 35), inputs: inputs, calendar: mondayCalendar)
            recorded += day.recordedCount
            upcoming += day.upcomingCount
        }
        #expect(week.recordedCount == recorded && week.upcomingCount == upcoming)
        var sundayCalendar = mondayCalendar
        sundayCalendar.firstWeekday = 1
        let sundayWeek = CalendarPageModel.weekSnapshot(
            anchor: date(10, 0), now: date(10, 13, 35), inputs: inputs, calendar: sundayCalendar)
        #expect(sundayWeek.weekStart == date(6, 0))
        #expect(sundayWeek.factsLine.hasPrefix("Week 49 · 06.12.2026 to 12.12.2026"))
        let empty = CalendarPageModel.weekSnapshot(
            anchor: date(16, 0), now: date(10, 13, 35), inputs: CalendarPageInputs(), calendar: mondayCalendar)
        #expect(empty.allBlocks.isEmpty && empty.defaultChosenID == nil && empty.nextJoinID == nil)
        #expect(empty.factsLine == "Week 51 · 14.12.2026 to 20.12.2026")
    }

    @Test("Two meetings at one time stand side by side in their week column")
    func weekOverlaps() {
        let inputs = CalendarPageInputs(events: [
            event("a", "Alpha", day: 11, hour: 10, minutes: 60),
            event("b", "Beta", day: 11, hour: 10, minutes: 45),
        ])
        let week = CalendarPageModel.weekSnapshot(
            anchor: date(10, 0), now: date(10, 13), inputs: inputs, calendar: mondayCalendar)
        let friday = week.columns.first { $0.day == date(11, 0) }
        #expect(friday?.blocks.count == 2)
        #expect(friday?.blocks.allSatisfy { $0.columns == 2 } == true)
        #expect(Set(friday?.blocks.map(\.column) ?? []) == [0, 1])
    }

    @Test("A half hour week block stands two name lines tall, an hour block stands taller, and following blocks do not overlap")
    func weekBlockFrames() async throws {
        let inputs = CalendarPageInputs(
            recorded: [
                meeting(401, "Quillet design review", day: 9, hour: 9, minute: 53, minutes: 30),
                meeting(402, "Silparth hiring loop", day: 10, hour: 16, minutes: 45),
                meeting(403, "Telodo roadmap sync", day: 10, hour: 17, minutes: 45),
            ],
            events: [
                event("brennix-11", "Brennix Labs training", day: 11, hour: 10, minutes: 60),
            ])
        let snapshot = CalendarPageModel.weekSnapshot(
            anchor: date(10, 0), now: date(10, 9), inputs: inputs, calendar: mondayCalendar)
        let view = AnyView(CalendarWeekView(
            snapshot: snapshot, calendar: mondayCalendar,
            onChoose: { _ in }, onChooseDay: { _ in }, onOpenBlock: { _ in }))
        let probe = RenderedViewProbe(view, width: rem(700), height: rem(640))
        defer { probe.close() }
        await probe.settle()
        let halfHour = try #require(probe.node(containing: "Quillet design review, 9:53 to"))
        #expect(abs(halfHour.frame.height - rem(54)) <= rem(2))
        let hour = try #require(probe.node(containing: "Brennix Labs training, 10:00 to"))
        #expect(abs(hour.frame.height - rem(54)) <= rem(2))
        let first = try #require(probe.node(containing: "Silparth hiring loop, 16:00 to"))
        let second = try #require(probe.node(containing: "Telodo roadmap sync, 17:00 to"))
        #expect(abs(first.frame.height - rem(54)) <= rem(2))
        // Screen coordinates grow upwards, so the earlier block stands above the later one.
        #expect(first.frame.minY >= second.frame.maxY - rem(1))
        // The name takes two lines where the block stands two name lines tall.
        let weekSource = try readSource("native/sources/native-app/calendar-week-view.swift")
        #expect(weekSource.contains("weekTwoLineBlockHeight ? 2 : 1"))
        #expect(weekSource.contains(".lineLimit(nameLines)"))
    }

    @Test("A week opens scrolled to a present time that stands below its first screen")
    func weekOpensAtThePresentTime() async throws {
        let now = date(10, 20)
        let snapshot = CalendarPageModel.weekSnapshot(
            anchor: date(10, 0), now: now,
            inputs: CalendarPageInputs(
                recorded: [meeting(404, "Quillet design review", day: 9, hour: 9, minute: 0, minutes: 30)],
                events: [event("late-21", "Late wrap", day: 10, hour: 21, minutes: 45)]),
            calendar: mondayCalendar)
        let probe = RenderedViewProbe(AnyView(CalendarWeekView(
            snapshot: snapshot, calendar: mondayCalendar,
            onChoose: { _ in }, onChooseDay: { _ in }, onOpenBlock: { _ in })), width: rem(700), height: rem(360))
        defer { probe.close() }
        await probe.settle()
        let scroll = try #require(probe.scrollViews.first)
        #expect(scroll.contentView.bounds.origin.y > 0)
        let late = try #require(probe.node(containing: "Late wrap, 21:00 to")).frame
        #expect(late.minY >= probe.window.frame.minY && late.maxY <= probe.window.frame.maxY)
    }

    @Test("The month cell of today stands in its row with its number on the line of the other day numbers")
    func monthTodayCellFrames() async throws {
        let snapshot = CalendarPageModel.monthSnapshot(
            anchor: date(10, 0), now: date(10, 13, 35), inputs: decemberInputs(), calendar: mondayCalendar)
        let view = AnyView(CalendarMonthView(
            snapshot: snapshot, chosenDay: date(10, 0), calendar: mondayCalendar,
            onChooseDay: { _ in }, onOpenDay: { _ in }))
        let probe = RenderedViewProbe(view, width: rem(700), height: rem(600))
        defer { probe.close() }
        await probe.settle()
        let today = try #require(probe.node(containing: "December 10, 2026"))
        let tomorrow = try #require(probe.node(containing: "December 11, 2026"))
        #expect(abs(today.frame.minY - tomorrow.frame.minY) <= rem(1))
        #expect(abs(today.frame.maxY - tomorrow.frame.maxY) <= rem(1))
        #expect(abs(today.frame.height - tomorrow.frame.height) <= rem(1))
        // Every cell draws its number through the one number row at its top edge.
        let monthSource = try readSource("native/sources/native-app/calendar-month-view.swift")
        #expect(monthSource.contains("numberRow(cell, today: today)"))
    }

    @Test("The drawn month holds its counts and facts, five week rows, and the busy day with two more")
    func monthSnapshotDrawn() {
        let snapshot = CalendarPageModel.monthSnapshot(
            anchor: date(10, 0), now: date(10, 13, 35), inputs: decemberInputs(), calendar: mondayCalendar)
        #expect(snapshot.monthStart == date(1, 0))
        #expect(snapshot.factsLine == "01.12.2026 to 31.12.2026 · 9 recorded · 12 to come")
        #expect(snapshot.recordedCount == 9 && snapshot.upcomingCount == 12)
        #expect(snapshot.weeks.count == 5)
        #expect(snapshot.weeks.allSatisfy { $0.count == 7 })
        let first = snapshot.weeks.first?.first
        #expect(first?.date == calendar.date(byAdding: .day, value: -1, to: date(1, 0)))
        #expect(first?.isOutsideMonth == true && first?.entries.isEmpty == true)
        let tenth = snapshot.cell(for: date(10, 0), calendar: mondayCalendar)
        #expect(tenth?.entries.map(\.title) == [
            "Quillet weekly sync", "Silparth hiring loop", "Telodo roadmap sync",
            "Zorvane quarterly planning", "Halvik launch standup",
        ])
        #expect(tenth?.moreCount == 2)
        #expect(snapshot.cell(for: date(9, 0), calendar: mondayCalendar)?.entries.map(\.title) == [
            "Quillet design review", "Vantor budget review",
        ])
        #expect(snapshot.cell(for: date(1, 0), calendar: mondayCalendar)?.entries.count == 1)
    }

    @Test("A month that needs six week rows draws six")
    func monthSixWeeks() {
        let augustCalendar = mondayCalendar
        let anchor = augustCalendar.date(from: DateComponents(year: 2026, month: 8, day: 10))!
        let now = augustCalendar.date(from: DateComponents(year: 2026, month: 8, day: 10, hour: 9))!
        let snapshot = CalendarPageModel.monthSnapshot(
            anchor: anchor, now: now, inputs: CalendarPageInputs(), calendar: augustCalendar)
        #expect(snapshot.weeks.count == 6)
        #expect(snapshot.factsLine == "01.08.2026 to 31.08.2026")
    }

    @Test("Today draws its meetings still to come first in the month cell, and another day keeps the start order")
    func monthTodayShowsComingFirst() {
        let inputs = CalendarPageInputs(
            recorded: [
                meeting(401, "Morning review", day: 10, hour: 9, minutes: 30),
                meeting(402, "Tomorrow notes", day: 11, hour: 9, minutes: 30),
            ],
            events: [
                event("next-1", "Next one", day: 10, hour: 14, minutes: 30),
                event("next-2", "Next two", day: 10, hour: 15, minutes: 30),
                event("next-3", "Next three", day: 10, hour: 16, minutes: 30),
                event("next-4", "Next four", day: 10, hour: 17, minutes: 30),
                event("tomorrow-1", "Tomorrow call", day: 11, hour: 11, minutes: 30),
            ])
        let snapshot = CalendarPageModel.monthSnapshot(
            anchor: date(10, 0), now: date(10, 13, 35), inputs: inputs, calendar: mondayCalendar)
        let today = snapshot.cell(for: date(10, 0), calendar: mondayCalendar)
        #expect(today?.entries.map(\.title) == [
            "Next one", "Next two", "Next three", "Next four", "Morning review",
        ])
        #expect(today?.moreCount == 2)
        let tomorrow = snapshot.cell(for: date(11, 0), calendar: mondayCalendar)
        #expect(tomorrow?.entries.map(\.title) == ["Tomorrow notes", "Tomorrow call"])
        #expect(tomorrow?.moreCount == 0)
    }

    @Test("The day pane lists the recorded and the coming meetings of the chosen day, with how soon the next one starts")
    func dayPaneDrawn() {
        let pane = CalendarPageModel.dayPane(
            day: date(10, 0), now: date(10, 13, 35), inputs: decemberInputs(), calendar: mondayCalendar)
        #expect(pane.factsLine == "2 recorded · 3 to come")
        #expect(pane.recorded.map(\.title) == ["Zorvane quarterly planning", "Halvik launch standup"])
        #expect(pane.recorded[0].attendees == ["Avery Quinn", "Jordan Vale", "Sam Ortega"])
        #expect(pane.upcoming.map(\.title) == ["Quillet weekly sync", "Silparth hiring loop", "Telodo roadmap sync"])
        #expect(pane.upcoming[0].startsIn == "in 25 minutes")
        #expect(pane.upcoming[0].attendees == ["Sam Ortega", "Jordan Vale", "Avery Quinn"])
        #expect(pane.nextPrimary == .join(.joinAndRecord))
        #expect(pane.nextEvent?.id == "quillet-10")
        let empty = CalendarPageModel.dayPane(
            day: date(16, 0), now: date(10, 13, 35), inputs: decemberInputs(), calendar: mondayCalendar)
        #expect(empty.isEmpty && empty.factsLine.isEmpty && empty.nextEvent == nil)
    }

    @Test("The pane of a recorded meeting reads its summary, its open tasks and its playable recording")
    func meetingPaneRecorded() throws {
        let inputs = decemberInputs()
        let week = CalendarPageModel.weekSnapshot(
            anchor: date(10, 0), now: date(10, 13, 35), inputs: inputs, calendar: mondayCalendar)
        let block = try #require(week.allBlocks.first { $0.id == .meeting(6) })
        let pane = CalendarPageModel.meetingPane(for: block, inputs: inputs, now: date(10, 13, 35), calendar: mondayCalendar)
        #expect(pane.title == "Quillet design review")
        #expect(pane.dateLine == "Wednesday 09.12.2026 · 9:53 · 30 min")
        #expect(pane.stateLine == "Recorded")
        #expect(pane.attendees == ["Sam Ortega", "Jordan Vale"])
        #expect(pane.summary == "We chose the second layout. Shorten the header by one line.")
        #expect(pane.tasks.map(\.title) == [
            "Send the second layout to Jordan", "Cut one line from the header", "Check the header in a small window",
        ])
        #expect(pane.tasks[0].owner == "Sam Ortega")
        #expect(pane.primary == .openMeeting && pane.meetingID == 6)
        #expect(pane.recordingPath == "/fixture/quillet-design-review.wav")
        var silent = inputs
        silent.playableRecordingPaths = [:]
        #expect(CalendarPageModel.meetingPane(for: block, inputs: silent, now: date(10, 13, 35), calendar: mondayCalendar).recordingPath == nil)
    }

    @Test("The pane of a coming meeting reads the last time of its series, and a one-off event offers the add")
    func meetingPaneUpcoming() throws {
        let inputs = decemberInputs()
        let week = CalendarPageModel.weekSnapshot(
            anchor: date(10, 0), now: date(10, 13, 35), inputs: inputs, calendar: mondayCalendar)
        let block = try #require(week.allBlocks.first { $0.id == .event("quillet-10") })
        let pane = CalendarPageModel.meetingPane(for: block, inputs: inputs, now: date(10, 13, 35), calendar: mondayCalendar)
        #expect(pane.dateLine == "Today, Thursday 10.12.2026 · 14:00 · 30 min")
        #expect(pane.stateLine == "Starts in 25 minutes")
        #expect(pane.attendees == ["Sam Ortega", "Jordan Vale", "Avery Quinn"])
        #expect(pane.summary == "We chose the second layout.")
        #expect(pane.tasks.count == 3)
        #expect(pane.primary == .join(.joinAndRecord))
        #expect(pane.recordingPath == nil)
        let solo = event("solo", "Solo call", day: 11, hour: 10, url: nil)
        let soloBlock = CalendarBlockData(id: .event("solo"), title: "Solo call",
                                          start: solo.startDate, end: solo.endDate, kind: .upcoming, event: solo)
        let soloPane = CalendarPageModel.meetingPane(for: soloBlock, inputs: inputs, now: date(10, 13, 35), calendar: mondayCalendar)
        #expect(soloPane.primary == .addToMeetings)
        #expect(soloPane.summary == nil && soloPane.tasks.isEmpty)
        #expect(soloPane.stateLine == "Starts in 20 hours")
        let far = event("far", "Far call", day: 13, hour: 10, url: nil)
        let farBlock = CalendarBlockData(id: .event("far"), title: "Far call",
                                         start: far.startDate, end: far.endDate, kind: .upcoming, event: far)
        let farPane = CalendarPageModel.meetingPane(for: farBlock, inputs: inputs, now: date(10, 13, 35), calendar: mondayCalendar)
        #expect(farPane.stateLine == "To come")
        #expect(farPane.primary == .addToMeetings)
    }

    @Test("The segment keys move by week in the week, by day and week in the month grid, and switch on D, W and M")
    func segmentKeys() {
        typealias Logic = CalendarPageKeyLogic
        #expect(Logic.action(command: .shortcut(.leftArrow), segment: .week, pickerOpen: false, paneOpen: false) == .previousPeriod)
        #expect(Logic.action(command: .shortcut(.rightArrow), segment: .week, pickerOpen: false, paneOpen: false) == .nextPeriod)
        #expect(Logic.action(command: .moveUp, segment: .week, pickerOpen: false, paneOpen: false) == .moveBlock(forward: false))
        #expect(Logic.action(command: .moveDown, segment: .week, pickerOpen: false, paneOpen: false) == .moveBlock(forward: true))
        #expect(Logic.action(command: .activate, segment: .week, pickerOpen: false, paneOpen: false) == .openChosen)
        #expect(Logic.action(command: .shortcut(.leftArrow), segment: .month, pickerOpen: false, paneOpen: false) == .moveChoice(days: -1))
        #expect(Logic.action(command: .shortcut(.rightArrow), segment: .month, pickerOpen: false, paneOpen: false) == .moveChoice(days: 1))
        #expect(Logic.action(command: .moveUp, segment: .month, pickerOpen: false, paneOpen: false) == .moveChoice(days: -7))
        #expect(Logic.action(command: .moveDown, segment: .month, pickerOpen: false, paneOpen: false) == .moveChoice(days: 7))
        #expect(Logic.action(command: .activate, segment: .month, pickerOpen: false, paneOpen: false) == .openDay)
        #expect(Logic.action(command: .escape, segment: .month, pickerOpen: false, paneOpen: true) == .closePane)
        #expect(Logic.action(command: .escape, segment: .week, pickerOpen: false, paneOpen: false) == nil)
        #expect(Logic.action(command: .shortcut(.leftArrow), segment: .day, pickerOpen: false, paneOpen: false) == .previousDay)
        #expect(Logic.action(command: .moveDown, segment: .day, pickerOpen: false, paneOpen: false) == nil)
        #expect(Logic.action(command: .shortcut(.leftArrow), segment: .week, pickerOpen: true, paneOpen: false) == .movePicker(days: -1))
        #expect(Logic.action(command: .activate, segment: .month, pickerOpen: true, paneOpen: false) == .commitPicker)
        #expect(Logic.action(typedText: "w", segment: .day, pickerOpen: false) == .setSegment(.week))
        #expect(Logic.action(typedText: "M", segment: .week, pickerOpen: false) == .setSegment(.month))
        #expect(Logic.action(typedText: "d", segment: .month, pickerOpen: false) == .setSegment(.day))
        #expect(Logic.action(typedText: "t", segment: .month, pickerOpen: false) == .goToday)
        #expect(Logic.action(typedText: "w", segment: .day, pickerOpen: true) == nil)
        #expect(Logic.action(typedText: "t", segment: .week, pickerOpen: true) == .goToday)
        #expect(Logic.action(command: .shortcut(TranscriberShortcut("t", .command)), segment: .month, pickerOpen: false, paneOpen: false) == .joinNext)
    }

    @Test("The pane covers the grid below 760 unzoomed points, and below 600 the weekend columns come level and the month counts its days")
    func segmentLayoutRules() {
        for factor in [CGFloat(1), CGFloat(1.5), CGFloat(2)] {
            #expect(CalendarPageLayout.paneCovers(pageWidth: 759 * factor, factor: factor))
            #expect(!CalendarPageLayout.paneCovers(pageWidth: 760 * factor, factor: factor))
            #expect(CalendarPageLayout.equalWeekendColumns(pageWidth: 599 * factor, factor: factor))
            #expect(!CalendarPageLayout.equalWeekendColumns(pageWidth: 600 * factor, factor: factor))
            #expect(CalendarPageLayout.showsMonthCounts(pageWidth: 599 * factor, factor: factor))
            #expect(!CalendarPageLayout.showsMonthCounts(pageWidth: 600 * factor, factor: factor))
        }
    }

    @Test("The week, month and pane views draw no motion of their own and colour a coming meeting with the upcoming role")
    func periodSources() throws {
        for path in ["native/sources/native-app/calendar-week-view.swift",
                     "native/sources/native-app/calendar-month-view.swift",
                     "native/sources/native-app/calendar-detail-pane.swift"] {
            let source = try readSource(path)
            #expect(!source.contains(".animation("), "\(path) draws no animation")
            #expect(!source.contains(".transition("), "\(path) draws no transition")
        }
        let week = try readSource("native/sources/native-app/calendar-week-view.swift")
        let month = try readSource("native/sources/native-app/calendar-month-view.swift")
        #expect(week.contains("TranscriberTheme.upcoming"))
        #expect(month.contains("TranscriberTheme.upcoming"))
    }

    @Test("A day claims empty only after its recorded meetings and its events were read")
    func emptyDayWaitsForBothReads() {
        var state = CalendarRangeLoadState()
        #expect(!state.allowsEmptyDay(key: "day-1"))
        state.markRecorded("day-1")
        #expect(!state.allowsEmptyDay(key: "day-1"), "recorded meetings alone never prove the day empty")
        state.markEvents("day-1")
        #expect(state.allowsEmptyDay(key: "day-1"))
        #expect(!state.allowsEmptyDay(key: "day-2"))
        state.beginReload("day-1")
        #expect(!state.allowsEmptyDay(key: "day-1"), "a reload waits for its own reads again")
        state.markRecorded("day-1")
        #expect(!state.allowsEmptyDay(key: "day-1"))
        state.markEvents("day-1")
        #expect(state.allowsEmptyDay(key: "day-1"))
    }

    @Test("A snapshot builds once per range, inputs version and minute, and again on any change")
    func snapshotCacheBuildsOnce() {
        let cache = CalendarSnapshotCache()
        var builds = 0
        func key(_ range: String, _ version: Int, _ minute: Int, day: Int = 9) -> CalendarSnapshotCache.Key {
            CalendarSnapshotCache.Key(range: range, day: date(day, 0), version: version, minute: minute)
        }
        func build() -> CalendarDaySnapshot {
            builds += 1
            return CalendarPageModel.snapshot(day: date(10, 9), now: date(10, 9),
                                              inputs: todayInputs(), calendar: calendar)
        }
        _ = cache.day(key: key("day-1", 0, 600)) { build() }
        _ = cache.day(key: key("day-1", 0, 600)) { build() }
        #expect(builds == 1, "a redraw inside the same minute takes the kept snapshot")
        _ = cache.day(key: key("day-1", 0, 601)) { build() }
        #expect(builds == 2, "the next minute rebuilds")
        _ = cache.day(key: key("day-1", 1, 601)) { build() }
        #expect(builds == 3, "new inputs rebuild inside the same minute")
        _ = cache.day(key: key("day-2", 1, 601)) { build() }
        #expect(builds == 4, "another range rebuilds")
        _ = cache.day(key: key("day-2", 1, 601, day: 10)) { build() }
        #expect(builds == 5, "another chosen day in the same month rebuilds")

        var paneBuilds = 0
        func pane(_ id: String) -> CalendarMeetingPaneData? {
            cache.weekPane(key: id) {
                paneBuilds += 1
                return CalendarMeetingPaneData(id: .meeting(1), title: "Invented",
                                               dateLine: "Today", stateLine: "Recorded", kind: .recorded)
            }
        }
        _ = pane("week-1")
        _ = pane("week-1")
        #expect(paneBuilds == 1, "the week pane is read once per key")
        _ = pane("week-2")
        #expect(paneBuilds == 2)
    }

    @Test("The range read lands the recorded meetings before it waits for the account events")
    func recordedReadLeadsEvents() throws {
        let view = try readSource("native/sources/native-app/calendar-page-view.swift")
        let recordedAt = try #require(view.range(of: "loadState.markRecorded(key)"), "the recorded read landing is missing")
        let eventsAt = try #require(view.range(of: "let answer = await eventsAnswer"), "the events wait is missing")
        #expect(recordedAt.lowerBound < eventsAt.lowerBound,
                "the recorded meetings must stand before the account events land")
        #expect(view.contains("async let eventsAnswer = controller.calendarPageEvents"),
                "the account events must be asked beside the recorded read, not after it")
        let controller = try readSource("native/sources/native-app/controller.swift")
        let pageRead = try #require(controller.range(of: "func calendarPageEvents"),
                                    "the page event read is missing")
        let loop = try #require(controller[pageRead.lowerBound...]
                                    .range(of: "CalendarAccountLoop(accounts: accounts)"),
                                "the page read must ask every account at the same time")
        #expect(pageRead.lowerBound < loop.lowerBound)
        let following = String(controller[loop.lowerBound...].prefix(4000))
        #expect(!following.contains("for account in calendarAccountStore.load()"),
                "the page read must not ask its accounts one after another")
    }

    private func readSource(_ relativePath: String) throws -> String {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
        return try String(contentsOf: root.appendingPathComponent(relativePath), encoding: .utf8)
    }
}
