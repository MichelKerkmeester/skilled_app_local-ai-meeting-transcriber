// ───────────────────────────────────────────────────────────────
// MODULE: Dictation Feed Row
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

/// The lengths of one dictation entry in unzoomed points, from the approved drawing: a time
/// column that holds the sample time, the app column, and the Play and Copy columns. The text
/// column wraps up to the drawn 512 points, and the words column takes the room the text
/// leaves, so Play and Copy stand at one x on every entry.
enum DictationFeedMetrics {
    static let timeColumnWidth: CGFloat = 46
    static let appColumnWidth: CGFloat = 80
    static let textColumnWidth: CGFloat = 512
    static let playColumnWidth: CGFloat = 84
    static let copyColumnWidth: CGFloat = 84
    static let entryInset: CGFloat = TranscriberStep.space4
    /// How far a column rises from its first baseline to the shared first-line middle.
    static let firstBaselineRise: CGFloat = 5
    /// The least room the words count keeps while the text column shrinks around it.
    static let wordsColumnMinimumWidth: CGFloat = 74
    /// The widest card the suggestion under an entry takes.
    static let suggestionCardMaximumWidth: CGFloat = 560
    /// Where the text starts, past the time and app columns and their gaps.
    static var textLeadingInset: CGFloat {
        timeColumnWidth + appColumnWidth + 2 * 8
    }
}

/// The middle of the first text line of a feed entry, so the time, the app name, the first
/// line of the text, the words, Play and Copy share one middle on every entry, as the
/// drawing's 28 point line box centres them. A text answers with its first baseline less
/// half its cap height, a button with its own middle.
private enum DictationFeedFirstLineAlignment: AlignmentID {
    static func defaultValue(in context: ViewDimensions) -> CGFloat { context[.firstTextBaseline] }
}

extension VerticalAlignment {
    fileprivate static let dictationFeedFirstLine = VerticalAlignment(DictationFeedFirstLineAlignment.self)
}

/// One dictation in the Dictations feed: the whole text in a grid of time, app, text, words,
/// Play and Copy that stands at the same x on every entry. The chosen entry wears the plate
/// and carries Improve and Into a note under its text.
struct DictationFeedRowView<Detail: View, Card: View>: View {
    let record: DictationRecord
    let timeLabel: String
    var isChosen = false
    var hasSound = false
    var isPlaying = false
    var showsOriginal = false
    var searchTerms: [String] = []
    var privacyMode = false
    var menuActions: [TranscriberAction] = []
    let onSelect: () -> Void
    let onActivate: () -> Void
    let onCopy: () -> Void
    let onTogglePlay: () -> Void
    let onImprove: () -> Void
    let onMakeNote: () -> Void
    let onToggleOriginal: () -> Void
    let onUndoImprovement: () -> Void
    var onMenuClose: () -> Void = {}
    /// The form at the measured width in unzoomed points, measured once by the page, so a
    /// zoomed window steps down exactly as a narrow one does and no row is built twice.
    let form: DictationFeedForm
    /// The width of one entry in points, for the width of the suggestion card under it.
    let rowWidth: CGFloat
    @ViewBuilder let detail: () -> Detail
    @ViewBuilder let card: (CGFloat) -> Card
    @State private var isHovering = false

    private var shownText: String {
        if showsOriginal, let original = record.originalText, !original.isEmpty {
            return original
        }
        return record.rawText
    }

    private var hasOriginal: Bool {
        record.originalText != nil
    }

    /// The kind and device tags under the app name.
    private var tags: [(String, TranscriberBadgeTone)] {
        var tags: [(String, TranscriberBadgeTone)] = []
        if let trace = record.computerUseTrace {
            tags.append((DictationDetailLogic.displayFinalStatus(trace.finalStatus), .neutral))
        }
        if let origin = SyncOriginDisplay.badgeLabel(forDictationSource: record.source) {
            tags.append((origin, .accent))
        }
        let kind = ActivityListLogic.dictationKind(record.source)
        if kind != "Dictation" {
            tags.append((kind, .neutral))
        }
        return tags
    }

