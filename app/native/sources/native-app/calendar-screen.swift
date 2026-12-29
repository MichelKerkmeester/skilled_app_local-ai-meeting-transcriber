// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Screen
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. LAYOUT RULES
/// How the new page shares its width, in unzoomed points.
enum CalendarScreenLayout {
    static let columnWidth: CGFloat = 240
    static let panelWidth: CGFloat = 296
    static let panelMinimumWidth: CGFloat = 240
    static let panelMaximumWidth: CGFloat = 480
    static let headHeight: CGFloat = 51
    static let headInset: CGFloat = TranscriberStep.space16
    static let ruleHeight: CGFloat = 16
    /// The hour labels left of the day columns.
    static let gutter: CGFloat = 64
    /// A page narrower than this keeps no column beside the grid. It is a 1200 point window
    /// less the side nav rail.
    static let columnFoldBelow: CGFloat = 1132
    /// The grid a whole week needs before a column gets narrower than the least width.
    static var weekWidth: CGFloat { gutter + 7 * CGFloat(CalendarDayColumns.leastWidth) }

    /// Never two full columns at the left: a side nav pulled open takes the column's place.
    static func columnFolds(pageWidth: CGFloat, factor: CGFloat, railPulledOpen: Bool) -> Bool {
        railPulledOpen || TranscriberPageGrid.isBelow(columnFoldBelow, width: pageWidth, factor: factor)
    }

    /// The panel stands beside the grid, or over the page in a narrow window. It shows by itself
    /// for a chosen item, and idle only where a whole week still fits beside it. The person's own
    /// press on its button goes before both.
    static func panelShows(
        request: Bool?, hasChoice: Bool, pageWidth: CGFloat, columnShows: Bool, panelWidth: CGFloat, factor: CGFloat
    ) -> Bool {
        if let request { return request }
        if hasChoice { return true }
        let column = columnShows ? columnWidth * factor : 0
        return pageWidth - column - panelWidth >= weekWidth * factor
    }

    /// The panel's drawn width: the remembered one inside its limits, else the standard one,
    /// and never more than the page.
    static func drawnPanelWidth(stored: CGFloat?, pageWidth: CGFloat, factor: CGFloat) -> CGFloat {
        let wanted = min(max(stored ?? panelWidth, panelMinimumWidth), panelMaximumWidth) * factor
        return min(wanted, pageWidth)
    }
}

// MARK: - 2. PAGE
/// The new Calendar page: the calendar column, one head row, the strip, the grid and the right
/// panel. The shell owns the width each of them gets, the read of the shown range and the state
/// they share. Each area draws from the context it is handed.
struct CalendarScreen: View {
    let appState: AppState
    let controller: TranscriberController

    @Environment(\.calendarPageNow) private var renderNow
    @Environment(\.calendarPageRenderInput) private var renderInput
    @Environment(\.calendarScreenAllDayEvents) private var renderAllDay
    @Environment(DashboardSidebarPresentation.self) private var sidebar: DashboardSidebarPresentation?

    @State private var model: CalendarScreenModel
    @State private var gate: CalendarScreenCommit
    @State private var cache: [String: CalendarScreenData] = [:]
    @State private var loadedTokens: [String: Int] = [:]
    @State private var nowTick = 0
    @State private var panel = TranscriberActionPanelState()
    @State private var panelWidthPreview: CGFloat? = nil
    @State private var panelResizeFocused = false

    /// Tests hand in a model of their own, so they never read or write stored choices.
    init(appState: AppState, controller: TranscriberController, model: CalendarScreenModel? = nil) {
        self.appState = appState
        self.controller = controller
        let model = model ?? CalendarScreenModel()
        _model = State(initialValue: model)
        _gate = State(initialValue: CalendarScreenCommit(appState: appState, controller: controller, model: model))
    }

    private var calendar: Calendar { .current }
    private var day: Date { calendar.startOfDay(for: appState.calendarPageDay) }

    private var rangeKey: String {
        let range = CalendarScreenSpan.readRange(mode: model.mode, anchor: day, calendar: calendar)
        return "\(Int(range.start.timeIntervalSince1970))-\(Int(range.end.timeIntervalSince1970))"
    }

