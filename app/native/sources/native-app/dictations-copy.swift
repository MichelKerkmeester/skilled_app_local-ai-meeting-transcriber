// ───────────────────────────────────────────────────────────────
// MODULE: Dictations Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The visible words of the Dictations page and the activity list it shares, grouped by the
/// part that speaks them.
enum DictationsCopy {
    static let pageTitle = "Dictations"
    static let footerDetail = "No dictations yet"
    static let cancel = "Cancel"
    static let delete = "Delete"
    static let copied = "Copied"
    static let dateRange = "Date range"

    enum Empty {
        static let firstTimeTitle = "Dictate into any text field"
        static let firstTimeDetail = "Place your cursor where you want the text."
        static let changeShortcut = "Change shortcut"
        static let filteredMissTitle = "No dictations match these filters"
        static let filteredMissDetail = "Clear the filters to see every dictation."
        static let clearFilters = "Clear filters"
        static let searchingTitle = "No matching dictations"
        static let oneDictation = "the one dictation"
        static let everyDictation = "every dictation"
        static func allDictations(_ count: Int) -> String { "all \(count) dictations" }
        static func noMatchFor(_ term: String) -> String { "No dictations match \u{201C}\(term)\u{201D}" }
        static func clearSearchDetail(_ scope: String) -> String { "Clear the search to see \(scope)." }
        static let clearSearch = "Clear search"
        static let microphoneTitle = "Microphone access is off"
        static let microphoneDetail = "Allow Microphone access in System Settings to dictate into any text field."
        static let openMicrophoneSettings = "Open Microphone settings"
        static let shortcutTitle = "No dictation shortcut"
        static let shortcutDetail = "Set a dictation shortcut in Shortcuts to start dictating from any app."
        static let openShortcuts = "Open Shortcuts"

        enum Gesture {
            static let press = "Press"
            static let hold = "Hold"
            static let toggleSuffix = "and press again to stop."
            static let holdSuffix = "and speak. Release to insert."
        }
    }

    enum Search {
        static let placeholder = "Search dictations…"
        static let loadingLabel = "Searching dictations"
        static let failedTitle = "Dictations could not be searched"
        static let retryTitle = "Try again"
        static let failedMessage = "Your dictations are still saved. Try the search again."
    }

    enum VoiceNote {
        static let record = "Record voice note"
        static let stop = "Stop voice note"
    }

    enum Row {
        static let original = "Original"
        static let stop = "Stop"
        static let playSound = "Play sound"
        static let stopSound = "Stop sound"
        static let copy = "Copy"
        static let copyHelp = "Copy this dictation"
        static let improve = "Improve"
        static let improveHelp = "Improve writing with a model"
        static let intoNote = "Into a note"
        static let noteHelp = "Make a note from this dictation"
        static let hideOriginal = "Hide original"
        static let showOriginal = "Show original"
        static let undo = "Undo"
        static let undoLabel = "Undo improvement"
    }

    enum Actions {
        static let soundMissing = "Sound is no longer kept"
        static let soundUnreadable = "Sound could not be played"
        static let improveWriting = "Improve writing"
        static let improved = "Dictation improved"
        static let replacementMismatch = "Dictation changed. Nothing was replaced."
        static let improvementUndone = "Improvement undone"
        static let noOriginal = "No original text to restore"
        static let noteMade = "Note made"
        static let noteFailed = "Note could not be made"
        static let askAboutDictations = "Ask about dictations"
        static let openInsights = "Open insights"
        static let wordActivityHelp = "Open word activity in Insights"
        static let wordActivityHint = "Opens word activity in Insights"
        static let wordActivityShortcutHint = "Opens the dictation shortcut in Shortcuts"
        static let copyText = "Copy text"
    }

    enum Consent {
        static let hostedTitle = "Use a hosted model for Improve?"
        static func useLabel(_ label: String?) -> String { "Use \(label ?? "the provider")" }
        static let useLocal = "Use a model on this Mac"
        static func improveMessage(_ label: String?) -> String {
            "Improve sends this dictation's text to \(label ?? "the provider you set"). Nothing is sent until you choose."
        }
        static let anotherNoteTitle = "Make another note from this dictation?"
        static let anotherNote = "Make another note"
        static let anotherNoteMessage = "This dictation already became a note. Making another one creates a second note with the same text."
    }

