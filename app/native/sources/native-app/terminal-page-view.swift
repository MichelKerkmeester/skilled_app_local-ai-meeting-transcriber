// ───────────────────────────────────────────────────────────────
// MODULE: Terminal Page View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import TranscriberCore
import AppKit
import Observation
import SwiftUI
import UniformTypeIdentifiers

// MARK: - 1. TAB MODEL
/// One tab of the Terminal page: its kind, its own session and its own process. Switching tabs
/// never touches another tab's session, so a shell keeps its output while the other kind shows.
struct TerminalTab: Identifiable, Hashable {
    let id: UUID
    let kind: TerminalTabKind
    let session: AgentTerminalSession

    init(id: UUID = UUID(), kind: TerminalTabKind, session: AgentTerminalSession) {
        self.id = id
        self.kind = kind
        self.session = session
    }

    static func == (left: Self, right: Self) -> Bool { left.id == right.id }

    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

/// What closing the shown tab may do: close at once, ask first because a process is running, or
/// refuse because the page keeps at least one tab.
enum TerminalTabCloseDecision: Equatable {
    case close
    case confirm
    case refusedLast

    static func decide(running: Bool, isLast: Bool) -> TerminalTabCloseDecision {
        if isLast { return .refusedLast }
        return running ? .confirm : .close
    }
}

/// The sessions of the Terminal page, held by the app state so the chat window's Terminal face can
/// show the same Agent shell the page shows. Creating a tab starts no process: a session holds no
/// shell until its Start button runs.
@MainActor
@Observable
final class TerminalTabStore {
    private(set) var tabs: [TerminalTab]
    var selectedID: UUID?
    @ObservationIgnored private let notificationCenter: NotificationCenter

    init(agentSession: AgentTerminalSession? = nil, shellSession: AgentTerminalSession? = nil,
         notificationCenter: NotificationCenter = .default) {
        self.notificationCenter = notificationCenter
        let shell = TerminalTab(kind: .shell, session: shellSession ?? AgentTerminalSession(notificationCenter: notificationCenter))
        let agent = TerminalTab(kind: .agent, session: agentSession ?? .shared)
        tabs = [shell, agent]
        selectedID = shell.id
    }

    var selectedTab: TerminalTab? {
        tabs.first { $0.id == selectedID } ?? tabs.first
    }

    /// The Agent shell the chat window shows: the page's first Agent tab while one stands, and the
    /// shared session otherwise, so the window keeps its Terminal after the tab was closed.
    var windowAgentSession: AgentTerminalSession {
        tabs.first { $0.kind == .agent }?.session ?? AgentTerminalSession.shared
    }

    func select(id: UUID) {
        guard tabs.contains(where: { $0.id == id }) else { return }
        selectedID = id
    }

    /// Adds a tab of the shown kind and shows it. No process starts: the new tab's session is idle
    /// until its Start button runs.
    @discardableResult
    func addTab(kind: TerminalTabKind) -> TerminalTab {
        let tab = TerminalTab(kind: kind, session: AgentTerminalSession(notificationCenter: notificationCenter))
        tabs.append(tab)
        selectedID = tab.id
        return tab
    }

    /// Closes a tab and ends its shell when one runs. Closing the shown tab shows its neighbour,
    /// so the page never stands empty while a tab remains.
    func closeTab(id: UUID) {
        guard tabs.count > 1, let index = tabs.firstIndex(where: { $0.id == id }) else { return }
        let closing = tabs[index]
        closing.session.releaseHosting(surface: "Terminal page")
        closing.session.hangUp()
        closing.session.dispose()
        tabs.remove(at: index)
        if selectedID == id {
            selectedID = tabs[min(index, tabs.count - 1)].id
        }
    }
}

// MARK: - 2. PAGE LAYOUT LOGIC
/// How the page shares its width: the list stands beside the shell until the content is narrow,
/// then it folds into a button that opens it over the shell, so the shell keeps its least width.
enum TerminalPageLayoutLogic {
    /// Below this many unzoomed points of content width the list folds away.
    static let foldBelowUnzoomed: CGFloat = 704
    /// The least width, in unzoomed points, the terminal keeps visible beside the folded list.
    static let minimumTerminalUnzoomed: CGFloat = 420
    /// The least width of the folded list, in unzoomed points. Below it no title can be read, and
    /// the list lies over the shell only until it is closed.
    static let minimumOverlayListUnzoomed: CGFloat = 240
    /// The width of the page bar's trailing edge the Actions menu anchors to: the divider and
    /// the Actions button with its key cap.
    static let actionsMenuRegionWidth: CGFloat = 112

