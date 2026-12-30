// ───────────────────────────────────────────────────────────────
// MODULE: People Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The visible words of the People page and the person panel, grouped by the part that speaks them.
enum PeopleCopy {
    static let people = "People"
    static let details = "Details"
    static let cancel = "Cancel"
    static let save = "Save"
    static let edit = "Edit"
    static let ok = "OK"
    static let close = "Close"
    static let done = "Done"
    static let tryAgain = "Try again"
    static let add = "Add"
    static let addField = "Add field"
    static let deleteSample = "Delete sample"
    static let forgetVoice = "Forget voice"
    static let forgetAllVoices = "Forget all voices"

    enum Empty {
        static let title = "No people yet"
        static let detail = "Name a speaker in a meeting to keep a voice sample on this Mac."
        static let unnamedMeetingTitle = "Review unnamed speakers"
        static let commandHelp = "An agent can name speakers too, with transcriber-cli speakers assign."
        static let voiceMemoryOffTitle = "Voice memory is off"
        static let voiceMemoryOffDetail = "Turn on Remember voices in Settings, under Meetings, to keep voice samples."
    }

    enum List {
        static let searchPlaceholder = "Search people or emails…"
        static let searchLabel = "Search people"
        static let searchShort = "Search"
        static let scopeTitle = "People scope"
        static let scopeHelp = "Show everyone, named voices or unnamed voices"
        static let loadFailedTitle = "Voices could not be loaded"
        static let loadFailedDetail = "They are still on this Mac, and nothing was changed."
        static let loading = "Loading people"
        static let needsNameTitle = "Needs a name"
        static let needsNameNote = "Play a sample to identify the speaker"
        static let taskCouldNotBeTicked = "The task could not be ticked"
        static let noMeetingsToAskAbout = "No meetings to ask about"
        static let noVoiceSampleToPlay = "No voice sample to play"
        static let detailsSaved = "Details saved"
        static let voiceForgotten = "Voice forgotten"
        static let merged = "Merged"
        static let missingRecordingNote = "No kept recording is known to hold this sample, so it cannot play."
        static let unreadableRecordingNote = "The recording of this meeting could not be read."
        static let emptyRangeNote = "This sample has no playable range in the recording."
        static let couldNotStartNote = "The sound output could not start, so this sample cannot play."
        static let defaultPersonName = "the person before"
        static let nameVoice = "Name voice"
        static let playSample = "Play sample"
        static let stopSample = "Stop sample"
        static let closeCard = "Close card"
        static let rename = "Rename"
        static let mergeWith = "Merge with"
        static let openAMeeting = "Open a meeting"
        static let askAboutMeetings = "Ask about meetings"
        static let reviewOlderMeetings = "Review older meetings…"
        static let voiceSettings = "Voice settings and calibration…"
        static let forgetAllVoicesAction = "Forget all voices…"

        static func unnamedLimit(_ limit: Int) -> String {
            "Showing the \(limit) most recent unnamed voices."
        }
        static func renameToast(_ name: String) -> String { "Renamed to \(name)" }
        static let emailCleared = "Email cleared"
        static func emailSet(_ email: String) -> String { "Email set to \(email)" }
        static func detailsNotSaved(name: String, reason: String) -> String {
            "Details of \(name) were not saved. \(reason)"
        }
        static func noteNotSaved(name: String, reason: String) -> String {
            "The note about \(name) was not saved. \(reason)"
        }
        static func detailsContext(_ name: String) -> String { "\(name) · Details" }
    }

    /// The words of the People table cells and rows.
    enum Table {
        static let name = "Name"
        static let email = "Email"
        static let openMeetingToName = "Open meeting to name"
        static let oneMeeting = "1 meeting"

        static func source(_ source: String) -> String { "Source \(source)" }
        static func lastMet(_ date: String) -> String { "Last met \(date)" }
        static func jobTitleAndCompany(_ subtitle: String) -> String { "Job title and company \(subtitle)" }
        static func contactsNameHelp(_ name: String) -> String { "\(name). This name comes from Contacts." }
        static func renameHelp(_ name: String, note: String) -> String { "\(name). \(note)" }
        static func contactsNameLabel(_ name: String) -> String { "\(name), name from Contacts" }
        static func emailLabel(_ address: String) -> String { "Email \(address)" }
        static func fieldError(field: String, message: String) -> String { "\(field) error: \(message)" }
        static func playSampleOf(_ label: String) -> String { "Play sample of \(label)" }
        static func stopSampleOf(_ label: String) -> String { "Stop sample of \(label)" }
        static func meeting(_ title: String) -> String { "Meeting \(title)" }
    }

