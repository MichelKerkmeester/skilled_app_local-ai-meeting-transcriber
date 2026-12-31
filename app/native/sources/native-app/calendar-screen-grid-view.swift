// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen Grid View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. GRID
/// The hours of the day and week columns under their day heads. An hour has one height whatever
/// the window, so the grid scrolls, and it opens with the morning or the present time in view.
/// Every event of the shown days stands at its time as a block in the hue of its calendar.
struct CalendarScreenGridView: View {
    let context: CalendarScreenContext
    /// False for a host that draws the day head above its all day strip itself.
    var showsHead = true

    private static let dragSpace = "calendar-screen-grid-drag"

    var body: some View {
        let _ = PerformanceCounters.count(.calendarGridDrawing, scope: context.model.drag.scope)
        let days = CalendarScreenGridModel.days(
            context.span.days, inputs: context.data.inputs, now: context.now, proposals: context.model.pending,
            draft: draft, draftHue: context.newDraftHue, calendar: context.calendar)
        VStack(spacing: 0) {
            if showsHead {
                CalendarScreenDayHeadView(context: context, days: days)
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(height: TranscriberTheme.hairline)
                    .accessibilityHidden(true)
            }
            GeometryReader { proxy in
                hours(days, size: proxy.size)
            }
        }
    }

    private var draft: CalendarScreenDraft? {
        if case .draft(let draft) = context.model.panelContent { return draft }
        return nil
    }

    private func hours(_ days: [CalendarScreenGridDay], size: CGSize) -> some View {
        let columnWidth = max((size.width - rem(CalendarScreenLayout.gutter)) / CGFloat(max(days.count, 1)), 0)
        let visible = Int(Double(size.height / rem(CGFloat(CalendarScreenGridModel.hourHeight))) * 60)
        let today = days.firstIndex { context.calendar.isDate($0.date, inSameDayAs: context.now) }
        let nowMinute = today.map { _ in minuteOfNow }
        let opening = CalendarScreenGridModel.openingMinute(nowMinute: nowMinute, visibleMinutes: visible)
        let total = y(CalendarDayLayout.minutesPerDay) + rem(CalendarScreenGridMetrics.topInset)
        let board = CalendarHoursBoard(days: days, columnWidth: columnWidth, calendar: context.calendar) {
            CalendarScreenDragRule.canDrag($0, context: context)
        }
        return ScrollViewReader { reader in
            ScrollView(.vertical) {
                ZStack(alignment: .topLeading) {
                    // A click on free time makes half an hour there.
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture(coordinateSpace: .named(Self.dragSpace)) { point in
                            if point.x < rem(CalendarScreenLayout.gutter) {
                                // The hour gutter is outside the form too: a click there answers
                                // a standing draft instead of making nothing.
                                context.model.trigger(.clickAway)
                            } else {
                                board.press(at: point, receiver: context.dragReceiver)
                            }
                        }
                        // Free time is not a control, so it keeps the arrow.
                        .transcriberPointer(.arrow)
                        .accessibilityHidden(true)
                    ScrollPlaceAnchor(id: CalendarScreenGridMetrics.openingID, axis: .vertical,
                                      place: y(opening) - rem(CalendarScreenGridMetrics.topInset))
                    rules(dayCount: days.count, columnWidth: columnWidth, height: total)
                        .allowsHitTesting(false)
                    hourLabels(nowMinute: nowMinute)
                        .allowsHitTesting(false)
                    ForEach(Array(days.enumerated()), id: \.element.id) { index, day in
                        ForEach(day.blocks) { placed in
                            block(placed, column: x(index, columnWidth), columnWidth: columnWidth,
                                  isDayView: days.count == 1, day: day.date)
                        }
                    }
                    if let today, let nowMinute {
                        nowLine(column: x(today, columnWidth), columnWidth: columnWidth, minute: nowMinute)
                            .allowsHitTesting(false)
                    }
                }
                .frame(width: size.width, height: total, alignment: .topLeading)
                .calendarDragSurface(.hours, space: Self.dragSpace, context: context) { board.track(at: $0) }
                .background { CalendarDragScrollReader(session: context.model.drag) }
            }
            .scrollBounceBehavior(.basedOnSize)
            .onAppear { reader.scrollTo(CalendarScreenGridMetrics.openingID, anchor: .top) }
            .onChange(of: context.span.days.first) { _, _ in
                reader.scrollTo(CalendarScreenGridMetrics.openingID, anchor: .top)
            }
            .onChange(of: context.model.todayRequests) { _, _ in
                reader.scrollTo(CalendarScreenGridMetrics.openingID, anchor: .top)
            }
        }
        .overlay { sentence(days) }
    }

