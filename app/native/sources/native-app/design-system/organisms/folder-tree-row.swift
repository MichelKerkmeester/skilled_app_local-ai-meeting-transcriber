// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Folder Tree Row
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One row of a tree of folders and meetings with table columns: a step of indent and a guide line
// per level, the arrow of a folder, its glyph, the name and the cells the head lays out.
import SwiftUI
import TranscriberCore

// MARK: - 1. METRICS
enum TranscriberFolderTreeRowMetrics {
    static let height = TranscriberRowHeight.sidebar
    /// The room of the glyph beside the arrow, so names of folders and meetings share one x.
    static var glyphSlot: CGFloat { rem(TranscriberStep.glyph16) }
    /// The step one level adds.
    static var indent: CGFloat { TranscriberTheme.spacing24 }
    /// The room after the last column, in unzoomed points: the plate stands in from the row edge, and
    /// the value stands a cell inset in from the plate.
    static let trailingInset = TranscriberPageGrid.listPlateInset + TranscriberInlineTableMetrics.cellInset
    /// The x of the guide line of a level, under the middle of that level's arrow.
    static func guideOffset(level: Int) -> CGFloat {
        rem(TranscriberInlineTableMetrics.horizontalInset + TranscriberInlineTableMetrics.cellInset)
            - TranscriberTheme.spacing3
            + TranscriberTableDisclosure.width / 2 + CGFloat(level) * indent
    }
}

// MARK: - 2. ROW
/// The values a row draws. Two equal values draw alike, so a row that did not change is left alone.
struct TranscriberFolderTreeRowContent: Equatable {
    enum Kind: Equatable {
        /// A folder or Unfiled, with whether it is open.
        case folder(isOpen: Bool, symbol: TranscriberPhosphorName)
        case meeting(glyph: TranscriberListIcon)
        /// The row that shows meetings a folder holds back.
        case more
    }

    let kind: Kind
    let depth: Int
    let name: String
    /// The meetings of a folder, beside its name.
    var count: Int?
    /// False for a folder with no meeting and no folder inside, which draws no arrow.
    var hasContent = true
    var dateTime = ""
    var length = ""
    var openTasks = 0
    var spoken: String

    var nameWeight: Font.Weight {
        if case .folder = kind { return .semibold }
        return .regular
    }

    var nameFont: Font {
        nameWeight == .semibold ? TranscriberTheme.captionSemibold() : TranscriberTheme.caption()
    }
}

// MARK: - 2b. ROW LAYOUT
/// Lays the flexible Name cell out beside the fixed trailing columns. The remaining inset width is
/// proposed here on every layout, so a width step changes no stored content value.
struct TranscriberFolderTreeRowLayout: Layout {
    struct Column: Equatable {
        let width: CGFloat
        let alignment: Alignment
    }

    let gap: CGFloat
    let horizontalInset: CGFloat
    let trailingInset: CGFloat
    let trailing: [Column]
    /// The Name width the table names for a row measured without an offered width, such as a
    /// fixed-size gallery row. A width proposal always takes the remaining room instead.
    let intrinsicNameWidth: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let totalWidth = proposal.width ?? (horizontalInset + trailingInset + intrinsicNameWidth
            + trailing.reduce(0) { $0 + $1.width }
            + gap * CGFloat(max(subviews.count - 1, 0)))
        let widths = columnWidths(totalWidth: totalWidth)
        let height = proposal.height ?? subviews.enumerated().map { index, subview in
            subview.sizeThatFits(ProposedViewSize(width: widths[index], height: nil)).height
        }.max() ?? 0
        return CGSize(width: totalWidth, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews,
                       cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let widths = columnWidths(totalWidth: bounds.width)
        // The name runs on into the empty cells that follow it, so it is not cut beside free room.
        // Every other cell keeps its own column.
        let empty = subviews.dropFirst().map { cell in
            cell[TranscriberFolderTreeCellEmptyKey.self] ?? (cell.sizeThatFits(.unspecified).width == 0)
        }
        var x = bounds.minX + horizontalInset
        for (index, subview) in subviews.enumerated() {
            if index > 0 { x += gap }
            let width = widths[index]
            let alignment = index > 0 && index <= trailing.count ? trailing[index - 1].alignment : .leading
            let anchor: UnitPoint = alignment == .trailing ? .trailing : (alignment == .center ? .center : .leading)
            let edge = anchor == .trailing ? x + width : (anchor == .center ? x + width / 2 : x)
            subview.place(at: CGPoint(x: edge, y: bounds.midY), anchor: anchor,
                          proposal: ProposedViewSize(width: index == 0 ? nameRoom(widths: widths, empty: empty) : width,
                                                     height: nil))
            x += width
        }
    }

