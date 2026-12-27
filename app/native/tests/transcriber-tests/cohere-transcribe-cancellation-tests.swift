// ───────────────────────────────────────────────────────────────
// MODULE: Cohere Transcribe Cancellation Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Cohere transcription cancellation")
struct CohereTranscribeCancellationTests {

    @Test("cancelling between chunks stops the run and admits the next request")
    func cancelBetweenChunks() async throws {
        let gate = InferenceGate()
        let firstStarted = CohereTestLatch()
        let releaseFirst = CohereTestLatch()
        let calls = CohereTestCounter()
        let first = Task {
            try await gate.withReservation {
                try await CohereTranscribeUtils.transcribeChunks(
                    sampleCount: 260, maxSamples: 100, overlapSamples: 20
                ) { _ in
                    await calls.increment()
                    if await calls.value == 1 {
                        await firstStarted.signal()
                        await releaseFirst.wait()
                    }
                    return CohereTranscribeUtils.ChunkOutput(
                        text: "chunk", generatedTokenCount: 1,
                        encoderMs: 0, prefillMs: 0, decodeMs: 0, melMs: 0
                    )
                }
            }
        }
        await firstStarted.wait()
        first.cancel()
        await releaseFirst.signal()
        do {
            _ = try await first.value
            Issue.record("Cancelled Cohere run unexpectedly finished")
        } catch is CancellationError {
            // Expected: the run stopped before the second chunk.
        }
        #expect(await calls.value == 1)
        let next = Task { try await gate.withReservation { "next request" } }
        #expect(try await next.value == "next request")
    }

    @Test("empty audio produces an empty mel without trapping")
    func emptyMelIsSafe() throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("cohere-mel-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        try Data(count: 128 * 257 * MemoryLayout<Float>.size)
            .write(to: directory.appendingPathComponent("cohere_mel_filterbank.bin"))
        try Data(count: 400 * MemoryLayout<Float>.size)
            .write(to: directory.appendingPathComponent("cohere_mel_window.bin"))
        let extractor = try CohereMelSpectrogram(directory: directory)
        let output = extractor.compute(audio: [])
        #expect(output.realFrameCount == 0)
        #expect(output.mel.count == 128 * 3_500)
        #expect(output.mel.allSatisfy { $0 == 0 })
    }

    @available(macOS 15, *)
    @Test("an empty recording returns empty text with no chunks")
    func emptyRecordingReturnsEmptyText() async throws {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("cohere-empty-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let url = directory.appendingPathComponent("empty.wav")
        try WavWriter.header(dataSize: 0).write(to: url)
        let result = try await CohereTranscribeTranscriber().transcribe(wavURL: url)
        #expect(result.text.isEmpty)
        #expect(result.profile.chunkCount == 0)
        #expect(result.profile.audioDurationS == 0)
    }
}

private actor CohereTestCounter {
    private(set) var value = 0

    func increment() {
        value += 1
    }
}

private actor CohereTestLatch {
    private var isSignaled = false
    private var waiters: [CheckedContinuation<Void, Never>] = []

    func wait() async {
        if isSignaled { return }
        await withCheckedContinuation { continuation in
            waiters.append(continuation)
        }
    }

    func signal() {
        isSignaled = true
        let pending = waiters
        waiters.removeAll()
        for waiter in pending {
            waiter.resume()
        }
    }
}
