// ───────────────────────────────────────────────────────────────
// MODULE: Pick Dates Panel Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import ObjectiveC
import SwiftUI
import Testing
@testable import TranscriberApp

@Suite("Meetings area Pick dates panel", .serialized)
@MainActor
struct MeetingsAreaPickDatesTests {
    private final class Picks {
        var made: [(first: Date, last: Date)] = []
    }

    private enum Key {
        case left, right, up, down, returnKey, escape

        var event: (characters: String, code: UInt16, modifiers: NSEvent.ModifierFlags) {
            switch self {
            case .left: return ("\u{F702}", 123, [])
            case .right: return ("\u{F703}", 124, [])
            case .down: return ("\u{F701}", 125, [])
            case .up: return ("\u{F700}", 126, [])
            case .returnKey: return ("\r", 36, [])
            case .escape: return ("\u{1B}", 53, [])
            }
        }
    }

    private let calendar = TranscriberCalendarLogic.localeCalendar(Locale(identifier: "en_GB"))

    private func day(_ month: Int, _ number: Int) -> Date {
        calendar.date(from: DateComponents(year: 2025, month: month, day: number))!
    }

    private func keyDown(_ key: Key, in window: NSWindow) throws -> NSEvent {
        let event = key.event
        return try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: event.modifiers,
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: window.windowNumber,
            context: nil, characters: event.characters, charactersIgnoringModifiers: event.characters,
            isARepeat: false, keyCode: event.code))
    }

    /// Sends a key to the hosted window, as the application does for its key window.
    private func press(_ key: Key, in probe: RenderedViewProbe<some View>) async throws {
        probe.window.sendEvent(try keyDown(key, in: probe.window))
        await probe.settle(3)
    }

    private func page(from: Date, picks: Picks) -> RenderedViewProbe<some View> {
        ordered(RenderedViewProbe(
            TranscriberRangeCalendarPage(first: from, last: from, locale: Locale(identifier: "en_GB"),
                                         now: { from }) { first, last in picks.made.append((first, last)) },
            width: 300, height: 400, actsAsKey: true))
    }

    /// A click reaches a control only in a window that is ordered in, here one nobody can see.
    private func ordered<Content: View>(_ probe: RenderedViewProbe<Content>) -> RenderedViewProbe<Content> {
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        return probe
    }

    /// One real click on the middle of a control of the hosted window.
    private func click(_ label: String, in probe: RenderedViewProbe<some View>) async throws {
        // The panel as a whole carries the back row's name too, so the smallest match is the control.
        let named = probe.nodes.filter { $0.label == label && $0.frame.height > 0 }
        let frame = try #require(named.min { $0.frame.height < $1.frame.height }, "nothing named \(label)").frame
        let point = probe.window.convertPoint(fromScreen: NSPoint(x: frame.midX, y: frame.midY))
        for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
            probe.window.sendEvent(try #require(NSEvent.mouseEvent(
                with: type, location: point, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1)))
        }
        await probe.settle(12)
    }

    /// A key through the application, where the key monitors of the page and of a menu stand first.
    private func send(_ key: Key, to window: NSWindow, settling probe: RenderedViewProbe<some View>) async throws {
        NSApp.sendEvent(try keyDown(key, in: window))
        await probe.settle(6)
    }

    /// A key to the open menu as AppKit hands it over: through the application, where the menu's
    /// key monitor stands, and then to the menu's window. The application sends no key to a window
    /// while it is not active, so the second step is done here. Escape ends at the monitor.
    private func send(_ key: Key, toMenu window: NSWindow, settling probe: RenderedViewProbe<some View>)
        async throws {
        let event = try keyDown(key, in: window)
        NSApp.sendEvent(event)
        if key != .escape { window.sendEvent(event) }
        await probe.settle(6)
    }

    /// The test application is never the active one, so a menu's window is told it holds the
    /// keyboard, as it does when a person opens the menu. Returns the undo.
    private func keyMenuWindows() throws -> () -> Void {
        let selector = #selector(getter: NSWindow.isKeyWindow)
        let inherited = try #require(class_getInstanceMethod(TranscriberMenuPanelWindow.self, selector))
        let original = method_getImplementation(inherited)
        let types = method_getTypeEncoding(inherited)
        let yes: @convention(block) (AnyObject) -> Bool = { _ in true }
        class_replaceMethod(TranscriberMenuPanelWindow.self, selector, imp_implementationWithBlock(yes), types)
        return { class_replaceMethod(TranscriberMenuPanelWindow.self, selector, original, types) }
    }

    /// The Meetings page over invented meetings, with its Actions panel walked down to Pick dates
    /// when a range is given.
    private func meetings(_ library: SampleLibrary, commandK picked: MeetingDateRange? = nil)
        -> RenderedViewProbe<some View> {
        library.controller.showMeetingsHome(folderID: nil)
        return ordered(RenderedViewProbe(
            MeetingsView(appState: library.controller.appState, controller: library.controller)
                .environment(\.meetingsFolderBrowserRender, MeetingsFolderBrowserRenderState())
                .environment(\.meetingsListOpenPanel, picked == nil ? MeetingsListOpenPanel.none : .actions)
                .environment(\.meetingsListPanelSteps, picked == nil ? [] : ["range", "range-pick"])
                .environment(\.meetingsListPickedDates, picked)
                .defaultAppStorage(UserDefaults(suiteName: library.support.lastPathComponent) ?? .standard),
            width: 1000, height: 760, actsAsKey: true))
    }

    /// The chip the page shows while these days filter it.
    private func chip(_ first: Date, _ last: Date) -> String {
        MeetingsCopy.Controls.removeFilter(MeetingDateRange(first, last).label())
    }

    @Test("In the Filter menu the arrows and Return reach the calendar and filter the page")
    func filterMenuKeys() async throws {
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = meetings(library)
        let unkey = try keyMenuWindows()
        defer {
            unkey()
            TranscriberMenuPanelHost.shared.close(notify: false)
            probe.close()
        }
        await probe.settle(20)
        #expect(TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meetings.filter" }, in: probe.window))
        await probe.settle(12)
        #expect(TranscriberMenuPanelHost.shared.run(actionID: "range"))
        await probe.settle(12)
        #expect(TranscriberMenuPanelHost.shared.run(actionID: "range-pick"))
        await probe.settle(20)
        let window = try #require(TranscriberMenuPanelHost.shared.window)
        NotificationCenter.default.post(name: NSWindow.didBecomeKeyNotification, object: window)
        await probe.settle(12)
        let today = Calendar.current.startOfDay(for: Date())
        let yesterday = try #require(Calendar.current.date(byAdding: .day, value: -1, to: today))
        // The grid takes the keyboard late in a window nobody sees.
        for _ in 0..<40 where probe.node(label: chip(today, today)) == nil {
            try await send(.returnKey, toMenu: window, settling: probe)
        }
        #expect(probe.node(label: chip(today, today)) != nil, "Return picked no day")
        try await send(.left, toMenu: window, settling: probe)
        try await send(.returnKey, toMenu: window, settling: probe)
        #expect(probe.node(label: chip(yesterday, today)) != nil, "the arrow moved no day")
        // Escape is the menu's own key there: it leaves the calendar for the list of ranges.
        let menu = TranscriberMenuPanelHost.shared
        let before = "open \(menu.isOpen), page \(menu.currentPageTitle ?? "none")"
        try await send(.escape, toMenu: window, settling: probe)
        let after = "open \(menu.isOpen), page \(menu.currentPageTitle ?? "none")"
        #expect(menu.run(actionID: "range-pick"), "Escape did not step back: before \(before), after \(after)")
    }

    @Test("In Command-K Next month takes the keyboard's day along, and arrows and Return pick there")
    func commandKMonthArrow() async throws {
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = meetings(library, commandK: MeetingDateRange(day(10, 15), day(10, 15)))
        defer { probe.close() }
        await probe.settle(20)
        try await click("Next month", in: probe)
        for _ in 0..<40 where probe.node(label: chip(day(10, 15), day(10, 15))) != nil {
            try await send(.returnKey, to: probe.window, settling: probe)
        }
        #expect(probe.node(label: chip(day(11, 15), day(11, 15))) != nil, "Return picked a day nobody sees")
        try await send(.right, to: probe.window, settling: probe)
        try await send(.returnKey, to: probe.window, settling: probe)
        #expect(probe.node(label: chip(day(11, 15), day(11, 16))) != nil)
    }

    @Test("A day clicked in the month beside goes along too when a month arrow is pressed")
    func neighbourDayThenMonthArrow() async throws {
        let picks = Picks()
        let probe = page(from: day(10, 15), picks: picks)
        defer { probe.close() }
        await probe.settle(12)
        let locale = Locale(identifier: "en_GB")
        try await click(TranscriberCalendarLogic.fullDateLabel(day(9, 29), calendar: calendar, locale: locale),
                        in: probe)
        try await click("Next month", in: probe)
        try await press(.right, in: probe)
        try await press(.returnKey, in: probe)
        #expect(picks.made.last?.last == day(11, 30))
    }

    @Test("A click on the back arrow of the calendar steps back a page, and again to the first")
    func commandKBackArrow() async throws {
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        let probe = meetings(library, commandK: MeetingDateRange(day(10, 15), day(10, 15)))
        defer { probe.close() }
        await probe.settle(20)
        try await click("Back to Pick dates", in: probe)
        #expect(probe.strings.contains("Back to Date range"))
        #expect(!probe.strings.contains("Back to Pick dates"))
        try await click("Back to Date range", in: probe)
        #expect(!probe.strings.contains("Back to Date range"))
    }

    @Test("Every action panel that can open a page also takes a click on its back row")
    func everyPanelStepsBack() throws {
        let sources = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .appendingPathComponent("../../sources/native-app").standardizedFileURL
        let files = try #require(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        var checked = 0
        for case let file as URL in files where file.pathExtension == "swift" {
            let text = try String(contentsOf: file, encoding: .utf8)
            // Each call is read to its own end, because its arguments name other panel types too.
            for start in text.ranges(of: "TranscriberActionPanel") {
                let piece = text[start.upperBound...]
                guard piece.hasPrefix("(") || piece.hasPrefix("Overlay(") else { continue }
                var depth = 0
                var call = ""
                for character in piece {
                    call.append(character)
                    if character == "(" { depth += 1 }
                    if character == ")" { depth -= 1; if depth == 0 { break } }
                }
                guard call.contains("pageTitle:") else { continue }
                checked += 1
                #expect(call.contains("onBack:"), "\(file.lastPathComponent) draws a back row that does nothing")
            }
        }
        #expect(checked >= 12)
    }

    @Test("An end of the range keeps the keyboard ring, and today is outlined only when nothing else marks it")
    func dayMarks() {
        let end = TranscriberRangeDayMarks(isEnd: true, isInside: true, isKeyboardDay: true, isToday: true)
        #expect(end.disc && end.ring && !end.band && !end.today)
        let between = TranscriberRangeDayMarks(isEnd: false, isInside: true, isKeyboardDay: false, isToday: true)
        #expect(between.band && between.today && !between.ring && !between.disc)
    }

    @Test("The first and last week show the days of the months beside them, and they can be picked")
    func neighbourDays() async throws {
        let picks = Picks()
        let probe = page(from: day(10, 1), picks: picks)
        defer { probe.close() }
        await probe.settle(12)
        let label = TranscriberCalendarLogic.fullDateLabel(day(9, 29), calendar: calendar, locale: Locale(identifier: "en_GB"))
        #expect(probe.node(label: label) != nil)
    }

    @Test("The arrows and Return reach every day of a month and go on into the next")
    func keyboardReachesEveryDay() async throws {
        let picks = Picks()
        let probe = page(from: day(10, 1), picks: picks)
        defer { probe.close() }
        await probe.settle(12)
        // The grid asks for the keyboard as it appears, which a hidden window grants late.
        for _ in 0..<60 where picks.made.isEmpty { try await press(.returnKey, in: probe) }
        #expect(picks.made.count == 1, "the calendar never took the keyboard")
        for _ in 2...31 {
            try await press(.right, in: probe)
            try await press(.returnKey, in: probe)
        }
        #expect(picks.made.map(\.last) == (1...31).map { day(10, $0) })
        // A week down, a week up and a day left, across the turn of the month.
        for (key, expected) in [(Key.down, day(11, 7)), (.up, day(10, 31)), (.left, day(10, 30))] {
            picks.made = []
            try await press(key, in: probe)
            try await press(.returnKey, in: probe)
            let made = try #require(picks.made.last)
            #expect(made.first == expected || made.last == expected)
        }
    }

    @Test("In the Filter menu Pick dates opens the calendar in the same panel, and the menu stays up")
    func filterMenuOpensThePage() {
        var row = TranscriberAction(id: "range-pick", title: "Pick dates…", symbol: "calendar")
        row.customPage = TranscriberActionCustomPage(width: TranscriberRangeCalendarPage.width) { AnyView(EmptyView()) }
        let model = TranscriberMenuPanelModel(request: TranscriberMenuPanelRequest(
            title: "Filter", sections: [TranscriberActionSection(id: "date", actions: [row])], variant: .list))
        var closed = false
        model.onLeaf = { _ in closed = true }
        model.run(row)
        #expect(!closed)
        #expect(model.pageTitle == "Pick dates")
        #expect(model.panelWidth == TranscriberRangeCalendarPage.width)
    }

    @Test("On a page that draws itself the panel keeps only Escape, so arrows and Return reach the calendar")
    func panelLeavesKeysToThePage() {
        var row = TranscriberAction(id: "range-pick", title: "Pick dates…", symbol: "calendar")
        row.customPage = TranscriberActionCustomPage(width: TranscriberRangeCalendarPage.width) { AnyView(EmptyView()) }
        var panel = TranscriberActionPanelState()
        panel.open()
        #expect(panel.keeps(.moveDown) && panel.keeps(.activate))
        _ = panel.run(row)
        #expect(!panel.keeps(.moveUp) && !panel.keeps(.moveDown) && !panel.keeps(.activate))
        #expect(panel.keeps(.escape))
    }

    @Test("In Command-K Escape steps back from the calendar to Date range")
    func commandKEscape() async throws {
        let library = SampleLibrary.preview()
        defer { try? FileManager.default.removeItem(at: library.support) }
        library.controller.showMeetingsHome(folderID: nil)
        let probe = RenderedViewProbe(
            MeetingsView(appState: library.controller.appState, controller: library.controller)
                .environment(\.meetingsFolderBrowserRender, MeetingsFolderBrowserRenderState())
                .environment(\.meetingsListOpenPanel, .actions)
                .environment(\.meetingsListPanelSteps, ["range", "range-pick"])
                .defaultAppStorage(UserDefaults(suiteName: library.support.lastPathComponent) ?? .standard),
            width: 1000, height: 760)
        defer { probe.close() }
        await probe.settle(20)
        #expect(probe.strings.contains("Back to Pick dates"))
        // Through the application, where the page's own key monitor takes it.
        NSApp.sendEvent(try keyDown(.escape, in: probe.window))
        await probe.settle(12)
        #expect(probe.strings.contains("Back to Date range"))
        #expect(!probe.strings.contains("Back to Pick dates"))
    }
}
