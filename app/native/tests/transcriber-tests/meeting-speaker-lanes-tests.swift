// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Speaker Lanes Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Meeting speaker lanes")
struct MeetingSpeakerLanesTests {
    private func span(_ start: TimeInterval, _ end: TimeInterval) -> MeetingPlaybackSpan {
        MeetingPlaybackSpan(start: start, end: end)
    }

    private var turns: [(speaker: String, offset: TimeInterval)] {
        [("Speaker 1", 5), ("Speaker 2", 14), ("Speaker 1", 22), ("Speaker 1", 31),
         ("Speaker 3", 48), ("Speaker 1", 62), ("Speaker 2", 75)]
    }

    @Test("A turn runs to the next line start and the last turn runs to the end")
    func lanesFromTurnStarts() {
        let lanes = MeetingSpeakerLanes.lanes(turns: turns, duration: 100)
        #expect(lanes.map(\.label) == ["Speaker 1", "Speaker 2", "Speaker 3"])
        #expect(lanes[0].spans == [span(5, 14), span(22, 31), span(31, 48), span(62, 75)])
        #expect(lanes[1].spans == [span(14, 22), span(75, 100)])
        #expect(lanes[2].spans == [span(48, 62)])
    }

    @Test("Turns by one speaker in a row keep one bar each")
    func adjacentTurnsKeepOneBarEach() {
        let lanes = MeetingSpeakerLanes.lanes(
            turns: [("Speaker 1", 0), ("Speaker 1", 10), ("Speaker 2", 20)], duration: 30)
        #expect(lanes[0].spans == [span(0, 10), span(10, 20)])
        #expect(lanes[0].turnCount == 2)
        #expect(lanes[1].spans == [span(20, 30)])
    }

    @Test("The last bar stops where the talk time runs out instead of at the end of the recording")
    func lastBarFollowsTalkTime() {
        let spaced: [(speaker: String, offset: TimeInterval)] = [
            ("Speaker 2", 14), ("Speaker 1", 30), ("Speaker 2", 75), ("Speaker 2", 80),
        ]
        // Speaker 2 claims 16 and 5 seconds in the bars before the last line: 30 in all
        // leaves 9 for the last bar, and 10 in all leaves only the shortest earlier bar.
        let leaves = MeetingSpeakerLanes.lanes(turns: spaced, duration: 100, talkTimes: ["Speaker 2": 30])
        #expect(leaves.first { $0.label == "Speaker 2" }?.spans == [span(14, 30), span(75, 80), span(80, 89)])
        let shortest = MeetingSpeakerLanes.lanes(turns: spaced, duration: 100, talkTimes: ["Speaker 2": 10])
        #expect(shortest.first { $0.label == "Speaker 2" }?.spans == [span(14, 30), span(75, 80), span(80, 85)])
        // Without a stored talk time nothing says the last turn ends sooner.
        let unknown = MeetingSpeakerLanes.lanes(turns: spaced, duration: 100)
        #expect(unknown.first { $0.label == "Speaker 2" }?.spans.last == span(80, 100))
        // A talk time that covers the rest of the recording changes nothing.
        let plenty = MeetingSpeakerLanes.lanes(turns: spaced, duration: 100, talkTimes: ["Speaker 2": 500])
        #expect(plenty.first { $0.label == "Speaker 2" }?.spans.last == span(80, 100))
    }

    @Test("Lines without a place or a speaker take no part in a lane")
    func unplacedTurnsTakeNoPart() {
        let lanes = MeetingSpeakerLanes.lanes(turns: [("Speaker 1", 0)], duration: 0)
        #expect(lanes.isEmpty)
        let clipped = MeetingSpeakerLanes.lanes(
            turns: turns + [("Speaker 2", 250)], duration: 100)
        #expect(clipped.first { $0.label == "Speaker 2" }?.spans == [span(14, 22), span(75, 100)])
    }

    @Test("One speaker keeps one lane")
    func oneSpeakerOneLane() {
        let lanes = MeetingSpeakerLanes.lanes(
            turns: [("Speaker 1", 0), ("Speaker 1", 30)], duration: 90)
        #expect(lanes.count == 1)
        #expect(lanes[0].spans == [span(0, 30), span(30, 90)])
    }

