// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Month View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. MONTH DATA
/// One meeting or event of one day, as a line of its cell shows it.
struct CalendarScreenMonthEntry: Equatable, Identifiable {
    let block: CalendarBlockData
    /// The calendar colour of the event, also of a recorded meeting that stores one.
    var colorHex: String? = nil
    var isPast = false
    /// An event no meeting stands behind: the line draws a step quieter than a meeting's.
    var isPlainEvent = false

    var id: TodayCardID { block.id }
}

struct CalendarScreenMonthDay: Equatable, Identifiable {
    let date: Date
    let dayNumber: Int
    let isOutsideMonth: Bool
    var entries: [CalendarScreenMonthEntry] = []

    var id: Date { date }
}

struct CalendarScreenMonthWeek: Equatable, Identifiable {
    let number: Int
    var days: [CalendarScreenMonthDay]
    /// The events of a day or more over the days of this week.
    var bars: CalendarStripLayout<String>

    var id: Date { days.first?.date ?? .distantPast }

    /// The bar rows a cell with room for `slots` lines draws. Where the bars take every line,
    /// the last one is kept for the more line.
    func barLimit(slots: Int) -> Int {
        bars.rowCount < slots ? bars.rowCount : max(slots - 1, 0)
    }

    /// What one cell of `slots` lines shows: the lines its bars take, the entries under them and
    /// how many of both are left for the more line. A more line takes one of the lines.
    func plan(column: Int, slots: Int) -> (barRows: Int, entries: Int, more: Int) {
        let limit = barLimit(slots: slots)
        let covering = bars.bars.filter { $0.firstColumn <= column && column <= $0.lastColumn }
        let depth = covering.filter { $0.row < limit }.map { $0.row + 1 }.max() ?? 0
        let hidden = covering.filter { $0.row >= limit }.count
        let count = days.indices.contains(column) ? days[column].entries.count : 0
        let free = max(slots - depth, 0)
        if hidden == 0 && count <= free { return (depth, count, 0) }
        let shown = max(free - 1, 0)
        return (depth, min(shown, count), count - min(shown, count) + hidden)
    }
}

/// Everything one shown month draws.
struct CalendarScreenMonth: Equatable {
    var weeks: [CalendarScreenMonthWeek] = []
    var items: [String: CalendarScreenBarItem] = [:]
    var today = Date.distantPast

