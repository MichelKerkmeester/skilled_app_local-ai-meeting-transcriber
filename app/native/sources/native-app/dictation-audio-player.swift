// ───────────────────────────────────────────────────────────────
// MODULE: Dictation Audio Player
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AVFoundation
import Foundation

/// The outcome of asking the player for kept dictation sound.
enum DictationAudioPlayback: Equatable {
    case ready
    /// The file is gone, so the sound is no longer kept.
    case missing
    case unreadable
}

/// Plays one kept dictation sound at a time for the Dictations page. The file opens off the
/// main actor, and stopping is the only way the player is left.
@MainActor
@Observable
final class DictationAudioPlayer {
    private(set) var playingID: Int64?
    @ObservationIgnored private var player: AVAudioPlayer?
    @ObservationIgnored private var stopTask: Task<Void, Never>?
    @ObservationIgnored private var request = 0

    /// Plays the sound of one dictation, or stops it when it is already playing.
    @discardableResult
    func toggle(dictationID: Int64, url: URL?, durationSeconds: Double) async -> DictationAudioPlayback {
        if playingID == dictationID {
            stop()
            return .ready
        }
        stop()
        guard let url, FileManager.default.fileExists(atPath: url.path) else { return .missing }
        request += 1
        let own = request
        playingID = dictationID
        let prepared = await Task.detached(priority: .userInitiated) { () -> AVAudioPlayer? in
            guard let player = try? AVAudioPlayer(contentsOf: url) else { return nil }
            player.prepareToPlay()
            return SoundOutput.play(player) ? player : nil
        }.value
        guard own == request, playingID == dictationID else {
            prepared?.stop()
            return .unreadable
        }
        guard let prepared else {
            playingID = nil
            // A file deleted between the draw and the press reads as missing rather than unreadable.
            return FileManager.default.fileExists(atPath: url.path) ? .unreadable : .missing
        }
        player = prepared
        let seconds = max(durationSeconds, prepared.duration)
        stopTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled, let self, self.playingID == dictationID else { return }
            self.stop()
        }
        return .ready
    }

    func stop() {
        request += 1
        stopTask?.cancel()
        stopTask = nil
        player?.stop()
        player = nil
        playingID = nil
    }
}
