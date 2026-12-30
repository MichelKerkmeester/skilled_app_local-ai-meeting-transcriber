// ───────────────────────────────────────────────────────────────
// MODULE: Chat Answer Parts
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The parts under one answer that every chat surface draws the same way: the steps the
// answer ran, the actions under the newest answer and its follow-up questions. A chat
// docked beside a meeting draws the same parts at its own width, so they take no width of
// their own and read no surface state.
import SwiftUI
import TranscriberCore

// MARK: - 1. STEP LOGIC
/// Turns the live tool activities and the finished coverage of one turn into the steps its
/// answer shows. Only steps the app really ran appear: one per tool activity, in order,
/// plus the writing step while an answer streams. Counts come from the tool results stored
/// on the activities and from the turn's coverage, never from a guess.
enum ChatPageStepLogic {
    static func steps(fromActivities activities: [MeetingChatActivity], coverage: MeetingChatCoverage?, isPending: Bool) -> [MeetingChatStep] {
        var steps = activities.map { activity in
            MeetingChatStep(title: stepTitle(of: activity, coverage: coverage), detail: stepDetail(of: activity, coverage: coverage), state: stepState(of: activity.state))
        }
        if isPending, steps.last?.state != .running {
            steps.append(.init(title: ChatCopy.AnswerParts.writingTitle, state: .running))
        }
        return steps
    }

    /// The steps a finished turn shows: the ones stored with it, or the live activities while
    /// its own turn is the active one. An older answer without stored steps shows none.
    static func steps(for turn: MeetingChatTurn, activities: [MeetingChatActivity], isActivityTurn: Bool) -> [MeetingChatStep] {
        if let stored = turn.steps, !stored.isEmpty { return stored }
        guard isActivityTurn else { return [] }
        return steps(fromActivities: activities, coverage: turn.coverage, isPending: turn.state.isPending)
    }

    /// The step's title with its count when the turn's coverage holds one: the meetings the
    /// search covered and the meetings the read brought into the source packet. A step
    /// without a held count keeps its plain title.
    static func stepTitle(of activity: MeetingChatActivity, coverage: MeetingChatCoverage?) -> String {
        switch activity.title {
        case "Search history":
            if let count = coverage?.eligibleMeetingCount, count > 0 { return ChatCopy.AnswerParts.searchedMeetings(count) }
            return ChatCopy.AnswerParts.searchedMeetingsPlain
        case "Read history":
            if let count = coverage?.evidenceMeetingCount, count > 0 { return ChatCopy.AnswerParts.readMeetings(count) }
            return ChatCopy.AnswerParts.readMeetingsPlain
        default: return activity.title
        }
    }

    /// The citations a tool result really read: the passages its evidence holds that the
    /// evidence before it did not, never a meeting the packet already carried. Passages
    /// already recorded stay recorded, so a meeting read twice stands once in order.
    static func readCitations(addedBy result: MeetingChatEvidence, before current: MeetingChatEvidence,
                              recorded: Set<String>) -> (citations: [MeetingChatCitation], passageIDs: Set<String>) {
        let known = Set(current.passages.map(\.id)).union(recorded)
        var fresh: [MeetingChatCitation] = []
        var ids = recorded
        for passage in result.passages where !known.contains(passage.id) {
            fresh.append(passage.citation)
            ids.insert(passage.id)
        }
        return (fresh, ids)
    }

    static func stepDetail(of activity: MeetingChatActivity, coverage: MeetingChatCoverage?) -> String? {
        var parts: [String] = []
        if !activity.detail.isEmpty { parts.append(activity.detail) }
        if let output = activity.output, !output.isEmpty { parts.append(output) }
        let joined = parts.joined(separator: " · ")
        if joined.isEmpty {
            if let coverage, coverage.evidenceMeetingCount > 0 {
                return ChatCopy.AnswerParts.meetingsUsed(evidence: coverage.evidenceMeetingCount, eligible: coverage.eligibleMeetingCount)
            }
            return nil
        }
        return joined
    }

