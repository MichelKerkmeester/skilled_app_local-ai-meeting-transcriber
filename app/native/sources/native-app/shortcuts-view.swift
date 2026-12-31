// ───────────────────────────────────────────────────────────────
// MODULE: Shortcuts View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import SwiftUI
import AppKit
import TranscriberCore

// MARK: - 2. SHORTCUTS VIEW
/// Every shortcut of the app grouped by area: the Settings page's search field and the All,
/// Changed and Free filters narrow the rows, the four global shortcuts record, clear and add
/// in their own row, the fixed keys stand marked as fixed, and the delays and options stand
/// under Options. A click or Return records, Escape cancels and Delete clears, and Command-K
/// holds Reset to default and the rest.
struct ShortcutsView: View {
    let appState: AppState
    let controller: TranscriberController
    var pageQuery: Binding<String>? = nil
    /// Puts the caret in the page's field, unless a recording holds the keys.
    var focusSearch: @MainActor () -> Void = {}
    /// The settings that match the page's query, listed under the matching shortcuts.
    var settingsMatches: SettingsSectionMatches? = nil
    /// The dashboard sidebar the Command-K panel offers to show or hide. Absent outside the
    /// dashboard, so a page drawn on its own lists no sidebar row.
    @Environment(DashboardSidebarPresentation.self) private var dashboardSidebar: DashboardSidebarPresentation?
    @Environment(\.shortcutsRenderPreview) private var renderPreview
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.settingsKeyOwner) private var keyOwner
    @Environment(\.settingsSectionFocusRequest) private var sectionFocusRequest
    @State private var presentationCatalog = SettingsPresentationCatalog()
    @State private var permissionMonitoringClientID = UUID()
    @State private var activationDelayResetRevision = 0
    @State private var recorder = HotkeyShortcutRecorder()
    @State private var messages: [ShortcutAssignment: String] = [:]
    /// The save still landing, held by the controller past this page.
    private var pendingShortcut: ShortcutPendingCommit? { controller.shortcutCommits.pending }
    @State private var list = ActivityListModel()
    /// What the table decides from the page width, kept so a resize step inside one class and
    /// one whole point writes nothing and builds no row again.
    @State private var widthDecisions = ShortcutsTableWidthDecisions.decided(width: 0)
    /// The query of a view drawn on its own, which brings its own field.
    @State private var ownQuery = ""
    private var search: String {
        get { queryBinding.wrappedValue }
        nonmutating set { queryBinding.wrappedValue = newValue }
    }
    private var queryBinding: Binding<String> { pageQuery ?? $ownQuery }
    /// The row to keep selected when the screen itself clears the search to show it.
    @State private var heldSelection: String?
    /// Which rows the filters list for this visit of the page.
    @State private var filter: ShortcutsFilter = .all
    /// Reset all waits for its confirmation, so one press never drops every own key.
    @State private var confirmsResetAll = false
    @State private var previewRecording: ShortcutsRenderPreview?
    @State private var settingError: String?
    /// The saved sidebar layout. A move reorders the View menu, so the page reads the menu again.
    @AppStorage(SidebarLayout.preferenceKey) private var savedSidebarLayout = ""

    /// Everything the keys, the panel, the rows and the bar read from one render.
    private struct TableState {
        let sections: [ShortcutsTableSection]
        let order: [String]
        /// The rows the selection can stand on: fixed rows are read, not chosen.
        let selectable: [String]
        let selection: String?
        let entry: ShortcutsTableEntry?
        let conflicts: [ShortcutAssignment: String]
        let conflictSummary: ShortcutConflictSummary
        let root: [TranscriberActionSection]
        let showsOptions: Bool
        let filter: ShortcutsFilter
        /// Every row of the table while the search or the filter narrows it, or nil at rest.
        let totalCount: Int?
        /// The settings definitions shared by the rows, the panel and the controls.
        let definitions: [TranscriberSetting]
        /// The grants, read once for the page. Until the window has its own reading, each read
        /// asks the system, which every row would otherwise wait for.
        let permissions: OnboardingPermissionSnapshot
    }

    private var menu: NSMenu? { ShortcutsMenuSource.mainMenu }

    private func tableState(definitions: [TranscriberSetting]) -> TableState {
        let config = appState.config
        let entries = ShortcutsTableLogic.entries(config: config, menu: menu)
        let sections = ShortcutsTableLogic.sections(entries, query: search, config: config, filter: filter)
        let order = sections.flatMap { $0.entries.map(\.id) }
        let selectable = ShortcutsTableLogic.selectableRowIDs(in: sections)
        let selection = list.selection.flatMap { selectable.contains($0) ? $0 : nil } ?? selectable.first
        let entry = sections.lazy.flatMap(\.entries).first { $0.id == selection }
        var conflicts: [ShortcutAssignment: String] = [:]
        for assignment in ShortcutAssignment.tableOrder {
            conflicts[assignment] = ShortcutConflictLogic.note(for: assignment, config: config, menu: menu)
        }
        let showsOptions = optionTexts.contains(where: optionMatches)
        let conflictSummary = ShortcutConflictLogic.summary(config: config, menu: menu)
        return TableState(sections: sections, order: order, selectable: selectable, selection: selection, entry: entry,
                          conflicts: conflicts, conflictSummary: conflictSummary,
                          root: actionSections(entry, definitions: definitions),
                          showsOptions: showsOptions,
                          filter: filter,
                          totalCount: search.allSatisfy(\.isWhitespace) && filter == .all ? nil : entries.count,
                          definitions: definitions,
                          permissions: appState.interactionPermissionSnapshot?.onboardingSnapshot
                              ?? controller.liveOnboardingPermissionSnapshot())
    }

    var body: some View {
        // Build once for this surface; Observation refreshes dynamic choices.
        let _ = appState.config
        let _ = savedSidebarLayout
        let definitions = presentationCatalog.definitions(for: controller)
        let state = tableState(definitions: definitions)
        return content(state)
            .environment(\.transcriberSettingDefinitions, state.definitions)
            .transcriberDialog(isPresented: Binding(get: { settingError != nil }, set: { if !$0 { settingError = nil } }),
                               title: ShortcutsCopy.Alert.settingFailed, message: settingError ?? "", glyph: .failure,
                               actions: [.init(title: ShortcutsCopy.Alert.close) { settingError = nil }])
    }

    private func content(_ state: TableState) -> some View {
        // The search field of the Settings page filters the rows, and the head above them
        // holds the title, the conflict count and the filters in the page bar form the panes use.
        VStack(spacing: 0) {
            shortcutsHead(state)
            // A filter with no row in its scope empties the page, Options included, so its
            // empty text stands; a search empties it only when no Option row matches either.
            if state.sections.isEmpty && (state.filter != .all || !state.showsOptions) {
                noResults(state)
            } else {
                tableScroll(state, width: widthDecisions.width, compact: widthDecisions.compact)
                    .onGeometryChange(for: ShortcutsTableWidthDecisions.self) { proxy in
                        ShortcutsTableWidthDecisions.decided(width: proxy.size.width)
                    } action: { decisions in
                        widthDecisions = decisions
                    }
                    // The breakpoint scales with the zoom, so a zoom step can cross it at an
                    // unchanged width.
                    .onChange(of: TranscriberTheme.zoom.factor) { _, factor in
                        widthDecisions = ShortcutsTableWidthDecisions.decided(width: widthDecisions.width, factor: factor)
                    }
            }
        }
        .background(TranscriberTheme.backgroundBase)
        .environment(\.settingsGroupStyle, .form)
        .transcriberDialog(isPresented: $confirmsResetAll, title: ShortcutsCopy.Reset.dialogTitle,
                           message: ShortcutsCopy.Reset.message, actions: [
            .init(title: ShortcutsCopy.Reset.resetAll, role: .destructive) { resetAll() },
            .cancel(ShortcutsCopy.cancel),
        ])
        .preference(key: SettingsSectionMatchesNothingKey.self,
                    value: state.sections.isEmpty && (state.filter != .all || (!search.isEmpty && !state.showsOptions)))
        .settingsSectionActions(state.root, capturesKeys: displayedRecording != nil)
        .settingsSectionBar(sectionBar(state))
        .transcriberKeyMonitor(isActive: recordingTarget == nil && keyOwner == .section) { command, focus in
            handle(command, focus: focus, state: state)
        }
        .onChange(of: search) { _, _ in
            list.selection = ShortcutsTableLogic.selectionAfterSearchEdit(
                current: list.selection, held: heldSelection, capturing: recorder.target != nil)
            heldSelection = nil
        }
        .onChange(of: sectionFocusRequest) { _, _ in focusSearch() }
        .onAppear {
            controller.beginInteractionPermissionMonitoring(clientID: permissionMonitoringClientID)
            // A reading that is already there is not reported as a change, so it is read here.
            reconcilePushToTalkState(permissions: appState.interactionPermissionSnapshot?.onboardingSnapshot)
            reconcileIndependentShortcutState()
            // A drawn search shows its words at rest rather than selected in a focused field.
            if renderPreview?.query.isEmpty ?? true { focusSearch() }
            if let renderPreview {
                filter = renderPreview.filter
                if !renderPreview.query.isEmpty, renderPreview.query != search {
                    // Filling the field is an edit like any other, so the chosen row is held through it.
                    heldSelection = renderPreview.selection
                    search = renderPreview.query
                }
                list.selection = renderPreview.selection
                previewRecording = renderPreview.recording == nil && renderPreview.saving == nil ? nil : renderPreview
                // A drawn capture scrolls its row whole into view, so the prompt and the saving word show.
                if renderPreview.recording != nil || renderPreview.saving != nil, let selection = renderPreview.selection {
                    list.scrollTarget = selection
                }
            }
        }
        .onChange(of: appState.interactionPermissionSnapshot) { _, snapshot in
            guard let snapshot else { return }
            reconcilePushToTalkState(permissions: snapshot.onboardingSnapshot)
            reconcileIndependentShortcutState()
        }
        .onChange(of: appState.config.enablePushToTalk) { _, enabled in
            if !enabled, recordingTarget == .dictation { stopRecording() }
        }
        .onChange(of: appState.config.enableComputerUseHotkey) { _, enabled in
            reconcileIndependentShortcutState()
            if !enabled, recordingTarget == .computerUse { stopRecording() }
        }
        .onChange(of: appState.config.enableMeetingRecordingHotkey) { _, enabled in
            reconcileIndependentShortcutState()
            if !enabled, recordingTarget == .meetingRecording { stopRecording() }
        }
        .onDisappear {
            controller.endInteractionPermissionMonitoring(clientID: permissionMonitoringClientID)
            // A recording stops here.
            // A save already asked for lands in the controller store meanwhile.
            stopRecording()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didResignActiveNotification)) { _ in stopRecording() }
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResignKeyNotification)) { notification in
            recorder.windowDidResignKey(notification.object as? NSWindow)
        }
    }

    // MARK: - 3. CONFLICT CHIP AND HEADER

    /// The count of taken keys. One starts its replacement, and several visit each row in turn.
    private func conflictChip(_ state: TableState) -> AnyView? {
        let summary = state.conflictSummary
        guard let target = ShortcutConflictLogic.nextConflict(
            after: state.entry?.assignment, in: summary.assignments
        ) else { return nil }
        let startsReplacement = summary.assignments.count == 1
        let title = target.tableTitle(dictationToggles: appState.config.isDictationCombinationToggle)
        // A search or a filter that hides the next row dims the chip: it would jump nowhere.
        let offersJump = state.order.contains("global-\(target.rawValue)")
        let ink = offersJump ? TranscriberTheme.warningText : TranscriberTheme.textTertiary
        return AnyView(
            Button {
                if startsReplacement {
                    startRecording(target)
                } else {
                    showRow(target)
                }
            } label: {
                HStack(spacing: TranscriberTheme.spacing6) {
                    TranscriberIcon(.warning, size: TranscriberTheme.glyphSmall, weight: .state)
                        .foregroundStyle(ink)
                    Text(state.conflictSummary.label)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(ink)
                    TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(ink)
                }
                .padding(.horizontal, TranscriberTheme.spacing8)
                .frame(minHeight: rem(TranscriberControlSize.compact.height))
                .background(ink.opacity(TranscriberTheme.warningTintRest), in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                .overlay {
                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                        .strokeBorder(offersJump ? TranscriberTheme.warningBorder : TranscriberTheme.listBorder, lineWidth: TranscriberTheme.hairline)
                }
            }
            .buttonStyle(.transcriberPlain)
            .fixedSize()
            .disabled(!offersJump)
            .transcriberHelp(startsReplacement ? ShortcutsCopy.Conflict.replaceFor(title) : ShortcutsCopy.Conflict.nextTakenHelp)
            .accessibilityLabel(startsReplacement
                ? ShortcutsCopy.Conflict.replaceFor(title, summary: summary.label)
                : ShortcutsCopy.Conflict.showNext(summary.label))
            .accessibilityIdentifier("shortcuts.conflicts")
        )
    }

    /// The head over the rows: the page name at the leading edge of the form column, the
    /// conflict count and the filters at the trailing edge, in the shared page bar the panes use.
    private func shortcutsHead(_ state: TableState) -> some View {
        TranscriberPageBar(least: rem(TranscriberPageBarMetrics.titleMinimum), search: {
            TranscriberPageBarTitle(title: ShortcutsCopy.title, facts: nil)
        }, controls: {
            if let chip = conflictChip(state) { chip }
            filterChips(state)
        })
        .frame(maxWidth: SettingsPageMetrics.formWidth)
        .frame(maxWidth: .infinity)
        // An always-visible scroll bar narrows the table under the head. The head takes its
        // room, so the title and the rows keep one centred column.
        .padding(.trailing, SettingsWindowResults.scrollerRoom())
    }

    /// The filters beside the conflict count. A recording takes every key, so the filters rest
    /// while one runs and no row it shows can leave its place under it.
    private func filterChips(_ state: TableState) -> some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            ForEach(ShortcutsFilter.allCases) { option in
                TranscriberChoiceChip(title: option.title, isChosen: state.filter == option, gap: TranscriberStep.space4) {
                    filter = option
                }
                .disabled(displayedRecording != nil)
                .accessibilityIdentifier("shortcuts.filter.\(option.rawValue)")
            }
        }
        .transcriberChoiceRow(ShortcutsFilter.allCases, chosen: state.filter,
                              isEnabled: displayedRecording == nil) { filter = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(ShortcutsCopy.Filters.label)
    }

    /// Nothing listed: a search with no match, or a filter with no row in its scope, each with
    /// the one button that brings every row back.
    @ViewBuilder
    private func noResults(_ state: TableState) -> some View {
        if state.filter == .changed {
            emptyFilter(title: ShortcutsCopy.Empty.noChangedTitle, detail: ShortcutsCopy.Empty.noChangedDetail)
        } else if state.filter == .free {
            emptyFilter(title: ShortcutsCopy.Empty.noFreeTitle, detail: ShortcutsCopy.Empty.noFreeDetail)
        } else {
            TranscriberEmptyState(symbol: "magnifyingglass", title: ShortcutsCopy.Empty.noMatchingTitle,
                                  detail: ShortcutsCopy.Empty.noMatchingDetail) {
                Button {
                    search = ""
                    focusSearch()
                } label: {
                    TranscriberButtonLabel(ShortcutsCopy.clearSearch)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
            }
            .padding(.horizontal, rem(TranscriberPageGrid.gutter))
            .transcriberEmptyPlacement()
        }
    }

    private func emptyFilter(title: String, detail: String) -> some View {
        TranscriberEmptyState(symbol: "magnifyingglass", title: title, detail: detail) {
            Button {
                filter = .all
                search = ""
                focusSearch()
            } label: {
                TranscriberButtonLabel(ShortcutsCopy.Empty.showAll)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
        }
        .padding(.horizontal, rem(TranscriberPageGrid.gutter))
        .transcriberEmptyPlacement()
    }

    // MARK: - 4. TABLE

    private func tableScroll(_ state: TableState, width: CGFloat, compact: Bool) -> some View {
        ScrollViewReader { proxy in
            // The words of the cue start where the rows of the centred table start.
            SidebarFadingScroll(surface: TranscriberTheme.backgroundBase,
                                cue: .words(leadingInset: max(0, (width - SettingsPageMetrics.formWidth) / 2)
                                            + TranscriberTheme.spacing10),
                                keepsSystemScroller: true, cuesAbove: true) {
                // A plain stack: the whole table is one block of rows, so a lazy stack saves
                // nothing and leaves the page blank after a jump to its end.
                VStack(alignment: .leading, spacing: 0) {
                    tableBlock(state, compact: compact)
                    if state.showsOptions {
                        optionsSection(definitions: state.definitions, showsDivider: !state.sections.isEmpty)
                            .padding(.horizontal, TranscriberTheme.spacing10)
                            .padding(.bottom, TranscriberTheme.spacing16)
                    }
                    // Matching settings have no columns either, and follow in the same list.
                    if let settingsMatches {
                        settingsMatches.content(min(width, SettingsPageMetrics.formWidth)
                                                - 2 * TranscriberTheme.spacing16)
                            .padding(.horizontal, TranscriberTheme.spacing16)
                            .padding(.bottom, TranscriberTheme.spacing12)
                    }
                }
                // A wide window keeps a row near its keys: the table stops growing, centred.
                .frame(maxWidth: SettingsPageMetrics.formWidth)
                .frame(maxWidth: .infinity)
            }
            .environment(\.settingsGroupStyle, .form)
            .onAppear { scrollToFeatureTourTarget(using: proxy) }
            .onChange(of: appState.activeFeatureTourTarget) { _, _ in scrollToFeatureTourTarget(using: proxy) }
            .onChange(of: list.scrollTarget) { _, target in
                guard let target else { return }
                withAnimation(TranscriberMotion.animation(TranscriberMotion.navigation, reduceMotion: reduceMotion)) {
                    proxy.scrollTo(target)
                }
            }
            .onChange(of: settingsMatches?.targetID) { _, target in
                if let target { proxy.scrollTo(target) } else if let row = state.selection { proxy.scrollTo(row) }
            }
            // A row picked with the pointer takes the keys back from the settings.
            .onChange(of: list.selection) { settingsMatches?.cursor.wrappedValue = nil }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// The grouped rows of the table, inset from the column edge by the list margin.
    private func tableBlock(_ state: TableState, compact: Bool) -> some View {
        tableRows(state, compact: compact)
            .padding(.horizontal, TranscriberTheme.spacing10)
            .padding(.top, TranscriberTheme.spacing4)
            .padding(.bottom, TranscriberTheme.spacing12)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func tableRows(_ state: TableState, compact: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(Array(state.sections.enumerated()), id: \.element.id) { index, section in
                if index > 0 { SettingsDivider() }
                SettingsSectionHeading(title: section.area.rawValue,
                                       titleFont: TranscriberTheme.font(size: TranscriberListMetrics.titleSize, weight: .semibold))
                    .padding(.leading, ShortcutsViewMetrics.rowHorizontalInset)
                    .padding(.top, rem(SettingsFormMetrics.headingTopSpacing))
                    .padding(.bottom, rem(SettingsFormMetrics.headingBottomSpacing))
                // A heading leaves whole with the row under it, as the Options heading does.
                .modifier(SidebarWholeRow(room: rem(ShortcutsTableMetrics.rowHeight)))
                if ShortcutsTableLogic.showsPageNumberNote(section) {
                    Text(ShortcutsTableLogic.pageNumberNote)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .padding(.horizontal, ShortcutsViewMetrics.rowHorizontalInset)
                        .padding(.bottom, TranscriberTheme.spacing4)
                }
                // A hairline between two rows of a group separates them without closing the group.
                ForEach(Array(section.entries.enumerated()), id: \.element.id) { rowIndex, entry in
                    if rowIndex > 0 { SettingsDivider() }
                    row(entry, state: state, compact: compact)
                        .id(entry.id)
                }
            }
        }
    }

    @ViewBuilder
    private func row(_ entry: ShortcutsTableEntry, state: TableState, compact: Bool) -> some View {
        let selected = state.selection == entry.id && settingsMatches?.cursor.wrappedValue == nil
        let assignment = entry.assignment
        let competitor = assignment.flatMap {
            ShortcutConflictLogic.fixedCompetitor(for: $0, config: appState.config, menu: menu)
        }
        let rowState = ShortcutRowStateLogic.state(
            for: entry, config: appState.config, definitions: state.definitions, permissions: state.permissions,
            conflictNote: assignment.flatMap { displayedRecording == $0 ? nil : state.conflicts[$0] },
            replacementTitle: competitor == nil ? nil : ShortcutsCopy.Conflict.replacementTitle)
        // The button joins the conflict sentence on the selected row.
        let offersReplace = selected && displayedRecording == nil && rowState.replacementTitle != nil
        let detail: ShortcutsRowDetail? = {
            // The conflict sentence stands under every conflicted row, selected or not, and never
            // yields to the explanation the row already carries.
            let sentence = assignment.flatMap { assignment -> String? in
                guard rowState.conflictNote != nil, displayedRecording != assignment else { return nil }
                return competitor.map({ competitor in competitor.sentence })
                    ?? ShortcutConflictLogic.sentence(for: assignment, config: appState.config, menu: menu)
            }
            let line = assignment.flatMap { detailLine(for: $0, definitions: state.definitions) }
            let gate = assignment.flatMap { assignment in
                state.definitions.first { $0.id == assignment.enableSettingID }?.permissionGate?(appState.config)
            }
            let repeatsWord = line.map {
                ShortcutsRowDetail.repeatsBlockedWord($0.text, state: rowState, gate: gate, permissions: state.permissions)
            } == true
            if !repeatsWord, var line {
                // The row itself already offers Review access.
                if rowState.offersRecovery { line.reviewAccess = nil }
                line.conflictSentence = sentence
                if offersReplace, sentence != nil, let assignment {
                    line.replacementTitle = rowState.replacementTitle
                    line.onReplace = { startRecording(assignment) }
                }
                return line
            }
            guard let sentence, let assignment else { return nil }
            return ShortcutsRowDetail(text: sentence, isWarning: true,
                                      replacementTitle: offersReplace ? rowState.replacementTitle : nil,
                                      onReplace: offersReplace ? { startRecording(assignment) } : nil)
        }()
        let reviewAccess: (() -> Void)? = {
            guard rowState.offersRecovery, let assignment else { return nil }
            return permissionRequest(for: assignment, definitions: state.definitions)
        }()
        // A row that asks for access names the grant in its line of help, with the full reason
        // on the word for anyone who needs it whole.
        let blockedWord = rowState.offersRecovery ? rowState.missingWord : nil
        let line = ShortcutsTableRow(
            title: entry.title,
            help: entry.help,
            blockedWord: blockedWord,
            blockedHelp: rowState.reason,
            isSelected: selected,
            detail: detail,
            reviewAccess: reviewAccess,
            reviewAccessTitle: rowState.recoveryTitle,
            searchTerms: TranscriberSearchHighlightLogic.terms(in: search),
            compact: compact,
            forceHover: renderPreview?.hover == entry.id,
            isFixed: entry.isFixed,
            onSelect: { list.selection = entry.id },
            onActivate: {
                list.selection = entry.id
                runPrimary(entry)
            },
            trailing: { trailing(entry, state: state, compact: compact) }
        )
        let itemSections = actionSections(entry, definitions: state.definitions).filter { $0.id == "shortcut" }
        // Every row leaves whole under the cue band, so no row stands cut at the top.
        let menuLine = line.transcriberItemContextMenu(
            itemID: entry.id,
            title: entry.title,
            sections: itemSections,
            isEnabled: !itemSections.isEmpty,
            onSelect: { list.selection = entry.id },
            onClose: { focusSearch() }
        )
        .modifier(SidebarWholeRow())
        if assignment == .computerUse {
            menuLine
                .id(FeatureTourTarget.computerUseShortcut.rawValue)
                .featureTourTarget(.computerUseShortcut)
        } else {
            menuLine
        }
    }

    /// The trailing end of a row: the keys in their columns with Edit and Clear where a key
    /// can change, Add shortcut where a global shortcut is off, the capture field while it
    /// records, and the keys with Fixed where no key can change.
    @ViewBuilder
    private func trailing(_ entry: ShortcutsTableEntry, state: TableState, compact: Bool) -> some View {
        switch entry.binding {
        case .fixed(let shortcut):
            HStack(spacing: TranscriberTheme.spacing8) {
                ShortcutKeyCaps(parts: ShortcutsTableLogic.keyColumns(shortcut.glyphs), leadingAligned: compact)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(ShortcutsCopy.Row.fixedLabel(shortcut.label))
                Text(ShortcutsCopy.Row.fixed)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: rem(ShortcutsTableMetrics.buttonsWidth), alignment: .trailing)
            }
        case .editable(let assignment):
            let cellState = recorderCellState(for: assignment)
            let enabled = appState.config[keyPath: assignment.enableKeyPath]
            if case .idle = cellState, !enabled {
                HStack(spacing: TranscriberTheme.spacing8) {
                    addButton(entry, assignment, definitions: state.definitions)
                    slot
                    slot
                }
                .frame(width: trailingWidth, alignment: compact ? .leading : .trailing)
            } else if case .idle = cellState {
                HStack(spacing: TranscriberTheme.spacing8) {
                    ShortcutRecorderCell(
                        parts: ShortcutsTableLogic.keyColumns(displayedHotkey(for: assignment).capParts),
                        state: cellState,
                        isEnabled: enabled,
                        accessibilityName: assignment.label,
                        leadingAligned: compact,
                        onPress: { toggleRecording(assignment) }
                    )
                    .disabled(pendingShortcut != nil)
                    editButton(entry, assignment)
                    clearButton(entry, assignment)
                }
            } else {
                // The empty slots of the two row buttons hold the box where it stood at rest,
                // and Cancel takes the free room of the row before it.
                HStack(spacing: TranscriberTheme.spacing8) {
                    ShortcutRecorderCell(
                        parts: ShortcutsTableLogic.keyColumns(displayedHotkey(for: assignment).capParts),
                        state: cellState,
                        isEnabled: enabled,
                        accessibilityName: assignment.label,
                        isLiveRecording: recorder.target == assignment,
                        leadingAligned: compact,
                        onPress: {},
                        onCancel: { stopRecording() }
                    )
                    if !compact {
                        slot
                        slot
                    }
                }
            }
        }
    }

    /// The full trailing width of a row, so an off shortcut ends where the clear buttons end.
    private var trailingWidth: CGFloat {
        rem(ShortcutsTableMetrics.captureWidth) + TranscriberTheme.spacing8 + rem(ShortcutsTableMetrics.buttonsWidth)
    }

    /// An empty button slot of an off shortcut, holding the trailing edge in place.
    private var slot: some View {
        Color.clear
            .frame(width: rem(TranscriberControlSize.regular.height), height: rem(TranscriberControlSize.regular.height))
            .accessibilityHidden(true)
    }

    private func editButton(_ entry: ShortcutsTableEntry, _ assignment: ShortcutAssignment) -> some View {
        Button {
            list.selection = entry.id
            startRecording(assignment)
        } label: {
            TranscriberIcon(.pencilSimple, size: TranscriberTheme.glyphSmall)
        }
        .transcriberIconButton(help: ShortcutsCopy.Row.edit(entry.title), size: .regular, tone: .quiet)
        .disabled(pendingShortcut != nil)
        .accessibilityLabel(ShortcutsCopy.Row.edit(entry.title))
        .accessibilityIdentifier("shortcuts.edit.\(assignment.rawValue)")
        .accessibilityHint(ShortcutsCopy.recordsNewHint)
    }

    private func clearButton(_ entry: ShortcutsTableEntry, _ assignment: ShortcutAssignment) -> some View {
        Button {
            list.selection = entry.id
            clearShortcut(assignment)
        } label: {
            TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
        }
        .transcriberIconButton(help: ShortcutsCopy.Row.clearHelp(entry.title), size: .regular, tone: .quiet)
        .disabled(pendingShortcut != nil)
        .accessibilityLabel(ShortcutsCopy.Row.clear(entry.title))
        .accessibilityIdentifier("shortcuts.clear.\(assignment.rawValue)")
        .accessibilityHint(ShortcutsCopy.Row.clearHint)
    }

    private func addButton(_ entry: ShortcutsTableEntry, _ assignment: ShortcutAssignment,
                           definitions: [TranscriberSetting]) -> some View {
        Button {
            list.selection = entry.id
            addShortcut(assignment, definitions: definitions)
        } label: {
            TranscriberButtonLabel(ShortcutsCopy.Row.addShortcut, leading: .plus)
        }
        .buttonStyle(.transcriber(.secondary, size: .regular))
        .disabled(pendingShortcut != nil)
        .transcriberHelp(ShortcutsCopy.Row.addHelp(entry.title))
        .accessibilityLabel(ShortcutsCopy.Row.addLabel(entry.title))
        .accessibilityIdentifier("shortcuts.add.\(assignment.rawValue)")
        .accessibilityHint(ShortcutsCopy.Row.addHint)
    }

    private func recorderCellState(for assignment: ShortcutAssignment) -> ShortcutRecorderCell.CellState {
        if pendingShortcut?.target == assignment { return .saving }
        if recorder.target == assignment { return .recording(held: recorder.heldModifiers) }
        if recorder.target == nil, let previewRecording, previewRecording.recording == assignment {
            return .recording(held: previewRecording.held)
        }
        if let previewRecording, previewRecording.saving == assignment { return .saving }
        return .idle
    }

    /// The gray or amber line under a global shortcut: the guidance a toggle recording needs,
    /// a refused chord, or the message the last change left. A plain recording needs no line:
    /// its field in the row says what it waits for, so the row keeps its height.
    private func detailLine(for assignment: ShortcutAssignment, definitions: [TranscriberSetting]) -> ShortcutsRowDetail? {
        if displayedRecording == assignment {
            if assignment == .dictation, recorder.requiresCombination {
                return .init(text: recorder.rejectedChord
                    ? ShortcutsCopy.Detail.toggleNeeds
                    : ShortcutsCopy.Detail.toggleHold,
                             isWarning: recorder.rejectedChord)
            }
            if assignment == .dictation, recorder.rejectedChord {
                return .init(text: ShortcutHotkeyPolicy.dictationShortcutMessage, isWarning: true)
            }
            return nil
        }
        if let message = messages[assignment] {
            return .init(text: message, isWarning: true,
                         reviewAccess: permissionRequest(for: assignment, definitions: definitions))
        }
        if assignment == .dictation, !appState.config.enablePushToTalk {
            return .init(text: pushToTalkDisabledMessageText, isWarning: false)
        }
        return nil
    }

    private func permissionRequest(for assignment: ShortcutAssignment, definitions: [TranscriberSetting]) -> (() -> Void)? {
        TranscriberSettingControl.recoveryAction(forSettingID: assignment.enableSettingID,
                                            definitions: definitions, config: appState.config)
    }

    // MARK: - 5. OPTIONS

    /// The words each Options row is found by: its label and its gray detail.
    private var optionTexts: [String] {
        [ShortcutsCopy.Options.recordingModePrefix + ShortcutsCopy.Options.dictationModeDetail, ShortcutsCopy.Options.handsFreePrefix + ShortcutsCopy.Options.handsFreeDetail]
            + activationDelays.map { ShortcutsCopy.Options.activationDelayPrefix + $0.title } + [ShortcutsCopy.Options.resetTitle]
    }

    /// Whether an Options row shows under the current search, by the same every-word rule as the table.
    private func optionMatches(_ text: String) -> Bool {
        search.split(whereSeparator: \.isWhitespace).allSatisfy {
            text.range(of: String($0), options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    private func optionsSection(definitions: [TranscriberSetting], showsDivider: Bool) -> some View {
        // Permission grants can change availability without changing saved config.
        let _ = appState.interactionPermissionSnapshot
        let showsMode = optionMatches(ShortcutsCopy.Options.recordingModePrefix + ShortcutsCopy.Options.dictationModeDetail)
        let showsHandsFree = optionMatches(ShortcutsCopy.Options.handsFreePrefix + ShortcutsCopy.Options.handsFreeDetail)
        let delays = activationDelays.filter { optionMatches(ShortcutsCopy.Options.activationDelayPrefix + $0.title) }
        let showsReset = optionMatches(ShortcutsCopy.Options.resetTitle)
        let firstDelayIndex = (showsMode ? 1 : 0) + (showsHandsFree ? 1 : 0)
        // The heading leaves with its first row under the cue band, so no heading stands
        // alone over the rows it names.
        let firstRowRoom = (showsMode || showsHandsFree || !delays.isEmpty)
            ? rem(ShortcutsTableMetrics.optionRowHeight)
            : rem(ShortcutsTableMetrics.rowHeight)
        return VStack(alignment: .leading, spacing: 0) {
            if showsDivider { SettingsDivider() }
            SettingsSectionHeading(title: ShortcutsCopy.Options.sectionTitle,
                                   titleFont: TranscriberTheme.font(size: TranscriberListMetrics.titleSize, weight: .semibold))
                .padding(.leading, ShortcutsViewMetrics.rowHorizontalInset)
                .padding(.top, rem(SettingsFormMetrics.headingTopSpacing))
                .padding(.bottom, rem(SettingsFormMetrics.headingBottomSpacing))
                .modifier(SidebarWholeRow(room: firstRowRoom))
            if showsMode {
                optionRow(ShortcutsCopy.Options.recordingMode, detail: ShortcutsCopy.Options.dictationModeDetail) {
                    TranscriberSettingControl(controller: controller, id: "dictation_activation",
                                         onShortcutCapture: prepareRecordingModeShortcut)
                        .frame(width: rem(ShortcutsTableMetrics.optionControlWidth))
                        .transcriberHelp(ShortcutsCopy.Options.captureHelp)
                        // The disabled control draws its own disabled ink, so it is not dimmed again.
                        .disabled(!appState.config.enablePushToTalk || recordingTarget != nil || pendingShortcut != nil)
                }
                .id(FeatureTourTarget.dictationRecordingMode.rawValue)
                .featureTourTarget(.dictationRecordingMode)
            }
            if showsHandsFree {
                if showsMode { SettingsDivider() }
                optionRow(ShortcutsCopy.Options.handsFreeMode, detail: ShortcutsCopy.Options.handsFreeDetail) {
                    TranscriberSettingControl(controller: controller, id: "double_tap_dictation")
                        .fixedSize()
                }
            }
            ForEach(Array(delays.enumerated()), id: \.element.title) { delayIndex, delay in
                if firstDelayIndex + delayIndex > 0 { SettingsDivider() }
                optionRow(ShortcutsCopy.Options.activationDelay, detail: delay.title) {
                    thresholdInput(value: delay.value, onChange: delay.onChange)
                }
            }
            if showsReset {
                if firstDelayIndex + delays.count > 0 { SettingsDivider() }
                optionRow(ShortcutsCopy.Options.resetTitle, detail: nil) {
                    Button(action: askResetAll) { TranscriberButtonLabel(ShortcutsCopy.Options.reset) }
                        .buttonStyle(.transcriber(.secondary, size: .regular))
                        .disabled(resetDisabled)
                }
            }
        }
    }

    private struct ActivationDelay {
        let title: String
        let value: Int
        let onChange: (Int) -> Void
    }

    /// One delay per hold shortcut that is on; a toggle dictation has no hold to wait for.
    private var activationDelays: [ActivationDelay] {
        let config = appState.config
        var delays: [ActivationDelay] = []
        if config.enablePushToTalk, !config.isDictationCombinationToggle {
            delays.append(.init(title: ShortcutsCopy.Options.dictation, value: config.hotkeyTriggerThresholdMS) { value in
                controller.updateConfig { $0.hotkeyTriggerThresholdMS = value }
            })
        }
        if config.enableComputerUseHotkey {
            delays.append(.init(title: ShortcutsCopy.Options.computerUse, value: config.computerUseHotkeyTriggerThresholdMS) { value in
                controller.updateConfig { $0.computerUseHotkeyTriggerThresholdMS = value }
            })
        }
        if config.enableMeetingRecordingHotkey {
            delays.append(.init(title: ShortcutsCopy.Options.meetingRecording, value: config.meetingRecordingHotkeyTriggerThresholdMS) { value in
                controller.updateConfig { $0.meetingRecordingHotkeyTriggerThresholdMS = value }
            })
        }
        return delays
    }

    private func optionRow(_ title: String, detail: String?, @ViewBuilder control: () -> some View) -> some View {
        HStack(spacing: ShortcutsViewMetrics.optionRowSpacing) {
            // The explanation reads under its label, as in a settings row, and wraps whole.
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(title)
                    .font(TranscriberTheme.font(size: TranscriberListMetrics.titleSize, weight: .semibold))
                    .foregroundStyle(TranscriberTheme.textPrimary)
                if let detail {
                    Text(detail)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textRow)
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, TranscriberTheme.spacing6)
            control()
                .padding(.vertical, TranscriberTheme.spacing4)
        }
        .padding(.horizontal, ShortcutsViewMetrics.rowHorizontalInset)
        .frame(minHeight: rem(detail == nil ? ShortcutsTableMetrics.rowHeight : ShortcutsTableMetrics.optionRowHeight))
        .modifier(SidebarWholeRow())
    }

    private func thresholdInput(value: Int, onChange: @escaping (Int) -> Void) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            ActivationDelayField(value: value, resetRevision: $activationDelayResetRevision, onCommit: onChange)
                .textFieldStyle(.plain)
                .font(TranscriberTheme.font(size: ShortcutsViewMetrics.delayFieldSize, weight: .medium, design: .monospaced))
                .foregroundStyle(TranscriberTheme.textPrimary)
                .multilineTextAlignment(.trailing)
                .frame(width: rem(ShortcutsViewMetrics.delayFieldWidth))
                .padding(.horizontal, TranscriberTheme.spacing8)
                .frame(height: rem(TranscriberControlSize.regular.height))
                .background(TranscriberTheme.surfacePrimary)
                .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                .overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall).strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline))
            Text(ShortcutsCopy.Options.ms)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textLabel)
        }
        .transcriberHelp(ShortcutsCopy.Options.delayHelp(min: HotkeyTriggerTiming.minThresholdMilliseconds, max: HotkeyTriggerTiming.maxThresholdMilliseconds))
    }

    // MARK: - 6. ACTIONS, KEYS AND BAR

    /// What the Settings page draws in its one bar for this table: the row count, Reset all
    /// beside Actions, the selected shortcut's Record action, and Clear while a key is recorded.
    private func sectionBar(_ state: TableState) -> SettingsSectionBar {
        let recording = displayedRecording
        let selectedIsConflict = state.entry?.id == state.conflictSummary.firstRowID
        let replacementTitle = selectedIsConflict ? state.conflictSummary.replacementTitle : nil
        // With no row matched the bar still offers to record the first shortcut and show its row.
        let offersRecord = recording == nil && (state.entry == nil || state.entry?.assignment != nil)
        // The count is of the listed shortcut rows, not of match occurrences.
        return ShortcutsTableLogic.sectionBar(
            count: state.order.count,
            total: state.totalCount,
            isRecording: recording != nil,
            // The Recording mode toggle capture keeps the current setup on Delete, so it offers no Clear.
            offersClear: recording != nil && !recorder.requiresCombination,
            offersReset: recording == nil,
            resetEnabled: !resetDisabled,
            primaryLabel: offersRecord ? (replacementTitle ?? ShortcutsCopy.Actions.recordShortcut) : nil,
            toast: list.toast,
            perform: run
        )
    }

    /// A press on the page's bar. It reads the table as it is now, since an equal bar is not sent again.
    private func run(_ command: SettingsSectionBar.Command) {
        switch command {
        case .primary:
            let definitions = presentationCatalog.definitions(for: controller)
            let state = tableState(definitions: definitions)
            if let entry = state.entry {
                runPrimary(entry)
            } else if let first = ShortcutAssignment.tableOrder.first {
                // No row matches the search. Record starts the first shortcut and shows its row.
                startRecording(first)
            }
        case .secondary:
            if let recording = displayedRecording {
                clearShortcut(recording)
            } else {
                askResetAll()
            }
        case .cancel:
            stopRecording()
        case .toastAction:
            break
        }
    }

    private func handle(_ command: TranscriberListCommand, focus: TranscriberKeyRouting.Focus, state: TableState) -> Bool {
        if TranscriberContextMenuCoordinator.isAnyOpen { return false }
        if command == .shortcut(MeetingsBottomEdge.askShortcut) {
            controller.showMeetingChatWindowIndex()
            return true
        }
        // The Settings page owns the Actions key.
        if command == .shortcut(MeetingsBottomEdge.actionsShortcut) { return false }
        // Past the last shortcut the arrows go on into the settings listed under the table.
        if let settingsMatches,
           let step = settingsMatches.step(for: command, onLastRow: state.selection == state.selectable.last) {
            switch step {
            case .move(let index): settingsMatches.cursor.wrappedValue = index
            case .open(let index): settingsMatches.open(index)
            case .leave: return false
            }
            return true
        }
        switch command {
        case .moveUp, .moveDown:
            // The arrows walk over the fixed rows: the selection stops only where a key can change.
            guard !state.selectable.isEmpty else { return false }
            let next = TranscriberListSelection.moved(state.selection, in: state.selectable, by: command == .moveUp ? -1 : 1)
            list.selection = next
            list.scrollTarget = next
            return true
        case .activate:
            guard let entry = state.entry else { return false }
            runPrimary(entry)
            return true
        case .escape:
            switch ShortcutsEscapeOrder.action(isCapturing: recorder.target != nil, hasSearch: !search.isEmpty) {
            case .cancelCapture:
                stopRecording()
                return true
            case .clearSearch:
                search = ""
                return true
            case .none:
                return false
            }
        case .itemMenu:
            guard let entry = state.entry else { return false }
            list.selection = entry.id
            return TranscriberSecondaryClickRegistry.shared.trigger(itemID: entry.id)
        case .shortcut(let shortcut):
            guard let action = TranscriberActionPanelLogic.action(for: shortcut, in: state.root) else { return false }
            list.run(action)
            return true
        }
    }

    /// Return or a click on a row that can change: a global shortcut starts recording. A fixed
    /// row takes no click at all, so it answers nothing and shows no toast.
    private func runPrimary(_ entry: ShortcutsTableEntry) {
        guard let assignment = entry.assignment else { return }
        toggleRecording(assignment)
    }

    private func actionSections(_ entry: ShortcutsTableEntry?, definitions: [TranscriberSetting]) -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if let entry, let assignment = entry.assignment {
            let config = appState.config
            let isOn = config[keyPath: assignment.enableKeyPath]
            var actions = [
                TranscriberAction(id: "record", title: ShortcutsCopy.Actions.recordNew, symbol: "record.circle", shortcut: .returnKey,
                             isEnabled: pendingShortcut == nil) { startRecording(assignment) },
                TranscriberAction(id: "reset", title: ShortcutsCopy.Actions.resetToDefault, symbol: "arrow.counterclockwise",
                             isEnabled: pendingShortcut == nil && config[keyPath: assignment.keyPath] != assignment.defaultHotkey) {
                    resetToDefault(assignment)
                },
                TranscriberAction(id: "enable", title: isOn ? ShortcutsCopy.Actions.turnOff : ShortcutsCopy.Actions.turnOn, symbol: isOn ? "pause.circle" : "play.circle",
                             isEnabled: pendingShortcut == nil) { setEnabled(assignment, !isOn) },
            ]
            if let review = permissionRequest(for: assignment, definitions: definitions) {
                actions.append(TranscriberAction(id: "review-access", title: TranscriberSettingControl.reviewAccessTitle,
                                            symbol: "lock.shield", perform: review))
            }
            sections.append(TranscriberActionSection(id: "shortcut", title: entry.title, actions: actions))
        }
        let config = appState.config
        var screen = [MeetingsActivityActions.ask(scope: .meetings) { controller.showMeetingChatWindowIndex() }]
            + optionActions(config: config, definitions: definitions)
        if let conflict = ShortcutAssignment.tableOrder.first(where: {
            ShortcutConflictLogic.note(for: $0, config: config, menu: menu) != nil
        }) {
            screen.append(TranscriberAction(id: "show-conflict", title: ShortcutsCopy.Actions.showFirstConflict,
                                       symbol: "exclamationmark.triangle") { showRow(conflict) })
        }
        screen.append(TranscriberAction(id: "reset-all", title: ShortcutsCopy.Actions.resetAllToDefaults, symbol: "arrow.counterclockwise.circle",
                                   isEnabled: !resetDisabled, perform: askResetAll))
        sections.append(TranscriberActionSection(id: "screen", title: ShortcutsCopy.title, actions: screen))
        sections.append(contentsOf: DashboardSidebarCommand.panelSections(dashboardSidebar, setUpAgain: { controller.showOnboardingAgain() }))
        return sections
    }

    /// The Options rows that have no shortcut row of their own, so Command-K reaches them too:
    /// the dictation recording mode as a two-choice page and the hands-free switch.
    private func optionActions(config: AppConfig, definitions: [TranscriberSetting]) -> [TranscriberAction] {
        let idle = recordingTarget == nil && pendingShortcut == nil
        var actions: [TranscriberAction] = []
        if let mode = definitions.first(where: { $0.id == "dictation_activation" }) {
            let current = config.dictationCombinationActivation.rawValue
            let choices = mode.snapshot(config: config, source: .manualUI).choices.map { choice in
                TranscriberAction(id: "recording-mode-\(choice.id)", title: choice.label,
                             symbol: "keyboard", mark: choice.id == current ? .on : .off) {
                    pickRecordingMode(choice.id, setting: mode)
                }
            }
            actions.append(TranscriberAction(id: "recording-mode", title: ShortcutsCopy.Options.recordingMode, symbol: "record.circle",
                                        isEnabled: config.enablePushToTalk && idle,
                                        children: [TranscriberActionSection(id: "recording-mode", title: ShortcutsCopy.Options.recordingMode,
                                                                       actions: choices, kind: .radio)]))
        }
        let handsFree = config.enableDoubleTapDictation
        actions.append(TranscriberAction(id: "hands-free", title: handsFree ? ShortcutsCopy.Actions.turnOffHandsFree : ShortcutsCopy.Actions.turnOnHandsFree,
                                    symbol: "hand.tap", isEnabled: idle) {
            applyOption("double_tap_dictation", value: handsFree ? "off" : "on")
        })
        return actions
    }

    /// The same path as the Recording mode menu: Press to toggle first records a modifier and a
    /// key when the dictation shortcut has none, and every other choice applies at once.
    private func pickRecordingMode(_ value: String, setting: TranscriberSetting) {
        guard value != appState.config.dictationCombinationActivation.rawValue else { return }
        if let target = setting.shortcutCapturePreparation(value) {
            prepareRecordingModeShortcut(target, value)
        } else {
            applyOption(setting.id, value: value)
        }
    }

    private func applyOption(_ id: String, value: String) {
        Task { @MainActor in
            do { try await controller.applySetting(id, value: value) }
            catch is CancellationError { return }
            catch { settingError = error.localizedDescription }
        }
    }

    // MARK: - 7. RECORDING

    private var recordingTarget: ShortcutAssignment? { recorder.target }

    /// The row drawn as recording: the recorder's, or the one a screenshot preview names.
    private var displayedRecording: ShortcutAssignment? { recorder.target ?? previewRecording?.recording }

    private func toggleRecording(_ target: ShortcutAssignment) {
        if recordingTarget == target {
            stopRecording()
        } else {
            startRecording(target)
        }
    }

    private func prepareRecordingModeShortcut(_ target: ShortcutAssignment, _ value: String) {
        guard target == .dictation, value == HotkeyMonitor.CombinationActivation.toggle.rawValue else { return }
        startRecording(.dictation, activateToggle: true)
    }

    /// Selects a global shortcut's row and scrolls to it. A search or a filter that hides the
    /// row is cleared first, and the row stays selected through that edit.
    private func showRow(_ target: ShortcutAssignment) {
        let rowID = "global-\(target.rawValue)"
        let config = appState.config
        let entry = ShortcutsTableLogic.entries(config: config, menu: menu).first { $0.id == rowID }
        let words = search.split(whereSeparator: \.isWhitespace).map(String.init)
        if let entry, !ShortcutsTableLogic.matches(entry, words: words, config: config)
            || !ShortcutsTableLogic.filterMatches(entry, filter: filter, config: config) {
            heldSelection = rowID
            search = ""
            filter = .all
        }
        list.selection = rowID
        list.scrollTarget = nil
        DispatchQueue.main.async { list.scrollTarget = rowID }
    }

    private func startRecording(_ target: ShortcutAssignment, activateToggle: Bool = false,
                                turnOnAfterCommit: Bool = false) {
        guard pendingShortcut == nil else { return }
        stopRecording()
        // A capture started from Options may target a row a search hides or the page scrolled
        // past; show the row, since its cell and the line under it guide the capture.
        showRow(target)
        previewRecording = nil
        clearShortcutMessage(for: target)
        let failure = recorder.start(
            target,
            requiresCombination: activateToggle,
            acquire: { [recorder] in controller.beginShortcutCapture(onCancel: { recorder.cancel() }) },
            release: { controller.endShortcutCapture() },
            clear: activateToggle ? nil : { clearShortcut(target) },
            commit: { commitShortcut($0, for: target, activateToggle: activateToggle, turnOnAfterCommit: turnOnAfterCommit) }
        )
        if let failure {
            setShortcutMessage(failure, for: target)
        }
    }

    /// The captured shortcut shows immediately as "Saving…" and blocks further captures and
    /// Reset until the verified setter finishes; errors stay beside the shortcut.
    private func commitShortcut(_ config: HotkeyConfig, for target: ShortcutAssignment, activateToggle: Bool = false,
                                turnOnAfterCommit: Bool = false) {
        guard let commit = controller.shortcutCommits.begin(target: target, config: config) else { return }
        let store = controller.shortcutCommits
        Task { @MainActor in
            await store.run(commit) {
                do {
                    if activateToggle {
                        try await controller.applySetting("dictation_activation", value: "toggle", dictationToggleShortcut: config)
                    } else {
                        try await controller.applySetting(target.settingID, value: ShortcutAssignment.value(for: config))
                    }
                    if turnOnAfterCommit {
                        // Add shortcut turns the shortcut on with its new key, through the same
                        // permission check its switch makes, so a lost grant asks again here.
                        setShortcutMessage(nil, for: target)
                        setEnabled(target, true)
                    } else {
                        // A shortcut that is on shows the same fact as its conflict note; keep one.
                        let isOn = appState.config[keyPath: target.enableKeyPath]
                        setShortcutMessage(isOn ? nil : ShortcutHotkeyPolicy.commonGlobalShortcutWarning(for: config), for: target)
                    }
                } catch {
                    setShortcutMessage(error.localizedDescription, for: target)
                }
            }
        }
    }

    /// Reset to default saves the shipped key through the same verified setter as a recording.
    private func resetToDefault(_ target: ShortcutAssignment) {
        guard pendingShortcut == nil else { return }
        stopRecording()
        clearShortcutMessage(for: target)
        commitShortcut(target.defaultHotkey, for: target)
    }

    /// Delete while recording: a global shortcut cannot be left without keys, so clearing it
    /// turns it off, as its switch does.
    private func clearShortcut(_ target: ShortcutAssignment) {
        stopRecording()
        setEnabled(target, false)
    }

    /// Add shortcut on an off global shortcut: a missing permission asks first, and only then
    /// does the row record, turning the shortcut on with the key it saves.
    private func addShortcut(_ target: ShortcutAssignment, definitions: [TranscriberSetting]) {
        guard pendingShortcut == nil else { return }
        guard !turnOnBlocked(target, definitions: definitions) else { return }
        startRecording(target, turnOnAfterCommit: true)
    }

    /// Whether turning a shortcut on lacks a grant, asking for it or naming it in the alert
    /// the page already shows, so turning on and Add shortcut share one check.
    private func turnOnBlocked(_ target: ShortcutAssignment, definitions: [TranscriberSetting]) -> Bool {
        guard let setting = definitions.first(where: { $0.id == target.enableSettingID }) else { return false }
        let unavailable = setting.snapshot(config: appState.config, source: .manualUI).unavailable["on"]
        guard unavailable != nil else { return false }
        if let request = setting.requestPermission { request() } else { settingError = unavailable }
        return true
    }

    private func setEnabled(_ target: ShortcutAssignment, _ enabled: Bool) {
        guard appState.config[keyPath: target.enableKeyPath] != enabled else { return }
        if enabled, turnOnBlocked(target, definitions: presentationCatalog.definitions(for: controller)) { return }
        Task { @MainActor in
            do { try await controller.applySetting(target.enableSettingID, value: enabled ? "on" : "off") }
            catch is CancellationError { return }
            catch { settingError = error.localizedDescription }
        }
    }

    private func displayedHotkey(for target: ShortcutAssignment) -> HotkeyConfig {
        if let pendingShortcut, pendingShortcut.target == target { return pendingShortcut.config }
        return appState.config[keyPath: target.keyPath]
    }

    private func stopRecording() {
        recorder.cancel()
        previewRecording = nil
    }

    private func scrollToFeatureTourTarget(using proxy: ScrollViewProxy) {
        guard let target = appState.activeFeatureTourTarget,
              target == .computerUseShortcut || target == .dictationRecordingMode else { return }
        DispatchQueue.main.async {
            withAnimation(TranscriberMotion.animation(TranscriberMotion.reveal, reduceMotion: reduceMotion)) {
                proxy.scrollTo(target.rawValue, anchor: .center)
            }
        }
    }

    // MARK: - 8. MESSAGES AND RESET

    /// Hold to dictate reads the sentence of the other global rows, over the grants its own
    /// profile needs. Without a missing one to name it names them all.
    private func pushToTalkPermissionMessage(for permissions: OnboardingPermissionSnapshot?) -> String {
        let profile = PushToTalkEnablementPolicy.PermissionProfile.resolved(
            for: appState.config.resolvedOnboardingUseCase
        )
        let grants = ShortcutPermissionGate.pushToTalk(feature: ShortcutsCopy.Messages.pushToTalkFeature, profile: profile).grants
        let none = OnboardingPermissionSnapshot(microphone: false, accessibility: false, inputMonitoring: false,
                                                systemAudio: false, screenRecording: false)
        return permissions.flatMap {
            ShortcutFeatureEnablementPolicy.missingPermissionsMessage(for: $0, grants: grants)
        } ?? ShortcutFeatureEnablementPolicy.missingPermissionsMessage(for: none, grants: grants) ?? ""
    }

    private var pushToTalkDisabledMessageText: String {
        appState.config.resolvedOnboardingUseCase.includesPushToTalk
            ? ShortcutsCopy.Messages.pushToTalkOff
            : ShortcutsCopy.Messages.dictationNotEnabled
    }

    private func reconcilePushToTalkState(
        permissions: OnboardingPermissionSnapshot? = nil
    ) {
        if let result = controller.reconcilePendingPushToTalkEnableIfReady(permissions: permissions) {
            switch result {
            case .alreadyEnabled, .enabled, .disabled:
                messages[.dictation] = nil
            case .needsPermissions:
                messages[.dictation] = pushToTalkPermissionMessage(
                    for: permissions ?? appState.interactionPermissionSnapshot?.onboardingSnapshot)
            }
            return
        }

        guard appState.config.enablePushToTalk, let permissions else { return }
        let profile = PushToTalkEnablementPolicy.PermissionProfile.resolved(
            for: appState.config.resolvedOnboardingUseCase
        )
        let namesGrants = messages[.dictation].map(ShortcutFeatureEnablementPolicy.isMissingPermissionsMessage) ?? false
        if profile.hasRequiredPermissions(permissions) {
            if namesGrants { messages[.dictation] = nil }
        } else if messages[.dictation] == nil || namesGrants {
            messages[.dictation] = pushToTalkPermissionMessage(for: permissions)
        }
    }

    private func reconcileIndependentShortcutState() {
        let permissionMessage = appState.interactionPermissionSnapshot.flatMap {
            ShortcutFeatureEnablementPolicy.missingPermissionsMessage(for: $0.onboardingSnapshot)
        }
        let checks: [(ShortcutAssignment, Bool)] = [
            (.meetingRecording, appState.config.enableMeetingRecordingHotkey),
            (.computerUse, appState.config.enableComputerUseHotkey),
        ]
        for (target, isEnabled) in checks {
            if controller.independentShortcutPermissionMessageIfNeeded(isEnabled: isEnabled) != nil,
               let permissionMessage {
                messages[target] = permissionMessage
            } else if let shown = messages[target],
                      ShortcutFeatureEnablementPolicy.isMissingPermissionsMessage(shown) {
                messages[target] = nil
            }
        }
    }

    private func clearShortcutMessage(for target: ShortcutAssignment) {
        setShortcutMessage(nil, for: target)
    }

    /// A message belongs to one shortcut. Clearing one clears them all, since a new recording
    /// makes the earlier results stale.
    private func setShortcutMessage(_ message: String?, for target: ShortcutAssignment) {
        if let message {
            messages[target] = message
        } else {
            messages = [:]
        }
    }

    private var resetDisabled: Bool {
        ShortcutsTableLogic.isResetAllDisabled(config: appState.config, isPending: pendingShortcut != nil)
    }

    /// Reset all asks first, from the page bar, the Options row and Command-K alike, so one
    /// press never drops every own key, delay and option at once.
    private func askResetAll() {
        guard !resetDisabled else { return }
        confirmsResetAll = true
    }

    private func resetAll() {
        activationDelayResetRevision += 1
        controller.resetShortcutDefaults()
        messages = [:]
    }
}

