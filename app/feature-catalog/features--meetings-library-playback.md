---
title: "Skilled Transcriber app: Meetings library, playback"
description: "Feature catalog for the meetings library category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meeting transcript view"
  - "meeting transcript"
  - "edit transcript"
  - "speaker gutter turns"
  - "recording player"
  - "play a meeting recording"
  - "recording waveform"
  - "seek in a recording"
  - "meeting video playback"
  - "play a screen recording"
  - "meeting media"
  - "record screen for a meeting"
---

# Skilled Transcriber app: Meetings library, playback

[All features](feature-catalog.md) · [Meeting transcript view](#meeting-transcript-view) · [Recording player](#recording-player) · [Meeting video playback](#meeting-video-playback)

---

## Meeting transcript view

Read a meeting's transcript turn by turn while the view follows the audio. Open it with the "Transcript" tab over the document in the meeting detail view. Search the text, name speakers and edit the transcript here.

### How it works

#### Tabs and modes

- `MeetingDocumentMode` has `.notes` and `.transcript`. The "Notes" and "Transcript" tabs over the document set `documentMode`.
- The view starts a meeting in the mode returned by `defaultDocumentMode` unless a chat citation opens a specific mode.

#### Speaker picks

- Clicking a speaker's avatar or name on a transcript row opens the `TranscriptSpeakerPicker` people picker through `TranscriberMenuTrigger` on the shared action panel. It searches everyone in People and offers a **New person…** row.
- A new name that someone already has chooses that person.
- A pick names every line of the speaker through `MeetingSpeakerNamesModel.assign`, so the label locks and its voice teaches.
- **Just this line** moves the one stored line to a fresh numbered label with `TranscriptSpeakerPicker.relabel` and names that label.
- `TranscriptSpeakerPickWriter` answers whether the store took each step. A name that was not saved says so. A split line gets its speaker back.

#### How lines become turns

- `TranscriptChatMessage` splits the transcript into lines. A "[timestamp]" prefix becomes the timestamp, and a known speaker label before a colon becomes the speaker. `TranscriptTurns.turns` reads those lines as spoken turns for display.
- The app's own writers stamp only generic labels ("You", "Others", "Speaker 2") and apply names at display time.
- A transcript from an import, a hand edit or a model that wrote names into its text can carry a person's name as the label. Several "Name: text" turns can also run together in one line, which the line parser alone read as one unnamed block.
- On a timestamped line, a name of up to four capitalized words (name particles such as "van" allowed between them) before ": " becomes the speaker. On an untimestamped line, only a name that speaks elsewhere does.
- Inside a line, a name that opens a sentence starts a new turn when it is a known speaker, opens turns more than once in the transcript, or shares its line with a second such opening. A lone "Note: …" in speech stays text.
- The stored text is never rewritten. No word is dropped or moved. A split turn keeps its line's time and the ordinal of the line it came from, which is how a citation into the stored text finds its turn.
- The split runs once per transcript change, so a transcript of over a thousand turns stays smooth in the lazy stack.

#### Row layout

- `TranscriberTranscriptTurn` draws each saved turn on one 32 point line with the same columns on every row and no hairline between rows.
- The columns are a play column with an outline play glyph, a plain quiet time, a speaker column with a 20 point face and the speaker's first name in 12 point medium, and the 13 point message at a 20 point line height.
- The speaker column starts at 84 points and grows to at most 128 points for the longest shown name. Every row shares the grown column, so the words start on one line in every row.
- The order of a row is play, time, face, name and words. Longer words wrap under the words column.
- The playing row is the filled plate of a chosen row and shows pause in the play column.
- Narrow pages use a compact gutter. The narrowest pages stack the speaker above the message.
- `MeetingSpeakerChip.title` reads the applied name, the label itself when unassigned ("Speaker 1") or "Unknown speaker" for a line with no speaker. `TranscriptFind.rowName` shortens it to the first name unless two speakers in the meeting share that first name. VoiceOver always reads the full name.
- Above the turns the pane lists the suggested names waiting for review and the people a re-transcription could not match.
- The people with their talk time, the chapters when there are any, the meetings with the same people, the meetings in the folder and the folder itself stand in the Related menu at the trailing end of the tab line.

#### Page actions and transcript edits

- The transcript tab uses the shared `TranscriberPageActions` row with Add to notes and Export. It also uses the 38 point `TranscriberActionBar` in the page header with Transcript, Copy transcript, Ask and Actions.
- Copy and Ask live once in that header bar, so the tab row never repeats them.
- Add to notes adds the playing line, or the current match of the find bar, to the end of the open notes as a quote block with its seek link. Every row offers the same for its own line.
- The edit action reads "Edit transcript" in transcript mode, in the Command-K panel with Option-Command-E. It opens a `TextEditor` bound to the edited transcript.
- With a search standing, the editor opens on the found word. After Done the search and the speaker choice stand as before.
- `saveTranscriptEdit` saves it a second after the last key and at Done. It saves only while the store still holds the text the edit knows.
- When a split, a new transcription or a sync changed the transcript, an editor without an unsaved correction takes the new text. With one, the edit ends and a notice offers to copy it.
- A session that was recorded meanwhile stays behind the correction.
- When the edit changes a transcript that had structured notes, the view asks "Re-summarize Notes?" and "Not Now" keeps the existing notes.

#### The open edit

- An open edit is a `TranscriptEdit`. It knows the stored text it began from, and the store takes the edit only while that text is still there.
- When the meeting records or processes again, the page closes the editor and stores the edit first.
- `resumeFinishedMeeting` starts nothing while an edit waits for the store or a split runs.
- An edit the store refuses is kept and tried again.
- One that newer text overtook, or that is still refused when the app ends, is offered in an alert with **Copy my text**. It waits in `meeting-unsaved-edits.json` beside the library until it is answered.

#### The find bar

- A find bar sits above the transcript, 12 points under the tab line, and the rows start 12 points under it.
- `TranscriptFind.commandFTarget` sends Command F to it while the open meeting has a transcript to search, which `TranscriptFind.offersFind` decides.
- With no meeting open, with a meeting still recording or being processed or one that holds no transcript, or with Shift held, Command F opens the window-wide search instead. The shortcut always lands in a search field.
- The bar holds a `TranscriberSearchField` in search chrome with the placeholder "Find in transcript" and a speaker button. The field takes the room the row leaves beside them.
- Following playback shows no words in the bar while it follows. "Resume following" stands at the end of the bar only after the reader scrolls away from the playing line. Turning following on or off stands in the Actions panel.
- While a search stands in the field, the bar also holds a counter in the shared `TranscriberMatchCount.findPosition` wording. It reads "2 of 4" while there are matches and "No matches" when there are none, with 28 point previous and next buttons beside it.
- The speaker button stands on "All speakers" and opens through the shared menu panel. A chosen speaker stands in the button with its name and a remove mark that restores every speaker.
- Return steps to the next match, Shift-Return to the previous one. Escape clears the field. A speaker choice also narrows the turns the transcript shows and recounts.
- A chosen speaker with no match for the search shows "No matches" in place of the rows.
- In the narrow page the find controls wrap onto a second row without clipping.
- Matching words draw through the one `TranscriberSearchHighlight` component and `TranscriberSearchHighlightLogic` rules. The current match keeps its own selection outline.
- A meeting hit of the global search that lands in the transcript fills this bar with the matched words.

#### Playing from a line

- The play glyph and the time beside it play the saved recording. A press moves the player to that moment and starts the sound when it was stopped. A press on the playing row pauses.
- `TranscriberTranscriptTurn` draws the playing row on the raised surface fill with primary text, which a reader follows by ear and eye at once.
- `TranscriptFollowingState` suspends following on a manual scroll, offers "Resume following", resumes on activation and jumps without animation under Reduce Motion.
- A decision, chapter or note time calls the page seek, which switches to Transcript, scrolls the source turn into view and seeks the player.

#### The player at the foot

- The player stands at the foot of the transcript while its rows scroll, behind one hairline.
- `MeetingTranscriptPlayerView` holds the transport with its back and forward buttons beside play, the current time right of them, the waveform or the lane hint starting on the words column of the rows, the length, the speed menu, the "Skip silence" choice and the "Show lanes" choice on one line. It wraps only when the page is too narrow for them.
- Open lanes stand under the controls, one lane per speaker with a face, a name, the stored talk time and a bar per turn on one clock starting on the same column as the waveform.
- The bars are turns because a turn runs from one line start to the next.
- The last bar of a meeting ends where the stored talk time says the speaker must stop. It never runs to the end of the recording on talk time alone.
- A press on the bars seeks there. A press on a lane name chooses that speaker for the rows and the sound. The player then says "Playing only" the name.
- With more than five speakers the lanes scroll inside the player. They also scroll where the pane would otherwise keep fewer than three transcript rows, at least one lane standing. Where not even that fits, the page scrolls as a whole.
- Below the player width where the labels no longer fit, a lane shows its face alone.

### Limits

- A meeting still being processed has no tabs. It shows how far the transcript and the summary are, with the notes under it. The tabs come when both documents exist.
- You and Others take per-line picks only. The picker says why. A toast offers Undo.
- An empty transcript shows "No transcript available".
- The transcript tab has no right column at any width.
- A line whose time falls past the end of the recording keeps a plain time, because a click could only jump to that end.
- A meeting with no saved recording shows rows and find without a player.
- A stored recording whose file is gone shows "Recording unavailable" in the player and keeps the rows.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 22: MeetingDocumentMode declares the notes and transcript modes |
| `native/sources/native-app/meeting-edits.swift` | Code | The open edit, its three outcomes, the file of unsaved edits and the alert that offers them |
| `native/sources/native-app/transcript-speaker-picker.swift` | Code | line 63: TranscriptSpeakerPicker builds the row speaker people picker and the one-line split |
| `native/sources/native-app/transcript-turns.swift` | Code | `TranscriptTurns` reads written names as speakers and splits a line of several turns, for display only |
| `native/sources/native-app/meeting-transcript-view.swift` | Code | line 320: MeetingTranscriptView draws the speaker gutter, find bar and following playback |
| `native/sources/native-app/design-system/molecules/transcript-turn.swift` | Code | line 17: TranscriberTranscriptTurn draws one saved gutter turn or live turn with its time link and highlight slot |
| `native/sources/native-app/design-system/molecules/search-highlight.swift` | Code | line 239: TranscriberSearchHighlight and TranscriberSearchHighlightLogic draw every transcript find match |
| `native/sources/native-app/design-system/atoms/time-link.swift` | Code | line 40: TranscriberTimeLink draws the notes time pill and seeks in place, while a saved transcript row carries its plain time |
| `native/sources/native-app/meeting-speaker-assignment-view.swift` | Code | line 793: MeetingSpeakerChip.title supplies the display name for the speaker column |
| `native/sources/native-app/meeting-page-models.swift` | Code | line 270: MeetingDocumentTabsPolicy gives the tabs to a finished meeting only |
| `native/sources/native-app/controller.swift` | Code | `saveTranscriptEdit` stores transcript edits |
| `native/sources/transcriber-core/dictation-store.swift` | Code | `updateRawTranscript` writes the raw transcript column while it still holds the text the edit knows |
| `native/sources/native-app/meeting-playback-model.swift` | Code | `MeetingPlaybackModel` is the one player the header and the transcript lines share, so a line's time moves the header player |
| `native/sources/native-app/meeting-transcript-player-view.swift` | Code | `MeetingTranscriptPlayerView` draws the foot player with waveform, lanes, speed and the two choices |
| `native/sources/native-app/meeting-speaker-lanes.swift` | Code | `MeetingSpeakerLanes` builds the lane spans and the spans playback passes over, and `MeetingSpeakerLanesView` draws the lanes |
| `native/sources/native-app/meeting-playback-preferences.swift` | Code | `MeetingPlaybackPreferences` remembers the speed, the lanes choice and the silence choice |
| `native/tests/transcriber-tests/transcript-chat-message-tests.swift` | Test | Checks timestamp, speaker and plain line parsing |
| `native/tests/transcriber-tests/meeting-edit-guard-tests.swift` | Test | Checks that an open edit never writes over a resumed part, that a refused edit is kept, and that an offer comes back at the next start |
| `native/tests/transcriber-tests/meeting-exporter-tests.swift` | Test | Checks the default document mode for meetings without structured notes |
| `native/tests/transcriber-tests/transcript-speaker-row-tests.swift` | Test | Checks when a line opens a speaker turn and when it continues the one before |
| `native/tests/transcriber-tests/transcript-turns-tests.swift` | Test | Checks the turn split (no prefix, several prefixes, a colon in speech, names with spaces, word order, citations, a long transcript), the processing tabs and waiting state and the speaker-column display name |
| `native/tests/transcriber-tests/transcript-find-tests.swift` | Test | Checks the match ids, the speaker filter, the counter, the stepping, the Command F target and when an open meeting offers find |
| `native/tests/transcriber-tests/transcript-play-from-line-tests.swift` | Test | Checks the offset a line gives the player and the line the clock marks as speaking |
| `native/tests/transcriber-tests/meeting-page-tests.swift` | Test | Checks the speaker gutter, find bar, shared highlight, time seek and following playback |
| `native/tests/transcriber-tests/meeting-speaker-lanes-tests.swift` | Test | Checks the lane spans, the spans playback passes over, the silence floor on a made file and the remembered choices |

Origin: fork-changed (speaker-identification)

### Related

- [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) - Shows notes, transcript and media for one meeting
- [Meeting notes editing](features--meetings-library-notes.md#meeting-notes-editing) - Edits the notes stored with a meeting
- [Name a speaker](features--meetings-library-speaker-names.md#name-a-speaker) - Names a numbered speaker from the transcript menu

---

## Recording player

Play the saved audio of a meeting and drag on the waveform to jump to another point. You meet the player in the inset player card above the Notes and Transcript tabs, whether or not the meeting also has a screen clip.

### How it works

#### Where the player stands

- On the finished meeting page the notes keep `MeetingRecordingPlayerView` in the details pane recording block.
- The transcript carries `MeetingTranscriptPlayerView` at its foot, where it stays while the rows scroll.
- The foot player holds the transport with its back and forward buttons, the current time, the waveform, the length, the speed menu, the "Skip silence" choice and the "Show lanes" choice.
- No space key cap stands in the foot player. The play button help still names the key.
- A resumed meeting with more than one saved recording shows a "Recording part" menu over the transcript. Each part names when its audio was saved.
- A live recording uses `TranscriberRecordingBar` for its state row instead.
- The card above the document stands on the other pages as before.
- The finished screen video card starts closed with Show video. On a short page with an audio player the closed line is in the head and Show video opens the card under the player. Starting either playback pauses the other.

#### Keep this meeting's audio

- On a finished meeting's date line beside the folder chip stands "Keep this meeting's audio", or "Keeping this meeting's audio" while the choice holds. The same choice stands in the page actions.

#### The player row

- The player is one raised row in the list style. The back and forward buttons sit around a play button on the `surfaceSelected` step with a `textPrimary` glyph and the strong edge.
- It carries the primary button treatment, the waveform and a readout of the current position in white against the full duration in gray.
- The played part of the waveform and the playhead are Mist and the rest white at 36 percent, 3.32 to 1 on the row, so the player carries no hue. The color ledger in `design-system/styles/mapping.md` keeps Info Blue for agent activity. Coral stays with live recording.
- Hovering the waveform draws a thin line at the pointer, brightens the bars up to it and shows the time there. A click or drag seeks to it.
- The button carries `play.fill` while the audio rests and `pause.fill` while it runs.

#### Playback and seeking

- Playback runs through `AVAudioPlayer`. A timer runs only while playback runs, keeping the readout and the playhead in step with no recurring ticks while paused. Seeking updates the readout at once.
- When the audio reaches its end the next press starts again from the beginning.
- Dragging on the waveform seeks. `RecordingWaveformView` reads the drag position and calls the seek handler with the fraction of the width.
- The peaks come from `RecordingWaveformData`. `RecordingWaveformCache` keeps them in a cache file under the support folder so a later open reuses them.
- A read of an earlier recording that finishes after another recording was chosen is discarded, so the player and its waveform always belong to the chosen file.

#### Buttons, speed and silence

- Beside the play button sit a back button and a forward button that move the recording 15 seconds at a time. A speed menu, drawn as the search bar's scope chip, offers 1×, 1.25×, 1.5× and 2×.
- The menu shows the speed in force as its own label. `MeetingPlaybackModel.rateLabel` drops the decimal of a whole speed. The speed is remembered, so the next meeting plays at the speed last picked.
- "Skip silence" starts off. Turned on, playback passes over quiet runs of two seconds or more and keeps a quarter second at each end.
- `MeetingSilencePlaybackCache` reads those runs once per recording off the main thread with the playback floor. The split floor of ninety seconds stands apart from it.
- With one speaker chosen, playback passes over the turns of every other speaker and the player says "Playing only" the name. Both choices are remembered.

#### One player and the Space key

- `MeetingPlaybackModel` holds the one player of the open recording, so every surface that shows that recording drives the same sound.
- A `space` key cap at the end of the row says that a press on Space plays or pauses while the player is on screen.
- "Play or pause recording" (Option-Command-P) in the Command-K panel does the same.
- Space plays or pauses while the player is on screen and the recording is loaded. The key stays with the text when a text view holds the keyboard focus, so a space typed into a note never moves the audio.

### Limits

- A keep press while the clean up has claimed the recording for removal saves nothing and says the choice could not be saved, so the button never reads kept over removed audio.
- When the clean up in Settings deleted the audio, the line "The audio was deleted on <date> by the clean up in Settings. The transcript and notes are kept." stands where the player stood. Re-transcribe, split and repair then rest in the actions with that reason.
- A voice sample of such a meeting plays nothing. The known voice stays known.
- A file that cannot be read shows "Recording unavailable". The player then draws no time, speed menu or Space key.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-recording-player-view.swift` | Code | line 367: MeetingRecordingPlayerView runs the transport, the waveform and the time readout |
| `native/sources/native-app/design-system/organisms/recording-bar.swift` | Code | line 183: TranscriberRecordingBar draws the live recording state row and controls |
| `native/sources/native-app/meeting-media-view.swift` | Code | Places the player where the saved audio plays in the meeting media area |
| `native/sources/native-app/meeting-recording-player-view.swift` | Code | line 742: MeetingPlayerLayout splits played from unplayed bars, places the pointer and words the times |
| `native/sources/native-app/meeting-recording-player-view.swift` | Code | line 798: RecordingWaveformView draws the bars, the playhead and the hover line with its time |
| `native/sources/native-app/meeting-playback-model.swift` | Code | `MeetingPlaybackModel` keeps the player, the speed and the skip target of the open recording |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Test | Checks that `RecordingWaveformCacheFiles` drops the waveform cache with the saved recording |
| `native/tests/transcriber-tests/meeting-playback-model-tests.swift` | Test | Checks the skip bounds, the speed labels, the rule that Space belongs to a text view, and the played split, pointer clamp and time words of the player row |
| `native/tests/transcriber-tests/meeting-speaker-lanes-tests.swift` | Test | Checks the spans playback passes over, the silence floor on a made file and the remembered speed, lanes and silence choices |

Origin: fork-changed (transcript-and-player-review)

### Related

- [Meeting video playback](#meeting-video-playback) - Places the expandable screen video below the audio player, or as a closed line in the head on a short page.
- [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) - The meeting detail view that hosts the media area

---

## Meeting video playback

Watch the screen recordings captured for a meeting and control a capture while it runs. A finished recording stands under the audio player of the meeting page, or alone when the meeting has no sound. The controls of a running one stand under the recording bar.

### How it works

#### A running capture

- While a screen recording runs for the open meeting, `MeetingScreenRecordingRow` shows "Recording screen" or "Screen paused" with the name of the source, next to "Pause screen" or "Resume screen" and "Stop screen".
- It also says when a recording is prepared or saved.
- "Record screen…" in the Command-K panel starts a capture. A missing screen permission adds a "Review permissions" button.

#### The video card

- `MeetingScreenVideoCard` lists the clips that `MeetingScreenRecordingController` holds for the meeting. It is one row that names the length or the number of parts. It starts closed.
- "Show video" opens the player under it and "Hide video" closes it.
- With more than one clip a "Part" picker lists them as "Part 1 · time" and so on.
- The chosen clip plays in `MeetingVideoPlayerView`, which hosts an `AVPlayerView` with inline controls.

#### Placement on the page

- On a short page whose audio player is present, a closed screen recording draws as the `MeetingScreenVideoLine` in the head beside the linked meetings (or under them when the head is narrow), not as a card under the player.
- "Show video" opens the card under the player. "Hide video" returns it to the line.
- Tall pages and a meeting with only a video keep the card.
- The audio player and the video stand under each other, so neither hides the other. Starting one pauses the other.

### Limits

- Without a capture `MeetingScreenRecordingRow` draws nothing.
- A file that is gone shows "Screen recording unavailable".
- Video maintenance runs at launch, after a recording and after a deletion. It no longer repeats every 30 seconds while the app rests.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-media-view.swift` | Code | line 28: MeetingScreenVideoCard shows the clips of a finished meeting, and `MeetingScreenRecordingRow` the controls of a running one |
| `native/sources/native-app/meeting-screen-recording-controller.swift` | Code | Holds the captured clips, the capture state and the file URL of a clip |
| `native/sources/transcriber-core/meeting-video-store.swift` | Code | `MeetingVideoClip` with its `meetingVideo` kind |
| `native/sources/native-app/controller.swift` | Code | `startMeetingScreenRecording`, `stopMeetingScreenRecording` and `toggleMeetingScreenPause` |
| `native/tests/transcriber-tests/meeting-video-store-tests.swift` | Test | Saves and reads back a `MeetingVideoClip` of the `meetingVideo` kind |
| `native/tests/transcriber-tests/meeting-page-tests.swift` | Test | Finds the video row and Stop screen on the drawn page |

Origin: upstream

### Related

- [Recording player](#recording-player) - Plays the saved audio above the video
- [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) - The meeting detail view that hosts the media area
