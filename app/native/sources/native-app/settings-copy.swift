// ───────────────────────────────────────────────────────────────
// MODULE: Settings Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import TranscriberCore

/// The words of the Settings page, grouped by the part of the page that shows them.
enum SettingsCopy {
    enum Mistral {
        static let heading = "Mistral"
        static let intro = "Used for dictation, live text and final transcripts, only where you choose a Mistral model."
        static let keyTitle = "API key"
        static let keyDetail = "Kept in your Keychain. Create one in the Mistral console."
        static let connectTitle = "Connect"
        static let downloadTitle = "Download"
        static let languagesTitle = "Languages you speak"
        static let languagesDetail = "Up to five. Helps when a meeting mixes languages."
        static let chooseLanguages = "Choose languages"
        static let filterLanguages = "Filter languages"
        static let noMatchingLanguage = "No matching language"
        static let languageAllowance = "Up to five languages"
        static let languageLimit = "Five languages at most. Untick one to choose another."
        static let languageBlocked = "Five at most"
        static let consentWaiting = "Waiting for your answer"
        static let connectionTitle = "Connection"
        static let sendsAudio = "Sends audio to Mistral"
        static let dictationEffect = "Audio goes to Mistral while you dictate."
        static let voiceConsentReason = "Choose this in the app first, so you can agree to send audio to Mistral."
        static let test = "Test connection"
        static let testAgain = "Test again"
        static let testing = "Testing…"
        static let connected = "Connected"
        static let notTested = "Key saved, not tested"
        static let notConnected = "Not connected"
        static let remove = "Remove"
        static let privacyTitle = "Privacy mode"
        static let privacyDetail = "\(MistralAccess.privateModeReason) Turn it off to test the key and use Mistral."
        static let privacyOff = "Turn off"
        static let privacyOffLabel = "Turn off Privacy mode"
        static let finishDictation = "Finish the current dictation before changing models."

        static func keyNotSaved(_ reason: String) -> String { "The key is not saved. \(reason)" }
        static func keyNotRemoved(_ reason: String) -> String { "The key is still in your Keychain. \(reason)" }
        static let refusedKeyHere = "Mistral refused the key. Paste a current one."

        /// The core sentence sends a person to this page to check the key. Where they already
        /// stand on it, that trip is noise, so the refusal stands without it.
        static func failureNote(_ message: String) -> String {
            message == MistralTranscriptionError.refusedKey.localizedDescription ? refusedKeyHere : message
        }

        static func useTitle(_ use: MistralUse) -> String {
            switch use {
            case .dictation: return "Dictation"
            case .live: return "Live text"
            case .final: return "Final transcripts"
            }
        }

        static func useModel(_ use: MistralUse) -> String {
            use == .final ? MistralTranscription.fileModelLabel : MistralTranscription.realtimeModelLabel
        }

        static func useSwitch(_ use: MistralUse) -> String { "Use \(useModel(use)) for \(useTitle(use).lowercased())" }

        static func useDetail(_ status: MistralUseStatus) -> String {
            // Off is a plain word inside the sentence. A model name keeps its capitals.
            let current = status.current == MeetingCopy.Model.offTitle ? status.current.lowercased() : status.current
            return status.isOn ? "Now \(current). \(sendsAudio)."
                : "Now \(current). Switch on for \(useModel(status.use))."
        }
        static let removeTitle = "Remove the Mistral connection?"
        static let removeDetail = "The key leaves your Keychain and everything set to Mistral goes back to this Mac."

        static func invalidLanguages(_ codes: [String]) -> String? {
            let unknown = codes.filter { !MistralTranscription.fileLanguages.contains($0) }
            if !unknown.isEmpty { return "Mistral does not list \(unknown.joined(separator: ", "))." }
            return codes.count > 5 ? "Mistral takes five languages at most. The first five are used." : nil
        }

        /// The codes in what a person typed, in their order and without repeats.
        static func languageCodes(from text: String) -> [String] {
            var seen: Set<String> = []
            return text.lowercased().split { !$0.isLetter }.map(String.init).filter { seen.insert($0).inserted }
        }
        static let failed = "Failed"
        static let pasteKey = "Paste your key"
    }

    /// The General page's plain copy: what each permission powers, what each destructive history clear
    /// removes and what survives it, and the sync row led by the data type.
    enum General {
        static let permissionExplanations: [SettingsPermissionExplanation] = [
            .init(permission: "Microphone", usedBy: "Used by Dictation, meeting recording and Quill voice edits."),
            .init(permission: "Accessibility", usedBy: "Used by Quill rewrites, dictation shortcuts and Dictionary suggestions."),
            .init(permission: "Input Monitoring", usedBy: "Used by the global dictation and meeting shortcuts."),
            .init(permission: "Screen Recording", usedBy: "Used by Screen OCR context and meeting screen recording."),
            .init(permission: "System Audio", usedBy: "Used by live meeting capture."),
            .init(permission: "Calendars", usedBy: "Used to show upcoming meetings and reminders."),
        ]

