// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Reading View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The reading area beside a meeting list: a meeting's facts, its summary, decisions and action
// items, which tick in place, and then the other sections of its notes.
import SwiftUI
import TranscriberCore

// MARK: - 1. READING AREA
struct MeetingsReadingArea: View {
    let entry: MeetingsReadingMemory.Entry
    let links: [TranscriberPersonLink]
    let marks: [TranscriberListAccessory]
    let folderName: String
    var searchTerms: [String] = []
    /// True where the summary stands under its heading. A page that sets the summary straight
    /// under the facts leaves it false.
    var showsSummaryHeading = false
    /// The close action of the side panel. Where one stands, the head is the panel head:
    /// the title with its cross, the facts, the main action and the faces.
    var onClosePanel: (() -> Void)? = nil
    /// The main action of the panel head, such as Open meeting.
    var panelActionTitle: String? = nil
    var onPanelAction: (() -> Void)? = nil
    /// Copies the summary and answers whether the pasteboard took it.
    let onCopySummary: (MeetingRecord) -> Bool
    /// Ticks or clears the task on a line of the notes.
    let onToggle: (Int) -> Void

    private var meeting: MeetingRecord { entry.record }
    private var notes: MeetingsReadingNotes { entry.notes }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing20) {
                head
                if showsSummaryHeading && !notes.summary.isEmpty {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing10) {
                        heading(MeetingsCopy.Reading.summary)
                        markdown(notes.summary)
                    }
                } else if !notes.summary.isEmpty {
                    markdown(notes.summary)
                }
                if !notes.hasParts && notes.rest.isEmpty {
                    Text(MeetingsCopy.Reading.noNotesYet)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !notes.decisions.isEmpty { decisions }
                if !notes.actions.isEmpty { actions }
                if !notes.rest.isEmpty { markdown(notes.rest) }
            }
            .padding(TranscriberTheme.spacing20)
            .frame(maxWidth: TranscriberPageGrid.wideColumn * TranscriberTheme.zoom.factor, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollBounceBehavior(.basedOnSize)
        .focusSection()
        // Another meeting opens at its top, not where the last one was left.
        .id(meeting.id)
        .background(TranscriberTheme.backgroundBase)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(MeetingsCopy.Reading.details)
    }

    private var facts: String {
        let start = MeetingBrowserLogic.parseDate(meeting.startTime)
            .map { TranscriberDateFormatting.listDateTime($0) }
        return MeetingsReadingLayout.factsLine([
            start, MeetingsReadingLayout.lengthLabel(meeting.durationSeconds), folderName,
            MeetingsListLogic.hasSavedRecording(meeting) ? "Recording saved" : nil])
    }

    private var factsText: some View {
        Text(facts)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func titleText(wholeLine: Bool) -> some View {
        Text(TranscriberSearchHighlightLogic.attributed(meeting.title, terms: searchTerms,
                                                        font: TranscriberTheme.title2Semibold()))
            .font(TranscriberTheme.title2Semibold())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .lineLimit(wholeLine ? 1 : nil)
            .fixedSize(horizontal: wholeLine, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    @ViewBuilder
    private var faces: some View {
        if !links.isEmpty {
            TranscriberAvatarStack(links: links, meetingID: meeting.id,
                                   faces: TranscriberBrowserMetrics.avatarLimit)
        }
    }

    private var copyButton: some View {
        MeetingsCopySummaryButton(meeting: meeting, perform: onCopySummary)
    }

    /// The panel head: the title with its cross, the line of facts, the main action under
    /// them and the faces with the copy button at the end of their line.
    private var panelHead: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    titleText(wholeLine: false)
                    factsText
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let onClosePanel {
                    TranscriberCloseButton(action: onClosePanel)
                }
            }
            // Without faces the copy button has nothing to share a line with, so it stands at
            // the end of the line of the main action.
            let sharesActionLine = links.isEmpty && panelActionTitle != nil && onPanelAction != nil
            if let panelActionTitle, let onPanelAction {
                HStack(spacing: TranscriberTheme.spacing12) {
                    Button(action: onPanelAction) {
                        TranscriberButtonLabel(panelActionTitle)
                            .padding(.horizontal, TranscriberTheme.spacing14)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                    .accessibilityIdentifier("folders.openMeeting")
                    if sharesActionLine {
                        Spacer(minLength: 0)
                        copyButton
                    }
                }
            }
            if !sharesActionLine {
                HStack(spacing: TranscriberTheme.spacing12) {
                    faces
                    Spacer(minLength: 0)
                    copyButton
                }
            }
            if !MeetingsReadingMarks.drawn(marks).isEmpty {
                HStack(spacing: TranscriberTheme.spacing6) { MeetingsReadingMarks(marks: marks) }
            }
        }
    }

    // The faces stand beside the title where the three fit on one line. Where they do not, the
    // title takes the whole width, the facts follow it, and the faces stand under the facts with
    // the copy button at the end of their line.
    @ViewBuilder
    private var head: some View {
        if onClosePanel != nil {
            panelHead
        } else {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .top, spacing: TranscriberTheme.spacing12) {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                        titleText(wholeLine: true)
                        factsText
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    faces
                    copyButton
                }
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    titleText(wholeLine: false)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    factsText
                    HStack(alignment: .center, spacing: TranscriberTheme.spacing12) {
                        faces
                        Spacer(minLength: 0)
                        copyButton
                    }
                }
            }
            if !MeetingsReadingMarks.drawn(marks).isEmpty {
                HStack(spacing: TranscriberTheme.spacing6) { MeetingsReadingMarks(marks: marks) }
            }
            }
        }
    }

    private func markdown(_ text: String) -> some View {
        MeetingNotesView(markdown: text, searchTerms: searchTerms, alignsToPageEdge: true, compact: true,
                         verticalInset: 0, scrolls: false)
    }

    private var decisions: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing10) {
            heading(MeetingsCopy.Reading.decisions)
            ForEach(Array(notes.decisions.enumerated()), id: \.offset) { _, text in
                TranscriberDecisionRow(index: NotesListSign.label(.bullet), text: text,
                                       highlightTerms: searchTerms, showsRule: false)
            }
        }
    }

    private var actions: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing10) {
            HStack(spacing: TranscriberTheme.spacing8) {
                heading(MeetingsCopy.Reading.actionItems)
                if notes.openCount > 0 {
                    TranscriberBadge(text: MeetingsCopy.Shared.openCount(notes.openCount), tabularDigits: true).fixedSize()
                }
            }
            ForEach(notes.actions) { item in
                TranscriberActionItemRow(text: item.text, isDone: item.isDone, owner: item.owner,
                                         due: item.due.map(Self.dueText), highlightTerms: searchTerms,
                                         onToggle: { onToggle(item.line) }, layout: .faces)
            }
        }
    }

    private func heading(_ title: String) -> some View {
        Text(title)
            .font(TranscriberTheme.headline())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .accessibilityAddTraits(.isHeader)
    }

    /// A date written as year, month and day reads as list dates do. Other words stay as written.
    static func dueText(_ due: String) -> String {
        let parts = due.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3, parts[0] > 999,
              let date = Calendar.current.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2]))
        else { return due }
        return TranscriberDateFormatting.listDate(date)
    }
}

