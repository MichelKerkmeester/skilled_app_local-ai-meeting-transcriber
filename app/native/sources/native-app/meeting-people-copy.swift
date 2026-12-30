// ───────────────────────────────────────────────────────────────
// MODULE: Meeting People Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

/// The words of the speaker, participant and contact surfaces, grouped by the surface that shows them.
enum MeetingPeopleCopy {
    /// The rows of confirmed people a re-transcription could not place.
    enum DroppedSpeakerNames {
        static let title = "Not matched after re-transcription"
        static let loadFailed = "Unmatched names could not be loaded."
        static let saveFailed = "That change could not be saved."
        static let dismiss = "Dismiss"
        static let assignToTitle = "Assign to…"
        static let searchSpeakers = "Search speakers…"
        static let searchActions = "Search actions…"
        static let everySpeakerNamed = "Every speaker already has a name"

        static func dismissLabel(_ name: String) -> String { "Dismiss \(name)" }

        static func assignToSpeaker(_ name: String) -> String { "Assign \(name) to a speaker" }

        static func chooseSpeaker(_ name: String) -> String { "Choose which speaker is \(name)" }
    }

    /// The People sheet of a meeting: its list, its participants finder and the add menu.
    enum Participants {
        static let title = "People"
        static let editTitle = "Edit people…"
        static let addTitle = "Add people"
        static let disclosure = "AI may send part of this meeting to your provider."
        static let done = "Done"
        static let addPerson = "Add person"
        static let namePlaceholder = "Name"
        static let cancel = "Cancel"
        static let add = "Add person"
        static let ok = "OK"
        static let close = "Close"
        static let updateFailedTitle = "The people were not updated"
        static let updateFailedMessage = "The meeting keeps the people it had. Try again."
        static let addPersonHelp = "Add someone by name or from Contacts"
        static let nobodyAdded = "Nobody was added yet."
        static let findParticipants = "Find participants"
        static let findingPeople = "Finding people…"
        static let suggested = "Suggested"
        static let hideWhereFound = "Hide where this name was found"
        static let showWhereFound = "Show where this name was found"
        static let shown = "Shown"
        static let hidden = "Hidden"
        static let dismissSuggestion = "Dismiss suggestion"
        static let addAsNewPerson = "Add as new person"
        static let enterAName = "Enter a name…"
        static let chooseFromContacts = "Choose from Contacts…"
        static let createNewContact = "Create new contact…"
        static let noSuggestionsTruncated = "No suggestions found. Only part of this meeting was reviewed."
        static let reviewedPartOnly = "Only part of this meeting was reviewed."
        static let noNewSuggestions = "No new suggestions in the reviewed text."

        static func removeLabel(_ name: String) -> String { "Remove \(name)" }

        static func evidenceLabel(_ name: String) -> String { "Evidence for \(name)" }

        static func addNamedPerson(_ name: String) -> String { "Add \(name)" }

        static func dismissLabel(_ name: String) -> String { "Dismiss \(name)" }

        static func usePerson(_ name: String, email: String?) -> String {
            "Use \(name)\(email.map { " · " + $0 } ?? "")"
        }
    }

    /// The speaker names model and the person picker that assigns a label to a person.
    enum SpeakerAssignment {
        static let namesLoadFailed = "Speaker names could not be loaded."
        static let saveFailed = "That change could not be saved."
        static let cancel = "Cancel"
        static let assign = "Assign"
        static let searchOrAddName = "Search or add a name"
        static let choosePersonHint = "↑ ↓  Choose a person"
        static let peopleLoadFailed = "People could not be loaded."
        static let loadingPeople = "Loading people"
        static let noPeopleYet = "No people yet. Add people to a meeting first."
        static let noOneMatches = "No one matches that search."
        static let nameTaken = "Someone already has that name."
        static let addFailed = "That person could not be added."
        static let selected = "Selected"

        static func meetingCount(_ count: Int) -> String { count == 1 ? "1 meeting" : "\(count) meetings" }

        static func whoIs(_ label: String) -> String { "Who is \(label)?" }

        static func addNamedPerson(_ name: String) -> String { "Add \"\(name)\"" }

        static func addAsNewPerson(_ name: String) -> String { "Add \(name) as a new person" }
    }

    /// The speaker chip above a transcript turn and its picker.
    enum SpeakerChip {
        static let unknownSpeaker = "Unknown speaker"
        static let whoIsThis = "Who is this?"
        static let changeWhoThisIs = "Change who this is"
        static let noSpeaker = "This line names no speaker."
        static let clearName = "Clear name"
        static let namedFromStoredVoice = "Named from a stored voice"

        static func changeNameLabel(_ name: String) -> String { "Speaker \(name), change name" }

        static func speakerLabel(_ title: String) -> String { "Speaker \(title)" }

        static func notPerson(_ name: String) -> String { "Not \(name)" }
    }

    /// The suggestion chips that offer a stored voice's name above the transcript.
    enum SpeakerSuggestions {
        static let use = "Use"
        static let notThisPerson = "Not this person"
        static let knownVoice = "a known voice"
        static let useThisName = "Use this name"

        static func useFor(_ name: String, label: String) -> String { "Use \(name) for \(label)" }

        static func isNot(_ label: String, name: String) -> String { "\(label) is not \(name)" }
    }

