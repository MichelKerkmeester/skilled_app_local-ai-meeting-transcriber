// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Drag
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The drag in hand. What was pressed becomes a track, which holds its own copy of the places it was
// drawn at, so a move of the pointer is plain arithmetic. The only drawn state is the preview, and
// only the drag layer reads it: the hours, the strip and the month are not drawn again.
import AppKit
import Observation
import SwiftUI
import TranscriberCore

// MARK: - 1. COUNTERS
extension PerformanceCounters.Name {
    static let calendarPageDrawing = PerformanceCounters.Name(rawValue: "calendarPageDrawing")
    static let calendarGridDrawing = PerformanceCounters.Name(rawValue: "calendarGridDrawing")
    static let calendarGridBlockDrawing = PerformanceCounters.Name(rawValue: "calendarGridBlockDrawing")
    static let calendarStripDrawing = PerformanceCounters.Name(rawValue: "calendarStripDrawing")
    static let calendarMonthDrawing = PerformanceCounters.Name(rawValue: "calendarMonthDrawing")
    static let calendarDragLayerDrawing = PerformanceCounters.Name(rawValue: "calendarDragLayerDrawing")
    static let calendarDragProposal = PerformanceCounters.Name(rawValue: "calendarDragProposal")
}

// MARK: - 2. PREVIEW AND TRACK
/// What the drag layer draws, in the coordinates of the area the drag began in.
struct CalendarDragPreview: Equatable {
    enum Surface: Equatable {
        case hours, strip, month, heads
    }

    var surface: Surface
    /// Where the block would land.
    var blocks: [CGRect]
    /// Where the block still stands, which is veiled while it is moved away.
    var held: [CGRect] = []
    /// The cells a drop would reach.
    var targets: [CGRect] = []
    /// A strip row drawn over the page, for a week that has no strip of its own.
    var band: CGRect? = nil
    var title: String
    var time: String
    var hue: CalendarFolderColour = .rest
}

@MainActor
protocol CalendarDragTrack {
    var pointer: DragHandCursorPointer { get }
    var scrollsAtEdges: Bool { get }
    mutating func move(to point: CGPoint)
    func preview(isCopy: Bool) -> CalendarDragPreview
    /// Nil is a drag that asks for nothing.
    func proposal(isCopy: Bool) -> CalendarEditProposal?
}

extension CalendarDragTrack {
    var scrollsAtEdges: Bool { false }
}

// MARK: - 3. WHO MAY BE DRAGGED
enum CalendarScreenDragRule {
    /// Only an event of one's own that its calendar lets be changed. An account must also have been
    /// allowed to change events. An invitation that was declined stays where it is.
    static func canDrag(_ event: UnifiedCalendarEvent, consented: Set<String>) -> Bool {
        guard event.canModify, event.myResponse != .declined else { return false }
        if event.source == .eventKit { return true }
        return event.isOrganizer && event.accountID.map(consented.contains) == true
    }

    @MainActor
    static func canDrag(_ event: UnifiedCalendarEvent, context: CalendarScreenContext) -> Bool {
        canDrag(event, consented: Set(context.appState.calendarAccountWriteConsent.filter(\.value).keys))
    }

    /// The lower edge stands in the column the block ends in.
    @MainActor
    static func canResize(_ block: CalendarScreenGridBlock, on day: Date, context: CalendarScreenContext) -> Bool {
        guard let event = block.event, block.meetingID == nil, !block.isActive,
              context.calendar.isDate(block.end.addingTimeInterval(-1), inSameDayAs: day) else { return false }
        return canDrag(event, context: context)
    }
}

// MARK: - 4. SESSION
@Observable
@MainActor
final class CalendarScreenDragSession {
    /// The room at the top and bottom of the hours in which a held drag scrolls them.
    static let edgeZone: CGFloat = 32
    /// The furthest one step of that scroll goes, at the edge itself.
    static let edgeStep: CGFloat = 14
    private static let tick = 1.0 / 60

    private(set) var preview: CalendarDragPreview? = nil

