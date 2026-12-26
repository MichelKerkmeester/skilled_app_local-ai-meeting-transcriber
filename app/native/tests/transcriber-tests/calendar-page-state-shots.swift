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
            shot("today-1", "Day, today: the hours with the prepare list beside them", day: 10, nowHour: 13, nowMinute: 35, input: todayInput()),
            shot("today-4", "Another day, 9 December: what it left open, Today leads back", day: 9, nowHour: 13, nowMinute: 35, input: yesterdayInput()),
            shot("today-5", "The date title pressed: jump to any date, the picker over the day", day: 10, nowHour: 13, nowMinute: 35, input: pickerInput()),
            shot("calendar-empty-day", "A day with nothing on it: the hours and the empty line", day: 16, nowHour: 13, nowMinute: 35, input: CalendarPageRenderInput(now: date(16, 13, 35))),
            shot("calendar-no-access", "No calendar access: the recorded meetings still show under the access row", day: 10, nowHour: 13, nowMinute: 35, input: noAccessInput()),
            shot("today-2", "Week 50: the chosen meeting has its summary at the right", day: 10, nowHour: 13, nowMinute: 35, input: weekChosenInput()),
            shot("today-3", "Month December: the chosen day opens a list at the right", day: 10, nowHour: 13, nowMinute: 35, input: monthInput()),
            shot("calendar-week-next", "Week with the next meeting to come chosen and its join in the pane", day: 10, nowHour: 13, nowMinute: 35, input: weekNextInput()),
            shot("calendar-week-picker", "The date title pressed over the week: jump to any date", day: 10, nowHour: 13, nowMinute: 35, input: weekPickerInput()),
            shot("calendar-week-narrow", "The smallest window in the week: the pane opens over the grid", day: 10, nowHour: 13, nowMinute: 35, input: weekNarrowInput(), size: NSSize(width: 520, height: 600)),
            shot("calendar-month-counts", "The smallest window in the month: a count on every day", day: 10, nowHour: 13, nowMinute: 35, input: monthInput(), size: NSSize(width: 520, height: 600)),
            shot("calendar-narrow", "The smallest window: the cards first and the hours under them", day: 10, nowHour: 13, nowMinute: 35, input: todayInput(), size: NSSize(width: 520, height: 600)),
            Shot(name: "calendar-zoom-200", state: "The day at 200 percent: the cards first in one scroll",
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
        notes: String = "", occurrence: CalendarOccurrenceReference? = nil
    ) -> MeetingRecord {
        MeetingRecord(
            id: id, title: title, startTime: iso(date(day, hour, minute)), durationSeconds: minutes * 60,
            rawTranscript: "", formattedNotes: notes, wordCount: 0, folderID: nil,
            calendarEventID: occurrence?.eventID, calendarOccurrence: occurrence, micAudioPath: nil,
            systemAudioPath: nil, status: .completed)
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

    private static func todayInput() -> CalendarPageRenderInput {
        CalendarPageRenderInput(
            now: date(10, 13, 35),
            recorded: [
                meeting(101, "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 25),
                meeting(102, "Halvik launch standup", day: 10, hour: 11, minute: 3, minutes: 24),
            ],
            seriesMeetings: [
                meeting(111, "Quillet weekly sync", day: 3, hour: 14, minutes: 30, notes: quilletNotes, occurrence: occurrence("quillet-weekly", "quillet-3")),
                meeting(112, "Silparth hiring loop", day: 3, hour: 16, minutes: 45,
                        notes: "## Summary\nTwo people made it to round two.\n\n## Action items\n- [ ] Agree on the questions for round two\n",
                        occurrence: occurrence("silparth-loop", "silparth-3")),
                meeting(113, "Telodo roadmap sync", day: 3, hour: 17, minutes: 30,
                        notes: "## Summary\nSearch comes before sharing.\n\n## Action items\n- [ ] Ask for the export numbers\n",
                        occurrence: occurrence("telodo-roadmap", "telodo-3")),
            ],
            events: [
                event("quillet-10", "Quillet weekly sync", day: 10, hour: 14, minutes: 30, series: "quillet-weekly", attendees: ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
                event("silparth-10", "Silparth hiring loop", day: 10, hour: 16, minutes: 45, series: "silparth-loop", attendees: ["Jordan Vale"]),
                event("telodo-10", "Telodo roadmap sync", day: 10, hour: 17, minutes: 45, series: "telodo-roadmap", attendees: ["Avery Quinn", "Sam Ortega"]),
            ])
    }

    private static func yesterdayInput() -> CalendarPageRenderInput {
        CalendarPageRenderInput(
            now: date(10, 13, 35),
            recorded: [
                meeting(121, "Quillet design review", day: 9, hour: 9, minute: 53, minutes: 30,
                        notes: "## Summary\nWe chose the second layout. Shorten the header by one line.\n\n## Action items\n- [ ] Send the second layout to Jordan {owner=Sam Ortega, due=2026-12-11}\n- [ ] Cut one line from the header {owner=Jordan Vale}\n- [ ] Check the header in a small window {owner=Sam Ortega}\n"),
                meeting(122, "Vantor budget review", day: 9, hour: 14, minutes: 41,
                        notes: "## Summary\nTravel is within budget. Tools move to January.\n"),
            ],
            attendeesByMeeting: [121: ["Sam Ortega", "Jordan Vale"], 122: ["Avery Quinn"]])
    }

    private static func pickerInput() -> CalendarPageRenderInput {
        var input = todayInput()
        input.showsPicker = true
        input.monthRecorded = input.recorded + [
            meeting(198, "Halvik launch standup", day: 1, hour: 11, minutes: 24),
            meeting(199, "Quillet weekly sync", day: 3, hour: 14, minutes: 30),
            meeting(200, "Beta release check", day: 4, hour: 15, minutes: 30),
            meeting(201, "Fen-Karu launch retro", day: 7, hour: 10, minutes: 45),
            meeting(202, "Brennix Labs onboarding", day: 8, hour: 9, minute: 53, minutes: 35),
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

    /// The December of the week and month pictures: nine recorded meetings and twelve to come,
    /// with the series meetings their coming events read their last time from.
    private static func periodInput() -> CalendarPageRenderInput {
        CalendarPageRenderInput(
            now: date(10, 13, 35),
            recorded: [
                meeting(301, "Quillet weekly sync", day: 1, hour: 13, minutes: 30),
                meeting(302, "Silparth hiring loop", day: 3, hour: 11, minutes: 50),
                meeting(303, "Fen-Karu launch retro", day: 4, hour: 15, minute: 15, minutes: 45),
                meeting(304, "Telodo roadmap sync", day: 7, hour: 16, minute: 45, minutes: 40),
                meeting(305, "Brennix Labs onboarding", day: 8, hour: 10, minute: 30, minutes: 35),
                meeting(306, "Quillet design review", day: 9, hour: 9, minute: 53, minutes: 30,
                        notes: "## Summary\nWe chose the second layout. Shorten the header by one line.\n\n## Action items\n- [ ] Send the second layout to Jordan {owner=Sam Ortega, due=2026-12-11}\n- [ ] Cut one line from the header {owner=Jordan Vale}\n- [ ] Check the header in a small window {owner=Sam Ortega}\n"),
                meeting(307, "Vantor budget review", day: 9, hour: 14, minutes: 41,
                        notes: "## Summary\nTravel is within budget. Tools move to January.\n"),
                meeting(308, "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 25),
                meeting(309, "Halvik launch standup", day: 10, hour: 11, minute: 3, minutes: 24),
            ],
            seriesMeetings: [
                meeting(311, "Quillet weekly sync", day: 3, hour: 14, minutes: 30, notes: quilletNotes, occurrence: occurrence("quillet-weekly", "quillet-3")),
                meeting(312, "Silparth hiring loop", day: 3, hour: 16, minutes: 45,
                        notes: "## Summary\nTwo people made it to round two.\n\n## Action items\n- [ ] Agree on the questions for round two\n",
                        occurrence: occurrence("silparth-loop", "silparth-3")),
                meeting(313, "Telodo roadmap sync", day: 3, hour: 17, minutes: 30,
                        notes: "## Summary\nSearch comes before sharing.\n\n## Action items\n- [ ] Ask for the export numbers\n",
                        occurrence: occurrence("telodo-roadmap", "telodo-3")),
            ],
            events: [
                event("quillet-10", "Quillet weekly sync", day: 10, hour: 14, minutes: 30, series: "quillet-weekly", attendees: ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
                event("silparth-10", "Silparth hiring loop", day: 10, hour: 16, minutes: 45, series: "silparth-loop", attendees: ["Jordan Vale"]),
                event("telodo-10", "Telodo roadmap sync", day: 10, hour: 17, minutes: 45, series: "telodo-roadmap", attendees: ["Avery Quinn", "Sam Ortega"]),
                event("brennix-11", "Brennix Labs training", day: 11, hour: 10, minutes: 60, series: "brennix-training", attendees: ["Jordan Vale", "Sam Ortega"]),
                event("beta-11", "Beta release check", day: 11, hour: 15, minutes: 30, series: "beta-check", attendees: ["Avery Quinn", "Jordan Vale"]),
                event("halvik-14", "Halvik launch standup", day: 14, hour: 11, minutes: 30, series: "halvik", attendees: ["Avery Quinn", "Jordan Vale"]),
                event("brennix-15", "Brennix Labs training", day: 15, hour: 10, minutes: 60, series: "brennix-training", attendees: ["Jordan Vale", "Sam Ortega"]),
                event("quillet-15", "Quillet weekly sync", day: 15, hour: 13, minutes: 30, series: "quillet-weekly", attendees: ["Sam Ortega", "Jordan Vale", "Avery Quinn"]),
                event("vantor-17", "Vantor budget review", day: 17, hour: 14, minutes: 45, series: "vantor", attendees: ["Avery Quinn"]),
                event("beta-18", "Beta feedback round", day: 18, hour: 15, minutes: 30, series: "beta-round", attendees: ["Avery Quinn", "Sam Ortega"]),
                event("telodo-21", "Telodo roadmap sync", day: 21, hour: 16, minute: 45, minutes: 40, series: "telodo-roadmap", attendees: ["Avery Quinn", "Sam Ortega"]),
                event("review-22", "Year in review", day: 22, hour: 10, minutes: 45, series: "year-review", attendees: ["Avery Quinn", "Jordan Vale", "Sam Ortega"]),
            ],
            attendeesByMeeting: [
                301: ["Sam Ortega", "Jordan Vale", "Avery Quinn"],
                303: ["Avery Quinn", "Jordan Vale", "Sam Ortega"],
                304: ["Avery Quinn", "Sam Ortega"],
                305: ["Jordan Vale", "Sam Ortega"],
                306: ["Sam Ortega", "Jordan Vale"],
                307: ["Avery Quinn"],
                308: ["Avery Quinn", "Jordan Vale", "Sam Ortega"],
                309: ["Avery Quinn", "Jordan Vale"],
            ],
            playableRecordingPaths: [306: "/fixture/quillet-design-review.wav"])
    }

    private static func weekChosenInput() -> CalendarPageRenderInput {
        var input = periodInput()
        input.segment = .week
        input.chosenBlockID = .meeting(306)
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
                meeting(101, "Zorvane quarterly planning", day: 10, hour: 9, minute: 53, minutes: 25),
                meeting(102, "Halvik launch standup", day: 10, hour: 11, minute: 3, minutes: 24),
            ],
            accessNotice: CalendarAccessNotice(message: "Calendar access is off", action: "Open System Settings"))
    }
}
