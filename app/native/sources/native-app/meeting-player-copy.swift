// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Player Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0

/// The words of the meeting players, the screen recording views and the transcript bubble.
enum MeetingPlayerCopy {
    /// The screen recording card, head line and live recording row.
    enum Media {
        static let screenRecording = "Screen recording"
        static let showVideo = "Show video"
        static let hideVideo = "Hide video"
        static let missing = "Screen recording unavailable"
        static let part = "Part"
        static let savingScreenRecording = "Saving screen recording…"
        static let choosingScreen = "Choose a screen to record…"
        static let preparingScreenRecording = "Preparing screen recording…"
        static let screenPaused = "Screen paused"
        static let recordingScreen = "Recording screen"
        static let resumeScreen = "Resume screen"
        static let pauseScreen = "Pause screen"
        static let stopScreen = "Stop screen"
        static let permissionNeeded = "Screen recording needs your permission."
        static let reviewPermissions = "Review permissions"
        static let dismiss = "Dismiss"

        static func parts(_ count: Int) -> String { "\(count) parts" }

        static func partTitle(_ number: Int, time: String) -> String { "Part \(number) · \(time)" }
    }

    /// The recording player row and its waveform.
    enum RecordingPlayer {
        static let unavailable = "Recording unavailable"
        static let loading = "Loading recording"
        static let spaceKeyHelp = "Space plays or pauses the recording"
        static let playbackSpeed = "Playback speed"
        static let recordingWaveform = "Recording waveform"

        static func timeSuffix(_ time: String) -> String { "/ \(time)" }
    }

    /// The foot player of the transcript page.
    enum TranscriptPlayer {
        static let unavailable = "Recording unavailable"
        static let loading = "Loading recording"
        static let playbackSpeed = "Playback speed"
        static let skipSilence = "Skip silence"
        static let skipSilenceHelp = "Pass over quiet runs of two seconds or more"
        static let on = "On"
        static let off = "Off"
        static let hideLanes = "Hide lanes"
        static let showLanes = "Show lanes"
        static let hideLanesHelp = "Hide the speaker lanes"
        static let showLanesHelp = "Show a lane per speaker on the recording clock"
        static let selectLaneHint = "Select a lane to jump to that speaker"

        static func playingOnly(_ name: String) -> String { "Playing only \(name)" }
    }

    /// The hover copy button on a transcript bubble.
    enum TranscriptBubble {
        static let copyMessage = "Copy message"
    }
}
