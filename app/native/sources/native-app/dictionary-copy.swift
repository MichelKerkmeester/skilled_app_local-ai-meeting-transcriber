// ───────────────────────────────────────────────────────────────
// MODULE: Dictionary Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

/// The words the Dictionary page says about the words, grouped by the part that speaks them.
enum DictionaryPageCopy {
    static let noCategory = "No category"
    static let edit = "Edit"
    static let save = "Save"
    static let cancel = "Cancel"
    static let ok = "OK"
    static let close = "Close"
    static let delete = "Delete"
    static let addForm = "Add a heard form"
    static let reviewEmptyTitle = "Nothing to review"
    static let reviewEmptyDetail = "Suggested corrections stand here until you decide."

    static func day(_ date: Date) -> String { DictionaryTable.addedLabel(date) }

    static func words(_ count: Int) -> String { count == 1 ? "1 word" : "\(count) words" }

    static func corrections(_ count: Int) -> String { count == 1 ? "1 correction" : "\(count) corrections" }

    /// "7 words · 98 corrections since 26.12.2026".
    static func footer(words count: Int, corrections total: Int, since: Date?) -> String {
        var text = "\(words(count)) · \(corrections(total))"
        if let since { text += " since \(day(since))" }
        return text
    }

    /// The pane's line under the word: the count with the day counting began, then the last use.
    /// The count stands in the short wording of the page footer, so it holds one line in the pane.
    static func facts(count: Int, since: Date?, lastUsed: Date?, now: Date = Date()) -> String {
        let began = since.map { " since \(day($0))" } ?? ""
        guard count > 0 else { return corrections(count) + began }
        var text = corrections(count) + began
        // The last use is one unbreakable phrase, so a facts line that needs two lines breaks
        // between the count with its day and the last use, never inside the phrase.
        if let lastUsed { text += " · Last\u{00A0}used\u{00A0}\(relativeDay(lastUsed, now: now))" }
        return text
    }

