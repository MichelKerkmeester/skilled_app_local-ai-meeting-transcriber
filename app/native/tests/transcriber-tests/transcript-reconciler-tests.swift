// ───────────────────────────────────────────────────────────────
// MODULE: Transcript Reconciler Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import FluidAudio
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("TranscriptReconciler")
struct TranscriptReconcilerTests {

    @Test("keeps overlapping mic turns when preserving local speech is safer")
    func keepsOverlappingMicTurn() {
        let mic = [
            SpeechSegment(start: 0.0, end: 0.8, text: "barking first")
        ]
        let system = [
            SpeechSegment(start: 0.0, end: 1.2, text: "barking first, but")
        ]

        let reconciled = TranscriptReconciler.reconcile(
            micTurns: mic,
            systemSegments: system,
            diarizationSegments: nil
        )

        #expect(reconciled.micSegments.count == 1)
        #expect(reconciled.micSegments[0].text == "barking first")
        #expect(reconciled.systemSegments.count == 1)
    }

    @Test("keeps substantive mic interruptions over system audio")
    func keepsSubstantiveMicInterruption() {
        let mic = [
            SpeechSegment(start: 1.0, end: 2.0, text: "wait hold on a second")
        ]
        let system = [
            SpeechSegment(start: 0.8, end: 2.2, text: "can you hear me okay"),
            SpeechSegment(start: 1.05, end: 1.15, text: "can")
        ]

        let reconciled = TranscriptReconciler.reconcile(
            micTurns: mic,
            systemSegments: system,
            diarizationSegments: [makeDiarSeg(speakerId: "spk_0", start: 0.5, end: 2.5)]
        )

        #expect(reconciled.micSegments.count == 1)
        #expect(reconciled.micSegments[0].text == "wait hold on a second")
        #expect(reconciled.systemSegments.count == 1)
        #expect(reconciled.systemSegments[0].text == "can you hear me okay")
    }

    @Test("keeps ambiguous long mic turns when overlap cannot be resolved confidently")
    func keepsAmbiguousLongMicTurn() {
        let mic = [
            SpeechSegment(
                start: 10.0,
                end: 14.0,
                text: "Nice to meet you everyone and thanks for joining the creative team"
            )
        ]
        let system = [
            SpeechSegment(start: 10.1, end: 11.0, text: "Nice to meet you Timothy"),
            SpeechSegment(start: 11.1, end: 12.2, text: "I am the digital content executive director"),
            SpeechSegment(start: 12.3, end: 13.7, text: "Happy to be here and thanks for having me")
        ]

        let reconciled = TranscriptReconciler.reconcile(
            micTurns: mic,
            systemSegments: system,
            diarizationSegments: nil
        )

        #expect(reconciled.micSegments.count == 1)
        #expect(reconciled.micSegments[0].text.contains("Nice to meet you everyone"))
        #expect(reconciled.systemSegments.count == 3)
    }

    @Test("drops duplicate mic turns that repeat the system speech")
    func dropsDuplicateMicTurnMatchingSystemSpeech() {
        let mic = [
            SpeechSegment(start: 1.0, end: 3.0, text: "we will review the quarterly budget tomorrow morning")
        ]
        let system = [
            SpeechSegment(start: 0.8, end: 3.2, text: "we will review the quarterly budget tomorrow morning")
        ]

        let reconciled = TranscriptReconciler.reconcile(
            micTurns: mic,
            systemSegments: system,
            diarizationSegments: nil
        )

        #expect(reconciled.micSegments.isEmpty)
        #expect(reconciled.systemSegments.count == 1)
        #expect(reconciled.bleedFilter.droppedSentences == 1)
        #expect(reconciled.bleedFilter.droppedWords == 8)
    }

    @Test("keeps a substantive mic interruption while dropping a duplicate beside it")
    func keepsSubstantiveMicInterruptionWhileDroppingDuplicate() {
        let mic = [
            SpeechSegment(start: 1.0, end: 2.0, text: "wait hold on a second"),
            SpeechSegment(start: 2.5, end: 5.0, text: "can you hear me okay"),
        ]
        let system = [
            SpeechSegment(start: 0.8, end: 2.2, text: "can you hear me okay"),
            SpeechSegment(start: 2.5, end: 5.0, text: "can you hear me okay"),
        ]

        let reconciled = TranscriptReconciler.reconcile(
            micTurns: mic,
            systemSegments: system,
            diarizationSegments: [makeDiarSeg(speakerId: "spk_0", start: 0.5, end: 5.5)]
        )

        #expect(reconciled.micSegments.map(\.text) == ["wait hold on a second"])
        #expect(reconciled.bleedFilter.droppedSentences == 1)
        #expect(reconciled.bleedFilter.droppedWords == 5)
    }