    /// Keeps the counts of one page apart from those of another.
    @ObservationIgnored let scope = UUID().uuidString
    /// Counts the new blocks, so the form of each one starts fresh with the cursor in its title.
    @ObservationIgnored private(set) var newBlocks = 0
    @ObservationIgnored weak var scrollView: NSScrollView? = nil
    @ObservationIgnored private var track: (any CalendarDragTrack)? = nil
    /// Where the press of the gesture in hand began, also when it took hold of nothing.
    @ObservationIgnored private var press: CGPoint? = nil
    @ObservationIgnored private var location = CGPoint.zero
    @ObservationIgnored private var isCopy = false
    @ObservationIgnored private var timer: Timer? = nil
    @ObservationIgnored private var monitor: Any? = nil
    @ObservationIgnored private let setPointer: @MainActor (DragHandCursorPointer) -> Void

    init(setPointer: @escaping @MainActor (DragHandCursorPointer) -> Void = {
        TranscriberPointerOwner.shared.setDrag($0)
    }) {
        self.setPointer = setPointer
    }

    var isDragging: Bool { track != nil }

    func countNewBlock() { newBlocks += 1 }

    /// One step of the pointer. `track` is asked once, with the first step of a press.
    func changed(press start: CGPoint, to point: CGPoint, copy: Bool, track make: () -> (any CalendarDragTrack)?) {
        if press != start {
            finish()
            press = start
            track = make()
            if let track { begin(track) }
        }
        guard track != nil else { return }
        isCopy = copy
        move(to: point)
    }

    /// The release. It hands over one proposal, or none for a drag that ends where it began.
    func ended(_ receiver: any CalendarDragReceiver) {
        if let proposal = track?.proposal(isCopy: isCopy) {
            PerformanceCounters.count(.calendarDragProposal, scope: scope)
            receiver.take(proposal)
        }
        finish()
        press = nil
    }

    /// Escape: the block goes back and the rest of the gesture is ignored.
    @discardableResult
    func cancel() -> Bool {
        guard track != nil else { return false }
        finish()
        return true
    }

    /// Ends whatever is in hand, when its area leaves the page.
    func reset() {
        finish()
        press = nil
    }

    func setCopy(_ copy: Bool) {
        guard track != nil, copy != isCopy else { return }
        isCopy = copy
        draw()
    }

    /// Scrolls the hours while the pointer rests near their top or bottom.
    func autoscroll() {
        guard track?.scrollsAtEdges == true, let scrollView, let content = scrollView.documentView else { return }
        let clip = scrollView.contentView
        let offset = clip.bounds.origin.y
        let zone = rem(Self.edgeZone)
        let place = location.y - offset
        let depth = place < zone ? place - zone : max(place - (clip.bounds.height - zone), 0)
        guard depth != 0 else { return }
        let step = rem(Self.edgeStep) * min(max(depth / zone, -1), 1)
        let next = min(max(offset + step, 0), max(content.frame.height - clip.bounds.height, 0))
        guard next != offset else { return }
        clip.scroll(to: NSPoint(x: clip.bounds.origin.x, y: next))
        scrollView.reflectScrolledClipView(clip)
        move(to: CGPoint(x: location.x, y: location.y + next - offset))
    }

    private func move(to point: CGPoint) {
        location = point
        track?.move(to: point)
        draw()
    }

    /// A step inside one quarter of an hour changes nothing, so nothing is drawn for it.
    private func draw() {
        let next = track?.preview(isCopy: isCopy)
        if next != preview { preview = next }
    }

    private func begin(_ track: any CalendarDragTrack) {
        setPointer(track.pointer)
        if track.scrollsAtEdges {
            let timer = Timer(timeInterval: Self.tick, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated { self?.autoscroll() }
            }
            // A held mouse button runs the loop in its tracking mode.
            RunLoop.main.add(timer, forMode: .common)
            self.timer = timer
        }
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { [weak self] event in
            MainActor.assumeIsolated { self?.handle(event) == true } ? nil : event
        }
    }

