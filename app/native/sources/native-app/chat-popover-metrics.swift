// ───────────────────────────────────────────────────────────────
// MODULE: Chat Popover Metrics
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
//
// Section Index:
// 1. IMPORTS           2. CHAT LAYOUT       3. CHAT METRICS
// 4. KEYS              5. IDENTIFIERS       6. STREAMING
// 7. FIND              8. RENDER
// ───────────────────────────────────────────────────────────────

// The shared numbers of the chat panel and the separate chat window. Every length is a
// multiple of the zoom factor, so both surfaces stay in step with the rest of the app.
// ═══════════════════════════════════════════════════════════════
// MARK: - 1. IMPORTS - Foundation, SwiftUI and the core module
// ═══════════════════════════════════════════════════════════════
import Foundation
import SwiftUI
import TranscriberCore

extension PerformanceCounters.Name {
    /// One explicit measure of a child by a bar or chat layout, asked of the child itself.
    static let barMeasureRequests = PerformanceCounters.Name(rawValue: "barMeasureRequests")
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 2. CHAT LAYOUT - Chat window widths and header heights
// ═══════════════════════════════════════════════════════════════
/// The chat window's layout lengths in unzoomed points. The window docks the inspector only when
/// a 268 point history, the minimum reading column and a 300 point inspector fit side by side, so
/// the conversation never shrinks below a readable measure. The two side columns themselves draw
/// the shared fluid lengths, and these widths are the docking step's measure of them.
enum TranscriberChatLayout {
    static let sidebarWidth: CGFloat = 268
    static let conversationMinimumWidth: CGFloat = 420
    static let inspectorWidth: CGFloat = 300
    static let historySearchHeight: CGFloat = 42
    static let historyFooterHeight: CGFloat = 36
    static let composerMinimumHeight: CGFloat = 44
    static let headerHeight: CGFloat = 44
    /// The narrowest window that holds history, the reading column and the inspector together.
    static let dockMinimumWidth: CGFloat = sidebarWidth + conversationMinimumWidth + inspectorWidth
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 3. CHAT METRICS - Chat panel and window chrome sizes
// ═══════════════════════════════════════════════════════════════
/// The chrome of the chat panel and the chat window: one 44 point header, one 44 point
/// composer row that grows to six lines, a right aligned question pill capped at 70 percent
/// of the width and one remembered window frame.
struct ChatPopoverMetrics: Equatable {
    let scale: CGFloat

    init(scale: CGFloat = TranscriberTheme.zoom.factor) {
        self.scale = scale
    }

    static var live: ChatPopoverMetrics { ChatPopoverMetrics() }
    static let fixed = ChatPopoverMetrics(scale: 1)

    /// Unscaled reference numbers that more than one surface shares.
    static let panelWidth: CGFloat = 560
    /// The least and the most the floating panel takes when its edge is pulled, in unzoomed points.
    static let panelMinimumWidth: CGFloat = 400
    static let panelMaximumWidth: CGFloat = 720
    static let minimumWindowWidth: CGFloat = 520
    static let minimumWindowHeight: CGFloat = 420
    static let defaultWindowWidth: CGFloat = 720
    static let defaultWindowHeight: CGFloat = 620
    static let userPillWidthRatio: CGFloat = 0.70
    /// The room the floating panel leaves on each side of its column.
    static let panelGutter: CGFloat = 16
    /// What one more line of draft adds to the composer.
    static let composerLineHeight: CGFloat = 18
    /// The answer's Export menu, wide enough for its widest row, "Export answer as Markdown".
    /// Panel widths are unzoomed points, so the zoom scales this once when the panel draws.
    static let answerExportPanelWidth: CGFloat = 300
    static let composerMaximumLines = 6
    static let composerMaximumHeightPoints: CGFloat = 144

    /// A length in points at the current scale.
    func rem(_ points: CGFloat) -> CGFloat { points * scale }

    // HEADER  ───────────────────────────────────────────────────
    var headerHeight: CGFloat { rem(44) }
    var headerHorizontalPadding: CGFloat { rem(TranscriberStep.space12) }
    var headerVerticalPadding: CGFloat { rem(TranscriberStep.space6) }
    var headerSpacing: CGFloat { rem(TranscriberStep.space8) }
    // token-exempt(stepValue): the header control square keeps its drawn side in this surface
    var controlSize: CGFloat { rem(32) }
    var titleLineSize: CGFloat { TranscriberStep.text13 }
    var subtitleLineSize: CGFloat { TranscriberStep.text11 }
    var titleSpacing: CGFloat { rem(TranscriberStep.space2) }

