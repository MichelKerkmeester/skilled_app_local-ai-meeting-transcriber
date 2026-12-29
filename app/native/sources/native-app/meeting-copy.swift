// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The words the meeting pages say, grouped by the part that speaks them.
enum MeetingCopy {
    /// One line for the floating recorder and the notch panel, which have no room for a whole warning.
    enum ShortWarning {
        static let lowDiskSpace = "Disk almost full"
        static let recordingStopped = "Audio recording stopped"
        static let recordingFull = "Audio recording is full"
        static let callAudioLost = "Call audio is lost"
        static let microphoneMissing = "No microphone audio"
        static let microphoneSilent = "Microphone is silent"
        static let callAudioSilent = "No call audio heard"
        static let callAudioUnavailable = "Call audio not recorded"
    }

    /// The words of a meeting that is starting, failing to start or missing its call side.
    enum Start {
        static let startingTitle = "Starting"
        static let startingMessage = "Nothing is recorded yet."
        /// The words of the banner over the list while something is on its way. An import records
        /// nothing, so it is not called a meeting that starts.
        static func banner(isImporting: Bool) -> (title: String, message: String, cancelHelp: String) {
            isImporting
                ? ("Importing audio", "The transcript follows.", "Cancel import")
                : (startingTitle, "Meeting transcription will start shortly.", "Cancel meeting preparation")
        }
        static let startQuestion = "Answer the macOS question to start recording. Nothing is recorded yet."
        static let microphoneQuestion = "macOS asks if the microphone may be used. Recording starts after your answer."

        static let failureTitle = "Recording did not start"
        static let retryTitle = "Try again"
        static let permissionsTitle = "Open permissions"
        static let microphoneOnlyTitle = "Record with the microphone only"
        static let releasing = "The audio device is still closing. You can try again in a moment."

        static func microphoneRefusedMessage(_ displayName: String) -> String {
            "macOS does not let \(displayName) use the microphone."
        }

        static func startMessage(_ status: MeetingCaptureStatus) -> String {
            status.isQuestionOpen ? startQuestion : startingMessage
        }

        /// The note over a running recording, nil when both sides are recorded or only one is wanted.
        /// A paused meeting records nothing, so the note does not say that the microphone does.
        /// It leaves the microphone out while that has a warning of its own.
        static func systemAudioNote(_ status: MeetingCaptureStatus, isPaused: Bool,
                                    microphoneIsHeard: Bool = true) -> (title: String, message: String)? {
            let recording = isPaused || !microphoneIsHeard ? "" : " Your microphone is recording."
            let permission = "check the system audio permission, then try again."
            switch status.systemAudio {
            case .notUsed, .joined:
                return nil
            case .starting where status.isQuestionOpen:
                return ("System audio waits for your answer",
                        "Answer the macOS question to add the other side of the call." + recording)
            case .starting:
                return ("System audio is not there yet",
                        "It joins as soon as it is ready." + recording)
            case .silent:
                return ("No system audio heard yet",
                        "If others \(isPaused ? "were" : "are") speaking, " + permission + recording)
            case .unavailable where status.needsSystemAudioPermission:
                return ("System audio could not start", "To add the other side of the call, " + permission + recording)
            case .unavailable:
                return ("System audio could not start", "Try again to add the other side of the call." + recording)
            }
        }

        /// The cause of a failed start in one sentence.
        static func cause(of error: Error) -> String { parts(of: error).cause }

        /// The rest of what the error says, nil when the cause is all of it.
        static func nextStep(of error: Error) -> String? { parts(of: error).nextStep }

