// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Timeline View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Timeline view of Meetings: two weeks of day rows on one hour axis, each meeting a card at
// its start time with a bar for its true length, and the chosen meeting read beside the rows.
import SwiftUI
import TranscriberCore

// MARK: - 1. METRICS
/// The numbers of the Timeline rows in unzoomed points. Lengths pass through `rem(_:)` at the
/// place they are drawn, and the alphas belong to the roles they wash over the page.
enum MeetingsTimelineMetrics {
    /// The pinned column of day names and the Hours label.
    static let dayColumnWidth: CGFloat = 92
    /// The least width of one hour before the lanes and the axis scroll sideways. It keeps the
    /// hour labels apart.
    static let leastHourWidth: CGFloat = 40
    /// One card lane, the one line row height of a list.
    static let cardHeight: CGFloat = TranscriberRowHeight.list.height
    /// The gap between two lanes, as the day strip gaps its lanes.
    static let laneGap: CGFloat = TodayTimelineMetrics.laneGap
    /// The room over the first lane of a day row.
    static let rowTopInset: CGFloat = TranscriberStep.space4
    /// The room under the last lane of a day row.
    static let rowBottomInset: CGFloat = TranscriberStep.space4
    /// The axis row: the hour labels over the time of now and the chosen range under them.
    static let axisHeight: CGFloat = 40
    /// The wash of the chosen card's column through every row.
    static let chosenColumnAlpha: Double = TranscriberStep.opacityFaint

    /// The height of one day row with the lanes it holds, in points as drawn.
    static func rowHeight(laneCount: Int) -> CGFloat {
        let lanes = max(laneCount, 1)
        return rem(rowTopInset + CGFloat(lanes) * cardHeight
                   + CGFloat(max(lanes - 1, 0)) * laneGap + rowBottomInset)
    }
}

// MARK: - 2. SOURCE
/// What the Timeline rows read from the page. The closures read live app state when a part is drawn.
struct MeetingsTimelineSource {
    let timeline: MeetingsTimeline
    let now: Date
    let recordingID: Int64?
    let isPaused: Bool
    let recordedTime: MeetingRecordedTime?
    /// The card the pane follows: the chosen one, else the first meeting, else the first event.
    let markedID: TodayCardID?
    /// The card a click or the arrows chose, which carries the range on the axis and the column.
    let chosenID: TodayCardID?
    /// Whether a search or a person narrowed the scope, for the older matches message.
    let isSearching: Bool
    let menuSections: (TodayCard) -> [TranscriberActionSection]
    let rowAction: (TodayCard) -> TodayCardRowAction
    let captureMode: (TodayCard) -> TodayCardCaptureMode?
    let select: (TodayCard) -> Void
    /// Marks the card a menu acts on. A folded page opens a meeting on a click, so a menu
    /// mark never opens one.
    let mark: (TodayCard) -> Void
    let open: (Int64) -> Void
    let runRowAction: (TodayCard, TodayCardRowAction) -> Void
    let setCaptureMode: (TodayCard, MeetingCaptureMode) -> Void
    let menuClosed: () -> Void

    /// The meeting still to come that starts soonest, which carries the trailing action. The rows
    /// stand newest day first, so the soonest start is not the first card in walking order.
    var nextEventID: TodayCardID? {
        timeline.entries.filter { $0.kind == .upcoming }.min { $0.start < $1.start }?.id
    }

    /// Whether a card is the meeting that records now.
    func isLiveOwn(_ card: TodayCard) -> Bool {
        card.id == recordingID.map(TodayCardID.meeting) && card.kind == .live
    }

    /// Whether a card is a recording that stopped without a live capture behind it.
    func isInterrupted(_ card: TodayCard) -> Bool {
        card.kind == .live && !isLiveOwn(card)
    }

    /// Whether a card draws its trailing action: Join on the next event, Stop on the live one.
    func showsAction(_ card: TodayCard) -> Bool {
        switch rowAction(card).action {
        case .stop: return isLiveOwn(card)
        case .join, .addToMeetings: return card.id == nextEventID
        case .none: return false
        }
    }

