// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Speaker Lanes
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// One lane per speaker on the recording clock, and the spans playback passes over. A turn runs
// from the start of one line to the start of the next, because the transcript stores a start for
// every line and no end for any of them. The page calls the bars turns for that reason: a bar
// covers the pauses inside a turn and is longer than the speech it holds.
import SwiftUI

// MARK: - 1. PLAYBACK SPAN

/// A stretch of the recording on its clock, in seconds from the start.
struct MeetingPlaybackSpan: Equatable {
    let start: TimeInterval
    let end: TimeInterval

    var duration: TimeInterval { max(0, end - start) }

    func contains(_ time: TimeInterval) -> Bool {
        time >= start && time < end
    }
}

// MARK: - 2. SPEAKER LANE

/// The turns of one speaker, in the order they sound. The label is the stored speaker label,
/// so the page filters and plays by the same key.
struct MeetingSpeakerLane: Equatable, Identifiable {
    let label: String
    let spans: [MeetingPlaybackSpan]

    var id: String { label }
    /// The bars the lane draws, one per run of turns by this speaker.
    var turnCount: Int { spans.count }
}

// MARK: - 3. LANE AND SKIP RULES

enum MeetingSpeakerLanes {
    /// The quiet run playback passes over, in seconds. Two seconds of quiet hold no word a
    /// listener would miss, and a shorter run is usually a breath inside a sentence.
    static let playbackSilenceFloor: TimeInterval = 2
    /// The quiet kept at each end of a passed run, in seconds. A word can run into the edges
    /// the level detector calls quiet, so the ends stay audible.
    static let playbackSilenceKeepEnds: TimeInterval = 0.25

    /// One lane per speaker, in the order they first talk. Each turn is one bar and runs to
    /// the start of the next turn, clipped to the recording. The last turn of the meeting
    /// runs to the end of the recording unless the stored talk time for its speaker says
    /// the speaker cannot have talked that long, in which case it ends after the shortest
    /// honest stretch: what the talk time leaves after the speaker's earlier turns, or the
    /// shortest of those earlier turns when the earlier turns already claim more than the
    /// stored time. Nothing else is known about where that last turn ends, because the
    /// transcript stores no end for any line.
    static func lanes(
        turns: [(speaker: String, offset: TimeInterval)],
        duration: TimeInterval,
        talkTimes: [String: TimeInterval] = [:]
    ) -> [MeetingSpeakerLane] {
        let ordered = turns
            .filter { !$0.speaker.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && $0.offset >= 0 }
            .sorted { $0.offset < $1.offset }
        var spansByLabel: [String: [MeetingPlaybackSpan]] = [:]
        var order: [String] = []
        var lastPlaced: (speaker: String, start: TimeInterval)?
        for (index, turn) in ordered.enumerated() {
            let start = turn.offset
            let nextStart = index + 1 < ordered.count ? ordered[index + 1].offset : duration
            let end = min(nextStart, duration)
            guard end > start else { continue }
            if spansByLabel[turn.speaker] == nil { order.append(turn.speaker) }
            spansByLabel[turn.speaker, default: []].append(MeetingPlaybackSpan(start: start, end: end))
            lastPlaced = (speaker: turn.speaker, start: start)
        }
        if let lastTurn = lastPlaced,
           let talk = talkTimes[lastTurn.speaker], talk > 0,
           var spans = spansByLabel[lastTurn.speaker],
           let lastSpan = spans.last, lastSpan.start == lastTurn.start, lastSpan.end >= duration {
            let earlier = Array(spans.dropLast())
            let earlierSpeech = earlier.reduce(TimeInterval(0)) { $0 + $1.duration }
            let remaining = talk - earlierSpeech
            let shortestEarlier = earlier.map(\.duration).min()
            let stretch: TimeInterval
            if remaining > 0 {
                stretch = remaining
            } else if let shortestEarlier {
                stretch = shortestEarlier
            } else {
                stretch = 0
            }
            let honestEnd = min(duration, lastSpan.start + stretch)
            guard honestEnd > lastSpan.start, honestEnd < lastSpan.end else {
                return order.compactMap { label in
                    guard let spans = spansByLabel[label], !spans.isEmpty else { return nil }
                    return MeetingSpeakerLane(label: label, spans: spans)
                }
            }
            spans[spans.count - 1] = MeetingPlaybackSpan(start: lastSpan.start, end: honestEnd)
            spansByLabel[lastTurn.speaker] = spans
        }
        return order.compactMap { label in
            guard let spans = spansByLabel[label], !spans.isEmpty else { return nil }
            return MeetingSpeakerLane(label: label, spans: spans)
        }
    }

