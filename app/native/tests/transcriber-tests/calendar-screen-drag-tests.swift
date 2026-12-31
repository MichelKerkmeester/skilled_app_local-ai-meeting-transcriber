// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Drag Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Making, moving, resizing and copying by drag on the new Calendar page: who may be dragged, what a
// release asks for, and in a hidden window that only the drag layer draws while the pointer moves.
// The mouse events go to that window alone. Every name and time is invented.
import AppKit
import Foundation
import HeadlessPresentationTestSupport
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

// MARK: - 1. INVENTED DATA
@MainActor
private enum DragData {
    static var calendar: Calendar { .current }

    static func date(_ day: Int, _ hour: Int = 0, _ minute: Int = 0, month: Int = 12) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
    }

    static var now: Date { date(10, 13, 35) }

    static func event(
        _ id: String, from start: Date, to end: Date, writable: Bool = true, organizer: Bool = true,
        response: CalendarEventResponse? = nil, isAllDay: Bool = false
    ) -> UnifiedCalendarEvent {
        var event = UnifiedCalendarEvent(
            id: id, title: "Invented \(id)", startDate: start, endDate: end, isAllDay: isAllDay,
            source: .googleCalendar, calendarID: "work")
        event.accountID = "invented-account"
        event.calendarColorHex = "#039BE5"
        event.canModify = writable
        event.isOrganizer = organizer
        event.myResponse = response
        return event
    }

    static func allow(_ fixture: Fixture) {
        fixture.appState.calendarAccountWriteConsent = ["invented-account": true]
    }
}

@MainActor
private final class DragGateRecorder: CalendarCommitGate, CalendarDragReceiver {
    var proposals: [CalendarEditProposal] = []
    func submit(_ proposal: CalendarEditProposal) { proposals.append(proposal) }
    func take(_ proposal: CalendarEditProposal) { proposals.append(proposal) }
    func undo() {}
}

// MARK: - 2. RULES AND TRACKS
@MainActor
@Suite("Calendar screen drag", .serialized)
struct CalendarScreenDragTests {
    private static let width: CGFloat = 100

    private static func days(_ events: [UnifiedCalendarEvent], recorded: [MeetingRecord] = []) -> [CalendarScreenGridDay] {
        CalendarScreenGridModel.days(
            (7...13).map { DragData.date($0) }, inputs: CalendarPageInputs(recorded: recorded, events: events),
            now: DragData.now, calendar: DragData.calendar)
    }

    private static func board(_ events: [UnifiedCalendarEvent], recorded: [MeetingRecord] = []) -> CalendarHoursBoard {
        CalendarHoursBoard(days: days(events, recorded: recorded), columnWidth: width, calendar: DragData.calendar) {
            CalendarScreenDragRule.canDrag($0, consented: ["invented-account"])
        }
    }

    /// The point of a time in a shown column.
    private static func point(_ column: Int, _ hour: Int, _ minute: Int = 0) -> CGPoint {
        CGPoint(x: CalendarHoursBoard.x(column, width) + width / 2, y: CalendarHoursBoard.y(hour * 60 + minute))
    }

    /// One whole gesture on the hours, and what it asked for.
    private static func drag(
        _ board: CalendarHoursBoard, from: CGPoint, to: CGPoint, copy: Bool = false, escape: Bool = false
    ) -> (proposals: [CalendarEditProposal], seen: CalendarDragPreview?, after: CalendarDragPreview?) {
        let session = CalendarScreenDragSession(setPointer: { _ in })
        let gate = DragGateRecorder()
        session.changed(press: from, to: to, copy: copy) { board.track(at: from) }
        let seen = session.preview
        if escape {
            session.cancel()
            // The mouse is still held, so the gesture goes on and must stay without effect.
            session.changed(press: from, to: to, copy: copy) { board.track(at: from) }
        }
        let after = session.preview
        session.ended(gate)
        return (gate.proposals, seen, after)
    }

    private static let held = DragData.event("held", from: DragData.date(9, 10), to: DragData.date(9, 11))

