---
title: "Dictations history"
description: "The Dictations page lists every dictation in full as a feed grouped by day, with day counts, Play for kept sound, Improve and Into a note on the chosen entry, plus search, app, date and source filters."
trigger_phrases:
  - "dictations history"
  - "dictation history"
  - "dictation filters"
  - "delete a dictation"
  - "keep dictation sound"
  - "improve a dictation"
  - "into a note"
version: 1.1.0.0
---

# Dictations history

## 1. OVERVIEW

The Dictations page lists every dictation in full as a feed grouped by day. Each entry shows its time, its app, its whole text, its word count, a Play button with the length of its kept sound and a Copy button. The newest entry is chosen when the page opens. The chosen entry also offers Improve writing and Into a note under its text. A narrow page puts these buttons on a second line. A person opens the page to read an earlier dictation again, copy it, hear it, improve its words or make a note from it.

---

## 2. HOW IT WORKS

### Search and day figures

The action bar heads the page with the title "Dictations". A bare 48 point search bar with the placeholder "Search dictations…" stands under it, with an "All apps" scope chip when the stored rows name target apps and a "Date range" chip showing the selected range beside it. The source picker stands beside the chips when it applies, and "Record voice note" stands there too for voice note users. Typing searches every stored dictation under the page's filters through `searchDictations`, 150 milliseconds after the last key. The bar is the shared `TranscriberSearchBar`, with only the caret on focus. While a search is typed, matches are highlighted in the text and the bar shows the total after the field, such as "15 matches in 13 dictations". Each day heading counts the dictations and words of that day under the filters and the search, computed in the store over every dictation of the day and not only the loaded ones. A press on those figures opens the word section of Insights. Recordings to recover show above the feed.

### Feed entries and keyboard actions

The screen reads `dictationRows` and groups them by the day of each `timestamp` under "Today", "Yesterday" or a weekday with its date. Each entry stands in one grid: the time in a tabular column, the app name with its tags under it, the whole text wrapping up to the reading width, the word count, Play with the length and Copy. The columns stand at one x on every entry and a rule parts two entries. In a narrow window the words hide first, then the app moves above the text, then Play and Copy move under it.

The newest entry is chosen when the page opens. Up and down move the choice and scroll it into view. A click chooses. Return and Command C copy the chosen entry, and the action bar names Copy text with Command C. Command C copies selected words when text is selected. Command-Return pastes the chosen text into the app that was in front before Skilled Transcriber. Each row also has its own Copy button, and a toast says what was copied. The whole text stands in the feed, so Command Y only opens more for entries with a computer use trace, and those entries keep their "Copy CUA trace" action. Control-X opens the alert titled "Delete dictation" with the message "Are you sure you want to delete this dictation? This cannot be undone." and a "Delete" button that calls `deleteDictation`. The dictation row and its computer use trace clear in one transaction, and the kept sound is removed only after that commit. When the database refuses, the alert "Couldn't Delete Dictation" says why, the row, trace and sound stay, and no success toast appears. Command-K lists the row actions and then "Record voice note", "Ask about dictations" (Command-J), "Date range", "Open insights" and "Setup", which holds "App formatting…" and the sync command one level down. A right click on an entry offers the same actions. Escape closes the composer first, then clears the search, and a second Escape gives the keyboard back to the list.

### Improve and Into a note

Improve stands under the chosen entry and in its actions. A press asks a model and shows the proposed text in the suggestion card of the notes editor under the entry, with Accept, Discard and Retry. Nothing is sent before the press. Improve uses a model on this Mac by default. It uses the hosted text model the person set only after the page names that provider and the person says yes at the first use. A no keeps the model on this Mac. When no model is available, Improve says to download a model on this Mac in Models or to choose a provider in Settings.

Accept replaces the text of the dictation and keeps the spoken text on this Mac. The entry then offers Show original and Undo, also after a restart, and Command Z undoes right after an accept. A second accept keeps the first original. The word count of the entry and of its day stays the number that was spoken. Deleting the dictation or clearing the history removes both texts.

Into a note makes one meeting of state note only with the dictation text as its notes, a title from its first words and its time, then opens it. It goes to Unfiled, and "Into a note in folder…" in the actions offers a folder instead. The dictation stays. Private mode disables the button. A second press from the same dictation makes a second note only after a confirmation.

### Kept sound

The sound of each dictation spoken on this Mac is kept as one WAV file per dictation in the "Dictation Sound" folder of the app data on this Mac, on the standard path, on the streaming path and from a recovered recording. The folder is readable by the user account only and left out of backups. Keeping it moves the finished recording after delivery and off the main actor, so it delays neither the paste nor the save of the text. A dictation whose sound cannot be kept is saved as before and shows its length without Play. Dictations made before this version show their length without Play.

Play stands in the row, under the chosen entry and in the Command Y detail when the sound is kept. A press plays it and the button reads Stop. One dictation plays at a time. Playing stops when the page is left or a dictation starts. The length reads from the recorder format, about 1.9 MB a minute at 16000 samples a second, one channel and 16 bits.

The setting "Keep dictation sound" in Settings under General, "Sync and storage", offers Off, 1 day, 7 days, 30 days and 90 days and starts at 7 days. It shows the size of the kept sound and has a button that deletes it. A shorter time or Off deletes the files that fall outside it after a confirmation. Files older than the set time are deleted at launch, once a day while the app runs and after a sync. Deleting a dictation deletes its sound after its history row clears. Clearing the history clears its rows and traces first and deletes the whole folder after that. A file without a living dictation is deleted by the same clean up, which also covers a delete made on another device.