    /// The width a card wants before the layout clamps it: its title whole, and beside a trailing
    /// action the action's own width as well.
    func idealWidth(_ card: TodayCard) -> CGFloat {
        let row = showsAction(card) ? rowAction(card) : nil
        return rem(TodayStripLogic.cardIdealWidth(
            title: card.title, actionLabel: row?.stripLabel,
            showsGlyph: row?.action == .stop))
    }

    /// The width a card is drawn at.
    func cardWidth(_ card: TodayCard) -> CGFloat {
        min(max(rem(TodayOverviewBand.cardMinimumWidth), idealWidth(card)),
            rem(showsAction(card) ? TodayOverviewBand.actionCardMaximumWidth : TodayOverviewBand.stripCardMinimumWidth))
    }
}

// MARK: - 3. PANE
/// The reading pane of Timeline: the chosen meeting with its summary, decisions and action items,
/// and Open meeting pinned at the foot. The rest of the notes stay on the meeting page.
struct MeetingsTimelinePane: View {
    let record: MeetingRecord
    let notes: MeetingsReadingNotes
    let links: [TranscriberPersonLink]
    let folderName: String
    var searchTerms: [String] = []
    /// The drawn width a pulled preview edge stands at, or nil for the fluid side panel width.
    var storedWidth: CGFloat? = nil
    let onToggle: (Int) -> Void
    let onOpen: () -> Void

    var body: some View {
        TranscriberDetailPane(
            title: record.title,
            facts: facts,
            storedWidth: storedWidth,
            actions: [TranscriberDetailPaneAction(title: "Open meeting", symbol: .arrowSquareOut, run: onOpen)],
            leading: { EmptyView() },
            top: { faces },
            content: { sections },
            empty: { EmptyView() })
        .id(record.id)
    }

    /// The date, time, length and folder in one line, as the reading area writes them.
    private var facts: String {
        let start = MeetingBrowserLogic.parseDate(record.startTime).map {
            "\(TranscriberDateFormatting.listDate($0)) \($0.formatted(date: .omitted, time: .shortened))"
        }
        return MeetingsReadingLayout.factsLine(
            [start, MeetingsReadingLayout.lengthLabel(record.durationSeconds), folderName])
    }

    @ViewBuilder
    private var faces: some View {
        if !links.isEmpty {
            TranscriberAvatarStack(links: links, meetingID: record.id,
                                   faces: TranscriberBrowserMetrics.avatarLimit)
        }
    }

    @ViewBuilder
    private var sections: some View {
        if notes.hasParts {
            if !notes.summary.isEmpty {
                TranscriberDetailSection(title: "Summary") { markdown(notes.summary) }
            }
            if !notes.decisions.isEmpty {
                TranscriberDetailSection(title: "Decisions") {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                        ForEach(Array(notes.decisions.enumerated()), id: \.offset) { _, text in
                            TranscriberDecisionRow(index: NotesListSign.label(.bullet), text: text,
                                                   highlightTerms: searchTerms, showsRule: false)
                        }
                    }
                }
            }
            if !notes.actions.isEmpty {
                TranscriberDetailSection(title: "Action items") {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing10) {
                        ForEach(notes.actions) { item in
                            TranscriberActionItemRow(text: item.text, isDone: item.isDone, owner: item.owner,
                                                     due: item.due.map(MeetingsReadingArea.dueText),
                                                     highlightTerms: searchTerms,
                                                     onToggle: { onToggle(item.line) }, layout: .faces)
                        }
                    }
                }
            }
        } else if !notes.rest.isEmpty {
            markdown(notes.rest)
        }
    }

    private func markdown(_ text: String) -> some View {
        MeetingNotesView(markdown: text, searchTerms: searchTerms, alignsToPageEdge: true, compact: true,
                         verticalInset: 0, scrolls: false)
    }
}

// MARK: - 4. LIST
/// The day rows of the two weeks on their shared hour axis. The day column stays pinned while the
/// lanes and the axis scroll sideways past the least hour width.
struct MeetingsTimelineList: View {
    let source: MeetingsTimelineSource
    let accessNotice: CalendarAccessNotice?
    let onGrantAccess: () -> Void
    let onDismissAccess: () -> Void
    /// True while the preview edge beside the rows is pulled, so a width step of the pull
    /// re-centres the grid at once instead of chasing it with an animated scroll.
    var isPullingWidth = false
    @State private var horizontalScroll: CGFloat = 0