    // MESSAGES  ─────────────────────────────────────────────────
    var messageSpacing: CGFloat { rem(28) }
    /// The gap between the parts of one exchange on the Chat page: divider, question and
    /// answer stand one ladder step of 12 points apart, so a whole exchange fits the window
    /// height beside the composer. The window and the panel keep the wider shared spacing.
    var pageMessageSpacing: CGFloat { rem(TranscriberStep.space12) }
    /// The room above the page composer inside its column: with the thread's foot padding
    /// the card stands 12 points under the last message.
    var pageComposerTopPadding: CGFloat { rem(TranscriberStep.space4) }
    var messageColumnMaximumWidth: CGFloat { rem(752) }
    /// The start page column a new chat stands in, measured over its own padding:
    /// the title, field, scope row, suggestions and last chats end on one edge pair.
    var startColumnMaximumWidth: CGFloat { rem(720) }
    /// The most height the start page scope chooser takes inside its window.
    var startScopeChooserMaximumHeight: CGFloat { rem(520) }
    /// The least height of one recent chat row on the start page.
    var recentChatRowMinimumHeight: CGFloat { rem(42) }
    var messagePadding: CGFloat { rem(TranscriberStep.space24) }
    var userPillHorizontalPadding: CGFloat { rem(TranscriberStep.space12) }
    var userPillVerticalPadding: CGFloat { rem(TranscriberStep.space10) }
    var answerLineSize: CGFloat { TranscriberStep.text16 }
    /// The band at the foot of a streaming answer that fades out, about its newest line.
    var streamingFadeHeight: CGFloat { rem(28) }

    // COMPOSER  ─────────────────────────────────────────────────
    var composerRowHeight: CGFloat { rem(44) }
    var composerEditorHeight: CGFloat { rem(34) }
    var composerEditorRowHeight: CGFloat { rem(36) }
    /// The start page field row: room for several lines of a first question above
    /// the tool row, where Send stands beside the model.
    var startComposerEditorRowHeight: CGFloat { rem(70) }
    var composerVerticalPadding: CGFloat { rem(TranscriberStep.space5) }
    var composerHorizontalPadding: CGFloat { rem(TranscriberStep.space12) }
    var composerSpacing: CGFloat { rem(TranscriberStep.space8) }
    var composerTopPadding: CGFloat { rem(TranscriberStep.space8) }
    var composerBottomPadding: CGFloat { rem(TranscriberStep.space12) }
    /// The composer, its chips and its lists end 12 points outside the message text on both sides
    /// in the popover surfaces, in a wide window as in the smallest one.
    var composerMaximumWidth: CGFloat { messageColumnMaximumWidth - 2 * composerHorizontalPadding }
    /// The Chat page composer stands on the thread edges: its card ends where the message
    /// text ends, in a wide window as in the smallest one.
    var pageComposerMaximumWidth: CGFloat { messageColumnMaximumWidth - 2 * messagePadding }
    var composerMaximumHeight: CGFloat { rem(Self.composerMaximumHeightPoints) }
    // token-exempt(stepValue): the send button square keeps its drawn side in this surface
    var sendButtonSize: CGFloat { rem(24) }
    /// The plus is the same 24 point square as Send, so the two ends of the row match.
    var plusButtonSize: CGFloat { sendButtonSize }
    /// The native editor's top and bottom text inset. The editor and its placeholder both read
    /// it, so the placeholder's first line sits exactly where the caret's does.
    var composerTextInset: CGFloat { rem(8) }
    /// AppKit's line fragment padding. The editor keeps it unzoomed, so the placeholder does too.
    static let editorLineFragmentPadding: CGFloat = TranscriberStep.space5
    var placeholderLeading: CGFloat { Self.editorLineFragmentPadding }
    var placeholderTop: CGFloat { composerTextInset }
    /// How far the plus and Send sit above the row's bottom: half the room a one-line editor
    /// leaves around a 24 point button. A one-line row is centred on one line this way, and a
    /// grown draft keeps both buttons level with its last line instead of drifting to its middle.
    var composerButtonBottomInset: CGFloat { (composerEditorHeight - sendButtonSize) / 2 }
    /// The field chrome's inset around the editor row.
    var composerFieldHorizontalInset: CGFloat { rem(TranscriberStep.space14) }
    var composerFieldVerticalInset: CGFloat { rem(TranscriberStep.space4) }

    /// The vertical centre of each part of a one-line composer row, from the row's bottom, for
    /// the alignment check: the plus, the placeholder's line, the caret's line and Send.
    func oneLineCentres(lineHeight: CGFloat) -> (plus: CGFloat, placeholder: CGFloat, caret: CGFloat, send: CGFloat) {
        let editorBottom: CGFloat = 0
        let caret = editorBottom + composerEditorHeight - composerTextInset - lineHeight / 2
        let placeholder = editorBottom + composerEditorHeight - placeholderTop - lineHeight / 2
        let button = composerButtonBottomInset + sendButtonSize / 2
        return (button, placeholder, caret, button)
    }