    @Test("keeps an ambiguous long mic turn while dropping a clear duplicate beside it")
    func keepsAmbiguousLongMicTurnWhileDroppingClearDuplicate() {
        let mic = [
            SpeechSegment(
                start: 10.0,
                end: 14.0,
                text: "Nice to meet you everyone and thanks for joining the creative team"
            ),
            SpeechSegment(start: 20.0, end: 23.0, text: "we will review the quarterly budget tomorrow morning"),
        ]
        let system = [
            SpeechSegment(start: 10.1, end: 11.0, text: "Nice to meet you Timothy"),
            SpeechSegment(start: 11.1, end: 12.2, text: "I am the digital content executive director"),
            SpeechSegment(start: 12.3, end: 13.7, text: "Happy to be here and thanks for having me"),
            SpeechSegment(start: 20.0, end: 23.0, text: "we will review the quarterly budget tomorrow morning"),
        ]

        let reconciled = TranscriptReconciler.reconcile(
            micTurns: mic,
            systemSegments: system,
            diarizationSegments: nil
        )

        #expect(reconciled.micSegments.count == 1)
        #expect(reconciled.micSegments[0].text.contains("Nice to meet you everyone"))
        #expect(reconciled.bleedFilter.droppedSentences == 1)
        #expect(reconciled.systemSegments.count == 4)
    }

    @Test("keeps Devanagari system turns")
    func keepsDevanagariSystemTurns() {
        let system = [
            SpeechSegment(start: 2.0, end: 4.0, text: "रिश्ते में संवाद जरूरी है")
        ]

        let reconciled = TranscriptReconciler.reconcile(
            micTurns: [],
            systemSegments: system,
            diarizationSegments: nil
        )

        #expect(reconciled.systemSegments.count == 1)
        #expect(reconciled.systemSegments[0].text == "रिश्ते में संवाद जरूरी है")
    }

    @Test("preserves Indic combining marks while deduplicating short overlaps")
    func preservesIndicCombiningMarksDuringDeduplication() {
        let system = [
            SpeechSegment(start: 0.0, end: 0.8, text: "कि"),
            SpeechSegment(start: 0.1, end: 0.7, text: "क")
        ]

        let reconciled = TranscriptReconciler.reconcile(
            micTurns: [],
            systemSegments: system,
            diarizationSegments: nil
        )

        #expect(reconciled.systemSegments.map(\.text) == ["कि", "क"])
    }

    // MARK: - Microphone diarization

    private var greetingSentences: [SpeechSegment] {
        [
            SpeechSegment(start: 0.0, end: 2.0, text: "Ahoj, paní Václavková."),
            SpeechSegment(start: 2.0, end: 4.0, text: "Ahoj, pane Václavku."),
        ]
    }

    @Test("contiguous mic sentences still merge without mic diarization")
    func contiguousMicSentencesMergeWithoutMicDiarization() {
        let reconciled = TranscriptReconciler.reconcile(
            micTurns: greetingSentences,
            systemSegments: [],
            diarizationSegments: nil
        )

        #expect(reconciled.micSegments.map(\.text) == ["Ahoj, paní Václavková. Ahoj, pane Václavku."])
    }

    @Test("contiguous mic sentences from different local speakers stay separate")
    func contiguousMicSentencesFromDifferentSpeakersStaySeparate() {
        let reconciled = TranscriptReconciler.reconcile(
            micTurns: greetingSentences,
            systemSegments: [],
            diarizationSegments: nil,
            micDiarizationSegments: significant([
                makeDiarSeg(speakerId: "room_a", start: 0.0, end: 2.1),
                makeDiarSeg(speakerId: "room_b", start: 2.1, end: 4.0),
            ])
        )

        #expect(reconciled.micSegments.map(\.text) == ["Ahoj, paní Václavková.", "Ahoj, pane Václavku."])
    }

