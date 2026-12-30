// ───────────────────────────────────────────────────────────────
// MODULE: Transcript Reconciler
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import FluidAudio
import Foundation
import TranscriberCore

// MARK: - 2. RECONCILED TRANSCRIPT INPUTS
struct ReconciledTranscriptInputs {
    let micSegments: [SpeechSegment]
    let systemSegments: [SpeechSegment]
    let diarizationSegments: [TimedSpeakerSegment]?
    /// Significant in-room speakers only; nil when the mic channel stays "You".
    var micDiarizationSegments: [TimedSpeakerSegment]? = nil
    var bleedFilter: BleedFilterResult = BleedFilterResult(
        micTurns: [],
        droppedSentences: 0,
        droppedWords: 0,
        droppedCharacters: 0
    )
}

// MARK: - 3. TRANSCRIPT RECONCILER
enum TranscriptReconciler {
    private enum Source {
        case mic
        case system
    }

    private struct WindowCandidate {
        let source: Source
        let segment: SpeechSegment
        let paddedStart: TimeInterval
        let paddedEnd: TimeInterval
    }

    private struct OverlapWindow {
        let start: TimeInterval
        let end: TimeInterval
        let micTurns: [SpeechSegment]
        let systemTurns: [SpeechSegment]
    }

    private static let overlapPaddingSeconds: TimeInterval = 0.25
    private static let turnMergeGapSeconds: TimeInterval = 0.35

    static func reconcile(
        micTurns: [SpeechSegment],
        systemSegments: [SpeechSegment],
        diarizationSegments: [TimedSpeakerSegment]?,
        micDiarizationSegments: [TimedSpeakerSegment]? = nil,
        bleedFilter: BleedFilterConfiguration = .default
    ) -> ReconciledTranscriptInputs {
        let localDiarization = SpeakerAttribution.localDiarization(from: micDiarizationSegments)
        let micSpeaker = micSpeakerResolver(for: localDiarization)
        // With several local speakers, attribute per sentence before merging back.
        let attributableMicTurns = micSpeaker == nil ? micTurns : MicTurnNormalizer.sentenceSegments(micTurns)
        let normalizedMicTurns = mergeReadableSegments(sortedSegments(attributableMicTurns), speakerOf: micSpeaker)
        let normalizedSystemTurns = sortedSegments(dedupeSystemSegments(systemSegments))
        let filtered = MicrophoneBleedFilter.filter(
            micTurns: normalizedMicTurns,
            systemSegments: normalizedSystemTurns,
            configuration: bleedFilter
        )
        if filtered.droppedSentences > 0 {
            fputs("[meeting] bleed filter dropped \(filtered.droppedSentences) mic sentences (\(filtered.droppedWords) words)\n", stderr)
        }
        let windows = buildWindows(
            micTurns: filtered.micTurns,
            systemTurns: normalizedSystemTurns
        )

        var keptMicTurns: [SpeechSegment] = []
        var keptSystemTurns: [SpeechSegment] = []

        for window in windows {
            let reconciledWindow = reconcile(window, micSpeaker: micSpeaker)
            keptMicTurns.append(contentsOf: reconciledWindow.micTurns)
            keptSystemTurns.append(contentsOf: reconciledWindow.systemTurns)
        }

        return ReconciledTranscriptInputs(
            micSegments: sortedSegments(keptMicTurns),
            systemSegments: sortedSegments(keptSystemTurns),
            diarizationSegments: diarizationSegments,
            micDiarizationSegments: localDiarization,
            bleedFilter: filtered
        )
    }

    private static func reconcile(_ window: OverlapWindow, micSpeaker: MicSpeakerResolver?) -> OverlapWindow {
        let mergedMicTurns = mergeReadableSegments(window.micTurns, speakerOf: micSpeaker)
        let keptSystemTurns = sortedSegments(dedupeSystemSegments(window.systemTurns))

        guard !mergedMicTurns.isEmpty, !keptSystemTurns.isEmpty else {
            return OverlapWindow(
                start: window.start,
                end: window.end,
                micTurns: mergedMicTurns,
                systemTurns: keptSystemTurns
            )
        }

        let keptMicTurns = mergeReadableSegments(
            mergedMicTurns.filter { shouldKeepMicTurn($0, overlappingSystemTurns: keptSystemTurns) },
            speakerOf: micSpeaker
        )

        return OverlapWindow(
            start: window.start,
            end: window.end,
            micTurns: keptMicTurns,
            systemTurns: keptSystemTurns
        )
    }