    /// True for a key the drag used up.
    func handle(_ event: NSEvent) -> Bool {
        if event.type == .flagsChanged {
            setCopy(event.modifierFlags.contains(.option))
            return false
        }
        return event.keyCode == 53 && cancel()
    }

    private func finish() {
        timer?.invalidate()
        timer = nil
        if let monitor { NSEvent.removeMonitor(monitor) }
        monitor = nil
        if track != nil { setPointer(.arrow) }
        track = nil
        if preview != nil { preview = nil }
    }
}

// MARK: - 5. HOURS
/// The hour columns as they were drawn: where each block stands, and what a press there takes.
struct CalendarHoursBoard {
    let days: [CalendarScreenGridDay]
    let columnWidth: CGFloat
    let calendar: Calendar
    let canDrag: @MainActor (UnifiedCalendarEvent) -> Bool

    /// The strip at the lower edge of a block that changes its length.
    /// How much of the lower edge takes hold of the end.
    static let edgeGrab: CGFloat = 6
    static func edgeHeight(blockHeight: CGFloat) -> CGFloat { min(rem(edgeGrab), blockHeight / 3) }

    static func y(_ minute: Int) -> CGFloat {
        rem(CalendarScreenGridMetrics.topInset + CGFloat(Double(minute) / 60 * CalendarScreenGridModel.hourHeight))
    }

    static func x(_ column: Int, _ columnWidth: CGFloat) -> CGFloat {
        rem(CalendarScreenLayout.gutter) + CGFloat(column) * columnWidth
    }

    static func frame(of place: CalendarBlockPlacement<TodayCardID>, column: CGFloat, columnWidth: CGFloat) -> CGRect {
        let usable = usableWidth(columnWidth)
        let gap = place.slot < place.slots - 1 ? rem(CalendarScreenGridMetrics.slotGap) : 0
        return CGRect(
            x: column + rem(CalendarScreenGridMetrics.leadingRoom) + usable * CGFloat(place.leading),
            y: y(place.topMinute) + rem(CalendarScreenGridMetrics.blockGap) / 2,
            width: max(usable * CGFloat(place.width) - gap, 0),
            height: max(y(place.bottomMinute) - y(place.topMinute) - rem(CalendarScreenGridMetrics.blockGap), 0))
    }

    private static func usableWidth(_ columnWidth: CGFloat) -> CGFloat {
        max(columnWidth - rem(CalendarScreenGridMetrics.leadingRoom) - rem(CalendarScreenGridMetrics.trailingRoom), 0)
    }

    /// The day column under a point, which may lie outside the shown ones. Nil over the hour labels.
    private func column(at point: CGPoint) -> Int {
        guard columnWidth > 0 else { return 0 }
        return Int(((point.x - rem(CalendarScreenLayout.gutter)) / columnWidth).rounded(.down))
    }

    private func minute(at point: CGPoint) -> Double {
        CalendarPointer.minute(
            atY: Double(point.y - rem(CalendarScreenGridMetrics.topInset)),
            hourHeight: Double(rem(CGFloat(CalendarScreenGridModel.hourHeight))))
    }

    /// A click on free time, which makes a block of the shortest usual length.
    @MainActor
    func press(at point: CGPoint, receiver: any CalendarDragReceiver) {
        let column = column(at: point)
        guard days.indices.contains(column), block(at: point, column: column) == nil else { return }
        let drag = CalendarDrag.make(day: column, minute: minute(at: point), dayCount: days.count)
        if let proposal = CalendarHoursTrack(board: self, drag: drag, pressColumn: column).proposal(isCopy: false) {
            receiver.take(proposal)
        }
    }

    /// The topmost block under the point, with its frame.
    private func block(at point: CGPoint, column: Int) -> (CalendarScreenGridPlaced, CGRect)? {
        for placed in days[column].blocks.reversed() {
            let frame = Self.frame(of: placed.place, column: Self.x(column, columnWidth), columnWidth: columnWidth)
            if frame.contains(point) { return (placed, frame) }
        }
        return nil
    }

