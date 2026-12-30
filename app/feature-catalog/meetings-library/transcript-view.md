---
title: "Meeting transcript view"
description: "The meeting transcript view shows a meeting's transcript as speaker gutter turns with a find bar and following playback, a visible transcript action bar with page actions such as Add to notes, and allows transcript edits."
trigger_phrases:
  - "meeting transcript view"
  - "meeting transcript"
  - "edit transcript"
  - "speaker gutter turns"
version: 1.0.0.0
---

# Meeting transcript view

## 1. OVERVIEW

The meeting transcript view shows a meeting's transcript as speaker gutter turns with a find bar and following playback, a visible transcript action bar with page actions such as Add to notes, and allows transcript edits.

The user switches to it with the "Transcript" tab over the document in the meeting detail view. A meeting still being processed has no tabs. It shows how far the transcript and the summary are, with the notes under it, and the tabs come when both documents exist.

---

## 2. HOW IT WORKS

`MeetingDocumentMode` has `.notes` and `.transcript`. The "Notes" and "Transcript" tabs over the document set `documentMode`. The view starts a meeting in the mode returned by `defaultDocumentMode` unless a chat citation opens a specific mode.

Clicking a speaker's avatar or name on a transcript row opens the `TranscriptSpeakerPicker` people picker through `TranscriberMenuTrigger` on the shared action panel, with search over everyone in People and a **New person…** row. A new name that someone already has chooses that person. A pick names every line of the speaker through `MeetingSpeakerNamesModel.assign`, so the label locks and its voice teaches. **Just this line** moves the one stored line to a fresh numbered label with `TranscriptSpeakerPicker.relabel` and names that label. You and Others take per-line picks only and the picker says why, and a toast offers Undo. `TranscriptSpeakerPickWriter` answers whether the store took each step, so a name that was not saved says so and a split line gets its speaker back.

`TranscriptChatMessage` splits the transcript into lines. A "[timestamp]" prefix becomes the timestamp and a known speaker label before a colon becomes the speaker. `TranscriptTurns.turns` then reads those lines as spoken turns for display. The app's own writers stamp only generic labels ("You", "Others", "Speaker 2") and apply names at display time, but a transcript from an import, a hand edit or a model that wrote names into its text can carry a person's name as the label, or several "Name: text" turns run together in one line, which the line parser alone read as one unnamed block. On a timestamped line a name of up to four capitalized words (name particles such as "van" allowed between them) before ": " becomes the speaker; on an untimestamped line only a name that speaks elsewhere does. Inside a line, a name that opens a sentence starts a new turn when it is a known speaker, opens turns more than once in the transcript, or shares its line with a second such opening, so a lone "Note: …" in speech stays text. The stored text is never rewritten, no word is dropped or moved, and a split turn keeps its line's time and the ordinal of the line it came from, which is how a citation into the stored text finds its turn. The split runs once per transcript change, so a transcript of over a thousand turns stays smooth in the lazy stack.

`TranscriberTranscriptTurn` draws each saved turn on one 32 point line with the same columns on every row: a play column holding an outline play glyph, a plain quiet time, a speaker column holding a 20 point face and the speaker's first name in 12 point medium, and the 13 point message at a 20 point line height, with no hairline between rows. The column starts at 84 points. It grows to at most 128 points for the longest shown name. Every row shares the grown column. The words then start on one line in every row. The order of a row is play, time, face, name and words, and longer words wrap under the words column. The playing row is the filled plate of a chosen row and shows pause in the play column. Narrow pages use a compact gutter and the narrowest pages stack the speaker above the message. `MeetingSpeakerChip.title` reads the applied name, the label itself when unassigned ("Speaker 1") or "Unknown speaker" for a line with no speaker, and `TranscriptFind.rowName` shortens it to the first name unless two speakers in the meeting share that first name. VoiceOver always reads the full name. Above the turns the pane lists the suggested names waiting for review and the people a re-transcription could not match. An empty transcript shows "No transcript available". The transcript tab has no right column at any width. The people with their talk time, the chapters when there are any, the meetings with the same people, the meetings in the folder and the folder itself stand in the Related menu at the trailing end of the tab line.

