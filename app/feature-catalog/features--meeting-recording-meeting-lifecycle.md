---
title: "Skilled Transcriber app: Meeting recording, meeting lifecycle"
description: "Feature catalog for the meeting recording category of the app skill."
version: 1.0.1.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "import an audio file"
  - "audio file import"
  - "transcribe an existing recording"
  - "import audio file for transcription"
  - "quick note meeting"
  - "quick note"
  - "start a quick note"
  - "record a meeting without a calendar event"
  - "follow-up meeting"
  - "start a follow-up"
  - "linked meeting"
  - "continue a meeting thread"
  - "resume a finished meeting"
  - "resume recording"
  - "continue recording a meeting"
  - "append to a meeting transcript"
---

# Skilled Transcriber app: Meeting recording, meeting lifecycle

[All features](feature-catalog.md) · [Import an audio file](#import-an-audio-file) · [Quick note meeting](#quick-note-meeting) · [Follow-up meeting](#follow-up-meeting) · [Resume a finished meeting](#resume-a-finished-meeting)

---

## Import an audio file

Use this when an audio file on this Mac should become a meeting. Drop the file on the Meetings screen or choose "Import audio file…" in the action panel of the Meetings list (Command-K).

**Example:** Press Command-K on the Meetings list, choose "Import audio file…" and pick an m4a, mp4, wav or mp3 file.

### How it works

#### The file panel

- `importAudioFile` opens `selectFile`, the panel titled "Import Audio File for Transcription" with the hint "Choose an audio file (m4a, mp4, wav, mp3)".
- `importAudioFileFromURL` takes a file dropped on the meetings screen and checks it with `isSupportedFileURL`, which accepts m4a, mp4, wav and mp3.

#### Transcription and naming

- `AudioFileImportController.importAudioFile` converts the file with `convertToWAV` into a temporary copy, loads the transcription model and transcribes the file.
- When a diarizer is available it runs `diarizeRecordedAudioWithPrints`, and `formatTranscriptWithSpeakers` puts speaker labels on the result. The same run keeps one voice print per speaker.
- In this fork the dictionary terms go to the model as hints and the dictionary is applied to the transcript.
- The app then generates a title and the notes from a meeting template.
- While voice memory and automatic naming are on, `SpeakerStopNaming.previewTranscript` gives the notes a copy of the transcript with the names a voice match applies. The saved transcript keeps its generic labels.
- Each stage reports a string such as "Transcribing audio · 42%" through `progress`, and `floatingProgressLabel` drops the percentage for the floating indicator.

#### Date and banner

- An imported meeting is dated by the recording: first the creation date inside the file, then the creation date of the file, each only when the whole recording lies before now and the date is 1995 or later, and else it ends now.
- While the import runs the banner reads "Importing audio" and its Cancel is "Cancel import".
- A start or an import while the first model still downloads says how far the download is.
- Meetings already in the library keep their dates.

#### Storage and cleanup

- The import copies the converted audio into `meeting-recordings` so the meeting can be transcribed again.
- `persistImportedAudioMeeting` stores the meeting with the transcript, the notes, the folder and the saved recording path. When the library refuses the meeting, the copied recording is deleted again.
- When `speakerVoiceMemoryEnabled` is on, `persistImportedAudioMeeting` then calls `captureSpeakerIdentity`, which stores one voice print per speaker and the name matches it proposes.
- The meeting hook and the automatic export run after that, so both find the names.
- The start time sits one file duration before the end time. The title comes from the generated title, or from the file name when that title is empty.
- The temporary copy goes away when the import ends, fails or is cancelled. A copy that a crash left behind goes away at the next launch, through `cleanupMeetingTemporaryAudio`.

### Limits

- `importAudioFile` refuses while a meeting records, while a re-transcription runs or while model files change.
- It also refuses when no transcription model is available and shows "Download a transcription model before importing audio files.".
- A file without speech stops the import with "No speech was transcribed from the selected audio file.".

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/audio-file-import-controller.swift` | Code | line 15: AudioFileImportController runs the convert, transcribe, diarize, title and persist steps |
| `native/sources/native-app/controller.swift` | Code | line 11170: persistImportedAudioMeeting stores the import, its voice prints and the names it matched, then starts the hook and the export |
| `native/sources/native-app/controller.swift` | Code | line 11026: importAudioFile opens the file panel and guards the app state before an import |
| `native/sources/native-app/meetings-view.swift` | Code | line 1146: screenActions holds "Import audio file…" in the action panel |
| `native/sources/native-app/transcript-formatter.swift` | Code | line 11: TranscriptFormatter builds the labeled transcript of an imported file |
| `native/tests/transcriber-tests/audio-file-import-controller-tests.swift` | Test | Names `AudioFileImportController` and checks `convertToWAV` and `floatingProgressLabel` |

Origin: fork-changed (meeting-custom-words)

### Related

- [Speaker labels](features--meeting-recording-speakers.md#speaker-labels)
- [Keep meeting audio](features--meeting-recording-recording-files.md#keep-meeting-audio) - Save the meeting recording
- [Automatic speaker naming](features--meeting-recording-speakers.md#automatic-speaker-naming) - Name the speakers a voice match finds

---

## Quick note meeting

Use this when a conversation starts without a scheduled event. The app opens a new meeting document and records at once, with no calendar event and no detected meeting.

**Example:** Press Command-N on any uncovered page.

### How it works

#### Ways to start

- The person clicks **Start meeting** at the top of the sidebar, presses Command-N on any uncovered page, picks it in the action panel (Command-K) or clicks it in the empty state of a library with no meetings. Every one of them carries the same name.
- It stays available while an earlier meeting is still processing.
- Command-N also works in a narrow window whose open meeting hides the sidebar.

#### What the start does

- `startQuickNoteMeeting` calls `startMeetingRecordingFromEntryPoint` with the title "Meeting".
- `SidebarCaptureLogic.folderForNewMeeting` returns `selectedFolderID` only when `tab == .meetings` and nil otherwise. Only the Meetings tab passes a selected folder.
- The start path checks onboarding, recording access and a downloaded transcription model.
- It creates the row with `createLiveMeeting` and starts the capture.
- Skilled Transcriber suppresses meeting detection while the recording runs, and the new meeting opens in the meeting document.

### Limits

- The action is disabled while a meeting is recording or starting.
- Command-N is disabled when `isMeetingRecording`, `isMeetingStarting` or `isPageCovered` is true. `isPageCovered` means global search or Meeting Now covers the page.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/controller.swift` | Code | line 10838: startQuickNoteMeeting starts a meeting titled Meeting |
| `native/sources/native-app/meetings-view.swift` | Code | The "Start meeting" action passes the selected folder to startQuickNoteMeeting |
| `native/sources/native-app/dashboard-root-view.swift` | Code | The private `DashboardStartMeetingShortcutView` button calls `startMeetingFromCurrentPage` and declares `.keyboardShortcut("n", modifiers: .command)` |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Code | `SidebarCaptureLogic.folderForNewMeeting` returns the selected folder only on the Meetings tab |
| `native/sources/native-app/app-state.swift` | Code | `isPageCovered` identifies global search and Meeting Now |
| `native/sources/transcriber-core/dictation-store.swift` | Code | createLiveMeeting inserts the live meeting row |
| `native/tests/transcriber-tests/sidebar-layout-tests.swift` | Test | Checks the capture states, the folder a new meeting lands in and where Command-N lives |

Origin: upstream

### Related

- [Start and stop a meeting recording](features--meeting-recording-recording-control.md#start-and-stop-a-meeting-recording)
- [Follow-up meeting](#follow-up-meeting)

---

## Follow-up meeting

Use this to continue a finished meeting as a new linked meeting. The earlier meeting keeps its own recording and notes.

**Example:** On a completed meeting, press Command-K and choose "Start a follow-up".

### How it works

- The control sits beside the resume action on a completed meeting. The Command-K panel lists "Start a follow-up" under "Resume recording", and the compact quick notes header keeps it behind the chevron next to its "Resume" button.
- `startFollowUpMeeting` creates a new meeting with `createLiveMeeting`, stores `followUpToID` and inherits the predecessor folder. The follow-up is a new meeting row.
- The title comes from `followUpTitle`. It writes "Follow-up: " before the predecessor title and strips repeated prefixes from chained follow-ups. An empty base title becomes "Follow-up meeting".
- `carriedContext` seeds the summary prompt with the predecessor notes, but only when the predecessor has structured notes. The text is capped at `maxCarriedNotesLength` characters, and a truncation marker is added when it is cut.
- A line under the date of the meeting page names the thread: "Follow-up to" with the earlier meeting, "Followed by" with the next one or "Follow-ups · N" with a menu for several, and the number of meetings when the thread holds more than two. Each opens its meeting.
- A running meeting shows only the meeting it follows.

### Limits

- `canStartFollowUpMeeting` asks `MeetingFollowUpPolicy`, which allows the action only when the status is completed.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-follow-up-policy.swift` | Code | line 25: canStartFollowUp allows a follow-up only from a completed meeting |
| `native/sources/native-app/controller.swift` | Code | startFollowUpMeeting creates the linked meeting and carries the notes |
| `native/sources/native-app/meeting-detail-view.swift` | Code | The "Start a follow-up" menu item starts the new meeting |
| `native/sources/native-app/meeting-links-line.swift` | Code | line 75: MeetingLinksLine draws the thread under the date line |
| `native/sources/transcriber-core/dictation-store.swift` | Code | createLiveMeeting stores follow_up_to_id and the predecessor record name |
| `native/tests/transcriber-tests/meeting-follow-up-tests.swift` | Test | Checks the completed-only gate, the title prefix and the carried notes |

Origin: upstream

### Related

- [Resume a finished meeting](#resume-a-finished-meeting)
- [Start and stop a meeting recording](features--meeting-recording-recording-control.md#start-and-stop-a-meeting-recording)

---

## Resume a finished meeting

Use this to add a second part to a meeting that already ended. The recording stays on the same meeting row in the list.

**Example:** On a completed meeting, press Option-Command-R, which the Command-K panel lists as "Resume recording".

### How it works

#### Start the resume

- A completed meeting lists "Resume recording" (Option-Command-R) in its Command-K panel when no other recording or editing workflow is active. Return never resumes. It copies what the page shows.
- `canResumeFinishedMeeting` combines `MeetingResumePolicy` and an empty retranscription queue.
- `resumeFinishedMeeting` first stores the edits of the page that still wait. It requires a transcription model.
- It calls `prepareMeetingForResume`, which saves a resume snapshot, deletes the live transcript checkpoints and sets the row back to recording. Skilled Transcriber reuses the existing row and does not create a new meeting.

#### Merge at stop

- At stop, `mergedResumeResult` joins the earlier transcript and the new one with `resumeSeparator`, adds the new duration to the stored duration and merges the visual context.
- `SpeakerResumeLabels.setApart` renumbers the new session's labels before the join, so a new `Speaker 1` takes a number the earlier transcript does not use.
- A fresh label keeps an earlier label only when its voice print matches that label's stored print, and without voice memory no voices are compared.
- When `hasNewTranscriptContent` is true, Skilled Transcriber regenerates the summary from the combined transcript and the present AI notes. When nothing new was captured, the earlier notes stay unchanged.
- The new summary replaces the AI notes, and **Restore previous notes** brings the earlier ones back until the app quits.
- When the summary fails, `notesAfterFailedRegeneration` keeps the earlier notes and the status strip on the page says why. The automatic full pass that can follow keeps them for **Restore previous notes** as well.
- Discarding or losing a resumed recording keeps notes that were written after the click.

#### Sessions and their audio

- The recording of a session holds that session only. A later full pass therefore replaces the text of one session and keeps the others, as [re-transcription](features--meetings-library-processing.md#re-transcribe-a-recording) describes.
- `combinedResumeVisualContext` joins the earlier and the new context and keeps the newest `combinedVisualContextLimit` characters of the joined text. With only one of the two it returns that one uncut.
- Each session keeps its own audio. The resume snapshot holds the path of the earlier recording.
- A session that saves its audio becomes the recording of the meeting and the earlier one moves to `meeting_session_recordings`.
- A session that saves none leaves the earlier recording in place, and no automatic pass runs over it, because that would write the first part twice.
- A discarded resume calls `restoreResumedMeetingIfNeeded`, which returns the meeting to its completed state instead of deleting it. It restores the meeting row first, then deletes only its own audio.
- When that file cannot be deleted, the app says so, queues it for a later launch and also lists it with the meeting.
- A failed resume lists its audio beside the earlier recording, and "Delete meeting" removes the files of every session.
- With more than one recording on disk, the meeting page shows a "Recording part" menu above the player.

#### A second pass over one recording

- A second pass reads one recording, so `SpeakerResumeLabels.replacingSession` puts its text in the place of the session that recording holds.
- The store writes that place in `meeting_recording_text` when a session is saved, and `recordedSession` reads it for every second pass, repair, split and review.
- The other sessions keep their text, names and pauses, and the question before "Re-transcribe" says so.
- A voice that matches a stored print of those sessions keeps its label, and a rejected name does not come back for it.

#### Parts without text and older meetings

- A part can have a recording and no text, because the live model wrote nothing or because its processing was cut off. The page then says "A resumed part has no text yet" and "Its audio was kept.".
- The "Transcribe this part" button reads that recording and adds its text behind the other sessions. Re-transcribe does the same when the meeting itself names that recording.
- A meeting recorded in an earlier version gets the place of its recording when it is resumed. Nothing was written down for a meeting that was already resumed in an earlier version.
- Its recording is told by the words, and only a clear match is replaced. Without one the new text is added, so a session can stand in the transcript twice, but none is lost.
- The status strip then says that the app cannot tell which part the recording holds, and the command-line repair prints the same as a warning. An edit that adds or removes a session has the same effect.
- An earlier version could also leave one session of text beside the recording of a silent resumed part. The times show it: the duration lacks the pause between the parts, or the file is named after a later stop than the meeting has. Such a meeting is treated the same way.
- When a crash interrupts the resumed part and the audio is kept, the next launch keeps that part beside the earlier recording, as a stop does. Each file keeps its own session, and a part without live text gets the "Transcribe this part" button.
- The button goes when you answer "Don't Keep Audio" for that part. [Keep meeting audio](features--meeting-recording-recording-files.md#keep-meeting-audio) describes it.

### Limits

- `MeetingResumePolicy` allows only the completed status, so a meeting that is recording, processing, note only or failed shows no resume control.
- A resumed meeting cannot be split, and the review of older meetings skips it.
- While the meeting records or processes, its transcript cannot be edited.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-resume-policy.swift` | Code | line 13: MeetingResumePolicy declares the resume gate and the transcript merge |
| `native/sources/native-app/controller.swift` | Code | resumeFinishedMeeting reopens the meeting and merges the result |
| `native/sources/native-app/speaker-resume-labels.swift` | Code | line 24: setApart of `SpeakerResumeLabels` moves the new session's labels past the numbers the earlier transcript uses |
| `native/sources/transcriber-core/transcript-time-base.swift` | Code | `TranscriptTimeBase.sessions` divides a transcript at each resume |
| `native/sources/transcriber-core/recorded-session.swift` | Code | `RecordedSession` names the place of a recording's text in the transcript |
| `native/sources/native-app/meeting-detail-view.swift` | Code | The "Resume" button calls resumeFinishedMeeting |
| `native/sources/transcriber-core/dictation-store.swift` | Code | prepareMeetingForResume snapshots the row and reopens it for recording |
| `native/tests/transcriber-tests/meeting-resume-policy-tests.swift` | Test | Checks the completed-only gate, the separator, the visual context merge and which session a recording holds |
| `native/tests/transcriber-tests/speaker-resume-label-tests.swift` | Test | Checks that a second pass over one recording keeps the text, labels and names of the other sessions |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Test | Checks which recording a resumed meeting names after each ending and which session that recording holds |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Test | Checks the files on disk after a discard, a failure and a delete |

Origin: fork-changed (speaker-identification)

### Related

- [Follow-up meeting](#follow-up-meeting)
- [Discard a recording](features--meeting-recording-recording-control.md#discard-a-recording)
- [Voice memory](features--meeting-recording-speakers.md#voice-memory) - Remember a voice across meetings