    @Test("contiguous mic sentences from the same local speaker still merge")
    func contiguousMicSentencesFromSameSpeakerMerge() {
        let mic = greetingSentences + [SpeechSegment(start: 4.0, end: 6.0, text: "Jak se máte?")]
        let reconciled = TranscriptReconciler.reconcile(
            micTurns: mic,
            systemSegments: [],
            diarizationSegments: nil,
            micDiarizationSegments: significant([
                makeDiarSeg(speakerId: "room_a", start: 0.0, end: 2.0),
                makeDiarSeg(speakerId: "room_b", start: 2.0, end: 6.0),
            ])
        )

        #expect(reconciled.micSegments.map(\.text) == ["Ahoj, paní Václavková.", "Ahoj, pane Václavku. Jak se máte?"])
    }

    @Test("single-speaker mic diarization keeps the existing merge")
    func singleSpeakerMicDiarizationKeepsExistingMerge() {
        let reconciled = TranscriptReconciler.reconcile(
            micTurns: greetingSentences,
            systemSegments: [],
            diarizationSegments: nil,
            micDiarizationSegments: [makeDiarSeg(speakerId: "room_a", start: 0.0, end: 4.0)]
        )

        #expect(reconciled.micSegments.count == 1)
    }

    @Test("split mic turns get separate local speaker labels in the transcript")
    func splitMicTurnsGetSeparateLabels() {
        let micDiarization = significant([
            makeDiarSeg(speakerId: "room_a", start: 0.0, end: 2.1),
            makeDiarSeg(speakerId: "room_b", start: 2.1, end: 4.0),
        ])
        let reconciled = TranscriptReconciler.reconcile(
            micTurns: greetingSentences,
            systemSegments: [],
            diarizationSegments: nil,
            micDiarizationSegments: micDiarization
        )
        let transcript = TranscriptFormatter.merge(
            micSegments: reconciled.micSegments,
            systemSegments: reconciled.systemSegments,
            diarizationSegments: nil,
            micDiarizationSegments: micDiarization,
            meetingStart: Date(timeIntervalSince1970: 0)
        )
        let lines = transcript.components(separatedBy: "\n")

        #expect(lines.count == 2)
        #expect(lines[0].hasSuffix("Local speaker 1: Ahoj, paní Václavková."))
        #expect(lines[1].hasSuffix("Local speaker 2: Ahoj, pane Václavku."))
    }

    private func localTranscript(
        micTurns: [SpeechSegment],
        micDiarization: [TimedSpeakerSegment]
    ) -> [String] {
        let micDiarization = significant(micDiarization)
        let reconciled = TranscriptReconciler.reconcile(
            micTurns: micTurns,
            systemSegments: [],
            diarizationSegments: nil,
            micDiarizationSegments: micDiarization
        )
        return TranscriptFormatter.merge(
            micSegments: reconciled.micSegments,
            systemSegments: [],
            diarizationSegments: nil,
            micDiarizationSegments: micDiarization,
            meetingStart: Date(timeIntervalSince1970: 0)
        ).components(separatedBy: "\n")
    }

    @Test("finalized streaming chunk with two local speakers is split by sentence")
    func finalizedStreamingChunkIsSplitBySentence() {
        let timing = MeetingChunkTimingSnapshot(startSampleIndex: 0, sampleCount: 64_000)
        let micTurns = MeetingSession.segmentsFromFinalizedText(
            "Ahoj, paní Václavková. Ahoj, pane Václavku.",
            timing: timing
        )
        #expect(micTurns.count == 1)

        let lines = localTranscript(micTurns: micTurns, micDiarization: [
            makeDiarSeg(speakerId: "room_a", start: 0.0, end: 2.1),
            makeDiarSeg(speakerId: "room_b", start: 2.1, end: 4.0),
        ])

        #expect(lines.count == 2)
        #expect(lines[0].hasSuffix("Local speaker 1: Ahoj, paní Václavková."))
        #expect(lines[1].hasSuffix("Local speaker 2: Ahoj, pane Václavku."))
    }

