// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Strip View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. BAR ITEMS
/// One event that lasts a day or more, as a bar of the strip and of the month shows it.
struct CalendarScreenBarItem: Equatable, Identifiable {
    /// The key the page model gives an event's block, so a press names the same item everywhere.
    let id: String
    let title: String
    let start: Date
    let end: Date
    var colorHex: String? = nil
    var isPending = false

    /// The all day events and the timed events of a day or more, each once, earliest first.
    static func items(_ data: CalendarScreenData) -> [CalendarScreenBarItem] {
        var seen: Set<String> = []
        let events = data.allDayEvents + data.inputs.events.filter(\.belongsInAllDayStrip)
        return events.compactMap { event -> CalendarScreenBarItem? in
            let key = CalendarAnswers.key(event)
            guard seen.insert(key).inserted else { return nil }
            return CalendarScreenBarItem(
                id: key, title: event.title, start: event.startDate, end: event.endDate,
                colorHex: event.calendarColorHex, isPending: event.myResponse == .needsAction)
        }
        .sorted { ($0.start, $0.title, $0.id) < ($1.start, $1.title, $1.id) }
    }

    static func layout(_ items: [CalendarScreenBarItem], days: [Date], calendar: Calendar) -> CalendarStripLayout<String> {
        CalendarStripLayout.layout(
            items.map { CalendarInterval(id: $0.id, start: $0.start, end: $0.end) }, days: days, calendar: calendar)
    }

    /// The days of the event in words. The end is exclusive, so a midnight end names the day before.
    func span(calendar: Calendar) -> String {
        let style = Date.FormatStyle(calendar: calendar, timeZone: calendar.timeZone)
            .weekday(.abbreviated).day().month(.abbreviated)
        let last = max(start, end.addingTimeInterval(-1))
        let first = start.formatted(style)
        guard !calendar.isDate(start, inSameDayAs: last) else { return first }
        return "\(first) – \(last.formatted(style))"
    }
}

// MARK: - 2. METRICS
/// Lengths the strip and the month share, in unzoomed points.
enum CalendarScreenBarMetrics {
    static let height: CGFloat = 18
    /// One row with the room under its bar.
    static let pitch: CGFloat = height + TranscriberStep.space2
    static let lineWidth: CGFloat = TranscriberEventCardMetrics.lineWidth
    /// The rows the strip shows before it scrolls.
    static let shownRows = 5
}

// MARK: - 3. BAR
/// One bar over the days it covers. A side that goes on past the shown days ends flat.
struct CalendarScreenBarView: View {
    let item: CalendarScreenBarItem
    let calendar: Calendar
    let now: Date
    let isChosen: Bool
    let startsEarlier: Bool
    let endsLater: Bool
    let onSelect: () -> Void

    @State private var isHovering = false

    private var isPast: Bool { item.end <= now }

    var body: some View {
        let hue = CalendarScreenHue.nearest(hexString: item.colorHex).color
        let corner = TranscriberTheme.cornerSmall
        let shape = UnevenRoundedRectangle(
            topLeadingRadius: startsEarlier ? 0 : corner, bottomLeadingRadius: startsEarlier ? 0 : corner,
            bottomTrailingRadius: endsLater ? 0 : corner, topTrailingRadius: endsLater ? 0 : corner)
        let span = item.span(calendar: calendar)
        Button(action: onSelect) {
            Text(item.title)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(isPast ? TranscriberTheme.textRow : TranscriberTheme.textPrimary)
                .transcriberCut(item.title)
                .padding(.leading, TranscriberTheme.spacing8)
                .padding(.trailing, TranscriberTheme.spacing4)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .background(hue.opacity(CalendarScreenTint.fill(
                    isPast: isPast, isActive: isChosen || isHovering, isPending: item.isPending)))
                .overlay(alignment: .leading) {
                    if !startsEarlier {
                        Rectangle()
                            .fill(hue.opacity(CalendarScreenTint.bar(isPast: isPast)))
                            .frame(width: rem(CalendarScreenBarMetrics.lineWidth))
                            .accessibilityHidden(true)
                    }
                }
                .clipShape(shape)
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberPlain)
        .onHover { isHovering = $0 }
        .transcriberHelp(span)
        .accessibilityLabel(CalendarScreenStripMonthCopy.barLabel(title: item.title, span: span))
        .accessibilityAddTraits(isChosen ? [.isButton, .isSelected] : .isButton)
    }
}

