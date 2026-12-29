// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Editable Table
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The parts of an editable table, as Finder's list view and the Mac's Text Replacements table
// draw one: a 28 point header whose names sort the table, a sort chip for the keyboard, and
// cells that are plain text at rest, show a hairline when the pointer is on their row and a
// field well with the focus ring while they hold the keyboard. The rules behind them are in
// inline-table-layout.swift.
// MARK: - 1. IMPORTS
import SwiftUI

// MARK: - 2. CELL CHROME
/// What a cell draws around its content.
enum TranscriberInlineCellState: Equatable {
    /// Plain text on the row, nothing around it.
    case rest
    /// The pointer is on the row: a Slate hairline says the cell can be edited.
    case hover
    /// The cell holds the keyboard: the raised field well with the focus ring inside it.
    case focus
    /// The cell's panel is open: the pressed fill with the strong edge every open trigger wears.
    case open

    init(isFocused: Bool, isRowHovered: Bool) {
        self = isFocused ? .focus : (isRowHovered ? .hover : .rest)
    }

    /// The fill behind the cell, or nil for none.
    var fill: Color? {
        switch self {
        case .focus: return TranscriberTheme.backgroundRaised
        case .open: return TranscriberTheme.textPrimary.opacity(TranscriberTheme.stateOverlayPressed)
        case .rest, .hover: return nil
        }
    }

    /// The edge of the cell, or nil for none. A focused cell draws the focus ring instead.
    var edge: Color? {
        switch self {
        case .hover: return TranscriberTheme.listBorder
        case .open: return TranscriberTheme.borderStrong
        case .rest, .focus: return nil
        }
    }
}

extension View {
    /// The box of one table cell: the cell inset on both sides, the 28 point height unless a
    /// shorter row asks for less, and the fill and edge of its state. The inset is the same in
    /// every state, so text never moves. An invalid cell adds the destructive field edge, inside
    /// the ring while it is focused so both stay visible. A cell is a text field, so a click shows
    /// the ring too.
    func transcriberInlineCell(_ state: TranscriberInlineCellState, isInvalid: Bool = false,
                               height: CGFloat = TranscriberInlineTableMetrics.cellHeight) -> some View {
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerTable)
        let isFocused = state == .focus
        let invalidEdges = isInvalid
            ? TranscriberFieldStyle.edges(chrome: .boxed, isFocused: false, isInvalid: true) : []
        return padding(.horizontal, rem(TranscriberInlineTableMetrics.cellInset))
            .frame(minHeight: rem(height))
            .background {
                if let fill = state.fill {
                    shape.fill(fill)
                }
            }
            .overlay {
                if invalidEdges.isEmpty, let edge = state.edge {
                    shape.strokeBorder(edge, lineWidth: TranscriberTheme.hairline)
                        .allowsHitTesting(false)
                }
                ForEach(Array(invalidEdges.enumerated()), id: \.offset) { _, edge in
                    shape.inset(by: isFocused ? TranscriberTheme.focusRingWidth : 0)
                        .strokeBorder(edge.color, lineWidth: edge.width)
                        .allowsHitTesting(false)
                }
            }
            .transcriberFocusRing(shape, isFocused: isFocused, placement: .inside, showsForPointer: true)
            .contentShape(shape)
    }
}

// MARK: - 3. TEXT CELL
/// One text cell: a native field at every moment, so a single click puts the caret in it and
/// dictation, paste, input methods and undo work as in any field. The page owns the text, so it
/// decides what Return, Escape and leaving the cell do.
struct TranscriberInlineTextCell<Focus: Hashable>: View {
    let placeholder: String
    @Binding var text: String
    let focus: FocusState<Focus?>.Binding
    let focusValue: Focus
    /// True while this cell is the one being edited, which draws the well even before the field
    /// has taken the keyboard, as a screenshot of an edit shows it.
    var isEditing = false
    var isRowHovered = false
    /// True while the typed value cannot be saved, which the page also says in words.
    var isInvalid = false
    /// The least height of the cell, unzoomed, for a row with less room than a table's.
    var height: CGFloat = TranscriberInlineTableMetrics.cellHeight
    var font: Font = TranscriberTheme.font(size: TranscriberListMetrics.titleSize)
    /// The resting value as it should look, such as a search match built with the shared
    /// `TranscriberSearchHighlightLogic.attributed` or a softer ink. Nil draws it plain in the primary ink.
    /// A cell being edited draws the typed text instead, so an open edit never shows the stored value.
    var restingText: AttributedString? = nil
    var accessibilityLabel: String
    var onSubmit: () -> Void = {}
    /// Tab and Shift-Tab, the latter with `true`. Answer false to let the window move focus.
    var onTab: (Bool) -> Bool = { _ in false }

