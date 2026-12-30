// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Review View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import SwiftUI
import TranscriberCore

// MARK: - 2. METRICS
/// The lengths of the review queue and decision, named so the page reads in ladder steps.
private enum DictionaryReviewMetrics {
    /// The least decision width beside the queue before the queue gives way to one column.
    static let leastDecisionWidth: CGFloat = 360
    /// The width of the Should be field.
    static let fieldWidth: CGFloat = 240
    /// The least width of the Should be field beside its label and count.
    static let fieldMinWidth: CGFloat = 160
    /// How many peaks a review recording is read with, so a short stretch still draws many bars.
    static let peakBuckets: Int = 16384
    /// The width of the labels beside the field and the categories.
    static let labelWidth: CGFloat = 80
    /// The least width of the queue column, held so the queue keeps its room beside the decision.
    static let queueLeastWidth: CGFloat = 300
    /// The widest measure the heard sentence takes, so its lines stay at a reading width.
    static let sentenceMaxWidth: CGFloat = 320
    /// How often the player reads its place while a stretch plays.
    static let tickInterval: TimeInterval = 0.1
}

/// Where a review player opens inside its stretch, as a share of that stretch. A caller that
/// opens the review partway through a line sets it, so the player stands at that place at once.
private struct DictionaryReviewPlayerStartKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

extension EnvironmentValues {
    var dictionaryReviewPlayerStart: CGFloat? {
        get { self[DictionaryReviewPlayerStartKey.self] }
        set { self[DictionaryReviewPlayerStartKey.self] = newValue }
    }
}

// MARK: - 3. LOGIC
/// Whether a written word stands in the dictionary already.
enum DictionaryReviewBadge: Equatable {
    case newWord
    case addVariant

    var title: String {
        switch self {
        case .newWord: return DictionaryReviewCopy.newWord
        case .addVariant: return DictionaryReviewCopy.addVariant
        }
    }
}

/// The queue rules of the review: what stands in it, which badge a row carries and the
/// category a word starts with.
enum DictionaryReviewLogic {
    /// The suggestions the queue shows today, newest first as stored.
    static func visible(_ suggestions: [DictionarySuggestion], today: String) -> [DictionarySuggestion] {
        suggestions.filter { $0.isVisible(onDay: today) }
    }

    /// The stored group whose written word the suggestion would write, if one stands.
    static func existingGroup(for suggestion: DictionarySuggestion, words: [CustomWord]) -> DictionaryGroup? {
        let key = DictionaryGroups.key(of: suggestion.replacement)
        return DictionaryGroups.make(words).first { DictionaryGroups.key(of: $0.word) == key }
    }

    static func badge(for suggestion: DictionarySuggestion, words: [CustomWord]) -> DictionaryReviewBadge {
        existingGroup(for: suggestion, words: words) == nil ? .newWord : .addVariant
    }

    /// The category a new form starts with: the category of the word it joins, and none for
    /// a word the dictionary does not hold yet. Nothing guesses a category.
    static func defaultCategory(for suggestion: DictionarySuggestion, words: [CustomWord]) -> CustomWordCategory? {
        existingGroup(for: suggestion, words: words)?.category
    }

    /// How many answers today count, from a config count and its day.
    static func reviewedToday(count: Int, day: String, today: String) -> Int {
        DictionaryReviewDay.reviewedToday(count: count, day: day, today: today)
    }
}

/// The width rule of the review: the queue stands beside the decision until the decision
/// would be squeezed, then the decision fills the page alone.
enum DictionaryReviewLayout {
    static func showsQueue(pageWidth: CGFloat, queueWidth: CGFloat) -> Bool {
        pageWidth - queueWidth >= rem(DictionaryReviewMetrics.leastDecisionWidth)
    }

    /// The width of the queue column: the side panel length, held at its least width so the
    /// queue keeps the room its rows need beside the decision.
    static func queueWidth(pageWidth: CGFloat, factor: CGFloat = TranscriberTheme.zoom.factor) -> CGFloat {
        max(TranscriberFluidLength.sidePanel.points(width: pageWidth, factor: factor),
            factor * DictionaryReviewMetrics.queueLeastWidth)
    }
}

