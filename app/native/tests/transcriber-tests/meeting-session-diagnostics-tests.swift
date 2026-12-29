// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Session Diagnostics Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Darwin
import Foundation
import TranscriberCore
import Testing
@testable import TranscriberApp

@Suite("MeetingSessionDiagnostics")
struct MeetingSessionDiagnosticsTests {

    @Test("WAV measurement reads data chunk after metadata chunks")
    func wavMeasurementReadsDataChunkAfterMetadataChunks() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-diagnostics-\(UUID().uuidString)")
            .appendingPathExtension("wav")
        defer { try? FileManager.default.removeItem(at: url) }

        let samples: [Int16] = [0, 16_384, -16_384, 0]
        var data = Data()
        let dataByteCount = UInt32(samples.count * MemoryLayout<Int16>.size)
        let listPayload = Data("test".utf8)
        let riffSize = UInt32(4 + 8 + 16 + 8 + listPayload.count + 8 + Int(dataByteCount))

        data.append(contentsOf: "RIFF".utf8)
        data.append(contentsOf: withUnsafeBytes(of: riffSize.littleEndian) { Array($0) })
        data.append(contentsOf: "WAVE".utf8)
        data.append(contentsOf: "fmt ".utf8)
        data.append(contentsOf: withUnsafeBytes(of: UInt32(16).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt16(1).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt16(1).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt32(16_000).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt32(32_000).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt16(2).littleEndian) { Array($0) })
        data.append(contentsOf: withUnsafeBytes(of: UInt16(16).littleEndian) { Array($0) })
        data.append(contentsOf: "LIST".utf8)
        data.append(contentsOf: withUnsafeBytes(of: UInt32(listPayload.count).littleEndian) { Array($0) })
        data.append(listPayload)
        data.append(contentsOf: "data".utf8)
        data.append(contentsOf: withUnsafeBytes(of: dataByteCount.littleEndian) { Array($0) })
        samples.withUnsafeBufferPointer { data.append(Data(buffer: $0)) }
        try data.write(to: url)

        let stats = try #require(MeetingSessionDiagnostics.measureInt16Wav(at: url))

