// ───────────────────────────────────────────────────────────────
// MODULE: Chat Note Suggestion
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One line taken from a chat answer waits in the meeting note until the person
// decides. The line stands outside the note text, so copies, exports and search
// read the note without it, and only an explicit keep writes it into My notes.
import SwiftUI
import TranscriberCore

// MARK: - 1. SUGGESTION LOGIC
/// The pure rules of a line taken from an answer: which meetings it may enter,
/// the words it carries, and the words it becomes in My notes once kept.
enum ChatNoteSuggestionLogic {
    /// What the answer actions offer for a turn: nothing, a press that waits in
    /// a note, or the standing word for a line already waiting.
    enum ButtonState: Equatable {
        case hidden, available, pending
    }

    /// The meetings an answer draws on, in citation order without repeats.
    /// A cited meeting the choices do not list still stands, under the
    /// title the answer cited it with, so the choice never goes missing.
    static func targetMeetings(of turn: MeetingChatTurn, choices: [MeetingChatSourceChoice]) -> [MeetingChatSourceChoice] {
        var seen = Set<Int64>()
        var result: [MeetingChatSourceChoice] = []
        for citation in turn.citations where seen.insert(citation.meetingID).inserted {
            if let choice = choices.first(where: { $0.id == citation.meetingID }) {
                result.append(choice)
            } else {
                result.append(MeetingChatSourceChoice(id: citation.meetingID, title: citation.title,
                                                      startDate: citation.startDate, folderID: nil))
            }
        }
        return result
    }

    /// The state of the Into a note control for one turn.
    static func buttonState(of turn: MeetingChatTurn, choices: [MeetingChatSourceChoice]) -> ButtonState {
        if turn.suggestion?.state == .pending { return .pending }
        guard turn.state == .completed, turn.originalAnswer != nil,
              !planText(from: turn.originalAnswer ?? "").isEmpty,
              !targetMeetings(of: turn, choices: choices).isEmpty else { return .hidden }
        return .available
    }