// MARK: - 2b. TABLE ROW
/// The line under a row: a hint while it records, or the message its last change left.
struct ShortcutsRowDetail {
    let text: String
    let isWarning: Bool
    var reviewAccess: (() -> Void)? = nil
    var replacementTitle: String? = nil
    var onReplace: (() -> Void)? = nil
    /// A conflict sentence that stands under the explanation, not instead of it.
    var conflictSentence: String? = nil

    /// With one grant missing, the blocked word beside Review access already names what the
    /// permission sentence would. A row that is off, or short of several grants, keeps it.
    static func repeatsBlockedWord(_ message: String, state: ShortcutRowState, gate: ShortcutPermissionGate?,
                                   permissions: OnboardingPermissionSnapshot) -> Bool {
        guard state.kind == .blocked, state.offersRecovery,
              ShortcutFeatureEnablementPolicy.isMissingPermissionsMessage(message),
              let gate else { return false }
        return gate.grants.filter { !$0.isHeld(in: permissions) }.count == 1
    }
}

/// One two-line row of the table: the action title over its line of help at the leading edge,
/// the keys and their buttons at the trailing edge, with an optional gray or amber line under it.
struct ShortcutsTableRow<Trailing: View>: View {

    let title: String
    let help: String
    /// The short word for a missing access, standing in the line of help in warning ink.
    var blockedWord: String? = nil
    /// The whole reason behind the blocked word, on the word as its help text.
    var blockedHelp: String? = nil
    let isSelected: Bool
    let detail: ShortcutsRowDetail?
    var reviewAccess: (() -> Void)? = nil
    var reviewAccessTitle: String? = nil
    var searchTerms: [String] = []
    /// The narrowest page: the keys and buttons move under the text of the row.
    var compact = false
    /// Draws the row as the pointer would leave it, for a picture. The app never sets it.
    var forceHover = false
    /// A fixed row is read, not chosen: no plate, no hand and no click, so it never looks active.
    var isFixed = false
    let onSelect: () -> Void
    let onActivate: () -> Void
    let trailing: () -> Trailing
    @State private var isHovering = false