        #expect(stats.sampleCount == samples.count)
        #expect(stats.zeroSampleCount == 2)
        #expect(abs(stats.peak - 0.5) < 0.001)
    }

    @Test("system diarization failure is recorded without the diagnostics flag")
    func systemDiarizationFailureIsRecordedWithoutDiagnosticsFlag() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-diarization-failure-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let error = NSError(domain: "DiarizationTest", code: 7)
        MeetingSessionDiagnostics.recordSystemDiarizationFailure(
            error,
            directory: folder,
            now: Date(timeIntervalSince1970: 0)
        )

        let logURL = folder.appendingPathComponent(MeetingSessionDiagnostics.systemDiarizationFailureLogName)
        let contents = try String(contentsOf: logURL, encoding: .utf8)
        var lines = contents.components(separatedBy: "\n")
        if lines.last == "" {
            lines.removeLast()
        }

        #expect(lines.count == 1)
        let expected = "[1970-01-01T00:00:00Z] system diarization failed: \(ContentPrivacy.shared.logDescription(error))"
        #expect(lines.first == expected)

        let flagURL = folder.appendingPathComponent("MeetingDiagnostics.enabled")
        #expect(FileManager.default.fileExists(atPath: flagURL.path) == false)
    }

    @Test("system diarization failures append in call order")
    func systemDiarizationFailuresAppend() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-diarization-failure-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let firstError = NSError(domain: "DiarizationTest", code: 7)
        let secondError = NSError(domain: "DiarizationTest", code: 8)
        MeetingSessionDiagnostics.recordSystemDiarizationFailure(
            firstError,
            directory: folder,
            now: Date(timeIntervalSince1970: 0)
        )
        MeetingSessionDiagnostics.recordSystemDiarizationFailure(
            secondError,
            directory: folder,
            now: Date(timeIntervalSince1970: 60)
        )

        let logURL = folder.appendingPathComponent(MeetingSessionDiagnostics.systemDiarizationFailureLogName)
        let contents = try String(contentsOf: logURL, encoding: .utf8)
        var lines = contents.components(separatedBy: "\n")
        if lines.last == "" {
            lines.removeLast()
        }

        #expect(lines.count == 2)
        let first = try #require(lines.first)
        let second = try #require(lines.dropFirst().first)
        #expect(first.hasSuffix(ContentPrivacy.shared.logDescription(firstError)))
        #expect(second.hasSuffix(ContentPrivacy.shared.logDescription(secondError)))
        #expect(second.hasPrefix("[1970-01-01T00:01:00Z]"))
    }

    @Test("system diarization failure record never throws")
    func systemDiarizationFailureRecordNeverThrows() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-diarization-failure-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        let blockingFile = folder.appendingPathComponent("not-a-directory")
        try Data("blocking file".utf8).write(to: blockingFile)

        let logDirectory = blockingFile.appendingPathComponent("logs", isDirectory: true)
        MeetingSessionDiagnostics.recordSystemDiarizationFailure(
            NSError(domain: "DiarizationTest", code: 9),
            directory: logDirectory,
            now: Date(timeIntervalSince1970: 0)
        )

        let logURL = logDirectory.appendingPathComponent(MeetingSessionDiagnostics.systemDiarizationFailureLogName)
        #expect(FileManager.default.fileExists(atPath: logURL.path) == false)
    }

    @Test("streamed WAV statistics and echo delay agree with the whole-file reference")
    func streamedDiagnosticsMatchReference() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-diagnostics-reference-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let mono = (0..<48_000).map { index in
            Int16(clamping: Int(8_000 * sin(Double(index) * 0.031) + 3_000 * sin(Double(index) * 0.173)))
        }
        let second = (0..<48_000).map { index in
            Int16(clamping: -Int(mono[index]) / 3 + Int(1_200 * sin(Double(index) * 0.07)))
        }
        let stereoURL = folder.appendingPathComponent("stereo.wav")
        try writeInventedWAV(channels: [mono, second], rate: 16_000, metadata: true, to: stereoURL)
        let expectedMono = mono.enumerated().map { index, sample in
            Int16(clamping: (Int(sample) + Int(second[index])) / 2)
        }
        var expectedStats = AudioSampleStats()
        expectedStats.addInt16(expectedMono)
        let measured = try #require(MeetingSessionDiagnostics.measureInt16Wav(at: stereoURL))
        let referenceStats = expectedStats.snapshot()
        #expect(measured.sampleCount == referenceStats.sampleCount)
        #expect(measured.zeroSampleCount == referenceStats.zeroSampleCount)
        #expect(abs(measured.rms - referenceStats.rms) < 1e-12)
        #expect(abs(measured.peak - referenceStats.peak) < 1e-12)

        let system = (0..<64_000).map { index in
            Int16(clamping: Int(6_000 * sin(Double(index) * 0.047) + 2_000 * sin(Double(index) * 0.011)))
        }
        let mic = [Int16](repeating: 0, count: 1_280) + system
        let micURL = folder.appendingPathComponent("mic.wav")
        let systemURL = folder.appendingPathComponent("system.wav")
        try writeInventedWAV(channels: [mic], rate: 16_000, metadata: false, to: micURL)
        try writeInventedWAV(channels: [system], rate: 16_000, metadata: false, to: systemURL)
        let delays = [0, 40, 80, 120, 160, 240, 320, 480, 640, 800]
        let envelopes = (
            referenceEnvelope(mic, frameSize: 320),
            referenceEnvelope(system, frameSize: 320)
        )
        var referenceScores: [(delay: Int, score: Double, frames: Int)] = []
        for delayMs in delays {
            let frames = max(0, Int(round(Double(delayMs) / 20.0)))
            guard frames < envelopes.0.count else {
                referenceScores.append((delayMs, 0, 0))
                continue
            }
            let compared = min(envelopes.1.count, envelopes.0.count - frames)
            guard compared > 0 else {
                referenceScores.append((delayMs, 0, 0))
                continue
            }
            var dot = 0.0, micNorm = 0.0, systemNorm = 0.0
            for index in 0..<compared {
                let m = envelopes.0[index + frames]
                let s = envelopes.1[index]
                dot += m * s
                micNorm += m * m
                systemNorm += s * s
            }
            let score = micNorm > 0 && systemNorm > 0 ? dot / sqrt(micNorm * systemNorm) : 0
            referenceScores.append((delayMs, score, compared))
        }
        let best = referenceScores.max { lhs, rhs in
            lhs.score == rhs.score ? lhs.frames < rhs.frames : lhs.score < rhs.score
        }
        let runnerUp = referenceScores.filter { $0.delay != best?.delay }.map(\.score).max() ?? 0
        let estimate = try #require(MeetingSessionDiagnostics.estimateAecDelay(
            rawMicURL: micURL, systemAudioURL: systemURL, candidateDelaysMs: delays))
        #expect(estimate.bestDelayMs == ((best?.frames ?? 0) > 0 ? best?.delay : nil))
        #expect(abs(estimate.confidence - max(0, (best?.score ?? 0) - runnerUp)) < 1e-12)
        #expect(estimate.scores.map(\.delayMs) == delays)
        for (actual, expected) in zip(estimate.scores, referenceScores) {
            #expect(actual.comparedFrames == expected.frames)
            #expect(abs(actual.score - expected.score) < 1e-12)
        }
    }

    @Test("diagnostics read long recordings with a constant memory ceiling")
    func diagnosticsMemoryStaysConstant() throws {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-diagnostics-memory-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let tenMinutes = folder.appendingPathComponent("ten-minutes.wav")
        try writeSparseWAV(frames: 10 * 60 * 16_000, to: tenMinutes)
        let measureDelta = try peakFootprintDelta {
            _ = MeetingSessionDiagnostics.measureInt16Wav(at: tenMinutes)
        }
        print("MEMORY diagnostics stats ten minutes \(measureDelta / 1_000_000) MB")
        #expect(measureDelta < 8_000_000)

        let fiveMinutes = folder.appendingPathComponent("five-minutes.wav")
        try writeSparseWAV(frames: 5 * 60 * 16_000, to: fiveMinutes)
        let estimateDelta = try peakFootprintDelta {
            _ = MeetingSessionDiagnostics.estimateAecDelay(rawMicURL: fiveMinutes, systemAudioURL: fiveMinutes)
        }
        print("MEMORY diagnostics echo delay five minutes each \(estimateDelta / 1_000_000) MB")
        #expect(estimateDelta < 8_000_000)
    }

    @Test("system diarization failure log rotates at one megabyte and keeps one older file")
    func systemDiarizationFailureLogIsBounded() throws {
        struct LongFailure: Error, CustomStringConvertible {
            let description = String(repeating: "diarization failed ", count: 10)
        }
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-diarization-rotation-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for index in 0..<20_000 {
            MeetingSessionDiagnostics.recordSystemDiarizationFailure(
                LongFailure(), directory: folder, now: Date(timeIntervalSince1970: TimeInterval(index)))
        }
        let logURL = folder.appendingPathComponent(MeetingSessionDiagnostics.systemDiarizationFailureLogName)
        let olderURL = folder.appendingPathComponent(MeetingSessionDiagnostics.systemDiarizationFailureLogName + ".1")
        let current = try FileManager.default.attributesOfItem(atPath: logURL.path)[.size] as? NSNumber
        let older = try FileManager.default.attributesOfItem(atPath: olderURL.path)[.size] as? NSNumber
        let currentBytes = current?.intValue ?? 0
        let olderBytes = older?.intValue ?? 0
        #expect(currentBytes > 0)
        #expect(olderBytes > 0)
        #expect(currentBytes + olderBytes < 2_200_000)
        #expect(currentBytes <= 1_048_576 + 400)
        #expect(olderBytes <= 1_048_576 + 400)
    }

    @Test("system diarization failure with a newline in its description stays one log line")
    func systemDiarizationFailureWithNewlineStaysOneLine() throws {
        struct MultilineDiarizationError: Error, CustomStringConvertible {
            let description = "first line\nsecond line\r\nthird line"
        }

        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("meeting-diarization-failure-\(UUID().uuidString)", isDirectory: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

        MeetingSessionDiagnostics.recordSystemDiarizationFailure(
            MultilineDiarizationError(),
            directory: folder,
            now: Date(timeIntervalSince1970: 0)
        )
        MeetingSessionDiagnostics.recordSystemDiarizationFailure(
            MultilineDiarizationError(),
            directory: folder,
            now: Date(timeIntervalSince1970: 0)
        )

        let logURL = folder.appendingPathComponent(MeetingSessionDiagnostics.systemDiarizationFailureLogName)
        let contents = try String(contentsOf: logURL, encoding: .utf8)

        #expect(contents.filter { $0 == "\n" }.count == 2)
        #expect(contents.contains("\r") == false)

        let lines = contents.components(separatedBy: "\n").filter { $0.isEmpty == false }
        #expect(lines.count == 2)
        for line in lines {
            #expect(line.hasPrefix("[1970-01-01T00:00:00Z] system diarization failed: first line"))
        }
    }
}

