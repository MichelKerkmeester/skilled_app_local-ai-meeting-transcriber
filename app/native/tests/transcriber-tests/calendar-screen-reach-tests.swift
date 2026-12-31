// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Reach Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Whether the new Calendar page can be used in a small window, at large zoom, with the keyboard
// alone and by a screen reader. Keys are sent to a hidden window, never to the Mac's own.
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
private final class ProposalSpy: CalendarCommitGate {
    let model: CalendarScreenModel
    var proposals: [CalendarEditProposal] = []

    init(model: CalendarScreenModel) { self.model = model }

    func submit(_ proposal: CalendarEditProposal) {
        proposals.append(proposal)
        model.pending.append(proposal)
    }

    func undo() {}
}

@MainActor
@Suite("CalendarReach keys", .serialized)
struct CalendarReachKeyTests {
    fileprivate static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
    }

    fileprivate static var event: UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: "weekly", title: "Quillet weekly sync", startDate: date(10, 14), endDate: date(10, 14, 45),
            isAllDay: false, source: .eventKit, calendarID: "home")
        event.canModify = true
        return event
    }

    fileprivate static var input: CalendarPageRenderInput {
        var input = CalendarPageRenderInput(now: date(10, 13, 35))
        input.events = [event]
        return input
    }

    @Test("each typed key does its job, and the open picker keeps all but today")
    func typedKeys() {
        let expected: [(String, CalendarScreenKeyAction)] = [
            ("c", .newEvent), ("t", .shared(.goToday)), ("d", .shared(.setSegment(.day))),
            ("w", .shared(.setSegment(.week))), ("m", .shared(.setSegment(.month))), ("j", .step(-1)),
            ("k", .step(1)), ("1", .days(1)), ("9", .days(9)), ("/", .search), ("?", .shortcuts),
            ("[", .toggleColumn), ("]", .togglePanel),
        ]
        for (text, action) in expected {
            #expect(CalendarScreenKeyLogic.action(typedText: text, mode: .week, pickerOpen: false) == action, "\(text)")
        }
        for text in ["0", "x", "12"] {
            #expect(CalendarScreenKeyLogic.action(typedText: text, mode: .week, pickerOpen: false) == nil, "\(text)")
        }
        for text in ["c", "j", "3", "/"] {
            #expect(CalendarScreenKeyLogic.action(typedText: text, mode: .week, pickerOpen: true) == nil, "\(text)")
        }
    }

    @Test("N chooses the next block, and B or shift-N the one before")
    func nextAndPreviousKeys() {
        #expect(CalendarScreenKeyLogic.action(typedText: "n", mode: .week, pickerOpen: false) == .chooseBlock(forward: true))
        #expect(CalendarScreenKeyLogic.action(typedText: "N", mode: .week, pickerOpen: false) == .chooseBlock(forward: false))
        #expect(CalendarScreenKeyLogic.action(typedText: "b", mode: .week, pickerOpen: false) == .chooseBlock(forward: false))
        #expect(CalendarScreenKeyLogic.action(typedText: "B", mode: .week, pickerOpen: false) == .chooseBlock(forward: false))
        // The open picker keeps its own keys.
        for text in ["n", "N", "b", "B"] {
            #expect(CalendarScreenKeyLogic.action(typedText: text, mode: .week, pickerOpen: true) == nil, "\(text)")
        }
    }

    private func command(
        _ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus = .none,
        mode: CalendarScreenMode = .week, picker: Bool = false
    ) -> CalendarScreenKeyAction? {
        CalendarScreenKeyLogic.action(command: command, focus: focus, mode: mode, pickerOpen: picker, paneOpen: true)
    }

    @Test("the arrows, Return, Delete and the Command keys each do their job")
    func commandKeys() {
        func key(_ key: TranscriberShortcut.Key, _ modifiers: TranscriberShortcut.Modifiers = []) -> TranscriberListCommand {
            .shortcut(TranscriberShortcut(key: key, modifiers))
        }
        #expect(command(key(.leftArrow)) == .shared(.previousPeriod))
        #expect(command(key(.rightArrow), mode: .day) == .shared(.nextDay))
        #expect(command(.moveDown) == .chooseBlock(forward: true))
        #expect(command(.moveUp, mode: .day) == .chooseBlock(forward: false))
        #expect(command(.moveDown, mode: .month) == .shared(.moveChoice(days: 7)))
        #expect(command(.activate) == .shared(.openChosen))
        #expect(command(.activate, mode: .month) == .shared(.openDay))
        #expect(command(.escape) == .shared(.closePane))
        #expect(command(key(.delete)) == .delete)
        #expect(command(key(.upArrow, .command)) == .move(minutes: -15, days: 0))
        #expect(command(key(.rightArrow, .command)) == .move(minutes: 0, days: 1))
        #expect(command(key(.downArrow, [.command, .shift])) == .lengthen(minutes: 15))
        #expect(command(.shortcut(TranscriberShortcut("t", .command))) == .shared(.joinNext))
        #expect(command(.shortcut(MeetingsBottomEdge.actionsShortcut)) == .shared(.toggleActions))
        #expect(command(.shortcut(MeetingsBottomEdge.askShortcut)) == .shared(.ask))
    }

    @Test("the arrows move the open picker and Return takes its day")
    func pickerKeys() {
        #expect(command(.shortcut(.leftArrow), picker: true) == .shared(.movePicker(days: -1)))
        #expect(command(.moveDown, picker: true) == .shared(.movePicker(days: 7)))
        #expect(command(.activate, picker: true) == .shared(.commitPicker))
        #expect(command(.escape, picker: true) == .shared(.closePicker))
    }

    @Test("no key that edits text fires while a field holds the keyboard", arguments: [
        TranscriberKeyRouting.Focus.singleLineField, .multiLineEditor,
    ])
    func fieldKeepsItsKeys(focus: TranscriberKeyRouting.Focus) {
        let editing: [TranscriberListCommand] = [
            .moveUp, .moveDown, .activate, .shortcut(.leftArrow), .shortcut(.rightArrow),
            .shortcut(TranscriberShortcut(key: .delete)),
            .shortcut(TranscriberShortcut(key: .leftArrow, .command)),
            .shortcut(TranscriberShortcut(key: .downArrow, [.command, .shift])),
        ]
        for key in editing {
            #expect(command(key, focus: focus, mode: .month) == nil, "\(key)")
        }
        #expect(command(.escape, focus: focus) == .shared(.closePane))
        #expect(command(.shortcut(MeetingsBottomEdge.actionsShortcut), focus: focus) == .shared(.toggleActions))
    }

    private func press(_ text: String, keyCode: UInt16, _ flags: NSEvent.ModifierFlags = [], in window: NSWindow) throws {
        let event = try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: flags,
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber, context: nil,
            characters: text, charactersIgnoringModifiers: text, isARepeat: false, keyCode: keyCode))
        NSApp.sendEvent(event)
    }

    @Test("keys pressed in the page change its view, choose, make and search")
    func keysReachThePage() async throws {
        let fixture = try Fixture.make()
        fixture.appState.calendarPageDay = Self.date(10)
        let model = CalendarScreenModel(store: nil)
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, Self.input.now)
                .environment(\.calendarPageRenderInput, Self.input),
            width: 1372, height: 900, actsAsKey: true)
        defer { probe.close() }
        await probe.settle()
        _ = probe.window.makeFirstResponder(nil)

        try press("3", keyCode: 20, in: probe.window)
        #expect(model.mode == .days(3))
        try press("w", keyCode: 13, in: probe.window)
        #expect(model.mode == .week)
        try press("k", keyCode: 40, in: probe.window)
        #expect(fixture.appState.calendarPageDay == Self.date(17))
        try press("j", keyCode: 38, in: probe.window)
        #expect(fixture.appState.calendarPageDay == Self.date(10))
        await probe.settle()
        try press("\u{F701}", keyCode: 125, [.function, .numericPad], in: probe.window)
        #expect(model.chosenBlockID == .event(CalendarAnswers.key(Self.event)))
        await probe.settle()
        try press("[", keyCode: 33, in: probe.window)
        #expect(model.isColumnHidden)
        await probe.settle()
        try press("/", keyCode: 44, in: probe.window)
        #expect(!model.isColumnHidden)
        await probe.settle()
        #expect(probe.isTypingTarget)
        // The caret is in the search field now, so a letter is text.
        try press("m", keyCode: 46, in: probe.window)
        #expect(model.mode == .week)
        _ = probe.window.makeFirstResponder(nil)
        await probe.settle()
        try press("c", keyCode: 8, in: probe.window)
        #expect(model.holdsDraft)
        model.clearChoice()
        _ = probe.window.makeFirstResponder(nil)
        model.isPickerOpen = true
        await probe.settle()
        try press("\u{F703}", keyCode: 124, [.function, .numericPad], in: probe.window)
        #expect(model.pickerDay == Self.date(11))
        #expect(fixture.appState.calendarPageDay == Self.date(10))
        try press("\r", keyCode: 36, in: probe.window)
        #expect(!model.isPickerOpen && fixture.appState.calendarPageDay == Self.date(11))
    }

    private func actions(_ model: CalendarScreenModel, _ spy: ProposalSpy, _ fixture: Fixture,
                         input: CalendarPageRenderInput? = nil) -> CalendarScreenActions {
        let input = input ?? Self.input
        var data = CalendarScreenData(inputs: input.inputs(), recordedLanded: true, eventsLanded: true)
        data.allDayEvents = []
        return CalendarScreenActions(context: CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: spy,
            span: CalendarScreenSpan.make(mode: .week, anchor: Self.date(10), gridWidth: 900, calendar: .current),
            data: data, now: Self.input.now))
    }

    @Test("Return on a chosen event without a link adds it to the meetings")
    func returnAddsAnEventWithoutALink() throws {
        let fixture = try Fixture.make()
        let model = CalendarScreenModel(store: nil)
        let actions = actions(model, ProposalSpy(model: model), fixture)
        actions.chooseBlock(forward: true)
        let count = { try fixture.store.recentMeetings(limit: 500).filter { $0.title == Self.event.title }.count }
        let before = try count()
        #expect(actions.openChosen())
        #expect(try count() == before + 1)
    }

    @Test("an invitation chosen with the keyboard is answered from its rows, through the gate")
    func keyboardAnswers() throws {
        let fixture = try Fixture.make()
        var event = UnifiedCalendarEvent(
            id: "invited", title: "Orvel budget review", startDate: Self.date(11, 14), endDate: Self.date(11, 15),
            isAllDay: false, source: .googleCalendar, calendarID: "work")
        event.accountID = "invented-account"
        event.myResponse = .needsAction
        fixture.appState.calendarAccountWriteConsent["invented-account"] = true
        defer { fixture.appState.calendarAccountWriteConsent["invented-account"] = nil }
        var input = CalendarPageRenderInput(now: Self.input.now)
        input.events = [event]
        let model = CalendarScreenModel(store: nil)
        let spy = ProposalSpy(model: model)
        let actions = actions(model, spy, fixture, input: input)
        actions.chooseBlock(forward: true)
        let rows = actions.chosenSections().flatMap(\.actions)
        try #require(rows.first { $0.id == "answer-\(CalendarCopy.EventEditor.yes)" }).perform()
        #expect(spy.proposals.map(\.kind) == [.answer])
        #expect(spy.proposals.first?.response == .accepted)
    }

    @Test("the chosen event is moved, resized and deleted through the gate, one step after the other")
    func keyboardChangesGoThroughTheGate() throws {
        let fixture = try Fixture.make()
        let model = CalendarScreenModel(store: nil)
        let spy = ProposalSpy(model: model)
        let actions = actions(model, spy, fixture)
        #expect(!actions.move(minutes: 15, days: 0))
        actions.chooseBlock(forward: true)
        #expect(actions.move(minutes: 15, days: 0))
        #expect(actions.move(minutes: 15, days: 1))
        #expect(spy.proposals.map(\.kind) == [.move, .move])
        #expect(spy.proposals.last?.new == CalendarEditSlot(start: Self.date(11, 14, 30), end: Self.date(11, 15, 15)))
        #expect(spy.proposals.last?.old == CalendarEditSlot(start: Self.date(10, 14), end: Self.date(10, 14, 45)))
        model.pending = []
        #expect(actions.lengthen(minutes: 15))
        #expect(spy.proposals.last?.kind == .resize)
        #expect(spy.proposals.last?.new?.end == Self.date(10, 15))
        // An end that would not leave a quarter of an hour asks for nothing.
        model.pending = []
        let count = spy.proposals.count
        #expect(actions.lengthen(minutes: -45))
        #expect(spy.proposals.count == count)
        #expect(actions.delete())
        #expect(spy.proposals.last?.kind == .delete)
        let rows = actions.chosenSections().flatMap(\.actions).map(\.id)
        #expect(rows.contains("move-later") && rows.contains("longer") && rows.contains("delete"))
        #expect(rows.contains("duplicate"))
    }
}

