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

    func inputs() -> CalendarPageInputs {
        CalendarPageInputs(recorded: recorded, seriesMeetings: seriesMeetings, events: events,
                           knownAs: knownAs, attendeesByMeeting: attendeesByMeeting,
                           playableRecordingPaths: playableRecordingPaths,
                           joinDefault: joinDefault, failures: failures)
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
    @State private var measuredWidth: CGFloat = 0
    @State private var player = SpeakerSamplePlayer()
    @State private var finishedOpen = false
    @State private var barHeight: CGFloat = 0
    @State private var actionBarHeight: CGFloat = 0
    @State private var panel = TranscriberActionPanelState()
    @State private var reloadToken = 0
    @State private var nowTick = 0
    @State private var monthDotsCache: [Date: (recorded: Set<Date>, upcoming: Set<Date>)] = [:]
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

    /// Whether the pane stands over the grid at the measured page width.
    private var paneCovers: Bool {
        CalendarPageLayout.paneCovers(pageWidth: measuredWidth, factor: TranscriberTheme.zoom.factor)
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
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { measuredWidth = $0 }
        .onAppear {
            if let renderInput {
                if segment == .day { segment = renderInput.segment }
                if chosenID == nil { chosenID = renderInput.chosenBlockID }
                if renderInput.opensPane { paneOpen = true }
                if renderInput.showsPicker == true, !pickerOpen { openPicker() }
            }
        }
        .task(id: "\(cacheKey)-\(reloadToken)") { await loadRangeData() }
        .task(id: nowTick) { await tickMinute() }
        .onDisappear { player.stop() }
        .onChange(of: day) { _, _ in
            chosenID = nil
            finishedOpen = false
            panel.close()
            pickerMonth = TranscriberCalendarLogic.startOfMonth(day, calendar: calendar)
            pickerFocus = day
        }
        .transcriberKeyMonitor(isActive: true, takesSideArrows: true, onTypeSelect: { text in
            guard !panel.isOpen else { return false }
            guard let action = CalendarPageKeyLogic.action(typedText: text, segment: segment, pickerOpen: pickerOpen) else { return false }
            perform(action)
            return true
        }) { command, _ in
            if panel.isOpen { return handlePanelKey(command, root: root) }
            guard let action = CalendarPageKeyLogic.action(command: command, segment: segment, pickerOpen: pickerOpen,
                                                           paneOpen: paneCovers && paneOpen) else { return false }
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
        let stacked = CalendarPageLayout.isStacked(pageWidth: width, factor: TranscriberTheme.zoom.factor)
        return ZStack(alignment: .topLeading) {
            VStack(spacing: 0) {
                actionBar(now: now, snapshot: snapshot, week: week, month: month)
                pageBar(now: now, snapshot: snapshot, week: week, month: month)
                notices(failures: activeFailures(snapshot: snapshot, week: week, month: month))
                Group {
                    if segment == .week, let week {
                        weekContent(now: now, week: week, width: width)
                    } else if segment == .month, let month {
                        monthContent(now: now, snapshot: snapshot, month: month, width: width)
                    } else if stacked {
                        ScrollView {
                            VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
                                cardsColumn(now: now, snapshot: snapshot, scrolls: false)
                                hoursColumn(now: now, snapshot: snapshot, width: max(width - 2 * TranscriberTheme.spacing20, 0), scrolls: false)
                            }
                            .padding(.vertical, TranscriberTheme.spacing16)
                        }
                        .scrollBounceBehavior(.basedOnSize)
                    } else {
                        HStack(alignment: .top, spacing: 0) {
                            hoursColumn(now: now, snapshot: snapshot,
                                        width: CalendarPageLayout.hourColumnWidth(pageWidth: width, factor: TranscriberTheme.zoom.factor),
                                        scrolls: true)
                                .frame(maxHeight: .infinity)
                            TranscriberDivider(orientation: .vertical)
                            cardsColumn(now: now, snapshot: snapshot, scrolls: true)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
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
                picker(now: now, snapshot: snapshot)
                    .padding(.leading, TranscriberTheme.spacing20)
                    .padding(.top, actionBarHeight + barHeight + TranscriberTheme.spacing8)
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
    private func weekContent(now: Date, week: CalendarWeekSnapshot, width: CGFloat) -> some View {
        let covers = CalendarPageLayout.paneCovers(pageWidth: width, factor: TranscriberTheme.zoom.factor)
        return HStack(alignment: .top, spacing: 0) {
            CalendarWeekView(
                snapshot: week, chosenID: chosenID, calendar: calendar,
                onChoose: { block in
                    chosenID = block.id
                    paneOpen = covers
                },
                onChooseDay: { chosenDay in chooseWeekDay(chosenDay, week: week) },
                onOpenBlock: { block in openWeekBlock(block, now: now) })
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if !covers {
                TranscriberDivider(orientation: .vertical)
                detailPane(meeting: weekMeetingPane(week, now: now), day: nil, onClose: nil)
            }
        }
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if covers, paneOpen {
                ZStack(alignment: .trailing) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { paneOpen = false }
                        .accessibilityHidden(true)
                    detailPane(meeting: weekMeetingPane(week, now: now), day: nil, onClose: { paneOpen = false })
                }
            }
        }
    }

    /// The month beside its day pane, or under it in a narrow window, as the week stands.
    private func monthContent(now: Date, snapshot: CalendarDaySnapshot, month: CalendarMonthSnapshot, width: CGFloat) -> some View {
        let covers = CalendarPageLayout.paneCovers(pageWidth: width, factor: TranscriberTheme.zoom.factor)
        let pane = CalendarPageModel.dayPane(day: day, now: now, inputs: inputs(now: now), daySnapshot: snapshot, calendar: calendar)
        return HStack(alignment: .top, spacing: 0) {
            CalendarMonthView(
                snapshot: month, chosenDay: day, calendar: calendar,
                onChooseDay: { chosenDay in
                    setDay(chosenDay)
                    paneOpen = covers
                },
                onOpenDay: { chosenDay in
                    setDay(chosenDay)
                    segment = .day
                })
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if !covers {
                TranscriberDivider(orientation: .vertical)
                detailPane(meeting: nil, day: pane, onClose: nil)
            }
        }
        .frame(maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if covers, paneOpen {
                ZStack(alignment: .trailing) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { paneOpen = false }
                        .accessibilityHidden(true)
                    detailPane(meeting: nil, day: pane, onClose: { paneOpen = false })
                }
            }
        }
    }

    private func detailPane(meeting: CalendarMeetingPaneData?, day: CalendarDayPaneData?,
                            onClose: (() -> Void)?) -> some View {
        CalendarDetailPaneView(
            meeting: meeting, day: day, calendar: calendar,
            playingMeetingID: player.playingSampleID,
            onClose: onClose,
            onOpenMeeting: { controller.showMeetingDocument(id: $0) },
            onJoin: { event, action in controller.joinCalendarEvent(event, action: action) },
            onAdd: { event in
                controller.createMeetingFromCalendarEvent(event, folderID: nil)
                reloadToken += 1
            },
            onPlay: { pane in playPane(pane) },
            onToggleTask: { toggleTask($0) })
    }

    /// The chosen block of the week, or its default: the next meeting to come, else the last
    /// recorded one of the week.
    private func effectiveWeekBlock(_ week: CalendarWeekSnapshot) -> CalendarBlockData? {
        if let chosenID, let block = week.allBlocks.first(where: { $0.id == chosenID }) { return block }
        guard let defaultID = week.defaultChosenID else { return nil }
        return week.allBlocks.first(where: { $0.id == defaultID })
    }

    private func weekMeetingPane(_ week: CalendarWeekSnapshot, now: Date) -> CalendarMeetingPaneData? {
        guard let block = effectiveWeekBlock(week) else { return nil }
        if renderInput != nil {
            return CalendarPageModel.meetingPane(for: block, inputs: inputs(now: now), now: now, calendar: calendar)
        }
        let key = "\(cacheKey)|\(inputsVersion[cacheKey] ?? 0)|\(Int(now.timeIntervalSince1970 / 60))|\(block.id)"
        return snapshotCache.weekPane(key: key) {
            CalendarPageModel.meetingPane(for: block, inputs: inputs(now: now), now: now, calendar: calendar)
        }
    }

    private func chooseWeekDay(_ chosenDay: Date, week: CalendarWeekSnapshot) {
        if let block = week.columns.first(where: { calendar.isDate($0.day, inSameDayAs: chosenDay) })?.blocks.first {
            chosenID = block.id
        }
        paneOpen = paneCovers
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
    /// it: the page name, its own actions, Ask and Actions. Move by day names the arrow keys,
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
                if let block = effectiveWeekBlock(week) {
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
            let nextCard = snapshot.nextJoinID.flatMap { id in snapshot.cards.first { $0.id == id } }
            hintLabel = CalendarCopy.Page.moveByDay
            onHint = { moveDay(by: 1) }
            awayFromToday = snapshot.relation != .today
            primaryLabel = past
                ? (chosenOpenable(snapshot) ? CalendarCopy.Page.openMeeting : nil)
                : nextCard?.primary.label
            primaryShortcut = past ? .returnKey : MeetingsBottomEdge.todayShortcut
            onPrimary = { if past { openChosen() } else { joinNext() } }
        }
        return TranscriberActionBar(
            title: CalendarCopy.Shared.calendar,
            titleSymbol: DashboardTab.calendar.barSymbol,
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
                listedSections: panel.currentSections(root: root),
                onRun: runPanelAction
            )
            .transcriberActionPanelInset()
        }
    }

    private func actionSections(now: Date, snapshot: CalendarDaySnapshot, week: CalendarWeekSnapshot?,
                                month: CalendarMonthSnapshot?) -> [TranscriberActionSection] {
        let nextCard = snapshot.nextJoinID.flatMap { id in snapshot.cards.first { $0.id == id } }
        let joinTitle = nextCard?.primary.label ?? CalendarCopy.Page.joinNextMeeting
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
                                  isEnabled: week.flatMap { effectiveWeekBlock($0) } != nil) { openChosen() },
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

    private func chosenOpenable(_ snapshot: CalendarDaySnapshot) -> Bool {
        let chosen = chosenID ?? snapshot.defaultChosenID
        if let card = snapshot.cards.first(where: { $0.id == chosen })
            ?? snapshot.finishedCards.first(where: { $0.id == chosen }) {
            return card.meetingID != nil || card.event != nil
        }
        if let block = snapshot.blocks.first(where: { $0.id == chosen }) {
            return block.meetingID != nil || block.event != nil
        }
        return false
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
                            .lineLimit(1)
                            .truncationMode(.tail)
                        TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall)
                            .foregroundStyle(TranscriberTheme.textTertiary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
                .help(CalendarCopy.Page.chooseADay)
                .accessibilityLabel(CalendarCopy.Page.dayPickerLabel(title: title, facts: facts))
                if !facts.isEmpty {
                    ViewThatFits(in: .horizontal) {
                        Text(facts)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .lineLimit(1)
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
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .disabled(isTodayAnchor)
            .help(CalendarCopy.Page.backToTodayHelp)
            .accessibilityLabel(CalendarCopy.Page.backToToday)
            arrowButton(.caretRight, label: nextLabel) {
                if segment == .day { moveDay(by: 1) } else { movePeriod(by: 1) }
            }
            TranscriberSegmentedControl(
                options: CalendarPageSegment.allCases,
                selection: Binding(get: { segment }, set: { newValue in
                    segment = newValue
                    paneOpen = false
                }),
                accessibilityLabel: CalendarCopy.Page.view,
                size: .control(.regular),
                style: .keyed,
                title: { $0.title },
                shortcut: { TranscriberShortcut($0.key, []) }
            )
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { barHeight = $0 }
    }

    private func arrowButton(_ icon: TranscriberPhosphorName, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            TranscriberIcon(icon, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textSecondary)
                .frame(width: rem(TranscriberBrowserMetrics.control), height: rem(TranscriberBrowserMetrics.control))
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberIcon(size: .regular))
        .help(label)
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
                .padding(.horizontal, TranscriberTheme.spacing20)
                .padding(.top, TranscriberTheme.spacing8)
        }
        if let failure = failures.first {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Text(CalendarCopy.Page.failureLine(failure))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .help(failure)
            .padding(.horizontal, TranscriberTheme.spacing20)
            .padding(.top, TranscriberTheme.spacing8)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(CalendarCopy.Page.failureLine(failure))
        }
    }

    // MARK: Hours

    private let hourHeight: CGFloat = CalendarPageMetrics.hourHeight

    /// The whole column height: the hours at their scale plus the space above the first line and
    /// below the last, so both end labels stand inside the scroll area with their margin.
    private func hoursHeight(_ snapshot: CalendarDaySnapshot) -> CGFloat {
        rem(CGFloat(max(1, snapshot.lastHour - snapshot.firstHour)) * hourHeight
            + CalendarPageMetrics.hourEdgeInset * 2)
    }

    private func windowStart(_ snapshot: CalendarDaySnapshot) -> Date {
        calendar.date(bySettingHour: snapshot.firstHour, minute: 0, second: 0, of: snapshot.day) ?? snapshot.day
    }

    /// The y of one moment in the column. The first hour line stands the edge inset below the
    /// top, so its label and line, a block at that hour and the present line of that moment
    /// all share this one y.
    private func yPosition(of date: Date, snapshot: CalendarDaySnapshot) -> CGFloat {
        let offset = date.timeIntervalSince(windowStart(snapshot))
        return rem(CalendarPageMetrics.hourEdgeInset
            + CGFloat(max(0, offset / CalendarPageMetrics.secondsPerHour) * hourHeight))
    }

    /// Brings the present time into view when the hours stand beside the cards. The key changes
    /// with the day and its hour window, so a later widening of the window brings it back into
    /// view, while a scroll a person made stands until the day changes.
    private func revealNow(_ reader: ScrollViewProxy, snapshot: CalendarDaySnapshot) {
        guard snapshot.isToday else { return }
        let key = "\(snapshot.day.timeIntervalSince1970)-\(snapshot.firstHour)-\(snapshot.lastHour)"
        guard revealedNowKey != key else { return }
        revealedNowKey = key
        reader.scrollTo(CalendarPageMetrics.nowAnchorID, anchor: .center)
    }

    private func hoursColumn(now: Date, snapshot: CalendarDaySnapshot, width: CGFloat, scrolls: Bool) -> some View {
        let gutter = rem(CalendarPageMetrics.gutter)
        let trailing = TranscriberTheme.spacing20
        let blockArea = max(width - gutter - trailing, 0)
        let totalHeight = hoursHeight(snapshot)
        let spanPoints = CGFloat(max(1, snapshot.lastHour - snapshot.firstHour)) * hourHeight
        let revealKey = "\(snapshot.day.timeIntervalSince1970)-\(snapshot.firstHour)-\(snapshot.lastHour)"
        let content = ZStack(alignment: .topLeading) {
            ForEach(Array((snapshot.firstHour...snapshot.lastHour).enumerated()), id: \.offset) { index, hour in
                let y = rem(CalendarPageMetrics.hourEdgeInset + CGFloat(index) * hourHeight)
                Group {
                    Text(CalendarCopy.Shared.hourLabel(hour))
                        .font(TranscriberTheme.metadata())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(width: gutter - TranscriberTheme.spacing8,
                               height: rem(CalendarPageMetrics.hourLabelHeight), alignment: .trailing)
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
            ForEach(snapshot.blocks) { block in
                let elapsedPoints = CGFloat(max(0, block.start.timeIntervalSince(windowStart(snapshot))
                    / CalendarPageMetrics.secondsPerHour) * hourHeight)
                let y = yPosition(of: block.start, snapshot: snapshot)
                let height = rem(CGFloat(CalendarPageLayout.blockHeight(
                    durationSeconds: max(block.duration, 0), remainingPoints: Double(spanPoints - elapsedPoints))))
                let columns = CGFloat(max(block.columns, 1))
                let columnWidth = blockArea / columns
                blockView(block, snapshot: snapshot)
                    .frame(width: block.columns > 1 ? columnWidth - TranscriberTheme.spacing4 : blockArea,
                           height: height)
                    .offset(x: gutter + columnWidth * CGFloat(block.column)
                                + (block.columns > 1 ? TranscriberTheme.spacing2 : 0),
                            y: y + rem(1))
            }
            if snapshot.isToday, now >= windowStart(snapshot),
               now < (calendar.date(byAdding: .hour, value: snapshot.lastHour - snapshot.firstHour, to: windowStart(snapshot)) ?? snapshot.day) {
                let y = yPosition(of: now, snapshot: snapshot)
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
                .frame(width: max(width - trailing - (gutter - rem(CalendarPageMetrics.nowChipWidth)), 0))
                .offset(x: gutter - rem(CalendarPageMetrics.nowChipWidth),
                        y: y - rem(CalendarPageMetrics.nowChipRaise))
                .allowsHitTesting(false)
                .accessibilityHidden(true)
                ScrollPlaceAnchor(id: CalendarPageMetrics.nowAnchorID, axis: .vertical, place: y)
            }
            if snapshot.blocks.isEmpty {
                Text(dayStatusLine(snapshot: snapshot))
                    .font(TranscriberTheme.body())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.top, rem(CalendarPageMetrics.emptyLineTop))
                    .offset(x: gutter / 2)
                    .accessibilityAddTraits(.isHeader)
            }
        }
            .frame(width: width, height: totalHeight, alignment: .topLeading)
        // Beside the cards the hours fill the height and scroll on their own. Stacked they stand
        // in the outer scroll without a scroll view of their own, so one scroll carries the page.
        return Group {
            if scrolls {
                ScrollViewReader { reader in
                    ScrollView(.vertical) { content }
                        .scrollBounceBehavior(.basedOnSize)
                        .onAppear { revealNow(reader, snapshot: snapshot) }
                        .onChange(of: revealKey) { _, _ in revealNow(reader, snapshot: snapshot) }
                }
            } else {
                content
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

    private func blockView(_ block: CalendarBlockData, snapshot: CalendarDaySnapshot) -> some View {
        let chosen = (chosenID ?? snapshot.defaultChosenID) == block.id
        return Button { chosenID = block.id } label: {
            // The words stand on the first line of every block, so a long meeting reads from its
            // start time down and never from its middle.
            HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
                Text(CalendarPageModel.clockLabel(block.start, calendar: calendar))
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(block.kind == .upcoming ? TranscriberTheme.upcoming : TranscriberTheme.textTertiary)
                    .frame(width: rem(CalendarPageMetrics.blockTimeWidth), alignment: .trailing)
                Text(block.title)
                    .font(TranscriberTheme.captionSemibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Spacer(minLength: TranscriberTheme.spacing8)
                if let trailing = block.trailing {
                    Text(trailing)
                        .font(TranscriberTheme.metadata())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(1)
                        .fixedSize(horizontal: true, vertical: false)
                }
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .padding(.top, TranscriberTheme.spacing6)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            // The day strip colours: a recorded block takes the quiet surface, a coming one
            // the same surface with a wash and an edge in the colour of a coming meeting, a live
            // one the recording wash, and the chosen block the raised selected plate over all of them.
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
            .overlay(alignment: .leading) {
                if block.kind == .upcoming {
                    Rectangle()
                        .fill(TranscriberTheme.upcoming)
                        .frame(width: rem(CalendarPageMetrics.upcomingEdgeWidth))
                        .accessibilityHidden(true)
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
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
        .help(block.title)
        .accessibilityLabel(CalendarCopy.Shared.blockLabel(
            title: block.title,
            start: CalendarPageModel.clockLabel(block.start, calendar: calendar),
            end: CalendarPageModel.clockLabel(block.end, calendar: calendar),
            kind: block.kind.accessibleLabel,
            trailing: block.trailing))
        .accessibilityAddTraits(chosen ? [.isButton, .isSelected] : .isButton)
    }

    // MARK: Cards

    private func cardsColumn(now: Date, snapshot: CalendarDaySnapshot, scrolls: Bool) -> some View {
        Group {
            if scrolls {
                ScrollView(.vertical) { cardsBody(now: now, snapshot: snapshot) }
                    .scrollBounceBehavior(.basedOnSize)
            } else {
                cardsBody(now: now, snapshot: snapshot)
            }
        }
        .focusSection()
    }

    private func cardsBody(now: Date, snapshot: CalendarDaySnapshot) -> some View {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                TranscriberListSectionHeader(
                    title: snapshot.relation == .past ? CalendarCopy.Page.leftOpen : CalendarCopy.Page.prepare,
                    style: .prominent,
                    showsDivider: false,
                    horizontalInset: 0,
                    facts: headerFacts(snapshot))
                ForEach(snapshot.cards) { card in
                    cardView(card, snapshot: snapshot)
                }
                if snapshot.relation == .past, snapshot.cards.isEmpty, !snapshot.blocks.isEmpty {
                    Text(CalendarCopy.Shared.nothingLeftOpen)
                        .font(TranscriberTheme.body())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .padding(.top, TranscriberTheme.spacing8)
                }
                if !snapshot.finishedCards.isEmpty {
                    finishedDisclosure(snapshot: snapshot)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, TranscriberTheme.spacing20)
            .padding(.bottom, TranscriberTheme.spacing16)
    }

    private func headerFacts(_ snapshot: CalendarDaySnapshot) -> String? {
        var parts: [String] = []
        if !snapshot.cards.isEmpty {
            parts.append(CalendarCopy.Page.meetings(snapshot.cards.count))
        }
        if snapshot.openTaskCount > 0 {
            parts.append(CalendarCopy.Page.openTasks(snapshot.openTaskCount))
        }
        return parts.isEmpty ? nil : parts.joined(separator: " · ")
    }

    private func cardView(_ card: CalendarCardData, snapshot: CalendarDaySnapshot) -> some View {
        let chosen = (chosenID ?? snapshot.defaultChosenID) == card.id
        let showPrimary = card.primary != .none && (card.primary != .openMeeting || chosen)
        let face = chosen ? TranscriberTheme.surfaceSelected : TranscriberTheme.backgroundRaised
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                Button { chosenID = card.id } label: {
                    HStack(spacing: TranscriberTheme.spacing12) {
                        Text(CalendarPageModel.clockLabel(card.start, calendar: calendar))
                            .font(TranscriberTheme.headline())
                            .monospacedDigit()
                            .foregroundStyle(card.event != nil ? TranscriberTheme.upcoming : TranscriberTheme.textPrimary)
                            .frame(width: rem(CalendarPageMetrics.cardTimeWidth), alignment: .trailing)
                        Text(card.title)
                            .font(TranscriberTheme.headline())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .lineLimit(1)
                            .truncationMode(.tail)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
                .accessibilityLabel(CalendarCopy.Page.cardTitle(card.title, time: CalendarPageModel.clockLabel(card.start, calendar: calendar)))
                Spacer(minLength: TranscriberTheme.spacing8)
                faces(card.attendees, face: face)
                if showPrimary, let label = card.primary.label {
                    Button { runPrimary(card) } label: {
                        TranscriberButtonLabel(label, leading: card.primary.symbol)
                    }
                    .buttonStyle(.transcriber(.primary, size: .regular))
                    .help(label)
                    .accessibilityLabel(label)
                }
            }
            // A card without a button keeps the title row of a card with one, so the tasks stand
            // at one distance under the title in every card.
            .frame(minHeight: TranscriberTheme.controlHeight)
            // The tasks and the lines under them stand under the title, one left edge for
            // every card: the fixed time column and its gap set where the title starts.
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                ForEach(card.tasks) { task in
                    taskRow(task, onPastCard: snapshot.relation == .past)
                }
                if let footer = card.footerLine, !footer.isEmpty {
                    Text(footer)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(2)
                        .truncationMode(.tail)
                        .help(footer)
                }
                if let summary = card.summaryLine {
                    Text(summary)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .lineLimit(4)
                        .truncationMode(.tail)
                        .help(summary)
                }
            }
            .padding(.leading, rem(CalendarPageMetrics.cardBodyIndent))
        }
        .padding(TranscriberTheme.spacing12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(face, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .strokeBorder(chosen ? TranscriberTheme.borderStrong : TranscriberTheme.listBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(CalendarCopy.Page.cardWithAttendees(
            card.title, time: CalendarPageModel.clockLabel(card.start, calendar: calendar), attendees: card.attendees))
    }

    @ViewBuilder
    private func faces(_ names: [String], face: Color) -> some View {
        if !names.isEmpty {
            HStack(spacing: -rem(TranscriberBrowserMetrics.overlap)) {
                ForEach(Array(names.prefix(3).enumerated()), id: \.offset) { _, name in
                    TranscriberAvatar(name: name, size: TranscriberAvatarSize.row.side)
                        .overlay {
                            Circle().strokeBorder(face, lineWidth: TranscriberTheme.hairline)
                        }
                }
            }
            .accessibilityHidden(true)
        }
    }

    private func taskRow(_ task: CalendarTaskLine, onPastCard: Bool) -> some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing10) {
            Button { toggleTask(task) } label: {
                NotesTickFace(isOn: task.isDone)
                    .frame(width: rem(CalendarPageMetrics.taskTickSide), height: rem(CalendarPageMetrics.taskTickSide))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
            .help(task.isDone ? CalendarCopy.Shared.markNotDone : CalendarCopy.Shared.markDone)
            .accessibilityLabel(CalendarCopy.Shared.taskToggleLabel(isDone: task.isDone, title: task.title))
            Text(task.title)
                .font(TranscriberTheme.caption())
                .foregroundStyle(task.isDone ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                .lineLimit(2)
                .truncationMode(.tail)
                .help(task.title)
            if onPastCard {
                Spacer(minLength: TranscriberTheme.spacing8)
                if let due = task.dueLabel {
                    Text(due)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .monospacedDigit()
                        .fixedSize()
                }
                if let owner = task.owner {
                    TranscriberAvatar(name: owner, size: TranscriberAvatarSize.chip.side)
                        .help(owner)
                        .accessibilityLabel(owner)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func finishedDisclosure(snapshot: CalendarDaySnapshot) -> some View {
        // The chevron stands on the line of the card times, which the card padding sets, so the
        // disclosure reads as part of the same column as the cards over it.
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
            Button { finishedOpen.toggle() } label: {
                HStack(spacing: TranscriberTheme.spacing6) {
                    TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .rotationEffect(.degrees(finishedOpen ? 90 : 0))
                    Text(CalendarCopy.Page.finishedLabel(snapshot.finishedCards.count))
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .lineLimit(1)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
            .accessibilityLabel(CalendarCopy.Page.finishedLabel(snapshot.finishedCards.count))
            .accessibilityValue(finishedOpen ? CalendarCopy.Page.expanded : CalendarCopy.Page.collapsed)
            if finishedOpen {
                ForEach(snapshot.finishedCards) { card in
                    Button { if let meetingID = card.meetingID { controller.showMeetingDocument(id: meetingID) } } label: {
                        HStack(spacing: TranscriberTheme.spacing8) {
                            Text(CalendarPageModel.clockLabel(card.start, calendar: calendar))
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .monospacedDigit()
                                .fixedSize()
                            Text(card.title)
                                .font(TranscriberTheme.callout())
                                .foregroundStyle(TranscriberTheme.textPrimary)
                                .lineLimit(1)
                                .truncationMode(.tail)
                            Spacer(minLength: TranscriberTheme.spacing8)
                            Text(CalendarPageModel.durationLabel(seconds: card.duration))
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .fixedSize()
                        }
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.transcriber(.quiet, shape: .rounded(TranscriberTheme.cornerSmall), compresses: false))
                    .accessibilityLabel(CalendarCopy.Page.finishedCardLabel(
                        card.title,
                        time: CalendarPageModel.clockLabel(card.start, calendar: calendar),
                        duration: CalendarPageModel.durationLabel(seconds: card.duration)))
                }
            }
        }
        .padding(.top, TranscriberTheme.spacing4)
        .padding(.leading, TranscriberTheme.spacing12)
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
        .task(id: pickerMonth) { await loadMonthDots(now: now) }
    }

    private func monthDots(now: Date) -> (recorded: Set<Date>, upcoming: Set<Date>) {
        if let renderInput {
            return dots(recorded: renderInput.monthRecorded, events: renderInput.monthEvents, now: now)
        }
        return monthDotsCache[TranscriberCalendarLogic.startOfMonth(pickerMonth, calendar: calendar)] ?? ([], [])
    }

    private func dots(recorded: [MeetingRecord], events: [UnifiedCalendarEvent], now: Date) -> (recorded: Set<Date>, upcoming: Set<Date>) {
        var recordedDays = Set<Date>()
        for meeting in recorded {
            if let start = MeetingBrowserLogic.parseDate(meeting.startTime) {
                recordedDays.insert(calendar.startOfDay(for: start))
            }
        }
        var upcomingDays = Set<Date>()
        for event in events where !event.isAllDay {
            let dayStart = calendar.startOfDay(for: event.startDate)
            let stored = recorded.contains { meeting in
                guard let occurrence = meeting.calendarOccurrence else { return meeting.calendarEventID == event.id }
                return occurrence.identityKey == event.resolvedCalendarOccurrence.identityKey || meeting.calendarEventID == event.id
            }
            if !stored { upcomingDays.insert(dayStart) }
        }
        return (recordedDays, upcomingDays)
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
            paneOpen = false
        case .closePane: paneOpen = false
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
    /// ends of the week. In a narrow window the walk opens the pane on the new choice.
    private func moveWeekChoice(forward: Bool) {
        let week = weekSnapshot(now: Date())
        let blocks = week.allBlocks
        guard !blocks.isEmpty else { return }
        let current = effectiveWeekBlock(week).flatMap { block in blocks.firstIndex(where: { $0.id == block.id }) } ?? 0
        let target = min(max(current + (forward ? 1 : -1), 0), blocks.count - 1)
        chosenID = blocks[target].id
        if paneCovers { paneOpen = true }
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
              let card = snapshot.cards.first(where: { $0.id == nextID }), let event = card.event else { return }
        runPrimary(card, snapshot: snapshot)
    }

    private func openChosen() {
        if segment == .week {
            let now = renderNow ?? renderInput?.now ?? Date()
            let week = weekSnapshot(now: now)
            if let block = effectiveWeekBlock(week) { openWeekBlock(block, now: now) }
            return
        }
        if segment == .month {
            segment = .day
            return
        }
        let snapshot = currentSnapshot()
        let chosen = chosenID ?? snapshot.defaultChosenID
        if let card = snapshot.cards.first(where: { $0.id == chosen }) {
            if card.event != nil {
                runPrimary(card, snapshot: snapshot)
            } else if let meetingID = card.meetingID {
                controller.showMeetingDocument(id: meetingID)
            }
            return
        }
        if let card = snapshot.finishedCards.first(where: { $0.id == chosen }), let meetingID = card.meetingID {
            controller.showMeetingDocument(id: meetingID)
            return
        }
        if let block = snapshot.blocks.first(where: { $0.id == chosen }) {
            if let meetingID = block.meetingID {
                controller.showMeetingDocument(id: meetingID)
            } else if let event = block.event {
                let primary = TodayEventPrimary.resolve(hasMeetingURL: event.meetingURL != nil,
                                                        joinDefault: appState.config.meetingJoinDefaultAction,
                                                        isRecordingBusy: appState.isMeetingRecording || appState.isMeetingStarting)
                runEventPrimary(event, primary: primary)
            }
        }
    }

    private func runPrimary(_ card: CalendarCardData) {
        runPrimary(card, snapshot: currentSnapshot())
    }

    private func runPrimary(_ card: CalendarCardData, snapshot: CalendarDaySnapshot) {
        switch card.primary {
        case .join(let action):
            if let event = card.event { runEventPrimary(event, primary: .join(action)) }
        case .addToMeetings:
            if let event = card.event { runEventPrimary(event, primary: .addToMeetings) }
        case .openMeeting:
            if let meetingID = card.meetingID { controller.showMeetingDocument(id: meetingID) }
        case .none:
            if card.event != nil {
                let primary = TodayEventPrimary.resolve(hasMeetingURL: card.event?.meetingURL != nil,
                                                        joinDefault: appState.config.meetingJoinDefaultAction,
                                                        isRecordingBusy: appState.isMeetingRecording || appState.isMeetingStarting)
                if let event = card.event { runEventPrimary(event, primary: primary) }
            } else if let meetingID = card.meetingID {
                controller.showMeetingDocument(id: meetingID)
            }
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
        let meetingID = task.meetingID
        let line = task.line
        Task { @MainActor in
            if await controller.toggleCalendarTask(meetingID: meetingID, line: line) {
                reloadToken += 1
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
            () -> (recorded: [MeetingRecord], names: [Int64: [String]], playable: [Int64: String]) in
            let store = DictationStore(databaseURL: databaseURL)
            let recorded = (try? store.meetings(startingFrom: range.start, to: range.end)) ?? []
            var names: [Int64: [String]] = [:]
            var playable: [Int64: String] = [:]
            for meeting in recorded {
                let people = (try? store.listMeetingParticipants(meetingID: meeting.id)) ?? []
                names[meeting.id] = people.map(\.displayName)
                if let path = meeting.savedRecordingPath, !path.isEmpty,
                   FileManager.default.fileExists(atPath: path) {
                    playable[meeting.id] = path
                }
            }
            return (recorded, names, playable)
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
            playableRecordingPaths: recordedLoaded.playable,
            joinDefault: appState.config.meetingJoinDefaultAction,
            isRecordingBusy: appState.isMeetingRecording || appState.isMeetingStarting,
            failures: previous?.failures ?? []), for: key)
        let answer = await eventsAnswer
        guard !Task.isCancelled else { return }
        let eventIDs = Set(answer.events.map { $0.id })
        let seriesIDs = Set(answer.events.compactMap { $0.resolvedCalendarOccurrence.seriesID })
        let seriesLoaded = await Task.detached(priority: .utility) {
            () -> (series: [MeetingRecord], names: [Int64: [String]], playable: [Int64: String]) in
            let store = DictationStore(databaseURL: databaseURL)
            let series = (try? store.meetingsByCalendarEventIDs(eventIDs, seriesIDs: seriesIDs)) ?? []
            var names: [Int64: [String]] = [:]
            var playable: [Int64: String] = [:]
            for meeting in series {
                let people = (try? store.listMeetingParticipants(meetingID: meeting.id)) ?? []
                names[meeting.id] = people.map(\.displayName)
                if let path = meeting.savedRecordingPath, !path.isEmpty,
                   FileManager.default.fileExists(atPath: path) {
                    playable[meeting.id] = path
                }
            }
            return (series, names, playable)
        }.value
        guard !Task.isCancelled else { return }
        var names = recordedLoaded.names
        for (id, people) in seriesLoaded.names where names[id] == nil { names[id] = people }
        var playable = recordedLoaded.playable
        for (id, path) in seriesLoaded.playable where playable[id] == nil { playable[id] = path }
        var inputs = CalendarPageInputs(
            recorded: recordedLoaded.recorded, seriesMeetings: seriesLoaded.series, events: answer.events,
            attendeesByMeeting: names, playableRecordingPaths: playable,
            joinDefault: appState.config.meetingJoinDefaultAction,
            isRecordingBusy: appState.isMeetingRecording || appState.isMeetingStarting,
            failures: answer.failures)
        inputs.knownAs = appState.calendarMeetingNames
        storeInputs(inputs, for: key)
        loadState.markEvents(key)
        loadedTokens[key] = token
    }

    private func loadMonthDots(now: Date) async {
        let month = TranscriberCalendarLogic.startOfMonth(pickerMonth, calendar: calendar)
        guard renderInput == nil, monthDotsCache[month] == nil else { return }
        let end = calendar.date(byAdding: .month, value: 1, to: month) ?? month.addingTimeInterval(31 * 86_400)
        let range = DateInterval(start: month, end: end)
        let databaseURL = controller.dictationStore.resolvedDatabaseURL
        async let answer = controller.calendarPageEvents(
            in: range, disabledIDs: Set(appState.config.disabledCalendarIDs))
        let recorded = await Task.detached(priority: .utility) { () -> [MeetingRecord] in
            let store = DictationStore(databaseURL: databaseURL)
            return (try? store.meetings(startingFrom: range.start, to: range.end)) ?? []
        }.value
        let events = await answer.events
        monthDotsCache[month] = dots(recorded: recorded, events: events, now: now)
    }
}

// MARK: - 3. METRICS
extension CalendarCardPrimary {
    var symbol: TranscriberPhosphorName? {
        switch self {
        case .join: return .microphone
        case .addToMeetings: return .plus
        case .openMeeting: return .arrowSquareOut
        case .none: return nil
        }
    }
}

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
    static let hourHeight: CGFloat = 56
    static let gutter: CGFloat = 64
    static let hourEdgeInset: CGFloat = 26
    static let blockTimeWidth: CGFloat = 32
    static let hourLabelHeight: CGFloat = 16
    static let nowAnchorID = "calendar-now-anchor"
    static let nowChipWidth: CGFloat = 44
    static let nowChipHeight: CGFloat = 16
    static let nowChipRaise: CGFloat = 8
    static let nowLineHeight: CGFloat = 1
    static let upcomingEdgeWidth: CGFloat = 2
    static let cardTimeWidth: CGFloat = 40
    static let cardBodyIndent: CGFloat = 52
    static let taskTickSide: CGFloat = 20
    static let emptyLineTop: CGFloat = 40
    static let secondsPerHour: CGFloat = 3_600
}
