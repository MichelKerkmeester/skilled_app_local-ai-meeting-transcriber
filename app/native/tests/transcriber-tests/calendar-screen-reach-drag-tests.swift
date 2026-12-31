// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Reach Drag Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Keys and drag together on the new Calendar page, in one hidden window that gets its own mouse and
// key events. Writes reach a fake provider only, and every account and event is invented.
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// The whole page over the fake provider's one event, on Monday 11 January 2027.
@MainActor
private struct ReachDragPage {
    let fixture: Fixture
    let model: CalendarScreenModel
    let provider: FakeCalendarProvider
    let probe: RenderedViewProbe<AnyView>
    let event: UnifiedCalendarEvent

    static func make(width: CGFloat = 1372, link: String? = nil, startsIn: TimeInterval = 3600,
                     mode: CalendarScreenMode = .week) async throws -> ReachDragPage {
        let fixture = try Fixture.make()
        let provider = FakeCalendarProvider()
        fixture.controller.calendarAccountStore = CalendarAccountStore(
            defaults: nil, initialAccounts: [WriteFixture.google])
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [WriteFixture.google.id: true])
        fixture.controller.refreshCalendarAccounts()
        fixture.controller.calendarScreenWriter = WriteFixture.writer(provider)
        provider.events["evt1"] = WriteFixture.googleEvent()
        var event = WriteFixture.unified(google: provider.events["evt1"]!)
        // The account was asked with leave to write, so the event is one's own to change.
        event.canModify = true
        event.meetingURL = link.flatMap(URL.init(string:))
        fixture.appState.calendarPageDay = Calendar.current.startOfDay(for: event.startDate)
        let model = CalendarScreenModel(store: nil)
        model.mode = mode
        let now = event.startDate.addingTimeInterval(-startsIn)
        var input = CalendarPageRenderInput(now: now, events: [event])
        input.monthEvents = [event]
        let probe = RenderedViewProbe(
            AnyView(CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, now)
                .environment(\.calendarPageRenderInput, input)),
            width: width, height: 900)
        await probe.settle()
        // A gesture only hears the mouse in a window that is ordered in. This one is wholly
        // transparent and takes nothing from the real pointer.
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle()
        return ReachDragPage(fixture: fixture, model: model, provider: provider, probe: probe, event: event)
    }

    func block() throws -> CGRect {
        let node = try #require(probe.node(containing: "Sample review, "), "no block")
        return try #require(probe.localFrame(node))
    }

    func mouse(_ type: NSEvent.EventType, _ point: CGPoint, clicks: Int = 1) async throws {
        let height = probe.window.contentView?.bounds.height ?? 0
        let event = try #require(NSEvent.mouseEvent(
            with: type, location: NSPoint(x: point.x, y: height - point.y), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
            context: nil, eventNumber: 0, clickCount: clicks, pressure: type == .leftMouseUp ? 0 : 1))
        probe.window.sendEvent(event)
        await probe.settle(2, milliseconds: 10)
    }

    func drag(from: CGPoint, by offset: CGSize, release: Bool = true) async throws {
        try await mouse(.leftMouseDown, from)
        for step in 1...8 {
            let part = CGFloat(step) / 8
            try await mouse(.leftMouseDragged, CGPoint(x: from.x + offset.width * part, y: from.y + offset.height * part))
        }
        if release { try await mouse(.leftMouseUp, CGPoint(x: from.x + offset.width, y: from.y + offset.height)) }
    }

    func press(_ text: String, _ keyCode: UInt16, _ flags: NSEvent.ModifierFlags = []) async throws {
        let event = try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: flags,
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber, context: nil,
            characters: text, charactersIgnoringModifiers: text, isARepeat: false, keyCode: keyCode))
        NSApp.sendEvent(event)
        await probe.settle()
    }

    /// The height of so many hours, read from the half hour block of the one event.
    func hours(_ count: CGFloat) throws -> CGFloat { count * 2 * (try block().height + 2) }

    func close() { probe.close() }
}

/// The editable text fields of a hosted page, outermost last, so the topmost field is last.
private func editableFields(in probe: RenderedViewProbe<some View>) -> [NSTextField] {
    func all(_ view: NSView) -> [NSTextField] {
        ((view as? NSTextField).map { $0.isEditable ? [$0] : [] } ?? []) + view.subviews.flatMap(all)
    }
    return probe.window.contentView.map(all) ?? []
}

