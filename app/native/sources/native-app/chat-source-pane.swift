// ───────────────────────────────────────────────────────────────
// MODULE: Chat Source Pane
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The sources of the newest answer at the trailing edge of the Chat page: one card per
// source meeting, numbered as the answer cites them, and under the cards the chosen
// passage with its speaker, its place in the recording and Play and Open. The same pane
// serves a chat docked beside a meeting, so it asks its host for the meeting record, the
// Open action and the chosen citation instead of reading a surface of its own.
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. SOURCE LOGIC
/// The pure rules of the source pane: where a cited passage sits in its recording, when
/// Play and a time may show, and how the chosen passage moves with the arrow keys.
enum ChatPageSourceLogic {
    /// The place in the recording a source names, through the same place math the
    /// transcript uses. Nil for a source from notes or a title, for a passage without a
    /// stamp, and when the meeting record is gone.
    static func recordingPlace(of citation: MeetingChatCitation, in meeting: MeetingRecord?) -> TimeInterval? {
        guard citation.kind == .transcript, let timestamp = citation.timestamp,
              let seconds = TranscriptTimeBase.seconds(ofStamp: timestamp), let meeting else { return nil }
        return TranscriptPlayback.place(ofSourceTime: TimeInterval(seconds), in: meeting)
    }

    /// The shown time of a source: its place in the recording as a clock reads it. Nil
    /// wherever there is no place to show.
    static func timeLabel(of citation: MeetingChatCitation, in meeting: MeetingRecord?) -> String? {
        guard let place = recordingPlace(of: citation, in: meeting) else { return nil }
        return ContextRailModel.clockLabel(seconds: place, padMinutes: true)
    }

    /// Whether Play may show: a transcript passage with a stamp, in a meeting whose saved
    /// recording is on disk. A meeting without a recording shows neither Play nor a time.
    static func showsPlay(of citation: MeetingChatCitation, lengthSeconds: Double?, hasRecordingFile: Bool) -> Bool {
        citation.kind == .transcript && citation.timestamp != nil && (lengthSeconds ?? 0) > 0 && hasRecordingFile
    }

    /// Whether a time may show next to the date: the meeting has a recording and the passage
    /// has a place in it.
    static func showsTime(of citation: MeetingChatCitation, lengthSeconds: Double?, in meeting: MeetingRecord?) -> Bool {
        (lengthSeconds ?? 0) > 0 && recordingPlace(of: citation, in: meeting) != nil
    }

    /// The length words under a meeting title, such as "25 min". Nil without a recording.
    static func lengthLabel(seconds: Double?) -> String? {
        guard let seconds, seconds > 0 else { return nil }
        let minutes = Int((seconds / 60).rounded())
        guard minutes > 0 else { return nil }
        if minutes < 60 { return ChatCopy.SourcePane.minutes(minutes) }
        let hours = minutes / 60
        let rest = minutes % 60
        return rest == 0 ? ChatCopy.SourcePane.hours(hours) : ChatCopy.SourcePane.hoursMinutes(hours, rest)
    }

    /// The speaker a transcript excerpt names and the words after it. The stamp the passage
    /// carries is dropped. A passage with no short name before its first colon is all quote.
    static func speakerAndQuote(_ excerpt: String) -> (name: String?, quote: String) {
        var text = excerpt
        if text.hasPrefix("["), let close = text.firstIndex(of: "]") {
            text = String(text[text.index(after: close)...]).trimmingCharacters(in: .whitespaces)
        }
        guard let colon = text.range(of: ": "), colon.lowerBound > text.startIndex,
              text.distance(from: text.startIndex, to: colon.lowerBound) <= 40,
              !text[text.startIndex..<colon.lowerBound].contains(where: \.isNewline)
        else { return (nil, excerpt.trimmingCharacters(in: .whitespacesAndNewlines)) }
        let name = String(text[text.startIndex..<colon.lowerBound])
        let quote = String(text[colon.upperBound...]).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.trimmingCharacters(in: .whitespaces).isEmpty, !quote.isEmpty else {
            return (nil, excerpt.trimmingCharacters(in: .whitespacesAndNewlines))
        }
        return (name, quote)
    }

    /// The citation the arrow keys choose next among the flattened passages, stopping at
    /// either end. Nil chooses the first.
    static func movedKey(current: String?, in citations: [MeetingChatCitation], down: Bool) -> String? {
        guard !citations.isEmpty else { return nil }
        let index = current.flatMap { key in citations.firstIndex { $0.sourceKey == key } } ?? 0
        let next = down ? min(index + 1, citations.count - 1) : max(index - 1, 0)
        return citations[next].sourceKey
    }

