// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Grid State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the hour grid of the new Calendar page, from an invented week.
import Foundation
import SwiftUI
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarScreenGridStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static func at(_ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static var now: Date { at(10, 13, 35) }

    private static let green = "#33B679", blue = "#039BE5", violet = "#7E57C2"
    private static let amber = "#F6BF26", rose = "#D81B60"

    private static func event(
        _ title: String, _ day: Int, _ hour: Int, _ minute: Int = 0, minutes: Double = 30, colour: String,
        link: Bool = false, response: CalendarEventResponse? = nil
    ) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: "\(title)-\(day)", title: title, startDate: at(day, hour, minute),
            endDate: at(day, hour, minute).addingTimeInterval(minutes * 60), isAllDay: false,
            source: .googleCalendar, calendarID: colour,
            meetingURL: link ? URL(string: "https://meet.example.com/fixture") : nil,
            attendees: ["Sam Ortega", "Jordan Vale"].compactMap {
                CalendarAttendee(identifier: $0, displayName: $0, emailAddress: nil)
            })
        event.calendarColorHex = colour
        event.myResponse = response
        return event
    }

    private static func meeting(
        _ id: Int64, _ title: String, _ day: Int, _ hour: Int, _ minute: Int, minutes: Double,
        eventID: String, notes: String = "", status: MeetingStatus = .completed
    ) -> MeetingRecord {
        MeetingRecord(
            id: id, title: title, startTime: ISO8601DateFormatter().string(from: at(day, hour, minute)),
            durationSeconds: minutes * 60, rawTranscript: "", formattedNotes: notes, wordCount: 0, folderID: 1,
            calendarEventID: eventID, micAudioPath: nil, systemAudioPath: nil, status: status)
    }

    private static var week: [UnifiedCalendarEvent] {
        [
            event("Team sync", 7, 9, 45, colour: blue),
            event("Product planning", 7, 11, minutes: 60, colour: green),
            event("Telodo roadmap", 7, 16, 45, minutes: 45, colour: green),
            event("Brennix onboarding", 8, 10, 30, minutes: 90, colour: blue),
            event("Copy review", 8, 14, 45, colour: green),
            event("Quillet design review", 9, 9, 53, minutes: 45, colour: violet),
            event("Handoff", 9, 12, colour: green),
            event("Orvel budget review", 9, 14, minutes: 60, colour: amber),
            event("Zorvane quarterly planning", 10, 9, 53, minutes: 70, colour: blue),
            event("Halvik standup", 10, 11, 5, colour: green),
            event("Team standup", 10, 13, 30, colour: green, link: true),
            event("Quillet weekly sync", 10, 14, minutes: 45, colour: violet, link: true),
            event("Silparth hiring loop", 10, 16, minutes: 60, colour: rose, link: true),
            event("Telodo check-in", 10, 17, minutes: 45, colour: green, link: true),
            event("Brennix training", 11, 10, minutes: 90, colour: blue),
            event("Demo", 11, 12, 30, colour: green),
            event("Hiring", 11, 13, 30, colour: rose),
            event("Beta release check", 11, 15, colour: green),
        ]
    }

    private static var overlaps: [UnifiedCalendarEvent] {
        week + [
            event("Printer setup", 8, 11, colour: green),
            event("Catch-up with Sam", 11, 17, minutes: 20, colour: violet),
            event("Catch-up with Jordan", 11, 17, 20, minutes: 20, colour: violet),
            event("Catch-up with Avery", 11, 17, 40, minutes: 20, colour: violet),
            event("Design crit", 10, 10, 15, minutes: 75, colour: amber),
            event("Interview prep", 11, 10, minutes: 60, colour: rose),
            event("Pricing review", 9, 14, 45, minutes: 50, colour: rose),
        ]
    }

    private static var recorded: [MeetingRecord] {
        let notes = "## Summary\nThe team kept the March date.\n\n## Action items\n- [ ] Share the budget sheet\n"
            + "- [ ] Book the review room\n"
        return [
            meeting(1, "Brennix onboarding", 8, 10, 30, minutes: 90, eventID: "Brennix onboarding-8"),
            meeting(2, "Zorvane quarterly planning", 10, 9, 53, minutes: 70,
                    eventID: "Zorvane quarterly planning-10", notes: notes),
            meeting(3, "Team standup", 10, 13, 30, minutes: 0, eventID: "Team standup-10", status: .recording),
        ]
    }

    private static func input(_ events: [UnifiedCalendarEvent], recorded: [MeetingRecord]) -> CalendarPageRenderInput {
        CalendarPageRenderInput(
            now: now, recorded: recorded, events: events,
            folderNames: [1: "Zorvane"], folderTree: [(id: 1, parentID: nil)], joinDefault: .joinAndRecord)
    }

    /// The page in the full window, which opens on the week.
    private static func window(_ name: String, _ state: String, events: [UnifiedCalendarEvent],
                               recorded: [MeetingRecord] = []) -> Shot {
        Shot(name: name, state: state, size: NSSize(width: 1440, height: 900),
             prepare: { fixture in
                 CalendarShotCalendars.seed(fixture)
                 fixture.appState.selectedTab = .calendar
                 fixture.appState.calendarPageDay = Calendar.current.startOfDay(for: now)
             },
             view: { fixture in
                 AnyView(fixture.dashboard
                     .environment(\.calendarPageNow, now)
                     .environment(\.calendarPageRenderInput, input(events, recorded: recorded)))
             })
    }

    /// The page without the side nav, so a picture can hold a view, a choice or a search.
    private static func page(
        _ name: String, _ state: String, events: [UnifiedCalendarEvent], recorded: [MeetingRecord] = [],
        arrange: @escaping @MainActor (CalendarScreenModel) -> Void
    ) -> Shot {
        Shot(name: name, state: state, size: NSSize(width: 1372, height: 900),
             prepare: { fixture in
                 CalendarShotCalendars.seed(fixture)
                 fixture.appState.calendarPageDay = Calendar.current.startOfDay(for: now)
             },
             view: { fixture in
                 let model = CalendarScreenModel(store: nil)
                 arrange(model)
                 return AnyView(CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                     .environment(\.calendarPageNow, now)
                     .environment(\.calendarPageRenderInput, input(events, recorded: recorded)))
             })
    }

    static func screens() -> [Shot] {
        [
            window("calendar-grid-week",
                   "A week with past, recorded, live and coming blocks and the line of the present time",
                   events: week, recorded: recorded),
            window("calendar-grid-overlap", "Meetings at one time share a column or lie over one another",
                   events: overlaps, recorded: recorded),
            window("calendar-grid-empty", "An empty week: the hours and the line of the present time", events: []),
            page("calendar-grid-day", "One day with tasks, folder, summary, the live block and Join on coming blocks",
                 events: week, recorded: recorded) { $0.mode = .day },
            page("calendar-grid-day-empty", "An empty day says so", events: []) { $0.mode = .day },
            page("calendar-grid-states",
                 "A chosen block, a declined and an unanswered invitation, a proposed block and a search",
                 events: week + [
                    event("Declined offsite", 11, 16, minutes: 60, colour: amber, response: .declined),
                    event("Open invitation", 12, 10, minutes: 60, colour: violet, response: .needsAction),
                 ], recorded: recorded) { model in
                    model.choose(.block(.meeting(2)))
                    model.pending = [CalendarEditProposal(
                        kind: .create, new: CalendarEditSlot(start: at(12, 13), end: at(12, 14)))]
                },
            page("calendar-grid-search", "A search marks the blocks it finds by dimming the others",
                 events: week, recorded: recorded) { $0.searchText = "quillet" },
        ]
    }
}