    init(title: String, help: String, blockedWord: String? = nil, blockedHelp: String? = nil,
         isSelected: Bool, detail: ShortcutsRowDetail?,
         reviewAccess: (() -> Void)? = nil, reviewAccessTitle: String? = nil,
         searchTerms: [String] = [], compact: Bool = false,
         forceHover: Bool = false, isFixed: Bool = false,
         onSelect: @escaping () -> Void, onActivate: @escaping () -> Void,
         @ViewBuilder trailing: @escaping () -> Trailing) {
        self.title = title
        self.help = help
        self.blockedWord = blockedWord
        self.blockedHelp = blockedHelp
        self.isSelected = isSelected
        self.detail = detail
        self.reviewAccess = reviewAccess
        self.reviewAccessTitle = reviewAccessTitle
        self.searchTerms = searchTerms
        self.compact = compact
        self.forceHover = forceHover
        self.isFixed = isFixed
        self.onSelect = onSelect
        self.onActivate = onActivate
        self.trailing = trailing
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if compact {
                // The narrowest page gives the text the whole width and sets the keys and
                // buttons under it, so neither side is cut to a stem.
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    textBlock
                    trailing()
                }
                .padding(.vertical, TranscriberTheme.spacing6)
            } else {
                HStack(alignment: .center, spacing: TranscriberTheme.spacing12) {
                    textBlock
                    Spacer(minLength: TranscriberTheme.spacing8)
                    trailing()
                }
                .padding(.vertical, TranscriberTheme.spacing4)
            }
            if let detail {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        Text(detail.text)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(detail.isWarning ? TranscriberTheme.warningText : TranscriberTheme.textRow)
                            .fixedSize(horizontal: false, vertical: true)
                        if let review = detail.reviewAccess {
                            TranscriberSettingControl.InlineRecoveryAction(
                                title: TranscriberSettingControl.reviewAccessTitle,
                                help: ShortcutsCopy.Messages.reviewAccessHelp, action: review)
                        }
                        Spacer(minLength: 0)
                        if detail.conflictSentence == nil { replaceButton(detail) }
                    }
                    if let sentence = detail.conflictSentence {
                        HStack(spacing: TranscriberTheme.spacing8) {
                            Text(sentence)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.warningText)
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                            replaceButton(detail)
                        }
                    }
                }
                .padding(.bottom, TranscriberTheme.spacing8)
            }
        }
        .padding(.horizontal, ShortcutsViewMetrics.rowHorizontalInset)
        .frame(minHeight: rem(ShortcutsTableMetrics.rowHeight))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TranscriberSelectionPlate(isSelected: isSelected && !isFixed,
                                              isHovering: (isHovering || forceHover) && !isFixed,
                                              radius: TranscriberSharedSize.plateCorner))
        .contentShape(Rectangle())
        .onTapGesture(count: 2) { if !isFixed { onActivate() } }
        .modifier(ShortcutsRowPointer(active: !isFixed))
        .simultaneousGesture(TapGesture().onEnded { if !isFixed { onSelect() } })
        .onHover { isHovering = !isFixed && $0 }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(isSelected && !isFixed ? [.isSelected] : [])
    }

    /// The hand belongs to a row a click acts on; a fixed row keeps the arrow and stays readable.
    private struct ShortcutsRowPointer: ViewModifier {
        let active: Bool

        @ViewBuilder
        func body(content: Content) -> some View {
            if active { content.transcriberPointer() } else { content }
        }
    }

    @ViewBuilder
    private func replaceButton(_ detail: ShortcutsRowDetail) -> some View {
        if let title = detail.replacementTitle, let onReplace = detail.onReplace {
            Button(action: onReplace) { TranscriberButtonLabel(title) }
                .buttonStyle(.transcriber(.secondary, size: .compact))
                .controlSize(.small)
                .fixedSize()
        }
    }

    /// The title over its line of help. A long title and a long help line wrap whole rather
    /// than ending in a stem, and a blocked shortcut names its missing access on the same
    /// line with the button that opens it.
    private var textBlock: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            TranscriberSearchHighlight(title, terms: searchTerms)
                .font(TranscriberTheme.font(size: TranscriberListMetrics.titleSize, weight: .semibold))
                .foregroundStyle(TranscriberTheme.textPrimary)
                .lineLimit(2)
                .truncationMode(.tail)
                .fixedSize(horizontal: false, vertical: true)
                .transcriberHelp(title)
            // The blocked word and its button share the help line while they fit beside it. In a
            // page too narrow for all three they stand under it, the button under the word where
            // needed, so the warning is never cut.
            TranscriberLineElseLayout(fallback: .firstAlone, spacing: TranscriberTheme.spacing8,
                                      lineSpacing: TranscriberTheme.spacing2) {
                helpText
                blockedText
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var helpText: some View {
        Text(help)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textRow)
            .transcriberCut(help, lines: 2)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// The blocked word with its Review access button, as the second part of the help line.
    @ViewBuilder
    private var blockedText: some View {
        if let blockedWord {
            Text(blockedWord)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.warningText)
                .transcriberCut(blockedWord)
                .transcriberHelp(blockedHelp ?? blockedWord)
        }
        if let reviewAccess {
            TranscriberSettingControl.InlineRecoveryAction(
                title: reviewAccessTitle ?? TranscriberSettingControl.reviewAccessTitle,
                help: ShortcutsCopy.Messages.reviewAccessHelp, action: reviewAccess)
        }
    }
}