    /// What VoiceOver reads for a source card: its numbers, title, date and time, and that
    /// it is the chosen one. While an answer is written the card carries no number yet, so
    /// its spoken name is its title, date and place.
    static func spokenCard(group: MeetingChatSourceGroup, isSelected: Bool, timeLabel: String?) -> String {
        let numbers = group.passages.map(\.number).map(String.init).joined(separator: ", ")
        var parts = [ChatCopy.SourcePane.sourceNumbers(numbers), group.title, TranscriberDateFormatting.listDate(group.startDate)]
        if let timeLabel { parts.append(timeLabel) }
        if isSelected { parts.append(ChatCopy.SourcePane.selected) }
        return parts.joined(separator: ", ")
    }

    static func spokenPendingCard(group: MeetingChatSourceGroup, timeLabel: String?) -> String {
        var parts = [group.title, TranscriberDateFormatting.listDate(group.startDate)]
        if let timeLabel { parts.append(timeLabel) }
        parts.append(ChatCopy.SourcePane.read)
        return parts.joined(separator: ", ")
    }

    /// The title size of a source card, in unzoomed points: one step under the callout, so
    /// the longest source titles stand whole in the pane at the narrowest pane width.
    static let cardTitleSize: CGFloat = TranscriberStep.text13

    /// Whether a title stands whole in a source card of `cardWidth` drawn points: the glyph,
    /// its gap and the number plate take their room, and the title may take the rest. The
    /// width is measured in the card's own face, medium at `cardTitleSize`. All lengths
    /// are drawn points at `scale`.
    static func titleFits(_ title: String, cardWidth: CGFloat, scale: CGFloat = TranscriberTheme.zoom.factor) -> Bool {
        func step(_ points: CGFloat) -> CGFloat { points * scale }
        let room = cardWidth - step(10) * 2 - step(ChatRecordingFileGlyph.outlineSize.width)
            - step(6) - step(20) - step(2)
        // token-exempt(fontCall): the fit check measures titles in the system face at the card size
        let font = NSFont.systemFont(ofSize: step(cardTitleSize), weight: .medium)
        return (title as NSString).size(withAttributes: [.font: font]).width <= room
    }
}

// MARK: - 1B. RECORDING FILE GLYPH
/// The glyph of a recording file: a thin document outline, about 26 wide and 32 high in
/// unzoomed points, with the five sound bars of its waveform inside it in the secondary
/// ink. The scope and source cards draw every meeting with it.
struct ChatRecordingFileGlyph: View {
    /// The outline's size in unzoomed points, so a card can measure the room it takes.
    static let outlineSize = CGSize(width: 26, height: 32)

    var body: some View {
        ZStack {
            documentOutline
            HStack(alignment: .center, spacing: TranscriberTheme.spacing2) {
                ForEach([7, 12, 17, 11, 14], id: \.self) { height in
                    Rectangle()
                        .fill(TranscriberTheme.textLabel)
                        .frame(width: TranscriberTheme.spacing2, height: rem(CGFloat(height)))
                }
            }
            .offset(y: TranscriberTheme.spacing3)
        }
        .frame(width: rem(Self.outlineSize.width), height: rem(Self.outlineSize.height))
        .accessibilityHidden(true)
    }

    /// The document's edge with its folded corner, stroked in the secondary ink.
    private var documentOutline: some View {
        let drawnWidth = rem(Self.outlineSize.width)
        let drawnHeight = rem(Self.outlineSize.height)
        let ink = TranscriberTheme.textLabel
        return ZStack {
            Path { path in
                path.move(to: CGPoint(x: drawnWidth * 0.05, y: drawnHeight * 0.03))
                path.addLine(to: CGPoint(x: drawnWidth * 0.62, y: drawnHeight * 0.03))
                path.addLine(to: CGPoint(x: drawnWidth * 0.94, y: drawnHeight * 0.23))
                path.addLine(to: CGPoint(x: drawnWidth * 0.94, y: drawnHeight * 0.97))
                path.addLine(to: CGPoint(x: drawnWidth * 0.05, y: drawnHeight * 0.97))
                path.closeSubpath()
            }
            .stroke(ink, lineWidth: ChatSourceOutlineMetrics.stroke)
            Path { path in
                path.move(to: CGPoint(x: drawnWidth * 0.62, y: drawnHeight * 0.03))
                path.addLine(to: CGPoint(x: drawnWidth * 0.62, y: drawnHeight * 0.23))
                path.addLine(to: CGPoint(x: drawnWidth * 0.94, y: drawnHeight * 0.23))
            }
            .stroke(ink, lineWidth: ChatSourceOutlineMetrics.stroke)
        }
    }
}

