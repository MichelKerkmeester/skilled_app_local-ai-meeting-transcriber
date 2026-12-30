// ───────────────────────────────────────────────────────────────
// MODULE: Chat Popover Chrome
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The shared chat chrome: one 44 point header, the question pill and streaming answer, one
// 44 point composer row, and the history sidebar of the separate chat window. The panel and
// the window draw these same views so neither can drift from the other.
import Observation
import SwiftUI
import TranscriberCore

// MARK: - 1. HEADER CONTROL
/// A 32 point rounded square control of the chat header. Like the app's other bar icons it is
/// unfilled at rest, takes the hover fill under the pointer and the selected fill while
/// pressed; `filled` draws the open face for a control whose panel is open.
struct ChatHeaderIconButton<Label: View>: View {
    let help: String
    let accessibilityLabel: String
    var identifier: String? = nil
    var filled = false
    let action: () -> Void
    @ViewBuilder let label: () -> Label
    @State private var hovering = false
    @Environment(\.transcriberLooksEnabled) private var isEnabled

    var body: some View {
        let metrics = ChatPopoverMetrics.live
        Button(action: action) {
            label()
                .foregroundStyle(isEnabled ? TranscriberTheme.textRow : TranscriberTheme.textTertiary)
                .frame(width: metrics.controlSize, height: metrics.controlSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(ChatHeaderIconButtonStyle(hovering: hovering && isEnabled, filled: filled))
        .onHover { hovering = $0 }
        .transcriberHelp(help)
        .accessibilityLabel(accessibilityLabel)
        .chatAccessibilityIdentifier(identifier)
    }
}

extension View {
    /// Applies an accessibility identifier only when one is named, so optional controls stay quiet.
    @ViewBuilder
    func chatAccessibilityIdentifier(_ identifier: String?) -> some View {
        if let identifier, !identifier.isEmpty {
            accessibilityIdentifier(identifier)
        } else {
            self
        }
    }
}

// MARK: - 2. HEADER BAR
/// The 44 point header of both chat surfaces: history or the sidebar toggle, New chat, the
/// two line title (chat title over the model and scope buttons), find, and one grouped
/// Skills and Settings control.
struct ChatHeaderBar<Leading: View, ModelChip: View, Skills: View, Trailing: View>: View {
    let title: String
    let isBusy: Bool
    /// True while the chat settings inspector is open, so its button reads as pressed.
    var settingsOpen = false
    var settingsFocus: FocusState<Bool>.Binding? = nil
    let onNewChat: () -> Void
    let onSearch: () -> Void
    let onSettings: () -> Void
    let leading: Leading
    let modelChip: ModelChip
    let skills: Skills
    let trailing: Trailing

    /// The hairline between the two buttons of the plate, in unzoomed points.
    private static var plateDividerHeight: CGFloat { 16 }

    init(
        title: String,
        isBusy: Bool,
        settingsOpen: Bool = false,
        settingsFocus: FocusState<Bool>.Binding? = nil,
        onNewChat: @escaping () -> Void,
        onSearch: @escaping () -> Void,
        onSettings: @escaping () -> Void,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder modelChip: () -> ModelChip,
        @ViewBuilder skills: () -> Skills,
        @ViewBuilder trailing: () -> Trailing
    ) {
        self.title = title
        self.isBusy = isBusy
        self.settingsOpen = settingsOpen
        self.settingsFocus = settingsFocus
        self.onNewChat = onNewChat
        self.onSearch = onSearch
        self.onSettings = onSettings
        self.leading = leading()
        self.modelChip = modelChip()
        self.skills = skills()
        self.trailing = trailing()
    }

    var body: some View {
        let metrics = ChatPopoverMetrics.live
        HStack(spacing: metrics.headerSpacing) {
            leading
            ChatHeaderIconButton(help: ChatCopy.ChatPopoverCopy.startConversationHelp, accessibilityLabel: ChatCopy.ChatPopoverCopy.newChat, action: onNewChat) {
                TranscriberIcon(.notePencil, size: TranscriberTheme.glyphMedium)
            }
            .disabled(isBusy)
            VStack(alignment: .leading, spacing: metrics.titleSpacing) {
                Text(title)
                    .font(TranscriberTheme.font(size: metrics.titleLineSize, weight: .semibold))
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(title)
                    .accessibilityAddTraits(.isHeader)
                modelChip
                    .disabled(isBusy)
            }
            .layoutPriority(1)
            Spacer(minLength: TranscriberTheme.spacing4)
            ChatHeaderIconButton(help: ChatCopy.ChatPopoverCopy.findHelp, accessibilityLabel: ChatCopy.ChatPopoverCopy.searchLabel,
                                 identifier: ChatPopoverIdentifiers.find, action: onSearch) {
                TranscriberIcon(.magnifyingGlass, size: TranscriberTheme.glyphMedium)
            }
            // The plate keeps the two buttons inset by the ring's gap and width, so the focus
            // ring draws whole inside the plate instead of being clipped flush at its edges.
            HStack(spacing: 0) {
                skills
                    .frame(width: metrics.controlSize, height: metrics.controlSize)
                TranscriberDivider(orientation: .vertical, tone: .list).frame(height: metrics.rem(Self.plateDividerHeight))
                settingsControl
            }
            .padding(TranscriberTheme.focusRingGap + TranscriberTheme.focusRingWidth)
            .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            trailing
        }
        .padding(.horizontal, metrics.headerHorizontalPadding)
        .frame(height: metrics.headerHeight)
    }

    @ViewBuilder
    private var settingsControl: some View {
        let button = ChatHeaderIconButton(help: ChatCopy.ChatPopoverCopy.settingsHelp, accessibilityLabel: ChatCopy.ChatPopoverCopy.settingsLabel,
                                          filled: settingsOpen, action: onSettings) {
            TranscriberIcon(.slidersHorizontal, size: TranscriberTheme.glyphMedium)
        }
        .accessibilityValue(settingsOpen ? ChatCopy.ChatPopoverCopy.settingsOpenState : ChatCopy.ChatPopoverCopy.settingsClosedState)
        if let settingsFocus {
            button.focused(settingsFocus)
        } else {
            button
        }
    }
}

// MARK: - 2A. SKILLS BUTTON
/// The Skills book in the header's grouped control. It is the label of a Menu panel trigger, so it
/// draws its own hover fill, and wears the open face while the skills menu is open, as the
/// settings button does while its panel is open.
struct ChatSkillsButtonLabel: View {
    var isOpen = false
    @State private var hovering = false
    @Environment(\.isFocused) private var isFocused
    @Environment(\.transcriberLooksEnabled) private var isEnabled

    var body: some View {
        let metrics = ChatPopoverMetrics.live
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
        // A book of instructions. The sparkle stands for the hosted model beside it.
        TranscriberIcon(.book, size: TranscriberTheme.glyphMedium)
            .foregroundStyle(isEnabled ? TranscriberTheme.textRow : TranscriberTheme.textTertiary)
            .frame(width: metrics.controlSize, height: metrics.controlSize)
            .background {
                if isOpen {
                    ChatHeaderOpenFace()
                } else if hovering && isEnabled {
                    shape.fill(TranscriberTheme.backgroundHover)
                }
            }
            .transcriberFocusRing(shape, isFocused: isFocused)
            .contentShape(Rectangle())
            .onHover { hovering = $0 }
    }
}

// MARK: - 3. MESSAGE VIEW
enum ChatMessageRole: Equatable {
    case user
    case assistant
}

/// One chat message: the user's question as a right aligned gray pill capped at 70 percent of
/// the width and the assistant's answer as plain text. The streaming fade belongs to the
/// growing answer text alone (`chatStreamingFade`), never to the status rows around it.
///
/// A host that draws the named form passes `headerName` and its time: the question then
/// carries its name row over the pill at the trailing edge, and the answer stands beside
/// the round assistant mark under its name row. The panel and the window pass neither and
/// keep the plain form their design-system entry names.
struct ChatMessageView<Content: View>: View {
    let role: ChatMessageRole
    /// The spoken name over the message, such as "You" or "Transcriber". Nil draws no header.
    var headerName: String? = nil
    /// The clock time beside the name. Nil with the name draws the name alone.
    var headerTime: String? = nil
    /// Draws the round assistant mark beside the answer. Only the assistant role reads it.
    var showsAssistantMark = false
    /// The widest the question pill may grow, measured from the column width. Nil keeps the
    /// shared share of the column. A host whose column also carries the assistant mark room
    /// passes its own cap, so a short question stands on one line beside the mark's room.
    var userPillWidthCap: ((CGFloat) -> CGFloat)? = nil
    @ViewBuilder let content: () -> Content
    @State private var containerWidth: CGFloat = 0

    var body: some View {
        let metrics = ChatPopoverMetrics.live
        Group {
            if role == .user {
                VStack(alignment: .trailing, spacing: TranscriberTheme.spacing8) {
                    if headerName != nil { headerRow }
                    HStack(alignment: .top, spacing: 0) {
                        Spacer(minLength: 0)
                        content()
                            .padding(.horizontal, metrics.userPillHorizontalPadding)
                            .padding(.vertical, metrics.userPillVerticalPadding)
                            .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
                            .frame(maxWidth: containerWidth > 0 ? (userPillWidthCap?(containerWidth) ?? metrics.userPillMaximumWidth(in: containerWidth)) : .infinity,
                                   alignment: .trailing)
                    }
                }
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width in
                    if containerWidth != width { containerWidth = width }
                }
                .accessibilityElement(children: .contain)
            } else if showsAssistantMark {
                HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
                    assistantMark
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                        if headerName != nil { headerRow }
                        content()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .accessibilityElement(children: .contain)
            } else {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    if headerName != nil { headerRow }
                    content()
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .accessibilityElement(children: .contain)
            }
        }
    }

    /// The name and time over a message: the name in the callout voice, the time quieter
    /// beside it in tabular figures.
    @ViewBuilder
    private var headerRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
            if let headerName {
                Text(headerName)
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(headerName)
            }
            if let headerTime {
                Text(headerTime)
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(headerTime)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel([headerName, headerTime].compactMap { $0 }.joined(separator: ", "))
    }

    /// The round mark of the assistant: the sparkle in a bordered circle at the face size.
    private var assistantMark: some View {
        let side = rem(TranscriberAvatarSize.face.side)
        return TranscriberIcon(.sparkle, size: TranscriberTheme.glyphMedium)
            .foregroundStyle(TranscriberTheme.textPrimary)
            .frame(width: side, height: side)
            .background(TranscriberTheme.backgroundRaised, in: Circle())
            .overlay(Circle().stroke(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline).allowsHitTesting(false))
            .accessibilityHidden(true)
    }
}

/// The day divider of a conversation: the day's title between two hairlines, centred.
struct ChatDayDividerView: View {
    let title: String

