// ───────────────────────────────────────────────────────────────
// MODULE: Notes Drawn Blocks
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import TranscriberCore

// MARK: - 1. DRAWN BLOCK CACHE
/// Keeps the lines of the drawn blocks of one note, and the rows of its nested lists. Both are asked for
/// on every width step, and a block is read again only when its stored source changed.
@MainActor
final class NotesDrawnBlockCache {
    private struct Entry {
        let source: String
        let kind: NotesBlockKind
        let trailingTerminator: String
        let lines: String
        let items: [NotesNestedList.Item]?
    }

    private var entries: [UUID: Entry] = [:]

    func content(of block: NotesBlock, counterScope: String) -> (lines: String, items: [NotesNestedList.Item]?) {
        if let known = entries[block.id], known.source == block.source, known.kind == block.kind,
           known.trailingTerminator == block.trailingTerminator {
            return (known.lines, known.items)
        }
        let lines = block.sourceLines
        var items: [NotesNestedList.Item]?
        if block.kind == .opaque(.nestedList) {
            PerformanceCounters.count(.notesDrawnNestedListParses, scope: counterScope)
            items = NotesNestedList.items(in: lines)
        }
        entries[block.id] = Entry(source: block.source, kind: block.kind, trailingTerminator: block.trailingTerminator,
                                  lines: lines, items: items)
        return (lines, items)
    }

    /// Forgets the blocks that left the note.
    func keep(blocksOf document: NotesBlockDocument) {
        guard !entries.isEmpty else { return }
        let ids = Set(document.blocks.map(\.id))
        guard entries.keys.contains(where: { !ids.contains($0) }) else { return }
        entries = entries.filter { ids.contains($0.key) }
    }
}

// MARK: - 2. DRAWN BLOCK VIEW
/// Everything a nested row draws besides the parsed item. The date label and owner name are
/// resolved before the shell is compared. Chip placement is the only width derived value.
struct NotesDrawnNestedRow: Equatable {
    let item: NotesNestedList.Item
    let ownerDisplayName: String?
    let dueLabel: String?
    let chipsBelow: Bool
}

/// Everything one drawn block draws. Its place, its width and the sideways scroll of a table stay
/// outside, so a width step finds an equal value and only lays the drawing out again.
struct NotesDrawnBlockInput: Equatable {
    let blockID: UUID
    let kind: NotesBlockKind
    let sourceLines: String
    /// The rows of a nested list, nil for every other block.
    let nestedRows: [NotesDrawnNestedRow]?
    let zoomFactor: CGFloat
    let textStepFactor: CGFloat
    let colorScheme: ColorScheme
    let increasesContrast: Bool
    let tasksHaveTime: Bool
    let playsTimes: Bool
    let chippedPlaceholders: Bool
}

/// A drawn block at its own depth. A list indented under an item draws with the rows of the note, so
/// a nested task has the square tick and the chips of every other task. It is only read here, and the
/// caret shows its source. It stands still while the editor only moves it or changes its width. The
/// action stays out of the comparison, because it asks for nothing the drawing shows.
struct NotesDrawnBlockView: View, Equatable {
    let input: NotesDrawnBlockInput
    let counterScope: String
    let onNaturalWidth: (CGFloat) -> Void

    static func == (left: Self, right: Self) -> Bool {
        left.input == right.input
    }