    enum Failed {
        static let noticeTitle = "Recordings to recover"
        static let noticeMessage = "Failed recordings stay on this Mac until recovered or discarded. Retry uses your selected local model and saves text to history."
        static let discardTitle = "Discard this failed recording?"
        static let discardRecording = "Discard recording"
        static let expanded = "Expanded"
        static let collapsed = "Collapsed"
        static let recovering = "Recovering"
        static let retryLocally = "Retry locally"
        static let discard = "Discard…"
        static let partialTitle = "Available transcript (may be incomplete)"
        static let reveal = "Show recording in Finder"
    }

    enum Formatting {
        static let setStyleNote = "Set a writing style for each app."
        static let mostUsedApps = "Most-used apps"
        static let mostUsedNote = "Based on your last 30 days of dictation."
        static let addApp = "Add app…"
        static let usageFailed = "App usage couldn't be loaded. You can still choose any installed app."
        static let chooseApp = "Choose an app to customize its formatting."
        static let templateLabel = "Template"
        static let preview = "Preview"
        static let capitalization = "Capitalization"
        static let capitalizationDetail = "Lowercase includes names, acronyms and links."
        static let finalPeriod = "Final period"
        static let finalPeriodDetail = "Removing the final period keeps other punctuation."
        static let saveAsTemplate = "Save as template…"
        static let customizeStyle = "Customize style"
        static let removeApp = "Remove app"
        static func removeFormattingFor(_ app: String) -> String { "Remove formatting for " + app }
        static let custom = "Custom"
        static func dictations(_ count: Int) -> String { "\(count) dictations" }
        static let lowercaseChatSuggestion = " · Try lowercase chat"
        static let customize = "Customize"
        static func customizeIn(_ app: String) -> String { "Customize dictation in " + app }
        static let dismissSuggestion = "Dismiss suggestion"
        static func dismissSuggestionFor(_ app: String) -> String { "Dismiss suggestion for " + app }
        static let removingTemplateNote = "Removing a template keeps the formatting already applied to apps."
        static let remove = "Remove"
        static func removeTemplate(_ name: String) -> String { "Remove template " + name }
        static func myTemplates(_ count: Int) -> String { "My templates (\(count))" }
        static let unchangedDetail = "Keep the original formatting. Apps using Original do not need a saved rule."
        static let lowercaseChatDetail = "Lowercase messages with no final period. Keeps questions, exclamations and ellipses."
        static let noFinalPeriodDetail = "Keep capitalization and drop the final period for a lighter chat style."
        static let defaultDetail = "Use lowercase while keeping punctuation."
        static let footnote = "Formatting changes capitalization and punctuation, not wording or tone. Browser rules apply to every website."
        static let activeFootnote = "Starting dictation in a formatted app delays insertion until you stop, using the receiving app’s rule. Sessions started elsewhere stay live and keep their original formatting, even if you switch apps."
        static let sheetTitle = "Save a writing template"
        static let sheetDetail = "Reuse this style in other apps. Each app keeps its own copy of the formatting."
        static let templateName = "Template name"
        static let saveTemplate = "Save template"
        static let setupTitle = "Your words, formatted for each app"
        static let setupDetail = "Prefer lowercase messages or fewer final periods? Set up formatting for your most-used apps."
        static let setUp = "Set up app formatting"
        static let skip = "Skip"
    }

    enum Sound {
        static let keepLabel = "Keep dictation sound"
        static func keepDescription(_ perMinute: String) -> String {
            "About \(perMinute) per minute spoken. The sound stays on this Mac and is left out of backups."
        }
        static func kept(_ size: String) -> String { "\(size) kept" }
        static let deleteKept = "Delete kept sound"
        static let deleteKeptHelp = "Delete every kept dictation sound file"
        static let deleteTitle = "Delete kept dictation sound?"
        static let deleteMessage = "Every kept dictation sound file will be deleted. This cannot be undone."
    }

    enum Activity {
        static let conversationCaret = "conversation"
        static let fullDictationCaret = "full dictation"
        static let conversationUnavailable = "Conversation unavailable"
        static let loadingConversation = "Loading conversation…"
        static let questionUnavailable = "Question transcript unavailable"
        static let copyAnswer = "Copy answer"
        static let traceCopied = "Trace copied"
        static let dictationDeleted = "Dictation deleted"
        static let dictationDeleteFailedTitle = "Couldn't Delete Dictation"
        static let removedFromActivity = "Removed from activity"
        static let activityRemoveFailedTitle = "Couldn't Remove from Activity"
        static let conversationDeleted = "Conversation deleted"
    }
}