    @Test("only one's own event in a calendar that takes changes is dragged")
    func rule() {
        let consented: Set<String> = ["invented-account"]
        #expect(CalendarScreenDragRule.canDrag(Self.held, consented: consented))
        #expect(!CalendarScreenDragRule.canDrag(Self.held, consented: []))
        let start = DragData.date(9, 10), end = DragData.date(9, 11)
        for event in [
            DragData.event("read", from: start, to: end, writable: false),
            DragData.event("theirs", from: start, to: end, organizer: false),
            DragData.event("no", from: start, to: end, response: .declined),
        ] {
            #expect(!CalendarScreenDragRule.canDrag(event, consented: consented))
            #expect(Self.board([event]).track(at: Self.point(2, 10, 30)) == nil)
        }
    }

    @Test("a move hands over one proposal, a copy keeps the event, and the same place asks nothing")
    func move() throws {
        let board = Self.board([Self.held])
        let moved = Self.drag(board, from: Self.point(2, 10, 30), to: Self.point(4, 14, 33))
        let proposal = try #require(moved.proposals.first)
        #expect(moved.proposals.count == 1)
        #expect(proposal.kind == .move)
        #expect(!proposal.isCopy)
        #expect(proposal.new == CalendarEditSlot(start: DragData.date(11, 14), end: DragData.date(11, 15)))
        #expect(proposal.old == CalendarEditSlot(start: DragData.date(9, 10), end: DragData.date(9, 11)))
        #expect(moved.seen?.held.count == 1)

        let copied = Self.drag(board, from: Self.point(2, 10, 30), to: Self.point(2, 15, 30), copy: true)
        #expect(copied.proposals.first?.isCopy == true)
        #expect(copied.seen?.held == [])

        #expect(Self.drag(board, from: Self.point(2, 10, 30), to: Self.point(2, 10, 33)).proposals.isEmpty)
    }

    @Test("the lower edge changes the end in quarter hours")
    func resize() throws {
        let board = Self.board([Self.held])
        let edge = CGPoint(x: Self.point(2, 11).x, y: CalendarHoursBoard.y(11 * 60) - 3)
        let result = Self.drag(board, from: edge, to: Self.point(3, 12, 40))
        let proposal = try #require(result.proposals.first)
        #expect(proposal.kind == .resize)
        #expect(proposal.new == CalendarEditSlot(start: DragData.date(9, 10), end: DragData.date(9, 12, 45)))
    }

    @Test("Escape puts the block back and the release asks nothing")
    func escape() {
        let result = Self.drag(
            Self.board([Self.held]), from: Self.point(2, 10, 30), to: Self.point(4, 15), escape: true)
        #expect(result.seen != nil)
        #expect(result.after == nil)
        #expect(result.proposals.isEmpty)
    }

    @Test("a drag over free time makes a block, over several days one long one")
    func make() throws {
        let board = Self.board([])
        let one = Self.drag(board, from: Self.point(1, 9), to: Self.point(1, 10, 20))
        #expect(one.proposals.first?.kind == .create)
        #expect(one.proposals.first?.new == CalendarEditSlot(start: DragData.date(8, 9), end: DragData.date(8, 10, 30)))
        #expect(one.seen?.blocks.count == 1)

        let long = Self.drag(board, from: Self.point(1, 9), to: Self.point(3, 11))
        #expect(long.proposals.first?.new == CalendarEditSlot(start: DragData.date(8, 9), end: DragData.date(10, 11)))
        #expect(long.seen?.blocks.count == 3)

        let gate = DragGateRecorder()
        board.press(at: Self.point(4, 16, 5), receiver: gate)
        #expect(gate.proposals.first?.new == CalendarEditSlot(start: DragData.date(11, 16), end: DragData.date(11, 16, 30)))
    }

    @Test("a recording and a block that is not written yet are not taken hold of")
    func stored() {
        let meeting = MeetingRecord(
            id: 1, title: "Invented recording",
            startTime: ISO8601DateFormatter().string(from: DragData.date(9, 10)), durationSeconds: 3_600,
            rawTranscript: "", formattedNotes: "", wordCount: 0, folderID: nil, calendarEventID: "held",
            micAudioPath: nil, systemAudioPath: nil, status: .completed)
        #expect(Self.board([Self.held], recorded: [meeting]).track(at: Self.point(2, 10, 30)) == nil)
    }