// MARK: - 2c. RECORDER CELL
/// The key caps of one shortcut in straight columns, right aligned in the keys width so the
/// same modifier stands under itself on every row. A long key name sizes its cap to its glyph.
/// Under the text of a compact row the caps start at the text edge instead, so no chord
/// floats indented under its row.
struct ShortcutKeyCaps: View {
    let parts: [String]
    /// Starts the caps at the leading edge, for a row where the keys stand under the text.
    var leadingAligned = false

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            ForEach(Array(parts.enumerated()), id: \.offset) { _, part in
                TranscriberKeyCap(glyph: part, fixedWidth: part.count == 1 ? ShortcutsTableMetrics.keyCapWidth : nil)
            }
        }
        .frame(width: rem(ShortcutsTableMetrics.keysWidth), alignment: leadingAligned ? .leading : .trailing)
    }
}

/// The keys of a global shortcut and the field it records into: caps at rest that open the
/// recording, a bordered field with a caret and the held modifiers while it listens, and a
/// spinner while the new keys save.
struct ShortcutRecorderCell: View {
    enum CellState: Equatable {
        case idle
        case recording(held: NSEvent.ModifierFlags)
        case saving
    }

    let parts: [String]
    let state: CellState
    let isEnabled: Bool
    let accessibilityName: String
    /// True only for a live recording, whose caret blinks. A preview holds its caret still.
    var isLiveRecording = false
    /// Starts the caps at the leading edge, for a compact row under its text.
    var leadingAligned = false
    let onPress: () -> Void
    var onCancel: () -> Void = {}
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var caretVisible = true
    @State private var isHovered = false