    var body: some View {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing12) {
            TranscriberDivider(tone: .list)
            Text(title)
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(title)
                .fixedSize()
            TranscriberDivider(tone: .list)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityAddTraits(.isHeader)
    }
}

/// The fade at the growing edge of a live stream: the answer's foot, about its newest line,
/// fades out while every line above it stays whole. It is only a mask, never a second surface,
/// and Reduce Motion removes it.
private struct ChatStreamingFade: ViewModifier {
    let isStreaming: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        if ChatPopoverStreaming.shouldFade(isStreaming: isStreaming, reduceMotion: reduceMotion) {
            let metrics = ChatPopoverMetrics.live
            content.mask(
                VStack(spacing: 0) {
                    Rectangle().fill(TranscriberTheme.backgroundBase)
                    LinearGradient(
                        colors: [TranscriberTheme.backgroundBase, TranscriberTheme.backgroundBase.opacity(TranscriberTheme.opacitySubtle)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    .frame(height: metrics.streamingFadeHeight)
                }
            )
        } else {
            content
        }
    }
}

extension View {
    /// Fades the foot of a streaming answer; a finished answer and the status rows stay plain.
    func chatStreamingFade(isStreaming: Bool) -> some View {
        modifier(ChatStreamingFade(isStreaming: isStreaming))
    }
}

// MARK: - 3B. COMPOSER CARD
/// The framed composer every surface hosts: an optional top row, the one field row and an
/// optional tool row under a hairline, inside one rounded card. The Chat page passes its
/// scope row on top and its model tools below. The window and the panel pass a top row only
/// while chips stand over their field and no tool row, because their model and scope live
/// in the header and the plus menu, so their card is the field alone. Inside the floating
/// panel the panel card is already the frame, so `drawsCard` turns this card's fill and edge
/// off and one edge remains.
struct ChatComposerCard<Top: View, Field: View, Bottom: View>: View {
    /// False inside the floating panel, whose outer card is the frame.
    var drawsCard = true
    /// Whether the host's top row stands. Off where no chips or scope stand over the field.
    var showsTop = true
    /// Whether the host's tool row stands under its hairline.
    var showsBottom = false
    /// Whether the hairline stands over the tool row. The start page tool row belongs
    /// to the one card surface, so no rule parts the field from its tools there.
    var showsBottomRule = true
    @ViewBuilder let top: () -> Top
    @ViewBuilder let field: () -> Field
    @ViewBuilder let bottom: () -> Bottom

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if showsTop {
                top()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, TranscriberTheme.spacing12)
                    .padding(.top, TranscriberTheme.spacing12)
                    .padding(.bottom, TranscriberTheme.spacing6)
            }
            field()
            if showsBottom {
                if showsBottomRule {
                    TranscriberDivider(tone: .list)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                bottom()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, TranscriberTheme.spacing12)
                    .padding(.vertical, TranscriberTheme.spacing4)
            }
        }
        .background(
            drawsCard ? TranscriberTheme.backgroundRaised : Color.clear,
            in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
        )
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .stroke(drawsCard ? TranscriberTheme.surfaceBorder : Color.clear, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        )
    }
}

