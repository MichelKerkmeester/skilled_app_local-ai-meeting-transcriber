// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Playback Model Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Combine
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp

@Suite("Meeting playback")
@MainActor
struct MeetingPlaybackModelTests {
    @Test("skip clamps to the recording bounds")
    func skipClampsToRecordingBounds() {
        #expect(MeetingPlaybackModel.skipTarget(current: 10, delta: -15, duration: 100) == 0)
        #expect(MeetingPlaybackModel.skipTarget(current: 50, delta: 15, duration: 100) == 65)
        #expect(MeetingPlaybackModel.skipTarget(current: 95, delta: 15, duration: 100) == 100)
        // A recording that has not reported its length yet cannot move anywhere.
        #expect(MeetingPlaybackModel.skipTarget(current: 50, delta: 15, duration: 0) == 0)
    }

    @Test("rates stay in the offered order and label without trailing zeros")
    func ratesAndLabels() {
        #expect(MeetingPlaybackModel.rates == [1, 1.25, 1.5, 2])
        #expect(MeetingPlaybackModel.rateLabel(1) == "1×")
        #expect(MeetingPlaybackModel.rateLabel(1.25) == "1.25×")
        #expect(MeetingPlaybackModel.rateLabel(1.5) == "1.5×")
        #expect(MeetingPlaybackModel.rateLabel(2) == "2×")
    }

    @Test("space belongs to text views and toggles playback everywhere else")
    func spaceOwnershipFollowsFirstResponder() {
        // A text view is what AppKit puts behind the caret, including the field editor of
        // every text field, so space there must type rather than toggle.
        #expect(MeetingPlaybackModel.spaceTogglesPlayback(firstResponder: NSTextView()) == false)
        #expect(MeetingPlaybackModel.spaceTogglesPlayback(firstResponder: nil))
        #expect(MeetingPlaybackModel.spaceTogglesPlayback(firstResponder: NSView()))
    }

    @Test("an unloaded model ignores transport calls")
    func unloadedModelIgnoresTransportCalls() {
        let model = MeetingPlaybackModel()
        #expect(model.rate == 1)
        #expect(model.isLoaded == false)

        model.toggle()
        model.skip(by: 15)
        model.setRate(1.5)
        model.tick()
        model.seek(toFraction: 0.5)
        model.seek(toTime: 10)

        #expect(model.isPlaying == false)
        #expect(model.currentTime == 0)
        #expect(model.duration == 0)
        #expect(model.isLoaded == false)
    }