    enum Dialog {
        static let contactNameDefault = "This name"
        static let forgetVoiceDefaultName = "this person"
        static let deleteSampleTitle = "Delete this voice sample?"
        static let mergeTitle = "Merge these people?"
        static let forgetAllTitle = "Forget all voices?"
        static let forgetAllMessage = "Deletes every stored voice sample, automatic speaker name and rejection on this Mac. Names you confirmed, meetings, people and transcripts stay."
        static let forgetVoiceMessage = "Deletes every stored voice sample of this person and the automatic speaker names and rejections that came with them. Names you confirmed and transcripts stay as they are."
        static let deleteSampleMessage = "The meeting and its transcript stay as they are."

        static func contactNameTitle(_ name: String) -> String { "\(name) comes from Contacts" }
        static func contactNameMessage(app: String) -> String {
            "Change the name in Contacts. \(app) takes it the next time this person is added to a meeting."
        }
        static func forgetVoiceTitle(_ name: String) -> String { "Forget the voice of \(name)?" }
        static func mergeAs(_ name: String) -> String { "Merge as \(name)" }
        static func mergeBase(contact: Bool, evidence: String) -> String {
            let source = contact ? "Both come from the same contact." : "Both use \(evidence)."
            return "\(source) Their meetings, voices and email addresses are combined, and you can undo the merge from People in Meetings."
        }
    }

    enum Settings {
        static let speakerNames = "Speaker names"
        static let switchesInSettings = "These switches are in Settings, under Meetings."
        static let openSettings = "Open Settings"
        static let importTranscriptHint = "Imports an audio file as a meeting transcript"
        static let unnamedSpeakersHint = "Opens a meeting whose speakers still need names"
        static let olderMeetings = "Older meetings"
        static let reviewOlderMeetings = "Review older meetings"
        static let reviewButton = "Review…"
        static let undoLastReview = "Undo last review"
        static let undoLastReviewDetail = "Removes the names the last review wrote, including the ones you accepted, and drops the rejections it recorded."
        static let undo = "Undo"
        static let undoFailed = "The review could not be undone."
        static let calibration = "Calibration"
        static let currentThresholdNote = "The row marked Current is the automatic naming threshold. Rates count samples, never names."
        static let voiceData = "Voice data"
        static let storedVoices = "Stored voices"
        static let storedVoicesDescription = "Every voice sample, automatic speaker name and rejection on this Mac. Names you confirmed, meetings and transcripts stay when you forget them."
        static let thresholdHeader = "Threshold"
        static let rightHeader = "Right"
        static let wrongHeader = "Wrong"
        static let noNameHeader = "No name"
        static let current = "Current"

        static func calibrationSummary(samples: Int, meetings: Int) -> String {
            "From \(samples) confirmed samples in \(meetings) meetings. Each meeting is held out once and named from the others, so the rates show how each threshold would name a new meeting."
        }
    }

    /// The words of the question asked before changed words are left behind.
    enum Leave {
        static let title = "Leave this draft?"
        static let keepEditing = "Keep editing"
        static let discardChanges = "Discard changes"
        static let discardToContinue = "Discard your changes to continue."

        static func prompt(destination: String?) -> String {
            guard let destination, !destination.isEmpty else { return discardToContinue }
            return "Discard your changes to open \(destination)."
        }
        static func discarded(_ name: String) -> String { "Unsaved changes to \(name) were discarded" }
    }

    enum Panel {
        static let cardTab = "Card"
        static let detailsTab = "Details"
        static let timelineTab = "Timeline"
        static let voiceTab = "Voice"
        static let readFailed = "This person could not be read."
        static let talkTime = "Talk time"
        static let together30Days = "Together, 30 days"
        static let noOpenTasks = "No open tasks."
        static let recentMeetings = "Recent meetings"
        static let noMeetingsYet = "No meetings yet"
        static let note = "Note"
        static let addANote = "Add a note"
        static let noteHint = "Opens the note for editing"
        static let editNote = "Edit note"
        static let notMeasuredDash = "–"
        static let notMeasuredSpoken = "not measured"
        static let opensMeeting = "Opens the meeting"
        static let loadingVoiceSamples = "Loading voice samples"
        static let playVoiceSample = "Play the voice sample"
        static let stopVoiceSample = "Stop the voice sample"
        static let deleteVoiceSample = "Delete the voice sample"
        static let untitledMeeting = "Untitled meeting"
        static let zeroDuration = "0"
        static let meetingWord = "meeting"

