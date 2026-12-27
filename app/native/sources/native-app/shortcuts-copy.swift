// ───────────────────────────────────────────────────────────────
// MODULE: Shortcuts Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The visible words of the Shortcuts page, grouped by the part that speaks them.
enum ShortcutsCopy {
    static let title = "Shortcuts"
    static let cancel = "Cancel"
    static let clearSearch = "Clear search"
    static let recordsNewHint = "Records a new shortcut"

    enum Alert {
        static let settingFailed = "Setting could not be changed"
        static let ok = "OK"
    }

    enum Reset {
        static let dialogTitle = "Reset all shortcuts?"
        static let resetAll = "Reset all"
        static let message = "This restores shortcuts, delays and options to their defaults."
    }

    enum Filters {
        static let label = "Filter shortcuts"
    }

    enum Empty {
        static let noChangedTitle = "No changed shortcuts"
        static let noChangedDetail = "No global shortcut differs from its default."
        static let noFreeTitle = "No free shortcuts"
        static let noFreeDetail = "Every global shortcut holds a key."
        static let noMatchingTitle = "No matching shortcuts"
        static let noMatchingDetail = "Try the name of an action, its area or its keys."
        static let showAll = "Show all"
    }

    enum Conflict {
        static let replacementTitle = "Replace shortcut"
        static let nextTakenHelp = "Show the next shortcut whose keys are already taken"

        static func replaceFor(_ title: String) -> String { "Replace shortcut for \(title)" }
        static func replaceFor(_ title: String, summary: String) -> String {
            "Replace shortcut for \(title), \(summary)"
        }
        static func showNext(_ summary: String) -> String { "Show next conflict, \(summary)" }
    }

    enum Row {
        static let fixed = "Fixed"
        static let addShortcut = "Add shortcut"
        static let clearHint = "Turns the shortcut off and keeps its stored key"
        static let addHint = "Records a key and turns the shortcut on"

        static func fixedLabel(_ label: String) -> String { "\(label), fixed" }
        static func edit(_ title: String) -> String { "Edit \(title)" }
        static func clearHelp(_ title: String) -> String { "Clear \(title) turns the shortcut off" }
        static func clear(_ title: String) -> String { "Clear \(title)" }
        static func addHelp(_ title: String) -> String { "Add a shortcut for \(title)" }
        static func addLabel(_ title: String) -> String { "Add shortcut for \(title)" }
        static func fixedToast(_ title: String) -> String { "\(title) is a fixed shortcut" }
    }

    enum Detail {
        static let toggleNeeds = "Toggle needs a modifier and another key. Try a different combination, or press Escape."
        static let toggleHold = "Press a modifier and another key to turn on Toggle. Escape cancels and keeps your current setup."
    }

    enum Options {
        static let dictationModeDetail = "Dictation: hold to talk, or press once to start and again to stop"
        static let handsFreeDetail = "Double-tap dictation, Quill or Computer Use to start, and tap again to stop"
        static let resetTitle = "Reset all shortcuts to defaults"
        static let recordingModePrefix = "Recording mode "
        static let handsFreePrefix = "Hands-free mode "
        static let activationDelayPrefix = "Activation delay "
        static let sectionTitle = "Options"
        static let recordingMode = "Recording mode"
        static let handsFreeMode = "Hands-free mode"
        static let activationDelay = "Activation delay"
        static let dictation = "Dictation"
        static let quill = "Quill"
        static let computerUse = "Computer use command"
        static let meetingRecording = "Meeting recording"
        static let reset = "Reset"
        static let captureHelp = "Choose Press to toggle to record a modifier + key shortcut when needed."
        static let ms = "ms"

        static func delayHelp(min: Int, max: Int) -> String {
            "How long to hold the shortcut before it activates (\(min)–\(max) ms)."
        }
    }

    enum Actions {
        static let recordNew = "Record new shortcut"
        static let resetToDefault = "Reset to default"
        static let turnOff = "Turn off"
        static let turnOn = "Turn on"
        static let showFirstConflict = "Show first conflict"
        static let resetAllToDefaults = "Reset all to defaults"
        static let turnOffHandsFree = "Turn off hands-free mode"
        static let turnOnHandsFree = "Turn on hands-free mode"
        static let recordShortcut = "Record shortcut"
    }

    enum Messages {
        static let pushToTalkFeature = "Push to Talk"
        static let pushToTalkOff = "Push to Talk is turned off."
        static let dictationNotEnabled = "Dictation wasn’t enabled during setup."
        static let reviewAccessHelp = "Review access opens the missing permission for this shortcut"
    }

    enum Recorder {
        static let idleHelp = "Click or press Return to record a new shortcut"
        static let saving = "Saving…"
        static let pressNewKeys = "Press new keys…"
        static let pressNewKeysLabel = "Press new keys"
        static let escGlyph = "esc"
        static let escapeHelp = "Escape cancels and keeps the current keys"
        static let cancelRecording = "Cancel recording"
        static let recordingValue = "Recording"
        static let savingValue = "Saving"
        static let fn = "fn"
        static let fnSpaced = "fn "
        static let control = "⌃"
        static let option = "⌥"
        static let shift = "⇧"
        static let command = "⌘"

        static func offValue(_ parts: String) -> String { "\(parts), off" }
    }

    enum DelayField {
        static let label = "Activation delay in milliseconds"
    }
}
