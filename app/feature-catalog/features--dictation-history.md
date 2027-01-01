---
title: "Skilled Transcriber app: DICTATION"
description: "Feature catalog for the DICTATION category of the app skill."
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "dictations history"
  - "dictation history"
  - "dictation filters"
  - "delete a dictation"
  - "keep dictation sound"
  - "improve a dictation"
  - "into a note"
  - "failed dictation recovery"
  - "retry a failed dictation"
  - "discard a failed recording"
  - "recordings to recover"
  - "hosted dictation fallback"
  - "openai dictation failure"
  - "hosted dictation failure"
  - "fallback model"
  - "voice notes"
  - "record voice note"
  - "stop voice note"
  - "voice note transcript"
---

# Skilled Transcriber app: DICTATION

## Dictations history

The Dictations page lists every dictation in full as a feed grouped by day, with day counts, Play for kept sound, Improve and Into a note on the chosen entry, plus search, app, date and source filters.

The Dictations page lists every dictation in full as a feed grouped by day. Each entry shows its time, its app, its whole text, its word count, a Play button with the length of its kept sound and a Copy button. The newest entry is chosen when the page opens. The chosen entry also offers Improve writing and Into a note under its text. A narrow page puts these buttons on a second line. A person opens the page to read an earlier dictation again, copy it, hear it, improve its words or make a note from it.

### How It Works

#### Search and day figures

The action bar heads the page with the title "Dictations". A bare 48 point search bar with the placeholder "Search dictations…" stands under it, with an "All apps" scope chip when the stored rows name target apps and a "Date range" chip showing the selected range beside it. The source picker stands beside the chips when it applies, and "Record voice note" stands there too for voice note users. Typing searches every stored dictation under the page's filters through `searchDictations`, 150 milliseconds after the last key. The bar is the shared `TranscriberSearchBar`, with only the caret on focus. While a search is typed, matches are highlighted in the text and the bar shows the total after the field, such as "15 matches in 13 dictations". Each day heading counts the dictations and words of that day under the filters and the search, computed in the store over every dictation of the day and not only the loaded ones. A press on those figures opens the word section of Insights. Recordings to recover show above the feed.

#### Feed entries and keyboard actions

The screen reads `dictationRows` and groups them by the day of each `timestamp` under "Today", "Yesterday" or a weekday with its date. Each entry stands in one grid: the time in a tabular column, the app name with its tags under it, the whole text wrapping up to the reading width, the word count, Play with the length and Copy. The columns stand at one x on every entry and a rule parts two entries. In a narrow window the words hide first, then the app moves above the text, then Play and Copy move under it.

The newest entry is chosen when the page opens. Up and down move the choice and scroll it into view. A click chooses. Return and Command C copy the chosen entry, and the action bar names Copy text with Command C. Command C copies selected words when text is selected. Command-Return pastes the chosen text into the app that was in front before Skilled Transcriber. Each row also has its own Copy button, and a toast says what was copied. The whole text stands in the feed, so Command Y only opens more for entries with a computer use trace, and those entries keep their "Copy CUA trace" action. Control-X opens the alert titled "Delete dictation" with the message "Are you sure you want to delete this dictation? This cannot be undone." and a "Delete" button that calls `deleteDictation`. The dictation row and its computer use trace clear in one transaction, and the kept sound is removed only after that commit. When the database refuses, the alert "Couldn't Delete Dictation" says why, the row, trace and sound stay, and no success toast appears. Command-K lists the row actions and then "Record voice note", "Ask about dictations" (Command-J), "Date range", "Open insights" and "Setup", which holds "App formatting…" and the sync command one level down. A right click on an entry offers the same actions. Escape closes the composer first, then clears the search, and a second Escape gives the keyboard back to the list.

#### Improve and Into a note

Improve stands under the chosen entry and in its actions. A press asks a model and shows the proposed text in the suggestion card of the notes editor under the entry, with Accept, Discard and Retry. Nothing is sent before the press. Improve uses a model on this Mac by default. It uses the hosted text model the person set only after the page names that provider and the person says yes at the first use. A no keeps the model on this Mac. When no model is available, Improve says to download a model on this Mac in Models or to choose a provider in Settings.

Accept replaces the text of the dictation and keeps the spoken text on this Mac. The entry then offers Show original and Undo, also after a restart, and Command Z undoes right after an accept. A second accept keeps the first original. The word count of the entry and of its day stays the number that was spoken. Deleting the dictation or clearing the history removes both texts.

