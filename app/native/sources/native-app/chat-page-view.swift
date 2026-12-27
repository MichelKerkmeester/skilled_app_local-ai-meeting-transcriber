// ───────────────────────────────────────────────────────────────
// MODULE: Chat Page
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Chat as a page of the main window: the chat list, the conversation and the right pane
// with Sources and Settings, under one page bar. The separate chat window and the floating
// panel keep drawing the same coordinator, so a chat shows on every surface at once. The
// fold rules, the scope chips and the starting scope are pure rules here so a test reaches
// them without a window.
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. LAYOUT PLAN
/// How the page shares its width: the list and the right pane fold away below their
/// thresholds, in unzoomed points of content, and a folded pane opens over the
/// conversation when the person asks for it. An unmeasured width keeps every part.
enum ChatPageLayoutPlan {
    /// Below this content width the right pane folds into a Sources button.
    static let paneFoldWidth: CGFloat = 904
    /// Below this content width the chat list folds into a history button.
    static let listFoldWidth: CGFloat = 620

    struct Plan: Equatable {
        var showsList: Bool
        var showsPane: Bool
        /// True when the pane stands over the conversation instead of beside it.
        var paneOverlays: Bool
    }

    static func plan(unzoomedWidth: CGFloat, paneRequested: Bool, listRequested: Bool) -> Plan {
        guard unzoomedWidth > 0 else {
            return Plan(showsList: true, showsPane: true, paneOverlays: false)
        }
        let showsPane = unzoomedWidth >= paneFoldWidth || paneRequested
        return Plan(
            showsList: unzoomedWidth >= listFoldWidth || listRequested,
            showsPane: showsPane,
            paneOverlays: showsPane && unzoomedWidth < paneFoldWidth)
    }
}

// MARK: - 2. SCOPE LOGIC
/// The scope chips of the composer and the scope a new chat starts with, as pure rules over
/// the stored scope, the folder names and the meeting choices.
enum ChatPageScopeLogic {
    /// One limit of the scope, as its composer chip reads. Removing it widens the scope.
    struct Chip: Equatable, Identifiable {
        enum Kind: Equatable {
            case folder(Int64)
            case dateRange
            case meeting(Int64)
            case all
        }
        let kind: Kind
        let title: String
        var id: String {
            switch kind {
            case .folder(let id): "folder-\(id)"
            case .dateRange: "dates"
            case .meeting(let id): "meeting-\(id)"
            case .all: "all"
            }
        }
        /// What VoiceOver reads for the chip's remove control.
        var spokenRemove: String { "Remove \(title)" }
    }

    /// The moving last 30 days ending today, as the concrete range a scope stores.
    static func last30Days(now: Date, calendar: Calendar = .current) -> (start: Date, end: Date) {
        let today = calendar.startOfDay(for: now)
        let start = calendar.date(byAdding: .day, value: -30, to: today) ?? today
        let end = calendar.date(byAdding: .day, value: 1, to: today) ?? today
        return (start, end)
    }

    /// Whether a scope's dates are the last 30 days as of `now`, by its stored flag or by
    /// spelling exactly that window.
    static func isLast30Days(_ scope: MeetingChatScope, now: Date, calendar: Calendar = .current) -> Bool {
        if scope.isLast30Days == true { return true }
        guard let start = scope.startDate, let end = scope.endDateExclusive else { return false }
        let window = last30Days(now: now, calendar: calendar)
        return start == window.start && end == window.end
    }

    /// The scope a new chat starts with: the scope used last, rebased when it was the moving
    /// last 30 days. Before any scope was used it is all meetings of the last 30 days. A
    /// stored range that spells a last-30-days window for its own last day also moves, so a
    /// scope remembered before the flag existed still follows the day.
    static func startingScope(lastUsed: MeetingChatScope?, now: Date, calendar: Calendar = .current) -> MeetingChatScope {
        guard let lastUsed else {
            let window = last30Days(now: now, calendar: calendar)
            return .init(selection: .all, startDate: window.start, endDateExclusive: window.end, isLast30Days: true)
        }
        var scope = lastUsed
        if scope.isLast30Days == true || isLast30Days(lastUsed, now: lastUsed.endDateExclusive.map { $0.addingTimeInterval(-1) } ?? now, calendar: calendar) {
            let window = last30Days(now: now, calendar: calendar)
            scope.startDate = window.start
            scope.endDateExclusive = window.end
            scope.isLast30Days = true
        }
        return scope
    }

