// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Notes Outline
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The outline beside the notes of a finished meeting and the proof pane that opens on a
// pressed time. Both draw values the pure rules of the meeting page models already decided.
import SwiftUI

/// The outline of the shown note: every heading and chapter line in reading order, with the
/// section being read chosen. A press brings its entry to the top of the notes. A chapter row
/// also carries the command that plays the chapter, for the pointer and for VoiceOver.
struct MeetingNotesOutlinePane: View {
    let entries: [MeetingOutlineEntry]
    let currentID: MeetingOutlineEntry.ID?
    /// Whether a chapter press plays its recording, or only seeks to its place.
    var playsChapters = false
    let onPick: (MeetingOutlineEntry) -> Void
    var onPlayChapter: (MeetingOutlineEntry) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            Text(NotesCopy.Outline.title)
                .font(TranscriberTheme.captionSemibold())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(NotesCopy.Outline.title)
                .padding(.horizontal, TranscriberTheme.spacing20)
                .accessibilityAddTraits(.isHeader)
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                    ForEach(entries) { entry in
                        row(entry)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, TranscriberTheme.spacing20)
            }
            .scrollBounceBehavior(.basedOnSize)
            .focusSection()
        }
        .padding(.vertical, TranscriberTheme.spacing20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .overlay(alignment: .trailing) {
            TranscriberDivider(orientation: .vertical)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(NotesCopy.Outline.title)
    }

    @ViewBuilder
    private func row(_ entry: MeetingOutlineEntry) -> some View {
        if entry.isChapter {
            rowButton(entry)
                .transcriberItemContextMenu(
                    itemID: "notes.outline.chapter.\(entry.id)",
                    title: entry.title,
                    sections: [TranscriberActionSection(id: "chapter-play", actions: [
                        TranscriberAction(id: "chapter-play-\(entry.id)",
                                          title: MeetingNotesOutline.chapterPlayTitle(canPlay: playsChapters),
                                          symbol: playsChapters ? "play.fill" : "text.alignleft") {
                            onPlayChapter(entry)
                        }
                    ])])
                .accessibilityAction(named: MeetingNotesOutline.chapterPlayTitle(canPlay: playsChapters)) {
                    onPlayChapter(entry)
                }
        } else {
            rowButton(entry)
        }
    }

    private func rowButton(_ entry: MeetingOutlineEntry) -> some View {
        let isCurrent = entry.id == currentID
        return Button { onPick(entry) } label: {
            Text(entry.title)
                .font(TranscriberTheme.callout())
                .foregroundStyle(isCurrent ? TranscriberTheme.textPrimary : TranscriberTheme.textRow)
                .transcriberCut(entry.title)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.transcriber(.quiet))
        .frame(height: rem(TranscriberRowHeight.menu.height))
        .padding(.horizontal, TranscriberTheme.spacing8)
        .background(isCurrent ? TranscriberTheme.surfacePrimary : Color.clear,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .padding(.horizontal, -TranscriberTheme.spacing8)
        .transcriberHelp(entry.title)
        .accessibilityLabel(entry.title)
        .accessibilityAddTraits(isCurrent ? [.isButton, .isSelected] : .isButton)
    }
}

/// The lines behind a sentence: the speaker and section of the pressed time, the turns
/// around it with the chosen one marked, and the way to the whole transcript. Play stands
/// in the head row while a recording can play.
struct MeetingNotesProofPane: View {
    let window: MeetingProofWindow
    let timeLabel: String
    let subtitle: String
    let canPlay: Bool
    /// True while the recording sounds, so the press that started it can stop it.
    var isPlaying = false
    var storedWidth: CGFloat? = nil
    let onPlay: () -> Void
    let onClose: () -> Void
    let onOpenTranscript: () -> Void

    var body: some View {
        // The dot joins its two facts without a break beside it, so a wrapped subtitle
        // never starts its second line with the dot alone.
        TranscriberDetailPane(
            title: NotesCopy.Outline.saidAt(timeLabel),
            facts: subtitle.replacingOccurrences(of: " · ", with: "\u{00A0}·\u{00A0}"),
            storedWidth: storedWidth,
            actions: [TranscriberDetailPaneAction(title: NotesCopy.Outline.openWholeTranscript, symbol: .list, run: onOpenTranscript)],
            onClose: onClose,
            headAccessory: canPlay ? AnyView(playButton) : nil,
            leading: { EmptyView() },
            top: { EmptyView() },
            content: { turns },
            empty: { EmptyView() }
        )
    }

    private var playButton: some View {
        let help = isPlaying ? NotesCopy.Outline.pause : NotesCopy.Outline.playFrom(timeLabel)
        return Button(action: onPlay) {
            TranscriberButtonLabel(isPlaying ? NotesCopy.Outline.pause : NotesCopy.Outline.play,
                                   leading: isPlaying ? .pause : .play)
        }
        .buttonStyle(.transcriber(.secondary, size: .regular))
        .transcriberHelp(help)
        .accessibilityLabel(help)
    }

    private var turns: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            ForEach(window.lines) { line in
                turnRow(line)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(NotesCopy.Outline.linesAround(timeLabel))
    }

    private func turnRow(_ line: MeetingProofLine) -> some View {
        let isSelected = line.id == window.selectedID
        let shortName = MeetingProofRules.shortSpeaker(line.speaker)
        return VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberAvatar(name: line.speaker, size: TranscriberAvatarSize.chip.side,
                                  fontSize: TranscriberAvatarSize.chip.initialsSize)
                Text(shortName)
                    .font(TranscriberTheme.calloutMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(shortName)
                    .transcriberHelp(line.speaker)
                Spacer(minLength: TranscriberTheme.spacing8)
                if let timeLabel = line.timeLabel {
                    Text(timeLabel)
                        .font(TranscriberTheme.caption())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(timeLabel)
                }
            }
            Text(line.text)
                .font(TranscriberTheme.callout())
                .foregroundStyle(isSelected ? TranscriberTheme.textPrimary : TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, isSelected ? TranscriberTheme.spacing8 : 0)
        .padding(.vertical, TranscriberTheme.spacing4)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isSelected ? TranscriberTheme.surfacePrimary : Color.clear,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .padding(.horizontal, isSelected ? -TranscriberTheme.spacing8 : 0)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(NotesCopy.Outline.turnLabel(speaker: line.speaker, time: line.timeLabel, text: line.text))
        .accessibilityAddTraits(isSelected ? [.isStaticText, .isSelected] : .isStaticText)
    }
}