// MARK: - 4. COMPOSER BAR
/// The single row composer: a 44 point rounded field with a hairline edge that shows focus with
/// its caret alone, so only a picture's forced focus draws the shared ring on it. It holds the
/// host's leading plus menu, the native editor with its placeholder, and one 24 point square send
/// or stop. The host supplies the editor and its handlers, so every text edit still runs through
/// the one native editor and its undo stack. Inside the floating panel the card is already the
/// field, so `drawsField` turns the composer's own fill and edge off and one edge remains.
struct ChatComposerBar<Leading: View, Editor: View>: View {
    let isFocused: Bool
    let isBusy: Bool
    let canSend: Bool
    let showsPlaceholder: Bool
    let placeholder: String
    let drawsField: Bool
    /// False on the Chat page, whose scope plus stands in its own row above the field.
    var showsLeading = true
    /// False where the host draws Send in its own tool row, as the start page does.
    var showsSend = true
    /// The least height of the editor row. Nil keeps the standing composer row.
    var editorMinimumHeight: CGFloat? = nil
    let onSend: () -> Void
    let onStop: () -> Void
    /// The cross of a floating panel that has no header. It stands in the row, level with Send.
    var onClose: (() -> Void)? = nil
    let leading: Leading
    let editor: Editor

    init(
        isFocused: Bool,
        isBusy: Bool,
        canSend: Bool,
        showsPlaceholder: Bool,
        placeholder: String = ChatCopy.ChatPopoverCopy.placeholder,
        drawsField: Bool = true,
        showsLeading: Bool = true,
        showsSend: Bool = true,
        editorMinimumHeight: CGFloat? = nil,
        onSend: @escaping () -> Void,
        onStop: @escaping () -> Void,
        onClose: (() -> Void)? = nil,
        @ViewBuilder leading: () -> Leading,
        @ViewBuilder editor: () -> Editor
    ) {
        self.isFocused = isFocused
        self.isBusy = isBusy
        self.canSend = canSend
        self.showsPlaceholder = showsPlaceholder
        self.placeholder = placeholder
        self.drawsField = drawsField
        self.showsLeading = showsLeading
        self.showsSend = showsSend
        self.editorMinimumHeight = editorMinimumHeight
        self.onSend = onSend
        self.onStop = onStop
        self.onClose = onClose
        self.leading = leading()
        self.editor = editor()
    }