/// The bars of one laid out run of days, placed over columns of one width. The rows at and past
/// `rowLimit` are left out.
struct CalendarScreenBarRows: View {
    let layout: CalendarStripLayout<String>
    let items: [String: CalendarScreenBarItem]
    let columnWidth: CGFloat
    var rowLimit = Int.max
    let context: CalendarScreenContext

    private func menu(_ id: String) -> [TranscriberActionSection] {
        let events = context.data.allDayEvents + context.data.inputs.events
        guard let event = events.first(where: { CalendarAnswers.key($0) == id }) else { return [] }
        return CalendarScreenBlockMenu.sections(for: event, context: context)
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear.frame(width: columnWidth * CGFloat(layout.columnCount), height: 0)
            ForEach(layout.bars.filter { $0.row < rowLimit }, id: \.id) { bar in
                if let item = items[bar.id] {
                    let gap = TranscriberTheme.spacing2
                    let leading = bar.startsEarlier ? 0 : gap
                    let trailing = bar.endsLater ? 0 : gap
                    let columns = CGFloat(bar.lastColumn - bar.firstColumn + 1)
                    // The menu is built once per bar, for its sections and for whether it opens.
                    let sections = menu(item.id)
                    CalendarScreenBarView(
                        item: item, calendar: context.calendar, now: context.now,
                        isChosen: context.model.chosenBlockID == .event(item.id) || isFound(item),
                        startsEarlier: bar.startsEarlier, endsLater: bar.endsLater,
                        onSelect: {
                            // The draft is already the chosen item, and has no event to open.
                            guard item.id != CalendarStripBoard.draftID else { return }
                            context.model.choose(.block(.event(item.id)))
                        })
                        .transcriberItemContextMenu(
                            itemID: "calendar-screen-bar-\(item.id)", title: item.title, sections: sections,
                            isEnabled: !sections.isEmpty)
                        .frame(width: max(columns * columnWidth - leading - trailing, 0),
                               height: rem(CalendarScreenBarMetrics.height))
                        .offset(x: CGFloat(bar.firstColumn) * columnWidth + leading,
                                y: CGFloat(bar.row) * rem(CalendarScreenBarMetrics.pitch))
                }
            }
        }
    }

    private func isFound(_ item: CalendarScreenBarItem) -> Bool {
        let search = context.model.searchText
        return !search.isEmpty && item.title.localizedCaseInsensitiveContains(search)
    }
}

// MARK: - 3b. FREE CELL
/// The free space of one day column in the strip. A click makes an all day draft on that day,
/// through the same receiver a drag hands its proposal to, so a standing draft is answered
/// first. A quiet plus shows on hover. The bars stand over this cell and take their own clicks.
struct CalendarScreenStripCell: View {
    let day: Date
    let width: CGFloat
    let height: CGFloat
    let context: CalendarScreenContext

    @State private var isHovering = false

    var body: some View {
        let calendar = context.calendar
        let words = CalendarScreenPanelModel.words(day, format: "EEEE d MMM", calendar: calendar)
        Button {
            let start = calendar.startOfDay(for: day)
            let end = calendar.date(byAdding: .day, value: 1, to: start) ?? start.addingTimeInterval(86_400)
            let slot = CalendarEditSlot(start: start, end: end, isAllDay: true)
            var draft = CalendarEventDraft()
            draft.start = start
            draft.end = end
            draft.isAllDay = true
            context.dragReceiver.take(CalendarEditProposal(kind: .create, new: slot, draft: draft))
        } label: {
            ZStack {
                Color.clear
                if isHovering {
                    TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                }
            }
            .frame(width: width, height: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberPlain)
        .onHover { isHovering = $0 }
        .transcriberHelp(CalendarScreenStripMonthCopy.newAllDay(words))
        .accessibilityLabel(CalendarScreenStripMonthCopy.newAllDay(words))
    }
}

// MARK: - 4. STRIP
/// The all day bars over the day columns of the grid. It takes the height its bars need, none
/// without them. Past five rows it scrolls by itself and names what lies below under each day,
/// and the arrow at its left folds it to one row of counts.
struct CalendarScreenStripView: View {
    let context: CalendarScreenContext

