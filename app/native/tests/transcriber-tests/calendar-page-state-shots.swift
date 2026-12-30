// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Page State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the Calendar page states, drawn in the full window beside its sidebar from
// invented fixtures only. Every name, title and task in them is invented.
import Foundation
import SwiftUI
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarPageStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] {
        [
            shot("today-1", "Day, today: the hours fill the window with the meetings as blocks and no pane open", day: 10, nowHour: 13, nowMinute: 35, input: todayInput()),
            shot("calendar-day-panel", "Day, today: the Zorvane meeting chosen, its summary and open tasks in the pane at the right", day: 10, nowHour: 13, nowMinute: 35, input: dayPanelInput()),
            shot("today-4", "Another day, 9 December: the recorded blocks with their summaries and open tasks", day: 9, nowHour: 13, nowMinute: 35, input: yesterdayInput()),
            shot("today-5", "The date title pressed: jump to any date, the picker over the day", day: 10, nowHour: 13, nowMinute: 35, input: pickerInput()),
            shot("calendar-empty-day", "A day with nothing on it: the hours and the empty line", day: 16, nowHour: 13, nowMinute: 35, input: CalendarPageRenderInput(now: date(16, 13, 35))),
            shot("calendar-no-access", "No calendar access: the recorded meetings still show under the access row", day: 10, nowHour: 13, nowMinute: 35, input: noAccessInput()),
            shot("today-2", "Week 50: the chosen Quillet meeting has its join and last time in the pane at the right", day: 10, nowHour: 13, nowMinute: 35, input: weekChosenInput()),
            shot("today-3", "Month December: today by its number circle, the more line opens the day", day: 10, nowHour: 13, nowMinute: 35, input: monthInput()),
            shot("calendar-week-next", "Week 50 with the next meeting to come in the bar and no pane open", day: 10, nowHour: 13, nowMinute: 35, input: weekNextInput()),
            shot("calendar-week-picker", "The date title pressed over the week: jump to any date", day: 10, nowHour: 13, nowMinute: 35, input: weekPickerInput()),
            shot("calendar-week-narrow", "The smallest window in the week: the pane opens over the grid", day: 10, nowHour: 13, nowMinute: 35, input: weekNarrowInput(), size: NSSize(width: 520, height: 600)),
            shot("calendar-month-counts", "The smallest window in the month: a count on every day", day: 10, nowHour: 13, nowMinute: 35, input: monthInput(), size: NSSize(width: 520, height: 600)),
            shot("calendar-narrow", "The smallest window: the cards first and the hours under them", day: 10, nowHour: 13, nowMinute: 35, input: todayInput(), size: NSSize(width: 520, height: 600)),
            shot("calendar-day-hover", "Day, today: the Quillet block under the pointer with its hover plate", day: 10, nowHour: 13, nowMinute: 35, input: dayHoverInput()),
            shot("calendar-month-hover-more", "Month December: the more line under the pointer with its own hover plate", day: 10, nowHour: 13, nowMinute: 35, input: monthHoverMoreInput()),
            Shot(name: "calendar-month-150", state: "Month December at 150 percent: the entries and the more line whole",
                 size: NSSize(width: 1120, height: 660), zoom: .percent150,
                 prepare: { fixture in prepare(fixture, day: 10) },
                 view: { fixture in AnyView(fixture.dashboard.environment(\.calendarPageNow, date(10, 13, 35)).environment(\.calendarPageRenderInput, monthInput())) }),
            Shot(name: "calendar-day-panel-150", state: "Day, today at 150 percent: the Zorvane meeting chosen with its pane at the right",
                 size: NSSize(width: 1120, height: 660), zoom: .percent150,
                 prepare: { fixture in prepare(fixture, day: 10) },
                 view: { fixture in AnyView(fixture.dashboard.environment(\.calendarPageNow, date(10, 13, 35)).environment(\.calendarPageRenderInput, dayPanelInput())) }),
            Shot(name: "calendar-zoom-200", state: "The day at 200 percent: the blocks show one line in one scroll",
                 size: NSSize(width: 1120, height: 660), zoom: .percent200,
                 prepare: { fixture in prepare(fixture, day: 10) },
                 view: { fixture in AnyView(fixture.dashboard.environment(\.calendarPageNow, date(10, 13, 35)).environment(\.calendarPageRenderInput, todayInput())) }),
        ]
    }

    private static func shot(_ name: String, _ state: String, day: Int, nowHour: Int, nowMinute: Int,
                             input: CalendarPageRenderInput, size: NSSize = NSSize(width: 1120, height: 660)) -> Shot {
        Shot(name: name, state: state, size: size,
             prepare: { fixture in prepare(fixture, day: day) },
             view: { fixture in
                 AnyView(fixture.dashboard
                     .environment(\.calendarPageNow, input.now)
                     .environment(\.calendarPageRenderInput, input))
             })
    }

    private static func prepare(_ fixture: Fixture, day: Int) {
        fixture.appState.selectedTab = .calendar
        // These pictures document the old page, so they name their choice themselves.
        fixture.appState.usesCalendarScreen = false
        fixture.appState.calendarPageDay = date(day, 0)
        fixture.appState.totalMeetingCount = 37
        let stats = fixture.appState.dictationStats
        fixture.appState.dictationStats = DictationStats(
            totalWords: stats.totalWords, totalSessions: 8, averageWordsPerSession: stats.averageWordsPerSession,
            averageWPM: stats.averageWPM, currentStreakDays: stats.currentStreakDays, longestStreakDays: stats.longestStreakDays)
        if let folderID = fixture.folderID("Client projects") {
            fixture.appState.meetingCountsByFolder[folderID] = 14
            fixture.appState.directMeetingCountsByFolder[folderID] = 14
        }
        fixture.controller.updateConfig { $0.customWords.append(CustomWord(word: "Quillet", replacement: "Quillet", addedAt: date(1, 9))) }
    }

    private static func date(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static func iso(_ date: Date) -> String { ISO8601DateFormatter().string(from: date) }

    private static func meeting(
        _ id: Int64, _ title: String, day: Int, hour: Int, minute: Int = 0, minutes: Double = 25,
        notes: String = "", folderID: Int64? = nil, occurrence: CalendarOccurrenceReference? = nil,
        status: MeetingStatus = .completed
    ) -> MeetingRecord {
        MeetingRecord(
            id: id, title: title, startTime: iso(date(day, hour, minute)), durationSeconds: minutes * 60,
            rawTranscript: "", formattedNotes: notes, wordCount: 0, folderID: folderID,
            calendarEventID: occurrence?.eventID, calendarOccurrence: occurrence, micAudioPath: nil,
            systemAudioPath: nil, status: status)
    }

    private static func occurrence(_ series: String, _ eventID: String) -> CalendarOccurrenceReference {
        CalendarOccurrenceReference(provider: .googleCalendar, calendarID: "work", eventID: eventID, seriesID: series, originalStartTime: date(3, 14))
    }

    private static func event(
        _ id: String, _ title: String, day: Int, hour: Int, minute: Int = 0, minutes: Double = 30,
        series: String, attendees: [String]
    ) -> UnifiedCalendarEvent {
        UnifiedCalendarEvent(
            id: id, title: title, startDate: date(day, hour, minute), endDate: date(day, hour, minute).addingTimeInterval(minutes * 60),
            isAllDay: false, source: .googleCalendar, calendarID: "work",
            calendarOccurrence: occurrence(series, id), meetingURL: URL(string: "https://meet.example.com/fixture"),
            attendees: attendees.compactMap { CalendarAttendee(identifier: $0, displayName: $0, emailAddress: nil) })
    }

    private static var quilletNotes: String {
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

    private static var zorvaneNotes: String {
        """
        ## Summary
        We agreed on the launch dates.

        ## Action items
        - [ ] Share the launch dates with Sam
        - [ ] Update the quarterly plan
        """
    }

    private static var halvikNotes: String {
        """
        ## Summary
        The launch is on track.

        ## Action items
        - [ ] Confirm the launch checklist
        """
    }

    private static var silparthNotes: String {
        """
        ## Summary
        Jordan shared the shortlist.

        ## Action items
        - [ ] Agree on the questions for round two
        - [ ] Book the second round
        """
    }

    private static var telodoNotes: String {
        """
        ## Summary
        We set a date for the beta.

        ## Action items
        - [ ] Ask for the export numbers
        """
    }

    private static var brennixNotes: String {
        """
        ## Summary
        The training covers the new workflow.

        ## Action items
        - [ ] Send the training notes to the team
        """
    }

    private static var folderNames: [Int64: String] {
        [1: "Brennix", 2: "Telodo", 3: "Orvel", 4: "Zorvane", 5: "Quillet", 6: "Silparth", 7: "Halvik"]
    }

    /// The folders in the order the side navigation stands their top folders: Zorvane,
    /// Brennix, Orvel, Quillet, Halvik, Telodo and Silparth. Their colours follow that
    /// order through the six category hues, so Silparth takes the first hue again.
    private static var folderTree: [(id: Int64, parentID: Int64?)] {
        [(id: 4, parentID: nil), (id: 1, parentID: nil), (id: 3, parentID: nil),
         (id: 5, parentID: nil), (id: 7, parentID: nil), (id: 2, parentID: nil),
         (id: 6, parentID: nil)]
    }

    private static func todayInput() -> CalendarPageRenderInput {
        CalendarPageRenderInput(
            now: date(10, 13, 35),
            recorded: [
                meeting(101, "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 70, notes: zorvaneNotes, folderID: 4),
                meeting(102, "Halvik launch standup", day: 10, hour: 11, minute: 3, minutes: 24, notes: halvikNotes, folderID: 7),
            ],
            seriesMeetings: [
                meeting(111, "Quillet weekly sync", day: 3, hour: 14, minutes: 30, notes: quilletNotes, folderID: 5, occurrence: occurrence("quillet-weekly", "quillet-3")),
                meeting(112, "Silparth hiring loop", day: 3, hour: 16, minutes: 45, notes: silparthNotes, folderID: 6, occurrence: occurrence("silparth-loop", "silparth-3")),
                meeting(113, "Telodo roadmap sync", day: 3, hour: 17, minutes: 30, notes: telodoNotes, folderID: 2, occurrence: occurrence("telodo-roadmap", "telodo-3")),
            ],
            events: [
                event("team-10", "Team check-in", day: 10, hour: 13, minute: 35, minutes: 20, series: "team-checkin", attendees: ["Jordan Vale", "Sam Ortega"]),
                event("quillet-10", "Quillet weekly sync", day: 10, hour: 14, minutes: 45, series: "quillet-weekly", attendees: ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
                event("silparth-10", "Silparth hiring loop", day: 10, hour: 16, minutes: 60, series: "silparth-loop", attendees: ["Jordan Vale"]),
                event("telodo-10", "Telodo roadmap sync", day: 10, hour: 17, minutes: 45, series: "telodo-roadmap", attendees: ["Avery Quinn", "Sam Ortega"]),
            ],
            attendeesByMeeting: [
                101: ["Avery Quinn", "Jordan Vale"],
                102: ["Avery Quinn", "Jordan Vale"],
            ],
            folderNames: folderNames, folderTree: folderTree)
    }

    private static func dayPanelInput() -> CalendarPageRenderInput {
        var input = todayInput()
        input.chosenBlockID = .meeting(101)
        input.opensPane = true
        return input
    }

    private static func dayHoverInput() -> CalendarPageRenderInput {
        var input = todayInput()
        input.hoveredBlockID = .event("quillet-10")
        return input
    }

    private static func monthHoverMoreInput() -> CalendarPageRenderInput {
        var input = monthInput()
        input.hoveredMoreDay = date(10, 0)
        return input
    }

    private static func yesterdayInput() -> CalendarPageRenderInput {
        CalendarPageRenderInput(
            now: date(10, 13, 35),
            recorded: [
                meeting(121, "Quillet design review", day: 9, hour: 9, minute: 53, minutes: 45,
                        notes: "## Summary\nWe chose the second layout. Shorten the header by one line.\n\n## Action items\n- [ ] Send the second layout to Jordan {owner=Sam Ortega, due=2026-12-11}\n- [ ] Cut one line from the header {owner=Jordan Vale}\n- [ ] Check the header in a small window {owner=Sam Ortega}\n",
                        folderID: 5),
                meeting(122, "Orvel budget review", day: 9, hour: 14, minutes: 75,
                        notes: "## Summary\nTravel is within budget. Tools move to January.\n",
                        folderID: 3),
            ],
            attendeesByMeeting: [121: ["Sam Ortega", "Jordan Vale"], 122: ["Avery Quinn"]],
            folderNames: folderNames, folderTree: folderTree)
    }

    private static func pickerInput() -> CalendarPageRenderInput {
        var input = todayInput()
        input.showsPicker = true
        input.monthRecorded = input.recorded + [
            meeting(198, "Halvik launch standup", day: 1, hour: 11, minutes: 24),
            meeting(199, "Quillet weekly sync", day: 3, hour: 14, minutes: 30),
            meeting(200, "Beta release check", day: 4, hour: 15, minutes: 30),
            meeting(201, "Fen-Karu launch retro", day: 7, hour: 10, minutes: 45),
            meeting(202, "Brennix onboarding", day: 8, hour: 9, minute: 53, minutes: 35),
            meeting(121, "Quillet design review", day: 9, hour: 9, minute: 53, minutes: 30),
        ]
        input.monthEvents = input.events + [
            event("beta-11", "Beta check", day: 11, hour: 15, series: "beta-check", attendees: ["Riley Park"]),
            event("z-14", "Zorvane planning", day: 14, hour: 10, series: "zorvane", attendees: ["Sam Ortega"]),
            event("s-15", "Silparth hiring loop", day: 15, hour: 16, series: "silparth-loop", attendees: ["Jordan Vale"]),
            event("t-17", "Telodo roadmap sync", day: 17, hour: 9, series: "telodo-roadmap", attendees: ["Avery Quinn"]),
            event("b-18", "Beta check", day: 18, hour: 15, series: "beta-check", attendees: ["Riley Park"]),
            event("h-21", "Halvik launch standup", day: 21, hour: 11, series: "halvik", attendees: ["Casey Moreno"]),
            event("q-22", "Quillet weekly sync", day: 22, hour: 14, series: "quillet-weekly", attendees: ["Sam Ortega"]),
        ]
        return input
    }

    /// The December of the week, day and month pictures: the recorded meetings and the
    /// meetings to come of the month, with the series meetings their coming events read
    /// their last time and folder from.
    private static func periodInput() -> CalendarPageRenderInput {
        CalendarPageRenderInput(
            now: date(10, 13, 35),
            recorded: [
                meeting(301, "Quillet weekly sync", day: 1, hour: 13, minutes: 30, folderID: 5),
                meeting(302, "Silparth hiring loop", day: 3, hour: 11, minutes: 50, folderID: 6),
                meeting(303, "Fen-Karu launch retro", day: 4, hour: 15, minute: 15, minutes: 45),
                meeting(320, "Team sync", day: 7, hour: 9, minute: 30, minutes: 15),
                meeting(304, "Telodo roadmap sync", day: 7, hour: 16, minute: 45, minutes: 75, folderID: 2),
                meeting(305, "Brennix onboarding", day: 8, hour: 10, minute: 30, minutes: 90, folderID: 1),
                meeting(321, "Copy check", day: 8, hour: 14, minute: 30, minutes: 15),
                meeting(306, "Quillet design review", day: 9, hour: 9, minute: 53, minutes: 45,
                        notes: "## Summary\nWe chose the second layout. Shorten the header by one line.\n\n## Action items\n- [ ] Send the second layout to Jordan {owner=Sam Ortega, due=2026-12-11}\n- [ ] Cut one line from the header {owner=Jordan Vale}\n- [ ] Check the header in a small window {owner=Sam Ortega}\n",
                        folderID: 5),
                meeting(322, "Handoff", day: 9, hour: 12, minutes: 15),
                meeting(307, "Orvel budget review", day: 9, hour: 14, minutes: 75,
                        notes: "## Summary\nTravel is within budget. Tools move to January.\n",
                        folderID: 3),
                meeting(308, "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 70, notes: zorvaneNotes, folderID: 4),
                meeting(309, "Halvik launch standup", day: 10, hour: 11, minute: 3, minutes: 24, notes: halvikNotes, folderID: 7),
            ],
            seriesMeetings: [
                meeting(311, "Quillet weekly sync", day: 3, hour: 14, minutes: 30, notes: quilletNotes, folderID: 5, occurrence: occurrence("quillet-weekly", "quillet-3")),
                meeting(312, "Silparth hiring loop", day: 3, hour: 16, minutes: 45, notes: silparthNotes, folderID: 6, occurrence: occurrence("silparth-loop", "silparth-3")),
                meeting(313, "Telodo roadmap sync", day: 3, hour: 17, minutes: 30, notes: telodoNotes, folderID: 2, occurrence: occurrence("telodo-roadmap", "telodo-3")),
                meeting(314, "Brennix training", day: 4, hour: 10, minutes: 60, notes: brennixNotes, folderID: 1, occurrence: occurrence("brennix-training", "brennix-4")),
                meeting(315, "Halvik launch standup", day: 7, hour: 11, minutes: 30, notes: halvikNotes, folderID: 7, occurrence: occurrence("halvik", "halvik-7")),
                meeting(316, "Orvel budget review", day: 2, hour: 14, minutes: 45,
                        notes: "## Summary\nTravel is within budget. Tools move to January.\n",
                        folderID: 3, occurrence: occurrence("orvel-budget", "orvel-2")),
            ],
            events: [
                event("team-10", "Team check-in", day: 10, hour: 13, minute: 35, minutes: 20, series: "team-checkin", attendees: ["Jordan Vale", "Sam Ortega"]),
                event("quillet-10", "Quillet weekly sync", day: 10, hour: 14, minutes: 45, series: "quillet-weekly", attendees: ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
                event("silparth-10", "Silparth hiring loop", day: 10, hour: 16, minutes: 60, series: "silparth-loop", attendees: ["Jordan Vale"]),
                event("telodo-10", "Telodo roadmap sync", day: 10, hour: 17, minutes: 45, series: "telodo-roadmap", attendees: ["Avery Quinn", "Sam Ortega"]),
                event("brennix-11", "Brennix training", day: 11, hour: 10, minutes: 90, series: "brennix-training", attendees: ["Avery Quinn", "Jordan Vale"]),
                event("demo-11", "Demo", day: 11, hour: 12, minute: 30, minutes: 45, series: "demo", attendees: ["Avery Quinn"]),
                event("hiring-11", "Hiring", day: 11, hour: 13, minute: 30, minutes: 45, series: "hiring", attendees: ["Jordan Vale"]),
                event("beta-11", "Beta release check", day: 11, hour: 15, minutes: 30, series: "beta-check", attendees: ["Avery Quinn", "Jordan Vale"]),
                event("halvik-14", "Halvik launch standup", day: 14, hour: 11, minutes: 30, series: "halvik", attendees: ["Avery Quinn", "Jordan Vale"]),
                event("brennix-15", "Brennix training", day: 15, hour: 10, minutes: 90, series: "brennix-training", attendees: ["Avery Quinn", "Jordan Vale"]),
                event("quillet-15", "Quillet weekly sync", day: 15, hour: 13, minutes: 30, series: "quillet-weekly", attendees: ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
                event("orvel-17", "Orvel budget review", day: 17, hour: 14, minutes: 45, series: "orvel-budget", attendees: ["Avery Quinn"]),
                event("beta-18", "Beta feedback", day: 18, hour: 15, minutes: 30, series: "beta-round", attendees: ["Avery Quinn", "Sam Ortega"]),
                event("telodo-21", "Telodo roadmap sync", day: 21, hour: 16, minute: 45, minutes: 40, series: "telodo-roadmap", attendees: ["Avery Quinn", "Sam Ortega"]),
                event("review-22", "Year in review", day: 22, hour: 10, minutes: 45, series: "year-review", attendees: ["Avery Quinn", "Jordan Vale", "Sam Ortega"]),
            ],
            attendeesByMeeting: [
                301: ["Sam Ortega", "Jordan Vale", "Avery Quinn"],
                303: ["Avery Quinn", "Jordan Vale", "Sam Ortega"],
                304: ["Jordan Vale", "Sam Ortega"],
                305: ["Avery Quinn", "Sam Ortega"],
                306: ["Sam Ortega", "Jordan Vale"],
                307: ["Sam Ortega", "Jordan Vale"],
                308: ["Avery Quinn", "Jordan Vale"],
                309: ["Avery Quinn", "Jordan Vale"],
            ],
            folderNames: folderNames, folderTree: folderTree)
    }

    private static func weekChosenInput() -> CalendarPageRenderInput {
        var input = periodInput()
        input.segment = .week
        input.chosenBlockID = .event("quillet-10")
        input.opensPane = true
        return input
    }

    private static func weekNextInput() -> CalendarPageRenderInput {
        var input = periodInput()
        input.segment = .week
        return input
    }

    private static func weekPickerInput() -> CalendarPageRenderInput {
        var input = periodInput()
        input.segment = .week
        input.showsPicker = true
        input.monthRecorded = input.recorded
        input.monthEvents = input.events
        return input
    }

    private static func weekNarrowInput() -> CalendarPageRenderInput {
        var input = weekChosenInput()
        input.opensPane = true
        return input
    }

    private static func monthInput() -> CalendarPageRenderInput {
        var input = periodInput()
        input.segment = .month
        return input
    }

    private static func noAccessInput() -> CalendarPageRenderInput {
        CalendarPageRenderInput(
            now: date(10, 13, 35),
            recorded: [
                meeting(101, "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 70, folderID: 4),
                meeting(102, "Halvik launch standup", day: 10, hour: 11, minute: 3, minutes: 24),
            ],
            attendeesByMeeting: [101: ["Avery Quinn", "Jordan Vale"], 102: ["Avery Quinn", "Jordan Vale"]],
            folderNames: folderNames, folderTree: folderTree,
            accessNotice: CalendarAccessNotice(message: "Calendar access is off", action: "Open System Settings"))
    }
}