    static func relativeDay(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String {
        if calendar.isDate(date, inSameDayAs: now) { return "today" }
        if let yesterday = calendar.date(byAdding: .day, value: -1, to: now),
           calendar.isDate(date, inSameDayAs: yesterday) { return "yesterday" }
        return day(date)
    }

    static func rowLabel(word: String, category: CustomWordCategory?, heard: [String],
                         tags: [String] = [], count: Int) -> String {
        var parts = [word, category?.title ?? noCategory,
                     heard.isEmpty ? "no heard forms" : "heard as \(heard.joined(separator: ", "))"]
        if !tags.isEmpty { parts.append(Table.tags(tags.joined(separator: ", "))) }
        parts.append(corrections(count))
        return parts.joined(separator: ", ")
    }

    static func deleteWordsAction(_ count: Int) -> String { count == 1 ? "Delete word" : "Delete words" }
    static func deleteTitle(words count: Int) -> String { DictionaryBrowser.deleteTitle(count: count) }

    static func deleteMessage(words: Int, forms: Int) -> String {
        let subject = words == 1 ? "the word" : "the selected words"
        let count = forms == 1 ? "its 1 form" : (words == 1 ? "all \(forms) of its forms" : "all \(forms) of their forms")
        return "Removes \(subject) and \(count) from the dictionary. Export it first to keep a copy."
    }

    static func problem(_ problem: DictionaryGroupDraft.Problem) -> String {
        switch problem {
        case .emptyWord: return "A word can't be empty"
        case .emptyForm: return "A heard form can't be empty"
        case .noForm: return "A word needs one form. Delete the word to remove it"
        case .taken(let spelling): return "\(spelling) already exists"
        }
    }

    /// The band names of the Match threshold presets.
    enum Presets {
        static let strict = "Strict"
        static let standard = "Default"
        static let loose = "Loose"

        static func title(_ name: String, _ percent: Int) -> String { "\(name), \(percent)%" }
    }

    /// The words that stand around the table of written words.
    enum List {
        static let searchPlaceholder = "Search words…"
        static let matchTerm = "Match"
        static let matchTermExplanation = "Match is how close the heard word must sound before Write as replaces it."
        static let matchMenuSubtitle = "How close the heard word must sound."
        static let theOneWord = "the one word"
        static let noWordsMatchFilters = "No words match the filters"
        static let clearFilters = "Clear filters"
        static let showAllWords = "Show all words"
        static let clearSearch = "Clear search"
        static let spelledOutNames = ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten"]
        static let tagsPanelAdd = "Add tag…"
        static let tags = "Tags"
        static let untagged = "Untagged"
        static let allWords = "All words"
        static let openWordTitle = "Open word"
        static let newRowBadge = "New"
        static let blankReplacementHint = "Leave Write as blank to keep the spoken spelling."
        static let addTagTitle = "Add tag"
        static let setMatchTitle = "Set match"

        static func allWordsPhrase(_ spelled: String) -> String { "all \(spelled) words" }
        static func clearFiltersToSee(_ all: String) -> String { "Clear the filters to see \(all)." }
        static func noWordsMatch(_ words: String) -> String { "No words match “\(words)”" }
        static func clearSearchAndFiltersToSee(_ all: String) -> String {
            "Clear the search and the filters to see \(all)."
        }
        static func clearSearchToSee(_ all: String) -> String { "Clear the search to see \(all)." }
        static func tagsFor(_ name: String) -> String { "Tags for \(name)" }
        static func bulkThresholdLabel(_ count: Int) -> String {
            "Set match for \(count) \(count == 1 ? "word" : "words")"
        }
        static func bulkTagLabel(_ count: Int) -> String {
            "Add tag to \(count) \(count == 1 ? "word" : "words")"
        }
        static func bulkDeleteLabel(_ count: Int) -> String {
            "Delete \(count) \(count == 1 ? "word" : "words")"
        }
        static func bulkDeleteAction(_ count: Int) -> String { bulkDeleteLabel(count) + "…" }
        static func filterCount(_ count: Int) -> String { "\(count) filters" }
        static func duplicateMessage(_ word: String) -> String {
            "\(word) already exists. Enter a different spelling or open the existing word."
        }
        static func deleteLabel(_ count: Int) -> String { "Delete \(count)" }
        static func ofTotal(visible: Int, total: Int) -> String { "\(visible) of \(total)" }
    }

    /// The words of the table cells and their VoiceOver lines.
    enum Table {
        static let sameAsHeard = "Same as heard"
        static let writtenSameAsHeard = "written the same as heard"

        static func writtenAs(_ replacement: String) -> String { "written as \(replacement)" }
        static func match(_ percent: String, _ band: String) -> String { "match \(percent), \(band)" }
        static func tags(_ joined: String) -> String { "tags \(joined)" }
        static func moreTags(_ count: Int) -> String { "+\(count)" }
        static func added(_ day: String) -> String { "added \(day)" }
    }

    /// The words of the tag editor and the tag picker panel.
    enum Browser {
        static let toReview = "To review"
        static let selected = "Selected"
        static let notSelected = "Not selected"
        static let partlySelected = "Partly selected"
        static let selectShownWords = "Select all shown words"
        static let clearShownMarks = "Clear marks of shown words"
        static let shownWordsMarked = "Shown words marked"
        static let newTag = "New tag"
        static let existingTags = "Existing tags"
        static let onThisWord = "On this word"
        static let remove = "Remove"
        static let tagLabel = "Tag"
        static let searchOrCreateTag = "Search or create a tag"

        static func searchFilterSuffix(_ filter: String) -> String { " and filter \(filter)" }
        static func hiddenBySearch(word: String, search: String, filter: String) -> String {
            "Saved “\(word)”, hidden by the active search “\(search)”\(filter). Clear filters to see it."
        }
        static func hiddenByFilter(word: String, filter: String) -> String {
            "Saved “\(word)”, hidden by the active filter: \(filter). Clear filters to see it."
        }
        static func removeTag(_ tag: String) -> String { "Remove tag \(tag)" }
        static func addTag(_ tag: String) -> String { "Add tag \(tag)" }
        static func createTag(_ tag: String) -> String { "Create tag “\(tag)”" }
    }

    /// The words of the pane beside the table.
    enum WordDetail {
        static let heardAs = "Heard as"
        static let inYourMeetings = "In your meetings"
        static let noSentences = "No sentences from meetings yet."
        static let word = "Word"
        static let category = "Category"
        static let none = DictionaryPageCopy.noCategory
        static let addATag = "Add a tag"
        static let details = "Details"
        static let matching = "Matching"
        static let tags = "Tags"
        static let match = "Match"
        static let notSet = "not set"
        static let add = "Add"
        static let newForm = "New form"
        static let panelWidthLabel = "Word panel width"

        static func spokenForm(_ word: String, _ facts: String) -> String { "\(word), \(facts)" }
        static func factsMatch(_ term: String, _ percent: String, _ band: String) -> String {
            "\(term) \(percent) \(band)"
        }
        static func tags(_ joined: String) -> String { "Tags \(joined)" }
        static func added(_ day: String) -> String { "Added \(day)" }
        static func open(_ title: String) -> String { "Open \(title)" }
        static func heardAsValue(_ text: String) -> String { "Heard as: \(text)" }
        static func remove(_ spelling: String) -> String { "Remove \(spelling)" }
    }

    /// The words around the page: its bar, its search and sort, and its file panels.
    enum Page {
        static let title = "Dictionary"
        static let viewLabel = "Dictionary view"
        static let searchLabel = "Search words and replacements"
        static let searchShortPlaceholder = "Search"
        static let importing = "Importing…"
        static let exporting = "Exporting…"
        static let importPanelMessage = "Choose a JSON dictionary file"
        static let importPrompt = "Import"
        static let exportPrompt = "Export"

        static func sortBy(_ title: String) -> String { "Sort by \(title)" }
        static func sortedAnnouncement(_ title: String) -> String { "Sorted by \(title)" }
        static func selectedCount(_ count: Int) -> String { "\(count) selected" }
        static func importPanelTitle(app: String) -> String { "Import \(app) Dictionary" }
        static func exportPanelTitle(app: String) -> String { "Export \(app) Dictionary" }
    }

    /// The words of the Actions panel and the toasts the page shows.
    enum Actions {
        static let customMatch = "Custom match…"
        static let editWord = "Edit word"
        static let duplicate = "Duplicate"
        static let select = "Select"
        static let deselect = "Deselect"
        static let deleteWord = "Delete word…"
        static let clearSelection = "Clear selection"
        static let newTag = "New tag…"
        static let allTags = "All tags"
        static let show = "Show"
        static let threshold = "Threshold"
        static let sort = "Sort"
        static let selectAllShownWords = "Select all shown words"
        static let exportDictionary = "Export dictionary…"
        static let review = "Review"
        static let clear = "Clear"
        static let deleteAction = "Delete…"
        static let typeAWordFirst = "Type a word first"

        static func selectWord(_ word: String) -> String { "Select \(word)" }
        static func deselectWord(_ word: String) -> String { "Deselect \(word)" }
        static func saved(_ word: String) -> String { "Saved \(word)" }
        static func added(_ word: String) -> String { "Added \(word)" }
        static func thresholdSet(_ name: String, _ percent: String) -> String { "Threshold set to \(name), \(percent)" }
        static func tagged(_ count: Int, _ tag: String) -> String {
            "Tagged \(DictionaryPageCopy.words(count)) \(tag)"
        }
        static func deletedWords(_ count: Int) -> String {
            count == 1 ? "Word deleted" : "\(count) words deleted"
        }
    }

    /// The words of a word row and the new word row.
    enum Row {
        static let noTags = "No tags"
        static let marked = "Marked"
        static let focused = "Focused"
        static let moreActions = "More actions"
        static let newWordHeardAs = "New word, heard as"
        static let writeAs = "Write as"
        static let newWordWriteAs = "New word, write as"
    }

    /// The words of the Match cell, its panel and the new word row's match button.
    enum Match {
        static let percentPlaceholder = "85"
        static let percentLabel = "Threshold percent"
        static let percentSign = "%"
        static let sliderLabel = "Matching threshold"

        static var thresholdTitle: String { "\(DictionaryPageCopy.List.matchTerm) threshold" }
        static var panelHelp: String {
            DictionaryPageCopy.List.matchTermExplanation + " The arrow keys step by one on the Match cell."
        }

        static func help(percent: String, band: String) -> String {
            "\(percent), \(band). \(DictionaryPageCopy.List.matchTermExplanation)"
        }
        static func accessibilityLabel(_ percent: String, _ band: String) -> String {
            "Match \(percent), \(band)"
        }
    }

    /// The words of the page's alerts.
    enum Dialogs {
        static let enableAccessibilityTitle = "Turn on dictionary suggestions?"
        static let enable = "Turn on suggestions"

        static func enableAccessibilityMessage(app: String) -> String {
            "They read the text of the app in front for a moment after you dictate. Grant Accessibility access, then reopen \(app)."
        }
    }
}

/// The words and choices of the review queue, kept apart from the view so tests read them.
enum DictionaryReviewCopy {
    static let addWord = "Add word"
    static let notMistake = "Not a mistake"
    static let later = "Later"
    static let shouldBe = "Should be"
    static let category = "Category"
    static let newWord = "New word"
    static let addVariant = "Add variant"
    static let noRecordingLine = "The recording for this place is not kept."
    static let noMeetingLine = "No saved meeting holds this word."
    static let readingLine = "Reading meetings…"
    static let emptyTitle = "Nothing to review"
    static let emptyDetail = "Suggestions you put off come back tomorrow."
    static let switchesOffDetail = "Turn on a kind of suggestion and words to check will stand here."
    static let turnSuggestionsOn = "Turn suggestions on"
    static let turnSuggestionsOff = "Turn suggestions off"
    static let suggestNearMatches = "Suggest near matches"
    static let turnNearMatchesOn = "Turn near matches on"
    static let turnNearMatchesOff = "Turn near matches off"
    static let undoFix = "Undo fix"
    static let undoTheLastFix = "Undo the last fix"
    static let undo = "Undo"
    static let undoLastAnswer = "Undo the last answer"
    static let suggestionRestored = "Suggestion restored."
    static let dismiss = "Dismiss"
    static let dismissUndoOffer = "Dismiss the undo offer"
    static let previousSuggestion = "Previous suggestion"
    static let nextSuggestion = "Next suggestion"
    static let noMeetingMatch = "No meeting match"
    static let typeWordFirst = "Type the word first."
    static let wordCouldNotBeAdded = "The word could not be added."
    static let dismissedMessage = "Not a mistake. This pair will not be offered again."
    static let deferredMessage = "Put aside until tomorrow."
    static let becomes = "becomes"
    static let pause = "Pause"
    static let play = "Play"
    static let pauseSentence = "Pause the sentence"
    static let playSentence = "Play the sentence"
    static let playing = "Playing"
    static let paused = "Paused"