    /// The answer as plain note words: citation marks dropped, links reduced to
    /// their words, and no leading or trailing blank lines.
    static func planText(from answer: String) -> String {
        let shown = MeetingChatClient.displayText(answer)
            .replacingOccurrences(of: #"\[\[[^\]]+\]\]"#, with: "", options: .regularExpression)
        let lines = shown.components(separatedBy: "\n").map {
            $0.trimmingCharacters(in: .whitespaces)
        }
        return lines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The pending line a press makes for one chosen meeting. The time is the
    /// first cited passage of that meeting, and the kind is the kind the answer
    /// named, carried only when it named one.
    static func suggestion(for turn: MeetingChatTurn, meetingID: Int64) -> MeetingChatSuggestion? {
        guard turn.state == .completed, let answer = turn.originalAnswer else { return nil }
        let text = planText(from: answer)
        guard !text.isEmpty, turn.citations.contains(where: { $0.meetingID == meetingID }) else { return nil }
        let source = turn.citations.first { $0.meetingID == meetingID }
        let seconds = source?.timestamp.flatMap { TranscriptTimeBase.seconds(ofStamp: $0) }
        return MeetingChatSuggestion(
            turnID: turn.id, meetingID: meetingID, text: text, kind: turn.answerKind,
            timestamp: seconds.map { ContextRailModel.clockLabel(seconds: TimeInterval($0), padMinutes: true) },
            sourceSeconds: seconds.map { Int($0) }, state: .pending)
    }

    /// The line as it stands in My notes once kept: its kind before it in the
    /// card's own spelling, and its source time as a time link where the
    /// passage carries one.
    static func noteLine(_ suggestion: MeetingChatSuggestion) -> String {
        var line = suggestion.text.trimmingCharacters(in: .whitespacesAndNewlines)
        if let kind = suggestion.kind, !kind.isEmpty {
            line = "**\(kind)** · \(line)"
        }
        if let seconds = suggestion.sourceSeconds, let timestamp = suggestion.timestamp {
            line += " [\(timestamp)](#t=\(seconds))"
        } else if let timestamp = suggestion.timestamp {
            line += " [\(timestamp)]"
        }
        return line
    }

    /// The notes with the line on its own paragraph below everything typed so
    /// far, unsaved words included, because the base stands as given.
    static func appending(line: String, to notes: String) -> String {
        var base = notes
        while base.hasSuffix("\n") || base.hasSuffix("\r") { base.removeLast() }
        return base.isEmpty ? line + "\n" : base + "\n\n" + line + "\n"
    }

    /// Whether the kept line already stands in the notes, so a keep that
    /// follows a failed marking writes nothing a second time. Whole lines are
    /// compared by their words: the block marks of a list, a heading, a quote
    /// and a task, the outer pipes of a table row and inline marks do not count,
    /// because the notes editor may write the line back in that form.
    static func alreadyInNotes(line: String, in notes: String) -> Bool {
        let wanted = canonicalLines(line)
        guard !wanted.isEmpty else { return false }
        let present = Set(canonicalLines(notes))
        return wanted.allSatisfy { present.contains($0) }
    }

    /// The words of the text line by line, with block marks and inline marks taken away.
    private static func canonicalLines(_ text: String) -> [String] {
        text.components(separatedBy: "\n").map(canonicalLine).filter { !$0.isEmpty }
    }

    private static func canonicalLine(_ raw: String) -> String {
        var line = raw.trimmingCharacters(in: .whitespaces)
        if line.hasPrefix("|") { line.removeFirst(); line = line.trimmingCharacters(in: .whitespaces) }
        if line.hasSuffix("|") { line.removeLast(); line = line.trimmingCharacters(in: .whitespaces) }
        var changed = true
        while changed {
            changed = false
            if let rest = strippingBlockMark(line) {
                line = rest
                changed = true
            }
        }
        let linked = NotesColorMarkup.removing(from: line).replacingOccurrences(of: #"\[([^\]]*)\]\([^)]*\)"#, with: "$1", options: .regularExpression)
        let unmarked = linked
            .replacingOccurrences(of: "**", with: "")
            .replacingOccurrences(of: "__", with: "")
            .replacingOccurrences(of: "`", with: "")
        return unmarked.components(separatedBy: CharacterSet.whitespaces).filter { !$0.isEmpty }.joined(separator: " ")
    }

    /// The line without one leading block mark, or nil when the line carries none.
    private static func strippingBlockMark(_ line: String) -> String? {
        if line.hasPrefix(">") {
            return String(line.dropFirst()).trimmingCharacters(in: .whitespaces)
        }
        if line.hasPrefix("#") {
            let hashes = line.prefix(while: { $0 == "#" })
            let rest = line.dropFirst(hashes.count)
            if rest.hasPrefix(" ") {
                return rest.trimmingCharacters(in: .whitespaces)
            }
            return nil
        }
        for marker in ["- ", "* ", "+ "] where line.hasPrefix(marker) {
            return String(line.dropFirst(marker.count))
        }
        for marker in ["[ ] ", "[x] ", "[X] "] where line.hasPrefix(marker) {
            return String(line.dropFirst(marker.count))
        }
        let digits = line.prefix(while: { $0.isNumber })
        if !digits.isEmpty {
            let rest = line.dropFirst(digits.count)
            if rest.hasPrefix(". ") || rest.hasPrefix(") ") {
                return String(rest.dropFirst(2))
            }
        }
        return nil
    }

    /// What VoiceOver reads for the card: its origin, its waiting state and the
    /// line with its time.
    static func spoken(_ suggestion: MeetingChatSuggestion) -> String {
        ChatCopy.NoteSuggestion.spoken(kind: suggestion.kind, text: suggestion.text, timestamp: suggestion.timestamp)
    }

    /// The first line of the suggestion's text, clipped for a control's name.
    static func preview(_ suggestion: MeetingChatSuggestion) -> String {
        let first = suggestion.text.split(whereSeparator: \.isNewline).first.map(String.init)?
            .trimmingCharacters(in: .whitespaces) ?? ""
        guard first.count > 120 else { return first }
        return String(first.prefix(120)) + "…"
    }

    /// What VoiceOver reads on the keep control, naming the line it acts on.
    static func keepLabel(_ suggestion: MeetingChatSuggestion) -> String {
        ChatCopy.NoteSuggestion.keepLabel(preview(suggestion))
    }

    /// What VoiceOver reads on the discard control, naming the line it acts on.
    static func discardLabel(_ suggestion: MeetingChatSuggestion) -> String {
        ChatCopy.NoteSuggestion.discardLabel(preview(suggestion))
    }
}

/// The sizes of the suggestion card that no theme role names.
enum ChatNoteSuggestionMetrics {
    /// The most height the waiting cards take beside the notes before they scroll.
    static let stackMaximumHeight: CGFloat = 180
}

// MARK: - 2. INTO A NOTE BUTTON
/// The quiet pill that says a line already waits. It presses nothing, because
/// the card in the note carries the decision.
private struct ChatPendingReviewPill: View {
    var body: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            TranscriberIcon(.fileText, size: TranscriberTheme.glyphSmall)
                .accessibilityHidden(true)
            Text(ChatCopy.NoteSuggestion.pendingReview)
                .font(TranscriberTheme.metadata())
        }
        .foregroundStyle(TranscriberTheme.textPrimary)
        .padding(.horizontal, TranscriberTheme.spacing4)
        .padding(.vertical, TranscriberTheme.spacing4)
        .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ChatCopy.NoteSuggestion.pendingReview)
    }
}