    /// One chip per limit of the scope: the folder or the chosen meetings or all saved
    /// meetings first, then the date range when one is set.
    static func chips(
        scope: MeetingChatScope,
        folderName: (Int64) -> String?,
        meetingTitle: (Int64) -> String?,
        now: Date,
        calendar: Calendar = .current
    ) -> [Chip] {
        var result: [Chip] = []
        switch scope.selection {
        case .all:
            result.append(.init(kind: .all, title: "All saved meetings"))
        case .folder(let id):
            result.append(.init(kind: .folder(id), title: folderName(id) ?? "Folder"))
        case .meetings(let ids):
            for id in ids {
                result.append(.init(kind: .meeting(id), title: meetingTitle(id) ?? "Unavailable meeting"))
            }
        }
        if scope.startDate != nil || scope.endDateExclusive != nil {
            result.append(.init(kind: .dateRange, title: dateTitle(scope, now: now, calendar: calendar)))
        }
        return result
    }

    static func dateTitle(_ scope: MeetingChatScope, now: Date, calendar: Calendar = .current) -> String {
        if isLast30Days(scope, now: now, calendar: calendar) { return "Last 30 days" }
        let start = scope.startDate.map { TranscriberDateFormatting.listDate($0) }
        let end = scope.endDateExclusive.map { TranscriberDateFormatting.listDate($0.addingTimeInterval(-1)) }
        return [start, end].compactMap { $0 }.joined(separator: " – ")
    }

    /// The scope without one chip's limit. Removing the folder widens to all saved meetings,
    /// whose chip then says so. Removing the last chosen meeting leaves the empty scope.
    static func removing(_ chip: Chip, from scope: MeetingChatScope) -> MeetingChatScope {
        var next = scope
        switch chip.kind {
        case .folder:
            next.selection = .all
        case .all:
            next.selection = .meetings([])
            next.startDate = nil
            next.endDateExclusive = nil
            next.isLast30Days = nil
        case .meeting(let id):
            if case .meetings(var ids) = next.selection {
                ids.removeAll { $0 == id }
                next.selection = .meetings(ids)
            }
        case .dateRange:
            next.startDate = nil
            next.endDateExclusive = nil
            next.isLast30Days = nil
        }
        return next
    }

    /// The meetings a scope matches, newest first as the choices already stand.
    static func matchingChoices(scope: MeetingChatScope, choices: [MeetingChatSourceChoice]) -> [MeetingChatSourceChoice] {
        choices.filter { choice in
            let inSelection: Bool
            switch scope.selection {
            case .all: inSelection = true
            case .folder(let id): inSelection = choice.folderID == id
            case .meetings(let ids): inSelection = ids.contains(choice.id)
            }
            guard inSelection else { return false }
            if let start = scope.startDate, choice.startDate < start { return false }
            if let end = scope.endDateExclusive, choice.startDate >= end { return false }
            return true
        }
    }

    static func countLabel(_ count: Int) -> String {
        ChatIndexLogic.count(count, "meeting")
    }

    /// The rest line under the first scope cards: how many meetings stay hidden, and from
    /// which month when they all come from one, such as "2 more from November". A rest
    /// across months keeps the plain count.
    static func restLabel(remaining: [MeetingChatSourceChoice], locale: Locale = .current,
                          calendar: Calendar = .current) -> String {
        guard let first = remaining.first else { return "" }
        let month = calendar.dateComponents([.year, .month], from: first.startDate)
        let oneMonth = remaining.allSatisfy {
            calendar.dateComponents([.year, .month], from: $0.startDate) == month
        }
        let count = "\(remaining.count) more"
        guard oneMonth else { return count }
        var style = Date.FormatStyle.dateTime.month(.wide)
        style.locale = locale
        style.timeZone = calendar.timeZone
        return "\(count) from \(first.startDate.formatted(style))"
    }