    static func heardTimes(_ count: Int) -> String {
        count == 1 ? "Heard once" : "Heard \(count) times"
    }

    static func reviewedToday(_ count: Int) -> String {
        "\(count) reviewed today"
    }

    /// The fix box words. The count stands here first, so a fix is never pressed blind.
    static func fixLabel(matches: Int, meetings: Int) -> String {
        if matches == 1, meetings == 1 { return "Fix 1 match in 1 meeting" }
        if matches == 1 { return "Fix all 1 match across \(meetings) meetings" }
        if meetings == 1 { return "Fix all \(matches) matches in 1 meeting" }
        return "Fix all \(matches) matches across \(meetings) meetings"
    }

    static func fixDone(matches: Int, meetings: Int) -> String {
        "\(fixLabel(matches: matches, meetings: meetings)) done."
    }

    static func laterHelp() -> String { "\(later): show again tomorrow" }

    static func laterLabel() -> String { "\(later), show again tomorrow" }

    static func placeFacts(day: String, time: String) -> String {
        "\(day) · \(time) into meeting"
    }

    static func length(_ time: String) -> String { "Length \(time)" }

    static func addResult(_ report: DictionaryWordFixReport?) -> String {
        guard let report else { return "Added word." }
        var text = "Added word."
        if report.changedMeetingCount > 0 {
            text += " Fixed \(report.changedMatchCount) \(report.changedMatchCount == 1 ? "match" : "matches") in \(report.changedMeetingCount) \(report.changedMeetingCount == 1 ? "meeting" : "meetings")."
        }
        if report.skippedCount > 0 {
            text += " Skipped \(report.skippedCount) \(report.skippedCount == 1 ? "meeting" : "meetings")."
        }
        return text
    }