    @Test("A three hour meeting draws one bar per turn and no span past its end")
    func longMeetingSpansStayInside() {
        var many: [(speaker: String, offset: TimeInterval)] = []
        for index in 0..<200 {
            many.append((speaker: index % 3 == 0 ? "Speaker 1" : "Speaker 2", offset: TimeInterval(index) * 54))
        }
        let lanes = MeetingSpeakerLanes.lanes(turns: many, duration: 10_800)
        for lane in lanes {
            for span in lane.spans {
                #expect(span.start >= 0 && span.end <= 10_800 && span.end > span.start)
            }
        }
        #expect(MeetingSpeakerLanes.lanes(turns: many, duration: 10_800).map(\.turnCount).reduce(0, +) > 0)
    }

    @Test("Passing over the other speakers covers the start, the gaps and the end")
    func otherSpeakerSpansCoverTheRest() {
        let lanes = MeetingSpeakerLanes.lanes(turns: turns, duration: 100)
        #expect(MeetingSpeakerLanes.otherSpeakerSpans(lanes: lanes, onlySpeaker: "Speaker 2", duration: 100)
            == [span(0, 14), span(22, 75)])
        #expect(MeetingSpeakerLanes.otherSpeakerSpans(lanes: lanes, onlySpeaker: "Speaker 3", duration: 100)
            == [span(0, 48), span(62, 100)])
        #expect(MeetingSpeakerLanes.otherSpeakerSpans(lanes: lanes, onlySpeaker: "Speaker 9", duration: 100)
            == [span(0, 100)])
        #expect(MeetingSpeakerLanes.otherSpeakerSpans(lanes: lanes, onlySpeaker: "Speaker 2", duration: 0).isEmpty)
    }

    @Test("A quiet run of five seconds passes over four and a half")
    func silenceSpansKeepTheirEnds() {
        let gaps = [MeetingSilenceGap(start: 10, end: 15), MeetingSilenceGap(start: 30, end: 31),
                    MeetingSilenceGap(start: 50, end: 52)]
        #expect(MeetingSpeakerLanes.silenceSpans(gaps: gaps) == [span(10.25, 14.75), span(50.25, 51.75)])
    }

    @Test("Merged spans join overlaps and touches and drop empty spans")
    func mergedSpans() {
        #expect(MeetingSpeakerLanes.merged([span(10, 20), span(0, 5), span(5, 12), span(30, 30), span(25, 28)])
            == [span(0, 20), span(25, 28)])
        #expect(MeetingSpeakerLanes.merged([]).isEmpty)
    }

    @Test("The active lane is the speaker whose turn covers the place")
    func activeLaneFollowsTheClock() {
        let lanes = MeetingSpeakerLanes.lanes(turns: turns, duration: 100)
        #expect(MeetingSpeakerLanes.activeLabel(at: 6, lanes: lanes) == "Speaker 1")
        #expect(MeetingSpeakerLanes.activeLabel(at: 50, lanes: lanes) == "Speaker 3")
        #expect(MeetingSpeakerLanes.activeLabel(at: 99, lanes: lanes) == "Speaker 2")
        #expect(MeetingSpeakerLanes.activeLabel(at: 2, lanes: lanes) == nil)
        #expect(MeetingSpeakerLanes.activeLabel(at: 100, lanes: lanes) == nil)
    }

    @Test("A place inside a span to pass over lands at its end")
    func skipJumpLandsAtSpanEnd() {
        let spans = [span(10, 20), span(30, 40)]
        #expect(MeetingPlaybackModel.skipJump(current: 15, spans: spans) == 20)
        #expect(MeetingPlaybackModel.skipJump(current: 10, spans: spans) == 20)
        #expect(MeetingPlaybackModel.skipJump(current: 20, spans: spans) == nil)
        #expect(MeetingPlaybackModel.skipJump(current: 25, spans: spans) == nil)
        #expect(MeetingPlaybackModel.skipJump(current: 39.9, spans: spans) == 40)
    }

    @Test("A second span that starts where the first ends passes in the same jump")
    func skipJumpChainsTouchingSpans() {
        let spans = [span(10, 20), span(20, 35), span(35, 36)]
        #expect(MeetingPlaybackModel.skipJump(current: 15, spans: spans) == 36)
        #expect(MeetingPlaybackModel.skipJump(current: 20, spans: spans) == 36)
        #expect(MeetingPlaybackModel.skipJump(current: 36, spans: spans) == nil)
    }

    @Test("A jump inside a span that runs to the end of the recording lands at the end")
    func skipJumpToRecordingEnd() {
        #expect(MeetingPlaybackModel.skipJump(current: 95, spans: [span(90, 100)]) == 100)
        #expect(MeetingPlaybackModel.skipJump(current: 95, spans: [span(90, 96), span(96, 100)]) == 100)
    }

    @Test("A seek into a span while playing passes over it at once")
    @MainActor
    func seekWhilePlayingPassesSpan() throws {
        let file = try SilentRecording.write(seconds: 2)
        defer { try? FileManager.default.removeItem(at: file) }
        let model = MeetingPlaybackModel()
        try model.load(url: file)
        model.toggle()
        model.skipSpans = [span(0.2, 0.8)]
        model.seek(toTime: 0.3)
        #expect(model.isPlaying)
        #expect(abs(model.currentTime - 0.8) < 0.05)
    }

    @Test("Choosing a speaker while playing passes over their span at once")
    @MainActor
    func speakerChangeWhilePlayingPassesSpan() throws {
        let file = try SilentRecording.write(seconds: 2)
        defer { try? FileManager.default.removeItem(at: file) }
        let model = MeetingPlaybackModel()
        try model.load(url: file)
        model.toggle()
        model.setSkipSpans([span(0, 0.6)])
        #expect(model.isPlaying)
        #expect(abs(model.currentTime - 0.6) < 0.05)
    }

    @Test("A span that runs to the end stops at the end and never starts again")
    @MainActor
    func spanToEndStopsWithoutLooping() throws {
        let file = try SilentRecording.write(seconds: 2)
        defer { try? FileManager.default.removeItem(at: file) }
        let model = MeetingPlaybackModel()
        try model.load(url: file)
        model.skipSpans = [span(1.5, 2)]
        model.seek(toTime: 1.7)
        model.toggle()
        #expect(!model.isPlaying)
        #expect(abs(model.currentTime - model.duration) < 0.05)
        model.tick()
        model.tick()
        #expect(!model.isPlaying)
        #expect(abs(model.currentTime - model.duration) < 0.05)
    }

    @Test("Loading another recording part clears the spans of the recording before it")
    @MainActor
    func newRecordingClearsSpans() throws {
        let first = try SilentRecording.write(seconds: 1)
        let second = try SilentRecording.write(seconds: 1)
        defer { try? FileManager.default.removeItem(at: first) }
        defer { try? FileManager.default.removeItem(at: second) }
        let model = MeetingPlaybackModel()
        try model.load(url: first)
        model.skipSpans = [span(0.1, 0.4)]
        try model.load(url: second)
        #expect(model.skipSpans.isEmpty)
        #expect(model.currentTime == 0)
        #expect(!model.isPlaying)
    }

    @Test("At twice the speed a span still passes instead of sounding")
    @MainActor
    func speedTwoPassesSpan() async throws {
        let file = try SilentRecording.write(seconds: 3)
        defer { try? FileManager.default.removeItem(at: file) }
        let model = MeetingPlaybackModel()
        try model.load(url: file)
        model.setRate(2)
        model.skipSpans = [span(0.5, 1.5)]
        model.seek(toTime: 0)
        model.toggle()
        for _ in 0..<200 where model.currentTime < 1.49 {
            try await Task.sleep(for: .milliseconds(20))
            model.tick()
        }
        #expect(model.currentTime >= 1.49)
    }

    // The bars stand after the face column and its gaps around the label. A wider words column
    // gives the label the wider room and moves the bars to that same start.
    @Test("The lane bars start on the words column when the speaker column grows")
    func laneBarsShareWordsStart() {
        for wordsColumn in [CGFloat(176), 183, 196, 220] {
            #expect(MeetingSpeakerLaneMetrics.barsOffset(wordsColumn: wordsColumn) == wordsColumn)
            #expect(MeetingSpeakerLaneMetrics.labelColumnWidth(wordsColumn: wordsColumn) == wordsColumn - 44,
                    "face 28 and two gaps of 8 stand before the label at \(wordsColumn)")
        }
        #expect(MeetingTranscriptPlayerMetrics.wordsColumn == 176,
                "play 28 and time 40 and speaker 84 and three gaps of 8 make the drawn start")
    }

    @Test("The lanes give up rows to the transcript and never stand at none")
    func lanesLeaveTheRowsRoom() {
        #expect(MeetingSpeakerLanes.rowLimit(room: 400, rowHeight: 48) == 5)
        #expect(MeetingSpeakerLanes.rowLimit(room: 100, rowHeight: 48) == 2)
        #expect(MeetingSpeakerLanes.rowLimit(room: -30, rowHeight: 48) == 1)
    }

    @Test("A lane press in the middle lands in the middle of the recording")
    func lanePressFraction() {
        #expect(MeetingSpeakerLanes.fraction(at: 50, duration: 100) == 0.5)
        #expect(MeetingSpeakerLanes.fraction(at: 150, duration: 100) == 1)
        #expect(MeetingSpeakerLanes.fraction(at: -5, duration: 100) == 0)
        #expect(MeetingSpeakerLanes.fraction(at: 50, duration: 0) == 0)
    }

    @Test("The remembered choices start closed and off and keep what was picked")
    func rememberedChoices() throws {
        let suite = "meeting-speaker-lanes-tests-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let preferences = MeetingPlaybackPreferences(defaults: defaults)
        #expect(preferences.lanesShown == false)
        #expect(preferences.skipSilence == false)
        #expect(preferences.rate == 1)
        preferences.lanesShown = true
        preferences.skipSilence = true
        preferences.rate = 1.25
        let again = MeetingPlaybackPreferences(defaults: defaults)
        #expect(again.lanesShown)
        #expect(again.skipSilence)
        #expect(again.rate == 1.25)
        defaults.set(9.0, forKey: "meeting.playback.rate")
        #expect(MeetingPlaybackPreferences(defaults: defaults).rate == 1,
                "a speed the menu never offered falls back to the plain speed")
    }

    @Test("A model with its own store plays at the speed the store remembers")
    @MainActor
    func modelReadsRememberedRate() throws {
        let suite = "meeting-speaker-lanes-model-\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let first = MeetingPlaybackModel(preferences: MeetingPlaybackPreferences(defaults: defaults))
        first.setRate(1.5)
        let next = MeetingPlaybackModel(preferences: MeetingPlaybackPreferences(defaults: defaults))
        #expect(next.rate == 1.5)
    }

    @Test("Reduce Motion makes following jump instead of animating")
    func reduceMotionScrollMode() {
        #expect(TranscriptFollowingState.scrollMode(reduceMotion: true) == .jump)
        #expect(TranscriptFollowingState.scrollMode(reduceMotion: false) == .animated)
    }

    @Test("The silence scan finds the quiet runs a made file holds")
    func playbackSilenceScanFindsQuietRuns() throws {
        let file = try SpeechAndSilenceRecording.write()
        defer { try? FileManager.default.removeItem(at: file) }
        let scanner = MeetingSilenceScanner()
        let result = try scanner.scan(url: file, minimumSilence: MeetingSpeakerLanes.playbackSilenceFloor,
                                      minimumSegment: 0)
        #expect(result.gaps.count == 1)
        #expect((result.gaps.first?.duration ?? 0) >= 4.5)
        let spans = MeetingSpeakerLanes.silenceSpans(gaps: result.gaps)
        #expect(spans.count == 1)
        #expect(2.5 < (spans.first?.duration ?? 0) && (spans.first?.duration ?? 0) <= 5)
        // The split floor of ninety seconds finds nothing in the same file.
        let split = try scanner.scan(url: file)
        #expect(split.gaps.isEmpty)
    }
}