The transcript tab uses the shared `TranscriberPageActions` row with Add to notes and Export, and the 38 point `TranscriberActionBar` in the page header with Transcript, Copy transcript, Ask and Actions. Copy and Ask live once in that header bar, so the tab row never repeats them. Add to notes adds the playing line, or the current match of the find bar, to the end of the open notes as a quote block with its seek link. Every row offers the same for its own line. The edit action reads "Edit transcript" in transcript mode, in the Command-K panel with Option-Command-E. It opens a `TextEditor` bound to the edited transcript. With a search standing, the editor opens on the found word, and after Done the search and the speaker choice stand as before. `saveTranscriptEdit` saves it a second after the last key and at Done, and only while the store still holds the text the edit knows. When a split, a new transcription or a sync changed the transcript, an editor without an unsaved correction takes the new text. With one the edit ends, and a notice offers to copy it. A session that was recorded meanwhile stays behind the correction. When the edit changes a transcript that had structured notes, the view asks "Re-summarize Notes?" and "Not Now" keeps the existing notes.

An open edit is a `TranscriptEdit`. It knows the stored text it began from, and the store takes the edit only while that text is still there. When the meeting records or processes again the page closes the editor and stores the edit first. `resumeFinishedMeeting` starts nothing while an edit waits for the store or a split runs. An edit the store refuses is kept and tried again. One that newer text overtook, or that is still refused when the app ends, is offered in an alert with **Copy my text** and waits in `meeting-unsaved-edits.json` beside the library until it is answered.

A find bar sits above the transcript, 12 points under the tab line, and the rows start 12 points under it. `TranscriptFind.commandFTarget` sends Command F to it while the open meeting has a transcript to search, which `TranscriptFind.offersFind` decides. With no meeting open, with a meeting still recording or being processed or one that holds no transcript, or with Shift held, Command F opens the window-wide search instead, so the shortcut always lands in a search field. The bar holds a `TranscriberSearchField` in search chrome with the placeholder "Find in transcript" and a speaker button. The field takes the room the row leaves beside them. Following playback shows no words in the bar while it follows, and "Resume following" stands at the end of the bar only after the reader scrolls away from the playing line. Turning following on or off stands in the Actions panel. While a search stands in the field the bar also holds a counter in the shared `TranscriberMatchCount.findPosition` wording that reads "2 of 4" while there are matches and "No matches" when there are none, with 28 point previous and next buttons beside it. The speaker button stands on "All speakers" and opens through the shared menu panel. A chosen speaker stands in the button with its name and a remove mark that restores every speaker. Return steps to the next match, Shift-Return to the previous one, Escape clears the field, and a speaker choice also narrows the turns the transcript shows and recounts. A chosen speaker with no match for the search shows "No matches" in place of the rows. In the narrow page the find controls wrap onto a second row without clipping. Matching words draw through the one `TranscriberSearchHighlight` component and `TranscriberSearchHighlightLogic` rules, and the current match keeps its own selection outline. A meeting hit of the global search that lands in the transcript fills this bar with the matched words.

The play glyph and the time beside it play the saved recording. A press moves the player to that moment and starts the sound when it was stopped. A press on the playing row pauses. `TranscriberTranscriptTurn` draws the playing row on the raised surface fill with primary text, which a reader follows by ear and eye at once. `TranscriptFollowingState` suspends following on a manual scroll, offers "Resume following", resumes on activation and jumps without animation under Reduce Motion. A line whose time falls past the end of the recording keeps a plain time, because a click could only jump to that end. A decision, chapter or note time calls the page seek, which switches to Transcript, scrolls the source turn into view and seeks the player.