    private static func buildWindows(
        micTurns: [SpeechSegment],
        systemTurns: [SpeechSegment]
    ) -> [OverlapWindow] {
        let candidates =
            micTurns.map { makeCandidate(source: .mic, segment: $0) } +
            systemTurns.map { makeCandidate(source: .system, segment: $0) }

        let orderedCandidates = candidates.sorted { lhs, rhs in
            if lhs.paddedStart == rhs.paddedStart {
                return lhs.paddedEnd < rhs.paddedEnd
            }
            return lhs.paddedStart < rhs.paddedStart
        }

        var windows: [OverlapWindow] = []
        var currentStart: TimeInterval?
        var currentEnd: TimeInterval = 0
        var currentMicTurns: [SpeechSegment] = []
        var currentSystemTurns: [SpeechSegment] = []

        func flushCurrentWindow() {
            guard let currentStart else { return }
            windows.append(
                OverlapWindow(
                    start: currentStart,
                    end: currentEnd,
                    micTurns: sortedSegments(currentMicTurns),
                    systemTurns: sortedSegments(currentSystemTurns)
                )
            )
            currentMicTurns.removeAll(keepingCapacity: false)
            currentSystemTurns.removeAll(keepingCapacity: false)
        }

        for candidate in orderedCandidates {
            if currentStart != nil {
                if candidate.paddedStart <= currentEnd {
                    currentEnd = max(currentEnd, candidate.paddedEnd)
                } else {
                    flushCurrentWindow()
                    currentStart = candidate.paddedStart
                    currentEnd = candidate.paddedEnd
                }
            } else {
                currentStart = candidate.paddedStart
                currentEnd = candidate.paddedEnd
            }

            switch candidate.source {
            case .mic:
                currentMicTurns.append(candidate.segment)
            case .system:
                currentSystemTurns.append(candidate.segment)
            }
        }

        flushCurrentWindow()
        return windows
    }

    private static func makeCandidate(source: Source, segment: SpeechSegment) -> WindowCandidate {
        WindowCandidate(
            source: source,
            segment: segment,
            paddedStart: segment.start - overlapPaddingSeconds,
            paddedEnd: segment.end + overlapPaddingSeconds
        )
    }

    /// Preserve-first: keep all non-empty mic turns. System capture is the
    /// remote source of truth; deleting a real local turn is irreversible.
    private static func shouldKeepMicTurn(
        _ micTurn: SpeechSegment,
        overlappingSystemTurns: [SpeechSegment]
    ) -> Bool {
        guard !overlappingSystemTurns.isEmpty else { return true }
        return !MicrophoneBleedFilter.normalizedText(micTurn.text).isEmpty
    }

    /// Resolves the local (mic) speaker of a turn; nil when not attributable.
    typealias MicSpeakerResolver = (SpeechSegment) -> String?

    /// nil unless `SpeakerAttribution.localDiarization` found several in-room voices.
    private static func micSpeakerResolver(for localDiarization: [TimedSpeakerSegment]?) -> MicSpeakerResolver? {
        guard let localDiarization else { return nil }
        let intervals = SpeakerIntervals(localDiarization)
        return { intervals.speakerID(for: $0) }
    }

    private static func mergeReadableSegments(
        _ segments: [SpeechSegment],
        speakerOf: MicSpeakerResolver? = nil
    ) -> [SpeechSegment] {
        guard !segments.isEmpty else { return [] }

        let orderedSegments = sortedSegments(segments)
        var merged: [SpeechSegment] = [orderedSegments[0]]
        var currentSpeaker = speakerOf?(orderedSegments[0])

        for segment in orderedSegments.dropFirst() {
            guard let previous = merged.last else {
                merged.append(segment)
                continue
            }

            let gap = max(0, segment.start - previous.end)
            let speaker = speakerOf?(segment)
            let combined = SpeechSegment(
                start: previous.start,
                end: max(previous.end, segment.end),
                text: joinText(previous.text, segment.text)
            )
            // Later passes and the formatter re-attribute the merged range, so a
            // merge must not change who that range resolves to.
            let keepsSpeaker = speakerOf.map { speaker == currentSpeaker && $0(combined) == currentSpeaker } ?? true
            if gap <= turnMergeGapSeconds && keepsSpeaker {
                merged[merged.count - 1] = combined
            } else {
                merged.append(segment)
                currentSpeaker = speaker
            }
        }

        return merged
    }