    /// The page model's month, with the past account events it leaves out beside the recorded
    /// meetings, and the events of a day or more as bars in place of lines.
    static func make(anchor: Date, now: Date, data: CalendarScreenData, calendar: Calendar) -> CalendarScreenMonth {
        var inputs = data.inputs
        let timed = inputs.events.filter { !$0.belongsInAllDayStrip }
        inputs.events = timed
        let snapshot = CalendarPageModel.monthSnapshot(anchor: anchor, now: now, inputs: inputs, calendar: calendar)
        let list = CalendarScreenBarItem.items(data)
        let colors = Dictionary(timed.map { (CalendarAnswers.key($0), $0.calendarColorHex) },
                                uniquingKeysWith: { first, _ in first })
        let allNames = inputs.knownAs.values.reduce(into: Set(timed.map(CalendarAnswers.key))) { $0.formUnion($1) }
        let recorded: [(meeting: MeetingRecord, start: Date)] = inputs.recorded.compactMap { meeting in
            MeetingBrowserLogic.parseDate(meeting.startTime).map { (meeting, $0) }
        }
        var recordedByDay: [Date: [(meeting: MeetingRecord, start: Date)]] = [:]
        for entry in recorded { recordedByDay[calendar.startOfDay(for: entry.start), default: []].append(entry) }
        var eventsByDay: [Date: [UnifiedCalendarEvent]] = [:]
        for event in timed { eventsByDay[calendar.startOfDay(for: event.startDate), default: []].append(event) }

        let weeks = snapshot.weeks.map { cells -> CalendarScreenMonthWeek in
            let days = cells.map { cell -> CalendarScreenMonthDay in
                var meetingColors: [Int64: String] = [:]
                var past: [CalendarScreenMonthEntry] = []
                let shownKeys = Set(cell.entries.compactMap { $0.event.map(CalendarAnswers.key) })
                let meetings = recordedByDay[calendar.startOfDay(for: cell.date)] ?? []
                for event in eventsByDay[cell.date] ?? [] {
                    let key = CalendarAnswers.key(event)
                    let stored = meetings.filter {
                        CalendarMeetings.isStored($0.meeting, for: event, knownAs: inputs.knownAs[key] ?? [],
                                                  among: allNames, at: now, calendar: calendar)
                    }
                    if let color = event.calendarColorHex {
                        for match in stored { meetingColors[match.meeting.id] = color }
                    }
                    guard stored.isEmpty, event.endDate <= now, !shownKeys.contains(key) else { continue }
                    past.append(CalendarScreenMonthEntry(
                        block: CalendarBlockData(id: .event(key), title: event.title, start: event.startDate,
                                                 end: event.endDate, kind: .upcoming, event: event),
                        colorHex: event.calendarColorHex, isPast: true,
                        isPlainEvent: CalendarScreenEventRules.isPlain(event, plainKeys: inputs.plainEventKeys)))
                }
                let entries = cell.entries.map { block -> CalendarScreenMonthEntry in
                    let color = block.event.flatMap { colors[CalendarAnswers.key($0)] ?? nil }
                        ?? block.meetingID.flatMap { meetingColors[$0] }
                    return CalendarScreenMonthEntry(
                        block: block, colorHex: color,
                        isPast: block.kind == .recorded && block.end <= now,
                        isPlainEvent: block.event.map {
                            CalendarScreenEventRules.isPlain($0, plainKeys: inputs.plainEventKeys)
                        } ?? false)
                }
                return CalendarScreenMonthDay(
                    date: cell.date, dayNumber: cell.dayNumber, isOutsideMonth: cell.isOutsideMonth,
                    entries: merged(entries, past: past, isToday: cell.date == snapshot.today, now: now))
            }
            return CalendarScreenMonthWeek(
                number: days.first.map { TranscriberCalendarLogic.weekNumber(of: $0.date, calendar: calendar) } ?? 0,
                days: days,
                bars: CalendarScreenBarItem.layout(list, days: days.map(\.date), calendar: calendar))
        }
        return CalendarScreenMonth(
            weeks: weeks, items: Dictionary(list.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first }),
            today: snapshot.today)
    }

    /// The past events go among the entries by their start. Today keeps what can still be joined
    /// first.
    private static func merged(_ entries: [CalendarScreenMonthEntry], past: [CalendarScreenMonthEntry],
                               isToday: Bool, now: Date) -> [CalendarScreenMonthEntry] {
        guard !past.isEmpty else { return entries }
        let open = isToday ? entries.filter { $0.block.kind != .recorded && $0.block.end > now } : []
        let openIDs = Set(open.map(\.id))
        let rest = (entries.filter { !openIDs.contains($0.id) } + past)
            .sorted { ($0.block.start, $0.block.end, $0.block.title) < ($1.block.start, $1.block.end, $1.block.title) }
        return open + rest
    }
}

// MARK: - 2. MONTH VIEW
/// The month grid, which takes the room of the strip and the hours together: week numbers, seven
/// columns of one width, the events of a day or more as bars and as many lines a day as its cell
/// holds. A press on a day chooses it for the panel, a press on a line or a bar chooses that
/// item, and the more line or a double press opens the day. A narrow month shows a count per day.
struct CalendarScreenMonthView: View {
    let context: CalendarScreenContext

    private static let dragSpace = "calendar-screen-month-drag"

    private var calendar: Calendar { context.calendar }