@MainActor
@Suite("CalendarReach drag", .serialized)
struct CalendarReachDragTests {
    private static let down = (text: "\u{F701}", code: UInt16(125))
    private static let right = (text: "\u{F703}", code: UInt16(124))
    private static let arrow: NSEvent.ModifierFlags = [.function, .numericPad]

    private static func start(_ write: FakeCalendarProvider.Request?) -> Date? {
        ((write?.body["start"] as? CalendarFields)?["dateTime"] as? String).flatMap {
            ISO8601DateFormatter().date(from: $0)
        }
    }

    @Test("Escape ends a drag while the keys own the page, and keeps the choice")
    func escape() async throws {
        let page = try await ReachDragPage.make()
        defer { page.close() }
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press(Self.down.text, Self.down.code, Self.arrow)
        let chosen = try #require(page.model.chosenBlockID)
        let block = try page.block()
        try await page.drag(from: CGPoint(x: block.midX, y: block.midY), by: CGSize(width: 0, height: 120),
                            release: false)
        try #require(page.model.drag.preview != nil)
        try await page.press("\u{1B}", 53)
        #expect(page.model.drag.preview == nil)
        #expect(page.model.chosenBlockID == chosen)
        try await page.mouse(.leftMouseUp, CGPoint(x: block.midX, y: block.midY + 120))
        #expect(page.model.pending.isEmpty)
        #expect(page.provider.writes.isEmpty)
        // With no drag in hand the same key answers the page again.
        try await page.press("\u{1B}", 53)
        #expect(page.model.chosenBlockID == nil)
    }

    @Test("a key move right after a drag starts from where the drag left the event")
    func keyAfterDrag() async throws {
        let page = try await ReachDragPage.make()
        defer { page.close() }
        _ = page.probe.window.makeFirstResponder(nil)
        try await page.press(Self.down.text, Self.down.code, Self.arrow)
        let block = try page.block()
        let hour = try page.hours(1)
        try await page.drag(from: CGPoint(x: block.midX, y: block.midY), by: CGSize(width: 0, height: hour))
        try await page.press(Self.down.text, Self.down.code, Self.arrow.union(.command))
        for _ in 0..<100 where page.provider.writes.count < 2 { await page.probe.settle(2, milliseconds: 10) }
        let starts = page.provider.writes.map { Self.start($0) }
        #expect(starts == [page.event.startDate.addingTimeInterval(3600),
                           page.event.startDate.addingTimeInterval(3600 + 15 * 60)])
    }

    @Test("the keys leave the form of a new dragged block alone")
    func formStays() async throws {
        let page = try await ReachDragPage.make()
        defer { page.close() }
        let block = try page.block()
        let hour = try page.hours(1)
        try await page.drag(from: CGPoint(x: block.midX, y: block.maxY + hour),
                            by: CGSize(width: 0, height: hour / 2))
        guard case .draft(let made) = page.model.panelContent else {
            Issue.record("the drag made no draft")
            return
        }
        let day = page.fixture.appState.calendarPageDay
        // First with the caret where the form put it, then with nothing holding the keyboard.
        for inField in [true, false] {
            if !inField { _ = page.probe.window.makeFirstResponder(nil) }
            try await page.press("?", 44, .shift)
            try await page.press(Self.down.text, Self.down.code, Self.arrow)
            try await page.press(Self.down.text, Self.down.code, Self.arrow.union(.command))
            try await page.press(Self.right.text, Self.right.code, Self.arrow)
            guard case .draft(let draft) = page.model.panelContent else {
                Issue.record("a key closed the form, caret in field: \(inField)")
                return
            }
            #expect(draft.event.start == made.event.start && draft.event.end == made.event.end)
            #expect(page.model.chosenBlockID == nil)
            #expect(page.fixture.appState.calendarPageDay == day, "caret in field: \(inField)")
            #expect(page.probe.node(label: CalendarScreenCopy.search) == nil, "the Actions panel opened")
        }
        #expect(page.provider.writes.isEmpty)
    }

    @Test("a resized column still takes a drag to the right day")
    func dragAfterResize() async throws {
        let page = try await ReachDragPage.make()
        defer { page.close() }
        let store = TranscriberPanelWidthStore.live
        store.clear(panel: TranscriberPanelWidthID.calendarColumn)
        defer { store.clear(panel: TranscriberPanelWidthID.calendarColumn) }
        let handle = try #require(page.probe.node(label: CalendarScreenCopy.columnWidth))
        let edge = try #require(page.probe.localFrame(handle))
        let before = try page.block()
        try await page.drag(from: CGPoint(x: edge.midX, y: edge.midY), by: CGSize(width: 60, height: 0))
        await page.probe.settle()
        let block = try page.block()
        #expect(block.minX > before.minX)
        let column = try #require(page.probe.scrollViews.first { $0 === page.model.drag.scrollView }).frame.width
        let step = (column - rem(CalendarScreenLayout.gutter)) / 7
        try await page.drag(from: CGPoint(x: block.midX, y: block.midY), by: CGSize(width: step, height: 0))
        for _ in 0..<100 where page.provider.writes.isEmpty { await page.probe.settle(2, milliseconds: 10) }
        #expect(Self.start(page.provider.writes.first) == page.event.startDate.addingTimeInterval(86_400))
    }

    @Test("at 520 points a drag works with the sides hidden and nothing is dragged through one that is open",
          arguments: [("[", UInt16(33)), ("]", UInt16(30))])
    func narrow(key: (String, UInt16)) async throws {
        let page = try await ReachDragPage.make(width: 520 - 68)
        defer { page.close() }
        _ = page.probe.window.makeFirstResponder(nil)
        let block = try page.block()
        let height = try page.hours(1)
        // The side opens over the grid, at the edge it belongs to.
        try await page.press(key.0, key.1)
        let under = key.0 == "[" ? CGPoint(x: 100, y: block.midY) : CGPoint(x: block.midX, y: block.midY)
        if key.0 == "]" || block.minX < 216 {
            try await page.drag(from: under, by: CGSize(width: 0, height: height))
            #expect(page.model.pending.isEmpty)
            #expect(page.provider.writes.isEmpty)
        }
        try await page.press(key.0, key.1)
        let shown = try page.block()
        try await page.drag(from: CGPoint(x: shown.midX, y: shown.midY), by: CGSize(width: 0, height: height))
        for _ in 0..<100 where page.provider.writes.isEmpty { await page.probe.settle(2, milliseconds: 10) }
        #expect(Self.start(page.provider.writes.first) == page.event.startDate.addingTimeInterval(3600))
    }
}