    @MainActor
    func track(at point: CGPoint) -> (any CalendarDragTrack)? {
        let column = column(at: point)
        guard days.indices.contains(column) else { return nil }
        guard let (placed, frame) = block(at: point, column: column) else {
            let drag = CalendarDrag.make(day: column, minute: minute(at: point), dayCount: days.count)
            return CalendarHoursTrack(board: self, drag: drag, pressColumn: column)
        }
        let block = placed.block
        // A recording stands at the time it was made, and a block not written yet has no event.
        guard let event = block.event, block.meetingID == nil, !block.isActive, canDrag(event),
              let (slot, lead) = slot(start: event.startDate, end: event.endDate) else { return nil }
        let isEdge = point.y >= frame.maxY - Self.edgeHeight(blockHeight: frame.height)
            && calendar.isDate(event.endDate.addingTimeInterval(-1), inSameDayAs: days[column].date)
        let grabbed = minute(at: point)
        let drag = isEdge
            ? CalendarDrag.resize(slot, dayCount: days.count + lead)
            : CalendarDrag.move(slot, grabbedAt: grabbed, dayCount: days.count + lead)
        var track = CalendarHoursTrack(board: self, drag: drag, pressColumn: column)
        track.lead = lead
        track.event = event
        track.hue = block.hue
        track.title = block.title
        return track
    }

    /// An event as wall clock minutes of the day it starts on. The days of a drag may begin before
    /// the shown ones: `lead` of them, for an event taken hold of in its later part, with a shown
    /// week of room to carry it further back.
    private func slot(start: Date, end: Date) -> (CalendarSlot, lead: Int)? {
        func minutes(_ date: Date) -> Int {
            let parts = calendar.dateComponents([.hour, .minute], from: date)
            return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        }
        func count(from: Date, to: Date) -> Int? {
            calendar.dateComponents(
                [.day], from: calendar.startOfDay(for: from), to: calendar.startOfDay(for: to)).day
        }
        guard let first = days.first?.date, let day = count(from: first, to: start),
              let later = count(from: start, to: end), day < days.count else { return nil }
        let lead = day < 0 ? days.count - day : 0
        let slot = CalendarSlot(
            day: day + lead, start: minutes(start), end: later * CalendarDayLayout.minutesPerDay + minutes(end))
        return (slot, lead)
    }

    /// The dates of the drag's days, the shown ones after `lead` earlier ones.
    func dates(lead: Int) -> [Date] {
        let shown = days.map(\.date)
        guard lead > 0, let first = shown.first else { return shown }
        return (1...lead).reversed().compactMap { calendar.date(byAdding: .day, value: -$0, to: first) } + shown
    }

    /// The part of a slot in each shown column, for a block over midnight or several days.
    func frames(of slot: CalendarSlot) -> [CGRect] {
        let perDay = CalendarDayLayout.minutesPerDay
        let width = Self.usableWidth(columnWidth)
        var frames: [CGRect] = []
        var offset = 0
        while offset * perDay < slot.end {
            let column = slot.day + offset
            let top = offset == 0 ? slot.start : 0
            let bottom = max(min(slot.end - offset * perDay, perDay), top + CalendarScreenGridModel.leastMinutes)
            if days.indices.contains(column) {
                frames.append(CGRect(
                    x: Self.x(column, columnWidth) + rem(CalendarScreenGridMetrics.leadingRoom),
                    y: Self.y(top) + rem(CalendarScreenGridMetrics.blockGap) / 2,
                    width: width,
                    height: max(Self.y(bottom) - Self.y(top) - rem(CalendarScreenGridMetrics.blockGap), 0)))
            }
            offset += 1
        }
        return frames
    }

    fileprivate func column(under point: CGPoint) -> (column: Int, minute: Double) {
        (column(at: point), minute(at: point))
    }
}

