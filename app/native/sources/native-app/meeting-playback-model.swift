// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Playback Model
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import AVFoundation
import Combine

/// One recording's transport state, shared so any surface showing that recording drives the
/// same player. The view holds no player of its own, which lets a transcript line seek the
/// player it is displayed beside.
@MainActor
final class MeetingPlaybackModel: ObservableObject {
    /// The speeds offered in the menu, in the order they are offered.
    static let rates: [Float] = [1, 1.25, 1.5, 2]

    @Published private(set) var isPlaying = false
    @Published private(set) var currentTime: TimeInterval = 0
    @Published private(set) var duration: TimeInterval = 0
    @Published private(set) var rate: Float = 1
    @Published private(set) var isLoaded = false
    /// The path of the loaded file, so a second player for the same recording can keep the
    /// place instead of loading it again.
    @Published private(set) var loadedPath: String?
    /// The stretches playback passes over while it sounds: quiet runs the listener asked to
    /// skip, and the turns of every speaker but the chosen one. The transcript page sets them
    /// and clears them when its speaker choice ends.
    var skipSpans: [MeetingPlaybackSpan] = []

    private let preferences: MeetingPlaybackPreferences

    private var player: AVAudioPlayer?
    /// Lives as long as the loaded file, also while no view shows the player.
    private var hold: MeetingAudioHold?
    private(set) var tickCallCount = 0

    /// The speed starts at the remembered speed, because a listener who picked one speed
    /// expects it in force for the next recording too.
    init(preferences: MeetingPlaybackPreferences = MeetingPlaybackPreferences()) {
        self.preferences = preferences
        rate = preferences.rate
    }

    /// Clamps a jump so neither end of the recording can be overshot. A recording of unknown
    /// length has no reachable position yet, so every jump lands at its start.
    static func skipTarget(current: TimeInterval, delta: TimeInterval, duration: TimeInterval) -> TimeInterval {
        min(max(current + delta, 0), max(duration, 0))
    }

    /// Where playback lands from a place inside a span to pass over: the end of that span,
    /// and the end of any span that starts there, so two spans that touch pass in one jump
    /// and playback never rests inside the second one. A place at the end or outside every
    /// span stays, and a place just before a span plays into it first.
    nonisolated static func skipJump(current: TimeInterval, spans: [MeetingPlaybackSpan]) -> TimeInterval? {
        var landing = current
        var jumped = false
        while let span = spans.first(where: { $0.contains(landing) }) {
            landing = span.end
            jumped = true
        }
        return jumped ? landing : nil
    }

    /// Sets the spans playback passes over and applies them at once while sound runs, so a
    /// speaker chosen mid-playback takes over from that place instead of after the next
    /// clock sample. A jump that lands at the end of the recording stops there.
    func setSkipSpans(_ spans: [MeetingPlaybackSpan]) {
        skipSpans = spans
        guard isPlaying, let player, jumpPastSpans(in: player) else { return }
        currentTime = player.currentTime
    }

    /// Moves the player past the span it stands in and reports whether it moved. A jump
    /// that lands at the end of the recording stops there, so playback never starts again
    /// from the beginning on its own and never rests playing at the end.
    private func jumpPastSpans(in player: AVAudioPlayer) -> Bool {
        guard let jump = Self.skipJump(current: player.currentTime, spans: skipSpans) else { return false }
        player.currentTime = jump
        if player.duration > 0, jump >= player.duration {
            player.pause()
            isPlaying = false
        }
        return true
    }

    /// Reads a speed the way a listener says it: whole speeds drop the decimal, so 1.0 is "1x"
    /// rather than "1.00x", and a fractional speed keeps only the digits it needs.
    static func rateLabel(_ rate: Float) -> String {
        String(format: "%g", Double(rate)) + "×"
    }

    /// Space is a character before it is a transport key. AppKit routes typing through a text
    /// view, including the field editor behind every text field, so a text first responder
    /// means the keystroke belongs to that editor.
    static func spaceTogglesPlayback(firstResponder: NSResponder?) -> Bool {
        !(firstResponder is NSTextView)
    }