    /// The transcript rows the lanes leave on screen, however many speakers there are.
    static let rowsKeptAboveLanes = 3

    /// How many lanes stand at once in the room left beside those rows, never fewer than one.
    static func rowLimit(room: CGFloat, rowHeight: CGFloat) -> Int {
        guard rowHeight > 0 else { return MeetingSpeakerLaneMetrics.visibleRows }
        return min(MeetingSpeakerLaneMetrics.visibleRows, max(1, Int((room / rowHeight).rounded(.down))))
    }

    /// The spans in order, merged where they overlap or touch. Touching spans merge because
    /// playback has no place to land between them.
    static func merged(_ spans: [MeetingPlaybackSpan]) -> [MeetingPlaybackSpan] {
        var result: [MeetingPlaybackSpan] = []
        for span in spans.filter({ $0.duration > 0 }).sorted(by: { $0.start < $1.start }) {
            if let last = result.last, span.start <= last.end {
                result[result.count - 1] = MeetingPlaybackSpan(start: last.start, end: max(last.end, span.end))
            } else {
                result.append(span)
            }
        }
        return result
    }

    /// Every stretch of the recording outside the chosen speaker turns, from the start of the
    /// recording to its end. Playback passes over these spans so only the chosen turns sound.
    static func otherSpeakerSpans(
        lanes: [MeetingSpeakerLane],
        onlySpeaker: String,
        duration: TimeInterval
    ) -> [MeetingPlaybackSpan] {
        guard duration > 0 else { return [] }
        let own = lanes.first { $0.label == onlySpeaker }?.spans ?? []
        var result: [MeetingPlaybackSpan] = []
        var cursor: TimeInterval = 0
        for span in merged(own) {
            let start = min(max(span.start, 0), duration)
            if start > cursor {
                result.append(MeetingPlaybackSpan(start: cursor, end: start))
            }
            cursor = max(cursor, min(span.end, duration))
        }
        if cursor < duration {
            result.append(MeetingPlaybackSpan(start: cursor, end: duration))
        }
        return result
    }

    /// The quiet runs playback passes over, with a quarter second kept at each end.
    static func silenceSpans(
        gaps: [MeetingSilenceGap],
        minimum: TimeInterval = playbackSilenceFloor,
        keepEnds: TimeInterval = playbackSilenceKeepEnds
    ) -> [MeetingPlaybackSpan] {
        gaps.compactMap { gap in
            guard gap.duration >= minimum else { return nil }
            let span = MeetingPlaybackSpan(start: gap.start + keepEnds, end: gap.end - keepEnds)
            return span.duration > 0 ? span : nil
        }
    }

    /// The speaker whose turn covers a place, or nil outside every turn.
    static func activeLabel(at time: TimeInterval, lanes: [MeetingSpeakerLane]) -> String? {
        for lane in lanes where lane.spans.contains(where: { $0.contains(time) }) {
            return lane.label
        }
        return nil
    }

    /// A place on the recording as a fraction of its length, kept inside the recording.
    static func fraction(at time: TimeInterval, duration: TimeInterval) -> CGFloat {
        guard duration > 0 else { return 0 }
        return min(max(CGFloat(time / duration), 0), 1)
    }
}

