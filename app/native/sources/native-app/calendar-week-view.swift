// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Week View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. WEEK VIEW
/// The week of the chosen day: seven equal day columns under their weekday and date with
/// the meeting count and total time of each day, the hours at the left, every meeting as a
/// block at its time, and the present line in the column of today. The hours fill the
/// height the window leaves, and below the least hour height the page scrolls. A press on
/// a block chooses it for the pane. A press on its day head chooses the day.
struct CalendarWeekView: View {
    let snapshot: CalendarWeekSnapshot
    var chosenID: TodayCardID? = nil
    var hoveredBlockID: TodayCardID? = nil
    var calendar: Calendar = .current
    let onChoose: (CalendarBlockData) -> Void
    let onChooseDay: (Date) -> Void
    let onOpenBlock: (CalendarBlockData) -> Void

    @State private var revealedWeekStart: Date?

    /// The chosen block, and only a block a person chose. Without a choice no block
    /// stands selected and no pane stands open for one.
    private var effectiveChosenID: TodayCardID? {
        if let chosenID, snapshot.allBlocks.contains(where: { $0.id == chosenID }) { return chosenID }
        return nil
    }

    var body: some View {
        GeometryReader { proxy in
            let factor = TranscriberTheme.zoom.factor
            let gutter = rem(CalendarPageMetrics.gutter)
            let columnWidth = CalendarPageLayout.weekColumnWidth(availableWidth: proxy.size.width,
                                                                  gutterWidth: gutter)
            let span = max(1, snapshot.lastHour - snapshot.firstHour)
            let headerDrawn = rem(CalendarWeekMetrics.headerHeight)
            let hourHeightPoints = Double(CalendarPageLayout.hourHeight(
                availableHeight: max(proxy.size.height - headerDrawn, 0), spanHours: span, factor: factor))
            VStack(spacing: 0) {
                header(columnWidth: columnWidth, gutter: gutter)
                ScrollViewReader { reader in
                    ScrollView(.vertical) {
                        columnsBody(columnWidth: columnWidth, gutter: gutter, hourHeightPoints: hourHeightPoints)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .onAppear { revealNow(reader) }
                    .onChange(of: snapshot.weekStart) { _, _ in revealNow(reader) }
                }
            }
        }
    }

    // MARK: - 2. HEAD
    private func header(columnWidth: CGFloat, gutter: CGFloat) -> some View {
        let symbols = TranscriberCalendarLogic.weekdaySymbols(calendar: calendar)
        let factor = TranscriberTheme.zoom.factor
        return HStack(spacing: 0) {
            Color.clear.frame(width: gutter)
            ForEach(Array(snapshot.columns.enumerated()), id: \.element.id) { index, column in
                let summary = CalendarPageLayout.weekHeaderSummary(
                    count: column.meetingCount,
                    totalText: CalendarPageModel.durationLabel(seconds: column.totalDuration),
                    availableWidth: columnWidth / max(factor, 0.01))
                let parts: [String?] = [column.day == snapshot.today ? CalendarCopy.Shared.today : nil, summary]
                let dayValue = parts.compactMap { $0 }.joined(separator: ", ")
                Button { onChooseDay(column.day) } label: {
                    VStack(spacing: TranscriberTheme.spacing2) {
                        HStack(spacing: TranscriberTheme.spacing4) {
                            Text(index < symbols.count ? symbols[index] : "")
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .transcriberCut(index < symbols.count ? symbols[index] : "")
                            // Every number takes the height of the today disc, filled or not, so
                            // today never pushes its weekday and its line lower than the others.
                            Text("\(calendar.component(.day, from: column.day))")
                                .font(TranscriberTheme.captionSemibold())
                                .foregroundStyle(column.day == snapshot.today ? TranscriberTheme.onAccent : TranscriberTheme.textPrimary)
                                .frame(width: rem(CalendarWeekMetrics.todayDiscSide),
                                       height: rem(CalendarWeekMetrics.todayDiscSide))
                                .background {
                                    if column.day == snapshot.today {
                                        Circle().fill(TranscriberTheme.accent)
                                    }
                                }
                                .lineLimit(1)
                        }
                        if let summary {
                            Text(summary)
                                .font(TranscriberTheme.metadata())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .transcriberCut(summary)
                        }
                    }
                    .padding(.top, TranscriberTheme.spacing12)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
                .frame(width: columnWidth)
                .accessibilityLabel(dayLabel(column.day))
                .accessibilityValue(dayValue)
                .accessibilityAddTraits(.isButton)
            }
        }
        .frame(height: rem(CalendarWeekMetrics.headerHeight))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(TranscriberTheme.listHairline)
                .frame(height: TranscriberTheme.hairline)
                .accessibilityHidden(true)
        }
    }

    private func dayLabel(_ day: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.locale = calendar.locale
        formatter.dateStyle = .full
        formatter.timeStyle = .none
        return formatter.string(from: day)
    }

    // MARK: - 3. COLUMNS
    /// Brings the present line into view when the week holds today, as the day column does.
    private func revealNow(_ reader: ScrollViewProxy) {
        guard snapshot.columns.contains(where: { $0.day == snapshot.today }) else { return }
        guard revealedWeekStart != snapshot.weekStart else { return }
        revealedWeekStart = snapshot.weekStart
        reader.scrollTo(CalendarWeekMetrics.nowAnchorID, anchor: .center)
    }

    /// The start of the hour window on one day. Every column reads its hours from its own day
    /// start, so a block stands at its time in its column.
    private func windowStart(of day: Date) -> Date {
        calendar.date(bySettingHour: snapshot.firstHour, minute: 0, second: 0, of: day) ?? day
    }

    private func yPosition(of date: Date, day: Date, hourHeightPoints: Double) -> CGFloat {
        let offset = date.timeIntervalSince(windowStart(of: day))
        return rem(CalendarPageMetrics.hourEdgeInset
            + CGFloat(max(0, offset / CalendarPageMetrics.secondsPerHour) * hourHeightPoints))
    }

    private func columnsBody(columnWidth: CGFloat, gutter: CGFloat, hourHeightPoints: Double) -> some View {
        let span = CGFloat(max(1, snapshot.lastHour - snapshot.firstHour))
        let height = rem(span * CGFloat(hourHeightPoints) + CalendarPageMetrics.hourEdgeInset * 2)
        return HStack(spacing: 0) {
            gutterColumn(width: gutter, hourHeightPoints: hourHeightPoints)
                .frame(width: gutter, height: height, alignment: .topLeading)
            ForEach(Array(snapshot.columns.enumerated()), id: \.element.id) { _, column in
                dayColumn(column, width: columnWidth, hourHeightPoints: hourHeightPoints)
                    .frame(width: columnWidth, height: height, alignment: .topLeading)
            }
        }
        .frame(height: height, alignment: .topLeading)
    }

    /// The unzoomed centre of the present moment in the hour scale.
    private func nowCentrePoints(hourHeightPoints: Double) -> Double {
        let offset = snapshot.now.timeIntervalSince(windowStart(of: snapshot.today))
        return Double(CalendarPageMetrics.hourEdgeInset)
            + max(0, offset / CalendarPageMetrics.secondsPerHour) * hourHeightPoints
    }

    private func gutterColumn(width: CGFloat, hourHeightPoints: Double) -> some View {
        let factor = TranscriberTheme.zoom.factor
        let nowCentre = nowCentrePoints(hourHeightPoints: hourHeightPoints)
        return ZStack(alignment: .topLeading) {
            ForEach(Array((snapshot.firstHour...snapshot.lastHour).enumerated()), id: \.offset) { index, hour in
                let centrePoints = Double(CalendarPageMetrics.hourEdgeInset) + Double(index) * hourHeightPoints
                // The present time chip stands in the gutter, so the hour label under it
                // gives way instead of standing covered.
                if !(nowInWindow && CalendarPageLayout.hourLabelCoveredByNow(
                    hourCentrePoints: centrePoints, nowCentrePoints: nowCentre, factor: factor)) {
                    let y = rem(CalendarPageMetrics.hourEdgeInset + CGFloat(index) * CGFloat(hourHeightPoints))
                    Text(CalendarCopy.Shared.hourLabel(hour))
                        .font(TranscriberTheme.metadata())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(width: width - TranscriberTheme.spacing8,
                               height: rem(CalendarPageMetrics.hourLabelHeight), alignment: .trailing)
                        .offset(y: y - rem(CalendarPageMetrics.hourLabelHeight / 2))
                }
            }
            if snapshot.columns.contains(where: { $0.day == snapshot.today }),
               nowInWindow {
                let y = yPosition(of: snapshot.now, day: snapshot.today, hourHeightPoints: hourHeightPoints)
                Text(CalendarPageModel.clockLabel(snapshot.now, calendar: calendar))
                    .font(TranscriberTheme.sectionHeading())
                    .foregroundStyle(TranscriberTheme.onRecordingFill)
                    .frame(width: rem(CalendarPageMetrics.nowChipWidth), height: rem(CalendarPageMetrics.nowChipHeight))
                    .background(TranscriberTheme.recording, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                    .offset(x: width - rem(CalendarPageMetrics.nowChipWidth) - TranscriberTheme.spacing8,
                            y: y - rem(CalendarPageMetrics.nowChipRaise))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                ScrollPlaceAnchor(id: CalendarWeekMetrics.nowAnchorID, axis: .vertical, place: y)
            }
        }
    }

    private var nowInWindow: Bool {
        let start = windowStart(of: snapshot.today)
        let end = calendar.date(byAdding: .hour, value: snapshot.lastHour - snapshot.firstHour, to: start) ?? start
        return snapshot.now >= start && snapshot.now < end
    }

    private func dayColumn(_ column: CalendarWeekColumn, width: CGFloat, hourHeightPoints: Double) -> some View {
        let factor = TranscriberTheme.zoom.factor
        return ZStack(alignment: .topLeading) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { onChooseDay(column.day) }
                .transcriberPointer()
            ForEach(Array((snapshot.firstHour...snapshot.lastHour).enumerated()), id: \.offset) { index, _ in
                let y = rem(CalendarPageMetrics.hourEdgeInset + CGFloat(index) * CGFloat(hourHeightPoints))
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(height: TranscriberTheme.hairline)
                    .offset(y: y)
                    .accessibilityHidden(true)
            }
            ForEach(column.blocks) { block in
                let columns = CGFloat(max(block.columns, 1))
                let subWidth = width / columns
                let elapsedPoints = CGFloat(max(0, block.start.timeIntervalSince(windowStart(of: column.day))
                    / CalendarPageMetrics.secondsPerHour) * hourHeightPoints)
                let spanPoints = CGFloat(max(1, snapshot.lastHour - snapshot.firstHour)) * CGFloat(hourHeightPoints)
                let nextStartPoints = column.blocks
                    .filter { $0.column == block.column && $0.start > block.start }
                    .map { $0.start.timeIntervalSince(block.start) / CalendarPageMetrics.secondsPerHour * hourHeightPoints }
                    .min()
                let heightPoints = CalendarPageLayout.blockHeight(
                    durationSeconds: max(block.duration, 0), hourHeightPoints: hourHeightPoints,
                    nextStartPoints: nextStartPoints,
                    remainingPoints: Double(max(spanPoints - elapsedPoints, 0)))
                let blockWidth = max(subWidth - rem(CalendarWeekMetrics.blockLeadingInset)
                                     - rem(CalendarWeekMetrics.blockTrailingInset), 0)
                let palette = CalendarBlockPalette.resolve(
                    kind: block.kind, started: CalendarBlockPalette.hasStarted(block, at: snapshot.now),
                    folderColour: block.folderColour, chosen: false, hovered: false)
                let level = CalendarPageLayout.weekTextLevel(heightPoints: heightPoints, factor: factor)
                let isLiveLook = block.kind == .live || CalendarBlockPalette.hasStarted(block, at: snapshot.now)
                let startLabel = CalendarPageModel.clockLabel(block.start, calendar: calendar)
                let endLabel = CalendarPageModel.clockLabel(block.end, calendar: calendar)
                TranscriberEventCard(
                    title: block.title,
                    isSelected: effectiveChosenID == block.id,
                    form: .grid,
                    arrangement: .stacked,
                    lineColor: palette.line,
                    timeRangeText: isLiveLook ? "Now · \(startLabel) to \(endLabel)" : "\(startLabel) to \(endLabel)",
                    startText: isLiveLook ? "Now" : startLabel,
                    availableWidth: blockWidth / max(factor, 0.01),
                    textLevel: level == .short ? .short : level == .medium ? .medium : .tall,
                    titleLines: CalendarPageLayout.weekTitleLines(heightPoints: heightPoints, factor: factor, level: level),
                    peopleNames: level == .tall ? CalendarPageModel.firstNames(block.attendees) : [],
                    folderText: level == .tall ? block.folderName : nil,
                    titleInk: palette.titleInk,
                    timeInk: palette.timeInk,
                    helpText: block.folderName.map { "\(block.title), \($0)" } ?? block.title,
                    forceHover: hoveredBlockID == block.id,
                    accessibilityLabel: CalendarCopy.Shared.blockLabel(
                        title: block.title,
                        start: startLabel,
                        end: endLabel,
                        kind: block.kind.accessibleLabel,
                        trailing: block.trailing,
                        folder: block.folderName),
                    onSelect: { onChoose(block) },
                    onActivate: { onOpenBlock(block) },
                    onAccessibilityActivate: { onChoose(block) })
                    .frame(width: blockWidth, height: rem(CGFloat(heightPoints)))
                    .offset(x: subWidth * CGFloat(block.column) + rem(CalendarWeekMetrics.blockLeadingInset),
                            y: yPosition(of: block.start, day: column.day, hourHeightPoints: hourHeightPoints) + rem(1))
            }
            if column.day == snapshot.today, nowInWindow {
                HStack(spacing: 0) {
                    Circle()
                        .fill(TranscriberTheme.recording)
                        .frame(width: rem(CalendarWeekMetrics.nowDotSide), height: rem(CalendarWeekMetrics.nowDotSide))
                        .offset(x: -rem(CalendarWeekMetrics.nowDotSide / 2))
                    Rectangle()
                        .fill(TranscriberTheme.recording)
                        .frame(height: rem(CalendarPageMetrics.nowLineHeight))
                }
                .frame(width: width)
                .offset(y: yPosition(of: snapshot.now, day: column.day, hourHeightPoints: hourHeightPoints)
                        - rem(CalendarPageMetrics.nowLineHeight / 2))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(TranscriberTheme.listHairline)
                .frame(width: TranscriberTheme.hairline)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - 4. METRICS
/// The lengths of the week view that no shared role carries, in unzoomed points. The theme
/// applies the window zoom when a length is read, and the hour scale stands with the day view.
private enum CalendarWeekMetrics {
    static let blockLeadingInset: CGFloat = TranscriberStep.space3
    static let blockTrailingInset: CGFloat = TranscriberStep.space2
    /// The head height in unzoomed points: its top room, the day name line and its count line.
    static let headerHeight: CGFloat = 56
    static let todayDiscSide: CGFloat = 20
    static let nowDotSide: CGFloat = 7
    static let nowAnchorID = "calendar-week-now-anchor"
}