    private var isFocused: Bool { focus.wrappedValue == focusValue }

    var body: some View {
        TextField("", text: $text)
            .textFieldStyle(.plain)
            .focused(focus, equals: focusValue)
            .transcriberField(placeholder, value: text, isFocused: isFocused,
                         isInvalid: isInvalid, font: font, accessibilityLabel: accessibilityLabel, chrome: .bare,
                         restingText: isEditing ? nil : restingText)
            .transcriberInlineCell(TranscriberInlineCellState(isFocused: isFocused || isEditing, isRowHovered: isRowHovered),
                                   isInvalid: isInvalid, height: height)
            .onSubmit(onSubmit)
            .onKeyPress(keys: [.tab, KeyEquivalent("\u{19}")]) { press in
                guard !TranscriberSearchFieldLogic.isComposing(in: NSApp.keyWindow) else { return .ignored }
                let backwards = press.key == KeyEquivalent("\u{19}") || press.modifiers.contains(.shift)
                return onTab(backwards) ? .handled : .ignored
            }
    }
}

// MARK: - 3b. ROOT
/// The data-driven Root of an editable table: the shared sortable header over the rows a page
/// supplies, in the order the page gives. The named slots are the header with its sort target
/// and direction arrow, each row, and the cells the row builder draws from the shared cell
/// parts (`TranscriberInlineTextCell`, `TranscriberInlineMeter`, `TranscriberTableDisclosure` and
/// `TranscriberTableChildRow`). It sits over the behaviour models in `inline-table-layout.swift`
/// and the same column layout every page measures through `TranscriberInlineTableLayout.layout`.
struct TranscriberEditableTable<Key: Hashable, Row: Identifiable, RowContent: View>: View {
    let columns: [TranscriberTableColumn<Key>]
    let layout: TranscriberTableColumnLayout<Key>
    let rows: [Row]
    /// Room before the first column, such as for the check boxes of marked rows.
    var leadingInset: CGFloat = 0
    let activeKey: Key?
    var ascending: Bool = true
    var onSort: (Key) -> Void = { _ in }
    @ViewBuilder let row: (Row) -> RowContent

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            TranscriberTableHeader(layout: layout, leadingInset: leadingInset, activeKey: activeKey,
                              ascending: ascending, onSort: onSort)
            ForEach(rows) { item in
                row(item)
            }
        }
    }
}

extension TranscriberTableColumn {
    /// The alignment of the column's header label and values.
    var alignment: Alignment { alignsTrailing ? .trailing : .leading }
}

// MARK: - 4. HEADER
/// The column names over a table, 32 points tall on the page surface with the list hairline under
/// it. A sortable name is a button: a click sorts by it, a second click reverses, and the active
/// column shows its direction as a small arrow.
struct TranscriberTableHeader<Key: Hashable>: View {
    let layout: TranscriberTableColumnLayout<Key>
    /// Room before the first column, such as for the check boxes of marked rows.
    var leadingInset: CGFloat = 0
    /// The gap between two columns, for a table whose rows use a wider gap than the shared one.
    var spacing: CGFloat = rem(TranscriberInlineTableMetrics.columnGap)
    /// Room inside both ends of the hairline under the headings, for a table whose row lines
    /// stop short of the edges.
    var hairlineInset: CGFloat = 0
    /// How narrow each column can be pulled, in points on screen.
    var leastWidths: [Key: CGFloat] = [:]
    /// Takes the widths while an edge is pulled and, with true, once it is let go. Nil widths ask for
    /// the measured ones again. Without it the columns have no edges to pull.
    var onResize: (([Key: CGFloat]?, Bool) -> Void)? = nil
    let activeKey: Key?
    let ascending: Bool
    let onSort: (Key) -> Void
    @FocusState private var focusedColumn: Key?
    @State private var hoveredColumn: Key?
    @State private var isHovered = false
    /// The widths as the pull began, so every step counts from there.
    @State private var pullStart: TranscriberTableColumnLayout<Key>?