// MARK: - 4. LANE METRICS

/// The sizes of the speaker lanes in plain points. The lane holds a face, a name and a bar
/// track of one row height, and the playhead spans every row. The bars start on the words
/// column of the transcript rows above. A caller whose shown names grow that column hands in
/// the wider start, and the lane label takes the wider room.
enum MeetingSpeakerLaneMetrics {
    static let rowHeight: CGFloat = 24
    static let faceSize: CGFloat = TranscriberStep.glyph20
    static let faceColumnWidth: CGFloat = 28
    static let labelColumnWidth: CGFloat = 132
    /// Under this width of the player the label gives way to the face alone, because the bars
    /// keep the room the reader jumps with. The measure is the player itself, because the
    /// player takes the width the page leaves it.
    static let compactWidth: CGFloat = 480
    static let trackHeight: CGFloat = 12
    static let barInset: CGFloat = TranscriberStep.space2
    static let trackCorner: CGFloat = TranscriberStep.corner4
    static let barCorner: CGFloat = TranscriberStep.corner4 / 2
    static let minimumBarWidth: CGFloat = 2
    static let cursorHeadWidth: CGFloat = 8
    static let cursorHeadHeight: CGFloat = 5

    /// The label room in plain points for a words column start: the face column and one gap on
    /// each side of the label stand before the bars.
    static func labelColumnWidth(wordsColumn: CGFloat) -> CGFloat {
        max(0, wordsColumn - faceColumnWidth - 2 * TranscriberStep.space8)
    }

    /// Where the bars start in plain points, the words column itself.
    static func barsOffset(wordsColumn: CGFloat) -> CGFloat {
        faceColumnWidth + 2 * TranscriberStep.space8 + labelColumnWidth(wordsColumn: wordsColumn)
    }

    /// How many lanes stand in the player at once. More lanes scroll inside the player, so the
    /// words keep the rest of the page.
    static let visibleRows = 5
}

// MARK: - 5. SPEAKER LANES VIEW

/// One lane per speaker on one clock. A press on the bars seeks the recording, a press on a
/// face or name chooses that speaker, and the arrow keys move between the lanes.
struct MeetingSpeakerLanesView: View {
    let lanes: [MeetingSpeakerLane]
    let duration: TimeInterval
    let currentTime: TimeInterval
    let talkTimes: [String: TimeInterval]
    let onlySpeakerLabel: String?
    let displayName: (String) -> String
    let onSeek: (TimeInterval) -> Void
    let onPickSpeaker: (String) -> Void
    var wordsColumn: CGFloat = MeetingTranscriptPlayerMetrics.wordsColumn
    var rowLimit = MeetingSpeakerLaneMetrics.visibleRows

    @FocusState private var focusedLabel: String?

    private var activeLabel: String? {
        MeetingSpeakerLanes.activeLabel(at: currentTime, lanes: lanes) ?? onlySpeakerLabel
    }

    var body: some View {
        let totalHeight = rem(MeetingSpeakerLaneMetrics.rowHeight)
            * CGFloat(min(max(lanes.count, 1), rowLimit))
        return GeometryReader { proxy in
            let compact = proxy.size.width < rem(MeetingSpeakerLaneMetrics.compactWidth)
            let labelWidth = compact ? 0 : rem(MeetingSpeakerLaneMetrics.labelColumnWidth(wordsColumn: wordsColumn))
            let barsX = rem(MeetingSpeakerLaneMetrics.faceColumnWidth)
                + TranscriberTheme.spacing8 + labelWidth + TranscriberTheme.spacing8
            let rowHeight = rem(MeetingSpeakerLaneMetrics.rowHeight)
            let content = lanesContent(barsX: barsX, labelWidth: labelWidth, compact: compact,
                                       rowHeight: rowHeight, width: proxy.size.width)
            if lanes.count > rowLimit {
                ScrollViewReader { scroller in
                    ScrollView(.vertical) {
                        content
                            .frame(height: rowHeight * CGFloat(lanes.count), alignment: .top)
                    }
                    // The arrow keys can move to a lane below the ones in view.
                    .onChange(of: focusedLabel) { _, label in
                        if let label { scroller.scrollTo(label) }
                    }
                }
                .frame(height: rowHeight * CGFloat(rowLimit))
            } else {
                content
                    .frame(height: rowHeight * CGFloat(max(lanes.count, 1)), alignment: .top)
            }
        }
        .onKeyPress(.downArrow) {
            moveFocus(by: 1)
            return .handled
        }
        .onKeyPress(.upArrow) {
            moveFocus(by: -1)
            return .handled
        }
        .frame(height: totalHeight)
        .accessibilityElement(children: .contain)
    }