    @Test("the audio clean up cannot claim a meeting while its recording is loaded")
    func loadedRecordingHoldsItsMeeting() throws {
        let file = try SilentRecording.write(seconds: 0.3)
        defer { try? FileManager.default.removeItem(at: file) }
        let registry = MeetingAudioCleanupBusyRegistry()
        func canClaim(_ id: Int64) -> Bool {
            guard registry.claimRemoval(meetingIDs: [id]) else { return false }
            registry.releaseRemovalClaim(meetingIDs: [id])
            return true
        }
        let model = MeetingPlaybackModel()
        try model.load(url: file, hold: MeetingAudioHold(registry: registry, meetingID: 1))
        #expect(!canClaim(1))

        // The next file takes the hold over, so the first meeting is free again.
        try model.load(url: file, hold: MeetingAudioHold(registry: registry, meetingID: 2))
        #expect(canClaim(1))
        #expect(!canClaim(2))
        model.unload()
        #expect(canClaim(2))

        // A file that cannot open leaves nothing held.
        let gone = file.deletingLastPathComponent().appendingPathComponent("gone.wav")
        #expect(throws: (any Error).self) {
            try model.load(url: gone, hold: MeetingAudioHold(registry: registry, meetingID: 3))
        }
        #expect(canClaim(3))
    }

    @Test("a paused recording announces nothing, however often it is sampled")
    func pausedRecordingAnnouncesNothing() throws {
        let file = try SilentRecording.write(seconds: 1)
        defer { try? FileManager.default.removeItem(at: file) }
        let model = MeetingPlaybackModel()
        try model.load(url: file)
        var announcements = 0
        let watch = model.objectWillChange.sink { announcements += 1 }
        defer { watch.cancel() }

        for _ in 0..<20 { model.tick() }
        #expect(announcements == 0)

        // A seek while paused moves the playhead once, then the player rests again.
        model.seek(toTime: 0.5)
        #expect(abs(model.currentTime - 0.5) < 0.01)
        model.tick()
        announcements = 0
        for _ in 0..<20 { model.tick() }
        #expect(announcements == 0)
        #expect(!model.isPlaying)
    }

    @Test("stop silences the sound and keeps the loaded file ready to play again")
    func stopSilencesAndKeepsLoadedFile() throws {
        let file = try SilentRecording.write(seconds: 1)
        defer { try? FileManager.default.removeItem(at: file) }
        let model = MeetingPlaybackModel()
        try model.load(url: file)
        model.toggle()
        #expect(model.isPlaying)
        model.stop()
        #expect(!model.isPlaying)
        #expect(model.isLoaded)
        #expect(model.loadedPath == file.path)
        model.toggle()
        #expect(model.isPlaying)
        model.stop()
    }

    @Test("reaching the end stops the player and rewinds it, and play at the end starts over")
    func endOfRecordingRewinds() async throws {
        let file = try SilentRecording.write(seconds: 0.3)
        defer { try? FileManager.default.removeItem(at: file) }
        let model = MeetingPlaybackModel()
        try model.load(url: file)

        model.seek(toTime: model.duration)
        model.toggle()
        #expect(model.isPlaying)
        #expect(model.currentTime < 0.1)

        // The file is silent, so this is the one test that runs the player, and nothing is heard.
        for _ in 0..<200 where model.isPlaying {
            try await Task.sleep(for: .milliseconds(20))
            model.tick()
        }
        #expect(!model.isPlaying)
        #expect(model.currentTime == 0)
        var announcements = 0
        let watch = model.objectWillChange.sink { announcements += 1 }
        defer { watch.cancel() }
        model.tick()
        announcements = 0
        for _ in 0..<20 { model.tick() }
        #expect(announcements == 0)
    }

    @Test("a paused player asks for no ticks, visible or hidden, on both player surfaces")
    @MainActor
    func pausedPlayersRequestNoTicks() async throws {
        let file = try SilentRecording.write(seconds: 1)
        defer { try? FileManager.default.removeItem(at: file) }
        func pausedTicks(_ view: some View, model: MeetingPlaybackModel) async throws -> (visible: Int, hidden: Int) {
            let probe = RenderedViewProbe(view, width: 720, height: 180)
            defer { probe.close() }
            probe.window.setFrameOrigin(NSPoint(x: -10_000, y: -10_000))
            probe.window.makeKeyAndOrderFront(nil)
            await probe.settle(2)
            let visibleStart = model.tickCallCount
            try await Task.sleep(for: .milliseconds(500))
            let visible = model.tickCallCount - visibleStart
            probe.window.orderOut(nil)
            await probe.settle(1)
            let hiddenStart = model.tickCallCount
            try await Task.sleep(for: .milliseconds(500))
            let hidden = model.tickCallCount - hiddenStart
            return (visible, hidden)
        }
        let recordingModel = MeetingPlaybackModel()
        try recordingModel.load(url: file)
        let recording = try await pausedTicks(
            MeetingRecordingPlayerView(recordingPath: file.path, playback: recordingModel), model: recordingModel)
        #expect(recording.visible == 0)
        #expect(recording.hidden == 0)

        let transcriptModel = MeetingPlaybackModel()
        try transcriptModel.load(url: file)
        let transcript = try await pausedTicks(
            MeetingTranscriptPlayerView(recordingPath: file.path, playback: transcriptModel), model: transcriptModel)
        #expect(transcript.visible == 0)
        #expect(transcript.hidden == 0)
    }

    // Fails when the page is not told, and its times keep offering to play a file nothing can read.
    @Test("A file the player cannot read is reported to the page as not readable")
    func unreadableFileIsReported() async throws {
        let file = FileManager.default.temporaryDirectory.appendingPathComponent("unreadable-\(UUID().uuidString).wav")
        try Data("no sound".utf8).write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        var reads: [(path: String, isReadable: Bool)] = []
        let player = MeetingRecordingPlayerView(recordingPath: file.path) { path, isReadable in
            reads.append((path: path, isReadable: isReadable))
        }
        let probe = RenderedViewProbe(player, width: 600, height: 80)
        defer { probe.close() }
        // The player reads its file only once it is on screen.
        probe.window.setFrameOrigin(NSPoint(x: -10_000, y: -10_000))
        probe.window.makeKeyAndOrderFront(nil)
        let deadline = Date().addingTimeInterval(5)
        while reads.isEmpty, Date() < deadline {
            await probe.settle(1)
        }
        #expect(reads.map(\.path) == [file.path])
        #expect(reads.map(\.isReadable) == [false])
    }

    @Test("A slow read of the earlier recording never replaces the chosen one")
    func slowEarlierRecordingReadIsDiscarded() async throws {
        let firstFile = try SilentRecording.write(seconds: 0.3)
        let secondFile = try SilentRecording.write(seconds: 0.4)
        defer {
            try? FileManager.default.removeItem(at: firstFile)
            try? FileManager.default.removeItem(at: secondFile)
        }
        let playback = MeetingPlaybackModel()
        let loader = DelayedWaveformLoader(firstPath: firstFile.path, firstDuration: 11, secondDuration: 22)
        let holder = PlayerPathHolder(firstFile.path)
        var reads: [(path: String, isReadable: Bool)] = []
        let probe = RenderedViewProbe(
            RecordingPlayerPathHost(holder: holder, playback: playback,
                                    loader: { try await loader.load($0) },
                                    onRead: { path, isReadable in reads.append((path, isReadable)) }),
            width: 720, height: 120)
        defer { probe.close() }
        probe.window.setFrameOrigin(NSPoint(x: -10_000, y: -10_000))
        probe.window.makeKeyAndOrderFront(nil)
        let firstDeadline = Date().addingTimeInterval(5)
        while !loader.startedPaths.contains(firstFile.path), Date() < firstDeadline {
            await probe.settle(2, milliseconds: 10)
        }
        #expect(loader.startedPaths.contains(firstFile.path))
        holder.path = secondFile.path
        let secondDeadline = Date().addingTimeInterval(5)
        while playback.loadedPath != secondFile.path, Date() < secondDeadline {
            await probe.settle(2, milliseconds: 10)
        }
        #expect(playback.loadedPath == secondFile.path)
        try await Task.sleep(for: .milliseconds(500))
        await probe.settle(8, milliseconds: 20)
        #expect(playback.loadedPath == secondFile.path)
        #expect(probe.strings.contains { $0.contains(MeetingPlayerLayout.paddedTime(22)) })
        #expect(!reads.contains { $0.path == firstFile.path && $0.isReadable })
    }

    @Test("The transcript player discards a slow read of the earlier recording too")
    func transcriptPlayerDiscardsSlowEarlierRead() async throws {
        let firstFile = try SilentRecording.write(seconds: 0.3)
        let secondFile = try SilentRecording.write(seconds: 0.4)
        defer {
            try? FileManager.default.removeItem(at: firstFile)
            try? FileManager.default.removeItem(at: secondFile)
        }
        let playback = MeetingPlaybackModel()
        let loader = DelayedWaveformLoader(firstPath: firstFile.path, firstDuration: 11, secondDuration: 22)
        let holder = PlayerPathHolder(firstFile.path)
        var reads: [(path: String, isReadable: Bool)] = []
        let probe = RenderedViewProbe(
            TranscriptPlayerPathHost(holder: holder, playback: playback,
                                     loader: { try await loader.load($0) },
                                     onRead: { path, isReadable in reads.append((path, isReadable)) }),
            width: 720, height: 220)
        defer { probe.close() }
        probe.window.setFrameOrigin(NSPoint(x: -10_000, y: -10_000))
        probe.window.makeKeyAndOrderFront(nil)
        let firstDeadline = Date().addingTimeInterval(5)
        while !loader.startedPaths.contains(firstFile.path), Date() < firstDeadline {
            await probe.settle(2, milliseconds: 10)
        }
        #expect(loader.startedPaths.contains(firstFile.path))
        holder.path = secondFile.path
        let secondDeadline = Date().addingTimeInterval(5)
        while playback.loadedPath != secondFile.path, Date() < secondDeadline {
            await probe.settle(2, milliseconds: 10)
        }
        #expect(playback.loadedPath == secondFile.path)
        try await Task.sleep(for: .milliseconds(500))
        await probe.settle(8, milliseconds: 20)
        #expect(playback.loadedPath == secondFile.path)
        #expect(probe.strings.contains { $0.contains(MeetingPlayerLayout.paddedTime(22)) })
        #expect(!reads.contains { $0.path == firstFile.path && $0.isReadable })
    }

    @Test("The player row splits played from unplayed bars at the playhead and keeps the pointer inside the waveform")
    func playerRowLayout() {
        #expect(MeetingPlayerLayout.isPlayed(barX: 40, width: 100, progress: 0.4))
        #expect(!MeetingPlayerLayout.isPlayed(barX: 41, width: 100, progress: 0.4))
        #expect(!MeetingPlayerLayout.isPlayed(barX: 0, width: 0, progress: 1))
        #expect(MeetingPlayerLayout.fraction(x: 50, width: 200) == 0.25)
        #expect(MeetingPlayerLayout.fraction(x: -10, width: 200) == 0)
        #expect(MeetingPlayerLayout.fraction(x: 400, width: 200) == 1)
        #expect(MeetingPlayerLayout.formatTime(12) == "0:12")
        #expect(MeetingPlayerLayout.formatTime(3_725) == "1:02:05")
        #expect(MeetingPlayerLayout.formatTime(.nan) == "0:00")
    }

    @Test("The player's colors hold: unplayed bars 3:1 on the well, neutral played bars apart from them, a legible play glyph")
    func playerRowContrast() {
        let well = TranscriberTheme.backgroundRaisedHex
        let unplayed = TranscriberContrast.composite(0xFFFFFF, opacity: TranscriberTheme.unplayedBarAlpha, over: well)
        let preview = TranscriberContrast.composite(0xFFFFFF, opacity: TranscriberTheme.previewBarAlpha, over: well)
        #expect(TranscriberContrast.ratio(unplayed, well) >= 3)
        // The player carries no hue: played bars and the playhead are Mist, and the play button
        // rests on the selected surface step with the primary ink.
        #expect(MeetingPlayerLayout.playedInkHex == TranscriberTheme.defaultAccentHex)
        #expect(MeetingPlayerLayout.playedInkHex != TranscriberTheme.infoHex)
        #expect(MeetingPlayerLayout.playGlyphInkHex == TranscriberTheme.textPrimaryHex)
        // The played bars stand apart from the unplayed and the previewed ones by luminance alone.
        #expect(TranscriberContrast.ratio(MeetingPlayerLayout.playedInkHex, unplayed) >= 3)
        #expect(TranscriberContrast.ratio(MeetingPlayerLayout.playedInkHex, preview) >= 2)
        #expect(TranscriberContrast.ratio(preview, unplayed) > 1)
        #expect(TranscriberContrast.ratio(MeetingPlayerLayout.playedInkHex, well) >= 3)
        // The primary glyph reads on the selected surface step of the play button.
        #expect(TranscriberContrast.ratio(MeetingPlayerLayout.playGlyphInkHex, TranscriberTheme.surfaceSelectedHex) >= 4.5)
    }
}

