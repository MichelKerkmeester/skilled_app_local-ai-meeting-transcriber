// ───────────────────────────────────────────────────────────────
// MODULE: Microphone Bleed Filter Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import FluidAudio
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Microphone bleed filter")
struct MicrophoneBleedFilterTests {

    @Test("drops an identical echo sentence and every injected echo in the measured fixture")
    func dropsIdenticalEchoAndMeasuredFixtureEchoes() {
        let mic = [SpeechSegment(start: 0, end: 2, text: "alpha beta gamma delta epsilon")]
        let system = [SpeechSegment(start: 0, end: 2, text: "alpha beta gamma delta epsilon")]
        let result = MicrophoneBleedFilter.filter(micTurns: mic, systemSegments: system)
        #expect(result.micTurns.isEmpty)
        #expect(result.droppedSentences == 1)
        #expect(result.droppedWords == 5)
        #expect(result.droppedCharacters == "alpha beta gamma delta epsilon".count)

        let fixture = BleedFilterFixtures.measuredShape
        #expect(fixture.micTurns.count == 38)
        #expect(fixture.systemSegments.count == 30)
        #expect(fixture.echoSentences.count == 11)
        #expect(fixture.localSentences.count == 19)
        #expect(fixture.injectedLocalSentences.count == 4)
        #expect(fixture.backchannels.count == 3)
        #expect(fixture.runCharacterCounts.count == 3)
        #expect(fixture.runCharacterCounts.allSatisfy { $0 > 2_000 })
        let fraction = BleedFilterFixtures.sharedTrigramFraction(fixture)
        #expect(abs(fraction - 0.36) < 0.03)
        #expect(fixture.farAwaySentence.hasPrefix(fixture.systemSegments[20].text.prefix(20)))

        let filtered = MicrophoneBleedFilter.filter(
            micTurns: fixture.micTurns,
            systemSegments: fixture.systemSegments
        )
        #expect(filtered.droppedSentences == fixture.expectedDroppedSentences)
        #expect(filtered.droppedWords == fixture.expectedDroppedWords)
        let keptTexts = Set(filtered.micTurns.map(\.text))
        for echo in fixture.echoSentences where echo != fixture.farAwaySentence {
            #expect(!keptTexts.contains(echo))
        }
        #expect(filtered.micTurns.filter { $0.text == fixture.farAwaySentence }.count == 1)
        for local in fixture.localSentences + fixture.injectedLocalSentences + fixture.backchannels {
            #expect(keptTexts.contains(local))
        }
        #expect(keptTexts.contains(fixture.farAwaySentence))
    }

    @Test("keeps a mic sentence with no shared trigram")
    func keepsMicSentenceWithNoSharedTrigrams() {
        let result = MicrophoneBleedFilter.filter(
            micTurns: [SpeechSegment(start: 1, end: 3, text: "we are talking about entirely different things")],
            systemSegments: [SpeechSegment(start: 1, end: 3, text: "nothing in common here today")]
        )
        #expect(result.micTurns.map(\.text) == ["we are talking about entirely different things"])
        #expect(result.droppedSentences == 0)
        #expect(result.droppedWords == 0)
    }

    @Test("keeps a two-word backchannel inside a system window under the word floor")
    func keepsTwoWordBackchannelUnderWordFloor() {
        let result = MicrophoneBleedFilter.filter(
            micTurns: [SpeechSegment(start: 1, end: 1.5, text: "yes right")],
            systemSegments: [SpeechSegment(start: 0.5, end: 2, text: "yes right")]
        )
        #expect(result.micTurns.map(\.text) == ["yes right"])
        #expect(result.droppedSentences == 0)
    }

    @Test("drops only the echo half of a mixed sentence")
    func dropsOnlyEchoHalfOfMixedSentence() {
        let result = MicrophoneBleedFilter.filter(
            micTurns: [SpeechSegment(start: 0, end: 4, text: "so the plan is this. can you hear me okay")],
            systemSegments: [SpeechSegment(start: 1.5, end: 4, text: "can you hear me okay")]
        )
        #expect(result.micTurns.count == 1)
        #expect(result.micTurns[0].text.hasPrefix("so the plan is this"))
        #expect(result.droppedSentences == 1)
        #expect(result.droppedWords == 5)
    }

