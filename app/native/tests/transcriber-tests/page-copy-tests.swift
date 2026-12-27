// ───────────────────────────────────────────────────────────────
// MODULE: Page Copy Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

/// Holds the plain words of the copy files. Other suites read the constants, so a word
/// can change in one place, and these checks show what a reader sees when it does.
@Suite("Page copy")
struct PageCopyTests {
    // MARK: People

    @Test("the People page says its empty states in plain words")
    func peopleEmptyStates() {
        #expect(PeopleEmptyStateLogic.emptyStateTitle(voiceMemoryEnabled: true) == "No people yet")
        #expect(PeopleEmptyStateLogic.detail == "Name a speaker in a meeting to keep a voice sample on this Mac.")
        #expect(PeopleEmptyStateLogic.unnamedMeetingTitle == "Review unnamed speakers")
    }

    @Test("the person panel counts tasks in words and shows a dash for nothing measured")
    func personPanelLines() {
        #expect(PersonPanelLogic.openTasksLine(1) == "One task still open")
        #expect(PersonPanelLogic.openTasksLine(2) == "Two tasks still open")
        #expect(PersonPanelLogic.openTasksLine(12) == "12 tasks still open")
        #expect(PersonPanelLogic.togetherLabel(0) == "0")
        #expect(PersonPanelLogic.talkLabel(nil) == "–")
    }