@MainActor
final class PlayerPathHolder: ObservableObject {
    @Published var path: String

    init(_ path: String) {
        self.path = path
    }
}

private struct RecordingPlayerPathHost: View {
    @ObservedObject var holder: PlayerPathHolder
    let playback: MeetingPlaybackModel
    let loader: @Sendable (URL) async throws -> RecordingWaveformData
    let onRead: (String, Bool) -> Void

    var body: some View {
        MeetingRecordingPlayerView(recordingPath: holder.path, playback: playback,
                                   onRead: onRead, waveformLoader: loader)
    }
}

private struct TranscriptPlayerPathHost: View {
    @ObservedObject var holder: PlayerPathHolder
    let playback: MeetingPlaybackModel
    let loader: @Sendable (URL) async throws -> RecordingWaveformData
    let onRead: (String, Bool) -> Void

    var body: some View {
        MeetingTranscriptPlayerView(recordingPath: holder.path, playback: playback,
                                    onRead: onRead, waveformLoader: loader,
                                    silenceLoader: { _ in [] })
    }
}

private final class DelayedWaveformLoader: @unchecked Sendable {
    let firstPath: String
    let firstDuration: TimeInterval
    let secondDuration: TimeInterval
    private let lock = NSLock()
    private var starts: [String] = []