    var body: some View {
        let _ = PerformanceCounters.count(.notesDrawnBlockRuns, scope: counterScope)
        let _ = PerformanceCounters.count(.notesDrawnBlockRuns, scope: input.blockID.uuidString)
        if input.kind == .opaque(.table), let table {
            NotesDrawnTableFollower(table: table, inlineContent: placeholders, counterScope: counterScope,
                                    onNaturalWidth: onNaturalWidth)
                .font(TranscriberTheme.reading())
                .foregroundStyle(TranscriberTheme.textRow)
                .chatTheme(TranscriberTheme.metrics.chatElements)
        } else if let rows = input.nestedRows {
            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    nestedRow(row)
                }
            }
        } else {
            let isIndented = input.sourceLines.first == " " || input.sourceLines.first == "\t"
            // Markdown the editor does not edit in place, drawn as the rest of the app draws it.
            TranscriberMarkdownResponse(input.sourceLines, inlineContent: placeholders)
                .font(TranscriberTheme.reading())
                .foregroundStyle(wordInk)
                .chatTheme(noteElements)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, isIndented ? rem(NotesEditorMetrics.taskTextInset) : 0)
        }
    }

    /// The table a drawn table block holds, parsed from its source as the shared renderer parses it.
    private var table: TranscriberMarkdownTable? {
        for located in TranscriberMarkdownLayout.cachedBlocks(input.sourceLines) {
            if case .table(let table) = located.block { return table }
        }
        return nil
    }

    /// In a layout document the fixed words take the secondary ink, as the lines around them do.
    private var wordInk: Color {
        input.chippedPlaceholders ? TranscriberTheme.textTertiary : TranscriberTheme.textRow
    }

    /// The deeper headings of a note stand no larger than the headings above them and take the ink
    /// of the words, so they never read as the heading of a bigger section or as text to skip.
    private var noteElements: TranscriberChatTheme {
        var theme = TranscriberTheme.metrics.chatElements
        theme.headingFont = { _ in TranscriberTheme.font(size: NotesEditorMetrics.minorHeadingSize, weight: .semibold) }
        theme.headingIsSecondary = { _ in false }
        return theme
    }

    /// In a template layout a drawn block shows its placeholders as chips. Notes draw as they are.
    private var placeholders: ((String) -> AttributedString)? {
        guard input.chippedPlaceholders else { return nil }
        return { TemplateLayoutText.chipped(MeetingNotesView.inline($0)) }
    }

    /// A nested numbered line reads as large as every other line of the note, a nested task as
    /// large as a task.
    static func nestedTextSize(isTask: Bool) -> CGFloat {
        isTask ? NotesEditorMetrics.taskTextSize : NotesEditorMetrics.bodySize
    }

    @ViewBuilder
    private func nestedRow(_ row: NotesDrawnNestedRow) -> some View {
        let item = row.item
        let column = NotesListSign.column
        let indent = CGFloat(item.depth) * column
        let words = Text(placeholders?(item.text) ?? MeetingNotesView.inline(item.text))
            .lineSpacing(rem(NotesEditorMetrics.bodyLineSpacing))
        switch item.mark {
        case .bullet:
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                NotesListSign(mark: .bullet)
                words
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .font(TranscriberTheme.reading())
            .padding(.leading, indent)
            .padding(.vertical, rem(NotesEditorMetrics.listGap) / 2)
        case .number, .task:
            let task: NotesTaskMetadata? = if case .task(let metadata) = item.mark { metadata } else { nil }
            let isDone = task?.isChecked == true
            let chips = task.map { metadata in
                TranscriberTaskChips(owner: row.ownerDisplayName,
                                     due: row.dueLabel,
                                     timestamp: metadata.timestamp?.display, isDone: metadata.isChecked,
                                     reservesTime: input.tasksHaveTime,
                                     playsTimes: input.playsTimes)
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                HStack(spacing: 0) {
                    if case .number(let value) = item.mark {
                        NotesListSign(mark: .number(value))
                    } else {
                        NotesTickFace(isOn: isDone)
                            .frame(width: column, alignment: .leading)
                    }
                    words
                        .font(TranscriberTheme.font(size: Self.nestedTextSize(isTask: task != nil)))
                        .strikethrough(isDone, color: TranscriberTheme.textTertiary)
                        .foregroundStyle(isDone ? TranscriberTheme.textTertiary : TranscriberTheme.textRow)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if let chips, !row.chipsBelow {
                        chips.padding(.leading, TranscriberTheme.spacing12).layoutPriority(1)
                    }
                }
                if let chips, row.chipsBelow { chips.padding(.leading, column) }
            }
            .padding(.leading, indent)
            .padding(.vertical, TranscriberTheme.spacing6)
            .frame(minHeight: rem(NotesEditorMetrics.taskRowHeight))
            .overlay(alignment: .bottom) { NotesDrawnListRule() }
        }
    }
}

private struct NotesDrawnListRule: View {
    var body: some View {
        Rectangle()
            .fill(TranscriberTheme.listHairline)
            .frame(height: TranscriberTheme.hairline)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

// MARK: - 3. DRAWN TABLE
/// Width and sideways offset are environment inputs below the equatable shell. A change reaches
/// this small follower even while the shell that holds the parsed table stands still.
private struct NotesDrawnTableWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

private struct NotesDrawnTableOffsetKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    var notesDrawnTableWidth: CGFloat {
        get { self[NotesDrawnTableWidthKey.self] }
        set { self[NotesDrawnTableWidthKey.self] = newValue }
    }

    var notesDrawnTableOffset: CGFloat {
        get { self[NotesDrawnTableOffsetKey.self] }
        set { self[NotesDrawnTableOffsetKey.self] = newValue }
    }
}

private struct NotesDrawnTableFollower: View {
    let table: TranscriberMarkdownTable
    let inlineContent: ((String) -> AttributedString)?
    let counterScope: String
    let onNaturalWidth: (CGFloat) -> Void
    @Environment(\.notesDrawnTableWidth) private var width
    @Environment(\.notesDrawnTableOffset) private var offset