        /// An error without words of its own only yields a system text with a code. A model or a file can
        /// fail a start as well as the microphone, so such an error names no cause that is not known.
        private static func parts(of error: Error) -> (cause: String, nextStep: String?) {
            let plain = error as NSError
            var own = (error as? LocalizedError)?.errorDescription ?? plain.userInfo[NSLocalizedDescriptionKey] as? String
            // Files and damaged data keep their words outside the error's own dictionary.
            if own == nil, error is DecodingError || [NSCocoaErrorDomain, NSPOSIXErrorDomain].contains(plain.domain) {
                own = error.localizedDescription
            }
            let text = (own ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
            guard !text.isEmpty else { return ("The recording could not start.", nil) }
            var end = text.endIndex
            text.enumerateSubstrings(in: text.startIndex..., options: .bySentences) { _, range, _, stop in
                end = range.upperBound
                stop = true
            }
            let sentence = text[..<end].trimmingCharacters(in: .whitespacesAndNewlines)
            let rest = text[end...].trimmingCharacters(in: .whitespacesAndNewlines)
            return (sentence.last.map { ".!?".contains($0) } == true ? sentence : sentence + ".", rest.isEmpty ? nil : rest)
        }

        /// Why a meeting could not be written down, without the words of the database.
        static func storeFailure(_ error: Error) -> String {
            let plain = error as NSError
            guard plain.domain == "TranscriberDB" else { return error.localizedDescription }
            let isFull = plain.code & 0xff == 13
            return "The meeting could not be saved, so recording did not start. "
                + (isFull ? "Free some disk space and try again." : "Try again in a moment.")
        }
    }

    /// One name for discarding a live recording, in the casing each surface uses: sentence case in
    /// the app's own panels, title case in the native menus.
    enum Discard {
        static let panelTitle = "Stop and discard…"
        static let processingPanelTitle = "Discard and stop processing…"
        static let menuTitle = "Stop and Discard Recording…"
        static let processingMenuTitle = "Discard and Stop Processing…"
        static let symbol = "xmark.bin"
        /// What the notch, the floating pill and the meeting page header button say on hover.
        static let help = "Stop and discard…"
        static let accessibilityLabel = "Stop and discard"
        static let recordingSection = "Recording"
        static let organizeSection = "Organize"
        static let deleteSection = "Delete"
    }

    /// The question before a saved meeting is deleted. It names the meeting on every surface, so a
    /// delete aimed at another row than the one meant shows before anything is lost.
    enum Delete {
        static let title = "Delete Meeting"
        static let button = "Delete"

        static func message(meetingTitle: String) -> String {
            let name = meetingTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            let subject = name.isEmpty ? "this untitled meeting" : "\u{201C}\(name)\u{201D}"
            return "Are you sure you want to delete \(subject)? Saved notes, transcript, and any retained recording will be removed."
        }
    }

    /// The words of the model choices for a meeting, live and final.
    enum Model {
        /// How a page of models asks, as every other model search does.
        static let modelSearch = TranscriberPageSearch(placeholder: "Search models…", label: "Search models",
                                                       emptyMessage: "No matching models")
        static let liveTitle = "Live text"
        static let finalTitle = "Final transcript"
        static let liveEffect = "Changes right away, without a gap in the recording."
        static let liveShows = "Shows while the meeting runs."
        static let finalEffect = "Applies to the whole recording at the end."
        static let hostedFinalEffect = "The whole recording goes to Mistral at the end."
        static let hostedLiveEffect = "Audio goes to Mistral while the meeting runs."
        static let liveNote = "No speaker labels"
        static let offTitle = "Off"
        static let offEffect = "Text appears after each part of the conversation."
        static let sendsAudio = "Sends audio"
        static let makeDefaultTitle = "Make this the default"
        static let useDefaultTitle = "Use the default"
        static let hostedStopped = "Mistral is off for this meeting. A model on this Mac continues."
        static let hostedPassStopped = "Sending to Mistral stopped. The transcript stays as it was."

        static let consentPageTitle = "Send audio to Mistral?"
        static let consentYesTitle = "Send audio to Mistral"
        static let consentYesDetail = "The audio leaves this Mac. You are asked once."
        static let consentNoTitle = "Keep audio on this Mac"
        static let consentNoDetail = "Nothing is sent and the model stays as it is."

        /// The first words of the question before a second pass, which name the model it will use.
        static func rerunIntro(_ model: MeetingFinalModel) -> String {
            model.isHosted ? "Sends the whole recording to Mistral for \(model.label)." : "Uses \(model.label) on this Mac."
        }