        static let syncLabel = "Sync text with iPhone or iPad"

        static let clearDictationsScope = "Deletes every saved dictation and failed recording on this Mac. Settings and dictionary words stay."
        static let clearMeetingsScope = "Deletes every saved meeting, note, transcript and retained recording on this Mac. People and the details typed about them are removed too. Calendars, dictionary words and settings stay."
        static let clearDictationsLeftTitle = "Some dictation files are left"

        static func clearDictationsLeftMessage(_ detail: String) -> String {
            "Dictation history is cleared, but a saved recovery recording or kept sound could not be removed from the app's data folder. Clear dictation history once more to try again. \(detail)"
        }
        static let clearDictationsConfirmation = "This permanently removes every saved dictation and failed recording. Settings and dictionary words stay. This cannot be undone."
        static let clearMeetingsConfirmation = "This permanently removes your meeting history, notes, transcripts and retained recordings. People and the details typed about them are removed too. Calendars, dictionary words and settings stay. This cannot be undone."
        static let restartExplanation = "Changed access in System Settings? Restart to apply changes."
        static let clearMeetingsWhileRecording = "Stop the current meeting recording before clearing meeting history."
        static let checking = "Checking…"
        static let checkingICloud = "Checking iCloud…"
        static let connectDevice = "Connect device"
        static let continueSetup = "Continue setup"
        static let deviceIPad = "iPad"
        static let deviceIPhone = "iPhone"
        static let deviceLabel = "Device"
        static let deviceLinkedFinishingSync = "Device linked. Finishing sync…"
        static let finishingDeviceSetup = "Finishing device setup…"
        static let launchApprovalNote = "Requires approval in System Settings"
        static let launchAtLogin = "Launch at login"
        static let noDeviceFound = "No device found yet."
        static let noLinkedDevice = "No linked device yet."
        static let openDashboardOnLaunch = "Open dashboard on launch"
        static let openLoginItemsHelp = "Open Login Items in System Settings"
        static let readyToConnect = "Ready to connect. Audio stays on this Mac."
        static let reconnect = "Reconnect"
        static let reconnectICloudMessage = "Reconnect with this iCloud account. Local history and audio stay on this Mac."
        static let reconnectICloudTitle = "Reconnect iCloud sync?"
        static let reconnectToKeepSyncing = "Reconnect to keep syncing."
        static let resetICloudMessage = "Clear this Mac's sync connection and set it up again. Local history, audio, and CloudKit data won't be deleted."
        static let resetICloudTitle = "Reset iCloud sync?"
        static let resetSync = "Reset sync"
        static let resetSyncToStartAgain = "Reset sync to start again."
        static let resetSyncToUseAccount = "Reset sync to use this iCloud account."
        static let setUpAgain = "Set up again"
        static let setUpAgainDetail = "Opens the first-start checklist to change any step."
        static let setUpPrivateSync = "Set up private iCloud text sync."
        static let setUpSync = "Set up sync"
        static let settingUpSync = "Setting up sync…"
        static let setupInterrupted = "Setup was interrupted. Continue to pair your device."
        static let signInToICloud = "Sign in to iCloud to sync."
        static let syncAndStorage = "Sync and storage"
        static let syncCouldNotFinish = "Sync couldn't finish. Try again."
        static let syncNow = "Sync now"
        static let syncOff = "Sync is off."
        static let syncOnAudioStays = "Sync is on. Audio stays on this Mac."
        static let syncRowLabel = "Sync with iPhone or iPad"
        static let syncing = "Syncing…"
        static let waitingForDevice = "Waiting for iPhone or iPad…"
        static let whenAppStarts = "When the app starts"
        static let working = "Working…"
    }

    enum Meetings {
        static let jumpTitle = "Jump to section"
        static let mutedAppsTitle = "Muted apps"
        static let bleedThresholdExplanation = "Higher values require a closer match before a line is dropped from the transcript."
        static let configuredStatus = "Configured"
        static let configuredMeansStoredKeyOnly = "Configured means an API key is stored on this Mac."
        static let providerSectionLabel = "Meeting summaries"
        static let contextRowTitle = "App context"

        static func mutedAppsTitle(count: Int) -> String {
            count == 0 ? mutedAppsTitle : "\(mutedAppsTitle) (\(count))"
        }

        static func mutedAppsSelection(count: Int) -> String {
            count == 1 ? "1 app selected to stay quiet" : "\(count) apps selected to stay quiet"
        }

        static func bleedThresholdPercent(_ value: Double) -> String {
            "\(Int((value * 100).rounded()))%"
        }

        static func summaryDisclosure(provider: String, screenContextOn: Bool) -> SettingsSummaryDisclosure {
            SettingsSummaryDisclosure(title: "Summaries may send data to \(provider)",
                                      message: "Transcripts, notes and participant names may leave this Mac. Screen context is \(screenContextOn ? "on" : "off").",
                                      provider: provider,
                                      screenContextOn: screenContextOn)
        }

