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
        static let deleteFolder = "Delete folder"
        static func deleted(_ name: String) -> String { "Deleted \"\(name)\"" }
        static func notDeleted(_ name: String) -> String { "Couldn't delete \"\(name)\"" }
        static let folderStays = "The folder and its meetings are still there."
        static let templateStays = "The template is still in your list."
        static let voiceSampleDeleted = "Voice sample deleted"
        static let voiceSampleNotDeleted = "Couldn't delete the voice sample"
        static let voiceSampleStays = "The sample is still stored."
        static let today = "Today"
        static let noDate = "No date"
        static let dateAndTime = "Date and time"
        static let calendar = "Calendar"
        static let meetings = "Meetings"
        static let rangeTo = " to "

        static func openCount(_ count: Int) -> String { "\(count) open" }

        static func plusCount(_ count: Int) -> String { "+\(count)" }
    }

    /// The Import meetings sheet and the drop on the Meetings page.
    enum ImportCopy {
        static let title = "Import meetings"
        static let actionTitle = "Import meetings…"
        static let actionSearchTerms = "Import from Granola ZIP CSV Markdown text vtt srt folder"
        static let chooseSubtitle = "A Granola export, or Markdown, text, VTT and SRT files."
        static let dropPrompt = "Drop files or a folder here"
        static let dropHeld = "Let go to add them"
        static let dropHint = "ZIP, CSV, MD, TXT, VTT, SRT or a folder"
        static let chooseFiles = "Choose files…"
        static let addAnother = "Add another…"
        static let previewButton = "Preview meetings"
        static let changeFiles = "Change files"
        static let done = "Done"
        static let finished = "Import finished"
        static let reading = "Reading the files…"
        static let importing = "Importing…"
        static let privacyNote = "Imported meetings stay on this Mac"
        static let exportDisclosure = "How to export from Granola"
        static let exportAccessibility = "How to export from Granola in three steps"
        static let exportOpenTitle = "Open your workspace in Granola"
        static let exportOpenDetail = "From the workspace menu, go to Settings → Profile."
        static let exportRequestTitle = "Request an export"
        static let exportRequestDetail = "Under Export historical data, choose Generate CSV."
        static let exportSelectTitle = "Select your workspaces"
        static let exportSelectDetail = "Choose Generate CSV again to confirm, then wait for the export."
        static let granolaFolder = "Granola"
        static let importedFolder = "Imported"
        static let unfiled = "Unfiled"
        static let granolaHeading = "Granola export"
        static let filesHeading = "Files"
        static let skippedHeading = "Not read"
        static let granolaLimit = "Previewing the first 50 Granola meetings"
        static let untitledDocument = "Untitled document"
        static let titlePlaceholder = "Meeting title"
        static let datePlaceholder = "Date"
        static let check = "Check"
        static let importedBefore = "Imported before"
        static let importThis = "Import this meeting"
        static let dropMixed = "Drop to import these files"
        static let dropRefused = "This file cannot be imported"
        static let nothingFound = "No meetings were found in these files."

        static func removeFile(_ name: String) -> String { "Remove \(name)" }

        static func meetings(_ count: Int) -> String {
            count == 1 ? "1 meeting" : "\(count) meetings"
        }

        static func refused(_ names: [String]) -> String {
            let subject = names.count == 1 ? "\(names[0]) is" : "\(names.count) files are"
            return "\(subject) not a ZIP, CSV, Markdown, text, VTT or SRT file."
        }

        static func importButton(_ count: Int) -> String {
            count == 0 ? "Import meetings" : "Import \(meetings(count))"
        }

        static func summary(found: Int, waiting: Int, before: Int) -> String {
            var parts = ["\(meetings(found)) found"]
            if waiting > 0 { parts.append("\(waiting) \(waiting == 1 ? "needs" : "need") a date") }
            if before > 0 { parts.append("\(before) imported before") }
            return parts.joined(separator: " · ")
        }

        static func landing(_ folders: [String]) -> String {
            if folders.count < 2 { return "Goes into the folder \(folders.first ?? importedFolder)." }
            return "Files go into the folder \(folders[0]), Granola meetings into \(folders[1])."
        }

        static func useTranscript(_ name: String) -> String { "Use the transcript in \(name)" }

        static func useChangeDate(_ date: String) -> String { "Use the file's change date, \(date)" }

        static func dateError(_ example: String) -> String { "Type it like \(example)." }

        static func createdLine(_ created: String, _ workspace: String) -> String {
            "Created \(created) · \(workspace)"
        }

        static func dropInto(_ folder: String) -> String { "Drop to import into \(folder)" }

        static func result(imported: Int) -> String {
            if imported == 0 { return "These meetings are already in \(AppIdentity.displayName)." }
            return "\(meetings(imported)) imported."
        }

        static func nothingImported(_ detail: String) -> String { "Nothing was imported. \(detail)" }

        static func partlyImported(_ count: Int, _ detail: String) -> String {
            "\(meetings(count)) from Granola imported. The files were not. \(detail)"
        }
    }

    /// The dialogs of the Meetings and Folders pages, including their deletion words.
    enum Alerts {
        static let renameMeetingQuestion = "Rename meeting"
        static let meetingTitlePlaceholder = "Meeting title"
        static let rename = "Rename meeting"
        static let newFolderQuestion = "New folder"
        static let folderNamePlaceholder = "Folder name"
        static let create = "Create folder"
        static let newFolderMessage = "This meeting moves into the new folder."

        static func deleteFolderTitle(_ name: String) -> String { "Delete \"\(name)\"?" }

        static func deleteFolderMessage(directMeetings count: Int) -> String {
            guard count > 0 else { return "Removes the folder and keeps its subfolders." }
            let noun = count == 1 ? "meeting" : "meetings"
            return "Removes the folder. \(count) \(noun) in it \(count == 1 ? "moves" : "move") to Unfiled and its subfolders stay."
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
        static let hidePastDays = "Hide past days"
        static let showPastDays = "Show past days"
        static func hiddenDays(_ count: Int) -> String { "\(count) \(count == 1 ? "day" : "days") without meetings hidden" }
        static func hiddenPastDays(_ count: Int) -> String { "\(count) \(count == 1 ? "day" : "days") before today hidden" }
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
