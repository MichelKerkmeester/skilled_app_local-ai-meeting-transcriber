// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Week View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI

// MARK: - 1. WEEK VIEW
/// The week of the chosen day: seven day columns under their weekday and date, the hours at the
/// left, every meeting as a block at its time, and the present line in the column of today.
/// Weekend columns stand narrower than the rest, and below 600 unzoomed points every column
/// stands at one width. A press on a block chooses it for the pane. A press on its day head
/// chooses the day.
struct CalendarWeekView: View {
    let snapshot: CalendarWeekSnapshot
    var chosenID: TodayCardID? = nil
    var calendar: Calendar = .current
    let onChoose: (CalendarBlockData) -> Void
    let onChooseDay: (Date) -> Void
    let onOpenBlock: (CalendarBlockData) -> Void

    @State private var revealedWeekStart: Date?

    private var effectiveChosenID: TodayCardID? {
        if let chosenID, snapshot.allBlocks.contains(where: { $0.id == chosenID }) { return chosenID }
        return snapshot.defaultChosenID
    }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let factor = TranscriberTheme.zoom.factor
            let equal = CalendarPageLayout.equalWeekendColumns(pageWidth: width, factor: factor)
            let gutter = rem(CalendarPageMetrics.gutter)
            let weekendCount = snapshot.columns.filter(\.isWeekend).count
            let weekendWidth = equal ? 0 : rem(CalendarWeekMetrics.weekendWidth)
            let weekdayWidth = max(((width - gutter - CGFloat(weekendCount) * weekendWidth)
                                    / CGFloat(max(7 - weekendCount, 1))).rounded(.down), 0)
            let widths = snapshot.columns.map { column -> CGFloat in
                if equal { return max((width - gutter) / 7, 0) }
                return column.isWeekend ? weekendWidth : weekdayWidth
            }
            VStack(spacing: 0) {
                header(widths: widths, gutter: gutter)
                ScrollViewReader { reader in
                    ScrollView(.vertical) {
                        columnsBody(widths: widths, gutter: gutter, factor: factor)
                    }
                    .scrollBounceBehavior(.basedOnSize)
                    .onAppear { revealNow(reader) }
                    .onChange(of: snapshot.weekStart) { _, _ in revealNow(reader) }
                }
            }
        }
    }

    // MARK: - 2. HEAD
    private func header(widths: [CGFloat], gutter: CGFloat) -> some View {
        let symbols = TranscriberCalendarLogic.weekdaySymbols(calendar: calendar)
        return HStack(spacing: 0) {
            Color.clear.frame(width: gutter)
            ForEach(Array(snapshot.columns.enumerated()), id: \.element.id) { index, column in
                Button { onChooseDay(column.day) } label: {
                    HStack(spacing: TranscriberTheme.spacing4) {
                        Text(index < symbols.count ? symbols[index] : "")
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .lineLimit(1)
                        Text("\(calendar.component(.day, from: column.day))")
                            .font(TranscriberTheme.captionSemibold())
                            .foregroundStyle(column.day == snapshot.today ? TranscriberTheme.onAccent : TranscriberTheme.textPrimary)
                            .frame(width: column.day == snapshot.today ? rem(CalendarWeekMetrics.todayDiscSide) : nil,
                                   height: column.day == snapshot.today ? rem(CalendarWeekMetrics.todayDiscSide) : nil)
                            .background {
                                if column.day == snapshot.today {
                                    Circle().fill(TranscriberTheme.accent)
                                }
                            }
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
                .frame(width: index < widths.count ? widths[index] : 0)
                .accessibilityLabel(dayLabel(column.day))
                .accessibilityValue(column.day == snapshot.today ? CalendarCopy.Shared.today : "")
                .accessibilityAddTraits(column.day == snapshot.today ? [.isButton] : .isButton)
            }
        }
        .frame(height: rem(TranscriberRowHeight.list.height))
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

    private func yPosition(of date: Date, day: Date) -> CGFloat {
        let offset = date.timeIntervalSince(windowStart(of: day))
        return rem(CalendarPageMetrics.hourEdgeInset
            + CGFloat(max(0, offset / CalendarPageMetrics.secondsPerHour) * CalendarPageMetrics.hourHeight))
    }

    private func columnsBody(widths: [CGFloat], gutter: CGFloat, factor: CGFloat) -> some View {
        let span = CGFloat(max(1, snapshot.lastHour - snapshot.firstHour))
        let height = rem(span * CalendarPageMetrics.hourHeight + CalendarPageMetrics.hourEdgeInset * 2)
        return HStack(spacing: 0) {
            gutterColumn(width: gutter)
                .frame(width: gutter, height: height, alignment: .topLeading)
            ForEach(Array(snapshot.columns.enumerated()), id: \.element.id) { index, column in
                let columnWidth = index < widths.count ? widths[index] : 0
                dayColumn(column, width: columnWidth, factor: factor)
                    .frame(width: columnWidth, height: height, alignment: .topLeading)
            }
        }
        .frame(height: height, alignment: .topLeading)
    }

    private func gutterColumn(width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array((snapshot.firstHour...snapshot.lastHour).enumerated()), id: \.offset) { index, hour in
                let y = rem(CalendarPageMetrics.hourEdgeInset + CGFloat(index) * CalendarPageMetrics.hourHeight)
                Text(CalendarCopy.Shared.hourLabel(hour))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: width - TranscriberTheme.spacing8,
                           height: rem(CalendarPageMetrics.hourLabelHeight), alignment: .trailing)
                    .offset(y: y - rem(CalendarPageMetrics.hourLabelHeight / 2))
            }
            if snapshot.columns.contains(where: { $0.day == snapshot.today }),
               nowInWindow {
                let y = yPosition(of: snapshot.now, day: snapshot.today)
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

    private func dayColumn(_ column: CalendarWeekColumn, width: CGFloat, factor: CGFloat) -> some View {
        let timeOnly = width / max(factor, 0.01) < CalendarWeekMetrics.leastTitleWidth
        return ZStack(alignment: .topLeading) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { onChooseDay(column.day) }
            ForEach(Array((snapshot.firstHour...snapshot.lastHour).enumerated()), id: \.offset) { index, _ in
                let y = rem(CalendarPageMetrics.hourEdgeInset + CGFloat(index) * CalendarPageMetrics.hourHeight)
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(height: TranscriberTheme.hairline)
                    .offset(y: y)
                    .accessibilityHidden(true)
            }
            ForEach(column.blocks) { block in
                let columns = CGFloat(max(block.columns, 1))
                let subWidth = width / columns
                blockView(block, timeOnly: timeOnly, heightPoints: weekHeight(block, in: column, timeOnly: timeOnly))
                    .frame(width: max(subWidth - rem(CalendarWeekMetrics.blockLeadingInset)
                                      - rem(CalendarWeekMetrics.blockTrailingInset), 0))
                    .offset(x: subWidth * CGFloat(block.column) + rem(CalendarWeekMetrics.blockLeadingInset),
                            y: yPosition(of: block.start, day: column.day) + rem(1))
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
                .offset(y: yPosition(of: snapshot.now, day: column.day) - rem(CalendarPageMetrics.nowLineHeight / 2))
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

    // MARK: - 4. BLOCKS
    /// The height of one block in unzoomed points. A block with a name takes the week height
    /// for its length and its next block in the lane, so a short meeting stands tall enough
    /// for two name lines and a following meeting keeps its place. A block that shows only
    /// its start time takes the plain block height for its length.
    private func weekHeight(_ block: CalendarBlockData, in column: CalendarWeekColumn, timeOnly: Bool) -> Double {
        let elapsed = CGFloat(max(0, block.start.timeIntervalSince(windowStart(of: column.day)) / CalendarPageMetrics.secondsPerHour)
                              * CalendarPageMetrics.hourHeight)
        let spanPoints = CGFloat(max(1, snapshot.lastHour - snapshot.firstHour)) * CalendarPageMetrics.hourHeight
        let remaining = Double(max(spanPoints - elapsed, 0))
        if timeOnly {
            return CalendarPageLayout.blockHeight(durationSeconds: max(block.duration, 0), remainingPoints: remaining)
        }
        let nextStartPoints = column.blocks
            .filter { $0.column == block.column && $0.start > block.start }
            .map { $0.start.timeIntervalSince(block.start) / CalendarPageMetrics.secondsPerHour * CalendarPageMetrics.hourHeight }
            .min()
        return CalendarPageLayout.weekBlockHeight(
            durationSeconds: max(block.duration, 0), remainingPoints: remaining, nextStartPoints: nextStartPoints)
    }

    private func blockView(_ block: CalendarBlockData, timeOnly: Bool, heightPoints: Double) -> some View {
        let chosen = effectiveChosenID == block.id
        let nameLines = heightPoints >= CalendarPageLayout.weekTwoLineBlockHeight ? 2 : 1
        return Button { onChoose(block) } label: {
            Group {
                if timeOnly {
                    Text(CalendarPageModel.clockLabel(block.start, calendar: calendar))
                        .font(TranscriberTheme.metadata())
                        .monospacedDigit()
                        .foregroundStyle(block.kind == .upcoming ? TranscriberTheme.upcoming : TranscriberTheme.textTertiary)
                        .lineLimit(1)
                } else {
                    // The name stands under its start time and wraps by words to two lines
                    // where the block has the height for them. The whole name stands in the
                    // pane and in the help text of the block.
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                        Text(CalendarPageModel.clockLabel(block.start, calendar: calendar))
                            .font(TranscriberTheme.metadata())
                            .monospacedDigit()
                            .foregroundStyle(block.kind == .upcoming ? TranscriberTheme.upcoming : TranscriberTheme.textTertiary)
                            .lineLimit(1)
                        Text(block.title)
                            .font(TranscriberTheme.captionSemibold())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .lineLimit(nameLines)
                            .truncationMode(.tail)
                    }
                }
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .padding(.top, TranscriberTheme.spacing4)
            .padding(.bottom, TranscriberTheme.spacing2)
            .frame(maxWidth: .infinity, minHeight: rem(CGFloat(heightPoints)), maxHeight: rem(CGFloat(heightPoints)), alignment: .topLeading)
            .clipped()
            // A coming block takes the upcoming role with its wash and edge, a recorded one the
            // quiet surface, and the chosen block the selected plate over both.
            .background {
                ZStack {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                        .fill(chosen ? TranscriberTheme.surfaceSelected : TranscriberTheme.surfacePrimary)
                    if !chosen {
                        RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                            .fill(block.kind == .upcoming ? TranscriberTheme.upcoming.opacity(TranscriberTheme.upcomingWash)
                                  : block.kind == .live ? TranscriberTheme.recording.opacity(TranscriberTheme.liveWash)
                                  : Color.clear)
                    }
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    .strokeBorder(chosen ? TranscriberTheme.borderStrong
                                 : block.kind == .live ? TranscriberTheme.recording.opacity(TranscriberTheme.liveBorderAlpha)
                                 : TranscriberTheme.listBorder, lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
            // The leading edge stands over the stroke, so a coming block shows the whole
            // edge width in the colour of a meeting still to come.
            .overlay(alignment: .leading) {
                if block.kind == .upcoming {
                    Rectangle()
                        .fill(TranscriberTheme.upcoming)
                        .frame(width: rem(CalendarPageMetrics.upcomingEdgeWidth))
                        .accessibilityHidden(true)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
        .onTapGesture(count: 2) { onOpenBlock(block) }
        .help(block.title)
        .accessibilityLabel(CalendarCopy.Shared.blockLabel(
            title: block.title,
            start: CalendarPageModel.clockLabel(block.start, calendar: calendar),
            end: CalendarPageModel.clockLabel(block.end, calendar: calendar),
            kind: block.kind.accessibleLabel,
            trailing: block.trailing))
        .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
    }
}

// MARK: - 5. METRICS
/// The lengths of the week view that no shared role carries, in unzoomed points. The theme
/// applies the window zoom when a length is read, and the hour scale stands with the day view.
private enum CalendarWeekMetrics {
    static let weekendWidth: CGFloat = 48
    static let blockLeadingInset: CGFloat = TranscriberStep.space3
    static let blockTrailingInset: CGFloat = TranscriberStep.space2
    /// The least column width, in unzoomed points, at which a block still shows its name.
    static let leastTitleWidth: CGFloat = 64
    static let todayDiscSide: CGFloat = 20
    static let nowDotSide: CGFloat = 7
    static let nowAnchorID = "calendar-week-now-anchor"
}