@MainActor
@Suite("CalendarReach open", .serialized)
struct CalendarReachOpenTests {
    private static let link = "https://meet.example.com/invented"

    private func doublePress(_ page: ReachDragPage, at point: CGPoint) async throws {
        for clicks in [1, 2] {
            try await page.mouse(.leftMouseDown, point, clicks: clicks)
            try await page.mouse(.leftMouseUp, point, clicks: clicks)
        }
        await page.probe.settle()
    }

    private func stored(_ page: ReachDragPage) throws -> Int {
        try page.fixture.store.recentMeetings(limit: 500).filter { $0.title == page.event.title }.count
    }

    @Test("a double press and the screen reader's default action join a coming block, or add it",
          arguments: [false, true])
    func blockOpens(spoken: Bool) async throws {
        for link in [Self.link, nil] {
            let page = try await ReachDragPage.make(link: link)
            defer { page.close() }
            var opened: [URL] = []
            page.fixture.controller.openMeetingURL = { opened.append($0) }
            let before = try stored(page)
            if spoken {
                #expect(try #require(page.probe.node(containing: "Sample review, ")).press())
                await page.probe.settle()
            } else {
                let block = try page.block()
                try await doublePress(page, at: CGPoint(x: block.midX, y: block.midY))
            }
            if link == nil {
                #expect(try stored(page) == before + 1)
                #expect(opened.isEmpty)
            } else {
                #expect(opened.map(\.absoluteString) == [Self.link])
            }
        }
    }

    @Test("Command-T adds a next event without a link to the meetings")
    func joinNextAdds() async throws {
        let page = try await ReachDragPage.make()
        defer { page.close() }
        _ = page.probe.window.makeFirstResponder(nil)
        let before = try stored(page)
        try await page.press("t", 17, .command)
        #expect(try stored(page) == before + 1)
    }

