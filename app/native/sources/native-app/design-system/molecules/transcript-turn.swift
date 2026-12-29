// ───────────────────────────────────────────────────────────────
// MODULE: Transcriber Transcript Turn
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One speaker turn of a saved or a live transcript. The saved layout gives every turn the same
// columns on one line: a play column, a plain time, a face, a name and the words right of them.
// A narrow column draws the speaker column wider beside narrower words, so time, avatar, name
// and first line stay on one centre line. Only a column too narrow for that stacks the speaker
// above the message. The live layout puts the avatar, name and time above an indented message
// so a streaming tail can end in coral dots.
// Search matches come only from the shared highlight, while the playing row, the current match and
// a citation keep their own surface states.
import SwiftUI

// MARK: - 1. TRANSCRIPT TURN

struct TranscriberTranscriptTurn: View {
    enum Layout: Equatable, Sendable {
        case gutter
        /// The saved row with narrower time and speaker columns, for a narrow page.
        case compactGutter
        /// The saved row where the column is too narrow for three columns.
        case stacked
        case live
    }

    let speaker: String
    let text: String
    var time: String? = nil
    var avatarName: String? = nil
    var layout: Layout = .gutter
    var highlightTerms: [String] = []
    var isActive = false
    /// The match the find bar stands on, drawn apart from the playing row's raised plate.
    var isCurrentMatch = false
    var isCited = false
    var isPartial = false
    var timeVerb: TranscriberTimeLink.Verb = .play
    var timeAction: (() -> Void)? = nil
    var timeLink: AnyView? = nil
    /// Plays this turn from its time, drawn as a glyph column before the time. The playing
    /// turn shows pause in the same column, so the row reads play, time, face, name and words.
    var onPlay: (() -> Void)? = nil
    /// Wraps the avatar and name in a control, such as the people picker trigger a page builds,
    /// so the turn stays a molecule and the page owns the panel.
    var speakerTrigger: ((AnyView) -> AnyView)? = nil
    /// Explains the shown name, such as a live guess that is not final.
    var speakerHelp: String? = nil
    /// The full speaker name VoiceOver reads while the row shows a shorter form, so a short
    /// name on screen never hides who is speaking from a listener.
    var speakerAccessibilityLabel: String? = nil
    /// Puts this turn in the notes. The button shows on hover and while the keyboard holds it.
    var onAddToNotes: (() -> Void)? = nil
    /// The speaker column in plain points, measured by the caller for every shown name together.
    /// Nil keeps the layout's own column.
    var speakerColumnWidth: CGFloat? = nil
    @State private var isHovered = false
    @FocusState private var addIsFocused: Bool

    static let addToNotesTitle = "Add to notes"

    init(time: String? = nil, speaker: String, text: String, avatarName: String? = nil,
         layout: Layout = .gutter, highlightTerms: [String] = [], isActive: Bool = false,
         isCurrentMatch: Bool = false, isCited: Bool = false, isPartial: Bool = false, timeVerb: TranscriberTimeLink.Verb = .play,
         timeAction: (() -> Void)? = nil, timeLink: AnyView? = nil, onPlay: (() -> Void)? = nil,
         speakerTrigger: ((AnyView) -> AnyView)? = nil,
         speakerHelp: String? = nil, speakerAccessibilityLabel: String? = nil,
         onAddToNotes: (() -> Void)? = nil, speakerColumnWidth: CGFloat? = nil) {
        self.time = time
        self.speaker = speaker
        self.text = text
        self.avatarName = avatarName
        self.layout = layout
        self.highlightTerms = highlightTerms
        self.isActive = isActive
        self.isCurrentMatch = isCurrentMatch
        self.isCited = isCited
        self.isPartial = isPartial
        self.timeVerb = timeVerb
        self.timeAction = timeAction
        self.timeLink = timeLink
        self.onPlay = onPlay
        self.speakerTrigger = speakerTrigger
        self.speakerHelp = speakerHelp
        self.speakerAccessibilityLabel = speakerAccessibilityLabel
        self.onAddToNotes = onAddToNotes
        self.speakerColumnWidth = speakerColumnWidth
    }

    /// The caller's grown column, held between the layout's own column and the widest column.
    /// A single row then never moves the words column away from the rows beside it.
    private var effectiveSpeakerColumnWidth: CGFloat {
        let base = layout == .compactGutter ? MeetingPageMetrics.transcriptCompactSpeakerColumnWidth
            : MeetingPageMetrics.transcriptSpeakerColumnWidth
        guard let speakerColumnWidth else { return base }
        return min(max(speakerColumnWidth, base), MeetingPageMetrics.transcriptSpeakerColumnMaximumWidth)
    }

    /// The avatar and name, inside the page's trigger when the row offers one.
    @ViewBuilder
    private func speakerIdentity<Identity: View>(@ViewBuilder _ makeIdentity: () -> Identity) -> some View {
        let identity = makeIdentity()
        if let speakerTrigger {
            speakerTrigger(AnyView(identity.contentShape(Rectangle())))
        } else {
            identity
        }
    }

