// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Playback Preferences
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The choices a listener makes in the transcript player, kept so the next meeting opens the way
// the last one was left. Lanes start closed and silence plays in full, because the words keep
// the most room until a person asks for more.
import Foundation

/// The remembered choices of the transcript player: the speed, whether the lanes stand open and
/// whether quiet runs are passed over. The store is injectable so a test reads and writes its
/// own defaults instead of the listener's.
final class MeetingPlaybackPreferences {
    private enum Keys {
        static let rate = "meeting.playback.rate"
        static let lanesShown = "meeting.transcript.lanesShown"
        static let skipSilence = "meeting.transcript.skipSilence"
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// The speed in force, or the plain speed when nothing offered was stored. A speed stores
    /// only when the menu offered it, so any other value cannot come from the menu.
    var rate: Float {
        get {
            let stored = defaults.float(forKey: Keys.rate)
            return MeetingPlaybackModel.rates.contains(stored) ? stored : 1
        }
        set {
            defaults.set(newValue, forKey: Keys.rate)
        }
    }

    /// Whether the speaker lanes stand open. Closed is the first choice, so a fresh store has
    /// no lanes until a person opens them.
    var lanesShown: Bool {
        get { defaults.bool(forKey: Keys.lanesShown) }
        set { defaults.set(newValue, forKey: Keys.lanesShown) }
    }

    /// Whether quiet runs are passed over. Off is the first choice, so playback leaves nothing
    /// out unasked.
    var skipSilence: Bool {
        get { defaults.bool(forKey: Keys.skipSilence) }
        set { defaults.set(newValue, forKey: Keys.skipSilence) }
    }
}
