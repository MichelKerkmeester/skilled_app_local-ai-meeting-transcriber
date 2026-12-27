// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Desk View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Desk view of Meetings: a list grouped by day, week and month, with the chosen meeting read
// beside it. It draws what the page hands it and keeps no selection of its own.
import SwiftUI
import TranscriberCore

// MARK: - 1. PAGE INPUTS
/// What Desk and Cards read from the page. The closures read live app state when a part is drawn.
struct MeetingsReadingSource {
    let groups: [MeetingsReadingLayout.Group]
    let now: Date
    /// The meeting that wears the plate and that the view scrolls to.
    let markedID: Int64?
    let matchCounts: [Int64: Int]
    /// The ready entry, with its notes read. Nil while its batch is still reading.
    let entry: (Int64) -> MeetingsReadingMemory.Entry?
    /// The record the page already holds, for the marks a row shows at once.
    let record: (Int64) -> MeetingRecord?
    /// Queues the meetings after the one in sight, so their counts land before they scroll in.
    let prefetch: ([Int64]) -> Void
    let links: (Int64) -> [TranscriberPersonLink]
    /// The state, device and saved recording marks of a meeting.
    let marks: (MeetingRecord) -> [TranscriberListAccessory]
    let folderName: (Int64?) -> String
    let menuSections: (Int64) -> [TranscriberActionSection]
    let select: (Int64) -> Void
    /// Marks the row a menu acts on. A folded page opens a meeting on a click, so a menu
    /// mark never opens one.
    let mark: (Int64) -> Void
    let open: (Int64) -> Void
    let drag: FolderDragSession
    let menuClosed: () -> Void

    /// The start with its day and the length, such as "Today 9:53 · 25m".
    func startAndLength(_ row: FolderMeetingRow) -> (start: String, length: String?) {
        let start = MeetingBrowserLogic.parseDate(row.startTime).map { start -> String in
            let day = Calendar.current.isDate(start, inSameDayAs: now)
                ? MeetingsCopy.Shared.today : TranscriberDateFormatting.listDate(start)
            return "\(day) \(start.formatted(date: .omitted, time: .shortened))"
        } ?? MeetingsCopy.Shared.noDate
        return (start, MeetingsReadingLayout.lengthLabel(row.durationSeconds))
    }

    /// The start of a Desk row with its day and the length, such as "13.11.2026 16:45 · 25m".
    /// The day and the clock stand in one value under the title, so the row says when the
    /// meeting was without opening it.
    func rowStartAndLength(_ row: FolderMeetingRow) -> (start: String, length: String?) {
        let start = MeetingBrowserLogic.parseDate(row.startTime)
            .map { TranscriberDateFormatting.listDateTime($0) } ?? MeetingsCopy.Shared.noDate
        return (start, MeetingsReadingLayout.lengthLabel(row.durationSeconds))
    }

    /// The meetings after the one named, in the order the views draw them.
    func aheadIDs(after id: Int64, count: Int = MeetingsReadingMemory.lookaheadCount) -> [Int64] {
        let ordered = groups.flatMap { $0.rows.map(\.id) }
        guard let index = ordered.firstIndex(of: id) else { return [] }
        return Array(ordered[(index + 1)...].prefix(count))
    }
}

/// The click, menu, drag and VoiceOver behaviour a Desk row and a card share.
struct MeetingsReadingItem: ViewModifier {
    let row: FolderMeetingRow
    let source: MeetingsReadingSource
    let spoken: String
    let cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .contentShape(Rectangle())
            .onTapGesture(count: 2) { source.open(row.id) }
            .simultaneousGesture(TapGesture().onEnded { source.select(row.id) })
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(spoken)
            .accessibilityAddTraits(source.markedID == row.id ? [.isButton, .isSelected] : .isButton)
            .accessibilityAction(.default) { source.open(row.id) }
            .transcriberItemContextMenu(itemID: "meeting-\(row.id)", title: row.title,
                                        lazySections: { source.menuSections(row.id) },
                                        cornerRadius: cornerRadius,
                                        onSelect: { source.mark(row.id) }, onClose: source.menuClosed)
            .folderDragSource(.meeting(row.id, from: row.folderID), title: row.title, session: source.drag)
    }
}