    /// Internal so tests can hold it against the plain all-pairs reading.
    static func dedupeSystemSegments(_ systemSegments: [SpeechSegment]) -> [SpeechSegment] {
        let orderedSegments = sortedSegments(systemSegments)
        // Each text is read once here, instead of once per pair that overlaps. The
        // values are the same ones the pair test used to recompute.
        let normalizedTexts = orderedSegments.map { MicrophoneBleedFilter.normalizedText($0.text) }
        let visibleLengths = orderedSegments.map { visibleLength(of: $0.text) }
        var tokenSets: [Set<String>?] = Array(repeating: nil, count: orderedSegments.count)

        func tokens(at index: Int) -> Set<String> {
            if let cached = tokenSets[index] {
                return cached
            }
            let built = tokenSet(from: normalizedTexts[index])
            tokenSets[index] = built
            return built
        }

        func isDuplicate(of index: Int, other otherIndex: Int) -> Bool {
            // The cheap time test comes first; text and token work only
            // runs for a pair that actually overlaps.
            let segment = orderedSegments[index]
            let otherSegment = orderedSegments[otherIndex]
            let duration = max(segment.end - segment.start, 0.1)
            let overlapStart = max(segment.start, otherSegment.start)
            let overlapEnd = min(segment.end, otherSegment.end)
            guard overlapEnd > overlapStart, (overlapEnd - overlapStart) / duration >= 0.5 else { return false }
            let normalizedOtherText = normalizedTexts[otherIndex]
            guard !normalizedOtherText.isEmpty else { return false }
            if normalizedOtherText.contains(normalizedTexts[index]) {
                return true
            }
            return tokenContainmentRatio(source: tokens(at: index), target: tokens(at: otherIndex)) >= 0.67
        }

        // Only finite times have a usable order. With a missing or endless time
        // the start-order stop below means nothing, so those inputs keep the
        // plain scan over every other turn.
        let allTimesFinite = orderedSegments.allSatisfy { $0.start.isFinite && $0.end.isFinite }

        var kept: [SpeechSegment] = []
        kept.reserveCapacity(orderedSegments.count)
        for index in orderedSegments.indices {
            guard !normalizedTexts[index].isEmpty else { continue }
            let segment = orderedSegments[index]
            var shouldDrop = false
            // A turn of twelve visible characters or more was never dropped, whatever
            // it overlapped, so there is nothing to look for.
            if visibleLengths[index] < 12 {
                if allTimesFinite {
                    let duration = max(segment.end - segment.start, 0.1)
                    // No other turn can cover half of this one when its own span is
                    // shorter than half that duration, so it cannot be dropped.
                    if segment.end - segment.start >= 0.5 * duration {
                        // Later turns in start order can only matter while they start
                        // before this turn ends, so the scan stops there; the plain
                        // overlap test still decides. Earlier turns have no such
                        // stop, so they are read newest first, cheap test only.
                        for otherIndex in (index + 1)..<orderedSegments.count {
                            if orderedSegments[otherIndex].start >= segment.end { break }
                            if isDuplicate(of: index, other: otherIndex) {
                                shouldDrop = true
                                break
                            }
                        }
                        if !shouldDrop {
                            var otherIndex = index - 1
                            while otherIndex >= 0 {
                                if isDuplicate(of: index, other: otherIndex) {
                                    shouldDrop = true
                                    break
                                }
                                otherIndex -= 1
                            }
                        }
                    }
                } else {
                    for otherIndex in orderedSegments.indices where otherIndex != index {
                        if isDuplicate(of: index, other: otherIndex) {
                            shouldDrop = true
                            break
                        }
                    }
                }
            }
            if !shouldDrop {
                kept.append(segment)
            }
        }
        return kept
    }

    private static func sortedSegments(_ segments: [SpeechSegment]) -> [SpeechSegment] {
        segments.sorted { lhs, rhs in
            if lhs.start == rhs.start {
                return lhs.text < rhs.text
            }
            return lhs.start < rhs.start
        }
    }

    private static func overlapCoverage(
        of segment: SpeechSegment,
        across otherSegments: [SpeechSegment]
    ) -> Double {
        let duration = max(segment.end - segment.start, 0.1)
        let overlap = unionOverlapDuration(of: segment, across: otherSegments)
        return overlap / duration
    }

    private static func unionOverlapDuration(
        of segment: SpeechSegment,
        across otherSegments: [SpeechSegment]
    ) -> TimeInterval {
        let clippedIntervals = otherSegments.compactMap { otherSegment -> (TimeInterval, TimeInterval)? in
            let overlapStart = max(segment.start, otherSegment.start)
            let overlapEnd = min(segment.end, otherSegment.end)
            guard overlapEnd > overlapStart else { return nil }
            return (overlapStart, overlapEnd)
        }.sorted { lhs, rhs in
            if lhs.0 == rhs.0 {
                return lhs.1 < rhs.1
            }
            return lhs.0 < rhs.0
        }

        guard var current = clippedIntervals.first else { return 0 }
        var total: TimeInterval = 0

        for interval in clippedIntervals.dropFirst() {
            if interval.0 <= current.1 {
                current.1 = max(current.1, interval.1)
            } else {
                total += current.1 - current.0
                current = interval
            }
        }

        total += current.1 - current.0
        return total
    }

    private static func tokenSet(from text: String) -> Set<String> {
        Set(text.split(separator: " ").map(String.init))
    }

    private static func tokenContainmentRatio(source: Set<String>, target: Set<String>) -> Double {
        guard !source.isEmpty else { return 0 }
        return Double(source.intersection(target).count) / Double(source.count)
    }

    private static func visibleLength(of text: String) -> Int {
        text.unicodeScalars.reduce(0) { partialResult, scalar in
            partialResult + (CharacterSet.whitespacesAndNewlines.contains(scalar) ? 0 : 1)
        }
    }

    private static func joinText(_ lhs: String, _ rhs: String) -> String {
        guard !lhs.isEmpty else { return rhs }
        guard !rhs.isEmpty else { return lhs }
        guard let lhsLast = lhs.last, let rhsFirst = rhs.first else {
            return lhs + rhs
        }

        if lhsLast.isWhitespace || rhsFirst.isWhitespace || rhsFirst.isPunctuation {
            return lhs + rhs
        }

        if lhsLast.isPunctuation {
            return lhs + " " + rhs
        }

        return lhs + " " + rhs
    }
}
