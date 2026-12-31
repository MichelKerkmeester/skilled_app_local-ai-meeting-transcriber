// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Visibility Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Pictures of the page's own calendar choices: the column with calendars of four kinds and
// hidden ones, the week with the switch for events without a meeting off and on, an event
// without a meeting chosen, and both at 150 percent and in a narrow window. Everything is
// invented; no picture reads this Mac's real calendars.
import AppKit
import Foundation
import SwiftUI
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarScreenVisibilityShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static let now = date(10, 13, 35)

    // MARK: Invented calendars of four kinds

    private static let google = CalendarAccount(
        id: "google:alex@example.com", email: "alex@example.com", provider: .google)
    private static let microsoft = CalendarAccount(
        id: "ms:alex@quillet.example", email: "alex@quillet.example", provider: .microsoft)

    private static func accountCalendar(
        _ id: String, _ account: CalendarAccount, _ name: String, color: String, role: String = "owner"
    ) -> CalendarAccountCalendar {
        CalendarAccountCalendar(
            id: id, accountID: account.id, name: name, isPrimary: id == "g-work",
            colorHex: color, accessRole: role, onlineMeetingProvider: nil)
    }

    /// Google and Microsoft calendars, and the Mac's iCloud, Exchange, subscribed and birthday
    /// calendars: four kinds beside the accounts.
    private static let calendars = [
        accountCalendar("g-work", google, "Work", color: "#56C2FF"),
        accountCalendar("g-team", google, "Team", color: "#59D499"),
        accountCalendar("m-calendar", microsoft, "Calendar", color: "#A48BFF"),
    ]

    private static let macCalendars = [
        AvailableCalendar(id: "mac-home", title: "Home", sourceTitle: "iCloud",
                          colorHex: "#38B2AC", typeLabel: "CalDAV"),
        AvailableCalendar(id: "mac-desk", title: "Desk", sourceTitle: "Exchange",
                          colorHex: "#FFC533", typeLabel: "Exchange"),
        AvailableCalendar(id: "mac-holidays", title: "Holidays", sourceTitle: "iCloud",
                          colorHex: "#8E8E93", typeLabel: "Subscription"),
        AvailableCalendar(id: "mac-birthdays", title: "Birthdays", sourceTitle: "iCloud",
                          colorHex: "#FF2D55", typeLabel: "Birthday"),
    ]

    /// Off in Settings: Team and Birthdays. Hidden by the eye here: the Microsoft calendar.
    /// Team is off in Settings and shown on this page by its eye, so its events show here only.
    private static let disabled = ["g-team", "mac-birthdays"]
    private static let eyeHidden = ["m-calendar"]
    private static let shownDespiteSettings = ["g-team"]

    private static func seed(_ fixture: Fixture) {
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = date(10)
        fixture.appState.usesCalendarScreen = true
        fixture.appState.calendarAccounts = [google, microsoft]
        fixture.appState.availableEventKitCalendars = macCalendars
        // Through the controller, so a later publish of the config keeps the choice.
        fixture.controller.updateConfig { $0.disabledCalendarIDs = disabled }
        for account in [google, microsoft] {
            fixture.controller.calendarAnswers.setCalendars(
                calendars.filter { $0.accountID == account.id }, for: account.id)
        }
    }

    // MARK: Invented events

    /// The name of each invented calendar, so an event carries its calendar as the app reads it.
    private static let calendarNames = [
        "g-work": "Work", "g-team": "Team", "m-calendar": "Calendar",
        "mac-home": "Home", "mac-desk": "Desk", "mac-holidays": "Holidays", "mac-birthdays": "Birthdays",
    ]

    private static func event(
        _ id: String, _ title: String, _ day: Int, _ hour: Int, _ minutes: Int = 60,
        calendarID: String, color: String, link: String? = nil, days: Int = 0
    ) -> UnifiedCalendarEvent {
        let start = date(day, hour)
        var event = UnifiedCalendarEvent(
            id: id, title: title, startDate: start,
            endDate: days > 0 ? date(day + days) : start.addingTimeInterval(Double(minutes) * 60),
            isAllDay: days > 0, source: .eventKit, calendarID: calendarID,
            meetingURL: link.flatMap(URL.init(string:)))
        event.canModify = true
        event.calendarName = calendarNames[calendarID]
        event.calendarColorHex = color
        return event
    }

    /// Meetings with a link. The review stands on the eye-hidden calendar and never shows.
    private static let linked = [
        event("sync", "Quillet weekly sync", 10, 14, 45, calendarID: "g-work", color: "#56C2FF",
              link: "https://meet.google.com/invented-join"),
        event("standup", "Halvik standup", 10, 11, 30, calendarID: "mac-home", color: "#38B2AC",
              link: "https://zoom.us/j/invented"),
        event("review", "Orvel budget review", 9, 14, calendarID: "m-calendar", color: "#A48BFF",
              link: "https://teams.microsoft.com/l/meetup-join/invented"),
    ]

    /// Timed events without a meeting link, on calendars that show. The dentist stands on Team,
    /// which is off in Settings and shown on this page by its eye.
    private static let plain = [
        event("focus", "Focus time", 10, 15, 90, calendarID: "g-work", color: "#56C2FF"),
        event("dentist", "Dentist appointment", 11, 9, calendarID: "g-team", color: "#59D499"),
        event("errand", "Pick up the printer", 12, 12, calendarID: "mac-desk", color: "#FFC533"),
    ]

    private static let allDay = [
        event("sprint", "Sprint 50", 7, 0, calendarID: "mac-home", color: "#38B2AC", days: 5),
        event("holiday", "Invented holiday", 11, 0, calendarID: "mac-holidays", color: "#8E8E93", days: 2),
        // An all day event of a calendar only this page shows: it stands with the switch off too.
        event("offsite", "Team offsite", 12, 0, calendarID: "g-team", color: "#59D499", days: 2),
    ]

    private static func plainKeys(_ events: [UnifiedCalendarEvent]) -> Set<String> {
        Set(events.flatMap { [CalendarAnswers.key($0), $0.id] })
    }

    // MARK: The column

    private static func column(_ fixture: Fixture, hiddenEventCount: Int) -> some View {
        let model = CalendarScreenModel(store: nil)
        for id in eyeHidden { model.setCalendar(id, shownOnPage: false, settingsOn: true) }
        for id in shownDespiteSettings { model.setCalendar(id, shownOnPage: true, settingsOn: false) }
        let context = CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model,
            gate: CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model),
            span: CalendarScreenSpan.make(mode: .week, anchor: date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(
                hiddenEventCount: hiddenEventCount, recordedLanded: true, eventsLanded: true),
            now: now)
        return CalendarScreenColumnView(context: context, store: nil)
            .environment(\.calendarPageRenderInput, CalendarPageRenderInput(now: now))
            .frame(width: rem(CalendarScreenLayout.columnWidth), height: rem(760))
            .background(TranscriberTheme.backgroundRaised)
    }

    // MARK: The page

    private static func page(
        _ fixture: Fixture, switchOn: Bool, chosenPlain: Bool = false, hiddenEventCount: Int = 0,
        mode: CalendarScreenMode = .week
    ) -> AnyView {
        var input = CalendarPageRenderInput(now: now)
        input.events = switchOn ? linked + plain : linked
        input.plainEventKeys = switchOn ? plainKeys(plain) : []
        input.hiddenEventCount = hiddenEventCount
        input.monthEvents = input.events
        let model = CalendarScreenModel(store: nil)
        model.mode = mode
        for id in eyeHidden { model.setCalendar(id, shownOnPage: false, settingsOn: true) }
        for id in shownDespiteSettings { model.setCalendar(id, shownOnPage: true, settingsOn: false) }
        if switchOn { model.setEventsWithoutMeeting(true) }
        if chosenPlain, let first = plain.first {
            model.choose(.block(.event(CalendarAnswers.key(first))))
        }
        return AnyView(CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
            .environment(\.calendarPageNow, now)
            .environment(\.calendarPageRenderInput, input)
            .environment(\.calendarScreenAllDayEvents, allDay))
    }

    static func screens() -> [Shot] {
        [
            Shot(name: "calendar-screen-every-calendar-column",
                 state: "The column with calendars of four kinds: account, iCloud, Exchange, subscribed and birthday calendars, one off in Settings and hidden, one off in Settings but shown here by its eye, one hidden by the eye, and the switch Other events last under the list, whose help and spoken name say Events without a meeting",
                 size: NSSize(width: 240, height: 760),
                 prepare: { seed($0) },
                 view: { fixture in AnyView(column(fixture, hiddenEventCount: 3)) }),
            Shot(name: "calendar-screen-events-without-meeting-off",
                 state: "The week with the switch off: only meetings with a link show, the all day event of a calendar only this page shows stands in the strip, and the column's switch row says quietly how many events it holds back, as in 3 events hidden",
                 size: NSSize(width: 1440 - 68, height: 900),
                 prepare: { seed($0) },
                 view: { fixture in page(fixture, switchOn: false, hiddenEventCount: 3) }),
            Shot(name: "calendar-screen-events-without-meeting-on",
                 state: "The week with the switch on: timed events without a meeting show too, a step quieter than meetings in their own calendar's colour, among them one on a calendar off in Settings but shown on this page",
                 size: NSSize(width: 1440 - 68, height: 900),
                 prepare: { seed($0) },
                 view: { fixture in page(fixture, switchOn: true) }),
            Shot(name: "calendar-screen-event-without-meeting-chosen",
                 state: "An event without a meeting chosen: its panel has no Join button and no Add to meetings as the main action, and it names its calendar with colour and name as every other event does",
                 size: NSSize(width: 1440 - 68, height: 900),
                 prepare: { seed($0) },
                 view: { fixture in page(fixture, switchOn: true, chosenPlain: true) }),
            Shot(name: "calendar-screen-month-plain-events",
                 state: "The month with the switch on: timed events without a meeting stand in their days a step quieter than meetings, in their own calendar's colour",
                 size: NSSize(width: 1440 - 68, height: 900),
                 prepare: { seed($0) },
                 view: { fixture in page(fixture, switchOn: true, mode: .month) }),
            Shot(name: "calendar-screen-events-without-meeting-150",
                 state: "The week with the switch on at 150 percent, the switch row's words Other events on one line",
                 size: NSSize(width: 1920 - 68 * 1.5, height: 1000), zoom: .percent150,
                 prepare: { seed($0) },
                 view: { fixture in page(fixture, switchOn: true) }),
            Shot(name: "calendar-screen-events-without-meeting-narrow",
                 state: "A narrow window with the switch on and the column opened over the grid, its switch row last under the list",
                 size: NSSize(width: 520 - 68, height: 780),
                 prepare: { seed($0) },
                 view: { fixture in page(fixture, switchOn: true) },
                 afterLayout: { _, window in pressRendered(CalendarScreenCopy.showColumn, in: window) }),
        ]
    }
}
