// ───────────────────────────────────────────────────────────────
// MODULE: Status Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0

/// The words a person sees for progress and state outside a page.
enum StatusCopy {
    /// Words for downloading a model and for preparing it for use.
    enum Download {
        static func preparing(_ label: String) -> String { "Preparing \(label)…" }
        static func downloading(_ label: String) -> String { "Downloading \(label)…" }
        static func warmingUp(_ label: String) -> String { "Warming up \(label)…" }
        static func waitingToPrepare(_ label: String) -> String { "Waiting to prepare \(label)…" }
        static func optimizingForThisMac(_ label: String) -> String { "Optimizing \(label) for this Mac…" }
        static func loading(_ label: String) -> String { "Loading \(label)…" }
        static func loadingIntoCoreML(_ name: String) -> String { "Loading \(name) into Core ML…" }
        static func loadingIntoMLX(_ label: String) -> String { "Loading \(label) into MLX…" }

        static let preparingAppleSpeech = "Preparing Apple Speech…"
        static func preparingAppleSpeech(for localeName: String) -> String {
            "Preparing Apple Speech for \(localeName)…"
        }
        static let downloadingAppleSpeech = "Downloading Apple Speech…"
        static let preparingCoreMLModels = "Preparing Core ML models…"
        static let preparingNemotron35CoreMLModels = "Preparing Nemotron 3.5 Core ML models…"
        static let warmingUpModel = "Warming up model…"
    }

    /// Words for the stages of importing an audio file.
    enum Import {
        static let importingAudioFile = "Importing audio file…"
        static let convertingAudioFile = "Converting audio file…"
        static let loadingTranscriptionModel = "Loading transcription model…"
        static let transcribingAudio = "Transcribing audio…"
        static let identifyingSpeakers = "Identifying speakers…"
        static let generatingTitle = "Generating title…"
        static let generatingSummary = "Generating summary…"
        static let saving = "Saving…"
    }

    /// Words for a recording that is starting.
    enum Recording {
        static let preparingMeeting = "Preparing meeting…"
    }

    /// Words for the state of private iCloud sync.
    enum Sync {
        static let waitingForIPhoneOrIPad = "Waiting for your iPhone or iPad…"
        static let checkingICloud = "Checking iCloud…"
        static let settingUpPrivateICloudSync = "Setting up private iCloud sync…"
        static let reconnectingThisMacToICloud = "Reconnecting this Mac to iCloud…"
        static let reconnectedSyncingText = "Reconnected. Syncing your text…"
        static let resettingICloudSync = "Resetting iCloud sync…"
        static let syncingWithPrivateICloud = "Syncing with private iCloud…"
        static let turningOffICloudSync = "Turning off iCloud sync…"
        static let stoppingUnavailableICloudSync = "Stopping unavailable iCloud sync…"
        static let deviceLinkedStartingSync = "Device linked. Starting sync…"
    }

    /// What the indicator answers when a dictation key has to wait for a meeting.
    enum DictationWait {
        static let makingRoom = "Making room for dictation"
        static let stopping = "Dictation waits for the recording"
        static let transcript = "Dictation waits for the transcript"
        static let ready = "Ready to record"
    }

    /// The placeholder of the folder search field in the move panel.
    static let folderSearchPlaceholder = "Search folders…"

    /// The privacy note of the diagnostic report sheet, word for word.
    static let diagnosticPrivacyNote = "Only allowlisted diagnostic categories and a random incident ID are included. No transcript, audio, meeting title, calendar title, clipboard contents, screen text, API keys, auth tokens, local file paths, raw error messages, raw logs, or database contents are included."

    /// The access label of a permission grant button.
    static func grantAccessLabel(verb: String, label: String) -> String { "\(verb) \(label)" }

    /// The hint of the recording origin filter.
    static let recordingOriginFilterHelp = "Filter by the device where the recording was created"

    /// The label of the destination application filter and its quiet title.
    static let destinationApplicationFilterLabel = "Destination application filter"
    static let destinationAppsLabel = "Apps"

    /// The label of the Claude Code sign-in button.
    static let claudeCodeSignInLabel = "Sign in with Claude Code"
}