    var body: some View {
        HStack(spacing: spacing) {
            if leadingInset > 0 {
                Color.clear.frame(width: max(leadingInset - rem(TranscriberInlineTableMetrics.columnGap), 0), height: 1)
            }
            ForEach(layout.columns) { column in
                label(column)
                    .frame(width: layout.width(column.key), alignment: column.alignment)
            }
        }
        .padding(.horizontal, rem(TranscriberInlineTableMetrics.horizontalInset))
        .frame(height: rem(TranscriberInlineTableMetrics.headerHeight))
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TranscriberTheme.backgroundBase)
        .overlay(alignment: .bottom) {
            Rectangle().fill(TranscriberTheme.listHairline).frame(height: 1)
                .padding(.horizontal, hairlineInset)
                .allowsHitTesting(false)
        }
        .overlay(alignment: .leading) {
            if let onResize, layout.columns.count > 1 {
                ZStack(alignment: .leading) {
                    ForEach(0..<(layout.columns.count - 1), id: \.self) { index in
                        edge(index, onResize: onResize)
                    }
                }
            }
        }
        .onHover { isHovered = $0 }
    }

    /// The edge behind one column, in the middle of the gap to the next one.
    private func edge(_ index: Int, onResize: @escaping ([Key: CGFloat]?, Bool) -> Void) -> some View {
        let lead = leadingInset > 0
            ? max(leadingInset - rem(TranscriberInlineTableMetrics.columnGap), 0) + spacing : 0
        let widths = layout.columns.prefix(index + 1).reduce(0) { $0 + (layout.width($1.key) ?? 0) }
        let middle = rem(TranscriberInlineTableMetrics.horizontalInset) + lead + widths
            + CGFloat(index) * spacing + spacing / 2
        return TranscriberColumnEdge(
            title: layout.columns[index].title, showsLine: isHovered || pullStart != nil,
            onPull: { delta, ended in
                let start = pullStart ?? layout
                pullStart = ended ? nil : start
                onResize(start.pulled(edge: index, by: delta, least: leastWidths).widths, ended)
            },
            onReset: { onResize(nil, true) }
        )
        .offset(x: middle - TranscriberColumnEdge.width / 2)
    }

    @ViewBuilder
    private func label(_ column: TranscriberTableColumn<Key>) -> some View {
        let isActive = column.key == activeKey
        let isHovered = column.isSortable && hoveredColumn == column.key
        let shape = RoundedRectangle(cornerRadius: TranscriberTheme.cornerButton)
        // The fill and the ring stand round the word itself, not round the whole column.
        let word = HStack(spacing: TranscriberTheme.spacing4) {
            if column.alignsTrailing { arrow(column) }
            Text(column.title)
                .transcriberCut(column.title)
            if !column.alignsTrailing { arrow(column) }
        }
        .font(TranscriberTheme.font(size: TranscriberInlineTableMetrics.headerLabelSize, weight: .semibold))
        .foregroundStyle(isActive || isHovered ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
        .padding(.horizontal, TranscriberTheme.spacing6)
        .frame(height: TranscriberTheme.compactControlHeight)
        .background(isHovered ? TranscriberTheme.surfacePrimary : Color.clear, in: shape)
        .transcriberFocusRing(shape, isFocused: focusedColumn == column.key, placement: .inside)
        // The box hangs over the text edge, so the word stays on the line of its values.
        .padding(.horizontal, -TranscriberTheme.spacing6)
        let text = word
            .padding(.horizontal, rem(TranscriberInlineTableMetrics.cellInset + column.headerInset))
            .frame(maxWidth: .infinity, minHeight: rem(TranscriberInlineTableMetrics.headerHeight),
                   alignment: column.alignment)
            .contentShape(Rectangle())

        if column.isSortable {
            Button { onSort(column.key) } label: { text }
                .buttonStyle(.transcriberPlain)
                .focused($focusedColumn, equals: column.key)
                .focusEffectDisabled()
                .transcriberPointer()
                .transcriberHelp("Sort by \(column.title.lowercased())")
                .onHover { inside in
                    if inside { hoveredColumn = column.key } else if hoveredColumn == column.key { hoveredColumn = nil }
                }
                .accessibilityLabel("Sort by \(column.title)")
                .accessibilityValue(TranscriberInlineTableLayout.headerAccessibilityValue(
                    isActive: isActive, style: column.sortStyle, ascending: ascending))
                .accessibilityAddTraits(isActive ? [.isHeader, .isSelected] : .isHeader)
        } else {
            text.accessibilityAddTraits(.isHeader)
        }
    }

    @ViewBuilder
    private func arrow(_ column: TranscriberTableColumn<Key>) -> some View {
        if column.key == activeKey && column.isSortable {
            TranscriberIcon(ascending ? .arrowUp : .arrowDown, size: TranscriberTheme.glyphSmall)
                .accessibilityHidden(true)
        }
    }
}