/// The keyboard stop of a Desk row and a card. It lands on the row itself, so Tab reaches
/// every row with full keyboard navigation on, the ring stands inside it, and a focused
/// row selects its meeting. Hosts stand this modifier outside the equatable Desk shell, so
/// the shell compares only what a row draws and a kept row builds no focus tree again.
struct MeetingsReadingFocus: ViewModifier {
    let row: FolderMeetingRow
    let source: MeetingsReadingSource
    let cornerRadius: CGFloat
    @FocusState private var rowFocused: Bool

    func body(content: Content) -> some View {
        content
            .transcriberRowActivation(isSelected: source.markedID == row.id,
                                      action: { source.open(row.id) })
            .focused($rowFocused)
            .transcriberFocusRing(RoundedRectangle(cornerRadius: cornerRadius),
                                  isFocused: rowFocused, placement: .inside)
            .onChange(of: rowFocused) { _, focused in
                if focused { source.select(row.id) }
            }
    }
}

/// The marks of a meeting at the end of its row or card, without the time and length columns.
struct MeetingsReadingMarks: View {
    let marks: [TranscriberListAccessory]

    var body: some View {
        ForEach(marks, id: \.self) { mark in
            switch mark {
            case .tag(let text, let tone): TranscriberBadge(text: text, tone: tone).fixedSize()
            case .symbol(let symbol, let label):
                TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphSmall, label: label)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .help(label)
            default: EmptyView()
            }
        }
    }

    static func spoken(_ marks: [TranscriberListAccessory]) -> [String] {
        marks.compactMap {
            switch $0 {
            case .tag(let text, _): return text
            case .symbol(_, let label): return label
            default: return nil
            }
        }
    }
}

// MARK: - 2. METRICS
enum MeetingsDeskMetrics {
    /// Under this page width, in unzoomed points, the reading area folds away.
    static let foldsBelow: CGFloat = TranscriberPageGrid.narrowBreakpoint
    /// The least and the most width the Desk list takes when its edge is pulled, in unzoomed
    /// points. Its standard is the side panel share of the page.
    static let listMinimum: CGFloat = 240
    static let listMaximum: CGFloat = 560
    /// The least and the most width the preview beside the Timeline rows and the Folders list
    /// takes when its edge is pulled, in unzoomed points. Its standard is the side panel share.
    static let previewMinimum: CGFloat = 240
    static let previewMaximum: CGFloat = 560

    /// The least width the main part beside a pulled edge keeps, in points as drawn.
    static func mainLeastWidth(factor: CGFloat) -> CGFloat {
        TranscriberMetrics(factor: factor).rem(TranscriberPageGrid.mainListMinimum)
    }

    static func listWidth(page: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor,
                          chosenWidth: CGFloat? = nil) -> CGFloat {
        if isFolded(page: page, factor: factor) { return page }
        let standard = TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
        guard let chosenWidth, factor > 0 else { return standard }
        let drawn = (TranscriberPanelWidthLogic.resolved(
            stored: chosenWidth, standard: standard / factor,
            minimum: listMinimum, maximum: listMaximum) * factor).rounded()
        return fitted(drawn, page: page, mainLeast: mainLeastWidth(factor: factor))
    }

    /// The drawn width of the preview beside the Timeline rows or the Folders list. A chosen
    /// width stands above the side panel share inside its limits and gives way where the main
    /// part beside it would fall under `mainLeast`, so the chosen width waits for a wider page.
    static func previewWidth(page: CGFloat, factor: CGFloat, chosenWidth: CGFloat?,
                             mainLeast: CGFloat) -> CGFloat {
        let standard = TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
        guard let chosenWidth, factor > 0 else { return standard }
        let drawn = (TranscriberPanelWidthLogic.resolved(
            stored: chosenWidth, standard: standard / factor,
            minimum: previewMinimum, maximum: previewMaximum) * factor).rounded()
        return fitted(drawn, page: page, mainLeast: mainLeast)
    }

    /// The most width a pull of the Desk list edge reaches in points as drawn, so the reading
    /// area beside it keeps its least width while the edge moves.
    static func listPullMaximum(page: CGFloat, factor: CGFloat) -> CGFloat {
        pullMaximum(page: page, factor: factor, least: listMinimum, most: listMaximum,
                    mainLeast: mainLeastWidth(factor: factor))
    }