    static func unzoomed(_ width: CGFloat, factor: CGFloat) -> CGFloat {
        factor > 0 ? width / factor : width
    }

    static func showsListInline(contentWidth: CGFloat, zoomFactor: CGFloat) -> Bool {
        unzoomed(contentWidth, factor: zoomFactor) >= foldBelowUnzoomed
    }

    /// The side panel width in unzoomed points at a content width: the fluid role's clamp, read
    /// without the zoom so the fold and the overlay compare in one measure.
    static func sidePanelUnzoomed(contentWidthUnzoomed: CGFloat) -> CGFloat {
        let role = TranscriberFluidLength.sidePanel
        return role.minimum <= role.maximum
            ? TranscriberFluidLength.clamp(role.minimum, contentWidthUnzoomed * role.share, role.maximum)
            : role.minimum
    }

    /// Where the folded list starts against the shell's top, so it stands `gap` under the
    /// Meetings button, which sits centred in the tab head.
    static func overlayListTop(barHeight: CGFloat, buttonHeight: CGFloat, gap: CGFloat) -> CGFloat {
        gap - (barHeight - buttonHeight) / 2
    }

    /// The folded list's width in unzoomed points: the side panel width, cut so the terminal
    /// behind it keeps its least width, but never below what its titles need.
    static func overlayListWidthUnzoomed(contentWidthUnzoomed: CGFloat) -> CGFloat {
        min(sidePanelUnzoomed(contentWidthUnzoomed: contentWidthUnzoomed),
            max(contentWidthUnzoomed - minimumTerminalUnzoomed, minimumOverlayListUnzoomed),
            max(contentWidthUnzoomed, 0))
    }
}

// MARK: - 3. TERMINAL PAGE
/// The Terminal page: the meeting list at the left, the shell at the right, and a drag from a row
/// into the shell that inserts a number or a quoted title without running anything. Opening the
/// page starts no process, and the permanent notice stands above the terminal of every tab.
struct TerminalPageView: View {
    let appState: AppState
    let controller: TranscriberController

    @State private var query = ""
    /// The folded items of the folder browser rows now standing, kept by those rows
    /// so a redraw or a letter in the find field folds no title again.
    @State private var recordedItemsCache = TerminalRecordedItemsCache()
    @State private var selectedMeetingID: Int64?
    @State private var listOverlayOpen = false
    @State private var confirmCloseTab = false
    @Environment(\.terminalRenderPreview) private var renderPreview

    private static let actionsItemID = "terminal.pageActions"
    private static let newTabShortcut = TranscriberShortcut("t", .command)
    private static let actionsShortcut = TranscriberShortcut("k", .command)

    private var store: TerminalTabStore { appState.terminalTabs }

    private var items: [TerminalMeetingItem] {
        recordedItemsCache.items(from: appState.folderBrowserMeetings)
    }

    private var selectedTab: TerminalTab? { store.selectedTab }

    private var isSelectedSessionRunning: Bool {
        selectedTab?.session.state == .running
    }

    private var anySessionStillRunning: Bool {
        store.tabs.contains { $0.session.shellWasStillRunning }
    }

    var body: some View {
        VStack(spacing: 0) {
            pageBar
            if appState.privateMode {
                privateFace
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                GeometryReader { proxy in
                    content(width: proxy.size.width)
                }
            }
        }
        .background(TranscriberTheme.backgroundBase)
        .onChange(of: appState.privateMode) { _, isPrivate in
            guard isPrivate else { return }
            AccessibilityNotification.Announcement(
                AgentTerminalScreenPolicy.disabledTitle + ". " + AgentTerminalScreenPolicy.disabledDetail
            ).post()
        }
        .transcriberDialog(isPresented: $confirmCloseTab, title: TerminalCopy.Page.closeRunningTitle,
                           message: TerminalCopy.Page.closeRunningMessage, actions: [
            .init(title: TerminalCopy.Page.closeTab, role: .destructive) {
                if let tab = selectedTab { store.closeTab(id: tab.id) }
            },
            .cancel(TerminalCopy.Page.cancel),
        ])
    }

    // MARK: - Page bar