    @Test("a new block becomes the draft, so only a change reaches the gate")
    func receiver() throws {
        let model = CalendarScreenModel(store: nil)
        let gate = DragGateRecorder()
        let receiver = CalendarDragPageReceiver(model: model, gate: gate)
        let slot = CalendarEditSlot(start: DragData.date(8, 9), end: DragData.date(8, 10))
        receiver.take(CalendarEditProposal(kind: .create, new: slot))
        #expect(gate.proposals.isEmpty)
        #expect(model.panelContent == .draft(CalendarScreenDraft(slot: slot)))
        receiver.take(CalendarEditProposal(kind: .move, event: Self.held, new: slot))
        #expect(gate.proposals.count == 1)
    }

    @Test("a day move keeps the clock times across a summer time change")
    func dayShift() {
        let event = DragData.event("shift", from: DragData.date(27, 9, month: 3), to: DragData.date(27, 10, month: 3))
        let shift = CalendarDayShift(event: event, calendar: DragData.calendar)
        #expect(shift.proposal(by: 0, isCopy: false) == nil)
        #expect(shift.slot(by: 2) == CalendarEditSlot(
            start: DragData.date(29, 9, month: 3), end: DragData.date(29, 10, month: 3)))
    }

    @Test("an event that began before the first shown day is carried from its later part")
    func laterPart() throws {
        let night = DragData.event("night", from: DragData.date(6, 23), to: DragData.date(7, 1))
        let board = Self.board([night])
        let right = Self.drag(board, from: Self.point(0, 0, 30), to: Self.point(2, 0, 30))
        #expect(right.proposals.first?.kind == .move)
        #expect(right.proposals.first?.new == CalendarEditSlot(start: DragData.date(8, 23), end: DragData.date(9, 1)))
        let up = Self.drag(board, from: Self.point(0, 0, 45), to: Self.point(0, 0))
        #expect(up.proposals.first?.new == CalendarEditSlot(start: DragData.date(6, 22, 15), end: DragData.date(7, 0, 15)))
        #expect(up.seen?.blocks.count == 1)
        let edge = CGPoint(x: Self.point(0, 1).x, y: CalendarHoursBoard.y(60) - 3)
        let longer = Self.drag(board, from: edge, to: Self.point(0, 2))
        #expect(longer.proposals.first?.kind == .resize)
        #expect(longer.proposals.first?.new == CalendarEditSlot(start: DragData.date(6, 23), end: DragData.date(7, 2)))
        #expect(Self.drag(board, from: Self.point(0, 0, 30), to: Self.point(0, 0, 33)).proposals.isEmpty)
    }

    // MARK: Strip and month

    private static func context(
        _ fixture: Fixture, mode: CalendarScreenMode, events: [UnifiedCalendarEvent] = [],
        allDay: [UnifiedCalendarEvent] = [], model: CalendarScreenModel
    ) -> CalendarScreenContext {
        DragData.allow(fixture)
        model.mode = mode
        return CalendarScreenContext(
            appState: fixture.appState, controller: fixture.controller, model: model, gate: DragGateRecorder(),
            span: CalendarScreenSpan.make(mode: mode, anchor: DragData.date(10), gridWidth: 900, calendar: DragData.calendar),
            data: CalendarScreenData(
                inputs: CalendarPageInputs(events: events), allDayEvents: allDay, recordedLanded: true,
                eventsLanded: true),
            now: DragData.now, calendar: DragData.calendar)
    }

    @Test("a drag in the strip makes an all day event, and a bar moves between days")
    func strip() throws {
        let fixture = try Fixture.make()
        let away = DragData.event("away", from: DragData.date(8), to: DragData.date(10), isAllDay: true)
        let context = Self.context(fixture, mode: .week, allDay: [away], model: CalendarScreenModel(store: nil))
        let items = CalendarScreenBarItem.items(context.data)
        let board = CalendarStripBoard(
            days: context.span.days,
            layout: CalendarScreenBarItem.layout(items, days: context.span.days, calendar: context.calendar),
            items: Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) }), columnWidth: Self.width,
            context: context)

        var make = try #require(board.track(at: CGPoint(x: 450, y: 5)))
        make.move(to: CGPoint(x: 650, y: 5))
        let made = try #require(make.proposal(isCopy: false))
        #expect(made.new == CalendarEditSlot(start: DragData.date(11), end: DragData.date(14), isAllDay: true))

        var move = try #require(board.track(at: CGPoint(x: 150, y: 5)))
        #expect(move.proposal(isCopy: false) == nil)
        move.move(to: CGPoint(x: 350, y: 5))
        let moved = try #require(move.proposal(isCopy: false))
        #expect(moved.kind == .move)
        #expect(moved.new == CalendarEditSlot(start: DragData.date(10), end: DragData.date(12), isAllDay: true))
        #expect(move.preview(isCopy: false).blocks.count == 1)
    }

    @Test("a line of the month moves to another day at the same time")
    func month() throws {
        let fixture = try Fixture.make()
        let event = DragData.event("line", from: DragData.date(15, 9), to: DragData.date(15, 10))
        let context = Self.context(fixture, mode: .month, events: [event], model: CalendarScreenModel(store: nil))
        let month = CalendarScreenMonth.make(
            anchor: DragData.date(10), now: DragData.now, data: context.data, calendar: DragData.calendar)
        let board = CalendarMonthBoard(
            month: month, gutter: 32, columnWidth: Self.width, rowHeight: 120, numberHeight: 24, pitch: 20,
            context: context)
        let week = try #require(month.weeks.firstIndex { $0.days.contains { $0.date == DragData.date(15) } })
        let column = try #require(month.weeks[week].days.firstIndex { $0.date == DragData.date(15) })
        let from = CGPoint(x: 32 + CGFloat(column) * Self.width + 50, y: CGFloat(week) * 120 + 30)
        var track = try #require(board.track(at: from))
        track.move(to: CGPoint(x: from.x + Self.width, y: from.y + 120))
        let proposal = try #require(track.proposal(isCopy: false))
        #expect(proposal.new == CalendarEditSlot(start: DragData.date(23, 9), end: DragData.date(23, 10)))
        #expect(track.preview(isCopy: false).targets.count == 1)
    }
}