/// Makes, moves or resizes one block of the hour columns.
struct CalendarHoursTrack: CalendarDragTrack {
    let board: CalendarHoursBoard
    var drag: CalendarDrag
    /// The column that was pressed, which for a block over midnight may not be the one it starts in.
    let pressColumn: Int
    /// The days of the drag that stand before the first shown one.
    var lead = 0
    var event: UnifiedCalendarEvent? = nil
    var hue: CalendarFolderColour = .rest
    var title = CalendarScreenGridCopy.newEvent

    var scrollsAtEdges: Bool { true }

    var pointer: DragHandCursorPointer {
        switch drag.kind {
        case .make: .arrow
        case .move: .closedHand
        case .resize: .resizeUpDown
        }
    }

    mutating func move(to point: CGPoint) {
        var (column, minute) = board.column(under: point)
        if let original = drag.original {
            switch drag.kind {
            case .move: column += original.day - pressColumn
            // A block within one day ends in it, however far the pointer strays sideways.
            case .resize where original.end <= CalendarDayLayout.minutesPerDay: column = original.day
            default: column += lead
            }
        }
        drag.drag(toDay: column, minute: minute)
    }

    private var held: DateInterval? {
        event.map { DateInterval(start: $0.startDate, end: max($0.endDate, $0.startDate)) }
    }

    private var dates: DateInterval? {
        drag.dates(days: board.dates(lead: lead), held: held, calendar: board.calendar)
    }

    func preview(isCopy: Bool) -> CalendarDragPreview {
        let slot = drag.current
        let moves = drag.kind == .move && !isCopy
        return CalendarDragPreview(
            surface: .hours, blocks: frames(slot),
            held: moves ? drag.original.map(frames) ?? [] : [],
            title: title, time: dates.map(label) ?? "", hue: hue)
    }

    private func frames(_ slot: CalendarSlot) -> [CGRect] {
        var shown = slot
        shown.day -= lead
        return board.frames(of: shown)
    }

    private func label(_ dates: DateInterval) -> String {
        let start = CalendarPageModel.clockLabel(dates.start, calendar: board.calendar)
        let end = CalendarPageModel.clockLabel(dates.end, calendar: board.calendar)
        guard !board.calendar.isDate(dates.start, inSameDayAs: dates.end.addingTimeInterval(-1)) else {
            return CalendarScreenGridCopy.range(start, end)
        }
        let day = Date.FormatStyle(calendar: board.calendar, timeZone: board.calendar.timeZone)
            .weekday(.abbreviated).day()
        return CalendarScreenGridCopy.range(
            "\(dates.start.formatted(day)) \(start)", "\(dates.end.formatted(day)) \(end)")
    }

    func proposal(isCopy: Bool) -> CalendarEditProposal? {
        guard let dates else { return nil }
        let new = CalendarEditSlot(start: dates.start, end: dates.end)
        guard let event else {
            var draft = CalendarEventDraft()
            draft.start = new.start
            draft.end = new.end
            return CalendarEditProposal(kind: .create, new: new, draft: draft)
        }
        guard dates != held else { return nil }
        return CalendarEditProposal(
            kind: drag.kind == .resize ? .resize : .move, event: event,
            old: CalendarEditSlot(start: event.startDate, end: event.endDate), new: new,
            isCopy: isCopy && drag.kind == .move)
    }
}

// MARK: - 6. DAYS OF THE STRIP AND THE MONTH
/// An event moved by whole days keeps its clock times, also across a summer time change.
struct CalendarDayShift {
    let event: UnifiedCalendarEvent
    let calendar: Calendar

    var old: CalendarEditSlot { CalendarEditSlot(start: event.startDate, end: event.endDate, isAllDay: event.isAllDay) }

    func slot(by days: Int) -> CalendarEditSlot {
        func shifted(_ date: Date) -> Date { calendar.date(byAdding: .day, value: days, to: date) ?? date }
        return CalendarEditSlot(start: shifted(event.startDate), end: shifted(event.endDate), isAllDay: event.isAllDay)
    }

    func proposal(by days: Int, isCopy: Bool) -> CalendarEditProposal? {
        guard days != 0 else { return nil }
        return CalendarEditProposal(kind: .move, event: event, old: old, new: slot(by: days), isCopy: isCopy)
    }
}