/// The edge between two column names. It shows a thin line while the pointer is over the names, a
/// pull moves it and a double click brings the measured widths back.
private struct TranscriberColumnEdge: View {
    static var width: CGFloat { rem(TranscriberStep.space8) }
    /// One step of VoiceOver, in points at 100 percent zoom.
    private static let step: CGFloat = TranscriberStep.space8

    let title: String
    let showsLine: Bool
    let onPull: (CGFloat, Bool) -> Void
    let onReset: () -> Void
    @State private var isHovered = false
    @State private var isPulled = false

    var body: some View {
        Rectangle()
            .fill(isHovered || isPulled ? TranscriberTheme.textTertiary : TranscriberTheme.surfaceBorder)
            .frame(width: TranscriberTheme.hairline, height: TranscriberTheme.spacing16)
            .opacity(showsLine || isHovered || isPulled ? 1 : 0)
            .frame(width: Self.width, height: rem(TranscriberInlineTableMetrics.headerHeight))
            .contentShape(Rectangle())
            .onHover { isHovered = $0 }
            .onTapGesture(count: 2, perform: onReset)
            .transcriberPointer(.resizeLeftRight)
            .gesture(
                DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .onChanged { value in
                        if !isPulled {
                            isPulled = true
                            TranscriberPointerOwner.shared.setDrag(.resizeLeftRight)
                        }
                        onPull(value.translation.width, false)
                    }
                    .onEnded { value in
                        isPulled = false
                        TranscriberPointerOwner.shared.setDrag(.arrow)
                        onPull(value.translation.width, true)
                    }
            )
            .transcriberHelp("Drag to change the width. Double-click to reset.")
            .accessibilityElement()
            .accessibilityLabel("Width of the \(title) column")
            .accessibilityAdjustableAction { direction in
                onPull(rem(direction == .increment ? Self.step : -Self.step), true)
            }
    }
}

// MARK: - 5. SORT CHIP
/// The sort as a chip on the right of the search bar, for the keyboard and for anyone who does
/// not see the header arrow: the sortable columns, then the two directions of the active one.
struct TranscriberTableSortChip<Key: Hashable>: View {
    let columns: [TranscriberTableColumn<Key>]
    let activeKey: Key
    let ascending: Bool
    /// Kept for the pages that pass it. The chip has one short form at every width.
    var compact = false
    let onSelect: (Key, Bool) -> Void

    private var active: TranscriberTableColumn<Key>? { columns.first { $0.key == activeKey } }