/// What a key does in the review queue.
enum DictionaryReviewKeyOutcome: Equatable {
    case moveUp, moveDown, add, notMistake, togglePlay, ignore
}

/// The key rules of the review queue.
enum DictionaryReviewKeyLogic {
    /// Arrows always move in the queue. While the Should be field holds the keyboard, Delete
    /// and Space type in it, and Return answers with the field, as a field submit does.
    static func outcome(for command: TranscriberListCommand, fieldFocused: Bool,
                        hasSelection: Bool, hasPlayable: Bool) -> DictionaryReviewKeyOutcome {
        switch command {
        case .moveUp:
            return .moveUp
        case .moveDown:
            return .moveDown
        case .activate:
            return hasSelection ? .add : .ignore
        case .shortcut(let shortcut) where shortcut.key == .delete:
            return fieldFocused || !hasSelection ? .ignore : .notMistake
        case .shortcut(let shortcut) where shortcut == TranscriberShortcut(" "):
            return fieldFocused || !hasPlayable ? .ignore : .togglePlay
        default:
            return .ignore
        }
    }
}

// MARK: - 4. REVIEW VIEW
/// The To review view: the queue of waiting suggestions at the left and the one open
/// suggestion with its sentence, sound and three answers at the right. A narrow page shows
/// the open suggestion alone, with the previous and next answers in its head.
struct DictionaryReviewView: View {
    let suggestions: [DictionarySuggestion]
    let deferredOnly: Bool
    let switchesOff: Bool
    let words: [CustomWord]
    let controller: TranscriberController
    let databaseURL: URL
    let reduceMotion: Bool
    let playToggle: Int
    let addRequest: Int
    let dismissRequest: Int
    let deferRequest: Int
    @Binding var selection: UUID?
    @Binding var written: String
    @Binding var category: CustomWordCategory?
    @Binding var fixMatches: Bool
    @Binding var lastFix: DictionaryWordFixReport?
    @Binding var evidences: [String: DictionarySuggestionEvidence]
    @Binding var evidenceStamp: Int
    let onTurnSuggestionsOn: () -> Void
    let onTurnNearMatchesOn: () -> Void
    let onMessage: (String) -> Void

    @Environment(\.transcriberPageWidth) private var pageWidth
    @State private var isAnswering = false
    @FocusState private var fieldFocused: Bool

    private var today: String { DictionaryReviewDay.string(for: Date()) }
    private var open: DictionarySuggestion? {
        suggestions.first { $0.id == selection } ?? suggestions.first
    }
    private var openEvidence: DictionarySuggestionEvidence? {
        open.flatMap { evidences[$0.observed] }
    }
    private var queueWidth: CGFloat { DictionaryReviewLayout.queueWidth(pageWidth: pageWidth) }
    private var showsQueue: Bool {
        DictionaryReviewLayout.showsQueue(pageWidth: pageWidth, queueWidth: queueWidth)
    }

    var body: some View {
        Group {
            if suggestions.isEmpty {
                VStack(spacing: 0) {
                    if controller.canUndoLastReviewAnswer {
                        reviewUndoBar
                    }
                    emptyState
                }
            } else {
                VStack(spacing: 0) {
                    if let lastFix, lastFix.changedMeetingCount > 0 {
                        undoBanner(lastFix)
                    }
                    if controller.canUndoLastReviewAnswer {
                        reviewUndoBar
                    }
                    if showsQueue {
                        HStack(spacing: 0) {
                            queue
                                .frame(width: queueWidth)
                            decision
                        }
                    } else {
                        decision
                    }
                }
            }
        }
        .task(id: evidenceKey) {
            await loadEvidences()
        }
        .onChange(of: suggestions.map(\.id)) { previous, current in
            selection = TranscriberListSelection.reconciled(selection, previousOrder: previous, newOrder: current)
        }
        .onChange(of: open?.id) { _, _ in
            resetFields()
        }
        .onChange(of: addRequest) { _, _ in
            Task { await addWord() }
        }
        .onChange(of: dismissRequest) { _, _ in
            dismiss()
        }
        .onChange(of: deferRequest) { _, _ in
            deferSuggestion()
        }
        .onAppear {
            resetFields()
        }
    }

