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

    static func make(width: CGFloat = 1372) async throws -> ReachDragPage {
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
        fixture.appState.calendarPageDay = Calendar.current.startOfDay(for: event.startDate)
        let model = CalendarScreenModel(store: nil)
        let now = event.startDate.addingTimeInterval(-3600)
        let input = CalendarPageRenderInput(now: now, events: [event])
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

    func mouse(_ type: NSEvent.EventType, _ point: CGPoint) async throws {
        let height = probe.window.contentView?.bounds.height ?? 0
        let event = try #require(NSEvent.mouseEvent(
            with: type, location: NSPoint(x: point.x, y: height - point.y), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
            context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1))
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
