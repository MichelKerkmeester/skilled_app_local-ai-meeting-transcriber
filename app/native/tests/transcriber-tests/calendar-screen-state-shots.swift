// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The picture of the new Calendar page's frame in the full window, from an invented day. A run
// names the other sizes and zooms as terms after the name.
import Foundation
import SwiftUI
@testable import TranscriberApp

@MainActor
enum CalendarScreenStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] {
        let now = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 13, minute: 35))!
        return [
            Shot(name: "calendar-screen-frame",
                 state: "The new Calendar page's frame: the side nav rail, the column, the head row and the panel, all empty",
                 size: NSSize(width: 1440, height: 900),
                 prepare: { fixture in
                     fixture.appState.selectedTab = .calendar
                     fixture.appState.calendarPageDay = Calendar.current.startOfDay(for: now)
                     fixture.appState.usesCalendarScreen = true
                 },
                 view: { fixture in
                     AnyView(fixture.dashboard
                         .environment(\.calendarPageNow, now)
                         .environment(\.calendarPageRenderInput, CalendarPageRenderInput(now: now)))
                 }),
        ]
    }
}