    /// The words under a scope meeting card: its day and clock time, then its length. A
    /// meeting of the day itself reads Today with its clock time, through the same day rule
    /// the People pages' last-met words use. Every other day reads its numbered date.
    static func cardSubline(_ choice: MeetingChatSourceChoice, now: Date = Date()) -> String {
        let day = PeopleTable.lastMetLabel(choice.startDate, now: now)
        let when = "\(day) \(TranscriberDateFormatting.clockTime(choice.startDate))"
        guard let length = ChatPageSourceLogic.lengthLabel(seconds: choice.meetingLengthSeconds) else { return when }
        return "\(when) · \(length)"
    }
}

// MARK: - 3. SUGGESTIONS AND KEYS
/// The new chat's suggestion buttons: the four prepared questions, read as the question
/// each one puts in the field. A press prepares it for review and sends nothing.
enum ChatPageSuggestions {
    static func title(for action: MeetingChatQuickAction, scope: MeetingChatScope, now: Date,
                      calendar: Calendar = .current, userName: String?) -> String {
        let prompt = action.prepare(scope: scope, now: now, calendar: calendar, userDisplayName: userName)
        let first = firstSentence(prompt.text)
        return first.isEmpty ? action.label : first
    }

    /// The prepared text up to its first sentence end, with the end mark kept.
    static func firstSentence(_ text: String) -> String {
        let terminators: Set<Character> = [".", "?", "!"]
        for index in text.indices {
            let character = text[index]
            guard terminators.contains(character) else { continue }
            let next = text.index(after: index)
            if next == text.endIndex || text[next] == " " {
                return String(text[..<next]).trimmingCharacters(in: .whitespaces)
            }
        }
        return text.trimmingCharacters(in: .whitespaces)
    }
}

/// The Chat page's own keys. Command-N keeps starting a meeting everywhere.
enum ChatPageKeys {
    static let newChat = TranscriberShortcut("o", [.command, .shift])
    static let settings = ChatPopoverKeys.chatSettings
    static let find = SidebarShortcuts.search
    /// The page bar's Actions key, as the action bars of the other pages carry it.
    static let actions = MeetingsBottomEdge.actionsShortcut
}

/// The two tabs of the page's right pane.
enum ChatPagePaneTab: String, CaseIterable, Identifiable {
    case sources, settings
    var id: String { rawValue }
    var title: String {
        switch self {
        case .sources: "Sources"
        case .settings: "Settings"
        }
    }
}

// MARK: - 4. CHAT PAGE
/// Chat in the main window: page bar, chat list, conversation and the right pane. The
/// separate window stays reachable from Actions with Open in window.
struct ChatPageView: View {
    let appState: AppState
    let controller: TranscriberController

    private static let actionsItemID = "chat.page.actions"

    /// Read from the controller each pass, so a coordinator replaced after a privacy
    /// transition is the one the page draws.
    private var coordinator: MeetingChatCoordinator { controller.meetingChatCoordinator }
    @Environment(\.meetingsTodayNow) private var fixedNow
    @Environment(\.chatPagePreviewTurns) private var previewTurns
    @Environment(\.chatPagePreviewChoices) private var previewChoices
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var paneTab: ChatPagePaneTab = .sources
    @State private var paneRequested = false
    @State private var listRequested = false
    /// The history and pane widths pulls stand at, in unzoomed points, until release.
    @State private var historyWidthPreview: CGFloat? = nil
    @State private var paneWidthPreview: CGFloat? = nil
    /// True while a panel edge holds the keyboard, so the page monitor leaves the side arrows to it.
    @State private var panelResizeFocused = false

