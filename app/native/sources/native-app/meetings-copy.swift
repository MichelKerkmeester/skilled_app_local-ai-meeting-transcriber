// ───────────────────────────────────────────────────────────────
// MODULE: Meetings Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0

/// The words the Meetings page shows, grouped by the part of the page that draws them.
enum MeetingsCopy {
    /// Words the Meetings page shares across its parts and with other pages.
    enum Shared {
        static let cancel = "Cancel"
        static let delete = "Delete"
        static let today = "Today"
        static let noDate = "No date"
        static let dateAndTime = "Date and time"
        static let calendar = "Calendar"
        static let meetings = "Meetings"
        static let rangeTo = " to "

        static func openCount(_ count: Int) -> String { "\(count) open" }

        static func plusCount(_ count: Int) -> String { "+\(count)" }
    }

    /// The Import from Granola sheet: its header, result, footer, steps and errors.
    enum GranolaImportCopy {
        static let done = "Done"
        static let chooseDifferentFiles = "Choose different files…"
        static let chooseExport = "Choose ZIP or CSV…"
        static let dropPrompt = "Drop the ZIP or CSV here"
        static let dropHeld = "Let go to add it"
        static let dropHint = "From a Granola export"
        static let importFinished = "Import finished"
        static let alreadyHaveExport = "Already have an export? Choose your files below to preview the meetings."
        static let foundPrompt = "found. Check the list, then import."
        static let meetingWord = "meeting"
        static let meetingsWord = "meetings"
        static let importedWord = "imported."
        static let title = "Import from Granola"
        static let previewHeading = "Preview"
        static let previewLimit = "Previewing the first 50 meetings"
        static let untitledDocument = "Untitled document"
        static let processingExport = "Processing export…"
        static let privacyNote = "Imported meetings stay on this Mac"
        static let exportAccessibility = "How to export from Granola in three steps"
        static let exportOpenTitle = "Open your workspace in Granola"
        static let exportOpenDetail = "From the workspace menu, go to Settings → Profile."
        static let exportRequestTitle = "Request an export"
        static let exportRequestDetail = "Under Export historical data, choose Generate CSV."
        static let exportSelectTitle = "Select your workspaces"
        static let exportSelectDetail = "Choose Generate CSV again to confirm, then wait for the export."

        static func subtitle(recordCount: Int, hasReport: Bool) -> String {
            if hasReport { return importFinished }
            if recordCount > 0 {
                let noun = recordCount == 1 ? meetingWord : meetingsWord
                return "\(recordCount) \(noun) \(foundPrompt)"
            }
            return alreadyHaveExport
        }

        static func result(imported: Int) -> String {
            if imported == 0 { return "These meetings are already in \(AppIdentity.displayName)." }
            let noun = imported == 1 ? meetingWord : meetingsWord
            return "\(imported) \(noun) \(importedWord)"
        }

        static func importRecords(_ count: Int) -> String {
            let noun = count == 1 ? meetingWord : meetingsWord
            return "Import \(count) \(noun)"
        }

        static func createdLine(_ created: String, _ workspace: String) -> String {
            "Created \(created) · \(workspace)"
        }

        static func nothingImported(_ detail: String) -> String {
            "Nothing was imported. \(detail)"
        }
    }

    /// The dialogs of the Meetings and Folders pages, including their deletion words.
    enum Alerts {
        static let renameMeetingQuestion = "Rename meeting"
        static let meetingTitlePlaceholder = "Meeting title"
        static let rename = "Rename"
        static let newFolderQuestion = "New folder"
        static let folderNamePlaceholder = "Folder name"
        static let create = "Create"
        static let newFolderMessage = "Create a new folder and move this meeting into it."

        static func deleteFolderTitle(_ name: String) -> String { "Delete \"\(name)\"?" }

        static func deleteFolderMessage(directMeetings count: Int) -> String {
            guard count > 0 else { return "This folder will be permanently removed. Subfolders will be kept." }
            let noun = count == 1 ? "meeting" : "meetings"
            return "\(count) \(noun) in this folder will be moved to Unfiled. Subfolders will be kept."
        }

        static let renameRefusedToast = "Not saved"

        static func renamedToast(_ title: String) -> String { "Renamed to \(title)" }

        static func renameToast(stored: Bool, title: String) -> String {
            stored ? renamedToast(title) : renameRefusedToast
        }

        static func deletedToast(_ title: String) -> String { "Deleted \(title)" }

        static let filesLeftTitle = "Some meeting files are left"

        static func recordingCleanupLeftMessage(_ detail: String) -> String {
            "The meeting is deleted, but its recording could not be removed from the app's data folder. \(AppIdentity.displayName) tries again when it starts and when meeting history is cleared. \(detail)"
        }

        static let discardRowFailedMessage = "Processing was stopped, but the meeting could not be removed from Meetings. Its recording stays with it so you can delete it there."

        static func discardRecordingLeftMessage(_ detail: String? = nil) -> String {
            let suffix = detail.map { " \($0)" } ?? ""
            return "Processing was stopped and the meeting was deleted, but its recording could not be removed. It will be tried again.\(suffix)"
        }

        static func discardRecordingKeptForOtherMessage(_ path: String) -> String {
            "Processing was stopped. The recording at \(path) is still used by another meeting, so it was kept."
        }

        static let keepNotesRowFailedMessage = "Processing was stopped, but your written notes could not be kept in a note-only meeting. The meeting and its recording stay in Meetings so you can delete it there."