    /// The chip and the Command-K Sort page share these choices, including the current direction.
    var sections: [TranscriberActionSection] {
        var sections: [TranscriberActionSection] = [TranscriberActionSection(id: "sort-key", title: "Sort by", actions: columns.filter(\.isSortable).map { column in
            TranscriberAction(id: "sort-\(column.key)", title: column.title, symbol: "arrow.up.arrow.down",
                         mark: column.key == activeKey ? .on : .off) {
                // A new column starts in its own first direction, as a header click does.
                onSelect(column.key, column.key == activeKey ? ascending : column.defaultAscending)
            }
        }, kind: .radio)]
        if let active, let style = active.sortStyle {
            sections.append(TranscriberActionSection(id: "sort-order", title: "Order", actions: [
                TranscriberAction(id: "sort-ascending", title: style.title(ascending: true), symbol: "arrow.up",
                             mark: ascending ? .on : .off) { onSelect(activeKey, true) },
                TranscriberAction(id: "sort-descending", title: style.title(ascending: false), symbol: "arrow.down",
                             mark: !ascending ? .on : .off) { onSelect(activeKey, false) },
            ], kind: .radio))
        }
        return sections
    }

    var body: some View {
        // The chip shows the short words at every width. The whole sentence is its help and name.
        TranscriberSortChip(itemID: "table-sort-" + label, title: active?.title ?? "Sort", ascending: ascending,
                       sections: sections, width: nil, variant: .list,
                       spoken: label, tooltip: "Sort the table. \(label)")
            .accessibilityLabel(label)
    }

    private var label: String {
        guard let active, let style = active.sortStyle else { return "Sort" }
        return TranscriberInlineTableLayout.sortChipLabel(columnTitle: active.title, style: style, ascending: ascending)
    }

}

// MARK: - 6. METER
/// The lengths of the small marks a table draws, the value meter and the dot of a waiting group.
private enum TranscriberTableMarkMetrics {
    static var meterWidth: CGFloat { rem(36) }
    static var meterHeight: CGFloat { rem(4) }
    /// A value above zero still shows as a fill.
    static var meterMinimumFill: CGFloat { rem(3) }
    static var dotSide: CGFloat { rem(6) }
}

/// A small horizontal bar for a value in a cell, such as a match threshold: a chip-surface track
/// and a secondary-ink fill. It carries no hue, because a plain value is not a state.
struct TranscriberInlineMeter: View {
    /// From 0 to 1.
    let progress: Double
    /// Nil draws the short meter of a threshold.
    var width: CGFloat? = nil
    var tint: Color = TranscriberTheme.textTertiary
    /// False draws an empty track, for a value that is zero.
    var minimumFill = true

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(TranscriberTheme.surfacePrimary)
                Capsule()
                    .fill(tint)
                    .frame(width: max(proxy.size.width * min(max(progress, 0), 1),
                                      minimumFill ? TranscriberTableMarkMetrics.meterMinimumFill : 0))
            }
        }
        .frame(width: width ?? TranscriberTableMarkMetrics.meterWidth, height: TranscriberTableMarkMetrics.meterHeight)
        .accessibilityHidden(true)
    }
}

// MARK: - 7. GROUP HEADER
/// The line over a group of rows: the small gray title of a list section and the count. A group
/// that waits on the reader, such as voices nobody has named, is pinned above the sort and takes
/// the needs-input amber with a dot, so the state never rests on the hue alone.
struct TranscriberTableGroupHeader: View {
    let title: String
    let count: Int
    var needsAction = false
    /// A short line after the count, such as "Name voices in meetings".
    var note: String? = nil
    /// False for a group after the first, which takes room above it.
    var isFirst = true
    var style: Style = .caps

    /// `caps` is the small capital heading of a list section. `plain` is a heading in sentence case
    /// over rows that carry their own hairlines, with no room above a later group.
    enum Style: Equatable {
        case caps, plain
    }

    @ViewBuilder
    var body: some View {
        if style == .plain { plain } else { caps }
    }