    private var isFolded: Bool { context.model.isStripFolded }
    @State private var firstRow = 0

    private static let scrollSpace = "calendar-screen-strip"
    private static let dragSpace = "calendar-screen-strip-drag"

    var body: some View {
        let _ = PerformanceCounters.count(.calendarStripDrawing, scope: context.model.drag.scope)
        let list = shownItems
        let layout = CalendarScreenBarItem.layout(list, days: context.span.days, calendar: context.calendar)
        // The row always stands in day and week, one line high when no bar fills it.
        strip(layout, items: Dictionary(list.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first }))
    }

    /// The events of the strip, with a new all day event that is not written yet among them.
    private var shownItems: [CalendarScreenBarItem] {
        var list = CalendarScreenBarItem.items(context.data)
        if case .draft(let draft) = context.model.panelContent, draft.event.isAllDay {
            list.append(CalendarScreenBarItem(
                id: CalendarStripBoard.draftID, title: CalendarScreenGridCopy.newEvent, start: draft.event.start,
                end: draft.event.end, isPending: true))
        }
        return list
    }

    private func strip(_ layout: CalendarStripLayout<String>, items: [String: CalendarScreenBarItem]) -> some View {
        let folds = layout.rowCount > 1
        let folded = folds && isFolded
        let pitch = rem(CalendarScreenBarMetrics.pitch)
        // One row stands even without bars, so its free space can be clicked.
        let shown = folded ? 1 : max(min(layout.rowCount, CalendarScreenBarMetrics.shownRows), 1)
        let overflows = !folded && layout.rowsBelow(CalendarScreenBarMetrics.shownRows) > 0
        let rowsHeight = CGFloat(shown) * pitch
        let height = rowsHeight + (overflows ? pitch : 0) + TranscriberTheme.spacing4
        return VStack(spacing: 0) {
            GeometryReader { proxy in
                let gutter = rem(CalendarScreenLayout.gutter)
                let columnWidth = max(proxy.size.width - gutter, 0) / CGFloat(max(layout.columnCount, 1))
                HStack(alignment: .top, spacing: 0) {
                    VStack {
                        if folds { foldButton(folded: folded) }
                    }
                    .frame(width: gutter, alignment: .trailing)
                    if folded {
                        counts(layout, items: items, columnWidth: columnWidth)
                    } else {
                        unfolded(layout, items: items, columnWidth: columnWidth, rowsHeight: rowsHeight,
                                 overflows: overflows)
                    }
                }
            }
            .frame(height: height)
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
                .accessibilityHidden(true)
        }
        .padding(.top, TranscriberTheme.spacing2)
        .background {
            // An empty place of the strip is outside the form too: a click there answers a
            // standing draft. The bars and their buttons stand over this layer.
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { context.model.trigger(.clickAway) }
                .accessibilityHidden(true)
        }
    }

