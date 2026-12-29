// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Selection Bubble
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The bar over selected notes text in a column with room for it: the block type, the inline marks
// with the text color, both lists, More formatting and Ask in one row as wide as its parts. A
// narrower column takes `TranscriberNotesToolbar`, which keeps the same order and moves what does
// not fit into its More formatting.
import SwiftUI

// MARK: - 1. MODEL

enum SelectionBubbleMark: String, CaseIterable, Equatable, Sendable {
    case bold
    case italic
    case underline
    case strikethrough
    case inlineCode
    case link

    var title: String {
        switch self {
        case .bold: return "Bold"
        case .italic: return "Italic"
        case .underline: return "Underline"
        case .strikethrough: return "Strikethrough"
        case .inlineCode: return "Inline code"
        case .link: return "Link"
        }
    }

    var notesStyle: NotesInlineStyle {
        switch self {
        case .bold: return .bold
        case .italic: return .italic
        case .underline: return .underline
        case .strikethrough: return .strikethrough
        case .inlineCode: return .inlineCode
        case .link: return []
        }
    }
}

struct SelectionBubbleModel: Equatable, Sendable {
    var blockType: NotesToolbarBlockType = .text
    var activeMarks: Set<SelectionBubbleMark> = []
    /// The color of the selected words, nil over words of two colors.
    var colorChoice: NotesColorChoice? = .standard
    var isVisible = false
    var reduceMotion = false

    var blockTypeTitle: String { blockType.title }
}

/// The letter over a bar in the color of the selection, which the bubble and the narrow bar draw
/// on their color button. Words of two colors leave the bar quiet.
struct TranscriberTextColorGlyph: View {
    let choice: NotesColorChoice?

    var body: some View {
        VStack(spacing: TranscriberTheme.spacing2) {
            Text("A").font(TranscriberTheme.font(size: NotesEditorMetrics.toolbarFontSize, weight: .medium))
            Capsule()
                .fill(barInk)
                .frame(width: rem(NotesEditorMetrics.bubbleColorBarWidth), height: rem(NotesEditorMetrics.bubbleColorBarHeight))
        }
    }

    private var barInk: Color {
        switch choice {
        case .standard?: return TranscriberTheme.textRow
        case .color(let color)?: return color.ink
        case nil: return TranscriberTheme.textTertiary
        }
    }

    /// What the button is called aloud and in its tooltip, with the color it shows.
    static func label(for choice: NotesColorChoice?) -> String {
        switch choice {
        case .standard?: return "Text color, Default"
        case .color(let color)?: return "Text color, \(color.title)"
        case nil: return "Text color, several colors"
        }
    }
}

// MARK: - 2. SELECTION BUBBLE VIEW

struct TranscriberSelectionBubble: View {
    let model: SelectionBubbleModel
    let onBlockType: () -> Void
    let onMark: (SelectionBubbleMark) -> Void
    var onTextColor: () -> Void = {}
    let onAsk: () -> Void
    /// Turns the selected lines into a bulleted or a numbered list.
    var onList: (NotesToolbarBlockType) -> Void = { _ in }
    var onMore: () -> Void = {}