    private var data: CalendarScreenData {
        if let renderInput {
            return CalendarScreenData(
                inputs: renderInput.inputs(), allDayEvents: renderAllDay, recordedLanded: true, eventsLanded: true)
                .hiding(calendarIDs: model.hiddenCalendarIDs)
        }
        return (cache[rangeKey] ?? CalendarScreenData()).hiding(calendarIDs: model.hiddenCalendarIDs)
    }

    var body: some View {
        let _ = nowTick
        let now = renderNow ?? renderInput?.now ?? Date()
        GeometryReader { proxy in
            page(width: proxy.size.width, now: now)
        }
        .background(TranscriberTheme.backgroundBase)
        .dashboardReachesTopEdge()
        .task(id: "\(rangeKey)-\(model.reloadToken)") { await load() }
        .task(id: nowTick) { await tickMinute() }
        .onChange(of: day) { _, _ in
            model.clearChoice()
            model.isPickerOpen = false
            panel.close()
        }
    }

    // MARK: Layout

    private func page(width: CGFloat, now: Date) -> some View {
        let factor = TranscriberTheme.zoom.factor
        let folds = CalendarScreenLayout.columnFolds(
            pageWidth: width, factor: factor, railPulledOpen: sidebar?.isRailPulledOpen ?? false)
        let covers = CalendarPageLayout.paneCovers(pageWidth: width, factor: factor)
        let panelWidth = CalendarScreenLayout.drawnPanelWidth(
            stored: panelWidthPreview
                ?? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.calendarDetail),
            pageWidth: width, factor: factor)
        let columnWidth = folds ? 0 : rem(CalendarScreenLayout.columnWidth)
        let shows = CalendarScreenLayout.panelShows(
            request: model.panelRequest, hasChoice: model.panelContent != .idle, pageWidth: width,
            columnShows: !folds, panelWidth: panelWidth, factor: factor)
        let gridWidth = max(0, width - columnWidth - (shows && !covers ? panelWidth : 0))
        let span = CalendarScreenSpan.make(
            mode: model.mode, anchor: day, gridWidth: Double(gridWidth / factor), calendar: calendar)
        let context = CalendarScreenContext(
            appState: appState, controller: controller, model: model, gate: gate, span: span,
            data: data, now: now, calendar: calendar)
        let root = actionSections(context: context, panelShows: shows)

        return HStack(spacing: 0) {
            if !folds {
                columnView(context)
                    .frame(width: columnWidth)
                divider
            }
            VStack(spacing: 0) {
                head(context, folds: folds, panelShows: shows, root: root)
                Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
                CalendarScreenNoticeView(context: context)
                content(context)
                    .overlay(alignment: .topLeading) {
                        if folds && model.isColumnOpen { columnOverlay(context) }
                    }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if shows && !covers {
                divider
                panelView(context, width: panelWidth, pageWidth: width)
            }
        }
        .overlay(alignment: .trailing) {
            if shows && covers {
                panelView(context, width: width, pageWidth: width)
            }
        }
        .overlay(alignment: .topLeading) {
            if model.isPickerOpen { pickerOverlay(context) }
        }
        .overlay(alignment: .topTrailing) {
            if panel.isOpen { actionPanel(root: root) }
        }
        .overlay { CalendarScreenQuestionView(context: context) }
        .transcriberKeyMonitor(isActive: true, takesSideArrows: !panelResizeFocused, onTypeSelect: { text in
            guard !panel.isOpen,
                  let action = CalendarPageKeyLogic.action(
                    typedText: text, segment: model.mode.keySegment, pickerOpen: model.isPickerOpen) else { return false }
            return perform(action, context: context, root: root)
        }) { command, _ in
            if panel.isOpen { return handlePanelKey(command, root: root) }
            guard let action = CalendarPageKeyLogic.action(
                command: command, segment: model.mode.keySegment, pickerOpen: model.isPickerOpen,
                paneOpen: shows && model.panelContent != .idle) else { return false }
            return perform(action, context: context, root: root)
        }
    }

    private var divider: some View {
        TranscriberDivider(orientation: .vertical)
    }

