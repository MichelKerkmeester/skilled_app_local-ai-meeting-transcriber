---
title: "Skilled Transcriber app: Meeting recording, recording control"
description: "Feature catalog for the meeting recording category of the app skill."
version: 1.2.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "start and stop a meeting recording"
  - "start meeting recording"
  - "stop meeting recording"
  - "record a meeting"
  - "pause and resume a recording"
  - "pause meeting recording"
  - "resume meeting recording"
  - "pause recording"
  - "hide the recording window"
  - "small recording dot"
  - "during a meeting setting"
  - "show recording window"
  - "discard a recording"
  - "stop and discard"
  - "discard meeting recording"
  - "throw away meeting audio"
  - "discard and stop processing"
  - "delete a meeting draft"
---

# Skilled Transcriber app: Meeting recording, recording control

[All features](feature-catalog.md) · [Start and stop a meeting recording](#start-and-stop-a-meeting-recording) · [Pause and resume a recording](#pause-and-resume-a-recording) · [Hide the recording window](#hide-the-recording-window) · [Discard a recording](#discard-a-recording)

---

## Start and stop a meeting recording

Use this to record a meeting with the microphone and the system audio. Capture stops when the recording ends. You start from the "Start meeting recording" status bar menu item or from a hotkey.

### How it works

#### Start

- The page says "Starting" until sound is recorded and names what the start waits for. The meeting header shows "Stop" while capture runs, and the status bar menu offers "Stop meeting recording".
- `startMeetingRecording` creates a live meeting row, installs a `MeetingSession` and then schedules the start.
- `startMeetingCapture` asks for the microphone when nobody answered that question yet, preloads the selected transcription backend and then starts the session. The microphone question comes before capture starts and has no time limit.
- The session `start` prepares the realtime audio pipeline and the retained recording writer, then starts capture through `MeetingCaptureLifecycle`.
- The lifecycle prepares the microphone and starts the system audio recorder, which gets a head start of one second. It then starts the microphone, whatever the system audio does.
- `MeetingCapturePhase` moves from `preparing` to `capturing` when the microphone records.
- A slow system audio start goes on beside the recording and joins it when it is ready. One that fails while a macOS question is open is tried again after the answer.
- System audio counts as joined when `access` says that macOS allows it, or at its first sound. A refused one leaves the recording with the microphone.
- One that runs without a sound for 10 seconds, while macOS does not say whether it may hear, gets a note of its own. The page says which of these holds and offers "Try again" after a refusal and on a silent source.
- "Open permissions" stands beside it unless macOS allows system audio, because then the device failed. While the meeting is paused the note does not say that the microphone is recording.
- The first late sample is placed on the clock of the microphone in the transcript, the kept recording and the system track, so both sources stay aligned.

#### Failed start

- A failed start shows a notice with the cause in one sentence, "Try again" and "Record with the microphone only".
- It stands on the meeting when that meeting holds notes and is kept as failed. When nothing was kept, an open page of another meeting closes and the notice stands on the Meetings page, also over All activity and People.
- The buttons wait until the failed capture has let go of the audio device. A system audio start that never answers does not hold them back, because it closes by itself later.
- A stop whose processing fails raises "The meeting could not be transcribed", which names what is kept, the audio, the text so far or the written notes, and then the reason.
- A failed start leaves no meeting with the status recording. `settleDeletedLiveMeetings` also ends that status at launch on deleted rows an earlier version left behind, and only when they hold no audio and no text.

#### Stop

- Stopping sets the phase to `stopping`. The microphone and the system audio driver stop independently.
- `MeetingCaptureShutdown` applies a 12 second deadline through `stop`. When both drivers return, `onQuiesced` sets the phase to `stopped`.
- The stop continues when the drivers have returned or the deadline has passed, and the controller then transcribes the captured audio and persists the meeting.
- Before a driver stops, the lifecycle freezes the microphone stop drain range and flushes the echo canceller into the kept recording, so the last native buffer inside that range and the frames the canceller still holds are not cut.
- A late system tap whose file holds zeros from before the microphone clock began has only that proven leading silence trimmed at Stop, never speech, so call audio stays on the meeting clock.
- When the live system chunks leave speech uncovered, the stop compares them with the speech the detector finds in the whole system file and transcribes each uncovered region once more.
- The repair reads every region from its own range of the recording file and lets go of the whole-file read before any region transcribes, so a long meeting does not hold the whole recording in memory at its end. A region the file cannot give falls back to the whole-file read, so a failure never changes the text.

### Limits

- The microphone has 20 seconds to start. `MeetingPermissionQuestion` finds an open macOS question by its window, and the time in which one is open is not counted. After the limit the start stops with the `StartError` case `timedOut`, whose message reads "The microphone did not start in time."

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-capture-lifecycle.swift` | Code | line 26: MeetingCaptureLifecycle owns the capture lifetime and orders the two drivers |
| `native/sources/native-app/meeting-session.swift` | Code | line 655: start prepares the audio pipeline and calls the lifecycle |
| `native/sources/native-app/controller.swift` | Code | line 10647: startMeetingRecording creates the live meeting and installs capture |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 4981: recordingBar sends the "Stop" control of TranscriberRecordingBar to the controller |
| `native/sources/native-app/meeting-capture-status.swift` | Code | line 42: MeetingPermissionQuestion finds an open macOS question, in the file that also holds the texts of a start |
| `native/sources/native-app/meeting-start-notices.swift` | Code | line 8: MeetingStartFailureNotice offers the two ways on after a failed start |
| `native/sources/native-app/design-system/molecules/starting-bar.swift` | Code | line 10: TranscriberStartingBar stands where the recording bar comes until sound is recorded |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 1484: settleDeletedLiveMeetings ends the recording status of empty deleted rows |
| `native/sources/native-app/meeting-capture-shutdown.swift` | Code | line 10: MeetingCaptureShutdown runs both driver stops under one deadline |
| `native/sources/native-app/meeting-session.swift` | Code | line 2662: repairSystemSegmentsIfNeeded repairs uncovered system speech from the ranges of the recording |
| `native/sources/native-app/system-repair-range-reader.swift` | Code | line 19: SystemRepairRangeReader reads one range of a finished recording |
| `native/tests/transcriber-tests/meeting-capture-lifecycle-tests.swift` | Test | Exercises start, pause and stop on `MeetingCaptureLifecycle` |
| `native/tests/transcriber-tests/meeting-start-source-tests.swift` | Test | Starts, stops and starts again with a slow, a refused, a hanging and a failing source |
| `native/tests/transcriber-tests/meeting-start-tests.swift` | Test | Checks the open question, the alignment of late system audio, the page texts and what a failed start leaves behind |
| `native/tests/transcriber-tests/meeting-capture-shutdown-tests.swift` | Test | Checks that each driver stops independently under `MeetingCaptureShutdown` |
| `native/tests/transcriber-tests/system-repair-range-reader-tests.swift` | Test | Checks that a range read gives the same samples as the whole-file read and that a failure falls back |

Origin: upstream

### Related

- [Pause and resume a recording](#pause-and-resume-a-recording) - Pauses and resumes capture without ending the meeting
- [Meeting microphone capture](features--meeting-recording-audio-capture.md#meeting-microphone-capture) - Records the microphone input for the meeting

---

## Pause and resume a recording

Use this to hold a meeting recording while the meeting goes on. The same control starts the capture again.

### How it works

#### The control

- The control sits on the floating recorder line and card, in the floating transcript panel and in the compact quick notes header while a meeting records.
- A meeting page lists it as "Pause recording" or "Resume recording" in its Command-K panel, with the header tag turning amber and reading "Paused".
- A paused meeting keeps its row and its live transcript.
- `RecordingPauseButton` shows "Pause" with `pause.fill` during a recording. While the meeting is paused it shows "Resume" with `play.fill` and the same bordered secondary button style as Pause.

#### The pause

- The button calls `toggleMeetingRecordingPause`. The recorder Pause and Stop call `toggleMeetingRecordingPause` and `requestStopMeetingRecording` through the indicator, so one press each runs the same request as the menu bar.
- `pauseMeetingRecording` calls `pause` on `activeMeetingSession`, sets the indicator to paused and reports "Meeting paused" in the status bar.
- Inside `MeetingSession`, `pause` sets `captureLifecycle` to paused with a boundary. At the boundary the session runs these steps:

  1. It flushes the streaming microphone.
  2. It rotates the microphone and system chunks.
  3. It fills a source that is away or quiet at that moment up to the other one.
  4. It marks a pause boundary in the retained recording.
  5. It resets the AEC.
  6. It suspends the streaming partial sessions.

- Resume restores the partial sessions, and from that moment both sources are due. A microphone or call audio that comes back later leaves a gap that is filled with silence, so its lines keep their time.
- The part before the pause was already cut, so a live model that also writes the final text writes the part after the pause as well.
- A pause also calls `setMeetingPaused` on the meeting screen recording controller with true, which closes the current screen clip when a screen recording runs. Resume starts a new clip in that case.

#### The clock

- The stored length of the meeting is the recorded time without its pauses.
- A transcript line shows the time on the clock: the start, the recorded time before it and the pauses before it.
- `clockDate` in `MeetingPauses` is the only place that adds them, for the live text and for the saved transcript, so the notes, the chat, the search, an export and the command line all read that one text.
- Words after a pause always start a line of their own.

#### Stored pauses

- The pauses are stored with the meeting in `meeting_pauses`, after every Resume and at Stop, one entry for each recording session that had one.
- Playback, Split and the review of voices use `recordedSeconds` to go back from a clock time to the place in the recording.
- A resumed meeting counts the pauses of each session for the lines of that session only. When its new part is discarded, it gets the pauses back that it had.
- A meeting recorded before the pauses were stored reads as it did.
- A pass over the recording writes clock times too and keeps the pauses, with `TranscriptTimeBase.onClock`.
- The session of a resumed meeting that a pass wrote, an import and the passes of earlier versions count from 00:00:00. `countsFromZero` recognises such text by the length of the recording, and playback, Split and the review of voices then take its times as they stand.

### Limits

- The control and the panel entry are disabled when no meeting records.
- `pauseMeetingRecording` requires a session that records, is not paused and is not stopping.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/recording-pause-button.swift` | Code | line 9: RecordingPauseButton swaps the Pause and Resume labels |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 4981: recordingBar wires the Pause control of TranscriberRecordingBar to the controller |
| `native/sources/native-app/controller.swift` | Code | line 10530: toggleMeetingRecordingPause picks pause or resume |
| `native/sources/native-app/meeting-session.swift` | Code | line 1213: pause runs the capture boundary and suspends partials |
| `native/sources/transcriber-core/meeting-pauses.swift` | Code | line 30: clockDate turns recorded time into clock time and recordedSeconds goes back |
| `native/sources/native-app/meeting-screen-recording-controller.swift` | Code | line 370: setMeetingPaused closes or reopens the screen clip |
| `native/tests/transcriber-tests/meeting-pauses-tests.swift` | Test | Checks the line times for one and two pauses, a resumed and a split meeting, an older library and the way back into the recording |
| `native/tests/transcriber-tests/meeting-mode-switch-clock-tests.swift` | Test | Checks the place and the length of a pause after a mode switch |
| `native/tests/transcriber-tests/recording-ux-tests.swift` | Test | Checks that the Pause and Stop controls keep single-line labels under narrow widths |

Origin: upstream

### Related

- [Start and stop a meeting recording](#start-and-stop-a-meeting-recording) - Starts and stops the meeting capture
- [Transcript beside the indicator](features--meeting-recording-live-recording.md#transcript-beside-the-indicator) - Shows the transcript with a pause control beside the indicator

---

## Hide the recording window

Use this to get the recording window out of your way during a meeting. The window turns into a small dot that you can bring back.

### How it works

#### Hiding the window

- A user hides it with the eye button beside **Open** on the recorder card, with the same button on the line under the pointer, from the right-click menu, from the menu bar or from a Command-K panel of the live meeting.
- The setting **During a meeting** in Settings, Appearance, Recording indicator, takes **Show window** or **Small dot** and says what every new meeting starts with.

#### The dot

- The dot is 28 points wide with the red mark in it, amber while paused.
- It stands where the window stood: the same screen and anchor, under the camera housing for the Notch place, or on the dragged place, and it can be dragged.
- The window round it is the dot, and its corners let a click through to the app below.
- With the Wings notch style, hiding takes the wings away and the dot stands under the camera.

#### The card

- A pointer that stays on the dot for a moment opens the card, and a click opens it at once. Leaving the card goes back to the dot.
- The card then shows **Keep shown** in the place of the hide button, which brings the line back for this meeting.
- The card offers **Show transcript** where the transcript setting is on.
- A lost call side, a silent microphone, a full or nearly full disk and a notice of the meeting open the card. It goes back to the dot when the trouble clears or when the pointer has been on the card and left.

#### The setting

- The choice made during a meeting ends with that meeting. A change of the setting replaces it at once.
- The setting is stored as `meeting_window_style`, and the command line names it `during_meeting`.

### Limits

- The live transcript does not open by itself from the dot.
- The question before a stop is its own alert and the automatic stop countdown is its own notice, so neither needs the window.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/floating-indicator-controller.swift` | Code | line 2300: setRecorderHidden holds the choice of the meeting and opens the card for a warning |
| `native/sources/native-app/meeting-recorder-view.swift` | Code | line 166: dotFrame places the dot of a hidden recorder |
| `native/sources/native-app/status-bar-controller.swift` | Code | line 490: hideWindow is the menu bar row of the live meeting |
| `native/sources/native-app/settings-definitions.swift` | Code | line 304: during_meeting writes the setting and refreshes the indicator |
| `native/tests/transcriber-tests/floating-recorder-tests.swift` | Test | Checks the dot, the hover delay, the warnings, the setting and the menus |

Origin: fork-added (hide-recording-window)

### Related

- [Transcript beside the indicator](features--meeting-recording-live-recording.md#transcript-beside-the-indicator) - Shows the transcript under the recorder card
- [Pause and resume a recording](#pause-and-resume-a-recording) - Pauses the recording from the same window

---

## Discard a recording

Use this to throw a recording away. It also works while a plain Stop is still processing, until its notes are saved.

### How it works

#### What it processes

- Stop and discard ends a live meeting recording and processes nothing: no final transcript, no summary, no notes export, no meeting hook and no full pass.

#### Where the row sits

- The row is "Stop and discard…" with Option-Command-period in the Command-K panel of the Meetings list, the context menu of a meeting, and the Command-K panel of a live meeting page.
- In the native menus the Meeting menu reads "Stop and Discard Recording…" and shows the key, while the status bar menu reads "Stop and discard recording…" and shows none.
- The recorder's right-click menu says "Stop and discard…" beside the capture modes. An Option-click on the recorder discards with the same question, and the meeting page header button says it on hover.
- The Stop warning offers "Discard recording" as its third button, which discards at once.

#### The order on every surface

On every surface the actions run in one order:

1. Go to the meeting.
2. The recording, with Stop first.
3. Organize.
4. The destructive rows last.

- Stop and discard leads the Delete group, a separator and at least two rows below Stop, and it is never an Option alternate of Stop.
- After a plain Stop, the same slot and key read "Discard and stop processing…" until the meeting is saved.

#### The sheet

- `discardMeetingWithConfirmation` opens one sheet built by `discardAlert(for:)` from a `MeetingDiscardSheet`.
- The live sheet is titled "Stop and discard?" with the meeting name at the head of its message. Only the after-Stop processing sheet is titled "Discard “<meeting>”?".
- It says nothing is processed and the audio and live transcript are deleted.
- The buttons are Cancel, which answers Return and Escape, "Save & Process instead" and "Stop and discard" last with Command-Delete.
- When the meeting holds written notes, a "Keep my written notes as a note-only meeting" box appears, off, so the default deletes the draft.
- `isPresentingDiscardWarning` keeps two quick presses from stacking sheets.
- "Discard recording" in the Stop warning is answered there: no second sheet opens, and written notes are kept as a Note only meeting.

#### On a live recording

- On "Stop and discard", `discardMeetingRecording` cancels a pending start, stops the capture and calls `discard` on the session, which deletes the chunk and temporary audio files without transcribing.
- It clears the live transcript and the audio warning, discards the screen clips and resolves the row. `keepManualNotesAfterDiscard` keeps the notes as a Note only meeting and `deleteManualNotesDraftAfterDiscard` removes the row.
- The row change commits before the discarded recording files are removed.
- When the row cannot be removed the file stays with it and the meeting is marked failed, so it shows in Meetings where Delete meeting can take it.
- A recording that cannot be removed stays queued for a later launch and the app says so.
- A resumed meeting returns to its completed state through `restoreResumedMeetingIfNeeded`.
- Detection stays quiet for the rest of the calendar event, two minutes at least, through `resumeAfterDiscard`, so "Record this meeting?" does not return.
- That event is the meeting's own occurrence, on whichever calendar it is listed, and it counts once it is on or starts within five minutes. After its end the two minutes apply, also when the next meeting of the series is already in the list.
- The end of the capture and a dictation that follow the discard do not shorten that time. The next recording that captures ends it.

#### While a stop is processing

- A plain Stop registers a `MeetingStopInFlight` with a `MeetingStopPhase` per meeting. While the phase is processing, the meeting is in `discardableStopMeetingIDs` and its surfaces offer "Discard and stop processing…".
- `discardProcessingMeetingWithConfirmation` opens the processing sheet with Cancel and "Discard and stop processing". On confirm the phase becomes discard requested and the stop task is cancelled.
- `MeetingSession.stop` asks `shouldAbandonStop` at four gates:

  1. Before the retained audio is saved.
  2. Before diarization.
  3. Before the title.
  4. Before the summary, the step that sends meeting content to the backend.

- The persist gate, `passMeetingStopPersistGate`, runs in the same main-actor turn as the save, so a discard can never fall between the check and the save.
- A discarded stop records no incident and shows no error.
- `resolveProcessingMeetingAfterDiscard` commits the screen clips and the row first, or keeps the notes as a note-only meeting, and only then deletes the saved recording with its recovery reference and waveform. It skips the completion notice and the full pass.
- When the row cannot be removed the recording stays with it and the app says so. When a file cannot be deleted after the row changed the app says so and queues it for a later launch.
- A resumed meeting then keeps its earlier recording and lists the discarded one beside it.

### Limits

- The discard never runs without a question before it.
- Once the meeting is saved, discard is refused and Delete meeting takes over.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/controller.swift` | Code | line 11990: discardMeetingWithConfirmation opens the live discard sheet |
| `native/sources/native-app/controller.swift` | Code | line 12075: discardProcessingMeetingWithConfirmation opens the sheet for a stop still processing |
| `native/sources/native-app/controller.swift` | Code | line 12123: discardAlert builds the sheet with Cancel on Return and the destructive button last |
| `native/sources/native-app/controller.swift` | Code | line 12109: passMeetingStopPersistGate throws for a discarded stop in the same turn as the save |
| `native/sources/native-app/controller.swift` | Code | line 12224: discardMeetingRecording stops the capture and resolves the row |
| `native/sources/native-app/controller.swift` | Code | line 12524: resolveProcessingMeetingAfterDiscard removes the saved recording, the clips and the row |
| `native/sources/native-app/meeting-copy.swift` | Code | line 114: Discard holds the one name in each casing |
| `native/sources/native-app/meeting-discard.swift` | Code | line 14: MeetingDiscardSheet holds the titles, buttons and answers |
| `native/sources/native-app/meeting-discard.swift` | Code | line 89: MeetingStopPhase decides whether a processing stop can still be discarded |
| `native/sources/native-app/meeting-discard.swift` | Code | line 127: MeetingsMeetingActionLayout orders the Meetings panel sections |
| `native/sources/native-app/meeting-session.swift` | Code | line 1279: abandonStopIfRequested throws at each gate of a discarded stop |
| `native/sources/native-app/meeting-session.swift` | Code | line 1302: discard removes the temporary microphone and system audio files |
| `native/sources/native-app/meetings-view.swift` | Code | line 950: meetingSections lists a meeting's actions in the shared order |
| `native/sources/native-app/meeting-detail-chrome.swift` | Code | line 303: dangerItems puts Stop and discard first in the meeting page's Delete group |
| `native/sources/native-app/status-bar-controller.swift` | Code | line 478: StatusBarRecordingRow orders the status menu's recording rows |
| `native/sources/native-app/app-delegate.swift` | Code | line 300: discardMeeting routes the Meeting menu item to a live or a processing discard |
| `native/sources/native-app/meeting-monitor.swift` | Code | line 146: resumeAfterDiscard keeps the detection prompt quiet for the rest of the call |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 5075: restoreResumedMeetingIfNeeded restores a resumed meeting from its snapshot |
| `native/tests/transcriber-tests/meeting-discard-tests.swift` | Test | Checks the sheet's buttons, keys and answers, the stop phase, the order on every surface and the four session gates |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Test | Checks how the keep notes box maps to discard resolutions |
| `native/tests/transcriber-tests/meetings-list-layout-tests.swift` | Test | Checks the Stop warning's buttons, including Discard recording |

Origin: fork-changed (stop-and-discard)

### Related

- [Keep meeting audio](features--meeting-recording-recording-files.md#keep-meeting-audio)
- [Resume a finished meeting](features--meeting-recording-meeting-lifecycle.md#resume-a-finished-meeting)