    private func foldButton(folded: Bool) -> some View {
        let label = folded ? CalendarScreenStripMonthCopy.unfold : CalendarScreenStripMonthCopy.fold
        return Button { context.model.setStripFolded(!folded) } label: {
            TranscriberIcon(folded ? .caretDown : .caretUp, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                .frame(width: rem(TranscriberControlSize.compact.height), height: rem(CalendarScreenBarMetrics.height))
                .contentShape(Rectangle())
        }
        .transcriberIconButton(help: label, size: .compact)
        .frame(height: rem(CalendarScreenBarMetrics.height))
        .accessibilityLabel(label)
        .padding(.trailing, TranscriberTheme.spacing4)
    }

    private func unfolded(_ layout: CalendarStripLayout<String>, items: [String: CalendarScreenBarItem],
                          columnWidth: CGFloat, rowsHeight: CGFloat, overflows: Bool) -> some View {
        let pitch = rem(CalendarScreenBarMetrics.pitch)
        // The cells stand one row high even when no bar does, so free space is always clickable.
        let contentHeight = max(CGFloat(layout.rowCount), 1) * pitch
        let hidden = layout.hiddenCounts(keeping: firstRow + CalendarScreenBarMetrics.shownRows)
        return ScrollViewReader { scroll in
            VStack(spacing: 0) {
                ScrollView(.vertical) {
                    CalendarScreenBarRows(layout: layout, items: items, columnWidth: columnWidth, context: context)
                        .frame(width: columnWidth * CGFloat(layout.columnCount),
                               height: contentHeight, alignment: .topLeading)
                        // Free space makes an all day draft on its day; the bars stand over
                        // this layer and take their own clicks. The cells stand inside the drag
                        // surface, as the day heads do: behind it its full-frame shape would
                        // take every click before the cells saw it.
                        .background {
                            HStack(spacing: 0) {
                                ForEach(context.span.days, id: \.self) { day in
                                    CalendarScreenStripCell(
                                        day: day, width: columnWidth, height: contentHeight, context: context)
                                }
                            }
                        }
                        .calendarDragSurface(.strip, space: Self.dragSpace, context: context) { point in
                            CalendarStripBoard(
                                days: context.span.days, layout: layout, items: items, columnWidth: columnWidth,
                                context: context).track(at: point)
                        }
                        // Marks under the offset bars, so a press on N more has a place to scroll to.
                        .background(alignment: .top) {
                            VStack(spacing: 0) {
                                ForEach(0..<layout.rowCount, id: \.self) { row in
                                    Color.clear.frame(height: pitch).id(row)
                                }
                            }
                        }
                        .onGeometryChange(for: CGFloat.self) { proxy in
                            proxy.frame(in: .named(Self.scrollSpace)).minY
                        } action: { offset in
                            firstRow = max(0, Int((-offset / max(pitch, 1)).rounded()))
                        }
                }
                .coordinateSpace(.named(Self.scrollSpace))
                .scrollBounceBehavior(.basedOnSize)
                .frame(height: rowsHeight)
                if overflows {
                    HStack(spacing: 0) {
                        ForEach(Array(hidden.enumerated()), id: \.offset) { _, count in
                            moreLabel(count) { scroll.scrollTo(layout.rowCount - 1, anchor: .bottom) }
                                .frame(width: columnWidth)
                        }
                    }
                    .frame(height: pitch)
                }
            }
        }
        .frame(width: columnWidth * CGFloat(layout.columnCount))
    }

    @ViewBuilder
    private func moreLabel(_ count: Int, action: @escaping () -> Void) -> some View {
        if count > 0 {
            Button(action: action) {
                Text(CalendarScreenStripMonthCopy.more(count))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(CalendarScreenStripMonthCopy.more(count))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.transcriberPlain)
        } else {
            Color.clear
        }
    }

    /// The folded strip: how many events each day holds, with their titles on hover.
    private func counts(_ layout: CalendarStripLayout<String>, items: [String: CalendarScreenBarItem],
                        columnWidth: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<layout.columnCount, id: \.self) { column in
                let titles = layout.bars.filter { $0.firstColumn <= column && column <= $0.lastColumn }
                    .compactMap { items[$0.id]?.title }
                Group {
                    if titles.isEmpty {
                        // An empty column of the folded row is free space too: the same cell
                        // the unfolded row stands on, so its click makes an all day draft.
                        CalendarScreenStripCell(
                            day: context.span.days[column], width: columnWidth,
                            height: rem(CalendarScreenBarMetrics.height), context: context)
                    } else {
                        Button { context.model.setStripFolded(false) } label: {
                            Text(CalendarScreenStripMonthCopy.events(titles.count))
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                                .transcriberCut(CalendarScreenStripMonthCopy.events(titles.count))
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.transcriberPlain)
                        .transcriberHelp(titles.joined(separator: "\n"))
                    }
                }
                .frame(width: columnWidth, height: rem(CalendarScreenBarMetrics.height))
            }
        }
    }
}