    var body: some View {
        let metrics = ChatPopoverMetrics.live
        // The editor sets the row's height. The plus and Send sit the same inset above its
        // bottom, which centres them on a one-line draft and keeps them level with the last
        // line of a grown one. The placeholder takes the editor's own text inset and line
        // padding, so its line and the caret's are one line.
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .bottom, spacing: metrics.composerSpacing) {
                if showsLeading {
                    leading
                        .frame(width: metrics.plusButtonSize, height: metrics.plusButtonSize)
                        .padding(.bottom, metrics.composerButtonBottomInset)
                }
                ZStack(alignment: .topLeading) {
                    if showsPlaceholder {
                        ViewThatFits(in: .horizontal) {
                            Text(placeholder).fixedSize()
                            Text(ChatCopy.ChatPopoverCopy.placeholderShort).fixedSize()
                            Text(ChatCopy.ChatPopoverCopy.placeholderMinimal)
                        }
                        .font(TranscriberTheme.body())
                        .foregroundStyle(TranscriberTheme.textPlaceholder)
                        .lineLimit(1)
                        .truncationMode(.tail)
                        .padding(.leading, metrics.placeholderLeading)
                        .padding(.top, metrics.placeholderTop)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                    }
                    editor
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                if showsSend {
                    ChatComposerSendControl(isBusy: isBusy, canSend: canSend, onSend: onSend, onStop: onStop)
                        .padding(.bottom, metrics.composerButtonBottomInset)
                }
                if let onClose {
                    TranscriberCloseButton(action: onClose)
                        .frame(width: metrics.plusButtonSize, height: metrics.plusButtonSize)
                        .padding(.bottom, metrics.composerButtonBottomInset)
                }
            }
            .frame(minHeight: editorMinimumHeight ?? metrics.composerEditorRowHeight)
        }
        .padding(.horizontal, metrics.composerFieldHorizontalInset)
        .padding(.vertical, metrics.composerFieldVerticalInset)
        .background(
            drawsField ? TranscriberTheme.backgroundRaised : Color.clear,
            in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
        )
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .stroke(drawsField ? TranscriberTheme.surfaceBorder : Color.clear, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        )
        // Never focused here, so the ring draws only where a picture forces it.
        .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium), isFocused: false)
    }

}

/// Send and Stop of a composer, wherever the host stands them: in the field row, or
/// in the start page tool row. A Send with nothing to send keeps its arrow on the
/// soft chip fill instead of fading the whole tile.
struct ChatComposerSendControl: View {
    let isBusy: Bool
    let canSend: Bool
    let onSend: () -> Void
    let onStop: () -> Void

    var body: some View {
        let metrics = ChatPopoverMetrics.live
        if isBusy {
            Button(action: onStop) {
                HStack(spacing: TranscriberTheme.spacing6) {
                    TranscriberIcon(.stop, size: TranscriberTheme.glyphSmall, weight: .state)
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .accessibilityHidden(true)
                    Text(ChatCopy.ChatPopoverCopy.stopTitle)
                        .font(TranscriberTheme.captionMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(ChatCopy.ChatPopoverCopy.stopTitle)
                }
                .padding(.horizontal, TranscriberTheme.spacing8)
                .frame(minHeight: metrics.sendButtonSize)
                .contentShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
            }
            .buttonStyle(ChatComposerButtonStyle(fill: TranscriberTheme.surfaceSelected))
            .transcriberHelp(ChatCopy.ChatPopoverCopy.stopHelp)
            .accessibilityLabel(ChatCopy.ChatPopoverCopy.stopLabel)
        } else {
            Button(action: onSend) {
                TranscriberIcon(.arrowUp, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(canSend ? TranscriberTheme.textPrimary : TranscriberTheme.textRow)
                    .frame(width: metrics.sendButtonSize, height: metrics.sendButtonSize)
            }
            .buttonStyle(ChatComposerButtonStyle(fill: canSend ? TranscriberTheme.surfaceSelected : TranscriberTheme.surfacePrimary))
            .disabled(!canSend)
            .transcriberHelp(ChatCopy.ChatPopoverCopy.sendHelp)
            .accessibilityLabel(ChatCopy.ChatPopoverCopy.sendLabel)
            .accessibilityHint(ChatCopy.ChatPopoverCopy.composerHint)
            .accessibilityIdentifier(ChatPopoverIdentifiers.send)
        }
    }
}

struct ChatComposerPlusLabel: View {
    let size: CGFloat

    var body: some View {
        TranscriberMenuIconLabel(size: size, icon: .plus)
    }
}

extension PerformanceCounters.Name {
    /// The chat history sidebar body was described again.
    static let chatHistorySidebarBodyRuns = PerformanceCounters.Name(rawValue: "chatHistorySidebarBodyRuns")
    /// The chat history sidebar built its sections and rows again.
    static let chatHistorySectionsBuilds = PerformanceCounters.Name(rawValue: "chatHistorySectionsBuilds")
    /// One chat history row was described again.
    static let chatHistoryRowBodyRuns = PerformanceCounters.Name(rawValue: "chatHistoryRowBodyRuns")
}

// MARK: - 5. HISTORY SIDEBAR
/// One row of the chat history. A row whose chat, selection, search words, message count and
/// pending change stand still keeps its drawn body while another row is selected.
private struct ChatHistoryIndexRow: View, Equatable {
    let chat: MeetingChatSession
    let selected: Bool
    let terms: [String]
    let messages: Int?
    let pending: MeetingChatPendingMutation?
    let pageRows: Bool
    let onSelect: () -> Void
    let onActivate: () -> Void

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.chat.id == rhs.chat.id && lhs.chat.title == rhs.chat.title
            && lhs.chat.updatedAt == rhs.chat.updatedAt && lhs.selected == rhs.selected
            && lhs.terms == rhs.terms && lhs.messages == rhs.messages
            && lhs.pending == rhs.pending && lhs.pageRows == rhs.pageRows
    }

    var body: some View {
        let _ = PerformanceCounters.count(.chatHistoryRowBodyRuns)
        let trailing = ChatIndexLogic.trailingWord(updatedAt: chat.updatedAt, pending: pending)
        let spoken = ChatIndexLogic.rowSpoken(title: chat.title, messages: messages, trailing: trailing)
        return TranscriberListRow(
            icon: nil,
            title: chat.title,
            metaLine: pageRows ? nil : ChatIndexLogic.metaLine(messages: messages, trailing: trailing, showsMessageCount: true),
            titleHighlights: terms,
            accessories: pageRows ? [.text(trailing)] : [],
            titleInk: pageRows && !selected ? TranscriberTheme.textPrimary : TranscriberTheme.textPrimary,
            rowHeight: pageRows ? TranscriberRowHeight.menu.height : nil,
            titleWeight: pageRows ? .medium : .semibold,
            isSelected: selected,
            accessibilityHint: ChatCopy.ChatPopoverCopy.openChat,
            onRaisedSurface: true,
            onSelect: onSelect,
            onActivate: onActivate
        )
        .transcriberHelp(spoken)
        .accessibilityLabel(spoken)
        .disabled(pending != nil)
    }
}

/// The message counts of the saved chats. They stand apart from the sidebar that lists
/// them, so a new count redraws only the row host that reads it and never the sidebar body.
@Observable
private final class ChatMessageCounts {
    var values: [UUID: Int] = [:]

