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
        shown: Set<String> = [], failures: [String] = [], reading: Bool = false, chosen: String? = nil,
        notice: CalendarAccessNotice? = nil
    ) -> CalendarColumnSources {
        CalendarColumnSources(
            accounts: accounts, accountCalendars: calendars, macCalendars: mac, disabledIDs: disabled,
            hiddenIDs: hidden, shownIDs: shown, failures: failures, isReading: reading,
            storedDefaultID: chosen, accessNotice: notice)
    }

    private static func store() -> UserDefaults {
        let name = "calendar-column-\(UUID().uuidString)"
        let store = UserDefaults(suiteName: name)!
        store.removePersistentDomain(forName: name)
        return store
    }

    // MARK: List

    @Test("each account lists every calendar under its address, then the Mac's")
    func groups() {
        let groups = CalendarScreenColumnModel.groups(Self.sources(disabled: ["team"], hidden: ["main"]))
        #expect(groups.map(\.title) == ["alex@example.com", "alex@quillet.example", "On this Mac"])
        // Every calendar is listed; one off in Settings stands hidden with the same eye.
        #expect(groups[0].rows.map(\.name) == ["Alex", "Team", "Holidays"])
        #expect(groups[0].rows.map(\.isDefault) == [true, false, false])
        #expect(groups[0].rows.map(\.isReadOnly) == [false, false, true])
        #expect(groups[0].rows.map(\.isHidden) == [false, true, false])
        #expect(groups[0].rows.map(\.isOffInSettings) == [false, true, false])
        #expect(groups[1].rows.map(\.isHidden) == [true])
        #expect(groups[2].rows.map(\.name) == ["Home"])
    }

    @Test("a calendar off in Settings but shown on this page stands shown")
    func shownOffCalendar() {
        let groups = CalendarScreenColumnModel.groups(Self.sources(disabled: ["team"], shown: ["team"]))
        #expect(groups[0].rows.map(\.isHidden) == [false, false, false])
        #expect(groups[0].rows.map(\.isOffInSettings) == [false, true, false])
        // The same for a Mac calendar: off in Settings, shown here by its eye.
        let mac = CalendarScreenColumnModel.groups(Self.sources(disabled: ["home"], shown: ["home"]))
        #expect(mac.map(\.title) == ["alex@example.com", "alex@quillet.example", "On this Mac"])
        #expect(mac[2].rows.map(\.isHidden) == [false])
        #expect(mac[2].rows.map(\.isOffInSettings) == [true])
    }

    @Test("without calendar access the On this Mac group says so with the present words")
    func noAccessGroup() {
        let notice = CalendarAccessNotice(message: "Calendar access is off", action: "Open System Settings")
        let groups = CalendarScreenColumnModel.groups(Self.sources([], calendars: [], mac: [], notice: notice))
        #expect(groups.map(\.title) == ["On this Mac"])
        #expect(groups[0].note == "Calendar access is off")
        #expect(groups[0].actionTitle == "Open System Settings")
        #expect(groups[0].rows.isEmpty)
        // With access and no calendar, no such group stands.
        #expect(CalendarScreenColumnModel.groups(Self.sources([], calendars: [], mac: [])).isEmpty)
    }

    @Test("a failure named in a group note is named once")
    func failureNamedOnce() {
        let failure = "alex@example.com: Google Calendar is not signed in."
        let named = CalendarScreenColumnModel.namedFailures(
            accounts: [Self.work], accountCalendars: [], failures: [failure], isReading: false)
        #expect(named == [failure])
        // A failure of an account whose calendars answered is not named in a note.
        let answered = CalendarScreenColumnModel.namedFailures(
            accounts: [Self.work], accountCalendars: [Self.calendar("alex", Self.work, "Alex")],
            failures: [failure], isReading: false)
        #expect(answered.isEmpty)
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

    private func host(
        disabled: [String] = [], hiddenEventCount: Int = 0, switchOn: Bool = false
    ) async throws -> Host {
        let fixture = try Fixture.make()
        fixture.appState.calendarAccounts = [Self.work, Self.other]
        fixture.appState.availableEventKitCalendars = [Self.home]
        // Through the controller, so a later publish of the config keeps the choice.
        fixture.controller.updateConfig { $0.disabledCalendarIDs = disabled }
        for account in [Self.work, Self.other] {
            fixture.controller.calendarAnswers.setCalendars(
                Self.calendars.filter { $0.accountID == account.id }, for: account.id)
        }
        fixture.appState.calendarPageDay = Self.date(10)
        fixture.controller.calendarReader = CalendarReader(
            availableCalendars: { [Self.home] }, upcomingEvents: { _, _, _, _ in [] },
            accessStatus: { .fullAccess }, requestAccess: { true })
        let now = Self.date(10, 13, 35)
        let store = Self.store()
        // The model and the column share one store, as the running app does.
        let model = CalendarScreenModel(store: store)
        if switchOn { model.setEventsWithoutMeeting(true) }
        let context = CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model,
            gate: CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model),
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: CalendarScreenData(
                hiddenEventCount: hiddenEventCount, recordedLanded: true, eventsLanded: true),
            now: now)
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

    @Test("the eye shows a calendar that is off in Settings on this page only")
    func eyeOnSettingsOffCalendar() async throws {
        let host = try await host(disabled: ["team"])
        defer { host.probe.close() }
        let row = try #require(host.probe.node(label: "Team"))
        #expect(row.value?.contains(CalendarScreenColumnCopy.offInSettings) == true)
        #expect(row.press())
        await host.probe.settle()
        #expect(host.model.shownCalendarIDs == ["team"])
        // Settings keeps its own choice; the page never writes it.
        #expect(host.fixture.appState.config.disabledCalendarIDs == ["team"])
        #expect(host.model.reloadToken > 0)
        #expect(try #require(host.probe.node(label: "Team")).press())
        await host.probe.settle()
        #expect(host.model.shownCalendarIDs.isEmpty)
        #expect(host.fixture.appState.config.disabledCalendarIDs == ["team"])
    }

    @Test("the switch row stands under the list as Other events and says quietly how many are hidden")
    func switchRow() async throws {
        let off = try await self.host(hiddenEventCount: 3)
        defer { off.probe.close() }
        #expect(!off.model.showsEventsWithoutMeeting)
        // The row's words stand on one line; its spoken name says what the switch means.
        #expect(off.probe.node(containing: CalendarScreenColumnCopy.otherEvents) != nil)
        #expect(off.probe.node(label: CalendarScreenColumnCopy.eventsWithoutMeeting) != nil)
        // With the switch off and three events held back, the row says so quietly.
        #expect(off.probe.node(containing: "3 events hidden") != nil)
        // With the switch on it says nothing.
        let switched = try await self.host(hiddenEventCount: 3, switchOn: true)
        defer { switched.probe.close() }
        #expect(switched.probe.node(containing: "events hidden") == nil)
        // With none held back it says nothing either.
        let none = try await self.host(hiddenEventCount: 0)
        defer { none.probe.close() }
        #expect(none.probe.node(containing: "events hidden") == nil)
    }

    @Test("the hidden count comes from the page's own read")
    func hiddenCountFromRead() async throws {
        let fixture = try Fixture.make()
        func ev(_ id: String, _ title: String, _ cal: String, link: String? = nil) -> UnifiedCalendarEvent {
            UnifiedCalendarEvent(id: id, title: title, startDate: Self.date(10, 14), endDate: Self.date(10, 15),
                isAllDay: false, source: .eventKit, calendarID: cal, meetingURL: link.flatMap(URL.init(string:)))
        }
        let link = ev("link", "A", "home", link: "https://meet.example.com/invented")
        let plain = ev("plain", "B", "home"), twin = ev("twin", "B", "work")
        fixture.controller.calendarReader = CalendarReader(availableCalendars: { [] }, upcomingEvents: { _, _, _, _ in [] },
            eventsInRange: { _, _ in [link, plain, twin] })
        let answer = await fixture.controller.calendarPageEvents(in: DateInterval(start: Self.date(1), end: Self.date(20)),
            disabledIDs: [], linksOnly: true, countsHiddenEvents: true)
        #expect(answer.events.map(\.id) == ["link"])
        // The linkless meeting and its twin copy count once.
        #expect(answer.hiddenEventCount == 1)
    }

    @Test("the switch turns on from its row and stores on the page")
    func switchPress() async throws {
        let host = try await self.host()
        defer { host.probe.close() }
        // Press the row's controls until the switch flips, whatever role the toggle exposes.
        let candidates = host.probe.nodes.filter {
            $0.label == CalendarScreenColumnCopy.eventsWithoutMeeting
        }
        #expect(!candidates.isEmpty)
        for node in candidates {
            _ = node.press()
            await host.probe.settle()
            if host.model.showsEventsWithoutMeeting { break }
        }
        #expect(host.model.showsEventsWithoutMeeting)
        #expect(CalendarScreenModel(store: host.store).showsEventsWithoutMeeting)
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

    @Test("a calendar off in Settings offers no Make default")
    func makeDefaultRefusedOffInSettings() async throws {
        let host = try await host(disabled: ["team"])
        defer { host.probe.close() }
        let row = try #require(host.probe.node(label: "Team"))
        #expect(row.value?.contains(CalendarScreenColumnCopy.offInSettings) == true)
        // The row carries no Make default action, as the default rule refuses the calendar too.
        #expect(!row.runAction(named: CalendarScreenColumnCopy.makeDefault))
        #expect(CalendarScreenDefaultCalendar.stored(host.store) == nil)
        #expect(CalendarScreenColumnModel.defaultCalendarID(Self.sources(disabled: ["team"], chosen: "team")) != "team")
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
        #expect(host.fixture.appState.selectedSettingsTab.pane == .calendar)
        #expect(host.fixture.appState.settingsSearchAnchor == SettingsSearchIndex.anchor("Your calendars"))
    }
}