    private var evidenceKey: String {
        suggestions.map(\.observed).joined(separator: "|") + "|\(evidenceStamp)"
    }

    private func loadEvidences() async {
        let wanted = suggestions.map(\.observed)
        guard !wanted.isEmpty else { return }
        let loaded = await Task.detached(priority: .utility) {
            (try? DictationStore(databaseURL: databaseURL, readOnly: true)
                .dictionarySuggestionEvidences(observedWords: wanted)) ?? [:]
        }.value
        guard !Task.isCancelled else { return }
        evidences = loaded
    }

    /// A new open suggestion starts from its own words: the written form it proposes, the
    /// category of the word it joins if any, and the fix box ticked. The field and
    /// chips belong to the open suggestion alone, so an answer never carries over.
    private func resetFields() {
        guard let open else { return }
        written = open.replacement
        category = DictionaryReviewLogic.defaultCategory(for: open, words: words)
        fixMatches = true
    }

    // MARK: - 4a. EMPTY

    private var emptyState: some View {
        TranscriberEmptyState(symbol: "character.book.closed", title: DictionaryReviewCopy.emptyTitle,
                              detail: switchesOff ? DictionaryReviewCopy.switchesOffDetail : DictionaryReviewCopy.emptyDetail) {
            if switchesOff {
                HStack(spacing: TranscriberTheme.spacing8) {
                    Button(action: onTurnSuggestionsOn) {
                        TranscriberButtonLabel(DictionaryReviewCopy.turnSuggestionsOn)
                    }
                    .buttonStyle(.transcriber(.secondary))
                    Button(action: onTurnNearMatchesOn) {
                        TranscriberButtonLabel(DictionaryReviewCopy.suggestNearMatches)
                    }
                    .buttonStyle(.transcriber(.secondary))
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityIdentifier("dictionary.review.empty")
    }

    // MARK: - 4b. UNDO BANNER

    /// The one quiet way back from the last answer, above the queue and over the empty
    /// queue alike. It restores the suggestion and its config only. A fix to saved
    /// transcripts keeps its own Undo fix in the banner above.
    private var reviewUndoBar: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Spacer(minLength: TranscriberTheme.spacing8)
            Button {
                undoLastAnswer()
            } label: {
                TranscriberButtonLabel(DictionaryReviewCopy.undo, size: .compact)
            }
            .buttonStyle(.transcriber(.quiet, size: .compact))
            .accessibilityLabel(DictionaryReviewCopy.undoLastAnswer)
            .accessibilityIdentifier("dictionary.review.undo")
        }
        .padding(.horizontal, TranscriberTheme.spacing16)
        .frame(minHeight: rem(TranscriberRowHeight.list.height))
        .overlay(alignment: .bottom) {
            TranscriberDivider(tone: .list)
                .padding(.horizontal, TranscriberTheme.spacing16)
        }
    }

    private func undoLastAnswer() {
        guard !isAnswering, controller.undoLastReviewAnswer() else { return }
        evidenceStamp &+= 1
        onMessage(DictionaryReviewCopy.suggestionRestored)
    }

    private func undoBanner(_ report: DictionaryWordFixReport) -> some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Text(DictionaryReviewCopy.fixDone(matches: report.changedMatchCount, meetings: report.changedMeetingCount))
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .transcriberCut(DictionaryReviewCopy.fixDone(matches: report.changedMatchCount, meetings: report.changedMeetingCount))
            Spacer(minLength: TranscriberTheme.spacing8)
            Button {
                Task { await undoFix(report) }
            } label: {
                TranscriberButtonLabel(DictionaryReviewCopy.undoFix, size: .compact)
            }
            .buttonStyle(.transcriber(.secondary, size: .compact))
            .accessibilityLabel(DictionaryReviewCopy.undoTheLastFix)
            Button {
                lastFix = nil
            } label: {
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
            }
            .transcriberIconButton(help: DictionaryReviewCopy.dismiss, size: .compact, tone: .quiet)
            .accessibilityLabel(DictionaryReviewCopy.dismissUndoOffer)
        }
        .padding(.horizontal, TranscriberTheme.spacing16)
        .frame(minHeight: rem(TranscriberRowHeight.list.height))
        .overlay(alignment: .bottom) {
            TranscriberDivider(tone: .list)
                .padding(.horizontal, TranscriberTheme.spacing16)
        }
    }

    private func undoFix(_ report: DictionaryWordFixReport) async {
        guard !isAnswering else { return }
        isAnswering = true
        defer { isAnswering = false }
        let outcome = await controller.undoDictionaryWordFix(report)
        lastFix = nil
        evidenceStamp &+= 1
        onMessage(DictionaryReviewCopy.undoResult(outcome))
    }

    // MARK: - 4c. QUEUE

    private var queue: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(suggestions) { suggestion in
                    DictionarySuggestionRow(
                        suggestion: suggestion,
                        badge: DictionaryReviewLogic.badge(for: suggestion, words: words),
                        evidence: evidences[suggestion.observed],
                        isSelected: suggestion.id == open?.id,
                        onSelect: { selection = suggestion.id })
                }
            }
            .padding(.horizontal, TranscriberTheme.spacing12)
            .padding(.top, TranscriberTheme.spacing16)
            .padding(.bottom, TranscriberTheme.spacing8)
            .keepsPlaceThroughZoom()
        }
        .background(TranscriberTheme.backgroundBase)
        .overlay(alignment: .trailing) {
            TranscriberDivider(orientation: .vertical)
                .allowsHitTesting(false)
        }
        .accessibilityIdentifier("dictionary.review.queue")
    }

    // MARK: - 4d. DECISION

    @ViewBuilder
    private var decision: some View {
        if let open {
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing24) {
                    if !showsQueue {
                        pager(open)
                    }
                    header(open)
                    if let evidence = openEvidence {
                        if let place = evidence.place {
                            sentence(place)
                            sound(place)
                        } else {
                            Text(DictionaryReviewCopy.noMeetingLine)
                                .font(TranscriberTheme.callout())
                                .foregroundStyle(TranscriberTheme.textRow)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    } else {
                        Text(DictionaryReviewCopy.readingLine)
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textRow)
                    }
                    form(open)
                    actions(open)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(TranscriberTheme.spacing20)
                .keepsPlaceThroughZoom()
            }
            .accessibilityIdentifier("dictionary.review.decision")
        }
    }

    private func pager(_ open: DictionarySuggestion) -> some View {
        let order = suggestions.map(\.id)
        let canGoBack = (order.firstIndex(of: open.id) ?? 0) > 0
        let canGoForward = (order.firstIndex(of: open.id) ?? 0) < order.count - 1
        return HStack(spacing: TranscriberTheme.spacing8) {
            Button {
                moveSelection(by: -1)
            } label: {
                TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphSmall)
            }
            .transcriberIconButton(help: DictionaryReviewCopy.previousSuggestion, size: .regular, tone: .quiet)
            .disabled(!canGoBack)
            .accessibilityLabel(DictionaryReviewCopy.previousSuggestion)
            Spacer(minLength: 0)
            Button {
                moveSelection(by: 1)
            } label: {
                TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall)
            }
            .transcriberIconButton(help: DictionaryReviewCopy.nextSuggestion, size: .regular, tone: .quiet)
            .disabled(!canGoForward)
            .accessibilityLabel(DictionaryReviewCopy.nextSuggestion)
        }
    }

    private func moveSelection(by offset: Int) {
        guard let open else { return }
        selection = TranscriberListSelection.moved(open.id, in: suggestions.map(\.id), by: offset)
    }

    @ViewBuilder
    private func header(_ suggestion: DictionarySuggestion) -> some View {
        if let place = openEvidence?.place {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text(place.title)
                    .font(TranscriberTheme.paneTitle())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(place.title)
                    .transcriberHelp(place.title)
                Text(DictionaryReviewCopy.placeFacts(day: DictionaryWordDetailView.meetingDay(place.startTime),
                                                     time: MeetingPlayerLayout.paddedTime(place.startSeconds)))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .monospacedDigit()
                    .transcriberCut(DictionaryReviewCopy.placeFacts(day: DictionaryWordDetailView.meetingDay(place.startTime),
                                                     time: MeetingPlayerLayout.paddedTime(place.startSeconds)))
            }
        } else {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                Text(headerTitle(suggestion))
                    .font(TranscriberTheme.headline())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(headerTitle(suggestion))
                    .transcriberHelp(headerTitle(suggestion))
                Text(headerFacts(suggestion))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(headerFacts(suggestion))
            }
        }
    }

    private func headerTitle(_ suggestion: DictionarySuggestion) -> String {
        suggestion.appDisplayName.isEmpty ? DictionaryReviewCopy.noMeetingMatch : suggestion.appDisplayName
    }

    private func headerFacts(_ suggestion: DictionarySuggestion) -> String {
        DictionaryReviewCopy.heardTimes(suggestion.occurrenceCount)
    }

    private func sentence(_ place: DictionarySuggestionEvidence.Place) -> some View {
        Text(DictionaryWordDetailView.marked(DictionarySentence.Line(
            before: place.before, written: place.heard, after: place.after, heard: place.heard)))
            .font(TranscriberTheme.title3Semibold())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: rem(DictionaryReviewMetrics.sentenceMaxWidth), alignment: .leading)
            .accessibilityLabel(DictionaryReviewCopy.sentenceLabel(place))
    }

    @ViewBuilder
    private func sound(_ place: DictionarySuggestionEvidence.Place) -> some View {
        if place.recordingPath != nil {
            VStack(alignment: .leading, spacing: 0) {
                DictionaryReviewPlayer(place: place, playToggle: playToggle, reduceMotion: reduceMotion,
                                       audioHold: { controller.meetingAudioHold(for: place.meetingID) })
                TranscriberDivider(tone: .list)
                    .padding(.top, TranscriberTheme.spacing20)
            }
        } else {
            Text(DictionaryReviewCopy.noRecordingLine)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: - 4e. FORM

    private func form(_ suggestion: DictionarySuggestion) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            HStack(spacing: TranscriberTheme.spacing12) {
                Text(DictionaryReviewCopy.shouldBe)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: rem(DictionaryReviewMetrics.labelWidth), alignment: .leading)
                TextField("", text: $written)
                    .textFieldStyle(.plain)
                    .focused($fieldFocused)
                    .transcriberField(nil, value: written, isFocused: fieldFocused,
                                      font: TranscriberTheme.captionSemibold(),
                                      accessibilityLabel: DictionaryReviewCopy.shouldBe)
                    .onSubmit { Task { await addWord() } }
                    .frame(minWidth: rem(DictionaryReviewMetrics.fieldMinWidth),
                           idealWidth: rem(DictionaryReviewMetrics.fieldWidth),
                           maxWidth: rem(DictionaryReviewMetrics.fieldWidth))
                    .accessibilityIdentifier("dictionary.review.shouldBe")
                Text(DictionaryReviewCopy.heardTimes(suggestion.occurrenceCount))
                    .font(TranscriberTheme.metadata())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(DictionaryReviewCopy.heardTimes(suggestion.occurrenceCount))
            }
            HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing12) {
                Text(DictionaryReviewCopy.category)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: rem(DictionaryReviewMetrics.labelWidth), alignment: .leading)
                TranscriberWordFlowLayout(spacing: TranscriberTheme.spacing8) {
                    ForEach(CustomWordCategory.allCases) { option in
                        TranscriberChoiceChip(title: option.title, isChosen: category == option, gap: TranscriberStep.space8) {
                            category = category == option ? nil : option
                        }
                    }
                }
                .transcriberChoiceRow(Array(CustomWordCategory.allCases), chosen: category,
                                      clear: { category = nil }) { category = $0 }
            }
            if let evidence = openEvidence, evidence.totalMatches > 0 {
                HStack(spacing: TranscriberTheme.spacing12) {
                    Spacer()
                        .frame(width: rem(DictionaryReviewMetrics.labelWidth))
                    Toggle(DictionaryReviewCopy.fixLabel(matches: evidence.totalMatches,
                                                         meetings: evidence.meetingCount),
                           isOn: $fixMatches)
                        .toggleStyle(ZoomedCheckboxStyle(showsLabel: true))
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .accessibilityIdentifier("dictionary.review.fixAll")
                }
            }
        }
    }

    private func actions(_ suggestion: DictionarySuggestion) -> some View {
        let row = HStack(spacing: TranscriberTheme.spacing12) {
            Button {
                Task { await addWord() }
            } label: {
                TranscriberButtonLabel(DictionaryReviewCopy.addWord, leading: .check)
            }
            .buttonStyle(.transcriber(.primary))
            .disabled(isAnswering || written.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .transcriberHelp(DictionaryReviewCopy.addWord)
            .accessibilityLabel(DictionaryReviewCopy.addWord)
            Button {
                dismiss()
            } label: {
                TranscriberButtonLabel(DictionaryReviewCopy.notMistake)
            }
            .buttonStyle(.transcriber(.secondary))
            .disabled(isAnswering)
            .transcriberHelp(DictionaryReviewCopy.notMistake)
            .accessibilityLabel(DictionaryReviewCopy.notMistake)
            Button {
                deferSuggestion()
            } label: {
                TranscriberButtonLabel(DictionaryReviewCopy.later)
            }
            .buttonStyle(.transcriber(.secondary))
            .disabled(isAnswering)
            .transcriberHelp(DictionaryReviewCopy.laterHelp())
            .accessibilityLabel(DictionaryReviewCopy.laterLabel())
        }
        return HStack(spacing: TranscriberTheme.spacing12) {
            Spacer()
                .frame(width: rem(DictionaryReviewMetrics.labelWidth))
            ViewThatFits(in: .horizontal) {
                row
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    HStack(spacing: TranscriberTheme.spacing12) {
                        Button {
                            Task { await addWord() }
                        } label: {
                            TranscriberButtonLabel(DictionaryReviewCopy.addWord, leading: .check)
                        }
                        .buttonStyle(.transcriber(.primary))
                        .disabled(isAnswering || written.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        Button {
                            dismiss()
                        } label: {
                            TranscriberButtonLabel(DictionaryReviewCopy.notMistake)
                        }
                        .buttonStyle(.transcriber(.secondary))
                        .disabled(isAnswering)
                    }
                    Button {
                        deferSuggestion()
                    } label: {
                        TranscriberButtonLabel(DictionaryReviewCopy.later)
                    }
                    .buttonStyle(.transcriber(.secondary))
                    .disabled(isAnswering)
                }
            }
        }
        .accessibilityIdentifier("dictionary.review.actions")
    }

    // MARK: - 4f. ANSWERS

    private func addWord() async {
        guard let suggestion = open, !isAnswering else { return }
        let trimmed = written.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            onMessage(DictionaryReviewCopy.typeWordFirst)
            return
        }
        isAnswering = true
        defer { isAnswering = false }
        let hasMatches = (openEvidence?.totalMatches ?? 0) > 0
        let report = await controller.reviewAcceptDictionarySuggestion(
            id: suggestion.id, written: trimmed, category: category,
            fixMatches: fixMatches && hasMatches)
        if let report {
            lastFix = report.changedMeetingCount > 0 ? report : nil
            evidenceStamp &+= 1
            onMessage(DictionaryReviewCopy.addResult(report))
        } else {
            onMessage(DictionaryReviewCopy.wordCouldNotBeAdded)
        }
    }

    private func dismiss() {
        guard let suggestion = open, !isAnswering else { return }
        controller.reviewDismissDictionarySuggestion(id: suggestion.id)
        evidenceStamp &+= 1
        onMessage(DictionaryReviewCopy.dismissedMessage)
    }

    private func deferSuggestion() {
        guard let suggestion = open, !isAnswering else { return }
        controller.reviewDeferDictionarySuggestion(id: suggestion.id)
        evidenceStamp &+= 1
        onMessage(DictionaryReviewCopy.deferredMessage)
    }
}

