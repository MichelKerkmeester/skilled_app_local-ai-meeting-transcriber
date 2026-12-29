// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Session Diagnostics
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import FluidAudio
import Foundation
import os

// MARK: - 2. AUDIO SAMPLE STATS SNAPSHOT
struct AudioSampleStatsSnapshot: Codable {
    let sampleCount: Int
    let zeroSampleCount: Int
    let rms: Double
    let peak: Double
}

// MARK: - 3. AUDIO SAMPLE STATS
struct AudioSampleStats: Codable {
    private(set) var sampleCount = 0
    private(set) var zeroSampleCount = 0
    private(set) var sumSquares: Double = 0
    private(set) var peak: Double = 0

    mutating func addInt16(_ samples: [Int16]) {
        for sample in samples {
            addInt16Sample(sample)
        }
    }

    mutating func addInt16Sample(_ sample: Int16) {
        let value = Double(sample) / 32768.0
        addNormalizedSample(value)
    }

    mutating func addFloats(_ samples: [Float]) {
        for sample in samples {
            addNormalizedSample(Double(sample))
        }
    }

    private mutating func addNormalizedSample(_ sample: Double) {
        sampleCount += 1
        if sample == 0 {
            zeroSampleCount += 1
        }
        sumSquares += sample * sample
        peak = max(peak, abs(sample))
    }

    func snapshot() -> AudioSampleStatsSnapshot {
        AudioSampleStatsSnapshot(
            sampleCount: sampleCount,
            zeroSampleCount: zeroSampleCount,
            rms: sampleCount > 0 ? sqrt(sumSquares / Double(sampleCount)) : 0,
            peak: peak
        )
    }
}

// MARK: - 4. SYSTEM AUDIO CAPTURE DIAGNOSTICS SNAPSHOT
struct SystemAudioCaptureDiagnosticsSnapshot: Codable {
    let backend: String
    let callbackCount: Int
    let bufferCount: Int
    let emptyBufferCount: Int
    let unsupportedFormatCount: Int
    let inputByteCount: Int
    let bytesWritten: Int
    let sourceSampleRate: Double
    let sourceChannels: UInt32
    let preConversion: AudioSampleStatsSnapshot
    let postConversion: AudioSampleStatsSnapshot
}

// MARK: - 5. SYSTEM AUDIO DIAGNOSTICS PROVIDING
protocol SystemAudioDiagnosticsProviding {
    var diagnosticsSnapshot: SystemAudioCaptureDiagnosticsSnapshot { get }
}

// MARK: - 6. MEETING AEC DIAGNOSTICS SNAPSHOT
struct MeetingAecDiagnosticsSnapshot: Codable {
    let ready: Bool
    /// Active AEC backend name (`localvqe`, `dtln`, or nil when unloaded).
    let processor: String?
    /// Model hop/frame size in samples (LocalVQE=256, DTLN=512, 0=unloaded).
    let frameSize: Int
    let processedFrames: Int
    let fullReferenceFrames: Int
    let partialReferenceFrames: Int
    let missingReferenceFrames: Int
    let systemSamplesReceived: Int
    let micSamplesReceived: Int
    let bufferedSystemSamples: Int
    let bufferedMicSamples: Int
    let currentDelayMs: Int
    let delayHistory: [MeetingAecDelayObservation]
    let delaySkipHistory: [MeetingAecDelaySkip]
}