    // MARK: Places

    private var minuteOfNow: Int {
        let parts = context.calendar.dateComponents([.hour, .minute], from: context.now)
        return (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
    }

    private func y(_ minute: Int) -> CGFloat {
        rem(CalendarScreenGridMetrics.topInset + CGFloat(Double(minute) / 60 * CalendarScreenGridModel.hourHeight))
    }

    private func x(_ column: Int, _ width: CGFloat) -> CGFloat {
        rem(CalendarScreenLayout.gutter) + CGFloat(column) * width
    }

    private func rules(dayCount: Int, columnWidth: CGFloat, height: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(0..<24, id: \.self) { hour in
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(width: CGFloat(dayCount) * columnWidth, height: TranscriberTheme.hairline)
                    .offset(x: rem(CalendarScreenLayout.gutter), y: y(hour * 60))
            }
            ForEach(0..<dayCount, id: \.self) { column in
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(width: TranscriberTheme.hairline, height: height)
                    .offset(x: x(column, columnWidth))
            }
        }
        .accessibilityHidden(true)
    }

    private func hourLabels(nowMinute: Int?) -> some View {
        let factor = TranscriberTheme.zoom.factor
        let inset = Double(CalendarScreenGridMetrics.topInset)
        let height = CalendarScreenGridModel.hourHeight
        return ForEach(1..<24, id: \.self) { hour in
            // The chip of the present time stands in the gutter, so the hour under it gives way.
            let isCovered = nowMinute.map {
                CalendarPageLayout.hourLabelCoveredByNow(
                    hourCentrePoints: inset + Double(hour) * height,
                    nowCentrePoints: inset + Double($0) / 60 * height, factor: factor)
            } ?? false
            if !isCovered {
                Text(CalendarCopy.Shared.hourLabel(hour))
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: rem(CalendarScreenLayout.gutter) - TranscriberTheme.spacing8,
                           height: rem(CalendarPageMetrics.hourLabelHeight), alignment: .trailing)
                    .offset(y: y(hour * 60) - rem(CalendarPageMetrics.hourLabelHeight / 2))
            }
        }
    }

    /// The present time: strong over today with its dot, faint over the other days.
    private func nowLine(column: CGFloat, columnWidth: CGFloat, minute: Int) -> some View {
        let line = rem(CalendarPageMetrics.nowLineHeight)
        let dot = rem(CalendarScreenGridMetrics.nowDotSide)
        let gutter = rem(CalendarScreenLayout.gutter)
        return ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(TranscriberTheme.recording.opacity(TranscriberTheme.opacityMedium))
                .frame(width: CGFloat(context.span.days.count) * columnWidth, height: line)
                .offset(x: gutter, y: y(minute) - line / 2)
            Rectangle()
                .fill(TranscriberTheme.recording)
                .frame(width: columnWidth, height: rem(CalendarScreenGridMetrics.nowStrongHeight))
                .offset(x: column, y: y(minute) - rem(CalendarScreenGridMetrics.nowStrongHeight) / 2)
            Circle()
                .fill(TranscriberTheme.recording)
                .frame(width: dot, height: dot)
                .offset(x: column - dot / 2, y: y(minute) - dot / 2)
            Text(CalendarPageModel.clockLabel(context.now, calendar: context.calendar))
                .font(TranscriberTheme.sectionHeading())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.onRecordingFill)
                .frame(width: rem(CalendarPageMetrics.nowChipWidth), height: rem(CalendarPageMetrics.nowChipHeight))
                .background(TranscriberTheme.recording, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                .offset(x: gutter - rem(CalendarPageMetrics.nowChipWidth) - TranscriberTheme.spacing8,
                        y: y(minute) - rem(CalendarPageMetrics.nowChipRaise))
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func sentence(_ days: [CalendarScreenGridDay]) -> some View {
        if days.allSatisfy(\.blocks.isEmpty) {
            if context.data.isLoading {
                sentenceText(CalendarCopy.Page.loading)
            } else if let day = days.first, days.count == 1 {
                sentenceText(day.date < context.calendar.startOfDay(for: context.now)
                    ? CalendarCopy.Page.nothingRecordedOnThisDay : CalendarCopy.Shared.nothingOnThisDay)
            }
        }
    }

    private func sentenceText(_ text: String) -> some View {
        Text(text)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .padding(.horizontal, TranscriberTheme.spacing12)
            .padding(.vertical, TranscriberTheme.spacing6)
            .background(TranscriberTheme.backgroundBase, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
            .allowsHitTesting(false)
    }

    // MARK: Blocks

    private func block(_ placed: CalendarScreenGridPlaced, column: CGFloat, columnWidth: CGFloat,
                       isDayView: Bool, day: Date?) -> some View {
        let _ = PerformanceCounters.count(.calendarGridBlockDrawing, scope: context.model.drag.scope)
        let block = placed.block
        let place = placed.place
        let factor = TranscriberTheme.zoom.factor
        let frame = CalendarHoursBoard.frame(of: place, column: column, columnWidth: columnWidth)
        let width = frame.width
        let height = frame.height
        let edge = day.flatMap { date -> CGFloat? in
            CalendarScreenDragRule.canResize(block, on: date, context: context)
                ? CalendarHoursBoard.edgeHeight(blockHeight: height) : nil
        }
        let start = CalendarPageModel.clockLabel(block.start, calendar: context.calendar)
        let end = CalendarPageModel.clockLabel(block.end, calendar: context.calendar)
        let search = context.model.searchText.trimmingCharacters(in: .whitespaces)
        let isMissed = !search.isEmpty && !block.title.localizedCaseInsensitiveContains(search)
        let sections = block.event.map { CalendarScreenBlockMenu.sections(for: $0, context: context) } ?? []
        return TranscriberEventCard(
            title: block.title,
            isSelected: context.model.chosenBlockID == block.id,
            action: isDayView ? join(block) : nil,
            form: .block,
            timeRangeText: block.isLive ? start : CalendarScreenGridCopy.range(start, end),
            // A day column too low for a second line still says the word beside the title.
            startText: block.isLive && isDayView ? CalendarScreenGridCopy.recording : start,
            availableWidth: width / max(factor, 0.01),
            fill: fill(of: block),
            details: isDayView ? details(of: block) : [],
            availableHeight: height / max(factor, 0.01),
            helpText: [block.title, block.folderName, block.isRecorded ? CalendarScreenGridCopy.recorded : nil]
                .compactMap { $0 }.joined(separator: ", "),
            accessibilityLabel: spoken(block, start: start, end: end),
            onSelect: {
                // A press on the draft's own block keeps its form; any other block is chosen.
                if block.isDraft { context.model.pressDraftBlock() } else { context.model.choose(.block(block.id)) }
            },
            onActivate: {
                if block.isDraft { context.model.pressDraftBlock() }
                else { CalendarScreenActions(context: context).activate(block.id) }
            })
            .transcriberItemContextMenu(
                itemID: "calendar-screen-block-\(block.id)", title: block.title, sections: sections,
                isEnabled: !sections.isEmpty)
            .frame(width: width, height: height)
            .overlay(alignment: .bottom) {
                // The lower edge takes the resize pointer. A press without a drag still chooses.
                if let edge {
                    Color.clear
                        .frame(height: edge)
                        .contentShape(Rectangle())
                        .onTapGesture { context.model.choose(.block(block.id)) }
                        .transcriberPointer(.resizeUpDown)
                        .accessibilityHidden(true)
                }
            }
            .opacity(isMissed ? TranscriberTheme.opacityMedium : 1)
            .offset(x: frame.minX, y: frame.minY)
    }

    private func fill(of block: CalendarScreenGridBlock) -> TranscriberEventCardFill {
        let isOpen = block.isDeclined || block.isUnanswered
        // The bar weakens on every past block. The quiet words wait for the shared rule,
        // which stands over and recorded. One never recorded keeps its white words, so the
        // gap stays visible. An event no meeting stands behind reads one step quieter than
        // a meeting, with the present tokens, and keeps the hue of its own calendar.
        let isPast = block.isPast && !block.isActive
        let isQuiet = block.isQuiet && !block.isActive
        let isPlain = block.isPlainEvent && !block.isActive
        return TranscriberEventCardFill(
            hue: block.isLive ? TranscriberTheme.recording : block.hue.color,
            strength: CalendarScreenTint.fill(
                isPast: block.isPast, isActive: block.isActive, isPending: isOpen, isPlainEvent: isPlain),
            barStrength: CalendarScreenTint.bar(isPast: isPast, isPlainEvent: isPlain),
            titleInk: block.isDeclined ? TranscriberTheme.textTertiary
                : isQuiet || isPlain ? TranscriberTheme.textRow : TranscriberTheme.textPrimary,
            detailInk: isQuiet || block.isDeclined || isPlain ? TranscriberTheme.textTertiary : TranscriberTheme.textRow,
            isOutlined: block.isUnanswered,
            isStruck: block.isDeclined,
            showsRecordDot: block.isLive,
            showsRecordedMark: block.isRecorded)
    }

    /// What a day column has room to say under the time, the first ones to stay first.
    private func details(of block: CalendarScreenGridBlock) -> [TranscriberEventCardDetail] {
        var lines: [TranscriberEventCardDetail] = []
        if block.isLive { lines.append(TranscriberEventCardDetail(text: CalendarScreenGridCopy.recording, isLive: true)) }
        if block.openTasks > 0 {
            lines.append(TranscriberEventCardDetail(text: CalendarScreenGridCopy.openTasks(block.openTasks)))
        }
        if let folder = block.folderName {
            lines.append(TranscriberEventCardDetail(text: folder, symbol: .folderSimple))
        }
        if let summary = block.summary {
            lines.append(TranscriberEventCardDetail(
                text: block.isLastTime ? CalendarScreenGridCopy.lastTime(summary) : summary))
        }
        if let people = CalendarPageModel.firstNamesLine(block.attendees) {
            lines.append(TranscriberEventCardDetail(text: people, symbol: .users))
        }
        return lines
    }

    /// The join of a coming event that has no meeting yet. A busy recorder offers none.
    private func join(_ block: CalendarScreenGridBlock) -> TranscriberEventCardAction? {
        let inputs = context.data.inputs
        guard let event = block.event, block.meetingID == nil, !block.isActive, !block.isDeclined,
              event.endDate > context.now,
              case .join(let action) = TodayEventPrimary.resolve(
                  hasMeetingURL: event.meetingURL != nil, joinDefault: inputs.joinDefault,
                  isRecordingBusy: inputs.isRecordingBusy)
        else { return nil }
        let controller = context.controller
        return TranscriberEventCardAction(label: action.buttonLabel, symbol: action.glyph) {
            controller.joinCalendarEvent(event, action: action)
        }
    }

    private func spoken(_ block: CalendarScreenGridBlock, start: String, end: String) -> String {
        var state: [String] = []
        if block.isLive { state.append(CalendarScreenGridCopy.recording) }
        if block.isRecorded { state.append(CalendarScreenGridCopy.recorded) }
        if block.isDeclined { state.append(CalendarScreenGridCopy.declined) }
        if block.isUnanswered { state.append(CalendarScreenGridCopy.notAnswered) }
        return ([block.title, CalendarScreenGridCopy.range(start, end)] + state + [block.folderName].compactMap { $0 })
            .joined(separator: ", ")
    }
}

// MARK: - 2. DAY HEAD
/// The weekday and date over each column, with the time zone over the hours. In a view of
/// several days a press on a head opens that day.
struct CalendarScreenDayHeadView: View {
    let context: CalendarScreenContext
    let days: [CalendarScreenGridDay]

    var body: some View {
        HStack(spacing: 0) {
            Text(zoneName)
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .frame(width: rem(CalendarScreenLayout.gutter) - TranscriberTheme.spacing8, alignment: .trailing)
                .padding(.trailing, TranscriberTheme.spacing8)
                .allowsHitTesting(false)
            ForEach(days) { day in
                if days.count > 1 {
                    Button { open(day.date) } label: { label(day) }
                        .buttonStyle(.transcriber(.quiet, compresses: false))
                        .transcriberHelp(day.summary ?? CalendarScreenGridCopy.openDay)
                        .accessibilityLabel(fullDate(day.date))
                        .accessibilityValue(day.summary ?? "")
                } else {
                    label(day)
                        .transcriberWholeHelp(day.summary ?? fullDate(day.date))
                        .accessibilityElement(children: .ignore)
                        .accessibilityLabel(fullDate(day.date))
                        .accessibilityValue(day.summary ?? "")
                        .accessibilityAddTraits(.isHeader)
                        .allowsHitTesting(false)
                }
            }
        }
        .frame(height: rem(CalendarScreenGridMetrics.headHeight))
        .background {
            // The blank of the day head is outside the form too: a click there answers a
            // standing draft. The day buttons stand over this layer.
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { context.model.trigger(.clickAway) }
                .accessibilityHidden(true)
        }
        .calendarHeadDrag(context: context)
    }

    private func label(_ day: CalendarScreenGridDay) -> some View {
        let isToday = context.calendar.isDate(day.date, inSameDayAs: context.now)
        let weekday = day.date.formatted(.dateTime.weekday(.abbreviated))
        return HStack(spacing: TranscriberTheme.spacing4) {
            Text(weekday)
                .font(isToday ? TranscriberTheme.captionSemibold() : TranscriberTheme.caption())
                .foregroundStyle(isToday ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
                .fixedSize()
            // Every number takes the height of today's mark, so today never drops its line.
            Group {
                if isToday {
                    TranscriberMonthGrid.todayMark(context.calendar.component(.day, from: day.date))
                } else {
                    Text("\(context.calendar.component(.day, from: day.date))")
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .fixedSize()
                }
            }
            .frame(minHeight: rem(TranscriberMonthGridMetrics.todayMarkSide))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
    }

    private func open(_ date: Date) {
        context.model.trigger(.chooseOther, destination: .openDay(date))
    }

    private var zoneName: String {
        let zone = context.calendar.timeZone
        let day = context.span.days.first ?? context.now
        return zone.localizedName(
            for: zone.isDaylightSavingTime(for: day) ? .shortDaylightSaving : .shortStandard,
            locale: Locale(identifier: "en_GB")) ?? ""
    }

    private func fullDate(_ date: Date) -> String {
        TranscriberCalendarLogic.fullDateLabel(
            date, calendar: context.calendar, locale: context.calendar.locale ?? .current)
    }
}

// MARK: - 3. METRICS
/// The lengths of the grid that no shared token carries, in unzoomed points.
enum CalendarScreenGridMetrics {
    /// The room above midnight, so the first label is not cut.
    static let topInset: CGFloat = TranscriberStep.space8
    static let leadingRoom: CGFloat = TranscriberStep.space2
    /// The free strip at the right of a column, where a press will not hit a block.
    static let trailingRoom: CGFloat = TranscriberStep.space8
    static let slotGap: CGFloat = TranscriberStep.space2
    static let blockGap: CGFloat = TranscriberStep.space2
    static let headHeight: CGFloat = 38
    static let nowDotSide: CGFloat = 7
    static let nowStrongHeight: CGFloat = 2
    static let openingID = "calendar-screen-grid-opening"
}