    @Test("the head of a folded week or month joins a meeting that starts soon, and only then",
          arguments: [CalendarScreenMode.week, .month, .day])
    func headJoin(mode: CalendarScreenMode) async throws {
        for (startsIn, soon) in [(600.0, true), (7200.0, false)] {
            let page = try await ReachDragPage.make(width: 956, link: Self.link, startsIn: startsIn, mode: mode)
            defer { page.close() }
            var opened: [URL] = []
            page.fixture.controller.openMeetingURL = { opened.append($0) }
            let button = page.probe.nodes.first {
                ($0.label ?? "").hasSuffix(": Sample review") && ($0.label ?? "").hasPrefix("Join")
            }
            #expect((button != nil) == (soon && mode != .day), "starts in \(startsIn)")
            guard let button else { continue }
            #expect(button.press())
            await page.probe.settle()
            #expect(opened.map(\.absoluteString) == [Self.link])
        }
    }

    @Test("beside the join button the narrowest window keeps its view menu and arrows")
    func headJoinNarrow() async throws {
        let page = try await ReachDragPage.make(width: 452, link: Self.link, startsIn: 600)
        defer { page.close() }
        #expect(page.probe.nodes.contains { ($0.label ?? "").hasPrefix("Join") })
        for label in [CalendarCopy.Page.previousWeek, CalendarCopy.Page.nextWeek, CalendarCopy.Page.view] {
            #expect(page.probe.node(containing: label) != nil, "no \(label)")
        }
    }