    @Test("timed backend segments merged by the normalizer are split by sentence")
    func normalizerMergedTimedSegmentsAreSplitBySentence() {
        let result = SpeechTranscriptionResult(
            text: "Ahoj, paní Václavková. Ahoj, pane Václavku.",
            segments: [
                SpeechSegment(start: 0.0, end: 1.9, text: "Ahoj, paní Václavková."),
                SpeechSegment(start: 2.0, end: 3.9, text: "Ahoj, pane Václavku."),
            ]
        )
        let micTurns = MicTurnNormalizer.normalize(result: result, startTime: 0, endTime: 4)
        #expect(micTurns.count == 1)

        let lines = localTranscript(micTurns: micTurns, micDiarization: [
            makeDiarSeg(speakerId: "room_a", start: 0.0, end: 2.0),
            makeDiarSeg(speakerId: "room_b", start: 2.0, end: 3.9),
        ])

        #expect(lines.count == 2)
        #expect(lines[0].hasSuffix("Local speaker 1: Ahoj, paní Václavková."))
        #expect(lines[1].hasSuffix("Local speaker 2: Ahoj, pane Václavku."))
    }

    @Test("merging mic turns never changes their resolved local speaker")
    func mergingMicTurnsKeepsResolvedSpeaker() {
        let micTurns = [
            SpeechSegment(start: 0, end: 3, text: "First."),
            SpeechSegment(start: 3, end: 6, text: "Second."),
            SpeechSegment(start: 6, end: 9, text: "Third."),
        ]

        let lines = localTranscript(micTurns: micTurns, micDiarization: [
            makeDiarSeg(speakerId: "room_a", start: 0.0, end: 1.8),
            makeDiarSeg(speakerId: "room_b", start: 1.8, end: 4.2),
            makeDiarSeg(speakerId: "room_a", start: 4.2, end: 6.0),
            makeDiarSeg(speakerId: "room_b", start: 6.0, end: 9.0),
        ])

        #expect(lines.count == 2)
        #expect(lines[0].hasSuffix("Local speaker 1: First. Second."))
        #expect(lines[1].hasSuffix("Local speaker 2: Third."))
    }

    @Test("a brief extra mic diarizer speaker does not split the mic channel")
    func briefExtraMicSpeakerDoesNotSplit() {
        let reconciled = TranscriptReconciler.reconcile(
            micTurns: greetingSentences,
            systemSegments: [],
            diarizationSegments: nil,
            micDiarizationSegments: [
                makeDiarSeg(speakerId: "room_a", start: 0.0, end: 2.0),
                makeDiarSeg(speakerId: "room_b", start: 2.0, end: 2.4),
                makeDiarSeg(speakerId: "room_a", start: 2.4, end: 60.0),
            ]
        )

        #expect(reconciled.micSegments.count == 1)
        #expect(reconciled.micDiarizationSegments == nil)
    }

    @Test("reconciled inputs carry only the significant local speakers")
    func reconciledInputsCarryOnlySignificantLocalSpeakers() {
        let reconciled = TranscriptReconciler.reconcile(
            micTurns: greetingSentences,
            systemSegments: [],
            diarizationSegments: nil,
            micDiarizationSegments: significant([
                makeDiarSeg(speakerId: "room_a", start: 0.0, end: 2.1),
                makeDiarSeg(speakerId: "room_b", start: 2.1, end: 4.0),
            ]) + [makeDiarSeg(speakerId: "cough", start: 4.0, end: 4.3)]
        )

        #expect(Set(reconciled.micDiarizationSegments?.map(\.speakerId) ?? []) == ["room_a", "room_b"])
    }

    @Test("consecutive mic turns without diarization coverage still merge")
    func consecutiveUncoveredMicTurnsMerge() {
        let reconciled = TranscriptReconciler.reconcile(
            micTurns: [
                SpeechSegment(start: 30.0, end: 32.0, text: "Far away."),
                SpeechSegment(start: 32.0, end: 34.0, text: "Still far."),
            ],
            systemSegments: [],
            diarizationSegments: nil,
            micDiarizationSegments: significant([
                makeDiarSeg(speakerId: "room_a", start: 0.0, end: 2.0),
                makeDiarSeg(speakerId: "room_b", start: 2.0, end: 4.0),
            ])
        )

        // Both resolve to no speaker (nil == nil), so they read as one unattributed turn.
        #expect(reconciled.micSegments.map(\.text) == ["Far away. Still far."])
    }