// MARK: - 5. QUEUE ROW
/// One waiting suggestion in the queue: what was heard, what it would be written as, the
/// badge of a new word or a variant, and the meeting or app it came from with its day.
struct DictionarySuggestionRow: View {
    let suggestion: DictionarySuggestion
    let badge: DictionaryReviewBadge
    let evidence: DictionarySuggestionEvidence?
    let isSelected: Bool
    let onSelect: () -> Void
    @State private var isHovered = false
    @FocusState private var isFocused: Bool

    private var meetingTitle: String? { evidence?.place?.title ?? evidence?.matches.first?.title }
    private var dayText: String {
        if let startTime = evidence?.place?.startTime ?? evidence?.matches.first?.startTime,
           let date = MeetingBrowserLogic.parseDate(startTime) {
            return TranscriberDateFormatting.listDate(date)
        }
        if let date = MeetingBrowserLogic.parseDate(suggestion.createdAt) {
            return TranscriberDateFormatting.listDate(date)
        }
        return ""
    }

    var body: some View {
        Button(action: onSelect) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                HStack(spacing: TranscriberTheme.spacing4) {
                    Text(suggestion.observed)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .transcriberCut(suggestion.observed)
                    TranscriberIcon(.arrowRight, size: TranscriberTheme.glyphSmall, label: DictionaryReviewCopy.becomes)
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .accessibilityHidden(true)
                    Text(suggestion.replacement)
                        .font(TranscriberTheme.captionSemibold())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(suggestion.replacement)
                    Spacer(minLength: TranscriberTheme.spacing8)
                    if badge == .newWord {
                        // A new word takes the neutral accent mark, so blue stays for agent activity.
                        Text(DictionaryReviewCopy.newWord)
                            .font(TranscriberTheme.metadata())
                            .foregroundStyle(TranscriberTheme.accentText)
                            .transcriberCut(DictionaryReviewCopy.newWord)
                            .fixedSize()
                            .padding(.horizontal, TranscriberTheme.spacing6)
                            .padding(.vertical, TranscriberTheme.spacing2)
                            .background(TranscriberTheme.accentSubtle,
                                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                    } else {
                        Text(DictionaryReviewCopy.addVariant)
                            .font(TranscriberTheme.metadata())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .transcriberCut(DictionaryReviewCopy.addVariant)
                            .fixedSize()
                    }
                }
                HStack(spacing: TranscriberTheme.spacing8) {
                    Text(meetingTitle ?? (suggestion.appDisplayName.isEmpty ? "" : suggestion.appDisplayName))
                        .font(TranscriberTheme.metadata())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(meetingTitle ?? (suggestion.appDisplayName.isEmpty ? "" : suggestion.appDisplayName))
                    Spacer(minLength: TranscriberTheme.spacing8)
                    if !dayText.isEmpty {
                        Text(dayText)
                            .font(TranscriberTheme.metadata())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .monospacedDigit()
                            .transcriberCut(dayText)
                            .fixedSize()
                    }
                }
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .padding(.vertical, TranscriberTheme.spacing4)
            .frame(maxWidth: .infinity, minHeight: rem(TranscriberRowHeight.twoLine.height), alignment: .leading)
            .background(TranscriberSelectionPlate(isSelected: isSelected, isHovering: isHovered,
                                                  radius: TranscriberTheme.cornerMedium))
            .contentShape(Rectangle())
        }
        .buttonStyle(.transcriberPlain)
        .focused($isFocused)
        .focusEffectDisabled()
        .transcriberFocusRing(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium),
                              isFocused: isFocused, placement: .inside)
        .onHover { isHovered = $0 }
        .accessibilityLabel(DictionaryReviewCopy.queueLabel(
            suggestion: suggestion, badge: badge, meetingTitle: meetingTitle, day: dayText))
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
        .accessibilityIdentifier("dictionary.review.row")
    }
}

