// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Write State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the questions before a write, the event form, the right click menu and what
// the page says after a write or without an account. Everything is invented.
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum CalendarScreenWriteStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static let google = CalendarAccount(id: "work", email: "alex@example.com", provider: .google)
    private static let outlook = CalendarAccount(id: "other", email: "alex@quillet.example", provider: .microsoft)

    private static func calendar(_ id: String, _ account: CalendarAccount, _ name: String, _ meeting: String?)
        -> CalendarAccountCalendar {
        CalendarAccountCalendar(
            id: id, accountID: account.id, name: name, isPrimary: id == "team", colorHex: "#4DB8FF",
            accessRole: "owner", onlineMeetingProvider: meeting)
    }

    private static func guest(_ name: String, organizer: Bool = false, isSelf: Bool = false, optional: Bool = false)
        -> CalendarEventGuest {
        CalendarEventGuest(
            email: "\(name.split(separator: " ").first!.lowercased())@example.com", name: name, response: .accepted,
            isSelf: isSelf, isOrganizer: organizer, isOptional: optional)
    }

    private static func event(recurring: Bool = false, source: UnifiedCalendarEvent.CalendarSource = .googleCalendar)
        -> UnifiedCalendarEvent {
        let isOutlook = source == .microsoftCalendar
        var event = UnifiedCalendarEvent(
            id: "weekly", title: "Quillet weekly sync", startDate: date(10, 14), endDate: date(10, 14, 45),
            isAllDay: false, source: source, calendarID: isOutlook ? "office" : "team")
        event.accountID = isOutlook ? outlook.id : google.id
        event.calendarName = isOutlook ? "Calendar" : "Team"
        event.calendarColorHex = "#4DB8FF"
        event.canModify = true
        event.isOrganizer = true
        event.location = "Room 4, second floor"
        event.meetingURL = URL(string: "https://meet.google.com/aaa-bbbb-ccc")
        event.reminders = [CalendarReminder(minutesBefore: 10)]
        event.guests = [
            guest("Alex", organizer: true, isSelf: true), guest("Sam Lee"), guest("Jordan Vale"),
            guest("Avery Cole", optional: true),
        ]
        if recurring {
            event.isRecurring = true
            event.repeatRule = CalendarRepeatRule(frequency: .weekly, weekdays: [.init(day: 5)])
            event.calendarOccurrence = CalendarOccurrenceReference(
                provider: .googleCalendar, calendarID: "team", eventID: "weekly", seriesID: "quillet",
                originalStartTime: date(10, 14))
        }
        return event
    }

    private static func input(_ events: [UnifiedCalendarEvent], unreadable: Bool = false) -> CalendarPageRenderInput {
        var input = CalendarPageRenderInput(now: date(10, 13, 35))
        input.events = events
        if unreadable {
            input.accessNotice = CalendarAccessNotice(
                message: "Calendar access is off for Skilled Transcriber.", action: "Open System Settings")
            input.failures = ["alex@quillet.example: the service did not answer."]
        }
        return input
    }

    private static func seed(
        _ fixture: Fixture, accounts: [CalendarAccount] = [google, outlook], viewOnly: Set<String> = []
    ) {
        fixture.controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: accounts)
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil,
            initialConsent: Dictionary(uniqueKeysWithValues: accounts.map { ($0.id, !viewOnly.contains($0.id)) }))
        fixture.controller.refreshCalendarAccounts()
        for account in accounts {
            let calendars = account.id == google.id
                ? [calendar("team", google, "Team", "hangoutsMeet"), calendar("hiring", google, "Hiring", "hangoutsMeet")]
                : [calendar("office", outlook, "Calendar", "teamsForBusiness")]
            fixture.controller.calendarAnswers.setCalendars(calendars, for: account.id)
        }
        fixture.appState.availableEventKitCalendars = [AvailableCalendar(
            id: "home", title: "Home", sourceTitle: "iCloud", colorHex: "#2DD4BF", typeLabel: "CalDAV")]
        _ = try? fixture.controller.dictationStore.createFolder(name: "Quillet")
        fixture.appState.folders = (try? fixture.controller.dictationStore.listFolders()) ?? []
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = date(10)
        fixture.appState.usesCalendarScreen = true
    }

    private static func page(
        _ name: String, _ state: String, events: [UnifiedCalendarEvent], size: (Double, Double) = (1440, 900),
        zoom: TranscriberZoomStep = .percent100, accounts: [CalendarAccount] = [google, outlook],
        viewOnly: Set<String> = [], unreadable: Bool = false,
        arrange: @escaping (CalendarScreenModel, CalendarScreenCommit) -> Void
    ) -> Shot {
        let input = input(events, unreadable: unreadable)
        return Shot(
            name: "calendar-screen-write-\(name)", state: state,
            size: NSSize(width: size.0 - 68 * zoom.factor, height: size.1), zoom: zoom,
            prepare: { seed($0, accounts: accounts, viewOnly: viewOnly) },
            view: { fixture in
                let model = CalendarScreenModel(store: nil)
                let gate = CalendarScreenCommit(
                    appState: fixture.appState, controller: fixture.controller, model: model, store: nil)
                arrange(model, gate)
                return AnyView(CalendarScreen(
                    appState: fixture.appState, controller: fixture.controller, model: model, gate: gate)
                    .environment(\.calendarPageNow, input.now)
                    .environment(\.calendarPageRenderInput, input))
            })
    }

    private static func move(_ event: UnifiedCalendarEvent) -> CalendarEditProposal {
        CalendarEditProposal(
            kind: .move, event: event, old: CalendarEditSlot(start: event.startDate, end: event.endDate),
            new: CalendarEditSlot(
                start: event.startDate.addingTimeInterval(3600), end: event.endDate.addingTimeInterval(3600)))
    }

    private static func form(_ model: CalendarScreenModel, _ event: UnifiedCalendarEvent) {
        model.choose(.draft(CalendarScreenFormModel.editing(event, folderID: nil)))
    }

    private static func newDraft() -> CalendarScreenDraft {
        var draft = CalendarScreenDraft(slot: CalendarEditSlot(start: date(10, 15), end: date(10, 15, 45)))
        draft.event.title = "Quillet follow-up"
        draft.event.guests = [
            CalendarDraftGuest(email: "jordan@example.com", name: "Jordan Vale"),
            CalendarDraftGuest(email: "avery@example.com", isOptional: true, name: "Avery Cole"),
        ]
        draft.event.addMeet = true
        draft.event.notes = "Agree on the second layout and the date of the pilot."
        draft.event.reminders = [CalendarReminder(minutesBefore: 10)]
        return draft
    }

    /// The menu opens in the host the window of the app provides, so this one draws the whole app.
    private static func menu(_ event: UnifiedCalendarEvent) -> Shot {
        let input = input([event])
        return Shot(
            name: "calendar-screen-write-menu", state: "The right click menu of an event",
            size: NSSize(width: 1440, height: 900),
            prepare: { seed($0) },
            view: { fixture in
                AnyView(fixture.dashboard
                    .environment(\.calendarPageNow, input.now)
                    .environment(\.calendarPageRenderInput, input))
            },
            afterLayout: { fixture, window in
                fixture.openItemContextMenu(in: window) { $0.hasPrefix("calendar-screen-block") }
            })
    }

    /// The present page's popover asks before a delete too.
    private static func popoverDelete(_ event: UnifiedCalendarEvent) -> Shot {
        Shot(
            name: "calendar-screen-write-popover-delete", state: "The old popover before an organizer deletes on Outlook",
            size: NSSize(width: 420, height: 360),
            prepare: { _ in },
            view: { _ in
                let model = CalendarEventEditorModel(
                    event: event,
                    calendar: CalendarAccountCalendar(
                        id: "work", accountID: outlook.id, name: "Calendar", isPrimary: true, colorHex: nil,
                        accessRole: "writer", onlineMeetingProvider: nil),
                    account: outlook, client: CalendarRoutingEditingClient { _ in nil }, isWriteConsented: true)
                model.requestDelete()
                return AnyView(CalendarEventPopover(model: model).padding(TranscriberTheme.spacing16))
            })
    }

    static func screens() -> [Shot] {
        let plain = event()
        let series = event(recurring: true)
        let office = event(source: .microsoftCalendar)
        var shots = [
            page("mail", "A moved event with guests asks before mail goes", events: [plain]) { _, gate in
                gate.submit(move(plain))
            },
            page("mail-outlook", "Outlook always mails, so the quiet button is off and says why",
                 events: [office]) { _, gate in
                gate.submit(CalendarEditProposal(kind: .delete, event: office))
            },
            page("series", "A repeating event asks which events first", events: [series]) { _, gate in
                gate.submit(move(series))
            },
            page("delete", "A delete without guests", events: [plain]) { _, gate in
                var alone = plain
                alone.guests = []
                gate.submit(CalendarEditProposal(kind: .delete, event: alone))
            },
            page("notices", "A write that failed, with Try again, and the notice after a write",
                 events: [plain]) { _, gate in
                gate.show(
                    notice: CalendarCommitNotice(message: CalendarQuestionCopy.saved, canUndo: true),
                    failure: CalendarCommitFailure(
                        message: "\(CalendarQuestionCopy.notSaved) Google refused: Rate limit exceeded.",
                        canRetry: true))
            },
            page("noaccounts", "No account connected: the panel says how to connect one", events: [],
                 accounts: []) { model, _ in
                model.showPanel()
            },
            page("readonly", "A new event on a view only account asks to allow editing first", events: [plain],
                 viewOnly: [google.id]) { model, _ in
                var draft = newDraft()
                draft.target = CalendarEventWriteTarget(
                    account: google, calendar: calendar("team", google, "Team", "hangoutsMeet"))
                model.choose(.draft(draft))
            },
            page("unreadable", "Access is off and one account cannot be read", events: [plain],
                 unreadable: true) { _, _ in },
            menu(plain),
            popoverDelete(office),
        ]
        let zooms: [(String, TranscriberZoomStep, (Double, Double))] = [
            ("", .percent100, (1440, 900)), ("-150", .percent150, (1440, 900)), ("-1024", .percent100, (1024, 700)),
        ]
        for (suffix, zoom, size) in zooms {
            shots.append(page("form-new\(suffix)", "A new event in the panel", events: [plain], size: size, zoom: zoom) {
                model, _ in model.choose(.draft(newDraft()))
            })
        }
        shots += [
            page("form-new-tall", "A new event in the panel, the whole form", events: [plain], size: (1440, 1300)) {
                model, _ in model.choose(.draft(newDraft()))
            },
            page("form-edit", "A repeating event under edit, the whole form", events: [series], size: (1440, 1300)) {
                model, _ in form(model, series)
            },
            page("form-outlook", "An Outlook event under edit: one reminder, the calendar and link fixed",
                 events: [office], size: (1440, 1300)) { model, _ in form(model, office) },
            page("form-mac", "A new event on a Mac calendar: no guests, link or privacy", events: [],
                 size: (1440, 900)) { model, _ in
                var draft = newDraft()
                draft.target = CalendarEventWriteTarget(
                    account: CalendarScreenTargets.macAccount,
                    calendar: CalendarAccountCalendar(
                        id: "home", accountID: "mac", name: "Home", isPrimary: false, colorHex: nil,
                        accessRole: "writer", onlineMeetingProvider: nil))
                model.choose(.draft(draft))
            },
            page("mail-150", "The mail question at 150 percent", events: [plain], zoom: .percent150) { _, gate in
                gate.submit(move(plain))
            },
        ]
        return shots
    }
}
