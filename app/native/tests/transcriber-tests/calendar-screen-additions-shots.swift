// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Additions Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the five additions to the Calendar page: Add to meetings at the panel foot,
// the trash in the form foot, the standing all day row and its free cell, the zone word and its
// menu, and the Google event type row and its menu. Each stands at rest and open where it has
// an open state, at 240 points of panel width and at 150 percent. Every account and event is
// invented.
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarScreenAdditionsShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2027, month: 1, day: day, hour: hour, minute: minute))!
    }

    private static let now = date(11, 9)
    private static let google = CalendarAccount(id: "work", email: "alex@example.com", provider: .google)

    private static func calendar(_ id: String, name: String, hex: String, primary: Bool = false) -> CalendarAccountCalendar {
        CalendarAccountCalendar(
            id: id, accountID: google.id, name: name, isPrimary: primary, colorHex: hex,
            accessRole: "writer", onlineMeetingProvider: "hangoutsMeet")
    }

    private static let team = calendar("team", name: "Team", hex: "#4DB8FF", primary: true)
    private static let green = calendar("green", name: "Green", hex: "#33B679")

    private static func seed(_ fixture: Fixture) {
        fixture.controller.calendarAccountStore = CalendarAccountStore(
            defaults: nil, initialAccounts: [google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [google.id: true])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarAnswers.setCalendars([team, green], for: google.id)
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = date(11)
    }

    private static func event(_ id: String, _ title: String, _ start: Date, _ end: Date,
                              calendarID: String, hex: String, allDay: Bool = false) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: id, title: title, startDate: start, endDate: end,
            isAllDay: allDay, source: .googleCalendar, calendarID: calendarID)
        event.calendarColorHex = hex
        event.accountID = google.id
        event.canModify = true
        return event
    }

    private static let plain = event("evt1", "Sample review", date(11, 10), date(11, 10, 30),
                                     calendarID: "team", hex: "#4DB8FF")
    private static let later = event("evt2", "Quillet sync", date(11, 14), date(11, 15),
                                     calendarID: "green", hex: "#33B679")

    private static func page(
        _ name: String, _ state: String, size: (Double, Double) = (1440, 900),
        zoom: TranscriberZoomStep? = nil,
        arrange: @escaping (CalendarScreenModel, CalendarScreenCommit) -> Void = { _, _ in },
        afterLayout: ((Fixture, NSWindow) -> Void)? = nil
    ) -> Shot {
        Shot(
            name: "calendar-screen-add-\(name)", state: state,
            size: NSSize(width: size.0 - 68, height: size.1),
            zoom: zoom,
            prepare: { seed($0) },
            view: { fixture in
                let model = CalendarScreenModel(store: nil)
                let gate = CalendarScreenCommit(
                    appState: fixture.appState, controller: fixture.controller, model: model, store: nil)
                gate.announce = { _ in }
                arrange(model, gate)
                var input = CalendarPageRenderInput(now: now)
                input.events = [plain, later]
                input.plainEventKeys = CalendarScreenEventRules.plainEventKeys(events: [plain, later], namedKeys: [])
                return AnyView(CalendarScreen(
                    appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                    .environment(\.calendarPageNow, now)
                    .environment(\.calendarPageRenderInput, input))
            },
            afterLayout: afterLayout)
    }

    private static func newDraft(target: CalendarEventWriteTarget? = nil) -> CalendarScreenDraft {
        var draft = CalendarScreenDraft(
            slot: CalendarEditSlot(start: date(11, 16), end: date(11, 16, 30)))
        draft.event.title = "Lantern planning"
        draft.target = target
        return draft
    }

    private static let teamTarget = CalendarEventWriteTarget(account: google, calendar: team)
    private static let greenTarget = CalendarEventWriteTarget(account: google, calendar: green)

    static func screens() -> [Shot] {
        [
            // 1. Add to meetings quiet at the panel foot of an event without a meeting.
            page("meetings",
                 "Add to meetings quiet at the foot of the panel of an event no meeting stands behind") { model, _ in
                model.choose(.block(.event(CalendarAnswers.key(plain))))
            },
            page("meetings-240",
                 "At 240 points the panel foot keeps Add to meetings beside its icons", size: (308, 900)) { model, _ in
                model.choose(.block(.event(CalendarAnswers.key(plain))))
            },
            page("meetings-150",
                 "At 150 percent the panel foot keeps Add to meetings readable", zoom: .percent150) { model, _ in
                model.choose(.block(.event(CalendarAnswers.key(plain))))
            },

            // 2. Trash in the open form of a stored event, and the question it asks.
            page("trash",
                 "A quiet trash at the leading edge of the foot of a stored event's form") { model, _ in
                model.choose(.draft(CalendarScreenFormModel.editing(plain, folderID: nil)))
            },
            page("trash-open",
                 "The trash sends the same delete question the panel foot sends") { model, gate in
                model.choose(.draft(CalendarScreenFormModel.editing(plain, folderID: nil)))
                gate.submit(CalendarEditProposal(
                    kind: .delete, event: plain,
                    old: CalendarEditSlot(start: plain.startDate, end: plain.endDate, isAllDay: plain.isAllDay)))
            },
            page("trash-240",
                 "At 240 points the form foot keeps the trash beside Cancel", size: (308, 900)) { model, _ in
                model.choose(.draft(CalendarScreenFormModel.editing(plain, folderID: nil)))
            },
            page("trash-150",
                 "At 150 percent the form foot keeps the trash beside Cancel", zoom: .percent150) { model, _ in
                model.choose(.draft(CalendarScreenFormModel.editing(plain, folderID: nil)))
            },

            // 3. The all day row always stands, and its free cell makes an all day draft.
            page("allday",
                 "The all day row stands one line high over a week without all day events") { _, _ in },
            page("allday-open",
                 "A click on the free cell of the all day row opens an all day draft on that day") { model, _ in
                let start = Calendar.current.startOfDay(for: date(12))
                model.startDraft(in: CalendarEditSlot(
                    start: start, end: start.addingTimeInterval(86_400), isAllDay: true))
            },
            page("allday-240",
                 "At 240 points the all day draft the free cell makes keeps its form", size: (308, 900)) { model, _ in
                let start = Calendar.current.startOfDay(for: date(12))
                model.startDraft(in: CalendarEditSlot(
                    start: start, end: start.addingTimeInterval(86_400), isAllDay: true))
            },
            page("allday-150",
                 "At 150 percent the standing all day row keeps its height", zoom: .percent150) { _, _ in },

            // 4. The zone word and its menu. The draft stands on the secondary calendar, so
            // no type row shares the picture with the zone word.
            page("zone",
                 "The zone word beside All day in a new draft's form") { model, _ in
                model.choose(.draft(newDraft(target: greenTarget)))
            },
            page("zone-open",
                 "The zone menu opens from the word: this Mac, recent, then all, with a search field",
                 arrange: { model, _ in
                     model.choose(.draft(newDraft(target: greenTarget)))
                 }, afterLayout: { fixture, window in
                     fixture.openItemContextMenu(in: window) { $0 == "calendar-screen.form.zone" }
                 }),
            page("zone-open-240",
                 "At 240 points the open zone menu keeps its search field and rows", size: (308, 900),
                 arrange: { model, _ in
                     model.choose(.draft(newDraft(target: greenTarget)))
                 }, afterLayout: { fixture, window in
                     fixture.openItemContextMenu(in: window) { $0 == "calendar-screen.form.zone" }
                 }),
            page("zone-open-150",
                 "At 150 percent the open zone menu keeps its rows whole", zoom: .percent150,
                 arrange: { model, _ in
                     model.choose(.draft(newDraft(target: greenTarget)))
                 }, afterLayout: { fixture, window in
                     fixture.openItemContextMenu(in: window) { $0 == "calendar-screen.form.zone" }
                 }),

            // 5. The Google event type row and its menu.
            page("type",
                 "The type row in a new draft on a primary Google calendar") { model, _ in
                model.choose(.draft(newDraft(target: teamTarget)))
            },
            page("type-open",
                 "The type menu offers Event, Focus time and Out of office",
                 arrange: { model, _ in
                     model.choose(.draft(newDraft(target: teamTarget)))
                 }, afterLayout: { fixture, window in
                     fixture.openItemContextMenu(in: window) { $0 == "calendar-screen.form.eventtype" }
                 }),
            page("type-open-240",
                 "At 240 points the open type menu keeps its rows readable", size: (308, 900),
                 arrange: { model, _ in
                     model.choose(.draft(newDraft(target: teamTarget)))
                 }, afterLayout: { fixture, window in
                     fixture.openItemContextMenu(in: window) { $0 == "calendar-screen.form.eventtype" }
                 }),
            page("type-open-150",
                 "At 150 percent the open type menu keeps its rows whole", zoom: .percent150,
                 arrange: { model, _ in
                     model.choose(.draft(newDraft(target: teamTarget)))
                 }, afterLayout: { fixture, window in
                     fixture.openItemContextMenu(in: window) { $0 == "calendar-screen.form.eventtype" }
                 }),
        ]
    }
}