/// The action under a finished answer that lifts one line of it into the note
/// as a waiting suggestion. One source meeting takes the press itself, several
/// open the meeting menu first, and none draws nothing.
struct ChatIntoNoteButton: View {
    let state: ChatNoteSuggestionLogic.ButtonState
    let meetings: [MeetingChatSourceChoice]
    var itemID = "chat.intoNote"
    let onChoose: (Int64) -> Void

    var body: some View {
        switch state {
        case .hidden:
            EmptyView()
        case .pending:
            ChatPendingReviewPill()
        case .available:
            if meetings.count == 1, let meeting = meetings.first {
                Button { onChoose(meeting.id) } label: {
                    TranscriberButtonLabel(ChatCopy.NoteSuggestion.intoANote, leading: .fileText)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .transcriberHelp(ChatCopy.NoteSuggestion.waitInNoteForReview(meeting.title))
                .accessibilityLabel(ChatCopy.NoteSuggestion.intoANoteFor(meeting.title))
            } else if meetings.count > 1 {
                TranscriberMenuTrigger(itemID: itemID, title: ChatCopy.NoteSuggestion.intoANote, sections: [menuSection],
                                       help: ChatCopy.NoteSuggestion.waitInANote, variant: .list, kind: .secondary) {
                    TranscriberButtonLabel(ChatCopy.NoteSuggestion.intoANote, leading: .fileText, trailing: .caretDown)
                }
                .accessibilityLabel(ChatCopy.NoteSuggestion.intoANote)
                .accessibilityHint(ChatCopy.NoteSuggestion.chooseMeetingHint)
            }
        }
    }

    private var menuSection: TranscriberActionSection {
        TranscriberActionSection(id: "into-note-meetings", title: ChatCopy.NoteSuggestion.intoANote, actions: meetings.map { meeting in
            TranscriberAction(id: "into-note-\(meeting.id)", title: meeting.title, symbol: "waveform") {
                onChoose(meeting.id)
            }
        })
    }
}

// MARK: - 3. SUGGESTION CARD
/// One waiting line in the meeting note: where it came from in the head, the
/// line with its time under it, and the two buttons that decide it. The card
/// stands below the notes editor and belongs to no note text.
struct ChatNoteSuggestionCard: View {
    let suggestion: MeetingChatSuggestion
    /// Why a keep failed to save, spoken under the line while the card stays.
    var errorMessage: String? = nil
    let onKeep: () -> Void
    let onDiscard: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            HStack(spacing: TranscriberTheme.spacing8) {
                fromChatChip
                Spacer(minLength: TranscriberTheme.spacing8)
                ChatPendingReviewPill()
            }
            Text(line)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(ChatNoteSuggestionLogic.spoken(suggestion))
            if let errorMessage {
                Text(errorMessage)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.warningText)
                    .fixedSize(horizontal: false, vertical: true)
            }
            HStack(spacing: TranscriberTheme.spacing8) {
                Button(action: onKeep) {
                    TranscriberButtonLabel(ChatCopy.NoteSuggestion.keep, leading: .check)
                }
                .buttonStyle(.transcriber(.primary, size: .regular))
                .transcriberHelp(ChatCopy.NoteSuggestion.addToMyNotesHelp)
                .accessibilityLabel(ChatNoteSuggestionLogic.keepLabel(suggestion))
                Button(action: onDiscard) {
                    TranscriberButtonLabel(ChatCopy.NoteSuggestion.discard, leading: .x)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .transcriberHelp(ChatCopy.NoteSuggestion.removeLineHelp)
                .accessibilityLabel(ChatNoteSuggestionLogic.discardLabel(suggestion))
                Spacer(minLength: 0)
            }
        }
        .padding(TranscriberTheme.spacing16)
        .background(TranscriberTheme.backgroundRaised, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
    }