// MARK: - 2. SOURCE PANE
/// The chosen answer's sources: cards grouped by meeting over the chosen passage. The host
/// owns the chosen citation key, reads the meeting record for a citation and opens it.
struct ChatSourcePane: View {
    let citations: [MeetingChatCitation]
    @Binding var selectedKey: String?
    let choices: [MeetingChatSourceChoice]
    let meeting: (Int64) -> MeetingRecord?
    let coordinator: MeetingChatCoordinator
    let onOpen: (MeetingChatCitation) -> Void
    /// Keeps the audio clean up off the recording of the passage that plays.
    var audioHold: (Int64) -> MeetingAudioHold? = { _ in nil }
    /// Shown while the answer is still coming: under the read cards, or alone before the
    /// first read, it says the source numbers arrive with the finished answer.
    var pendingNote: String? = nil
    /// True while an answer is written: the cards list the meetings read so far with a
    /// check in place of their number, and no passage stands open under them.
    var showsPendingChecks = false

    @StateObject private var playback = MeetingPlaybackModel()
    @State private var loadedMeetingID: Int64?
    @State private var checked = false
    @State private var available = false
    @State private var changed = false
    @State private var shownExcerpt: String?

    private var groups: [MeetingChatSourceGroup] { MeetingChatSourceGroup.grouped(citations) }

    private var selected: MeetingChatCitation? {
        citations.first { $0.sourceKey == selectedKey } ?? citations.first
    }

    private func lengthSeconds(for meetingID: Int64) -> Double? {
        choices.first { $0.id == meetingID }?.meetingLengthSeconds
    }

    private func hasRecordingFile(_ record: MeetingRecord?) -> Bool {
        guard let path = record?.savedRecordingPath?.trimmingCharacters(in: .whitespacesAndNewlines), !path.isEmpty else { return false }
        return FileManager.default.fileExists(atPath: path)
    }