    /// The width of the name: its column, and each empty cell that follows it without a break.
    func nameRoom(widths: [CGFloat], empty: [Bool]) -> CGFloat {
        zip(widths.dropFirst(), empty).prefix { $0.1 }.reduce(widths.first ?? 0) { $0 + gap + $1.0 }
    }

    /// The remaining room after the fixed trailing cells and every gap, zero at the least.
    func columnWidths(totalWidth: CGFloat) -> [CGFloat] {
        let fixed = trailing.reduce(0) { $0 + $1.width }
        let gaps = CGFloat(trailing.count) * gap
        let name = max(totalWidth - horizontalInset - trailingInset - gaps - fixed, 0)
        return [name] + trailing.map(\.width)
    }

}

/// Whether a trailing cell shows nothing. A cell that does not say is measured.
private struct TranscriberFolderTreeCellEmptyKey: LayoutValueKey {
    static let defaultValue: Bool? = nil
}

// MARK: - 3. EQUATABLE ROW TEXT
/// The name and its count, which depend on no width. Its body runs again only when the words, the
/// column, the zoom, the selection or the interaction state changes.
private struct TranscriberFolderTreeRowNameText: View, Equatable {
    let content: TranscriberFolderTreeRowContent
    let column: FoldersColumn
    let width: CGFloat?
    let isSelected: Bool
    let isHovering: Bool
    let zoom: CGFloat

    var body: some View {
        let _ = PerformanceCounters.count(.folderTreeRowBodyRuns)
        return HStack(spacing: TranscriberTheme.spacing8) {
            // One size for every name. A folder is told apart by its weight, and the older row
            // by its softer ink.
            Text(content.name)
                .font(content.nameFont)
                .foregroundStyle(content.kind == .more ? TranscriberTheme.textRow : TranscriberTheme.textPrimary)
                .transcriberCut(content.name)
            if let count = content.count {
                Text("\(count)")
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize()
            }
        }
    }
}

/// A trailing text cell at its fixed width. Its input excludes the flexible Name width, so a
/// width step leaves it standing while the layout places it.
private struct TranscriberFolderTreeRowFigure: View, Equatable {
    let content: TranscriberFolderTreeRowContent
    let column: FoldersColumn
    let width: CGFloat
    let isSelected: Bool
    let isHovering: Bool
    let zoom: CGFloat

    var body: some View {
        let _ = PerformanceCounters.count(.folderTreeRowBodyRuns)
        let text = column == .dateTime ? content.dateTime : content.length
        return Text(text)
            .font(TranscriberTheme.caption())
            .monospacedDigit()
            .foregroundStyle(TranscriberTheme.textTertiary)
            .transcriberCut(text)
            .fixedSize()
            .frame(width: width, alignment: .trailing)
            .accessibilityHidden(true)
    }
}

/// The open task badge of a row, at its fixed column width.
private struct TranscriberFolderTreeRowTasks: View, Equatable {
    let content: TranscriberFolderTreeRowContent
    let column: FoldersColumn
    let width: CGFloat
    let isSelected: Bool
    let isHovering: Bool
    let zoom: CGFloat

    var body: some View {
        let _ = PerformanceCounters.count(.folderTreeRowBodyRuns)
        return ZStack {
            if content.openTasks > 0 {
                TranscriberBadge(text: "\(content.openTasks) open", tabularDigits: true).fixedSize()
            }
        }
        .frame(width: width, alignment: .leading)
        .accessibilityHidden(true)
    }
}