    var body: some View {
        let _ = PerformanceCounters.count(.calendarMonthDrawing, scope: context.model.drag.scope)
        let month = CalendarScreenMonth.make(
            anchor: context.span.anchor, now: context.now, data: context.data, calendar: calendar)
        GeometryReader { proxy in
            let factor = TranscriberTheme.zoom.factor
            let gutter = rem(CalendarScreenMonthMetrics.weekGutter)
            let columnWidth = max(proxy.size.width - gutter, 0) / 7
            let countOnly = CalendarPageLayout.showsMonthCounts(pageWidth: proxy.size.width, factor: factor)
                || columnWidth / max(factor, 0.01) < CalendarScreenMonthMetrics.leastLineWidth
            let headHeight = rem(TranscriberRowHeight.sidebar.height)
            let rowsHeight = max(proxy.size.height - headHeight,
                                 CGFloat(month.weeks.count) * rem(CalendarScreenMonthMetrics.rowFloorHeight))
            let rowHeight = rowsHeight / CGFloat(max(month.weeks.count, 1))
            VStack(spacing: 0) {
                head(gutter: gutter, columnWidth: columnWidth)
                    .frame(height: headHeight)
                ScrollView(.vertical) {
                    VStack(spacing: 0) {
                        ForEach(month.weeks) { week in
                            row(week, month: month, gutter: gutter, columnWidth: columnWidth,
                                height: rowHeight, countOnly: countOnly)
                        }
                    }
                    .calendarDragSurface(.month, space: Self.dragSpace, context: context) { point in
                        // A count has no line to take hold of.
                        countOnly ? nil : CalendarMonthBoard(
                            month: month, gutter: gutter, columnWidth: columnWidth, rowHeight: rowHeight,
                            numberHeight: rem(CalendarScreenMonthMetrics.numberHeight),
                            pitch: rem(CalendarScreenBarMetrics.pitch), context: context).track(at: point)
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    // MARK: Head

    private func head(gutter: CGFloat, columnWidth: CGFloat) -> some View {
        let symbols = TranscriberCalendarLogic.weekdaySymbols(calendar: calendar)
        return HStack(spacing: 0) {
            Color.clear.frame(width: gutter)
            ForEach(Array(symbols.enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(symbol)
                    .frame(width: columnWidth)
            }
        }
        .frame(maxHeight: .infinity)
        .overlay(alignment: .bottom) { horizontalRule }
        .accessibilityHidden(true)
    }

    private var horizontalRule: some View {
        Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
            .accessibilityHidden(true)
    }

    // MARK: Week row

    private func row(_ week: CalendarScreenMonthWeek, month: CalendarScreenMonth, gutter: CGFloat,
                     columnWidth: CGFloat, height: CGFloat, countOnly: Bool) -> some View {
        let numberHeight = rem(CalendarScreenMonthMetrics.numberHeight)
        let pitch = rem(CalendarScreenBarMetrics.pitch)
        let slots = max(0, Int((height - numberHeight - TranscriberTheme.spacing4) / pitch))
        return HStack(spacing: 0) {
            Text("\(week.number)")
                .font(TranscriberTheme.caption())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut("\(week.number)")
                .frame(height: numberHeight)
                .frame(width: gutter, height: height, alignment: .top)
                .accessibilityLabel(CalendarScreenStripMonthCopy.weekNumber(week.number))
            ZStack(alignment: .topLeading) {
                HStack(spacing: 0) {
                    ForEach(Array(week.days.enumerated()), id: \.element.id) { column, day in
                        cell(day, week: week, month: month, column: column, slots: slots,
                             width: columnWidth, height: height, countOnly: countOnly)
                    }
                }
                if !countOnly {
                    CalendarScreenBarRows(
                        layout: week.bars, items: month.items, columnWidth: columnWidth,
                        rowLimit: week.barLimit(slots: slots), context: context)
                        .offset(y: numberHeight)
                }
            }
        }
        .frame(height: height, alignment: .top)
        .clipped()
        .overlay(alignment: .bottom) { horizontalRule }
    }

    // MARK: Cell

    private func cell(_ day: CalendarScreenMonthDay, week: CalendarScreenMonthWeek, month: CalendarScreenMonth,
                      column: Int, slots: Int, width: CGFloat, height: CGFloat, countOnly: Bool) -> some View {
        CalendarScreenMonthCellView(
            context: context, day: day, week: week, month: month, column: column,
            slots: slots, width: width, height: height, countOnly: countOnly)
    }
}

/// One day cell of the month. It holds its own hover state, so moving the pointer over a day
/// redraws this cell and never builds the month again.
private struct CalendarScreenMonthCellView: View {
    let context: CalendarScreenContext
    let day: CalendarScreenMonthDay
    let week: CalendarScreenMonthWeek
    let month: CalendarScreenMonth
    let column: Int
    let slots: Int
    let width: CGFloat
    let height: CGFloat
    let countOnly: Bool

    @State private var hovered = false
    @State private var moreHovered = false

    private var calendar: Calendar { context.calendar }

    var body: some View {
        let chosen = calendar.isDate(day.date, inSameDayAs: context.span.anchor)
        let today = day.date == month.today
        let covering = week.bars.bars.filter { $0.firstColumn <= column && column <= $0.lastColumn }
        let barTitles = covering.compactMap { month.items[$0.id]?.title }
        let plan = week.plan(column: column, slots: slots)
        return VStack(alignment: .leading, spacing: 0) {
            Button { choose(day.date) } label: {
                number(day, today: today, hovered: hovered)
            }
            .buttonStyle(.transcriberPlain)
            .frame(height: rem(CalendarScreenMonthMetrics.numberHeight))
            .accessibilityLabel(CalendarCopy.Month.cellLabel(
                day: dayLabel(day.date), countWords: countWords(day, barTitles: barTitles)))
            .accessibilityValue(state(chosen: chosen, today: today))
            .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
            .transcriberHelp(dayLabel(day.date))
            if countOnly {
                let count = day.entries.count + barTitles.count
                if count > 0 {
                    Text("\(count)")
                        .font(TranscriberTheme.captionSemibold())
                        // Gray, so the count never reads as a second day number.
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberHelp(CalendarScreenStripMonthCopy.events(count))
                        .transcriberCut("\(count)")
                        .frame(width: rem(CalendarScreenMonthMetrics.discSide))
                        .padding(.leading, TranscriberTheme.spacing4)
                }
            } else {
                Color.clear.frame(height: CGFloat(plan.barRows) * rem(CalendarScreenBarMetrics.pitch))
                ForEach(day.entries.prefix(plan.entries)) { entry in
                    line(entry, width: width)
                        .frame(height: rem(CalendarScreenBarMetrics.height))
                        .padding(.bottom, TranscriberTheme.spacing2)
                }
                if plan.more > 0 { moreLine(day.date, count: plan.more) }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TranscriberTheme.spacing2)
        .frame(width: width, height: height, alignment: .topLeading)
        .contentShape(Rectangle())
        .onTapGesture { choose(day.date) }
        .onTapGesture(count: 2) { open(day.date) }
        .transcriberPointer()
        .onHover { hovered = $0 }
        .clipped()
        .overlay(alignment: .leading) { verticalRule }
        .overlay {
            if chosen {
                Rectangle()
                    .strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    private var verticalRule: some View {
        Rectangle().fill(TranscriberTheme.listHairline).frame(width: TranscriberTheme.hairline)
            .accessibilityHidden(true)
    }

    /// The day number. Today carries the mark of the month grid.
    private func number(_ day: CalendarScreenMonthDay, today: Bool, hovered: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            Group {
                if today {
                    TranscriberMonthGrid.todayMark(day.dayNumber)
                } else {
                    Text("\(day.dayNumber)")
                        .font(TranscriberTheme.captionSemibold())
                        .monospacedDigit()
                        .foregroundStyle(day.isOutsideMonth ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                        .frame(width: rem(CalendarScreenMonthMetrics.discSide),
                               height: rem(CalendarScreenMonthMetrics.discSide))
                        .background(hovered ? TranscriberTheme.surfaceSelected : Color.clear,
                                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                }
            }
            // Today's disc is a little larger and keeps its number on the line of the others.
            .frame(width: rem(CalendarScreenMonthMetrics.discSide))
            if day.isOutsideMonth, day.dayNumber == 1 {
                let symbol = day.date.formatted(Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone)
                    .month(.abbreviated))
                Text(symbol)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(symbol)
            }
        }
        .padding(.leading, TranscriberTheme.spacing4)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func line(_ entry: CalendarScreenMonthEntry, width: CGFloat) -> some View {
        let block = entry.block
        let live = block.kind == .live || (!entry.isPast && CalendarBlockPalette.hasStarted(block, at: context.now))
        let hue = live ? TranscriberTheme.recording : CalendarScreenHue.nearest(hexString: entry.colorHex).color
        // An event no meeting stands behind reads a step quieter than a meeting, as the week
        // grid draws it: the past strength of its bar, the quiet title ink and the quiet time.
        let isPlain = entry.isPlainEvent
        let start = CalendarPageModel.clockLabel(block.start, calendar: calendar)
        let search = context.model.searchText
        let found = !search.isEmpty && block.title.localizedCaseInsensitiveContains(search)
        let pick = { context.model.choose(.block(block.id)) }
        let sections = block.event.map { CalendarScreenBlockMenu.sections(for: $0, context: context) } ?? []
        let room = (width - 2 * TranscriberTheme.spacing2) / max(TranscriberTheme.zoom.factor, 0.01)
        let keepsStart = TranscriberEventCardLineLayout.rowKeepsStart(
            title: block.title, startText: start, availableWidth: room, titleSize: TranscriberStep.text13,
            titleWeight: entry.isPast ? .regular : .medium)
        return TranscriberEventCard(
            title: block.title,
            isSelected: context.model.chosenBlockID == block.id || found,
            form: .row,
            lineColor: hue.opacity(CalendarScreenTint.bar(isPast: entry.isPast, isPlainEvent: isPlain)),
            startText: keepsStart ? start : nil,
            availableWidth: room,
            // A line still to come stands heavier than one that is over.
            titleFont: entry.isPast ? TranscriberTheme.caption() : TranscriberTheme.captionMedium(),
            titleTextWeight: entry.isPast ? .regular : .medium,
            titleInk: entry.isPast || isPlain ? TranscriberTheme.textRow : TranscriberTheme.textPrimary,
            timeInk: live && !isPlain ? TranscriberTheme.recording : TranscriberTheme.textTertiary,
            helpText: ([keepsStart ? nil : start, block.title, block.folderName] as [String?])
                .compactMap { $0 }.joined(separator: ", "),
            accessibilityLabel: CalendarCopy.Shared.blockLabel(
                title: block.title, start: start,
                end: CalendarPageModel.clockLabel(block.end, calendar: calendar),
                kind: entry.isPast && block.event != nil
                    ? CalendarScreenStripMonthCopy.pastEvent : block.kind.accessibleLabel,
                trailing: block.trailing, folder: block.folderName),
            onSelect: pick,
            onActivate: pick)
            .transcriberItemContextMenu(
                itemID: "calendar-screen-month-\(block.id)", title: block.title, sections: sections,
                isEnabled: !sections.isEmpty)
    }

    private func moreLine(_ day: Date, count: Int) -> some View {
        let words = CalendarScreenStripMonthCopy.more(count)
        return Button { open(day) } label: {
            Text(words)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(words)
                .padding(.horizontal, TranscriberTheme.spacing8)
                .frame(height: rem(CalendarScreenBarMetrics.height))
                .background(moreHovered ? TranscriberTheme.surfaceSelected : Color.clear,
                            in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        }
        .buttonStyle(.transcriberPlain)
        .onHover { moreHovered = $0 }
        .transcriberHelp(dayLabel(day))
    }

    // MARK: Actions

    private func choose(_ day: Date) {
        // The day and its list are one destination, held until any form write has landed.
        context.model.trigger(.chooseOther, destination: .chooseDay(day))
    }

    private func open(_ day: Date) {
        context.model.trigger(.chooseOther, destination: .openDay(day))
    }

    // MARK: Words

    private func dayLabel(_ day: Date) -> String {
        day.formatted(Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone)
            .weekday(.wide).day().month(.wide).year())
    }

    private func countWords(_ day: CalendarScreenMonthDay, barTitles: [String]) -> String {
        let past = day.entries.filter { $0.isPast && $0.block.event != nil }.count
        let recorded = day.entries.filter { $0.block.kind != .upcoming }.count
        let upcoming = day.entries.count - past - recorded
        var parts: [String] = []
        if recorded > 0 { parts.append(CalendarCopy.Month.recordedCount(recorded)) }
        if upcoming > 0 { parts.append(CalendarCopy.Month.upcomingCount(upcoming)) }
        if past > 0 { parts.append(CalendarScreenStripMonthCopy.pastCount(past)) }
        if !barTitles.isEmpty { parts.append(CalendarScreenStripMonthCopy.allDayTitles(barTitles)) }
        return parts.isEmpty ? CalendarCopy.Month.noMeetings : parts.joined(separator: ", ")
    }

    private func state(chosen: Bool, today: Bool) -> String {
        var words: [String] = []
        if chosen { words.append(CalendarCopy.Month.chosen) }
        if today { words.append(CalendarCopy.Shared.today) }
        return words.joined(separator: ", ")
    }
}

// MARK: - 3. METRICS
/// Lengths of the month that no shared role carries, in unzoomed points.
private enum CalendarScreenMonthMetrics {
    static let weekGutter: CGFloat = TranscriberStep.space32
    static let numberHeight: CGFloat = 24
    static let discSide: CGFloat = 20
    /// Under this column width a cell shows its count in place of lines.
    static let leastLineWidth: CGFloat = 56
    /// The least height of one week row holds the number, two bars, one line and the more line,
    /// so a busy day under two bars still names an event and a short window scrolls instead.
    static let rowFloorHeight: CGFloat = numberHeight + 4 * CalendarScreenBarMetrics.pitch + TranscriberStep.space4
}
