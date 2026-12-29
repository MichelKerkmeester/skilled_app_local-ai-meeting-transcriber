// ───────────────────────────────────────────────────────────────
// MODULE: Microphone Stall Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AVFoundation
import Foundation
import Testing
@testable import TranscriberApp

/// The microphone worker is held while the device goes on. Blocks carry the capture times of a
/// real device, and their number is what arrives during the stall, so no test sleeps.
@Suite("Microphone stall")
struct MicrophoneStallTests {
    /// 4096 frames at 48 kHz per block: 17, 36 and 118 blocks. The pool keeps 47 of them.
    @Test("a held engine worker keeps every block of a stall up to four seconds",
          arguments: [(1.4, 17), (3.0, 36), (10.0, 47)])
    func engineWorker(seconds: Double, kept: Int) async throws {
        let recorder = StreamingMicRecorder(directoryName: "microphone-stall-tests")
        let format = try #require(AVAudioFormat(standardFormatWithSampleRate: 48_000, channels: 1))
        let input = try #require(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: 4096))
        input.frameLength = 4096
        input.floatChannelData![0].update(repeating: 0.25, count: 4096)
        let held = ContractGate()
        let failure = DispatchSemaphore(value: 0)
        // Worker only.
        var first = true
        recorder.onAudioBuffer = { _ in
            if first { first = false; held.block() }
        }
        recorder.onRecordingFailed = { _ in failure.signal() }
        defer { held.release.signal(); recorder.cancel() }
        let tap = try recorder.testing_startWithTap(format: format)
        let blocks = Int((seconds * 48_000 / 4096).rounded(.up))
        func offer(_ index: Int) {
            let time = 100 + Double(index * 4096) / 48_000
            tap(input, AVAudioTime(hostTime: AVAudioTime.hostTime(forSeconds: time)))
        }
        offer(0)
        try await held.waitUntilEntered()
        for index in 1..<blocks { offer(index) }
        held.release.signal()
        let url = try #require(try await MeetingCaptureLifecycle.onDriverQueue { recorder.stop() })
        defer { try? FileManager.default.removeItem(at: url) }
        let samples = (try Data(contentsOf: url).count - 44) / 2
        #expect(abs(samples - Int((Double(kept * 4096) / 3).rounded())) <= 1)
        let overflowed = blocks > kept
        let reported = try await MeetingCaptureLifecycle.onDriverQueue {
            failure.wait(timeout: .now() + (overflowed ? 60 : 0.5))
        }
        #expect(reported == (overflowed ? .success : .timedOut))
    }

    /// 512 frames at 16 kHz per buffer: 44, 94 and 313 buffers. The queue keeps 128 of them.
    @Test("a held audio queue worker keeps every buffer of a stall up to four seconds",
          arguments: [(1.4, 44), (3.0, 94), (10.0, 128)])
    func audioQueueWorker(seconds: Double, kept: Int) async throws {
        let producer = ContractProducer(useQueue: true)
        let held = ContractGate()
        producer.beforeFirstDelivery = { held.block() }
        let failure = DispatchSemaphore(value: 0)
        producer.onRecordingFailed = { _ in failure.signal() }
        defer { held.release.signal(); producer.cancel() }
        try producer.start()
        let buffer = Array(repeating: 1, count: 512)
        let blocks = Int((seconds * 16_000 / 512).rounded(.up))
        try producer.emit(buffer, at: 0)
        try await held.waitUntilEntered()
        for index in 1..<blocks { try producer.emit(buffer, at: Int64(index * 512)) }
        held.release.signal()
        let url = try #require(try await MeetingCaptureLifecycle.onDriverQueue { producer.stop() })
        defer { try? FileManager.default.removeItem(at: url) }
        #expect(try Data(contentsOf: url).count == 44 + kept * 512 * 2)
        let overflowed = blocks > kept
        let reported = try await MeetingCaptureLifecycle.onDriverQueue {
            failure.wait(timeout: .now() + (overflowed ? 60 : 0.5))
        }
        #expect(reported == (overflowed ? .success : .timedOut))
    }

    @Test("a stall beyond the pool starts a replacement and the track keeps its real length")
    func beyondThePool() async throws {
        let old = ContractProducer(useQueue: false)
        let next = ContractProducer(useQueue: false)
        let held = ContractGate()
        old.beforeFirstDelivery = { held.block() }
        defer { held.release.signal() }
        let lifecycle = DispatchQueue(label: "test.stall.lifecycle")
        let worker = DispatchQueue(label: "test.stall.handoff")
        var producers = [old, next]
        let route = RouteAwareMeetingMicRecorder(
            systemDefaultRecorderFactory: {
                StreamingMeetingMicRecorderAdapter(recorder: producers.removeFirst(), kind: .systemDefaultStreaming)
            },
            lifecycleQueue: lifecycle, handoffWorkerQueue: worker, handoffTimeoutScheduler: { _, _ in }
        )
        let sink = DispatchQueue(label: "test.stall.sink")
        // Sink queue only.
        var gap = MeetingCaptureGap()
        gap.begin(at: 0)
        var length = 0
        route.onRawPCMSamples = { audio in
            sink.sync {
                length += gap.frames(before: audio.startFrame, count: audio.samples.count) + audio.samples.count
            }
        }
        defer { route.onRawPCMSamples = nil; route.cancel() }
        let promoted = DispatchSemaphore(value: 0)
        route.onHandoffOutcome = { if $0 == .promoted { promoted.signal() } }
        try route.prepare()
        try route.start()
        let block = Array(repeating: 1, count: 4096)
        try old.emit(block, at: 0)
        try await held.waitUntilEntered()
        // Ten seconds of blocks, far more than the pool holds.
        for index in 1..<40 { try old.emit(block, at: Int64(index * 4096)) }
        // The overflow report travels to the lifecycle, which builds the replacement.
        let deadline = ContinuousClock.now.advanced(by: .seconds(60))
        while !lifecycle.sync(execute: { producers.isEmpty }) && ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(5))
        }
        #expect(lifecycle.sync { producers.isEmpty })
        try await MeetingCaptureLifecycle.onDriverQueue { worker.sync {} }
        try next.emit(block, at: 160_000)
        let didPromote = try await MeetingCaptureLifecycle.onDriverQueue { promoted.wait(timeout: .now() + 60) }
        #expect(didPromote == .success)
        held.release.signal()
        try await MeetingCaptureLifecycle.onDriverQueue { route.drainAcceptedAudio() }
        #expect(sink.sync { length } == 160_000 + 4096)
    }
}