private func writeInventedWAV(channels: [[Int16]], rate: Int, metadata: Bool, to url: URL) throws {
    guard let frameCount = channels.first?.count, !channels.isEmpty else { return }
    let channelCount = channels.count
    var payload = Data()
    payload.reserveCapacity(frameCount * channelCount * 2)
    for frame in 0..<frameCount {
        for channel in channels {
            var value = channel[frame].littleEndian
            withUnsafeBytes(of: &value) { payload.append(contentsOf: $0) }
        }
    }
    let listPayload = Data("INFO".utf8)
    let listChunk = metadata ? 8 + listPayload.count : 0
    let dataSize = UInt32(payload.count)
    let riffSize = UInt32(4 + 8 + 16 + listChunk + 8 + payload.count)
    var data = Data()
    data.append(contentsOf: "RIFF".utf8)
    withUnsafeBytes(of: riffSize.littleEndian) { data.append(contentsOf: $0) }
    data.append(contentsOf: "WAVE".utf8)
    data.append(contentsOf: "fmt ".utf8)
    withUnsafeBytes(of: UInt32(16).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt16(1).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt16(channelCount).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt32(rate).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt32(rate * channelCount * 2).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt16(channelCount * 2).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt16(16).littleEndian) { data.append(contentsOf: $0) }
    if metadata {
        data.append(contentsOf: "LIST".utf8)
        withUnsafeBytes(of: UInt32(listPayload.count).littleEndian) { data.append(contentsOf: $0) }
        data.append(listPayload)
    }
    data.append(contentsOf: "data".utf8)
    withUnsafeBytes(of: dataSize.littleEndian) { data.append(contentsOf: $0) }
    data.append(payload)
    try data.write(to: url)
}

