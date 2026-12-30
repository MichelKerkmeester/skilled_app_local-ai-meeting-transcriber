// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Drag Write Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The whole way from a drag on the hours to the provider: the gesture in a hidden window, the
// commit gate with its questions, the writer and undo. The provider is the fake of the write tests
// behind its transport, so nothing reaches a network or a calendar.
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

/// The hours of the week of the invented events, with a gate that writes to the fake provider.
@MainActor
private final class DragWriteRig {
    let fixture: Fixture
    let provider = FakeCalendarProvider()
    let model = CalendarScreenModel(store: nil)
    let gate: CalendarScreenCommit
    private var probe: RenderedViewProbe<CalendarScreenGridView>?

    init() throws {
        fixture = try .make()
        let accounts = [WriteFixture.google]
        fixture.controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: accounts)
        fixture.controller.calendarWriteConsentStore = CalendarWriteConsentStore(
            defaults: nil, initialConsent: [WriteFixture.google.id: true])
        fixture.controller.refreshCalendarAccounts()
        fixture.appState.calendarAccountWriteConsent = [WriteFixture.google.id: true]
        gate = CalendarScreenCommit(
            appState: fixture.appState, controller: fixture.controller, model: model,
            writer: WriteFixture.writer(provider), store: nil)
        gate.announce = { _ in }
    }

    /// The invented event, by itself or as one occurrence of a weekly series.
    func event(guests: Bool = false, repeats: Bool = false) -> UnifiedCalendarEvent {
        if repeats {
            provider.events["series1"] = WriteFixture.googleEvent(
                guests: guests, extra: ["id": "series1", "recurrence": ["RRULE:FREQ=WEEKLY"]])
        }
        provider.events["evt1"] = WriteFixture.googleEvent(guests: guests, extra: repeats ? [
            "recurringEventId": "series1", "originalStartTime": ["dateTime": "2027-01-11T10:00:00Z"],
        ] : [:])
        return WriteFixture.unified(google: provider.events["evt1"]!)
    }

    func show(_ event: UnifiedCalendarEvent) async {
        let calendar = Calendar.current
        let anchor = calendar.startOfDay(for: event.startDate)
        fixture.appState.calendarPageDay = anchor
        let context = CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: gate,
            span: CalendarScreenSpan.make(mode: .week, anchor: anchor, gridWidth: 900, calendar: calendar),
            data: CalendarScreenData(
                inputs: CalendarPageInputs(events: [event]), recordedLanded: true, eventsLanded: true),
            now: event.startDate, calendar: calendar)
        let probe = RenderedViewProbe(CalendarScreenGridView(context: context), width: 900, height: 700)
        self.probe = probe
        await probe.settle()
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle()
    }

    func block() throws -> CGRect {
        let probe = try #require(probe)
        let node = try #require(probe.node(containing: "Sample review"))
        return try #require(probe.localFrame(node))
    }

    /// Drags the block two hours down by the mouse and waits for what follows the release.
    func dragDownTwoHours() async throws {
        let probe = try #require(probe)
        let frame = try block()
        let from = CGPoint(x: frame.midX, y: frame.minY + 8)
        let to = CGPoint(x: from.x, y: from.y + 102)
        let height = probe.window.contentView?.bounds.height ?? 0
        let steps: [(NSEvent.EventType, CGPoint)] = [
            (.leftMouseDown, from), (.leftMouseDragged, CGPoint(x: from.x, y: from.y + 50)),
            (.leftMouseDragged, to), (.leftMouseUp, to),
        ]
        for (type, point) in steps {
            let event = try #require(NSEvent.mouseEvent(
                with: type, location: NSPoint(x: point.x, y: height - point.y), modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
            probe.window.sendEvent(event)
            await probe.settle(3, milliseconds: 10)
        }
        await settle()
    }

    func settle() async {
        await gate.work?.value
        await probe?.settle()
    }

    /// When the provider holds the event to start.
    var providerStart: String? { (provider.events["evt1"]?["start"] as? CalendarFields)?["dateTime"] as? String }

    func close() { probe?.close() }
}

@MainActor
@Suite("Calendar screen drag writes", .serialized)
struct CalendarScreenDragWriteTests {
    private static let moved = "2027-01-11T12:00:00Z"

    @Test("a move of one's own event is written once, and undo writes it back")
    func moveAndUndo() async throws {
        let rig = try DragWriteRig()
        defer { rig.close() }
        await rig.show(rig.event())
        try await rig.dragDownTwoHours()
        #expect(rig.gate.question == nil)
        #expect(rig.provider.writes.count == 1)
        #expect(rig.providerStart == Self.moved)
        #expect(rig.model.pending.map(\.new?.start) == [WriteFixture.date(Self.moved)])
        #expect(rig.gate.notice?.canUndo == true)
        rig.gate.undo()
        await rig.settle()
        #expect(rig.provider.writes.count == 2)
        #expect(rig.providerStart == "2027-01-11T10:00:00Z")
    }

    @Test("a move of a series asks which events before anything is written")
    func series() async throws {
        let rig = try DragWriteRig()
        defer { rig.close() }
        await rig.show(rig.event(repeats: true))
        let before = try rig.block()
        try await rig.dragDownTwoHours()
        #expect(rig.provider.writes.isEmpty)
        #expect(rig.gate.question?.title == CalendarQuestionCopy.changeSeries)
        #expect(try rig.block().minY > before.minY + 80, "the block does not wait where it was put")
        rig.gate.answer(.proceed)
        await rig.settle()
        #expect(rig.provider.writes.map(\.path).count == 1)
        #expect(rig.providerStart == Self.moved)
    }

    @Test("a move with guests asks about mail, and cancel puts the block back")
    func guests() async throws {
        let rig = try DragWriteRig()
        defer { rig.close() }
        await rig.show(rig.event(guests: true))
        let before = try rig.block()
        try await rig.dragDownTwoHours()
        #expect(rig.provider.writes.isEmpty)
        #expect(rig.gate.question?.choices.map(\.answer) == [.cancel, .quiet, .send])
        rig.gate.answer(.cancel)
        await rig.settle()
        #expect(rig.provider.writes.isEmpty)
        #expect(rig.model.pending.isEmpty)
        #expect(try rig.block() == before)

        try await rig.dragDownTwoHours()
        rig.gate.answer(.send)
        await rig.settle()
        #expect(rig.provider.writes.map(\.query) == ["sendUpdates=all"])
    }

    @Test("a refused write puts the block back and says so")
    func refused() async throws {
        let rig = try DragWriteRig()
        defer { rig.close() }
        await rig.show(rig.event())
        let before = try rig.block()
        rig.provider.refusesNext = 403
        try await rig.dragDownTwoHours()
        #expect(rig.gate.failure?.message.hasPrefix(CalendarQuestionCopy.notSaved) == true)
        #expect(rig.model.pending.isEmpty)
        #expect(try rig.block() == before)
        #expect(rig.providerStart == "2027-01-11T10:00:00Z")
    }
}