    /// The page head: the shared action bar at its usual height, with New tab as its second
    /// action and Actions opening the menu registered over the bar's trailing edge. The keys
    /// stand on hidden buttons, as on the other pages whose bar buttons carry no shortcut: the
    /// bar draws the key caps from the labels it is given.
    private var pageBar: some View {
        ZStack {
            TranscriberActionBar(
                title: TerminalCopy.Page.title,
                titleSymbol: DashboardTab.terminal.barSymbol,
                secondaryLabel: appState.privateMode ? nil : TerminalCopy.Page.newTab,
                secondaryShortcut: Self.newTabShortcut,
                secondaryEnabled: !appState.privateMode,
                onSecondary: addTab,
                onAsk: nil,
                onActions: openActionsMenu,
                placement: .headerWithRule)
            HStack(spacing: 0) {
                Spacer(minLength: 0)
                Color.clear
                    .frame(width: rem(TerminalPageLayoutLogic.actionsMenuRegionWidth),
                           height: rem(TranscriberActionBar.height))
                    .allowsHitTesting(false)
                    .transcriberItemContextMenu(itemID: Self.actionsItemID, title: TerminalCopy.Page.title,
                                                sections: actionSections,
                                                isEnabled: !appState.privateMode)
            }
            ZStack {
                Button(action: addTab) {}
                    .keyboardShortcut("t", modifiers: .command)
                Button(action: openActionsMenu) {}
                    .keyboardShortcut("k", modifiers: .command)
            }
            .disabled(appState.privateMode)
            .frame(width: 0, height: 0)
            .opacity(0)
            .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .contain)
    }

    private func openActionsMenu() {
        guard !appState.privateMode else { return }
        _ = TranscriberSecondaryClickRegistry.shared.trigger(itemID: Self.actionsItemID)
    }

    private var actionSections: [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = [
            TranscriberActionSection(id: "terminal", title: TerminalCopy.Page.title, actions: [
                TranscriberAction(id: "new-tab", title: TerminalCopy.Page.newTab, symbol: "plus",
                                  shortcut: Self.newTabShortcut) { addTab() },
                TranscriberAction(id: "close-tab", title: TerminalCopy.Page.closeTab, symbol: "xmark",
                                  isEnabled: store.tabs.count > 1) { requestClose() },
            ]),
        ]
        if let item = selectedItem {
            sections.append(TranscriberActionSection(id: "meeting", title: item.title, actions: [
                TranscriberAction(id: "insert-number", title: TerminalCopy.Page.insertNumber, symbol: "number",
                                  isEnabled: isSelectedSessionRunning) { insert(.number, item) },
                TranscriberAction(id: "insert-title", title: TerminalCopy.Page.insertTitle, symbol: "textformat",
                                  isEnabled: isSelectedSessionRunning) { insert(.title, item) },
            ]))
        }
        return sections
    }

    private var selectedItem: TerminalMeetingItem? {
        let id = renderPreview?.selectedMeetingID ?? selectedMeetingID
        guard let id else { return nil }
        return items.first { $0.id == id }
    }

    // MARK: - Content