/// How far a played stretch has come. Under Reduce Motion the fill stands still, so the
/// player shows the time as text and moves nothing.
enum DictionaryReviewProgress {
    static func value(current: TimeInterval, start: TimeInterval, end: TimeInterval, reduceMotion: Bool) -> CGFloat {
        guard !reduceMotion, end > start else { return 0 }
        let value = (current - start) / (end - start)
        return CGFloat(min(max(value, 0), 1))
    }
}

// MARK: - 6. SEGMENT PLAYER
/// The identity of one player load: the place itself, so a result lands only under
/// the sentence it was read for.
enum DictionaryReviewLoadKey {
    static func make(place: DictionarySuggestionEvidence.Place) -> String {
        "\(place.meetingID)|\(place.recordingPath ?? "")|\(place.startSeconds)|\(place.endSeconds)"
    }
}

/// Plays the stretch of a kept recording that one line speaks in. The wave is the slice of
/// the recording peaks for that stretch. Under Reduce Motion the fill stands still and the
/// time still reads as text, so sound never asks for movement.
private struct DictionaryReviewPlayer: View {
    let place: DictionarySuggestionEvidence.Place
    let playToggle: Int
    let reduceMotion: Bool
    /// Keeps the audio clean up off the recording from the first read until the player lets go.
    let audioHold: () -> MeetingAudioHold