@MainActor
@Suite("CalendarReach widths", .serialized)
struct CalendarReachWidthTests {
    @Test("a very narrow page shows three days, a wider one as many as fit")
    func threeDays() {
        func days(_ pageWidth: CGFloat) -> Int {
            let room = CalendarScreenLayout.roomForDays(pageWidth, pageWidth: pageWidth, factor: 1)
            return CalendarScreenSpan.make(
                mode: .week, anchor: CalendarReachKeyTests.date(10), gridWidth: Double(room), calendar: .current).days.count
        }
        #expect(days(520 - 68) == 3)
        #expect(days(760 - 68) == 7)
        #expect(days(600) == 6)
    }

    @Test("a narrow month cell gives its line to the title, a wide one keeps the start")
    func narrowMonthLine() {
        func keeps(_ width: CGFloat) -> Bool {
            TranscriberEventCardLineLayout.rowKeepsStart(
                title: "Quillet weekly sync", startText: "14:00", availableWidth: width,
                titleSize: TranscriberStep.text13, titleWeight: .medium)
        }
        #expect(!keeps(75))
        #expect(keeps(120))
    }

    @Test("the view menu says how many days stand where the week has no room")
    func viewTitle() {
        #expect(CalendarScreenHead.viewTitle(mode: .week, shownDays: 7) == nil)
        #expect(CalendarScreenHead.viewTitle(mode: .week, shownDays: 3) == "3 days")
        #expect(CalendarScreenHead.viewTitle(mode: .days(4), shownDays: 4) == "4 days")
        #expect(CalendarScreenHead.viewTitle(mode: .days(9), shownDays: 1) == "Day")
        #expect(CalendarScreenHead.viewTitle(mode: .month, shownDays: 35) == nil)
    }

