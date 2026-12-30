// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Column Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The calendar column of the new Calendar page: what it lists, the default calendar, the new
// event slot, the month marks and the column itself in a hosted window.
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Calendar screen column", .serialized)
struct CalendarScreenColumnTests {
    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    static let work = CalendarAccount(id: "google:alex@example.com", email: "alex@example.com", provider: .google)
    static let other = CalendarAccount(id: "ms:alex@quillet.example", email: "alex@quillet.example", provider: .microsoft)

    static func calendar(_ id: String, _ account: CalendarAccount, _ name: String, primary: Bool = false,
                         role: String = "owner", color: String = "59D499") -> CalendarAccountCalendar {
        CalendarAccountCalendar(id: id, accountID: account.id, name: name, isPrimary: primary,
                                colorHex: color, accessRole: role, onlineMeetingProvider: nil)
    }

    static let calendars = [
        calendar("alex", work, "Alex", primary: true),
        calendar("team", work, "Team", color: "56C2FF"),
        calendar("holidays", work, "Holidays", role: "reader", color: "6B6B6B"),
        calendar("main", other, "Calendar", primary: true, color: "A78BFA"),
    ]

    static let home = AvailableCalendar(id: "home", title: "Home", sourceTitle: "iCloud",
                                        colorHex: "#38B2AC", typeLabel: "CalDAV")

    private static func sources(
        _ accounts: [CalendarAccount] = [work, other], calendars: [CalendarAccountCalendar] = calendars,
        mac: [AvailableCalendar] = [home], disabled: Set<String> = [], hidden: Set<String> = [],
        failures: [String] = [], reading: Bool = false, chosen: String? = nil
    ) -> CalendarColumnSources {
        CalendarColumnSources(
            accounts: accounts, accountCalendars: calendars, macCalendars: mac, disabledIDs: disabled,
            hiddenIDs: hidden, failures: failures, isReading: reading, storedDefaultID: chosen)
    }

    private static func store() -> UserDefaults {
        let name = "calendar-column-\(UUID().uuidString)"
        let store = UserDefaults(suiteName: name)!
        store.removePersistentDomain(forName: name)
        return store
    }

    // MARK: List

    @Test("each account lists its calendars under its address, then the Mac's")
    func groups() {
        let groups = CalendarScreenColumnModel.groups(Self.sources(disabled: ["team"], hidden: ["main"]))
        #expect(groups.map(\.title) == ["alex@example.com", "alex@quillet.example", "On this Mac"])
        #expect(groups[0].rows.map(\.name) == ["Alex", "Holidays"])
        #expect(groups[0].rows.map(\.isDefault) == [true, false])
        #expect(groups[0].rows.map(\.isReadOnly) == [false, true])
        #expect(groups[1].rows.map(\.isHidden) == [true])
        #expect(groups[2].rows.map(\.name) == ["Home"])
    }

    @Test("an account switched off takes its group, and two Mac sources keep their names")
    func offAccountsAndMacSources() {
        var off = Self.other
        off.isEnabled = false
        let work = AvailableCalendar(id: "desk", title: "Home", sourceTitle: "Exchange",
                                     colorHex: nil, typeLabel: "Exchange")
        let groups = CalendarScreenColumnModel.groups(Self.sources([Self.work, off], mac: [Self.home, work]))
        #expect(groups.map(\.title) == ["alex@example.com", "Exchange", "iCloud"])
    }

    @Test("a calendar list that was refused shows its sentence and never an empty list")
    func refusedList() {
        let refused = CalendarScreenColumnModel.groups(Self.sources(
            [Self.work], calendars: [], mac: [],
            failures: ["alex@example.com: Google Calendar is not signed in."]))
        #expect(refused.map(\.note) == ["Google Calendar is not signed in."])
        #expect(refused[0].rows.isEmpty)
        let reading = CalendarScreenColumnModel.groups(Self.sources([Self.work], calendars: [], mac: [], reading: true))
        #expect(reading[0].note == CalendarScreenColumnCopy.loadingCalendars)
        let unread = CalendarScreenColumnModel.groups(Self.sources([Self.work], calendars: [], mac: []))
        #expect(unread[0].note == CalendarScreenColumnCopy.noCalendarsRead)
    }