private func writeSparseWAV(frames: Int, to url: URL) throws {
    let dataSize = frames * 2
    var data = Data()
    data.append(contentsOf: "RIFF".utf8)
    withUnsafeBytes(of: UInt32(36 + dataSize).littleEndian) { data.append(contentsOf: $0) }
    data.append(contentsOf: "WAVE".utf8)
    data.append(contentsOf: "fmt ".utf8)
    withUnsafeBytes(of: UInt32(16).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt16(1).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt16(1).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt32(16_000).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt32(32_000).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt16(2).littleEndian) { data.append(contentsOf: $0) }
    withUnsafeBytes(of: UInt16(16).littleEndian) { data.append(contentsOf: $0) }
    data.append(contentsOf: "data".utf8)
    withUnsafeBytes(of: UInt32(dataSize).littleEndian) { data.append(contentsOf: $0) }
    try data.write(to: url)
    let handle = try FileHandle(forWritingTo: url)
    try handle.truncate(atOffset: UInt64(data.count + dataSize))
    try handle.close()
}

private func referenceEnvelope(_ samples: [Int16], frameSize: Int) -> [Double] {
    guard frameSize > 0 else { return [] }
    var envelope: [Double] = []
    var index = 0
    while index + frameSize <= samples.count {
        var sumSquares = 0.0
        for sample in samples[index..<(index + frameSize)] {
            let value = Double(sample) / 32768.0
            sumSquares += value * value
        }
        envelope.append(sqrt(sumSquares / Double(frameSize)))
        index += frameSize
    }
    return envelope
}

private func processFootprint() -> Int {
    var info = task_vm_info_data_t()
    var count = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
    let result = withUnsafeMutablePointer(to: &info) {
        $0.withMemoryRebound(to: integer_t.self, capacity: Int(count)) {
            task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &count)
        }
    }
    return result == KERN_SUCCESS ? Int(info.phys_footprint) : 0
}

private final class FootprintProbe: @unchecked Sendable {
    private let lock = NSLock()
    private var stopped = false
    private var peak = 0

    func sample() {
        let value = processFootprint()
        lock.lock()
        peak = max(peak, value)
        lock.unlock()
    }

    func stop() -> Int {
        lock.lock()
        stopped = true
        let result = peak
        lock.unlock()
        return result
    }

    func isStopped() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return stopped
    }
}

private func peakFootprintDelta(_ work: () throws -> Void) rethrows -> Int {
    let baseline = processFootprint()
    let probe = FootprintProbe()
    let thread = Thread {
        while !probe.isStopped() {
            probe.sample()
            usleep(500)
        }
    }
    thread.start()
    try work()
    usleep(1_000)
    return max(0, probe.stop() - baseline)
}