    private func columnView(_ context: CalendarScreenContext) -> some View {
        CalendarScreenColumnView(context: context)
            .frame(maxHeight: .infinity)
            .background(TranscriberTheme.backgroundRaised)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(CalendarScreenCopy.columnAreaLabel)
    }

    private func head(_ context: CalendarScreenContext, folds: Bool, panelShows: Bool,
                      root: [TranscriberActionSection]) -> some View {
        CalendarScreenHead(
            title: context.span.anchor.formatted(.dateTime.month(.wide).year()),
            shortTitle: context.span.anchor.formatted(.dateTime.month(.abbreviated).year()),
            week: model.mode == .month ? nil : context.span.days.first.map {
                TranscriberCalendarLogic.weekNumber(of: $0, calendar: calendar)
            },
            mode: model.mode, foldsColumn: folds, columnOpen: model.isColumnOpen, panelShown: panelShows,
            onColumn: { model.isColumnOpen.toggle() },
            onTitle: { if folds { model.isPickerOpen.toggle() } },
            onAsk: { controller.showMeetingChatWindow() },
            onActions: { togglePanel() },
            onMode: { setMode($0) },
            onToday: { goToday(now: context.now) },
            onStep: { step($0) },
            onPanel: { togglePanelShown(panelShows) })
    }