// MARK: - 7. MEETING AEC DIAGNOSTICS SNAPSHOT EXTENSION
extension MeetingAecDiagnosticsSnapshot {
    private enum CodingKeys: String, CodingKey {
        case ready
        case processor
        case frameSize
        case processedFrames
        case fullReferenceFrames
        case partialReferenceFrames
        case missingReferenceFrames
        case systemSamplesReceived
        case micSamplesReceived
        case bufferedSystemSamples
        case bufferedMicSamples
        case currentDelayMs
        case delayHistory
        case delaySkipHistory
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        ready = try container.decode(Bool.self, forKey: .ready)
        processor = try container.decodeIfPresent(String.self, forKey: .processor)
        frameSize = try container.decodeIfPresent(Int.self, forKey: .frameSize) ?? 0
        processedFrames = try container.decode(Int.self, forKey: .processedFrames)
        fullReferenceFrames = try container.decode(Int.self, forKey: .fullReferenceFrames)
        partialReferenceFrames = try container.decode(Int.self, forKey: .partialReferenceFrames)
        missingReferenceFrames = try container.decode(Int.self, forKey: .missingReferenceFrames)
        systemSamplesReceived = try container.decode(Int.self, forKey: .systemSamplesReceived)
        micSamplesReceived = try container.decode(Int.self, forKey: .micSamplesReceived)
        bufferedSystemSamples = try container.decode(Int.self, forKey: .bufferedSystemSamples)
        bufferedMicSamples = try container.decode(Int.self, forKey: .bufferedMicSamples)
        currentDelayMs = try container.decode(Int.self, forKey: .currentDelayMs)
        delayHistory = try container.decode([MeetingAecDelayObservation].self, forKey: .delayHistory)
        delaySkipHistory = try container.decode([MeetingAecDelaySkip].self, forKey: .delaySkipHistory)
    }
}

// MARK: - 8. MEETING AEC DELAY OBSERVATION
struct MeetingAecDelayObservation: Codable {
    let delayMs: Int
    let appliedDelayMs: Int
    let score: Double
    let confidence: Double
    let comparedFrames: Int
    let decision: String
    let candidateScores: [MeetingAecDelayCandidateScore]
}

// MARK: - 9. MEETING AEC DELAY CANDIDATE SCORE
struct MeetingAecDelayCandidateScore: Codable {
    let delayMs: Int
    let score: Double
    let comparedFrames: Int
}

// MARK: - 10. MEETING AEC DELAY SKIP
struct MeetingAecDelaySkip: Codable {
    let reason: String
    let micSamplesReceived: Int
    let systemSamplesReceived: Int
    let micHistoryStartSample: Int
    let systemHistoryStartSample: Int
    let comparableEndSample: Int?
    let validCandidateCount: Int
    let missingCandidateCount: Int
    let lowActiveCandidateCount: Int
    let systemWindowSamples: Int
    let systemPeak: Double?
}

// MARK: - 11. MEETING SESSION DIAGNOSTICS
final class MeetingSessionDiagnostics {
    struct ChunkStats: Codable {
        let successful: Int
        let empty: Int
        let failed: Int
    }

    struct Summary: Codable {
        let meetingTitle: String
        let startedAt: String
        let endedAt: String
        let durationSeconds: Double
        let systemCapture: SystemAudioCaptureDiagnosticsSnapshot?
        let micRecorder: MeetingMicRecorderDiagnosticsSnapshot?
        let micHealth: MeetingMicHealthSnapshot?
        let aec: MeetingAecDiagnosticsSnapshot
        let micChunks: ChunkStats
        let systemChunks: ChunkStats
        let diarizationSegments: Int
        let diarizationSpeakers: Int
        /// nil when in-room speaker identification is off.
        let micDiarization: MicDiarizationStats?
        let micDiarizationDefaultApplied: Bool?
        let protectedSystemSegments: Int
        let rawMic: AudioSampleStatsSnapshot?
        let cleanedMicAec: AudioSampleStatsSnapshot?
        let systemAudio: AudioSampleStatsSnapshot?
        let aecDelayEstimate: AecDelayEstimate?
        let bleedFilter: BleedFilterStats?
    }

    struct BleedFilterStats: Codable {
        let droppedSentences: Int
        let droppedWords: Int
        let droppedCharacters: Int
    }

    /// Tells "the diarizer found one voice" apart from "the track never diarized".
    struct MicDiarizationStats: Codable {
        let segments: Int
        let speakers: Int
        /// Speakers that passed the significance filter; < 2 keeps the mic as "You".
        let localSpeakers: Int
        let error: String?

        init(rawSegments: [TimedSpeakerSegment]?, error: Error?) {
            segments = rawSegments?.count ?? 0
            speakers = Set((rawSegments ?? []).map(\.speakerId)).count
            localSpeakers = SpeakerAttribution.significantSpeakerIDs(in: rawSegments ?? []).count
            self.error = error.map { String(describing: $0) }
        }
    }

    struct AecDelayEstimate: Codable {
        let bestDelayMs: Int?
        let confidence: Double
        let scores: [DelayScore]
    }