    /// The head chip naming the line's origin, in a surface tone because the
    /// card asks for a decision, not an alert.
    private var fromChatChip: some View {
        HStack(spacing: TranscriberTheme.spacing4) {
            TranscriberIcon(.sparkle, size: TranscriberTheme.glyphSmall)
                .accessibilityHidden(true)
            Text(ChatCopy.NoteSuggestion.fromChat)
                .font(TranscriberTheme.metadata())
        }
        .foregroundStyle(TranscriberTheme.textSecondary)
        .padding(.horizontal, TranscriberTheme.spacing6)
        .padding(.vertical, TranscriberTheme.spacing2)
        .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .accessibilityHidden(true)
    }

    /// The line with its kind bold before it and its source time as a plate
    /// after it, the way the answer's own marks stand.
    private var line: AttributedString {
        var result = AttributedString()
        if let kind = suggestion.kind, !kind.isEmpty {
            var bold = AttributedString(kind)
            bold.font = TranscriberTheme.calloutMedium()
            result.append(bold)
            result.append(AttributedString(" · "))
        }
        let text = (try? AttributedString(markdown: suggestion.text,
                                          options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)))
            ?? AttributedString(suggestion.text)
        result.append(text)
        if let timestamp = suggestion.timestamp {
            var plate = AttributedString("\u{00A0}\(timestamp)\u{00A0}")
            plate.font = TranscriberTheme.metadata()
            plate.foregroundColor = TranscriberTheme.textSecondary
            plate.backgroundColor = TranscriberTheme.surfacePrimary
            result.append(plate)
        }
        return result
    }
}

// MARK: - 4. SUGGESTION STACK
/// Every waiting line of the shown meeting in the order the lines were made.
/// The stack scrolls inside its own bounded height on a page that does not
/// scroll as a whole, so five cards never push the notes away there.
struct ChatNoteSuggestionStack: View {
    let suggestions: [MeetingChatSuggestion]
    /// Why a keep failed to save, by the turn of the card it belongs to.
    var errorMessages: [UUID: String] = [:]
    var scrollsWithPage = false
    let onKeep: (MeetingChatSuggestion) -> Void
    let onDiscard: (MeetingChatSuggestion) -> Void

    var body: some View {
        // On a page that scrolls as a whole the cards take their height in the
        // page, so the editor keeps its whole-page height at small windows and
        // zoom steps. On a page that does not, the stack keeps its own bounded
        // height and scrolls inside it.
        if scrollsWithPage {
            cards
        } else {
            ScrollView {
                cards
            }
            .scrollBounceBehavior(.basedOnSize)
            .frame(maxHeight: rem(ChatNoteSuggestionMetrics.stackMaximumHeight))
        }
    }

    private var cards: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            ForEach(suggestions, id: \.turnID) { suggestion in
                ChatNoteSuggestionCard(suggestion: suggestion,
                                       errorMessage: errorMessages[suggestion.turnID],
                                       onKeep: { onKeep(suggestion) },
                                       onDiscard: { onDiscard(suggestion) })
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(ChatCopy.NoteSuggestion.suggestionsFromChat)
    }
}