        static func incompleteRecording(_ model: MeetingFinalModel) -> String {
            "The recording is incomplete, so \(model.label) did not run. The transcript from the meeting stays."
        }

        /// What a second pass would lose when the recording is shorter than the meeting: the disk was
        /// full, or it holds only the last session. Less than half a minute is the rounding of a file.
        /// Older meetings count their pauses in the stored length and are complete, and nothing stored
        /// tells the two apart, so the line leaves that open.
        static func shortRecording(_ recorded: TimeInterval, meeting: TimeInterval) -> String? {
            guard recorded > 0, meeting - recorded >= 30 else { return nil }
            let lengths = [recorded, meeting].map {
                TranscriberDateFormatting.elapsedClock(from: Date(timeIntervalSinceReferenceDate: 0),
                                                       to: Date(timeIntervalSinceReferenceDate: $0))
            }
            return "The recording is \(lengths[0]) long and the meeting \(lengths[1]). Unless the difference is paused time, text from the part without a recording will be lost."
        }

        static let chooseModel = "Choose model"
        static let privacyBothHosted = "Mistral hears this meeting now and gets the whole recording at the end."
        static let englishOnly = "English only"
        static let notConnected = "Not connected"
        static let downloadAction = "Download"
        static let connectAction = "Connect"
        static let scopeActiveMeeting = "This meeting"
        static let scopeUpcomingEvent = "This event"
        static let scopeNextMeeting = "Only the next meeting you start"
        static let scopeStandard = "Default for new meetings"
        static let makeDefaultSubtitle = "New meetings start with these two models."
        static let notDownloadedSection = "Not downloaded"
        static let noPreviewBlocked = "The final model on this Mac has no preview"
        static let nextPrefix = "Next"
        static let defaultPrefix = "Default"

        static func doesNotWrite(_ names: String) -> String { "Does not write \(names)" }

        static func downloading(_ percent: Int) -> String { "Downloading \(percent)%" }

        static func useDefaultSubtitle(final: String, live: String) -> String {
            "\(final), live text \(live)"
        }

        static func liveFallback(from failed: MeetingLiveModel, to fallback: MeetingLiveModel) -> String {
            fallback == .off
                ? "\(failed.label) stopped. The recording continues and text appears after each part."
                : "Using \(fallback.label) instead of \(failed.label)"
        }

        static func finalModelFailed(_ failed: MeetingFinalModel) -> String {
            "\(failed.label) could not load. The earlier model keeps writing."
        }
    }

    /// The words of the sheet that asks before a recording is discarded.
    enum DiscardSheet {
        static let cancel = "Cancel"
        static let processInstead = "Save & Process instead"
        static let discard = "Stop and discard"
        static let processingDiscard = "Discard and stop processing"
        static let keepNotes = "Keep my written notes as a note-only meeting"
        static let liveTitle = "Stop and discard?"
        static let liveMessage = "Audio and the live transcript will be deleted permanently. We\u{2019}ll skip the summary, notes export and meeting hook."
        static let processingMessage = "Processing will stop before notes are saved. Audio and transcript will be deleted permanently."
        static let uncheckedNotes = "Unchecked, your written notes will also be deleted."
        static let checkedNotes = "Your written notes will stay in Meetings."
        static let checkedAudio = "Audio and the live transcript will still be deleted."
        static let footerHint = "Return and Escape cancel. Command Delete activates the coral action in the current sheet."

        static func processingTitle(_ meetingTitle: String) -> String {
            "Discard \u{201C}\(meetingTitle)\u{201D}?"
        }
    }

    /// The words of the dialog that asks before recorded audio is deleted.
    enum AudioCleanup {
        static let meetings = "Meetings"
        static let recordings = "Recordings"
        static let spaceFreed = "Space freed"
        static let oldestMeeting = "Oldest meeting"
        static let permanence = "Those meetings can no longer be played, transcribed again, split, repaired from audio, or used for a voice sample. Their notes and transcripts stay. This cannot be undone."
        static let alsoDeleteAccessibilityLabel = "Also delete audio of older meetings, whose transcripts the app cannot check for gaps"
        static let countsUnreadable = "The meeting library could not be read, so no recordings are counted and nothing is turned on. Close this and try again."
        static let turnOn = "Turn on"
        static let turnOnAndDelete = "Turn on and delete"