    /// Adds far-away speech so every speaker passes the significance filter
    /// without changing who the tested turns resolve to.
    private func significant(_ segments: [TimedSpeakerSegment]) -> [TimedSpeakerSegment] {
        let speakerIDs = Set(segments.map(\.speakerId)).sorted()
        return segments + speakerIDs.enumerated().map { index, speakerID in
            makeDiarSeg(speakerId: speakerID, start: 1_000 + Float(index) * 10, end: 1_010 + Float(index) * 10)
        }
    }

    private func makeDiarSeg(speakerId: String, start: Float, end: Float) -> TimedSpeakerSegment {
        TimedSpeakerSegment(
            speakerId: speakerId,
            embedding: [],
            startTimeSeconds: start,
            endTimeSeconds: end,
            qualityScore: 1.0
        )
    }

    // MARK: - Dedupe equality against the plain all-pairs reading

    @Test("dedupe matches the all-pairs reading on invented inputs")
    func dedupeMatchesAllPairsReading() {
        var cases: [[SpeechSegment]] = [
            [],
            [SpeechSegment(start: 0, end: 1, text: "yes")],
            // Equal times, both copies of one short turn drop against each other.
            [
                SpeechSegment(start: 1, end: 2, text: "yes"),
                SpeechSegment(start: 1, end: 2, text: "yes"),
                SpeechSegment(start: 1, end: 2, text: "yes"),
            ],
            // Zero length turns at one time.
            [
                SpeechSegment(start: 2, end: 2, text: "yes"),
                SpeechSegment(start: 2, end: 2, text: "yes right"),
                SpeechSegment(start: 2, end: 2.04, text: "yes right now"),
            ],
            // Reversed order.
            [
                SpeechSegment(start: 5, end: 6, text: "yes"),
                SpeechSegment(start: 1, end: 3, text: "yes right now"),
                SpeechSegment(start: 1, end: 2, text: "yes"),
            ],
            // Missing and endless times.
            [
                SpeechSegment(start: .nan, end: 2, text: "yes"),
                SpeechSegment(start: 0, end: .nan, text: "yes"),
                SpeechSegment(start: 0, end: 2, text: "yes"),
                SpeechSegment(start: 0, end: .infinity, text: "yes right"),
                SpeechSegment(start: -.infinity, end: 2, text: "yes"),
            ],
            // Case and marks alone do not save a short duplicate.
            [
                SpeechSegment(start: 0, end: 2, text: "YES."),
                SpeechSegment(start: 0.5, end: 2.5, text: "yes"),
                SpeechSegment(start: 0, end: 2, text: "caf\u{301}"),
                SpeechSegment(start: 0, end: 2, text: "caf\u{00e9} au lait"),
                SpeechSegment(start: 0, end: 2, text: "\u{0915}\u{093f}"),
                SpeechSegment(start: 0, end: 2, text: "\u{0915}"),
            ],
            // Visible length at the twelve-character edge.
            [
                SpeechSegment(start: 0, end: 2, text: "abcdefghijk"),
                SpeechSegment(start: 0, end: 2, text: "abcdefghijkl"),
                SpeechSegment(start: 0, end: 2, text: "abcdefghij"),
            ],
            // Overlap at exactly half, and spans at the half-cover edge.
            [
                SpeechSegment(start: 0, end: 2, text: "yes"),
                SpeechSegment(start: 1, end: 3, text: "yes"),
                SpeechSegment(start: 10, end: 10.05, text: "yes"),
                SpeechSegment(start: 10, end: 11, text: "yes"),
                SpeechSegment(start: 20, end: 20.049, text: "yes"),
                SpeechSegment(start: 20, end: 21, text: "yes"),
            ],
        ]
        for trial in 0..<160 {
            cases.append(Self.inventedSegments(seed: UInt64(0x5eed_0001 &+ UInt64(trial) &* 0x9e37_79b9), trial: trial))
        }
        for (number, segments) in cases.enumerated() {
            let expected = Self.allPairsDedupe(segments)
            let actual = TranscriptReconciler.dedupeSystemSegments(segments)
            let equal = actual.count == expected.count && zip(actual, expected).allSatisfy { lhs, rhs in
                lhs.start.bitPattern == rhs.start.bitPattern && lhs.end.bitPattern == rhs.end.bitPattern && lhs.text == rhs.text
            }
            #expect(equal, "case \(number): \(segments)")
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

    private static func inventedSegments(seed: UInt64, trial: Int) -> [SpeechSegment] {
        var rng = InventedRng(state: seed)
        let texts = [
            "", " ", "!!!", "yes", "Yes", "YES.", "yes right", "can you hear me",
            "can you hear me okay", "a b c", "A B C!", "abcdefghijk", "abcdefghijkl",
            "\u{0915}\u{093f}", "\u{0915}", "\u{0930}\u{093f}\u{0936}\u{094d}\u{0924}\u{0947} \u{092e}\u{0947}\u{0902}",
            "caf\u{00e9}", "cafe\u{0301} au lait", "alpha beta gamma delta", "alpha beta gamma",
            "token1 token2", "token1 token2 token3 token4", "word",
        ]
        let lengths: [Double] = [0, 0.01, 0.04, 0.049, 0.05, 0.051, 0.06, 0.1, 0.5, 1, 2, 4, -0.5]
        var segments: [SpeechSegment] = []
        for _ in 0..<rng.below(45) {
            if !segments.isEmpty, rng.below(6) == 0 {
                segments.append(segments[rng.below(segments.count)])
                continue
            }
            let start = Double(rng.below(24)) * 0.5
            segments.append(SpeechSegment(start: start, end: start + lengths[rng.below(lengths.count)], text: texts[rng.below(texts.count)]))
        }
        if trial % 17 == 0 {
            segments.append(SpeechSegment(start: .nan, end: 2, text: "yes"))
        }
        if trial % 23 == 0 {
            segments.append(SpeechSegment(start: 0, end: .infinity, text: "yes right"))
        }
        switch trial % 4 {
        case 0:
            segments.reverse()
        case 1:
            segments.shuffle(using: &rng)
        case 2:
            segments.sort { $0.start < $1.start }
        default:
            segments.sort { $0.start > $1.start }
        }
        return segments
    }

    /// The plain reading the windowed dedupe must match turn for turn: every turn
    /// against every other turn, in the order the old code read them.
    private static func allPairsDedupe(_ systemSegments: [SpeechSegment]) -> [SpeechSegment] {
        let orderedSegments = allPairsSorted(systemSegments)
        return orderedSegments.enumerated().compactMap { index, segment in
            let normalizedSegmentText = MicrophoneBleedFilter.normalizedText(segment.text)
            guard !normalizedSegmentText.isEmpty else { return nil }
            let shouldDrop = orderedSegments.enumerated().contains { otherIndex, otherSegment in
                guard otherIndex != index else { return false }
                let overlapCoverage = allPairsOverlapCoverage(of: segment, across: [otherSegment])
                guard overlapCoverage >= 0.5 else { return false }
                let normalizedOtherText = MicrophoneBleedFilter.normalizedText(otherSegment.text)
                guard !normalizedOtherText.isEmpty else { return false }
                let segmentVisibleLength = allPairsVisibleLength(of: segment.text)
                guard segmentVisibleLength < 12 else { return false }
                if normalizedOtherText.contains(normalizedSegmentText) {
                    return true
                }
                let segmentTokens = Set(normalizedSegmentText.split(separator: " ").map(String.init))
                let otherTokens = Set(normalizedOtherText.split(separator: " ").map(String.init))
                guard !segmentTokens.isEmpty else { return false }
                return Double(segmentTokens.intersection(otherTokens).count) / Double(segmentTokens.count) >= 0.67
            }
            return shouldDrop ? nil : segment
        }
    }

    private static func allPairsSorted(_ segments: [SpeechSegment]) -> [SpeechSegment] {
        segments.sorted { lhs, rhs in
            if lhs.start == rhs.start {
                return lhs.text < rhs.text
            }
            return lhs.start < rhs.start
        }
    }

    private static func allPairsOverlapCoverage(of segment: SpeechSegment, across otherSegments: [SpeechSegment]) -> Double {
        let duration = max(segment.end - segment.start, 0.1)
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
        return total / duration
    }

    private static func allPairsVisibleLength(of text: String) -> Int {
        text.unicodeScalars.reduce(0) { partialResult, scalar in
            partialResult + (CharacterSet.whitespacesAndNewlines.contains(scalar) ? 0 : 1)
        }
    }
}
