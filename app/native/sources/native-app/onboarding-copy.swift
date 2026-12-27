// ───────────────────────────────────────────────────────────────
// MODULE: Onboarding Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The visible words of the first-start pages, grouped by the part that speaks them.
enum OnboardingCopy {
    static let skip = "Skip"
    static let skipStep = "Skip step"
    static let tryAgain = "Try again"
    static let resumeWord = "Resume"
    static let resumeDownload = "Resume download"
    static let pauseDownload = "Pause download"
    static let openSettings = "Open Settings"
    static let allowAccess = "Allow access"
    static let allowed = "Allowed"
    static let waitingWord = "Waiting"
    static let offWord = "Off"
    static let selectedWord = "Selected"
    static let notSelectedWord = "Not selected"
    static let modelDownloadLabel = "Model download"
    static let automatic = "Automatic"
    static let blank = " "
    static let escToCancel = "Esc to cancel"
    static let youreReady = "You’re ready"
    static let openStep = "Open step"
    static let choose = "Choose"

    enum Welcome {
        static let voiceNotes = "Voice notes"
        static let dictation = "Dictation"
        static let meetings = "Meetings"
        static let everything = "Everything"
        static let recordThought = "Record a thought in the app"
        static let speakIntoField = "Speak into any text field"
        static let transcriptsSummaries = "Get transcripts and summaries"
        static let allWorkflows = "Set up all three workflows"
        static let askMe = "Ask me"
        static let manual = "Manual"
        static let yourName = "Your name"
        static let enterYourName = "Enter your name"
        static let whatWillYouUseItFor = "What will you use it for?"
        static let selectAllThatApply = "Select all that apply"
        static let whatYouUseItFor = "What you use it for"
        static let change = "Change"
        static let done = "Done"
        static let doneEditingLabel = "Done editing your name and use"
        static let changeNameLabel = "Change your name and what you use it for"
        static let transcriberBrand = "Transcriber"
    }

    enum Checklist {
        static let setUpInThreeMinutes = "Set up in three minutes"
        static let selectStepToChange = "Select a step to change it."
        static let everythingStaysOnThisMac = "Everything stays on this Mac."
        static let setupProgress = "Setup progress"
        static let startMeeting = "Start meeting"
        static let openTranscriber = "Open Transcriber"
        static let close = "Close"
        static let closesSetup = "Closes setup"
        static let finishSetupLater = "Finish setup later"
        static let closesSetupKeepsProgress = "Closes setup and keeps your progress"
        static let skipped = "Skipped"
        static let downloadFailedOpenToRetry = "Download failed. Open to retry."
        static let microphoneAccessAllowed = "Microphone access allowed"
        static let recordYourSide = "Record your side of the meeting"
        static let voiceTestPassed = "Voice test passed"
        static let sayOneSentence = "Say one sentence to check the microphone"
        static let callAudioEnabled = "Call audio enabled"
        static let recordOtherSpeakers = "Record the other speakers"
        static let dictationInsertsDone = "Dictation inserts text at the cursor"
        static let insertTextAtCursor = "Insert text at the cursor"
        static let calendarSynced = "Meeting titles and participants synced"
        static let addMeetingTitles = "Add meeting titles and participants"
    }

    enum ModelSetup {
        static let sameModelText = "The same model transcribes your meetings and dictation on this Mac."
        static let englishFeature = "English"
        static let instantDictation = "Instant dictation"
        static let recommendedBadge = "Recommended"
        static let languagesFeature = "25 languages"
        static let fastDictation = "Fast dictation"
        static let multilingualFootnote = "For multilingual meetings"
        static let downloadFailed = "Download failed"
        static let readyToUse = "Ready to use on this Mac."
        static let checkConnectionRetry = "Check your connection and retry."
        static let checkConnectionRetryFull = "Download failed. Check your connection and retry."
        static let hundredPercent = "100%"
        static let aboutOneSecondLeft = "About 1 second left"
        static let aboutOneMinuteLeft = "About 1 minute left"
        static let aboutOneHourLeft = "About 1 hour left"
        static let downloadPaused = "Download paused"
        static let modelSetupPaused = "Model setup paused"
        static let readyForTranscription = "Ready for transcription"
        static let resumeToFinishDownload = "Resume to finish the download."
        static let thisMacCannotRunSelected = "This Mac cannot run the selected model."
        static let downloadContinuation = "The download will continue while you finish setup."
        static let skipForNow = "Skip for now"
    }

    enum Shortcut {
        static let recordingShortcut = "Recording shortcut"
        static let releaseToSetKey = "Release to set this key"
        static let shortcutSet = "Shortcut set"
        static let pressAnotherKey = "Press another key to change it"
        static let pressTheKeyYouWant = "Press the key you want"
        static let currentKey = "Current key"
        static let holdKeyToDictate = "Hold a key to dictate. Release it to insert the text at your cursor."
        static let supportedKeys = "Supported keys"
        static let supportedKeyChips = ["fn", "⌃ Control", "⌥ Option", "⇧ Shift", "⌘ Command"]
    }