    @Test("beside a join button that hides the head's button, Actions and the key C still make a new event")
    func tightJoinKeepsNewEventReachable() async throws {
        var provedHidden = false
        for width in [420.0, 435, 450, 465, 480, 495, 510] {
            let page = try await ReachDragPage.make(width: width, link: Self.link, startsIn: 600)
            defer { page.close() }
            guard page.probe.nodes.contains(where: { ($0.label ?? "").hasPrefix("Join") }) else { continue }
            // Only the form that hides the head's button beside the join button proves the way.
            guard page.probe.node(label: CalendarScreenCopy.newEvent) == nil else { continue }
            provedHidden = true
            _ = page.probe.window.makeFirstResponder(nil)
            try await page.press("c", 8)
            #expect(page.model.holdsDraft, "key C made no new event at \(width)")
            page.model.clearChoice()
            await page.probe.settle()
            // Actions opens on Command-K and lists New event; its row runs the same action.
            _ = page.probe.window.makeFirstResponder(nil)
            try await page.press("k", 40, .command)
            await page.probe.settle()
            #expect(page.probe.strings.contains { $0.contains(CalendarScreenCopy.newEvent) },
                    "the Actions panel lists no New event at \(width)")
            // Narrow the panel to that row and run it with Return, as a person does.
            let field = try #require(editableFields(in: page.probe).last,
                                     "the Actions panel holds no query field at \(width)")
            if field.currentEditor() == nil { #expect(page.probe.window.makeFirstResponder(field)) }
            let editor = try #require(field.currentEditor() as? NSTextView,
                                      "the query field holds no keyboard at \(width)")
            editor.selectAll(nil)
            editor.insertText(CalendarScreenCopy.newEvent, replacementRange: editor.selectedRange())
            await page.probe.settle(12)
            try await page.press("\r", 36)
            await page.probe.settle()
            #expect(page.model.holdsDraft, "Actions made no new event at \(width)")
            // Neither way reads the width, so the first head that hides its button proves both.
            break
        }
        #expect(provedHidden, "no tried width hid the head's button beside the join button")
    }

    @Test("the head of a week that lies ahead joins its first link, and a week that is over offers none")
    func headJoinOtherWeek() async throws {
        // The shown week is the event's, eight days ahead of now or eight days behind it.
        for (startsIn, ahead) in [(8 * 86_400.0, true), (-8 * 86_400.0, false)] {
            let page = try await ReachDragPage.make(width: 956, link: Self.link, startsIn: startsIn)
            defer { page.close() }
            let button = page.probe.nodes.first {
                ($0.label ?? "").hasPrefix("Join") && ($0.label ?? "").hasSuffix(": Sample review")
            }
            #expect((button != nil) == ahead, "ahead \(ahead)")
        }
    }

    @Test("a double press on a month day and Return on the chosen day open that day", arguments: [true, false])
    func monthOpensDay(byPress: Bool) async throws {
        let page = try await ReachDragPage.make(mode: .month)
        defer { page.close() }
        let day = try #require(Calendar.current.date(byAdding: .day, value: 2,
                                                     to: page.fixture.appState.calendarPageDay))
        let label = day.formatted(.dateTime.weekday(.wide).day().month(.wide).year())
        // The small month names its days by date alone, a cell of the month also says what it holds.
        let number = try #require(page.probe.nodes.first {
            ($0.label ?? "").hasPrefix(label) && ($0.label ?? "").contains(CalendarCopy.Month.noMeetings)
        }, "no cell \(label)")
        let frame = try #require(page.probe.localFrame(number))
        // The named element is the whole cell, and its middle holds no line.
        let empty = CGPoint(x: frame.midX, y: frame.midY)
        if byPress {
            try await doublePress(page, at: empty)
        } else {
            try await page.mouse(.leftMouseDown, empty)
            try await page.mouse(.leftMouseUp, empty)
            // A single press is held until it can no longer be the first of two.
            for _ in 0..<100 where page.fixture.appState.calendarPageDay != day { await page.probe.settle(1) }
            _ = page.probe.window.makeFirstResponder(nil)
            try await page.press("\r", 36)
        }
        #expect(page.model.mode == .day)
        #expect(page.fixture.appState.calendarPageDay == day)
    }

    @Test("one press on a suggested person adds them and leaves the caret in the guest field")
    func guestKeepsCaret() async throws {
        let fixture = try Fixture.make()
        let meeting = try fixture.store.insertMeeting(
            title: "Invented earlier talk", calendarEventID: nil,
            startTime: Date(timeIntervalSince1970: 1_790_000_000),
            endTime: Date(timeIntervalSince1970: 1_790_001_800), rawTranscript: "", formattedNotes: "",
            micAudioPath: nil, systemAudioPath: nil)
        try fixture.store.attachCalendarMeetingParticipants(meetingID: meeting, participants: [
            MeetingParticipantDraft(participantIdentifier: "email:nora@example.com", displayName: "Nora Quill",
                                    emailAddress: "nora@example.com"),
        ])
        let model = CalendarScreenModel(store: nil)
        let now = Date(timeIntervalSince1970: 1_800_000_000)
        model.startDraft(in: CalendarEditSlot(start: now, end: now.addingTimeInterval(3600)))
        let context = CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model,
            gate: CalendarScreenCommit(appState: fixture.appState, controller: fixture.controller, model: model),
            span: CalendarScreenSpan.make(mode: .week, anchor: now, gridWidth: 900, calendar: .current),
            data: CalendarScreenData(), now: now)
        let probe = RenderedViewProbe(AnyView(GuestHost(context: context)), width: 320, height: 500)
        defer { probe.close() }
        await probe.settle()
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle()

        func click(_ frame: CGRect) async throws {
            let height = probe.window.contentView?.bounds.height ?? 0
            for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
                let event = try #require(NSEvent.mouseEvent(
                    with: type, location: NSPoint(x: frame.midX, y: height - frame.midY), modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                    context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1))
                probe.window.sendEvent(event)
                await probe.settle(2, milliseconds: 20)
            }
        }
        let field = try #require(probe.node(label: CalendarScreenFormCopy.guestLabel))
        try await click(try #require(probe.localFrame(field)))
        let editor = try #require(probe.window.firstResponder as? NSTextView, "the field took no caret")
        editor.insertText("Nora", replacementRange: editor.selectedRange())
        await probe.settle(20, milliseconds: 25)
        let person = try #require(probe.node(containing: "Nora Quill"), "no suggestion")
        try await click(try #require(probe.localFrame(person)))
        await probe.settle()
        guard case .draft(let draft) = model.panelContent else {
            Issue.record("the form closed")
            return
        }
        #expect(CalendarScreenGuestModel.list(draft).map(\.email) == ["nora@example.com"])
        #expect(probe.isTypingTarget, "the caret left the field: \(probe.responderName)")
    }
}

/// The guest field over the draft of a model, as the form holds it.
private struct GuestHost: View {
    let context: CalendarScreenContext

    var body: some View {
        if case .draft(let draft) = context.model.panelContent {
            CalendarScreenGuestField(context: context, draft: draft, lastTime: [])
                .padding()
                .frame(maxHeight: .infinity, alignment: .top)
        }
    }
}
