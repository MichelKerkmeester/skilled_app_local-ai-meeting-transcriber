// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Page Model Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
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
        notes: String = "", folderID: Int64? = nil, eventID: String? = nil, occurrence: CalendarOccurrenceReference? = nil,
        status: MeetingStatus = .completed
    ) -> MeetingRecord {
        MeetingRecord(
            id: id, title: title, startTime: iso(date(day, hour, minute)), durationSeconds: minutes * 60,
            rawTranscript: "", formattedNotes: notes, wordCount: 0, folderID: folderID,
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
        #expect(snapshot.factsLine == "Week 50 · 2 recorded · 49m · 3 to come · Next at 14:00")
        #expect(snapshot.blocks.map(\.title) == ["Zorvane quarterly planning", "Halvik launch standup", "Quillet weekly sync", "Silparth hiring loop", "Telodo roadmap sync"])
        #expect(snapshot.blocks.map(\.kind) == [.recorded, .recorded, .upcoming, .upcoming, .upcoming])
        #expect(snapshot.firstHour == 9 && snapshot.lastHour == 18)
        #expect(snapshot.blocks[2].trailing == "in 25 minutes")
        #expect(snapshot.blocks[3].trailing == "Jordan Vale")
        #expect(snapshot.blocks[4].trailing == "Avery and Sam")
        #expect(snapshot.blocks[0].trailing == "25m")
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

    @Test("The merge's link guard keeps links and always-shown keys, and every timed event when off")
    func mergeLinkGuard() {
        let link = event("link", "A", day: 10, hour: 14)
        let plain = event("plain", "B", day: 10, hour: 14, url: nil)
        let kept = event("kept", "C", day: 10, hour: 14, url: nil)
        let named = event("named", "D", day: 10, hour: 14, url: nil)
        let always: Set<String> = ["kept", CalendarAnswers.key(named)]
        let off = CalendarRangeMerger.merge([[link, plain, kept, named]], linksOnly: true, alwaysShownKeys: always)
        #expect(Set(off.map(\.id)) == ["link", "kept", "named"])
        #expect(CalendarRangeMerger.merge([[plain]], linksOnly: false).map(\.id) == ["plain"])
        // All day events keep today's behaviour: the link filter never applies to them.
        let allDay = event("bar", "A", day: 10, hour: 14, url: nil, allDay: true)
        #expect(CalendarRangeMerger.merge([[allDay]], allDay: true).map(\.id) == ["bar"])
        #expect(CalendarRangeMerger.merge([[allDay]], linksOnly: false).isEmpty)
    }

    @Test("The copy of a calendar on in Settings wins a dedup")
    func dedupPrefersSettingsOn() {
        let off = event("off-copy", "Same", day: 10, hour: 14, source: .eventKit, calendarID: "offcal", url: nil)
        let on = event("on-copy", "Same", day: 10, hour: 14, source: .eventKit, calendarID: "oncal", url: nil)
        let merged = CalendarRangeMerger.merge([[off], [on]], settingsOffCalendarIDs: ["offcal"])
        #expect(merged.count == 1 && merged[0].id == "on-copy")
        #expect(CalendarRangeMerger.merge([[on], [off]], settingsOffCalendarIDs: ["offcal"])[0].id == "on-copy")
        // With no calendar off, the first copy in source order stands, and keeps its link.
        #expect(CalendarRangeMerger.merge([[off], [on]])[0].id == "off-copy")
        let linked = event("on-copy", "Same", day: 10, hour: 14, source: .eventKit, calendarID: "oncal")
        #expect(CalendarRangeMerger.merge([[off], [linked]], settingsOffCalendarIDs: ["offcal"])[0].meetingURL != nil)
    }

    @Test("The hidden count counts merged meetings the link filter holds back")
    func heldBackCount() {
        let link = event("link", "A", day: 10, hour: 14)
        let plain = event("plain", "B", day: 10, hour: 14, source: .eventKit, calendarID: "home", url: nil)
        let twin = event("twin", "B", day: 10, hour: 14, source: .eventKit, calendarID: "work", url: nil)
        let other = event("other", "C", day: 10, hour: 14, source: .eventKit, calendarID: "home", url: nil)
        // A duplicate copy of one linkless meeting counts once, beside another linkless event.
        #expect(CalendarRangeMerger.heldBackCount([[plain, twin], [other, link]]) == 2)
        // One copy with a link keeps the meeting, so it is not held back.
        let linkedTwin = event("twin-linked", "B", day: 10, hour: 14, source: .eventKit, calendarID: "work")
        #expect(CalendarRangeMerger.heldBackCount([[plain, linkedTwin]]) == 0)
        #expect(CalendarRangeMerger.heldBackCount([[plain]], hiddenIDs: [plain.id]) == 0)
    }

    @Test("The page's data keeps nothing of a hidden calendar")
    func dataKeepsNothingHidden() {
        var data = CalendarScreenData()
        data.inputs.events = [
            event("shown", "Shown", day: 10, hour: 14, source: .eventKit, calendarID: "home", url: nil),
            event("hidden", "Hidden", day: 10, hour: 14, source: .eventKit, calendarID: "old", url: nil),
        ]
        data.allDayEvents = [
            event("allday-shown", "Shown", day: 10, hour: 14, source: .eventKit, calendarID: "home", url: nil, allDay: true),
            event("allday-hidden", "Hidden", day: 10, hour: 14, source: .eventKit, calendarID: "old", url: nil, allDay: true),
        ]
        let model = CalendarScreenModel(store: nil)
        model.setCalendar("old", shownOnPage: false, settingsOn: true)
        let pageHidden = model.pageHiddenCalendarIDs(offInSettings: ["off"])
        #expect(pageHidden == ["old", "off"])
        let kept = data.hiding(calendarIDs: pageHidden)
        #expect(kept.inputs.events.map(\.id) == ["shown"])
        #expect(kept.allDayEvents.map(\.id) == ["allday-shown"])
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


    @Test("The pane covers the grid below 760 unzoomed points at every zoom")
    func layoutSweep() {
        for factor in [CGFloat(1), CGFloat(1.5), CGFloat(2)] {
            for width in stride(from: CGFloat(520), through: CGFloat(1_920), by: 40) {
                #expect(CalendarPageLayout.paneCovers(pageWidth: width, factor: factor) == (width < 760 * factor))
            }
        }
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
        #expect(GoogleCalendarClient.rangeQueryItems(in: range, pageToken: "p1") ==
            items + [URLQueryItem(name: "pageToken", value: "p1")])
        let delta = GoogleCalendarClient.syncQueryItems(token: "sync", page: "next")
        #expect(delta.map(\.name) == ["syncToken", "singleEvents", "maxResults", "pageToken"])
    }

    @Test("a delayed Mac copy cannot move a Google event back or hide its editor")
    func delayedCopy() throws {
        var mac = event("local", "First", day: 9, hour: 10, source: .eventKit, calendarID: "mac")
        var google = event("remote", "Updated", day: 9, hour: 11)
        mac.calendarUID = "shared"
        google.calendarUID = "shared"
        google.canModify = true
        let merged = CalendarRangeMerger.merge([[mac], [google]])
        var kept = google
        kept.macCopyKey = CalendarAnswers.key(mac)
        #expect(merged == [kept])
        // One changed day of a series carries a number behind its UID on the Mac alone.
        mac.calendarUID = "shared/RID=787912200"
        #expect(CalendarRangeMerger.merge([[mac], [google]]) == [kept])
        mac.calendarUID = "other"
        #expect(CalendarRangeMerger.merge([[mac], [google]]).count == 2)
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





    @Test("The present time chip covers only the hour label it stands over")
    func hourLabelCoveredByNow() {
        #expect(CalendarPageLayout.hourLabelCoveredByNow(hourCentrePoints: 280, nowCentrePoints: 283, factor: 1))
        #expect(!CalendarPageLayout.hourLabelCoveredByNow(hourCentrePoints: 280, nowCentrePoints: 313, factor: 1))
        #expect(CalendarPageLayout.hourLabelCoveredByNow(hourCentrePoints: 280, nowCentrePoints: 283, factor: 2))
        #expect(!CalendarPageLayout.hourLabelCoveredByNow(hourCentrePoints: 280, nowCentrePoints: 300, factor: 2))
    }

    @Test("The hour window trims empty hours at both ends, and an empty day shows the normal hours")
    func hourWindowTrimmed() {
        let inputs = CalendarPageInputs(events: [event("one", "One call", day: 11, hour: 14, minutes: 60)])
        let shown = CalendarPageModel.snapshot(day: date(11, 0), now: date(10, 13, 35), inputs: inputs, calendar: calendar)
        #expect(shown.firstHour == 14 && shown.lastHour == 15)
        let emptyFuture = CalendarPageModel.snapshot(day: date(16, 0), now: date(10, 13, 35), inputs: CalendarPageInputs(), calendar: calendar)
        #expect(emptyFuture.firstHour == 9 && emptyFuture.lastHour == 18)
        let emptyToday = CalendarPageModel.snapshot(day: date(10, 0), now: date(10, 13, 35), inputs: CalendarPageInputs(), calendar: calendar)
        #expect(emptyToday.firstHour == 9 && emptyToday.lastHour == 18)
    }

    @Test("The facts line reads week 53 for the last week of 2026")
    func weekFiftyThreeFacts() {
        let snapshot = CalendarPageModel.snapshot(day: date(28, 0), now: date(10, 13, 35),
                                                  inputs: CalendarPageInputs(), calendar: calendar)
        #expect(snapshot.factsLine == "Week 53")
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
        #expect(snapshot.columns.flatMap(\.blocks).count == 11)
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
        #expect(empty.columns.allSatisfy { $0.blocks.isEmpty } && empty.defaultChosenID == nil && empty.nextJoinID == nil)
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




    @Test("The drawn month holds its counts and facts, five week rows, and the busy day with its entries")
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
        func cell(_ day: Date) -> CalendarMonthCellData? {
            snapshot.weeks.flatMap { $0 }.first { mondayCalendar.isDate($0.date, inSameDayAs: day) }
        }
        #expect(cell(date(10, 0))?.entries.map(\.title) == [
            "Quillet weekly sync", "Silparth hiring loop", "Telodo roadmap sync",
            "Zorvane quarterly planning", "Halvik launch standup",
        ])
        #expect(cell(date(9, 0))?.entries.map(\.title) == [
            "Quillet design review", "Vantor budget review",
        ])
        #expect(cell(date(1, 0))?.entries.count == 1)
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
        func cell(_ day: Date) -> CalendarMonthCellData? {
            snapshot.weeks.flatMap { $0 }.first { mondayCalendar.isDate($0.date, inSameDayAs: day) }
        }
        #expect(cell(date(10, 0))?.entries.map(\.title) == [
            "Next one", "Next two", "Next three", "Next four", "Morning review",
        ])
        #expect(cell(date(11, 0))?.entries.map(\.title) == ["Tomorrow notes", "Tomorrow call"])
    }




    @Test("The calendar summary leaves out every line that only divides")
    func calendarSummaryLeavesOutDividerLines() {
        for divider in ["***", "---", "___", "* * *", "- - -", "_ _ _"] {
            #expect(CalendarPageModel.summary(of: "## Summary\n\(divider)\nThe team met to align.")
                == "The team met to align.", "divider \(divider)")
        }
        #expect(CalendarPageModel.summary(of: "## Summary\n**The team** met to align.") == "The team met to align.")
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

    @Test("The pane covers the grid below 760 unzoomed points, and below 600 the month counts its days")
    func segmentLayoutRules() {
        for factor in [CGFloat(1), CGFloat(1.5), CGFloat(2)] {
            #expect(CalendarPageLayout.paneCovers(pageWidth: 759 * factor, factor: factor))
            #expect(!CalendarPageLayout.paneCovers(pageWidth: 760 * factor, factor: factor))
            #expect(CalendarPageLayout.showsMonthCounts(pageWidth: 599 * factor, factor: factor))
            #expect(!CalendarPageLayout.showsMonthCounts(pageWidth: 600 * factor, factor: factor))
        }
    }





    @Test("Blocks carry their people, folder, summary sentence and open task count")
    func blockEnrichment() throws {
        let inputs = CalendarPageInputs(
            recorded: [
                meeting(501, "Quillet weekly sync", day: 10, hour: 9, minutes: 30, notes: quilletNotes, folderID: 7),
            ],
            seriesMeetings: [
                meeting(502, "Brennix training", day: 3, hour: 10, minutes: 60,
                        notes: "## Summary\nThe training covers the new workflow.\n\n## Action items\n- [ ] Send the training notes to the team\n",
                        folderID: 8, occurrence: occurrence("brennix-training")),
            ],
            events: [
                event("brennix-11", "Brennix training", day: 11, hour: 10, minutes: 90,
                      occurrence: occurrence("brennix-training", "brennix-11"), attendees: ["Avery Quinn", "Jordan Vale"]),
            ],
            attendeesByMeeting: [501: ["Sam Ortega", "Jordan Vale"]],
            folderNamesByID: [7: "Quillet", 8: "Brennix"],
            folderTree: [(id: 7, parentID: nil), (id: 8, parentID: nil)])
        let tenth = CalendarPageModel.snapshot(day: date(10, 0), now: date(10, 8), inputs: inputs, calendar: calendar)
        let recordedBlock = try #require(tenth.blocks.first { $0.id == .meeting(501) })
        #expect(recordedBlock.attendees == ["Sam Ortega", "Jordan Vale"])
        #expect(recordedBlock.folderName == "Quillet")
        #expect(recordedBlock.summaryLine == "We chose the second layout.")
        #expect(recordedBlock.openTaskCount == 3)
        #expect(recordedBlock.folderColour == .one)
        let eleventh = CalendarPageModel.snapshot(day: date(11, 0), now: date(10, 8), inputs: inputs, calendar: calendar)
        let comingBlock = try #require(eleventh.blocks.first { $0.id == .event("brennix-11") })
        #expect(comingBlock.attendees == ["Avery Quinn", "Jordan Vale"])
        #expect(comingBlock.folderName == "Brennix")
        #expect(comingBlock.summaryLine == "The training covers the new workflow.")
        #expect(comingBlock.openTaskCount == 1)
        #expect(comingBlock.folderColour == .two)
        #expect(CalendarPageModel.firstNamesLine(["Sam Ortega", "Jordan Vale", "Sam Ortega"]) == "Sam, Jordan")
        #expect(CalendarPageModel.firstNamesLine([]) == nil)
        // Preloaded counts stand in place of a fresh read of the notes.
        var preloaded = inputs
        preloaded.summariesByMeeting = [501: "Preloaded sentence."]
        preloaded.openTaskCountsByMeeting = [501: 7]
        let reloaded = CalendarPageModel.snapshot(day: date(10, 0), now: date(10, 8), inputs: preloaded, calendar: calendar)
        #expect(reloaded.blocks.first { $0.id == .meeting(501) }?.summaryLine == "Preloaded sentence.")
        #expect(reloaded.blocks.first { $0.id == .meeting(501) }?.openTaskCount == 7)
    }




    @Test("A folder colour follows its top folder place, children share it, the row cycles, and a rename changes nothing")
    func folderColours() {
        let folders: [(id: Int64, parentID: Int64?)] = [
            (id: 10, parentID: nil), (id: 11, parentID: nil), (id: 12, parentID: 10),
            (id: 13, parentID: 11), (id: 14, parentID: nil), (id: 15, parentID: nil),
            (id: 16, parentID: nil), (id: 17, parentID: nil), (id: 18, parentID: nil),
        ]
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 10) == .one)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 11) == .two)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 12) == .one)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 13) == .two)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 14) == .three)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 15) == .five)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 16) == .six)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 17) == .seven)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 18) == .one)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: nil) == .rest)
        #expect(CalendarFolderColour.colour(folders: folders, folderID: 99) == .rest)
        #expect(CalendarFolderColour.colour(folders: [], folderID: 10) == .rest)
        // The palette: past at 55 percent, coming full, the present moment in coral.
        let past = CalendarBlockPalette.resolve(kind: .recorded, started: false, folderColour: .two, chosen: false, hovered: false)
        #expect(past.line == TranscriberTheme.chartCategory2.opacity(0.55))
        #expect(past.plate == .clear)
        #expect(past.titleInk == TranscriberTheme.textPrimary)
        let coming = CalendarBlockPalette.resolve(kind: .upcoming, started: false, folderColour: .two, chosen: false, hovered: false)
        #expect(coming.line == TranscriberTheme.chartCategory2)
        #expect(coming.titleInk == TranscriberTheme.textPrimary)
        #expect(coming.timeInk == TranscriberTheme.textRow)
        let present = CalendarBlockPalette.resolve(kind: .upcoming, started: true, folderColour: .two, chosen: false, hovered: false)
        #expect(present.line == TranscriberTheme.chartCategory4)
        #expect(present.timeInk == TranscriberTheme.chartCategory4)
        let chosen = CalendarBlockPalette.resolve(kind: .recorded, started: false, folderColour: .rest, chosen: true, hovered: false)
        #expect(chosen.plate == TranscriberTheme.surfaceSelected)
        #expect(chosen.border == TranscriberTheme.borderStrong)
        #expect(chosen.line == TranscriberTheme.chartCategoryRest.opacity(0.55))
    }


    @Test("A narrow line shows the start time alone, then no time, and never a cut time")
    func lineTimeFallback() {
        typealias Layout = TranscriberEventCardLineLayout
        let range = "10:30 to 12:00"
        let start = "10:30"
        let rangeWidth = Layout.textWidth(range, size: TranscriberStep.text11, weight: .medium)
        let startWidth = Layout.textWidth(start, size: TranscriberStep.text11, weight: .medium)
        #expect(Layout.timeForm(range: range, start: start, availableWidth: rangeWidth + 40) == .range)
        #expect(Layout.timeForm(range: range, start: start, availableWidth: startWidth + 2) == .start)
        #expect(Layout.timeForm(range: range, start: start, availableWidth: startWidth - 2) == .none)
        #expect(Layout.timeForm(range: range, start: start, availableWidth: 0) == .range)
    }

    @Test("A short line shows the range only beside the whole title, then the start, then no time")
    func shortLineTimeFallback() {
        typealias Layout = TranscriberEventCardLineLayout
        let gap = TranscriberStep.space6
        let range = "14:30 to 14:45"
        let start = "14:30"
        let title = "Copy check"
        let rangeWidth = Layout.textWidth(range, size: TranscriberStep.text11, weight: .medium)
        let startWidth = Layout.textWidth(start, size: TranscriberStep.text11, weight: .medium)
        let titleWidth = Layout.textWidth(title, size: TranscriberStep.text13, weight: .semibold)
        let firstWordWidth = Layout.textWidth("Copy", size: TranscriberStep.text13, weight: .semibold)
        func form(_ width: CGFloat) -> Layout.TimeForm {
            Layout.shortLineTimeForm(range: range, start: start, title: title, availableWidth: width,
                                     titleSize: TranscriberStep.text13, titleWeight: .semibold)
        }
        #expect(form(rangeWidth + gap + titleWidth) == .range)
        #expect(form(rangeWidth + gap + titleWidth - 2) == .start)
        #expect(form(startWidth + gap + titleWidth) == .start)
        #expect(form(startWidth + gap + firstWordWidth) == .start)
        #expect(form(startWidth + gap + firstWordWidth - 2) == .none)
        #expect(form(0) == .range)
        let halvikTitleWidth = Layout.textWidth("Halvik launch standup", size: TranscriberStep.text13, weight: .semibold)
        let halvikStartWidth = Layout.textWidth("11:03", size: TranscriberStep.text11, weight: .medium)
        #expect(Layout.shortLineTimeForm(range: "11:03 to 11:27", start: "11:03",
                                         title: "Halvik launch standup",
                                         availableWidth: halvikStartWidth + gap + halvikTitleWidth,
                                         titleSize: TranscriberStep.text13, titleWeight: .semibold) == .start)
    }

    @Test("The line forms leave one room between the coloured line and their text")
    func lineTextGapStandsInEveryLineForm() {
        #expect(TranscriberEventCardLineLayout.lineTextGap == TranscriberStep.space8)
    }

    @Test("A title breaks between words only, with the ellipsis after the last whole word")
    func lineTitleBreaksBetweenWords() {
        typealias Layout = TranscriberEventCardLineLayout
        let betaWidth = Layout.textWidth("Alpha beta", size: TranscriberStep.text13, weight: .semibold)
        #expect(Layout.fittedLines("Alpha beta gamma", availableWidth: betaWidth, maxLines: 1,
                                   size: TranscriberStep.text13, weight: .semibold) == ["Alpha…"])
        let fullWidth = Layout.textWidth("Alpha beta gamma", size: TranscriberStep.text13, weight: .semibold)
        #expect(Layout.fittedLines("Alpha beta gamma", availableWidth: fullWidth, maxLines: 2,
                                   size: TranscriberStep.text13, weight: .semibold) == ["Alpha beta gamma"])
        let narrowWidth = Layout.textWidth("Alpha", size: TranscriberStep.text13, weight: .semibold)
        #expect(Layout.fittedLines("Alpha beta", availableWidth: narrowWidth, maxLines: 2,
                                   size: TranscriberStep.text13, weight: .semibold) == ["Alpha", "beta"])
    }

    @Test("A row title ends at the last letter that fits and stands alone when none fits")
    func rowTitleEndsAtLastLetter() {
        typealias Layout = TranscriberEventCardLineLayout
        let whole = "Alpha beta gamma"
        let wholeWidth = Layout.textWidth(whole, size: TranscriberStep.text13, weight: .semibold)
        #expect(Layout.rowTitle(whole, availableWidth: wholeWidth,
                                size: TranscriberStep.text13, weight: .semibold) == whole)
        #expect(Layout.rowTitle(whole, availableWidth: 0,
                                size: TranscriberStep.text13, weight: .semibold) == whole)
        let partlyWidth = Layout.textWidth("Alpha be…", size: TranscriberStep.text13, weight: .semibold)
        #expect(Layout.rowTitle(whole, availableWidth: partlyWidth,
                                size: TranscriberStep.text13, weight: .semibold) == "Alpha be…")
        let firstWidth = Layout.textWidth("A…", size: TranscriberStep.text13, weight: .semibold)
        #expect(Layout.rowTitle(whole, availableWidth: firstWidth,
                                size: TranscriberStep.text13, weight: .semibold) == "A…")
        #expect(Layout.rowTitle(whole, availableWidth: firstWidth - 2,
                                size: TranscriberStep.text13, weight: .semibold) == nil)
    }

    @Test("A row shows its action beside the whole title where both fit, and the title takes the whole row where they do not")
    func rowLayoutKeepsTheTitleRoom() {
        typealias Layout = TranscriberEventCardLineLayout
        let title = "Alpha beta gamma"
        let whole = Layout.textWidth(title, size: TranscriberStep.text13, weight: .semibold)
        let timeWidth = Layout.textWidth("14:00", size: TranscriberStep.text11, weight: .medium)
        let shownTime = max(timeWidth, TranscriberStep.space32)
        let action = Layout.actionWidth(label: "Join", showsGlyph: false)
        let edges = Layout.lineTextGap + Layout.rowTrailingInset
        func layout(_ width: CGFloat) -> Layout.RowLayout {
            Layout.rowLayout(title: title, startText: "14:00", actionLabel: "Join",
                             showsGlyph: false, availableWidth: width,
                             titleSize: TranscriberStep.text13, titleWeight: .semibold)
        }
        let fittedWidth = edges + shownTime + TranscriberStep.space6 + whole
            + Layout.rowActionGap + action
        let fitted = layout(fittedWidth)
        #expect(fitted.showsTime)
        #expect(fitted.showsActionAtRest)
        #expect(fitted.shownTitle == title)
        let narrowWidth = fittedWidth - Layout.rowActionGap - action - 10
        let narrow = layout(narrowWidth)
        #expect(narrow.showsTime)
        #expect(!narrow.showsActionAtRest)
        // At rest the title takes the whole row. The action joins it only where the
        // whole title and the action fit together; elsewhere it lies over the row
        // end under the pointer, so the title never moves.
        #expect(narrow.titleRoom == whole - 10)
        #expect(narrow.shownTitle != title)
        #expect(narrow.shownTitle?.hasSuffix("…") == true)
        #expect(Layout.rowTitle(title, availableWidth: narrow.titleRoom,
                                size: TranscriberStep.text13, weight: .semibold) == narrow.shownTitle)
        #expect(narrow.actionOverlays)
        // Where the kept room would take even the first letter, the title takes the whole
        // room and the action lies over the row end instead.
        let fragment = Layout.textWidth("A…", size: TranscriberStep.text13, weight: .semibold)
        let starvedWidth = edges + shownTime + TranscriberStep.space6 + fragment - 4
            + Layout.rowActionGap + action
        let starved = layout(starvedWidth)
        #expect(!starved.showsActionAtRest)
        #expect(starved.actionOverlays)
        #expect(starved.titleRoom == fragment - 4 + Layout.rowActionGap + action)
        #expect(starved.shownTitle != nil)
        #expect(starved.shownTitle?.hasPrefix("A") == true)
    }

    @Test("At the page width of a 1440 point window the whole title and Join stand together")
    func rowLayoutAtTheDrawnPageWidth() {
        typealias Layout = TranscriberEventCardLineLayout
        let column = MeetingsWeekLogic.columnWidth(pageWidth: 1243)
        for (title, start) in [("Quillet sync", "14:00"), ("Team sync", "9:30")] {
            let layout = Layout.rowLayout(
                title: title, startText: start, actionLabel: "Join", showsGlyph: false,
                availableWidth: column, titleSize: TranscriberStep.text13, titleWeight: .semibold)
            #expect(layout.showsTime)
            #expect(layout.showsActionAtRest)
            #expect(layout.shownTitle == title)
        }
    }

    @Test("People stand whole or not at all in a narrow line")
    func linePeopleStandWhole() {
        typealias Layout = TranscriberEventCardLineLayout
        let both = Layout.textWidth("Jordan, Sam", size: TranscriberStep.text13, weight: .regular)
        let first = Layout.textWidth("Jordan", size: TranscriberStep.text13, weight: .regular)
        #expect(Layout.fittedNames(["Jordan", "Sam"], availableWidth: both) == "Jordan, Sam")
        #expect(Layout.fittedNames(["Jordan", "Sam"], availableWidth: both - 2) == "Jordan")
        #expect(Layout.fittedNames(["Jordan", "Sam"], availableWidth: first - 2) == nil)
    }




    @Test("Month dots read again after a reload or a calendar selection change")
    func monthDotsReloadAfterSourceChange() {
        var cache = CalendarMonthDotsCache()
        var pulls = 0
        func load(_ key: CalendarMonthDotsCache.Key, build: () -> CalendarMonthDots) -> CalendarMonthDots {
            if let kept = cache.dots(for: key) { return kept }
            pulls += 1
            let dots = build()
            cache.store(dots, for: key)
            return dots
        }
        let month = date(1, 0)
        let firstKey = CalendarMonthDotsCache.Key(month: month, revision: 0, disabledCalendarIDs: [])
        let first = load(firstKey) { CalendarMonthDots(recorded: [date(4, 0)], upcoming: [date(14, 0)]) }
        #expect(pulls == 1)
        #expect(load(firstKey) { CalendarMonthDots(recorded: [], upcoming: []) } == first)
        #expect(pulls == 1)

        let reloadedKey = CalendarMonthDotsCache.Key(month: month, revision: 1, disabledCalendarIDs: [])
        let rebuilt = CalendarMonthDots(recorded: [date(4, 0), date(10, 0)], upcoming: [date(14, 0)])
        let afterReload = load(reloadedKey) { rebuilt }
        #expect(pulls == 2)
        #expect(afterReload == rebuilt)

        let otherCalendars = CalendarMonthDotsCache.Key(month: month, revision: 1, disabledCalendarIDs: ["work"])
        let hidden = CalendarMonthDots(recorded: [date(4, 0), date(10, 0)], upcoming: [])
        let afterCalendarChange = load(otherCalendars) { hidden }
        #expect(pulls == 3)
        #expect(afterCalendarChange == hidden)
    }

    @Test("The bucketed days equal the days built one by one, over a week change and a daylight saving change")
    func bucketedDaysEqualOneByOne() {
        var berlin = Calendar(identifier: .gregorian)
        berlin.timeZone = TimeZone(identifier: "Europe/Berlin")!
        // Ten days over the turn of the year, and ten over the October Sunday the clocks go back.
        let windows = [(date(28, 0), calendar),
                       (berlin.date(from: DateComponents(year: 2026, month: 10, day: 24))!, berlin)]
        for (start, calendar) in windows {
            let at = { (day: Int, hour: Int) in
                calendar.date(byAdding: .day, value: day, to: start)!.addingTimeInterval(TimeInterval(hour * 3600))
            }
            let iso = { ISO8601DateFormatter().string(from: $0) }
            var inputs = CalendarPageInputs()
            inputs.recorded = [
                MeetingRecord(id: 1, title: "Earlier", startTime: iso(at(1, 9)), durationSeconds: 1500,
                              rawTranscript: "", formattedNotes: "", wordCount: 0, folderID: nil,
                              calendarEventID: nil, calendarOccurrence: nil, micAudioPath: nil,
                              systemAudioPath: nil, status: .completed),
                MeetingRecord(id: 2, title: "Running", startTime: iso(at(2, 23)), durationSeconds: 600,
                              rawTranscript: "", formattedNotes: "", wordCount: 0, folderID: nil,
                              calendarEventID: nil, calendarOccurrence: nil, micAudioPath: nil,
                              systemAudioPath: nil, status: .recording),
            ]
            inputs.events = [
                UnifiedCalendarEvent(id: "e1", title: "Coming", startDate: at(3, 10), endDate: at(3, 11),
                                     isAllDay: false, source: .googleCalendar, calendarID: "work"),
                UnifiedCalendarEvent(id: "e2", title: "All day", startDate: at(4, 0), endDate: at(5, 0),
                                     isAllDay: true, source: .googleCalendar, calendarID: "work"),
            ]
            let days = (0..<10).map { calendar.date(byAdding: .day, value: $0, to: start)! }
            let now = at(3, 12)
            let bucketed = CalendarPageModel.snapshots(days: days, now: now, inputs: inputs, calendar: calendar)
            for day in days {
                #expect(bucketed[calendar.startOfDay(for: day)]
                    == CalendarPageModel.snapshot(day: day, now: now, inputs: inputs, calendar: calendar))
            }
        }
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
