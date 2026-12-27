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
}
