// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Row Shell
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The Desk row of the meetings list as the page describes it, wrapped in a shell that compares
// what the row draws, so a key that moves the highlight rebuilds only the rows that change.
import AppKit
import SwiftUI
import TranscriberCore

/// One meeting row of the Desk list, compared on every value it draws. The page runs its whole
/// body when the highlight moves, and without this shell every visible row would draw again,
/// though only the row that lost the highlight and the row that gained it change. While the
/// compared values hold, .equatable() keeps the older drawing and the row's body does not run.
/// The zoom scale stands in the comparison, so a zoom step redraws every row at the new
/// geometry and no row keeps stale words. The actions stay out of the comparison: they read
/// live through the source the shell holds, and a kept row acts on the same meeting and place.
struct EquatableDeskRowView: View, Equatable {
    let row: FolderMeetingRow
    let source: MeetingsReadingSource
    let isMarked: Bool
    let line: String
    let marks: [TranscriberListAccessory]
    let open: Int
    let folderName: String
    let spoken: String
    let zoomScale: CGFloat
    @State private var isHovering = false

    static func == (left: Self, right: Self) -> Bool {
        left.row == right.row
            && left.isMarked == right.isMarked
            && left.line == right.line
            && left.marks == right.marks
            && left.open == right.open
            && left.folderName == right.folderName
            && left.spoken == right.spoken
            && left.zoomScale == right.zoomScale
    }

    var body: some View {
        let _ = PerformanceCounters.count(.meetingRowBodyRuns)
        let _ = source.prefetch(source.aheadIDs(after: row.id))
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
                TranscriberBadge(text: MeetingsCopy.Shared.openCount(open), tabularDigits: true).fixedSize()
            }
        }
        .padding(.horizontal, TranscriberTheme.spacing8)
        .frame(minHeight: rem(TranscriberRowHeight.twoLine.height))
        .background(plate, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .help("\(row.title)\n\(folderName)")
        .onHover { isHovering = $0 }
        .modifier(MeetingsReadingItem(row: row, source: source, spoken: spoken,
                                      cornerRadius: TranscriberTheme.cornerMedium))
    }

    private var plate: Color {
        if isMarked { return TranscriberTheme.surfaceSelected }
        return isHovering ? TranscriberTheme.backgroundHover : Color.clear
    }
}

extension PerformanceCounters.Name {
    /// A meeting row of the list drew its body again.
    static let meetingRowBodyRuns = PerformanceCounters.Name(rawValue: "meetingRowBodyRuns")
    /// The action tree of the meetings page's action panel was built.
    static let meetingsActionTreeBuilds = PerformanceCounters.Name(rawValue: "meetingsActionTreeBuilds")
}