// MARK: - 3. HOSTED
/// The whole page in a hidden window, driven by mouse events sent to that window alone.
@MainActor
private struct DragPage {
    let fixture: Fixture
    let model: CalendarScreenModel
    let probe: RenderedViewProbe<AnyView>

    static func make(events: [UnifiedCalendarEvent], allDay: [UnifiedCalendarEvent] = [],
                     mode: CalendarScreenMode = .week) async throws -> DragPage {
        let fixture = try Fixture.make()
        DragData.allow(fixture)
        fixture.appState.calendarPageDay = DragData.date(10)
        let model = CalendarScreenModel(store: nil)
        model.mode = mode
        let input = CalendarPageRenderInput(now: DragData.now, events: events)
        let probe = RenderedViewProbe(
            AnyView(CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, DragData.now)
                .environment(\.calendarPageRenderInput, input)
                .environment(\.calendarScreenAllDayEvents, allDay)),
            width: 1372, height: 900)
        await probe.settle()
        // A gesture only hears the mouse in a window that is ordered in. This one is wholly
        // transparent and takes nothing from the real pointer.
        TranscriberHeadlessPresentationOrderInTransparent(probe.window)
        await probe.settle()
        return DragPage(fixture: fixture, model: model, probe: probe)
    }

    func frame(of text: String) throws -> CGRect {
        let node = try #require(probe.node(containing: text), "no \(text)")
        return try #require(probe.localFrame(node))
    }

    /// `point` is in the hosted view's coordinates from its top left.
    func mouse(_ type: NSEvent.EventType, _ point: CGPoint) async throws {
        let height = probe.window.contentView?.bounds.height ?? 0
        let event = try #require(NSEvent.mouseEvent(
            with: type, location: NSPoint(x: point.x, y: height - point.y), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
            context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1))
        probe.window.sendEvent(event)
        await probe.settle(2, milliseconds: 10)
    }

    /// What has been drawn and asked for on this page so far.
    var counts: [PerformanceCounters.Name: Int] {
        let names: [PerformanceCounters.Name] = [
            .calendarPageDrawing, .calendarGridDrawing, .calendarGridBlockDrawing, .calendarStripDrawing,
            .calendarMonthDrawing, .calendarDragLayerDrawing, .calendarDragProposal,
        ]
        return Dictionary(uniqueKeysWithValues: names.map {
            ($0, PerformanceCounters.value($0, scope: model.drag.scope))
        })
    }

    func picture(_ name: String) throws {
        guard let folder = ProcessInfo.processInfo.environment["TRANSCRIBER_DRAG_PICTURES"] else { return }
        let data = try #require(probe.snapshot()?.representation(using: .png, properties: [:]))
        try data.write(to: URL(fileURLWithPath: folder).appendingPathComponent(name + ".png"))
    }

    func close() { probe.close() }
}