    /// `hold` keeps the audio clean up off a meeting's recording until another file loads or
    /// the player lets go.
    func load(url: URL, hold: MeetingAudioHold? = nil) throws {
        player?.stop()
        let loaded = try AVAudioPlayer(contentsOf: url)
        // A player ignores rate changes until rate support is switched on, and it captures that
        // switch when it prepares, so the flag is set first and the speed applied after.
        loaded.enableRate = true
        loaded.prepareToPlay()
        loaded.rate = rate
        player = loaded
        self.hold = hold
        loadedPath = url.path
        // The spans of the recording before pass over nothing in this one, because its
        // places belong to a different file's clock.
        skipSpans = []
        duration = loaded.duration
        currentTime = 0
        isPlaying = false
        isLoaded = true
    }

    /// Releasing the player is what lets the file close when the player leaves the screen.
    /// The chosen speed survives, because it is the listener's preference for the next one.
    func unload() {
        player?.stop()
        player = nil
        hold = nil
        loadedPath = nil
        skipSpans = []
        isPlaying = false
        currentTime = 0
        duration = 0
        isLoaded = false
    }

    /// Silences the sound and keeps the loaded file and its place, so the
    /// same minute can play again from where it stopped.
    func stop() {
        guard let player else { return }
        player.pause()
        isPlaying = false
        currentTime = player.currentTime
    }

    func toggle() {
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
        } else {
            // Pressing play at the end replays from the start rather than doing nothing.
            if player.currentTime >= max(player.duration - 0.1, 0) {
                player.currentTime = 0
            }
            _ = SoundOutput.play(player)
            isPlaying = true
            // A press inside a span to pass over lands at its end, so the sound starts there.
            _ = jumpPastSpans(in: player)
        }
        currentTime = player.currentTime
    }

    func skip(by delta: TimeInterval) {
        guard let player else { return }
        let target = Self.skipTarget(current: player.currentTime, delta: delta, duration: player.duration)
        player.currentTime = target
        // A skip that lands inside a span while sound runs passes over it at once, so the
        // skipped stretch never sounds. Paused, the playhead rests where it landed and a
        // press on play passes over it then.
        if isPlaying { _ = jumpPastSpans(in: player) }
        currentTime = player.currentTime
    }

    func seek(toFraction fraction: CGFloat) {
        guard let player else { return }
        let clamped = min(max(fraction, 0), 1)
        player.currentTime = player.duration * Double(clamped)
        if isPlaying { _ = jumpPastSpans(in: player) }
        currentTime = player.currentTime
    }

    func seek(toTime time: TimeInterval) {
        guard let player else { return }
        let target = Self.skipTarget(current: time, delta: 0, duration: player.duration)
        player.currentTime = target
        if isPlaying { _ = jumpPastSpans(in: player) }
        currentTime = player.currentTime
    }

    /// Stores the speed even before a recording is loaded, so a speed picked in the menu is
    /// already in force when playback starts. The choice is remembered for the next recording.
    func setRate(_ value: Float) {
        rate = value
        preferences.rate = value
        player?.rate = value
    }

    /// Samples the player between infrequent UI updates. Reaching the end is the one case the
    /// player cannot report through a delegate here, so the rewind to the start happens here.
    func tick() {
        tickCallCount += 1
        guard let player else { return }
        // A published write announces even an equal value, so a paused player that has not moved
        // would redraw every surface that observes it ten times a second.
        if !player.isPlaying, !isPlaying, currentTime == player.currentTime { return }
        // Passing over a span happens here, where the clock is read, so no surface that shows
        // the sound needs to know the spans it passes. A jump to the end of the recording
        // stops there: the end branch below would otherwise start it again from the start.
        if isPlaying, jumpPastSpans(in: player) {
            currentTime = player.currentTime
            return
        }
        currentTime = player.currentTime
        if !player.isPlaying, isPlaying {
            isPlaying = false
            if player.currentTime >= max(player.duration - 0.1, 0) {
                currentTime = 0
                player.currentTime = 0
            } else {
                // The player rewinds itself at the end, which can fall between the reading above and
                // this one. The place it stands at now is the true one.
                currentTime = player.currentTime
            }
        }
    }
}