    /// Takes a fresh read. The same counts publish nothing.
    func set(_ counts: [UUID: Int]) {
        guard values != counts else { return }
        values = counts
    }
}

/// One history row with its message count, read from the counts store. The row itself stays
/// equatable, so a count change for another chat rebuilds no row here.
private struct ChatHistoryRowHost: View {
    let counts: ChatMessageCounts
    let chat: MeetingChatSession
    let selected: Bool
    let terms: [String]
    let pending: MeetingChatPendingMutation?
    let pageRows: Bool
    let onSelect: () -> Void
    let onActivate: () -> Void

    var body: some View {
        ChatHistoryIndexRow(chat: chat, selected: selected, terms: terms,
                            messages: counts.values[chat.id], pending: pending,
                            pageRows: pageRows, onSelect: onSelect, onActivate: onActivate)
            .equatable()
    }
}

/// The day sections, row order and highlight words of the chat list, kept while the chats, the
/// query, the day and the calendar's zone stand unchanged so a row selection or a redraw reads
/// them instead of grouping every chat through the calendar again.
private final class ChatIndexResolved {
    private var chats: [MeetingChatSession] = []
    private var query = ""
    private var day = Date.distantPast
    private var zone = ""
    private var locale = ""
    private var resolvedSections: [ChatIndexSection] = []
    private var resolvedOrder: [String] = []
    private var resolvedTerms: [String] = []
    private var hasValue = false

    func resolve(chats: [MeetingChatSession], query: String, now: Date) -> (sections: [ChatIndexSection], order: [String], terms: [String]) {
        let calendar = Calendar.current
        let day = calendar.startOfDay(for: now)
        let zone = calendar.timeZone.identifier
        let locale = Locale.current.identifier
        if hasValue, day == self.day, zone == self.zone, locale == self.locale,
           query == self.query, Self.sameChats(chats, self.chats) {
            return (resolvedSections, resolvedOrder, resolvedTerms)
        }
        PerformanceCounters.count(.chatHistorySectionsBuilds)
        let sections = ChatIndexLogic.sections(chats, query: query, now: now)
        self.chats = chats
        self.query = query
        self.day = day
        self.zone = zone
        self.locale = locale
        resolvedSections = sections
        resolvedOrder = ChatIndexLogic.order(sections)
        resolvedTerms = TranscriberSearchHighlightLogic.terms(in: query)
        hasValue = true
        return (resolvedSections, resolvedOrder, resolvedTerms)
    }

    /// The fields the sections, their order and the rows read changed.
    private static func sameChats(_ left: [MeetingChatSession], _ right: [MeetingChatSession]) -> Bool {
        guard left.count == right.count else { return false }
        return zip(left, right).allSatisfy { pair in
            pair.0.id == pair.1.id && pair.0.title == pair.1.title && pair.0.updatedAt == pair.1.updatedAt
        }
    }
}

/// The chat window's history sidebar: the same sessions, search, day groups, row actions,
/// keys and action panel as the retired Chat index, inside the one frame of the window.
struct ChatHistorySidebar: View {
    @Bindable var coordinator: MeetingChatCoordinator
    var onFocusComposer: () -> Void = {}
    var onOpenChat: () -> Void = {}
    var onToggleWindow: () -> Void = {}
    /// On the Chat page the column carries its own New chat button and no foot bar, and each
    /// row shows its time only. The window keeps the count in its rows and its foot bar.
    var showsNewChatButton = false
    var showsActionBar = true
    var pageRows = false
    /// The page's own new chat, with the scope used last. Nil keeps the window's plain draft.
    var onNewChat: (() -> Void)? = nil
    /// Holds a delete for its Undo. Without one, as in a drawn test, the delete runs at once.
    var controller: TranscriberController? = nil

