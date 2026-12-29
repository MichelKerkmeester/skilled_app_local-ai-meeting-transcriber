// ───────────────────────────────────────────────────────────────
// MODULE: Microphone Stall Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AVFoundation
import CoreAudio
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

    /// Every block has its own value, so a block that is lost, doubled, moved or out of order shows. The
    /// old worker is held at its second block, the pool fills and overflows, a replacement takes over
    /// and only then does the old worker wake. The speech it captured must still arrive, before the
    /// replacement's, each sample at the frame it was captured.
    @Test("a stall beyond the pool delivers every captured block once, in order, at its own frame",
          arguments: [StallProducer.Kind.engine(16_000), .engine(48_000), .audioQueue])
    func capturedSpeechSurvivesTheReplacement(kind: StallProducer.Kind) async throws {
        let stall = StallRoute(kind)
        defer { stall.close() }
        let first = try await stall.overflowAndReplace()
        // Woken 50 ms after the replacement's first block: the oldest held block is under 4.5 s old.
        stall.now = stall.start(of: first) + 800
        stall.old.gate.release.signal()
        try await stall.settle()

        stall.expectOrdered()
        stall.expectBlocks(Array(0...kind.kept) + Array(first..<first + 4))
        stall.expectFrames(stall.start(of: 0)..<stall.start(of: kind.kept + 1))
        stall.expectFrames(stall.start(of: first)..<stall.start(of: first + 4))
        #expect(stall.sink.samples(in: stall.start(of: kind.kept + 1)..<stall.start(of: first)).isEmpty)
        #expect(stall.deadlines.count == 1)
    }

    /// The writer of the recording pads a side that lags five seconds. Held audio older than 4.5 s when
    /// it arrives would stand behind that padding, so it stays out and leaves a gap of its real length.
    @Test("a worker that wakes late gives only the speech that can still stand at its own frame",
          arguments: [StallProducer.Kind.engine(16_000), .audioQueue])
    func lateWorkerGivesWhatStillFits(kind: StallProducer.Kind) async throws {
        let stall = StallRoute(kind)
        defer { stall.close() }
        let first = try await stall.overflowAndReplace()
        stall.now = stall.start(of: first) + 2 * 16_000
        let cutoff = stall.now - RouteAwareMeetingMicRecorder.drainMaximumAge
        stall.old.gate.release.signal()
        try await stall.settle()

        stall.expectOrdered()
        let oldEnd = stall.start(of: kind.kept + 1)
        #expect(cutoff > stall.start(of: 1) + MeetingCaptureGap.smallest)
        #expect(stall.sink.samples(in: stall.start(of: 1)..<cutoff).isEmpty)
        stall.expectFrames(stall.start(of: 0)..<stall.start(of: 1))
        stall.expectFrames(cutoff..<oldEnd)
        stall.expectFrames(stall.start(of: first)..<stall.start(of: first + 4))
        let kept = (1...kind.kept).filter { stall.start(of: $0 + 1) > cutoff } + Array(first..<first + 4)
        stall.expectBlocks([0] + kept, clip: cutoff)
    }

    /// The session fills a gap from a quarter second up. A head cut for age that leaves less would not be
    /// filled, and every later old block would stand too early. Blocks here are 32 and 85 ms long.
    @Test("a cut for age just behind the delivered speech leaves a gap the session can fill",
          arguments: [StallProducer.Kind.engine(48_000), .audioQueue])
    func cutJustBehindDeliveredSpeech(kind: StallProducer.Kind) async throws {
        let stall = StallRoute(kind)
        defer { stall.close() }
        let first = try await stall.overflowAndReplace()
        let oldEnd = try #require(stall.sink.blocks.last).endFrame
        // The oldest frame still young enough is 100 frames behind the last one delivered.
        stall.now = oldEnd + 100 + RouteAwareMeetingMicRecorder.drainMaximumAge
        stall.old.gate.release.signal()
        try await stall.settle()

        stall.expectOrdered()
        let resume = oldEnd + MeetingCaptureGap.smallest
        #expect(stall.sink.samples(in: oldEnd..<resume).isEmpty)
        stall.expectFrames(resume..<stall.start(of: kind.kept + 1))
        // Counted as the session counts, every old block stands at its own capture frame.
        var gap = MeetingCaptureGap()
        var position = stall.start(of: 0)
        for block in stall.sink.blocks where block.startFrame < stall.start(of: kind.kept + 1) {
            position += Int64(gap.frames(before: block.startFrame, count: block.samples.count))
            #expect(abs(position - block.startFrame) <= 4)
            position += Int64(block.samples.count)
        }
    }

    /// The recording goes on with the replacement, as before the drain existed. The old blocks stay out
    /// even when the worker wakes after all.
    @Test("a worker that never wakes holds the replacement back no longer than the deadline")
    func workerThatNeverWakes() async throws {
        let stall = StallRoute(.engine(16_000))
        defer { stall.close() }
        let first = try await stall.overflowAndReplace()
        stall.now = stall.start(of: first) + 800
        let deadline = try #require(stall.deadlines.first)
        let expected = Double(stall.start(of: first) + RouteAwareMeetingMicRecorder.drainMaximumAge - stall.now) / 16_000
        #expect(abs(deadline.0 - expected) < 0.001)
        #expect(stall.sink.count == 1)
        stall.lifecycle.sync { deadline.1.perform() }
        try await MeetingCaptureLifecycle.onDriverQueue { stall.route.drainAcceptedAudio() }
        stall.expectFrames(stall.start(of: first)..<stall.start(of: first + 4))
        // More audio of the replacement goes straight through.
        for index in first + 4..<first + 8 { try stall.next.emit(block: index, base: stall.base) }
        try await MeetingCaptureLifecycle.onDriverQueue { stall.route.drainAcceptedAudio() }
        stall.expectFrames(stall.start(of: first)..<stall.start(of: first + 8))
        // Much later the old worker wakes; what it held would now stand after the replacement.
        stall.old.gate.release.signal()
        try await stall.settle()
        stall.expectOrdered()
        #expect(stall.sink.samples(in: stall.start(of: 1)..<stall.start(of: first)).isEmpty)
        stall.expectBlocks([0] + Array(first..<first + 8))
    }

    @Test("stop, pause or teardown during the wait releases the replacement first and keeps the old tail out",
          arguments: ["stop", "pause", "teardown"])
    func lifecycleDuringTheWait(event: String) async throws {
        let stall = StallRoute(.engine(16_000))
        defer { stall.close() }
        let first = try await stall.overflowAndReplace()
        stall.now = stall.start(of: first) + 800
        try await MeetingCaptureLifecycle.onDriverQueue {
            switch event {
            case "stop": _ = stall.route.stop()
            case "pause": stall.route.pause()
            default: stall.route.invalidateForTeardown(); _ = stall.route.stop()
            }
            stall.route.drainAcceptedAudio()
        }
        // The fence of the event already holds the replacement's audio.
        stall.expectFrames(stall.start(of: first)..<stall.start(of: first + 4))
        stall.old.gate.release.signal()
        try await MeetingCaptureLifecycle.onDriverQueue { stall.route.waitForQuiescence() }
        stall.expectOrdered()
        #expect(stall.sink.samples(in: stall.start(of: 1)..<stall.start(of: first)).isEmpty)
        stall.expectBlocks([0] + Array(first..<first + 4))
    }

    /// A change of device or a failure of the replacement during the wait starts the next handoff only
    /// after the old recorder retired, which needs its worker. Nothing is lost or reordered meanwhile.
    @Test("a chosen device or a second failure during the wait follows the drained audio",
          arguments: [false, true])
    func handoffDuringTheWait(secondFailure: Bool) async throws {
        let third = StallProducer(.engine(16_000))
        let stall = StallRoute(.engine(16_000), chosen: secondFailure ? [] : [third], extra: secondFailure ? [third] : [])
        defer { stall.close() }
        let first = try await stall.overflowAndReplace()
        stall.now = stall.start(of: first) + 800
        if secondFailure {
            stall.next.onRecordingFailed?(NSError(domain: "test.stall", code: 2))
        } else {
            stall.route.preferredInputDeviceID = 42
        }
        try await MeetingCaptureLifecycle.onDriverQueue { stall.lifecycle.sync {}; stall.worker.sync {} }
        #expect(stall.sink.count == 1)
        stall.old.gate.release.signal()
        try await StallSink.until { third.started }
        let last = first + 4
        try third.emit(block: last, base: stall.base)
        try await stall.promoted(2)
        try await stall.settle()
        stall.expectOrdered()
        stall.expectBlocks(Array(0...16) + Array(first...last))
    }

    /// A person changes the microphone while the old one runs. Its worker is busy with a block right
    /// then, and the replacement's audio must not wait for it.
    @Test("a normal change of microphone delivers the replacement without waiting for the old worker")
    func normalChangeDoesNotWait() async throws {
        let next = StallProducer(.engine(16_000))
        let stall = StallRoute(.engine(16_000), chosen: [next])
        defer { stall.close() }
        try await stall.startAndHold()
        stall.now = stall.start(of: 2) + 800
        stall.route.preferredInputDeviceID = 42
        try await StallSink.until { next.started }
        try next.emit(block: 2, base: stall.base)
        try await stall.promoted(1)
        try await MeetingCaptureLifecycle.onDriverQueue { stall.route.drainAcceptedAudio() }
        // The old worker is still held.
        stall.expectFrames(stall.start(of: 2)..<stall.start(of: 3))
        #expect(stall.deadlines.isEmpty)
        stall.old.gate.release.signal()
        try await stall.settle()
        stall.expectOrdered()
        stall.expectBlocks([0, 2])
    }
}

