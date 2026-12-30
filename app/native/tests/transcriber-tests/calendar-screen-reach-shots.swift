// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Reach Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the new Calendar page in small and wide windows and at large zoom, of today's
// mark, the month page and the rows of the Actions panel.
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarScreenReachShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static func event(_ id: String, _ title: String, _ day: Int, _ hour: Int, _ minutes: Int = 60,
                              days: Int = 0) -> UnifiedCalendarEvent {
        let start = date(day, hour)
        var event = UnifiedCalendarEvent(
            id: id, title: title, startDate: start,
            endDate: days > 0 ? date(day + days) : start.addingTimeInterval(Double(minutes) * 60),
            isAllDay: days > 0, source: .eventKit, calendarID: "home")
        event.canModify = true
        event.calendarColorHex = "#4DB8FF"
        return event
    }

    private static let timed = [
        event("sync", "Quillet weekly sync", 10, 14, 45),
        event("planning", "Product planning for the Telodo release", 7, 11),
        event("training", "Brennix training", 11, 10, 90),
        event("review", "Orvel budget review", 9, 14),
        event("standup", "Halvik standup", 10, 11, 30),
    ]
    private static let allDay = [
        event("sprint", "Sprint 50", 7, 0, days: 5), event("away", "Sam away from the office", 9, 0, days: 1),
    ]

    private static func shot(
        _ name: String, _ state: String, window: Double = 1440, height: Double = 900,
        zoom: TranscriberZoomStep = .percent100, mode: CalendarScreenMode = .week,
        arrange: @escaping (CalendarScreenModel) -> Void = { _ in },
        afterLayout: ((Fixture, NSWindow) -> Void)? = nil
    ) -> Shot {
        var input = CalendarPageRenderInput(now: date(10, 13, 35))
        input.events = timed
        input.monthEvents = timed
        return Shot(
            name: "calendar-screen-reach-\(name)", state: state,
            size: NSSize(width: window - 68 * zoom.factor, height: height), zoom: zoom,
            prepare: { fixture in
                fixture.appState.selectedTab = .calendar
                fixture.appState.calendarPageDay = date(10)
                fixture.appState.usesCalendarScreen = true
            },
            view: { fixture in
                let model = CalendarScreenModel(store: nil)
                model.mode = mode
                arrange(model)
                return AnyView(CalendarScreen(
                    appState: fixture.appState, controller: fixture.controller, model: model)
                    .environment(\.calendarPageNow, input.now)
                    .environment(\.calendarPageRenderInput, input)
                    .environment(\.calendarScreenAllDayEvents, allDay))
            },
            afterLayout: afterLayout)
    }

    private static func pressActions(in window: NSWindow) {
        guard let content = window.contentView else { return }
        NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
        let button = RenderedAccessibilityNode.all(content).first { $0.label == CalendarScreenCopy.actions }
        #expect(button?.press() == true)
    }

    /// Day, week and month on a page of 1372 points and in a window of 520, at both zoom steps.
    private static func sizes() -> [Shot] {
        let modes: [(String, CalendarScreenMode)] = [("day", .day), ("week", .week), ("month", .month)]
        return [TranscriberZoomStep.percent100, .percent150].flatMap { zoom -> [Shot] in
            let percent = zoom == .percent100 ? "100" : "150"
            return modes.flatMap { name, mode -> [Shot] in
                [("1372", 1372 + 68 * Double(zoom.factor), 900.0), ("520", 520, 700)].map { width, window, height in
                    shot("size-\(name)-\(width)-\(percent)", "The \(name) at \(width) points and \(percent) percent",
                         window: window, height: height, zoom: zoom, mode: mode)
                }
            }
        }
    }

    /// Two accounts and the Mac with many calendars and long names, over a week with events.
    private static func manyCalendars() -> Shot {
        typealias Data = CalendarScreenColumnTests
        let names = ["Team", "Product planning for the Telodo release", "Holidays", "Hiring", "Launches",
                     "On call rota of the Halvik platform team", "Birthdays", "Brennix training", "Travel"]
        let calendars = [Data.work, Data.other].flatMap { account in
            names.enumerated().map { Data.calendar("\(account.id)-\($0.offset)", account, $0.element) }
        }
        let mac = (1...6).map {
            AvailableCalendar(id: "mac\($0)", title: "Invented calendar \($0)", sourceTitle: "iCloud",
                              colorHex: "#38B2AC", typeLabel: "CalDAV")
        }
        var shot = shot("many-calendars", "Many calendars with long names")
        shot.prepare = { fixture in
            fixture.appState.selectedTab = .calendar
            fixture.appState.calendarPageDay = date(10)
            fixture.appState.usesCalendarScreen = true
            fixture.appState.calendarAccounts = [Data.work, Data.other]
            fixture.appState.availableEventKitCalendars = mac
            for account in [Data.work, Data.other] {
                fixture.controller.calendarAnswers.setCalendars(
                    calendars.filter { $0.accountID == account.id }, for: account.id)
            }
        }
        return shot
    }

    private static func emptyWeek(_ name: String, _ mode: CalendarScreenMode, window: Double) -> Shot {
        var shot = shot(name, "A week without events", window: window, mode: mode)
        let input = CalendarPageRenderInput(now: date(10, 13, 35))
        shot.view = { fixture in
            let model = CalendarScreenModel(store: nil)
            model.mode = mode
            return AnyView(CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, input.now)
                .environment(\.calendarPageRenderInput, input)
                .environment(\.calendarScreenAllDayEvents, []))
        }
        return shot
    }

    /// A week without its panel while a meeting with a link is about to start, or a later week.
    private static func joinShot(_ name: String, _ state: String, window: Double, day: Int) -> Shot {
        var shot = shot(name, state, window: window, arrange: { $0.hidePanel(remembers: false) })
        var input = CalendarPageRenderInput(now: date(10, 13, 35))
        var soon = UnifiedCalendarEvent(
            id: "soon", title: "Invented release call", startDate: date(day, 13, 45), endDate: date(day, 14, 30),
            isAllDay: false, source: .googleCalendar)
        soon.meetingURL = URL(string: "https://meet.example.com/invented")
        input.events = [soon]
        shot.prepare = { fixture in
            fixture.appState.selectedTab = .calendar
            fixture.appState.calendarPageDay = date(day)
            fixture.appState.usesCalendarScreen = true
        }
        shot.view = { fixture in
            let model = CalendarScreenModel(store: nil)
            model.hidePanel(remembers: false)
            return AnyView(CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, input.now)
                .environment(\.calendarPageRenderInput, input)
                .environment(\.calendarScreenAllDayEvents, []))
        }
        return shot
    }

    static func screens() -> [Shot] {
        sizes() + [
            joinShot("join-1440", "Join in the head of a week without its panel", window: 1440, day: 10),
            joinShot("join-520", "Join in the head at 520 points", window: 520, day: 10),
            joinShot("join-ahead", "Join on a week that lies ahead", window: 1440, day: 17),
            manyCalendars(),
            emptyWeek("empty-week", .week, window: 1440),
            emptyWeek("empty-week-520", .week, window: 520),
        ] + [
            shot("520", "The smallest window", window: 520, height: 600),
            shot("520-150", "The smallest window at 150 percent", window: 780, height: 900, zoom: .percent150),
            shot("760", "A narrow window", window: 760, height: 700),
            shot("1024-column", "The calendar column opened over a folded window", window: 1024, height: 700,
                 arrange: { $0.isColumnOpen = true }),
            shot("2560", "A very wide window", window: 2560, height: 1000),
            shot("week", "The week with today's mark"),
            shot("1920", "A wide window", window: 1920, height: 1000),
            shot("1920-150", "A wide window at 150 percent", window: 1920, height: 1000, zoom: .percent150),
            shot("2560-150", "A very wide window at 150 percent", window: 2560, height: 1200, zoom: .percent150),
            shot("1024-150", "A small window at 150 percent", window: 1024, height: 900, zoom: .percent150),
            shot("week-150", "The week at 150 percent", zoom: .percent150),
            shot("actions", "The Actions panel with an event chosen", window: 1024, height: 900,
                 arrange: { $0.choose(.block(.event(CalendarAnswers.key(timed[0])))) },
                 afterLayout: { _, window in pressActions(in: window) }),
            shot("day-150", "One day at 150 percent", zoom: .percent150, mode: .day),
            shot("month", "The month with today's mark", mode: .month),
            shot("month-150", "The month at 150 percent", zoom: .percent150, mode: .month),
            shot("month-150-1024", "The month in a small window at 150 percent", window: 1024, height: 700,
                 zoom: .percent150, mode: .month),
            shot("picker", "The picker with the keyboard two days on", window: 1024, height: 700,
                 arrange: { model in
                     model.isPickerOpen = true
                     model.pickerDay = date(12)
                 }),
        ]
    }
}
