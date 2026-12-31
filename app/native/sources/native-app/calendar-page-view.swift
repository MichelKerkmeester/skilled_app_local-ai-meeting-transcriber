// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Page View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. RENDER INPUT
/// The invented day a reference picture draws, so no picture reads a calendar or a library.
struct CalendarPageRenderInput {
    var now: Date
    var recorded: [MeetingRecord] = []
    var seriesMeetings: [MeetingRecord] = []
    var events: [UnifiedCalendarEvent] = []
    var knownAs: [String: Set<String>] = [:]
    var attendeesByMeeting: [Int64: [String]] = [:]
    var folderNames: [Int64: String] = [:]
    var folderTree: [(id: Int64, parentID: Int64?)] = []
    var playableRecordingPaths: [Int64: String] = [:]
    var joinDefault: MeetingJoinDefaultAction = .joinOnly
    var failures: [String] = []
    var accessNotice: CalendarAccessNotice? = nil
    var monthRecorded: [MeetingRecord] = []
    var monthEvents: [UnifiedCalendarEvent] = []
    /// Opens the picker for the picture, on the shown day.
    var showsPicker = false
    /// The segment the picture opens in.
    var segment: CalendarPageSegment = .day
    /// The block the picture holds chosen, when it holds one.
    var chosenBlockID: TodayCardID? = nil
    /// Opens the pane over the grid for the picture, as a choice does in a narrow window.
    var opensPane = false
    /// The block a picture holds hovered, when it holds one.
    var hoveredBlockID: TodayCardID? = nil
    /// The day whose more line a picture holds hovered, when it holds one.
    var hoveredMoreDay: Date? = nil
    /// The keys of the shown events no meeting stands behind, for a picture of the new page.
    var plainEventKeys: Set<String> = []
    /// The events the page's switch holds back in the shown range, for a picture of the new page.
    var hiddenEventCount = 0

    func inputs() -> CalendarPageInputs {
        CalendarPageInputs(recorded: recorded, seriesMeetings: seriesMeetings, events: events,
                           knownAs: knownAs, attendeesByMeeting: attendeesByMeeting,
                           folderNamesByID: folderNames, folderTree: folderTree,
                           playableRecordingPaths: playableRecordingPaths,
                           joinDefault: joinDefault, failures: failures,
                           plainEventKeys: plainEventKeys)
    }
}

private struct CalendarPageNowKey: EnvironmentKey {
    static let defaultValue: Date? = nil
}

private struct CalendarPageRenderInputKey: EnvironmentKey {
    static let defaultValue: CalendarPageRenderInput? = nil
}

extension EnvironmentValues {
    /// A fixed present moment for the Calendar page in a fixture render.
    var calendarPageNow: Date? {
        get { self[CalendarPageNowKey.self] }
        set { self[CalendarPageNowKey.self] = newValue }
    }
    /// The invented inputs of a fixture render. The running app never sets it.
    var calendarPageRenderInput: CalendarPageRenderInput? {
        get { self[CalendarPageRenderInputKey.self] }
        set { self[CalendarPageRenderInputKey.self] = newValue }
    }
}

// MARK: - 2. PAGE
/// The Calendar page: one day with its hours at the left and what to prepare or what was left
/// open at the right. It reads only the range it shows and keeps its own answers, so the
/// upcoming lists, the reminders and automatic recording stay as they are.
struct CalendarPageView: View {
    let appState: AppState
    let controller: TranscriberController

    @Environment(\.calendarPageNow) private var renderNow
    @Environment(\.calendarPageRenderInput) private var renderInput
    @Environment(DashboardSidebarPresentation.self) private var dashboardSidebar: DashboardSidebarPresentation?

    @State private var inputsCache: [String: CalendarPageInputs] = [:]
    @State private var loadedTokens: [String: Int] = [:]
    @State private var inputsVersion: [String: Int] = [:]
    @State private var loadState = CalendarRangeLoadState()
    @State private var snapshotCache = CalendarSnapshotCache()
    @State private var chosenID: TodayCardID?
    @State private var pickerOpen = false
    @State private var pickerMonth: Date = Calendar.current.startOfDay(for: Date())
    @State private var pickerFocus: Date = Calendar.current.startOfDay(for: Date())
    @State private var segment: CalendarPageSegment = .day
    @State private var paneOpen = false
    @State private var panelWidthPreview: CGFloat? = nil
    @State private var panelResizeFocused = false
    @State private var player = SpeakerSamplePlayer()
    @State private var barHeight: CGFloat = 0
    @State private var actionBarHeight: CGFloat = 0
    @State private var panel = TranscriberActionPanelState()
    @State private var reloadToken = 0
    @State private var toast: String?
    @State private var toastGeneration = 0
    @State private var failedTick: CalendarTaskLine?
    @State private var nowTick = 0
    @State private var monthDotsCache = CalendarMonthDotsCache()
    @State private var revealedNowKey: String?

    private var calendar: Calendar { .current }
    private var day: Date { calendar.startOfDay(for: appState.calendarPageDay) }

    /// The range the shown segment reads: the day, its week or the grid of its month.
    private func loadRange() -> DateInterval {
        switch segment {
        case .day:
            let end = calendar.date(byAdding: .day, value: 1, to: day) ?? day.addingTimeInterval(86_400)
            return DateInterval(start: day, end: end)
        case .week:
            let start = CalendarPageModel.weekStart(of: day, calendar: calendar)
            let end = calendar.date(byAdding: .day, value: 7, to: start) ?? start.addingTimeInterval(7 * 86_400)
            return DateInterval(start: start, end: end)
        case .month:
            let month = TranscriberCalendarLogic.startOfMonth(day, calendar: calendar)
            let cells = TranscriberCalendarLogic.cells(for: month, selected: day, today: day,
                                                       calendar: calendar, fillsAdjacentDays: true)
            let start = cells.first?.date ?? month
            let last = cells.last?.date ?? month
            let end = calendar.date(byAdding: .day, value: 1, to: last) ?? last.addingTimeInterval(86_400)
            return DateInterval(start: start, end: end)
        }
    }

    /// The cache slot of the shown range. A segment stands in the key, so the week that starts
    /// on the shown day never reads the cache of that day alone.
    private var cacheKey: String {
        "\(segment.rawValue)-\(Int(loadRange().start.timeIntervalSince1970))"
    }