    private var resolvedAvatarName: String {
        avatarName ?? speaker
    }

    private var highlightedText: AttributedString {
        TranscriberSearchHighlightLogic.highlighted(AttributedString(text), terms: highlightTerms)
    }

    var body: some View {
        switch layout {
        case .gutter, .compactGutter:
            savedRow {
                speakerIdentity { speakerNameRow }
                    .frame(width: rem(effectiveSpeakerColumnWidth), alignment: .leading)
                savedMessage
            }
        case .stacked:
            savedRow {
                VStack(alignment: .leading, spacing: 0) {
                    speakerIdentity { speakerNameRow }
                    savedMessage
                        .padding(.leading, rem(MeetingPageMetrics.liveMessageIndent))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        case .live:
            live
        }
    }

    // MARK: - 2. SAVED ROW

    private var savedMessage: some View {
        onFirstLine(TranscriberTheme.font(size: MeetingPageMetrics.transcriptMessageSize)) {
            messageText
                .font(TranscriberTheme.font(size: MeetingPageMetrics.transcriptMessageSize))
                .foregroundStyle(TranscriberTheme.textPrimary)
                .lineSpacing(rem(MeetingPageMetrics.transcriptMessageLineSpacing))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(isCurrentMatch ? .isSelected : [])
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// The time gutter and the row's states, the same around both saved forms. The play column
    /// stands on every saved row, drawn or empty, so a line without a place to play keeps the
    /// same columns as the lines beside it and the words never shift between rows.
    private func savedRow<Content: View>(@ViewBuilder _ content: () -> Content) -> some View {
        HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
            Group {
                if let onPlay {
                    playButton(onPlay)
                } else {
                    Color.clear
                }
            }
            .frame(width: rem(MeetingPageMetrics.transcriptPlayColumnWidth))
            .frame(height: firstLineHeight)
            timeGutter
                .frame(height: firstLineHeight)
            content()
        }
        .padding(.trailing, rem(MeetingPageMetrics.transcriptRowTrailingPadding))
        .padding(.vertical, rem(MeetingPageMetrics.transcriptRowVerticalPadding))
        .background {
            if isActive || isCurrentMatch || isCited {
                RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                    .fill(TranscriberTheme.surfaceSelected)
            }
        }
        .overlay(alignment: .topTrailing) { addToNotesButton }
        .contentShape(Rectangle())
        .onHover { isHovered = $0 }
    }

    /// The box of a saved row's first line. Time, avatar, name and words share its centre line.
    private var firstLineHeight: CGFloat { rem(MeetingPageMetrics.transcriptFirstLineHeight) }

    /// Centres the first line of a text in the first line box. Later lines hang below it. A blank
    /// reference in the same font gives the baseline, so no line height is measured.
    private func onFirstLine<Content: View>(_ font: Font, @ViewBuilder _ content: () -> Content) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("\u{200B}")
                .font(font)
                .frame(height: firstLineHeight)
                .accessibilityHidden(true)
            content()
        }
    }

    /// Stands over the end of the first line, so a hover never rewraps the words. It stays in the
    /// key order while it is not drawn, so Tab reaches it.
    @ViewBuilder
    private var addToNotesButton: some View {
        if let onAddToNotes {
            let shows = isHovered || addIsFocused
            Button(action: onAddToNotes) {
                TranscriberIcon(.plus, size: TranscriberTheme.glyphSmall)
            }
            .buttonStyle(.transcriberIcon(size: .regular))
            .focused($addIsFocused)
            .background(shows ? TranscriberTheme.backgroundRaised : Color.clear,
                        in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
            .opacity(shows ? 1 : 0)
            // Centred on the first line: the row's top inset and half its box, less half the button.
            .padding(.top, TranscriberTheme.spacing2)
            .padding(.trailing, TranscriberTheme.spacing6)
            .transcriberHelp(Self.addToNotesTitle)
            .accessibilityLabel(Self.addToNotesTitle)
        }
    }

    /// The glyph that plays this turn, or pauses it while it sounds. The time beside it plays
    /// too, so the column and the digits answer the same press.
    private func playButton(_ action: @escaping () -> Void) -> some View {
        let label = time.map { TranscriberTimeLinkLogic.accessibilityLabel(time: $0, verb: timeVerb) }
            ?? (isActive ? "Pause recording" : "Play recording")
        return Button(action: action) {
            TranscriberIcon(isActive ? .pause : .play, size: TranscriberTheme.glyphSmall,
                            weight: .line)
                .foregroundStyle(isActive ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet, disabledPlate: false))
        .transcriberHelp(label)
        .accessibilityLabel(label)
    }

    /// The plain time of a saved row. It carries the play press beside the play glyph and
    /// draws as quiet text without a plate, so the digits scan down one column. A custom
    /// time link from the caller still takes precedence over the plain time.
    @ViewBuilder
    private var timeGutter: some View {
        let trimmed = time?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        Group {
            if let timeLink {
                timeLink
            } else if trimmed.isEmpty {
                Color.clear
            } else if let timeAction {
                Button(action: timeAction) {
                    plainTime(trimmed)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.transcriber(.quiet, disabledPlate: false))
                .transcriberHelp(TranscriberTimeLinkLogic.help(time: trimmed, verb: timeVerb))
                .accessibilityLabel(TranscriberTimeLinkLogic.accessibilityLabel(time: trimmed, verb: timeVerb))
            } else {
                plainTime(trimmed)
                    .accessibilityLabel(trimmed)
            }
        }
        // Times start on one line, so their digits stand in a column whatever their length.
        .frame(width: rem(timeGutterWidth), alignment: .leading)
    }

    private func plainTime(_ trimmed: String) -> some View {
        Text(trimmed)
            .font(TranscriberTheme.font(size: MeetingPageMetrics.transcriptTimeSize, weight: .medium))
            .monospacedDigit()
            .foregroundStyle(isActive ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
            .transcriberCut(trimmed)
    }

    private var timeGutterWidth: CGFloat {
        if onPlay != nil { return MeetingPageMetrics.transcriptPlayTimeGutterWidth }
        return layout == .compactGutter ? MeetingPageMetrics.transcriptCompactTimeGutterWidth
            : MeetingPageMetrics.transcriptTimeGutterWidth
    }

    private var speakerNameRow: some View {
        HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
            TranscriberAvatar(name: resolvedAvatarName, size: MeetingPageMetrics.transcriptSpeakerAvatarSize,
                         fontSize: MeetingPageMetrics.transcriptSpeakerAvatarFontSize)
                .frame(height: firstLineHeight)
            onFirstLine(speakerFont) {
                Text(speaker)
                    .font(speakerFont)
                    .accessibilityLabel(speakerAccessibilityLabel ?? speaker)
                    .foregroundStyle(isActive ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary)
                    // The name wraps whole, never cut mid-word: its first line stays in the
                    // first-line box with the avatar and the time, and any further line hangs
                    // below without moving them.
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private var speakerFont: Font {
        TranscriberTheme.font(size: MeetingPageMetrics.transcriptSpeakerNameSize, weight: .medium)
    }

    private var messageText: some View {
        Text(highlightedText)
    }

    // MARK: - 3. LIVE TURN

    private var live: some View {
        VStack(alignment: .leading, spacing: rem(MeetingPageMetrics.liveRowGap)) {
            // Avatar, name, time and wave share the first line. A long name wraps below it.
            HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
                speakerIdentity {
                    HStack(alignment: .top, spacing: TranscriberTheme.spacing8) {
                        TranscriberAvatar(name: resolvedAvatarName, size: MeetingPageMetrics.liveAvatarSize,
                                     fontSize: MeetingPageMetrics.liveAvatarFontSize)
                            .frame(height: firstLineHeight)
                        onFirstLine(liveNameFont) {
                            Text(speaker)
                                .font(liveNameFont)
                                .foregroundStyle(TranscriberTheme.textPrimary)
                                .fixedSize(horizontal: false, vertical: true)
                                .transcriberHelp(speakerHelp ?? "")
                        }
                    }
                }
                if let time, !time.isEmpty {
                    onFirstLine(liveTimeFont) {
                        Text(time)
                            .font(liveTimeFont)
                            .monospacedDigit()
                            .foregroundStyle(TranscriberTheme.textTertiary)
                            .fixedSize()
                    }
                    .fixedSize()
                }
                if isPartial {
                    TranscriberIcon(.waveform, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.destructiveText)
                        .frame(height: firstLineHeight)
                        .accessibilityHidden(true)
                }
            }
            liveMessageText
                .padding(.leading, rem(MeetingPageMetrics.liveMessageIndent))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var liveNameFont: Font {
        TranscriberTheme.font(size: MeetingPageMetrics.liveNameSize, weight: .semibold)
    }

    private var liveTimeFont: Font {
        TranscriberTheme.font(size: MeetingPageMetrics.liveTimeSize, weight: .medium)
    }

    /// The words, with the dots of a turn still being spoken behind the last word. A no-break
    /// space keeps the dots from wrapping alone.
    private var liveWords: Text {
        guard isPartial else { return Text(highlightedText) }
        let dots = Text("\u{2022}\u{2022}\u{2022}")
            .fontWeight(.semibold)
            .foregroundStyle(TranscriberTheme.destructiveText)
        return Text("\(Text(highlightedText))\u{00A0}\(dots)")
    }

    private var liveMessageText: some View {
        liveWords
            .accessibilityLabel(isPartial ? "\(text), still speaking" : text)
            .font(TranscriberTheme.font(size: MeetingPageMetrics.liveMessageSize))
            .foregroundStyle(isPartial ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary)
            .lineSpacing(rem(MeetingPageMetrics.liveMessageLineSpacing))
            .fixedSize(horizontal: false, vertical: true)
    }
}