    /// The transcript speaker picker's menu, alerts and saved messages.
    enum SpeakerPicker {
        static let thisLine = "This line"
        static let newPersonTitle = "New person…"
        static let lineTitle = "Just this line"
        static let clearTitle = "Clear name"
        static let clearedMessage = "Cleared name"
        static let searchPeople = "Search people"
        static let searchPeoplePlaceholder = "Search people…"
        static let noMatchingPeople = "No matching people"
        static let severalVoicesOnlyThisLine = "Several voices, so this line only"
        static let alreadyNamedOnlyThisLine = "Already named, so this line only"
        static let splitFailed = "This line could not be split from its speaker"
        static let nameNotSaved = "The name could not be saved"
        static let nameNotAdded = "That name could not be added"
        static let severalNamesakes = "Several people have that name, so choose one in the list"
        static let undoFailed = "The name could not be taken back"
        static let undoWhileRecording = "The name stays. Stop the recording before you take it back."

        static func everyLine(of name: String) -> String { "Every line of \(name)" }

        static func savedMessage(subject: String, name: String) -> String { "\(subject) is now \(name)" }

        static func newPersonMessage(isLine: Bool, shownName: String) -> String {
            "Add a person to People and name \(isLine ? "this line" : "every line of \(shownName)") after them."
        }

        static func whoIs(_ speaker: String) -> String { "Who is \(speaker)?" }

        static func chooseWho(_ speaker: String) -> String { "Choose who \(speaker) is" }
    }

    /// The review sheet that compares older recordings with saved voices.
    enum SpeakerBackfillReviewCopy {
        static let title = "Review older meetings"
        static let detail = "Compare the recording with saved voices on this Mac. Names change only when you accept them."
        static let cancel = "Cancel"
        static let startReview = "Start review"
        static let done = "Done"
        static let close = "Close"
        static let undoFailed = "The review could not be undone."
        static let noMeetingReviewed = "No meeting could be reviewed."
        static let noStoredVoiceMatched = "No stored voice matched these meetings."
        static let olderMeetingsLoadFailed = "Older meetings could not be listed."
        static let reviewStopped = "The review stopped: a meeting could not be read."
        static let choiceSaveFailed = "That choice could not be saved."
        static let voiceMemoryOff = "Voice memory is off. Turn it on to review older meetings."
        static let accepted = "Accepted"
        static let rejected = "Rejected"
        static let accept = "Accept"
        static let notThisPerson = "Not this person"
        static let acceptAll = "Accept all"
        static let undoThisReview = "Undo this review"
        static let undoRemovesAccepted = "Undo also removes names you accepted in this review."

        static func countLabel(_ count: Int) -> String {
            switch count {
            case 0: return "No meetings to review"
            case 1: return "1 meeting to review"
            default: return "\(count) meetings to review"
            }
        }

        static func durationLabel(_ seconds: Double) -> String {
            MeetingsListFormatting.recordingLength(seconds) ?? "0s"
        }

        /// A recording's date and length, such as "08.10.2026 · 32m".
        static func meetingDetail(startTime: String, durationSeconds: Double,
                                  timeZone: TimeZone = .current) -> String {
            let standard = ISO8601DateFormatter()
            let fractional = ISO8601DateFormatter()
            fractional.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            let date = standard.date(from: startTime) ?? fractional.date(from: startTime)
            let dateText = date.map { TranscriberDateFormatting.listDate($0, timeZone: timeZone) } ?? startTime
            return dateText + " · " + durationLabel(durationSeconds)
        }

        /// Every detail padded in front to the width of the widest one. A list column sizes itself to
        /// its own value, and one width for all rows lets every long title end at the same place.
        @MainActor
        static func columnDetails(_ details: [String]) -> [String] {
            // The hair space is the narrowest space, so the widths differ by less than a reader sees.
            let pad = "\u{200A}"
            let widths = details.map { TranscriberListColumn.tabularWidth($0) }
            let widest = widths.max() ?? 0
            // A width is rounded up to a whole point and a hair space is narrower than one, so many are
            // measured together.
            let sample = 50
            let room = TranscriberListColumn.tabularWidth(String(repeating: pad, count: sample) + "0")
                - TranscriberListColumn.tabularWidth("0")
            let step = max(room / CGFloat(sample), 0.1)
            return zip(details, widths).map { detail, width in
                String(repeating: pad, count: Int(((widest - width) / step).rounded())) + detail
            }
        }

        static func skippedSummary(_ count: Int) -> String {
            "\(count) skipped: the recording or the transcript could not be used."
        }

        static func progress(done: Int, total: Int) -> String {
            "Meeting \(min(done + 1, total)) of \(total)"
        }

        static func mayBe(_ label: String, _ name: String) -> String { "\(label) may be \(name)" }
    }

    /// The sheet that saves a new person to Contacts.
    enum NewMeetingContactCopy {
        static let title = "New contact"
        static let detail = "Save this person to Apple Contacts and add them to the meeting."
        static let nameHint = "Enter a first or last name"
        static let emailLabel = "Email (optional)"
        static let save = "Save contact"
        static let cancel = "Cancel"
        static let saveFailedTitle = "The contact was not saved"
        static let openSystemSettings = "Open System Settings"
        static let ok = "OK"
        static let close = "Close"
        static let saveFailedMessage = "Nothing was added."
        static let tryAgain = "Try again"
        static let firstName = "First name"
        static let lastName = "Last name"
        static let saving = "Saving to Contacts…"
    }
}