        static func keepNotesRecordingLeftMessage(_ detail: String? = nil) -> String {
            let suffix = detail.map { " \($0)" } ?? ""
            return "Processing was stopped and your written notes were kept, but the recording could not be removed. It will be tried again.\(suffix)"
        }
    }

    /// The bar of the reading views: its view switch, filter chip, search and menu.
    enum Controls {
        static let view = "View"
        static let viewSwitchHelp = "View: desk, cards or timeline (⌃⌘4, ⌃⌘5, ⌃⌘6)"
        static let pickDates = "Pick dates…"
        static let filterMeetings = "Filter meetings"
        static let filterMeetingsHelp = "Sort and choose which meetings to show"
        static let filter = "Filter"

        static func removeFilter(_ title: String) -> String { "Remove filter \(title)" }
    }

    /// The reading area beside a meeting list and its copy summary button.
    enum Reading {
        static let summary = "Summary"
        static let decisions = "Decisions"
        static let actionItems = "Action items"
        static let noNotesYet = "No notes yet."
        static let details = "Details"
        static let copied = "Copied"

        static func copySummaryHelp(_ title: String, shortcut: String) -> String {
            "\(title) (\(shortcut))"
        }
    }

    /// The controls of the week strip.
    enum Week {
        static let previousWeek = "Previous week"
        static let nextWeek = "Next week"
        static let hideEmptyDays = "Hide empty days"
        static let showAllDays = "Show all days"
        static func hiddenDays(_ count: Int) -> String { "\(count) \(count == 1 ? "day" : "days") without meetings hidden" }
    }

    /// The next meeting line of the Today band and its capture mode controls.
    enum TodayLine {
        static let upNext = "Up next"
        static let captureMode = "Capture mode"
        static let chooseHowCaptured = "Choose how the next meeting is captured"

        static func upcomingRange(_ start: String, _ end: String) -> String {
            "\(upNext) · \(start)\(MeetingsCopy.Shared.rangeTo)\(end)"
        }

        static func upcomingStart(_ start: String) -> String { "\(upNext) · \(start)" }

        static func upNextLabel(_ start: String) -> String { "\(upNext), \(start)" }

        static func moreToday(_ count: Int) -> String { "\(count) more today" }

        static func joinHelp(_ action: String, shortcut: String) -> String {
            "\(action) (\(shortcut))"
        }

        static func captureHelp(_ title: String) -> String {
            "\(title). \(chooseHowCaptured)"
        }
    }

    /// The Today band: its cards, header, timeline, finished rows and calendar access row.
    enum TodayOverview {
        static let recording = "Recording"
        static let comingUp = "Coming up"
        static let notesReady = "Notes ready"
        static let processing = "Processing"
        static let noteStatus = "Note"
        static let failed = "Failed"
        static let interrupted = "Interrupted"
        static let nextPrefix = "Next: "
        static let next = "Next"
        static let stop = "Stop"
        static let stopRecording = "Stop recording"
        static let nothingTodayYet = "Nothing today yet"
        static let nothingRecordedToday = "Nothing recorded today"
        static let noMoreMeetingsToday = "No more meetings today"
        static let noMeetings = "No meetings"
        static let addToMeetings = "Add to meetings"
        static let openMeeting = "Open meeting"
        static let earlierHours = "Earlier hours"
        static let laterHours = "Later hours"
        static let todayStripHeight = "Today strip height"
        static let hideAccessNotice = "Hide. Settings, Meetings turns it back on"
        static let selectSentence = "Select a meeting to see it below"
        static let searchModelsPlaceholder = "Search models…"
        static let searchModels = "Search models"
        static let noMatchingModels = "No matching models"
        static let calendarAccessNotGiven = "Calendar access has not been given"
        static let calendarAccessAddOnly = "Calendar access only allows adding events"
        static let calendarAccessOff = "Calendar access is off"
        static let allowAccess = "Allow access"
        static let openSystemSettings = "Open System Settings"
        static let tomorrowWord = "tomorrow"

        static func recordedCount(_ count: Int) -> String { "\(count) recorded" }

        static func liveCount(_ count: Int) -> String { "\(count) live" }

        static func interruptedCount(_ count: Int) -> String { "\(count) interrupted" }

        static func upcomingCount(_ count: Int) -> String { "\(count) to come" }

        static func moreAtTime(_ count: Int) -> String { "\(count) more at this time" }

        static func liveTime(_ clock: String) -> String { "live \(clock)" }

        static func pausedTime(_ start: String, _ clock: String) -> String { "\(start) · \(clock)" }

        static func liveClockTime(_ start: String, _ clock: String) -> String { "\(start) · live \(clock)" }

        static func recordedTime(_ start: String, _ duration: String) -> String { "\(start) · \(duration)" }

        static func timeRange(_ start: String, _ end: String) -> String {
            "\(start)\(MeetingsCopy.Shared.rangeTo)\(end)"
        }

        static func calendarHelp(_ shortcut: String) -> String {
            "\(MeetingsCopy.Shared.calendar) (\(shortcut))"
        }

        static func tomorrowTime(_ time: String) -> String { ", \(tomorrowWord) \(time)" }

        static func laterTime(_ date: String, _ time: String) -> String { ", \(date) \(time)" }

        static func hourLabel(_ hour: Int) -> String { "\(hour):00" }

        static func joinCommandHelp(_ label: String) -> String { "\(label) (Command-T)" }
    }
}