extension CalendarScreenData {
    /// The event a bar or a line stands for, by the key the page model gives it.
    func event(key: String) -> UnifiedCalendarEvent? {
        allDayEvents.first { CalendarAnswers.key($0) == key } ?? inputs.events.first { CalendarAnswers.key($0) == key }
    }
}

// MARK: - 7. STRIP
struct CalendarStripBoard {
    static let draftID = "draft"

    let days: [Date]
    let layout: CalendarStripLayout<String>
    let items: [String: CalendarScreenBarItem]
    let columnWidth: CGFloat
    let context: CalendarScreenContext

    private func column(at point: CGPoint) -> Int {
        guard columnWidth > 0 else { return 0 }
        return min(max(Int((point.x / columnWidth).rounded(.down)), 0), max(days.count - 1, 0))
    }

    private func frame(first: Int, last: Int, row: Int) -> CGRect {
        CGRect(x: CGFloat(first) * columnWidth + TranscriberTheme.spacing2 / 2, y: CGFloat(row) * rem(CalendarScreenBarMetrics.pitch),
               width: max(CGFloat(last - first + 1) * columnWidth - TranscriberTheme.spacing2, 0),
               height: rem(CalendarScreenBarMetrics.height))
    }

    @MainActor
    func track(at point: CGPoint) -> (any CalendarDragTrack)? {
        guard !days.isEmpty else { return nil }
        let column = column(at: point)
        let row = max(Int(point.y / rem(CalendarScreenBarMetrics.pitch)), 0)
        let bar = layout.bars.first { $0.row == row && $0.firstColumn <= column && column <= $0.lastColumn }
        guard let bar else { return CalendarStripMakeTrack(board: self, anchor: column, column: column, row: row) }
        guard let event = context.data.event(key: bar.id), CalendarScreenDragRule.canDrag(event, context: context)
        else { return nil }
        return CalendarStripMoveTrack(
            board: self, shift: CalendarDayShift(event: event, calendar: context.calendar), bar: bar,
            title: items[bar.id]?.title ?? event.title, pressColumn: column, column: column)
    }

    fileprivate func column(under point: CGPoint) -> Int { column(at: point) }

    fileprivate func span(_ first: Int, _ last: Int, row: Int) -> CGRect? {
        let from = max(first, 0), to = min(last, days.count - 1)
        return from <= to ? frame(first: from, last: to, row: row) : nil
    }
}

/// A drag over free days of the strip, which makes one all day event.
struct CalendarStripMakeTrack: CalendarDragTrack {
    let board: CalendarStripBoard
    let anchor: Int
    var column: Int
    let row: Int

    var pointer: DragHandCursorPointer { .arrow }

    mutating func move(to point: CGPoint) { column = board.column(under: point) }

    private var slot: CalendarEditSlot {
        let calendar = board.context.calendar
        let first = board.days[min(anchor, column)]
        let last = board.days[max(anchor, column)]
        return CalendarEditSlot(
            start: first, end: calendar.date(byAdding: .day, value: 1, to: last) ?? last, isAllDay: true)
    }

    func preview(isCopy: Bool) -> CalendarDragPreview {
        CalendarDragPreview(
            surface: .strip, blocks: board.span(min(anchor, column), max(anchor, column), row: row).map { [$0] } ?? [],
            title: CalendarScreenGridCopy.newEvent, time: "")
    }

    func proposal(isCopy: Bool) -> CalendarEditProposal? {
        var draft = CalendarEventDraft()
        draft.start = slot.start
        draft.end = slot.end
        draft.isAllDay = true
        return CalendarEditProposal(kind: .create, new: slot, draft: draft)
    }
}

/// A bar of the strip carried to other days.
struct CalendarStripMoveTrack: CalendarDragTrack {
    let board: CalendarStripBoard
    let shift: CalendarDayShift
    let bar: CalendarStripBar<String>
    let title: String
    let pressColumn: Int
    var column: Int

    var pointer: DragHandCursorPointer { .closedHand }

    mutating func move(to point: CGPoint) { column = board.column(under: point) }