        /// The heading a Jump to section pick scrolls to, in page order.
        /// The section picked last carries the mark.
        @MainActor static func sectionActions(current: String?) -> TranscriberActionSection {
            TranscriberActionSection(id: "meetings-sections", title: "Sections", actions: jumpSections.map { section in
                TranscriberAction(id: section, title: section, symbol: "text.alignleft",
                                  mark: section == current ? .on : .none)
            })
        }

        static let jumpSections = ["Recording", "Before a meeting", "During a meeting", "After a meeting", "Summaries"]

        /// Keyboard movement inside the Meetings jump panel, clamped at both ends.
        static func jumpMoved(from index: Int, by delta: Int) -> Int {
            min(max(index + delta, 0), jumpSections.count - 1)
        }

        static func jumpAnchor(forSection section: String) -> String {
            SettingsSearchIndex.anchor(section)
        }
        static let addHeader = "Add header"
        static let addHeaderHelp = "Stored in the owner-only config file and never logged. App-managed HTTP headers cannot be overridden."
        static let advanced = "Advanced"
        static let advancedCallEndTiming = "Advanced call-end timing"
        static let afterAMeeting = "After a meeting"
        static let anthropicKeyDetail = "Use an Anthropic API key from the Claude Console."
        static let anthropicModelDetail = "For Claude API models not in the list."
        static let apiFormat = "API format"
        static let apiKeyCommand = "API key command"
        static let apiKeyCommandDetail = "Runs shell code with your permissions before each request. Failures use the saved API key."
        static let apiKeyCommandSetup = "API key command setup"
        static let apiKeyCommandSetupNote = "Use an absolute executable path. Commands run through /bin/sh. Any output replaces the saved API key."
        static let autoExportMeetings = "Auto-export meetings"
        static let autoRecordCalendarMeetings = "Auto-record calendar meetings"
        static let beforeAMeeting = "Before a meeting"
        static let captureMode = "Capture mode"
        static let chatDefaultModel = "Chat default model"
        static let chooseDestinationFolder = "Choose destination folder"
        static let chooseFolderPlaceholder = "Choose a folder…"
        static let chooseHookScript = "Choose hook script"
        static let chooseScriptPlaceholder = "Choose a script…"
        static let claudeCodeAccountDetail = "Uses the Claude Code sign-in on this Mac."
        static let claudeCodeAlertMessage = "The selected file isn't executable. Choose the installed Claude Code CLI."
        static let claudeCodeAlertTitle = "Couldn't use Claude Code"
        static let claudeCodeModelDetail = "Uses your Claude Code model preference, or your account's default."
        static let clearDestinationFolder = "Clear destination folder"
        static let clearHookScript = "Clear hook script"
        static let content = "Content"
        static let countdownBeforeStopping = "Countdown before stopping"
        static let customExecutablePath = "Custom executable path"
        static let customExecutablePathDetail = "Override the detected Claude Code CLI"
        static let defaultTemplate = "Default template"
        static let deleteAudioAfter = "Delete audio after"
        static let deleteAudioAfterDetail = "Deletes meeting audio and its waveform after the chosen time. You keep the notes and transcript."
        static let destinationFolder = "Destination folder"
        static let duringAMeeting = "During a meeting"
        static let enablePostMeetingHook = "Enable post-meeting hook"
        static let enablePostMeetingHookDetail = "Runs your chosen executable with your user permissions after each completed meeting. It receives the meeting ID and completion time as JSON on stdin."
        static let endpoint = "Endpoint"
        static let fileFormat = "File format"
        static let filterSpeakerBleed = "Filter speaker bleed from microphone lines"
        static let filterSpeakerBleedDetail = "Drops microphone sentences whose words repeat the call audio in the same moment."
        static let finalTranscript = "Final transcript"
        static let gemmaSummaryDetail = "Runs entirely on this Mac. Uses downloaded Gemma 4 models and supports meeting and document text."
        static let headers = "Headers"
        static let headersDetail = "Optional authentication or routing headers."
        static let hookDetails = "Hook details"
        static let hookDetailsNote = "The app runs the file directly, not through a shell, so it must already be runnable on its own. Runs, failures and their stderr are logged to meeting-hook.log in the app's support folder. The hook is stopped after the timeout."
        static let hookScript = "Hook script"
        static let hookTimeoutLabel = "Meeting hook timeout"
        static let httpsSetup = "HTTPS setup"
        static let httpsSetupNote = "Use HTTPS with a certificate trusted by your Mac. Enable TLS on the server or use a reverse proxy such as Caddy. Localhost means a server running on this Mac."
        static let identifyInRoomSpeakers = "Identify in-room speakers"
        static let identifyInRoomSpeakersDetail = "Playback through speakers can repeat labels. Headphones help."
        static let jumpHelp = "Move the page to a section heading"
        static let keepMeetingAudio = "Keep meeting audio"
        static let keepMeetingAudioDetail = "Save audio on this Mac for playback on the meeting page."
        static let liveTranscriptAddsPreview = "Adds a low-latency preview."
        static let liveTranscriptChooseParakeetOrWhisper = "Choose Parakeet or Whisper as the final model to enable this preview."
        static let liveTranscriptCompletedOnly = "Shows completed transcript segments only."
        static let liveTranscriptCreatesBoth = "Creates the live and final transcript."
        static let liveTranscriptModel = "Live transcript model"
        static let liveTranscriptPreviewsSelected = "Previews the selected Parakeet or Whisper model while recording. Completed segments remain authoritative."
        static let locateExistingClaudeCode = "Locate existing Claude Code…"
        static let manageTemplates = "Manage templates…"
        static let mergeShortGaps = "Merge short gaps"
        static let microphoneBleedOverlapThreshold = "Microphone bleed overlap threshold"
        static let microphoneDetail = "Only affects the app. Changes apply immediately."
        static let nameSpeakersAutomatically = "Name speakers automatically"
        static let nameSpeakersAutomaticallyDetail = "Applies a name only when a voice clearly matches a known person."
        static let noDestinationFolderSelected = "No destination folder selected"
        static let noDownloadedModels = "No downloaded models"
        static let noHookScriptSelected = "No hook script selected"
        static let outputTokenLimit = "Output token limit"
        static let outputTokenLimitDetail = "No added limit lets the model finish naturally. Provider and model limits still apply."
        static let recording = "Recording"
        static let recordingFormat = "Recording format"
        static let recordingFormatDetail = "WAV is lossless and keeps your side and the other side on separate channels. M4A uses less storage."
        static let rememberVoices = "Remember voices"
        static let rememberVoicesDetail = "Keeps one voice sample per speaker on this Mac to recognize people later."
        static let reminderTime = "Reminder time"
        static let reminderTimeDetail = "Count back from the start time on your calendar."
        static let removeHeader = "Remove header"
        static let retranscribeAfterEachMeeting = "Re-transcribe after each meeting"
        static let retranscribeDetail = "When a meeting ends, the saved recording is transcribed again in full and replaces the live transcript. An edit you make in the meantime is kept."
        static let setInModelsAppleSpeech = "Set in Models → Apple Speech"
        static let showFullScreenNotice = "Show a full-screen notice"
        static let showFullScreenNoticeDetail = "Get a reminder before a meeting on your calendar."
        static let showLiveSpeakerNames = "Show live speaker names"
        static let showLiveSpeakerNamesDetail = "Shows a provisional name while the meeting runs."
        static let showTranscriptOnHover = "Show transcript on hover"
        static let showTranscriptOnHoverDetail = "Over the recording pill or notch."
        static let silenceSafetyNetTitle = "Silence safety net"
        static let startNewMeetingAfterGap = "Start a new meeting after a gap"
        static let stopRecordingAutomatically = "Stop recording automatically"
        static let summaries = "Summaries"
        static let summaryProvider = "Summary provider"
        static let summaryRetries = "Summary retries"
        static let summaryRetriesDetail = "Tries again when the provider fails to answer."
        static let templates = "Templates"
        static let timeout = "Timeout"
        static let waitBeforeStopping = "Wait before stopping"
        static let writeSummaryAutomatically = "Write a summary automatically"
        static let writeSummaryAutomaticallyDetail = "Use the folder's template when the recording ends. A short part is still sent to name a new meeting."
    }