    /// The most width a pull of the preview edge reaches in points as drawn, so the main part
    /// beside it keeps `mainLeast` while the edge moves.
    static func previewPullMaximum(page: CGFloat, factor: CGFloat, mainLeast: CGFloat) -> CGFloat {
        pullMaximum(page: page, factor: factor, least: previewMinimum, most: previewMaximum,
                    mainLeast: mainLeast)
    }

    private static func pullMaximum(page: CGFloat, factor: CGFloat, least: CGFloat, most: CGFloat,
                                    mainLeast: CGFloat) -> CGFloat {
        let metrics = TranscriberMetrics(factor: factor)
        return max(metrics.rem(least),
                   min(metrics.rem(most), fitted(metrics.rem(most), page: page, mainLeast: mainLeast)))
    }

    /// A drawn panel width held so the main part beside it keeps `mainLeast` and the hairline
    /// between them.
    private static func fitted(_ drawn: CGFloat, page: CGFloat, mainLeast: CGFloat) -> CGFloat {
        min(drawn, max(0, page - TranscriberTheme.hairline - mainLeast))
    }

    static func isFolded(page: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> Bool {
        page / factor < foldsBelow
    }
}

// MARK: - 3. LIST
struct MeetingsDeskList: View {
    let source: MeetingsReadingSource
    @State private var appeared = MeetingsAppearedRows()

    var body: some View {
        let _ = PerformanceCounters.count(.meetingsListDrawing)
        ScrollViewReader { reader in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(source.groups) { group in
                        TranscriberListSectionHeader(title: group.title, facts: group.facts)
                            // The heading's own insets would stand its words two points past the
                            // row words, so they come off on both sides.
                            .padding(.horizontal, -TranscriberTheme.spacing2)
                        ForEach(group.rows) { row in
                            deskRow(row, source: source).equatable().id(row.id)
                                .modifier(MeetingsReadingFocus(row: row, source: source,
                                                               cornerRadius: TranscriberTheme.cornerMedium))
                                .onAppear { appeared.note(row.id) }
                                .onDisappear { appeared.leave(row.id) }
                        }
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, rem(TranscriberPageGrid.sideListInset))
                .padding(.bottom, TranscriberTheme.spacing8)
                .keepsPlaceThroughZoom()
            }
            .scrollBounceBehavior(.basedOnSize)
            .focusSection()
            .task(id: source.markedID) {
                guard let id = source.markedID,
                      source.groups.contains(where: { $0.rows.contains { $0.id == id } }) else { return }
                await appeared.bring(id) { TranscriberMotion.perform { reader.scrollTo(id) } }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Meetings")
    }

    /// One row as the shell compares it: the words, marks and counts the row draws, read from
    /// the source while the list describes its rows, so a kept row draws nothing again.
    private func deskRow(_ row: FolderMeetingRow, source: MeetingsReadingSource) -> EquatableDeskRowView {
        let entry = source.entry(row.id)
        let marks = source.record(row.id).map { source.marks($0) } ?? []
        let open = entry?.notes.openCount ?? 0
        let parts = source.rowStartAndLength(row)
        let line = MeetingsListLogic.rowSubtitle(
            folder: [parts.start, parts.length].compactMap { $0 }.joined(separator: " · "),
            matchCount: source.matchCounts[row.id])
        let spoken = ([row.title, line] + MeetingsReadingMarks.spoken(marks)
            + (open > 0 ? ["\(open) open"] : [])).joined(separator: ", ")
        return EquatableDeskRowView(
            row: row, source: source, isMarked: source.markedID == row.id, line: line, marks: marks,
            open: open, folderName: source.folderName(row.folderID), spoken: spoken,
            zoomScale: TranscriberTheme.zoom.scale)
    }
}

/// The rows a lazy meetings list draws now, kept by hand so a row that comes or goes never
/// redraws the list.
@MainActor
final class MeetingsAppearedRows {
    private var ids: Set<Int64> = []

    func note(_ id: Int64) { ids.insert(id) }
    func leave(_ id: Int64) { ids.remove(id) }

    /// One instant scroll lands at the edge of the rows a lazy list has drawn. A chosen row far
    /// away is reached by scrolling again while the list draws the next stretch, until the row
    /// itself stands there. A newer choice cancels this one, so the two never pull at the list.
    func bring(_ id: Int64, scroll: () -> Void) async {
        for _ in 0..<200 {
            scroll()
            if ids.contains(id) {
                scroll()
                return
            }
            do { try await Task.sleep(for: .milliseconds(16)) } catch { return }
        }
    }
}