    func preview(isCopy: Bool) -> CalendarDragPreview {
        let delta = column - pressColumn
        let item = board.items[bar.id]
        return CalendarDragPreview(
            surface: .strip,
            blocks: board.span(bar.firstColumn + delta, bar.lastColumn + delta, row: bar.row).map { [$0] } ?? [],
            held: isCopy ? [] : board.span(bar.firstColumn, bar.lastColumn, row: bar.row).map { [$0] } ?? [],
            title: title, time: "",
            hue: CalendarScreenHue.nearest(hexString: item?.colorHex))
    }

    func proposal(isCopy: Bool) -> CalendarEditProposal? { shift.proposal(by: column - pressColumn, isCopy: isCopy) }
}

// MARK: - 8. DAY HEADS
/// A drag along the day heads makes an all day event, which is the only way in a week that has no
/// strip to drag in. The row it draws lies over the hours, so nothing under the pointer moves.
struct CalendarHeadTrack: CalendarDragTrack {
    private var make: CalendarStripMakeTrack
    private let gutter: CGFloat
    private let top: CGFloat
    private let width: CGFloat

    @MainActor
    init?(context: CalendarScreenContext, width: CGFloat, height: CGFloat, at point: CGPoint) {
        let gutter = rem(CalendarScreenLayout.gutter)
        let days = context.span.days
        guard !days.isEmpty, point.x >= gutter, width > gutter else { return nil }
        let board = CalendarStripBoard(
            days: days, layout: CalendarStripLayout(bars: [], columnCount: days.count), items: [:],
            columnWidth: (width - gutter) / CGFloat(days.count), context: context)
        let column = board.column(under: CGPoint(x: point.x - gutter, y: 0))
        make = CalendarStripMakeTrack(board: board, anchor: column, column: column, row: 0)
        self.gutter = gutter
        self.top = height
        self.width = width
    }

    var pointer: DragHandCursorPointer { .arrow }

    mutating func move(to point: CGPoint) { make.move(to: CGPoint(x: point.x - gutter, y: 0)) }

    func preview(isCopy: Bool) -> CalendarDragPreview {
        var preview = make.preview(isCopy: isCopy)
        preview.surface = .heads
        let inset = TranscriberTheme.spacing2
        preview.blocks = preview.blocks.map { $0.offsetBy(dx: gutter, dy: top + inset) }
        preview.band = CGRect(x: 0, y: top, width: width, height: rem(CalendarScreenBarMetrics.pitch) + inset)
        return preview
    }

    func proposal(isCopy: Bool) -> CalendarEditProposal? { make.proposal(isCopy: isCopy) }
}

// MARK: - 9. MONTH
struct CalendarMonthBoard {
    let month: CalendarScreenMonth
    let gutter: CGFloat
    let columnWidth: CGFloat
    let rowHeight: CGFloat
    let numberHeight: CGFloat
    let pitch: CGFloat
    let context: CalendarScreenContext

    private var days: [CalendarScreenMonthDay] { month.weeks.flatMap(\.days) }

    /// The index of the day cell under a point, held inside the month grid.
    fileprivate func cell(at point: CGPoint) -> Int {
        guard columnWidth > 0, rowHeight > 0 else { return 0 }
        let column = min(max(Int(((point.x - gutter) / columnWidth).rounded(.down)), 0), 6)
        let row = min(max(Int((point.y / rowHeight).rounded(.down)), 0), max(month.weeks.count - 1, 0))
        return row * 7 + column
    }

    private func cellFrame(_ index: Int) -> CGRect {
        CGRect(x: gutter + CGFloat(index % 7) * columnWidth, y: CGFloat(index / 7) * rowHeight,
               width: columnWidth, height: rowHeight)
    }

    private func lineFrame(_ index: Int, line: Int) -> CGRect {
        let cell = cellFrame(index)
        return CGRect(x: cell.minX + TranscriberTheme.spacing2, y: cell.minY + numberHeight + CGFloat(line) * pitch,
                      width: max(cell.width - TranscriberTheme.spacing4, 0), height: rem(CalendarScreenBarMetrics.height))
    }