    var body: some View {
        content(form: form)
        .background {
            TranscriberSelectionPlate(isSelected: isChosen, isHovering: isHovering)
        }
        .onHover { isHovering = $0 }
        .transcriberItemContextMenu(
            itemID: "dictation:\(record.id)",
            title: record.rawText,
            sections: menuActions.isEmpty ? [] : [TranscriberActionSection(id: "dictation", title: record.rawText, actions: menuActions)],
            isEnabled: !menuActions.isEmpty,
            onSelect: onSelect,
            onClose: onMenuClose
        )
        .accessibilityElement(children: .contain)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        let app = record.targetAppName ?? ""
        let parts = [timeLabel, app, shownText, DictationFeedLogic.wordsLabel(record.wordCount),
                     DictationFeedLogic.lengthLabel(seconds: record.durationSeconds)]
            .filter { !$0.isEmpty }
        return parts.joined(separator: ", ")
    }

    @ViewBuilder
    private func content(form: DictationFeedForm) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            switch form {
            case .regular:
                gridRow(showsWords: true, showsApp: true, stacksButtons: false)
            case .wordsHidden:
                gridRow(showsWords: false, showsApp: true, stacksButtons: false)
            case .appAboveText:
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    HStack(alignment: .dictationFeedFirstLine, spacing: TranscriberTheme.spacing8) {
                        leadingTime
                        appColumn
                    }
                    gridRow(showsWords: true, showsApp: false, showsTime: false, stacksButtons: false)
                }
            case .buttonsBelow:
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    HStack(alignment: .dictationFeedFirstLine, spacing: TranscriberTheme.spacing8) {
                        leadingTime
                        appColumn
                        wordsColumn
                    }
                    textColumn
                    HStack(spacing: TranscriberTheme.spacing8) {
                        playControl
                        copyControl
                    }
                }
            }
            if isChosen {
                chosenActions
                    .padding(.leading, form == .regular || form == .wordsHidden
                             ? rem(DictationFeedMetrics.textLeadingInset) : 0)
            }
            detail()
            card(rowWidth)
                .padding(.leading, form == .regular || form == .wordsHidden
                         ? rem(DictationFeedMetrics.textLeadingInset) : 0)
        }
        .padding(.horizontal, rem(DictationFeedMetrics.entryInset))
        .padding(.vertical, TranscriberTheme.spacing8)
        // A one line entry stands on the two line step of the size ladder, so the room
        // above its text equals the room below it.
        .frame(maxWidth: .infinity, minHeight: rem(TranscriberRowHeight.twoLine.height), alignment: .leading)
        .simultaneousGesture(TapGesture().onEnded { onSelect() })
        .simultaneousGesture(TapGesture(count: 2).onEnded { onActivate() })
        .transcriberPointer()
    }

    private func gridRow(showsWords: Bool, showsApp: Bool, showsTime: Bool = true, stacksButtons: Bool) -> some View {
        HStack(alignment: .dictationFeedFirstLine, spacing: TranscriberTheme.spacing8) {
            if showsTime { timeColumn }
            if showsApp { appColumn }
            textColumn
            if showsWords { wordsColumn }
            playControl
            copyControl
        }
    }

    private var timeText: some View {
        Text(timeLabel)
            .font(TranscriberTheme.headline())
            .monospacedDigit()
            .foregroundStyle(TranscriberTheme.textPrimary)
            .transcriberCut(timeLabel)
    }

    /// Times end on one line beside the app column, so their digits stand under each other.
    private var timeColumn: some View {
        timeText
            .frame(width: rem(DictationFeedMetrics.timeColumnWidth), alignment: .trailing)
            .alignmentGuide(.dictationFeedFirstLine) { $0[.firstTextBaseline] - rem(DictationFeedMetrics.firstBaselineRise) }
    }

    /// Where the text stands under the time, both start on one left edge.
    private var leadingTime: some View {
        timeText
            .fixedSize()
            .alignmentGuide(.dictationFeedFirstLine) { $0[.firstTextBaseline] - rem(DictationFeedMetrics.firstBaselineRise) }
    }

    @ViewBuilder
    private var appColumn: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            Text(record.targetAppName ?? "")
                .font(TranscriberTheme.body())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(record.targetAppName ?? "")
                .frame(width: rem(DictationFeedMetrics.appColumnWidth), alignment: .leading)
            ForEach(Array(tags.enumerated()), id: \.offset) { _, tag in
                TranscriberBadge(text: tag.0, tone: tag.1)
            }
        }
        .frame(width: rem(DictationFeedMetrics.appColumnWidth), alignment: .leading)
        .alignmentGuide(.dictationFeedFirstLine) { $0[.firstTextBaseline] - rem(DictationFeedMetrics.firstBaselineRise) }
    }

    @ViewBuilder
    private var textColumn: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            if showsOriginal && hasOriginal {
                Text(DictationsCopy.Row.original)
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
            Group {
                if searchTerms.isEmpty {
                    Text(shownText)
                } else {
                    Text(TranscriberSearchHighlightLogic.attributed(shownText, terms: searchTerms, font: TranscriberTheme.callout()))
                }
            }
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .lineSpacing(TranscriberTheme.spacing3)
            .textSelection(.enabled)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: rem(DictationFeedMetrics.textColumnWidth), alignment: .leading)
        }
        .frame(maxWidth: rem(DictationFeedMetrics.textColumnWidth), alignment: .leading)
        .alignmentGuide(.dictationFeedFirstLine) { $0[.firstTextBaseline] - rem(DictationFeedMetrics.firstBaselineRise) }
        // The text takes its capped width first, and the words take the room left.
        .layoutPriority(1)
    }

    /// The count at the trailing edge of the room the text leaves, so Play and Copy keep one
    /// x on every entry while the text takes what the words do not need.
    private var wordsColumn: some View {
        Text(DictationFeedLogic.wordsLabel(record.wordCount))
            .font(TranscriberTheme.callout())
            .monospacedDigit()
            .foregroundStyle(TranscriberTheme.textTertiary)
            .transcriberCut(DictationFeedLogic.wordsLabel(record.wordCount))
            // The least room the count keeps while the text column shrinks around it, so
            // the words step down last among the columns that share their line.
            .frame(minWidth: rem(DictationFeedMetrics.wordsColumnMinimumWidth), maxWidth: .infinity, alignment: .trailing)
            .alignmentGuide(.dictationFeedFirstLine) { $0[.firstTextBaseline] - rem(DictationFeedMetrics.firstBaselineRise) }
    }

    @ViewBuilder
    private var playControl: some View {
        if hasSound {
            Button(action: onTogglePlay) {
                TranscriberButtonLabel(isPlaying ? DictationsCopy.Row.stop : DictationFeedLogic.lengthLabel(seconds: record.durationSeconds),
                                       leading: isPlaying ? .stop : .play)
                    .frame(width: rem(DictationFeedMetrics.playColumnWidth))
            }
            .buttonStyle(.transcriber(isChosen ? .secondary : .quiet, size: .regular))
            .alignmentGuide(.dictationFeedFirstLine) { $0.height / 2 }
            .transcriberHelp(isPlaying ? DictationsCopy.Row.stopSound : DictationsCopy.Row.playSound)
            .accessibilityLabel(isPlaying ? DictationsCopy.Row.stopSound : DictationsCopy.Row.playSound)
        } else {
            Text(DictationFeedLogic.lengthLabel(seconds: record.durationSeconds))
                .font(TranscriberTheme.callout())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(DictationFeedLogic.lengthLabel(seconds: record.durationSeconds))
                .frame(width: rem(DictationFeedMetrics.playColumnWidth), alignment: .center)
                .alignmentGuide(.dictationFeedFirstLine) { $0[.firstTextBaseline] - rem(DictationFeedMetrics.firstBaselineRise) }
                .accessibilityHidden(true)
        }
    }

    private var copyControl: some View {
        Button(action: onCopy) {
            TranscriberButtonLabel(DictationsCopy.Row.copy, leading: .copy)
                .frame(width: rem(DictationFeedMetrics.copyColumnWidth))
        }
        .buttonStyle(.transcriber(isChosen ? .secondary : .quiet, size: .regular))
        .alignmentGuide(.dictationFeedFirstLine) { $0.height / 2 }
        .transcriberHelp(DictationsCopy.Row.copyHelp)
        .accessibilityLabel(DictationsCopy.Row.copy)
        .disabled(record.rawText.isEmpty)
    }

    private var chosenActions: some View {
        // A narrow feed gives the buttons a second line instead of cutting a name.
        TranscriberWordFlowLayout(spacing: TranscriberTheme.spacing8) {
            Button(action: onImprove) {
                TranscriberButtonLabel(DictationsCopy.Row.improve, leading: .sparkle)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .transcriberHelp(DictationsCopy.Row.improveHelp)
            .accessibilityLabel(DictationsCopy.Row.improve)
            .disabled(record.rawText.isEmpty)
            Button(action: onMakeNote) {
                TranscriberButtonLabel(DictationsCopy.Row.intoNote, leading: .notePencil)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .transcriberHelp(DictationsCopy.Row.noteHelp)
            .accessibilityLabel(DictationsCopy.Row.intoNote)
            .disabled(record.rawText.isEmpty || privacyMode)
            if hasOriginal {
                Button(action: onToggleOriginal) {
                    TranscriberButtonLabel(showsOriginal ? DictationsCopy.Row.hideOriginal : DictationsCopy.Row.showOriginal, leading: .eye)
                }
                .buttonStyle(.transcriber(.quiet, size: .regular))
                .accessibilityLabel(showsOriginal ? DictationsCopy.Row.hideOriginal : DictationsCopy.Row.showOriginal)
                Button(action: onUndoImprovement) {
                    TranscriberButtonLabel(DictationsCopy.Row.undo, leading: .arrowCounterClockwise)
                }
                .buttonStyle(.transcriber(.quiet, size: .regular))
                .accessibilityLabel(DictationsCopy.Row.undoLabel)
            }
        }
    }
}

extension DictationFeedRowView where Detail == EmptyView, Card == EmptyView {
    init(record: DictationRecord, timeLabel: String, isChosen: Bool = false, hasSound: Bool = false,
         isPlaying: Bool = false, showsOriginal: Bool = false, searchTerms: [String] = [],
         privacyMode: Bool = false, menuActions: [TranscriberAction] = [],
         form: DictationFeedForm = .regular, rowWidth: CGFloat = 1120,
         onSelect: @escaping () -> Void, onActivate: @escaping () -> Void, onCopy: @escaping () -> Void,
         onTogglePlay: @escaping () -> Void, onImprove: @escaping () -> Void, onMakeNote: @escaping () -> Void,
         onToggleOriginal: @escaping () -> Void, onUndoImprovement: @escaping () -> Void,
         onMenuClose: @escaping () -> Void = {}) {
        self.init(record: record, timeLabel: timeLabel, isChosen: isChosen, hasSound: hasSound,
                  isPlaying: isPlaying, showsOriginal: showsOriginal, searchTerms: searchTerms,
                  privacyMode: privacyMode, menuActions: menuActions, onSelect: onSelect,
                  onActivate: onActivate, onCopy: onCopy, onTogglePlay: onTogglePlay, onImprove: onImprove,
                  onMakeNote: onMakeNote, onToggleOriginal: onToggleOriginal,
                  onUndoImprovement: onUndoImprovement, onMenuClose: onMenuClose,
                  form: form, rowWidth: rowWidth,
                  detail: { EmptyView() }, card: { _ in EmptyView() })
    }
}