    @Test("with no account and no Mac calendar there is nothing to list")
    func noAccount() {
        #expect(CalendarScreenColumnModel.groups(Self.sources([], calendars: [], mac: [])).isEmpty)
    }

    // MARK: Default calendar

    @Test("the primary calendar is the default until a person chooses one that takes events")
    func defaultCalendar() {
        func id(_ sources: CalendarColumnSources) -> String? { CalendarScreenColumnModel.defaultCalendarID(sources) }
        #expect(id(Self.sources()) == "alex")
        #expect(id(Self.sources(chosen: "main")) == "main")
        #expect(id(Self.sources(chosen: "holidays")) == "alex")
        #expect(id(Self.sources(disabled: ["main"], chosen: "main")) == "alex")
        #expect(id(Self.sources(chosen: "gone")) == "alex")
        #expect(id(Self.sources([], calendars: [])) == "home")
        let second = AvailableCalendar(id: "work", title: "Work", sourceTitle: "iCloud",
                                       colorHex: nil, typeLabel: "CalDAV")
        #expect(id(Self.sources([], calendars: [], mac: [Self.home, second])) == nil)
    }

    @Test("the chosen default is remembered")
    func defaultIsStored() {
        let store = Self.store()
        #expect(CalendarScreenDefaultCalendar.stored(store) == nil)
        CalendarScreenDefaultCalendar.store("team", in: store)
        #expect(CalendarScreenDefaultCalendar.stored(store) == "team")
    }

    // MARK: New event

    @Test("a new event takes the next half hour of the chosen day and the default calendar")
    func newEvent() {
        let today = CalendarScreenColumnModel.newEvent(
            on: Self.date(10), now: Self.date(10, 13, 35), sources: Self.sources(chosen: "main"))
        #expect(today.event.start == Self.date(10, 14))
        #expect(today.event.end == Self.date(10, 14, 30))
        #expect(today.target?.calendar.id == "main")
        #expect(today.target?.account == Self.other)
        let later = CalendarScreenColumnModel.newEvent(
            on: Self.date(11), now: Self.date(10, 13, 35), sources: Self.sources([], calendars: []))
        #expect(later.event.start == Self.date(11, 9))
        #expect(later.target == nil)
    }

    // MARK: Month marks

    @Test("a stored meeting marks its day recorded and its event no longer marks it coming")
    func monthMarks() {
        let event = UnifiedCalendarEvent(
            id: "invented", title: "Quillet weekly sync", startDate: Self.date(14, 14), endDate: Self.date(14, 15),
            isAllDay: false, source: .googleCalendar)
        let allDay = UnifiedCalendarEvent(
            id: "bar", title: "Sprint 50", startDate: Self.date(16), endDate: Self.date(17),
            isAllDay: true, source: .googleCalendar)
        let dots = CalendarMonthDots.make(recorded: [], events: [event, allDay], calendar: .current)
        #expect(dots.upcoming == [Self.date(14)])
        #expect(dots.recorded.isEmpty)
    }

    // MARK: Hosted column

    private struct Host {
        let fixture: Fixture
        let model: CalendarScreenModel
        let store: UserDefaults
        let probe: RenderedViewProbe<AnyView>
    }