    /// The Dictation page's locked values and formatting copy.
    enum Dictation {
        static let providerPanelAnnouncement = "Model updated to match the selected provider."
        static let lockedModelRoute = "Change this model in Models."
        static let handsFreeRequirement = "Hands-free preview needs a downloaded Parakeet or Whisper model and Buffered Live Dictation on."
        static let appFormattingExplanation = "Punctuation, capitalization and browser formatting rules apply to the apps listed here."
        static let addAppTitle = "Add app"
        static let screenOCRPrerequisite = "Grant Screen Recording to add frontmost-window OCR text."

        static func lockedValueReason(isLocked: Bool, modelRoute: String = lockedModelRoute) -> String? {
            isLocked ? modelRoute : nil
        }
        static let aiTranscriptCleanup = "AI transcript cleanup"
        static let automaticMicrophone = "Automatic"
        static let automaticMicrophoneDetail = "Automatic uses system input, or Mac mic with AirPods."
        static let bodhanLanguage = "Bodhan language"
        static let bodhanOutput = "Bodhan output"
        static let builtIn = "Built in"
        static let cleanupModelMissingDetail = "Download a cleanup model from Models to refine dictations on this Mac."
        static let cleanupModelOnMacDetail = "Refines dictated text on this Mac."
        static let cleanupPreset = "Cleanup preset"
        static let cleanupPrompt = "Cleanup prompt"
        static let cleanupPromptProDetail = "Pro Cleanup uses its trained cleanup instructions. Custom presets do not apply."
        static let cleanupPromptS1MiniDetail = "S1-mini uses Superwhisper’s built-in normalization instructions."
        static let cleanupPromptTrainedDetail = "This model uses its trained cleanup instructions. Custom presets do not apply."
        static let cleanupSource = "Cleanup source"
        static let cohereLanguage = "Cohere language"
        static let dictationModel = "Dictation model"
        static let dictionarySuggestions = "Dictionary suggestions"
        static let dictionarySuggestionsDetail = "Suggests words from your corrections. Briefly reads focused app text via Accessibility after dictation."
        static let enableAccessibilityButton = "Enable"
        static let enableAccessibilityMessage = "Dictionary suggestions briefly read focused app text via Accessibility after dictation. Grant access, then relaunch the app to turn suggestions on."
        static let enableAccessibilityTitle = "Enable Accessibility?"
        static let fallbackModel = "Fallback model"
        static let gemmaCleanupUnavailable = "Gemma 4 is unavailable for cleanup while a Gemma 4 model is selected for dictation."
        static let gemmaDictationUnavailable = "Gemma 4 dictation is unavailable while Gemma 4 cleans up your text."
        static let keyConfigured = "Key configured"
        static let managePresets = "Manage presets…"
        static let muteSystemAudio = "Mute system audio during dictation"
        static let noAPIKeyConfigured = "No API key configured"
        static let noCompatibleModelInstalled = "No compatible model installed"
        static let noFallbackModelDetail = "Download a non-streaming local model to enable automatic fallback."
        static let ocrContextDetail = "Adds frontmost-window OCR text. Cloud cleanup may send this text to the selected provider."
        static let openAIConnected = "Connected"
        static let openAIFailed = "Failed"
        static let openAITesting = "Testing…"
        static let pasteShortcut = "Paste shortcut"
        static let pasteShortcutDetail = "Uses your keyboard layout. Re-record a custom shortcut after changing layouts."
        static let pasteShortcutHelp = "Custom applies to keyboard paste in Dictation, Quill, and Computer Use. Browser Paste commands and live streaming are unchanged. Re-record custom shortcuts after changing keyboard layouts."
        static let pauseMedia = "Pause media during dictation"
        static let screenOCRContext = "Screen OCR context"
        static let selectedMicrophoneUnavailable = "Selected microphone unavailable"
        static let speechRecognition = "Speech recognition"
        static let testAgain = "Test again"
        static let testConnection = "Test connection"
        static let viewCleanupModels = "View cleanup models"
        static let watchTextAppear = "Watch text appear during hands-free mode"
        static let watchTextAppearDetail = "Preview as you speak. Cleanup runs when you stop."
        static let whenYouStop = "When you stop"
        static let whileYouSpeak = "While you speak"
        static let whisperLanguage = "Whisper language"
    }

