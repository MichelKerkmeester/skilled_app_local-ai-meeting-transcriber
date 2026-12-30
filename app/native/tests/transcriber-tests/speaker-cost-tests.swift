// ───────────────────────────────────────────────────────────────
// MODULE: Speaker Cost Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The speaker lookup after Stop looks only at the intervals near a turn, and names the same
// speaker as a read of the whole list.
import FluidAudio
import Testing
@testable import TranscriberApp
import TranscriberCore

@Suite("SpeakerCost")
struct SpeakerCostTests {
    private struct Seeded: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9E37_79B9_7F4A_7C15
            var value = state
            value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
            value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
            return value ^ (value >> 31)
        }
    }

    private func interval(_ id: String, _ start: Float, _ end: Float) -> TimedSpeakerSegment {
        TimedSpeakerSegment(speakerId: id, embedding: [], startTimeSeconds: start, endTimeSeconds: end, qualityScore: 1)
    }

    /// The conservative file rule over the whole list.
    private func present(_ turn: SpeechSegment, in list: [TimedSpeakerSegment]) -> Set<String> {
        Set(list.filter {
            min(Double($0.endTimeSeconds), turn.end) > max(Double($0.startTimeSeconds), turn.start)
        }.map(\.speakerId))
    }

    private func requireSame(_ list: [TimedSpeakerSegment], _ turns: [SpeechSegment]) {
        let intervals = SpeakerIntervals(list)
        for turn in turns {
            #expect(intervals.speakerID(for: turn) == SpeakerAttribution.speakerID(for: turn, in: list),
                    "turn \(turn.start) to \(turn.end)")
            #expect(present(turn, in: intervals.near(turn.start, turn.end)) == present(turn, in: list))
        }
    }

    @Test("an hour of turns reads a few intervals each, not all of them")
    func sparse() {
        let voices = SpeedFixtures.voices(3_600)
        let intervals = SpeakerIntervals(voices)
        let turns = SpeedFixtures.turns(3_600)
        let read = turns.reduce(0) { $0 + intervals.near($1.start, $1.end).count }

        #expect(read <= turns.count * 2)
        requireSame(voices, stride(from: 0, to: 3_600, by: 97).map { turns[$0] })
    }

    @Test("lists out of order, overlapping, nested and reversed give the same speakers")
    func seeded() {
        var random = Seeded(state: 155)
        for round in 0..<200 {
            let count = 1 + Int(random.next() % 40)
            var list = (0..<count).map { _ in
                // Quarter seconds, so equal starts, equal ends and tied overlaps are common.
                let start = Float(random.next() % 400) / 4
                let length = Float(random.next() % 24) / 4 - 0.5
                return interval(["a", "b", "c"][Int(random.next() % 3)], start, start + length)
            }
            if round % 4 == 0 { list.append(interval("long", 0, 200)) }
            if round % 2 == 0 { list.sort { $0.startTimeSeconds < $1.startTimeSeconds } }
            let turns = (0..<40).map { _ in
                let start = Double(random.next() % 480) / 4 - 5
                return SpeechSegment(start: start, end: start + Double(random.next() % 40) / 4 - 0.5, text: "x")
            }
            requireSame(list, turns)
        }
    }

    @Test("a time that is not a number, and an empty list, are read as before")
    func broken() {
        let turns = [SpeechSegment(start: 1, end: 3, text: "x"), SpeechSegment(start: .nan, end: 3, text: "x"),
                     SpeechSegment(start: 1, end: .infinity, text: "x")]
        requireSame([], turns)
        requireSame([interval("a", 0, 2), interval("b", .nan, 4), interval("c", 2, .infinity)], turns)
    }

    @Test("boundaries and the two second reach stay as they were")
    func boundaries() {
        let list = [interval("a", 0, 2), interval("b", 2, 4), interval("c", 10, 12)]
        requireSame(list, [(2.0, 2.0), (4.0, 5.0), (6.0, 6.0), (7.9, 8.0), (13.9, 14.0), (15, 16), (0, 12)]
            .map { SpeechSegment(start: $0.0, end: $0.1, text: "x") })
    }
}