    struct DelayScore: Codable {
        let delayMs: Int
        let score: Double
        let comparedFrames: Int
    }

    private let outputDirectory: URL?
    private let cleanedMicURL: URL?
    private let cleanedMicFile: WavRecordingFile?
    private let lock = OSAllocatedUnfairLock(initialState: CleanedMicState())
    private let enabled: Bool
    private static let maxDiagnosticRuns = 10
    private static let maxDiagnosticBytes = 2 * 1_024 * 1_024 * 1_024

    private struct CleanedMicState {
        var stats = AudioSampleStats()
        var isClosed = false
    }

    static var isEnabled: Bool {
        FileManager.default.fileExists(atPath: enabledFlagURL.path)
    }

    private static var enabledFlagURL: URL {
        AppIdentity.supportDirectoryURL.appendingPathComponent("MeetingDiagnostics.enabled")
    }

    init(title: String, startedAt: Date) {
        enabled = Self.isEnabled
        guard enabled else {
            outputDirectory = nil
            cleanedMicURL = nil
            cleanedMicFile = nil
            return
        }

        let timestamp = Self.fileTimestamp.string(from: startedAt)
        let safeTitle = Self.safePathComponent(title)
        let diagnosticsRoot = AppIdentity.supportDirectoryURL
            .appendingPathComponent("MeetingDiagnostics", isDirectory: true)
        let runDirectory = diagnosticsRoot
            .appendingPathComponent("\(timestamp)-\(safeTitle)-\(UUID().uuidString.prefix(8))", isDirectory: true)

        do {
            try FileManager.default.createDirectory(at: runDirectory, withIntermediateDirectories: true)
            Self.pruneOldRuns(in: diagnosticsRoot, preserving: runDirectory)
            let cleanedURL = runDirectory.appendingPathComponent("cleaned-mic-aec.wav")
            let file = try WavRecordingFile(url: cleanedURL)
            outputDirectory = runDirectory
            cleanedMicURL = cleanedURL
            cleanedMicFile = file
            fputs("[meeting-diagnostics] enabled: \(runDirectory.path)\n", stderr)
        } catch {
            outputDirectory = nil
            cleanedMicURL = nil
            cleanedMicFile = nil
            fputs("[meeting-diagnostics] failed to create diagnostics directory: \(error)\n", stderr)
        }
    }

    func appendCleanedMicSamples(_ samples: [Int16]) {
        guard enabled, !samples.isEmpty else { return }
        let data = samples.withUnsafeBufferPointer { Data(buffer: $0) }
        lock.withLock { state in
            guard !state.isClosed else { return }
            cleanedMicFile?.append(data)
            state.stats.addInt16(samples)
        }
    }