    var body: some View {
        NotesDrawnTableBlock(table: table, width: width, offset: offset,
                             inlineContent: inlineContent, counterScope: counterScope,
                             onNaturalWidth: onNaturalWidth)
    }
}

/// A drawn table keeps its readable columns and scrolls sideways under the wheel. The block stays
/// out of hit testing, so the caret, selection and handle keep working over it.
private struct NotesDrawnTableBlock: View {
    let table: TranscriberMarkdownTable
    let width: CGFloat
    let offset: CGFloat
    let inlineContent: ((String) -> AttributedString)?
    let counterScope: String
    let onNaturalWidth: (CGFloat) -> Void
    @State private var naturalWidth: CGFloat = 0
    @Environment(\.chatTheme) private var theme

    var body: some View {
        ViewThatFits(in: .horizontal) {
            box
                .fixedSize(horizontal: true, vertical: false)
            box
                .fixedSize(horizontal: true, vertical: false)
                .offset(x: -offset)
                .frame(width: width, alignment: .leading)
                .clipped()
                .overlay(alignment: .leading) {
                    if TranscriberTabStripLogic.showsLeading(contentMinX: -offset) {
                        NotesTableEdgeFade(isLeading: true)
                    }
                }
                .overlay(alignment: .trailing) {
                    if TranscriberTabStripLogic.showsTrailing(contentMaxX: naturalWidth - offset,
                                                             viewportWidth: width) {
                        NotesTableEdgeFade(isLeading: false)
                    }
                }
        }
        .padding(.vertical, TranscriberTheme.spacing4)
    }

    private var box: some View {
        NotesStillTable(table: table, inlineContent: inlineContent, counterScope: counterScope)
            .equatable()
            .lineSpacing(4)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { measured in
                guard abs(measured - naturalWidth) > 0.5 else { return }
                naturalWidth = measured
                onNaturalWidth(measured)
            }
            .background(theme.surface, in: RoundedRectangle(cornerRadius: theme.metric(NotesEditorMetrics.drawnTableCorner)))
            .clipShape(RoundedRectangle(cornerRadius: theme.metric(NotesEditorMetrics.drawnTableCorner)))
            .overlay {
                RoundedRectangle(cornerRadius: theme.metric(NotesEditorMetrics.drawnTableCorner))
                    .strokeBorder(theme.border, lineWidth: TranscriberTheme.strokeHairlineHalf)
                    .allowsHitTesting(false)
            }
    }
}

private struct NotesTableEdgeFade: View {
    let isLeading: Bool

    var body: some View {
        LinearGradient(colors: [TranscriberTheme.backgroundBase,
                                TranscriberTheme.backgroundBase.opacity(0)],
                       startPoint: isLeading ? .leading : .trailing,
                       endPoint: isLeading ? .trailing : .leading)
            .frame(width: rem(TranscriberTabStripLogic.fadeLength))
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// The shared table, still while its width and its sideways scroll change around it. A new source or
/// another way to draw its placeholders makes the whole block new, which brings both along.
private struct NotesStillTable: View, Equatable {
    let table: TranscriberMarkdownTable
    let inlineContent: ((String) -> AttributedString)?
    let counterScope: String

    static func == (left: Self, right: Self) -> Bool {
        left.table == right.table && (left.inlineContent == nil) == (right.inlineContent == nil)
    }

    var body: some View {
        let _ = PerformanceCounters.count(.notesDrawnTableContentRuns, scope: counterScope)
        TranscriberMarkdownTableContent(table, inlineContent: inlineContent, prefersNaturalWidth: true)
    }
}

// MARK: - 4. COUNTERS
extension PerformanceCounters.Name {
    static let notesDrawnBlockRuns = PerformanceCounters.Name(rawValue: "notesDrawnBlockRuns")
    /// The shared table inside a drawn block described its cells again.
    static let notesDrawnTableContentRuns = PerformanceCounters.Name(rawValue: "notesDrawnTableContentRuns")
    static let notesDrawnNestedListParses = PerformanceCounters.Name(rawValue: "notesDrawnNestedListParses")
}
