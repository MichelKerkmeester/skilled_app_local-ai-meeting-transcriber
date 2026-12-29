// ───────────────────────────────────────────────────────────────
// MODULE: Wave Read Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AVFoundation
import Foundation
import Testing
@testable import TranscriberApp

/// A waveform read gives the same peaks as before, and a reader that leaves stops at the next
/// block and keeps nothing, so the next recording does not wait behind it.
@Suite("Wave read", .serialized)
struct WaveReadTests {
    private static func root(_ name: String) throws -> URL {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(name)-\(UUID())")
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    /// An invented recording: a rising and falling tone over `frames` frames.
    private static func recording(_ url: URL, frames: Int, sampleRate: Double = 16_000, channels: UInt32 = 1) throws {
        let format = try #require(AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: channels))
        let file = try AVAudioFile(forWriting: url, settings: format.settings)
        let block = 65_536
        var written = 0
        while written < frames {
            let count = min(block, frames - written)
            let buffer = try #require(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(count)))
            buffer.frameLength = AVAudioFrameCount(count)
            for channel in 0..<Int(channels) {
                let samples = try #require(buffer.floatChannelData)[channel]
                for frame in 0..<count {
                    let at = written + frame
                    let envelope = Float(at % 40_000) / 40_000
                    samples[frame] = envelope * sin(Float(at) * 0.05) * (channel == 0 ? 1 : 0.5)
                }
            }
            try file.write(from: buffer)
            written += count
        }
    }

    /// The peaks as the reader computed them before it kept one buffer: a fresh buffer per block.
    private static func referencePeaks(_ url: URL, bucketCount: Int = 512) throws -> RecordingWaveformData {
        let file = try AVAudioFile(forReading: url)
        let frameTotal = max(Int(file.length), 1)
        let format = file.processingFormat
        let channelCount = max(Int(format.channelCount), 1)
        var peaks = Array(repeating: Double(0), count: bucketCount)
        var globalFrame = 0
        while file.framePosition < file.length {
            let framesToRead = AVAudioFrameCount(min(8_192, Int(file.length - file.framePosition)))
            let buffer = try #require(AVAudioPCMBuffer(pcmFormat: format, frameCapacity: framesToRead))
            try file.read(into: buffer, frameCount: framesToRead)
            guard buffer.frameLength > 0, let data = buffer.floatChannelData else { break }
            for frame in 0..<Int(buffer.frameLength) {
                var samplePeak = Float(0)
                for channel in 0..<channelCount { samplePeak = max(samplePeak, abs(data[channel][frame])) }
                let bucket = min(Int((Double(globalFrame + frame) / Double(frameTotal)) * Double(bucketCount)), bucketCount - 1)
                peaks[bucket] = max(peaks[bucket], Double(samplePeak))
            }
            globalFrame += Int(buffer.frameLength)
        }
        let maxPeak = max(peaks.max() ?? 0, 0.01)
        return RecordingWaveformData(
            peaks: peaks.map { UInt8(min(max(Int(($0 / maxPeak * 255).rounded()), 10), 255)) },
            duration: Double(file.length) / max(format.sampleRate, 1))
    }

    @Test("32 full blocks and a partial tail give the same peaks and length as before, mono and stereo")
    func buffer() throws {
        let root = try Self.root("wave-read-buffer")
        defer { try? FileManager.default.removeItem(at: root) }
        for channels: UInt32 in [1, 2] {
            let url = root.appendingPathComponent("invented-\(channels).wav")
            try Self.recording(url, frames: 32 * 8_192 + 1_234, channels: channels)
            let read = try RecordingWaveformData.load(from: url)
            let reference = try Self.referencePeaks(url)
            #expect(read == reference, "\(channels) channels")
            #expect(read.peaks.count == 512)
        }
    }

    @Test("A reader that leaves stops, keeps no peaks, and the next recording reads at once")
    func leave() async throws {
        let root = try Self.root("wave-read-leave")
        defer { try? FileManager.default.removeItem(at: root) }
        let long = root.appendingPathComponent("invented-long.wav")
        let short = root.appendingPathComponent("invented-short.wav")
        try Self.recording(long, frames: 16_000 * 120)
        try Self.recording(short, frames: 16_000 * 2)
        let support = root.appendingPathComponent("support", isDirectory: true)
        let cache = RecordingWaveformCache(supportDirectory: support)

        let cold = Task { try await cache.waveform(for: long) }
        cold.cancel()
        let left = await cold.result
        var cancelled = false
        if case .failure(let error) = left { cancelled = error is CancellationError }
        #expect(cancelled, "the left read finished: \(left)")
        #expect(await cache.cachedWaveformCount == 0, "the left read kept its peaks")
        let files = (try? FileManager.default.contentsOfDirectory(atPath:
            RecordingWaveformCacheFiles.cacheDirectory(supportDirectory: support).path)) ?? []
        #expect(files.isEmpty, "the left read wrote \(files)")

        let next = try await cache.waveform(for: short)
        #expect(next == (try Self.referencePeaks(short)))
        #expect(await cache.cachedWaveformCount == 1)
        // The long recording still reads whole once nobody leaves.
        #expect(try await cache.waveform(for: long) == (try Self.referencePeaks(long)))
    }
}