    // CHAT SETTINGS INSPECTOR  ──────────────────────────────────
    /// Below this window width the inspector overlays the conversation instead of docking, so
    /// the conversation keeps a readable column at the 520 point minimum.
    static let inspectorDockMinimumWidth: CGFloat = TranscriberChatLayout.dockMinimumWidth
    /// Below this height the empty chat drops its display glyph before the composer gives up any room.
    static let emptyStateGlyphMinimumHeight: CGFloat = 220

    /// Below this height, in unzoomed points, the empty chat drops its prepared questions. They
    /// leave before the glyph and the title.
    static let emptyStateQuestionsMinimumHeight: CGFloat = 340

    /// The narrowest column at which the four prepared questions stand in one row, in unzoomed
    /// points. A wide window clears it. The default window does not and takes two rows of two.
    static let questionRowColumnWidth: CGFloat = 160
    var questionRowColumnMinimum: CGFloat { rem(Self.questionRowColumnWidth) }

    /// Whether the empty chat has room for its prepared questions. `availableHeight` is the drawn
    /// height of the chat, so the limit scales with the zoom.
    func emptyStateShowsQuestions(availableHeight: CGFloat) -> Bool {
        availableHeight >= rem(Self.emptyStateQuestionsMinimumHeight)
    }

    /// Whether the inspector docks beside the conversation or overlays it.
    func inspectorDocks(surface: ChatPresentationSurface, width: CGFloat) -> Bool {
        surface == .window && width >= rem(Self.inspectorDockMinimumWidth)
    }

    /// Whether the shared scrim lies over the reading area: every open inspector that does not dock
    /// stands over it. The history's rule reads this one too, so both step at the same width.
    func showsInspectorScrim(surface: ChatPresentationSurface, width: CGFloat, inspectorOpen: Bool) -> Bool {
        inspectorOpen && !inspectorDocks(surface: surface, width: width)
    }

    /// The least and the most the history column and the inspector take when their edges are
    /// pulled, in unzoomed points.
    static let minimumHistoryWidth: CGFloat = 180
    static let maximumHistoryWidth: CGFloat = 400
    static let minimumInspectorWidth: CGFloat = 240
    static let maximumInspectorWidth: CGFloat = 480

    /// Whether the window is too narrow to hold the history column beside the reading column's
    /// minimum. The history then gives way, and the header offers the recent chats as a menu.
    /// An unmeasured width keeps the column. A chosen history width gives way sooner, so the
    /// reading column keeps its minimum where the window has no room for both.
    func historyGivesWay(width: CGFloat, chosenHistoryWidth: CGFloat? = nil) -> Bool {
        width > 0 && width < historyWidth(window: width, chosenWidth: chosenHistoryWidth)
            + rem(TranscriberChatLayout.conversationMinimumWidth)
    }

    /// Whether the history column is left out: in a window too narrow for it, and while an open
    /// inspector overlays the window, so the conversation keeps its full minimum width.
    func overlayHidesHistory(surface: ChatPresentationSurface, width: CGFloat, inspectorOpen: Bool,
                             chosenHistoryWidth: CGFloat? = nil) -> Bool {
        (surface == .window && historyGivesWay(width: width, chosenHistoryWidth: chosenHistoryWidth))
            || showsInspectorScrim(surface: surface, width: width, inspectorOpen: inspectorOpen)
    }

    /// At a short window height the empty state drops its glyph so the composer keeps its 44 point
    /// row. The height is the drawn one, so the limit scales with the zoom as the questions' does.
    func emptyStateShowsGlyph(availableHeight: CGFloat) -> Bool {
        availableHeight >= rem(Self.emptyStateGlyphMinimumHeight)
    }

    /// The "/" list drops its "Review before sending" note below this width, so the note is drawn
    /// whole or not at all. It is the foot's natural width: its side room, the Insert hint, the
    /// note, the three text buttons and the gaps between them.
    static let slashReviewMinimumWidth: CGFloat = 428

    /// The width of the "/" and "@" lists in unzoomed points: the composer's own, so both share its
    /// edges. The described panel's width stands in only while the composer is unmeasured, and
    /// `offered`, the column width in unzoomed points, caps the list so a stale or grown measure
    /// can never push it past the composer.
    func slashListWidth(room: CGFloat, offered: CGFloat) -> CGFloat {
        guard room > 0, scale > 0 else { return TranscriberListMetrics.describedPanelWidth }
        return min(room / scale, offered)
    }

