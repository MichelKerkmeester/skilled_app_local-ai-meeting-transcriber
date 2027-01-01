---
title: "Skilled Transcriber app: Meeting recording, live recording"
description: "Feature catalog for the meeting recording category of the app skill."
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "live transcript"
  - "live captions"
  - "meeting live transcript"
  - "captions while recording"
  - "choose the transcription model for a meeting"
  - "model choice per meeting"
  - "change the live model"
  - "default transcription model"
  - "which model made this transcript"
  - "transcript beside the indicator"
  - "floating transcript"
  - "show meeting transcript on hover"
  - "meeting transcript panel"
  - "capture mode"
  - "live meeting or in person"
  - "in person meeting"
  - "switch capture mode"
  - "record the room"
  - "live speaker names"
  - "provisional speaker name"
  - "name speakers while recording"
  - "live transcript speaker name"
---

# Skilled Transcriber app: Meeting recording, live recording

[All features](feature-catalog.md) · [Live transcript](#live-transcript) · [Model choice per meeting](#model-choice-per-meeting) · [Transcript beside the indicator](#transcript-beside-the-indicator) · [Live meeting or In person](#live-meeting-or-in-person) · [Live speaker names](#live-speaker-names)

---

## Live transcript

Follow the captions of a meeting while it records. Each caption shows its speaker, time and text, and the pane also draws the tails that are still streaming.

### How it works

#### Opening the pane

- Open the active meeting and choose Transcript in the path bar's layout control, or the transcript glyph on a wide page, to open the live transcript pane.

#### Turns and names

- In person, cleaned microphone audio reaches the live transcript at once instead of waiting for call audio.
- While a meeting records, the controller appends each transcribed chunk to `liveMeetingTranscript` and each streaming tail to `liveMeetingPartialYou` or `liveMeetingPartialOthers`.
- In this fork the dictionary is applied to each committed line before it is appended.
- `LiveRecordingTranscriptPane` combines the saved transcript prefix with the incoming live text and uses `LiveTranscriptRows` to draw committed turns in chronological order.
- It then draws `partialOthers` and `partialYou` in rows below the committed turns.
- A remote caption whose voice matches a known person can show that name followed by "(provisional)" in place of "Others".
- The name shows only while voice memory and the "Show live speaker names" setting are on.
- `LiveTranscriptRows` reads the display-only guess from `LiveProvisionalSpeakerNames`.
- The live meeting page offers the people picker of the transcript tab only on lines with a numbered speaker, which are the earlier lines of a resumed meeting.
- Such a pick names the whole speaker, because the live text is still being written.

#### Copy, layout and following

- The "Copy" button copies the committed transcript plus both partial tails and shows "Copied" for a moment.
- The "Live transcript model" row in the Meetings settings pane selects the streaming caption model.
- "Off" leaves only the committed captions.
- The model control in the date line under the meeting title changes the model of the running meeting from that moment.
- A live model that writes final text spares the recorded-audio pass for each chunk. The recorded sound stays the fallback when that text does not come.
- Stopping a meeting keeps the live sessions until the waiting parts have taken their frozen live text.
- While a meeting records, the path bar layout chooser selects My notes only, the live transcript only or both side by side.
- The pane follows the newest words and its header reads "Following live".
- A scroll up stops that. The header then offers "Resume following", which jumps back to the newest line.
- While the meeting is paused the header reads Paused.

### Limits

- Copy, checkpoints and the saved meeting keep "Others".
- New live lines carry You or Others, which stand for several voices, so their name is plain text there.
- Name them on the transcript tab once the meeting has ended.
- The "Copy" button is disabled when no committed or partial text exists.
- A page too narrow for two panes shows one at a time. The chooser reads Notes and Transcript.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/live-recording-transcript-pane.swift` | Code | line 27: LiveRecordingTranscriptPane renders committed turns followed by `partialOthers` and `partialYou`, with copy and following state |
| `native/sources/native-app/live-transcript-view.swift` | Code | `LiveTranscriptRows` builds the turns used by the pane, `LiveProvisionalSpeakerNames` supplies their display-only guesses and `LiveTranscriptCopyContent` builds the copy text |
| `native/sources/native-app/controller.swift` | Code | Appends transcribed chunks and streaming tails to the app state |
| `native/sources/native-app/app-state.swift` | Code | `liveMeetingTranscript`, `liveMeetingPartialYou` and `liveMeetingPartialOthers` hold the current text |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "Live transcript model" row in the Meetings settings pane |
| `native/tests/transcriber-tests/live-transcript-growth-tests.swift` | Test | Checks full and incremental `LiveTranscriptRows` parsing, growing lines and pause offsets |
| `native/tests/transcriber-tests/live-provisional-speaker-names-tests.swift` | Test | Checks the display-only guesses read through `LiveTranscriptRows` |
| `native/tests/transcriber-tests/meeting-page-tests.swift` | Test | Checks the following state and its "Resume following" label |
| `native/tests/transcriber-tests/qol-tests.swift` | Test | Checks that copy text includes committed lines and both partial tails |
| `native/tests/transcriber-tests/recording-side-by-side-tests.swift` | Test | Checks the content width that splits the recording pane, the width below it and the zoom that moves the threshold |

Origin: fork-changed (meeting-custom-words)

### Related

- [Model choice per meeting](#model-choice-per-meeting) - Changes the live model during the meeting
- [Transcript beside the indicator](#transcript-beside-the-indicator) - Shows the transcript beside the recording indicator
- [Speaker labels](features--meeting-recording-speakers.md#speaker-labels) - Labels each caption with its speaker
- [Live speaker names](#live-speaker-names) - Guess a live speaker name from the voice

---

## Model choice per meeting

Pick the models that transcribe a meeting, for the live text and for the finished transcript. The same control works before, during and after the meeting and can set the default.

### How it works

#### Where the control appears

- A user meets the control in the date line of a live meeting, in the floating transcript and in the header of the meetings overview.
- It also sits on the "Up next" line and card and beside "Start meeting" in an empty library.
- "Re-transcribe" opens the same list.

#### The two models

- "Live text" is the model that writes while people talk.
- "Final transcript" is the model that writes the finished transcript of the whole recording.
- The list has one row for each, with its current model and a page of all models behind it.
- A model that is not downloaded stays in the list with "Download".
- A Mistral model without a key stays in the list with "Connect".
- A row also says when a model writes English only or does not write one of the languages the user named.
- The live list says that live text has no speaker labels.
- A page of models opens with its current model highlighted, so Return keeps it.
- Settings says under each live model what it writes, such as "Live and final transcript".

#### During a meeting

- A new live model takes over from that moment without a gap in the recording.
- Choosing a model on this Mac while a hosted live model runs stops that hosted connection at once, before the new model loads.
- A live model whose load fails falls back to a local model or off and shows the existing fallback note.
- A final model picked during the meeting takes over only after it loaded, so a failed load leaves the earlier model writing and shows a note that says why.
- The final model applies to the whole recording when the meeting ends.
- When a hosted model is chosen, the line beside the control says that the whole recording goes to Mistral at the end.
- When recordings are not saved, the audio is kept only until that pass is done or closed.
- When the control and its line do not fit side by side, the whole line stands under the control.
- A narrow live page has the control in the date line of the meeting.

#### Before a meeting

- A choice on an upcoming event is stored with that occurrence and used however the recording starts: by button, by prompt or automatically.
- "Only the next meeting you start" keeps a choice for the next meeting that starts without an event and is used once.
- "Use the default" removes a stored choice. It is only used up once a recording runs, so a start that fails keeps it.
- A choice for an event is dropped a day after the event ends.
- When a calendar moves the meeting, the choice goes along, also when the list then shows the copy of another account.
- The choice remembers every copy of its meeting, so it holds after a restart and while an account does not answer.
- The occurrences of a series each have their own choice.
- When a whole series moves in macOS Calendar, also while the app is closed, each choice moves to the new time of its meeting. One already made at that time wins.
- What was picked for a meeting is also kept with that meeting for the last 200 meetings. A resumed meeting uses it again.

#### Default and order

- "Make this the default" writes the same settings as the rows "Live transcript model" and "Final transcript" in Settings.
- The choice made during the meeting wins, then the one stored for it, then the default.
- When a chosen model cannot run at the start, the default takes over and a note under the control says so with the names that the control uses.

#### After a meeting

- The meeting header names the model or models that made the transcript, from the `transcription_model` column.
- "Re-transcribe" starts on the model that made the current transcript. The question before the pass names the model that will run.
- A final pass that failed shows why, with "Try again" and "Dismiss".
- A pass that had to wait for another recording starts when the models are free.
- When the user edits the transcript or the notes before the pass writes its text, the edit stays.
- Nothing more is sent. No "Try again" is offered and the strip says so.
- "Re-transcribe" can still replace the edit, because it asks first.
- A resumed meeting drops the pass that its earlier session still had open.

### Limits

- Changing the default never rewrites a stored choice or a past meeting.
- A meeting from before the `transcription_model` column shows nothing.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/meeting-model-control.swift` | Code | line 23: MeetingModelControl draws the chip and opens the list |
| `native/sources/native-app/meeting-model-menu.swift` | Code | line 88: MeetingModelMenu builds the one list for every place |
| `native/sources/native-app/meeting-model-choice.swift` | Code | line 323: MeetingModelResolver holds the order of precedence and the fallback note |
| `native/sources/native-app/meeting-model-choice.swift` | Code | line 145: MeetingModelChoices stores the choices made before a meeting |
| `native/sources/native-app/meeting-model-controller.swift` | Code | line 234: chooseLiveModelForActiveMeeting changes the live model of the running meeting |
| `native/sources/native-app/meeting-model-controller.swift` | Code | line 247: chooseFinalModelForActiveMeeting changes the final model of the running meeting |
| `native/sources/native-app/meeting-model-controller.swift` | Code | line 405: startFinalPass runs the final model over the finished recording |
| `native/sources/native-app/meeting-session.swift` | Code | line 616: setLiveModel swaps the live model without touching the recorder |
| `native/sources/native-app/meeting-model-surfaces.swift` | Code | line 134: MeetingModelStrip is the line under the recording bar |
| `native/sources/native-app/meeting-model-surfaces.swift` | Code | line 217: FloatingMeetingModelRow is the row in the floating transcript |
| `native/sources/native-app/meeting-model-surfaces.swift` | Code | line 250: MeetingStartModelControl is the control before a meeting |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 6480: updateMeetingTranscriptionModel stores which model made the transcript |
| `native/tests/transcriber-tests/meeting-model-choice-tests.swift` | Test | Checks the order of precedence, the stored choices, the fallback notes and the rows of the list |
| `native/tests/transcriber-tests/meeting-model-controller-tests.swift` | Test | Checks changes during a meeting, the final pass, Retry, waiting passes and the default against a stand-in service |
| `native/tests/transcriber-tests/meeting-model-render-shots.swift` | Test | Draws the control, its lists and its notes for the screenshot reference |

Origin: fork-added (meeting-model-choice)

### Related

- [Mistral transcription](features--transcription-models-hosted-backends.md#mistral-transcription) - The hosted models in the list
- [Live transcript](#live-transcript) - Shows the live text
- [Re-transcribe a recording](features--meetings-library-processing.md#re-transcribe-a-recording) - Runs another model over a saved recording
- [Automatic full pass after a meeting](features--meetings-library-processing.md#automatic-full-pass-after-a-meeting) - The pass after a meeting

---

## Transcript beside the indicator

Hover over the recording indicator while a meeting records to see a compact live transcript panel under the hover card.

### How it works

#### Placement and clicks

- `FloatingIndicatorController` owns a `FloatingMeetingTranscriptPanelController` and shows the panel under the recorder card when the pointer rests on the recorder.
- `MeetingRecorderPlacement.transcriptFrame` puts the panel under the recorder, above it where there is no room below and beside it where neither fits, clamped to the visible screen.
- With the Wings notch style the notch indicator hosts its own instance with `usesNotchBackground` set, and the panel follows the island there.
- The panel uses a 360 by 320 point frame from `panelSize`.
- `FirstMouseHostingView` accepts the first click.
- `FloatingMeetingTranscriptInteraction` maps a click in the header to dismiss, copy, open meeting or toggle pause by its horizontal position.

#### The header and body

- A user sees the panel while a meeting records.
- The header opens the notes, switches between Live meeting and In person, pauses or resumes, hides the panel or copies the transcript.
- The header shows "Live transcript" as a button that opens the meeting notes.
- It also shows a pause button with the help text "Pause meeting" or "Resume meeting", a chevron that hides the panel and a copy control.
- With a capture mode known the header shows no dot and no "Live" word. "Paused" appears in amber when paused.
- The capture mode row under the header shows the dot with the mode label and its detail.
- Only while no capture mode is known does the header show the dot with "Live" or "Paused".
- The dot takes the recording colour while the meeting records and amber while it is paused.
- Under the header, one row holds the model control of the running meeting and a note when a live model dropped out.
- The panel stays open while the model list is open.
- The body lists the captions in order and opens at the bottom.

### Limits

- The "Show transcript on hover" toggle in the Meetings settings pane hides the panel when it is off.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/floating-meeting-transcript-panel.swift` | Code | line 179: FloatingMeetingTranscriptPanelController hosts the panel and routes its clicks |
| `native/sources/native-app/floating-indicator-controller.swift` | Code | line 372: meetingTranscriptPanel shows the panel under the recorder card |
| `native/sources/native-app/meeting-recorder-view.swift` | Code | line 210: transcriptFrame places the panel under, above or beside the recorder |
| `native/sources/native-app/notch-indicator-controller.swift` | Code | line 273: meetingTranscript hosts the notch variant of the panel |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `meeting_hover_transcript` toggle |
| `native/tests/transcriber-tests/qol-tests.swift` | Test | Checks header click routing, placement and copy text for the floating panel |

Origin: upstream

### Related

- [Model choice per meeting](#model-choice-per-meeting) - The control in the panel
- [Live transcript](#live-transcript) - Shows captions in the meeting Live tab
- [Pause and resume a recording](features--meeting-recording-recording-control.md#pause-and-resume-a-recording) - Pauses and resumes the recording

---

## Live meeting or In person

Choose how a meeting records. Live meeting takes the call audio plus your mic with the speakers split. In person takes the mic alone like a voice note.

### How it works

#### Picking the mode

- The mode is picked on a Today card, from the folded Today header or a live row's actions, in the notification or in Settings. It switches while the meeting records.
- An event with a meeting link starts as a Live meeting and an event without one as In person, unless **Settings > Meetings > Recording > Capture mode** says otherwise.
- An upcoming Today card's context menu, the capture mode menu of the folded Today header and the Command-K panel list the mode for an upcoming event.
- They name it "Switch to In person" or "Switch to Live meeting", so the mode is picked before the meeting starts.
- While a meeting records, the mode can switch on the spot.
- On its page the control beside Stop is the recording bar's capture mode chip with the mode icon, mode word and caret.
- The chip opens a menu titled "Capture mode, <mode>" whose "Capture mode" section lists Live meeting and In person.
- The live meeting row's actions offer the switch with Command-L and the floating live transcript carries the segmented control.
- The meeting page names the mode on that chip. A finished meeting names it in the header line, such as "Live meeting, then In person".

#### The switch control

- `MeetingCaptureModeSwitch` draws two icon segments in a track: `person.2.wave.2` for Live meeting and `person.2` for In person.
- The selected segment sits on the tinted plate with its outline, as the tinted segmented switch beside it draws. Its tooltip names the mode and its key.
- It comes in a mini size for a Today card and a compact size for a header and the floating panel.

#### Before the meeting

- An upcoming card reads `appState.eventCaptureModes`, the choices kept per event under `MeetingCaptureModeControl.choiceKey`. It falls back to the configured default resolved against the event's link.
- Each meeting of a repeating event has its own choice.
- A choice stays with its meeting when a calendar moves or renames it, also when a connected account says so before macOS Calendar and its copy takes the place in the list.
- A click calls `setCaptureMode(_:forEventID:)` with the key the controller consumes when that event's recording starts, so Join & transcribe, Transcribe only and the notification all start in the chosen mode.
- The notification's chevron menu adds a "Record as" section with the mode in force checked, because the card has no room beside its title and split button.

#### During the meeting

- A live switch calls `setActiveMeetingCaptureMode`.
- `MeetingCaptureModeSwitchState` holds the asked-for mode while the engine applies it, so the control moves at once and stays disabled until the answer comes.
- An accepted switch pauses or resumes the system tap without losing audio and writes the ledger to the meeting row.
- All boundaries are on the recorded clock, which stands still in a pause.
- The first call audio after an in-person stretch takes the place the microphone is at, in the chunks, in the recording and in the echo canceller.
- A microphone that is away at a switch or a pause for a second or longer gets silence up to that moment first, so the clock does not stand still with it.
- Call audio that is missing when the meeting leaves the call is filled with silence first, so the file of the call audio is as long as the time in the call.
- The floating panel and the notch transcript get the same state through `setMeetingCaptureMode`.

### Limits

- A refused switch, for example when call audio cannot start, leaves the engine in its old mode.
- The control reads that mode back. The page's bar says "Couldn't switch to Live meeting" and an amber mark stays beside the control for four seconds.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-capture-mode-control.swift` | Code | line 16: MeetingCaptureModeSwitchState keeps a switch in flight and a refusal |
| `native/sources/native-app/design-system/molecules/capture-mode-switch.swift` | Code | line 141: MeetingCaptureModeSwitch draws the icon and named styles with visible Live meeting and In person segments |
| `native/sources/native-app/meetings-view.swift` | Code | line 2239: todayCaptureMode gives a meeting its mode for its menu, its spoken actions and Command-L |
| `native/sources/native-app/controller.swift` | Code | line 11854: setCaptureMode keeps an event's choice. line 11776: setActiveMeetingCaptureMode switches the live meeting |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 1994: liveCaptureMode feeds the recording bar, the capture mode chip beside Stop and the menu it opens, and the page state |
| `native/sources/native-app/floating-meeting-transcript-panel.swift` | Code | line 75: action returns the panel's hit zones for the two segments of the capture mode control |
| `native/sources/native-app/meeting-notification-controller.swift` | Code | line 72: captureModeMenuEntries builds the Record as section |
| `native/sources/native-app/meeting-session.swift` | Code | line 730: setCaptureMode switches the tap and writes the boundary |
| `native/sources/transcriber-core/meeting-capture-mode.swift` | Code | line 12: MeetingCaptureMode, its default and its ledger |
| `native/tests/transcriber-tests/meeting-capture-mode-control-tests.swift` | Test | Checks the switch state, the refused-switch readback, the event resolution, the header summary, Command-L, the action items, the panel zones and the notification menu |
| `native/tests/transcriber-tests/meeting-capture-mode-tests.swift` | Test | Checks the link rule, the default, the per-event memory and the ledger |
| `native/tests/transcriber-tests/meeting-mode-switch-clock-tests.swift` | Test | Checks chunk times, the ledger and the recording around switches and pauses |
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Test | Checks that a chosen mode survives a move that an account reports first |

Origin: fork-added (capture-mode-switch)

### Related

- [System audio capture](features--meeting-recording-audio-capture.md#system-audio-capture) - Records the call audio a Live meeting adds to the mic
- [Pause and resume a recording](features--meeting-recording-recording-control.md#pause-and-resume-a-recording) - Pause keeps its own behavior and is not a mode switch
- [Transcript beside the indicator](#transcript-beside-the-indicator) - Shows the transcript with the mode control beside Pause

---

## Live speaker names

See a person's name on a remote line of the live transcript while the meeting still records, as a provisional label.

### How it works

#### The line it shows on

- A user meets it in the live transcript of the running meeting, in the meeting view and in the floating transcript panel.
- The live transcript labels the system audio line "Others" and the microphone line "You".
- A provisional name is looked up only for a line whose label is "Others".
- The bubble shows the name in place of the label, before the time of day, with the suffix " (provisional)" after it.
- A line that is still streaming carries no name.
- A line that carries one shows the help text "Live guess. The saved transcript is named after the meeting ends." when the pointer rests on it.

#### Chunks and voices

- Live names run only when the switches "Show live speaker names" and "Remember voices" are both on.
- The people with their voice samples are read once as the meeting starts.
- By default each system chunk of at least 1.5 seconds is embedded once through the diarizer as a single voice.
- A chunk that transcribed to no text is skipped.
- At most 2 chunks wait on an embedding at once.
- A chunk that arrives while they do skips naming.

#### The name on the line

- By default the embedding joins the closest group at or above 0.60, otherwise it opens a candidate.
- A candidate becomes a voice of the meeting at 3 chunks or 8 seconds of speech.
- The table holds at most 32 groups.
- A full table reuses the least recently touched candidate.
- A chunk that would need a new group is dropped when all 32 are voices.
- Every confirmed voice is matched in one call with the same matcher the saved meeting uses.
- A suggestion counts like an automatic match.
- Each match recomputes every confirmed voice, so the newest outcome names all voices.
- A voice that loses its person clears its provisional name from its earlier lines.
- A name the person set by hand stays untouched.
- The name comes from the people read at start and must be non-empty and must not be only an address or a phone number.

### Limits

- Live names also need the diarizer. Without a loaded diarizer no line gets a name and no failure is counted.
- A failed embedding skips its own chunk.
- Three failures in a row turn live names off for the meeting. A success starts the count again.
- Nothing is written, so the checkpoints and the saved meeting keep "Others". The stop path drops the names.
- When the final system diarization returns segments, the stop path also logs one line with the number of chunks that were embedded and how many of those held two diarized speakers with more than 0.5 seconds of speech each.
- That line carries numbers only.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/live-speaker-naming.swift` | Code | line 93: LiveSpeakerNaming embeds each system chunk, groups it into a voice of the meeting and matches the confirmed voices against the people read at start |
| `native/sources/transcriber-core/live-speaker-grouper.swift` | Code | line 14: LiveSpeakerGrouper decides when a candidate becomes a voice of the meeting |
| `native/sources/transcriber-core/system-chunk-purity.swift` | Code | line 9: SystemChunkPurity counts the chunks that carry two diarized speakers |
| `native/sources/native-app/live-transcript-view.swift` | Code | line 658: LiveProvisionalSpeakerNames keys a name to the transcript line the live bubble reads |
| `native/sources/native-app/transcription-runtime.swift` | Code | line 1919: embedSpeakerAudio embeds one chunk as a single voice through the diarizer |
| `native/sources/native-app/meeting-session.swift` | Code | line 269: begin starts live naming with the meeting, and the stop path calls finish |
| `native/sources/native-app/controller.swift` | Code | line 11564: onProvisionalSpeaker records the name for the running session |
| `native/tests/transcriber-tests/live-speaker-naming-tests.swift` | Test | Checks the two switches, a candidate that becomes a named voice, the chunk length and backlog skips, one failed embedding, three failures in a row, the names dropped at finish and the purity count |
| `native/tests/transcriber-tests/live-speaker-grouper-tests.swift` | Test | Checks when a candidate becomes a voice, the group cap, the degenerate embeddings and the scale invariance |
| `native/tests/transcriber-tests/live-provisional-speaker-names-tests.swift` | Test | Checks the line key of a recorded name, that only an "Others" line reads it and that clear drops every name |

Origin: fork-added (speaker-identification)

### Related

- [Live transcript](#live-transcript) - The live transcript that shows the name
- [Automatic speaker naming](features--meeting-recording-speakers.md#automatic-speaker-naming) - Names the saved meeting after it stops
- [Voice memory](features--meeting-recording-speakers.md#voice-memory) - The stored voices a live name is matched against
