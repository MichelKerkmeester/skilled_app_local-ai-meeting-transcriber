// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Strip And Month Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The month and the all day strip of the new Calendar page, from an invented month. The page is
// drawn without the side nav, so a shot's width is the window less the rail.
import Foundation
import SwiftUI
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarScreenStripMonthShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static let blue = "#56C2FF", green = "#59D499", amber = "#FFC531", violet = "#A48BFF"
    private static let rose = "#FF79C6", gray = "#6A6B6C", teal = "#34B7A7"

    private static func timed(_ day: Int, _ hour: Int, _ minute: Int, _ title: String, _ color: String)
        -> UnifiedCalendarEvent {
        let start = date(day, hour, minute)
        return UnifiedCalendarEvent(
            id: "\(day)-\(title)", title: title, startDate: start, endDate: start.addingTimeInterval(2_700),
            isAllDay: false, source: .googleCalendar, calendarColorHex: color)
    }

    private static func bar(_ title: String, _ first: Int, _ last: Int, _ color: String) -> UnifiedCalendarEvent {
        UnifiedCalendarEvent(
            id: title, title: title, startDate: date(first), endDate: date(last + 1), isAllDay: true,
            source: .googleCalendar, calendarColorHex: color)
    }

    private static let timedEvents = [
        timed(1, 10, 0, "Hiring plan", rose), timed(3, 11, 0, "Silparth sync", rose),
        timed(4, 15, 15, "Fen-Karu review", blue), timed(7, 9, 40, "Team sync", blue),
        timed(7, 11, 0, "Product planning", green), timed(7, 16, 45, "Telodo rollout", green),
        timed(8, 10, 30, "Brennix onboarding", blue), timed(8, 14, 45, "Copy review", green),
        timed(9, 9, 53, "Quillet design", violet), timed(9, 12, 0, "Handoff", green),
        timed(9, 14, 0, "Orvel budget", amber), timed(10, 9, 53, "Zorvane quarterly", blue),
        timed(10, 11, 5, "Halvik standup", green), timed(10, 13, 30, "Team standup", blue),
        timed(10, 14, 0, "Quillet weekly sync", violet), timed(10, 16, 0, "Silparth hiring loop", rose),
        timed(10, 17, 0, "Telodo check-in", green), timed(11, 10, 0, "Brennix training", blue),
        timed(11, 12, 30, "Demo", green), timed(11, 13, 30, "Hiring", rose),
        timed(11, 15, 0, "Beta release check", green), timed(14, 10, 0, "Sprint review", blue),
        timed(15, 14, 0, "Quillet design", violet), timed(17, 9, 0, "Orvel check", amber),
        timed(22, 11, 0, "Year wrap up", green),
    ]

    private static let monthBars = [
        bar("Sprint 50", 7, 11, blue), bar("Release freeze", 10, 11, amber), bar("Offsite", 14, 16, green),
        bar("Winter break", 21, 27, gray),
    ]

    /// Eight rows on one week, so the strip scrolls.
    private static let weekBars = [
        bar("Sprint 50", 7, 11, blue), bar("Offsite planning", 7, 8, green), bar("Sam away", 9, 9, green),
        bar("Release freeze", 10, 11, amber), bar("Jordan on leave", 7, 15, rose),
        bar("Invoices due", 8, 8, teal), bar("Avery birthday", 10, 10, gray), bar("Beta window", 11, 14, violet),
        bar("Hiring week", 9, 11, rose), bar("Design days", 9, 10, violet), bar("Audit", 10, 11, amber),
        bar("Move", 10, 10, teal),
    ]

    static func screens() -> [Shot] {
        [
            shot("calendar-screen-month", "The month with bars and lines", mode: .month,
                 bars: monthBars),
            shot("calendar-screen-strip", "The all day strip over a week, past five rows", mode: .week,
                 bars: weekBars),
            shot("calendar-screen-strip-few", "The all day strip with two rows", mode: .week,
                 bars: [monthBars[0], weekBars[2], weekBars[3]]),
        ]
    }

    private static func shot(
        _ name: String, _ state: String, mode: CalendarScreenMode, bars: [UnifiedCalendarEvent]
    ) -> Shot {
        let now = date(10, 13, 35)
        return Shot(
            name: name, state: state, size: NSSize(width: 1372, height: 900),
            prepare: { fixture in
                fixture.appState.calendarPageDay = date(10)
            },
            view: { fixture in
                let model = CalendarScreenModel(store: nil)
                model.mode = mode
                return AnyView(
                    CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                        .environment(\.calendarPageNow, now)
                        .environment(\.calendarPageRenderInput,
                                     CalendarPageRenderInput(now: now, events: timedEvents))
                        .environment(\.calendarScreenAllDayEvents, bars))
            })
    }
}