    private func moveFocus(by step: Int) {
        guard !lanes.isEmpty else { return }
        let current = focusedLabel.flatMap { label in lanes.firstIndex { $0.label == label } }
            ?? activeLabel.flatMap { label in lanes.firstIndex { $0.label == label } } ?? -1
        let next = min(max(current + step, 0), lanes.count - 1)
        focusedLabel = lanes[next].label
    }

    private func lanesContent(barsX: CGFloat, labelWidth: CGFloat, compact: Bool,
                              rowHeight: CGFloat, width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            bars(barsX: barsX, rowHeight: rowHeight)
                .frame(width: width, height: rowHeight * CGFloat(max(lanes.count, 1)))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard duration > 0 else { return }
                            let barsWidth = width - barsX
                            guard barsWidth > 0 else { return }
                            let fraction = MeetingPlayerLayout.fraction(x: value.location.x - barsX,
                                                                         width: barsWidth)
                            onSeek(TimeInterval(fraction) * duration)
                        }
                )
            VStack(alignment: .leading, spacing: 0) {
                ForEach(lanes) { lane in
                    laneRow(lane, labelWidth: labelWidth, compact: compact, rowHeight: rowHeight)
                }
            }
            .frame(width: barsX, alignment: .leading)
        }
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    private func laneRow(_ lane: MeetingSpeakerLane, labelWidth: CGFloat, compact: Bool,
                         rowHeight: CGFloat) -> some View {
        let name = displayName(lane.label)
        let isActive = lane.label == activeLabel
        let isChosen = lane.label == onlySpeakerLabel
        return Button {
            onPickSpeaker(lane.label)
        } label: {
            HStack(spacing: TranscriberTheme.spacing8) {
                TranscriberAvatar(name: name, size: MeetingSpeakerLaneMetrics.faceSize,
                                  fontSize: MeetingPageMetrics.transcriptSpeakerAvatarFontSize)
                    .frame(width: rem(MeetingSpeakerLaneMetrics.faceColumnWidth), alignment: .center)
                if !compact {
                    HStack(alignment: .firstTextBaseline, spacing: TranscriberTheme.spacing8) {
                        Text(name)
                            .font(TranscriberTheme.font(size: MeetingPageMetrics.transcriptSpeakerNameSize,
                                                        weight: .medium))
                            .foregroundStyle(isActive ? TranscriberTheme.textPrimary : TranscriberTheme.textSecondary)
                            .transcriberCut(name)
                        if let talk = talkTimes[lane.label], talk > 0 {
                            Text(MeetingPlayerLayout.formatTime(talk))
                                .font(TranscriberTheme.font(size: MeetingPageMetrics.transcriptTimeSize))
                                .monospacedDigit()
                                .foregroundStyle(TranscriberTheme.textTertiary)
                                .transcriberCut(MeetingPlayerLayout.formatTime(talk))
                        }
                    }
                    .frame(width: labelWidth, alignment: .leading)
                }
            }
            .frame(height: rowHeight, alignment: .leading)
            .contentShape(Rectangle())
            .modifier(SidebarRowFeedback(isSelected: false))
        }
        .buttonStyle(.transcriberPlain)
        .id(lane.label)
        .focused($focusedLabel, equals: lane.label)
        .transcriberHelp(name)
        .accessibilityLabel(laneAccessibilityLabel(lane, name: name, isChosen: isChosen))
        .accessibilityAddTraits(isChosen ? .isSelected : [])
    }

    /// What VoiceOver reads for a lane: the speaker, the turns the lane holds and the stored
    /// talk time, then what a press does.
    private func laneAccessibilityLabel(_ lane: MeetingSpeakerLane, name: String, isChosen: Bool) -> String {
        var label = name
        label += ", \(lane.turnCount) \(lane.turnCount == 1 ? "turn" : "turns")"
        if let talk = talkTimes[lane.label], talk > 0 {
            label += ", talk time \(MeetingPlayerLayout.formatTime(talk))"
        }
        label += isChosen ? ", playing only this speaker" : ", play only this speaker"
        return label
    }

    private func bars(barsX: CGFloat, rowHeight: CGFloat) -> some View {
        Canvas { context, size in
            let metrics = TranscriberTheme.metrics
            let trackHeight = metrics.rem(MeetingSpeakerLaneMetrics.trackHeight)
            let barsWidth = size.width - barsX
            guard barsWidth > 0, duration > 0 else { return }
            for (index, lane) in lanes.enumerated() {
                let y = CGFloat(index) * rowHeight + (rowHeight - trackHeight) / 2
                let track = CGRect(x: barsX, y: y, width: barsWidth, height: trackHeight)
                context.fill(
                    Path(roundedRect: track, cornerRadius: metrics.rem(MeetingSpeakerLaneMetrics.trackCorner)),
                    with: .color(TranscriberTheme.backgroundHover)
                )
                let isActive = lane.label == activeLabel
                let barHeight = trackHeight - 2 * metrics.rem(MeetingSpeakerLaneMetrics.barInset)
                for span in lane.spans {
                    let rawX = barsX + CGFloat(span.start / duration) * barsWidth
                    let rawWidth = CGFloat(span.duration / duration) * barsWidth
                    let barY = isActive ? y : y + metrics.rem(MeetingSpeakerLaneMetrics.barInset)
                    let rect = CGRect(x: rawX, y: barY,
                                      width: max(rawWidth, metrics.rem(MeetingSpeakerLaneMetrics.minimumBarWidth)),
                                      height: isActive ? trackHeight : barHeight)
                    context.fill(
                        Path(roundedRect: rect, cornerRadius: metrics.rem(MeetingSpeakerLaneMetrics.barCorner)),
                        with: .color(isActive
                            ? TranscriberTheme.textPrimary
                            : TranscriberTheme.textSecondary.opacity(TranscriberTheme.inactiveBarAlpha))
                    )
                }
            }
            let progress = MeetingSpeakerLanes.fraction(at: currentTime, duration: duration)
            let x = barsX + CGFloat(progress) * barsWidth
            let lineWidth = max(TranscriberTheme.hairline, 1)
            context.fill(
                Path(CGRect(x: x - lineWidth / 2, y: 0, width: lineWidth, height: size.height)),
                with: .color(TranscriberTheme.textPrimary)
            )
            let headWidth = metrics.rem(MeetingSpeakerLaneMetrics.cursorHeadWidth)
            let headHeight = metrics.rem(MeetingSpeakerLaneMetrics.cursorHeadHeight)
            var head = Path()
            head.move(to: CGPoint(x: x - headWidth / 2, y: 0))
            head.addLine(to: CGPoint(x: x + headWidth / 2, y: 0))
            head.addLine(to: CGPoint(x: x, y: headHeight))
            head.closeSubpath()
            context.fill(head, with: .color(TranscriberTheme.textPrimary))
        }
        .accessibilityHidden(true)
    }
}
