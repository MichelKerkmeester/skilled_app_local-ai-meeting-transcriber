// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Memory Bookkeeping Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Meeting video maintenance and session bookkeeping")
@MainActor
struct MeetingMemoryBookkeepingTests {
    @Test("after a pass no video maintenance stays planned until something asks for one")
    func maintenanceRestsBetweenPasses() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-video-rest-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let controller = MeetingScreenRecordingController(
            databaseURL: root.appendingPathComponent("transcriber.db"), supportDirectory: root)
        try await waitForRest(controller)
        #expect(controller.maintenancePassCount == 1)
        #expect(!controller.isMaintenancePlanned)
        controller.scheduleMaintenance()
        #expect(controller.isMaintenancePlanned)
        try await waitForRest(controller)
        #expect(controller.maintenancePassCount == 2)
        #expect(!controller.isMaintenancePlanned)
    }

    private func waitForRest(_ controller: MeetingScreenRecordingController) async throws {
        for _ in 0..<500 where controller.isMaintenancePlanned { try await Task.sleep(for: .milliseconds(10)) }
    }

    @Test("playback waveform and silence caches keep only a bounded recent set")
    func playbackCachesStayBounded() async throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("playback-cache-bound-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let source = try SilentRecording.write(seconds: 0.2)
        defer { try? FileManager.default.removeItem(at: source) }
        let support = root.appendingPathComponent("support", isDirectory: true)
        let waveformCache = RecordingWaveformCache(supportDirectory: support)
        let gapCache = MeetingSilencePlaybackCache()
        for index in 0..<70 {
            let url = root.appendingPathComponent("clip-\(index).wav")
            try FileManager.default.copyItem(at: source, to: url)
            _ = try await waveformCache.waveform(for: url)
            _ = try await gapCache.gaps(for: url)
        }
        let waveformCount = await waveformCache.cachedWaveformCount
        let gapCount = await gapCache.cachedRecordingCount
        #expect(waveformCount > 0)
        #expect(waveformCount <= 64)
        #expect(gapCount > 0)
        #expect(gapCount <= 64)
    }

    @Test("completed screen recording sessions leave no session or clip bookkeeping")
    func completedSessionsLeaveNoBookkeeping() async {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-recording-bookkeeping-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }
        let controller = MeetingScreenRecordingController(
            databaseURL: root.appendingPathComponent("transcriber.db"), supportDirectory: root)
        for index in 0..<1_000 {
            let session = UUID()
            controller.noteRecordingSession(session)
            controller.noteClip("clip-\(index)-a", in: session)
            controller.noteClip("clip-\(index)-b", in: session)
            controller.completeSession(session)
            #expect(!controller.hasRecording(in: session))
            #expect(controller.sessionClipIDs[session] == nil)
        }
        #expect(controller.recordedSessions.isEmpty)
        #expect(controller.sessionClipIDs.isEmpty)
    }
}