        static func viewsOf(_ name: String) -> String { "Views of \(name)" }
        static func openWith(_ name: String) -> String { "Open with \(name)" }
        static func noteAbout(_ name: String) -> String { "Note about \(name)" }
        static func noteAbout(_ name: String, note: String) -> String { "Note about \(name): \(note)" }
        static func addNoteAbout(_ name: String) -> String { "Add a note about \(name)" }
        static func from(_ source: String) -> String { "From \(source)" }
        static func figureLabel(_ label: String, _ value: String) -> String {
            "\(label), \(value == notMeasuredDash ? notMeasuredSpoken : value)"
        }
        static func samplePlayLabel(playing: Bool, meeting: String) -> String {
            "\(playing ? "Stop" : "Play") sample from \(meeting)"
        }
        static func deleteSampleFrom(_ meeting: String) -> String { "Delete sample from \(meeting)" }
        static let panelWidth = "Person panel width"

        static func openTasksLine(_ count: Int) -> String {
            let words = ["One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten"]
            let number = count <= words.count ? words[count - 1] : "\(count)"
            return "\(number) \(count == 1 ? "task" : "tasks") still open"
        }
    }

    /// The words of the Timeline tab: its search, its jumps and its weeks.
    enum Timeline {
        static let searchPlaceholder = "Search meetings…"
        static let searchLabel = "Search meetings"
        static let thisMonth = "This month"
        static let lastMonth = "Last month"
        static let lastYear = "Last year"
        static let chooseMonth = "Choose a month"
        static let noMeetingsThisMonth = "No meetings this month."
        static let noMeetingsLastMonth = "No meetings last month."
        static let noMeetingsLastYear = "No meetings last year."
        static let noDate = "No date"

        static func noMeetingsInMonth(_ month: String) -> String { "No meetings in \(month)." }
        static func noMatch(_ query: String) -> String { "No meetings match “\(query)”." }
        static func week(_ number: Int) -> String { "Week \(number)" }
        static func meetingCount(_ count: Int) -> String {
            "\(count) \(count == 1 ? "meeting" : "meetings")"
        }
    }

    enum DetailsTab {
        static let privacyLine = "Only on this Mac. You fill this in, the app never guesses it."
        static let storageLine = "Stored like your meetings, so a program that runs as you, such as an agent in the Terminal page, can read it."
        static let unavailableLine = "Details are not available on this Mac right now."
        static let loading = "Loading details"
        static let work = "Work"
        static let personal = "Personal"
        static let contact = "Contact"
        static let jobTitle = "Job title"
        static let company = "Company"
        static let department = "Department"
        static let worksWithYouSince = "Works with you since"
        static let location = "Location"
        static let age = "Age"
        static let gender = "Gender"
        static let pronouns = "Pronouns"
        static let languages = "Languages"
        static let email = "Email"
        static let phone = "Phone"
        static let editDetails = "Edit details"
        static let departmentChoices = "Department choices"
        static let timeZone = "Time zone"
        static let searchTimeZones = "Search time zones…"
        static let searchLanguages = "Search languages…"
        static let searchActions = "Search actions…"
        static let label = "Label"
        static let fieldLabel = "Field name"
        static let value = "Value"
        static let newField = "new field"
        static let removeField = "Remove field"
        static let month = "Month"
        static let year = "Year"
        static let chosen = "Chosen"
        static let noDepartments = "No departments typed yet"
        static let notSetAccessibility = "not set"
        static let chooseBirthdayHelp = "Choose a birthday from a calendar"
        static let chooseBirthdayLabel = "Choose a birthday"

        static func said(_ label: String, _ value: String?) -> String {
            value.map { "\(label), \($0)" } ?? "\(label), not set"
        }
        static func rest(_ text: String) -> String { "· \(text)" }
        static func local(_ text: String) -> String { "· \(text) local" }
        static func notCarriedOver(label: String, value: String, kept: String) -> String {
            "Not carried over: \(label) \(value). Kept: \(kept)."
        }
        static func asKept(_ name: String) -> String { "As \(name):" }
        static func fieldValue(label: String) -> String { "Field value for \(label)" }
        static func removeFieldLabel(_ label: String) -> String { "Remove field \(label)" }
        static func removeFieldQuestion(_ label: String) -> String {
            "Remove \(label)? The words go when you save."
        }
        static func removedField(_ label: String) -> String { "Removed \(label)" }
        static let undoRemove = "Undo"
        static let keepField = "Keep field"
    }
}