    enum Permissions {
        static let microphoneTitle = "Microphone"
        static let accessibilityTitle = "Accessibility"
        static let inputMonitoringTitle = "Input Monitoring"
        static let systemAudioTitle = "System Audio"
        static let screenRecordingTitle = "Screen Recording"
        static let microphonePurpose = "Hear your voice for dictation and meetings."
        static let accessibilityPurpose = "Insert dictated text into other apps."
        static let inputMonitoringPurpose = "Notice your dictation shortcut in any app."
        static let callAudioPurpose = "Capture other speakers’ audio in calls."
        static let microphoneCardTitle = "Record your voice"
        static let microphoneCardBody = "Transcriber uses the microphone to write down your side of the meeting. Your audio stays on this Mac."
        static let microphoneCardHint = "When macOS asks for microphone access, choose Allow."
        static let microphoneRefusedMessage = "Microphone access was refused. Open Settings to turn it on, or skip this step."
        static let waitingForMacOS = "Waiting for macOS. If no question appears, open Settings."
        static let skipMicrophone = "Skip microphone"
        static let skipsMicrophoneHint = "Skips the microphone step for now. It stays on the list."
        static let allowMicrophone = "Allow microphone"
        static let noMicrophoneAvailable = "No microphone is available."
        static let noMicrophone = "No microphone"
        static let microphoneFallbackName = microphoneTitle
        static let meetingSetupTitle = "Meeting setup"
        static let whenCallStarts = "When a call starts"
        static let chooseWhenToStart = "Choose when to start taking notes."
        static let microphoneAccessNeeded = "Microphone access is needed to try dictation."
        static let microphoneAccessNeededStep = "Microphone access is needed to try dictation. Open the Microphone step to allow it."
        static let dictationKeyStepMessage = "The Dictation key step grants Input Monitoring, which the practice test needs to hear your key."
        static let writeInAppsStepMessage = "The Write in other apps step grants Accessibility, which inserting dictated text needs."
        static let oneMoreStepFirst = "One more step first"
    }

    enum Practice {
        static let ready = "Ready"
        static let listening = "Listening"
        static let processing = "Processing"
        static let itWorks = "It works"
        static let unavailable = "Unavailable"
        static let errorLabel = "Error"
        static let discardNotice = "This practice recording and transcript won’t be saved."
        static let skipTest = "Skip test"
        static let finishTest = "Finish test"
        static let continueLabel = "Continue"
        static let held = "Held"
        static let hold = "Hold"
        static let listeningEllipsis = "Listening…"
        static let processingEllipsis = "Processing…"
        static let noSpeechDetected = "No speech detected. Try again."
        static let skipsStepHint = "Skips this step for now. It stays on the list."
    }

    enum VoiceTest {
        static let trySaying = "Try saying"
        static let recording = "Recording"
        static let ready = Practice.ready
        static let notReadyYet = "The voice test is not ready yet."
        static let couldNotFinish = "The voice test could not finish."
        static let again = "Again"
        static let thatWorks = "That works"
        static let skipHint = "Skips the voice test. It stays on the list."
        static let againHint = "Starts the voice test over."
        static let acceptHint = "Available when the sentence matched and was loud enough."
        static let selectedMicrophoneUnavailable = "Selected microphone unavailable"
        static let unsupportedModelMessage = "This model cannot run the voice test. Choose a live model in the Speech model step."
        static let microphoneMissingMessage = "Microphone access is needed for the voice test. Open the Microphone step to allow it."
    }

    enum Tour {
        static let endWalkthrough = "End walkthrough"
        static let skipWalkthrough = "Skip walkthrough"
        static let wantTour = "Want a quick tour of what’s new?"
        static let takeTour = "Take the tour"
        static let back = "Back"
        static let nextLabel = "Next"
        static let doneLabel = Welcome.done
    }

    enum CalendarStep {
        static let bringInCalendar = "Bring in your calendar"
        static let calendarSubtitle = "See upcoming meetings and get a reminder before they start."
        static let calendarAccess = "Calendar access"
        static let readsUpcomingEvents = "Reads your upcoming events on this Mac."
        static let googleOrExchange = "Google or Exchange"
        static let addAccountCalendars = "Add the account in macOS and turn on Calendars."
        static let openAccounts = "Open accounts"
        static let skipCalendar = "Skip calendar"
        static let waitingForMacOSStatus = "Waiting for macOS"
    }

    enum Finish {
        static let quickReference = "Quick reference"
        static let shortcuts = "Shortcuts"
        static let summaryHint = "Sign in or choose another service in Settings."
        static let openMeetingsDictation = "Open Meetings to take notes, or switch to another app and start dictating."
        static let openMeetingsOnly = "Open Meetings to take notes."
        static let switchAndDictate = "Switch to any app and start dictating. Your dictations are kept in Dictations."
        static let recordThoughtDictations = "Record a thought in Dictations."
        static let dictationRowTitle = "Dictate into any app"
        static let recordThoughtRowTitle = "Record a thought"
        static let dictateDetail = "Hold to speak, then release to paste."
        static let recordThoughtDetail = "Hold to speak, then find it in Dictations."
        static let holdHint = Practice.hold
        static let joinTranscribeTitle = "Join and transcribe"
        static let joinDetail = "Start your next scheduled meeting."
        static let askMeetingTitle = "Ask about a meeting"
        static let askDetail = "Find answers in the transcript."
        static let openActionsTitle = "Open actions"
        static let openActionsDetail = "See what you can do on the current page."
    }
}