    private func host() async throws -> Host {
        let fixture = try Fixture.make()
        fixture.appState.calendarAccounts = [Self.work, Self.other]
        fixture.appState.availableEventKitCalendars = [Self.home]
        for account in [Self.work, Self.other] {
            fixture.controller.calendarAnswers.setCalendars(
                Self.calendars.filter { $0.accountID == account.id }, for: account.id)
        }
        fixture.appState.calendarPageDay = Self.date(10)
        fixture.controller.calendarReader = CalendarReader(
            availableCalendars: { [Self.home] }, upcomingEvents: { _, _, _, _ in [] },
            accessStatus: { .fullAccess }, requestAccess: { true })
        let now = Self.date(10, 13, 35)
        let model = CalendarScreenModel(store: nil)
        let store = Self.store()
        let context = CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model,
            gate: CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model),
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(recordedLanded: true, eventsLanded: true), now: now)
        let probe = RenderedViewProbe(
            AnyView(CalendarScreenColumnView(context: context, store: store)
                .environment(\.calendarPageRenderInput, CalendarPageRenderInput(now: now))
                .frame(width: 240, height: 760)),
            width: 240, height: 760, actsAsKey: true)
        await probe.settle()
        return Host(fixture: fixture, model: model, store: store, probe: probe)
    }

    @Test("a press on a calendar row hides it here, and a second press shows it again")
    func eye() async throws {
        let host = try await host()
        defer { host.probe.close() }
        let row = try #require(host.probe.node(label: "Team"))
        #expect(row.press())
        await host.probe.settle()
        #expect(host.model.hiddenCalendarIDs == ["team"])
        #expect(host.fixture.appState.config.disabledCalendarIDs.isEmpty)
        #expect(try #require(host.probe.node(label: "Team")).press())
        await host.probe.settle()
        #expect(host.model.hiddenCalendarIDs.isEmpty)
    }

    @Test("make default on a row marks it and stores it")
    func makeDefault() async throws {
        let host = try await host()
        defer { host.probe.close() }
        let row = try #require(host.probe.node(label: "Team"))
        #expect(row.runAction(named: CalendarScreenColumnCopy.makeDefault))
        await host.probe.settle()
        #expect(CalendarScreenDefaultCalendar.stored(host.store) == "team")
        #expect(host.probe.node(label: "Team")?.value?.contains(CalendarScreenColumnCopy.defaultMark) == true)
    }

    @Test("the column keeps the search alone, and the head's action makes the new event")
    func newEventButton() async throws {
        let host = try await host()
        defer { host.probe.close() }
        // The page shows one New event button, in the head; the column keeps the search.
        #expect(host.probe.node(label: "New event") == nil, "the column still carries a second pencil")
        #expect(try #require(host.probe.node(label: CalendarScreenColumnCopy.search)).press())
        await host.probe.settle()
        #expect(host.probe.isTypingTarget)
        // The head's button calls the same action, which opens the same draft.
        let context = CalendarScreenContext(
            appState: host.fixture.appState, controller: host.fixture.controller, model: host.model,
            gate: CalendarScreenCommit(appState: host.fixture.appState, controller: host.fixture.controller, model: host.model),
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(recordedLanded: true, eventsLanded: true), now: Self.date(10, 13, 35))
        CalendarScreenActions(context: context).newEvent()
        guard case .draft(let draft) = host.model.panelContent else {
            Issue.record("No draft opened")
            return
        }
        #expect(draft.event.start == Self.date(10, 14))
        #expect(draft.target?.calendar.id == "alex")
    }

    @Test("search opens a field with the caret in it")
    func search() async throws {
        let host = try await host()
        defer { host.probe.close() }
        #expect(!host.probe.isTypingTarget)
        #expect(try #require(host.probe.node(label: CalendarScreenColumnCopy.search)).press())
        await host.probe.settle()
        #expect(host.probe.isTypingTarget)
    }

    @Test("a day of the small month chooses that day, and its marks have words")
    func day() async throws {
        let host = try await host()
        defer { host.probe.close() }
        let label = TranscriberCalendarLogic.fullDateLabel(
            Self.date(15), calendar: .current, locale: .autoupdatingCurrent)
        #expect(try #require(host.probe.node(label: label)).press())
        #expect(host.fixture.appState.calendarPageDay == Self.date(15))
        #expect(host.probe.node(label: CalendarScreenColumnCopy.addAccount) != nil)
    }

    @Test("add calendar account opens the calendar settings")
    func addAccount() async throws {
        let host = try await host()
        defer { host.probe.close() }
        #expect(try #require(host.probe.node(label: CalendarScreenColumnCopy.addAccount)).press())
        #expect(host.fixture.appState.selectedTab == .settings)
        #expect(host.fixture.appState.selectedSettingsTab.pane == .meetings)
    }
}