/// A short mono recording with speech, five quiet seconds and speech, written as samples so
/// the scan reads the same file on every run. Nothing is heard.
enum SpeechAndSilenceRecording {
    static func write() throws -> URL {
        let rate: UInt32 = 8_000
        var samples: [Int16] = []
        func segment(seconds: Double, value: Int16) {
            let count = Int(Double(rate) * seconds)
            samples.append(contentsOf: Array(repeating: value, count: count))
        }
        segment(seconds: 1, value: 12_000)
        segment(seconds: 5, value: 0)
        segment(seconds: 1, value: 12_000)
        var data = Data()
        func appendLE<T: FixedWidthInteger>(_ chunk: T) {
            withUnsafeBytes(of: chunk.littleEndian) { data.append(contentsOf: $0) }
        }
        data.append(contentsOf: "RIFF".utf8)
        appendLE(UInt32(36 + samples.count * 2))
        data.append(contentsOf: "WAVEfmt ".utf8)
        appendLE(UInt32(16))
        appendLE(UInt16(1))
        appendLE(UInt16(1))
        appendLE(rate)
        appendLE(rate * 2)
        appendLE(UInt16(2))
        appendLE(UInt16(16))
        data.append(contentsOf: "data".utf8)
        appendLE(UInt32(samples.count * 2))
        for sample in samples { appendLE(sample) }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("speech-silence-\(UUID().uuidString).wav")
        try data.write(to: url)
        return url
    }
}