    /// The title row of a "/" or "@" list with its hairline, and what the foot's buttons take over
    /// the shared footer height. The panel does not count either in the height it is given.
    static let suggestionHeaderHeight: CGFloat = 34
    static let suggestionExtraHeight: CGFloat = suggestionHeaderHeight + 1 + 2
    /// Room between the header's rule and the top of a list that fills the window.
    static let suggestionTopGap: CGFloat = TranscriberStep.space8
    /// The gap between a list and the composer's parts under it.
    private static let suggestionListGap: CGFloat = TranscriberStep.space6
    /// Two whole rows, the line that says the list goes on, and the foot.
    static let suggestionMinimumHeight: CGFloat = 149

    /// The most height, in unzoomed points, the "/" and "@" panel may take in the chat window: what
    /// the header, an open find bar and the composer under the list leave. Nil until the window is
    /// measured, and in the floating panel, which grows with its list. The inputs are drawn lengths.
    func suggestionMaximumHeight(windowHeight: CGFloat, belowList: CGFloat, isFinding: Bool) -> CGFloat? {
        guard windowHeight > 0, belowList > 0, scale > 0 else { return nil }
        let taken = headerHeight * (isFinding ? 2 : 1) + composerTopPadding + composerBottomPadding
            + belowList + rem(Self.suggestionListGap) + rem(Self.suggestionTopGap)
        let room = (windowHeight - taken) / scale - Self.suggestionExtraHeight
        let natural = TranscriberListMetrics.actionPanelScrollCap
        return min(natural, max(Self.suggestionMinimumHeight, room))
    }

    static func slashListShowsReviewNote(width: CGFloat) -> Bool {
        width >= slashReviewMinimumWidth
    }

    /// The accessibility note on controls that dim while an answer streams.
    static func dimmedControlHint(isStreaming: Bool) -> String? {
        isStreaming ? ChatCopy.ChatPopoverCopy.unavailableWhileStreaming : nil
    }

    /// The docked composer's own fill: the page's, so list rows never scroll under it and show
    /// in the gap below it. Floating, the panel card is the fill. Folded, there is nothing to fill.
    static func dockedComposerFillOpacity(floats: Bool, collapsed: Bool) -> Double {
        floats || collapsed ? 0 : 1
    }

    // WINDOW  ───────────────────────────────────────────────────
    var historySearchHeight: CGFloat { rem(TranscriberChatLayout.historySearchHeight) }
    var historyFooterHeight: CGFloat { rem(TranscriberChatLayout.historyFooterHeight) }
    /// The history column in a window of `window` drawn points: the shared side column, which is
    /// the 268 point column from a wide window and narrows with the window. A chosen width in
    /// unzoomed points stands above the share inside its limits.
    func historyWidth(window: CGFloat, chosenWidth: CGFloat? = nil) -> CGFloat {
        let fluid = TranscriberFluidLength.sideColumn.points(width: window, factor: scale)
        guard let chosenWidth, scale > 0 else { return fluid }
        return TranscriberPanelWidthLogic.resolved(
            stored: chosenWidth, standard: fluid / scale,
            minimum: Self.minimumHistoryWidth, maximum: Self.maximumHistoryWidth) * scale
    }
    /// The inspector beside or over a surface of `width` drawn points: the shared side panel. A
    /// chosen width in unzoomed points stands above the share inside its limits.
    func inspectorWidth(surface width: CGFloat, chosenWidth: CGFloat? = nil) -> CGFloat {
        let fluid = TranscriberFluidLength.sidePanel.points(width: width, factor: scale)
        guard let chosenWidth, scale > 0 else { return fluid }
        return TranscriberPanelWidthLogic.resolved(
            stored: chosenWidth, standard: fluid / scale,
            minimum: Self.minimumInspectorWidth, maximum: Self.maximumInspectorWidth) * scale
    }
    var minimumWindowSize: CGSize {
        CGSize(width: rem(Self.minimumWindowWidth), height: rem(Self.minimumWindowHeight))
    }
    var defaultWindowSize: CGSize {
        CGSize(width: rem(Self.defaultWindowWidth), height: rem(Self.defaultWindowHeight))
    }
    var windowCorner: CGFloat { TranscriberTheme.cornerLarge }

    /// The floating panel's width over a content column that shows `visibleColumn` points: 560
    /// at most, and never wider than the column less a 16 point gutter on each side, so Send
    /// stays on screen at the 520 point window minimum. A chosen width in unzoomed points stands
    /// above the standard inside its limits and stays under the same column cap, so it waits
    /// where the window has no room for it.
    func panelWidth(visibleColumn: CGFloat?, chosenWidth: CGFloat? = nil) -> CGFloat {
        let unzoomed = TranscriberPanelWidthLogic.resolved(
            stored: chosenWidth, standard: Self.panelWidth,
            minimum: Self.panelMinimumWidth, maximum: Self.panelMaximumWidth)
        let widest = rem(unzoomed)
        guard let visibleColumn else { return widest }
        return max(0, min(widest, visibleColumn - 2 * rem(Self.panelGutter)))
    }