    enum Appearance {
        static let iconGridWideColumns = 12
        static let iconGridColumns = 6
        static let keepVisibleOffReason = "Turn on Keep visible when idle first."

        /// One availability rule for the hover-shortcut switch in the form and in settings search.
        static func hoverShortcutAvailability(floatingIndicatorOn: Bool) -> SettingsHoverShortcutAvailability {
            floatingIndicatorOn
                ? SettingsHoverShortcutAvailability(isAvailable: true, reason: nil)
                : SettingsHoverShortcutAvailability(isAvailable: false, reason: keepVisibleOffReason)
        }
        static let customClip = "Custom…"
        static let customIndicatorPosition = "Custom (drag to reposition)"
        static let keepVisibleWhenIdle = "Keep visible when idle"
        static let keepVisibleWhenIdleDetail = "When off, appears only during recording and processing."
        static let maraudersMap = "Marauder\u{2019}s Map"
        static let meetingCountdownAudio = "Meeting countdown audio"
        static let menuBarAndSounds = "Menu bar and sounds"
        static let menuBarIcon = "Menu bar icon"
        static let mischiefManaged = "Mischief Managed"
        static let notchNote = "Shows during recording and processing. Click the logo or status to open the app. On external displays, it appears at the top center."
        static let notchStyle = "Notch style"
        static let notchStyleDetail = "How a meeting is shown: one line under the notch, or two wings beside the camera."
        static let playSoundEffects = "Play sound effects"
        static let position = "Position"
        static let previewSound = "Preview sound"
        static let recordingIndicator = "Recording indicator"
        static let showHotkeyInMenuBar = "Show hotkey in menu bar"
        static let showKeyboardShortcutOnHover = "Show keyboard shortcut on hover"
        static let showNextMeetingInMenuBar = "Show next meeting in menu bar"
        static let stopPreview = "Stop preview"
        static let themes = "Themes"
    }

    /// The Experimental page's readiness grouping and prerequisites.
    enum Experimental {
        static let alternativeSetupTitle = "Alternative setup"
        static let quillPrerequisite = "Download the Quill writing model in Models to use Quill."
        static let cotypistPrerequisite = "Cotypist is available only when its input method is installed."

        /// What the planner needs before it can run, under its provider row.
        static func plannerReadiness(isLocal: Bool, localModelReady: Bool, isSignedIn: Bool) -> String {
            if isLocal { return localModelReady ? "Ready" : "Needs a local model" }
            return isSignedIn ? "Ready" : "Sign in to ChatGPT to use the planner"
        }