    @MainActor
    func track(at point: CGPoint) -> (any CalendarDragTrack)? {
        guard point.x >= gutter else { return nil }
        let index = cell(at: point)
        let week = index / 7, column = index % 7
        guard month.weeks.indices.contains(week) else { return nil }
        let row = month.weeks[week]
        let inCell = point.y - CGFloat(week) * rowHeight - numberHeight
        guard inCell >= 0 else { return nil }
        let line = Int(inCell / pitch)
        let slots = max(0, Int((rowHeight - numberHeight - TranscriberTheme.spacing4) / pitch))
        let plan = row.plan(column: column, slots: slots)
        let key: String
        let title: String
        var hex: String? = nil
        if let bar = row.bars.bars.first(where: {
            $0.row == line && line < row.barLimit(slots: slots) && $0.firstColumn <= column && column <= $0.lastColumn
        }) {
            key = bar.id
            title = month.items[bar.id]?.title ?? ""
            hex = month.items[bar.id]?.colorHex
        } else {
            let entry = line - plan.barRows
            guard entry >= 0, entry < plan.entries, row.days.indices.contains(column) else { return nil }
            let found = row.days[column].entries[entry]
            // A recording stands on the day it was made.
            guard found.block.meetingID == nil, let event = found.block.event else { return nil }
            key = CalendarAnswers.key(event)
            title = found.block.title
            hex = found.colorHex
        }
        guard let event = context.data.event(key: key), CalendarScreenDragRule.canDrag(event, context: context)
        else { return nil }
        return CalendarMonthTrack(
            board: self, shift: CalendarDayShift(event: event, calendar: context.calendar),
            title: title, hue: CalendarScreenHue.nearest(hexString: hex), line: line, pressCell: index, cell: index)
    }

    /// The cells the days of a slot cover.
    fileprivate func cells(of slot: CalendarEditSlot) -> [Int] {
        let calendar = context.calendar
        let first = calendar.startOfDay(for: slot.start)
        let last = calendar.startOfDay(for: max(slot.start, slot.end.addingTimeInterval(-1)))
        return days.enumerated().filter { $0.element.date >= first && $0.element.date <= last }.map(\.offset)
    }

    fileprivate func distance(from: Int, to: Int) -> Int {
        let days = days
        guard days.indices.contains(from), days.indices.contains(to) else { return 0 }
        return context.calendar.dateComponents([.day], from: days[from].date, to: days[to].date).day ?? 0
    }

    fileprivate func frames(_ cells: [Int], line: Int) -> [CGRect] { cells.map { lineFrame($0, line: line) } }

    fileprivate func cellFrames(_ cells: [Int]) -> [CGRect] { cells.map(cellFrame) }
}

/// An event of the month carried to another day at the same time of day.
struct CalendarMonthTrack: CalendarDragTrack {
    let board: CalendarMonthBoard
    let shift: CalendarDayShift
    let title: String
    let hue: CalendarFolderColour
    let line: Int
    let pressCell: Int
    var cell: Int

    var pointer: DragHandCursorPointer { .closedHand }

    mutating func move(to point: CGPoint) { cell = board.cell(at: point) }

    func preview(isCopy: Bool) -> CalendarDragPreview {
        let delta = board.distance(from: pressCell, to: cell)
        let cells = board.cells(of: shift.slot(by: delta))
        let start = shift.event.belongsInAllDayStrip
            ? "" : CalendarPageModel.clockLabel(shift.event.startDate, calendar: shift.calendar)
        return CalendarDragPreview(
            surface: .month, blocks: board.frames(cells, line: line),
            held: isCopy ? [] : board.frames(board.cells(of: shift.old), line: line),
            targets: board.cellFrames(cells), title: title, time: start, hue: hue)
    }

    func proposal(isCopy: Bool) -> CalendarEditProposal? {
        shift.proposal(by: board.distance(from: pressCell, to: cell), isCopy: isCopy)
    }
}