    /// The chosen meeting pane width in unzoomed points: the width a pull stands at
    /// while held, else the stored one.
    private var chosenCalendarPanelWidth: CGFloat? {
        panelWidthPreview
            ?? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.calendarDetail)
    }

    private func inputs(now: Date) -> CalendarPageInputs {
        if let renderInput { return renderInput.inputs() }
        return inputsCache[cacheKey] ?? CalendarPageInputs()
    }

    /// Stores one read of a range and marks its inputs as changed, so a kept
    /// snapshot built from the earlier read is never taken for the new one.
    private func storeInputs(_ inputs: CalendarPageInputs, for key: String) {
        inputsCache[key] = inputs
        inputsVersion[key, default: 0] += 1
    }

    /// The chosen day stands in the key beside the range, because one month of inputs
    /// serves the snapshot of every day in it.
    private func snapshotCacheKey(now: Date) -> CalendarSnapshotCache.Key {
        CalendarSnapshotCache.Key(
            range: cacheKey, day: calendar.startOfDay(for: day), version: inputsVersion[cacheKey] ?? 0,
            minute: Int(now.timeIntervalSince1970 / 60))
    }

    private func snapshot(now: Date) -> CalendarDaySnapshot {
        if renderInput != nil {
            return CalendarPageModel.snapshot(day: day, now: now, inputs: inputs(now: now), calendar: calendar)
        }
        return snapshotCache.day(key: snapshotCacheKey(now: now)) {
            CalendarPageModel.snapshot(day: day, now: now, inputs: inputs(now: now), calendar: calendar)
        }
    }

    private func weekSnapshot(now: Date) -> CalendarWeekSnapshot {
        if renderInput != nil {
            return CalendarPageModel.weekSnapshot(anchor: day, now: now, inputs: inputs(now: now), calendar: calendar)
        }
        return snapshotCache.week(key: snapshotCacheKey(now: now)) {
            CalendarPageModel.weekSnapshot(anchor: day, now: now, inputs: inputs(now: now), calendar: calendar)
        }
    }

    private func monthSnapshot(now: Date) -> CalendarMonthSnapshot {
        if renderInput != nil {
            return CalendarPageModel.monthSnapshot(anchor: day, now: now, inputs: inputs(now: now), calendar: calendar)
        }
        return snapshotCache.month(key: snapshotCacheKey(now: now)) {
            CalendarPageModel.monthSnapshot(anchor: day, now: now, inputs: inputs(now: now), calendar: calendar)
        }
    }

    var body: some View {
        // The minute tick stands here, outside any timeline view, so the page width and the
        // present time both reach the layout on every pass.
        let tick = nowTick
        let now = renderNow ?? renderInput?.now ?? Date()
        _ = tick
        let daySnapshot = snapshot(now: now)
        let week = segment == .week ? weekSnapshot(now: now) : nil
        let month = segment == .month ? monthSnapshot(now: now) : nil
        let root = actionSections(now: now, snapshot: daySnapshot, week: week, month: month)
        return content(now: now, snapshot: daySnapshot, week: week, month: month, root: root)
        .transcriberPageContainer()
        .background(TranscriberTheme.backgroundBase)
        .onAppear {
            if let renderInput {
                if segment == .day { segment = renderInput.segment }
                if chosenID == nil { chosenID = renderInput.chosenBlockID }
                if renderInput.opensPane, renderInput.chosenBlockID != nil { paneOpen = true }
                if renderInput.showsPicker == true, !pickerOpen { openPicker() }
            }
        }
        .task(id: "\(cacheKey)-\(reloadToken)") { await loadRangeData() }
        .task(id: nowTick) { await tickMinute() }
        .onDisappear { player.stop() }
        .onChange(of: day) { _, _ in
            chosenID = nil
            paneOpen = false
            panel.close()
            pickerMonth = TranscriberCalendarLogic.startOfMonth(day, calendar: calendar)
            pickerFocus = day
        }
        .transcriberKeyMonitor(isActive: true, takesSideArrows: !panelResizeFocused, onTypeSelect: { text in
            guard !panel.isOpen else { return false }
            guard let action = CalendarPageKeyLogic.action(typedText: text, segment: segment, pickerOpen: pickerOpen) else { return false }
            perform(action)
            return true
        }) { command, _ in
            if panel.isOpen { return handlePanelKey(command, root: root) }
            guard let action = CalendarPageKeyLogic.action(command: command, segment: segment, pickerOpen: pickerOpen,
                                                           paneOpen: paneOpen) else { return false }
            perform(action)
            return true
        }
    }

    // MARK: Page bar

    private func content(now: Date, snapshot: CalendarDaySnapshot, week: CalendarWeekSnapshot?,
                         month: CalendarMonthSnapshot?, root: [TranscriberActionSection]) -> some View {
        // The width is measured here, where the layout is decided, so the first pass already
        // stacks or stands side by side at the true width.
        GeometryReader { proxy in
        let width = proxy.size.width
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                actionBar(now: now, snapshot: snapshot, week: week, month: month)
                pageBar(now: now, snapshot: snapshot, week: week, month: month)
                notices(failures: activeFailures(snapshot: snapshot, week: week, month: month))
                Group {
                    if segment == .week, let week {
                        weekContent(now: now, week: week, width: width)
                    } else if segment == .month, let month {
                        monthContent(now: now, month: month, width: width)
                    } else {
                        dayContent(now: now, snapshot: snapshot, width: width)
                    }
                }
                .overlay(alignment: .topTrailing) {
                    if panel.isOpen { panelOverlay(root: root) }
                }
            }
            if pickerOpen {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { pickerOpen = false }
                // A page too low for the whole picker scrolls it, so Today stays within reach.
                ViewThatFits(in: .vertical) {
                    picker(now: now, snapshot: snapshot)
                    ScrollView { picker(now: now, snapshot: snapshot) }
                        .scrollBounceBehavior(.basedOnSize)
                        .fixedSize(horizontal: true, vertical: false)
                }
                    .padding(.leading, TranscriberTheme.spacing20)
                    .padding(.top, actionBarHeight + barHeight + TranscriberTheme.spacing8)
                    .padding(.bottom, TranscriberTheme.spacing8)
                    .zIndex(TranscriberLayer.raised.zIndex)
            }
        }
        }
    }

    private func activeFailures(snapshot: CalendarDaySnapshot, week: CalendarWeekSnapshot?,
                                month: CalendarMonthSnapshot?) -> [String] {
        switch segment {
        case .day: return snapshot.failures
        case .week: return week?.failures ?? snapshot.failures
        case .month: return month?.failures ?? snapshot.failures
        }
    }

    // MARK: Week and month content

    /// The week beside its pane, or under it in a narrow window. The pane opens over the grid
    /// from a chosen block and closes on its button, on the grid beside it or on Escape.
    /// The day timeline beside its meeting pane, or under it in a narrow window. The pane
    /// stands closed until a meeting is clicked, the cross or Escape closes it, and its
    /// leading edge resizes it at a remembered width.
    private func dayContent(now: Date, snapshot: CalendarDaySnapshot, width: CGFloat) -> some View {
        let covers = CalendarPageLayout.paneCovers(pageWidth: width, factor: TranscriberTheme.zoom.factor)
        let pane = dayMeetingPane(snapshot, now: now)
        let visible = paneOpen && pane != nil
        return HStack(alignment: .top, spacing: 0) {
            dayTimeline(now: now, snapshot: snapshot)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            if visible, !covers, let pane {
                TranscriberDivider(orientation: .vertical)
                panelWithDivider(meeting: pane, pageWidth: width)
            }
        }
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if visible, covers, let pane {
                ZStack(alignment: .trailing) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { closePanel() }
                        .accessibilityHidden(true)
                    panelWithDivider(meeting: pane, pageWidth: width, covers: true)
                }
            }
        }
    }

    /// The week beside its meeting pane, on the same terms as the day.
    private func weekContent(now: Date, week: CalendarWeekSnapshot, width: CGFloat) -> some View {
        let covers = CalendarPageLayout.paneCovers(pageWidth: width, factor: TranscriberTheme.zoom.factor)
        let pane = weekMeetingPane(week, now: now)
        let visible = paneOpen && pane != nil
        return HStack(alignment: .top, spacing: 0) {
            CalendarWeekView(
                snapshot: week, chosenID: chosenID, hoveredBlockID: renderInput?.hoveredBlockID, calendar: calendar,
                onChoose: { block in
                    chosenID = block.id
                    paneOpen = true
                },
                onChooseDay: { chosenDay in chooseWeekDay(chosenDay, week: week) },
                onOpenBlock: { block in openWeekBlock(block, now: now) })
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if visible, !covers, let pane {
                TranscriberDivider(orientation: .vertical)
                panelWithDivider(meeting: pane, pageWidth: width)
            }
        }
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if visible, covers, let pane {
                ZStack(alignment: .trailing) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { closePanel() }
                        .accessibilityHidden(true)
                    panelWithDivider(meeting: pane, pageWidth: width, covers: true)
                }
            }
        }
    }

    /// The month grid beside its meeting pane, on the same terms as the day and the week.
    /// A press on a day chooses the day for the bar and the keys, a press on a meeting line
    /// chooses that meeting for the pane, and the more line, a double press or Return opens
    /// the day.
    private func monthContent(now: Date, month: CalendarMonthSnapshot, width: CGFloat) -> some View {
        let covers = CalendarPageLayout.paneCovers(pageWidth: width, factor: TranscriberTheme.zoom.factor)
        let pane = monthMeetingPane(month, now: now)
        let visible = paneOpen && pane != nil
        return HStack(alignment: .top, spacing: 0) {
            CalendarMonthView(
                snapshot: month, chosenDay: day, calendar: calendar,
                hoveredBlockID: renderInput?.hoveredBlockID,
                forcedHoverMoreDay: renderInput?.hoveredMoreDay,
                onChooseDay: { chosenDay in
                    setDay(chosenDay)
                },
                onOpenDay: { chosenDay in
                    setDay(chosenDay)
                    segment = .day
                },
                onChooseMeeting: { block in
                    chosenID = block.id
                    paneOpen = true
                })
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if visible, !covers, let pane {
                TranscriberDivider(orientation: .vertical)
                panelWithDivider(meeting: pane, pageWidth: width)
            }
        }
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if visible, covers, let pane {
                ZStack(alignment: .trailing) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { closePanel() }
                        .accessibilityHidden(true)
                    panelWithDivider(meeting: pane, pageWidth: width, covers: true)
                }
            }
        }
    }

    /// Closes the meeting pane and clears the choice it showed, so no block stands
    /// selected behind a closed pane.
    private func closePanel() {
        paneOpen = false
        chosenID = nil
    }

    /// The drawn width of the meeting pane at a page width: the stored width inside its
    /// limits, else the fluid side panel width of the page.
    private func panelDrawnWidth(pageWidth: CGFloat) -> CGFloat {
        let factor = TranscriberTheme.zoom.factor
        let fluid = TranscriberFluidLength.sidePanel.points(width: pageWidth, factor: factor)
        guard let chosen = chosenCalendarPanelWidth, factor > 0 else { return fluid }
        return TranscriberPanelWidthLogic.resolved(
            stored: chosen, standard: fluid / factor,
            minimum: CalendarPageMetrics.panelMinimumPoints,
            maximum: CalendarPageMetrics.panelMaximumPoints) * factor
    }

    /// The meeting pane at its drawn width, with its resize edge on its leading side. A
    /// pull previews the pane and the grid beside it, and the release stores the width in
    /// unzoomed points. A covering pane takes the whole page width, so no sliver of grid
    /// stands beside it and closing it brings the same place back.
    private func panelWithDivider(meeting: CalendarMeetingPaneData, pageWidth: CGFloat, covers: Bool = false) -> some View {
        let drawnWidth = covers ? pageWidth : panelDrawnWidth(pageWidth: pageWidth)
        let factor = TranscriberTheme.zoom.factor
        let store = TranscriberPanelWidthStore.live
        return CalendarDetailPaneView(
            meeting: meeting, storedWidth: drawnWidth, calendar: calendar,
            playingMeetingID: player.playingSampleID,
            onClose: { closePanel() },
            onOpenMeeting: { controller.showMeetingDocument(id: $0) },
            onJoin: { event, action in controller.joinCalendarEvent(event, action: action) },
            onAdd: { event in
                controller.createMeetingFromCalendarEvent(event, folderID: nil)
                reloadToken += 1
            },
            onPlay: { pane in playPane(pane) },
            onToggleTask: { toggleTask($0) })
        .overlay(alignment: .leading) {
            TranscriberPanelWidthDivider(
                value: drawnWidth,
                minimum: rem(CalendarPageMetrics.panelMinimumPoints),
                maximum: rem(CalendarPageMetrics.panelMaximumPoints),
                standard: TranscriberFluidLength.sidePanel.points(width: pageWidth, factor: factor),
                side: .trailing,
                label: CalendarCopy.Page.detailPaneWidth,
                onPreview: { drawn in
                    panelWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
                },
                onCommit: { drawn in
                    if factor > 0 { store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.calendarDetail) }
                    panelWidthPreview = nil
                },
                onReset: {
                    store.clear(panel: TranscriberPanelWidthID.calendarDetail)
                    panelWidthPreview = nil
                },
                onFocusChange: { panelResizeFocused = $0 })
            .offset(x: -rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
        }
    }

    /// The block a person chose in the week, and only that block. Without a choice the
    /// pane holds nothing and no block stands selected.
    private func chosenWeekBlock(_ week: CalendarWeekSnapshot) -> CalendarBlockData? {
        guard let chosenID else { return nil }
        return week.allBlocks.first(where: { $0.id == chosenID })
    }

    /// The block a person chose on the day, on the same terms as the week choice.
    private func chosenDayBlock(_ snapshot: CalendarDaySnapshot) -> CalendarBlockData? {
        guard let chosenID else { return nil }
        return snapshot.blocks.first(where: { $0.id == chosenID })
    }

    private func weekMeetingPane(_ week: CalendarWeekSnapshot, now: Date) -> CalendarMeetingPaneData? {
        guard let block = chosenWeekBlock(week) else { return nil }
        return meetingPane(for: block, now: now)
    }

    private func dayMeetingPane(_ snapshot: CalendarDaySnapshot, now: Date) -> CalendarMeetingPaneData? {
        guard let block = chosenDayBlock(snapshot) else { return nil }
        return meetingPane(for: block, now: now)
    }

    /// The block a person chose in the month, and only that block.
    private func monthMeetingPane(_ month: CalendarMonthSnapshot, now: Date) -> CalendarMeetingPaneData? {
        guard let chosenID else { return nil }
        let block = month.allCells.flatMap(\.entries).first { $0.id == chosenID }
        guard let block else { return nil }
        return meetingPane(for: block, now: now)
    }

    /// The pane data of one chosen block, kept until its inputs or its minute change, so
    /// a redraw reads no notes again.
    private func meetingPane(for block: CalendarBlockData, now: Date) -> CalendarMeetingPaneData? {
        if renderInput != nil {
            return CalendarPageModel.meetingPane(for: block, inputs: inputs(now: now), now: now, calendar: calendar)
        }
        let key = "\(cacheKey)|\(inputsVersion[cacheKey] ?? 0)|\(Int(now.timeIntervalSince1970 / 60))|\(block.id)"
        return snapshotCache.weekPane(key: key) {
            CalendarPageModel.meetingPane(for: block, inputs: inputs(now: now), now: now, calendar: calendar)
        }
    }

    /// A press on a week day head chooses the first meeting of that day for the bar and
    /// the keys. The pane stays closed until a meeting itself is clicked.
    private func chooseWeekDay(_ chosenDay: Date, week: CalendarWeekSnapshot) {
        if let block = week.columns.first(where: { calendar.isDate($0.day, inSameDayAs: chosenDay) })?.blocks.first {
            chosenID = block.id
        }
        paneOpen = false
    }

    private func openWeekBlock(_ block: CalendarBlockData, now: Date) {
        if let meetingID = block.meetingID {
            controller.showMeetingDocument(id: meetingID)
            return
        }
        guard let event = block.event else { return }
        switch CalendarPageModel.primary(of: event, inputs: inputs(now: now)) {
        case .join(let action): runEventPrimary(event, primary: .join(action))
        case .addToMeetings: runEventPrimary(event, primary: .addToMeetings)
        case .openMeeting, .none: break
        }
    }

    /// Plays or stops the recording of the pane meeting. The player holds one sound at a time,
    /// so a second press stops it.
    private func playPane(_ pane: CalendarMeetingPaneData) {
        guard let meetingID = pane.meetingID, let path = pane.recordingPath else { return }
        if player.playingSampleID == meetingID {
            player.stop()
            return
        }
        Task { @MainActor in
            _ = await player.play(sampleID: meetingID, recordingURL: URL(fileURLWithPath: path),
                                  start: 0, end: .greatestFiniteMagnitude,
                                  hold: controller.meetingAudioHold(for: meetingID))
        }
    }

    // MARK: Action bar

    /// The shared bar of the list pages, as Templates, Dictations, Insights and Meetings draw
    /// it: the page name, its own actions, Ask and Actions. Previous or next day names the arrow keys,
    /// the main action opens the chosen meeting on a past day and joins the next one otherwise,
    /// and Back to today stands beside it away from today. The panel behind Actions holds the
    /// same day actions by name, so Command K has a place a person can see and reach.
    private func actionBar(now: Date, snapshot: CalendarDaySnapshot, week: CalendarWeekSnapshot?,
                           month: CalendarMonthSnapshot?) -> some View {
        let hintLabel: String
        let onHint: () -> Void
        let awayFromToday: Bool
        let primaryLabel: String?
        let primaryShortcut: TranscriberShortcut?
        let onPrimary: () -> Void
        switch segment {
        case .week, .month:
            hintLabel = segment == .week ? CalendarCopy.Page.moveByWeek : CalendarCopy.Page.moveByDay
            onHint = segment == .week ? { movePeriod(by: 1) } : { moveDay(by: 1) }
            if segment == .week, let week {
                awayFromToday = !week.columns.contains(where: { $0.day == week.today })
                // The bar joins the next meeting to come until a meeting is chosen, and
                // then acts on the choice, so Join only stands in the bar with no pane open.
                let barBlock = chosenWeekBlock(week)
                    ?? week.nextJoinID.flatMap { id in week.allBlocks.first(where: { $0.id == id }) }
                if let block = barBlock {
                    if block.kind == .upcoming {
                        primaryLabel = block.event.flatMap {
                            CalendarPageModel.primary(of: $0, inputs: inputs(now: now)).label
                        }
                        primaryShortcut = MeetingsBottomEdge.todayShortcut
                        onPrimary = { openWeekBlock(block, now: now) }
                    } else {
                        primaryLabel = CalendarCopy.Page.openMeeting
                        primaryShortcut = .returnKey
                        onPrimary = { openChosen() }
                    }
                } else {
                    primaryLabel = nil
                    primaryShortcut = nil
                    onPrimary = {}
                }
            } else if let month {
                awayFromToday = month.monthStart != TranscriberCalendarLogic.startOfMonth(now, calendar: calendar)
                let pane = CalendarPageModel.dayPane(day: day, now: now, inputs: inputs(now: now), daySnapshot: snapshot, calendar: calendar)
                primaryLabel = pane.nextEvent != nil ? pane.nextPrimary.label : nil
                primaryShortcut = primaryLabel != nil ? MeetingsBottomEdge.todayShortcut : nil
                onPrimary = { joinNext() }
            } else {
                awayFromToday = false
                primaryLabel = nil
                primaryShortcut = nil
                onPrimary = {}
            }
        case .day:
            let past = snapshot.relation == .past
            let nextBlock = snapshot.nextJoinID.flatMap { id in snapshot.blocks.first(where: { $0.id == id }) }
            let nextLabel = nextBlock?.event.flatMap {
                CalendarPageModel.primary(of: $0, inputs: inputs(now: now)).label
            }
            hintLabel = CalendarCopy.Page.moveByDay
            onHint = { moveDay(by: 1) }
            awayFromToday = snapshot.relation != .today
            primaryLabel = past
                ? (chosenOpenable(snapshot) ? CalendarCopy.Page.openMeeting : nil)
                : nextLabel
            primaryShortcut = past ? .returnKey : MeetingsBottomEdge.todayShortcut
            onPrimary = { if past { openChosen() } else { joinNext() } }
        }
        return TranscriberActionBar(
            title: CalendarCopy.Shared.calendar,
            titleSymbol: DashboardTab.calendar.barSymbol,
            toast: toast,
            toastActionLabel: failedTick == nil ? nil : MeetingCopy.Shared.tryAgain,
            onToastAction: { if let failedTick { toggleTask(failedTick) } },
            toastWarns: failedTick != nil,
            hintLabel: hintLabel,
            hintShortcut: TranscriberShortcut("←→"),
            onHint: onHint,
            secondaryLabel: awayFromToday ? CalendarCopy.Page.backToToday : nil,
            secondaryShortcut: awayFromToday ? TranscriberShortcut("t", []) : nil,
            onSecondary: { goToday(now: now) },
            primaryLabel: primaryLabel,
            onPrimary: onPrimary,
            primaryShortcut: primaryShortcut,
            onAsk: { controller.showMeetingChatWindow() },
            onActions: { togglePanel() })
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { actionBarHeight = $0 }
    }

    private func togglePanel() {
        if panel.isOpen {
            panel.close()
        } else {
            pickerOpen = false
            panel.open()
        }
    }

    private func handlePanelKey(_ command: TranscriberListCommand, root: [TranscriberActionSection]) -> Bool {
        switch panel.handle(command, root: root) {
        case .ignored: return false
        case .used: return true
        case .run(let action): action.perform(); return true
        case .alternate(let alternate): alternate.perform(); return true
        }
    }

    private func runPanelAction(_ action: TranscriberAction) {
        guard let action = panel.run(action) else { return }
        action.perform()
    }

    private func panelOverlay(root: [TranscriberActionSection]) -> some View {
        ZStack(alignment: TranscriberActionBarPlacement.header.panelAlignment) {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture { panel.close() }
                .accessibilityHidden(true)
            TranscriberActionPanel(
                pageTitle: panel.pageTitle,
                sections: panel.visibleSections(root: root),
                selectedID: panel.selectedID(root: root),
                query: $panel.query,
                onBack: { panel.back() },
                listedSections: panel.currentSections(root: root),
                onRun: runPanelAction
            )
            .transcriberActionPanelInset()
        }
    }

    private func actionSections(now: Date, snapshot: CalendarDaySnapshot, week: CalendarWeekSnapshot?,
                                month: CalendarMonthSnapshot?) -> [TranscriberActionSection] {
        let nextBlock = snapshot.nextJoinID.flatMap { id in snapshot.blocks.first(where: { $0.id == id }) }
        let joinTitle = nextBlock?.event.flatMap {
            CalendarPageModel.primary(of: $0, inputs: inputs(now: now)).label
        } ?? CalendarCopy.Page.joinNextMeeting
        var calendarActions: [TranscriberAction] = [
            MeetingsActivityActions.ask(scope: .meetings) { controller.showMeetingChatWindow() },
        ]
        switch segment {
        case .day:
            calendarActions += [
                TranscriberAction(id: "previous-day", title: CalendarCopy.Page.previousDay, symbol: "chevron.left",
                                  shortcut: .leftArrow) { moveDay(by: -1) },
                TranscriberAction(id: "next-day", title: CalendarCopy.Page.nextDay, symbol: "chevron.right",
                                  shortcut: .rightArrow) { moveDay(by: 1) },
                TranscriberAction(id: "choose-day", title: CalendarCopy.Page.chooseADay, symbol: "calendar") { openPicker() },
                TranscriberAction(id: "back-to-today", title: CalendarCopy.Page.backToToday, symbol: "arrow.uturn.backward",
                                  shortcut: TranscriberShortcut("t", []),
                                  isEnabled: !snapshot.isToday) { goToday(now: now) },
                TranscriberAction(id: "join-next", title: joinTitle, symbol: "mic.fill",
                                  shortcut: MeetingsBottomEdge.todayShortcut,
                                  isEnabled: snapshot.nextJoinID != nil) { joinNext() },
                TranscriberAction(id: "open-chosen", title: CalendarCopy.Page.openChosenMeeting, symbol: "arrow.up.right.square",
                                  shortcut: .returnKey,
                                  isEnabled: chosenOpenable(snapshot)) { openChosen() },
            ]
        case .week:
            let weekAway = week.map { snapshot in !snapshot.columns.contains(where: { $0.day == snapshot.today }) } ?? false
            let weekJoin = week?.nextJoinID != nil
            var weekJoinTitle = CalendarCopy.Page.joinNextMeeting
            if let week, let nextID = week.nextJoinID,
               let nextBlock = week.allBlocks.first(where: { $0.id == nextID }),
               let nextEvent = nextBlock.event {
                weekJoinTitle = CalendarPageModel.primary(
                    of: nextEvent, inputs: inputs(now: now)).label ?? weekJoinTitle
            }
            calendarActions += [
                TranscriberAction(id: "previous-week", title: CalendarCopy.Page.previousWeek, symbol: "chevron.left",
                                  shortcut: .leftArrow) { movePeriod(by: -1) },
                TranscriberAction(id: "next-week", title: CalendarCopy.Page.nextWeek, symbol: "chevron.right",
                                  shortcut: .rightArrow) { movePeriod(by: 1) },
                TranscriberAction(id: "choose-day", title: CalendarCopy.Page.chooseADay, symbol: "calendar") { openPicker() },
                TranscriberAction(id: "back-to-today", title: CalendarCopy.Page.backToToday, symbol: "arrow.uturn.backward",
                                  shortcut: TranscriberShortcut("t", []),
                                  isEnabled: weekAway) { goToday(now: now) },
                TranscriberAction(id: "join-next", title: weekJoinTitle, symbol: "mic.fill",
                                  shortcut: MeetingsBottomEdge.todayShortcut,
                                  isEnabled: weekJoin) { joinNext() },
                TranscriberAction(id: "open-chosen", title: CalendarCopy.Page.openChosenMeeting, symbol: "arrow.up.right.square",
                                  shortcut: .returnKey,
                                  isEnabled: week.flatMap { chosenWeekBlock($0) } != nil) { openChosen() },
            ]
        case .month:
            let monthAway = month.map { $0.monthStart != TranscriberCalendarLogic.startOfMonth(now, calendar: calendar) } ?? false
            let pane = CalendarPageModel.dayPane(day: day, now: now, inputs: inputs(now: now), daySnapshot: snapshot, calendar: calendar)
            let monthJoin = pane.nextEvent != nil ? (pane.nextPrimary.label ?? CalendarCopy.Page.joinNextMeeting) : CalendarCopy.Page.joinNextMeeting
            calendarActions += [
                TranscriberAction(id: "previous-month", title: CalendarCopy.Page.previousMonth, symbol: "chevron.left") { movePeriod(by: -1) },
                TranscriberAction(id: "next-month", title: CalendarCopy.Page.nextMonth, symbol: "chevron.right") { movePeriod(by: 1) },
                TranscriberAction(id: "choose-day", title: CalendarCopy.Page.chooseADay, symbol: "calendar") { openPicker() },
                TranscriberAction(id: "back-to-today", title: CalendarCopy.Page.backToToday, symbol: "arrow.uturn.backward",
                                  shortcut: TranscriberShortcut("t", []),
                                  isEnabled: monthAway) { goToday(now: now) },
                TranscriberAction(id: "open-day", title: CalendarCopy.Page.openDay, symbol: "arrow.up.right.square",
                                  shortcut: .returnKey) { segment = .day },
                TranscriberAction(id: "join-next", title: monthJoin, symbol: "mic.fill",
                                  shortcut: MeetingsBottomEdge.todayShortcut,
                                  isEnabled: pane.nextEvent != nil) { joinNext() },
            ]
        }
        var sections = [TranscriberActionSection(id: "calendar", title: CalendarCopy.Shared.calendar, actions: calendarActions)]
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return sections
    }

    /// Whether a chosen day block can open, by its meeting or its event. Without a
    /// choice nothing stands openable.
    private func chosenOpenable(_ snapshot: CalendarDaySnapshot) -> Bool {
        guard let block = chosenDayBlock(snapshot) else { return false }
        return block.meetingID != nil || block.event != nil
    }

    private func pageBar(now: Date, snapshot: CalendarDaySnapshot, week: CalendarWeekSnapshot?,
                         month: CalendarMonthSnapshot?) -> some View {
        let title = segment == .day
            ? day.formatted(.dateTime.weekday(.wide).day().month(.wide))
            : day.formatted(.dateTime.month(.wide).year())
        let facts = segment == .day ? snapshot.factsLine : (week?.factsLine ?? month?.factsLine ?? "")
        let isTodayAnchor = segment == .day
            ? snapshot.isToday
            : segment == .week
                ? (week?.columns.contains(where: { $0.day == week?.today }) ?? false)
                : (month?.monthStart == TranscriberCalendarLogic.startOfMonth(now, calendar: calendar))
        let previousLabel = segment == .day ? CalendarCopy.Page.previousDay : segment == .week ? CalendarCopy.Page.previousWeek : CalendarCopy.Page.previousMonth
        let nextLabel = segment == .day ? CalendarCopy.Page.nextDay : segment == .week ? CalendarCopy.Page.nextWeek : CalendarCopy.Page.nextMonth
        return TranscriberPageBar(measureTitle: title) {
            VStack(alignment: .leading, spacing: 0) {
                Button { openPicker() } label: {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        Text(title)
                            .font(TranscriberTheme.title2Semibold())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .transcriberCut(title)
                        TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                            .foregroundStyle(TranscriberTheme.textRow)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet, compresses: false))
                .transcriberHelp(CalendarCopy.Page.chooseADay)
                .accessibilityLabel(CalendarCopy.Page.dayPickerLabel(title: title, facts: facts))
                if !facts.isEmpty {
                    ViewThatFits(in: .horizontal) {
                        Text(facts)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .transcriberCut(facts)
                            .padding(.top, TranscriberTheme.spacing2)
                        Color.clear.frame(width: 0, height: 0)
                    }
                }
            }
        } controls: {
            arrowButton(.caretLeft, label: previousLabel) {
                if segment == .day { moveDay(by: -1) } else { movePeriod(by: -1) }
            }
            Button { goToday(now: now) } label: {
                HStack(spacing: TranscriberTheme.spacing6) {
                    Text(CalendarCopy.Shared.today)
                    TranscriberShortcutHint(shortcut: TranscriberShortcut("t", []))
                }
                .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
                // A narrow window shortens the title beside it and never breaks this word.
                .fixedSize()
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .disabled(isTodayAnchor)
            .transcriberHelp(CalendarCopy.Page.backToTodayHelp)
            .accessibilityLabel(CalendarCopy.Page.backToToday)
            arrowButton(.caretRight, label: nextLabel) {
                if segment == .day { moveDay(by: 1) } else { movePeriod(by: 1) }
            }
            TranscriberSegmentedControl(
                options: CalendarPageSegment.allCases,
                selection: Binding(get: { segment }, set: { newValue in
                    segment = newValue
                    closePanel()
                }),
                accessibilityLabel: CalendarCopy.Page.view,
                size: .control(.regular),
                title: { $0.title },
                shortcut: { TranscriberShortcut($0.key, []) }
            )
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { barHeight = $0 }
    }

    private func arrowButton(_ icon: TranscriberPhosphorName, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            TranscriberIcon(icon, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                .frame(width: rem(TranscriberBrowserMetrics.control), height: rem(TranscriberBrowserMetrics.control))
                .contentShape(Rectangle())
        }
        .transcriberIconButton(help: label, size: .regular)
        .accessibilityLabel(label)
    }

    @ViewBuilder
    private func notices(failures: [String]) -> some View {
        let accessNotice = renderInput?.accessNotice ?? appState.calendarAccessNotice
        if let accessNotice {
            TranscriberNotice(presentation: .bar, message: accessNotice.message, symbol: "calendar",
                              actionTitle: accessNotice.action, action: { Task { await controller.grantCalendarAccess() } },
                              dismissHelp: CalendarCopy.Page.hideCalendarAccessHelp,
                              onDismiss: { controller.updateConfig { $0.showCalendarAccessRow = false } })
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, TranscriberTheme.spacing20)
                .padding(.top, TranscriberTheme.spacing8)
        }
        if let failure = failures.first {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Text(CalendarCopy.Page.failureLine(failure))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .transcriberCut(CalendarCopy.Page.failureLine(failure))
            }
            .transcriberHelp(failure)
            .padding(.horizontal, TranscriberTheme.spacing20)
            .padding(.top, TranscriberTheme.spacing8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(CalendarCopy.Page.failureLine(failure))
        }
    }

    // MARK: Hours

    private func windowStart(_ snapshot: CalendarDaySnapshot) -> Date {
        calendar.date(bySettingHour: snapshot.firstHour, minute: 0, second: 0, of: snapshot.day) ?? snapshot.day
    }

    /// The y of one moment in the column. The first hour line stands the edge inset below the
    /// top, so its label and line, a block at that hour and the present line of that moment
    /// all share this one y.
    private func yPosition(of date: Date, snapshot: CalendarDaySnapshot, hourHeightPoints: Double) -> CGFloat {
        let offset = date.timeIntervalSince(windowStart(snapshot))
        return rem(CalendarPageMetrics.hourEdgeInset
            + CGFloat(max(0, offset / CalendarPageMetrics.secondsPerHour) * hourHeightPoints))
    }

    /// Brings the present time into view when the column stands taller than its window. The
    /// key changes with the day and its hour window, so a later widening of the window brings
    /// it back into view, while a scroll a person made stands until the day changes.
    private func revealNow(_ reader: ScrollViewProxy, snapshot: CalendarDaySnapshot) {
        guard snapshot.isToday else { return }
        let key = "\(snapshot.day.timeIntervalSince1970)-\(snapshot.firstHour)-\(snapshot.lastHour)"
        guard revealedNowKey != key else { return }
        revealedNowKey = key
        reader.scrollTo(CalendarPageMetrics.nowAnchorID, anchor: .center)
    }

    /// The short label of a day block join button, beside the full label its action answers to.
    /// A join reads Join on the block in every default, and the full words stand in the bar.
    private func dayBlockJoinLabel(_ primary: CalendarCardPrimary) -> String? {
        switch primary {
        case .join:
            return "Join"
        case .addToMeetings, .openMeeting:
            return primary.label
        case .none:
            return nil
        }
    }

    /// The time range words of one day block, with the present moment marked while it stands.
    private func dayBlockTimeRange(_ block: CalendarBlockData, now: Date) -> String {
        let start = CalendarPageModel.clockLabel(block.start, calendar: calendar)
        let end = CalendarPageModel.clockLabel(block.end, calendar: calendar)
        let live = block.kind == .live || CalendarBlockPalette.hasStarted(block, at: now)
        return live ? "Now · \(start) to \(end)" : "\(start) to \(end)"
    }

    /// The start words of one day block, Now while the meeting stands at this moment.
    private func dayBlockStart(_ block: CalendarBlockData, now: Date) -> String {
        let live = block.kind == .live || CalendarBlockPalette.hasStarted(block, at: now)
        return live ? "Now" : CalendarPageModel.clockLabel(block.start, calendar: calendar)
    }

    /// The day timeline: the hours fill the height the window leaves, below the least hour
    /// height the column scrolls, and every meeting stands as a full-width block at its
    /// time. Overlapping meetings share the width in side-by-side columns, and a block
    /// stops before the next block in its lane, so close meetings never cover each other.
    private func dayTimeline(now: Date, snapshot: CalendarDaySnapshot) -> some View {
        GeometryReader { proxy in
            let factor = TranscriberTheme.zoom.factor
            let span = max(1, snapshot.lastHour - snapshot.firstHour)
            let hourHeightPoints = Double(CalendarPageLayout.hourHeight(
                availableHeight: proxy.size.height, spanHours: span, factor: factor))
            let totalHeight = rem(CGFloat(span) * CGFloat(hourHeightPoints)
                                  + CalendarPageMetrics.hourEdgeInset * 2)
            let gutter = rem(CalendarPageMetrics.gutter)
            let trailing = TranscriberTheme.spacing20
            let blockArea = max(proxy.size.width - gutter - trailing, 0)
            let spanPoints = CGFloat(span) * CGFloat(hourHeightPoints)
            let revealKey = "\(snapshot.day.timeIntervalSince1970)-\(snapshot.firstHour)-\(snapshot.lastHour)"
            let nowStart = windowStart(snapshot)
            let nowEnd = calendar.date(byAdding: .hour, value: span, to: nowStart) ?? nowStart
            let nowInWindow = snapshot.isToday && now >= nowStart && now < nowEnd
            let nowCentrePoints = Double(CalendarPageMetrics.hourEdgeInset)
                + max(0, now.timeIntervalSince(nowStart) / CalendarPageMetrics.secondsPerHour) * hourHeightPoints
            let content = ZStack(alignment: .topLeading) {
                ForEach(Array((snapshot.firstHour...snapshot.lastHour).enumerated()), id: \.offset) { index, hour in
                    let y = rem(CalendarPageMetrics.hourEdgeInset + CGFloat(index) * CGFloat(hourHeightPoints))
                    Group {
                        // The present time chip stands in the gutter, so the hour label
                        // under it gives way instead of standing covered.
                        if !(nowInWindow && CalendarPageLayout.hourLabelCoveredByNow(
                            hourCentrePoints: Double(CalendarPageMetrics.hourEdgeInset) + Double(index) * hourHeightPoints,
                            nowCentrePoints: nowCentrePoints, factor: factor)) {
                            Text(CalendarCopy.Shared.hourLabel(hour))
                                .font(TranscriberTheme.metadata())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .frame(width: gutter - TranscriberTheme.spacing8,
                                       height: rem(CalendarPageMetrics.hourLabelHeight), alignment: .trailing)
                        }
                        Rectangle()
                            .fill(TranscriberTheme.listHairline)
                            .frame(height: TranscriberTheme.hairline)
                            .padding(.leading, gutter - TranscriberTheme.spacing4)
                            .padding(.trailing, trailing)
                            .offset(y: rem(CalendarPageMetrics.hourLabelHeight / 2))
                            .accessibilityHidden(true)
                    }
                    .offset(y: y - rem(CalendarPageMetrics.hourLabelHeight / 2))
                }
                // Every block of the day shares one time column width and one trailing action
                // slot, so titles and second columns start on one edge in every row.
                let dayTimeColumnWidth = snapshot.blocks.map {
                    TranscriberEventCardLineLayout.textWidth(
                        dayBlockTimeRange($0, now: now), size: TranscriberStep.text11, weight: .medium)
                }.max() ?? 0
                let dayActionReserveWidth = snapshot.blocks.compactMap { block -> CGFloat? in
                    guard block.kind == .upcoming, let event = block.event else { return nil }
                    let primary = CalendarPageModel.primary(of: event, inputs: inputs(now: now))
                    guard let label = dayBlockJoinLabel(primary) else { return nil }
                    return TranscriberEventCardLineLayout.actionWidth(label: label, showsGlyph: true)
                        + TranscriberStep.space12
                }.max() ?? 0
                ForEach(snapshot.blocks) { block in
                    let elapsedPoints = CGFloat(max(0, block.start.timeIntervalSince(nowStart)
                        / CalendarPageMetrics.secondsPerHour) * hourHeightPoints)
                    let nextStartPoints = snapshot.blocks
                        .filter { $0.column == block.column && $0.start > block.start }
                        .map { $0.start.timeIntervalSince(block.start) / CalendarPageMetrics.secondsPerHour * hourHeightPoints }
                        .min()
                    let heightPoints = CalendarPageLayout.blockHeight(
                        durationSeconds: max(block.duration, 0), hourHeightPoints: hourHeightPoints,
                        nextStartPoints: nextStartPoints,
                        remainingPoints: Double(max(spanPoints - elapsedPoints, 0)))
                    let columns = CGFloat(max(block.columns, 1))
                    let columnWidth = blockArea / columns
                    let blockFrameWidth = block.columns > 1 ? columnWidth - TranscriberTheme.spacing4 : blockArea
                    let primary = block.event.flatMap { CalendarPageModel.primary(of: $0, inputs: inputs(now: now)) }
                    let showsJoin = block.kind == .upcoming && block.event != nil && primary?.label != nil
                    let displayLabel = primary.flatMap { dayBlockJoinLabel($0) }
                    let joinAction = showsJoin ? displayLabel.map { label in
                        TranscriberEventCardAction(label: label, symbol: primary?.glyph, help: primary?.label) {
                            joinDayBlock(block, now: now)
                        }
                    } : nil
                    let palette = CalendarBlockPalette.resolve(
                        kind: block.kind, started: CalendarBlockPalette.hasStarted(block, at: now),
                        folderColour: block.folderColour, chosen: false, hovered: false)
                    let level = CalendarPageLayout.dayTextLevel(heightPoints: heightPoints, factor: factor)
                    TranscriberEventCard(
                        title: block.title,
                        isSelected: chosenID == block.id,
                        action: joinAction,
                        form: .grid,
                        arrangement: .split,
                        lineColor: palette.line,
                        timeRangeText: dayBlockTimeRange(block, now: now),
                        startText: dayBlockStart(block, now: now),
                        availableWidth: blockFrameWidth / max(factor, 0.01),
                        textLevel: level == .short ? .short : level == .medium ? .medium : .tall,
                        titleLines: 1,
                        peopleNames: CalendarPageModel.firstNames(block.attendees),
                        folderText: block.folderName,
                        secondaryLabel: block.kind == .upcoming ? CalendarCopy.DetailPane.lastTime : nil,
                        secondaryText: block.summaryLine,
                        taskText: block.openTaskCount > 0 ? CalendarCopy.Page.openTasks(block.openTaskCount) : nil,
                        timeColumnWidth: dayTimeColumnWidth,
                        actionReserveWidth: dayActionReserveWidth,
                        titleInk: palette.titleInk,
                        timeInk: palette.timeInk,
                        helpText: block.folderName.map { "\(block.title), \($0)" } ?? block.title,
                        forceHover: renderInput?.hoveredBlockID == block.id,
                        accessibilityLabel: CalendarCopy.Shared.blockLabel(
                            title: block.title,
                            start: CalendarPageModel.clockLabel(block.start, calendar: calendar),
                            end: CalendarPageModel.clockLabel(block.end, calendar: calendar),
                            kind: block.kind.accessibleLabel,
                            trailing: block.trailing,
                            folder: block.folderName),
                        onSelect: {
                            chosenID = block.id
                            paneOpen = true
                        },
                        onActivate: { openDayBlock(block, now: now) },
                        onAccessibilityActivate: {
                            chosenID = block.id
                            paneOpen = true
                        })
                        .frame(width: blockFrameWidth, height: rem(CGFloat(heightPoints)))
                        .offset(x: gutter + columnWidth * CGFloat(block.column)
                                    + (block.columns > 1 ? TranscriberTheme.spacing2 : 0),
                                y: yPosition(of: block.start, snapshot: snapshot, hourHeightPoints: hourHeightPoints) + rem(1))
                }
                if nowInWindow {
                    let y = yPosition(of: now, snapshot: snapshot, hourHeightPoints: hourHeightPoints)
                    HStack(spacing: 0) {
                        Text(CalendarPageModel.clockLabel(now, calendar: calendar))
                            .font(TranscriberTheme.sectionHeading())
                            .foregroundStyle(TranscriberTheme.onRecordingFill)
                            .frame(width: rem(CalendarPageMetrics.nowChipWidth), height: rem(CalendarPageMetrics.nowChipHeight))
                            .background(TranscriberTheme.recording, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                        Rectangle()
                            .fill(TranscriberTheme.recording)
                            .frame(height: rem(CalendarPageMetrics.nowLineHeight))
                    }
                    .frame(width: max(proxy.size.width - trailing - (gutter - rem(CalendarPageMetrics.nowChipWidth)), 0))
                    .offset(x: gutter - rem(CalendarPageMetrics.nowChipWidth),
                            y: y - rem(CalendarPageMetrics.nowChipRaise))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    ScrollPlaceAnchor(id: CalendarPageMetrics.nowAnchorID, axis: .vertical, place: y)
                }
                if snapshot.blocks.isEmpty {
                    Text(dayStatusLine(snapshot: snapshot))
                        .font(TranscriberTheme.body())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(maxWidth: .infinity)
                        .padding(.top, rem(CalendarPageMetrics.emptyLineTop))
                        .offset(x: gutter / 2)
                        .accessibilityAddTraits(.isHeader)
                }
            }
                .frame(width: proxy.size.width, height: totalHeight, alignment: .topLeading)
            ScrollViewReader { reader in
                ScrollView(.vertical) { content }
                    .scrollBounceBehavior(.basedOnSize)
                    .onAppear { revealNow(reader, snapshot: snapshot) }
                    .onChange(of: revealKey) { _, _ in revealNow(reader, snapshot: snapshot) }
            }
        }
    }

    /// The empty claim stands only once the recorded meetings and the events of the
    /// shown range have both been read. Until then the column says it is loading.
    private func dayStatusLine(snapshot: CalendarDaySnapshot) -> String {
        if renderInput == nil, !loadState.allowsEmptyDay(key: cacheKey) {
            return CalendarCopy.Page.loading
        }
        return emptyDayLine(snapshot: snapshot)
    }

    private func emptyDayLine(snapshot: CalendarDaySnapshot) -> String {
        let readable = renderInput.map { $0.accessNotice == nil } ?? (appState.calendarAccess?.readable ?? true)
        return readable ? CalendarCopy.Shared.nothingOnThisDay : CalendarCopy.Page.nothingRecordedOnThisDay
    }

    /// Runs the join or the add of one coming day block.
    private func joinDayBlock(_ block: CalendarBlockData, now: Date) {
        guard let event = block.event else { return }
        switch CalendarPageModel.primary(of: event, inputs: inputs(now: now)) {
        case .join(let action): runEventPrimary(event, primary: .join(action))
        case .addToMeetings: runEventPrimary(event, primary: .addToMeetings)
        case .openMeeting, .none: break
        }
    }

    /// Opens one day block: its meeting when it holds one, else the join or the add of
    /// its event.
    private func openDayBlock(_ block: CalendarBlockData, now: Date) {
        if let meetingID = block.meetingID {
            controller.showMeetingDocument(id: meetingID)
            return
        }
        guard let event = block.event else { return }
        switch CalendarPageModel.primary(of: event, inputs: inputs(now: now)) {
        case .join(let action): runEventPrimary(event, primary: .join(action))
        case .addToMeetings: runEventPrimary(event, primary: .addToMeetings)
        case .openMeeting, .none: break
        }
    }

    // MARK: Picker

    private func picker(now: Date, snapshot: CalendarDaySnapshot) -> some View {
        let dots = monthDots(now: now)
        return TranscriberMonthPickerView(
            month: $pickerMonth,
            selected: day,
            focusDay: pickerFocus,
            today: calendar.startOfDay(for: now),
            recordedDays: dots.recorded,
            upcomingDays: dots.upcoming,
            calendar: calendar,
            onPick: { date in
                pickerOpen = false
                setDay(date)
            },
            onToday: {
                pickerOpen = false
                goToday(now: now)
            })
        .task(id: monthDotsKey(for: pickerMonth)) { await loadMonthDots(now: now) }
    }

    private func monthDotsKey(for month: Date) -> CalendarMonthDotsCache.Key {
        CalendarMonthDotsCache.Key(
            month: TranscriberCalendarLogic.startOfMonth(month, calendar: calendar),
            revision: reloadToken,
            disabledCalendarIDs: Set(appState.config.disabledCalendarIDs))
    }

    private func monthDots(now: Date) -> CalendarMonthDots {
        if let renderInput {
            return CalendarMonthDots.make(
                recorded: renderInput.monthRecorded, events: renderInput.monthEvents, calendar: calendar)
        }
        return monthDotsCache.dots(for: monthDotsKey(for: pickerMonth))
            ?? CalendarMonthDots(recorded: [], upcoming: [])
    }

    private func openPicker() {
        panel.close()
        pickerMonth = TranscriberCalendarLogic.startOfMonth(day, calendar: calendar)
        pickerFocus = day
        pickerOpen = true
    }

    // MARK: Actions

    private func perform(_ action: CalendarPageKeyAction) {
        switch action {
        case .previousDay: moveDay(by: -1)
        case .nextDay: moveDay(by: 1)
        case .goToday: goToday(now: Date())
        case .joinNext: joinNext()
        case .openChosen: openChosen()
        case .toggleActions: togglePanel()
        case .ask: controller.showMeetingChatWindow()
        case .closePicker: pickerOpen = false
        case .commitPicker:
            pickerOpen = false
            setDay(pickerFocus)
        case .movePicker(let days):
            guard let moved = calendar.date(byAdding: .day, value: days, to: pickerFocus) else { return }
            pickerFocus = calendar.startOfDay(for: moved)
            pickerMonth = TranscriberCalendarLogic.startOfMonth(pickerFocus, calendar: calendar)
        case .previousPeriod: movePeriod(by: -1)
        case .nextPeriod: movePeriod(by: 1)
        case .moveChoice(let days): moveDay(by: days)
        case .moveBlock(let forward): moveWeekChoice(forward: forward)
        case .setSegment(let newSegment):
            segment = newSegment
            closePanel()
        case .closePane: closePanel()
        case .openDay: segment = .day
        }
    }

    private func setDay(_ date: Date) {
        appState.calendarPageDay = calendar.startOfDay(for: date)
    }

    private func moveDay(by days: Int) {
        guard let moved = calendar.date(byAdding: .day, value: days, to: day) else { return }
        setDay(moved)
    }

    /// Moves the shown span by one week or one month, keeping the day of the month where the
    /// shorter month holds it.
    private func movePeriod(by periods: Int) {
        switch segment {
        case .day:
            moveDay(by: periods)
        case .week:
            moveDay(by: 7 * periods)
        case .month:
            guard let moved = calendar.date(byAdding: .month, value: periods, to: day) else { return }
            setDay(moved)
        }
    }

    /// Walks the chosen block of the week to the meeting before or after it, clamped at the
    /// ends of the week. The walk opens the pane on the new choice, and without a choice
    /// it starts at the first meeting going forward and the last going backward.
    private func moveWeekChoice(forward: Bool) {
        let week = weekSnapshot(now: Date())
        let blocks = week.allBlocks
        guard !blocks.isEmpty else { return }
        let walked: Int
        if let chosen = chosenWeekBlock(week), let index = blocks.firstIndex(where: { $0.id == chosen.id }) {
            walked = index + (forward ? 1 : -1)
        } else {
            walked = forward ? 0 : blocks.count - 1
        }
        let target = min(max(walked, 0), blocks.count - 1)
        chosenID = blocks[target].id
        paneOpen = true
    }

    private func goToday(now: Date) {
        setDay(now)
    }

    private func currentSnapshot() -> CalendarDaySnapshot {
        snapshot(now: renderNow ?? renderInput?.now ?? Date())
    }

    private func joinNext() {
        switch segment {
        case .week:
            let now = Date()
            let week = weekSnapshot(now: now)
            guard let nextID = week.nextJoinID,
                  let block = week.allBlocks.first(where: { $0.id == nextID }) else { return }
            openWeekBlock(block, now: now)
            return
        case .month:
            let now = Date()
            let pane = CalendarPageModel.dayPane(day: day, now: now, inputs: inputs(now: now), daySnapshot: snapshot(now: now), calendar: calendar)
            guard let event = pane.nextEvent else { return }
            switch pane.nextPrimary {
            case .join(let action): runEventPrimary(event, primary: .join(action))
            case .addToMeetings: runEventPrimary(event, primary: .addToMeetings)
            case .openMeeting, .none: break
            }
            return
        case .day:
            break
        }
        let snapshot = currentSnapshot()
        guard let nextID = snapshot.nextJoinID,
              let block = snapshot.blocks.first(where: { $0.id == nextID }) else { return }
        joinDayBlock(block, now: Date())
    }

    /// Opens the chosen block, or the next meeting to come when nothing is chosen. In the
    /// month Return opens the chosen day.
    private func openChosen() {
        if segment == .week {
            let now = renderNow ?? renderInput?.now ?? Date()
            let week = weekSnapshot(now: now)
            let block = chosenWeekBlock(week)
                ?? week.nextJoinID.flatMap { id in week.allBlocks.first(where: { $0.id == id }) }
            if let block { openWeekBlock(block, now: now) }
            return
        }
        if segment == .month {
            segment = .day
            return
        }
        let now = renderNow ?? renderInput?.now ?? Date()
        let snapshot = currentSnapshot()
        if let block = chosenDayBlock(snapshot) {
            openDayBlock(block, now: now)
            return
        }
        if let nextID = snapshot.nextJoinID,
           let block = snapshot.blocks.first(where: { $0.id == nextID }) {
            openDayBlock(block, now: now)
        }
    }

    private func runEventPrimary(_ event: UnifiedCalendarEvent, primary: TodayEventPrimary) {
        switch primary {
        case .join(let action):
            controller.joinCalendarEvent(event, action: action)
        case .addToMeetings:
            controller.createMeetingFromCalendarEvent(event, folderID: nil)
            reloadToken += 1
        }
    }

    private func toggleTask(_ task: CalendarTaskLine) {
        toast = nil
        failedTick = nil
        Task { @MainActor in
            if let words = await controller.toggleCalendarTask(task) {
                showToast(words, retrying: task)
            }
            // Also after a failure, so the list shows the notes as they are now.
            reloadToken += 1
        }
    }

    /// A toast that offers another try stays longer, so there is time to reach for it.
    private func showToast(_ text: String, retrying task: CalendarTaskLine? = nil) {
        toast = text
        failedTick = task
        toastGeneration &+= 1
        let generation = toastGeneration
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(task == nil ? 3 : FilingNotice.successSeconds))
            if toastGeneration == generation {
                toast = nil
                failedTick = nil
            }
        }
    }

    // MARK: Loading

    /// Waits for the next whole minute so the now line and the facts follow the clock. A
    /// fixture render pins its moment and never waits.
    private func tickMinute() async {
        guard renderNow == nil, renderInput == nil else { return }
        let seconds = calendar.component(.second, from: Date())
        try? await Task.sleep(for: .seconds(max(1, 60 - seconds)))
        guard !Task.isCancelled else { return }
        nowTick += 1
    }

    /// Reads the shown range once for its segment. The recorded meetings are read first
    /// and stand at once, beside the events a reload already holds. The account events
    /// follow beside them, and the series meetings they name join last. The store work
    /// and the recording check run off the main thread, so a month of meetings never
    /// stalls the page that draws it. A reload keeps the last content on screen until
    /// its replacement lands, so a tick or an add never blanks the day.
    private func loadRangeData() async {
        guard renderInput == nil else { return }
        let key = cacheKey
        let token = reloadToken
        if inputsCache[key] != nil, loadedTokens[key] == token { return }
        loadState.beginReload(key)
        let range = loadRange()
        let databaseURL = controller.dictationStore.resolvedDatabaseURL
        let disabledIDs = Set(appState.config.disabledCalendarIDs)
        async let eventsAnswer = controller.calendarPageEvents(in: range, disabledIDs: disabledIDs)
        let recordedLoaded = await Task.detached(priority: .utility) {
            () -> (recorded: [MeetingRecord], names: [Int64: [String]], playable: [Int64: String],
                   summaries: [Int64: String], taskCounts: [Int64: Int]) in
            let store = DictationStore(databaseURL: databaseURL)
            let recorded = (try? store.meetings(startingFrom: range.start, to: range.end, excludingPending: true)) ?? []
            var names: [Int64: [String]] = [:]
            var playable: [Int64: String] = [:]
            var summaries: [Int64: String] = [:]
            var taskCounts: [Int64: Int] = [:]
            for meeting in recorded {
                let people = (try? store.listMeetingParticipants(meetingID: meeting.id)) ?? []
                names[meeting.id] = people.map(\.displayName)
                if let path = meeting.savedRecordingPath, !path.isEmpty,
                   FileManager.default.fileExists(atPath: path) {
                    playable[meeting.id] = path
                }
                // The summary sentence and the open task count of every block are counted
                // here, off the main thread, so a day change draws its blocks from values
                // standing in the inputs.
                if let sentence = CalendarPageModel.summary(of: meeting.formattedNotes) {
                    summaries[meeting.id] = sentence
                }
                taskCounts[meeting.id] = CalendarPageModel.openTasks(of: meeting).count
            }
            return (recorded, names, playable, summaries, taskCounts)
        }.value
        guard !Task.isCancelled else { return }
        loadState.markRecorded(key)
        let previous = inputsCache[key]
        storeInputs(CalendarPageInputs(
            recorded: recordedLoaded.recorded,
            seriesMeetings: previous?.seriesMeetings ?? [],
            events: previous?.events ?? [],
            knownAs: appState.calendarMeetingNames,
            attendeesByMeeting: recordedLoaded.names,
            folderNamesByID: Dictionary(appState.folders.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first }),
            folderTree: appState.folders.map { (id: $0.id, parentID: $0.parentID) },
            summariesByMeeting: recordedLoaded.summaries,
            openTaskCountsByMeeting: recordedLoaded.taskCounts,
            playableRecordingPaths: recordedLoaded.playable,
            joinDefault: appState.config.meetingJoinDefaultAction,
            isRecordingBusy: appState.isMeetingRecording || appState.isMeetingStarting,
            failures: previous?.failures ?? []), for: key)
        let answer = await eventsAnswer
        guard !Task.isCancelled else { return }
        let eventIDs = Set(answer.events.map { $0.id })
        let seriesIDs = Set(answer.events.compactMap { $0.resolvedCalendarOccurrence.seriesID })
        let seriesLoaded = await Task.detached(priority: .utility) {
            () -> (series: [MeetingRecord], names: [Int64: [String]], playable: [Int64: String],
                   summaries: [Int64: String], taskCounts: [Int64: Int]) in
            let store = DictationStore(databaseURL: databaseURL)
            let series = (try? store.meetingsByCalendarEventIDs(eventIDs, seriesIDs: seriesIDs, excludingPending: true)) ?? []
            var names: [Int64: [String]] = [:]
            var playable: [Int64: String] = [:]
            var summaries: [Int64: String] = [:]
            var taskCounts: [Int64: Int] = [:]
            for meeting in series {
                let people = (try? store.listMeetingParticipants(meetingID: meeting.id)) ?? []
                names[meeting.id] = people.map(\.displayName)
                if let path = meeting.savedRecordingPath, !path.isEmpty,
                   FileManager.default.fileExists(atPath: path) {
                    playable[meeting.id] = path
                }
                if let sentence = CalendarPageModel.summary(of: meeting.formattedNotes) {
                    summaries[meeting.id] = sentence
                }
                taskCounts[meeting.id] = CalendarPageModel.openTasks(of: meeting).count
            }
            return (series, names, playable, summaries, taskCounts)
        }.value
        guard !Task.isCancelled else { return }
        var names = recordedLoaded.names
        for (id, people) in seriesLoaded.names where names[id] == nil { names[id] = people }
        var playable = recordedLoaded.playable
        for (id, path) in seriesLoaded.playable where playable[id] == nil { playable[id] = path }
        var summaries = recordedLoaded.summaries
        for (id, sentence) in seriesLoaded.summaries where summaries[id] == nil { summaries[id] = sentence }
        var taskCounts = recordedLoaded.taskCounts
        for (id, count) in seriesLoaded.taskCounts where taskCounts[id] == nil { taskCounts[id] = count }
        var inputs = CalendarPageInputs(
            recorded: recordedLoaded.recorded, seriesMeetings: seriesLoaded.series, events: answer.events,
            attendeesByMeeting: names,
            folderNamesByID: Dictionary(appState.folders.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first }),
            folderTree: appState.folders.map { (id: $0.id, parentID: $0.parentID) },
            summariesByMeeting: summaries, openTaskCountsByMeeting: taskCounts,
            playableRecordingPaths: playable,
            joinDefault: appState.config.meetingJoinDefaultAction,
            isRecordingBusy: appState.isMeetingRecording || appState.isMeetingStarting,
            failures: answer.failures)
        inputs.knownAs = appState.calendarMeetingNames
        storeInputs(inputs, for: key)
        loadState.markEvents(key)
        loadedTokens[key] = token
    }

    private func loadMonthDots(now: Date) async {
        let key = monthDotsKey(for: pickerMonth)
        guard renderInput == nil, monthDotsCache.dots(for: key) == nil else { return }
        let month = key.month
        let end = calendar.date(byAdding: .month, value: 1, to: month) ?? month.addingTimeInterval(31 * 86_400)
        let range = DateInterval(start: month, end: end)
        let databaseURL = controller.dictationStore.resolvedDatabaseURL
        async let answer = controller.calendarPageEvents(
            in: range, disabledIDs: Set(appState.config.disabledCalendarIDs))
        let recorded = await Task.detached(priority: .utility) { () -> [MeetingRecord] in
            let store = DictationStore(databaseURL: databaseURL)
            return (try? store.meetings(startingFrom: range.start, to: range.end, excludingPending: true)) ?? []
        }.value
        let events = await answer.events
        monthDotsCache.store(
            CalendarMonthDots.make(recorded: recorded, events: events, calendar: calendar), for: key)
    }
}

