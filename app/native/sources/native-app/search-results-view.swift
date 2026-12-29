// ───────────────────────────────────────────────────────────────
// MODULE: Search Results View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

private enum SearchTab: CaseIterable {
    case dictations, meetings
    var title: String { self == .dictations ? SearchCopy.Kind.dictations : SearchCopy.Kind.meetings }
}

struct SearchResultsView: View {
    let appState: AppState
    let controller: TranscriberController

    @State private var selectedTab: SearchTab = .dictations

    private var totalCount: Int {
        appState.searchResultDictations.count + appState.searchResultMeetings.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
            TranscriberDivider(tone: .surface)

            if totalCount == 0 {
                emptyState
            } else {
                tabContent
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    // MARK: - 1. HEADER WITH TABS

    @ViewBuilder
    private var header: some View {
        HStack(spacing: 0) {
            tabButton(.dictations, count: appState.searchResultDictations.count)
            tabButton(.meetings, count: appState.searchResultMeetings.count)
            Spacer()
            Button {
                controller.clearSearch()
            } label: {
                Text(SearchCopy.Results.clear)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.accentText)
            }
            .buttonStyle(.transcriberPlain)
            .accessibilityLabel(SearchCopy.clearSearch)
        }
        .padding(.horizontal, TranscriberTheme.spacing20)
        .padding(.vertical, TranscriberTheme.spacing12)
    }

    @ViewBuilder
    private func tabButton(_ tab: SearchTab, count: Int) -> some View {
        let isSelected = selectedTab == tab
        Button {
            TranscriberMotion.perform { selectedTab = tab }
        } label: {
            HStack(spacing: TranscriberTheme.spacing6) {
                Text(tab.title)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(isSelected ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
                Text("\(count)")
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(isSelected ? TranscriberTheme.accentText : TranscriberTheme.textTertiary)
                    .padding(.horizontal, TranscriberTheme.spacing6)
                    .padding(.vertical, TranscriberTheme.spacing2)
                    .background(isSelected ? TranscriberTheme.accentSubtle : TranscriberTheme.backgroundRaised)
                    .clipShape(Capsule())
            }
            .padding(.horizontal, TranscriberTheme.spacing12)
            .padding(.vertical, TranscriberTheme.spacing8)
            .background(isSelected ? TranscriberTheme.backgroundHover : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
            // An unselected tab has a clear fill, which would leave its padding unclickable.
            .contentShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        }
        .buttonStyle(.transcriberPlain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - 2. TAB CONTENT

    @ViewBuilder
    private var tabContent: some View {
        switch selectedTab {
        case .dictations:
            if appState.searchResultDictations.isEmpty {
                noResultsForTab(SearchCopy.Results.noMatching(SearchCopy.Results.dictationsLower))
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(appState.searchResultDictations) { record in
                            SearchDictationRow(
                                record: record,
                                query: appState.searchQuery,
                                onCopy: {
                                    NSPasteboard.general.clearContents()
                                    NSPasteboard.general.setString(record.rawText, forType: .string)
                                },
                                onCopyTrace: record.computerUseTrace == nil ? nil : {
                                    NSPasteboard.general.clearContents()
                                    NSPasteboard.general.setString(
                                        ComputerUseTraceFormatter.debugText(for: record),
                                        forType: .string
                                    )
                                }
                            )
                        }
                    }
                    .padding(.vertical, TranscriberTheme.spacing8)
                }
            }
        case .meetings:
            if appState.searchResultMeetings.isEmpty {
                noResultsForTab(SearchCopy.Results.noMatching(SearchCopy.Results.meetingsLower))
            } else {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        ForEach(appState.searchResultMeetings) { record in
                            SearchMeetingRow(record: record, query: appState.searchQuery) {
                                controller.showMeetingDocument(id: record.id)
                            }
                        }
                    }
                    .padding(.vertical, TranscriberTheme.spacing8)
                }
            }
        }
    }

    // MARK: - 3. EMPTY STATES

    private var emptyState: some View {
        TranscriberEmptyState(symbol: "magnifyingglass", title: SearchCopy.Results.noResultsFor(appState.searchQuery))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func noResultsForTab(_ title: String) -> some View {
        VStack(spacing: TranscriberTheme.spacing8) {
            Text(title)
                .font(TranscriberTheme.body())
                .foregroundStyle(TranscriberTheme.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - 4. DICTATION ROW

private struct SearchDictationRow: View {
    let record: DictationRecord
    let query: String
    let onCopy: () -> Void
    var onCopyTrace: (() -> Void)? = nil

    @State private var isHovered = false

    var body: some View {
        let terms = TranscriberSearchHighlightLogic.terms(in: query)
        HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text(MeetingBrowserLogic.formatStartTime(record.timestamp))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Text(TranscriberSearchHighlightLogic.attributed(
                    GlobalSearchMatchText.excerptWindow(record.rawText, terms: terms),
                    terms: terms, font: TranscriberTheme.callout()))
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .font(TranscriberTheme.callout())
                    .transcriberCut(GlobalSearchMatchText.excerptWindow(record.rawText, terms: terms), lines: 3)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            if let targetAppName = record.targetAppName {
                TargetApplicationIconView(
                    appName: targetAppName,
                    bundleIdentifier: record.targetAppBundleID,
                    size: TranscriberTheme.glyphAppIcon
                )
            }

            HStack(spacing: TranscriberTheme.spacing2) {
                if record.computerUseTrace != nil, let onCopyTrace {
                    Button(action: onCopyTrace) {
                        TranscriberIcon(.clipboardText, size: TranscriberTheme.glyphSmall)
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
                    }
                    .buttonStyle(.transcriber(.quiet))
                    .transcriberHelp(SearchCopy.Results.copyCUATrace)
                }

                Button(action: onCopy) {
                    TranscriberIcon(.copy, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
                }
                .buttonStyle(.transcriber(.quiet))
                .transcriberHelp(SearchCopy.copy)
                .accessibilityLabel(SearchCopy.copy)
            }
            .opacity(isHovered ? 1 : 0)
        }
        .padding(.horizontal, TranscriberTheme.spacing20)
        .padding(.vertical, TranscriberTheme.spacing12)
        .background(isHovered ? TranscriberTheme.backgroundHover : Color.clear)
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(.easeInOut(duration: TranscriberMotion.hoverDuration)) { isHovered = hovering }
        }
        .onTapGesture(perform: onCopy)
        .transcriberPointer()
    }

}

// MARK: - 5. MEETING ROW

private struct SearchMeetingRow: View {
    let record: MeetingRecord
    let query: String
    let onSelect: () -> Void

    @State private var isHovered = false

    var body: some View {
        let terms = TranscriberSearchHighlightLogic.terms(in: query)
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            Text(TranscriberSearchHighlightLogic.attributed(record.title, terms: terms, font: TranscriberTheme.headline()))
                .font(TranscriberTheme.headline())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(record.title)
            HStack(spacing: TranscriberTheme.spacing8) {
                Text(MeetingBrowserLogic.formatStartTime(record.startTime))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Text(SearchCopy.Results.bullet)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Text(SearchCopy.Results.duration(seconds: record.durationSeconds))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
            let matchField = bestMatchField()
            if !matchField.isEmpty {
                Text(TranscriberSearchHighlightLogic.attributed(
                    GlobalSearchMatchText.excerptWindow(matchField, terms: terms),
                    terms: terms, font: TranscriberTheme.callout()))
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .transcriberCut(GlobalSearchMatchText.excerptWindow(matchField, terms: terms), lines: 2)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, TranscriberTheme.spacing20)
        .padding(.vertical, TranscriberTheme.spacing12)
        .background(isHovered ? TranscriberTheme.backgroundHover : Color.clear)
        .contentShape(Rectangle())
        .onHover { hovering in
            withAnimation(.easeInOut(duration: TranscriberMotion.hoverDuration)) { isHovered = hovering }
        }
        .onTapGesture(perform: onSelect)
        .transcriberPointer()
    }

    private func bestMatchField() -> String {
        let q = query.lowercased()
        if record.title.lowercased().contains(q) {
            return MeetingPreviewText.plainText(
                from: record.formattedNotes.isEmpty ? record.rawTranscript : record.formattedNotes
            )
        }
        if record.formattedNotes.lowercased().contains(q) {
            return MeetingPreviewText.plainText(from: record.formattedNotes)
        }
        if record.rawTranscript.lowercased().contains(q) {
            return MeetingPreviewText.plainText(from: record.rawTranscript)
        }
        return ""
    }
}

// MARK: - 6. SHARED HIGHLIGHT
// Search results draw their matches through the shared TranscriberSearchHighlight logic, so a match
// reads the same here as in global search and every other list.