    @State private var index = ActivityListModel()
    @State private var indexChrome = MeetingsListChrome()
    @State private var indexSearch = ""
    @State private var indexResolved = ChatIndexResolved()
    @FocusState private var indexSearchFocused: Bool
    @State private var messageCounts = ChatMessageCounts()
    @State private var deletingChat: UUID?
    @State private var renamingChat: UUID?
    @State private var newTitle = ""
    @Environment(\.chatIndexPresetSearch) private var presetSearch
    @Environment(\.meetingsTodayNow) private var fixedNow

    private struct SidebarState {
        let sections: [ChatIndexSection]
        let order: [String]
        let selection: String?
        let chat: MeetingChatSession?
        let root: [TranscriberActionSection]
        /// The search words the rows highlight, worked out once for the pass instead of
        /// once per row.
        let terms: [String]
    }

    private var state: SidebarState {
        let resolved = indexResolved.resolve(chats: coordinator.sessions, query: indexSearch, now: fixedNow ?? Date())
        let activeID = coordinator.selectedSessionID.map(ChatIndexLogic.itemID)
        let selection = ChatIndexLogic.effectiveSelection(index.selection ?? activeID, order: resolved.order)
        let id = ChatIndexLogic.chatID(selection)
        let chat = coordinator.sessions.first { $0.id == id }
        return SidebarState(sections: resolved.sections, order: resolved.order, selection: selection, chat: chat,
                            root: indexActions(chat), terms: resolved.terms)
    }

    var body: some View {
        let _ = PerformanceCounters.count(.chatHistorySidebarBodyRuns)
        let metrics = ChatPopoverMetrics.live
        let state = state
        VStack(spacing: 0) {
            TranscriberSearchField(ChatCopy.ChatPopoverCopy.searchChatsPlaceholder, text: $indexSearch, isFocused: $indexSearchFocused,
                              accessibilityLabel: ChatCopy.ChatPopoverCopy.searchChatsLabel,
                              accessibilityIdentifier: ChatPopoverIdentifiers.search,
                              chrome: pageRows ? .search : .bare)
                // The bare search field shows focus with its caret. The ring is for a picture's forced focus.
                // On the page the field is a framed box sharing the New chat button's edges below it.
                .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium), isFocused: false)
                .padding(.horizontal, TranscriberTheme.spacing12)
                .frame(height: pageRows ? metrics.headerHeight : metrics.historySearchHeight)
                .overlay(alignment: .bottom) {
                    if !pageRows {
                        TranscriberDivider(tone: .list).allowsHitTesting(false)
                    }
                }
            if showsNewChatButton {
                Button(action: startNewChat) {
                    TranscriberButtonLabel(ChatCopy.ChatPopoverCopy.newChat, leading: .plus)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .transcriberHelp(ChatCopy.ChatPopoverCopy.newChatHelp)
                .accessibilityLabel(ChatCopy.ChatPopoverCopy.newChat)
                .padding(.horizontal, TranscriberTheme.spacing12)
                .padding(.vertical, TranscriberTheme.spacing8)
                .disabled(coordinator.isBusy)
            }
            listBody(state)
            if showsActionBar { actionBar(state) }
        }
        .background(TranscriberTheme.backgroundBase)
        .transcriberDeleteDialog(
            isPresented: Binding(get: { deletingChat != nil }, set: { if !$0 { deletingChat = nil } }),
            title: ChatCopy.ChatPopoverCopy.deleteChatTitle(coordinator.chatName(deletingChat)),
            message: ChatCopy.ChatPopoverCopy.deleteChatMessage,
            confirm: ChatCopy.ChatPopoverCopy.deleteChatButton
        ) {
            guard let id = deletingChat else { return }
            if let controller { controller.requestDeleteChat(id: id, in: coordinator) }
            else { Task { await coordinator.deleteChat(id: id) } }
        }
        .transcriberDialog(isPresented: Binding(get: { renamingChat != nil }, set: { if !$0 { renamingChat = nil } }),
                           title: ChatCopy.ChatPopoverCopy.renameChatTitle,
                           placeholder: ChatCopy.ChatPopoverCopy.chatTitleField, text: $newTitle, actions: [
            .init(title: ChatCopy.ChatPopoverCopy.renameChatButton) { if let id = renamingChat, !newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { let title = newTitle; Task { await coordinator.renameChat(id: id, title: title) } }; renamingChat = nil },
            .cancel(ChatCopy.Common.cancel) { renamingChat = nil },
        ])
        .onChange(of: state.order) { _, current in
            guard let selection = index.selection else { return }
            index.selection = current.contains(selection) ? selection : coordinator.selectedSessionID.map(ChatIndexLogic.itemID)
        }
        .onChange(of: coordinator.selectedSessionID) { _, id in
            index.selection = id.map(ChatIndexLogic.itemID)
        }
        .onChange(of: indexSearch) { _, _ in
            index.selection = coordinator.selectedSessionID.map(ChatIndexLogic.itemID)
        }
        .onChange(of: index.panel.isOpen) { _, open in if !open && !indexSearchFocused { indexSearchFocused = true } }
        .task(id: coordinator.sessions.map(\.updatedAt)) {
            let counts = await coordinator.messageCounts()
            // A read a newer sessions change has already replaced must not publish over it.
            guard !Task.isCancelled else { return }
            messageCounts.set(counts)
        }
        .onAppear {
            index.selection = coordinator.selectedSessionID.map(ChatIndexLogic.itemID)
            if let presetSearch { indexSearch = presetSearch } else { indexSearchFocused = true }
        }
        .onDisappear { index.panel.close() }
    }