@MainActor
@Suite("Calendar screen drag in a window", .serialized)
struct CalendarScreenDragWindowTests {
    private static var events: [UnifiedCalendarEvent] {
        var events = [DragData.event("own", from: DragData.date(9, 10), to: DragData.date(9, 11))]
        for day in 7...11 {
            events.append(DragData.event("morning \(day)", from: DragData.date(day, 9), to: DragData.date(day, 9, 45)))
            events.append(DragData.event("noon \(day)", from: DragData.date(day, 12), to: DragData.date(day, 13)))
            events.append(DragData.event("late \(day)", from: DragData.date(day, 14), to: DragData.date(day, 15, 30)))
        }
        return events
    }

    private static var allDay: [UnifiedCalendarEvent] {
        [DragData.event("away", from: DragData.date(8), to: DragData.date(10), isAllDay: true)]
    }

    /// Drags from a point by steps, then holds the block there for a picture and lets go. Gives
    /// what was drawn while it was held.
    @discardableResult
    private func run(_ page: DragPage, from: CGPoint, by offset: CGSize, holds title: String,
                     picture: String) async throws -> CalendarDragPreview? {
        try await page.mouse(.leftMouseDown, from)
        let before = page.counts
        for step in 1...12 {
            let part = CGFloat(step) / 12
            try await page.mouse(
                .leftMouseDragged, CGPoint(x: from.x + offset.width * part, y: from.y + offset.height * part))
        }
        try #require(page.model.drag.preview != nil, "no drag is running for \(picture)")
        // A press that missed its target would make a new block, which counts and draws much like a move.
        #expect(page.model.drag.preview?.title == title, "\(picture) took hold of the wrong thing")
        let during = page.counts
        // A release build counts nothing, and then every limit below would pass.
        try #require((during[.calendarDragLayerDrawing] ?? 0) > (before[.calendarDragLayerDrawing] ?? 0))
        for name in [PerformanceCounters.Name.calendarPageDrawing, .calendarGridDrawing, .calendarGridBlockDrawing,
                     .calendarStripDrawing, .calendarMonthDrawing, .calendarDragProposal] {
            #expect(during[name] == before[name], "\(name.rawValue) ran during the drag of \(picture)")
        }
        try page.picture(picture)
        let held = page.model.drag.preview
        try await page.mouse(.leftMouseUp, CGPoint(x: from.x + offset.width, y: from.y + offset.height))
        #expect(page.model.drag.preview == nil)
        return held
    }

    @Test("a move, a resize and a new block draw the layer alone and ask once at the release")
    func hours() async throws {
        let page = try await DragPage.make(events: Self.events, allDay: Self.allDay)
        defer { page.close() }
        let block = try page.frame(of: "Invented own")
        let column = try page.frame(of: "Invented morning 10").minX - page.frame(of: "Invented morning 9").minX
        let hour = block.height + 2
        let morning = try page.frame(of: "Invented morning 9")

        try await run(page, from: CGPoint(x: block.midX, y: block.minY + 10),
                      by: CGSize(width: column * 2, height: hour * 1.5), holds: "Invented own", picture: "drag-move")
        #expect(page.counts[.calendarDragProposal] == 1)

        // The account of these events is not set up, so the gate turns the move down and says so
        // over the page. The hours stay where they are, so the next drag starts where the eye is.
        #expect(try page.frame(of: "Invented morning 9") == morning, "the refusal moved the hours")
        let moved = try page.frame(of: "Invented own")
        let resized = try await run(page, from: CGPoint(x: moved.midX, y: moved.maxY - 2),
                                    by: CGSize(width: 0, height: hour), holds: "Invented own", picture: "drag-resize")
        #expect((resized?.blocks.first?.height ?? 0) > moved.height + hour / 2, "the edge was not taken hold of")
        #expect(page.counts[.calendarDragProposal] == 2)

        let now = try page.frame(of: "Invented own")
        try await run(page, from: CGPoint(x: now.midX + column * 3, y: now.minY),
                      by: CGSize(width: 0, height: hour * 1.4), holds: CalendarScreenGridCopy.newEvent,
                      picture: "drag-make")
        #expect(page.counts[.calendarDragProposal] == 3)
        guard case .draft(let draft) = page.model.panelContent else {
            Issue.record("a new block did not become the draft")
            return
        }
        #expect(draft.event.end.timeIntervalSince(draft.event.start) == 90 * 60)
        #expect(!page.model.drag.isDragging)
    }

