// ───────────────────────────────────────────────────────────────
// MODULE: Models Compare Clip
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AVFoundation
import Foundation

// MARK: - 1. MINUTES
/// The minutes of one recording that hold speech, found with the silence
/// scan of the meeting path. A minute is a sixty second stretch from the
/// start of the recording. A stretch counts when speech fills at least one
/// second of it, so a stray click never makes a silent minute playable.
enum ModelsCompareMinutes {
    static let minuteSeconds: Double = 60
    /// The least speech that makes a minute worth comparing.
    static let leastSpeechSeconds: Double = 1

    /// The start of every minute that holds speech, in recording order. An
    /// empty result means no minute holds speech.
    static func starts(duration: TimeInterval, gaps: [MeetingSilenceGap]) -> [TimeInterval] {
        guard duration > 0 else { return [] }
        var result: [TimeInterval] = []
        var start = 0.0
        while start < duration {
            let end = min(start + minuteSeconds, duration)
            if speechSeconds(in: start..<end, gaps: gaps) >= leastSpeechSeconds {
                result.append(start)
            }
            start += minuteSeconds
        }
        return result
    }

    /// The next minute with speech after one start. The last wraps to the
    /// first, so Other minute keeps cycling through the recording.
    static func next(after start: TimeInterval, in starts: [TimeInterval]) -> TimeInterval? {
        guard !starts.isEmpty else { return nil }
        guard let index = starts.firstIndex(where: { $0 >= start }) else { return starts[0] }
        return starts[(index + 1) % starts.count]
    }

    /// The speech inside one stretch: its length without the quiet gaps.
    static func speechSeconds(in stretch: Range<TimeInterval>, gaps: [MeetingSilenceGap]) -> Double {
        var quiet = 0.0
        for gap in gaps {
            let overlap = min(gap.end, stretch.upperBound) - max(gap.start, stretch.lowerBound)
            if overlap > 0 { quiet += overlap }
        }
        return max(0, (stretch.upperBound - stretch.lowerBound) - quiet)
    }

    /// The words under the meeting title: the real start and length of the
    /// minute. A full minute reads as one minute. A shorter tail of the
    /// recording names its seconds.
    static func label(start: TimeInterval, clipSeconds: TimeInterval) -> String {
        let length = clipSeconds >= minuteSeconds - 0.5
            ? "One minute"
            : "\(Int(clipSeconds.rounded())) seconds"
        return "\(length) from \(clock(start))"
    }

    /// A position of the recording as minutes and seconds.
    static func clock(_ seconds: TimeInterval) -> String {
        let total = max(0, Int(seconds.rounded()))
        return String(format: "%02d:%02d", total / 60, total % 60)
    }
}

// MARK: - 2. CLIP STORE
/// The temporary minute of one recording that both passes read and the
/// player plays. The clip mixes the channels of the saved capture into one,
/// so neither side of a call is missing. It lives in a folder of its own and
/// goes with the folder when the comparison ends. Clips are written off the
/// main actor, so the lock serializes the writes and the one remembered URL.
final class ModelsCompareClipStore: @unchecked Sendable {
    private let directory: URL
    private let lock = NSLock()
    private var isClosed = false
    private(set) var clipURL: URL?

    init(directory: URL = FileManager.default.temporaryDirectory
        .appendingPathComponent("models-compare-\(UUID().uuidString)", isDirectory: true)) {
        self.directory = directory
    }

    var folderURL: URL { directory }

    /// Writes the minute that starts at one position of one recording.
    /// Reading stays inside the stretch, so a short tail writes a short clip.
    /// Each clip takes a name of its own, so a pass never reads a file that a
    /// newer clip replaced while it was still open.
    func makeClip(source: URL, startSeconds: TimeInterval, seconds: TimeInterval) throws -> URL {
        lock.lock()
        defer { lock.unlock() }
        guard !isClosed else { throw CocoaError(.fileWriteNoPermission) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let file = try AVAudioFile(forReading: source)
        let rate = file.processingFormat.sampleRate
        guard rate > 0, seconds > 0, startSeconds >= 0 else {
            throw CocoaError(.fileReadCorruptFile)
        }
        let startFrame = AVAudioFramePosition(rate * startSeconds)
        guard startFrame < file.length else { throw CocoaError(.fileReadCorruptFile) }
        file.framePosition = startFrame
        let frameCount = AVAudioFrameCount(min(rate * seconds,
                                                Double(file.length - startFrame)))
        guard frameCount > 0 else { throw CocoaError(.fileReadCorruptFile) }
        let mono = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 1)!
        let url = directory.appendingPathComponent("minute-\(UUID().uuidString).wav")
        let writer = try AVAudioFile(forWriting: url, settings: mono.settings)
        let capacity: AVAudioFrameCount = 16_384
        var remaining = frameCount
        while remaining > 0 {
            try Task.checkCancellation()
            let count = min(capacity, remaining)
            guard let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat,
                                                frameCapacity: count) else {
                throw CocoaError(.fileReadTooLarge)
            }
            try file.read(into: buffer, frameCount: count)
            guard buffer.frameLength > 0 else { break }
            try writer.write(from: try monoBuffer(from: buffer, format: mono))
            remaining -= buffer.frameLength
        }
        clipURL = url
        return url
    }

    /// Removes one clip file. A newer clip in the same folder stays, so the
    /// run that stopped removes only the file its passes read.
    func removeClip(_ url: URL) {
        lock.lock()
        defer { lock.unlock() }
        if clipURL == url { clipURL = nil }
        try? FileManager.default.removeItem(at: url)
    }

    /// Removes the clip folder and closes the store, so a clip made for a
    /// page that already closed never writes its folder again. The saved
    /// recording is never touched.
    func cleanup() {
        lock.lock()
        defer { lock.unlock() }
        isClosed = true
        clipURL = nil
        try? FileManager.default.removeItem(at: directory)
    }

    /// Averages the channels of one buffer into the mono form of the clip.
    private func monoBuffer(from buffer: AVAudioPCMBuffer, format: AVAudioFormat) throws -> AVAudioPCMBuffer {
        let channelCount = Int(buffer.format.channelCount)
        guard buffer.frameLength > 0, channelCount > 0,
              let source = buffer.floatChannelData,
              let output = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: buffer.frameLength),
              let destination = output.floatChannelData?[0] else {
            throw CocoaError(.fileReadCorruptFile)
        }
        output.frameLength = buffer.frameLength
        let frames = Int(buffer.frameLength)
        if channelCount == 1 {
            destination.update(from: source[0], count: frames)
        } else {
            for frame in 0..<frames {
                var sum: Float = 0
                for channel in 0..<channelCount { sum += source[channel][frame] }
                destination[frame] = sum / Float(channelCount)
            }
        }
        return output
    }
}