    @Environment(\.dictionaryReviewPlayerStart) private var playerStart
    @StateObject private var playback = MeetingPlaybackModel()
    @State private var peaks: [UInt8] = []
    @State private var isLoaded = false
    private let timer = Timer.publish(every: DictionaryReviewMetrics.tickInterval, on: .main, in: .common).autoconnect()

    private var segment: TimeInterval { max(place.endSeconds - place.startSeconds, 0) }
    private var progress: CGFloat {
        DictionaryReviewProgress.value(current: playback.currentTime, start: place.startSeconds,
                                       end: place.endSeconds, reduceMotion: reduceMotion)
    }

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            Button(action: togglePlay) {
                TranscriberIcon(playback.isPlaying ? .pause : .play, size: TranscriberTheme.glyphSmall)
            }
            .transcriberIconButton(help: playback.isPlaying ? DictionaryReviewCopy.pause : DictionaryReviewCopy.play, size: .regular, tone: .secondary)
            .disabled(!isLoaded)
            .accessibilityLabel(playback.isPlaying ? DictionaryReviewCopy.pauseSentence : DictionaryReviewCopy.playSentence)
            .accessibilityValue(playback.isPlaying ? DictionaryReviewCopy.playing : DictionaryReviewCopy.paused)
            if peaks.isEmpty {
                plainBar
            } else {
                RecordingWaveformView(
                    peaks: peaks, progress: progress, duration: segment,
                    onSeek: { fraction in
                        playback.seek(toTime: place.startSeconds + Double(fraction) * segment)
                    })
                .frame(minHeight: rem(TranscriberControlSize.regular.height))
            }
            Text(MeetingPlayerLayout.formatTime(segment))
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .monospacedDigit()
                .fixedSize()
                .accessibilityLabel(DictionaryReviewCopy.length(MeetingPlayerLayout.formatTime(segment)))
        }
        .task(id: DictionaryReviewLoadKey.make(place: place)) {
            await load()
        }
        .onChange(of: playToggle) { _, _ in
            togglePlay()
        }
        .onReceive(timer) { _ in
            playback.tick()
            if playback.isPlaying, playback.currentTime >= place.endSeconds {
                playback.toggle()
            }
        }
        .onDisappear {
            playback.unload()
        }
    }

    private var plainBar: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                    .fill(TranscriberTheme.surfacePrimary)
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                    .fill(MeetingPlayerLayout.playedInk)
                    .frame(width: proxy.size.width * progress)
            }
        }
        .frame(height: rem(TranscriberControlSize.compact.height))
        .accessibilityHidden(true)
    }

    private func togglePlay() {
        guard isLoaded else { return }
        if !playback.isPlaying,
           playback.currentTime < place.startSeconds || playback.currentTime >= place.endSeconds {
            playback.seek(toTime: place.startSeconds)
        }
        playback.toggle()
    }

    @MainActor
    private func load() async {
        playback.unload()
        peaks = []
        isLoaded = false
        guard let path = place.recordingPath, !path.isEmpty else { return }
        let url = URL(fileURLWithPath: path)
        let buckets = DictionaryReviewMetrics.peakBuckets
        let hold = audioHold()
        let loaded = try? await Task.detached(priority: .utility) {
            try RecordingWaveformData.load(from: url, bucketCount: buckets)
        }.value
        // A load for a place outside the shown sentence drops its result, so a
        // slower earlier load never draws or plays under a later sentence.
        guard !Task.isCancelled else { return }
        if let loaded {
            peaks = loaded.slice(from: place.startSeconds, to: place.endSeconds)
        }
        do {
            try playback.load(url: url, hold: hold)
            let share = Double(min(max(playerStart ?? 0, 0), 1))
            playback.seek(toTime: place.startSeconds + share * segment)
            isLoaded = true
        } catch {
            isLoaded = false
        }
    }
}