The player stands at the foot of the transcript while its rows scroll, behind one hairline. `MeetingTranscriptPlayerView` holds the transport with its back and forward buttons beside play, the current time right of them, the waveform or the lane hint starting on the words column of the rows, the length, the speed menu, the "Skip silence" choice and the "Show lanes" choice on one line, wrapping only when the page is too narrow for them. Open lanes stand under the controls, one lane per speaker with a face, a name, the stored talk time and a bar per turn on one clock starting on the same column as the waveform. The bars are turns because a turn runs from one line start to the next. The last bar of a meeting ends where the stored talk time says the speaker must stop, and never runs to the end of the recording on talk time alone. A press on the bars seeks there. A press on a lane name chooses that speaker for the rows and the sound, and the player then says "Playing only" the name. With more than five speakers the lanes scroll inside the player. They also scroll where the pane would otherwise keep fewer than three transcript rows, at least one lane standing. Where not even that fits, the page scrolls as a whole. Below the player width where the labels no longer fit, a lane shows its face alone. A meeting with no saved recording shows rows and find without a player. A stored recording whose file is gone shows "Recording unavailable" in the player and keeps the rows.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 22: MeetingDocumentMode declares the notes and transcript modes |
| `native/sources/native-app/meeting-edits.swift` | Handler | The open edit, its three outcomes, the file of unsaved edits and the alert that offers them |
| `native/sources/native-app/transcript-speaker-picker.swift` | Handler | line 63: TranscriptSpeakerPicker builds the row speaker people picker and the one-line split |
| `native/sources/native-app/transcript-turns.swift` | Shared | `TranscriptTurns` reads written names as speakers and splits a line of several turns, for display only |
| `native/sources/native-app/meeting-transcript-view.swift` | Handler | line 320: MeetingTranscriptView draws the speaker gutter, find bar and following playback |
| `native/sources/native-app/design-system/molecules/transcript-turn.swift` | Shared | line 17: TranscriberTranscriptTurn draws one saved gutter turn or live turn with its time link and highlight slot |
| `native/sources/native-app/design-system/molecules/search-highlight.swift` | Shared | line 239: TranscriberSearchHighlight and TranscriberSearchHighlightLogic draw every transcript find match |
| `native/sources/native-app/design-system/atoms/time-link.swift` | Shared | line 40: TranscriberTimeLink draws the notes time pill and seeks in place, while a saved transcript row carries its plain time |
| `native/sources/native-app/meeting-speaker-assignment-view.swift` | Handler | line 793: MeetingSpeakerChip.title supplies the display name for the speaker column |
| `native/sources/native-app/meeting-page-models.swift` | Handler | line 270: MeetingDocumentTabsPolicy gives the tabs to a finished meeting only |
| `native/sources/native-app/controller.swift` | Handler | `saveTranscriptEdit` stores transcript edits |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | `updateRawTranscript` writes the raw transcript column while it still holds the text the edit knows |
| `native/sources/native-app/meeting-playback-model.swift` | Shared | `MeetingPlaybackModel` is the one player the header and the transcript lines share, so a line's time moves the header player |
| `native/sources/native-app/meeting-transcript-player-view.swift` | Handler | `MeetingTranscriptPlayerView` draws the foot player with waveform, lanes, speed and the two choices |
| `native/sources/native-app/meeting-speaker-lanes.swift` | Shared | `MeetingSpeakerLanes` builds the lane spans and the spans playback passes over, and `MeetingSpeakerLanesView` draws the lanes |
| `native/sources/native-app/meeting-playback-preferences.swift` | Shared | `MeetingPlaybackPreferences` remembers the speed, the lanes choice and the silence choice |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/transcript-chat-message-tests.swift` | Automated test | Checks timestamp, speaker and plain line parsing |
| `native/tests/transcriber-tests/meeting-edit-guard-tests.swift` | Automated test | Checks that an open edit never writes over a resumed part, that a refused edit is kept, and that an offer comes back at the next start |
| `native/tests/transcriber-tests/meeting-exporter-tests.swift` | Automated test | Checks the default document mode for meetings without structured notes |
| `native/tests/transcriber-tests/transcript-speaker-row-tests.swift` | Automated test | Checks when a line opens a speaker turn and when it continues the one before |
| `native/tests/transcriber-tests/transcript-turns-tests.swift` | Automated test | Checks the turn split (no prefix, several prefixes, a colon in speech, names with spaces, word order, citations, a long transcript), the processing tabs and waiting state and the speaker-column display name |
| `native/tests/transcriber-tests/transcript-find-tests.swift` | Automated test | Checks the match ids, the speaker filter, the counter, the stepping, the Command F target and when an open meeting offers find |
| `native/tests/transcriber-tests/transcript-play-from-line-tests.swift` | Automated test | Checks the offset a line gives the player and the line the clock marks as speaking |
| `native/tests/transcriber-tests/meeting-page-tests.swift` | Automated test | Checks the speaker gutter, find bar, shared highlight, time seek and following playback |
| `native/tests/transcriber-tests/meeting-speaker-lanes-tests.swift` | Automated test | Checks the lane spans, the spans playback passes over, the silence floor on a made file and the remembered choices |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/transcript-view.md`
- Origin: fork-changed (speaker-identification)

Related references:
- [meeting-detail.md](meeting-detail.md) - Shows notes, transcript and media for one meeting
- [meeting-notes.md](meeting-notes.md) - Edits the notes stored with a meeting
- [name-a-speaker.md](name-a-speaker.md) - Names a numbered speaker from the transcript menu
