// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Month View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. MONTH VIEW
/// The month of the chosen day: whole week rows from the week the month starts in, the days of
/// the months before and after dimmed, at most three meetings a day with a count of the rest,
/// today circled and the chosen day marked. Weekend columns stand narrower than the rest, and
/// below 600 unzoomed points every column stands at one width and each day shows its count. A
/// press on a day shows its pane. Return or a double press opens the day.
struct CalendarMonthView: View {
    let snapshot: CalendarMonthSnapshot
    let chosenDay: Date
    var calendar: Calendar = .current
    let onChooseDay: (Date) -> Void
    let onOpenDay: (Date) -> Void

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
                                    // so the row ends at the pane at every width.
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
                            .lineLimit(1)
                            .frame(width: rem(CalendarMonthMetrics.weekendWidth), alignment: .center)
                    } else {
                        Text(index < symbols.count ? symbols[index] : "")
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .lineLimit(1)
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
        return Button { onChooseDay(cell.date) } label: {
            VStack(alignment: cell.isWeekend ? .center : .leading, spacing: TranscriberTheme.spacing2) {
                numberRow(cell, today: today)
                if countOnly {
                    if !cell.entries.isEmpty {
                        Text("\(cell.entries.count)")
                            .font(TranscriberTheme.captionSemibold())
                            .foregroundStyle(TranscriberTheme.textSecondary)
                            .lineLimit(1)
                    }
                } else {
                    ForEach(Array(cell.entries.prefix(3))) { entry in
                        entryRow(entry)
                    }
                    if cell.moreCount > 0 {
                        Text(CalendarCopy.Month.more(cell.moreCount))
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .lineLimit(1)
                            .padding(.leading, TranscriberTheme.spacing6)
                    }
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, TranscriberTheme.spacing2)
            .padding(.vertical, TranscriberTheme.spacing4)
            // The cell stands at the height of its row, so its number line and its first
            // chip line stand at the same place in every cell of the week.
            .frame(maxWidth: .infinity, minHeight: rowHeight, maxHeight: rowHeight, alignment: .topLeading)
            .background(chosen ? TranscriberTheme.surfaceSelected : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
        .onTapGesture(count: 2) { onOpenDay(cell.date) }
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
        .accessibilityLabel(CalendarCopy.Month.cellLabel(day: dayLabel(cell.date), countWords: countWords(cell)))
        .accessibilityValue(accessibilityState(cell, chosen: chosen, today: today))
        .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
        .help(cell.date.formatted(.dateTime.weekday(.wide).day().month(.wide)))
    }

    private func numberRow(_ cell: CalendarMonthCellData, today: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            Text("\(cell.dayNumber)")
                .font(TranscriberTheme.captionSemibold())
                .foregroundStyle(today ? TranscriberTheme.onAccent
                                 : cell.isOutsideMonth ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                .frame(width: rem(CalendarMonthMetrics.todayDiscSide), height: rem(CalendarMonthMetrics.todayDiscSide))
                .background {
                    if today {
                        Circle().fill(TranscriberTheme.accent)
                    }
                }
                .lineLimit(1)
            if cell.isOutsideMonth, cell.dayNumber == 1 {
                Text(monthSymbol(cell.date))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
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

    /// One meeting of the cell: its start time and its name cut to the cell. The whole name
    /// stands in the day pane.
    private func entryRow(_ entry: CalendarBlockData) -> some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            Text(CalendarPageModel.clockLabel(entry.start, calendar: calendar))
                .font(TranscriberTheme.metadata())
                .monospacedDigit()
                .foregroundStyle(entry.kind == .upcoming ? TranscriberTheme.upcoming : TranscriberTheme.textTertiary)
                .frame(minWidth: rem(CalendarPageMetrics.blockTimeWidth), alignment: .trailing)
                .fixedSize(horizontal: true, vertical: false)
                .lineLimit(1)
            Text(entry.title)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .lineLimit(1)
                .truncationMode(.tail)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TranscriberTheme.spacing4)
        .padding(.vertical, TranscriberTheme.spacing2)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                    .fill(TranscriberTheme.surfacePrimary)
                if entry.kind == .upcoming {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                        .fill(TranscriberTheme.upcoming.opacity(TranscriberTheme.upcomingWash))
                }
            }
        }
        .overlay(alignment: .leading) {
            if entry.kind == .upcoming {
                Rectangle()
                    .fill(TranscriberTheme.upcoming)
                    .frame(width: rem(CalendarPageMetrics.upcomingEdgeWidth))
                    .accessibilityHidden(true)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .accessibilityHidden(true)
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
    static let todayDiscSide: CGFloat = 20
    /// The least height of one week row, so a six week month scrolls instead of crushing.
    static let rowFloorHeight: CGFloat = 84
}