    private func listKeyMonitor(_ content: some View) -> some View {
        content.transcriberKeyMonitor(isActive: true, editorShortcuts: [ChatIndexShortcuts.ask]) { command, focus in
            if TranscriberContextMenuCoordinator.isAnyOpen { return false }
            if case .shortcut(let shortcut) = command, shortcut == ChatPopoverKeys.toggleWindow {
                index.panel.close()
                onToggleWindow()
                return true
            }
            return index.handle(command, focus: focus, order: state.order, root: state.root, chrome: indexChrome, query: $indexSearch) { _ in
                openIndexChat(state.chat)
            }
        }
    }

    @ViewBuilder
    private func listBody(_ state: SidebarState) -> some View {
        listKeyMonitor(
            Group {
                if coordinator.sessions.isEmpty {
                    // One plain line: the pane beside it draws the full empty state.
                    Text(ChatCopy.ChatPopoverCopy.sidebarEmptyLine)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .padding(.horizontal, TranscriberTheme.spacing16)
                        .padding(.top, TranscriberTheme.spacing8)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                } else if state.sections.isEmpty {
                    TranscriberEmptyState(symbol: "magnifyingglass", title: ChatCopy.ChatPopoverCopy.noMatchTitle,
                                     detail: ChatCopy.ChatPopoverCopy.noMatchDetail)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    indexScroll(state)
                }
            }
            .overlay(alignment: .bottomTrailing) {
                if index.panel.isOpen { TranscriberActionPanelOverlay(
                    pageTitle: index.panel.pageTitle,
                    sections: index.panel.visibleSections(root: state.root),
                    selectedID: index.panel.selectedID(root: state.root),
                    query: Binding(get: { index.panel.query }, set: { index.panel.query = $0 }),
                    onQueryChanged: { index.panel.selection = nil },
                    onRun: { index.run($0) },
                    onDismiss: { index.panel.close() },
                    onBack: { index.panel.back() },
                    placement: .footer,
                    listedSections: index.panel.currentSections(root: state.root)
                ) }
            }
        )
    }

    private func indexScroll(_ state: SidebarState) -> some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(state.sections) { section in
                        TranscriberListSectionHeader(title: section.title)
                        ForEach(section.chats) { chat in
                            indexRow(chat, selected: state.selection == ChatIndexLogic.itemID(chat.id), terms: state.terms)
                                .id(ChatIndexLogic.itemID(chat.id))
                        }
                    }
                }
                .padding(.horizontal, TranscriberTheme.spacing6)
                .padding(.top, TranscriberTheme.spacing4)
                .padding(.bottom, TranscriberTheme.spacing12)
            }
            .onChange(of: index.scrollTarget) { _, target in
                guard let target else { return }
                proxy.scrollTo(target)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func indexRow(_ chat: MeetingChatSession, selected: Bool, terms: [String]) -> some View {
        // On the page the row shows title and time on one line. The message count stands in
        // its tooltip and in what VoiceOver reads. Page titles take the medium weight in the
        // quieter ink, and only the open chat stands white.
        let pending = coordinator.pendingChatMutations[chat.id]
        return ChatHistoryRowHost(
            counts: messageCounts,
            chat: chat,
            selected: selected,
            terms: terms,
            pending: pending,
            pageRows: pageRows,
            onSelect: { index.selection = ChatIndexLogic.itemID(chat.id) },
            onActivate: {
                index.selection = ChatIndexLogic.itemID(chat.id)
                openIndexChat(chat)
            }
        )
        .transcriberItemContextMenu(
            itemID: ChatIndexLogic.itemID(chat.id),
            title: chat.title,
            lazySections: { chatActionSections(chat) },
            isEnabled: pending == nil,
            onSelect: { index.selection = ChatIndexLogic.itemID(chat.id) },
            onClose: { indexSearchFocused = true }
        )
    }

    private func openIndexChat(_ chat: MeetingChatSession?) {
        guard let chat, coordinator.pendingChatMutations[chat.id] == nil else { return }
        index.panel.close()
        coordinator.selectChat(id: chat.id)
        onOpenChat()
    }

    private func startNewChat() {
        index.panel.close()
        if let onNewChat {
            onNewChat()
        } else {
            coordinator.startDraft()
            onOpenChat()
            onFocusComposer()
        }
    }

    private func indexActions(_ chat: MeetingChatSession?) -> [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = []
        if let chat { sections.append(contentsOf: chatActionSections(chat)) }
        sections.append(TranscriberActionSection(id: "screen", title: ChatCopy.ChatPopoverCopy.chat, actions: [
            TranscriberAction(id: "new-chat", title: ChatCopy.ChatPopoverCopy.newChat, symbol: "square.and.pencil") {
                startNewChat()
            },
            TranscriberAction(id: "ask", title: ChatCopy.ChatPopoverCopy.askAboutMeetings, symbol: "bubble.left.and.text.bubble.right",
                         shortcut: ChatIndexShortcuts.ask) {
                index.panel.close()
                onOpenChat()
                onFocusComposer()
            },
        ]))
        return sections
    }

    /// One chat's actions: Open chat and Rename…, then Delete chat… alone in its own last group.
    private func chatActionSections(_ chat: MeetingChatSession) -> [TranscriberActionSection] {
        let idle = coordinator.pendingChatMutations[chat.id] == nil && !coordinator.isBusy
        return [
            TranscriberActionSection(id: "chat", title: chat.title, actions: [
                TranscriberAction(id: "open", title: ChatCopy.ChatPopoverCopy.openChat, symbol: "bubble.left.and.bubble.right", shortcut: ChatIndexShortcuts.open,
                             isEnabled: idle) { openIndexChat(chat) },
                TranscriberAction(id: "rename", title: ChatCopy.ChatPopoverCopy.renameChatAction, symbol: "pencil", shortcut: ChatIndexShortcuts.rename, isEnabled: idle) {
                    index.panel.close()
                    newTitle = chat.title
                    renamingChat = chat.id
                },
            ]),
            TranscriberActionSection(id: "chat-delete", actions: [
                TranscriberAction(id: "delete", title: ChatCopy.ChatPopoverCopy.deleteChatAction, symbol: "trash", shortcut: ChatIndexShortcuts.delete,
                             role: .destructive, isEnabled: idle) {
                    index.panel.close()
                    deletingChat = chat.id
                },
            ]),
        ]
    }

    /// The sidebar column is too narrow for the full bar, so it names the count and Actions
    /// only: Open chat answers Return and a click on the row, Ask is the composer beside it,
    /// and both stay in the action panel with their keys.
    private func actionBar(_ state: SidebarState) -> some View {
        TranscriberActionBar(
            title: ChatCopy.ChatPopoverCopy.chat,
            detail: ChatIndexLogic.chatCount(state.order.count),
            titleSymbol: DashboardTab.meetingChat.barSymbol,
            toast: index.toast,
            onActions: { index.togglePanel(chrome: indexChrome) },
            placement: .footer,
            // Actions is the column's only control, so a picture of its focus rings it.
            pictureFocusedSlot: .actions,
            barHeight: TranscriberChatLayout.historyFooterHeight
        )
    }
}