    private var chosenHistoryWidth: CGFloat? {
        historyWidthPreview
            ?? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.chatHistory)
    }

    private var chosenPaneWidth: CGFloat? {
        paneWidthPreview
            ?? TranscriberPanelWidthStore.live.storedWidth(panel: TranscriberPanelWidthID.chatPagePane)
    }
    @State private var findRequest = 0
    @State private var focusRequest = 0
    @State private var showScopePicker = false

    init(appState: AppState, controller: TranscriberController) {
        self.appState = appState
        self.controller = controller
    }

    private var now: Date { fixedNow ?? Date() }

    /// The choices the scope cards and the source pane read lengths from.
    private var choices: [MeetingChatSourceChoice] {
        previewChoices ?? coordinator.sourceChoices
    }

    /// The turn whose sources the pane shows: the newest answer that is not deleted.
    private var paneTurn: MeetingChatTurn? {
        let turns = previewTurns ?? coordinator.turns
        return turns.last(where: { $0.state != .sourceDeleted }) ?? turns.last
    }

    /// The citations the pane lists. While an answer is written these are the meetings the
    /// tool results of this turn have really read, published by the coordinator as they
    /// arrive; a turn still writing stores no citations of its own. A finished answer
    /// lists the citations it carries.
    private var paneCitations: [MeetingChatCitation] {
        guard let turn = paneTurn else { return [] }
        if turn.state.isPending {
            return coordinator.pendingReadCitations.isEmpty ? turn.citations : coordinator.pendingReadCitations
        }
        return turn.citations
    }

    private var paneSourceCount: Int {
        MeetingChatSourceGroup.grouped(paneCitations).count
    }

    var body: some View {
        GeometryReader { proxy in
            let zoom = TranscriberTheme.zoom.factor
            let unzoomed = zoom > 0 ? proxy.size.width / zoom : proxy.size.width
            let plan = ChatPageLayoutPlan.plan(unzoomedWidth: unzoomed, paneRequested: paneRequested, listRequested: listRequested)
            VStack(spacing: 0) {
                pageBar(plan: plan)
                HStack(spacing: 0) {
                    if plan.showsList {
                        ChatHistorySidebar(
                            coordinator: coordinator,
                            onFocusComposer: { focusRequest &+= 1 },
                            showsNewChatButton: true,
                            showsActionBar: false,
                            pageRows: true,
                            onNewChat: { startNewChat() })
                            .frame(width: ChatPopoverMetrics.live.historyWidth(window: proxy.size.width,
                                                                                 chosenWidth: chosenHistoryWidth))
                            .overlay(alignment: .trailing) {
                                chatHistoryDivider(window: proxy.size.width)
                            }
                            // The edge stands half over the conversation, so the history draws
                            // over it and the whole edge stays grabbable.
                            .zIndex(TranscriberLayer.raised.zIndex)
                        Rectangle()
                            .fill(TranscriberTheme.listHairline)
                            .frame(width: TranscriberTheme.hairline)
                            .accessibilityHidden(true)
                    }
                    conversation
                    if paneVisible(plan), !plan.paneOverlays {
                        pane(overlays: false)
                            .frame(width: ChatPopoverMetrics.live.inspectorWidth(surface: proxy.size.width,
                                                                                   chosenWidth: chosenPaneWidth))
                            .overlay(alignment: .leading) {
                                chatPaneDivider(window: proxy.size.width)
                            }
                    }
                }
                .overlay(alignment: .trailing) {
                    if paneVisible(plan), plan.paneOverlays {
                        pane(overlays: true)
                            .frame(width: ChatPopoverMetrics.live.inspectorWidth(surface: proxy.size.width,
                                                                                   chosenWidth: chosenPaneWidth))
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(TranscriberTheme.backgroundBase)
        .transcriberKeyMonitor(isActive: true, editorShortcuts: [ChatPageKeys.newChat, ChatPageKeys.settings, ChatPageKeys.actions]) { command, _ in
            if panelResizeFocused, command == .shortcut(.leftArrow) || command == .shortcut(.rightArrow) {
                return false
            }
            if TranscriberContextMenuCoordinator.isAnyOpen { return false }
            switch command {
            case .shortcut(ChatPageKeys.newChat):
                guard !coordinator.isBusy else { return false }
                startNewChat()
                return true
            case .shortcut(ChatPageKeys.settings):
                openSettingsTab()
                return true
            case .shortcut(ChatPageKeys.actions):
                return openActionsMenu()
            default:
                return false
            }
        }
        .onAppear {
            coordinator.prepareSearch()
            coordinator.preparePageDraft(scope: ChatPageScopeLogic.startingScope(lastUsed: appState.config.chatLastScope, now: now))
        }
        .onChange(of: appState.chatFindRequest) { _, _ in findRequest &+= 1 }
        .sheet(isPresented: $showScopePicker) {
            MeetingChatScopePicker(scope: coordinator.scope, folders: appState.folders, meetings: choices) { scope in
                Task { await coordinator.setScope(scope) }
            }
        }
    }

    /// The history column's trailing edge on the Chat page. A pull previews the column and the
    /// conversation beside it and the release stores the width in unzoomed points.
    private func chatHistoryDivider(window: CGFloat) -> some View {
        let store = TranscriberPanelWidthStore.live
        let factor = TranscriberTheme.zoom.factor
        return TranscriberPanelWidthDivider(
            value: ChatPopoverMetrics.live.historyWidth(window: window, chosenWidth: chosenHistoryWidth),
            minimum: rem(ChatPopoverMetrics.minimumHistoryWidth),
            maximum: rem(ChatPopoverMetrics.maximumHistoryWidth),
            standard: ChatPopoverMetrics.live.historyWidth(window: window),
            label: "Chat history width",
            onPreview: { drawn in
                historyWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
            },
            onCommit: { drawn in
                if factor > 0 { store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.chatHistory) }
                historyWidthPreview = nil
            },
            onReset: {
                store.clear(panel: TranscriberPanelWidthID.chatHistory)
                historyWidthPreview = nil
            },
            onFocusChange: { panelResizeFocused = $0 })
            .offset(x: rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
    }

    /// The right pane's leading edge on the Chat page, while it stands docked beside the
    /// conversation. A pull previews both sides and the release stores the width.
    private func chatPaneDivider(window: CGFloat) -> some View {
        let store = TranscriberPanelWidthStore.live
        let factor = TranscriberTheme.zoom.factor
        return TranscriberPanelWidthDivider(
            value: ChatPopoverMetrics.live.inspectorWidth(surface: window, chosenWidth: chosenPaneWidth),
            minimum: rem(ChatPopoverMetrics.minimumInspectorWidth),
            maximum: rem(ChatPopoverMetrics.maximumInspectorWidth),
            standard: ChatPopoverMetrics.live.inspectorWidth(surface: window),
            side: .trailing,
            label: "Chat pane width",
            onPreview: { drawn in
                paneWidthPreview = drawn.map { factor > 0 ? $0 / factor : $0 }
            },
            onCommit: { drawn in
                if factor > 0 { store.setWidth(drawn / factor, panel: TranscriberPanelWidthID.chatPagePane) }
                paneWidthPreview = nil
            },
            onReset: {
                store.clear(panel: TranscriberPanelWidthID.chatPagePane)
                paneWidthPreview = nil
            },
            onFocusChange: { panelResizeFocused = $0 })
            .offset(x: -rem(TranscriberPaneDividerMetrics.verticalEdgeWidth) / 2)
    }

    /// Whether the right pane stands at all: the plan allows it, and there is an answer to
    /// source, the Settings tab is open, or the person asked for Sources. A new chat has no
    /// pane until its first answer.
    private func paneVisible(_ plan: ChatPageLayoutPlan.Plan) -> Bool {
        plan.showsPane && (paneRequested || paneTab == .settings || paneTurn != nil)
    }

    private var conversation: some View {
        EquatableMeetingChatPageView(content: MeetingChatView(
            appState: appState,
            controller: controller,
            coordinator: coordinator,
            docked: false,
            focusRequest: focusRequest,
            findRequest: findRequest,
            onEscape: nil,
            surface: .page,
            onOpenChatSettings: { openSettingsTab() }))
            .equatable()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func pane(overlays: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                TranscriberUnderlineTabs(options: ChatPagePaneTab.allCases, selection: $paneTab,
                                        accessibilityLabel: "Chat details", title: tabTitle, badge: tabBadge)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if overlays {
                    Button { paneRequested = false } label: {
                        TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                    }
                    .buttonStyle(.transcriberIcon(size: .regular))
                    .help("Close")
                    .accessibilityLabel("Close")
                }
            }
            .padding(.horizontal, TranscriberTheme.spacing20)
            .padding(.top, TranscriberTheme.spacing8)
            if paneTab == .sources {
                ChatSourcePane(
                    citations: paneCitations,
                    selectedKey: Binding(
                        get: { coordinator.selectedSourceKey },
                        set: { coordinator.selectedSourceKey = $0 }),
                    choices: choices,
                    meeting: { controller.meeting(id: $0) },
                    coordinator: coordinator,
                    onOpen: { citation in
                        guard let sessionID = paneTurn?.sessionID else { return }
                        controller.showMeetingChatSource(.init(citation: citation, sessionID: sessionID))
                    },
                    audioHold: { controller.meetingAudioHold(for: $0) },
                    pendingNote: paneTurn?.state.isPending == true ? "Source numbers appear when the answer is ready." : nil,
                    showsPendingChecks: paneTurn?.state.isPending == true)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ChatSettingsTabContent(
                    appState: appState,
                    controller: controller,
                    coordinator: coordinator,
                    onChooseScope: { showScopePicker = true },
                    onClose: { paneTab = .sources })
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        // The pane stands on the conversation's own ground with one line at its leading
        // edge, as the detail pane of the other pages stands: same ground, same edge.
        .background(TranscriberTheme.backgroundBase)
        .overlay(alignment: .leading) {
            TranscriberDivider(orientation: .vertical)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(paneTab.title)
    }

    private func tabTitle(_ tab: ChatPagePaneTab) -> String { tab.title }

    /// The small plate after Sources: how many source meetings the newest answer cites.
    private func tabBadge(_ tab: ChatPagePaneTab) -> String? {
        guard tab == .sources, paneSourceCount > 0 else { return nil }
        return "\(paneSourceCount)"
    }

    /// The page's first row, as every list page draws it: the glyph and the name, then the
    /// page's own actions and Actions. They are item actions, which the bar never drops for
    /// room, since a folded chat list or source pane has no other button that opens it.
    private func pageBar(plan: ChatPageLayoutPlan.Plan) -> some View {
        TranscriberActionBar(
            title: "Chat",
            titleSymbol: DashboardTab.meetingChat.barSymbol,
            itemActions: barItems(plan: plan),
            onActions: { _ = openActionsMenu() },
            actionsShortcut: ChatPageKeys.actions,
            placement: .headerWithRule)
            .overlay(alignment: .trailing) {
                Color.clear
                    .frame(width: rem(TerminalPageLayoutLogic.actionsMenuRegionWidth),
                           height: rem(TranscriberActionBar.height))
                    .allowsHitTesting(false)
                    .transcriberItemContextMenu(itemID: Self.actionsItemID, title: "Chat",
                                                sections: actionsSections, keepsSectionTitles: true,
                                                width: TranscriberListMetrics.describedPanelWidth)
            }
    }

    private func barItems(plan: ChatPageLayoutPlan.Plan) -> [TranscriberActionBarItem] {
        var items: [TranscriberActionBarItem] = []
        if !plan.showsList {
            items.append(TranscriberActionBarItem(id: "chat.page.history", label: "Chats", kind: .quiet,
                                                  spoken: "Show chat history", help: "Show chat history") {
                listRequested.toggle()
            })
        }
        if !plan.showsPane {
            items.append(TranscriberActionBarItem(id: "chat.page.sources", label: "Sources", kind: .quiet,
                                                  spoken: paneSourceCount > 0 ? "Sources, \(paneSourceCount)" : "Sources",
                                                  help: "Show sources") {
                paneRequested = true
            })
        }
        items.append(TranscriberActionBarItem(id: "chat.page.new", label: ChatPopoverCopy.newChat,
                                              shortcut: ChatPageKeys.newChat,
                                              help: "New chat (\(ChatPageKeys.newChat.label))",
                                              isEnabled: !coordinator.isBusy, action: startNewChat))
        return items
    }

    private func openActionsMenu() -> Bool {
        TranscriberSecondaryClickRegistry.shared.trigger(itemID: Self.actionsItemID)
    }

    private var actionsSections: [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        sections.append(TranscriberActionSection(id: "chat-page", title: "Chat", actions: [
            TranscriberAction(id: "chat-page-new", title: "New chat", symbol: "plus", shortcut: ChatPageKeys.newChat, isEnabled: !coordinator.isBusy) {
                startNewChat()
            },
            TranscriberAction(id: "chat-page-find", title: "Find in chat", symbol: "magnifyingglass", shortcut: ChatPageKeys.find) {
                findRequest &+= 1
            },
            TranscriberAction(id: "chat-page-settings", title: "Chat settings", symbol: "sliders.horizontal.3", shortcut: ChatPageKeys.settings) {
                openSettingsTab()
            },
            TranscriberAction(id: "chat-page-window", title: "Open in window", symbol: "arrow.up.right.square") {
                controller.showMeetingChatWindow(mode: .chat)
            },
        ]))
        if let turn = paneTurn, turn.originalAnswer != nil,
           let session = coordinator.sessions.first(where: { $0.id == turn.sessionID }) {
            var answerActions: [TranscriberAction] = [
                TranscriberAction(id: "chat-page-copy", title: "Copy answer", symbol: "doc.on.doc") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(MeetingChatExporter.clipboardText(turn: turn), forType: .string)
                },
            ]
            if turn.editableDraft != nil {
                answerActions.append(TranscriberAction(id: "chat-page-copy-draft", title: "Copy edited draft", symbol: "doc.on.doc") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(MeetingChatExporter.clipboardText(turn: turn, useEditedDraft: true), forType: .string)
                })
            }
            sections.append(TranscriberActionSection(id: "chat-page-answer", title: "Answer", actions: answerActions))
            let exportRows = MeetingChatExporter.exportChoices(hasEditedDraft: turn.editableDraft != nil).map { choice in
                TranscriberAction(id: "chat-page-" + choice.id, title: choice.title,
                             symbol: choice.format == .pdf ? "doc.richtext" : "doc.text") {
                    MeetingChatExporter.export(turn: turn, session: session, useEditedDraft: choice.useEditedDraft,
                                               format: choice.format, databaseURL: coordinator.store.databaseURL)
                }
            }
            sections.append(TranscriberActionSection(id: "chat-page-export", actions: exportRows))
        }
        return sections
    }

    private func startNewChat() {
        coordinator.startDraft(scope: ChatPageScopeLogic.startingScope(lastUsed: appState.config.chatLastScope, now: now))
        paneTab = .sources
        listRequested = false
        focusRequest &+= 1
    }

    private func openSettingsTab() {
        paneTab = .settings
        paneRequested = true
    }
}

/// The page conversation compared on the inputs that change what it draws. A width step
/// describes the page again, and the conversation reads its own size, so without this
/// shell every step would run its body and rebuild the composer and the answers the
/// step does not change. Every stored input the conversation takes is compared: its
/// surface, its requests, its fold and float, and the host width it measures the
/// inspector against. The closures stay out of the comparison apart from whether each
/// stands. They write the state the shell stands in, so an older closure does the same
/// work. What the conversation reads itself, the coordinator, the app state, the
/// configuration, the zoom and the environment, still reaches its body directly.
struct EquatableMeetingChatPageView: View, Equatable {
    let content: MeetingChatView

    static func == (left: Self, right: Self) -> Bool {
        left.content.docked == right.content.docked
            && left.content.focusRequest == right.content.focusRequest
            && left.content.findRequest == right.content.findRequest
            && left.content.floats == right.content.floats
            && left.content.isFoldedAway == right.content.isFoldedAway
            && left.content.surface == right.content.surface
            && left.content.windowSidebarVisible == right.content.windowSidebarVisible
            && left.content.closeFindRequest == right.content.closeFindRequest
            && left.content.closeInspectorRequest == right.content.closeInspectorRequest
            && left.content.hostWidth == right.content.hostWidth
            && (left.content.onEscape == nil) == (right.content.onEscape == nil)
            && (left.content.onWindowSidebarToggle == nil) == (right.content.onWindowSidebarToggle == nil)
            && (left.content.onFindOpenChange == nil) == (right.content.onFindOpenChange == nil)
            && (left.content.onInspectorOpenChange == nil) == (right.content.onInspectorOpenChange == nil)
            && (left.content.onOpenChatSettings == nil) == (right.content.onOpenChatSettings == nil)
            && left.content.appState === right.content.appState
            && left.content.controller === right.content.controller
            && left.content.coordinator === right.content.coordinator
    }

    var body: some View { content }
}

extension TranscriberController {
    /// Remembers the scope the person chose in a chat, so the next new chat starts with it.
    func rememberChatScope(_ scope: MeetingChatScope) {
        guard appState.config.chatLastScope != scope else { return }
        updateConfig { $0.chatLastScope = scope }
    }
}
