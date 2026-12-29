// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Column Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Pictures of the calendar column from invented accounts and calendars: the whole page, the
// column's states side by side and the two things a narrow window opens.
import AppKit
import Foundation
import SwiftUI
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarScreenColumnShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot
    private typealias Data = CalendarScreenColumnTests

    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static let now = date(10, 13, 35)

    private static func event(_ id: String, day: Int) -> UnifiedCalendarEvent {
        UnifiedCalendarEvent(id: id, title: "Quillet weekly sync", startDate: date(day, 14), endDate: date(day, 15),
                             isAllDay: false, source: .googleCalendar)
    }

    private static func meeting(_ id: Int64, day: Int) -> MeetingRecord {
        MeetingRecord(
            id: id, title: "Halvik standup", startTime: ISO8601DateFormatter().string(from: date(day, 10)),
            durationSeconds: 1500, rawTranscript: "", formattedNotes: "", wordCount: 0, folderID: nil,
            calendarEventID: nil, calendarOccurrence: nil, micAudioPath: nil, systemAudioPath: nil,
            status: .completed)
    }

    private static var input: CalendarPageRenderInput {
        var input = CalendarPageRenderInput(now: now)
        input.monthRecorded = [1, 4, 7, 8, 9].enumerated().map { meeting(Int64(900 + $0.offset), day: $0.element) }
        input.monthEvents = [11, 14, 15, 17].map { event("coming-\($0)", day: $0) }
        return input
    }

    private static let launches = Data.calendar("launches", Data.other, "Launches", color: "FFC533")

    private static func seed(_ fixture: Fixture, accounts: [CalendarAccount] = [Data.work, Data.other],
                             calendars: [CalendarAccountCalendar], mac: [AvailableCalendar] = [Data.home]) {
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = date(10)
        fixture.appState.usesCalendarScreen = true
        fixture.appState.calendarAccounts = accounts
        fixture.appState.availableEventKitCalendars = mac
        for account in accounts {
            fixture.controller.calendarAnswers.setCalendars(
                calendars.filter { $0.accountID == account.id }, for: account.id)
        }
    }

    private static func page(_ fixture: Fixture) -> AnyView {
        AnyView(fixture.dashboard
            .environment(\.calendarPageNow, now)
            .environment(\.calendarPageRenderInput, input))
    }

    private static func press(_ label: String, in window: NSWindow) {
        guard let content = window.contentView else { return }
        NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
        _ = RenderedAccessibilityNode.all(content).first { $0.label == label }?.press()
    }

    private static func column(
        _ fixture: Fixture, hidden: [String] = [], search: String = "", failures: [String] = []
    ) -> some View {
        let model = CalendarScreenModel(store: nil)
        for id in hidden { model.setCalendar(id, hidden: true) }
        model.searchText = search
        var data = CalendarScreenData(recordedLanded: true, eventsLanded: true)
        data.inputs.failures = failures
        let context = CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model,
            gate: CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model),
            span: CalendarScreenSpan.make(mode: .week, anchor: date(10), gridWidth: 900, calendar: .current),
            data: data, now: now)
        return CalendarScreenColumnView(context: context, store: nil)
            .environment(\.calendarPageRenderInput, input)
            .frame(width: rem(CalendarScreenLayout.columnWidth), height: rem(720))
            .background(TranscriberTheme.backgroundRaised)
    }

    static func screens() -> [Shot] {
        let drawn = Data.calendars + [launches]
        let long = [Data.calendar("long", Data.work, "Quillet and Halvik joint launch planning", primary: true)]
        return [
            Shot(name: "calendar-screen-column",
                 state: "The new Calendar page with its column: search, new event, the month and the calendars",
                 size: NSSize(width: 1440, height: 900),
                 prepare: { seed($0, calendars: drawn) },
                 view: { page($0) }),
            Shot(name: "calendar-screen-column-states",
                 state: "The column twice: a hidden calendar, and a search of the shown events",
                 size: NSSize(width: 500, height: 720),
                 prepare: { seed($0, calendars: drawn) },
                 view: { fixture in
                     AnyView(HStack(alignment: .top, spacing: rem(12)) {
                         column(fixture, hidden: ["launches"])
                         column(fixture, search: "Quillet")
                     })
                 }),
            Shot(name: "calendar-screen-column-refused",
                 state: "A long calendar name and an account whose calendar list was refused",
                 size: NSSize(width: 240, height: 720),
                 prepare: { seed($0, calendars: long, mac: []) },
                 view: { fixture in
                     AnyView(column(fixture, failures: ["alex@quillet.example: Google Calendar is not signed in."]))
                 }),
            Shot(name: "calendar-screen-column-empty",
                 state: "The column with no account and no calendar of the Mac",
                 size: NSSize(width: 240, height: 720),
                 prepare: { seed($0, accounts: [], calendars: [], mac: []) },
                 view: { AnyView(column($0)) }),
            Shot(name: "calendar-screen-column-open",
                 state: "A narrow window with the column opened over the grid",
                 size: NSSize(width: 1024, height: 700),
                 prepare: { seed($0, calendars: drawn) },
                 view: { page($0) },
                 afterLayout: { _, window in press(CalendarScreenCopy.showColumn, in: window) }),
            Shot(name: "calendar-screen-column-picker",
                 state: "A narrow window with the month picker the title opens",
                 size: NSSize(width: 1024, height: 700),
                 prepare: { seed($0, calendars: drawn) },
                 view: { page($0) },
                 afterLayout: { _, window in
                     press(CalendarCopy.Page.chooseADay + ", December 2026", in: window)
                 }),
        ]
    }
}