    @ViewBuilder
    private func content(width: CGFloat) -> some View {
        let factor = TranscriberTheme.zoom.factor
        let inline = TerminalPageLayoutLogic.showsListInline(contentWidth: width, zoomFactor: factor)
        let listWidth = TranscriberFluidLength.sidePanel.points(width: width, factor: factor)
        let overlayWidth = TerminalPageLayoutLogic.overlayListWidthUnzoomed(
            contentWidthUnzoomed: TerminalPageLayoutLogic.unzoomed(width, factor: factor)) * factor
        let overlayShown = listOverlayOpen || renderPreview?.showsListOverlay == true
        HStack(spacing: 0) {
            if inline {
                meetingList(width: listWidth)
                TranscriberDivider(orientation: .vertical)
                    .allowsHitTesting(false)
            }
            terminalColumn(folded: !inline, overlayWidth: overlayWidth, overlayShown: overlayShown)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onKeyPress(.escape) {
            guard !inline, overlayShown else { return .ignored }
            listOverlayOpen = false
            return .handled
        }
    }

    private func meetingList(width: CGFloat) -> some View {
        TerminalMeetingList(items: items, query: $query,
                            selectedID: Binding(get: { renderPreview?.selectedMeetingID ?? selectedMeetingID },
                                                set: { selectedMeetingID = $0 }),
                            isInsertEnabled: isSelectedSessionRunning,
                            onInsert: insert)
            .frame(width: width)
            .frame(maxHeight: .infinity)
    }

    private func terminalColumn(folded: Bool, overlayWidth: CGFloat, overlayShown: Bool) -> some View {
        VStack(spacing: 0) {
            tabHead(folded: folded)
            if let tab = selectedTab {
                // The folded list opens over the shell only, under the tab head, so the Meetings
                // button that folds it away stays reachable above it.
                AgentTerminalScreen(appState: appState, controller: controller,
                                    session: tab.session, kind: tab.kind, surface: "Terminal page")
                    .id(tab.id)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay(alignment: .leading) {
                        if folded, overlayShown {
                            meetingList(width: overlayWidth)
                                .background(TranscriberTheme.backgroundBase)
                                .overlay {
                                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                                        .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                                        .allowsHitTesting(false)
                                }
                                .transcriberElevation(.floating)
                                .padding(.top, TerminalPageLayoutLogic.overlayListTop(
                                    barHeight: rem(TranscriberPageGrid.pageBarHeight),
                                    buttonHeight: rem(TranscriberControlSize.regular.height),
                                    gap: TranscriberTheme.spacing8))
                        }
                    }
                    .onDrop(of: [terminalMeetingDragType], delegate: dropDelegate(for: tab.session))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    /// The tabs row: a page-bar high row on the same line as the find field, its tabs and the
    /// shell text below it sharing one edge, a hairline under the row.
    private func tabHead(folded: Bool) -> some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            if folded {
                Button { listOverlayOpen.toggle() } label: {
                    TranscriberButtonLabel(TerminalCopy.Page.meetings)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .transcriberHelp(listOverlayOpen ? TerminalCopy.Page.hideList : TerminalCopy.Page.showList)
                .accessibilityLabel(TerminalCopy.Page.meetings)
                .accessibilityAddTraits(listOverlayOpen ? [.isSelected] : [])
            }
            TranscriberUnderlineTabs(
                options: store.tabs,
                selection: Binding(get: { selectedTab ?? store.tabs[0] },
                                   set: { store.select(id: $0.id) }),
                accessibilityLabel: TerminalCopy.Page.tabsLabel,
                title: { $0.kind.label },
                accessibilityTitle: { tab in
                    TerminalCopy.Page.tabAccessibilityTitle(tab.kind.label, running: tab.session.state == .running)
                },
                showsKeyCaps: false,
                drawsRule: false,
                barHeight: TranscriberPageGrid.pageBarHeight
            )
            Spacer(minLength: TranscriberTheme.spacing8)
            Button(action: addTab) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                    .frame(width: rem(TranscriberControlSize.regular.height), height: rem(TranscriberControlSize.regular.height))
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .transcriberHelp(TerminalCopy.Page.newTabHelp(Self.newTabShortcut.label))
            .accessibilityLabel(TerminalCopy.Page.newTab)
        }
        .padding(.horizontal, TranscriberTheme.spacing20)
        .overlay(alignment: .bottom) {
            TranscriberDivider(tone: .list)
                .allowsHitTesting(false)
        }
        .transcriberItemContextMenu(itemID: "terminal.tabs", title: TerminalCopy.Page.title,
                                    sections: actionSections)
    }

    // MARK: - Actions

    private func addTab() {
        guard !appState.privateMode else { return }
        store.addTab(kind: selectedTab?.kind ?? .shell)
    }

    private func requestClose() {
        guard let tab = selectedTab else { return }
        switch TerminalTabCloseDecision.decide(running: tab.session.state == .running,
                                               isLast: store.tabs.count == 1) {
        case .refusedLast:
            break
        case .confirm:
            confirmCloseTab = true
        case .close:
            store.closeTab(id: tab.id)
        }
    }

    /// The one insert path: drag, Return, Option-Return and the menus all land here. The meeting
    /// is read back from the list as it stands now, so a meeting deleted while the list was open
    /// inserts nothing, and a send lands only while the shown tab's process runs.
    private func insert(_ choice: TerminalInsertChoice, _ item: TerminalMeetingItem) {
        guard let tab = selectedTab else { return }
        guard let meeting = items.first(where: { $0.id == item.id }) else { return }
        if tab.session.insertMeetingText(choice: choice, id: meeting.id, title: meeting.title,
                                         sharing: controller.sharingState(ofMeeting: meeting.id)) {
            tab.session.focusTerminal()
        }
    }

    private func dropDelegate(for session: AgentTerminalSession) -> TerminalDropDelegate {
        let byID = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
        return TerminalDropDelegate(session: session, sharing: { [controller] in controller.sharingState(ofMeeting: $0) }) { id in byID[id] }
    }

    /// The face of the page while Privacy is on. It names why no shell runs and offers the two
    /// ways onward. The words and the buttons stay separate elements, so VoiceOver and Tab
    /// reach each button on its own. A shell that had to be ended is named under the line.
    private var privateFace: some View {
        TranscriberEmptyState(symbol: "eye.slash", title: TerminalCopy.Page.privateTitle,
                              detail: privateDetail) {
            VStack(spacing: TranscriberTheme.spacing4) {
                Button(action: turnPrivacyOff) {
                    TranscriberButtonLabel(TerminalCopy.Page.turnPrivacyOff)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .fixedSize()
                Button(action: openMistralSettings) {
                    Text(TerminalCopy.Page.openMistralSettings)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                }
                .buttonStyle(.transcriber(.quiet, size: .regular))
                .fixedSize()
            }
        }
        .padding(.horizontal, TranscriberTheme.pageInset)
        .transcriberEmptyPlacement()
        .background(TranscriberTheme.backgroundBase)
        .accessibilityIdentifier("terminal.page.private")
    }

    private var privateDetail: String {
        anySessionStillRunning
            ? TerminalCopy.Page.privateDetail + "\n" + AgentTerminalScreenPolicy.stillRunningMessage
            : TerminalCopy.Page.privateDetail
    }

    /// Turning Privacy off takes the same path as the Privacy switch, so the mode, the saved
    /// preference and the paused services change together. The switch carries no confirmation,
    /// so this button carries none either.
    private func turnPrivacyOff() {
        controller.setPrivateMode(false)
        AccessibilityNotification.Announcement(
            TranscriberPrivacyLogic.announcement(isOn: false)).post()
    }

    /// The Privacy mode row stands in the Mistral group of the Dictation settings pane, so the
    /// button opens that pane at the row. The Privacy pane holds the permissions of macOS and
    /// no Privacy mode row.
    private func openMistralSettings() {
        controller.openSettings(.pane(.dictation),
                                anchor: SettingsSearchIndex.anchor(SettingsCopy.Mistral.privacyTitle),
                                source: "Terminal")
    }
}

// MARK: - 4. DROP DELEGATE
/// The drop target on the terminal: a meeting drag lands as its number, or as its quoted title
/// when Option was held at the drag's start. A drag of any other kind is refused here, so
/// the terminal view answers it by itself, and a drop while nothing runs inserts nothing.
struct TerminalDropDelegate: DropDelegate {
    let session: AgentTerminalSession
    let sharing: @MainActor (Int64) -> MeetingSharingState
    let lookup: @MainActor (Int64) -> TerminalMeetingItem?

    func validateDrop(info: DropInfo) -> Bool {
        guard info.hasItemsConforming(to: [terminalMeetingDragType]) else { return false }
        return MainActor.assumeIsolated { session.state == .running }
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: validateDrop(info: info) ? .copy : .forbidden)
    }

    func dropExited(info: DropInfo) {}

    func performDrop(info: DropInfo) -> Bool {
        guard validateDrop(info: info),
              let provider = info.itemProviders(for: [terminalMeetingDragType]).first else { return false }
        let sessionChoice = MainActor.assumeIsolated { TerminalDragSession.choice }
        let sessionID = MainActor.assumeIsolated { TerminalDragSession.meetingID }
        provider.loadDataRepresentation(forTypeIdentifier: terminalMeetingDragType.identifier) { data, _ in
            let decoded = data.flatMap { String(data: $0, encoding: .utf8) }
                .flatMap(TerminalDragSession.decode)
            let choice = decoded?.choice ?? sessionChoice
            let id = decoded?.meetingID ?? sessionID
            guard let choice, let id else { return }
            Task { @MainActor [session, lookup, sharing] in
                guard let item = lookup(id) else { return }
                _ = session.insertMeetingText(choice: choice, id: item.id, title: item.title, sharing: sharing(item.id))
            }
        }
        return true
    }
}