    @Test("keeps the same text when the system segment is outside the padded time window")
    func keepsMatchingSentenceOutsideTimeWindow() {
        let text = "we will review the quarterly budget tomorrow morning"
        let result = MicrophoneBleedFilter.filter(
            micTurns: [SpeechSegment(start: 60, end: 63, text: text)],
            systemSegments: [SpeechSegment(start: 0, end: 3, text: text)]
        )
        #expect(result.micTurns.map(\.text) == [text])
        #expect(result.droppedSentences == 0)
    }

    @Test("keeps a 0.59 overlap ratio and drops 0.61 at the 0.6 boundary")
    func boundaryThresholdKeepsPointFiveNineAndDropsPointSixOne() {
        let words = (0..<102).map { "token\(String(format: "%03d", $0))" }
        let sentence = words.joined(separator: " ")
        let mic = [SpeechSegment(start: 0, end: 10, text: sentence)]
        let lower = words.prefix(61).joined(separator: " ")
        let upper = words.prefix(63).joined(separator: " ")

        let kept = MicrophoneBleedFilter.filter(
            micTurns: mic,
            systemSegments: [SpeechSegment(start: 0, end: 10, text: lower)]
        )
        #expect(kept.micTurns.count == 1)
        #expect(kept.droppedSentences == 0)

        let dropped = MicrophoneBleedFilter.filter(
            micTurns: mic,
            systemSegments: [SpeechSegment(start: 0, end: 10, text: upper)]
        )
        #expect(dropped.micTurns.isEmpty)
        #expect(dropped.droppedSentences == 1)
    }

    @Test("normalizes punctuation, case and Devanagari combining marks")
    func normalizesPunctuationCaseAndDevanagariCombiningMarks() {
        #expect(
            MicrophoneBleedFilter.normalizedText("Hello, WORLD! रिश्ते में संवाद")
                == "hello world रिश्ते में संवाद"
        )

        let punctuation = MicrophoneBleedFilter.filter(
            micTurns: [SpeechSegment(start: 0, end: 2, text: "The Quick, Brown Fox!")],
            systemSegments: [SpeechSegment(start: 0, end: 2, text: "the quick brown fox")]
        )
        #expect(punctuation.micTurns.isEmpty)
        #expect(punctuation.droppedSentences == 1)