    /// The margin the floating panel keeps to the window's edge, as the Actions panel does.
    static let panelMargin: CGFloat = TranscriberStep.space16
    /// The room the panel's card keeps around the chat.
    static let panelCardInset: CGFloat = TranscriberStep.space6

    /// The most height, in drawn points, the chat inside the floating panel may take: the window
    /// less what stands under the card, the card's own room and the margin above it.
    func floatingPanelMaximumHeight(windowHeight: CGFloat, belowPanel: CGFloat) -> CGFloat {
        max(0, windowHeight - belowPanel - 2 * rem(Self.panelCardInset) - rem(Self.panelMargin))
    }

    /// The floating panel's conversation: its usual height, and less in a window too low for the
    /// whole panel, so the header and the composer stay inside. All lengths are drawn ones.
    func floatingConversationHeight(usual: CGFloat, panelMaximum: CGFloat?, aroundConversation: CGFloat) -> CGFloat {
        guard let panelMaximum else { return usual }
        return max(0, min(usual, panelMaximum - aroundConversation))
    }

    /// The width a question pill may take inside a column of `container` width.
    func userPillMaximumWidth(in container: CGFloat) -> CGFloat {
        max(0, container * Self.userPillWidthRatio)
    }

    /// The composer's height for a draft of `lines` lines: one line is the 44 point row,
    /// each extra line adds one line of editor space up to six lines, and anything longer
    /// scrolls inside the 144 point ceiling.
    func composerHeight(lines: Int) -> CGFloat {
        let clamped = min(max(lines, 1), Self.composerMaximumLines)
        let lineHeight = rem(Self.composerLineHeight)
        let grown = composerVerticalPadding * 2 + composerEditorHeight + CGFloat(clamped - 1) * lineHeight
        return min(composerMaximumHeight, max(composerRowHeight, grown))
    }

    /// The model subtitle: the model name, followed by the thinking level when the provider has one.
    /// The model chip's VoiceOver label: what it is, then the value it shows.
    static func modelChipLabel(model: String, thinking: String?) -> String {
        ChatCopy.ChatPopoverCopy.modelForThisChat(modelLine(model: model, thinking: thinking))
    }

    static func modelLine(model: String, thinking: String?) -> String {
        guard let thinking, !thinking.isEmpty else { return model }
        return model + " · " + thinking
    }

    /// Whether a scope is a default that the title line leaves unnamed: all saved meetings, or a
    /// new chat's empty meeting choice. A folder or chosen meetings are always named.
    static func scopeIsDefault(_ selection: MeetingChatSelection) -> Bool {
        switch selection {
        case .all: return true
        case .meetings(let ids): return ids.isEmpty
        case .folder: return false
        }
    }

    /// The scope subtitle: nothing for a default scope with no date range, otherwise the scope
    /// label with its date range when one is set.
    static func scopeLine(defaultScope: Bool, label: String, dates: String?) -> String? {
        if defaultScope { return dates }
        guard let dates, !dates.isEmpty else { return label }
        return label + " · " + dates
    }