    @ViewBuilder
    private func content(_ context: CalendarScreenContext) -> some View {
        if model.mode == .month {
            CalendarScreenMonthView(context: context)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            VStack(spacing: 0) {
                CalendarScreenStripView(context: context)
                CalendarScreenGridView(context: context)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private func columnOverlay(_ context: CalendarScreenContext) -> some View {
        ZStack(alignment: .topLeading) {
            clickAway { model.isColumnOpen = false }
            HStack(spacing: 0) {
                columnView(context)
                    .frame(width: rem(CalendarScreenLayout.columnWidth))
                divider
            }
            .transcriberElevation(.floating)
        }
    }

    /// The layer under something opened over the page, which a click beside it closes.
    private func clickAway(onDismiss: @escaping () -> Void) -> some View {
        Color.clear
            .contentShape(Rectangle())
            .onTapGesture { onDismiss() }
            .accessibilityHidden(true)
    }

    private func pickerOverlay(_ context: CalendarScreenContext) -> some View {
        ZStack(alignment: .topLeading) {
            clickAway { model.isPickerOpen = false }
            CalendarScreenTitlePickerView(context: context)
                .padding(.leading, rem(CalendarScreenLayout.headInset))
                .padding(.top, rem(CalendarScreenLayout.headHeight))
        }
    }

    private func panelView(_ context: CalendarScreenContext, width: CGFloat, pageWidth: CGFloat) -> some View {
        let factor = TranscriberTheme.zoom.factor
        let store = TranscriberPanelWidthStore.live
        return CalendarScreenPanelView(context: context)
            .frame(width: width)
            .frame(maxHeight: .infinity)
            .background(TranscriberTheme.backgroundRaised)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(CalendarScreenCopy.panelAreaLabel)
            .overlay(alignment: .leading) {
                if width < pageWidth {
                    TranscriberPanelWidthDivider(
                        value: width,
                        minimum: rem(CalendarScreenLayout.panelMinimumWidth),
                        maximum: rem(CalendarScreenLayout.panelMaximumWidth),
                        standard: rem(CalendarScreenLayout.panelWidth),
                        side: .trailing,
                        label: CalendarCopy.Page.detailPaneWidth,
                        onPreview: { drawn in
                            panelWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
                        },
                        onCommit: { drawn in
                            if factor > 0 {
                                store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.calendarDetail)
                            }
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
    }

    // MARK: Actions

    private func setMode(_ mode: CalendarScreenMode) {
        model.mode = mode
        model.clearChoice()
    }

    private func goToday(now: Date) {
        appState.calendarPageDay = calendar.startOfDay(for: now)
        model.askForToday()
    }

    /// One press of an arrow moves by what the view shows.
    private func step(_ direction: Int) {
        let component: Calendar.Component = model.mode == .month ? .month : .day
        let size: Int
        switch model.mode {
        case .day, .month: size = 1
        case .week: size = 7
        case .days: size = model.mode.wantedDays
        }
        guard let moved = calendar.date(byAdding: component, value: direction * size, to: day) else { return }
        appState.calendarPageDay = calendar.startOfDay(for: moved)
    }

    private func togglePanelShown(_ shows: Bool) {
        if shows { model.hidePanel() } else { model.showPanel() }
    }

    private func togglePanel() {
        if panel.isOpen {
            panel.close()
        } else {
            model.isPickerOpen = false
            panel.open()
        }
    }

    /// The keys the head names. The keys of the areas join with them.
    private func perform(_ action: CalendarPageKeyAction, context: CalendarScreenContext,
                         root: [TranscriberActionSection]) -> Bool {
        switch action {
        case .previousDay, .previousPeriod: step(-1)
        case .nextDay, .nextPeriod: step(1)
        case .moveChoice(let days):
            guard let moved = calendar.date(byAdding: .day, value: days, to: day) else { return false }
            appState.calendarPageDay = calendar.startOfDay(for: moved)
        case .goToday: goToday(now: context.now)
        case .toggleActions: togglePanel()
        case .ask: controller.showMeetingChatWindow()
        case .setSegment(let segment):
            switch segment {
            case .day: setMode(.day)
            case .week: setMode(.week)
            case .month: setMode(.month)
            }
        case .closePane: model.clearChoice()
        case .closePicker: model.isPickerOpen = false
        case .openDay: setMode(.day)
        case .joinNext, .openChosen, .commitPicker, .movePicker, .moveBlock: return false
        }
        return true
    }

    private func handlePanelKey(_ command: TranscriberListCommand, root: [TranscriberActionSection]) -> Bool {
        switch panel.handle(command, root: root) {
        case .ignored: return false
        case .used: return true
        case .run(let action): action.perform(); return true
        case .alternate(let alternate): alternate.perform(); return true
        }
    }

    private func actionPanel(root: [TranscriberActionSection]) -> some View {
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
                onRun: { action in panel.run(action)?.perform() }
            )
            .transcriberActionPanelInset()
        }
        .padding(.top, rem(CalendarScreenLayout.headHeight))
    }

    private func actionSections(context: CalendarScreenContext, panelShows: Bool) -> [TranscriberActionSection] {
        let mode = model.mode
        let previous: String
        let next: String
        switch mode {
        case .day, .days: (previous, next) = (CalendarCopy.Page.previousDay, CalendarCopy.Page.nextDay)
        case .week: (previous, next) = (CalendarCopy.Page.previousWeek, CalendarCopy.Page.nextWeek)
        case .month: (previous, next) = (CalendarCopy.Page.previousMonth, CalendarCopy.Page.nextMonth)
        }
        let calendarActions: [TranscriberAction] = [
            MeetingsActivityActions.ask(scope: .meetings) { controller.showMeetingChatWindow() },
            TranscriberAction(id: "previous", title: previous, symbol: "chevron.left", shortcut: .leftArrow) { step(-1) },
            TranscriberAction(id: "next", title: next, symbol: "chevron.right", shortcut: .rightArrow) { step(1) },
            TranscriberAction(id: "back-to-today", title: CalendarCopy.Page.backToToday, symbol: "arrow.uturn.backward",
                              shortcut: TranscriberShortcut("t", [])) { goToday(now: context.now) },
            TranscriberAction(id: "toggle-panel",
                              title: panelShows ? CalendarScreenCopy.hidePanel : CalendarScreenCopy.showPanel,
                              symbol: "sidebar.right") { togglePanelShown(panelShows) },
        ]
        var sections = [TranscriberActionSection(id: "calendar", title: CalendarCopy.Shared.calendar, actions: calendarActions)]
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(sidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return sections
    }

    // MARK: Loading

    private func tickMinute() async {
        guard renderNow == nil, renderInput == nil else { return }
        let seconds = calendar.component(.second, from: Date())
        try? await Task.sleep(for: .seconds(max(1, 60 - seconds)))
        guard !Task.isCancelled else { return }
        nowTick += 1
    }

    /// Reads the shown range once. The recorded meetings stand first, beside the events a reload
    /// already holds, and the account events and the series they name follow. A reload keeps the
    /// last content on screen until its replacement lands.
    private func load() async {
        guard renderInput == nil else { return }
        let key = rangeKey
        let token = model.reloadToken
        if cache[key] != nil, loadedTokens[key] == token { return }
        let range = CalendarScreenSpan.readRange(mode: model.mode, anchor: day, calendar: calendar)
        let databaseURL = controller.dictationStore.resolvedDatabaseURL
        async let answer = controller.calendarPageEvents(
            in: range, disabledIDs: Set(appState.config.disabledCalendarIDs))
        let recorded = await Task.detached(priority: .utility) {
            CalendarScreenStored(
                DictationStore(databaseURL: databaseURL), reading: { store in
                    (try? store.meetings(startingFrom: range.start, to: range.end)) ?? []
                })
        }.value
        guard !Task.isCancelled else { return }
        var held = cache[key] ?? CalendarScreenData()
        held.inputs = inputs(recorded: recorded, series: nil, events: held.inputs.events,
                             failures: held.inputs.failures)
        held.recordedLanded = true
        cache[key] = held

        let events = await answer
        guard !Task.isCancelled else { return }
        let eventIDs = Set(events.events.map(\.id))
        let seriesIDs = Set(events.events.compactMap { $0.resolvedCalendarOccurrence.seriesID })
        let series = await Task.detached(priority: .utility) {
            CalendarScreenStored(
                DictationStore(databaseURL: databaseURL), reading: { store in
                    (try? store.meetingsByCalendarEventIDs(eventIDs, seriesIDs: seriesIDs)) ?? []
                })
        }.value
        guard !Task.isCancelled else { return }
        cache[key] = CalendarScreenData(
            inputs: inputs(recorded: recorded, series: series, events: events.events, failures: events.failures),
            allDayEvents: events.allDayEvents, recordedLanded: true, eventsLanded: true)
        loadedTokens[key] = token
    }

    private func inputs(recorded: CalendarScreenStored, series: CalendarScreenStored?,
                        events: [UnifiedCalendarEvent], failures: [String]) -> CalendarPageInputs {
        CalendarPageInputs(
            recorded: recorded.meetings, seriesMeetings: series?.meetings ?? [], events: events,
            knownAs: appState.calendarMeetingNames,
            attendeesByMeeting: recorded.names.merging(series?.names ?? [:]) { first, _ in first },
            folderNamesByID: Dictionary(appState.folders.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first }),
            folderTree: appState.folders.map { (id: $0.id, parentID: $0.parentID) },
            summariesByMeeting: recorded.summaries.merging(series?.summaries ?? [:]) { first, _ in first },
            openTaskCountsByMeeting: recorded.taskCounts.merging(series?.taskCounts ?? [:]) { first, _ in first },
            playableRecordingPaths: recorded.playable.merging(series?.playable ?? [:]) { first, _ in first },
            joinDefault: appState.config.meetingJoinDefaultAction,
            isRecordingBusy: appState.isMeetingRecording || appState.isMeetingStarting,
            failures: failures)
    }
}

// MARK: - 3. STORED MEETINGS
/// Meetings from the store with what their blocks and panel show, all counted off the main
/// thread, so a month of meetings never stalls the page that draws it.
struct CalendarScreenStored: Sendable {
    var meetings: [MeetingRecord] = []
    var names: [Int64: [String]] = [:]
    var playable: [Int64: String] = [:]
    var summaries: [Int64: String] = [:]
    var taskCounts: [Int64: Int] = [:]

    init(_ store: DictationStore, reading: (DictationStore) -> [MeetingRecord]) {
        meetings = reading(store)
        for meeting in meetings {
            let people = (try? store.listMeetingParticipants(meetingID: meeting.id)) ?? []
            names[meeting.id] = people.map(\.displayName)
            if let path = meeting.savedRecordingPath, !path.isEmpty, FileManager.default.fileExists(atPath: path) {
                playable[meeting.id] = path
            }
            if let sentence = CalendarPageModel.summary(of: meeting.formattedNotes) {
                summaries[meeting.id] = sentence
            }
            taskCounts[meeting.id] = CalendarPageModel.openTasks(of: meeting).count
        }
    }
}