    private var plain: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Text(title)
                .font(TranscriberTheme.captionSemibold())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(title)
            Text("\(count)")
                .font(TranscriberTheme.caption())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textTertiary)
            if let note {
                Text(note)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(note)
            }
        }
        .padding(.horizontal, rem(TranscriberInlineTableMetrics.horizontalInset))
        .frame(height: rem(TranscriberRowHeight.menu.height))
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .bottom) {
            TranscriberDivider(tone: .list)
                .padding(.horizontal, rem(TranscriberInlineTableMetrics.horizontalInset))
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TranscriberTablePinnedGroup.title(title, count: count))
        .accessibilityHint(note ?? "")
        .accessibilityAddTraits(.isHeader)
    }

    private var caps: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            if needsAction {
                Circle().fill(TranscriberTheme.warningText)
                    .frame(width: TranscriberTableMarkMetrics.dotSide, height: TranscriberTableMarkMetrics.dotSide)
                    .accessibilityHidden(true)
            }
            Text(title.uppercased())
                .font(TranscriberTheme.font(size: TranscriberInlineTableMetrics.headerLabelSize, weight: .semibold))
                .tracking(0.6)
            Text("\(count)")
                .font(TranscriberTheme.font(size: TranscriberInlineTableMetrics.headerLabelSize, weight: .medium))
                .monospacedDigit()
            if let note {
                Text(note)
                    .font(TranscriberTheme.font(size: TranscriberInlineTableMetrics.headerLabelSize))
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(note)
            }
        }
        .foregroundStyle(needsAction ? TranscriberTheme.warningText : TranscriberTheme.textTertiary)
        .padding(.horizontal, rem(TranscriberInlineTableMetrics.horizontalInset + TranscriberInlineTableMetrics.cellInset))
        .frame(height: rem(TranscriberInlineTableMetrics.headerHeight))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, isFirst ? 0 : TranscriberTheme.spacing12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(TranscriberTablePinnedGroup.title(title, count: count))
        .accessibilityHint(note ?? "")
        .accessibilityAddTraits(.isHeader)
    }
}

// MARK: - 8. DISCLOSURE
/// The triangle before a row whose children fold out under it, as Finder's list view draws one
/// for a folder: right while folded, down while open. The row's own keys fold it too.
struct TranscriberTableDisclosure: View {
    let isExpanded: Bool
    let label: String
    let onToggle: () -> Void
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    var body: some View {
        Button(action: onToggle) {
            TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .rotationEffect(.degrees(isExpanded ? 90 : 0))
                .frame(width: TranscriberTableDisclosure.width, height: rem(TranscriberInlineTableMetrics.cellHeight))
                .background {
                    if isHovered {
                        RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                            .fill(TranscriberTheme.textPrimary.opacity(TranscriberTheme.stateOverlayHover))
                            .padding(.horizontal, -Self.outset)
                    }
                }
                // The hit area reaches past the caret on both sides, so the column keeps its width.
                .contentShape(Rectangle().inset(by: -Self.outset))
        }
        .buttonStyle(.transcriberPlain)
        .focused($isFocused)
        .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall), isFocused: isFocused)
        .onHover { isHovered = $0 }
        .transcriberHelp(isExpanded ? "Hide \(label)" : "Show \(label)")
        .accessibilityLabel(label)
        .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
    }

    static var width: CGFloat { rem(16) }
    /// Half of what the 24 point hit area has beyond the column.
    private static var outset: CGFloat { rem(4) }
}

// MARK: - 9. CHILD ROW
/// One line folded out under a row: indented past the parent's disclosure, the secondary ink and
/// the same 36 point height, with a trailing value and a hint of what a click does.
///
/// A parent with columns passes `detailLeading` and `detailWidth`, so the value starts at the same
/// x as the parent's column and reads in the parent's value style, and `guideOffset`, so a quiet
/// vertical rule ties every child line to its parent. The `showMore` style turns the line into a
/// visible action that folds out more lines instead of reading like one more item.
struct TranscriberTableChildRow: View {
    enum Style: Equatable {
        /// An item under the parent, opened by a click.
        case item
        /// The action that folds out more items: a caret, the label in the primary ink and the
        /// remaining count in the value column.
        case showMore
    }

    enum DetailStyle: Equatable {
        /// The small tertiary trailing note.
        case metadata
        /// The parent row's own value style, so a child value matches the column above it.
        case value
    }

    let title: String
    var detail: String? = nil
    var hint: String? = nil
    /// Room before the title, so it lines up under the parent's first text.
    var indent: CGFloat = 0
    /// Gives the trailing detail a column width of its own, so a folded date can line up under
    /// a table column instead of hugging the row's trailing edge.
    var detailWidth: CGFloat? = nil
    var detailTrailingInset: CGFloat = 0
    /// Where the detail column starts, measured from the row's first column like the parent's
    /// cells. Nil keeps the detail at the trailing edge.
    var detailLeading: CGFloat? = nil
    var detailStyle: DetailStyle = .metadata
    /// The x of the indent guide from the row's first column, usually under the parent's
    /// disclosure. Nil draws no guide.
    var guideOffset: CGFloat? = nil
    var style: Style = .item
    let onOpen: () -> Void