/// A route over held producers. The test owns the capture clock and the drain deadline.
final class StallRoute: @unchecked Sendable {
    private final class Box: @unchecked Sendable {
        let lock = NSLock()
        var defaults: [StallProducer] = []
        var chosen: [StallProducer] = []
        var now: Int64 = 0
        var deadlines: [(TimeInterval, DispatchWorkItem)] = []
        var promotions = 0
        func take(chosen isChosen: Bool) -> StallProducer {
            lock.withLock {
                if isChosen { return chosen.isEmpty ? StallProducer(.engine(16_000)) : chosen.removeFirst() }
                return defaults.isEmpty ? StallProducer(.engine(16_000)) : defaults.removeFirst()
            }
        }
    }

    let kind: StallProducer.Kind
    let old: StallProducer
    let next: StallProducer
    let base: Int64 = 1_000_000
    let lifecycle = DispatchQueue(label: "test.stall.lifecycle")
    let worker = DispatchQueue(label: "test.stall.handoff")
    let sink = StallSink()
    let route: RouteAwareMeetingMicRecorder
    private let box: Box

    init(_ kind: StallProducer.Kind, chosen: [StallProducer] = [], extra: [StallProducer] = []) {
        self.kind = kind
        old = StallProducer(kind)
        next = StallProducer(kind)
        old.holdAt = 1
        let box = Box()
        box.defaults = [old, next] + extra
        box.chosen = chosen
        self.box = box
        route = RouteAwareMeetingMicRecorder(
            systemDefaultRecorderFactory: {
                StreamingMeetingMicRecorderAdapter(recorder: box.take(chosen: false), kind: .systemDefaultStreaming)
            },
            appScopedRecorderFactory: {
                StreamingMeetingMicRecorderAdapter(recorder: box.take(chosen: true), kind: .appScopedAudioQueue)
            },
            lifecycleQueue: lifecycle, handoffWorkerQueue: worker, handoffTimeoutScheduler: { _, _ in },
            drainDeadlineScheduler: { delay, item in box.lock.withLock { box.deadlines.append((delay, item)) } },
            captureClock: { box.lock.withLock { box.now } }
        )
        route.onRawPCMSamples = { [sink] in sink.append($0) }
        route.onHandoffOutcome = { outcome in
            if outcome == .promoted { box.lock.withLock { box.promotions += 1 } }
        }
    }