    var body: some View {
        HStack(spacing: rem(NotesEditorMetrics.bubbleGlyphGap)) {
            blockTypeButton
            bubbleDivider
            ForEach(SelectionBubbleMark.allCases, id: \.self) { mark in
                markButton(mark)
            }
            colorButton
            bubbleDivider
            listButton(.bulletedList)
            listButton(.numberedList)
            moreButton
            bubbleDivider
            askButton
        }
        .padding(.horizontal, rem(NotesEditorMetrics.selectionBubblePaddingX))
        .frame(height: rem(NotesEditorMetrics.selectionBubbleRowHeight))
        .padding(.vertical, rem(NotesEditorMetrics.selectionBubblePaddingY))
        .fixedSize()
        .background(TranscriberTheme.backgroundRaised,
                    in: RoundedRectangle(cornerRadius: rem(NotesEditorMetrics.selectionBubbleCorner)))
        .overlay {
            RoundedRectangle(cornerRadius: rem(NotesEditorMetrics.selectionBubbleCorner))
                .strokeBorder(TranscriberTheme.listBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .transcriberElevation(.floating)
        .opacity(model.isVisible ? 1 : 0)
        .allowsHitTesting(model.isVisible)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Selection formatting")
    }

    private var colorButton: some View {
        glyphButton(id: "text-color", title: TranscriberTextColorGlyph.label(for: model.colorChoice),
                    help: "Text color", isActive: false, action: onTextColor) {
            TranscriberTextColorGlyph(choice: model.colorChoice)
        }
    }

    private var bubbleDivider: some View {
        Rectangle()
            .fill(TranscriberTheme.listBorder)
            .frame(width: TranscriberTheme.hairline, height: TranscriberTheme.spacing16)
            .accessibilityHidden(true)
    }

    private var blockTypeButton: some View {
        Button(action: onBlockType) {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(model.blockTypeTitle)
                    .font(TranscriberTheme.font(size: NotesEditorMetrics.toolbarFontSize, weight: .medium))
                TranscriberTriggerCaret(size: rem(NotesEditorMetrics.dueChipGlyphSize))
            }
            .foregroundStyle(TranscriberTheme.textPrimary)
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, rem(NotesEditorMetrics.toolbarPaddingX))
            .frame(height: rem(NotesEditorMetrics.bubbleButtonHeight))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet))
        .transcriberHelp("Block type: \(model.blockTypeTitle)")
        .accessibilityLabel("Block type, \(model.blockTypeTitle)")
        .accessibilityIdentifier("selection-bubble-block-type")
    }

    private func markButton(_ mark: SelectionBubbleMark) -> some View {
        let help = NotesToolbarMark(rawValue: mark.rawValue)?.selectionHelp
        return glyphButton(id: mark.rawValue, title: mark.title, help: help,
                           isActive: model.activeMarks.contains(mark), action: { onMark(mark) }) { markGlyph(mark) }
    }

    private func listButton(_ type: NotesToolbarBlockType) -> some View {
        glyphButton(id: type.rawValue, title: type.menuTitle, isActive: model.blockType == type, action: { onList(type) }) {
            TranscriberStoredIcon(symbol: type.symbol ?? "", size: rem(NotesEditorMetrics.toolbarIconSize))
        }
    }

    private var moreButton: some View {
        glyphButton(id: "more", title: "More formatting", isActive: false, action: onMore) {
            TranscriberStoredIcon(symbol: "ellipsis", size: rem(NotesEditorMetrics.toolbarIconSize))
        }
    }

    private func glyphButton<Glyph: View>(id: String, title: String, help: String? = nil, isActive: Bool,
                                          action: @escaping () -> Void, @ViewBuilder glyph: () -> Glyph) -> some View {
        Button(action: action) {
            glyph()
                .foregroundStyle(isActive ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary)
                .frame(width: rem(NotesEditorMetrics.bubbleGlyphButtonWidth), height: rem(NotesEditorMetrics.bubbleButtonHeight))
                .background(isActive ? TranscriberTheme.surfaceSelected : Color.clear,
                            in: RoundedRectangle(cornerRadius: rem(NotesEditorMetrics.bubbleButtonCorner)))
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet))
        .transcriberHelp(help ?? title)
        .accessibilityLabel(title)
        .accessibilityAddTraits(isActive ? .isSelected : [])
        .accessibilityIdentifier("selection-bubble-\(id)")
    }

    @ViewBuilder
    private func markGlyph(_ mark: SelectionBubbleMark) -> some View {
        switch mark {
        case .bold:
            Text("B").font(TranscriberTheme.font(size: NotesEditorMetrics.toolbarFontSize, weight: .semibold))
        case .italic:
            Text("I").font(TranscriberTheme.font(size: NotesEditorMetrics.toolbarFontSize, weight: .medium)).italic()
        case .underline:
            Text("U").font(TranscriberTheme.font(size: NotesEditorMetrics.toolbarFontSize, weight: .medium)).underline()
        case .strikethrough:
            Text("S").font(TranscriberTheme.font(size: NotesEditorMetrics.toolbarFontSize, weight: .medium)).strikethrough()
        case .inlineCode:
            Text("</>").transcriberCut("</>").fixedSize().font(TranscriberTheme.font(size: NotesEditorMetrics.dueChipFontSize, weight: .medium, design: .monospaced))
        case .link:
            TranscriberIcon(.linkSimple, size: rem(NotesEditorMetrics.toolbarIconSize))
        }
    }

    private var askButton: some View {
        Button(action: onAsk) {
            HStack(spacing: TranscriberTheme.spacing4) {
                TranscriberIcon(.chatCircleDots, size: rem(NotesEditorMetrics.toolbarIconSize))
                Text("Ask")
                    .font(TranscriberTheme.font(size: NotesEditorMetrics.toolbarFontSize, weight: .medium))
            }
            .foregroundStyle(TranscriberTheme.textSecondary)
            .padding(.horizontal, rem(NotesEditorMetrics.bubbleButtonPaddingX))
            .frame(height: rem(NotesEditorMetrics.bubbleButtonHeight))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet))
        .transcriberHelp("Ask about the selected text")
        .accessibilityLabel("Ask")
        .accessibilityIdentifier("selection-bubble-ask")
    }
}

/// The ink of each text color on screen.
extension NotesTextColor {
    /// The color on the dark page of the app.
    var ink: Color {
        switch self {
        case .gray: return TranscriberTheme.textSecondary
        case .amber: return TranscriberTheme.warningText
        case .coral: return TranscriberTheme.destructiveText
        case .green: return TranscriberTheme.successText
        case .blue: return TranscriberTheme.infoText
        case .violet: return TranscriberTheme.violetText
        }
    }
}
