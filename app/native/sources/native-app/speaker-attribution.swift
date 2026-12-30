// ───────────────────────────────────────────────────────────────
// MODULE: Speaker Attribution
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import FluidAudio
import Foundation

/// Matches ASR segments to diarizer speakers by time. Shared by the reconciler
/// (which must not merge turns across a speaker change) and the formatter (which
/// labels them), so both always agree on who spoke a segment.
enum SpeakerAttribution {
    static let nearestSpeakerMaxGapSeconds: Float = 2.0
    /// Provisional minimum evidence for a separate local identity, not an echo
    /// detector. Do not require a fraction of meeting duration: brief guests
    /// remain legitimate speakers even in long meetings.
    static let minimumLocalSpeakerSeconds: Float = 5

    /// Diarizer IDs that spoke long enough to count as a distinct in-room voice.
    static func significantSpeakerIDs(in diarizationSegments: [TimedSpeakerSegment]) -> Set<String> {
        var total: Float = 0
        var durationBySpeaker: [String: Float] = [:]
        for segment in diarizationSegments {
            let duration = max(0, segment.endTimeSeconds - segment.startTimeSeconds)
            durationBySpeaker[segment.speakerId, default: 0] += duration
            total += duration
        }
        guard total > 0 else { return [] }
        return Set(durationBySpeaker.filter { _, duration in
            duration >= minimumLocalSpeakerSeconds
        }.keys)
    }

    /// The single "is the room really multi-speaker" decision for the mic channel.
    /// nil when the room effectively had one voice (the mic stays "You");
    /// otherwise only the significant speakers' segments.
    static func localDiarization(from micDiarizationSegments: [TimedSpeakerSegment]?) -> [TimedSpeakerSegment]? {
        guard let micDiarizationSegments else { return nil }
        let speakerIDs = significantSpeakerIDs(in: micDiarizationSegments)
        guard speakerIDs.count > 1 else { return nil }
        return micDiarizationSegments.filter { speakerIDs.contains($0.speakerId) }
    }

    /// Raw diarizer speaker ID with the largest total time overlap, falling back
    /// to the nearest diarized speech within `nearestSpeakerMaxGapSeconds`.
    static func speakerID(
        for segment: SpeechSegment,
        in diarizationSegments: [TimedSpeakerSegment]
    ) -> String? {
        let bounds = bounds(of: segment)
        return speakerID(bounds, overlapping: diarizationSegments, nearestIn: diarizationSegments)
    }

    fileprivate static func bounds(of segment: SpeechSegment) -> (start: Float, end: Float) {
        // Ensure non-zero duration
        (Float(segment.start), Float(max(segment.end, segment.start + 0.1)))
    }

    /// `candidates` holds every interval that can overlap the turn, in the order of the whole list.
    fileprivate static func speakerID(
        _ turn: (start: Float, end: Float),
        overlapping candidates: [TimedSpeakerSegment],
        nearestIn diarizationSegments: [TimedSpeakerSegment]
    ) -> String? {
        let (segStart, segEnd) = turn

        // Sum per speaker: a turn spanning A–B–A belongs to A even when B has the
        // single longest diarized stretch.
        var overlapBySpeaker: [String: Float] = [:]
        for diarSeg in candidates {
            let overlapStart = max(segStart, diarSeg.startTimeSeconds)
            let overlapEnd = min(segEnd, diarSeg.endTimeSeconds)
            let overlap = overlapEnd - overlapStart
            if overlap > 0 {
                overlapBySpeaker[diarSeg.speakerId, default: 0] += overlap
            }
        }

        // Ties break by speaker ID so attribution is deterministic.
        if let best = overlapBySpeaker.max(by: { $0.value == $1.value ? $0.key > $1.key : $0.value < $1.value }) {
            return best.key
        }
        return nearestSpeakerID(segmentStart: segStart, segmentEnd: segEnd, in: diarizationSegments)
    }

    private static func nearestSpeakerID(
        segmentStart: Float,
        segmentEnd: Float,
        in diarizationSegments: [TimedSpeakerSegment]
    ) -> String? {
        let segMidpoint = (segmentStart + segmentEnd) / 2

        let nearest = diarizationSegments.min { lhs, rhs in
            temporalGap(between: segMidpoint, and: lhs) < temporalGap(between: segMidpoint, and: rhs)
        }

        guard let nearest else { return nil }
        return temporalGap(between: segMidpoint, and: nearest) <= nearestSpeakerMaxGapSeconds ? nearest.speakerId : nil
    }

    private static func temporalGap(
        between point: Float,
        and diarizationSegment: TimedSpeakerSegment
    ) -> Float {
        if point < diarizationSegment.startTimeSeconds {
            return diarizationSegment.startTimeSeconds - point
        }
        if point > diarizationSegment.endTimeSeconds {
            return point - diarizationSegment.endTimeSeconds
        }
        return 0
    }
}

/// The intervals of one route in time order, so a turn is matched against those near it and not
/// against every one. Built for one pass over the turns and dropped after it.
struct SpeakerIntervals {
    let segments: [TimedSpeakerSegment]
    /// Positions in `segments`, by start.
    private let order: [Int]
    private let starts: [Double]
    /// The greatest end up to each position, so a long interval is not lost behind later short ones.
    private let latestEnds: [Double]

    init(_ segments: [TimedSpeakerSegment]) {
        self.segments = segments
        // A time that is not a number has no place in an order, so such a list is read whole.
        guard segments.allSatisfy({ $0.startTimeSeconds.isFinite && $0.endTimeSeconds.isFinite }) else {
            (order, starts, latestEnds) = ([], [], [])
            return
        }
        let order = segments.indices.sorted { segments[$0].startTimeSeconds < segments[$1].startTimeSeconds }
        var latest = -Double.infinity
        self.order = order
        starts = order.map { Double(segments[$0].startTimeSeconds) }
        latestEnds = order.map {
            latest = max(latest, Double(segments[$0].endTimeSeconds))
            return latest
        }
    }

    /// Every interval that can overlap the span, and maybe some that do not, in the order of
    /// `segments`, so sums and ties come out as they do over the whole list.
    func near(_ start: Double, _ end: Double) -> [TimedSpeakerSegment] {
        guard !order.isEmpty, start.isFinite, end.isFinite else { return segments }
        let low = Self.first(in: latestEnds) { $0 > start }
        let high = Self.first(in: starts) { $0 >= end }
        guard low < high else { return [] }
        // Most of the list anyway: putting it back in order would cost more than reading it all.
        guard high - low <= order.count / 2 else { return segments }
        return order[low..<high].sorted().map { segments[$0] }
    }

    func speakerID(for segment: SpeechSegment) -> String? {
        let turn = SpeakerAttribution.bounds(of: segment)
        return SpeakerAttribution.speakerID(turn, overlapping: near(Double(turn.start), Double(turn.end)),
                                            nearestIn: segments)
    }

    /// The first position of a rising list where `isPast` holds, or its length.
    private static func first(in values: [Double], where isPast: (Double) -> Bool) -> Int {
        var low = 0, high = values.count
        while low < high {
            let middle = (low + high) / 2
            if isPast(values[middle]) { high = middle } else { low = middle + 1 }
        }
        return low
    }
}
