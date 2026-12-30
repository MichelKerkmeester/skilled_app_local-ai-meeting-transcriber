// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Stop Live Text Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import os
import Testing
import TranscriberCore
@testable import TranscriberApp

/// A quit or a crash while a stopped meeting is processed leaves only its live text, so every line
/// Stop transcribes has to reach it.
@Suite("Live text of a stopped meeting", .serialized)
struct MeetingStopLiveTextTests {
    @Test("the chunk Stop cuts reaches the live text")
    func lastChunkReachesLiveText() async throws {
        let meeting = await StoppedMeeting { _ in "the last words" }
        try await meeting.session.testingStartCapture()
        try meeting.speak(at: 100)
        let result = try await meeting.session.stop()
        meeting.removeRecordings(of: result)

        #expect(result.rawTranscript.contains("The last words"))
        #expect(meeting.liveText == ["The last words"])
    }

    @Test("a chunk still being transcribed at Stop reaches the live text")
    func pendingChunkReachesLiveText() async throws {
        let released = OSAllocatedUnfairLock(initialState: false)
        let meeting = await StoppedMeeting { _ in
            while !released.withLock({ $0 }) { try await Task.sleep(for: .milliseconds(5)) }
            return "before the cut"
        }
        try await meeting.session.testingStartCapture()
        try meeting.speak(at: 100)
        meeting.session.testingRotateMicChunk()
        // Releases the chunk only once Stop has taken it over.
        let release = Task {
            while meeting.session.testingPendingMicChunkCount > 0 { try await Task.sleep(for: .milliseconds(5)) }
            released.withLock { $0 = true }
        }
        let result = try await meeting.session.stop()
        try await release.value
        meeting.removeRecordings(of: result)
        for _ in 0..<200 where meeting.liveText.isEmpty { try await Task.sleep(for: .milliseconds(5)) }

        #expect(result.rawTranscript.contains("Before the cut"))
        #expect(meeting.liveText == ["Before the cut"])
    }

    // The next meeting has the live view while the stopped one is still processed.
    @Test("which lines still belong to the live text", arguments: [
        (isShown: true, status: MeetingStatus.recording, isProcessing: false, keeps: true),
        (isShown: false, status: .processing, isProcessing: true, keeps: true),
        (isShown: false, status: .processing, isProcessing: false, keeps: false),
        (isShown: false, status: .completed, isProcessing: true, keeps: false),
        (isShown: true, status: .completed, isProcessing: false, keeps: false),
        (isShown: true, status: nil, isProcessing: false, keeps: true),
        (isShown: false, status: nil, isProcessing: true, keeps: false),
    ] as [(isShown: Bool, status: MeetingStatus?, isProcessing: Bool, keeps: Bool)])
    func liveLines(_ line: (isShown: Bool, status: MeetingStatus?, isProcessing: Bool, keeps: Bool)) {
        #expect(TranscriberController.keepsLiveLines(
            isShown: line.isShown, status: line.status, isProcessing: line.isProcessing) == line.keeps)
    }

    private struct StoppedMeeting {
        let producer = ContractProducer(useQueue: false, wrapped: false)
        let session: MeetingSession
        private let lines = OSAllocatedUnfairLock(initialState: [String]())

        var liveText: [String] { lines.withLock { $0 } }

        init(transcribe: @escaping @Sendable (URL) async throws -> String) async {
            let coordinator = TranscriptionCoordinator()
            await coordinator.testingInstallASR(prepare: { _ in }, infer: { _, url in
                .init(text: try await transcribe(url), segments: [])
            })
            var config = AppConfig()
            config.enableLiveStreamingPartials = false
            config.enableScreenContext = false
            config.writeMeetingSummaryAutomatically = false
            config.soundEnabled = false
            let route = RouteAwareMeetingMicRecorder(systemDefaultRecorder:
                StreamingMeetingMicRecorderAdapter(recorder: producer, kind: .systemDefaultStreaming))
            session = MeetingSession(
                title: "Synthetic meeting", calendarEventID: nil, backend: .parakeetEnglish,
                runtime: RuntimePaths(repoRoot: URL(fileURLWithPath: NSTemporaryDirectory()),
                                      menuIcon: nil, appIcon: nil, bundlePath: nil),
                config: config, templateSnapshot: .init(id: "test", name: "test", kind: .custom, prompt: ""),
                transcriptionCoordinator: coordinator, meetingMicRecorder: route,
                systemAudioCapture: ContractSystemAudio(),
                aec: MeetingNeuralAec(preloadedProcessor: ContractAecProcessor()))
            session.liveTitleProvider = { "Synthetic title" }
            session.onChunkTranscribed = { [lines] segments, _ in
                lines.withLock { $0 += segments.map(\.text) }
            }
        }

        func speak(at frame: Int64) throws {
            try producer.emit([Int](repeating: 1_000, count: 16_000), at: frame)
            producer.drainAcceptedAudio()
            session.testingPipelineBarrier()
        }

        func removeRecordings(of result: MeetingSessionResult) {
            for url in [result.retainedRecordingURL, result.systemRecordingURL].compactMap({ $0 }) {
                MeetingRecordingRecoveryReference.discard(url)
            }
        }
    }
}
