// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Frame Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The frame of the new Calendar page: the preference that turns it on, the side nav rail, the
// gate that drops proposals, the rules that share the width and the head row in a hosted window.
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Calendar screen frame", .serialized)
struct CalendarScreenFrameTests {
    private static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    private static func store() -> UserDefaults {
        let name = "calendar-screen-\(UUID().uuidString)"
        let store = UserDefaults(suiteName: name)!
        store.removePersistentDomain(forName: name)
        return store
    }

    private static let input = CalendarPageRenderInput(now: date(10, 13, 35))

    // MARK: Preference and present page

    @Test("the new page is on while no choice is stored")
    func preferenceDefaultsOn() {
        let store = Self.store()
        #expect(CalendarScreenPreference.isOn(store), "an unset key means on")
        store.set(true, forKey: CalendarScreenPreference.key)
        #expect(CalendarScreenPreference.isOn(store))
    }

    @Test("the stored choice is honoured in all three cases: unset, true and false")
    func preferenceThreeCases() {
        let unset = Self.store()
        #expect(CalendarScreenPreference.isOn(unset), "unset means on")
        let on = Self.store()
        on.set(true, forKey: CalendarScreenPreference.key)
        #expect(CalendarScreenPreference.isOn(on), "a stored true means on")
        let off = Self.store()
        off.set(false, forKey: CalendarScreenPreference.key)
        #expect(!CalendarScreenPreference.isOn(off), "a stored false takes the old page back")
    }

