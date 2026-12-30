// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Month View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. MONTH VIEW
/// The month of the chosen day: whole week rows from the week the month starts in, the days of
/// the months before and after dimmed, at most three meetings a day with a more line for the
/// rest, and today marked by the quiet mark of the month grid. Weekend columns stand narrower
/// than the rest, and below 600 unzoomed points every column stands at one width and each day
/// shows its count. A press on a day chooses it without a pane, a press on a meeting line
/// chooses that meeting for its pane, and the more line, a double press or Return opens the day.
struct CalendarMonthView: View {
    let snapshot: CalendarMonthSnapshot
    let chosenDay: Date
    var calendar: Calendar = .current
    var hoveredBlockID: TodayCardID? = nil
    /// The day whose more line a picture holds hovered.
    var forcedHoverMoreDay: Date? = nil
    let onChooseDay: (Date) -> Void
    let onOpenDay: (Date) -> Void
    /// A press on one meeting line, as a press on a week block chooses it.
    var onChooseMeeting: (CalendarBlockData) -> Void = { _ in }

    @State private var hoveredDay: Date? = nil
    @State private var hoveredMoreDay: Date? = nil

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let factor = TranscriberTheme.zoom.factor
            let equal = CalendarPageLayout.equalWeekendColumns(pageWidth: width, factor: factor)
            let pageCounts = CalendarPageLayout.showsMonthCounts(pageWidth: width, factor: factor)
            let weekendCount = snapshot.weeks.first?.filter(\.isWeekend).count ?? 0
            let weekendWidth = equal ? 0 : rem(CalendarMonthMetrics.weekendWidth)
            let leading = TranscriberTheme.spacing12
            let weekdayWidth = max(((width - leading - CGFloat(weekendCount) * weekendWidth)
                                    / CGFloat(max(7 - weekendCount, 1))).rounded(.down), 0)
            let widths = (snapshot.weeks.first ?? []).map { cell -> CGFloat in
                if equal { return max((width - leading) / 7, 0) }
                return cell.isWeekend ? weekendWidth : weekdayWidth
            }
            let headerHeight = rem(TranscriberRowHeight.sidebar.height)
            let rowsHeight = max(proxy.size.height - headerHeight,
                                 CGFloat(snapshot.weeks.count) * rem(CalendarMonthMetrics.rowFloorHeight))
            let rowHeight = rowsHeight / CGFloat(max(snapshot.weeks.count, 1))
            VStack(spacing: 0) {
                header(equal: equal, leading: leading)
                    .frame(height: headerHeight)
                ScrollView(.vertical) {
                    VStack(spacing: 0) {
                        ForEach(Array(snapshot.weeks.enumerated()), id: \.offset) { rowIndex, week in
                            HStack(alignment: .top, spacing: 0) {
                                ForEach(Array(week.enumerated()), id: \.element.id) { columnIndex, cell in
                                    // Weekday cells share what the fixed weekend cells leave,
                                    // so the row fills the width at every window size.
                                    Group {
                                        if !equal, cell.isWeekend {
                                            cellView(cell, estimatedWidth: columnIndex < widths.count ? widths[columnIndex] : 0,
                                                     pageCounts: pageCounts, factor: factor, columnIndex: columnIndex,
                                                     rowHeight: rowHeight, isFirstRow: rowIndex == 0)
                                                .frame(width: rem(CalendarMonthMetrics.weekendWidth))
                                        } else {
                                            cellView(cell, estimatedWidth: columnIndex < widths.count ? widths[columnIndex] : 0,
                                                     pageCounts: pageCounts, factor: factor, columnIndex: columnIndex,
                                                     rowHeight: rowHeight, isFirstRow: rowIndex == 0)
                                                .frame(maxWidth: .infinity)
                                        }
                                    }
                                }
                            }
                            .frame(height: rowHeight)
                            .overlay(alignment: .top) {
                                if rowIndex > 0 {
                                    Rectangle()
                                        .fill(TranscriberTheme.listHairline)
                                        .frame(height: TranscriberTheme.hairline)
                                        .accessibilityHidden(true)
                                }
                            }
                        }
                    }
                    .padding(.leading, leading)
                    .frame(height: rowsHeight)
                    .clipped()
                }
                .contentMargins(.top, 0, for: .scrollContent)
                .scrollBounceBehavior(.basedOnSize)
            }
        }
    }

    // MARK: - 2. HEAD
    private func header(equal: Bool, leading: CGFloat) -> some View {
        let symbols = TranscriberCalendarLogic.weekdaySymbols(calendar: calendar)
        let firstWeek = snapshot.weeks.first ?? []
        return HStack(spacing: 0) {
            ForEach(Array(firstWeek.enumerated()), id: \.offset) { index, cell in
                Group {
                    if !equal, cell.isWeekend {
                        Text(index < symbols.count ? symbols[index] : "")
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .transcriberCut(index < symbols.count ? symbols[index] : "")
                            .frame(width: rem(CalendarMonthMetrics.weekendWidth), alignment: .center)
                    } else {
                        Text(index < symbols.count ? symbols[index] : "")
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .transcriberCut(index < symbols.count ? symbols[index] : "")
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, TranscriberTheme.spacing4)
                    }
                }
            }
        }
        .padding(.leading, leading)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(TranscriberTheme.listHairline)
                .frame(height: TranscriberTheme.hairline)
                .accessibilityHidden(true)
        }
        .accessibilityHidden(true)
    }

    // MARK: - 3. CELL
    private func cellView(_ cell: CalendarMonthCellData, estimatedWidth: CGFloat, pageCounts: Bool,
                          factor: CGFloat, columnIndex: Int, rowHeight: CGFloat, isFirstRow: Bool) -> some View {
        let chosen = calendar.isDate(cell.date, inSameDayAs: chosenDay)
        let today = cell.date == snapshot.today
        let countOnly = pageCounts || estimatedWidth / max(factor, 0.01) < CalendarMonthMetrics.leastEntryWidth
        let hovered = hoveredDay == cell.date
        return VStack(alignment: cell.isWeekend ? .center : .leading, spacing: TranscriberTheme.spacing2) {
            Button { onChooseDay(cell.date) } label: {
                numberRow(cell, today: today, hovered: hovered)
            }
            .buttonStyle(.transcriberPlain)
            .accessibilityLabel(CalendarCopy.Month.cellLabel(day: dayLabel(cell.date), countWords: countWords(cell)))
            .accessibilityValue(accessibilityState(cell, chosen: chosen, today: today))
            .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
            .transcriberHelp(cell.date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
            if countOnly {
                if !cell.entries.isEmpty {
                    // The count stands where its day number stands, centred in the same disc
                    // width, so the two lines share one edge at every cell width.
                    Text("\(cell.entries.count)")
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut("\(cell.entries.count)")
                        .frame(width: rem(CalendarMonthMetrics.todayDiscSide), alignment: .center)
                }
            } else {
                // The lines are counted from the height of the row, so no line is cut and the
                // more line always stands with what it counts.
                let shown = CalendarMonthMetrics.shownEntries(cell.entries.count, rowHeight: rowHeight)
                let hidden = cell.entries.count - shown
                ForEach(Array(cell.entries.prefix(shown))) { entry in
                    let palette = CalendarBlockPalette.resolve(
                        kind: entry.kind, started: CalendarBlockPalette.hasStarted(entry, at: snapshot.now),
                        folderColour: entry.folderColour, chosen: false, hovered: false)
                    let startLabel = CalendarPageModel.clockLabel(entry.start, calendar: calendar)
                    TranscriberEventCard(
                        title: entry.title,
                        form: .row,
                        lineColor: palette.line,
                        startText: startLabel,
                        availableWidth: estimatedWidth / max(factor, 0.01),
                        titleFont: TranscriberTheme.caption(),
                        titleTextWeight: .regular,
                        titleInk: palette.titleInk,
                        timeInk: palette.timeInk,
                        helpText: entry.folderName.map { "\(entry.title), \($0)" } ?? entry.title,
                        forceHover: hoveredBlockID == entry.id,
                        accessibilityLabel: CalendarCopy.Shared.blockLabel(
                            title: entry.title,
                            start: startLabel,
                            end: CalendarPageModel.clockLabel(entry.end, calendar: calendar),
                            kind: entry.kind.accessibleLabel,
                            trailing: entry.trailing,
                            folder: entry.folderName),
                        onSelect: { onChooseMeeting(entry) },
                        onActivate: { onChooseMeeting(entry) })
                }
                if hidden > 0 {
                    // The more line carries its own hover, apart from the hover of its day.
                    let moreHovered = hoveredMoreDay == cell.date || forcedHoverMoreDay == cell.date
                    Button { onOpenDay(cell.date) } label: {
                        Text(CalendarCopy.Month.more(hidden))
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .transcriberCut(CalendarCopy.Month.more(hidden))
                            .padding(.horizontal, TranscriberTheme.spacing4)
                            .padding(.vertical, TranscriberTheme.spacing2)
                            .background(moreHovered ? TranscriberTheme.surfaceSelected : Color.clear,
                                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                    }
                    .buttonStyle(.transcriberPlain)
                    .padding(.leading, TranscriberTheme.spacing6)
                    .onHover { hovering in
                        if hovering {
                            hoveredMoreDay = cell.date
                        } else if hoveredMoreDay == cell.date {
                            hoveredMoreDay = nil
                        }
                    }
                    .accessibilityLabel(CalendarCopy.Month.more(hidden))
                    .transcriberHelp(dayLabel(cell.date))
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TranscriberTheme.spacing2)
        .padding(.vertical, TranscriberTheme.spacing4)
        // The cell stands at the height of its row, so its number line and its first
        // chip line stand at the same place in every cell of the week. The day itself
        // carries no plate: today stands by its number, and a hover stands on the number.
        .frame(maxWidth: .infinity, minHeight: rowHeight, maxHeight: rowHeight, alignment: .topLeading)
        .contentShape(Rectangle())
        .onTapGesture { onChooseDay(cell.date) }
        .onTapGesture(count: 2) { onOpenDay(cell.date) }
        .transcriberPointer()
        .onHover { hovering in
            if hovering {
                hoveredDay = cell.date
            } else if hoveredDay == cell.date {
                hoveredDay = nil
            }
        }
        .clipped()
        .overlay(alignment: .leading) {
            if columnIndex > 0 {
                // The first row line runs up to the head line above the grid, so the
                // column lines start at the head line in every row.
                GeometryReader { proxy in
                    Rectangle()
                        .fill(TranscriberTheme.listHairline)
                        .frame(width: TranscriberTheme.hairline,
                               height: proxy.size.height + (isFirstRow ? TranscriberTheme.spacing8 : 0))
                        .offset(y: isFirstRow ? -TranscriberTheme.spacing8 : 0)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    private func numberRow(_ cell: CalendarMonthCellData, today: Bool, hovered: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            // Every number keeps one room, so today's mark never changes the row it stands in.
            Group {
                if today {
                    TranscriberMonthGrid.todayMark(cell.dayNumber)
                        .overlay {
                            if hovered {
                                Circle().strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
                            }
                        }
                } else {
                    Text("\(cell.dayNumber)")
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(cell.isOutsideMonth ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                        .frame(width: rem(CalendarMonthMetrics.todayDiscSide),
                               height: rem(CalendarMonthMetrics.todayDiscSide))
                        .background {
                            Circle().fill(hovered ? TranscriberTheme.surfaceSelected : TranscriberTheme.backgroundBase)
                        }
                        .lineLimit(1)
                }
            }
            .frame(width: rem(CalendarMonthMetrics.todayDiscSide), height: rem(CalendarMonthMetrics.todayDiscSide))
            if cell.isOutsideMonth, cell.dayNumber == 1 {
                Text(monthSymbol(cell.date))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(monthSymbol(cell.date))
            }
        }
        .frame(maxWidth: .infinity, minHeight: rem(CalendarMonthMetrics.todayDiscSide),
               maxHeight: rem(CalendarMonthMetrics.todayDiscSide),
               alignment: cell.isWeekend ? .center : .leading)
    }

    private func monthSymbol(_ date: Date) -> String {
        let symbols = calendar.shortMonthSymbols
        let month = calendar.component(.month, from: date)
        guard month >= 1, month <= symbols.count else { return "" }
        return symbols[month - 1]
    }

    private func dayLabel(_ day: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = calendar.locale
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter.string(from: day)
    }

    private func countWords(_ cell: CalendarMonthCellData) -> String {
        if cell.entries.isEmpty { return CalendarCopy.Month.noMeetings }
        let recorded = cell.entries.filter { $0.kind != .upcoming }.count
        let upcoming = cell.entries.filter { $0.kind == .upcoming }.count
        var parts: [String] = []
        if recorded > 0 { parts.append(CalendarCopy.Month.recordedCount(recorded)) }
        if upcoming > 0 { parts.append(CalendarCopy.Month.upcomingCount(upcoming)) }
        return parts.joined(separator: ", ")
    }

    private func accessibilityState(_ cell: CalendarMonthCellData, chosen: Bool, today: Bool) -> String {
        var words: [String] = []
        if chosen { words.append(CalendarCopy.Month.chosen) }
        if today { words.append(CalendarCopy.Shared.today) }
        return words.joined(separator: ", ")
    }
}

// MARK: - 4. METRICS
/// The lengths of the month view that no shared role carries, in unzoomed points. The theme
/// applies the window zoom when a length is read.
private enum CalendarMonthMetrics {
    static let weekendWidth: CGFloat = 28
    /// The least cell width, in unzoomed points, at which a cell still draws its entries.
    static let leastEntryWidth: CGFloat = 56
    static let todayDiscSide: CGFloat = TranscriberMonthGridMetrics.todayMarkSide
    /// The least height of one week row, so a six week month scrolls instead of crushing.
    static let rowFloorHeight: CGFloat = 88
    /// One entry or the more line with the gap over it.
    static let linePitch: CGFloat = 22
    static let mostEntries = 3

    /// How many entries a cell of `rowHeight` draws out of `count`. Under the padding and the
    /// number line the lines share what is left, and a more line takes one of them.
    @MainActor static func shownEntries(_ count: Int, rowHeight: CGFloat) -> Int {
        let room = rowHeight - 2 * TranscriberTheme.spacing4 - rem(todayDiscSide)
        let lines = max(Int((room / rem(linePitch)).rounded(.down)), 0)
        if count <= min(lines, mostEntries) { return count }
        return max(min(lines - 1, mostEntries), 0)
    }
}