        let devanagari = MicrophoneBleedFilter.filter(
            micTurns: [SpeechSegment(start: 0, end: 2, text: "विस्तार से बताइए कृपया")],
            systemSegments: [SpeechSegment(start: 0, end: 2, text: "रिश्ते में संवाद जरूरी है")]
        )
        #expect(devanagari.micTurns.map(\.text) == ["विस्तार से बताइए कृपया"])
        #expect(devanagari.droppedSentences == 0)
    }

    @Test("leaves mic turns untouched without an overlapping system segment and returns zero counts")
    func leavesMicTurnsUntouchedWithoutOverlappingSystemSegments() {
        let mic = [
            SpeechSegment(start: 0, end: 2, text: "first local sentence"),
            SpeechSegment(start: 4, end: 6, text: "second local sentence"),
        ]
        let result = MicrophoneBleedFilter.filter(
            micTurns: mic,
            systemSegments: [SpeechSegment(start: 100, end: 104, text: "first local sentence")],
            configuration: BleedFilterConfiguration()
        )
        #expect(result.micTurns.map(\.text) == mic.map(\.text))
        #expect(result.droppedSentences == 0)
        #expect(result.droppedWords == 0)
        #expect(result.droppedCharacters == 0)
    }

    @Test("preserveAll keeps every mic turn for a user who turns the filter off")
    func preserveAllKeepsEveryMicTurn() {
        let text = "we will review the quarterly budget tomorrow morning"
        let result = MicrophoneBleedFilter.filter(
            micTurns: [SpeechSegment(start: 0, end: 3, text: text)],
            systemSegments: [SpeechSegment(start: 0, end: 3, text: text)],
            configuration: .preserveAll
        )
        #expect(result.micTurns.map(\.text) == [text])
        #expect(result.droppedSentences == 0)
        #expect(result.droppedWords == 0)
    }

    @Test("windowed filter matches the plain scan on invented inputs")
    func windowedFilterMatchesPlainScan() {
        let configurations: [BleedFilterConfiguration] = [
            .default,
            .preserveAll,
            BleedFilterConfiguration(windowPaddingSeconds: 0),
            BleedFilterConfiguration(overlapThreshold: 0.5, windowPaddingSeconds: 2.5),
            BleedFilterConfiguration(minimumSentenceWords: 2, minimumSharedTrigrams: 1),
        ]
        for trial in 0..<120 {
            let input = Self.inventedInput(seed: UInt64(0xb1eed_0001 &+ UInt64(trial) &* 0x9e37_79b9), trial: trial)
            let configuration = configurations[trial % configurations.count]
            let expected = Self.plainFilter(micTurns: input.mic, systemSegments: input.system, configuration: configuration)
            let actual = MicrophoneBleedFilter.filter(micTurns: input.mic, systemSegments: input.system, configuration: configuration)
            #expect(Self.sameResult(actual, expected), "trial \(trial)")
        }
        let nanMic = [SpeechSegment(start: .nan, end: 2, text: "alpha beta gamma delta")]
        let nanSystem = [SpeechSegment(start: 0, end: 2, text: "alpha beta gamma delta")]
        #expect(Self.sameResult(
            MicrophoneBleedFilter.filter(micTurns: nanMic, systemSegments: nanSystem),
            Self.plainFilter(micTurns: nanMic, systemSegments: nanSystem, configuration: .default)
        ))
    }

    private static func sameResult(_ lhs: BleedFilterResult, _ rhs: BleedFilterResult) -> Bool {
        func sameTurns(_ left: [SpeechSegment], _ right: [SpeechSegment]) -> Bool {
            left.count == right.count && zip(left, right).allSatisfy {
                $0.start.bitPattern == $1.start.bitPattern && $0.end.bitPattern == $1.end.bitPattern && $0.text == $1.text
            }
        }
        guard sameTurns(lhs.micTurns, rhs.micTurns),
              lhs.droppedSentences == rhs.droppedSentences,
              lhs.droppedWords == rhs.droppedWords,
              lhs.droppedCharacters == rhs.droppedCharacters,
              lhs.turnsWithDrops.count == rhs.turnsWithDrops.count else { return false }
        return lhs.turnsWithDrops.allSatisfy { key, turns in
            rhs.turnsWithDrops[key].map { sameTurns(turns, $0) } ?? false
        }
    }

    private struct InventedRng: RandomNumberGenerator {
        var state: UInt64
        mutating func next() -> UInt64 {
            state &+= 0x9e37_79b9_7f4a_7c15
            var value = state
            value = (value ^ (value >> 30)) &* 0xbf58_476d_1ce4_e5b9
            value = (value ^ (value >> 27)) &* 0x94d0_49bb_1331_11eb
            return value ^ (value >> 31)
        }
        mutating func below(_ bound: Int) -> Int { bound > 0 ? Int(next() % UInt64(bound)) : 0 }
    }

    private static func inventedInput(seed: UInt64, trial: Int) -> (mic: [SpeechSegment], system: [SpeechSegment]) {
        var rng = InventedRng(state: seed)
        let texts = [
            "alpha beta gamma delta", "alpha beta gamma delta epsilon", "Alpha, BETA gamma delta!",
            "one two three four five", "yes right", "so the plan is this. can you hear me okay",
            "can you hear me okay", "completely different words here now", "a b c d e f",
            "token1 token2 token3 token4",
        ]
        func turn() -> SpeechSegment {
            let start = Double(rng.below(20)) * 0.5
            let length = [0.0, 0.05, 0.5, 1, 2, 4][rng.below(6)]
            return SpeechSegment(start: start, end: start + length, text: texts[rng.below(texts.count)])
        }
        var mic = (0..<rng.below(15)).map { _ in turn() }
        var system = (0..<rng.below(15)).map { _ in turn() }
        if trial % 3 == 0 {
            mic.reverse()
            system.reverse()
        } else if trial % 3 == 1 {
            mic.shuffle(using: &rng)
        }
        return (mic, system)
    }

    private static func plainFilter(
        micTurns: [SpeechSegment],
        systemSegments: [SpeechSegment],
        configuration: BleedFilterConfiguration
    ) -> BleedFilterResult {
        guard configuration.isEnabled else {
            return BleedFilterResult(micTurns: micTurns, droppedSentences: 0, droppedWords: 0, droppedCharacters: 0)
        }
        func words(in normalized: String) -> [String] {
            normalized.isEmpty ? [] : normalized.split(separator: " ").map(String.init)
        }
        func trigrams(in words: [String]) -> Set<String> {
            guard words.count >= 3 else { return [] }
            var result = Set<String>()
            for index in 0..<(words.count - 2) {
                result.insert("\(words[index]) \(words[index + 1]) \(words[index + 2])")
            }
            return result
        }
        func overlaps(_ segment: SpeechSegment, paddedStart: Double, paddedEnd: Double) -> Bool {
            let end = max(segment.end, segment.start)
            return segment.start <= paddedEnd && paddedStart <= end
        }
        struct Entry {
            let paddedStart: Double
            let paddedEnd: Double
            let trigrams: Set<String>
        }
        let entries = systemSegments.map { segment in
            Entry(
                paddedStart: segment.start - configuration.windowPaddingSeconds,
                paddedEnd: segment.end + configuration.windowPaddingSeconds,
                trigrams: trigrams(in: words(in: MicrophoneBleedFilter.normalizedText(segment.text)))
            )
        }
        let hasSystem = !entries.isEmpty
        var keptTurns: [SpeechSegment] = []
        var droppedSentences = 0
        var droppedWords = 0
        var droppedCharacters = 0
        var turnsWithDrops: [Int: [SpeechSegment]] = [:]
        for (turnIndex, turn) in micTurns.enumerated() {
            let droppedBefore = droppedSentences
            let keptBefore = keptTurns.count
            let overlappingSystem = hasSystem && entries.contains {
                overlaps(turn, paddedStart: $0.paddedStart, paddedEnd: $0.paddedEnd)
            }
            let sentences: [SpeechSegment] = overlappingSystem
                ? SentenceTimeline.split(text: turn.text, start: turn.start, end: max(turn.end, turn.start + 0.1))
                : [turn]
            for sentence in sentences {
                let sentenceWords = words(in: MicrophoneBleedFilter.normalizedText(sentence.text))
                guard sentenceWords.count >= configuration.minimumSentenceWords else {
                    keptTurns.append(sentence)
                    continue
                }
                let candidates = hasSystem ? entries.filter {
                    overlaps(sentence, paddedStart: $0.paddedStart, paddedEnd: $0.paddedEnd)
                } : []
                guard !candidates.isEmpty else {
                    keptTurns.append(sentence)
                    continue
                }
                let sentenceTrigrams = trigrams(in: sentenceWords)
                guard !sentenceTrigrams.isEmpty else {
                    keptTurns.append(sentence)
                    continue
                }
                let systemTrigrams = candidates.reduce(into: Set<String>()) { $0.formUnion($1.trigrams) }
                let sharedCount = sentenceTrigrams.reduce(0) { $0 + (systemTrigrams.contains($1) ? 1 : 0) }
                let overlapRatio = Double(sharedCount) / Double(sentenceTrigrams.count)
                if sharedCount >= configuration.minimumSharedTrigrams && overlapRatio >= configuration.overlapThreshold {
                    droppedSentences += 1
                    droppedWords += sentenceWords.count
                    droppedCharacters += sentence.text.count
                } else {
                    keptTurns.append(sentence)
                }
            }
            if droppedSentences > droppedBefore {
                turnsWithDrops[turnIndex] = Array(keptTurns[keptBefore...])
            }
        }
        return BleedFilterResult(
            micTurns: keptTurns,
            droppedSentences: droppedSentences,
            droppedWords: droppedWords,
            droppedCharacters: droppedCharacters,
            turnsWithDrops: turnsWithDrops
        )
    }
}
