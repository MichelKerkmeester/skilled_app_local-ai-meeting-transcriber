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
    let open: (Int64) -> Void
    let drag: FolderDragSession
    let menuClosed: () -> Void

    /// The start with its day and the length, such as "Today 9:53 · 25m".
    func startAndLength(_ row: FolderMeetingRow) -> (start: String, length: String?) {
        let start = MeetingBrowserLogic.parseDate(row.startTime).map { start -> String in
            let day = Calendar.current.isDate(start, inSameDayAs: now)
                ? "Today" : TranscriberDateFormatting.listDate(start)
            return "\(day) \(start.formatted(date: .omitted, time: .shortened))"
        } ?? "No date"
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
                                        onSelect: { source.select(row.id) }, onClose: source.menuClosed)
            .folderDragSource(.meeting(row.id, from: row.folderID), title: row.title, session: source.drag)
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
                TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityLabel(label)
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

    static func listWidth(page: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> CGFloat {
        isFolded(page: page, factor: factor)
            ? page : TranscriberFluidLength.sidePanel.points(width: page, factor: factor)
    }

    static func isFolded(page: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> Bool {
        page / factor < foldsBelow
    }
}

// MARK: - 3. LIST
struct MeetingsDeskList: View {
    let source: MeetingsReadingSource

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(source.groups) { group in
                        TranscriberListSectionHeader(title: group.title, facts: group.facts)
                            // The heading's own insets would stand its words two points past the
                            // row words, so they come off on both sides.
                            .padding(.horizontal, -TranscriberTheme.spacing2)
                        ForEach(group.rows) { row in
                            MeetingsDeskRow(row: row, source: source).id(row.id)
                        }
                    }
                }
                .padding(.horizontal, rem(TranscriberPageGrid.sideListInset))
                .padding(.bottom, TranscriberTheme.spacing8)
                .keepsPlaceThroughZoom()
            }
            .scrollBounceBehavior(.basedOnSize)
            .focusSection()
            .onChange(of: source.markedID, initial: true) { _, id in
                guard let id else { return }
                Task { @MainActor in TranscriberMotion.perform { reader.scrollTo(id) } }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Meetings")
    }
}

/// One meeting of the Desk list: the title over start and length, and its open tasks at the end.
struct MeetingsDeskRow: View {
    let row: FolderMeetingRow
    let source: MeetingsReadingSource
    @State private var isHovering = false

    var body: some View {
        let entry = source.entry(row.id)
        let _ = source.prefetch(source.aheadIDs(after: row.id))
        let marks = source.record(row.id).map { source.marks($0) } ?? []
        let open = entry?.notes.openCount ?? 0
        let parts = source.startAndLength(row)
        let line = MeetingsListLogic.rowSubtitle(
            folder: [parts.start, parts.length].compactMap { $0 }.joined(separator: " · "),
            matchCount: source.matchCounts[row.id])
        let spoken = ([row.title, line] + MeetingsReadingMarks.spoken(marks) + (open > 0 ? ["\(open) open"] : []))
            .joined(separator: ", ")
        HStack(spacing: TranscriberTheme.spacing8) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(row.title)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text(line)
                    .font(TranscriberTheme.metadata())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            MeetingsReadingMarks(marks: marks)
            if open > 0 {
                TranscriberBadge(text: "\(open) open", tabularDigits: true).fixedSize()
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing8)
        .frame(minHeight: rem(TranscriberRowHeight.twoLine.height))
        .background(plate, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .help("\(row.title)\n\(source.folderName(row.folderID))")
        .onHover { isHovering = $0 }
        .modifier(MeetingsReadingItem(row: row, source: source, spoken: spoken,
                                      cornerRadius: TranscriberTheme.cornerMedium))
    }

    private var plate: Color {
        if source.markedID == row.id { return TranscriberTheme.surfaceSelected }
        return isHovering ? TranscriberTheme.backgroundHover : Color.clear
    }
}