// MARK: - 6. SCOPE CHIPS
/// The page composer's scope row: one removable chip per limit of the scope, the plus that
/// opens the scope picker, the count the scope matches, and the search note beside the
/// chips. The chips, the plus, a divider and the count follow each other from the left on
/// one line wherever that line fits. Many chips scroll sideways under a trailing caret.
struct ChatScopeChipsView: View {
    let chips: [ChatPageScopeLogic.Chip]
    let countLabel: String
    var canRemove = true
    var showsSearchNote = false
    let onRemove: (ChatPageScopeLogic.Chip) -> Void
    let onPlus: () -> Void

    var body: some View {
        // One row where it fits, measured at the chips' own widths. Where the chips, the
        // plus and the count together are wider than the card, the count takes its own line
        // under them instead of clipping a chip, and the chips scroll in their strip.
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing6) {
                chipsRow
                plusButton
                countSeparator
                countText
                searchNote
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                    chipsStrip
                    plusButton
                }
                HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                    countText
                    searchNote
                }
            }
        }
    }

    private var chipsRow: some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            ForEach(chips) { chip in
                chipView(chip)
            }
        }
        .fixedSize(horizontal: true, vertical: false)
    }

    private var chipsStrip: some View {
        MeetingChatChipStrip(surface: TranscriberTheme.backgroundRaised) {
            HStack(spacing: TranscriberTheme.spacing6) {
                ForEach(chips) { chip in
                    chipView(chip)
                }
            }
        }
        .frame(height: TranscriberTheme.controlHeight)
    }

    private func chipView(_ chip: ChatPageScopeLogic.Chip) -> some View {
        TranscriberAttachment(title: chip.title, showsIcon: false, maximumTitleWidth: 160, onRemove: { onRemove(chip) })
            .transcriberHelp(chip.title)
            .disabled(!canRemove)
            .accessibilityLabel(chip.spokenRemove)
            .accessibilityHint(ChatCopy.ChatPopoverCopy.widenScopeHint)
    }

    private var plusButton: some View {
        let buttonSize = ChatPopoverMetrics.live.plusButtonSize
        return Button(action: onPlus) {
            TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                .frame(width: buttonSize, height: buttonSize)
                .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                .overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                    .stroke(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline).allowsHitTesting(false))
        }
        .transcriberIconButton(help: ChatCopy.ChatPopoverCopy.chooseMeetings, size: .regular)
        .disabled(!canRemove)
        .accessibilityLabel(ChatCopy.ChatPopoverCopy.chooseMeetings)
    }

    private var countSeparator: some View {
        TranscriberDivider(orientation: .vertical).frame(height: TranscriberTheme.spacing16)
            .padding(.leading, TranscriberTheme.spacing2)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var countText: some View {
        Text(countLabel)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .monospacedDigit()
            .transcriberCut(countLabel)
            .fixedSize(horizontal: true, vertical: false)
            .accessibilityLabel(countLabel)
    }

    @ViewBuilder
    private var searchNote: some View {
        if showsSearchNote {
            HStack(spacing: TranscriberTheme.spacing4) {
                TranscriberIcon(.magnifyingGlass, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
                    .accessibilityHidden(true)
                Text(ChatCopy.ChatPopoverCopy.canSearchAllMeetings)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(ChatCopy.ChatPopoverCopy.canSearchAllMeetings)
            }
            .fixedSize()
            .accessibilityElement(children: .combine)
            .accessibilityLabel(ChatCopy.ChatPopoverCopy.canSearchAllMeetings)
        }
    }
}