    /// The label a pending turn shows while it waits: a real phase when the coordinator has
    /// one, else Finding meeting context or Writing answer.
    static func pendingPhase(_ phase: String, turnIsFinding: Bool) -> String {
        if !phase.isEmpty { return phase }
        return turnIsFinding ? ChatCopy.ChatPopoverCopy.findingMeetingContext : ChatCopy.ChatPopoverCopy.writingAnswer
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 4. KEYS - Environment keys of the chat popover
// ═══════════════════════════════════════════════════════════════
/// The shortcuts of the chat surfaces. Find belongs to no menu item; the collision test
/// proves it against the live main menu.
enum ChatPopoverKeys {
    static let find = TranscriberShortcut("f", [.command, .shift])
    static let toggleWindow = MeetingsBottomEdge.askShortcut
    /// Opens the model picker from the header chip.
    static let modelPicker = TranscriberShortcut("m", [.command, .option])
    /// Shows or hides the chat settings inspector.
    static let chatSettings = TranscriberShortcut("i", [.command, .option])
    /// The keys a chat surface takes even while the composer holds the caret.
    static let surfaceKeys: Set<TranscriberShortcut> = [find, modelPicker, chatSettings]
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 5. IDENTIFIERS - Identifiers of the chat pages and parts
// ═══════════════════════════════════════════════════════════════
/// The accessibility identifiers the chat surfaces keep, unchanged from the retired page.
enum ChatPopoverIdentifiers {
    static let historyTasks = "chat.historyTasks"
    static let skillSuggestions = "chat.skillSuggestions"
    static let skillsManager = "chat.skillsManager"
    static let search = "chat.search"
    static let find = "chat.find"
    static let scope = "meeting-chat-scope"
    static let attachFiles = "meeting-chat-attach-files"
    static let mentionSuggestions = "meeting-chat-mention-suggestions"
    static let send = "meeting-chat-send"
    static let modelChip = "chat.modelChip"
    static let plus = "chat.plus"
    static let inspector = "chat.settingsInspector"

    static let kept = [historyTasks, skillSuggestions, search, scope, attachFiles, mentionSuggestions, send]
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 6. STREAMING - Streaming answers and their states
// ═══════════════════════════════════════════════════════════════
/// Pure rules of the streaming state, so the fade and the waiting copy are testable without a view.
enum ChatPopoverStreaming {
    /// The leading fade runs only on a live stream and is removed when Reduce Motion is on.
    static func shouldFade(isStreaming: Bool, reduceMotion: Bool) -> Bool {
        isStreaming && !reduceMotion
    }

    /// Whether a pending turn's phase is a real provider wait that may cycle the waiting copy.
    static func usesWaitingPhrases(phase: String) -> Bool {
        ["Contacting meeting AI", "Writing answer", "Preparing answer"].contains(phase)
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 6.1. CHAT NOTICE - Notice repair in a streamed answer
// ═══════════════════════════════════════════════════════════════
/// The one step that repairs what the notice over the composer reports, so an error never only
/// says what is wrong. Nil leaves the notice with its close button.
enum ChatNoticeRepair: Equatable {
    case openSettings, chooseMeetings, reload

    @MainActor static func repair(for message: String) -> ChatNoticeRepair? {
        if message == ChatCopy.ChatPopoverCopy.connectProvider { return .openSettings }
        if message == MeetingChatScopePolicy.invalidDatesMessage || message == MeetingChatCoordinator.emptyScopeMessage { return .chooseMeetings }
        return message == MeetingChatCoordinator.historyReadError ? .reload : nil
    }

    var title: String {
        switch self {
        case .openSettings: ChatCopy.ChatPopoverCopy.openSettings
        case .chooseMeetings: ChatCopy.ChatPopoverCopy.chooseMeetings
        case .reload: ChatCopy.ChatPopoverCopy.tryAgain
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 6.2. CHAT QUESTION GRID - Question grid answers
// ═══════════════════════════════════════════════════════════════
/// The prepared questions of a new chat in equal widths: one row of four only in a wide column,
/// else two rows of two, else one column. Every row is centred, so the grid shares the title's
/// centre.
struct ChatQuestionGridLayout: Layout {
    let spacing: CGFloat
    /// The narrowest column of the one row, in drawn points.
    var rowColumnMinimum: CGFloat = ChatPopoverMetrics.live.questionRowColumnMinimum

    static func columns(count: Int, widest: CGFloat, spacing: CGFloat, width: CGFloat?,
                        rowColumnMinimum: CGFloat = 0) -> Int {
        guard let width, width.isFinite else { return max(1, count) }
        func fits(_ columns: Int, cell: CGFloat) -> Bool {
            columns <= count && CGFloat(columns) * cell + CGFloat(columns - 1) * spacing <= width
        }
        if fits(4, cell: max(widest, rowColumnMinimum)) { return 4 }
        return fits(2, cell: widest) ? 2 : 1
    }

    /// The one intrinsic size every cell takes, measured once for these subviews. The column
    /// count still follows each width it is given, so a new width places from the same cell.
    struct Cache {
        var cell: CGSize?
    }

    func makeCache(subviews: Subviews) -> Cache { Cache() }

    func updateCache(_ cache: inout Cache, subviews: Subviews) {
        cache = Cache()
    }

    private func cell(_ subviews: Subviews, cache: inout Cache) -> CGSize {
        if let cell = cache.cell { return cell }
        PerformanceCounters.count(.barMeasureRequests, by: subviews.count)
        let sizes = subviews.map { $0.sizeThatFits(.unspecified) }
        let cell = CGSize(width: sizes.map(\.width).max() ?? 0, height: sizes.map(\.height).max() ?? 0)
        cache.cell = cell
        return cell
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let cell = cell(subviews, cache: &cache)
        let columns = Self.columns(count: subviews.count, widest: cell.width, spacing: spacing,
                                   width: proposal.width, rowColumnMinimum: rowColumnMinimum)
        let rows = (subviews.count + columns - 1) / columns
        return CGSize(width: CGFloat(columns) * cell.width + CGFloat(columns - 1) * spacing,
                      height: CGFloat(rows) * cell.height + CGFloat(rows - 1) * spacing)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        guard !subviews.isEmpty else { return }
        // The bounds are the size answered above, which already holds the choice of rows, so the
        // row's minimum is not asked again. Half a point keeps a width rounded down on its count.
        let cell = cell(subviews, cache: &cache)
        let columns = Self.columns(count: subviews.count, widest: cell.width, spacing: spacing,
                                   width: bounds.width + 0.5, rowColumnMinimum: 0)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + CGFloat(index % columns) * (cell.width + spacing),
                                      y: bounds.minY + CGFloat(index / columns) * (cell.height + spacing)),
                          anchor: .topLeading, proposal: ProposedViewSize(cell))
        }
    }
}

/// Two columns exactly, or one where two do not fit: the new chat's suggestions and
/// scope cards. Each cell takes the column width the bounds leave, so the pair always ends
/// on the right edge its column started from. Widths are drawn points.
struct ChatTwoColumnLayout: Layout {
    let spacing: CGFloat
    /// The least column that still reads as a column, in drawn points.
    let minimumColumnWidth: CGFloat

    /// The default least column width, following the zoom like every drawn length.
    static var defaultMinimumColumnWidth: CGFloat { rem(200) }

    init(spacing: CGFloat = TranscriberTheme.spacing12,
         minimumColumnWidth: CGFloat = ChatTwoColumnLayout.defaultMinimumColumnWidth) {
        self.spacing = spacing
        self.minimumColumnWidth = minimumColumnWidth
    }

    /// Two columns where two least columns with their gap fit the width, else one.
    static func columns(width: CGFloat, spacing: CGFloat, minimumColumnWidth: CGFloat) -> Int {
        width >= 2 * minimumColumnWidth + spacing ? 2 : 1
    }

    /// The cell heights at one cell width, measured once for these subviews at that width.
    /// A placing pass at a new cell width measures its own heights.
    struct Cache {
        var cellWidth: CGFloat?
        var heights: [CGFloat] = []
    }

    func makeCache(subviews: Subviews) -> Cache { Cache() }

    func updateCache(_ cache: inout Cache, subviews: Subviews) {
        cache = Cache()
    }

    private func heights(_ subviews: Subviews, cellWidth: CGFloat, cache: inout Cache) -> [CGFloat] {
        if cache.cellWidth == cellWidth, cache.heights.count == subviews.count {
            return cache.heights
        }
        PerformanceCounters.count(.barMeasureRequests, by: subviews.count)
        let heights = subviews.map { $0.sizeThatFits(ProposedViewSize(width: cellWidth, height: nil)).height }
        cache.cellWidth = cellWidth
        cache.heights = heights
        return heights
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let width = proposal.width ?? (2 * minimumColumnWidth + spacing)
        let columns = Self.columns(width: width, spacing: spacing, minimumColumnWidth: minimumColumnWidth)
        let cellWidth = (width - CGFloat(columns - 1) * spacing) / CGFloat(columns)
        let heights = heights(subviews, cellWidth: cellWidth, cache: &cache)
        var total: CGFloat = 0
        for start in stride(from: 0, to: heights.count, by: columns) {
            if total > 0 { total += spacing }
            total += heights[start..<min(start + columns, heights.count)].max() ?? 0
        }
        return CGSize(width: width, height: total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
        guard !subviews.isEmpty else { return }
        let columns = Self.columns(width: bounds.width, spacing: spacing, minimumColumnWidth: minimumColumnWidth)
        let cellWidth = (bounds.width - CGFloat(columns - 1) * spacing) / CGFloat(columns)
        let heights = heights(subviews, cellWidth: cellWidth, cache: &cache)
        var y = bounds.minY
        for start in stride(from: 0, to: subviews.count, by: columns) {
            let end = min(start + columns, subviews.count)
            let rowHeight = heights[start..<end].max() ?? 0
            for index in start..<end {
                subviews[index].place(at: CGPoint(x: bounds.minX + CGFloat(index - start) * (cellWidth + spacing), y: y),
                                      anchor: .topLeading,
                                      proposal: ProposedViewSize(width: cellWidth, height: rowHeight))
            }
            y += rowHeight + spacing
        }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 7. FIND - Find bars and their fields
// ═══════════════════════════════════════════════════════════════
/// Find in chat searches the open conversation's turns, questions and answers alike, keeps a turn
/// only when it holds every word of the query, and names the turn a hit scrolls to.
enum ChatPopoverFind {
    static func matchingTurnIDs(turns: [MeetingChatTurn], query: String) -> [UUID] {
        let words = query.split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty else { return [] }
        return turns.filter { turn in
            let haystack = turn.question + "\n" + (turn.originalAnswer ?? "")
            return words.allSatisfy { haystack.range(of: $0, options: [.caseInsensitive, .diacriticInsensitive]) != nil }
        }.map(\.id)
    }

    static func next(after current: UUID?, in matches: [UUID]) -> UUID? {
        guard !matches.isEmpty else { return nil }
        guard let current, let index = matches.firstIndex(of: current) else { return matches.first }
        return matches[(index + 1) % matches.count]
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 8. RENDER - Render state in the environment
// ═══════════════════════════════════════════════════════════════
/// Whether the screenshot reference draws the floating panel opened on its conversation, so the
/// expanded header, pill and answer have a picture. The app never sets it.
private struct ChatPanelRenderExpandedKey: EnvironmentKey {
    static let defaultValue = false
}

/// Whether the screenshot reference draws the chat with its settings panel open. The app never sets it.
private struct ChatSettingsRenderOpenKey: EnvironmentKey {
    static let defaultValue = false
}

/// A draft the screenshot reference types into the composer with the caret at its end, so the
/// "/" list is drawn as the person sees it. The app never sets it.
private struct ChatRenderComposerDraftKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

extension EnvironmentValues {
    var chatPanelRenderExpanded: Bool {
        get { self[ChatPanelRenderExpandedKey.self] }
        set { self[ChatPanelRenderExpandedKey.self] = newValue }
    }

    var chatSettingsRenderOpen: Bool {
        get { self[ChatSettingsRenderOpenKey.self] }
        set { self[ChatSettingsRenderOpenKey.self] = newValue }
    }

    var chatRenderComposerDraft: String? {
        get { self[ChatRenderComposerDraftKey.self] }
        set { self[ChatRenderComposerDraftKey.self] = newValue }
    }
}

// ═══════════════════════════════════════════════════════════════
// MARK: - 8.1. CHAT PAGE PREVIEW - Page preview states
// ═══════════════════════════════════════════════════════════════
/// Whether the screenshot reference draws the Chat page with invented turns, steps and meeting
/// choices instead of the coordinator's own. The app never sets these.
private struct ChatPagePreviewTurnsKey: EnvironmentKey {
    static let defaultValue: [MeetingChatTurn]? = nil
}

private struct ChatPagePreviewActivitiesKey: EnvironmentKey {
    static let defaultValue: [MeetingChatActivity]? = nil
}

private struct ChatPagePreviewChoicesKey: EnvironmentKey {
    static let defaultValue: [MeetingChatSourceChoice]? = nil
}

/// Whether the screenshot reference draws the start page scope chooser open. The app never sets it.
private struct ChatStartChooserOpenKey: EnvironmentKey {
    static let defaultValue = false
}

/// The scope chooser row a picture draws under the pointer. The app never sets it.
private struct ChatScopeChooserPreviewHoveredRowKey: EnvironmentKey {
    static let defaultValue: String? = nil
}

/// Whether the chat list stands open on the start page in a picture. Nil keeps the
/// remembered choice the app itself holds.
private struct ChatPageStartHistoryOpenKey: EnvironmentKey {
    static let defaultValue: Bool? = nil
}

extension EnvironmentValues {
    var chatPagePreviewTurns: [MeetingChatTurn]? {
        get { self[ChatPagePreviewTurnsKey.self] }
        set { self[ChatPagePreviewTurnsKey.self] = newValue }
    }

    var chatPagePreviewActivities: [MeetingChatActivity]? {
        get { self[ChatPagePreviewActivitiesKey.self] }
        set { self[ChatPagePreviewActivitiesKey.self] = newValue }
    }

    var chatPagePreviewChoices: [MeetingChatSourceChoice]? {
        get { self[ChatPagePreviewChoicesKey.self] }
        set { self[ChatPagePreviewChoicesKey.self] = newValue }
    }

    var chatStartChooserOpen: Bool {
        get { self[ChatStartChooserOpenKey.self] }
        set { self[ChatStartChooserOpenKey.self] = newValue }
    }

    var chatScopeChooserPreviewHoveredRow: String? {
        get { self[ChatScopeChooserPreviewHoveredRowKey.self] }
        set { self[ChatScopeChooserPreviewHoveredRowKey.self] = newValue }
    }

    var chatPageStartHistoryOpen: Bool? {
        get { self[ChatPageStartHistoryOpenKey.self] }
        set { self[ChatPageStartHistoryOpenKey.self] = newValue }
    }
}