    var now: Int64 {
        get { box.lock.withLock { box.now } }
        set { box.lock.withLock { box.now = newValue } }
    }
    var deadlines: [(TimeInterval, DispatchWorkItem)] { box.lock.withLock { box.deadlines } }
    var promotions: Int { box.lock.withLock { box.promotions } }
    func start(of index: Int) -> Int64 { kind.start(of: index, base: base) }

    /// Block 0 arrives, the worker is held at block 1.
    func startAndHold() async throws {
        try route.prepare()
        try route.start()
        now = start(of: 1)
        try old.emit(block: 0, base: base)
        try await StallSink.until { self.sink.count >= 1 }
        try old.emit(block: 1, base: base)
        try await old.gate.waitUntilEntered()
    }

    /// Fills the pool behind the held worker, overflows it and lets the replacement deliver its first
    /// four blocks, the first right after the one that overflowed. Returns the index of that block.
    func overflowAndReplace() async throws -> Int {
        try await startAndHold()
        for index in 2...kind.kept + 1 { try old.emit(block: index, base: base) }
        // The overflow report travels to the lifecycle, which builds the replacement.
        try await StallSink.until { self.next.started }
        let first = kind.kept + 2
        now = start(of: first) + 800
        for index in first..<first + 4 { try next.emit(block: index, base: base) }
        try await promoted(1)
        return first
    }