    var body: some View {
        Group {
            if citations.isEmpty {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    Text(pendingNote ?? ChatCopy.SourcePane.noSources)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textRow)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
                .padding(TranscriberTheme.spacing20)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            } else if showsPendingChecks {
                ScrollView {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                        ForEach(groups) { group in
                            pendingCard(group)
                        }
                        if let pendingNote {
                            Text(pendingNote)
                                .font(TranscriberTheme.callout())
                                .foregroundStyle(TranscriberTheme.textRow)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .padding(TranscriberTheme.spacing16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
                .focusSection()
            } else {
                ScrollView {
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                        ForEach(groups) { group in
                            sourceCard(group)
                        }
                        if let selected { excerpt(selected) }
                    }
                    .padding(TranscriberTheme.spacing16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
                .focusSection()
            }
        }
        .transcriberKeyMonitor(isActive: !citations.isEmpty && !showsPendingChecks, editorShortcuts: []) { command, _ in
            if TranscriberContextMenuCoordinator.isAnyOpen { return false }
            switch command {
            case .moveDown:
                selectedKey = ChatPageSourceLogic.movedKey(current: selected?.sourceKey, in: citations, down: true)
                return true
            case .moveUp:
                selectedKey = ChatPageSourceLogic.movedKey(current: selected?.sourceKey, in: citations, down: false)
                return true
            default:
                return false
            }
        }
        .onDisappear {
            playback.unload()
            loadedMeetingID = nil
        }
    }

    private func sourceCard(_ group: MeetingChatSourceGroup) -> some View {
        let isSelected = group.passages.contains { $0.citation.sourceKey == selected?.sourceKey }
        let first = group.passages.first?.citation
        let record = first.flatMap { meeting($0.meetingID) }
        let time = first.flatMap { ChatPageSourceLogic.timeLabel(of: $0, in: record) }
        return Button {
            selectedKey = group.passages.first?.citation.sourceKey
        } label: {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing6) {
                ChatRecordingFileGlyph()
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    Text(group.title)
                        .font(TranscriberTheme.font(size: ChatPageSourceLogic.cardTitleSize, weight: .medium))
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(group.title)
                        .transcriberHelp(group.title)
                    // Date and place in the recording only. The length stands in the
                    // chosen passage under the cards, where it has room.
                    HStack(alignment: .center, spacing: TranscriberTheme.spacing4) {
                        Text(TranscriberDateFormatting.listDate(group.startDate))
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .transcriberCut(TranscriberDateFormatting.listDate(group.startDate))
                            .fixedSize(horizontal: true, vertical: false)
                        if let time {
                            TranscriberIcon(.play, size: TranscriberTheme.glyphSmall)
                                .foregroundStyle(TranscriberTheme.textRow)
                                .accessibilityHidden(true)
                            Text(time)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .monospacedDigit()
                                .transcriberCut(time)
                        }
                    }
                }
                Spacer(minLength: TranscriberTheme.spacing2)
                HStack(spacing: TranscriberTheme.spacing4) {
                    ForEach(group.passages) { passage in
                        Text("\(passage.number)")
                            .font(TranscriberTheme.captionMedium())
                            .monospacedDigit()
                            .foregroundStyle(passage.citation.sourceKey == selected?.sourceKey ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
                            .frame(minWidth: TranscriberTheme.spacing20, minHeight: TranscriberTheme.spacing20)
                            .background(passage.citation.sourceKey == selected?.sourceKey ? TranscriberTheme.surfaceSelected : TranscriberTheme.surfacePrimary,
                                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                            .overlay {
                                if passage.citation.sourceKey == selected?.sourceKey {
                                    RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                                        .strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
                                }
                            }
                            .accessibilityHidden(true)
                    }
                }
            }
            .padding(TranscriberTheme.spacing10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(TranscriberSelectableCardStyle(isSelected: isSelected))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ChatPageSourceLogic.spokenCard(group: group, isSelected: isSelected, timeLabel: time))
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("chat-source-card-\(group.id)")
    }

    /// One meeting read while an answer is written: the same card as a finished source,
    /// with a green check in place of its number and nothing open to press.
    private func pendingCard(_ group: MeetingChatSourceGroup) -> some View {
        let first = group.passages.first?.citation
        let record = first.flatMap { meeting($0.meetingID) }
        let time = first.flatMap { ChatPageSourceLogic.timeLabel(of: $0, in: record) }
        return HStack(alignment: .center, spacing: TranscriberTheme.spacing6) {
            ChatRecordingFileGlyph()
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(group.title)
                    .font(TranscriberTheme.font(size: ChatPageSourceLogic.cardTitleSize, weight: .medium))
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(group.title)
                    .transcriberHelp(group.title)
                HStack(alignment: .center, spacing: TranscriberTheme.spacing4) {
                    Text(TranscriberDateFormatting.listDate(group.startDate))
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(TranscriberDateFormatting.listDate(group.startDate))
                        .fixedSize(horizontal: true, vertical: false)
                    if let time {
                        TranscriberIcon(.play, size: TranscriberTheme.glyphSmall)
                            .foregroundStyle(TranscriberTheme.textRow)
                            .accessibilityHidden(true)
                        Text(time)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .monospacedDigit()
                            .transcriberCut(time)
                    }
                }
            }
            Spacer(minLength: TranscriberTheme.spacing2)
            TranscriberIcon(.check, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.successText)
                .accessibilityHidden(true)
        }
        .padding(TranscriberTheme.spacing10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
            .stroke(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline).allowsHitTesting(false))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ChatPageSourceLogic.spokenPendingCard(group: group, timeLabel: time))
        .accessibilityIdentifier("chat-source-card-\(group.id)")
    }

    @ViewBuilder
    private func excerpt(_ citation: MeetingChatCitation) -> some View {
        let record = meeting(citation.meetingID)
        let length = lengthSeconds(for: citation.meetingID)
        let place = ChatPageSourceLogic.recordingPlace(of: citation, in: record)
        let time = ChatPageSourceLogic.timeLabel(of: citation, in: record)
        let spoken = ChatPageSourceLogic.speakerAndQuote(shownExcerpt ?? citation.excerpt)
        let number = citations.firstIndex { $0.sourceKey == citation.sourceKey }.map { $0 + 1 }
        let showsPlay = ChatPageSourceLogic.showsPlay(of: citation, lengthSeconds: length, hasRecordingFile: hasRecordingFile(record))
        let headerDate = TranscriberDateFormatting.listDateTime(citation.startDate)
        let headerLine = [headerDate, ChatPageSourceLogic.lengthLabel(seconds: length)].compactMap { $0 }.joined(separator: " · ")
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            TranscriberDivider(tone: .list)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                if let number {
                    Text("\(number)")
                        .font(TranscriberTheme.captionMedium())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .frame(minWidth: TranscriberTheme.spacing20, minHeight: TranscriberTheme.spacing20)
                        .background(TranscriberTheme.surfaceSelected, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
                        .overlay {
                            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                                .strokeBorder(TranscriberTheme.borderStrong, lineWidth: TranscriberTheme.hairline)
                        }
                        .accessibilityHidden(true)
                }
                Text(citation.title)
                    .font(TranscriberTheme.paneTitle())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(citation.title)
                    .transcriberHelp(citation.title)
                Spacer(minLength: 0)
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel([number.map { ChatCopy.SourcePane.source($0) }, citation.title].compactMap { $0 }.joined(separator: ", "))
            // The date line starts at the title's edge, past the number plate beside it.
            Text(headerLine)
                .font(TranscriberTheme.metadata())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(headerLine)
                .padding(.leading, number != nil ? TranscriberTheme.spacing20 + TranscriberTheme.spacing8 : 0)
            // One framed card holds the face, the name with its time at the right edge and
            // the quote under them, in the callout size the answer itself is drawn at.
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                    if let name = spoken.name {
                        TranscriberAvatar(name: name)
                        Text(name)
                            .font(TranscriberTheme.calloutMedium())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .transcriberCut(name)
                            .transcriberHelp(name)
                    } else {
                        Text(citation.kind.label)
                            .font(TranscriberTheme.calloutMedium())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                    }
                    Spacer(minLength: TranscriberTheme.spacing8)
                    if let time {
                        Text(time)
                            .font(TranscriberTheme.metadata())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .monospacedDigit()
                    }
                }
                Text(spoken.quote)
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(TranscriberTheme.spacing12)
            .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .overlay(RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .stroke(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline).allowsHitTesting(false))
            if changed {
                Text(ChatCopy.Common.sourceChanged)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.warningText)
            }
            if checked && !available {
                Text(ChatCopy.Common.sourceUnavailable)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
            }
            HStack(spacing: TranscriberTheme.spacing8) {
                if showsPlay, let place {
                    Button { play(citation: citation, record: record, place: place) } label: {
                        TranscriberButtonLabel(isPlaying(citation) ? ChatCopy.SourcePane.pause : ChatCopy.SourcePane.play, leading: isPlaying(citation) ? .pause : .play)
                    }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                    .disabled(!available)
                    .transcriberHelp(isPlaying(citation) ? ChatCopy.SourcePane.pauseRecording : ChatCopy.SourcePane.playRecording)
                    .accessibilityLabel(isPlaying(citation) ? ChatCopy.SourcePane.pause : ChatCopy.SourcePane.play)
                    .accessibilityHint(ChatCopy.SourcePane.playHint(time))
                }
                Button { onOpen(citation) } label: {
                    TranscriberButtonLabel(ChatCopy.Common.open, leading: .arrowUpRight)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .disabled(!available)
                .transcriberHelp(ChatCopy.Common.openInMeeting)
                .accessibilityLabel(ChatCopy.Common.openInMeeting)
            }
        }
        .task(id: "\(citation.sourceKey)|\(coordinator.sourceMutationVersion)") {
            checked = false
            let source = await coordinator.source(citation.meetingID)
            available = source != nil
            changed = source?.revision != citation.revision
            checked = true
            await SpeakerNameCitationText.followShownExcerpts(for: [citation], databaseURL: coordinator.store.databaseURL) { shown in
                shownExcerpt = shown[citation.sourceKey]
            }
        }
    }

    private func isPlaying(_ citation: MeetingChatCitation) -> Bool {
        loadedMeetingID == citation.meetingID && playback.isPlaying
    }

    private func play(citation: MeetingChatCitation, record: MeetingRecord?, place: TimeInterval) {
        guard let record,
              let path = record.savedRecordingPath?.trimmingCharacters(in: .whitespacesAndNewlines), !path.isEmpty
        else { return }
        do {
            if loadedMeetingID != citation.meetingID {
                try playback.load(url: URL(fileURLWithPath: path), hold: audioHold(citation.meetingID))
                loadedMeetingID = citation.meetingID
            }
            playback.seek(toTime: place)
            if !playback.isPlaying { playback.toggle() }
        } catch {
            loadedMeetingID = nil
        }
    }
}

private enum ChatSourceOutlineMetrics {
    static var stroke: CGFloat { rem(1.25) }
}