        static func deleteTitle(retentionLabel: String) -> String {
            "Delete audio after \(retentionLabel)?"
        }

        static func alsoDeleteLabel(count: Int, sizeText: String) -> String {
            "Also delete audio of older meetings, whose transcripts the app cannot check for gaps (\(count) meetings, \(sizeText))."
        }

        static func countsEmpty(retentionLabel: String) -> String {
            "No recordings are old enough to delete. Turning this on deletes recordings as they reach \(retentionLabel)."
        }

        static func countsCounted(retentionLabel: String) -> String {
            "The recordings counted below are deleted at once. Later each recording is deleted when it reaches \(retentionLabel)."
        }
    }

    /// The words of the page that shows one meeting, its notes and its transcript.
    enum Detail {
        static let tabsAccessibilityLabel = "Notes or transcript"
        static let notesTab = "Notes"
        static let transcriptTab = "Transcript"
        static let backToMeetings = "Back to Meetings"
        static let manualSaved = "Saved"
        static let manualSaving = "Saving…"
        static let noMeetingSelected = "No meeting selected"
        static let chooseMeetingDetail = "Choose a meeting from the Meetings browser to open it here."
        static let couldNotSaveSummaryTitle = "Couldn't Save Summary"
        static let summarySaveFallback = "The updated meeting notes could not be saved."
        static let retranscribeTitle = "Re-transcribe saved recording?"
        static let retranscribeAction = "Re-transcribe"
        static let couldNotRetranscribeTitle = "Couldn't Re-transcribe Meeting"
        static let retranscribeFallback = "The saved recording could not be re-transcribed."
        static let resummarizeTitle = "Re-summarize Notes?"
        static let reSummarize = "Re-summarize"
        static let notNow = "Not Now"
        static let resummarizeMessage = "Your transcript edits may change the generated notes. Re-summarize now to update them from the edited transcript."
        static let editTranscript = "Edit transcript"
        static let transcriptSaveFailed = "The transcript could not be saved now. Your edit stays open."
        static let recordsAgain = "this meeting records again"
        static let beingProcessed = "this meeting is being processed"
        static let stopTranscriptionHelp = "Stop the new transcription and keep the present transcript"
        static let summaryFailedTitle = "Summary failed"
        static let summaryFailedMessage = "The transcript is kept below. Try again to write the notes."
        static let summaryRetryingMessage = "Writing the notes again."
        static let tryAgain = "Try again"
        static let transcriptionFailedTitle = "Transcription failed"
        static let transcriptionFailedMessage = "The recording is saved. Transcribe it again to get the transcript and notes."
        static let chooseModelHelp = "Choose a model for the saved recording"
        static let resumedPartTitle = "A resumed part has no text yet"
        static let resumedPartMessage = "Its audio was kept."
        static let transcribeThisPart = "Transcribe this part"
        static let outlineHelp = "Go to a section of the note"
        static let notesShownLabel = "Notes shown"
        static let myNotes = "My notes"
        static let aiNotes = "AI notes"
        static let applyTemplate = "Apply Template"
        static let viewSection = "View"
        static let putBackNotes = "Put back the earlier AI notes"
        static let keepChoiceCouldNotBeSaved = "The keep choice could not be saved. Try again."
        static let providersSection = "Providers"
        static let builtInTemplates = "Built-in templates"
        static let customTemplates = "Custom templates"
        static let manageTemplates = "Manage templates…"
        static let previousMeeting = "Previous meeting"
        static let nextMeeting = "Next meeting"
        static let panelSearchPlaceholder = "Search…"
        static let nothingToCopy = "Nothing to copy yet"
        static let splitUndone = "Split undone"
        static let renameMeetingTitle = "Rename meeting"
        static let renameTitlePlaceholder = "Meeting title"
        static let renameAction = "Rename"
        static let newPersonTitle = "New person"
        static let namePlaceholder = "Name"
        static let addAction = "Add"
        static let templateTitle = "Template"
        static let exportTitle = "Export"
        static let chooseTemplateHelp = "Choose a meeting template"
        static let exportHelp = "Export the meeting"
        static let unfiled = "Unfiled"
        static let factsSeparator = "·"
        static let addToFolder = "Add to folder"
        static let changeFolder = "Change folder"
        static let meetingTitlePlaceholder = "Meeting Title"
        static let detailsWidth = "Details width"
        static let passageChanged = "The exact passage has changed. This is the original excerpt from the answer."
        static let detailsTitle = "Details"
        static let peopleSection = "People"
        static let talkTime = "Talk time"
        static let factsSection = "Facts"
        static let recordingSection = "Recording"
        static let detailDate = "Date"
        static let detailStarted = "Started"
        static let detailLength = "Length"
        static let detailFolder = "Folder"
        static let related = "Related"
        static let relatedMenuHelp = "Show people, chapters and related meetings"
        static let relatedAccessibilityLabel = "Related meetings and people"
        static let chaptersSection = "Chapters"
        static let recordingPartLabel = "Recording part"
        static let playOrFindHelp = "Play or find a line first"
        static let addLineToNotesHelp = "Add this line to the notes"
        static let addedToNotes = "Added to notes"
        static let showAction = "Show"
        static let suggestionSaveFailed = "Could not save this line to My notes. The suggestion is still waiting below."
        static let originalManualNotes = "Original manual notes from Granola"
        static let noSummaryInExport = "No summary was included in this export."
        static let noTranscriptInExport = "No transcript was included in this export."
        static let emptyNotesTitle = "No notes for this meeting"
        static let emptyNotesDetail = "Add your own notes and they are saved with this meeting."
        static let addNotes = "Add notes"
        static let addNotesLineHint = "Add a notes line with the current time (Command-Shift-M)"
        static let processingBackHelp = "Return to Meetings while processing continues"
        static let savedOnThisMac = "Saved on this Mac"
        static let savingStatus = "Saving"
        static let peopleHelp = "People in this meeting"
        static let keepingAudio = "Keeping this meeting's audio"
        static let keepAudio = "Keep this meeting's audio"
        static let keptValue = "Kept"
        static let notKeptValue = "Not kept"
        static let keepAudioHelp = "Keep this meeting's audio, so the clean up leaves it"
        static let markedInNotes = "Marked in your notes"
        static let askLabel = "Ask"

