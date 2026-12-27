// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Cards View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Cards view of Meetings: a grid grouped by week and month, in which each card shows the start
// of a meeting's summary, its people and its open tasks.
import SwiftUI
import TranscriberCore

// MARK: - 1. METRICS
enum MeetingsCardsMetrics {
    /// The least a card takes, in unzoomed points, so two lines of summary hold a whole phrase.
    static let leastWidth: CGFloat = 240
    /// The card height in unzoomed points, so every row of cards lines up.
    static let cardHeight: CGFloat = 148
    /// The summary text size in unzoomed points, the callout step its fitting measurer needs.
    static let summaryTextSize: CGFloat = TranscriberStep.text13
    static let limit = 5
    /// A page without the room for a reading area holds two cards at most.
    static let narrowLimit = 2

    /// The side inset of the grid in screen points, the page bar's own inset.
    static var inset: CGFloat { TranscriberTheme.spacing20 }
    /// The gap between cards in screen points.
    static var gap: CGFloat { TranscriberTheme.spacing12 }

    static func columns(page: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> Int {
        let gap = TranscriberTheme.spacing12
        return TranscriberFluidLength.columns(
            width: page - 2 * inset, column: leastWidth, gap: gap / factor,
            limit: MeetingsDeskMetrics.isFolded(page: page, factor: factor) ? narrowLimit : limit, factor: factor)
    }

    /// The width of the summary text of one card, in screen points.
    static func summaryWidth(page: CGFloat, columns: Int) -> CGFloat {
        guard columns > 0 else { return 0 }
        let cardWidth = (page - 2 * inset - CGFloat(columns - 1) * gap) / CGFloat(columns)
        return max(cardWidth - 2 * TranscriberTheme.spacing12, 0)
    }
}

// MARK: - 2. GRID
struct MeetingsCardsGrid: View {
    let source: MeetingsReadingSource
    /// The width of the page in points on screen.
    let width: CGFloat

    @State private var appeared = MeetingsAppearedRows()

    var body: some View {
        let columns = MeetingsCardsMetrics.columns(page: width)
        let inset = MeetingsCardsMetrics.inset
        let gap = MeetingsCardsMetrics.gap
        let summaryWidth = MeetingsCardsMetrics.summaryWidth(page: width, columns: columns)
        ScrollViewReader { reader in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: gap) {
                    ForEach(source.groups) { group in
                        TranscriberListSectionHeader(title: group.title, style: .prominent, facts: group.facts)
                            // The heading's own side inset is taken off, so its words stand on the card edge.
                            .padding(.horizontal, -TranscriberTheme.spacing10)
                        // One line at a time, so only the lines in sight are built.
                        ForEach(lines(group, columns: columns), id: \.first?.id) { line in
                            HStack(alignment: .top, spacing: gap) {
                                ForEach(line) { row in
                                    MeetingsCard(row: row, source: source, textWidth: summaryWidth).id(row.id)
                                        .onAppear { appeared.note(row.id) }
                                        .onDisappear { appeared.leave(row.id) }
                                }
                                ForEach(line.count..<columns, id: \.self) { _ in
                                    Color.clear.frame(maxWidth: .infinity, maxHeight: 0)
                                }
                            }
                        }
                    }
                }
                .scrollTargetLayout()
                .padding(.horizontal, inset)
                .padding(.bottom, gap)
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
        .accessibilityLabel(MeetingsCopy.Shared.meetings)
    }

    private func lines(_ group: MeetingsReadingLayout.Group, columns: Int) -> [[FolderMeetingRow]] {
        stride(from: 0, to: group.rows.count, by: columns).map {
            Array(group.rows[$0..<min($0 + columns, group.rows.count)])
        }
    }
}

// MARK: - 3. CARD
struct MeetingsCard: View {
    let row: FolderMeetingRow
    let source: MeetingsReadingSource
    /// The width of the summary text, so whole sentences stop where two lines end.
    let textWidth: CGFloat
    @State private var isHovering = false

    var body: some View {
        let entry = source.entry(row.id)
        let _ = source.prefetch(source.aheadIDs(after: row.id))
        let marks = source.record(row.id).map { source.marks($0) } ?? []
        let foot = entry?.notes.footLabel
        let open = (entry?.notes.openCount ?? 0) > 0
        let parts = source.startAndLength(row)
        let summaryFont = AppFonts.font(size: TranscriberTheme.textSize(MeetingsCardsMetrics.summaryTextSize))
        let summary = entry?.cardText(textWidth: textWidth, font: summaryFont) ?? ""
        let links = source.links(row.id)
        let matches = source.matchCounts[row.id].flatMap { $0 > 0 ? TranscriberMatchCount.label($0) : nil }
        let spoken = ([row.title, parts.start, parts.length, matches].compactMap { $0 }
            + MeetingsReadingMarks.spoken(marks) + [source.folderName(row.folderID)] + [foot].compactMap { $0 })
            .joined(separator: ", ")
        TranscriberCard(inset: TranscriberTheme.spacing12, fill: fill, border: border) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Text([parts.start, matches].compactMap { $0 }.joined(separator: " · "))
                    Spacer(minLength: 0)
                    if let length = parts.length { Text(length).fixedSize() }
                }
                .font(TranscriberTheme.caption())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textTertiary)
                .lineLimit(1)
                Text(row.title)
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .lineLimit(1)
                    .truncationMode(.tail)
                Text(summary)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .lineLimit(2, reservesSpace: true)
                    // The summary takes the card's spare lines, so the foot stands at its foot.
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                HStack(spacing: TranscriberTheme.spacing6) {
                    if !links.isEmpty {
                        TranscriberAvatarStack(links: links, meetingID: row.id,
                                               faces: TranscriberBrowserMetrics.avatarLimit)
                    }
                    Spacer(minLength: 0)
                    MeetingsReadingMarks(marks: marks)
                    if let foot {
                        if open {
                            TranscriberBadge(text: foot, tabularDigits: true).fixedSize()
                        } else {
                            Text(foot)
                                .font(TranscriberTheme.metadata())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .fixedSize()
                        }
                    }
                }
                // Every foot keeps the height of a face, so cards with and without people line up.
                .frame(minHeight: rem(TranscriberBrowserMetrics.avatar))
            }
            // The card height minus its insets, so the summary flexes between title and foot.
            .frame(height: rem(MeetingsCardsMetrics.cardHeight) - 2 * TranscriberTheme.spacing12)
        }
        .frame(maxWidth: .infinity)
        .help("\(row.title)\n\(source.folderName(row.folderID))")
        .onHover { isHovering = $0 }
        .modifier(MeetingsReadingItem(row: row, source: source, spoken: spoken,
                                      cornerRadius: TranscriberTheme.cornerLarge))
        .modifier(MeetingsReadingFocus(row: row, source: source,
                                       cornerRadius: TranscriberTheme.cornerLarge))
    }

    private var isMarked: Bool { source.markedID == row.id }

    private var fill: Color {
        if isMarked { return TranscriberTheme.surfaceSelected }
        return isHovering ? TranscriberTheme.backgroundHover : TranscriberTheme.backgroundRaised
    }

    private var border: Color {
        isMarked ? TranscriberTheme.borderStrong : TranscriberTheme.listHairline
    }
}