// MARK: - 3. METRICS
extension CalendarBlockData.Kind {
    var accessibleLabel: String {
        switch self {
        case .recorded: return CalendarCopy.Page.kindRecorded
        case .live: return CalendarCopy.Page.kindRecording
        case .upcoming: return CalendarCopy.Page.kindUpcoming
        }
    }
}

/// The lengths of the day view that no shared role carries, in unzoomed points. The theme
/// applies the window zoom when a length is read, and the hour column takes the fluid day length.
enum CalendarPageMetrics {
    static let gutter: CGFloat = 64
    static let hourEdgeInset: CGFloat = 26
    static let hourLabelHeight: CGFloat = 16
    static let nowAnchorID = "calendar-now-anchor"
    static let nowChipWidth: CGFloat = 44
    static let nowChipHeight: CGFloat = 16
    static let nowChipRaise: CGFloat = 8
    static let nowLineHeight: CGFloat = 1
    static let lineWidth: CGFloat = 3
    static let taskTickSide: CGFloat = 20
    static let emptyLineTop: CGFloat = 40
    static let secondsPerHour: CGFloat = 3_600
    /// The narrowest meeting pane in unzoomed points, the width that shows its title and
    /// its line of facts whole at the pane title size inside the pane padding.
    static let panelMinimumPoints: CGFloat = 240
    /// The widest meeting pane in unzoomed points, beyond which the grid beside it loses
    /// the room its blocks need to read.
    static let panelMaximumPoints: CGFloat = 480
}