// MARK: - 4. ROW VIEW
struct TranscriberFolderTreeRow<Marks: View, People: View, Editor: View>: View {
    let content: TranscriberFolderTreeRowContent
    let layout: TranscriberTableColumnLayout<FoldersColumn>
    let isSelected: Bool
    /// Draws the hover plate without a pointer, for a gallery or a picture.
    var forceHover = false
    /// Draws the line that parts one top folder and its rows from the block above.
    var separatesAbove = false
    let onSelect: () -> Void
    let onOpen: () -> Void
    let onToggle: () -> Void
    /// The state marks of a meeting, after its name.
    @ViewBuilder let marks: () -> Marks
    @ViewBuilder let people: () -> People
    /// A field that replaces the name while the folder is renamed.
    let editor: Editor?
    /// What a running drag asks of the row, nil for a row that takes no drop.
    var drop: TranscriberDragMark? = nil
    @State private var isHovering = false

    private var trailingColumns: [TranscriberTableColumn<FoldersColumn>] {
        layout.columns.filter { $0.key != .name }
    }

    private var isInteracting: Bool { isHovering || forceHover }

    var body: some View {
        let _ = PerformanceCounters.count(.folderTreeRowShellRuns)
        let light = drop?.light
        return TranscriberFolderTreeRowLayout(
            gap: rem(TranscriberInlineTableMetrics.columnGap),
            horizontalInset: rem(TranscriberInlineTableMetrics.horizontalInset),
            trailingInset: rem(TranscriberFolderTreeRowMetrics.trailingInset),
            trailing: trailingColumns.map {
                .init(width: layout.width($0.key) ?? 0, alignment: $0.alignment)
            },
            intrinsicNameWidth: layout.width(.name) ?? 0
        ) {
            nameCell
                .frame(maxWidth: .infinity, alignment: .leading)
            ForEach(trailingColumns) { column in
                trailingCell(column)
                    .opacity(isCovered(column.key, by: light) ? 0 : 1)
            }
        }
        .frame(height: rem(TranscriberFolderTreeRowMetrics.height.height))
        .overlay(alignment: .trailing) {
            if let light, hasTrailingCells {
                words(of: light)
                    .padding(.trailing, rem(TranscriberFolderTreeRowMetrics.trailingInset))
            }
        }
        .background(alignment: .leading) { guides }
        .overlay(alignment: .top) {
            if separatesAbove {
                TranscriberDivider(tone: .list)
                    .padding(.horizontal, rem(TranscriberPageGrid.listPlateInset
                        + TranscriberInlineTableMetrics.horizontalInset))
                    .allowsHitTesting(false)
            }
        }
        // The outline and the plate stand inside the row edges, so the last column stays inside them
        // at every width and no edge of the list cuts them. One ground holds both, so a row builds
        // one background layer instead of two.
        .background {
            ZStack {
                if let drop {
                    TranscriberDropOutline(mark: drop, radius: rem(TranscriberInlineTableMetrics.rowRadius))
                        .padding(.horizontal, rem(TranscriberPageGrid.listPlateInset))
                }
                TranscriberSelectionPlate(isSelected: isSelected, isHovering: isHovering || forceHover,
                                          radius: rem(TranscriberInlineTableMetrics.rowRadius))
                    .padding(.horizontal, rem(TranscriberPageGrid.listPlateInset))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(count: 2, perform: onOpen)
        // The chain of the shared list row: the hand, and no help over the row. A cut
        // name keeps its whole words as its own tooltip; a name shown whole gets none,
        // so no tooltip repeats the words the row already shows.
        .transcriberPointer()
        .simultaneousGesture(TapGesture().onEnded { onSelect() })
        .onHover { isHovering = $0 }
        .accessibilityElement(children: .contain)
    }

    /// A window too narrow for the date and time cell stands the words after the name.
    private var hasTrailingCells: Bool {
        layout.columns.contains { $0.key == .dateTime || $0.key == .length }
    }

    private func isCovered(_ column: FoldersColumn, by light: TranscriberDropLight?) -> Bool {
        light != nil && (column == .dateTime || column == .length)
    }

    private func words(of light: TranscriberDropLight) -> some View {
        Text(light.words)
            .font(TranscriberTheme.metadata().weight(.semibold))
            .foregroundStyle(light.takesDrop ? TranscriberTheme.accentText : TranscriberTheme.textTertiary)
            .transcriberCut(light.words)
            .fixedSize()
    }

    @ViewBuilder
    private var guides: some View {
        if content.depth > 0 {
            ZStack(alignment: .leading) {
                ForEach(0..<content.depth, id: \.self) { level in
                    TranscriberDivider(orientation: .vertical, tone: .list)
                        .offset(x: TranscriberFolderTreeRowMetrics.guideOffset(level: level))
                }
            }
            .frame(maxHeight: .infinity)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    @ViewBuilder
    private func trailingCell(_ column: TranscriberTableColumn<FoldersColumn>) -> some View {
        switch column.key {
        case .tasks:
            let width = layout.width(column.key) ?? 0
            TranscriberFolderTreeRowTasks(content: content, column: column.key, width: width,
                                          isSelected: isSelected, isHovering: isInteracting,
                                          zoom: TranscriberTheme.zoom.factor)
                .equatable()
                .layoutValue(key: TranscriberFolderTreeCellEmptyKey.self, value: content.openTasks == 0)
        case .people:
            // Held to the faces alone, so a row without people measures as empty.
            ZStack { people().fixedSize() }
        case .dateTime, .length:
            let width = layout.width(column.key) ?? 0
            TranscriberFolderTreeRowFigure(content: content, column: column.key, width: width,
                                           isSelected: isSelected, isHovering: isInteracting,
                                           zoom: TranscriberTheme.zoom.factor)
                .equatable()
                .layoutValue(key: TranscriberFolderTreeCellEmptyKey.self,
                             value: (column.key == .dateTime ? content.dateTime : content.length).isEmpty)
        case .name:
            EmptyView()
        }
    }

    private var nameCell: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            arrow
            glyph.frame(width: TranscriberFolderTreeRowMetrics.glyphSlot)
            if let editor {
                editor
            } else {
                HStack(spacing: TranscriberTheme.spacing8) {
                    TranscriberFolderTreeRowNameText(
                        content: content, column: .name, width: nil, isSelected: isSelected,
                        isHovering: isInteracting, zoom: TranscriberTheme.zoom.factor)
                        .equatable()
                    marks()
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(content.spoken)
                .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                .accessibilityAction(.default, onOpen)
            }
            if let light = drop?.light, !hasTrailingCells { words(of: light) }
            Spacer(minLength: 0)
        }
        .padding(.leading, CGFloat(content.depth) * TranscriberFolderTreeRowMetrics.indent)
        // The leading inset is three points narrower than the cell inset, so the arrow stands on
        // the edge the column heading and the search field take.
        .padding(.leading, rem(TranscriberInlineTableMetrics.cellInset) - TranscriberTheme.spacing3)
        .padding(.trailing, rem(TranscriberInlineTableMetrics.cellInset))
    }

    @ViewBuilder
    private var arrow: some View {
        if case .folder(let isOpen, _) = content.kind, content.hasContent {
            TranscriberTableDisclosure(isExpanded: isOpen, label: content.name, onToggle: onToggle)
        } else {
            Color.clear.frame(width: TranscriberTableDisclosure.width, height: 1)
        }
    }

    @ViewBuilder
    private var glyph: some View {
        switch content.kind {
        case .folder(_, let symbol):
            TranscriberIcon(symbol, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textPrimary)
                .accessibilityHidden(true)
        case .meeting(let listIcon):
            if case .status(let symbol, let tone, let label) = listIcon {
                TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphSmall,
                                      label: label.isEmpty ? nil : label)
                    .foregroundStyle(tone == .neutral ? TranscriberTheme.textLabel : tone.ink)
            } else {
                TranscriberIcon(.waveform, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
            }
        case .more:
            TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                .accessibilityHidden(true)
        }
    }
}

extension PerformanceCounters.Name {
    /// A row of the folder tree drew its unchanged content.
    static let folderTreeRowBodyRuns = PerformanceCounters.Name(rawValue: "folderTreeRowBodyRuns")
    /// A row of the folder tree described its layout shell.
    static let folderTreeRowShellRuns = PerformanceCounters.Name(rawValue: "folderTreeRowShellRuns")
}