// MARK: - 2. MARKS
/// The state marks of a meeting row: its tags and state glyphs, as the row and the
/// panel draw them. VoiceOver reads the same words through `spoken`.
struct MeetingsReadingMarks: View {
    let marks: [TranscriberListAccessory]

    var body: some View {
        ForEach(marks, id: \.self) { mark in
            switch mark {
            case .tag(let text, let tone): TranscriberBadge(text: text, tone: tone).fixedSize()
            case .symbol(let symbol, let label):
                TranscriberStoredIcon(symbol: symbol, size: TranscriberTheme.glyphSmall, label: label)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberHelp(label)
            case .spoken:
                EmptyView()
            default: EmptyView()
            }
        }
    }

    /// The marks that draw. A spoken fact draws nothing, so a line of only
    /// spoken facts stands not at all.
    static func drawn(_ marks: [TranscriberListAccessory]) -> [TranscriberListAccessory] {
        marks.filter {
            if case .spoken = $0 { return false }
            return true
        }
    }

    static func spoken(_ marks: [TranscriberListAccessory]) -> [String] {
        marks.compactMap {
            switch $0 {
            case .tag(let text, _): return text
            case .symbol(_, let label): return label
            case .spoken(let label): return label
            default: return nil
            }
        }
    }
}

// MARK: - 3. COPY SUMMARY
/// The quiet icon button beside a meeting's title that copies the summary, or the notes when they
/// have none. It shows a check for a moment after a copy.
struct MeetingsCopySummaryButton: View {
    let meeting: MeetingRecord
    let perform: (MeetingRecord) -> Bool
    /// The meeting whose summary was just copied.
    @State private var copiedMeetingID: Int64?

    var body: some View {
        let copied = copiedMeetingID == meeting.id
        let title = MeetingsPreviewCopy.title(for: meeting)
        Button {
            guard perform(meeting) else { return }
            copiedMeetingID = meeting.id
            Task { @MainActor in
                try? await Task.sleep(for: .seconds(MeetingsPreviewCopy.confirmationSeconds))
                if copiedMeetingID == meeting.id { copiedMeetingID = nil }
            }
        } label: {
            TranscriberIcon(copied ? .check : .copy, size: TranscriberTheme.glyphSmall)
                .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
        }
        .buttonStyle(.transcriber(.quiet, disabledPlate: false))
        .disabled(!MeetingsPreviewCopy.hasText(meeting))
        .transcriberHelp(MeetingsCopy.Reading.copySummaryHelp(title, shortcut: MeetingsBottomEdge.copySummaryShortcut.label))
        .accessibilityLabel(copied ? MeetingsCopy.Reading.copied : title)
    }
}
