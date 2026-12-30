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

extension PerformanceCounters.Name {
    /// The Chat page body was described again.
    static let chatPageBodyRuns = PerformanceCounters.Name(rawValue: "chatPageBodyRuns")
}

// MARK: - 1. LAYOUT PLAN
/// How the page shares its width: the list and the right pane fold away below their
/// thresholds, in unzoomed points of content, and a folded pane opens over the
/// conversation when the person asks for it. An unmeasured width keeps every part.
enum ChatPageLayoutPlan {
    /// Below this content width the right pane folds into a Sources button.
    static let paneFoldWidth: CGFloat = 904
    /// Below this content width the chat list folds into a history button.
    static let listFoldWidth: CGFloat = 620
    /// The defaults key that remembers whether the chat list stands open on the start page.
    static let startHistoryOpenKey = "chat.page.startHistoryOpen.v1"

    struct Plan: Equatable {
        var showsList: Bool
        var showsPane: Bool
        /// True when the pane stands over the conversation instead of beside it.
        var paneOverlays: Bool
    }

    /// The start page takes the remembered list choice alone, so the column keeps the
    /// whole page while the list stands folded. A conversation keeps the width rule.
    static func plan(unzoomedWidth: CGFloat, paneRequested: Bool, listRequested: Bool,
                     isStartPage: Bool = false, startListOpen: Bool = false) -> Plan {
        if isStartPage {
            let showsPane = unzoomedWidth <= 0 || unzoomedWidth >= paneFoldWidth || paneRequested
            return Plan(
                showsList: startListOpen,
                showsPane: showsPane,
                paneOverlays: showsPane && unzoomedWidth > 0 && unzoomedWidth < paneFoldWidth)
        }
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

    /// The chips the start page scope row shows: one per chosen thing. The default
    /// all-meetings chip stands away here, because the row's trigger already says so.
    static func startChips(
        scope: MeetingChatScope,
        folderName: (Int64) -> String?,
        meetingTitle: (Int64) -> String?,
        now: Date,
        calendar: Calendar = .current
    ) -> [Chip] {
        chips(scope: scope, folderName: folderName, meetingTitle: meetingTitle, now: now, calendar: calendar)
            .filter { $0.kind != .all }
    }

    /// What the start page scope trigger reads: the state of the choice and, for the
    /// open choices, how many meetings it matches.
    static func triggerLabel(scope: MeetingChatScope, matched: Int) -> (label: String, count: String?) {
        switch scope.selection {
        case .all:
            return ("All meetings", "\(matched)")
        case .folder:
            return ("\(matched) selected", nil)
        case .meetings(let ids):
            return ids.isEmpty ? ("No meetings selected", nil) : ("\(ids.count) selected", nil)
        }
    }

    /// How many chips the scope row shows before the rest fold into the +N chip: the
    /// widest run that keeps the shown chips and the +N chip on at most two lines.
    struct StartChipPlan: Equatable {
        var shown: Int
        var hidden: Int
        var lines: Int
    }

    static func startChipPlan(widths: [CGFloat], availableWidth: CGFloat, spacing: CGFloat,
                              overflowWidth: CGFloat, maximumLines: Int = 2) -> StartChipPlan {
        guard !widths.isEmpty else { return .init(shown: 0, hidden: 0, lines: 0) }
        func lines(shown: Int, includesOverflow: Bool) -> Int {
            var line = 1
            var used: CGFloat = 0
            for index in 0..<shown {
                let width = widths[index]
                if used + (used > 0 ? spacing : 0) + width <= availableWidth {
                    used += (used > 0 ? spacing : 0) + width
                } else {
                    line += 1
                    used = width
                }
            }
            if includesOverflow {
                if used + (used > 0 ? spacing : 0) + overflowWidth <= availableWidth {
                    used += (used > 0 ? spacing : 0) + overflowWidth
                } else {
                    line += 1
                }
            }
            return line
        }
        var shown = widths.count
        while shown > 0 {
            let hidden = widths.count - shown
            let count = lines(shown: shown, includesOverflow: hidden > 0)
            if count <= maximumLines { return .init(shown: shown, hidden: hidden, lines: count) }
            shown -= 1
        }
        return .init(shown: 0, hidden: widths.count, lines: 1)
    }

    /// The drawn width of one start chip: its padding, glyph, words at the caption
    /// size and its remove cross, with a step of slack so the plan never promises more
    /// room than the chip takes. A chip is never wider than its row.
    static func startChipWidth(title: String, showsIcon: Bool, scale: CGFloat,
                               rowWidth: CGFloat = .infinity) -> CGFloat {
        guard scale > 0 else { return 0 }
        // token-exempt(fontCall): the chip width check measures titles in the system face at the caption size
        let font = NSFont.systemFont(ofSize: TranscriberStep.text11 * scale, weight: .medium)
        let words = (title as NSString).size(withAttributes: [.font: font]).width
        let icon = showsIcon ? TranscriberTheme.glyphSmall + TranscriberTheme.spacing6 : 0
        return min(rowWidth, TranscriberTheme.spacing8 + icon + words
            + TranscriberTheme.spacing6 + 24 * scale + TranscriberTheme.spacing2 + 4 * scale)
    }

    /// The drawn width of the +N chip for a hidden count.
    static func startOverflowWidth(hidden: Int, scale: CGFloat) -> CGFloat {
        guard scale > 0 else { return 0 }
        // token-exempt(fontCall): the overflow width check measures the count in the system face at the caption size
        let font = NSFont.systemFont(ofSize: TranscriberStep.text11 * scale, weight: .medium)
        let words = (("+\(hidden)") as NSString).size(withAttributes: [.font: font]).width
        return 2 * TranscriberTheme.spacing8 + words + 4 * scale
    }

    /// The height the in-window chooser may take: what the window leaves under the
    /// scope row, less the margin, and never more than its standing maximum. A
    /// surface that has not been measured yet takes the maximum.
    static func chooserHeight(surfaceHeight: CGFloat, scopeRowBottom: CGFloat, margin: CGFloat, maximum: CGFloat) -> CGFloat {
        guard surfaceHeight > 0 else { return maximum }
        return min(maximum, max(0, surfaceHeight - scopeRowBottom - margin))
    }

    /// The sheet list height for a window height in drawn points: the standing
    /// height while the window has room, and less as the window closes in, so the
    /// sheet buttons stay in the window. The chrome beside the list takes 340
    /// unzoomed points.
    static func sheetListHeight(windowHeight: CGFloat?, scale: CGFloat) -> CGFloat {
        guard let windowHeight, windowHeight > 0, scale > 0 else { return 240 }
        return min(240, max(88, windowHeight / scale - 340))
    }

    /// The sheet width for a window width in drawn points, capped so the sheet
    /// stands inside the window at every zoom.
    static func sheetWidth(windowWidth: CGFloat?, scale: CGFloat) -> CGFloat {
        guard let windowWidth, windowWidth > 0, scale > 0 else { return 580 }
        return min(580, max(300, windowWidth / scale - 32))
    }

    /// The meetings a scope resolves to, as the chooser toggles them: every meeting
    /// the scope matches today, for a folder, and none stood for yet for all meetings.
    static func resolvedIDs(scope: MeetingChatScope, choices: [MeetingChatSourceChoice]) -> [Int64] {
        matchingChoices(scope: scope, choices: choices).map(\.id)
    }

    /// The scope with one meeting toggled. From all meetings or a folder the choice
    /// becomes that meeting alone, because neither stands for an explicit list yet.
    /// Toggling the last chosen meeting back off returns to all meetings.
    static func togglingMeeting(_ id: Int64, scope: MeetingChatScope, choices: [MeetingChatSourceChoice]) -> MeetingChatScope {
        var next = scope
        switch scope.selection {
        case .meetings(var ids):
            if ids.contains(id) { ids.removeAll { $0 == id } } else { ids.append(id) }
            next.selection = ids.isEmpty ? .all : .meetings(ids.sorted())
        case .all, .folder:
            next.selection = .meetings([id])
        }
        return next
    }

    /// Whether a folder stands checked in the chooser: as the folder scope itself,
    /// or as chosen meetings that are exactly the folder's meetings.
    static func isFolderChecked(_ id: Int64, scope: MeetingChatScope, choices: [MeetingChatSourceChoice]) -> Bool {
        if scope.selection == .folder(id) { return true }
        guard case .meetings(let ids) = scope.selection, !ids.isEmpty else { return false }
        let folderIDs = choices.filter { $0.folderID == id }.map(\.id)
        return !folderIDs.isEmpty && Set(ids) == Set(folderIDs)
    }

    /// The scope with one folder toggled: checking it chooses that folder alone, and
    /// checking it again widens back to all meetings. Dates stand as they are.
    static func togglingFolder(_ id: Int64, scope: MeetingChatScope, choices: [MeetingChatSourceChoice]) -> MeetingChatScope {
        var next = scope
        next.selection = isFolderChecked(id, scope: scope, choices: choices) ? .all : .folder(id)
        return next
    }

    /// Whether every meeting of a person stands in the resolved choice. All meetings
    /// stands for no explicit choice, so nobody is checked there.
    static func isPersonChecked(meetingIDs: [Int64], scope: MeetingChatScope, choices: [MeetingChatSourceChoice]) -> Bool {
        guard !meetingIDs.isEmpty, scope.selection != .all else { return false }
        let resolved = Set(resolvedIDs(scope: scope, choices: choices))
        return meetingIDs.allSatisfy { resolved.contains($0) }
    }

    /// The scope with one person's meetings toggled in or out of the explicit choice.
    /// From a folder the choice starts from that folder's meetings.
    static func togglingPerson(meetingIDs: [Int64], scope: MeetingChatScope, choices: [MeetingChatSourceChoice]) -> MeetingChatScope {
        var next = scope
        let known = Set(choices.map(\.id))
        let wanted = meetingIDs.filter { known.contains($0) }
        guard !wanted.isEmpty else { return next }
        var base: Set<Int64>
        switch scope.selection {
        case .meetings(let ids): base = Set(ids)
        case .folder: base = Set(resolvedIDs(scope: scope, choices: choices))
        case .all: base = []
        }
        if isPersonChecked(meetingIDs: wanted, scope: scope, choices: choices) {
            base.subtract(wanted)
        } else {
            base.formUnion(wanted)
        }
        next.selection = base.isEmpty ? .all : .meetings(base.sorted())
        return next
    }

    /// How many meetings the chooser footer counts as selected. All meetings counts
    /// none, because no thing stands chosen yet.
    static func chooserSelectionCount(scope: MeetingChatScope, choices: [MeetingChatSourceChoice]) -> Int {
        switch scope.selection {
        case .all: 0
        case .folder: resolvedIDs(scope: scope, choices: choices).count
        case .meetings(let ids): ids.count
        }
    }

    /// People by name with the meetings that name them, for the chooser People tab.
    /// A name repeated on one meeting counts once there.
    static func peopleByMeeting(_ byMeeting: [Int64: [String]]) -> [(name: String, meetingIDs: [Int64])] {
        var grouped: [String: Set<Int64>] = [:]
        for (meetingID, names) in byMeeting {
            for name in names where !name.isEmpty {
                grouped[name, default: []].insert(meetingID)
            }
        }
        return grouped.keys.sorted().map { ($0, grouped[$0]?.sorted() ?? []) }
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

/// The start page's four suggestions. With meetings in reach each one asks about a
/// recent meeting by its title and stands under that title. With none, the four
/// prepared questions stand plain. A press only ever fills the field, so no
/// suggestion waits for a model.
enum ChatStartSuggestions {
    struct Suggestion: Equatable, Identifiable {
        var id: String
        var title: String
        var subtitle: String?
        var icon: TranscriberPhosphorName
        /// The full question a press puts in the field. The card title stays short,
        /// so the meeting stands in the field text instead of crowding the card.
        var fieldText: String
        /// The prepared question a plain starter runs when pressed. Nil for a
        /// meeting suggestion, whose field text is the question itself.
        var action: MeetingChatQuickAction?
    }

    static func suggestions(scope: MeetingChatScope, choices: [MeetingChatSourceChoice]) -> [Suggestion] {
        let matched = ChatPageScopeLogic.matchingChoices(scope: scope, choices: choices)
        let pool = matched.isEmpty ? choices : matched
        guard !pool.isEmpty else {
            let icons: [TranscriberPhosphorName] = [.listChecks, .calendarBlank, .cards, .pencilLine]
            return MeetingChatQuickAction.allCases.enumerated().map { index, action in
                .init(id: "starter-" + action.id, title: action.label, subtitle: nil,
                      icon: icons[index % icons.count], fieldText: action.label, action: action)
            }
        }
        let questions = [
            "What was decided?",
            "What is still open?",
            "Who owns the next steps?",
            "Summarize this meeting",
        ]
        let fieldTemplates = [
            "What was decided in %s?",
            "What is still open from %s?",
            "Who owns the next steps from %s?",
            "Summarize %s",
        ]
        let icons: [TranscriberPhosphorName] = [.listChecks, .calendarBlank, .cards, .pencilLine]
        return pool.prefix(4).enumerated().map { index, choice in
            let title = questions[index % questions.count]
            let fieldText = fieldTemplates[index % fieldTemplates.count]
                .replacingOccurrences(of: "%s", with: choice.title)
            return .init(id: "meeting-\(choice.id)", title: title, subtitle: choice.title,
                         icon: icons[index % icons.count], fieldText: fieldText, action: nil)
        }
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
    @Environment(\.chatPageStartHistoryOpen) private var previewStartHistoryOpen
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var paneTab: ChatPagePaneTab = .sources
    @State private var paneRequested = false
    @State private var listRequested = false
    /// Whether the chat list stands open on the start page. The choice is remembered
    /// across launches, so the page opens the way the person left it.
    @State private var startListOpen = UserDefaults.standard.bool(forKey: ChatPageLayoutPlan.startHistoryOpenKey)
    @State private var showSkillsManager = false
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

    /// The new chat start state of the page: no turns stand in the conversation yet.
    private var isStartPage: Bool {
        (previewTurns ?? coordinator.turns).isEmpty && !coordinator.isLoadingConversation
    }

    /// The start page list choice a picture pins, or the remembered choice itself.
    private var effectiveStartListOpen: Bool { previewStartHistoryOpen ?? startListOpen }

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
        let _ = PerformanceCounters.count(.chatPageBodyRuns)
        return GeometryReader { proxy in
            let zoom = TranscriberTheme.zoom.factor
            let unzoomed = zoom > 0 ? proxy.size.width / zoom : proxy.size.width
            let plan = ChatPageLayoutPlan.plan(unzoomedWidth: unzoomed, paneRequested: paneRequested, listRequested: listRequested,
                                                 isStartPage: isStartPage, startListOpen: effectiveStartListOpen)
            let paneShows = paneVisible(plan)
            let historyWidth = plan.showsList
                ? ChatPopoverMetrics.live.historyWidth(window: proxy.size.width, chosenWidth: chosenHistoryWidth)
                : 0
            let paneWidth = paneShows
                ? ChatPopoverMetrics.live.inspectorWidth(surface: proxy.size.width, chosenWidth: chosenPaneWidth)
                : 0
            let columnWidth = proxy.size.width
                - (plan.showsList ? historyWidth + TranscriberTheme.hairline : 0)
                - (paneShows && !plan.paneOverlays ? paneWidth : 0)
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
                            onNewChat: { startNewChat() },
                            controller: controller)
                            .frame(width: historyWidth)
                            .overlay(alignment: .trailing) {
                                chatHistoryDivider(window: proxy.size.width)
                            }
                            // The edge stands half over the conversation, so the history draws
                            // over it and the whole edge stays grabbable.
                            .zIndex(TranscriberLayer.raised.zIndex)
                        TranscriberDivider(orientation: .vertical, tone: .list)
                    }
                    conversation(width: columnWidth)
                    if paneShows, !plan.paneOverlays {
                        pane(overlays: false)
                            .frame(width: paneWidth)
                            .overlay(alignment: .leading) {
                                chatPaneDivider(window: proxy.size.width)
                            }
                    }
                }
                .overlay(alignment: .trailing) {
                    if paneShows, plan.paneOverlays {
                        pane(overlays: true)
                            .frame(width: paneWidth)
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
        .onChange(of: isStartPage) { _, start in
            // A conversation takes the list choice the start page held, so opening or
            // folding the history there keeps that state in the conversation.
            if !start { listRequested = effectiveStartListOpen }
        }
        .sheet(isPresented: $showSkillsManager) {
            ChatSkillsManagerView(appState: appState, controller: controller, onClose: { showSkillsManager = false })
        }
        .sheet(isPresented: $showScopePicker) {
            MeetingChatScopePicker(scope: coordinator.scope, folders: appState.folders, meetings: choices) { scope in
                _ = applyPickedScope(scope)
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

    private func conversation(width: CGFloat) -> some View {
        EquatableMeetingChatPageView(content: MeetingChatView(
            appState: appState,
            controller: controller,
            coordinator: coordinator,
            docked: false,
            focusRequest: focusRequest,
            findRequest: findRequest,
            onEscape: nil,
            surface: .page,
            onOpenChatSettings: { openSettingsTab() },
            hostWidth: width))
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
                    .transcriberIconButton(help: "Close", size: .regular)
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

    /// The bar stands once on every state: the list carries New chat while it stands
    /// open, and the bar carries it while the list stands folded. Sources stands in
    /// the bar only with a conversation, because the start page has no answer to source.
    private func barItems(plan: ChatPageLayoutPlan.Plan) -> [TranscriberActionBarItem] {
        var items: [TranscriberActionBarItem] = []
        if isStartPage {
            let listOpen = effectiveStartListOpen
            items.append(TranscriberActionBarItem(id: "chat.page.history", label: "Chat history", kind: .quiet,
                                                  symbol: .clock,
                                                  spoken: listOpen ? "Hide chat history" : "Show chat history",
                                                  help: listOpen ? "Hide chat history" : "Show chat history") {
                toggleStartList()
            })
            items.append(TranscriberActionBarItem(id: "chat.page.skills", label: "Skills", kind: .quiet,
                                                  symbol: .book, help: "Skills") {
                showSkillsManager = true
            })
            items.append(TranscriberActionBarItem(id: "chat.page.settings", label: "Settings", kind: .quiet,
                                                  symbol: .slidersHorizontal, shortcut: ChatPageKeys.settings,
                                                  spoken: "Chat settings", help: "Chat settings") {
                openSettingsTab()
            })
        } else if !plan.showsList {
            items.append(TranscriberActionBarItem(id: "chat.page.history", label: "Chats", kind: .quiet,
                                                  spoken: "Show chat history", help: "Show chat history") {
                listRequested.toggle()
            })
        }
        if !plan.showsPane && !isStartPage {
            items.append(TranscriberActionBarItem(id: "chat.page.sources", label: "Sources", kind: .quiet,
                                                  spoken: paneSourceCount > 0 ? "Sources, \(paneSourceCount)" : "Sources",
                                                  help: "Show sources") {
                paneRequested = true
            })
        }
        if !plan.showsList {
            items.append(TranscriberActionBarItem(id: "chat.page.new", label: ChatPopoverCopy.newChat,
                                                  shortcut: ChatPageKeys.newChat,
                                                  help: "New chat (\(ChatPageKeys.newChat.label))",
                                                  isEnabled: !coordinator.isBusy, action: startNewChat))
        }
        return items
    }

    /// Opens or folds the chat list on the start page and remembers the choice.
    private func toggleStartList() {
        startListOpen.toggle()
        UserDefaults.standard.set(startListOpen, forKey: ChatPageLayoutPlan.startHistoryOpenKey)
        listRequested = startListOpen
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
                    controller.shareAnswer(.copy, turn: turn) {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(MeetingChatExporter.clipboardText(turn: turn), forType: .string)
                    }
                },
            ]
            if turn.editableDraft != nil {
                answerActions.append(TranscriberAction(id: "chat-page-copy-draft", title: "Copy edited draft", symbol: "doc.on.doc") {
                    controller.shareAnswer(.copy, turn: turn) {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(MeetingChatExporter.clipboardText(turn: turn, useEditedDraft: true), forType: .string)
                    }
                })
            }
            sections.append(TranscriberActionSection(id: "chat-page-answer", title: "Answer", actions: answerActions))
            let exportRows = MeetingChatExporter.exportChoices(hasEditedDraft: turn.editableDraft != nil).map { choice in
                TranscriberAction(id: "chat-page-" + choice.id, title: choice.title,
                             symbol: choice.format == .pdf ? "doc.richtext" : "doc.text") {
                    controller.shareAnswer(.chatExport, turn: turn) {
                        MeetingChatExporter.export(turn: turn, session: session, useEditedDraft: choice.useEditedDraft,
                                                   format: choice.format, databaseURL: coordinator.store.databaseURL)
                    }
                }
            }
            sections.append(TranscriberActionSection(id: "chat-page-export", actions: exportRows))
        }
        return sections
    }

    /// Applies a scope chosen in the page picker, keeping a draft unsaved until its first question registers it.
    @discardableResult
    func applyPickedScope(_ scope: MeetingChatScope) -> Task<Void, Never>? {
        if coordinator.selectedSessionID == nil {
            coordinator.setDraftScope(scope)
            return nil
        }
        return Task { await coordinator.setScope(scope) }
    }

    private func startNewChat() {
        coordinator.startDraft(scope: ChatPageScopeLogic.startingScope(lastUsed: appState.config.chatLastScope, now: now))
        paneTab = .sources
        paneRequested = false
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