    static func undoResult(_ outcome: DictionaryWordFixUndoReport) -> String {
        var text = "Undone. Restored \(outcome.restoredMeetingIDs.count) \(outcome.restoredMeetingIDs.count == 1 ? "meeting" : "meetings")."
        if !outcome.skippedMeetingIDs.isEmpty {
            text += " Skipped \(outcome.skippedMeetingIDs.count) \(outcome.skippedMeetingIDs.count == 1 ? "meeting" : "meetings")."
        }
        return text
    }

    static func queueLabel(suggestion: DictionarySuggestion, badge: DictionaryReviewBadge,
                           meetingTitle: String?, day: String) -> String {
        var parts = ["\(suggestion.observed), becomes \(suggestion.replacement), \(badge.title)"]
        if let meetingTitle, !meetingTitle.isEmpty {
            parts.append(meetingTitle)
        } else if !suggestion.appDisplayName.isEmpty {
            parts.append(suggestion.appDisplayName)
        }
        if !day.isEmpty { parts.append(day) }
        return parts.joined(separator: ", ")
    }

    static func sentenceLabel(_ place: DictionarySuggestionEvidence.Place) -> String {
        "Heard \(place.heard) in \(place.title): \(place.text)"
    }
}

/// The Suggestions row explains near its label what turning suggestions on does, and hands
/// VoiceOver the label, the switch value and the hint together as one control.
enum DictionarySuggestionCopy {
    static let label = "Dictionary suggestions"
    static let description = "Suggest corrections for words that dictation gets wrong."
    static let hint = "Briefly reads focused app text after dictation to detect corrections."

    static func accessibilityValue(isOn: Bool) -> String {
        isOn ? "On" : "Off"
    }
}

/// The empty Dictionary page copy its controls draw.
enum DictionaryEmptyCopy {
    static let title = "No custom words yet"
    static let detail = "Add a name or phrase to improve local transcription."
    static let addTitle = "Add word"
    static let importTitle = "Import dictionary…"
}
