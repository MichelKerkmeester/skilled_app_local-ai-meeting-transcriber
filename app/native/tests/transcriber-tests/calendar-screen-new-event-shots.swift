// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen New Event Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the head's New event button: the page wide and narrow with the button, the
// open form, and the form without write access. Every name is invented.
import AppKit
import Foundation
import SwiftUI
@testable import TranscriberApp

@MainActor
enum CalendarScreenNewEventShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static let now = date(10, 13, 35)
    private static let google = CalendarAccount(id: "work", email: "alex@example.com", provider: .google)

    private static func calendar(_ id: String = "team", role: String = "writer") -> CalendarAccountCalendar {
        CalendarAccountCalendar(
            id: id, accountID: google.id, name: "Team", isPrimary: true, colorHex: "#4DB8FF",
            accessRole: role, onlineMeetingProvider: "hangoutsMeet")
    }

    private static func seed(_ fixture: Fixture, consented: Bool = true, role: String = "writer") {
        fixture.controller.calendarAccountStore = CalendarAccountStore(
            defaults: nil, initialAccounts: [google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: consented ? [google.id: true] : [:])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarAnswers.setCalendars([calendar(role: role)], for: google.id)
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = date(10)
        fixture.appState.usesCalendarScreen = true
    }

    private static func page(
        _ name: String, _ state: String, size: (Double, Double) = (1440, 900),
        consented: Bool = true, role: String = "writer", events: [UnifiedCalendarEvent] = [],
        arrange: @escaping (CalendarScreenModel, CalendarScreenCommit) -> Void = { _, _ in }
    ) -> Shot {
        Shot(
            name: "calendar-screen-newevent-\(name)", state: state,
            size: NSSize(width: size.0 - 68, height: size.1),
            prepare: { seed($0, consented: consented, role: role) },
            view: { fixture in
                let model = CalendarScreenModel(store: nil)
                let gate = CalendarScreenCommit(
                    appState: fixture.appState, controller: fixture.controller, model: model, store: nil)
                gate.announce = { _ in }
                arrange(model, gate)
                var input = CalendarPageRenderInput(now: now)
                input.events = events
                return AnyView(CalendarScreen(
                    appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                    .environment(\.calendarPageNow, now)
                    .environment(\.calendarPageRenderInput, input))
            })
    }

    /// An event of today with a video link, starting in ten minutes, so the head offers Join.
    private static var joinable: UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: "join", title: "Quillet weekly sync", startDate: date(10, 13, 45), endDate: date(10, 14, 30),
            isAllDay: false, source: .googleCalendar, calendarID: "team")
        event.meetingURL = URL(string: "https://meet.example.com/quillet")
        event.canModify = true
        return event
    }

    static func screens() -> [Shot] {
        [
            page("wide", "The new Calendar page wide, with the New event button in the head"),
            page("narrow", "The new Calendar page narrow: the New event button keeps its word while it fits",
                 size: (900, 700)),
            page("join", "The head beside a Join button: New event keeps its word next to it",
                 size: (1024, 900), events: [joinable]),
            page("form", "The New event form open in the panel") { model, _ in
                model.choose(.draft(CalendarScreenDraft(
                    slot: CalendarEditSlot(start: date(10, 15), end: date(10, 15, 45)))))
            },
            page("no-write", "The New event form without write access: the panel says what is needed",
                 consented: false) { model, _ in
                model.choose(.draft(CalendarScreenDraft(
                    slot: CalendarEditSlot(start: date(10, 15), end: date(10, 15, 45)))))
            },
        ]
    }
}
