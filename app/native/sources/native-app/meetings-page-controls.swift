// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Page Controls
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The one bar of the reading views, with search, chips for what is set, the count, Filter and the view
// switch, and the switch itself, which every view of the page shows.
import SwiftUI

// MARK: - 1. VIEW SWITCH
/// The views with text labels, so each view reaches the other in one press.
struct MeetingsViewSwitch: View {
    let view: FolderBrowserViewMode
    var size: TranscriberControlSize = .regular
    let onPick: (FolderBrowserViewMode) -> Void

    var body: some View {
        TranscriberSegmentedControl(
            options: FolderBrowserViewMode.allCases,
            selection: Binding(get: { view }, set: onPick),
            accessibilityLabel: MeetingsCopy.Controls.view,
            selectedKind: .tinted,
            size: .control(size),
            title: { $0.label },
            symbol: { $0.symbol }
        )
        .help(MeetingsCopy.Controls.viewSwitchHelp)
        .fixedSize()
    }
}

// MARK: - 2. CHIP
/// A set filter with the cross that clears it.
struct MeetingsFilterChip: View {
    let title: String
    let onClear: () -> Void

    var body: some View {
        Button(action: onClear) {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberScopeChipLabel(title: title)
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            .padding(.horizontal, TranscriberTheme.spacing10)
            .transcriberTriggerChrome(.chip)
            .fixedSize()
        }
        .transcriberTriggerPress()
        .help(MeetingsCopy.Controls.removeFilter(title))
        .accessibilityLabel(MeetingsCopy.Controls.removeFilter(title))
    }
}

// MARK: - 3. PAGE BAR
struct MeetingsReadingBar<Chips: View>: View {
    let placeholder: String
    @Binding var query: String
    var isFocused: FocusState<Bool>.Binding
    let matchTotal: String?
    let count: String
    /// The width of the page in points on screen.
    let width: CGFloat
    let filterSections: [TranscriberActionSection]
    let view: FolderBrowserViewMode
    let onPickView: (FolderBrowserViewMode) -> Void
    @ViewBuilder let chips: () -> Chips

    /// Under this page width, in unzoomed points, the count leaves the bar before anything wraps.
    static var countLeavesBelow: CGFloat { 700 }

    var body: some View {
        TranscriberPageBar(search: {
            TranscriberSearchField(placeholder, text: $query, isFocused: isFocused,
                                   accessibilityIdentifier: "meetings.titleFilter",
                                   chrome: .search, trailingText: matchTotal)
        }, controls: {
            chips()
            if width / TranscriberTheme.zoom.factor >= Self.countLeavesBelow {
                Text(count)
                    .font(TranscriberTheme.callout())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .lineLimit(1)
                    .fixedSize()
                    .padding(.trailing, TranscriberTheme.spacing4)
            }
            TranscriberMenuTrigger(itemID: "meetings.filter", title: MeetingsCopy.Controls.filterMeetings, sections: filterSections,
                                   keepsSectionTitles: true,
                                   help: MeetingsCopy.Controls.filterMeetingsHelp, variant: .list) {
                TranscriberScopeChipLabel(title: MeetingsCopy.Controls.filter).transcriberScopeChip()
            }
            // Three text segments need the compact size where the count leaves the bar.
            MeetingsViewSwitch(view: view,
                               size: view == .timeline && width / TranscriberTheme.zoom.factor < Self.countLeavesBelow
                                   ? .compact : .regular,
                               onPick: onPickView)
        })
    }
}