        static func retranscribeMessage(displayName: String) -> String {
            "Replaces the transcript and regenerates notes from the saved audio. Written notes are retained. In a resumed meeting only the text of the session in this recording is replaced, or added when it has none yet. Audio that was not saved cannot be recovered. Processing continues while you navigate elsewhere, but not after quitting \(displayName)."
        }

        static func configureInSettings(_ label: String) -> String {
            "Configure \(label) in Settings…"
        }

        static func editsSavedMessage(_ label: String) -> String {
            "Your transcript edits were saved. Configure \(label) to regenerate notes. Existing notes are kept."
        }

        static func transcriptEditorClosed(reason: String) -> String {
            "Transcript editor closed because \(reason)"
        }

        static func splitClosed(reason: String) -> String {
            "Split closed because \(reason)"
        }

        static func repairSummary(kept: Int, total: Int, dropped: Int) -> String {
            "Repair transcript: kept \(kept) of \(total) mic lines, dropped \(dropped) lines"
        }

        static func inThisNote(count: Int) -> String { "In this note · \(count)" }

        static func useSettings(_ label: String) -> String { "Use Settings (\(label))" }

        static func templateChosen(title: String, shortcutLabel: String) -> String {
            "\(title) chosen. Apply it with \(shortcutLabel)"
        }

        static func renamedTo(_ title: String) -> String { "Renamed to \(title)" }

        static func transcribedWith(_ tail: String) -> String { "Transcribed with \(tail)" }