        static func prerequisiteReason(feature: String, isAvailable: Bool) -> String? {
            guard !isAvailable else { return nil }
            return feature == "Quill" ? quillPrerequisite : cotypistPrerequisite
        }
        static let accept = "Accept"
        static let acceptOneWord = "Accept one word"
        static let change = "Change"
        static let chooseFromApplications = "Choose from Applications…"
        static let comingSoonChooseModel = "Coming soon. Choose another model in Models."
        static let computerUse = "Computer Use"
        static let cotypist = "Cotypist"
        static let cotypistStatusOff = "Local typeahead in every app, running on this Mac."
        static let cotypistStatusOn = "Suggests the next words as you type, in any app."
        static let enablePlanner = "Enable planner"
        static let executionTimeout = "Execution timeout"
        static let executionTimeoutDetail = "Limits desktop observation and actions. Model thinking and time spent answering questions are excluded."
        static let executionTimeoutLabel = "Computer use execution timeout"
        static let finishHalfTypedWords = "Finish half-typed words"
        static let finishHalfTypedWordsOffDetail = "Off: suggestions appear only after a space or punctuation."
        static let finishHalfTypedWordsOnDetail = "Pause inside a word to see the rest of it."
        static let howOftenToSuggest = "How often to suggest"
        static let howOftenToSuggestDetail = "Fewer shows only suggestions the model is sure of."
        static let keepTypingToIgnore = "Keep typing to ignore"
        static let modelsButton = "Models"
        static let noCompatibleModel = "No compatible model"
        static let onInEveryApp = "On in every app"
        static let onInEveryAppDetail = "Add password managers, or apps with their own autocomplete like code editors."
        static let openApps = "Open apps"
        static let pauseBeforeCompleting = "Pause before completing"
        static let plannerDownloadGemmaDetail = "Download Gemma in Models to plan on this Mac."
        static let plannerLocalDetail = "Planning runs on this Mac. No ChatGPT sign-in is needed."
        static let plannerModel = "Planner model"
        static let plannerProvider = "Planner provider"
        static let playQuillSounds = "Play Quill sounds"
        static let quietInTheseApps = "Quiet in these apps"
        static let quietInTheseAppsDetail = "Cotypist won't suggest anything in apps you add here."
        static let quill = "Quill"
        static let rewriteSelectedText = "Rewrite selected text"
        static let rewriteSelectedTextDetail = "Highlight text to transform it. With no selection, Quill generates and pastes at the cursor."
        static let showSetupGuide = "Show setup guide"
        static let suggested = "Suggested"
        static let suggestionLength = "Suggestion length"
        static let typeaheadSuggestions = "Typeahead suggestions"
        static let useOnScreenText = "Use on-screen text"
        static let useOnScreenTextDetail = "Reads the window around the text field. Off while a meeting records."
        static let viewLocalModels = "View local models"
        static let writingModelSource = "Writing model source"
        static let writingModelSourceDetail = "Shared by Quill and Computer Use writing tasks."
    }

    /// Row descriptions shared by the Settings page and its search index, so the two always read the same.
    enum Row {
        static let stopRecordingWhenMeetingEnds = "Stop when the call ends."
        static let callEndCountdown = "Seconds to count down before stopping a certain end from a source that is not reliable."
        static let callEndGrace = "How long the end signal has to hold before the call counts as ended."
        static let callEndMergeFloor = "A next call that starts sooner than this stays in the same recording."
        static let callEndSplitThreshold = "A next call that starts after a gap this long starts a new meeting."
        static let silenceSafetyNet = "Stops the recording after both sides stay quiet for this long on an unreliable source."
    }

    /// The lines under the sync row's label: the status, then the last sync and the missing device.
    /// Each takes a line of its own, so a row with more to say grows and its button moves to the top.
    /// A failed sync draws its status as a warning of its own and passes no status here.
    enum ICloudSyncRow {
        /// The states a sync that could not go on ends in. Each waits for the person.
        static func isFailure(_ state: ICloudBridgeState) -> Bool {
            switch state {
            case .needsICloud, .needsReconnection, .needsAccountReplacement, .error: true
            case .notConfigured, .checkingICloud, .syncing, .active: false
            }
        }

        static func description(status: String?, lastSynced: String?, unlinkedDevice: String?) -> String {
            [status, lastSynced.map { "Last synced: \($0)" }, unlinkedDevice]
                .compactMap { $0 }
                .joined(separator: "\n")
        }
    }

    /// Actions and states that read the same on several cards of the page.
    enum Common {
        static let cancel = "Cancel"
        static let collapsed = "Collapsed"
        static let download = "Download"
        static let expanded = "Expanded"
        static let grant = "Grant"
        static let ok = "OK"
        static let open = "Open"
        static let restartApp = "Restart app…"
        static let retries = "retries"
        static let retry = "retry"
        static let screenContextAccessibilityRequired = "Grant Accessibility, then toggle again if needed."
        static let screenContextOCRDetail = "Adds nearby app text for post-processing. Screen Recording enables OCR context."
        static let screenContextOCROnlyDetail = "Adds nearby app text and OCR context."
        static let screenContextPlainDetail = "Adds nearby app text for post-processing."
        static let second = "second"
        static let seconds = "seconds"
        static let tryAgain = "Try again"
    }