Into a note makes one meeting of state note only with the dictation text as its notes, a title from its first words and its time, then opens it. It goes to Unfiled, and "Into a note in folder…" in the actions offers a folder instead. The dictation stays. Private mode disables the button. A second press from the same dictation makes a second note only after a confirmation.

#### Kept sound

The sound of each dictation spoken on this Mac is kept as one WAV file per dictation in the "Dictation Sound" folder of the app data on this Mac, on the standard path, on the streaming path and from a recovered recording. The folder is readable by the user account only and left out of backups. Keeping it moves the finished recording after delivery and off the main actor, so it delays neither the paste nor the save of the text. A dictation whose sound cannot be kept is saved as before and shows its length without Play. Dictations made before this version show their length without Play.

Play stands in the row, under the chosen entry and in the Command Y detail when the sound is kept. A press plays it and the button reads Stop. One dictation plays at a time. Playing stops when the page is left or a dictation starts. The length reads from the recorder format, about 1.9 MB a minute at 16000 samples a second, one channel and 16 bits.

The setting "Keep dictation sound" in Settings under General, "Sync and storage", offers Off, 1 day, 7 days, 30 days and 90 days and starts at 7 days. It shows the size of the kept sound and has a button that deletes it. A shorter time or Off deletes the files that fall outside it after a confirmation. Files older than the set time are deleted at launch, once a day while the app runs and after a sync. Deleting a dictation deletes its sound after its history row clears. Clearing the history clears its rows and traces first and deletes the whole folder after that. A file without a living dictation is deleted by the same clean up, which also covers a delete made on another device.

In private mode no sound is kept, and a dictation that started in private mode keeps none even if the mode is turned off before it ends. The kept sound is never synced, exported, shared, dragged out or handed to a model, a hook or the command line tool.

#### Action bar and filters

The action bar heads the page, above the search field, with the count and the active filters on the left. A search that leaves every dictation shows no count there, since the search row counts what it found. While the selected entry has text, it names Copy text with Command C as the primary action and the paste destination with Command-Return beside it, naming the app that was in front before this window, or "Paste to front app" when none is known. In place of the count it carries the notice "Format words per app" with a "Set up" button and a close button until app formatting is set up or skipped, then "Sync with iPhone or iPad" with the sync flow's button until it is closed. Both closes are saved. The date menu offers "All time", "Last 2 days", "Last week", "Last 2 weeks", "Last month" and "Last 3 months". A range appears only after the oldest row reaches back far enough. A source picker with "All", "This Mac" and "From iPhone" appears when a companion device is known or synced mobile history exists, and the "All apps" chip in the search bar when the stored rows name target apps. When the list reaches the end, `loadMoreDictations` adds the next page while `hasMoreDictations` is true. The empty-state title is "Dictate into any text field" for a first-time page, "No dictations match these filters" for a filter miss, "No dictations match “<term>”" for a search or "No matching dictations" when the term is blank, "Microphone access is off" without microphone permission and "No dictation shortcut" without a shortcut. "No dictations yet" is the first-time action-bar footer.

#### Library page review

The Matches board governs the page. The date filter is a labelled chip beside All apps. Search highlights every occurrence through the shared `TranscriberSearchHighlightLogic`, reads occurrences apart from records such as "15 matches in 13 dictations", and the action bar reads record counts such as "13 of 32 dictations" through one `TranscriberMatchCount` style. The action panel header names the selection by day, time and source such as "Today at 16:42 · Notes", paste commands name the known destination such as "Paste into Mail", setup commands group under Setup, and keyboard movement centers whole entries. A dismissed setup tip stays hidden for the session, Set up stays outlined and setup stays reachable under Setup in Actions.

---

When no dictation exists yet, the page defers counts, filters and formatting tips until a first session and centers the shared empty state: "Dictate into any text field", "Place your cursor where you want the text.", the gesture row with the configured binding in a ready-to-read prompt key cap ("Hold <binding> and speak. Release to insert."), and the secondary "Change shortcut" button that opens the dictation shortcut in Shortcuts. The action bar reads "No dictations yet" beside Ask Command-J and Actions Command-K. A missing dictation shortcut or a missing microphone permission shows its own actionable state.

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

### Related