    /// Returns once the route finished its promotion number `count`: the outcome is reported before the
    /// old recorder is handed to retirement and before the drain deadline is scheduled.
    func promoted(_ count: Int) async throws {
        try await StallSink.until { self.promotions == count }
        try await MeetingCaptureLifecycle.onDriverQueue { self.lifecycle.sync {} }
    }

    /// Waits until the old recorder retired and every accepted block was delivered.
    func settle() async throws {
        try await MeetingCaptureLifecycle.onDriverQueue {
            self.route.waitForQuiescence()
            self.route.drainAcceptedAudio()
        }
    }

    func close() {
        old.gate.release.signal()
        route.onRawPCMSamples = nil
        route.cancel()
    }

    /// Time order, and no frame twice.
    func expectOrdered(sourceLocation: SourceLocation = #_sourceLocation) {
        let blocks = sink.blocks
        for pair in zip(blocks, blocks.dropFirst()) {
            #expect(pair.0.endFrame <= pair.1.startFrame, sourceLocation: sourceLocation)
        }
    }

    /// Every frame of `range` arrived once, with the value of the block it was captured in.
    func expectFrames(_ range: Range<Int64>, sourceLocation: SourceLocation = #_sourceLocation) {
        let found = sink.samples(in: range)
        let tolerance = kind.isExact ? 0 : 2
        #expect(abs(found.count - range.count) <= tolerance, "frames \(range) arrived \(found.count) times",
                sourceLocation: sourceLocation)
    }

    /// Exactly these blocks arrived, each carrying its own value in its own frames, and nothing else.
    /// A block that `clip` falls inside arrived from there on.
    func expectBlocks(_ indices: [Int], clip: Int64? = nil, sourceLocation: SourceLocation = #_sourceLocation) {
        var total = 0
        for index in indices {
            var start = self.start(of: index)
            let end = self.start(of: index + 1)
            if let clip, start < clip, clip < end { start = clip }
            let probe = kind.isExact ? start..<end : (start + 300)..<(end - 300)
            let found = sink.samples(in: probe)
            #expect(found.count == probe.count, "block \(index) is missing frames", sourceLocation: sourceLocation)
            #expect(found.allSatisfy { abs(Int($0) - Int(kind.value(of: index))) <= (kind.isExact ? 0 : 120) },
                    "block \(index) does not carry its own samples", sourceLocation: sourceLocation)
            total += Int(end - start)
        }
        let delivered = sink.blocks.reduce(0) { $0 + $1.samples.count }
        #expect(abs(delivered - total) <= (kind.isExact ? 0 : 4), "\(delivered) frames arrived, \(total) were captured",
                sourceLocation: sourceLocation)
    }
}

/// What the route delivered, in arrival order. Any thread.
final class StallSink: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [MicrophoneCaptureAudio] = []
    var blocks: [MicrophoneCaptureAudio] { lock.withLock { stored } }
    var count: Int { lock.withLock { stored.count } }
    func append(_ audio: MicrophoneCaptureAudio) { lock.withLock { stored.append(audio) } }

    /// The delivered samples whose frames fall in `range`, once per frame that was delivered.
    func samples(in range: Range<Int64>) -> [Int16] {
        blocks.flatMap { block -> [Int16] in
            let lower = max(range.lowerBound, block.startFrame), upper = min(range.upperBound, block.endFrame)
            guard lower < upper else { return [] }
            return Array(block.samples[Int(lower - block.startFrame)..<Int(upper - block.startFrame)])
        }
    }

    static func until(_ condition: () -> Bool) async throws {
        let deadline = ContinuousClock.now.advanced(by: .seconds(60))
        while !condition() && ContinuousClock.now < deadline { try await Task.sleep(for: .milliseconds(2)) }
        try #require(condition())
    }
}

/// A real engine or audio queue recorder whose worker can be held at one delivery. Only the device
/// is replaced: blocks go through the production pool, conversion, timeline and admission.
final class StallProducer: StreamingDictationRecording, PausableStreamingDictationRecording, MicrophoneCaptureReporting {
    enum Kind: Sendable, CustomTestStringConvertible {
        case engine(Double)
        case audioQueue