    /// The words of the Settings page header, search field, actions and results.
    enum Page {
        static let actualSize = "Actual size"
        static let backToResults = "Back to results"
        static let cleanupUpdateAvailable = "Cleanup model update available"
        static let clearSearch = "Clear search"
        static let findButton = "Find"
        static let findInSettings = "Find in settings"
        static let matchingSettingsAndShortcuts = "Matching settings and shortcuts"
        static let noSettingsFoundDetail = "Try another word or clear your search."
        static let noSettingsFoundTitle = "No settings found"
        static let opensShortcuts = "Opens Shortcuts"
        static let searchAccessibilityLabel = "Search settings and shortcuts"
        static let searchModelsPlaceholder = "Search settings and models…"
        static let searchPlaceholder = "Search settings…"
        static let searchShortcutsPlaceholder = "Search by action or key…"
        static let sections = "Sections"
        static let settingsListWidth = "Settings list width"
        static let settingsSections = "Settings sections"
        static let settingsTitle = "Settings"
        static let tabAbout = "About"
        static let tabAppearance = "Appearance"
        static let tabCalendar = "Calendar"
        static let tabDictation = "Dictation"
        static let tabExperimental = "Experimental"
        static let tabGeneral = "General"
        static let tabMeetings = "Meetings"
        static let tabModels = "Models"
        static let tabNotifications = "Notifications"
        static let tabPrivacy = "Privacy"
        static let tabShortcuts = "Shortcuts"
        static let updateAvailable = "Update available"
        static let zoom = "Zoom"
        static let zoomIn = "Zoom in"
        static let zoomOut = "Zoom out"
    }

    /// The words of the settings search results and the history clear actions.
    enum Search {
        static let checkedInPrivacy = "Checked in Privacy"
        static let clearButton = "Clear…"
        static let clearDictationHistoryLabel = "Clear dictation history"
        static let clearDictationHistoryQuestion = "Clear dictation history?"
        static let clearDictationsConfirm = "Clear dictation history"
        static let clearHint = "Clear"
        static let clearMeetingHistoryLabel = "Clear meeting history"
        static let clearMeetingHistoryQuestion = "Clear meeting history?"
        static let clearMeetingsConfirm = "Clear meeting history"
        static let goToSetting = "Go to setting"
        static let matchingSettings = "Matching settings"
        static let noMatchingSettingsDetail = "Try another word"
        static let noMatchingSettingsTitle = "No matching settings"
    }

    /// Shared row labels and field placeholders of the settings forms.
    enum Fields {
        static let account = "Account"
        static let anthropicEndpoint = "https://api.anthropic.com"
        static let anthropicModelExample = "claude-3-5-sonnet-20241022"
        static let apiKey = "API key"
        static let apiKeyCommandExample = "e.g. /opt/homebrew/bin/vault print token"
        static let cleanupModel = "Cleanup model"
        static let connection = "Connection"
        static let customModelExample = "custom-model-id"
        static let customModelID = "Custom model ID"
        static let headerName = "Header name"
        static let headerValue = "Value"
        static let language = "Language"
        static let lmStudioURL = "LM Studio URL"
        static let loadedLMStudioModel = "Loaded LM Studio model"
        static let localEndpoint = "http://localhost:8080/v1"
        static let localhostLMStudio = "http://localhost:1234"
        static let localhostOllama = "http://localhost:11434"
        static let microphone = "Microphone"
        static let model = "Model"
        static let ollamaURL = "Ollama URL"
        static let optionalForLocalServers = "Optional for local servers"
        static let optionalModelID = "Optional model ID"
        static let optionalPath = "Optional path"
        static let optionalWorkspaceID = "Optional workspace ID"
        static let provider = "Provider"
        static let qwen35Placeholder = "qwen3.5"
        static let requiredForAnthropic = "Required for Anthropic API"
        static let searchApps = "Search apps…"
        static let selectLoadedLMStudioModel = "Select a loaded LM Studio model"
        static let skAntPlaceholder = "sk-ant-api…"
        static let skPlaceholder = "sk…"
        static let thinking = "Thinking"
        static let workspaceID = "Workspace ID"
        static let workspaceIDDetail = "For keys not scoped to one workspace."
        static let writingModel = "Writing model"
    }

    /// File panel titles, prompts and messages.
    enum Panels {
        static let addPrompt = "Add"
        static let audioClipTitle = "Choose an audio clip"
        static let chooseFolderPrompt = "Choose Folder"
        static let chooseScriptPrompt = "Choose Script"
        static let claudeExecutableTitle = "Choose your existing Claude Code executable"
        static let cotypistChooseAppMessage = "Cotypist won't suggest anything in the apps you choose."
        static let exportFolderTitle = "Choose a folder for exported notes"
        static let hookScriptTitle = "Choose a hook script"
        static let useClaudeCodePrompt = "Use Claude Code"
    }