    static func stepState(of state: MeetingChatActivity.State) -> MeetingChatStep.State {
        switch state {
        case .running: .running
        case .completed: .done
        case .failed, .cancelled: .failed
        }
    }

    /// What VoiceOver reads for one step, with its state said plainly.
    static func spoken(_ step: MeetingChatStep) -> String {
        let state: String
        switch step.state {
        case .done: state = ChatCopy.AnswerParts.stateDone
        case .running: state = ChatCopy.AnswerParts.stateRunning
        case .failed: state = ChatCopy.AnswerParts.stateFailed
        }
        var parts = [step.title, state]
        if let detail = step.detail, !detail.isEmpty { parts.append(detail) }
        return parts.joined(separator: ", ")
    }

    /// Whether a new answer may replace the old one without asking: only a turn with no
    /// edited draft can be tried again at once.
    static func needsConfirmation(turn: MeetingChatTurn) -> Bool { turn.editableDraft != nil }

    /// Whether the newest answer shows its actions and follow-ups: a finished answer, or a
    /// stopped or failed one keeping its Try again. Older finished answers show neither.
    static func showsNewestActions(turn: MeetingChatTurn, isNewest: Bool) -> Bool {
        guard isNewest, !turn.state.isPending else { return false }
        return turn.originalAnswer != nil || turn.state == .stopped || turn.state == .failed
    }
}

// MARK: - 2. STEP LIST
/// The steps of one answer as a list: a check for each done step, a spinner for the running
/// one and a warning for a failed one. Reduce Motion stills the spinner. Framed, the list
/// stands in its own bordered box, as the page draws it while an answer streams.
struct ChatStepListView: View {
    let steps: [MeetingChatStep]
    /// Draws the raised bordered box around the list instead of plain rows.
    var framed = false

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        list
        .padding(framed ? TranscriberTheme.spacing12 : 0)
        .background(framed ? TranscriberTheme.backgroundRaised : Color.clear,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .stroke(framed ? TranscriberTheme.surfaceBorder : Color.clear, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        )
    }

    private var list: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                ChatStepRow(step: step, joinsNext: index < steps.count - 1)
            }
        }
        .accessibilityElement(children: .contain)
    }
}

/// One step row: its glyph in a column the next step's glyph joins with a thin line. A
/// done step stands in the secondary ink with a green check in a ring; only the running
/// step stands white, with its spinner in the same column. Reduce Motion stills the spinner.
private struct ChatStepRow: View {
    /// The side of the check inside a done step's ring, in unzoomed points.
    private static let checkSide: CGFloat = 11

    let step: MeetingChatStep
    /// True when another step follows, so this glyph joins the next one with a line.
    let joinsNext: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var textHeight: CGFloat = 0

    private var titleInk: Color {
        step.state == .running ? TranscriberTheme.textPrimary : TranscriberTheme.textRow
    }

    var body: some View {
        HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
            VStack(spacing: 0) {
                stepGlyph
                    .frame(width: ChatAnswerPartsMetrics.stepSide, height: ChatAnswerPartsMetrics.stepSide)
                if joinsNext {
                    TranscriberDivider(orientation: .vertical, tone: .list)
                        .frame(height: TranscriberTheme.spacing12 + max(0, textHeight - ChatAnswerPartsMetrics.stepSide))
                }
            }
            .frame(width: ChatAnswerPartsMetrics.stepSide)
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(step.title)
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(titleInk)
                    .lineLimit(nil)
                if let detail = step.detail, !detail.isEmpty {
                    Text(detail)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(step.state == .running ? TranscriberTheme.textRow : TranscriberTheme.textTertiary)
                        .lineLimit(nil)
                }
            }
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { textHeight = $0 }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ChatPageStepLogic.spoken(step))
    }

    @ViewBuilder
    private var stepGlyph: some View {
        switch step.state {
        case .done:
            ZStack {
                Circle()
                    .stroke(TranscriberTheme.successText, lineWidth: ChatAnswerPartsMetrics.checkStroke)
                TranscriberIcon(.check, size: rem(Self.checkSide))
                    .foregroundStyle(TranscriberTheme.successText)
            }
            .accessibilityHidden(true)
        case .failed:
            TranscriberIcon(.warningCircle, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.warningText)
                .accessibilityHidden(true)
        case .running:
            if reduceMotion {
                TranscriberIcon(.circleNotch, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
            } else {
                ProgressView().transcriberSpinner()
                    .accessibilityHidden(true)
            }
        }
    }
}