    @Test("a folded strip stays folded")
    func stripStaysFolded() {
        let store = UserDefaults(suiteName: "calendar-reach-\(UUID().uuidString)")!
        #expect(!CalendarScreenModel(store: store).isStripFolded)
        CalendarScreenModel(store: store).setStripFolded(true)
        #expect(CalendarScreenModel(store: store).isStripFolded)
    }

    @Test("a shut picker forgets the day its arrows stood on")
    func pickerForgets() {
        let model = CalendarScreenModel(store: nil)
        model.isPickerOpen = true
        model.pickerDay = CalendarReachKeyTests.date(12)
        model.isPickerOpen = false
        #expect(model.pickerDay == nil)
    }

    @Test("at every width the head keeps each control whole, apart and in reach", arguments: [
        520.0, 760, 1024, 1440, 1920, 2560,
    ], [TranscriberZoomStep.percent100, .percent150])
    func headAtEveryWidth(window: Double, zoom: TranscriberZoomStep) async throws {
        let previous = TranscriberTheme.zoom.step
        TranscriberTheme.zoom.set(zoom)
        defer { TranscriberTheme.zoom.set(previous) }
        let fixture = try Fixture.make()
        fixture.appState.calendarPageDay = CalendarReachKeyTests.date(10)
        let width = window - 68 * Double(zoom.factor)
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller,
                           model: CalendarScreenModel(store: nil))
                .environment(\.calendarPageNow, CalendarReachKeyTests.input.now)
                .environment(\.calendarPageRenderInput, CalendarReachKeyTests.input),
            width: width, height: 900)
        defer { probe.close() }
        await probe.settle()

        let headHeight = rem(CalendarScreenLayout.headHeight)
        let names = [
            CalendarScreenCopy.showColumn, CalendarScreenCopy.hideColumn, CalendarScreenCopy.showPanel,
            CalendarScreenCopy.hidePanel, CalendarScreenCopy.ask, CalendarScreenCopy.actions,
            CalendarCopy.Shared.today, CalendarCopy.Page.previousWeek, CalendarCopy.Page.nextWeek,
        ]
        var frames: [String: CGRect] = [:]
        for node in probe.nodes {
            guard let label = node.label, let frame = probe.localFrame(node), frame.minY < headHeight,
                  names.contains(label) || label.hasPrefix(CalendarCopy.Page.chooseADay),
                  frames[label] == nil else { continue }
            frames[label] = frame
        }
        #expect(frames.keys.contains { $0.hasPrefix(CalendarCopy.Page.chooseADay) }, "title")
        #expect(frames[CalendarScreenCopy.actions] != nil, "actions")
        #expect(frames[CalendarScreenCopy.showColumn] != nil || frames[CalendarScreenCopy.hideColumn] != nil)
        for (name, frame) in frames {
            #expect(frame.minX >= -1 && frame.maxX <= width + 1, "\(name) at \(frame) in \(width)")
        }
        let ordered = frames.sorted { $0.value.minX < $1.value.minX }
        for (left, right) in zip(ordered, ordered.dropFirst()) where left.value.maxY > right.value.minY {
            #expect(left.value.maxX <= right.value.minX + 2, "\(left.key) over \(right.key)")
        }
    }

    @Test("a screen reader finds the title, the days, the events and the column by name")
    func spokenPage() async throws {
        let fixture = try Fixture.make()
        fixture.appState.calendarPageDay = CalendarReachKeyTests.date(10)
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller,
                           model: CalendarScreenModel(store: nil))
                .environment(\.calendarPageNow, CalendarReachKeyTests.input.now)
                .environment(\.calendarPageRenderInput, CalendarReachKeyTests.input),
            width: 1372, height: 900)
        defer { probe.close() }
        await probe.settle()
        let labels = probe.nodes.compactMap(\.label)
        #expect(labels.contains { $0.hasPrefix(CalendarCopy.Page.chooseADay) })
        #expect(labels.contains { $0.contains("10 December 2026") || $0.contains("December 10, 2026") })
        #expect(labels.contains { $0.hasPrefix("Quillet weekly sync, ") && $0.contains("14:00") })
        #expect(labels.contains(CalendarScreenCopy.columnAreaLabel))
        #expect(labels.contains(CalendarScreenCopy.panelAreaLabel))
    }

    @Test("a screen reader finds the month's days, the picker's days and the all day events by name")
    func spokenMonthPickerStrip() async throws {
        let fixture = try Fixture.make()
        fixture.appState.calendarPageDay = CalendarReachKeyTests.date(10)
        let model = CalendarScreenModel(store: nil)
        let away = UnifiedCalendarEvent(
            id: "away", title: "Sam away from the office", startDate: CalendarReachKeyTests.date(9),
            endDate: CalendarReachKeyTests.date(10), isAllDay: true, source: .eventKit, calendarID: "home")
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, CalendarReachKeyTests.input.now)
                .environment(\.calendarPageRenderInput, CalendarReachKeyTests.input)
                .environment(\.calendarScreenAllDayEvents, [away]),
            width: 956, height: 900)
        defer { probe.close() }
        await probe.settle()
        #expect(probe.nodes.compactMap(\.label).contains { $0.contains("Sam away from the office") })
        model.isPickerOpen = true
        await probe.settle()
        #expect(probe.node(label: "Choose a day") != nil)
        model.isPickerOpen = false
        model.mode = .month
        await probe.settle()
        #expect(probe.nodes.compactMap(\.label).contains {
            ($0.contains("10 December 2026") || $0.contains("December 10, 2026")) && $0.contains("1")
        })
        #expect(probe.nodes.compactMap(\.label).contains { $0.hasPrefix("Quillet weekly sync, ") })
    }
}