    /// The Notifications pane.
    enum Notifications {
        static let autoDetectedMeetings = "Auto-detected meetings"
        static let autoDetectedMeetingsDetail = "Detects calls from browser, camera, microphone, or app audio activity."
        static let defaultAction = "Default action"
        static let joinActionChooseTranscribeOnly = "Used in notifications and on Today's upcoming meetings. Joining in another browser? Choose Transcribe only."
        static let joinActionDefault = "Used in notifications and on Today's upcoming meetings."
        static let reminderTiming = "Reminder timing"
        static let scheduledMeetings = "Scheduled meetings"
        static let scheduledMeetingsDetail = "For calendar events with a join link."
        static let whenMeetingStarts = "When a meeting starts"
    }

    /// The Calendar pane.
    enum Calendar {
        static let calendarReminderOnMeetings = "Calendar reminder on Meetings"
        static let calendarReminderOnMeetingsDetail = "Shows a line under the week when no calendar can be read."
        static let calendarSourceDefault = "Calendar account in macOS"
        static let calendarSourceICloud = "iCloud account in macOS Calendar"
        static let calendarSourceOther = "System calendars from macOS"
        static let calendarSourceSubscribed = "Subscribed in macOS Calendar"
        static let chooseCalendarsDetail = "Choose which calendars supply upcoming meetings."
        static let hidden = "Hidden"
        static let included = "Included"
        static let loadingCalendars = "Loading calendars…"
        static let noCalendars = "No calendars on this Mac."
        static let onlyShowEventsWithLink = "Only show events with a meeting link"
        static let upcomingMeetings = "Upcoming meetings"
        static let upcomingMeetingsDetail = "How far ahead to show meetings and check reminders."
        static let yourCalendars = "Your calendars"
    }

    /// The Privacy pane.
    enum Privacy {
        static let historyTitle = "Your history"
        static let openInSystemSettings = "Open in System Settings"
        static let openSystemSettings = "Open System Settings"
        static let permissions = "Permissions"
    }

    /// The Themes card on the Appearance pane.
    enum AppearanceView {
        static let artworkNote = "Themes restyle the meeting overlay artwork only. Settings, lists and every other window keep the app's design roles."
        static let artworkQuality = "Overlay artwork quality"
        static let cannotExport = "This theme cannot be exported."
        static let deleteTheme = "Delete theme"
        static let emptyThemes = "No themes of your own yet. Import a .veiltheme file to add one."
        static let exportButton = "Export…"
        static let exportPanelMessage = "Export this theme as a .veiltheme file"
        static let importButton = "Import…"
        static let importPanelMessage = "Choose a .veiltheme file to import"
        static let inUseBadge = "In use"
        static let themeTier = "Theme tier"
    }

    /// The computer use question card.
    enum ComputerUseQuestion {
        static let answerHeader = "Your answer"
        static let answerPlaceholder = "Or type your answer"
        static let collapseQuestion = "Collapse question"
        static let invalidQuestion = "The clarification question was invalid. Nothing was changed."
        static let submit = "Submit"
    }

    /// The local storage usage row on the General pane.
    enum LocalStorage {
        static let appDataTitle = "App data and downloaded models"
        static let audioCategory = "Meeting audio"
        static let calculating = "Calculating…"
        static let databaseCategory = "Notes, transcripts & app database"
        static let includesSharedCaches = "Includes shared model caches"
        static let measureWarning = "Some files could not be measured. Totals may be incomplete."
        static let modelsCategory = "Downloaded models"
        static let otherCategory = "Other app data"
        static let refreshUsage = "Refresh storage usage"
        static let videoCategory = "Meeting video"
        static let waveformCacheCategory = "Audio waveform cache"
    }

    /// The stats header cards.
    enum StatsHeader {
        static let avgWPM = "avg WPM"
        static let dayStreak = "day streak"
        static let meetings = "meetings"
        static let openMeetingsHint = "Open meeting insights"
        static let openPaceHint = "Open speaking pace insights"
        static let openStreakHint = "Open streak insights"
        static let openWordsHint = "Open word activity insights"
        static let wordsDictated = "words dictated"
    }

    /// The account and sign-in rows of the hosted providers.
    enum Account {
        static let checkAgain = "Check again"
        static let checkingClaudeCode = "Checking Claude Code…"
        static let claudeCodeUnavailable = "Claude Code unavailable"
        static let connectedToClaudeCode = "Connected to Claude Code"
        static let finishSignInInTerminal = "Finish sign-in in Terminal or your browser"
        static let signInWithChatGPT = "Sign in with ChatGPT"
        static let signOut = "Sign out"
        static let signOutOfChatGPT = "Sign out of ChatGPT"
        static let signedIn = "Signed in"
        static let signingIn = "Signing in…"
    }
}