    private static let horizontalSpace = "meetingsTimelineHorizontal"
    private static let nowAnchor = "meetingsTimelineNow"

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if let accessNotice {
                TranscriberNotice(presentation: .bar, message: accessNotice.message, symbol: "calendar",
                                  actionTitle: accessNotice.action, action: onGrantAccess,
                                  dismissHelp: "Hide. Settings, Meetings turns it back on",
                                  onDismiss: onDismissAccess)
                    .padding(.horizontal, TranscriberTheme.spacing16)
                    .padding(.top, TranscriberTheme.spacing8)
            }
            if source.timeline.isEmpty {
                olderEmptyState
            } else {
                GeometryReader { proxy in
                    timelineScroll(width: proxy.size.width)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(TranscriberTheme.backgroundBase)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Meetings timeline")
    }

    /// Neither week holds a card: the older meetings of the scope stand in Desk and Cards.
    private var olderEmptyState: some View {
        let older = source.timeline.olderMeetingCount
        let detail = source.isSearching
            ? "\(older) older \(older == 1 ? "match is" : "matches are") in Desk and Cards."
            : "Older meetings are in Desk and Cards."
        return TranscriberEmptyState(
            symbol: "waveform",
            title: source.isSearching ? "No matches in the last two weeks" : "No meetings in the last two weeks",
            detail: detail)
            .padding(.horizontal, TranscriberTheme.spacing16)
            .transcriberEmptyPlacement()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func timelineScroll(width: CGFloat) -> some View {
        let dayColumn = rem(MeetingsTimelineMetrics.dayColumnWidth)
        let labelWidth = rem(TodayTimelineMetrics.hourLabelWidth)
        let axisLeading = labelWidth / 2
        let laneViewport = max(0, width - dayColumn)
        let (hourWidth, laneWidth) = MeetingsTimelineLayout.grid(
            timeline: source.timeline, viewport: laneViewport, axisLeading: axisLeading,
            labelWidth: labelWidth, least: rem(MeetingsTimelineMetrics.leastHourWidth),
            cardWidth: { source.cardWidth($0) })
        let contentWidth = dayColumn + laneWidth
        let nowX = nowOffset(axisLeading: axisLeading, hourWidth: hourWidth)
        let lineDates = MeetingsTimelineLayout.nowLineDates(weeks: source.timeline.weeks)
        let chosenFrame: (card: TodayCard, x: CGFloat)? = source.chosenID
            .flatMap { source.timeline.card($0) }
            .map { card in
                let dayStart = Calendar.current.startOfDay(for: card.start)
                let relative = MeetingsTimelineLayout.hoursFromDayStart(card.start, dayStart: dayStart)
                    - Double(source.timeline.windowStartHour)
                return (card, axisLeading + CGFloat(max(0, relative)) * hourWidth)
            }
        let chosenColumn: (x: CGFloat, width: CGFloat)? = source.chosenID
            .flatMap { source.timeline.card($0) }
            .map { card in
                let dayStart = Calendar.current.startOfDay(for: card.start)
                let relative = MeetingsTimelineLayout.hoursFromDayStart(card.start, dayStart: dayStart)
                let startHour = relative - Double(source.timeline.windowStartHour)
                let x = axisLeading + CGFloat(max(0, startHour)) * hourWidth
                let barEnd = TodayTimelineLayout.barEndHour(card, recordingID: source.recordingID,
                                                             now: source.now, windowStart: dayStart)
                let endHour = (barEnd ?? relative) - Double(source.timeline.windowStartHour)
                let width = TimelineStripLogic.barWidth(startHour: startHour, endHour: endHour,
                                                         hourWidth: hourWidth,
                                                         least: rem(TodayTimelineMetrics.barLeastWidth))
                return (x, max(width, TranscriberTheme.hairline))
            }
        return ScrollViewReader { vertical in
            ScrollView(.vertical) {
                ScrollViewReader { horizontal in
                    ScrollView(.horizontal, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 0) {
                            axisRow(dayColumn: dayColumn, labelWidth: labelWidth,
                                    axisLeading: axisLeading, hourWidth: hourWidth, chosen: chosenFrame,
                                    viewportWidth: width)
                            ForEach(source.timeline.weeks) { week in
                                weekHeading(week,
                                            lineX: lineDates.isEmpty ? nil : week.days.contains(where: { lineDates.contains($0.date) })
                                                ? dayColumn + nowX : nil,
                                            dayColumn: dayColumn, viewportWidth: width)
                                ForEach(week.days) { day in
                                    dayRow(day, dayColumn: dayColumn, labelWidth: labelWidth,
                                           axisLeading: axisLeading, hourWidth: hourWidth,
                                           laneWidth: laneWidth, column: chosenColumn,
                                           lineX: lineDates.contains(day.date) ? nowX : nil)
                                }
                            }
                        }
                        .frame(width: contentWidth, alignment: .leading)
                        .onGeometryChange(for: CGFloat.self) { -$0.frame(in: .named(Self.horizontalSpace)).minX } action: { value in
                            horizontalScroll = max(0, value)
                        }
                        .background(alignment: .topLeading) {
                            ScrollPlaceAnchor(id: Self.nowAnchor, axis: .horizontal,
                                              place: dayColumn + nowX)
                        }
                    }
                    .coordinateSpace(name: Self.horizontalSpace)
                    .onAppear {
                        openHorizontal(horizontal, width: width, contentWidth: contentWidth)
                    }
                    .onChange(of: width) { _, newWidth in
                        openHorizontal(horizontal, width: newWidth, contentWidth: contentWidth)
                    }
                    .onChange(of: source.chosenID) { _, id in
                        guard let id else { return }
                        Task { @MainActor in
                            TranscriberMotion.perform {
                                horizontal.scrollTo(Self.cardAnchor(id), anchor: .center)
                                vertical.scrollTo(Self.cardAnchor(id), anchor: .center)
                            }
                        }
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .focusSection()
            }
        }
    }

    /// Opens a grid wider than its room where the present time shows, or on the chosen card.
    /// While the preview edge is pulled it re-centres at once, so every step of the pull keeps
    /// the same place in the grid.
    private func openHorizontal(_ reader: ScrollViewProxy, width: CGFloat, contentWidth: CGFloat) {
        guard contentWidth > width + 1 else { return }
        let anchor = MeetingsTimelineLayout.horizontalAnchor(
            chosenID: source.chosenID, isPullingWidth: isPullingWidth,
            cardAnchor: Self.cardAnchor, nowAnchor: Self.nowAnchor)
        DispatchQueue.main.async {
            if anchor.animated {
                TranscriberMotion.perform { reader.scrollTo(anchor.id, anchor: .center) }
            } else {
                withAnimation(nil) { reader.scrollTo(anchor.id, anchor: .center) }
            }
        }
    }

    /// Where the time of now stands in the lanes, clamped inside the shared hour window.
    private func nowOffset(axisLeading: CGFloat, hourWidth: CGFloat) -> CGFloat {
        let dayStart = Calendar.current.startOfDay(for: source.now)
        let relative = MeetingsTimelineLayout.hoursFromDayStart(source.now, dayStart: dayStart)
            - Double(source.timeline.windowStartHour)
        let span = CGFloat(max(1, source.timeline.windowEndHour - source.timeline.windowStartHour))
        return axisLeading + min(max(CGFloat(relative), 0), span) * hourWidth
    }

    // MARK: Axis

    private func axisRow(dayColumn: CGFloat, labelWidth: CGFloat, axisLeading: CGFloat,
                         hourWidth: CGFloat, chosen: (card: TodayCard, x: CGFloat)?,
                         viewportWidth: CGFloat) -> some View {
        let startHour = source.timeline.windowStartHour
        let firstX = axisLeading
        return HStack(alignment: .top, spacing: 0) {
            dayCell(day: nil, height: rem(MeetingsTimelineMetrics.axisHeight)) {
                Text("Hours")
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
            ZStack(alignment: .topLeading) {
                ForEach(startHour...source.timeline.windowEndHour, id: \.self) { hour in
                    let x = firstX + CGFloat(hour - startHour) * hourWidth
                    if dayColumn + x - labelWidth / 2 - horizontalScroll >= dayColumn - 0.5 {
                        Text("\(hour):00")
                            .font(TranscriberTheme.metadata())
                            .monospacedDigit()
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .lineLimit(1)
                            .fixedSize()
                            .frame(width: labelWidth)
                            .offset(x: x - labelWidth / 2, y: TranscriberTheme.spacing4)
                    }
                }
                nowLabel(axisLeading: axisLeading, hourWidth: hourWidth, labelWidth: labelWidth,
                         dayColumn: dayColumn, viewportWidth: viewportWidth)
                if let chosen, chosen.x >= horizontalScroll - 0.5 {
                    Text(rangeText(chosen.card))
                        .font(TranscriberTheme.metadata())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                        .padding(.horizontal, TranscriberTheme.spacing6)
                        .padding(.vertical, TranscriberTheme.spacing2)
                        .background(TranscriberTheme.surfaceSelected,
                                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                        .offset(x: chosen.x, y: TranscriberTheme.spacing20)
                }
            }
            .frame(width: labelWidth + CGFloat(source.timeline.windowEndHour - startHour) * hourWidth,
                   height: rem(MeetingsTimelineMetrics.axisHeight), alignment: .topLeading)
        }
        .frame(height: rem(MeetingsTimelineMetrics.axisHeight))
        // The hour lines carry no words of their own, so VoiceOver walks the headings and cards.
        .accessibilityHidden(true)
    }

    /// The time of now under the hour labels at its hour. The words take the destructive text
    /// role, while the live line under them keeps the recording fill.
    @ViewBuilder
    private func nowLabel(axisLeading: CGFloat, hourWidth: CGFloat, labelWidth: CGFloat,
                          dayColumn: CGFloat, viewportWidth: CGFloat) -> some View {
        let x = nowOffset(axisLeading: axisLeading, hourWidth: hourWidth)
        let left = dayColumn + x - labelWidth / 2 - horizontalScroll
        if left >= dayColumn - 0.5, left + labelWidth <= viewportWidth + 0.5 {
            Text(source.now.formatted(date: .omitted, time: .shortened))
                .font(TranscriberTheme.captionMedium())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.destructiveText)
                .lineLimit(1)
                .fixedSize()
                .frame(width: labelWidth)
                .offset(x: x - labelWidth / 2, y: TranscriberTheme.spacing20)
        }
    }

    // MARK: Weeks and days

    private func weekHeading(_ week: MeetingsTimelineWeek, lineX: CGFloat?, dayColumn: CGFloat,
                             viewportWidth: CGFloat) -> some View {
        TranscriberListSectionHeader(title: week.title, style: .prominent, facts: week.facts)
            .padding(.horizontal, TranscriberTheme.spacing10)
            .frame(width: viewportWidth)
            .offset(x: horizontalScroll)
            .overlay(alignment: .bottom) {
                Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
            .background(alignment: .topLeading) {
                // The heading stays in place while the grid scrolls under it, and this line scrolls
                // with the grid. Behind the pinned day column it is not drawn.
                if let lineX, lineX - horizontalScroll >= dayColumn {
                    GeometryReader { proxy in
                        Rectangle()
                            .fill(TranscriberTheme.recording)
                            .frame(width: TranscriberTheme.hairline, height: proxy.size.height)
                            .offset(x: lineX - TranscriberTheme.hairline / 2)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
            }
    }

    private func dayRow(_ day: MeetingsTimelineDay, dayColumn: CGFloat, labelWidth: CGFloat,
                        axisLeading: CGFloat, hourWidth: CGFloat, laneWidth: CGFloat,
                        column: (x: CGFloat, width: CGFloat)?, lineX: CGFloat?) -> some View {
        let laneWidthAll = laneWidth
        let laid = MeetingsTimelineLayout.frames(
            cards: day.cards,
            windowStartHour: source.timeline.windowStartHour,
            hourWidth: hourWidth,
            axisLeading: axisLeading,
            contentWidth: laneWidthAll,
            gap: rem(MeetingsTimelineMetrics.laneGap),
            minimumWidth: rem(TodayOverviewBand.cardMinimumWidth),
            maximumWidth: rem(TodayOverviewBand.stripCardMinimumWidth),
            actionMaximumWidth: rem(TodayOverviewBand.actionCardMaximumWidth),
            barLeastWidth: rem(TodayTimelineMetrics.barLeastWidth),
            recordingID: source.recordingID,
            now: source.now,
            idealWidth: { source.idealWidth($0) },
            hasAction: { source.showsAction($0) })
        let rowHeight = MeetingsTimelineMetrics.rowHeight(laneCount: laid.laneCount)
        return HStack(alignment: .top, spacing: 0) {
            dayCell(day: day, height: rowHeight) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    Text(day.isToday ? "Today" : day.date.formatted(.dateTime.weekday(.abbreviated)))
                        .font(day.isToday ? TranscriberTheme.captionMedium() : TranscriberTheme.caption())
                        .foregroundStyle(day.isToday ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary)
                        .lineLimit(1)
                    Text("\(TranscriberDateFormatting.dayMonth(day.date)).")
                        .font(TranscriberTheme.metadata())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(1)
                }
            }
            ZStack(alignment: .topLeading) {
                ForEach(source.timeline.windowStartHour...source.timeline.windowEndHour, id: \.self) { hour in
                    Rectangle()
                        .fill(TranscriberTheme.listHairline)
                        .frame(width: TranscriberTheme.hairline, height: rowHeight)
                        .offset(x: axisLeading + CGFloat(hour - source.timeline.windowStartHour) * hourWidth)
                        .allowsHitTesting(false)
                }
                if let column {
                    Rectangle()
                        .fill(TranscriberTheme.textPrimary.opacity(MeetingsTimelineMetrics.chosenColumnAlpha))
                        .frame(width: column.width, height: rowHeight)
                        .offset(x: column.x)
                        .allowsHitTesting(false)
                }
                if let lineX {
                    Rectangle()
                        .fill(TranscriberTheme.recording)
                        .frame(width: TranscriberTheme.hairline, height: rowHeight)
                        .offset(x: lineX - TranscriberTheme.hairline / 2)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                ForEach(laid.frames, id: \.card.id) { frame in
                    ScrollPlaceAnchor(id: Self.cardAnchor(frame.card.id), axis: .horizontal,
                                      place: frame.x + frame.width / 2)
                }
                ForEach(laid.frames, id: \.card.id) { frame in
                    timelineCard(frame.card, barWidth: frame.barWidth)
                        .frame(width: frame.width, height: rem(MeetingsTimelineMetrics.cardHeight))
                        .offset(x: frame.x,
                                y: rem(MeetingsTimelineMetrics.rowTopInset)
                                    + CGFloat(frame.lane) * rem(MeetingsTimelineMetrics.cardHeight
                                                                + MeetingsTimelineMetrics.laneGap))
                }
            }
            .frame(width: laneWidthAll, height: rowHeight, alignment: .topLeading)
        }
        .frame(height: rowHeight)
        .background { if day.isToday { todayTint } }
        .overlay(alignment: .bottom) {
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
    }

    /// The wash of the today row under its day cell and lanes.
    private var todayTint: some View {
        ZStack {
            Rectangle().fill(TranscriberTheme.backgroundBase)
            Rectangle().fill(TranscriberTheme.textPrimary.opacity(TranscriberTheme.todayRowWash))
        }
    }

    /// The pinned day column cell: a day name, or the Hours label over the axis.
    private func dayCell<Content: View>(day: MeetingsTimelineDay?, height: CGFloat,
                                        @ViewBuilder content: () -> Content) -> some View {
        let spoken = day.map { $0.isToday
            ? "Today, \($0.date.formatted(.dateTime.weekday(.wide).day().month(.wide)))"
            : $0.date.formatted(.dateTime.weekday(.wide).day().month(.wide)) }
        return content()
            .padding(.leading, TranscriberTheme.spacing20)
            .frame(width: rem(MeetingsTimelineMetrics.dayColumnWidth), height: height, alignment: .leading)
            .background {
                if day?.isToday == true {
                    todayTint
                } else {
                    Rectangle().fill(TranscriberTheme.backgroundBase)
                }
            }
            // A day cell slides over the lanes as they scroll, so it stands over them.
            .zIndex(TranscriberLayer.raised.zIndex)
            .offset(x: horizontalScroll)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken ?? "Hours")
            .accessibilityAddTraits(day == nil ? [] : .isHeader)
    }

    // MARK: Cards

    private func timelineCard(_ card: TodayCard, barWidth: CGFloat) -> some View {
        let row = source.rowAction(card)
        return TranscriberEventCard(
            title: card.title,
            meta: metaParts(card),
            barWidth: barWidth > 0 ? barWidth : nil,
            barTone: barTone(card),
            tone: eventTone(card),
            isSelected: source.markedID == card.id,
            action: source.showsAction(card) ? TranscriberEventCardAction(
                label: row.stripLabel,
                symbol: row.action == .stop ? .stop : nil,
                help: row.helpText) { source.runRowAction(card, row) } : nil,
            accessibilityLabel: spokenCard(card),
            accessibilityActions: spokenActions(card),
            onSelect: { source.select(card) },
            onActivate: { activate(card) })
            .transcriberItemContextMenu(
                itemID: TodayOverviewBand.menuItemID(card.id),
                title: card.title,
                sections: source.menuSections(card),
                isEnabled: !source.menuSections(card).isEmpty,
                cornerRadius: TranscriberTheme.cornerMedium,
                onSelect: { source.mark(card) },
                onClose: source.menuClosed)
    }

    private func activate(_ card: TodayCard) {
        if case .meeting(let id) = card.id {
            source.open(id)
        } else {
            source.runRowAction(card, source.rowAction(card))
        }
    }

    private static func cardAnchor(_ id: TodayCardID) -> String {
        "meetings-timeline-card-\(TodayOverviewBand.menuItemID(id))"
    }

    /// The chosen card's range as the axis writes it, such as "15:15 to 16:00".
    private func rangeText(_ card: TodayCard) -> String {
        let start = card.start.formatted(date: .omitted, time: .shortened)
        let endHour = TodayTimelineLayout.barEndHour(
            card, recordingID: source.recordingID, now: source.now,
            windowStart: Calendar.current.startOfDay(for: card.start))
        guard let endHour else { return start }
        let end = Calendar.current.startOfDay(for: card.start).addingTimeInterval(endHour * 3_600)
        return "\(start) to \(end.formatted(date: .omitted, time: .shortened))"
    }

    /// The second line of a card: its start and length, or its state in the colour of that state.
    private func metaParts(_ card: TodayCard) -> [TranscriberEventCardMetaPart] {
        let start = card.start.formatted(date: .omitted, time: .shortened)
        var parts = [TranscriberEventCardMetaPart(text: start, tone: .tertiary)]
        func add(_ text: String, _ tone: TranscriberEventCardMetaTone) {
            parts.append(TranscriberEventCardMetaPart(text: "·", tone: .tertiary))
            parts.append(TranscriberEventCardMetaPart(text: text, tone: tone))
        }
        switch card.kind {
        case .live:
            if source.isInterrupted(card) {
                if let duration = MeetingsListFormatting.shortDuration(card.storedLength) { add(duration, .secondary) }
                add("Interrupted", .warning)
            } else if source.isPaused, source.isLiveOwn(card) {
                add(TranscriberRecordingBarLogic.pausedLabel, .warning)
                if let clock = liveClock(card) { add(clock, .secondary) }
            } else if let clock = liveClock(card) {
                add("live \(clock)", .live)
            }
        case .upcoming:
            if card.id == source.nextEventID,
               let until = MeetingBrowserLogic.timeUntilLabel(start: card.start, end: card.end, now: source.now) {
                add(until, .upcoming)
            } else if let duration = MeetingsListFormatting.shortDuration(card.end.timeIntervalSince(card.start)) {
                add(duration, .secondary)
            }
        case .recorded(let status):
            switch status {
            case .processing: add("Processing", .warning)
            case .failed: add("Failed", .live)
            case .completed, .noteOnly, .recording:
                if let duration = MeetingsListFormatting.shortDuration(card.end.timeIntervalSince(card.start)) {
                    add(duration, .secondary)
                }
            }
        }
        return parts
    }

    private func eventTone(_ card: TodayCard) -> TranscriberEventCardTone {
        switch card.kind {
        case .recorded: return .recorded
        case .upcoming: return .upcoming
        case .live: return source.isInterrupted(card) ? .recorded : .live
        }
    }

    private func barTone(_ card: TodayCard) -> TranscriberEventCardBarTone {
        switch card.kind {
        case .upcoming: return .upcoming
        case .live: return source.isInterrupted(card) ? .warning : .live
        case .recorded: return .neutral
        }
    }

    private func liveClock(_ card: TodayCard) -> String? {
        let paused = source.isPaused && source.isLiveOwn(card)
        return TodayLiveClockLogic.clock(recorded: source.recordedTime, start: card.start,
                                         now: source.now, isPaused: paused)
    }

    /// The row action a card may run now, for its spoken action. A recorded card has none, and a
    /// Stop needs the meeting that records.
    private func spokenRowAction(_ card: TodayCard) -> TodayCardRowAction? {
        let row = source.rowAction(card)
        guard row.action != .none else { return nil }
        if row.action == .stop, !source.isLiveOwn(card) { return nil }
        return row
    }

    private func spokenCard(_ card: TodayCard) -> String {
        var parts = [card.title, spokenTime(card),
                     source.isInterrupted(card) ? "Interrupted"
                         : (source.isPaused && source.isLiveOwn(card))
                         ? TranscriberRecordingBarLogic.pausedLabel : card.statusLabel]
        if let capture = shownCaptureMode(card) { parts.append(capture.mode.label) }
        return parts.joined(separator: ", ")
    }

    private func shownCaptureMode(_ card: TodayCard) -> TodayCardCaptureMode? {
        source.isInterrupted(card) ? nil : source.captureMode(card)
    }

    private func spokenActions(_ card: TodayCard) -> [TranscriberEventCardAccessibilityAction] {
        var actions: [TranscriberEventCardAccessibilityAction] = []
        if let row = spokenRowAction(card) {
            actions.append(TranscriberEventCardAccessibilityAction(title: row.accessibilityName) {
                source.runRowAction(card, row)
            })
        }
        if let capture = shownCaptureMode(card), !capture.isSwitching {
            actions.append(TranscriberEventCardAccessibilityAction(
                title: MeetingCaptureModeControl.switchTitle(from: capture.mode)) {
                source.setCaptureMode(card, capture.mode.toggled)
            })
        }
        return actions
    }

    /// What VoiceOver reads for a card's time, with the countdown for an upcoming one.
    private func spokenTime(_ card: TodayCard) -> String {
        let time = timeText(card)
        guard card.kind == .upcoming,
              let until = MeetingBrowserLogic.timeUntilLabel(start: card.start, end: card.end, now: source.now)
        else { return time }
        return "\(time), \(until)"
    }

    private func timeText(_ card: TodayCard) -> String {
        let start = card.start.formatted(date: .omitted, time: .shortened)
        switch card.kind {
        case .upcoming:
            return "\(start) to \(card.end.formatted(date: .omitted, time: .shortened))"
        case .live:
            if source.isInterrupted(card) { return Self.timeText(start, length: card.storedLength) }
            guard let clock = liveClock(card) else { return start }
            let paused = source.isPaused && source.isLiveOwn(card)
            return paused ? "\(start) · \(clock)" : "\(start) · live \(clock)"
        case .recorded:
            return Self.timeText(start, length: card.end.timeIntervalSince(card.start))
        }
    }

    /// The start and the length, or the start alone for a meeting with no recorded second.
    private static func timeText(_ start: String, length: TimeInterval) -> String {
        guard let duration = MeetingsListFormatting.shortDuration(length) else { return start }
        return "\(start) · \(duration)"
    }
}