    @Test("Escape during a drag in the window leaves no preview and asks nothing")
    func escape() async throws {
        let page = try await DragPage.make(events: Self.events)
        defer { page.close() }
        let block = try page.frame(of: "Invented own")
        let from = CGPoint(x: block.midX, y: block.minY + 10)
        try await page.mouse(.leftMouseDown, from)
        try await page.mouse(.leftMouseDragged, CGPoint(x: from.x, y: from.y + 80))
        try #require(page.model.drag.preview != nil)
        let key = try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0,
            windowNumber: page.probe.window.windowNumber, context: nil, characters: "\u{1b}",
            charactersIgnoringModifiers: "\u{1b}", isARepeat: false, keyCode: 53))
        #expect(page.model.drag.handle(key))
        try await page.mouse(.leftMouseDragged, CGPoint(x: from.x, y: from.y + 120))
        #expect(page.model.drag.preview == nil)
        try await page.mouse(.leftMouseUp, CGPoint(x: from.x, y: from.y + 120))
        #expect(page.counts[.calendarDragProposal] == 0)
    }

    @Test("a bar of the strip and a line of the month are carried to another day")
    func stripAndMonth() async throws {
        let page = try await DragPage.make(events: Self.events, allDay: Self.allDay)
        defer { page.close() }
        let bar = try page.frame(of: "Invented away")
        let column = try page.frame(of: "Invented morning 10").minX - page.frame(of: "Invented morning 9").minX
        // The bar is drawn over Tuesday and Wednesday. Its column comes from a block of that day, since
        // the accessibility frame of an offset bar stays where the bar was laid out.
        let tuesday = try page.frame(of: "Invented morning 8")
        try await run(page, from: CGPoint(x: tuesday.midX, y: bar.midY), by: CGSize(width: column * 3, height: 0),
                      holds: "Invented away", picture: "drag-strip")
        #expect(page.counts[.calendarDragProposal] == 1)

        let month = try await DragPage.make(
            events: [DragData.event("line", from: DragData.date(15, 9), to: DragData.date(15, 10))], mode: .month)
        defer { month.close() }
        let line = try month.frame(of: "Invented line")
        try await run(month, from: CGPoint(x: line.midX, y: line.midY),
                      by: CGSize(width: line.width + 8, height: 0), holds: "Invented line", picture: "drag-month")
        #expect(month.counts[.calendarDragProposal] == 1)
    }

    @Test("a week without all day events is given one by a drag along the day heads, with nothing moving under it")
    func heads() async throws {
        let page = try await DragPage.make(events: Self.events)
        defer { page.close() }
        let block = try page.frame(of: "Invented own")
        let morning = try page.frame(of: "Invented morning 8")
        let column = try page.frame(of: "Invented morning 9").minX - morning.minX
        // The heads stand between the title row and the hours, with the strip between them.
        // The strip always takes one row now, so the heads sit that much higher over the hours.
        let hours = try #require(page.model.drag.scrollView)
        let height = page.probe.window.contentView?.bounds.height ?? 0
        let top = height - hours.convert(hours.bounds, to: nil).maxY
        let stripRow = rem(CalendarScreenBarMetrics.pitch) + TranscriberTheme.spacing4
            + TranscriberTheme.spacing2 + TranscriberTheme.hairline * 2
        let headMiddle = top - stripRow - rem(CalendarScreenGridMetrics.headHeight) / 2
        let from = CGPoint(x: morning.midX, y: headMiddle)
        try await page.mouse(.leftMouseDown, from)
        let before = page.counts
        for step in 1...6 {
            try await page.mouse(.leftMouseDragged, CGPoint(x: from.x + column * 2 * CGFloat(step) / 6, y: from.y))
        }
        #expect(page.model.drag.preview?.surface == .heads)
        #expect(page.model.drag.preview?.band != nil)
        #expect(try page.frame(of: "Invented own") == block, "the hours moved under the pointer")
        #expect(page.counts[.calendarGridDrawing] == before[.calendarGridDrawing])
        #expect(page.counts[.calendarPageDrawing] == before[.calendarPageDrawing])
        try page.picture("drag-heads")
        try await page.mouse(.leftMouseUp, CGPoint(x: from.x + column * 2, y: from.y))
        guard case .draft(let draft) = page.model.panelContent else {
            Issue.record("the heads made no draft")
            return
        }
        #expect(draft.event.isAllDay)
        #expect(draft.event.start == DragData.date(8))
        #expect(draft.event.end == DragData.date(11))
        #expect(page.model.mode == .week, "the drag also opened a day")
    }

    @Test("a new block opens the form on the default calendar with the cursor in its title, each time")
    func newBlockForm() async throws {
        let fixture = try Fixture.make()
        fixture.appState.calendarPageDay = DragData.date(10)
        fixture.appState.availableEventKitCalendars = [AvailableCalendar(
            id: "invented-home", title: "Invented home", sourceTitle: "Invented source", colorHex: "#33B679",
            typeLabel: "CalDAV")]
        let model = CalendarScreenModel(store: nil)
        let probe = RenderedViewProbe(
            CalendarScreen(appState: fixture.appState, controller: fixture.controller, model: model)
                .environment(\.calendarPageNow, DragData.now)
                .environment(\.calendarPageRenderInput, CalendarPageRenderInput(now: DragData.now, events: [])),
            width: 1372, height: 900, actsAsKey: true)
        defer { probe.close() }
        await probe.settle()
        let receiver = CalendarDragPageReceiver(model: model, gate: DragGateRecorder())
        for day in [8, 9] {
            receiver.take(CalendarEditProposal(
                kind: .create, new: CalendarEditSlot(start: DragData.date(day, 9), end: DragData.date(day, 10))))
            await probe.settle(12, milliseconds: 20)
            #expect(probe.isTypingTarget, "block \(day) left the cursor elsewhere: \(probe.responderName)")
            #expect(probe.strings.contains { $0.contains("Invented home") })
            probe.window.makeFirstResponder(nil)
            await probe.settle()
        }
    }

    @Test("a drag held at the foot of the hours scrolls them")
    func autoscroll() async throws {
        let page = try await DragPage.make(events: Self.events)
        defer { page.close() }
        let scroll = try #require(page.model.drag.scrollView)
        // From the top of the day there is room to scroll for longer than the first step takes.
        scroll.contentView.scroll(to: NSPoint(x: 0, y: 0))
        scroll.reflectScrolledClipView(scroll.contentView)
        await page.probe.settle()
        let block = try page.frame(of: "Invented morning 9")
        let height = page.probe.window.contentView?.bounds.height ?? 0
        try await page.mouse(.leftMouseDown, CGPoint(x: block.midX, y: block.minY + 10))
        let drag = try #require(NSEvent.mouseEvent(
            with: .leftMouseDragged, location: NSPoint(x: block.midX, y: 4), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: page.probe.window.windowNumber,
            context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
        page.probe.window.sendEvent(drag)
        let first = try #require(page.model.drag.preview?.blocks.first)
        let top = scroll.contentView.bounds.origin.y
        await page.probe.settle(10, milliseconds: 20)
        #expect(scroll.contentView.bounds.origin.y > top, "the hours did not scroll")
        #expect((page.model.drag.preview?.blocks.first?.minY ?? 0) > first.minY, "the block did not follow")
        try await page.mouse(.leftMouseUp, CGPoint(x: block.midX, y: height - 4))
    }
}