        static func changeFolderNow(_ name: String) -> String { "Change folder, now \(name)" }

        static func referencedPassage(kindLabel: String) -> String {
            "Referenced passage · \(kindLabel)"
        }

        static func detailsFactsLine(people: String, openTasks: Int) -> String {
            "\(people) · \(openTasks) open \(openTasks == 1 ? "task" : "tasks")"
        }

        static func openFolder(_ title: String) -> String { "Open \(title)" }

        static func recordingPart(number: Int, when: String) -> String {
            "Part \(number) · \(when)"
        }

        static func setupSummary(_ label: String) -> String {
            "Set up \(label) in Settings to regenerate the summary"
        }

        static func peopleListLabel(countText: String) -> String {
            "\(countText), opens the list"
        }

        static func audioRemovedOn(_ dateText: String) -> String {
            "The audio was deleted on \(dateText) by the clean up in Settings. The transcript and notes are kept."
        }
    }

    /// The words of the line that names the meetings a meeting belongs with.
    enum Links {
        static let linkedMeetings = "Linked meetings"
        static let followUpTo = "Follow-up to"
        static let followedBy = "Followed by"
        static let showFollowUps = "Show the follow-ups"
        static let showRelatedMeetings = "Show related meetings"
        static let showMore = "Show more"
        static let searchMeetingsPlaceholder = "Search meetings…"
        static let searchMeetingsLabel = "Search meetings"
        static let noMatchingMeetings = "No matching meetings"

        static func threadCount(_ count: Int) -> String { "\(count) meetings in this thread" }

        static func followUpsTitle(_ count: Int) -> String { "Follow-ups · \(count)" }

        static func relatedTitle(_ count: Int) -> String { "Related · \(count)" }

        static func openHelp(title: String, countText: String?) -> String {
            (["Open \(title)"] + [countText].compactMap { $0 }).joined(separator: ". ")
        }

        static func linkLabel(words: String, title: String) -> String { "\(words) \(title)" }
    }

    /// The words of one meeting row in the Meetings browser.
    enum ListItem {
        static let openMeetingHint = "Open meeting"
        static let bullet = "\u{2022}"
        static let followUpMeetingHelp = "Follow-up meeting"
        static let hasFollowUpMeetingsHelp = "Has follow-up meetings"
        static let moveToFolderHelp = "Move to folder"
        static let deleteMeetingHelp = "Delete meeting"
        static let importedBadge = "Imported"
        static let importedAudioHelp = "Imported audio"
        static let recordingBadge = "Recording"
        static let savedRecordingHelp = "Saved recording available"

        static func moveToFolderTitle(_ title: String) -> String { "Move \(title) to folder" }

        static func deleteMeetingLabel(_ title: String) -> String { "Delete \(title)" }

        static func createdAt(_ time: String) -> String { "Created \(time)" }

        static func metaLine(time: String, duration: String) -> String {
            "\(time)  \u{2022}  \(duration)"
        }
    }

    /// The words that offer typed text the store could not take.
    enum Edits {
        static let transcriptNotSaved = "Your edit of a transcript was not saved"
        static let notesNotSaved = "Your edit of AI notes was not saved"
        static let message = "The meeting got newer text meanwhile, or its library could not be written. Copy your text if you want to put it in again."
        static let copyMyText = "Copy my text"
        static let discardMyText = "Discard my text"
    }

    /// The words a meeting row shows in place of its notes.
    enum Preview {
        static let noNotesYet = "No notes yet"
        static let ellipsis = "…"
    }

    /// The words of the sheet that chooses what screen to record.
    enum ScreenSource {
        static let title = "Choose what to record"
        static let detail = "Screen and meeting audio are saved on this Mac."
        static let sourceLabel = "Source"
        static let entireDisplays = "Entire displays"
        static let windows = "Windows"
        static let noWindowsTitle = "No windows to record"
        static let noWindowsDetail = "Choose an entire display instead."
        static let announceToggle = "Play ‘This meeting is being recorded’"
        static let announceDetail = "Let participants know before recording. Playback on this Mac may not reach remote participants."
        static let recordScreen = "Record screen"
        static let previewUnavailable = "Preview unavailable"