In private mode no sound is kept, and a dictation that started in private mode keeps none even if the mode is turned off before it ends. The kept sound is never synced, exported, shared, dragged out or handed to a model, a hook or the command line tool.

### Action bar and filters

The action bar heads the page, above the search field, with the count and the active filters on the left. A search that leaves every dictation shows no count there, since the search row counts what it found. While the selected entry has text, it names Copy text with Command C as the primary action and the paste destination with Command-Return beside it, naming the app that was in front before this window, or "Paste to front app" when none is known. In place of the count it carries the notice "Format words per app" with a "Set up" button and a close button until app formatting is set up or skipped, then "Sync with iPhone or iPad" with the sync flow's button until it is closed. Both closes are saved. The date menu offers "All time", "Last 2 days", "Last week", "Last 2 weeks", "Last month" and "Last 3 months". A range appears only after the oldest row reaches back far enough. A source picker with "All", "This Mac" and "From iPhone" appears when a companion device is known or synced mobile history exists, and the "All apps" chip in the search bar when the stored rows name target apps. When the list reaches the end, `loadMoreDictations` adds the next page while `hasMoreDictations` is true. The empty-state title is "Dictate into any text field" for a first-time page, "No dictations match these filters" for a filter miss, "No dictations match “<term>”" for a search or "No matching dictations" when the term is blank, "Microphone access is off" without microphone permission and "No dictation shortcut" without a shortcut. "No dictations yet" is the first-time action-bar footer.

### Library page review

The Matches board governs the page. The date filter is a labelled chip beside All apps. Search highlights every occurrence through the shared `TranscriberSearchHighlightLogic`, reads occurrences apart from records such as "15 matches in 13 dictations", and the action bar reads record counts such as "13 of 32 dictations" through one `TranscriberMatchCount` style. The action panel header names the selection by day, time and source such as "Today at 16:42 · Notes", paste commands name the known destination such as "Paste into Mail", setup commands group under Setup, and keyboard movement centers whole entries. A dismissed setup tip stays hidden for the session, Set up stays outlined and setup stays reachable under Setup in Actions.

---

When no dictation exists yet, the page defers counts, filters and formatting tips until a first session and centers the shared empty state: "Dictate into any text field", "Place your cursor where you want the text.", the gesture row with the configured binding in a ready-to-read prompt key cap ("Hold <binding> and speak. Release to insert."), and the secondary "Change shortcut" button that opens the dictation shortcut in Shortcuts. The action bar reads "No dictations yet" beside Ask Command-J and Actions Command-K. A missing dictation shortcut or a missing microphone permission shows its own actionable state.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/dictations-view.swift` | Handler | line 97: DictationsView declares the search row with its chips, the feed, the day headings, the empty state and the bar content |
| `native/sources/native-app/dictation-feed-row.swift` | Handler | line 46: DictationFeedRowView draws one dictation in full with Play, Copy and the chosen entry actions |
| `native/sources/native-app/dictation-audio-store.swift` | Shared | line 11: DictationAudioStore keeps, finds, deletes and cleans up the sound of dictations |
| `native/sources/native-app/dictation-audio-player.swift` | Shared | line 20: DictationAudioPlayer plays one kept sound at a time off the main actor |
| `native/sources/native-app/activity-list-layout.swift` | Shared | line 75: ActivityListLogic builds the row of a dictation, groups entries by day, counts a day in words and routes Improve |
| `native/sources/native-app/activity-list-layout.swift` | Shared | line 447: ActivityActionLogic lists copy, paste, play, improve, note, details, trace copy and delete |
| `native/sources/native-app/activity-list-components.swift` | Shared | line 17: ActivityListModel runs the keys, the actions and the delete confirmation |
| `native/sources/native-app/dictation-row-view.swift` | Handler | line 37: DictationDetailView shows the whole text, the trace and Play under a row |
| `native/sources/native-app/streaming-dictation-controller.swift` | Handler | A completed streaming take stages its recording for keeping instead of deleting it |
| `native/sources/native-app/controller.swift` | Handler | `loadMoreDictations`, `searchDictations`, `dictationDayFigures`, `filterDictations`, `deleteDictation`, `makeNote`, `improveDictation` and the sound keeping page, search, count, filter, remove and turn entries into notes |
| `native/sources/native-app/app-state.swift` | Shared | `dictationRows`, `hasMoreDictations` and `dictationTargetApplications` hold the list state |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | `deleteDictation` removes a stored row, its trace and its original text, and `dictationDayFigures` counts each day |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/design-review-experimental-tests.swift` | Automated test | DesignReviewExperimentalTests covers the empty Dictations gesture copy, configured binding, shortcut route and missing states |
| `native/tests/transcriber-tests/activity-list-layout-tests.swift` | Automated test | Checks the feed row rules, its forms, its actions, Improve routing, the keys and the notice order |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Checks day figures, the replaced text with its original, undo and the migration that adds the column |
| `native/tests/transcriber-tests/dictation-audio-store-tests.swift` | Automated test | Checks keeping, age, delete, clear, private mode and the size a minute takes |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Checks the dictation filters and the published history rows |

---

## 4. SOURCE METADATA

- Group: Dictation
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `dictation/dictations-history.md`
- Origin: fork-changed (raycast-layout-timeline-dictations)

Related references:
- [failed-dictations.md](failed-dictations.md) - Recovers recordings that failed to finish
- [voice-notes.md](voice-notes.md) - Records a note into this list
- [../meetings-library/meetings-activity.md](../meetings-library/meetings-activity.md) - The Meetings activity feed, built from the same rows