// MARK: - 4. SPEED
/// The time of one step from the pointer's place to committed drawing. Counts are exact and are
/// checked above; these times belong to the machine and the build they were taken on.
@MainActor
@Suite("CalendarDragSpeed.Quiet", .serialized)
struct CalendarDragSpeedTests {
    @Test("two hundred steps of make, move and resize", arguments: [TranscriberZoomStep.percent100, .percent150])
    func frame(zoom: TranscriberZoomStep) async throws {
        let previous = TranscriberTheme.zoom.step
        TranscriberTheme.zoom.set(zoom)
        defer { TranscriberTheme.zoom.set(previous) }
        var events = [DragData.event("own", from: DragData.date(9, 10), to: DragData.date(9, 11))]
        for day in 7...13 {
            for hour in [8, 9, 11, 12, 13, 14, 15] {
                events.append(DragData.event(
                    "busy \(day) \(hour)", from: DragData.date(day, hour), to: DragData.date(day, hour, 45)))
            }
        }
        let page = try await DragPage.make(events: events)
        defer { page.close() }
        let block = try page.frame(of: "Invented own")
        let column = try page.frame(of: "Invented busy 10 9").minX - page.frame(of: "Invented busy 9 9").minX
        let cases: [(String, CGPoint)] = [
            ("make", CGPoint(x: block.midX + column, y: block.maxY + 4)),
            ("move", CGPoint(x: block.midX, y: block.minY + 10)),
            ("resize", CGPoint(x: block.midX, y: block.maxY - 2)),
        ]
        for (name, from) in cases {
            try await page.mouse(.leftMouseDown, from)
            let drawn = page.counts[.calendarDragLayerDrawing] ?? 0
            var times: [Double] = []
            // What each step drew, so a slow step can be told apart from one that did more work.
            var work: [String] = []
            for step in 0..<200 {
                // Down and back, so every step lands on another quarter of an hour.
                let point = CGPoint(x: from.x, y: from.y + 24 + CGFloat(step % 9) * 14)
                let height = page.probe.window.contentView?.bounds.height ?? 0
                let event = try #require(NSEvent.mouseEvent(
                    with: .leftMouseDragged, location: NSPoint(x: point.x, y: height - point.y), modifierFlags: [],
                    timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: page.probe.window.windowNumber,
                    context: nil, eventNumber: 0, clickCount: 1, pressure: 1))
                let before = page.counts
                let start = ContinuousClock.now
                page.probe.window.sendEvent(event)
                page.probe.window.contentView?.layoutSubtreeIfNeeded()
                page.probe.window.contentView?.displayIfNeeded()
                CATransaction.flush()
                let spent = ContinuousClock.now - start
                times.append(Double(spent.components.attoseconds) / 1e15 + Double(spent.components.seconds) * 1e3)
                await Task.yield()
                let after = page.counts
                work.append(after.keys.sorted { $0.rawValue < $1.rawValue }
                    .compactMap { key in
                        let more = after[key, default: 0] - before[key, default: 0]
                        return more == 0 ? nil : "\(key.rawValue)+\(more)"
                    }
                    .joined(separator: " "))
            }
            try #require(page.model.drag.preview != nil, "no drag ran for \(name)")
            // Without this the times could be of steps that drew nothing.
            #expect((page.counts[.calendarDragLayerDrawing] ?? 0) - drawn >= 100, "\(name) did not draw each step")
            page.model.drag.cancel()
            try await page.mouse(.leftMouseUp, from)
            let sorted = times.sorted()
            print("DRAGSPEED \(name) zoom \(zoom.rawValue): median \(sorted[100]) ms, p95 \(sorted[189]) ms, "
                  + "worst \(sorted[199]) ms")
            let slowest = times.indices.sorted { times[$0] > times[$1] }.prefix(6)
                .map { "step \($0) \(times[$0]) ms [\(work[$0])]" }
            print("DRAGSLOW \(name) zoom \(zoom.rawValue): \(times.filter { $0 > 8.3 }.count) over 8.3 ms; "
                  + slowest.joined(separator: "; "))
            // The tail belongs to whatever else the machine runs, so only the middle step is held to the frame.
            #expect(sorted[100] <= 8.3, "a usual step of \(name) is over one frame at 120 Hz")
        }
    }
}
