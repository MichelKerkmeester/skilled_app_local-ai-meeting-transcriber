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
    static let columnMinimumWidth: CGFloat = 216
    static let columnMaximumWidth: CGFloat = 360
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

    /// A page narrower than this shows at most three day columns, so each has room for a title.
    static let fewDaysBelow: CGFloat = 520

    /// The room the grid counts its day columns in. A very narrow page offers that of three.
    static func roomForDays(_ gridWidth: CGFloat, pageWidth: CGFloat, factor: CGFloat) -> CGFloat {
        guard TranscriberPageGrid.isBelow(fewDaysBelow, width: pageWidth, factor: factor) else { return gridWidth }
        return min(gridWidth, (gutter + 3 * CGFloat(CalendarDayColumns.leastWidth)) * factor)
    }

    /// The panel stands beside the grid, or over the page in a narrow window. It shows by itself
    /// for a chosen item, and idle only where a whole week still fits beside it. The person's own
    /// press on its button goes before both. The standard widths decide, so pulling an edge never
    /// hides an area under the pointer.
    static func panelShows(
        request: Bool?, hasChoice: Bool, pageWidth: CGFloat, columnShows: Bool, factor: CGFloat
    ) -> Bool {
        if let request { return request }
        if hasChoice { return true }
        let column = columnShows ? columnWidth * factor : 0
        return pageWidth - column - panelWidth * factor >= weekWidth * factor
    }

    /// The most an area takes, in unzoomed points: its own limit, and less where a whole week
    /// would otherwise lose a day. `beside` is the drawn width of the area at the other side.
    /// Where a week does not fit in any case, only the limit counts.
    static func mostWidth(_ limit: CGFloat, least: CGFloat, beside: CGFloat, pageWidth: CGFloat, factor: CGFloat) -> CGFloat {
        guard factor > 0 else { return limit }
        let room = (pageWidth - beside) / factor - weekWidth
        return room >= least ? min(limit, room) : limit
    }

    /// The widest panel beside a column of `column` drawn points.
    static func mostPanelWidth(pageWidth: CGFloat, column: CGFloat, factor: CGFloat) -> CGFloat {
        mostWidth(panelMaximumWidth, least: panelMinimumWidth, beside: column, pageWidth: pageWidth, factor: factor)
    }

    /// The widest column. A panel beside it gives way down to its least width.
    static func mostColumnWidth(pageWidth: CGFloat, besidePanel: Bool, factor: CGFloat) -> CGFloat {
        mostWidth(columnMaximumWidth, least: columnMinimumWidth, beside: besidePanel ? panelMinimumWidth * factor : 0,
                  pageWidth: pageWidth, factor: factor)
    }

    /// The panel's drawn width: the remembered one inside its limits, else the standard one,
    /// and never more than the page.
    static func drawnPanelWidth(stored: CGFloat?, pageWidth: CGFloat, column: CGFloat = 0, factor: CGFloat) -> CGFloat {
        let most = mostPanelWidth(pageWidth: pageWidth, column: column, factor: factor)
        return min(min(max(stored ?? panelWidth, panelMinimumWidth), most) * factor, pageWidth)
    }

    /// The column's drawn width, by the same rule.
    static func drawnColumnWidth(stored: CGFloat?, pageWidth: CGFloat, besidePanel: Bool, factor: CGFloat) -> CGFloat {
        let most = mostColumnWidth(pageWidth: pageWidth, besidePanel: besidePanel, factor: factor)
        return min(max(stored ?? columnWidth, columnMinimumWidth), most) * factor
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
    @Environment(\.calendarScreenInitialChoice) private var initialChoice
    @Environment(DashboardSidebarPresentation.self) private var sidebar: DashboardSidebarPresentation?

    @State private var model: CalendarScreenModel
    @State private var gate: CalendarScreenCommit
    @State private var cache: [String: CalendarScreenData] = [:]
    @State private var loadedTokens: [String: Int] = [:]
    @State private var nowTick = 0
    @State private var panel = TranscriberActionPanelState()
    @State private var panelWidthPreview: CGFloat? = nil
    @State private var panelResizeFocused = false
    @State private var columnWidthPreview: CGFloat? = nil
    @State private var columnResizeFocused = false

    /// Tests hand in a model of their own, so they never read or write stored choices, and a
    /// picture hands in a gate that already holds its question.
    init(
        appState: AppState, controller: TranscriberController, model: CalendarScreenModel? = nil,
        gate: CalendarScreenCommit? = nil
    ) {
        self.appState = appState
        self.controller = controller
        let model = model ?? CalendarScreenModel(linksOnlySetting: appState.config.calendarMeetingLinksOnly)
        _model = State(initialValue: model)
        _gate = State(initialValue: gate
            ?? CalendarScreenCommit(appState: appState, controller: controller, model: model))
    }

    private var calendar: Calendar { .current }
    private var day: Date { calendar.startOfDay(for: appState.calendarPageDay) }

    private var rangeKey: String {
        let range = CalendarScreenSpan.readRange(mode: model.mode, anchor: day, calendar: calendar)
        return "\(Int(range.start.timeIntervalSince1970))-\(Int(range.end.timeIntervalSince1970))"
    }

    private var data: CalendarScreenData {
        // The page reads a calendar only while it shows it here; the same set filters what a
        // fixture render draws, so a picture never shows a hidden calendar either.
        let pageHidden = model.pageHiddenCalendarIDs(offInSettings: Set(appState.config.disabledCalendarIDs))
        if let renderInput {
            return CalendarScreenData(
                inputs: renderInput.inputs(), allDayEvents: renderAllDay, hiddenEventCount: renderInput.hiddenEventCount,
                recordedLanded: true, eventsLanded: true)
                .hiding(calendarIDs: pageHidden)
        }
        return (cache[rangeKey] ?? CalendarScreenData()).hiding(calendarIDs: pageHidden)
    }

    var body: some View {
        let _ = PerformanceCounters.count(.calendarPageDrawing, scope: model.drag.scope)
        let _ = nowTick
        let now = renderNow ?? renderInput?.now ?? Date()
        GeometryReader { proxy in
            page(width: proxy.size.width, now: now)
        }
        .background(TranscriberTheme.backgroundBase)
        .dashboardReachesTopEdge()
        .onAppear {
            // A fixture render opens the page on the item it names; the app itself opens on nothing chosen.
            if let initialChoice { model.choose(initialChoice) }
        }
        .task(id: "\(rangeKey)-\(model.reloadToken)") { await load() }
        .onChange(of: appState.calendarAccounts) { _, _ in model.reload() }
        .onChange(of: appState.calendarAccountWriteConsent) { _, _ in model.reload() }
        .task(id: nowTick) { await tickMinute() }
        .onChange(of: day) { _, day in
            // Another day forgets the chosen item, unless the choice is that day itself. A form
            // stays, so another week can be looked at while it is filled in.
            if case .day(let chosen) = model.panelContent, calendar.isDate(chosen, inSameDayAs: day) {} else if !model.holdsDraft {
                model.clearChoice()
            }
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
        let columnStands = !folds && !model.isColumnHidden
        let shows = CalendarScreenLayout.panelShows(
            request: model.panelRequest, hasChoice: model.panelContent != .idle, pageWidth: width,
            columnShows: columnStands, factor: factor)
        let widths = TranscriberPanelWidthStore.live
        let drawnColumn = CalendarScreenLayout.drawnColumnWidth(
            stored: columnWidthPreview ?? widths.storedWidth(panel: TranscriberPanelWidthID.calendarColumn),
            pageWidth: width, besidePanel: shows && !covers, factor: factor)
        let columnWidth = columnStands ? drawnColumn : 0
        let panelWidth = CalendarScreenLayout.drawnPanelWidth(
            stored: panelWidthPreview ?? widths.storedWidth(panel: TranscriberPanelWidthID.calendarDetail),
            pageWidth: width, column: columnWidth, factor: factor)
        let mostColumn = CalendarScreenLayout.mostColumnWidth(
            pageWidth: width, besidePanel: shows && !covers, factor: factor) * factor
        let mostPanel = CalendarScreenLayout.mostPanelWidth(
            pageWidth: width, column: columnWidth, factor: factor) * factor
        let gridWidth = max(0, width - columnWidth - (shows && !covers ? panelWidth : 0))
        let span = CalendarScreenSpan.make(
            mode: model.mode, anchor: day,
            gridWidth: Double(CalendarScreenLayout.roomForDays(gridWidth, pageWidth: width, factor: factor) / factor),
            calendar: calendar)
        let data = self.data
        /// The days of the page, built once per drawing and handed to the head, the actions and
        /// the day head. The grid builds its own days with the standing draft block, which stays
        /// only there, so a press that lands a proposal redraws it at once even on its own.
        let days = CalendarScreenGridModel.days(
            span.days, inputs: data.inputs, now: now, proposals: model.pending, draft: nil, calendar: calendar)
        let context = CalendarScreenContext(
            appState: appState, controller: controller, model: model, gate: gate, span: span,
            data: data, now: now, calendar: calendar, columnFolds: folds, panelShows: shows, panelCovers: covers)
        let columnShows = columnStands || (folds && model.isColumnOpen)
        let root = actionSections(context: context, days: days, folds: folds, columnShows: columnShows, panelShows: shows,
                                  panelCovers: covers)

        return HStack(spacing: 0) {
            if columnStands {
                resizableColumn(context, width: columnWidth, most: mostColumn)
                    // The edge hangs over the grid beside it.
                    .zIndex(TranscriberLayer.raised.zIndex)
                divider
            }
            VStack(spacing: 0) {
                head(context, days: days, folds: folds, columnShows: columnShows, panelShows: shows, panelCovers: covers)
                Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
                CalendarScreenNoticeView(context: context)
                content(context, days: days)
                    .overlay(alignment: .topLeading) {
                        if folds && model.isColumnOpen { columnOverlay(context, width: drawnColumn) }
                    }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            if shows && !covers {
                divider
                panelView(context, width: panelWidth, most: mostPanel, pageWidth: width)
            }
        }
        // The offered width, not the head's minimum, places a covering panel and its dialog.
        .frame(minWidth: width, maxWidth: width, maxHeight: .infinity)
        .overlay(alignment: .trailing) {
            if shows && covers {
                panelView(context, width: width, most: width, pageWidth: width)
            }
        }
        .overlay(alignment: .topLeading) {
            if model.isPickerOpen { pickerOverlay(context) }
        }
        .overlay(alignment: .topTrailing) {
            if panel.isOpen { actionPanel(root: root) }
        }
        .overlay { CalendarScreenQuestionView(context: context) }
        .transcriberKeyMonitor(isActive: true, takesSideArrows: !panelResizeFocused && !columnResizeFocused,
                               takesDelete: true, typedSymbols: CalendarScreenKeyLogic.typedSymbols,
                               onTypeSelect: { text in
            // A stray letter must not switch the view under a form that is being filled in.
            guard !panel.isOpen, !model.holdsDraft,
                  let action = CalendarScreenKeyLogic.action(
                    typedText: text, mode: model.mode, pickerOpen: model.isPickerOpen) else { return false }
            return perform(action, context: context, root: root)
        }) { command, focus in
            // Escape puts a dragged block back only when no write is running; a running write
            // makes every trigger wait, Escape included.
            if command == .escape, gate.isWriting != true, model.drag.cancel() { return true }
            if panel.isOpen { return handlePanelKey(command, root: root) }
            guard let action = CalendarScreenKeyLogic.action(
                command: command, focus: focus,
                mode: model.mode, pickerOpen: model.isPickerOpen,
                paneOpen: shows && model.panelContent != .idle) else { return false }
            return perform(action, context: context, root: root)
        }
    }

    private var divider: some View {
        TranscriberDivider(orientation: .vertical)
    }

    private func columnView(_ context: CalendarScreenContext, width: CGFloat) -> some View {
        CalendarScreenColumnView(context: context, width: width)
            .frame(width: width)
            .frame(maxHeight: .infinity)
            .background(TranscriberTheme.backgroundRaised)
            .accessibilityElement(children: .contain)
            .accessibilityLabel(CalendarScreenCopy.columnAreaLabel)
    }

    /// The column beside the grid with the edge that pulls it wider or narrower.
    private func resizableColumn(_ context: CalendarScreenContext, width: CGFloat, most: CGFloat) -> some View {
        let factor = TranscriberTheme.zoom.factor
        let store = TranscriberPanelWidthStore.live
        return columnView(context, width: width)
            .overlay(alignment: .trailing) {
                TranscriberPanelWidthDivider(
                    value: width,
                    minimum: rem(CalendarScreenLayout.columnMinimumWidth),
                    maximum: most,
                    standard: rem(CalendarScreenLayout.columnWidth),
                    side: .leading,
                    label: CalendarScreenCopy.columnWidth,
                    onPreview: { drawn in
                        columnWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
                    },
                    onCommit: { drawn in
                        if factor > 0 { store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.calendarColumn) }
                        columnWidthPreview = nil
                    },
                    onReset: {
                        store.clear(panel: TranscriberPanelWidthID.calendarColumn)
                        columnWidthPreview = nil
                    },
                    onFocusChange: { columnResizeFocused = $0 })
                .offset(x: rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
            }
            .onDisappear { columnResizeFocused = false }
    }

    private func head(_ context: CalendarScreenContext, days: [CalendarScreenGridDay], folds: Bool, columnShows: Bool,
                      panelShows: Bool, panelCovers: Bool) -> some View {
        CalendarScreenHead(
            title: context.span.anchor.formatted(.dateTime.month(.wide).year()),
            shortTitle: context.span.anchor.formatted(.dateTime.month(.abbreviated).year()),
            week: model.mode == .month ? nil : context.span.days.first.map {
                TranscriberCalendarLogic.weekNumber(of: $0, calendar: calendar)
            },
            mode: model.mode, shownDays: context.span.days.count, columnShown: columnShows, panelShown: panelShows,
            join: headJoin(context, days: days, panelShows: panelShows),
            onNewEvent: { CalendarScreenActions(context: context).newEvent() },
            onColumn: { toggleColumn(folds: folds) },
            onTitle: { if !columnShows || folds { model.isPickerOpen.toggle() } },
            onAsk: { controller.showMeetingChatWindow() },
            onActions: { togglePanel() },
            onMode: { setMode($0) },
            onToday: { goToday(now: context.now) },
            onStep: { step($0) },
            onPanel: { togglePanelShown(panelShows, covers: panelCovers) })
    }

    /// A week or month without its panel has no join button of its own, so the head shows one.
    /// A day shows it on the block.
    private func headJoin(_ context: CalendarScreenContext, days: [CalendarScreenGridDay],
                          panelShows: Bool) -> CalendarScreenHead.Join? {
        let actions = CalendarScreenActions(context: context)
        guard model.mode != .day, !panelShows, let event = actions.headJoinable(among: days) else { return nil }
        return CalendarScreenHead.Join(
            help: CalendarScreenCopy.joinHelp(actions.primaryLabel(event), event.title)) { actions.join(event) }
    }

    @ViewBuilder
    private func content(_ context: CalendarScreenContext, days: [CalendarScreenGridDay]) -> some View {
        if model.mode == .month {
            CalendarScreenMonthView(context: context)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        } else {
            VStack(spacing: 0) {
                // The day names stand over the all day bars as well as over the hours.
                CalendarScreenDayHeadView(context: context, days: days)
                Rectangle().fill(TranscriberTheme.listHairline).frame(height: TranscriberTheme.hairline)
                    .accessibilityHidden(true)
                CalendarScreenStripView(context: context)
                CalendarScreenGridView(context: context, showsHead: false)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }

    private func columnOverlay(_ context: CalendarScreenContext, width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            clickAway { model.isColumnOpen = false }
            HStack(spacing: 0) {
                columnView(context, width: width)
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

    private func panelView(_ context: CalendarScreenContext, width: CGFloat, most: CGFloat, pageWidth: CGFloat) -> some View {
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
                        maximum: most,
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
        let hadDraft = model.holdsDraft
        model.chooseMode(mode)
        if !hadDraft { model.clearChoice() }
    }

    private func goToday(now: Date) {
        model.trigger(.chooseOther, destination: .today(calendar.startOfDay(for: now)))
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

    private func togglePanelShown(_ shows: Bool, covers: Bool) {
        if shows { model.hidePanel(remembers: !covers) } else { model.showPanel() }
    }

    /// Beside the grid the choice is kept. In a narrow window the column only opens over the grid.
    private func toggleColumn(folds: Bool) {
        if folds {
            model.isColumnOpen.toggle()
        } else {
            model.isPickerOpen = false
            model.setColumnHidden(!model.isColumnHidden)
        }
    }

    private func togglePanel() {
        if panel.isOpen {
            panel.close()
        } else {
            model.isPickerOpen = false
            panel.open()
        }
    }

    /// False gives the key back to the window.
    private func perform(_ action: CalendarScreenKeyAction, context: CalendarScreenContext,
                         root: [TranscriberActionSection]) -> Bool {
        let actions = CalendarScreenActions(context: context)
        // Keys that were already held out of a filled form stay held out. Pointer choices, day
        // picks and the side nav go through the save rule instead; this guard is not their path.
        if context.model.holdsDraft {
            switch action {
            case .chooseBlock, .delete, .move, .lengthen,
                 .shared(.previousDay), .shared(.nextDay), .shared(.previousPeriod), .shared(.nextPeriod),
                 .shared(.moveChoice): return false
            default: break
            }
        }
        switch action {
        case .shared(let shared): return perform(shared, context: context)
        case .newEvent: actions.newEvent()
        case .step(let direction): step(direction)
        case .days(let count): setMode(count == 1 ? .day : .days(count))
        case .search: showSearch(context)
        case .shortcuts: togglePanel()
        case .toggleColumn: toggleColumn(folds: context.columnFolds)
        case .togglePanel: togglePanelShown(context.panelShows, covers: context.panelCovers)
        case .delete: return actions.delete()
        case .chooseBlock(let forward): actions.chooseBlock(forward: forward)
        case .move(let minutes, let days): return actions.move(minutes: minutes, days: days)
        case .lengthen(let minutes): return actions.lengthen(minutes: minutes)
        }
        return true
    }

    private func perform(_ action: CalendarPageKeyAction, context: CalendarScreenContext) -> Bool {
        let actions = CalendarScreenActions(context: context)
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
        case .closePane: model.dismissChoice()
        case .closePicker: model.isPickerOpen = false
        case .openDay: setMode(.day)
        case .openChosen: return actions.openChosen()
        case .joinNext: return actions.joinNext()
        case .movePicker(let days):
            guard let moved = calendar.date(byAdding: .day, value: days, to: model.pickerDay ?? day) else { return false }
            model.pickerDay = calendar.startOfDay(for: moved)
        case .commitPicker:
            appState.calendarPageDay = model.pickerDay ?? day
            model.isPickerOpen = false
        case .moveBlock(let forward): actions.chooseBlock(forward: forward)
        }
        return true
    }

    private func showSearch(_ context: CalendarScreenContext) {
        if context.columnFolds {
            model.isColumnOpen = true
        } else if model.isColumnHidden {
            model.setColumnHidden(false)
        }
        model.wantsSearch = true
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

    private func actionSections(context: CalendarScreenContext, days: [CalendarScreenGridDay], folds: Bool,
                                columnShows: Bool, panelShows: Bool,
                                panelCovers: Bool) -> [TranscriberActionSection] {
        let mode = model.mode
        let previous: String
        let next: String
        switch mode {
        case .day, .days: (previous, next) = (CalendarCopy.Page.previousDay, CalendarCopy.Page.nextDay)
        case .week: (previous, next) = (CalendarCopy.Page.previousWeek, CalendarCopy.Page.nextWeek)
        case .month: (previous, next) = (CalendarCopy.Page.previousMonth, CalendarCopy.Page.nextMonth)
        }
        var calendarActions: [TranscriberAction] = [
            MeetingsActivityActions.ask(scope: .meetings) { controller.showMeetingChatWindow() },
            TranscriberAction(id: "previous", title: previous, symbol: "chevron.left", shortcut: .leftArrow) { step(-1) },
            TranscriberAction(id: "next", title: next, symbol: "chevron.right", shortcut: .rightArrow) { step(1) },
            TranscriberAction(id: "back-to-today", title: CalendarCopy.Page.backToToday, symbol: "arrow.uturn.backward",
                              shortcut: TranscriberShortcut("t", [])) { goToday(now: context.now) },
            TranscriberAction(id: "toggle-column",
                              title: columnShows ? CalendarScreenCopy.hideColumn : CalendarScreenCopy.showColumn,
                              symbol: "sidebar.left") { toggleColumn(folds: folds) },
            TranscriberAction(id: "toggle-panel",
                              title: panelShows ? CalendarScreenCopy.hidePanel : CalendarScreenCopy.showPanel,
                              symbol: "sidebar.right") { togglePanelShown(panelShows, covers: panelCovers) },
        ]
        let actions = CalendarScreenActions(context: context)
        let blocks = actions.blocks(among: days)
        // The page's own switch for events without a meeting, the same row the column shows.
        // It carries no key. One stable symbol keeps the title beside its neighbours, and the
        // chosen mark draws the single tick.
        var eventsWithoutMeetingRow = TranscriberAction(
            id: "events-without-meeting", title: CalendarScreenColumnCopy.showEventsWithoutMeeting,
            symbol: "eye") {
            model.setEventsWithoutMeeting(!model.showsEventsWithoutMeeting)
            model.reload()
        }
        eventsWithoutMeetingRow.isChosen = model.showsEventsWithoutMeeting
        calendarActions += [
            TranscriberAction(id: "new-event", title: CalendarScreenCopy.newEvent, symbol: "square.and.pencil",
                              shortcut: TranscriberShortcut("c")) { actions.newEvent() },
            TranscriberAction(id: "choose-day", title: CalendarCopy.Page.chooseADay, symbol: "calendar") {
                model.isPickerOpen = true
            },
            TranscriberAction(id: "search-calendar", title: CalendarScreenCopy.search, symbol: "magnifyingglass",
                              shortcut: TranscriberShortcut("/")) { showSearch(context) },
            eventsWithoutMeetingRow,
            TranscriberAction(id: "view-day", title: CalendarScreenCopy.day, symbol: "calendar",
                              shortcut: TranscriberShortcut("d")) { setMode(.day) },
            TranscriberAction(id: "view-week", title: CalendarScreenCopy.week, symbol: "calendar",
                              shortcut: TranscriberShortcut("w")) { setMode(.week) },
            TranscriberAction(id: "view-month", title: CalendarScreenCopy.month, symbol: "calendar",
                              shortcut: TranscriberShortcut("m")) { setMode(.month) },
        ]
        if mode == .month {
            calendarActions.append(TranscriberAction(
                id: "open-day", title: CalendarScreenCopy.openDay, symbol: "arrow.up.forward",
                shortcut: TranscriberShortcut(key: .returnKey)) { setMode(.day) })
        } else {
            calendarActions += [
                TranscriberAction(id: "open-chosen", title: CalendarScreenCopy.openChosen, symbol: "arrow.up.forward",
                                  shortcut: TranscriberShortcut(key: .returnKey)) { actions.openChosen() },
            ]
        }
        // One row per move, carrying both keys: the arrow and the letter that do the same thing.
        calendarActions += [
            TranscriberAction(id: "choose-next", title: CalendarScreenCopy.chooseNext, symbol: "chevron.down",
                              shortcut: .downArrow, secondShortcut: TranscriberShortcut("n")) {
                actions.chooseBlock(forward: true)
            },
            TranscriberAction(id: "choose-previous", title: CalendarScreenCopy.choosePrevious, symbol: "chevron.up",
                              shortcut: .upArrow, secondShortcut: TranscriberShortcut("b")) {
                actions.chooseBlock(forward: false)
            },
        ]
        if let next = actions.nextJoin(among: blocks) {
            calendarActions.append(TranscriberAction(
                id: "join-next", title: next.meetingURL == nil ? actions.primaryLabel(next) : CalendarScreenCopy.joinNext,
                symbol: "video",
                shortcut: TranscriberShortcut("t", .command)) { actions.joinNext() })
        }
        if gate.canUndo {
            calendarActions.append(TranscriberAction(
                id: "undo", title: CalendarQuestionCopy.undo, symbol: "arrow.uturn.backward",
                shortcut: TranscriberShortcut("z", .command)) { gate.undo() })
        }
        var sections = actions.chosenSections(among: blocks)
        sections.append(TranscriberActionSection(
            id: "calendar", title: CalendarCopy.Shared.calendar, actions: calendarActions))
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
        model.refreshKeptEvents(now: Date())
        // The meetings of the range name the events that always show, read lightly and off the
        // main thread, before the calendar read starts.
        let plain = await Task.detached(priority: .utility) { () -> [MeetingRecord] in
            let store = DictationStore(databaseURL: databaseURL)
            return (try? store.meetings(startingFrom: range.start, to: range.end, excludingPending: true)) ?? []
        }.value
        guard !Task.isCancelled else { return }
        let namedKeys = CalendarScreenEventRules.namedKeys(meetings: plain)
        let pageHidden = model.pageHiddenCalendarIDs(offInSettings: Set(appState.config.disabledCalendarIDs))
        async let answer = controller.calendarPageEvents(
            in: range, disabledIDs: pageHidden,
            linksOnly: !model.showsEventsWithoutMeeting,
            alwaysShownKeys: namedKeys.union(model.keptEventKeys),
            prefersSettingsOnCopies: true,
            countsHiddenEvents: true)
        let recorded = await Task.detached(priority: .utility) {
            CalendarScreenStored(DictationStore(databaseURL: databaseURL), meetings: plain)
        }.value
        guard !Task.isCancelled else { return }
        var held = cache[key] ?? CalendarScreenData()
        held.inputs = inputs(recorded: recorded, series: nil, events: held.inputs.events,
                             failures: held.inputs.failures, plainEventKeys: held.inputs.plainEventKeys)
        held.recordedLanded = true
        cache[key] = held

        let events = await answer
        guard !Task.isCancelled else { return }
        let eventIDs = Set(events.events.map(\.id))
        let seriesIDs = Set(events.events.compactMap { $0.resolvedCalendarOccurrence.seriesID })
        let series = await Task.detached(priority: .utility) {
            CalendarScreenStored(
                DictationStore(databaseURL: databaseURL), reading: { store in
                    (try? store.meetingsByCalendarEventIDs(eventIDs, seriesIDs: seriesIDs, excludingPending: true)) ?? []
                })
        }.value
        guard !Task.isCancelled else { return }
        let plainKeys = CalendarScreenEventRules.plainEventKeys(events: events.events, namedKeys: namedKeys)
        cache[key] = CalendarScreenData(
            inputs: inputs(recorded: recorded, series: series, events: events.events,
                           failures: events.failures, plainEventKeys: plainKeys),
            allDayEvents: events.allDayEvents, hiddenEventCount: events.hiddenEventCount,
            recordedLanded: true, eventsLanded: true)
        loadedTokens[key] = token
    }

    private func inputs(recorded: CalendarScreenStored, series: CalendarScreenStored?,
                        events: [UnifiedCalendarEvent], failures: [String],
                        plainEventKeys: Set<String> = []) -> CalendarPageInputs {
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
            failures: failures,
            plainEventKeys: plainEventKeys)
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
        self.init(store, meetings: reading(store))
    }

    /// Builds from meetings already read, so the range's light read and this count share one query.
    init(_ store: DictationStore, meetings: [MeetingRecord]) {
        self.meetings = meetings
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