    @Test("the details tab names a field, its value and an empty value")
    func personDetailsLines() {
        let copy = PeopleCopy.DetailsTab.self
        #expect(copy.said(copy.jobTitle, "Product lead") == "Job title, Product lead")
        #expect(copy.said(copy.worksWithYouSince, "March 2024") == "Works with you since, March 2024")
        #expect(copy.said(copy.company, nil) == "Company, not set")
        let labels = [copy.department, copy.gender, copy.pronouns, copy.languages, copy.phone, copy.age,
                      copy.email, copy.work, copy.personal, copy.contact, copy.editDetails]
        #expect(labels == ["Department", "Gender", "Pronouns", "Languages", "Phone", "Age",
                           "Email", "Work", "Personal", "Contact", "Edit details"])
        #expect(copy.local("13:35") == "· 13:35 local")
        #expect([PeopleCopy.save, PeopleCopy.cancel, PeopleCopy.add, PeopleCopy.addField]
            == ["Save", "Cancel", "Add", "Add field"])
    }

    @Test("the merge question names the proof and what is lost")
    func peopleMergeWords() {
        #expect(PeopleCopy.Dialog.mergeBase(contact: false, evidence: "shared@example.com")
            .hasPrefix("Both use shared@example.com."))
        #expect(PeopleCopy.Dialog.mergeBase(contact: true, evidence: "contact:1")
            .hasPrefix("Both come from the same contact."))
        #expect(PeopleCopy.DetailsTab.asKept("Jordan Synthetic") == "As Jordan Synthetic:")
        #expect(PeopleCopy.DetailsTab.notCarriedOver(label: "Job title", value: "Senior lead", kept: "Product lead")
            == "Not carried over: Job title Senior lead. Kept: Product lead.")
    }

    // MARK: Dictionary

    @Test("the Dictionary page says its list words in plain words")
    func dictionaryListWords() {
        #expect(DictionaryListLogic.matchTerm == "Match")
        #expect(DictionaryListLogic.matchMenuSubtitle == "How close the heard word must sound.")
        #expect(DictionaryListLogic.tagsActionTitle == "Tags")
        #expect(DictionaryListLogic.tagsPanelAddTitle == "Add tag…")
        #expect(DictionaryPageCopy.List.tagsFor("Fen-Karu") == "Tags for Fen-Karu")
        #expect(DictionaryListLogic.bandChip(for: 0.85) == "Default")
        #expect(DictionaryListLogic.bandChip(for: 0.78) == "Loose")
        #expect(DictionaryPageCopy.List.allWords == "All words")
        #expect(DictionaryPageCopy.List.filterCount(2) == "2 filters")
        #expect(DictionaryListLogic.headerCount(visible: 3, total: 35) == "3 of 35")
        #expect(DictionaryPageCopy.List.duplicateMessage("Silparth")
            == "Silparth already exists. Enter a different spelling or open the existing word.")
    }

    @Test("a search or filter without a match says what to clear")
    func dictionaryNothingFound() {
        let copy = DictionaryPageCopy.List.self
        #expect(copy.noWordsMatch("moonlit") == "No words match “moonlit”")
        #expect(copy.clearSearchToSee(copy.allWordsPhrase(copy.spelledOutNames[6]))
            == "Clear the search to see all six words.")
        #expect(copy.noWordsMatchFilters == "No words match the filters")
        #expect(copy.clearFiltersToSee(copy.theOneWord) == "Clear the filters to see the one word.")
        #expect([copy.clearSearch, copy.clearFilters, copy.showAllWords]
            == ["Clear search", "Clear filters", "Show all words"])
    }

    @Test("a table row and the footer count in plain words")
    func dictionaryRowsAndFooter() {
        let copy = DictionaryPageCopy.Table.self
        #expect(copy.writtenSameAsHeard == "written the same as heard")
        #expect(copy.writtenAs("Fen-Karu") == "written as Fen-Karu")
        #expect(copy.match("78%", "Loose") == "match 78%, Loose")
        #expect(copy.tags("Team") == "tags Team")
        #expect(DictionaryPageCopy.footer(words: 1, corrections: 1, since: nil) == "1 word · 1 correction")
        #expect(DictionaryPageCopy.footer(words: 7, corrections: 98, since: nil) == "7 words · 98 corrections")
        #expect(DictionaryPageCopy.rowLabel(word: "Silparth", category: nil, heard: [], count: 1)
            == "Silparth, No category, no heard forms, 1 correction")
    }

    // MARK: Folders

    @Test("the Folders page keeps its plain words")
    func foldersWords() {
        #expect(FoldersCopy.Header.backHelp("⌘[") == "Back to Meetings (⌘[)")
    }

    // MARK: Calendar

    @Test("a calendar account says whether it can edit in plain words")
    func calendarAccountWords() {
        let copy = CalendarCopy.Integration.self
        #expect(CalendarAccountsPresentation.writeAccessLabel(consented: false) == "View only")
        #expect(CalendarAccountsPresentation.writeAccessLabel(consented: true) == "Can edit events")
        #expect(CalendarAccountsPresentation.consentButtonTitle(consented: false) == "Allow editing")
        #expect(CalendarAccountsPresentation.consentButtonTitle(consented: true) == "Turn off editing")
        #expect(CalendarAccountsPresentation.microsoftStatus(configured: false).contains("not configured"))
        #expect([copy.calendarAccounts, copy.connectGoogle, copy.connectMicrosoft]
            == ["Calendar accounts", "Connect Google", "Connect Microsoft"])
        #expect(CalendarCopy.CalendarEditingCopy.writeNotConsented
            == "Allow editing for this calendar account in Settings > Meetings first.")
    }

    @Test("the Calendar page names its moves, counts and event times in plain words")
    func calendarPageWords() {
        let copy = CalendarCopy.Page.self
        #expect([copy.moveByDay, copy.backToToday, copy.chooseADay]
            == ["Move by day", "Back to today", "Choose a day"])
        #expect(copy.finishedLabel(1) == "Finished today, 1 meeting")
        #expect(copy.finishedLabel(2) == "Finished today, 2 meetings")
        #expect(copy.dayPickerLabel(title: "Friday", facts: "2 meetings") == "Friday, 2 meetings. Choose a day")
        #expect(CalendarCopy.EventEditor.timeRange("14:00", "14:30") == "14:00 to 14:30")
        #expect(CalendarCopy.EventEditor.allDayDetail("18 December") == "18 December · All day")
    }

    // MARK: Dictations

    @Test("the empty Dictations page says how to start in plain words")
    func dictationsEmptyWords() {
        let first = DictationsEmptyStateLogic.copy(for: .firstTime)
        #expect(first.title == "Dictate into any text field")
        #expect(first.detail == "Place your cursor where you want the text.")
        #expect(first.actionTitle == "Change shortcut")
        #expect(DictationsEmptyStateLogic.gesturePrefix(isToggle: false) == "Hold")
        #expect(DictationsEmptyStateLogic.gestureSuffix(isToggle: false) == "and speak. Release to insert.")
        #expect(DictationsEmptyStateLogic.footerDetail == "No dictations yet")
        #expect(DictationsEmptyStateLogic.copy(for: .searching).title == "No matching dictations")
        let copy = DictationsCopy.Empty.self
        #expect([copy.openMicrophoneSettings, copy.openShortcuts] == ["Open Microphone settings", "Open Shortcuts"])
        #expect(copy.shortcutDetail == "Set a dictation shortcut in Shortcuts to start dictating from any app.")
    }

    @Test("the Dictations page and its settings keep their plain words")
    func dictationsPageWords() {
        #expect(DictationsCopy.pageTitle == "Dictations")
        #expect(DictationsCopy.Search.placeholder == "Search dictations…")
        #expect(DictationsCopy.Failed.discard == "Discard…")
        #expect(DictationsCopy.Row.copyHelp == "Copy this dictation")
        #expect(DictationsCopy.Formatting.saveTemplate == "Save template")
        #expect(DictationsCopy.Sound.deleteKept == "Delete kept sound")
    }

    // MARK: Search

    @Test("the search panel names its scopes and counts in plain words")
    func searchCounts() {
        let logic = GlobalSearchRowLogic.self
        #expect(logic.sectionTitle(kind: .meeting, count: 6, hasMore: false) == "Meetings · 6")
        #expect(logic.sectionTitle(kind: .meeting, count: 100, hasMore: true) == "Meetings · 100+")
        #expect([logic.meetingCountLabel(1), logic.meetingCountLabel(3)] == ["1 meeting", "3 meetings"])
        #expect(logic.countLine(count: 1, showsPeopleList: false, hasPerson: false, hasMore: false) == "1 result")
        #expect(logic.countLine(count: 7, showsPeopleList: false, hasPerson: false, hasMore: false) == "7 results")
        #expect(logic.countLine(count: 3, showsPeopleList: true, hasPerson: false, hasMore: false) == "3 people")
        #expect(SearchCopy.Foot.topResults == "Top 100 results · narrow your search for more")
        #expect(SearchCopy.Foot.meetingsMore(100) == "100 meetings · more available")
        #expect([SearchCopy.Foot.typeToSearch, SearchCopy.Foot.searching] == ["Type to search", "Searching…"])
        #expect(GlobalSearchSort.chipTitle(scope: "All kinds", sort: .date) == "All kinds · By date")
        #expect(GlobalSearchSort.chipTitle(scope: "All kinds", sort: .matches) == "All kinds · By matches")
    }

    @Test("the search panel says what it searches, finds and misses in plain words")
    func searchMessages() {
        let logic = GlobalSearchRowLogic.self
        #expect(logic.preSearchMessage == "Search everything, or start with")
        #expect(logic.preSearchMessage(for: .kind(.meeting)) == "Search meetings, or start with")
        #expect(logic.preSearchMessage(for: .kind(.quill)) == "Search Quill, or start with")
        #expect(logic.searchPlaceholder(for: .all) == "Search meetings and dictations…")
        #expect(logic.searchPlaceholder(for: .kind(.meeting)) == "Search meetings…")
        #expect(logic.noMatchMessage(query: " zeppelin ") == "No matches for “zeppelin”")
        #expect(logic.noMatchMessage(query: "") == "No matches")
        #expect(logic.recentMeetingLine(folderName: nil, durationSeconds: 1_440) == "Unfiled · 24m")
        let row = SearchCopy.Row.self
        #expect([row.dictatedIn("Notes"), row.today] == ["Dictated in Notes", "Today"])
        let kinds = [SearchCopy.Scope.all, SearchCopy.Kind.dictations, SearchCopy.Kind.meetings,
                     SearchCopy.Scope.people, SearchCopy.Kind.chats, SearchCopy.Scope.allKinds]
        #expect(kinds == ["All", "Dictations", "Meetings", "People", "Chats", "All kinds"])
        let errors = SearchCopy.Errors.self
        #expect(errors.previewRetry == "Preview couldn’t refresh. Retrying…")
        #expect(errors.itemUnavailable == "This item is no longer available.")
        #expect(errors.searchLoad == "Search couldn’t load.")
        let action = SearchCopy.Action.self
        #expect([SearchCopy.open, action.removeFromRecent, action.clearLastSearches, action.clearLastOpened]
            == ["Open", "Remove from recent", "Clear last searches", "Clear last opened"])
        #expect([SearchCopy.Period.anyTime, SearchCopy.Results.clear] == ["Any time", "Clear"])
    }

    // MARK: Shortcuts

    @Test("a shortcut row and the reset question keep their plain words")
    func shortcutsWords() {
        let row = ShortcutsCopy.Row.self
        #expect([row.edit("Dictate"), row.clear("Dictate"), row.addLabel("Dictate")]
            == ["Edit Dictate", "Clear Dictate", "Add shortcut for Dictate"])
        #expect(row.fixed == "Fixed")
        let options = ShortcutsCopy.Options.self
        #expect([options.recordingMode, options.handsFreeMode, options.activationDelay]
            == ["Recording mode", "Hands-free mode", "Activation delay"])
        #expect(options.dictationModeDetail == "Dictation: hold to talk, or press once to start and again to stop")
        let reset = ShortcutsCopy.Reset.self
        #expect([reset.dialogTitle, reset.resetAll, ShortcutsCopy.cancel]
            == ["Reset all shortcuts?", "Reset all", "Cancel"])
        #expect(ShortcutsCopy.Recorder.saving == "Saving…")
    }

    // MARK: Settings

    @Test("Settings offers the setup again in plain words")
    func settingsWords() {
        #expect(SettingsCopy.General.setUpAgain == "Set up again")
    }

    // MARK: Speakers and participants

    @Test("the speaker picker says what a pick changes")
    func speakerPickerWords() {
        let copy = MeetingPeopleCopy.SpeakerPicker.self
        #expect(copy.everyLine(of: "Jordan Lee") == "Every line of Jordan Lee")
        #expect(copy.savedMessage(subject: copy.everyLine(of: "Speaker 1"), name: "Mira Quillet")
            == "Every line of Speaker 1 is now Mira Quillet")
        #expect(copy.savedMessage(subject: copy.thisLine, name: "Avery Stone") == "This line is now Avery Stone")
        #expect(copy.newPersonMessage(isLine: false, shownName: "Jordan Lee")
            == "Add a person to People and name every line of Jordan Lee after them.")
        #expect(copy.newPersonMessage(isLine: true, shownName: "Jordan Lee")
            == "Add a person to People and name this line after them.")
        #expect([copy.newPersonTitle, copy.lineTitle, copy.clearTitle, copy.clearedMessage]
            == ["New person…", "Just this line", "Clear name", "Cleared name"])
        #expect(copy.undoFailed == "The name could not be taken back")
        #expect(copy.undoWhileRecording == "The name stays. Stop the recording before you take it back.")
    }

    @Test("the people of a meeting keep their plain words")
    func meetingPeopleWords() {
        let people = MeetingPeopleCopy.Participants.self
        #expect([people.editTitle, people.addTitle, people.findParticipants]
            == ["Edit people…", "Add people", "Find participants"])
        #expect(people.removeLabel("Avery Quinn") == "Remove Avery Quinn")
        let dropped = MeetingPeopleCopy.DroppedSpeakerNames.self
        #expect(dropped.title == "Not matched after re-transcription")
        #expect(dropped.assignToSpeaker("Robin Vale") == "Assign Robin Vale to a speaker")
        #expect(dropped.dismissLabel("Robin Vale") == "Dismiss Robin Vale")
        #expect(MeetingPeopleCopy.SpeakerSuggestions.useFor("Alex Winter", label: "Speaker 1")
            == "Use Alex Winter for Speaker 1")
        #expect(MeetingPeopleCopy.SpeakerAssignment.noPeopleYet == "No people yet. Add people to a meeting first.")
        #expect(MeetingPeopleCopy.SpeakerAssignment.noOneMatches == "No one matches that search.")
        let review = MeetingPeopleCopy.SpeakerBackfillReviewCopy.self
        #expect(review.undoFailed == "The review could not be undone.")
        #expect(review.noMeetingReviewed == "No meeting could be reviewed.")
        #expect(review.noStoredVoiceMatched == "No stored voice matched these meetings.")
    }

    @Test("the meeting players keep their plain words")
    func meetingPlayerWords() {
        let media = MeetingPlayerCopy.Media.self
        #expect([media.showVideo, media.hideVideo, media.pauseScreen, media.stopScreen]
            == ["Show video", "Hide video", "Pause screen", "Stop screen"])
        #expect(media.missing == "Screen recording unavailable")
        #expect(media.parts(2) == "2 parts")
        #expect(MeetingPlayerCopy.RecordingPlayer.unavailable == "Recording unavailable")
        #expect(MeetingPlayerCopy.RecordingPlayer.playbackSpeed == "Playback speed")
    }

    // MARK: Meeting

    @Test("the audio clean up dialog asks before it deletes in plain words")
    func audioCleanupWords() {
        let copy = MeetingCopy.AudioCleanup.self
        #expect(copy.deleteTitle(retentionLabel: "90 days") == "Delete audio after 90 days?")
        #expect(copy.countsCounted(retentionLabel: "90 days")
            == "The recordings counted below are deleted at once. Later each recording is deleted when it reaches 90 days.")
        #expect(copy.countsEmpty(retentionLabel: "90 days")
            == "No recordings are old enough to delete. Turning this on deletes recordings as they reach 90 days.")
        #expect(copy.countsUnreadable == "The meeting library could not be read, so no recordings are counted and nothing is turned on. Close this and try again.")
        #expect(copy.alsoDeleteLabel(count: 3, sizeText: "12 MB")
            == "Also delete audio of older meetings, whose transcripts the app cannot check for gaps (3 meetings, 12 MB).")
        #expect([copy.turnOn, copy.turnOnAndDelete, MeetingCopy.Shared.cancel]
            == ["Turn on", "Turn on and delete", "Cancel"])
    }

    @Test("the meeting page asks, warns and toasts in plain words")
    func meetingDetailWords() {
        let copy = MeetingCopy.Detail.self
        #expect([copy.noMeetingSelected, copy.chooseMeetingDetail]
            == ["No meeting selected", "Choose a meeting from the Meetings browser to open it here."])
        #expect(copy.manualSaving == "Saving…")
        #expect(copy.retranscribeMessage(displayName: "Skilled Transcriber")
            == "Replaces the transcript and regenerates notes from the saved audio. Written notes are retained. In a resumed meeting only the text of the session in this recording is replaced, or added when it has none yet. Audio that was not saved cannot be recovered. Processing continues while you navigate elsewhere, but not after quitting Skilled Transcriber.")
        #expect(copy.configureInSettings("Mistral") == "Configure Mistral in Settings…")
        #expect(copy.editsSavedMessage("Mistral")
            == "Your transcript edits were saved. Configure Mistral to regenerate notes. Existing notes are kept.")
        #expect(copy.transcriptionFailedTitle == "Transcription failed")
        #expect(copy.keepChoiceCouldNotBeSaved == "The keep choice could not be saved. Try again.")
        #expect(copy.renamedTo("Budget review") == "Renamed to Budget review")
        #expect(copy.templateChosen(title: "Auto", shortcutLabel: "R") == "Auto chosen. Apply it with R")
        #expect(copy.detailsFactsLine(people: "1 person", openTasks: 1) == "1 person · 1 open task")
        #expect(copy.detailsFactsLine(people: "4 people", openTasks: 3) == "4 people · 3 open tasks")
        #expect(copy.referencedPassage(kindLabel: "Transcript") == "Referenced passage · Transcript")
        #expect(copy.audioRemovedOn("3 January 2026")
            == "The audio was deleted on 3 January 2026 by the clean up in Settings. The transcript and notes are kept.")
        #expect(copy.peopleListLabel(countText: "2 people") == "2 people, opens the list")
        #expect(copy.transcribedWith("Parakeet v3") == "Transcribed with Parakeet v3")
        #expect(copy.changeFolderNow("Client projects") == "Change folder, now Client projects")
        #expect(copy.inThisNote(count: 4) == "In this note · 4")
        #expect(copy.setupSummary("Mistral") == "Set up Mistral in Settings to regenerate the summary")
        #expect(copy.recordingPart(number: 2, when: "3 Jan 2026 at 09:41") == "Part 2 · 3 Jan 2026 at 09:41")
        #expect(MeetingCopy.Start.microphoneRefusedMessage("Skilled Transcriber")
            == "macOS does not let Skilled Transcriber use the microphone.")
    }

    @Test("the discard sheet and the links line keep their plain words")
    func discardAndLinksWords() {
        #expect(MeetingDiscardSheet(kind: .live, meetingTitle: "Budget review").title == "Stop and discard?")
        #expect(MeetingDiscardSheet(kind: .processing, meetingTitle: "Budget review").title == "Discard “Budget review”?")
        #expect(MeetingDiscardSheet(kind: .live, meetingTitle: "Budget review").buttonTitles
            == ["Cancel", "Stop and process instead", "Stop and discard"])
        #expect(MeetingDiscardSheet(kind: .processing, meetingTitle: "Budget review").buttonTitles
            == ["Cancel", "Discard and stop processing"])
        let links = MeetingCopy.Links.self
        #expect(links.threadCount(3) == "3 meetings in this thread")
        #expect([links.followUpsTitle(2), links.relatedTitle(5)] == ["Follow-ups · 2", "Related · 5"])
        #expect(links.openHelp(title: "Budget review", countText: nil) == "Open Budget review")
        #expect(links.openHelp(title: "Budget review", countText: "3 meetings in this thread")
            == "Open Budget review. 3 meetings in this thread")
        #expect(links.linkLabel(words: "Follow-up to", title: "Budget review") == "Follow-up to Budget review")
    }

    @Test("a meeting row, an unsaved edit and a preview keep their plain words")
    func listItemEditPreviewWords() {
        let item = MeetingCopy.ListItem.self
        #expect(item.bullet == "\u{2022}")
        #expect(item.createdAt("3 Jan 2026") == "Created 3 Jan 2026")
        #expect(item.metaLine(time: "09:41", duration: "25m") == "09:41  \u{2022}  25m")
        #expect(item.deleteMeetingLabel("Budget review") == "Delete Budget review")
        #expect(item.moveToFolderTitle("Budget review") == "Move Budget review to folder")
        #expect([item.openMeetingHint, item.deleteMeetingHelp] == ["Open meeting", "Delete meeting"])
        let edits = MeetingCopy.Edits.self
        #expect([edits.transcriptNotSaved, edits.notesNotSaved]
            == ["Your edit of a transcript was not saved", "Your edit of AI notes was not saved"])
        #expect([edits.copyMyText, edits.discardMyText] == ["Copy my text", "Discard my text"])
        #expect(MeetingCopy.Preview.noNotesYet == "No notes yet")
        #expect(MeetingCopy.Preview.ellipsis == "…")
    }

    @Test("the screen picker, the split sheet and the model strip keep their plain words")
    func screenSplitModelWords() {
        let source = MeetingCopy.ScreenSource.self
        #expect([source.title, source.detail] == ["Choose what to record", "Screen and meeting audio are saved on this Mac."])
        #expect(source.announceToggle == "Play ‘This meeting is being recorded’")
        #expect(source.sourceCardLabel(title: "Budget review", subtitle: "3 participants") == "Budget review, 3 participants")
        #expect(source.previewUnavailable == "Preview unavailable")
        let split = MeetingCopy.Split.self
        #expect(split.title == "Split recording?")
        #expect(split.message(title: "Budget review", segmentCount: 1)
            == "This splits “Budget review” into 1 meeting at its long silences. The original audio is kept, and you can undo after the split.")
        #expect(split.message(title: "Budget review", segmentCount: 3)
            == "This splits “Budget review” into 3 meetings at its long silences. The original audio is kept, and you can undo after the split.")
        #expect(split.transcriptLinesValue(kept: 10, moved: 2) == "10 stay, 2 move to later meetings")
        #expect([split.splitInto(3), split.splitting] == ["Split into 3", "Splitting…"])
        let model = MeetingCopy.Model.self
        #expect(model.chooseModel == "Choose model")
        #expect(model.privacyBothHosted == "Mistral hears this meeting now and gets the whole recording at the end.")
        #expect(model.doesNotWrite("German or French") == "Does not write German or French")
        #expect([model.downloading(42), model.notConnected] == ["Downloading 42%", "Not connected"])
        #expect(model.useDefaultSubtitle(final: "Parakeet v3", live: "off") == "Parakeet v3, live text off")
    }

    @Test("the cleanup preset manager deletes and names presets in plain words")
    func cleanupPromptsWords() {
        let copy = MeetingCopy.CleanupPrompts.self
        #expect(copy.deletePresetTitle("Short calls") == "Delete \"Short calls\"?")
        #expect(copy.deletePresetMessage == "This prompt preset will be permanently removed. Existing dictations are not affected.")
        #expect([copy.title, copy.newPreset, copy.editPreset, copy.createPreset, copy.saveChanges]
            == ["Manage cleanup presets", "New preset", "Edit preset", "Create preset", "Save changes"])
        #expect(copy.presetNamePlaceholder == "Context-aware cleanup")
    }

    // MARK: Chat

    @Test("the chat answer parts keep their plain words")
    func chatAnswerPartsWords() {
        #expect(ChatCopy.AnswerParts.writingTitle == "Writing the answer")
        #expect(ChatCopy.AnswerParts.searchedMeetingsPlain == "Searched meetings")
        #expect(ChatCopy.AnswerParts.readMeetingsPlain == "Read meetings")
        #expect(ChatCopy.AnswerParts.searchedMeetings(6) == "Searched 6 meetings")
        #expect(ChatCopy.AnswerParts.readMeetings(3) == "Read 3 meetings")
        #expect(ChatCopy.AnswerParts.meetingsUsed(evidence: 3, eligible: 6) == "3 of 6 meetings used")
        #expect(ChatCopy.AnswerParts.copy == "Copy")
        #expect(ChatCopy.AnswerParts.copyAnswer == "Copy answer")
        #expect(ChatCopy.AnswerParts.tryAgainQuestion == "Try again?")
        #expect(ChatCopy.AnswerParts.retryReplacementMessage
            == "Trying again replaces this answer and its edited draft.")
        #expect(ChatCopy.AnswerParts.followUpHint == "Puts this question in the field")
        #expect([ChatCopy.AnswerParts.stateDone, ChatCopy.AnswerParts.stateRunning, ChatCopy.AnswerParts.stateFailed]
            == ["done", "running", "failed"])
        #expect(ChatPageStepLogic.spoken(.init(title: ChatCopy.AnswerParts.writingTitle, state: .running))
            == "Writing the answer, running")
        #expect(ChatPageStepLogic.spoken(.init(title: ChatCopy.AnswerParts.searchedMeetings(6), state: .done))
            == "Searched 6 meetings, done")
        #expect(ChatPageStepLogic.spoken(.init(title: ChatCopy.AnswerParts.readMeetings(3), state: .done))
            == "Read 3 meetings, done")
    }

    @Test("the chat column and suggestion card keep their plain words")
    func chatDockedAndNoteWords() {
        #expect(ChatCopy.DockedColumn.emptyPrompts == ["Write a follow-up", "Open questions"])
        #expect(ChatCopy.DockedColumn.ask == "Ask")
        #expect(ChatCopy.DockedColumn.openInChat == "Open in Chat")
        #expect(ChatCopy.DockedColumn.closeAsk == "Close Ask")
        #expect(ChatCopy.DockedColumn.at("00:00:31") == "at 00:00:31")
        #expect(ChatCopy.DockedColumn.playFromPassage == "Play from this passage")
        #expect(ChatCopy.DockedColumn.recordingUnreadable == "This recording could not be read.")
        #expect(ChatCopy.NoteSuggestion.pendingReview == "Pending review")
        #expect(ChatCopy.NoteSuggestion.intoANote == "Into a note")
        #expect(ChatCopy.NoteSuggestion.fromChat == "From chat")
        #expect(ChatCopy.NoteSuggestion.suggestionsFromChat == "Suggestions from chat")
        #expect(ChatCopy.NoteSuggestion.spokenOrigin == "Suggestion from chat, pending review")
        #expect(ChatCopy.NoteSuggestion.spoken(kind: "Risk", text: "Ship Friday.", timestamp: "06:52")
            == "Suggestion from chat, pending review Risk: Ship Friday. at 06:52")
        #expect(ChatCopy.NoteSuggestion.keepLabel("Ship Friday.") == "Keep suggestion: Ship Friday.")
        #expect(ChatCopy.NoteSuggestion.discardLabel("Ship Friday.") == "Discard suggestion: Ship Friday.")
        #expect(ChatCopy.NoteSuggestion.waitInNoteForReview("Launch") == "Wait in the note for review: Launch")
        #expect(ChatCopy.NoteSuggestion.intoANoteFor("Launch") == "Into a note, Launch")
    }

    @Test("the chat settings, scope picker and model catalog keep their plain words")
    func chatSettingsAndCatalogWords() {
        #expect(ChatCopy.Common.meetingContext == "Meeting context")
        #expect(ChatCopy.Common.meetingContextLabel("All saved meetings") == "Meeting context, All saved meetings")
        #expect(ChatCopy.Inspector.thinkingHelp == "How long the model reasons before it answers.")
        #expect(ChatCopy.Inspector.thinkingLevel("High") == "Thinking level, High")
        #expect(ChatCopy.Inspector.instructionsLabel == "Instructions for this chat")
        #expect(ChatCopy.Inspector.followDefaultHelp == "Follow the chat default again")
        #expect(ChatCopy.Inspector.saveDefaultHelp == "New chats start with these settings")
        #expect(ChatCopy.ScopePicker.intro
            == "Choose the meetings this conversation can search. Earlier answers keep their original sources.")
        #expect(ChatCopy.ScopePicker.folderOnlyDetail == "This folder only. Folders inside it are left out.")
        #expect(ChatCopy.ScopePicker.folderOnly("Client projects") == "Client projects · This folder only")
        #expect(ChatCopy.ScopePicker.selected(2) == "2 selected")
        #expect(ChatCopy.ScopePicker.selectedMeetings(1) == "1 selected meeting")
        #expect(ChatCopy.ScopePicker.selectedMeetings(2) == "2 selected meetings")
        #expect(ChatCopy.ScopePicker.invalidDate == "Enter a date like 2026-12-18.")
        #expect(ChatCopy.ModelCatalog.claudeCodeSampling == "Claude Code sets its own sampling.")
        #expect([ChatCopy.ModelCatalog.creativityNone, ChatCopy.ModelCatalog.creativityLow,
                ChatCopy.ModelCatalog.creativityMedium, ChatCopy.ModelCatalog.creativityHigh,
                ChatCopy.ModelCatalog.creativityMaximum] == ["None", "Low", "Medium", "High", "Maximum"])
        #expect([ChatCopy.ModelCatalog.badgeThinking, ChatCopy.ModelCatalog.badgeTools,
                ChatCopy.ModelCatalog.badgeVision, ChatCopy.ModelCatalog.badgeOnThisMac,
                ChatCopy.ModelCatalog.badgeDefault]
            == ["Thinking", "Tools", "Vision", "On this Mac", "Default"])
    }

    @Test("the chat draft, citation and source pane keep their plain words")
    func chatDraftAndSourceWords() {
        #expect(ChatCopy.Draft.editDraft == "Edit draft")
        #expect(ChatCopy.Draft.originalPreserved
            == "The original answer and its source references are preserved.")
        #expect(ChatCopy.Draft.editableAnswerDraft == "Editable answer draft")
        #expect(ChatCopy.Draft.saveDraft == "Save draft")
        #expect(ChatCopy.Common.openInMeeting == "Open in meeting")
        #expect(ChatCopy.Common.sourceChanged == "This source changed since the answer was written.")
        #expect(ChatCopy.Common.sourceUnavailable == "This source is no longer available.")
        #expect(ChatCopy.Citation.meetingsAndPassages(meetings: 1, passages: 8) == "1 meeting · 8 passages")
        #expect(ChatCopy.Citation.meetingsAndPassages(meetings: 1, passages: 1) == "1 meeting · 1 passage")
        #expect(ChatCopy.Citation.meetingsAndPassages(meetings: 2, passages: 9) == "2 meetings · 9 passages")
        #expect(ChatCopy.Citation.readPassage(number: 1, title: "Launch") == "Read passage 1 from Launch")
        #expect(ChatCopy.Citation.passageLabel(number: 1, kind: "Transcript", timestamp: "00:01", preview: "Hello")
            == "Passage 1, Transcript, 00:01: Hello")
        #expect(ChatCopy.SourcePane.noSources == "No sources yet.")
        #expect(ChatCopy.SourcePane.minutes(25) == "25 min")
        #expect(ChatCopy.SourcePane.hours(2) == "2 h")
        #expect(ChatCopy.SourcePane.hoursMinutes(1, 5) == "1 h 5 min")
        #expect(ChatCopy.SourcePane.source(1) == "Source 1")
        #expect(ChatCopy.SourcePane.sourceNumbers("1, 2") == "Source 1, 2")
        #expect(ChatCopy.SourcePane.playHint("00:01") == "Plays the recording from 00:01")
        #expect(ChatCopy.SourcePane.playHint(nil) == "Plays the recording from this passage")
        #expect(ChatCopy.SourcePane.pauseRecording == "Pause the recording")
        #expect(ChatCopy.SourcePane.playRecording == "Play the recording from this passage")
    }

    @Test("the chat chrome shows its pending phases and hint in plain words")
    func chatChromeWords() {
        #expect(ChatCopy.ChatPopoverCopy.findingMeetingContext == "Finding meeting context")
        #expect(ChatCopy.ChatPopoverCopy.writingAnswer == "Writing answer")
        #expect(ChatCopy.ChatPopoverCopy.unavailableWhileStreaming == "Unavailable while an answer streams")
        #expect(ChatCopy.ChatPopoverCopy.openChat == "Open chat")
        #expect(ChatCopy.ChatPopoverCopy.renameChatAction == "Rename…")
        #expect(ChatCopy.ChatPopoverCopy.deleteChatAction == "Delete chat…")
        #expect(ChatCopy.ChatPopoverCopy.searchChatsPlaceholder == "Search chats…")
        #expect(ChatCopy.ChatPopoverCopy.newChat == "New chat")
        #expect(ChatCopy.ChatPopoverCopy.modelForThisChat("Claude Sonnet 4.6 · High")
            == "Model for this chat, Claude Sonnet 4.6 · High")
        #expect(ChatCopy.ChatPopoverCopy.deleteChatQuestion == "Delete this chat?")
        #expect(ChatCopy.ChatPopoverCopy.renameChatTitle == "Rename chat")
        #expect(ChatCopy.ChatPopoverCopy.chatTitleField == "Chat title")
        #expect(ChatCopy.Common.cancel == "Cancel")
        #expect(ChatCopy.Common.delete == "Delete")
        #expect(ChatCopy.Common.save == "Save")
    }

    @Test("the dictionary suggestion card says its question and buttons in plain words")
    func dictionarySuggestionWords() {
        #expect(DictionarySuggestionCard.title == "Add correction?")
        #expect(DictionarySuggestionCard.addTitle == "Add")
        #expect(DictionarySuggestionCard.ignoreTitle == "Ignore")
        #expect(DictionarySuggestionCard.help(observed: "kube", replacement: "Kube") == "kube → Kube")
        #expect(DictionarySuggestionCard.accessibilityLabel(observed: "kube", replacement: "Kube") == "kube to Kube")
    }

    // MARK: Insights

    @Test("the Insights ranking page and its share card keep their plain words")
    func insightsWords() {
        let ranking = InsightsCopy.Ranking.self
        #expect(ranking.meterLabel("Jordan Vale") == "Jordan Vale meter")
        #expect([ranking.open, ranking.openInPeople, ranking.openFolder, ranking.openTemplate]
            == ["Open", "Open in People", "Open folder", "Open template"])
        #expect([ranking.openWholeRankingHelp, ranking.openWhoYouMeetWithLabel, ranking.timeCountsHelp]
            == ["Open the whole ranking", "Open Who you meet with",
                "Time counts the meetings that list a person or carry their voice"])
        #expect([ranking.noPeople, ranking.openPeople, ranking.couldNotRead, ranking.tryAgain]
            == ["No people in these meetings yet.", "Open People", "Couldn't read who you met with.", "Try again"])
        #expect([ranking.readingWhoYouMetWith, ranking.whoYouMeetWith, ranking.insights, ranking.rankedBy, ranking.ranking]
            == ["Reading who you met with", "Who you meet with", "Insights", "Ranked by", "Ranking"])
        #expect([ranking.couldNotLoad, ranking.meetingsStayOnThisMac, ranking.noMeetingsInPeriod, ranking.chooseLongerPeriod]
            == ["Couldn't load the ranking", "Your meetings are still on this Mac.",
                "No meetings in this period.", "Choose a longer period or open People."])
        #expect([ranking.together, ranking.talkTime, ranking.tasksClosed] == ["Together", "Talk time", "Tasks closed"])
        #expect([ranking.hoursPerMonth, ranking.hoursPerWeek, ranking.weekStartingMonday, ranking.lastMeetings, ranking.unfiled]
            == ["Hours per month", "Hours per week", "Week starting Monday", "Last meetings", "Unfiled"])

        let share = InsightsCopy.Share.self
        #expect([share.wordsDictated, share.wordsTranscribed, share.meetings, share.dictationPace]
            == ["Words dictated", "Words transcribed", "Meetings", "Dictation pace"])
        #expect([share.noMeetingsYet, share.inMeetings, share.wordsPerMinute]
            == ["No meetings yet", "In meetings", "Words per minute"])
        #expect([share.currentStreak, share.allTimeBest] == ["Current streak", "All-time best"])
        #expect(share.dictationSessionCaption(1) == "1 session")
        #expect(share.dictationSessionCaption(3) == "3 sessions")
        #expect(share.sessions(2) == "2 sessions")
        #expect(share.meetingTypeName(0) == "Type 1")
        #expect(share.meetingTypeName(1) == "Type 2")
        #expect(share.meetingsCount(2) == "2 meetings")
        #expect(share.templateRangeLabel == "YOUR RANGE")
        #expect([share.dictationsByApp, share.noDictationsInPeriod, share.meetingsByType, share.noCompletedMeetings]
            == ["Dictations by app", "No dictations in this period", "Meetings by type", "No completed meetings"])
        #expect([share.activitySummary, share.dictationStreaks, share.privateByDesign]
            == ["Activity summary", "Dictation streaks", "Private by design. Made on this Mac."])
    }

    // MARK: Terminal

    @Test("the Terminal page and its agent shell keep their plain words")
    func terminalWords() {
        let page = TerminalCopy.Page.self
        #expect(TerminalCopy.startShell == "Start shell")
        #expect([page.title, page.newTab, page.closeTab, page.cancel] == ["Terminal", "New tab", "Close tab", "Cancel"])
        #expect([page.closeRunningTitle, page.closeRunningMessage]
            == ["Close this running shell?", "Its process ends when the tab closes."])
        #expect(page.newTabHelp("⌘T") == "New tab (⌘T)")
        #expect(page.tabAccessibilityTitle("Shell", running: true) == "Shell, running")
        #expect(page.tabAccessibilityTitle("Shell", running: false) == "Shell, not running")
        #expect([page.meetings, page.showList, page.hideList, page.tabsLabel]
            == ["Meetings", "Show the meeting list", "Hide the meeting list", "Terminal tabs"])
        #expect([page.insertNumber, page.insertTitle] == ["Insert number", "Insert title"])

        let setup = TerminalCopy.Setup.self
        #expect([setup.title, setup.subtitle]
            == ["Agent terminal", "Run claude, opencode or pi from your agent folder."])
        #expect([setup.agentFolder, setup.skillFolder, setup.agentFolderName, setup.skillFolderName]
            == ["Agent folder", "Skill folder", "agent folder", "skill folder"])
        #expect([setup.libraryTitle, setup.prepareFolder, setup.prepareFolderLabel]
            == ["Link your entire meeting library", "Prepare folder",
                "Link your entire meeting library and prepare the folder"])
        #expect(setup.libraryDetail
            == "This adds AGENTS.md and links the skill and all saved meetings. Agents in this folder can read every meeting.")
        #expect([setup.notChosen, setup.chooseEllipsis, setup.changeEllipsis, setup.choosePrompt]
            == ["Not chosen", "Choose…", "Change…", "Choose"])
        #expect([setup.startShellInAgentFolder, setup.alreadyPrepared, setup.chooseAgentFolderTitle]
            == ["Start shell in the agent folder", "The agent folder was already prepared.", "Choose the agent folder"])
        #expect(setup.preparedNotice("Skilled Transcriber")
            == "Prepared the agent folder. Agents started there find the Skilled Transcriber skill.")
        #expect(setup.chooseSkillFolderTitle("Skilled Transcriber") == "Choose the Skilled Transcriber skill folder")
        #expect(setup.chooseFolderLabel("agent folder") == "Choose the agent folder")
        #expect(setup.changeFolderLabel("skill folder") == "Change the skill folder")

        let screen = TerminalCopy.Screen.self
        #expect([screen.shownOnTerminalPage, screen.shownInChatWindow]
            == ["The shell is shown on the Terminal page.", "The shell is shown in the chat window."])
        #expect(screen.exitedWithCode(1) == "The shell ended with exit code 1.")
        #expect([screen.exited, screen.restart, screen.restartLabel, screen.showPrivacySwitch]
            == ["The shell ended.", "Restart", "Restart the agent terminal", "Show Privacy switch"])
        #expect([screen.shellTitle, screen.shellDetail, screen.shellStartLabel, screen.shellFooter]
            == ["Shell", "Opens a plain login shell in your home folder. No agent folder is needed.",
                "Start shell in the home folder",
                "Opens a login shell in your home folder. You choose which agent to run, if any."])
        #expect(screen.error("No folder") == "Error: No folder")
    }

    // MARK: Sidebar

    @Test("the sidebar reorder controls keep their plain words")
    func sidebarWords() {
        #expect(SidebarWords.searchLabel == "Search all history")
        #expect([SidebarWords.moveUp, SidebarWords.moveDown] == ["Move up", "Move down"])
        #expect([SidebarWords.moveSectionUp, SidebarWords.moveSectionDown]
            == ["Move section up", "Move section down"])
        #expect([SidebarWords.firstSection, SidebarWords.lastSection] == ["First section", "Last section"])
        #expect(SidebarWords.resetOrder == "Reset sidebar order")
        #expect(SidebarWords.rowReorderHint
            == "Drag to reorder within its section, or use the Move up and Move down actions.")
        #expect(SidebarWords.sectionReorderHint
            == "Drag to move this section, or use Move section up and Move section down.")
        #expect(SidebarWords.sectionLabel("Library") == "Library section")
    }

    // MARK: New feature badge

    @Test("the new feature badge and its spoken label keep their plain words")
    func newFeatureBadgeWords() {
        #expect([NewFeatureBadge.Words.badge, NewFeatureBadge.Words.accessibilityLabel]
            == ["New", "New feature"])
    }

    // MARK: Notes

    @Test("the notes outline names its pane and proof actions in plain words")
    func notesOutlineWords() {
        let copy = NotesCopy.Outline.self
        #expect([copy.title, copy.openWholeTranscript, copy.play]
            == ["In this note", "Open the whole transcript", "Play"])
        #expect(copy.saidAt("00:31") == "Said at 00:31")
        #expect(copy.playFrom("00:31") == "Play from 00:31")
        #expect(copy.linesAround("00:31") == "Lines said around 00:31")
        #expect(copy.turnLabel(speaker: "Avery Quinn", time: "00:31", text: "Migration agreed.")
            == "Avery Quinn, 00:31: Migration agreed.")
        #expect(copy.turnLabel(speaker: "Avery Quinn", time: nil, text: "Migration agreed.")
            == "Avery Quinn: Migration agreed.")
    }

    @Test("the notes suggestions name their skills, actions and failure reasons in plain words")
    func notesSuggestionWords() {
        let copy = NotesCopy.Suggestions.self
        #expect([copy.improveWriting, copy.proofread, copy.shorten, copy.regenerateSummary]
            == ["Improve writing", "Proofread", "Shorten", "Regenerate summary"])
        #expect(copy.onThisMac == "Ask · On this Mac")
        #expect(copy.provider("ChatGPT") == "Ask · ChatGPT")
        #expect(copy.cardLabel(skill: "Proofread", provider: "Ask · On this Mac")
            == "Proofread, Ask · On this Mac")
        #expect([copy.pending, copy.failedTitle, copy.emptyReason]
            == ["Writing a suggestion", "No suggestion this time", "The model gave no text back."])
        let reasons = [copy.missingConnection, copy.invalidEndpoint, copy.lengthLimit, copy.stoppedEarly,
                       copy.refused, copy.offline, copy.timedOut, copy.unreachable]
        #expect(reasons == [
            "Choose a model for meeting AI in Settings first.",
            "The address of the model in Settings is not right.",
            "The text is too long for this model.",
            "The model stopped before the text was finished.",
            "The model service refused the request. Check its connection in Settings.",
            "This Mac is offline.",
            "The model took too long to answer.",
            "The model could not be reached. Your text did not change.",
        ])
        #expect([copy.stop, copy.discard, copy.tryAgain, copy.accept]
            == ["Stop", "Discard", "Try again", "Accept"])
        #expect([copy.stopWriting, copy.closeAndKeep, copy.askAgain, copy.acceptHelp] == [
            "Stop writing this suggestion",
            "Close the suggestion and keep your text",
            "Ask for the suggestion again",
            "Put the suggestion in place of your text",
        ])
        #expect([NotesWritingSkill.improveWriting.title, NotesWritingSkill.proofread.title,
                 NotesWritingSkill.shorten.title, NotesWritingSkill.blockImprove.title,
                 NotesWritingSkill.dictationImprove.title]
            == ["Improve writing", "Proofread", "Shorten", "Improve writing", "Improve writing"])
        #expect([NotesSuggestionProvider.pendingText, NotesSuggestionProvider.failedTitle]
            == ["Writing a suggestion", "No suggestion this time"])
        var local = AppConfig()
        local.meetingSummaryBackend = MeetingSummaryBackendOption.gemmaMLX.backend
        #expect(NotesSuggestionProvider.label(config: local) == "Ask · On this Mac")
    }

    @Test("the notes editor names its actions, menus and people in plain words")
    func notesEditorWords() {
        let copy = NotesCopy.Editor.self
        #expect([copy.saved, copy.saving] == ["Saved on this Mac", "Saving"])
        #expect(NotesSavedStatus.saved.label == "Saved on this Mac")
        #expect(NotesSavedStatus.saving.label == "Saving")
        #expect([copy.meetingNotes, copy.emptyHint, copy.addActionItem]
            == ["Meeting notes", "Write a note, or type / for a list", "Add action item"])
        #expect([copy.markDone, copy.markNotDone, copy.orderByOwner, copy.orderInNote] == [
            "Mark as done",
            "Mark as not done",
            "Group the action items by owner",
            "Show the action items in the order of the note",
        ])
        #expect([copy.copiedBlockLink, copy.turnInto, copy.insertBelow, copy.bullet,
                 copy.unassigned, copy.edit, copy.actionItem, copy.dueDate, copy.removeDate] == [
            "Copied a link to this block",
            "Turn into",
            "Insert below",
            "•",
            "Unassigned",
            "Edit",
            "Action item",
            "Due date",
            "Remove date",
        ])
        #expect(NotesBlockEditorSession.turnIntoTitle == "Turn into")
        #expect(NotesListSign.label(.bullet) == "•")
        #expect([copy.noMatchingTypes, copy.noMatchingBlocks, copy.searchBlocks, copy.searchBlockTypes,
                 copy.blockType, copy.searchFormatting, copy.applyLink, copy.cancel] == [
            "No matching types",
            "No matching blocks",
            "Search blocks",
            "Search block types",
            "Block type",
            "Search formatting",
            "Apply link",
            "Cancel",
        ])
        #expect([copy.linkURL, copy.linkPlaceholder, copy.owner, copy.searchPeople, copy.noMatchingPeople,
                 copy.today, copy.tomorrow, copy.nextWeek, copy.editInNote] == [
            "Link URL",
            "Paste or type a link",
            "Owner",
            "Search people",
            "No matching people",
            "Today",
            "Tomorrow",
            "Next week",
            "Edit in the note",
        ])
        #expect(copy.assignTo("Avery Quinn") == "Assign to Avery Quinn")
        #expect(copy.position(3) == "Position 3")
        #expect(copy.addItemFor("Avery Quinn") == "Add item for Avery Quinn")
        #expect(copy.groupCount(name: "Avery Quinn", count: 2) == "Avery Quinn, 2 items")
        #expect(copy.taskLabel(checked: true, text: "Send the list") == "Task, checked, Send the list")
        #expect(copy.taskLabel(checked: false, text: "Send the list") == "Task, unchecked, Send the list")
    }

    // MARK: Templates

    @Test("the Templates manager and page name their shared actions and titles in plain words")
    func templatesSharedWords() {
        #expect([TemplatesCopy.templates, TemplatesCopy.ok, TemplatesCopy.cancel, TemplatesCopy.done,
                 TemplatesCopy.save, TemplatesCopy.delete, TemplatesCopy.deleteEllipsis, TemplatesCopy.edit,
                 TemplatesCopy.editTemplate, TemplatesCopy.duplicate, TemplatesCopy.newTemplate,
                 TemplatesCopy.templateName, TemplatesCopy.nameRequired, TemplatesCopy.importAction,
                 TemplatesCopy.importEllipsis, TemplatesCopy.importing, TemplatesCopy.exportAction,
                 TemplatesCopy.icon, TemplatesCopy.custom, TemplatesCopy.chooseJSONTemplateFile] == [
            "Templates",
            "OK",
            "Cancel",
            "Done",
            "Save",
            "Delete",
            "Delete…",
            "Edit",
            "Edit template",
            "Duplicate",
            "New template",
            "Template name",
            "Enter a template name.",
            "Import",
            "Import…",
            "Importing…",
            "Export",
            "Icon",
            "Custom",
            "Choose a JSON template file",
        ])
        #expect(TemplatesCopy.deleteTitle("Fixture") == "Delete \"Fixture\"?")
        #expect(TemplatesCopy.deleteMessage
            == "This template will be permanently removed. Existing meetings will keep their saved template snapshot.")
        #expect(TemplatesCopy.importTemplatesTitle("Skilled Transcriber")
            == "Import Skilled Transcriber Templates")
        #expect(TemplatesCopy.exportTemplatesTitle("Skilled Transcriber")
            == "Export Skilled Transcriber Templates")
    }

    @Test("the Templates manager speaks its fields, notices and empty state in plain words")
    func templatesManagerWords() {
        let manager = TemplatesCopy.Manager.self
        #expect(MeetingTemplatesManagerLogic.title == "Meeting templates")
        #expect(MeetingTemplatesManagerLogic.emptyTitle == "Create your first template")
        #expect(MeetingTemplatesManagerLogic.emptyDetail
            == "Reuse instructions in Chat and meeting summaries, like “List decisions and next steps.”")
        #expect(MeetingTemplatesManagerLogic.emptyDetail.contains("Reuse instructions in Chat and meeting summaries"))
        #expect([manager.title, manager.emptyTitle, manager.newSkill, manager.editSkill,
                 manager.availableInChat, manager.name, manager.description, manager.prompt] == [
            "Meeting templates",
            "Create your first template",
            "New skill",
            "Edit skill",
            "Available in Chat and meeting summaries.",
            "Name",
            "Description",
            "Prompt",
        ])
        #expect([manager.namePlaceholder, manager.skillDescriptionPlaceholder, manager.skillDescriptionLabel,
                 manager.promptRequired, manager.createTemplate, manager.saveChanges,
                 manager.chooseMarkdownFile, manager.closeEditingHelp, manager.closeManagerHelp] == [
            "Customer follow-up",
            "One line that says what it does",
            "Skill description",
            "Enter the prompt instructions for this template.",
            "Create template",
            "Save changes",
            "Choose a UTF-8 Markdown file under 64 KB.",
            "Finish or cancel template editing before closing.",
            "Close template manager",
        ])
        #expect(manager.importNote("Skilled Transcriber")
            == "Imports the instructions only. Scripts, supporting files and external tools aren’t available in Skilled Transcriber.")
    }

    @Test("the Templates page states its rules, lists, editor and sample in plain words")
    func templatesPageWords() {
        let page = TemplatesCopy.Page.self
        #expect(MeetingTemplatesPageLogic.keptDraftConflictMessage
            == "The stored template changed or was removed. The kept text is open as a new unsaved template.")
        #expect(MeetingTemplatesPageLogic.nameErrorMessage == "Enter a template name.")
        #expect(MeetingTemplatesPageLogic.contentErrorMessage
            == "Write instructions or an output layout for this template.")
        #expect(MeetingTemplatesPageLogic.startersHeading == "Starters · Read only")
        #expect(MeetingTemplatesPageLogic.removeLineTitle == "Remove line")
        #expect(MeetingTemplatesPageLogic.goToErrorTitle == "Go to error")
        #expect(MeetingTemplatesPageLogic.defaultSwitchTitle == "Use for new meetings")
        #expect(MeetingTemplatesPageLogic.defaultSwitchHelp == "Existing meeting notes stay as they are.")
        #expect(MeetingTemplatesPageLogic.layoutRule
            == "When a layout is set the model must follow it, and your instructions guide the content. Leave it empty and your instructions decide the layout.")
        #expect(MeetingTemplatesPageLogic.emptyLayoutHint
            == "Empty. This template uses the layout written in its instructions. Type / to add a block.")
        #expect(MeetingTemplatesPageLogic.textOnlyNote
            == "This layout is edited as plain text, so nothing in it changes by itself.")
        #expect([MeetingTemplatesPageLogic.showAsTextTitle, MeetingTemplatesPageLogic.showAsDocumentTitle,
                 MeetingTemplatesPageLogic.sampleResultTitle, MeetingTemplatesPageLogic.layoutFootnote,
                 MeetingTemplatesPageLogic.noPlaceholdersNote] == [
            "Show as text",
            "Show as document",
            "Sample result",
            "Leave the layout blank to use only your instructions.",
            "This layout has no placeholders.",
        ])
        #expect([MeetingTemplatesPageLogic.autoNote.lead, MeetingTemplatesPageLogic.autoNote.rest] == [
            "Auto is the general fallback.",
            "It is used when a meeting has no template and no default is set, and when the default template is deleted. It does not choose a template for you.",
        ])
        #expect([MeetingTemplatesPageLogic.starterNote.lead, MeetingTemplatesPageLogic.starterNote.rest] == [
            "Starters are read-only.",
            "Duplicate one to change it. Your copy appears under Custom and will not pick up later changes to the starter.",
        ])
        #expect([MeetingTemplatesPageLogic.starterNotice.title, MeetingTemplatesPageLogic.starterNotice.message] == [
            "Read-only starter",
            "Duplicate to customize a copy. Set as default uses this version for future meetings.",
        ])
        #expect([MeetingTemplatesPageLogic.firstTemplate.title, MeetingTemplatesPageLogic.firstTemplate.detail] == [
            "Create your first template",
            "Start with a blank template or copy a starter.",
        ])
        #expect(MeetingTemplatesPageLogic.previewSampleNotice
            == "This preview uses a sample on this Mac. It runs without a model.")
        #expect(MeetingTemplatesPageLogic.brokenLayoutNote == "Fix the layout to see its preview.")
        #expect(page.brokenLayoutNote == "Fix the layout to see its preview.")
        #expect([page.autoKind, page.builtInKind, page.customTemplate] == ["Auto", "Built-in", "Custom template"])
        #expect([page.createLayoutFromHeadings, page.keepInstructionsOnly, page.keepInstructionsNoteEnding] == [
            "Create layout from headings",
            "Keep instructions only",
            "Keep instructions only if you want the model to write every section.",
        ])
        #expect([page.instructions, page.outputLayout, page.optional, page.insertPlaceholder,
                 page.whatIsSent, page.noInstructions] == [
            "Instructions",
            "Output layout",
            "Optional",
            "Insert placeholder",
            "What is sent to the model",
            "No instructions. The output layout is sent alone.",
        ])
        #expect([page.removeLineTitle, page.goToErrorTitle, page.malformedPlaceholder,
                 page.unclosedPlaceholder, page.outputLayoutTooLong, page.validationDefaultMessage] == [
            "Remove line",
            "Go to error",
            "Malformed placeholder",
            "Unclosed placeholder",
            "Output layout is too long",
            "Remove the line or use Insert placeholder.",
        ])
        #expect(page.unknownPlaceholder("{{owner}}") == "Unknown placeholder {{owner}}")
        #expect(page.lineNumber(3) == "Line 3")
        #expect(page.errorPosition(3) == "1 of 3")
        #expect(MeetingTemplatesPageLogic.validationSummary(errorCount: 1) == "1 placeholder error blocks saving.")
        #expect(MeetingTemplatesPageLogic.validationSummary(errorCount: 2) == "2 placeholder errors block saving.")
        #expect([page.importTemplatesAction, page.exportTemplatesAction] == [
            "Import templates…",
            "Export templates…",
        ])
        #expect(page.importTitle(isImporting: true) == "Importing…")
        #expect(page.importTitle(isImporting: false) == "Import…")
        #expect(page.defaultForNewMeetings == "Default for new meetings")
        #expect(page.customLayout == "Custom layout")
        #expect(page.instructionsOnly == "Instructions only")
        #expect(MeetingTemplatesPageLogic.listMetadata(isDefault: true, hasLayout: true, isStarter: false)
            == "Default for new meetings")
        #expect(MeetingTemplatesPageLogic.listMetadata(isDefault: false, hasLayout: true, isStarter: false)
            == "Custom layout")
        #expect(MeetingTemplatesPageLogic.listMetadata(isDefault: false, hasLayout: false, isStarter: false)
            == "Instructions only")
        #expect(MeetingTemplatesPageLogic.listMetadata(isDefault: false, hasLayout: true, isStarter: true) == nil)
    }

    @Test("the Templates helper note counts headings, sections and the limit in plain words")
    func templatesHelperNoteWords() {
        let many = MeetingTemplatesPageLogic.headingHelperNote(headingCount: 7, withoutPlaceholder: 4)
        #expect(many.lead == "Your instructions contain 7 headings.")
        #expect(many.rest.contains("copies them here."))
        #expect(many.rest.contains("so the other 4 sections would keep the text you write under them."))
        let one = MeetingTemplatesPageLogic.headingHelperNote(headingCount: 2, withoutPlaceholder: 1)
        #expect(one.rest.contains("so the other section would keep the text you write under it."))
        let all = MeetingTemplatesPageLogic.headingHelperNote(headingCount: 1, withoutPlaceholder: 1)
        #expect(all.lead == "Your instructions contain 1 heading.")
        #expect(all.rest.contains("so 1 section would keep"))
        let none = MeetingTemplatesPageLogic.headingHelperNote(headingCount: 3, withoutPlaceholder: 0)
        #expect(none.rest.hasSuffix("Each one gets a placeholder the model fills."))
        #expect(MeetingTemplatesPageLogic.headingHelperNote(headingCount: 2, withoutPlaceholder: 1).rest
            .hasSuffix("Keep instructions only if you want the model to write every section."))
        let six = MeetingTemplatesPageLogic.headingHelperNote(headingCount: 6, withoutPlaceholder: 3)
        #expect(six.rest.contains("names a summary, actions or decisions"))
        #expect(six.rest.contains("3 sections"))
        let note = MeetingTemplatesPageLogic.headingHelperNote(headingCount: 2, withoutPlaceholder: 1)
        #expect(note.rest.contains("so the other section would keep the text you write under it"))
        #expect(MeetingTemplatesPageLogic.headingHelperNote(headingCount: 2, withoutPlaceholder: 2).rest
            .contains("so 2 sections would keep"))
    }

    @Test("the Templates validation notice names its error, line and repair in plain words")
    func templatesValidationWords() throws {
        let skeleton = "# {{title}}\n\n{{owner}}"
        let check = MeetingTemplatesPageLogic.validateSave(name: "Fixture", prompt: "", skeleton: skeleton)
        let first = try #require(check.skeletonDiagnostics.first)
        let notice = MeetingTemplatesPageLogic.validationNotice(for: first, line: 3)
        #expect(notice.title == "Unknown placeholder {{owner}} · Line 3")
        #expect(notice.actionTitle == "Remove line")
        #expect(notice.message == "Remove the line or use Insert placeholder.")
        #expect(MeetingTemplatesPageLogic.validationNotice(for: first, line: 3, errorCount: 3).title
            == "Unknown placeholder {{owner}} · Line 3 · 1 of 3")
    }

    @Test("the Templates editors, leave guard, notices and draft keeper keep their plain words")
    func templatesEditorAndKeeperWords() {
        let page = TemplatesCopy.Page.self
        #expect(MeetingTemplatesPageLogic.editorKindLabel(isNew: false) == "Custom template")
        #expect(MeetingTemplatesPageLogic.editorKindLabel(isNew: true) == "New template")
        #expect(MeetingTemplatesPageLogic.leavePrompt(destination: "Weekly recap")
            == "Discard your changes to open Weekly recap.")
        #expect(MeetingTemplatesPageLogic.leavePrompt(destination: nil) == "Discard your changes to continue.")
        #expect(MeetingTemplatesPageLogic.leavePrompt(destination: page.destinationNewTemplate)
            == "Discard your changes to open a new template.")
        #expect(page.destinationNewTemplate == "a new template")
        #expect(page.destinationTemplateList == "the template list")
        #expect(page.destinationCopy("Weekly") == "a copy of Weekly")
        #expect(MeetingTemplatesPageLogic.instructionsHelp(hasLayout: false)
            == "Sent with every summary. Write the sections you want, what goes in each and the tone. Placeholders such as {{title}} are not filled here.")
        #expect(MeetingTemplatesPageLogic.instructionsHelp(hasLayout: true)
            == "Sent with every summary, before the layout. Describe focus and tone. The layout below decides the headings.")
        #expect(MeetingTemplatesPageLogic.layoutHelp(hasLayout: false)
            == "The exact headings and order of the notes. When a layout is set the model must follow it, and your instructions guide the content. Leave it empty and your instructions decide the layout.")
        #expect(MeetingTemplatesPageLogic.layoutHelp(hasLayout: true)
            == "The model keeps these headings in this order and replaces each placeholder. Any other line is kept as you wrote it.")
        #expect(MeetingTemplatesPageLogic.instructionsHelp(hasLayout: false).contains("Write the sections you want"))
        #expect(MeetingTemplatesPageLogic.instructionsHelp(hasLayout: true).contains("The layout below decides the headings."))
        #expect(MeetingTemplatesPageLogic.layoutHelp(hasLayout: false).hasSuffix(MeetingTemplatesPageLogic.layoutRule))
        #expect(MeetingTemplatesPageLogic.layoutHelp(hasLayout: true).hasPrefix("The model keeps these headings"))
        #expect(MeetingTemplatesPageLogic.outlineIntro(sectionCount: 0).contains("the model decides the layout"))
        #expect(MeetingTemplatesPageLogic.outlineIntro(sectionCount: 3).hasSuffix("the sections the model is asked for:"))
        #expect(MeetingTemplatesPageLogic.autoNote.rest.contains("It does not choose a template for you."))
        #expect(MeetingTemplatesPageLogic.starterNote.rest.contains("will not pick up later changes"))
        #expect(MeetingTemplatesPageLogic.layoutCaption("## Notes") == "This layout has no placeholders.")
        #expect(MeetingTemplatesPageLogic.openStarterNotice(isAuto: false).title == "Read-only starter")
        #expect(MeetingTemplatesPageLogic.importTitle(isImporting: true) == "Importing…")
        #expect(MeetingTemplatesPageLogic.PrimaryAction.duplicate.title == "Duplicate to edit")
        #expect([MeetingTemplatesPageLogic.PrimaryAction.save.title,
                 MeetingTemplatesPageLogic.PrimaryAction.edit.title,
                 MeetingTemplatesPageLogic.PrimaryAction.goToError.title]
            == ["Save", "Edit template", "Go to error"])
        #expect(page.templateNameLabel("Weekly") == "Template name, Weekly")
        #expect(page.noLayoutHelp("Auto") == "None. Auto uses the layout written in its instructions.")
        #expect([page.yourTemplates, page.starters, page.defaultBadge, page.changeIcon, page.moveUp,
                 page.moveDown, page.startFromStarter, page.setAsDefault] == [
            "Your templates",
            "Starters",
            "Default",
            "Change icon",
            "Move up",
            "Move down",
            "Start from a starter",
            "Set as default",
        ])
        #expect([page.showEditorHelp, page.showExampleHelp, page.example, page.shown, page.hidden,
                 page.templateEditor, page.editNameHint, page.chooseTemplate, page.selectTemplate,
                 page.noSelectionTitle, page.noSelectionDetail, page.iconPicker, page.examplePanelWidth,
                 page.backToTemplates, page.dismissMessage, page.dismissKeptDraft, page.keepEditing,
                 page.discardChanges, page.leaveDraftTitle, page.examplePanelWidth] == [
            "Show the editor",
            "Show the example",
            "Example",
            "Shown",
            "Hidden",
            "Template editor",
            "Click to edit the name",
            "Choose a template",
            "Select a template",
            "Select a template or create one",
            "Choose a starter or custom template in the list, or create a new template.",
            "Icon picker",
            "Example panel width",
            "Back to templates",
            "Dismiss message",
            "Dismiss kept draft message",
            "Keep editing",
            "Discard changes",
            "Leave this draft?",
            "Example panel width",
        ])
        #expect([page.cannotSaveYet, page.saveFailed, page.templateSaved, page.importAlreadyRunning] == [
            "Cannot save the template yet.",
            "Could not save the template to config.json.",
            "Template saved.",
            "An import is already running.",
        ])
        let keeper = TemplatesCopy.DraftKeeper.self
        #expect(keeper.movedOne("/tmp/draft.json")
            == "The kept template draft could not be read. It was moved to /tmp/draft.json.")
        #expect(keeper.movedMany(earlier: "/tmp/a.json", last: "/tmp/b.json")
            == "Kept template drafts could not be read. They were moved to /tmp/a.json and /tmp/b.json.")
        #expect(keeper.blocked("/tmp/draft.json")
            == "The kept template draft could not be read or moved aside. It remains at /tmp/draft.json.")
        #expect(keeper.blocked("draft") + keeper.blockedCurrentSuffix
            == "The kept template draft could not be read or moved aside. It remains at draft. The current draft could not be written and stays in memory only. The app will try again with the next change.")
        #expect(keeper.blockedCurrentSuffix
            == " The current draft could not be written and stays in memory only. The app will try again with the next change.")
        #expect(keeper.removalFailed
            == "The kept template draft could not be removed. The app will try again with the next change.")
        #expect(keeper.writeFailed
            == "The unsaved template draft could not be written. It stays in memory and the app will try again with the next change.")
        #expect(keeper.writeFailed.contains("stays in memory"))
        #expect(keeper.blockedCurrentSuffix.contains("current draft could not be written"))
    }
}