    init(parts: [String], state: CellState, isEnabled: Bool, accessibilityName: String,
         isLiveRecording: Bool = false, leadingAligned: Bool = false,
         onPress: @escaping () -> Void, onCancel: @escaping () -> Void = {}) {
        self.parts = parts
        self.state = state
        self.isEnabled = isEnabled
        self.accessibilityName = accessibilityName
        self.isLiveRecording = isLiveRecording
        self.leadingAligned = leadingAligned
        self.onPress = onPress
        self.onCancel = onCancel
    }

    var body: some View {
        Group {
            switch state {
            case .idle:
                Button(action: onPress) {
                    recorderBox(edge: isHovered && isEnabled ? TranscriberFieldStyle.hoverEdge : nil) {
                        ShortcutKeyCaps(parts: parts, leadingAligned: true)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(ShortcutRecorderButtonStyle())
                .onHover { isHovered = $0 }
                .transcriberHelp(ShortcutsCopy.Recorder.idleHelp)
                .accessibilityLabel(accessibilityName)
                .accessibilityValue(accessibilityValue)
                .accessibilityHint(ShortcutsCopy.recordsNewHint)
            case .recording(let held):
                // Cancel stands before the box, so the box keeps its place while it records.
                HStack(spacing: TranscriberTheme.spacing8) {
                    if leadingAligned {
                        captureField(held: held)
                        cancelButton
                    } else {
                        cancelButton
                        captureField(held: held)
                    }
                }
            case .saving:
                // The old keys leave while the new ones save, so the word stands whole here.
                recorderBox(edge: nil) {
                    HStack(spacing: TranscriberTheme.spacing6) {
                        ProgressView().transcriberSpinner()
                        Text(ShortcutsCopy.Recorder.saving)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textRow)
                    }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(accessibilityName)
                .accessibilityValue(accessibilityValue)
            }
        }
        .onAppear {
            guard isLiveRecording, !reduceMotion else { return }
            withAnimation(.easeInOut(duration: ShortcutsViewMetrics.caretBlinkDuration).repeatForever(autoreverses: true)) { caretVisible = false }
        }
    }

    /// The field a recording waits in: a caret before its prompt until a modifier is held,
    /// then a cap for each held modifier in the room the prompt leaves.
    private func captureField(held: NSEvent.ModifierFlags) -> some View {
        recorderBox(edge: TranscriberTheme.textLabel) {
            HStack(spacing: TranscriberTheme.spacing4) {
                if Self.showsRecordingPrompt(held: held) {
                    Rectangle()
                        .fill(TranscriberTheme.textPrimary)
                        .frame(width: ShortcutsViewMetrics.caretWidth, height: TranscriberTheme.spacing14)
                        .opacity(Self.caretOpacity(isLive: isLiveRecording, reduceMotion: reduceMotion, visible: caretVisible))
                        .accessibilityHidden(true)
                    Text(ShortcutsCopy.Recorder.pressNewKeys)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                } else {
                    ForEach(Self.heldCaps(held), id: \.self) { glyph in
                        TranscriberKeyCap(glyph: glyph)
                    }
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ShortcutsCopy.Recorder.pressNewKeysLabel)
        .accessibilityValue(Self.glyphs(held).joined(separator: " "))
    }

    /// The one box of a shortcut that can be changed, at rest and while it records, so a person
    /// sees what can be clicked and nothing moves when it is.
    private func recorderBox<Content: View>(edge: Color?, @ViewBuilder content: () -> Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
        return content()
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(width: rem(ShortcutsTableMetrics.captureWidth), height: rem(ShortcutsTableMetrics.recorderHeight),
                   alignment: .leading)
            .background(TranscriberFieldStyle.fill(looksEnabled: isEnabled), in: shape)
            .overlay {
                shape.strokeBorder(edge ?? (isEnabled ? TranscriberTheme.borderStrong : TranscriberTheme.listBorder),
                                   lineWidth: TranscriberTheme.hairline)
                    .allowsHitTesting(false)
            }
    }

    private var cancelButton: some View {
        Button(action: onCancel) {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(ShortcutsCopy.cancel)
                    .font(TranscriberControlSize.regular.font())
                TranscriberKeyCap(glyph: ShortcutsCopy.Recorder.escGlyph)
            }
            .padding(.horizontal, rem(TranscriberControlSize.regular.sidePadding))
        }
        .buttonStyle(.transcriber(.secondary, size: .regular))
        // The row's text gives way before the button's word does.
        .fixedSize()
        .transcriberHelp(ShortcutsCopy.Recorder.escapeHelp)
        .accessibilityLabel(ShortcutsCopy.Recorder.cancelRecording)
        .accessibilityIdentifier("shortcuts.recording.cancel")
    }

    /// The prompt shows until a modifier is held, then the caps take its room.
    static func showsRecordingPrompt(held: NSEvent.ModifierFlags) -> Bool {
        glyphs(held).isEmpty
    }

    /// What the recording field draws: a cap for each held modifier, and one cap for four or
    /// five of them, which would not fit the field side by side.
    static func heldCaps(_ flags: NSEvent.ModifierFlags) -> [String] {
        let all = glyphs(flags)
        guard all.count > 3 else { return all }
        return [all.map { $0 == ShortcutsCopy.Recorder.fn ? ShortcutsCopy.Recorder.fnSpaced : $0 }.joined()]
    }

    /// The held modifiers, in the macOS order.
    static func glyphs(_ flags: NSEvent.ModifierFlags) -> [String] {
        var glyphs: [String] = []
        if flags.contains(.function) { glyphs.append(ShortcutsCopy.Recorder.fn) }
        if flags.contains(.control) { glyphs.append(ShortcutsCopy.Recorder.control) }
        if flags.contains(.option) { glyphs.append(ShortcutsCopy.Recorder.option) }
        if flags.contains(.shift) { glyphs.append(ShortcutsCopy.Recorder.shift) }
        if flags.contains(.command) { glyphs.append(ShortcutsCopy.Recorder.command) }
        return glyphs
    }

    /// A live recording caret blinks, and Reduce Motion holds it still, as a preview does.
    static func caretOpacity(isLive: Bool, reduceMotion: Bool, visible: Bool) -> Double {
        guard isLive, !reduceMotion else { return 1 }
        return visible ? 1 : 0
    }

    private var accessibilityValue: String {
        switch state {
        case .idle: isEnabled ? parts.joined() : ShortcutsCopy.Recorder.offValue(parts.joined())
        case .recording(let held): ([ShortcutsCopy.Recorder.recordingValue] + Self.glyphs(held)).joined(separator: ", ")
        case .saving: ShortcutsCopy.Recorder.savingValue
        }
    }
}

// MARK: - 2d. MENU SOURCE AND RENDER PREVIEW
/// The menu bar the table lists and checks for conflicts: the app's own when it is installed,
/// else the same menus built fresh, so a window drawn without the app still lists them.
@MainActor
enum ShortcutsMenuSource {
    private static let built = AppDelegate().standardMenus().mainMenu

    static var mainMenu: NSMenu {
        if let menu = NSApp?.mainMenu, !menu.items.isEmpty { return menu }
        return built
    }
}

/// A state the screenshot reference draws the page in: a search, a filter, a selection, a row
/// under the pointer and a row shown recording with some modifiers held, or saving its new
/// keys. The app always starts with none.
struct ShortcutsRenderPreview: Equatable {
    var query = ""
    var filter: ShortcutsFilter = .all
    var selection: String?
    var hover: String?
    var recording: ShortcutAssignment?
    var held: NSEvent.ModifierFlags = []
    var saving: ShortcutAssignment?
}

private struct ShortcutsRenderPreviewKey: EnvironmentKey {
    static let defaultValue: ShortcutsRenderPreview? = nil
}

extension EnvironmentValues {
    var shortcutsRenderPreview: ShortcutsRenderPreview? {
        get { self[ShortcutsRenderPreviewKey.self] }
        set { self[ShortcutsRenderPreviewKey.self] = newValue }
    }
}

// MARK: - 3. ACTIVATION DELAY DRAFT
/// Keep an editable draft so intermediate values (including an empty field)
/// never change the saved shortcut timing.
struct ActivationDelayDraft {
    var text: String

    private(set) var resetRevision: Int

    init(value: Int, resetRevision: Int = 0) {
        text = String(value)
        self.resetRevision = resetRevision
    }

    mutating func commit(fallback: Int, resetRevision: Int = 0) -> Int {
        // A reset may remove this field before its onChange callback runs.
        // Never let a late blur/disappearance commit undo that reset.
        guard self.resetRevision == resetRevision else {
            self = Self(value: fallback, resetRevision: resetRevision)
            return fallback
        }
        let value = HotkeyTriggerTiming.clampedMilliseconds(
            Int(text.trimmingCharacters(in: .whitespacesAndNewlines)) ?? fallback
        )
        text = String(value)
        return value
    }
}

// MARK: - 4. ACTIVATION DELAY FIELD
private struct ActivationDelayField: View {
    let value: Int
    let onCommit: (Int) -> Void
    @Binding var resetRevision: Int
    @State private var draft: ActivationDelayDraft
    @FocusState private var focused: Bool

    init(value: Int, resetRevision: Binding<Int>, onCommit: @escaping (Int) -> Void) {
        self.value = value
        self.onCommit = onCommit
        _resetRevision = resetRevision
        _draft = State(initialValue: ActivationDelayDraft(value: value, resetRevision: resetRevision.wrappedValue))
    }

    var body: some View {
        TextField("", text: $draft.text)
            .focused($focused)
            // A focused field shows only its caret, never a focus ring.
            .focusEffectDisabled()
            .accessibilityLabel(ShortcutsCopy.DelayField.label)
            .onSubmit(commit)
            .onChange(of: focused) { _, focused in
                if !focused { commit() }
            }
            .onChange(of: value) { _, value in
                if !focused { draft = ActivationDelayDraft(value: value, resetRevision: resetRevision) }
            }
            .onChange(of: resetRevision) { _, revision in
                draft = ActivationDelayDraft(value: value, resetRevision: revision)
            }
            .onDisappear { commit() }
    }

    private func commit() {
        let committed = draft.commit(fallback: value, resetRevision: resetRevision)
        if committed != value { onCommit(committed) }
    }
}
// MARK: - SHORTCUTS VIEW METRICS
/// Unzoomed lengths and the monospaced delay field size for the shortcuts page. The theme applies
/// the window zoom when it builds a font or reads a length.
private enum ShortcutsViewMetrics {
    static var caretWidth: CGFloat { rem(1) }
    /// How long the capture caret takes to turn over while keys are recorded.
    static let caretBlinkDuration = 0.55
    static let delayFieldSize: CGFloat = TranscriberStep.text13
    static let delayFieldWidth: CGFloat = 56

    static var optionRowSpacing: CGFloat { rem(TranscriberStep.space10) }
    static var rowHorizontalInset: CGFloat { rem(TranscriberStep.space10) }
}