    @Test("with the choice off the present page draws beside the full side nav")
    func presentPageUnchanged() async throws {
        let fixture = try Fixture.make()
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = Self.date(10)
        fixture.appState.usesCalendarScreen = false
        let probe = RenderedViewProbe(
            fixture.dashboard.environment(\.calendarPageNow, Self.input.now)
                .environment(\.calendarPageRenderInput, Self.input),
            width: 1120, height: 660)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.strings.contains { $0.contains(CalendarCopy.Page.moveByDay) })
        #expect(probe.node(label: CalendarScreenCopy.showColumn) == nil)
        #expect(!fixture.sidebarPresentation.requiresRail)
    }

    @Test("with the choice on the new page takes the rail, and leaving gives the nav back")
    func newPageTakesTheRail() async throws {
        let fixture = try Fixture.make()
        fixture.appState.selectedTab = .calendar
        fixture.appState.calendarPageDay = Self.date(10)
        fixture.appState.usesCalendarScreen = true
        let probe = RenderedViewProbe(
            fixture.dashboard.environment(\.calendarPageNow, Self.input.now)
                .environment(\.calendarPageRenderInput, Self.input),
            width: 1440, height: 900)
        defer { probe.close() }
        await probe.settle()
        #expect(fixture.sidebarPresentation.style == .rail)
        #expect(!fixture.sidebarPresentation.isWideCollapsed)
        #expect(!probe.strings.contains { $0.contains(CalendarCopy.Page.moveByWeek) })
        fixture.appState.selectedTab = .meetings
        await probe.settle()
        #expect(fixture.sidebarPresentation.style == .inline)
    }

    // MARK: Rail

    @Test("a page's rail leaves the remembered choice alone and writes nothing", arguments: [false, true])
    func rail(wideCollapsed: Bool) {
        let store = Self.store()
        let presentation = DashboardSidebarPresentation(isWideCollapsed: wideCollapsed, store: store)
        let before = wideCollapsed ? DashboardSidebarPresentationStyle.rail : .inline
        presentation.update(requiresRail: true)
        #expect(presentation.style == .rail)
        #expect(presentation.drawnStyle(isCompact: false) == .rail)
        presentation.toggle()
        #expect(presentation.style == .inline)
        #expect(presentation.isRailPulledOpen)
        #expect(presentation.isWideCollapsed == wideCollapsed)
        presentation.update(requiresRail: false)
        #expect(presentation.style == before)
        #expect(!presentation.isRailPulledOpen)
        #expect(presentation.isWideCollapsed == wideCollapsed)
    }

    @Test("a narrow window keeps its rail and overlay whatever the page needs")
    func railInCompactWindow() {
        let presentation = DashboardSidebarPresentation(mode: .compact, store: Self.store())
        presentation.update(requiresRail: true)
        #expect(presentation.style == .rail)
        presentation.toggle()
        #expect(presentation.style == .overlay)
        #expect(!presentation.isRailPulledOpen)
    }

    @Test("the page's need for the rail decides the first drawn form")
    func firstPassDrawsTheRail() {
        let presentation = DashboardSidebarPresentation(store: Self.store())
        #expect(presentation.drawnStyle(isCompact: false, requiresRail: true) == .rail)
        #expect(presentation.drawnStyle(isCompact: false, requiresRail: false) == .inline)
    }

    // MARK: Gate

    @Test("a proposal holds its slots, event, kind and copy flag, and one with no account writes nothing")
    func gateTurnsAwayAnUnknownAccount() throws {
        let fixture = try Fixture.make()
        let model = CalendarScreenModel(store: nil)
        let gate = CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model)
        let event = UnifiedCalendarEvent(
            id: "invented", title: "Quillet weekly sync", startDate: Self.date(10, 14), endDate: Self.date(10, 15),
            isAllDay: false, source: .googleCalendar)
        let old = CalendarEditSlot(start: event.startDate, end: event.endDate)
        let new = CalendarEditSlot(start: Self.date(11, 14), end: Self.date(11, 15))
        let proposal = CalendarEditProposal(kind: .move, event: event, old: old, new: new, isCopy: true)
        #expect(proposal.old == old)
        #expect(proposal.new == new)
        #expect(proposal.event == event)
        #expect(proposal.kind == .move)
        #expect(proposal.isCopy)
        let reloads = model.reloadToken
        gate.submit(proposal)
        gate.undo()
        #expect(model.pending.isEmpty)
        #expect(model.reloadToken == reloads)
    }

    // MARK: Tints

    @Test("a block in the hand, an open invitation and a past block take their own tints")
    func blockTints() {
        #expect(CalendarScreenTint.fill(isPast: false) == 0.26)
        #expect(CalendarScreenTint.fill(isPast: true) == 0.13)
        #expect(CalendarScreenTint.fill(isPast: true, isActive: true) == 0.42)
        #expect(CalendarScreenTint.fill(isPast: true, isPending: true) == 0.08)
        #expect(CalendarScreenTint.bar(isPast: true) == 0.6)
        #expect(CalendarScreenTint.bar(isPast: false) == 1)
    }

    // MARK: Width rules

    @Test("the column folds under a 1200 point window and beside a pulled open nav")
    func columnFolds() {
        func folds(_ window: CGFloat, factor: CGFloat, pulled: Bool = false) -> Bool {
            CalendarScreenLayout.columnFolds(pageWidth: window - 68 * factor, factor: factor, railPulledOpen: pulled)
        }
        #expect(!folds(1440, factor: 1))
        #expect(folds(1024, factor: 1))
        #expect(folds(1440, factor: 1.5))
        #expect(folds(1440, factor: 1, pulled: true))
    }

    @Test("the idle panel shows where a whole week fits, a chosen item and a press always")
    func panelShows() {
        func shows(_ request: Bool?, choice: Bool, page: CGFloat, column: Bool, factor: CGFloat) -> Bool {
            CalendarScreenLayout.panelShows(
                request: request, hasChoice: choice, pageWidth: page, columnShows: column, factor: factor)
        }
        #expect(shows(nil, choice: false, page: 1372, column: true, factor: 1))
        #expect(!shows(nil, choice: false, page: 956, column: false, factor: 1))
        #expect(shows(nil, choice: true, page: 956, column: false, factor: 1))
        #expect(shows(true, choice: false, page: 956, column: false, factor: 1))
        #expect(!shows(false, choice: true, page: 1372, column: true, factor: 1))
    }

    @Test("the panel keeps its limits and never passes the page")
    func panelWidth() {
        #expect(CalendarScreenLayout.drawnPanelWidth(stored: nil, pageWidth: 1372, factor: 1) == 296)
        #expect(CalendarScreenLayout.drawnPanelWidth(stored: 900, pageWidth: 1372, factor: 1) == 480)
        #expect(CalendarScreenLayout.drawnPanelWidth(stored: 100, pageWidth: 1372, factor: 1.5) == 360)
        #expect(CalendarScreenLayout.drawnPanelWidth(stored: nil, pageWidth: 200, factor: 1) == 200)
    }

    @Test("a pulled side area stops where the week would lose a day, and gives way down to its least width")
    func areasShareTheWidth() {
        // A 1440 point window: the page is 1372, a whole week takes 680.
        let column = CalendarScreenLayout.drawnColumnWidth(stored: 900, pageWidth: 1372, besidePanel: true, factor: 1)
        #expect(column == CalendarScreenLayout.columnMaximumWidth)
        let panel = CalendarScreenLayout.drawnPanelWidth(stored: 480, pageWidth: 1372, column: column, factor: 1)
        #expect(1372 - column - panel == CalendarScreenLayout.weekWidth)
        #expect(CalendarScreenLayout.drawnColumnWidth(stored: 10, pageWidth: 1372, besidePanel: true, factor: 1) == 216)
        #expect(CalendarScreenLayout.drawnColumnWidth(stored: nil, pageWidth: 1372, besidePanel: true, factor: 1) == 240)
        // Where no week fits, only the limits of the area count.
        #expect(CalendarScreenLayout.mostPanelWidth(pageWidth: 700, column: 0, factor: 1) == 480)
    }

    @Test("a hidden column and a hidden panel stay hidden, and an item opens the panel only for itself")
    func hiddenAreasStay() {
        let store = Self.store()
        let model = CalendarScreenModel(store: store)
        #expect(!model.isColumnHidden && model.panelRequest == nil)
        model.setColumnHidden(true)
        model.hidePanel()
        let again = CalendarScreenModel(store: store)
        #expect(again.isColumnHidden && again.panelRequest == false)
        again.choose(.block(.meeting(1)))
        #expect(again.panelRequest == nil)
        again.clearChoice()
        #expect(again.panelRequest == false)
        again.showPanel()
        again.setColumnHidden(false)
        let shown = CalendarScreenModel(store: store)
        #expect(!shown.isColumnHidden && shown.panelRequest == nil)
        // Over a narrow page hiding only uncovers the grid.
        shown.hidePanel(remembers: false)
        #expect(CalendarScreenModel(store: store).panelRequest == nil)
    }

    @Test("the head hides and shows the column and the panel")
    func headHidesBothSides() async throws {
        let fixture = try Fixture.make()
        fixture.appState.calendarPageDay = Self.date(10)
        let model = CalendarScreenModel(store: nil)
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, Self.input.now)
                .environment(\.calendarPageRenderInput, Self.input),
            width: 1372, height: 900)
        defer { probe.close() }
        await probe.settle()
        #expect(try #require(probe.node(label: CalendarScreenCopy.hideColumn)).press())
        #expect(try #require(probe.node(label: CalendarScreenCopy.hidePanel)).press())
        await probe.settle()
        #expect(model.isColumnHidden && model.panelRequest == false)
        #expect(probe.node(label: CalendarScreenCopy.columnWidth) == nil)
        #expect(try #require(probe.node(label: CalendarScreenCopy.showColumn)).press())
        #expect(try #require(probe.node(label: CalendarScreenCopy.showPanel)).press())
        await probe.settle()
        #expect(!model.isColumnHidden && model.panelRequest == true)
        #expect(probe.node(label: CalendarScreenCopy.hideColumn) != nil)
    }

    @Test("choosing opens a hidden panel and hiding forgets the choice")
    func modelChoice() {
        let model = CalendarScreenModel(store: nil)
        model.hidePanel()
        #expect(model.panelRequest == false)
        model.choose(.block(.meeting(1)))
        #expect(model.panelRequest == nil)
        #expect(model.chosenBlockID == .meeting(1))
        model.hidePanel()
        #expect(model.panelContent == .idle)
    }

    @Test("the eye hides a calendar's events from every area and stays stored")
    func hiddenCalendars() {
        let store = Self.store()
        let model = CalendarScreenModel(store: store)
        model.setCalendar("team", hidden: true)
        #expect(CalendarScreenModel(store: store).hiddenCalendarIDs == ["team"])
        let event = UnifiedCalendarEvent(
            id: "invented", title: "Team sync", startDate: Self.date(10, 9), endDate: Self.date(10, 10),
            isAllDay: false, source: .googleCalendar, calendarID: "team")
        let data = CalendarScreenData(inputs: CalendarPageInputs(events: [event]), allDayEvents: [event])
            .hiding(calendarIDs: model.hiddenCalendarIDs)
        #expect(data.inputs.events.isEmpty)
        #expect(data.allDayEvents.isEmpty)
    }

    // MARK: Span

    @Test("a narrow grid shows fewer days and keeps the chosen one")
    func spanDays() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.firstWeekday = 2
        let anchor = Self.date(13)
        let wide = CalendarScreenSpan.make(mode: .week, anchor: anchor, gridWidth: 900, calendar: calendar)
        #expect(wide.days.count == 7)
        let narrow = CalendarScreenSpan.make(mode: .week, anchor: anchor, gridWidth: 420, calendar: calendar)
        #expect(narrow.days.count == 4)
        #expect(narrow.days.contains(calendar.startOfDay(for: anchor)))
        #expect(narrow.range == wide.range)
        let three = CalendarScreenSpan.make(mode: .days(3), anchor: anchor, gridWidth: 900, calendar: calendar)
        #expect(three.days.first == calendar.startOfDay(for: anchor))
        #expect(three.days.count == 3)
        let month = CalendarScreenSpan.make(mode: .month, anchor: anchor, gridWidth: 420, calendar: calendar)
        #expect(month.days.count % 7 == 0)
        #expect(month.days.count >= 35)
    }

    // MARK: Head

    @Test("the head stands on one row with every control whole",
          arguments: [(1440.0, TranscriberZoomStep.percent100), (1024.0, .percent100),
                      (1440.0, .percent150), (1024.0, .percent150)])
    func headKeepsOneRow(window: Double, zoom: TranscriberZoomStep) async throws {
        let previous = TranscriberTheme.zoom.step
        TranscriberTheme.zoom.set(zoom)
        defer { TranscriberTheme.zoom.set(previous) }
        let fixture = try Fixture.make()
        fixture.appState.calendarPageDay = Self.date(10)
        let width = CGFloat(window) - 68 * TranscriberTheme.zoom.factor
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller,
                           model: CalendarScreenModel(store: nil))
                .environment(\.calendarPageNow, Self.input.now)
                .environment(\.calendarPageRenderInput, Self.input),
            width: width, height: 900)
        defer { probe.close() }
        await probe.settle()
        let labels = [CalendarCopy.Shared.today, CalendarCopy.Page.previousWeek, CalendarCopy.Page.nextWeek]
        var middles: [CGFloat] = []
        for label in labels {
            let node = try #require(probe.node(label: label), "no control \(label)")
            let frame = try #require(probe.localFrame(node))
            #expect(frame.minX >= 0 && frame.maxX <= width, "\(label) leaves the page")
            middles.append(frame.midY)
        }
        let title = try #require(probe.node(containing: CalendarCopy.Page.chooseADay))
        let titleFrame = try #require(probe.localFrame(title))
        middles.append(titleFrame.midY)
        #expect(titleFrame.minX >= 0 && titleFrame.maxX <= width)
        #expect((middles.max() ?? 0) - (middles.min() ?? 0) <= 2, "the head is not one row")
    }

    @Test("the head offers a New event button that opens the form")
    func headNewEventButton() async throws {
        let fixture = try Fixture.make()
        fixture.appState.calendarPageDay = Self.date(10)
        let model = CalendarScreenModel(store: nil)
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, Self.input.now)
                .environment(\.calendarPageRenderInput, Self.input),
            width: 1372, height: 900)
        defer { probe.close() }
        await probe.settle()
        let button = try #require(probe.node(label: CalendarScreenCopy.newEvent), "no New event button")
        #expect(!model.holdsDraft)
        #expect(button.press())
        await probe.settle()
        #expect(model.holdsDraft, "the button opened no form")
    }

    @Test("the head draws the words New event while they fit beside the other controls")
    func headShowsNewEventWords() async throws {
        for width in [1372.0, 956, 700] {
            let fixture = try Fixture.make()
            fixture.appState.calendarPageDay = Self.date(10)
            let probe = RenderedViewProbe(
                CalendarScreen(appState: fixture.appState, controller: fixture.controller,
                               model: CalendarScreenModel(store: nil))
                    .environment(\.calendarPageNow, Self.input.now)
                    .environment(\.calendarPageRenderInput, Self.input),
                width: width, height: 900)
            defer { probe.close() }
            await probe.settle()
            let button = try #require(probe.node(label: CalendarScreenCopy.newEvent), "no button at \(width)")
            let frame = try #require(probe.localFrame(button))
            // The word button is wide; the mark alone is one control height square.
            #expect(frame.width > 50, "only the mark stands at \(width): \(frame)")
        }
    }

    @Test("the New event word gives way to its mark only where the word does not fit")
    func headNewEventMarkOnlyWhereWordFitsNot() async throws {
        var opened = false
        let head = CalendarScreenHead(
            title: "December 2026", shortTitle: "Dec 2026", week: 50,
            mode: .week, shownDays: 7, columnShown: true, panelShown: false,
            onNewEvent: { opened = true }, onColumn: {}, onTitle: {}, onAsk: {}, onActions: {},
            onMode: { _ in }, onToday: {}, onStep: { _ in }, onPanel: {})
        // 280 points leave 248 for the row: no form holds the word beside what remains, so the
        // narrowest form stands with the mark.
        let probe = RenderedViewProbe(head, width: 280, height: 60)
        defer { probe.close() }
        await probe.settle()
        let button = try #require(probe.node(label: CalendarScreenCopy.newEvent), "no New event button")
        let frame = try #require(probe.localFrame(button))
        #expect(frame.width <= 40, "the word still stands at \(frame.width) points")
        #expect(button.help == CalendarScreenCopy.newEvent, "the mark carries no tooltip")
        #expect(button.press())
        #expect(opened, "the mark opened no form")
    }

    @Test("a narrow head keeps the New event button with its tooltip")
    func headNewEventNarrow() async throws {
        let fixture = try Fixture.make()
        fixture.appState.calendarPageDay = Self.date(10)
        let model = CalendarScreenModel(store: nil)
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, Self.input.now)
                .environment(\.calendarPageRenderInput, Self.input),
            width: 700, height: 900)
        defer { probe.close() }
        await probe.settle()
        // At this width the word still fits; where it does not, the mark carries the same tooltip.
        let button = try #require(probe.node(label: CalendarScreenCopy.newEvent), "no New event button")
        #expect(button.help == CalendarScreenCopy.newEvent, "the button carries no tooltip")
        #expect(button.press())
        await probe.settle()
        #expect(model.holdsDraft)
    }

    @Test("the head keeps one row with the New event button at every width")
    func headNewEventKeepsOneRow() async throws {
        for width in [1440.0, 1024.0, 760.0, 520.0] {
            let fixture = try Fixture.make()
            fixture.appState.calendarPageDay = Self.date(10)
            let probe = RenderedViewProbe(
                CalendarScreen(appState: fixture.appState, controller: fixture.controller,
                               model: CalendarScreenModel(store: nil))
                    .environment(\.calendarPageNow, Self.input.now)
                    .environment(\.calendarPageRenderInput, Self.input),
                width: CGFloat(width) - 68, height: 900)
            defer { probe.close() }
            await probe.settle()
            let button = try #require(probe.node(label: CalendarScreenCopy.newEvent), "no button at \(width)")
            let frame = try #require(probe.localFrame(button))
            #expect(frame.minX >= 0 && frame.maxX <= CGFloat(width) - 68, "button leaves the page at \(width)")
            let today = try #require(probe.node(label: CalendarCopy.Shared.today))
            let todayFrame = try #require(probe.localFrame(today))
            #expect(abs(frame.midY - todayFrame.midY) <= 2, "not one row at \(width)")
        }
    }
}