        static func sourceCardLabel(title: String, subtitle: String) -> String {
            "\(title), \(subtitle)"
        }
    }

    /// The words of the sheet that asks before a recording is split.
    enum Split {
        static let title = "Split recording?"
        static let meetingsAfterSplit = "Meetings after split"
        static let cuts = "Cuts"
        static let transcriptLines = "Transcript lines"
        static let splitting = "Splitting…"

        static func message(title: String, segmentCount: Int) -> String {
            "This splits “\(title)” into \(segmentCount == 1 ? "1 meeting" : "\(segmentCount) meetings") at its long silences. The original audio is kept, and you can undo after the split."
        }

        static func transcriptLinesValue(kept: Int, moved: Int) -> String {
            "\(kept) stay, \(moved) move to later meetings"
        }

        static func splitInto(_ count: Int) -> String { "Split into \(count)" }
    }

    /// The words of the sheet that manages cleanup prompt presets.
    enum CleanupPrompts {
        static let title = "Manage cleanup presets"
        static let detail = "Create reusable prompts for local and cloud dictation cleanup."
        static let emptyGuidance = "Duplicate a built-in preset or start blank. New preset opens a prompt you can write from scratch."
        static let showFullPrompt = "Show full prompt"
        static let showLess = "Show less"
        static let nameRequiredError = "Enter a preset name."
        static let nameTakenError = "Use a unique preset name."
        static let promptRequiredError = "Enter cleanup instructions for this preset."
        static let newPreset = "New preset"
        static let editPreset = "Edit preset"
        static let editDetail = "Change the name or the prompt of this preset."
        static let createPreset = "Create preset"
        static let saveChanges = "Save changes"
        static let close = "Close"
        static let deletePresetMessage = "This prompt preset will be permanently removed. Existing dictations are not affected."
        static let delete = "Delete"
        static let builtInPresets = "Built-in presets"
        static let customPresets = "Custom presets"
        static let duplicate = "Duplicate"
        static let use = "Use"
        static let edit = "Edit"
        static let active = "Active"
        static let nameLabel = "Name"
        static let promptLabel = "Prompt"
        static let presetNamePlaceholder = "Context-aware cleanup"
        static let promptNameLabel = "Prompt name"
        static let closeHelp = "Close prompt manager"

        static func deletePresetTitle(_ name: String) -> String { "Delete \"\(name)\"?" }
    }

    /// The words of the finished transcript page: its turns, find bar and speaker filter.
    enum Transcript {
        static let noTranscriptAvailable = "No transcript available"
        static let noMatches = "No matches"
        static let copy = "Copy"
        static let findInTranscript = "Find in transcript"
        static let previousMatch = "Previous match"
        static let nextMatch = "Next match"
        static let speaker = "Speaker"
        static let allSpeakers = "All speakers"
        static let showAllSpeakers = "Show all speakers"
        static let resumeFollowing = "Resume following the transcript"

        static func counterLabel(index: Int?, count: Int) -> String {
            guard count > 0 else { return noMatches }
            return "\((index ?? 0) + 1) of \(count)"
        }
    }

    /// Words every part of the meeting pages uses with one meaning.
    enum Shared {
        static let cancel = "Cancel"
        static let ok = "OK"
        static let create = "Create"
        static let undo = "Undo"
        static let tryAgain = "Try again"
        static let dismiss = "Dismiss"
        static let done = "Done"
        static let newFolder = "New Folder"
        static let newFolderName = "Folder name"
        static let newFolderMessage = "Create a new folder and move this meeting into it."
        static let searchFoldersPlaceholder = "Search folders…"
        static let noMatchingFolders = "No matching folders"
    }
}

// Old names stand for surfaces that still read them.
typealias MeetingStartCopy = MeetingCopy.Start
typealias MeetingDiscardCopy = MeetingCopy.Discard
typealias MeetingDeleteCopy = MeetingCopy.Delete
typealias MeetingModelCopy = MeetingCopy.Model
