// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Fallback Streaming Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AVFoundation
import Foundation
import Testing
@testable import TranscriberApp

@Suite("System fallback recording windows")
struct SystemFallbackRecordingWindowTests {
    private let seconds = 12.0
    private let wordSeconds = 0.25
    private let rate = 16_000.0

    private func expectedWords() -> [String] {
        (0..<Int(seconds / wordSeconds)).map { "w\($0)" }
    }

    @Test("fallback reads bounded windows and keeps the words and times at their borders")
    func fallbackReadsBoundedWindows() async throws {
        let url = try rampedWAV()
        defer { try? FileManager.default.removeItem(at: url) }
        let coordinator = TranscriptionCoordinator(foregroundActivity: { false })
        await coordinator.testingInstallASR(prepare: { _ in }, infer: { _, url in
            try self.inventedTranscription(for: url)
        })
        let words = expectedWords()
        let expected = (["W" + String(words[0].dropFirst())] + words.dropFirst()).joined(separator: " ")
        let whole = try await coordinator.transcribeMeeting(at: url, backend: .parakeetUnified)
        #expect(whole.text == expected)

        let windowed = try await coordinator.transcribeSystemFallback(at: url, backend: .parakeetUnified)
        #expect(windowed.text == expected)
        let segments = windowed.segments
        #expect(segments.count == 3)
        guard segments.count == 3 else { return }
        #expect(abs((segments.first?.start ?? -1)) < 0.001)
        #expect(abs((segments.last?.end ?? -1) - seconds) < 0.001)
        #expect(segments.allSatisfy { $0.end - $0.start <= MeetingRecordingTranscriber.windowSeconds + 0.001 })
        let first = segments[0].text.split(separator: " ").map(String.init)
        let second = segments[1].text.split(separator: " ").map(String.init)
        let third = segments[2].text.split(separator: " ").map(String.init)
        #expect(first.first == "W0")
        #expect(first.last == "w19")
        #expect(second.first == "w20")
        #expect(second.last == "w38")
        #expect(third.first == "w39")
        #expect(third.last == "w47")

        let wholeLines = SystemTurnNormalizer.normalize(result: whole, startTime: 0, endTime: seconds)
        let windowedLines = SystemTurnNormalizer.normalize(result: windowed, startTime: 0, endTime: seconds)
        #expect(wholeLines.count == windowedLines.count)
        for (left, right) in zip(wholeLines, windowedLines) {
            #expect(left.text == right.text)
            #expect(abs(left.start - right.start) < 1e-9)
            #expect(abs(left.end - right.end) < 1e-9)
        }
    }

    private func rampedWAV() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("fallback-ramp-\(UUID().uuidString).wav")
        let frames = Int(seconds * rate)
        let dataSize = UInt32(frames * 2)
        var data = Data()
        data.append(contentsOf: "RIFF".utf8)
        withUnsafeBytes(of: UInt32(36 + dataSize).littleEndian) { data.append(contentsOf: $0) }
        data.append(contentsOf: "WAVE".utf8)
        data.append(contentsOf: "fmt ".utf8)
        withUnsafeBytes(of: UInt32(16).littleEndian) { data.append(contentsOf: $0) }
        withUnsafeBytes(of: UInt16(1).littleEndian) { data.append(contentsOf: $0) }
        withUnsafeBytes(of: UInt16(1).littleEndian) { data.append(contentsOf: $0) }
        withUnsafeBytes(of: UInt32(rate).littleEndian) { data.append(contentsOf: $0) }
        withUnsafeBytes(of: UInt32(rate * 2).littleEndian) { data.append(contentsOf: $0) }
        withUnsafeBytes(of: UInt16(2).littleEndian) { data.append(contentsOf: $0) }
        withUnsafeBytes(of: UInt16(16).littleEndian) { data.append(contentsOf: $0) }
        data.append(contentsOf: "data".utf8)
        withUnsafeBytes(of: dataSize.littleEndian) { data.append(contentsOf: $0) }
        for frame in 0..<frames {
            var sample = Int16(frame / 10).littleEndian
            withUnsafeBytes(of: &sample) { data.append(contentsOf: $0) }
        }
        try data.write(to: url)
        return url
    }

    private func inventedTranscription(for url: URL) throws -> SpeechTranscriptionResult {
        let file = try AVAudioFile(forReading: url)
        let frameCount = Int(file.length)
        guard frameCount > 0,
              let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                                            frameCapacity: AVAudioFrameCount(frameCount)) else {
            throw CocoaError(.fileReadCorruptFile)
        }
        try file.read(into: buffer)
        let first = buffer.floatChannelData![0][0]
        let startFrame = Int((Double(first) * 32768 * 10).rounded())
        let start = Double(startFrame) / rate
        let end = start + Double(frameCount) / rate
        var words: [String] = []
        for index in 0..<Int(seconds / wordSeconds) {
            let time = Double(index) * wordSeconds
            if time >= start - 0.001, time < end - 0.001 {
                words.append("w\(index)")
            }
        }
        return SpeechTranscriptionResult(text: words.joined(separator: " "), segments: [])
    }
}