    func writeFinalReport(
        title: String,
        startedAt: Date,
        endedAt: Date,
        rawTranscript: String,
        rawMicURL: URL?,
        systemAudioURL: URL?,
        systemCapture: SystemAudioCaptureDiagnosticsSnapshot?,
        micRecorder: MeetingMicRecorderDiagnosticsSnapshot?,
        micHealth: MeetingMicHealthSnapshot?,
        aec: MeetingAecDiagnosticsSnapshot,
        micChunks: MeetingTranscriptChunkHealthSnapshot,
        systemChunks: MeetingTranscriptChunkHealthSnapshot,
        diarizationSegments: [TimedSpeakerSegment]?,
        micDiarization: MicDiarizationStats? = nil,
        micDiarizationDefaultApplied: Bool = false,
        bleedFilter: BleedFilterStats? = nil,
        protectedSystemSegmentCount: Int
    ) {
        guard enabled, let outputDirectory else { return }

        let cleanedMicStats = finalizeCleanedMic()
        let rawMicDiagnosticsURL = outputDirectory.appendingPathComponent("raw-mic-full-session.wav")
        let systemDiagnosticsURL = outputDirectory.appendingPathComponent("system-audio.wav")
        let rawMicStats = copyAudioFileAndMeasure(from: rawMicURL, to: rawMicDiagnosticsURL)
        let systemStats = copyAudioFileAndMeasure(from: systemAudioURL, to: systemDiagnosticsURL)
        let delayEstimate = Self.estimateAecDelay(
            rawMicURL: rawMicDiagnosticsURL,
            systemAudioURL: systemDiagnosticsURL
        )

        writeText(rawTranscript, to: outputDirectory.appendingPathComponent("raw-transcript.txt"))

        let speakerCount = Set((diarizationSegments ?? []).map(\.speakerId)).count
        let summary = Summary(
            meetingTitle: title,
            startedAt: Self.iso8601.string(from: startedAt),
            endedAt: Self.iso8601.string(from: endedAt),
            durationSeconds: max(endedAt.timeIntervalSince(startedAt), 0),
            systemCapture: systemCapture,
            micRecorder: micRecorder,
            micHealth: micHealth,
            aec: aec,
            micChunks: ChunkStats(
                successful: micChunks.successfulChunkCount,
                empty: micChunks.emptyChunkCount,
                failed: micChunks.failedChunkCount
            ),
            systemChunks: ChunkStats(
                successful: systemChunks.successfulChunkCount,
                empty: systemChunks.emptyChunkCount,
                failed: systemChunks.failedChunkCount
            ),
            diarizationSegments: diarizationSegments?.count ?? 0,
            diarizationSpeakers: speakerCount,
            micDiarization: micDiarization,
            micDiarizationDefaultApplied: micDiarizationDefaultApplied,
            protectedSystemSegments: protectedSystemSegmentCount,
            rawMic: rawMicStats,
            cleanedMicAec: cleanedMicStats,
            systemAudio: systemStats,
            aecDelayEstimate: delayEstimate,
            bleedFilter: bleedFilter
        )

        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(summary)
            try data.write(
                to: outputDirectory.appendingPathComponent("diagnostics.json"),
                options: Data.WritingOptions.atomic
            )
        } catch {
            fputs("[meeting-diagnostics] failed to write diagnostics.json: \(error)\n", stderr)
        }
    }

    private func finalizeCleanedMic() -> AudioSampleStatsSnapshot? {
        guard let cleanedMicFile else { return nil }
        let finalState = lock.withLock { state -> CleanedMicState in
            state.isClosed = true
            return state
        }
        _ = cleanedMicFile.finish()
        return finalState.stats.snapshot()
    }

    private func copyAudioFileAndMeasure(from sourceURL: URL?, to destinationURL: URL) -> AudioSampleStatsSnapshot? {
        guard let sourceURL, FileManager.default.fileExists(atPath: sourceURL.path) else { return nil }
        do {
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
            return Self.measureInt16Wav(at: destinationURL)
        } catch {
            fputs("[meeting-diagnostics] failed to copy \(sourceURL.path): \(error)\n", stderr)
            return nil
        }
    }

    private func writeText(_ text: String, to url: URL) {
        do {
            try text.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            fputs("[meeting-diagnostics] failed to write \(url.lastPathComponent): \(error)\n", stderr)
        }
    }

    private static func pruneOldRuns(in diagnosticsRoot: URL, preserving preservedRun: URL) {
        let fileManager = FileManager.default
        guard let contents = try? fileManager.contentsOfDirectory(
            at: diagnosticsRoot,
            includingPropertiesForKeys: [.isDirectoryKey, .contentModificationDateKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else { return }

        var runs = contents.compactMap { url -> DiagnosticRun? in
            guard url.standardizedFileURL != preservedRun.standardizedFileURL else { return nil }
            let values = try? url.resourceValues(forKeys: [.isDirectoryKey, .contentModificationDateKey])
            guard values?.isDirectory == true else { return nil }
            return DiagnosticRun(
                url: url,
                modifiedAt: values?.contentModificationDate ?? .distantPast,
                byteSize: directoryByteSize(url)
            )
        }
        runs.sort { $0.modifiedAt > $1.modifiedAt }

        var retainedCount = 1
        var retainedBytes = directoryByteSize(preservedRun)
        for run in runs {
            let shouldKeep = retainedCount < maxDiagnosticRuns
                && retainedBytes + run.byteSize <= maxDiagnosticBytes
            if shouldKeep {
                retainedCount += 1
                retainedBytes += run.byteSize
            } else {
                try? fileManager.removeItem(at: run.url)
            }
        }
    }

    private struct DiagnosticRun {
        let url: URL
        let modifiedAt: Date
        let byteSize: Int
    }

    private static func directoryByteSize(_ url: URL) -> Int {
        let fileManager = FileManager.default
        guard let enumerator = fileManager.enumerator(
            at: url,
            includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey],
            options: [.skipsHiddenFiles]
        ) else { return 0 }

        var total = 0
        for case let fileURL as URL in enumerator {
            let values = try? fileURL.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
            guard values?.isRegularFile == true else { continue }
            total += values?.fileSize ?? 0
        }
        return total
    }

    static func measureInt16Wav(at url: URL) -> AudioSampleStatsSnapshot? {
        guard let reader = WavInt16MonoReader(url: url) else { return nil }
        var stats = AudioSampleStats()
        while let samples = reader.nextMonoSamples() {
            stats.addInt16(samples)
        }
        return stats.snapshot()
    }

    static func estimateAecDelay(
        rawMicURL: URL,
        systemAudioURL: URL,
        candidateDelaysMs: [Int] = MeetingAecDelayEstimator.defaultCandidateDelaysMs
    ) -> AecDelayEstimate? {
        guard let micReader = WavInt16MonoReader(url: rawMicURL),
              let systemReader = WavInt16MonoReader(url: systemAudioURL),
              micReader.sampleRate == 16_000,
              systemReader.sampleRate == 16_000,
              micReader.frameCount > 0,
              systemReader.frameCount > 0
        else { return nil }

        // 20ms at 16kHz
        let frameSize = 320
        let micFrameCount = micReader.frameCount / frameSize
        let systemFrameCount = systemReader.frameCount / frameSize
        guard micFrameCount > 0, systemFrameCount > 0 else { return nil }
        let micEnvelope = WavEnvelopeReader(reader: micReader, frameSize: frameSize)
        let systemEnvelope = WavEnvelopeReader(reader: systemReader, frameSize: frameSize)
        let delayFrames = candidateDelaysMs.map { max(0, Int(round(Double($0) / 20.0))) }
        let maxDelayFrames = delayFrames.max() ?? 0
        let ringCapacity = maxDelayFrames + 1
        var micRing = [Double](repeating: 0, count: ringCapacity)
        var loadedMicFrames = 0
        let count = candidateDelaysMs.count
        var dots = [Double](repeating: 0, count: count)
        var micNorms = [Double](repeating: 0, count: count)
        var systemNorms = [Double](repeating: 0, count: count)
        var comparedFrames = [Int](repeating: 0, count: count)

        for systemIndex in 0..<systemFrameCount {
            let lookahead = min(micFrameCount - 1, systemIndex + maxDelayFrames)
            while loadedMicFrames <= lookahead {
                guard let value = micEnvelope.nextEnvelope() else { break }
                micRing[loadedMicFrames % ringCapacity] = value
                loadedMicFrames += 1
            }
            guard let systemValue = systemEnvelope.nextEnvelope() else { break }
            for index in 0..<count {
                let micIndex = systemIndex + delayFrames[index]
                guard micIndex < micFrameCount else { continue }
                let micValue = micRing[micIndex % ringCapacity]
                dots[index] += micValue * systemValue
                micNorms[index] += micValue * micValue
                systemNorms[index] += systemValue * systemValue
                comparedFrames[index] += 1
            }
        }

        let scores = candidateDelaysMs.enumerated().map { index, delayMs in
            let score: Double
            if micNorms[index] > 0, systemNorms[index] > 0 {
                score = dots[index] / sqrt(micNorms[index] * systemNorms[index])
            } else {
                score = 0
            }
            return DelayScore(delayMs: delayMs, score: score, comparedFrames: comparedFrames[index])
        }

        let best = scores.max { lhs, rhs in
            if lhs.score == rhs.score {
                return lhs.comparedFrames < rhs.comparedFrames
            }
            return lhs.score < rhs.score
        }
        let runnerUpScore = scores
            .filter { $0.delayMs != best?.delayMs }
            .map(\.score)
            .max() ?? 0

        return AecDelayEstimate(
            bestDelayMs: (best?.comparedFrames ?? 0) > 0 ? best?.delayMs : nil,
            confidence: max(0, (best?.score ?? 0) - runnerUpScore),
            scores: scores
        )
    }

    private struct WavInt16MonoLayout {
        let sampleRate: Int
        let channelCount: Int
        let dataOffset: UInt64
        let frameCount: Int
    }

    private final class WavInt16MonoReader {
        private let handle: FileHandle
        private let layout: WavInt16MonoLayout
        private let bytesPerFrame: Int
        private var remainingFrames: Int
        private static let blockFrames = 4_096

        init?(url: URL) {
            guard let handle = try? FileHandle(forReadingFrom: url),
                  let layout = Self.layout(of: handle) else { return nil }
            self.handle = handle
            self.layout = layout
            self.bytesPerFrame = layout.channelCount * 2
            self.remainingFrames = layout.frameCount
            do { try handle.seek(toOffset: layout.dataOffset) } catch {
                try? handle.close()
                return nil
            }
        }

        deinit { try? handle.close() }

        var sampleRate: Int { layout.sampleRate }
        var frameCount: Int { layout.frameCount }

        private static func read(_ handle: FileHandle, at offset: UInt64, count: Int) -> Data? {
            do {
                try handle.seek(toOffset: offset)
                return try handle.read(upToCount: count)
            } catch { return nil }
        }

        private static func layout(of handle: FileHandle) -> WavInt16MonoLayout? {
            guard let endOffset = try? handle.seekToEnd(), endOffset >= 12,
                  endOffset <= UInt64(Int.max) else { return nil }
            let fileSize = Int(endOffset)
            guard let header = read(handle, at: 0, count: 12), header.count == 12,
                  String(bytes: header[0..<4], encoding: .ascii) == "RIFF",
                  String(bytes: header[8..<12], encoding: .ascii) == "WAVE"
            else { return nil }

            var sampleRate: Int?
            var channels: Int?
            var bitsPerSample: Int?
            var audioFormat: Int?
            var dataRange: Range<Int>?
            var offset = 12

            while offset + 8 <= fileSize {
                guard let chunkHeader = read(handle, at: UInt64(offset), count: 8),
                      chunkHeader.count == 8,
                      let chunkID = String(bytes: chunkHeader[0..<4], encoding: .ascii),
                      let chunkSize = readUInt32LE(chunkHeader, at: 4)
                else { return nil }

                let payloadStart = offset + 8
                let payloadEnd = payloadStart + Int(chunkSize)
                guard payloadEnd <= fileSize else { return nil }

                if chunkID == "fmt " {
                    guard Int(chunkSize) >= 16,
                          let payload = read(handle, at: UInt64(payloadStart), count: 16),
                          payload.count == 16,
                          let parsedFormat = readUInt16LE(payload, at: 0),
                          let parsedChannels = readUInt16LE(payload, at: 2),
                          let parsedSampleRate = readUInt32LE(payload, at: 4),
                          let parsedBits = readUInt16LE(payload, at: 14)
                    else { return nil }
                    audioFormat = Int(parsedFormat)
                    channels = Int(parsedChannels)
                    sampleRate = Int(parsedSampleRate)
                    bitsPerSample = Int(parsedBits)
                } else if chunkID == "data" {
                    dataRange = payloadStart..<payloadEnd
                }
                offset = payloadEnd + (Int(chunkSize) % 2)
            }

            guard audioFormat == 1,
                  bitsPerSample == 16,
                  let sampleRate,
                  let channelCount = channels,
                  channelCount > 0,
                  let dataRange
            else { return nil }
            let byteCount = dataRange.count - (dataRange.count % 2)
            let frameCount = (byteCount / 2) / channelCount
            return WavInt16MonoLayout(sampleRate: sampleRate, channelCount: channelCount,
                                      dataOffset: UInt64(dataRange.lowerBound), frameCount: frameCount)
        }

        func nextMonoSamples(maxFrames: Int = WavInt16MonoReader.blockFrames) -> [Int16]? {
            guard remainingFrames > 0, maxFrames > 0 else { return nil }
            let frames = min(maxFrames, remainingFrames)
            let expectedBytes = frames * bytesPerFrame
            return autoreleasepool {
                var data = Data()
                while data.count < expectedBytes {
                    guard let chunk = try? handle.read(upToCount: expectedBytes - data.count),
                          !chunk.isEmpty else { break }
                    data.append(chunk)
                }
                let readFrames = data.count / bytesPerFrame
                guard readFrames > 0 else { return nil }
                remainingFrames -= readFrames
                var result = [Int16]()
                result.reserveCapacity(readFrames)
                let channelCount = layout.channelCount
                data.withUnsafeBytes { raw in
                    for frame in 0..<readFrames {
                        if channelCount == 1 {
                            let offset = frame * 2
                            let bits = UInt16(raw[offset]) | (UInt16(raw[offset + 1]) << 8)
                            result.append(Int16(bitPattern: bits))
                        } else {
                            var sum = 0
                            for channel in 0..<channelCount {
                                let offset = (frame * channelCount + channel) * 2
                                let bits = UInt16(raw[offset]) | (UInt16(raw[offset + 1]) << 8)
                                sum += Int(Int16(bitPattern: bits))
                            }
                            result.append(Int16(clamping: sum / channelCount))
                        }
                    }
                }
                return result
            }
        }
    }

    private final class WavEnvelopeReader {
        private let reader: WavInt16MonoReader
        private let frameSize: Int
        private var frame: [Int16]
        private var filled = 0
        private var block: [Int16] = []
        private var blockIndex = 0

        init(reader: WavInt16MonoReader, frameSize: Int) {
            self.reader = reader
            self.frameSize = frameSize
            self.frame = [Int16](repeating: 0, count: frameSize)
        }

        func nextEnvelope() -> Double? {
            while filled < frameSize {
                if blockIndex >= block.count {
                    guard let next = reader.nextMonoSamples() else { return nil }
                    block = next
                    blockIndex = 0
                    if next.isEmpty { return nil }
                    continue
                }
                let take = min(frameSize - filled, block.count - blockIndex)
                for index in 0..<take {
                    frame[filled + index] = block[blockIndex + index]
                }
                filled += take
                blockIndex += take
            }
            var sumSquares = 0.0
            for sample in frame {
                let value = Double(sample) / 32768.0
                sumSquares += value * value
            }
            filled = 0
            return sqrt(sumSquares / Double(frameSize))
        }
    }

    private static func readUInt16LE(_ data: Data, at offset: Int) -> UInt16? {
        guard offset + 2 <= data.count else { return nil }
        return UInt16(data[data.startIndex + offset]) | (UInt16(data[data.startIndex + offset + 1]) << 8)
    }

    private static func readUInt32LE(_ data: Data, at offset: Int) -> UInt32? {
        guard offset + 4 <= data.count else { return nil }
        let base = data.startIndex + offset
        return UInt32(data[base])
            | (UInt32(data[base + 1]) << 8)
            | (UInt32(data[base + 2]) << 16)
            | (UInt32(data[base + 3]) << 24)
    }

    private static func envelopeCosineSimilarity(
        micEnvelope: [Double],
        systemEnvelope: [Double],
        delayFrames: Int
    ) -> (score: Double, comparedFrames: Int) {
        guard delayFrames < micEnvelope.count else { return (0, 0) }

        let comparedFrames = min(systemEnvelope.count, micEnvelope.count - delayFrames)
        guard comparedFrames > 0 else { return (0, 0) }

        var dot = 0.0
        var micNorm = 0.0
        var systemNorm = 0.0
        for index in 0..<comparedFrames {
            let mic = micEnvelope[index + delayFrames]
            let system = systemEnvelope[index]
            dot += mic * system
            micNorm += mic * mic
            systemNorm += system * system
        }

        guard micNorm > 0, systemNorm > 0 else { return (0, comparedFrames) }
        return (dot / sqrt(micNorm * systemNorm), comparedFrames)
    }

    private static let iso8601: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static let fileTimestamp: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter
    }()

    private static func safePathComponent(_ input: String) -> String {
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "-_ "))
        let scalars = input.unicodeScalars.map { scalar -> Character in
            allowed.contains(scalar) ? Character(scalar) : "-"
        }
        let collapsed = String(scalars).trimmingCharacters(in: .whitespacesAndNewlines)
        let prefix = collapsed.isEmpty ? "Meeting" : String(collapsed.prefix(48))
        return prefix.replacingOccurrences(of: " ", with: "-")
    }
}