// MARK: - 3. ANSWER ACTIONS
/// The actions under the newest finished answer: Copy and Try again, in one quiet group.
/// Try again replaces the answer, so a turn holding an edited draft asks first.
struct ChatAnswerActionsView: View {
    let turn: MeetingChatTurn
    let isEnabled: Bool
    let onCopy: () -> Void
    let onRetry: () -> Void

    @State private var confirmingRetry = false

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Button(action: onCopy) {
                TranscriberButtonLabel(ChatCopy.AnswerParts.copy, leading: .copy)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .transcriberHelp(ChatCopy.AnswerParts.copyAnswer)
            .accessibilityLabel(ChatCopy.AnswerParts.copyAnswer)
            Button(action: retry) {
                TranscriberButtonLabel(ChatCopy.ChatPopoverCopy.tryAgain, leading: .arrowClockwise)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .disabled(!isEnabled)
            .transcriberHelp(ChatCopy.ChatPopoverCopy.tryAgain)
            .accessibilityLabel(ChatCopy.ChatPopoverCopy.tryAgain)
        }
        .transcriberDialog(isPresented: $confirmingRetry, title: ChatCopy.AnswerParts.tryAgainQuestion,
                           message: ChatCopy.AnswerParts.retryReplacementMessage, actions: [
            .init(title: ChatCopy.ChatPopoverCopy.tryAgain) { onRetry() },
            .cancel(ChatCopy.Common.cancel),
        ])
    }

    private func retry() {
        if ChatPageStepLogic.needsConfirmation(turn: turn) {
            confirmingRetry = true
        } else {
            onRetry()
        }
    }
}

// MARK: - 4. FOLLOW-UPS
/// Up to two follow-up questions under the newest answer. A press puts the question in the
/// field and sends nothing. An answer without follow-ups draws none.
struct ChatFollowUpsView: View {
    let followUps: [String]
    let onChoose: (String) -> Void

    var body: some View {
        if !ChatPageStepLogic.followUpsShown(followUps).isEmpty {
            HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
                ForEach(ChatPageStepLogic.followUpsShown(followUps), id: \.self) { question in
                    Button { onChoose(question) } label: {
                        // The question wraps inside its button instead of ending in an
                        // ellipsis, so the whole words stand at every column width.
                        Text(question)
                            .font(TranscriberTheme.caption())
                            .multilineTextAlignment(.leading)
                            .transcriberCut(question, lines: 2)
                            .padding(.horizontal, TranscriberTheme.spacing10)
                            .padding(.vertical, TranscriberTheme.spacing4)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                    .transcriberHelp(question)
                    .accessibilityLabel(question)
                    .accessibilityHint(ChatCopy.AnswerParts.followUpHint)
                }
            }
        }
    }
}

extension ChatPageStepLogic {
    /// The follow-ups an answer shows: at most two, each one line and clipped, as stored.
    static func followUpsShown(_ followUps: [String]?) -> [String] {
        guard let followUps else { return [] }
        return Array(followUps.prefix(2)).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
    }
}

private enum ChatAnswerPartsMetrics {
    static var checkStroke: CGFloat { rem(1.25) }
    /// The numbered circle of a step, and the column its connector runs in.
    static var stepSide: CGFloat { rem(20) }
}