        var testDescription: String {
            switch self {
            case .engine(let rate): "engine at \(Int(rate / 1000)) kHz"
            case .audioQueue: "audio queue"
            }
        }
        /// Device frames per block.
        var frames: Int { if case .engine = self { 4096 } else { 512 } }
        var rate: Double { if case .engine(let rate) = self { rate } else { 16_000 } }
        /// Blocks a held worker keeps: the one it holds and a full pool behind it.
        var kept: Int {
            switch self {
            case .engine(let rate): rate == 16_000 ? 16 : 47
            case .audioQueue: 128
            }
        }
        /// At 16 kHz no converter runs, so every sample arrives unchanged.
        var isExact: Bool { rate == 16_000 }
        func seconds(of index: Int, base: Int64) -> Double { Double(base) / 16_000 + Double(index * frames) / rate }
        /// The 16 kHz frame this block starts at, as the recorder computes it from the host time.
        func start(of index: Int, base: Int64) -> Int64 {
            MicrophoneCaptureAudio.frame(atHostTime: AVAudioTime.hostTime(forSeconds: seconds(of: index, base: base)))
        }
        /// A value of its own for every block, far enough from its neighbours to survive conversion.
        func value(of index: Int) -> Int16 { Int16(Float(0.1 + 0.01 * Double(index % 60)) * 32767) }
    }

    let gate = ContractGate()
    /// The delivery at which the worker is held. Worker only after start.
    var holdAt: Int?
    private var delivered = 0
    private let startLock = NSLock()
    private var hasStarted = false
    /// True once `start` returned its graph, so an emitted block reaches it.
    var started: Bool { startLock.withLock { hasStarted } }
    private let kind: Kind
    private let driver: ContractQueueDriver?
    private let streaming: StreamingMicRecorder?
    private let child: StreamingDictationRecording & MicrophoneCaptureReporting
    private var tap: AVAudioNodeTapBlock?
    var onAudioBuffer: (([Float]) -> Void)?
    var onCapturedAudio: ((MicrophoneCaptureAudio) -> Void)?
    var onRecordingFailed: ((Error) -> Void)?
    var preferredInputDeviceID: AudioObjectID?
    var shouldAdmitSamples: (() -> Bool)? {
        get { child.shouldAdmitSamples }
        set { child.shouldAdmitSamples = newValue }
    }
    var nativeStopDrainRange: (() -> Range<Int64>?)? {
        get { child.nativeStopDrainRange }
        set { child.nativeStopDrainRange = newValue }
    }

    init(_ kind: Kind) {
        self.kind = kind
        if case .audioQueue = kind {
            let driver = ContractQueueDriver()
            self.driver = driver; streaming = nil
            child = AudioQueueInputRecorder(directoryName: "microphone-stall-tests", native: driver.operations)
        } else {
            driver = nil
            let stream = StreamingMicRecorder(directoryName: "microphone-stall-tests")
            streaming = stream; child = stream
        }
    }

    func prepare() throws { if streaming == nil { try child.prepare() } }
    func start() throws {
        child.onCapturedAudio = { [weak self] audio in
            guard let self else { return }
            if delivered == holdAt { gate.block() }
            delivered += 1
            onCapturedAudio?(audio)
        }
        child.onRecordingFailed = { [weak self] in self?.onRecordingFailed?($0) }
        if let streaming {
            tap = try streaming.testing_startWithTap(format: AVAudioFormat(standardFormatWithSampleRate: kind.rate, channels: 1)!)
        } else {
            try child.start()
        }
        startLock.withLock { hasStarted = true }
    }

    func emit(block index: Int, base: Int64) throws {
        let value = Float(kind.value(of: index)) / 32767 + 0.5 / 32767
        let host = AVAudioTime.hostTime(forSeconds: kind.seconds(of: index, base: base))
        if let driver {
            driver.emit(Array(repeating: value, count: kind.frames), host: host)
            return
        }
        let format = AVAudioFormat(standardFormatWithSampleRate: kind.rate, channels: 1)!
        let buffer = try #require(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(kind.frames)))
        buffer.frameLength = buffer.frameCapacity
        buffer.floatChannelData![0].update(repeating: value, count: kind.frames)
        tap?(buffer, AVAudioTime(hostTime: host))
    }

    func pause() { (child as? PausableStreamingDictationRecording)?.pause() }
    func resume() { (child as? PausableStreamingDictationRecording)?.resume() }
    func drainAcceptedAudio() { child.drainAcceptedAudio() }
    func stop() -> URL? { child.stop() }
    func cancel() { child.cancel() }
    func invalidateForTeardown() { child.invalidateForTeardown() }
    func currentPower() -> Float { child.currentPower() }
}