    init(firstPath: String, firstDuration: TimeInterval, secondDuration: TimeInterval) {
        self.firstPath = firstPath
        self.firstDuration = firstDuration
        self.secondDuration = secondDuration
    }

    var startedPaths: [String] {
        lock.lock()
        defer { lock.unlock() }
        return starts
    }

    func load(_ url: URL) async throws -> RecordingWaveformData {
        lock.lock()
        starts.append(url.path)
        lock.unlock()
        let isFirst = url.path == firstPath
        if isFirst {
            try await Task.sleep(for: .milliseconds(300))
        }
        return RecordingWaveformData(peaks: [10, 200, 120], duration: isFirst ? firstDuration : secondDuration)
    }
}

/// A mono 16-bit recording of zeros, so a test can load and run a player without a sound.
enum SilentRecording {
    static func write(seconds: Double) throws -> URL {
        let rate: UInt32 = 8_000
        let bytes = UInt32(Double(rate) * seconds) * 2
        var data = Data("RIFF".utf8)
        func append<T: FixedWidthInteger>(_ value: T) {
            withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
        }
        append(36 + bytes)
        data.append(contentsOf: "WAVEfmt ".utf8)
        append(UInt32(16))
        append(UInt16(1))
        append(UInt16(1))
        append(rate)
        append(rate * 2)
        append(UInt16(2))
        append(UInt16(16))
        data.append(contentsOf: "data".utf8)
        append(bytes)
        data.append(Data(count: Int(bytes)))
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("silent-\(UUID().uuidString).wav")
        try data.write(to: url)
        return url
    }
}