- Origin: fork-changed (raycast-layout-timeline-dictations)
- [Failed dictation recovery](#failed-dictation-recovery) - Recovers recordings that failed to finish
- [Voice notes](#voice-notes) - Records a note into this list
- [Meetings activity feed](features--meetings-library-today.md#meetings-activity-feed) - The Meetings activity feed, built from the same rows

## Failed dictation recovery

Failed recordings stay on this Mac and the user can retry them locally, discard them or open the audio in Finder.

The list sits above the history list on the "Dictations" screen while a failed recording exists. When the app saves a failed take, it shows an alert titled "Dictation failed. Your recording is saved." with "Later", "Retry locally" and "Show Recording".

### How It Works

#### Capture and listing

A take is saved when its transcription fails and when the microphone fails after it recorded something, for example because it was unplugged. `DictationAudioSessionManager` then stops the recorder and hands over the file with `interrupted`, and `keepInterruptedTake` saves it. Takes for Computer Use are kept the same way. A live dictation with Nemotron has its own recorder: when its microphone or its model fails while the person speaks, or when the model is not ready or fails after Finish, `StreamingDictationController` hands over the file with `onInterruptedTake`, with the text written until then as the available transcript. The alert stays away when a formatting rule held that text back, because the text is pasted at that moment. A take in private mode is never saved.

The section is titled "Recordings to recover". It explains that failed recordings stay on this Mac until recovered or discarded. It also says retry uses the selected local model and saves text to history. Each row shows the start date. Opening a row shows the failure message, the optional "Available transcript (may be incomplete)", an audio player and "Show recording in Finder".

#### Retry and discard

"Retry locally" calls `retryFailedDictation`. The button is disabled while another recovery runs, while dictation is not idle, while an audio import or a model file change runs and while a meeting records or starts. Retry needs a downloaded local model. Without one the app shows "Choose a local transcription model" and points to the "Models" screen. While the retry runs the row shows a progress indicator and "Cancel". `cancelDictationRecovery` stops the task but keeps the recording.

"Discard" opens "Discard this failed recording?" and the button "Discard recording" runs `discardFailedDictation`, which removes the recovery folder and refreshes the list. After a successful retry the app saves the text with `insertRecoveredDictation`, removes the folder and shows "Your dictation was recovered." with "Done" and "Copy transcript". If the retry fails the alert "Recovery needs attention" says whether the text reached history. When the cleanup of the recovered text stopped early, both alerts add "Cleanup stopped early. Your original words were used." The notice stays away when history kept the text of an earlier attempt.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/failed-dictations-view.swift` | Handler | line 8: FailedDictationsView lists each recovery with retry, discard and audio controls |
| `native/sources/native-app/controller.swift` | Handler | `retryFailedDictation`, `discardFailedDictation` and `cancelDictationRecovery` run the recovery actions |
| `native/sources/native-app/dictation-recovery-store.swift` | Shared | `DictationRecoveryStore` saves, lists and removes recovery folders, `DictationRecoveryRetry` runs a retry and `RecoveredDictation` words the result |
| `native/sources/native-app/app-state.swift` | Shared | `failedDictations` and `recoveringDictationID` hold the visible recovery state |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | `insertRecoveredDictation` writes recovered text into history |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictation-recovery-tests.swift` | Automated test | Covers saving, listing, partial transcripts, the failure policy and the notice after a cut cleanup |
| `native/tests/transcriber-tests/dictation-streaming-recovery-integration-tests.swift` | Automated test | Checks that an incomplete stream creates a recovery and that a retry saves text and removes it |

### Related

- Origin: upstream
- [Dictations history](#dictations-history) - Lists the saved dictations
- [Hosted dictation fallback](#hosted-dictation-fallback) - Transcribes a failed hosted take on a local model

## Hosted dictation fallback

When a hosted dictation provider fails, the app transcribes the saved recording with a local fallback model instead of losing the dictation.

A user meets it after choosing OpenAI or Mistral as the hosted dictation provider and a request fails or times out. The same policy also decides whether a failed hosted take is kept for recovery.

### How It Works

#### Provider and capture

In the "Settings" screen the "Provider" row chooses `DictationProvider`: "Local", "OpenAI" or "Mistral". When the choice is hosted, the model row becomes "Fallback model" and lists the compatible models where `supportsHostedDictationFallback` is true. When no compatible model is installed the row shows "No compatible model installed". The shared setting is titled "Hosted dictation fallback model".

Before capture, `beginHostedDictationIfNeeded` builds an `OpenAIHostedDictationSession` or a `MistralHostedDictationSession`, which both accept live audio. Missing credentials stop the start through `HostedDictationActivationPolicy` and its `blockingMessage` result.

#### Fallback

On stop `finishStandardDictationStop` calls `finish` on the hosted session. When the hosted call throws and `HostedDictationFallbackPolicy` allows it through `shouldFallback`, the app transcribes the WAV with `transcribeDictation` on the local model that `resolveHostedDictationFallback` picked before the hosted call. When no installed model qualifies, the hosted error stands. The policy refuses fallback for a cancelled task, a session that is no longer current and a cancellation error. The transcript then follows the normal history and output path with the fallback model recorded. If the local transcription also fails, the app keeps the recording for recovery when privacy mode allows it and `DictationRecoveryPolicy` approves through `shouldPreserve`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/hosted-dictation-session.swift` | Shared | line 47: HostedDictationFallbackPolicy decides which hosted failures allow a local fallback |
| `native/sources/native-app/controller.swift` | Handler | `beginHostedDictationIfNeeded` starts the hosted session and `finishStandardDictationStop` runs the local fallback |
| `native/sources/native-app/models.swift` | Shared | `supportsHostedDictationFallback` and `resolveHostedDictationFallback` choose the local model |
| `native/sources/native-app/dictation-provider.swift` | Shared | `DictationProvider` names the provider choices and `isHosted` |
| `native/sources/native-app/settings-view.swift` | Handler | The "Fallback model" row shows the fallback control for a hosted provider |
| `native/sources/native-app/settings-definitions.swift` | Shared | Defines the "Hosted dictation fallback model" control and its unavailable message |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/hosted-dictation-policy-tests.swift` | Automated test | Checks fallback for network errors, cancellation, stale sessions and the activation policy |

### Related

- Origin: upstream
- [Mistral transcription](features--transcription-models-hosted-backends.md#mistral-transcription) - The Mistral provider
- [Failed dictation recovery](#failed-dictation-recovery) - Keeps a recording when transcription fails
- [Dictations history](#dictations-history) - Lists the saved transcript

## Voice notes

The Record voice note button records a note and saves its transcript in the history instead of pasting it into another app.

The "Record voice note" button records a note and saves its transcript in the history instead of pasting it into another app.

The button appears on the "Dictations" screen when the onboarding choice includes voice notes.

### How It Works

The button sits at the right end of the search bar of the Dictations screen, and the action panel offers "Record voice note" too. It reads "Record voice note" and changes to "Stop voice note" while `isVoiceNoteRecording` is true. It is disabled while a transcription runs. A click calls `toggleVoiceNoteRecording`.

`toggleVoiceNoteRecording` stops an active recording or starts `handleToggleStart` with the voice note output when dictation is idle. The app captures the microphone like ordinary dictation but does not type or paste into the frontmost app. On stop the app trims the transcript and `finishStandardDictationBookkeeping` inserts it into the history.

Hands-free dictation also records a voice note when the onboarding use case includes voice notes and not dictation, through `defaultDictationOutputMode`. In "Privacy mode" the app does not save the text. It shows "Temporary voice note" with "Done" and "Copy transcript" instead. An empty history shows the shared empty state for every use case: "Dictate into any text field", "Place your cursor where you want the text.", the gesture row with the configured binding and the "Change shortcut" button.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/dictations-view.swift` | Handler | line 649: voiceNoteButton switches between "Record voice note" and "Stop voice note" |
| `native/sources/native-app/controller.swift` | Handler | `toggleVoiceNoteRecording` starts or stops the note and `finishStandardDictationBookkeeping` saves the text |
| `native/sources/native-app/app-state.swift` | Shared | `isVoiceNoteRecording` drives the button label and state |
| `native/sources/native-app/models.swift` | Shared | `includesVoiceNotes` and `resolvedOnboardingUseCase` decide when the button and the empty prompt appear |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictation-app-formatting-tests.swift` | Automated test | Checks that a streaming voice note saves to history or shows a temporary preview in Privacy mode without pasting |

### Related

- Origin: upstream
- [Dictations history](#dictations-history) - Lists the saved dictations
- [Insert dictated text](features--dictation-hotkeys.md#insert-dictated-text) - Inserts dictated text into the frontmost app