    @State private var isHovered = false

    private var rowInset: CGFloat { rem(TranscriberInlineTableMetrics.horizontalInset) }
    private var cellInset: CGFloat { rem(TranscriberInlineTableMetrics.cellInset) }
    private var gap: CGFloat { rem(TranscriberInlineTableMetrics.columnGap) }

    var body: some View {
        Button(action: onOpen) {
            Group {
                if let detailLeading {
                    columnLine(detailLeading: detailLeading)
                } else {
                    trailingLine
                }
            }
            .frame(maxWidth: .infinity, minHeight: rem(TranscriberInlineTableMetrics.rowHeight), alignment: .leading)
            .overlay(alignment: .leading) {
                if let guideOffset {
                    Rectangle()
                        .fill(TranscriberTheme.listBorder)
                        .frame(width: TranscriberTheme.hairline)
                        .padding(.leading, rowInset + guideOffset)
                        .accessibilityHidden(true)
                        .allowsHitTesting(false)
                }
            }
            .background(TranscriberSelectionPlate(isSelected: false, isHovering: isHovered,
                                             radius: rem(TranscriberInlineTableMetrics.rowRadius)))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberPlain)
        .onHover { isHovered = $0 }
        .accessibilityLabel(detail.map { "\(title), \($0)" } ?? title)
        .accessibilityHint(hint ?? "")
        .accessibilityAddTraits(style == .showMore ? .isButton : [])
    }

    /// The title with the detail held at the parent's column x.
    private func columnLine(detailLeading: CGFloat) -> some View {
        HStack(spacing: gap) {
            titleLabel
                .padding(.leading, indent + cellInset)
                .frame(width: max(detailLeading - gap, 0), alignment: .leading)
            if let detail {
                detailLabel(detail)
                    .frame(width: detailWidth, alignment: .leading)
            }
            if let hint, isHovered {
                hintLabel(hint)
            }
        }
        .padding(.horizontal, rowInset)
    }

    private var trailingLine: some View {
        HStack(spacing: gap) {
            titleLabel
            Spacer(minLength: TranscriberTheme.spacing8)
            if let detail {
                detailLabel(detail)
                    .frame(width: detailWidth, alignment: detailWidth == nil ? .trailing : .leading)
                if detailTrailingInset > 0 {
                    Color.clear.frame(width: detailTrailingInset, height: 1)
                }
            }
            if let hint, isHovered {
                hintLabel(hint)
            }
        }
        .padding(.leading, indent + rowInset + cellInset)
        .padding(.trailing, rowInset + cellInset)
    }

    @ViewBuilder
    private var titleLabel: some View {
        switch style {
        case .item:
            Text(title)
                .font(TranscriberTheme.font(size: TranscriberListMetrics.titleSize))
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(title, truncation: .middle)
        case .showMore:
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
                    .accessibilityHidden(true)
                Text(title)
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(title)
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(minHeight: rem(TranscriberInlineTableMetrics.cellHeight))
            .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerTag))
            .overlay {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerTag)
                    .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
            }
        }
    }

    @ViewBuilder
    private func detailLabel(_ detail: String) -> some View {
        switch detailStyle {
        case .metadata:
            Text(detail)
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .monospacedDigit()
                .transcriberCut(detail)
        case .value:
            Text(detail)
                .font(TranscriberTheme.font(size: TranscriberListMetrics.titleSize))
                .foregroundStyle(style == .showMore ? TranscriberTheme.textTertiary : TranscriberTheme.textRow)
                .monospacedDigit()
                .transcriberCut(detail)
                .padding(.horizontal, cellInset)
        }
    }

    private func hintLabel(_ hint: String) -> some View {
        Text(hint)
            .font(TranscriberTheme.metadata())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .transcriberCut(hint)
    }
}
