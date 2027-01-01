---
title: "Skilled Transcriber app: Meetings library, processing"
description: "Feature catalog for the meetings library category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "re-transcribe a recording"
  - "re-transcribe"
  - "run transcription again"
  - "re-transcribe saved recording"
  - "automatic full pass"
  - "re-transcribe after each meeting"
  - "full pass after a meeting"
  - "transcript replaced after a meeting"
  - "split recording"
  - "split a long meeting"
  - "repair a merged recording"
  - "meetings split"
---

# Skilled Transcriber app: Meetings library, processing

[All features](feature-catalog.md) · [Re-transcribe a recording](#re-transcribe-a-recording) · [Automatic full pass after a meeting](#automatic-full-pass-after-a-meeting) · [Split a stored long recording](#split-a-stored-long-recording)

---

## Re-transcribe a recording

Use this when a finished meeting holds a saved recording and you want its transcript made again, for example with another model. The run replaces the transcript and the notes of that meeting.

### How it works

#### The menu and the dialog

- You find the feature in the "Re-transcribe" menu of a finished meeting that holds a saved recording path.
- The run checks that the file exists when it starts.
- In this fork a re-transcription gives the dictionary terms to the model as hints and applies the dictionary to the new transcript.
- The menu lists every meeting transcription model, with the one that made the current transcript marked.
- A model that is not downloaded offers "Download", and Mistral offers "Connect" until a key is set up.
- Choosing a hosted model says in the dialog that the whole recording is sent to Mistral.
- Choosing a model opens the dialog "Re-transcribe saved recording?" with a "Re-transcribe" button and a "Cancel" button.
- When the recording is at least 30 seconds shorter than the meeting, the dialog first names both lengths and says that text from the part without a recording will be lost unless the difference is paused time.
- A recording that broke off and a resumed meeting both show that warning. An older meeting whose length still counts its pauses shows it too, although its recording is complete.
- The menu stays disabled while another summary or edit runs.
- `canRetranscribeMeeting` allows the run only for a completed or a failed meeting.

#### The run

1. The confirmed run moves the meeting to processing and transcribes the recording in bounded windows.
2. Speaker identification follows.
3. The notes are generated again, and the transcript and the notes are saved together.

- The new labels are matched against the stored voices again before the summary runs, so the notes read the named transcript.
- A confirmed name follows its voice where it still leads and becomes a suggestion where it only matches loosely.
- A confirmed person the pass cannot place is listed under "Not matched after re-transcription".
- The notes that go are kept for **Restore previous notes** until the app quits.
- A status strip shows the phase message, a progress bar and the start of the new text.
- Its "Cancel" button stops the run and marks it cancelled.

#### A resumed meeting

- In a resumed meeting the recording holds one session, so the new text replaces that session only.
- `DictationStore.recordedSession` knows which session that is, and a recording without text in the transcript gets a session of its own.
- In a meeting resumed in an earlier version `MeetingResumePolicy.sessionIndex` replaces the session whose words clearly match and adds the text when none does.
- `SpeakerResumeLabels.replacingSession` moves the new labels past the numbers the other sessions show, and the text, names and voice samples of those sessions stay.
- When the app cannot tell which session a recording holds, it adds the text, replaces nothing and says so in the status strip.
- The other sessions keep their text and names.
- See [Resume a finished meeting](features--meeting-recording-meeting-lifecycle.md#resume-a-finished-meeting).

#### A two-channel recording

- A two-channel recording takes the fork's per-channel pass of `two-channel-recording`.
- `StereoRecordingFullPass` transcribes channel 0 and channel 1 apart and diarizes the system channel.
- It also diarizes the microphone channel when "Identify in-room speakers" is on.
- It merges the sides with `TranscriptReconciler` and `TranscriptFormatter` as the live meeting does.
- The microphone lines then read "You", or "Local speaker N" when the room held several voices, and the system lines read "Speaker N".
- A one-channel recording takes the mixed path above.
- `SpeakerRetranscriptionNaming.prepare` gets one route for each diarized channel, so each side's names are planned against the labels its own transcript shows.

### Limits

- A missing recording, a model that is not downloaded and a transcript without speech each end the run with their own message.
- A second request while a job runs reports that the app is busy.
- When the notes cannot be regenerated the new transcript is still saved and the strip carries a warning.
- When the app ends during a run, the next launch puts the meeting back to completed with the transcript, the notes and the word count it had.
- `restoreFinishedMeetings` does this for a row with a transcript and neither a resume snapshot nor live checkpoints, also for a row an earlier version left as failed.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-recording-transcriber.swift` | Code | line 293: MeetingRecordingTranscriber reads bounded windows and joins their overlapping words |
| `native/sources/native-app/meeting-detail-view.swift` | Code | The "Re-transcribe" menu, the confirmation dialog and the status strip |
| `native/sources/native-app/controller.swift` | Code | Runs the job, gates it with `canRetranscribeMeeting` and publishes `MeetingRetranscriptionProgress` |
| `native/sources/native-app/controller.swift` | Code | line 8668: StereoRecordingFullPass runs when the saved recording has two channels |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 1506: restoreFinishedMeetings puts a finished meeting back after a run that was cut off |
| `native/sources/native-app/stereo-recording-full-pass.swift` | Code | line 15: StereoRecordingFullPass transcribes each channel apart and merges the sides |
| `native/sources/native-app/transcript-reconciler.swift` | Code | line 26: TranscriptReconciler keeps the microphone turns and the system segments apart |
| `native/sources/native-app/transcript-formatter.swift` | Code | line 11: TranscriptFormatter labels the microphone lines "You" or "Local speaker N" and the system lines "Speaker N" |
| `native/sources/native-app/speaker-retranscription-naming.swift` | Code | line 37: prepare plans one route for each diarized channel |
| `native/sources/native-app/controller.swift` | Code | line 8835: SpeakerRetranscriptionNaming.prepare re-matches the new speaker labels by voice before the summary |
| `native/tests/transcriber-tests/meeting-recording-transcriber-tests.swift` | Test | Checks the window overlap join and the running phases of `MeetingRetranscriptionProgress` |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Test | Checks the failure status, the busy rejection, the cancellation of `retranscribe` and the launch after a run that was cut off |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Test | Checks which rows go back to completed at launch and that their words are counted right |
| `native/tests/transcriber-tests/stereo-recording-full-pass-tests.swift` | Test | Checks the "You" and "Speaker N" labels, the microphone diarization, the warning and the cancellation of the stereo pass |
| `native/tests/transcriber-tests/speaker-retranscription-routes-tests.swift` | Test | Checks that one route per diarized channel plans its own labels |

Origin: fork-changed (meeting-custom-words)

### Related

- [Model choice per meeting](features--meeting-recording-live-recording.md#model-choice-per-meeting) - The list of models and what each row offers
- [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) - Shows the transcript that a re-transcription replaces
- [Recording player](features--meetings-library-playback.md#recording-player) - Plays the saved audio that a re-transcription reads
- [Speaker names after a re-transcription](features--meetings-library-speaker-names.md#speaker-names-after-a-re-transcription) - Keeps the speaker names across a re-transcription
- [Recording file format](features--meeting-recording-recording-files.md#recording-file-format) - Saves a two-channel recording that this pass reads

---

## Automatic full pass after a meeting

Use this to have a meeting that just ended transcribed once more in full, without a click on "Re-transcribe". You meet it after Stop, when the meeting shows "Re-transcribing" and then the transcript changes. In this fork the pass replaces the live transcript a moment after the meeting stops.

### How it works

#### The setting

- `autoRetranscribeAfterMeeting` stores the setting in `auto_retranscribe_after_meeting` and starts as true.
- The setting definition `auto_full_pass` adds the toggle "Re-transcribe the recording after each meeting".
- The Settings row reads "Re-transcribe after each meeting" under the recording format row, in the Meetings pane under "Recording format".
- The row appears only when "Keep meeting audio" is not "Never".

#### When the pass starts

- After a meeting stops and keeps its recording, `startFinalPass` asks `MeetingFullPassPolicy.shouldStart`.
- The policy agrees only when the setting is on, the meeting is completed, no keep-or-delete decision is pending and the saved recording path is not empty.
- The controller also requires `canRetranscribeMeeting` and a selected meeting model that supports meeting transcription and is downloaded.
- A meeting without these is skipped and one stderr line says so.
- A pass that finds the models busy waits and starts once they are free, and a failed one offers "Retry".
- The pass keeps to the recording it was made for, so in a resumed meeting it never reads the one of an earlier session.

#### The edit guard

- The pass calls `retranscribe` with `MeetingFullPassGuard(transcript: meeting.rawTranscript, formattedNotes: meeting.formattedNotes)`.
- Before it saves, `allowsReplacing` compares the transcript and notes read from the library with the values the meeting held when the pass started, and the write itself carries the same condition.
- A change on either keeps the user's version and ends the pass, and the automatic pass ends without a message then.
- A pass for a model that was picked for the meeting, and a Retry, show "You edited this meeting before its final transcript was ready, so your version was kept." on the strip.
- The transcript editor does not open while a re-transcription runs.
- A pass for a meeting whose transcript editor is open waits until it closes (`editedTranscriptID`), and an editor in a window that was closed does not hold the pass back.
- Done still leaves the editor then, a draft without a correction takes the new transcript and `TranscriptEdit` keeps Done from writing an older text over it.
- The notes stay editable during the automatic pass, so the guard covers a note edit, a save that was still pending when the pass began and a write from another process.

#### While the pass runs

- The meeting stays completed while the pass runs, so its summary and transcript stay on the page and the strip shows the progress.
- When the pass is done the open page takes the new text, except what is being typed.
- A re-transcription that a person starts still shows the processing page.
- Delete, resume, split and another re-transcription wait for the running pass.
- The pass still transcribes the recording, identifies the speakers and regenerates the notes before it saves the transcript and the notes together.
- A two-channel recording takes the per-channel path of `two-channel-recording`, and a one-channel recording takes the mixed path.
- A pass with a guard sends no second completion notification, because it replaces a transcript that is already visible.
- `automaticFullPassMeetingIDs` counts the running automatic passes.
- `releaseAutomaticFullPasses` cancels them, and starting a new meeting calls it before the new recording opens.

#### A resumed meeting

- After a resumed recording the pass replaces the text of the new session only, as a manual re-transcription does.
- When the live model heard nothing in the resumed part, the pass adds its text below the earlier transcript.
- AI notes a person edited, which a resumed recording can leave in place, are kept for **Restore previous notes** right before the pass replaces them.
- A summary nobody touched is not offered back, and manual notes are kept as in a manual re-transcription.

#### Dictation takes the models

- A dictation key also takes the models from an automatic pass on this Mac.
- `makeRoomForDictation` keeps the pass for later and cancels it, and the indicator says "Making room for dictation".
- The dictation starts once the pass has let go, if the key is still held.
- Otherwise the indicator says "Ready to record" and the pass waits 20 seconds for the next press.
- The pass runs again from the start when nothing else needs the models.
- A hosted pass, a re-transcription that a person started and a meeting that is still being transcribed are not stopped. The indicator says "Dictation waits for the transcript" or "Dictation waits for the recording" then.
- While a next meeting already records, its pill shows the same words as a notice for 3 seconds and stays the pill of that meeting.

### Limits

- A meeting whose final model is hosted, or was chosen for that meeting and did not write its text, gets the pass whatever this setting says.
- When recordings are not saved, its audio is kept only until that pass is done.
- That also holds when "Don't Keep Audio" is answered later, after a recording that the sleep of the Mac stopped.
- An answer during the pass is carried out within a few seconds of its end.
- A recording that lost a part gets no pass.
- When the recording file could not take more audio, on a full disk for example, `recordingIsIncomplete` keeps the transcript from the meeting, which went on, and the strip says "The recording is incomplete" with the name of the model that did not run.
- This holds for a saved recording and for one kept only for the pass, and the strip offers no "Retry".

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-full-pass-policy.swift` | Code | line 11: MeetingFullPassGuard stores the transcript and notes the pass may replace |
| `native/sources/native-app/meeting-full-pass-policy.swift` | Code | line 22: MeetingFullPassPolicy decides when a finished meeting gets a full pass |
| `native/sources/native-app/meeting-full-pass-policy.swift` | Code | line 23: shouldStart requires the setting, a completed meeting, no pending decision and a saved recording |
| `native/sources/native-app/meeting-model-controller.swift` | Code | line 405: startFinalPass starts the pass after a stop |
| `native/sources/native-app/controller.swift` | Code | line 8473: releaseAutomaticFullPasses cancels the running automatic passes |
| `native/sources/native-app/controller.swift` | Code | line 8560: retranscribe takes the edit guard and runs the full pass |
| `native/sources/native-app/controller.swift` | Code | line 308: editedDuringPass carries the message the strip shows |
| `native/sources/native-app/controller.swift` | Code | line 14489: enqueueOrShowMeetingCompletionNotification is skipped for a pass with a guard |
| `native/sources/native-app/models.swift` | Code | line 2280: autoRetranscribeAfterMeeting stores the setting and defaults to on |
| `native/sources/native-app/settings-definitions.swift` | Code | line 172: toggle exposes the auto_full_pass setting |
| `native/sources/native-app/settings-view.swift` | Code | line 3459: settingsCompactRow draws "Re-transcribe after each meeting" under the recording format |
| `native/tests/transcriber-tests/meeting-full-pass-policy-tests.swift` | Test | Checks the guard, the policy, the on default and the edit message |
| `native/tests/transcriber-tests/meeting-model-controller-tests.swift` | Test | Checks the stored status during a pass, the quiet end after an edit and a dictation that takes the models |

Origin: fork-added (automatic-full-pass)

### Related

- [Re-transcribe a recording](#re-transcribe-a-recording) - Runs the recording through transcription again
- [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) - Shows the transcript that a full pass replaces
- [Recording file format](features--meeting-recording-recording-files.md#recording-file-format) - Saves the recording that a full pass reads

---

## Split a stored long recording

Use this when one long meeting recording should become several meetings. You meet it in the meeting action panel as "Split recording" and on the command line as `transcriber-cli meetings split`.

**Example:** `transcriber-cli meetings split ID --at 00:20:00`

### How it works

#### The plan

- `MeetingSplitService.plan` reads the meeting and builds one `MeetingSplitPlan` with the cuts, one `MeetingSplitSegment` per stretch, the line count and estimated size per segment, and the kept-versus-moved line counts.
- Explicit `--at` cuts are clock times made of digits, up to one day.
- `--detect-silence` uses `MeetingSilenceScanner` over the saved `.m4a` and proposes a cut at the midpoint of each quiet stretch at or above `--min-silence`, which defaults to 90 seconds.
- A midpoint that would leave a part under 60 seconds is left out, so silence at the start or the end does not cost the other cuts, unless `--force` is passed.
- The cuts and the end of the last part are bounded by the length of the audio, because the stored duration of a paused meeting includes the pause.

#### Transcript lines

- A transcript line in the `[HH:mm:ss]` form belongs to the segment whose window holds its time.
- A line exactly on a cut lands in the later segment, and a line without a time follows the line above it.
- `TranscriptTimeBase` reads from the stamps whether they show the time of day, as a live recording writes them, or count from 00:00:00, as an import and a re-transcription write them.
- In the second case the lines of a later segment count from the start of that segment's own audio.
- A cut is a place in the recording, so the pauses before a line are taken off its clock time first.
- A part after a pause starts at its real clock time and keeps the pauses inside it, and undo puts all of them back.
- At least nine in ten times have to fit the recording on one of the two clocks.

#### What the rows keep

- The title and the formatted summary are left untouched on the original row and no summary is regenerated for the new rows.
- A later row keeps the people of the meeting, the names and rejected people of the speakers it quotes and the whole template with its layout.
- Voice samples stay with the original row.

#### Apply

- A dry run runs the same plan, prints it and writes nothing, and `--apply` writes it.
- `--apply` makes one backup copy of the source recording.
- It slices each present route (mic, system and saved recording) with `AVFoundationMeetingAudioSlicer`.
- It updates the original row into the first segment.
- It inserts one completed meeting row per later segment with its own start time, end time and duration.
- It writes one undo record beside the database before the transaction commits, so a record that cannot be written leaves the meeting whole.
- A transcript that changed or a meeting that was deleted while the audio was cut stops the split and removes the slices.
- One run at a time holds the lock file `meeting-split-<id>.lock` beside the database, so the app and the command line cannot split or restore the same meeting together.

#### Undo

- Undo puts back the times and audio of the original meeting and keeps its title and notes as they are at that moment.
- `restoredTranscript` puts the transcript from before the split back, or joins the parts in order once one of them was edited.
- A part that was deleted, or transcribed again with other speaker numbers or times, counts with the lines the split gave it.
- Lines that count from the audio of their part go back to their place in the whole recording.
- Undo deletes the later parts. Their notes and summaries move under their titles to the end of the restored meeting, and their titles are lost.
- `joinSplitSpeakers` moves their speaker names, rejections and people as well.
- A name the user confirmed goes before one that was heard.
- A name corrected in a later part replaces the one from before the split, on the voice sample as well, because the first part only kept a copy.
- When the first part got another name after the split too, or the undo record holds no speakers, the first part goes before a later one.
- A name the user rejected or removed in the first part stays away, because the untouched copy in a later part is no answer.
- When only a new pass over the first part lost the name, the copy gives it back.
- When a part was transcribed again since the split, `keptSpeakerLabels` judges each speaker number by its own lines, because two speakers can trade numbers while a third keeps most lines of the part.
- A name stays on a number that kept its voice.
- The other numbers of the first part get their earlier names and rejections back from the undo record, and confirmed voice samples move to the labels of their people.
- A name on another number of a later part, or one that meets another name on its label, goes to the list of names without a speaker.
- Undo then removes the backup copy, or puts it back as the original recording when that file is gone.
- When neither works the record stays, so the copy is still found once the parts are deleted.
- A record counts only when a meeting row still matches it, so one left by a process that ended before the commit is ignored and replaced by the next split.
- Once every part is deleted, or meeting history is cleared, the original, the backup copy and the undo record with the full transcript go too, because nothing in the library can reach them any more.
- While one part is left, all three stay.

#### The files

- The split itself never deletes the original `.m4a` and the slices rejoin to the original duration.
- A part of a WAV recording is a WAV file and any other part is an `.m4a` file, also when the source is an MP3.
- An export that fails names the part and the reason of the system.

#### In the app

- The app's "Split recording" action calls the same service and reports the kept and moved line counts.
- It waits while the transcript is edited or another run is busy.
- An applied split from the command line tells an open app to read the library again.
- A meeting holds one split at a time.
- The same cuts, up to one second apart, or the same silence request return the saved split as a no-op, in a dry run and when applied.
- A later part can be split by itself.
- "Split recording" on such a meeting asks "Undo the earlier split?" with "Keep the parts" and "Undo split", also when the later parts were deleted.
- The notice of an applied split offers "Undo" for 8 seconds as well, but not when nothing changed, and it goes away when a recording starts.
- Undo first puts a later part that was split again together.

### Limits

- The plan refuses a meeting that is still being recorded or transcribed, a missing audio file, a one-line transcript and any cut that leaves under 60 seconds on a side unless `--force` is passed.
- A resumed meeting is refused, because its transcript holds every session and its recording holds one, so a cut would pair text with the wrong audio.
- So is a meeting whose recording is a resumed part without text, which `recordingHoldsTranscript` reads from the store.
- A transcript that fits neither clock is refused with the advice to transcribe the meeting again, for example when the meeting was recorded in another time zone.
- The second run is refused with the advice to wait.
- A split refuses to write a part or its backup copy over audio another meeting names, also when the name differs only in letter case or reaches the file through a link, and also the recording of an earlier session of a resumed meeting.
- Other cuts are refused with the cuts that stand.
- Undo is refused while a part is being recorded or transcribed, and when a part was resumed after the split, also without text, because that session stands nowhere else.
- `refuseUnsafeUndo` looks at the first part and every later part, those of an inner split included, before the first inner undo, so a refused undo changes nothing.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-split-service.swift` | Code | line 53: MeetingSplitPlan holds the cuts, segments, line counts and estimates |
| `native/sources/native-app/meeting-split-service.swift` | Code | line 70: MeetingSplitError carries each refusal with its fix sentence |
| `native/sources/native-app/meeting-split-service.swift` | Code | line 275: MeetingSplitService plans, dry runs, applies and records the undo |
| `native/sources/transcriber-core/meeting-split-speakers.swift` | Code | line 38: MeetingSplitPart names a part undo joins, and joinSplitSpeakers joins its names, rejections and people |
| `native/sources/transcriber-core/transcript-time-base.swift` | Code | line 12: TranscriptTimeBase tells whether the stamps show the time of day or count from the start of the audio |
| `native/sources/native-app/meeting-silence-scanner.swift` | Code | line 28: MeetingSilenceScanner proposes cuts at long quiet stretches |
| `native/sources/native-app/meeting-detail-chrome.swift` | Code | line 188: MeetingDetailActionLogic adds the Split recording action item |
| `native/sources/native-app/controller.swift` | Code | line 19384: applyMeetingSplit runs the service for the app action, after previewMeetingSplit, which offers the undo of an earlier split, and before undoMeetingSplit |
| `native/sources/transcriber-cli/cli.swift` | Code | line 995: MeetingsSplitCommand declares meetings split and its options |
| `native/sources/transcriber-cli/meetings-end-command.swift` | Code | MeetingsSplitRunner builds the payload for dry run and apply |
| `native/tests/transcriber-tests/meeting-split-service-tests.swift` | Test | Covers dry run, apply, backup, original kept, rejoin, second apply no-op, other cuts refused, a repeated silence request, a deleted later part, a later part that was split again, the names of the part files, a real export, boundary line, both time bases, no system route, the refusals, a failed undo record, edits during the cut, overlapping runs, a start that is one hour off, the refusal of a resumed meeting, a paused meeting, silence at the edges, the template layout, audio named in another case or through a link, the backup copy after undo, a leftover record, notes, names, rejections and people of later parts, names after a new pass, speakers that traded numbers beside a dominant one, a name corrected in a later part, cuts that are no clock time, undo and its refusals |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | Covers meetings signals and meetings split payload, refusal mapping and the command spec |

Origin: fork-added (call-end-detection)

### Related

- [Call-end detection](features--meeting-detection-call-end.md#call-end-detection) - Detects the end of each call source and splits at boundaries
- [Re-transcribe a recording](#re-transcribe-a-recording) - Runs the recording through transcription again
