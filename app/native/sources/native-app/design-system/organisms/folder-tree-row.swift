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
    static let height = TranscriberRowHeight.menu
    /// The room of the glyph beside the arrow, so names of folders and meetings share one x.
    static var glyphSlot: CGFloat { rem(TranscriberStep.glyph16) }
    /// The step one level adds.
    static var indent: CGFloat { TranscriberTheme.spacing24 }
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
    var date = ""
    var time = ""
    var length = ""
    var openTasks = 0
    var spoken: String
}

struct TranscriberFolderTreeRow<Marks: View, People: View, Editor: View>: View {
    let content: TranscriberFolderTreeRowContent
    let layout: TranscriberTableColumnLayout<FoldersColumn>
    let isSelected: Bool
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

    var body: some View {
        let _ = PerformanceCounters.count(.folderTreeRowBodyRuns)
        let light = drop?.light
        HStack(spacing: rem(TranscriberInlineTableMetrics.columnGap)) {
            ForEach(layout.columns) { column in
                // A frame around nothing takes no room, so an empty cell stands on a clear ground
                // and its column keeps its place.
                Color.clear
                    .frame(width: layout.width(column.key))
                    // The words of a drop take the cells of the date, the time and the length.
                    .overlay(alignment: column.alignment) { cell(column.key).opacity(isCovered(column.key, by: light) ? 0 : 1) }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, rem(TranscriberInlineTableMetrics.horizontalInset))
        .frame(height: rem(TranscriberFolderTreeRowMetrics.height.height))
        .overlay(alignment: .trailing) {
            if let light, hasTrailingCells {
                words(of: light)
                    .padding(.trailing, rem(TranscriberInlineTableMetrics.horizontalInset
                        + TranscriberInlineTableMetrics.cellInset))
            }
        }
        .background(alignment: .leading) { guides }
        // The outline and the plate stand inside the row edges, so the last column stays inside them
        // at every width and no edge of the list cuts them.
        .background {
            if let drop {
                TranscriberDropOutline(mark: drop, radius: rem(TranscriberInlineTableMetrics.rowRadius))
                    .padding(.horizontal, rem(TranscriberPageGrid.listPlateInset))
            }
        }
        .background(TranscriberSelectionPlate(isSelected: isSelected, isHovering: isHovering,
                                              radius: rem(TranscriberInlineTableMetrics.rowRadius))
            .padding(.horizontal, rem(TranscriberPageGrid.listPlateInset)))
        .contentShape(Rectangle())
        .onTapGesture(count: 2, perform: onOpen)
        .simultaneousGesture(TapGesture().onEnded { onSelect() })
        .onHover { isHovering = $0 }
        .help(content.name)
        .accessibilityElement(children: .contain)
    }

    /// A window too narrow for the date cells stands the words after the name.
    private var hasTrailingCells: Bool {
        layout.columns.contains { $0.key == .date || $0.key == .time || $0.key == .length }
    }

    private func isCovered(_ column: FoldersColumn, by light: TranscriberDropLight?) -> Bool {
        light != nil && (column == .date || column == .time || column == .length)
    }

    private func words(of light: TranscriberDropLight) -> some View {
        Text(light.words)
            .font(TranscriberTheme.metadata().weight(.semibold))
            .foregroundStyle(light.takesDrop ? TranscriberTheme.accentText : TranscriberTheme.textSecondary)
            .lineLimit(1)
            .fixedSize()
    }

    private var guides: some View {
        ZStack(alignment: .leading) {
            ForEach(0..<content.depth, id: \.self) { level in
                Rectangle()
                    .fill(TranscriberTheme.listHairline)
                    .frame(width: TranscriberTheme.hairline)
                    .offset(x: TranscriberFolderTreeRowMetrics.guideOffset(level: level))
            }
        }
        .frame(maxHeight: .infinity)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private func cell(_ column: FoldersColumn) -> some View {
        switch column {
        case .name: nameCell
        case .tasks:
            Group {
                if content.openTasks > 0 {
                    TranscriberBadge(text: "\(content.openTasks) open", tabularDigits: true).fixedSize()
                }
            }
            .accessibilityHidden(true)
        case .people:
            people().fixedSize()
        case .date: figure(content.date)
        case .time: figure(content.time)
        case .length: figure(content.length)
        }
    }

    private func figure(_ text: String) -> some View {
        Text(text)
            .font(TranscriberTheme.metadata())
            .monospacedDigit()
            .foregroundStyle(isSelected ? TranscriberTheme.textSecondary : TranscriberTheme.textTertiary)
            .lineLimit(1)
            .fixedSize()
            .accessibilityHidden(true)
    }

    private var nameCell: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            arrow
            glyph.frame(width: TranscriberFolderTreeRowMetrics.glyphSlot)
            if let editor {
                editor
            } else {
                nameWords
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
        if case .folder(let isOpen, _) = content.kind {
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
            TranscriberIcon(.caretDown, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
        }
    }

    private var nameWords: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            // One type role for a folder, a meeting and the older row, so a name reads at the
            // same step whatever stands above or below it.
            Text(content.name)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(content.kind == .more ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                .lineLimit(1)
                .truncationMode(.tail)
            if let count = content.count {
                Text("\(count)")
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .fixedSize()
            }
            marks()
        }
    }
}

extension PerformanceCounters.Name {
    /// A row of the folder tree drew its body.
    static let folderTreeRowBodyRuns = PerformanceCounters.Name(rawValue: "folderTreeRowBodyRuns")
}
