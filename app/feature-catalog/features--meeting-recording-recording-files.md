---
title: "Skilled Transcriber app: Meeting recording, recording files"
description: "Feature catalog for the meeting recording category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "screen recording of a meeting"
  - "record screen"
  - "record meeting screen"
  - "meeting video"
  - "choose the screen to record"
  - "screen source picker"
  - "record screen"
  - "record a meeting window"
  - "save the meeting recording"
  - "save meeting recordings setting"
  - "keep meeting audio"
  - "discard meeting audio"
  - "recording file format"
  - "meeting recording format"
  - "m4a or wav"
  - "saved meeting audio format"
---

# Skilled Transcriber app: Meeting recording, recording files

[All features](feature-catalog.md) · [Screen recording of a meeting](#screen-recording-of-a-meeting) · [Choose the screen to record](#choose-the-screen-to-record) · [Keep meeting audio](#keep-meeting-audio) · [Recording file format](#recording-file-format)

---

## Screen recording of a meeting

Use this to save a video of what was on screen during a meeting. The meeting audio goes into the same file and the clip is stored with the meeting. You start it with "Record screen…" in the meeting view or the status bar menu and confirm a source.

### How it works

- `startMeetingScreenRecording` connects the meeting audio sink to `ScreenAudioRouter` through `setScreenAudioSink`, so the cleaned microphone and system samples reach `appendAudio` on `ScreenVideoRecorder`.
- `requestRecording` checks the Screen Recording permission and shows the source picker sheet titled "Record meeting screen".
- `start` writes an MP4 with `AVAssetWriter` and captures video only at a `minimumFrameInterval` of 1/15 second.
- The writer uses HEVC when `hasHardwareEncoder` finds a hardware encoder, otherwise H.264, with `AVVideoAverageBitRateKey` at 2_000_000 and `AVVideoMaxKeyFrameIntervalKey` at 30.
- `audioOutputSettings` writes AAC at 16 kHz mono and 32 kbps.
- `stop` drains the remaining audio and finishes the writer. On success it returns the clip duration.
- A pause closes the clip and a resume starts a new one, so a meeting can show several parts.
- Stopping the meeting stops the screen recording too.

### Limits

- `beginClip` refuses to record unless free space is above 2_000_000_000 bytes.
- When the drain stalls, the writer finishes without the audio that is left.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/screen-video-recorder.swift` | Code | line 15: ScreenVideoRecorder writes the screen video and the meeting audio |
| `native/sources/native-app/meeting-screen-recording-controller.swift` | Code | line 168: requestRecording runs the permission check and the source picker |
| `native/sources/native-app/controller.swift` | Code | line 10501: startMeetingScreenRecording connects the meeting audio sink |
| `native/sources/native-app/meeting-media-view.swift` | Code | line 197: MeetingScreenRecordingRow draws the running recording with Pause and Stop, and MeetingScreenVideoCard plays the clips of a finished meeting |
| `native/sources/native-app/meeting-session.swift` | Code | line 318: setScreenAudioSink forwards meeting samples to the video recorder |
| `native/sources/transcriber-core/meeting-video-audio.swift` | Code | line 27: MeetingVideoAudioBuffer mixes microphone and system samples |
| `native/tests/transcriber-tests/meeting-video-audio-tests.swift` | Test | Checks the timestamped mix in `MeetingVideoAudioBuffer` |

Origin: upstream

### Related

- [Choose the screen to record](#choose-the-screen-to-record) - Chooses the window or display to record
- [Keep meeting audio](#keep-meeting-audio) - Decides whether the recording is kept

---

## Choose the screen to record

Use this confirmation sheet to choose what the screen recording captures. A meeting screen recording starts only after you pick a window or a display in it. You meet the sheet after pressing "Record screen…" in a meeting that is already recording.

### How it works

#### Before the sheet

- `startMeetingScreenRecording` returns unless an active meeting session exists and is not paused.
- It asks for the window that presents the meeting and hands the work to `requestRecording`.
- `requestRecording` checks screen capture access and asks for it through `FeaturePermission` when the check fails.

#### The source list

- `requestRecording` reads the shareable content and builds one `MeetingScreenSource` per eligible window and per display.
- A window is listed when it belongs to another process, sits on the ordinary window layer, is larger than a minimum width and height and belongs to an app that runs with a regular activation policy.
- A display is listed with its width and height as subtitle.
- The sheet is titled "Record meeting screen" and holds `MeetingScreenSourcePicker`.

#### The picker

- The picker shows the heading "Choose what to record" and the segmented control "Source" with the choices "Windows" and "Entire displays".
- Each card renders a thumbnail through `SCScreenshotManager`.
- The toggle "Play ‘This meeting is being recorded’" arms a bundled announcement sound.
- "Cancel" passes no source, and "Record screen" stays disabled until a card is selected.
- A change of the segmented control clears the selection.

#### After the choice

- The filter and the source name are stored, and the announcement plays when the toggle is on.

### Limits

- `requestRecording` stops when a recording already runs, when preparation is in flight or when finalization is in flight.
- A card whose capture fails shows the label "Preview unavailable".
- An empty list shows the title "No windows to record" with the detail "Choose an entire display instead.".
- If the sound cannot play, a message asks the user to notify the participants by hand and the recording continues.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-screen-source-picker.swift` | Code | line 37: MeetingScreenSourcePicker lays out the source grid, the announcement toggle and the two buttons |
| `native/sources/native-app/meeting-screen-recording-controller.swift` | Code | line 168: requestRecording builds the sources and presents the sheet before any capture starts |
| `native/sources/native-app/controller.swift` | Code | line 10501: startMeetingScreenRecording checks the active meeting and starts the request |
| `native/sources/native-app/meeting-media-view.swift` | Code | line 197: MeetingScreenRecordingRow shows the progress of the choice and the "Review permissions" action |
| `native/tests/transcriber-tests/onboarding-redesign-tests.swift` | Test | `nothingToRecord` checks the empty-state title, detail and disabled action |
| `native/tests/transcriber-tests/setup-sheet-state-shots.swift` | Fixture | `64-screen-sources-empty`, `64b-screen-sources-windows` and `64c-screen-sources-preview-unavailable` render the empty, grid layout and unavailable-preview states |
| `native/tests/transcriber-tests/onboarding-flow-tests.swift` | Test | `sourcePickerStartsOnTheSheetInset` checks the grid inset and primary title ink |

Origin: upstream

### Related

- [Screen recording of a meeting](#screen-recording-of-a-meeting)
- [Start and stop a meeting recording](features--meeting-recording-recording-control.md#start-and-stop-a-meeting-recording)

---

## Keep meeting audio

Use this setting to choose what happens to the audio of a meeting when it ends: dropped, kept without a question or kept after an answer. You find it in Settings as the "Keep meeting audio" menu and at the end of a meeting as the alert "Keep meeting audio?".

### How it works

#### The setting and the file while the meeting runs

- `meetingRecordingSavePolicy` holds the choice and starts as `.never`.
- The setting offers "Never", "Ask every time" and "Always". It decides what is kept, not what is written.
- In every meeting `setupRetainedRecordingWriterIfNeeded` opens a `MeetingRecordingWriter`, which writes the cleaned microphone audio and the system audio into a WAV file while the meeting runs.
- With `.always` or `.prompt` that file grows in `meeting-recordings` inside the support folder, with a small recovery reference beside it that names its meeting.
- With `.never` it is a temporary file, kept because `keepsRecordingForFinalPass` is on, so a final model that is chosen later can still read the audio.
- In an In person stretch the microphone audio goes to disk as it arrives, because no call audio comes to wait for.

#### At the stop

- When the session stops, `shouldRetainMeetingRecording` turns the policy and the state of that file into an answer.
- `.never` keeps nothing: the temporary file is removed after Stop, or after the final pass when one runs.
- `.always` keeps the file.
- `.prompt` calls `promptToSaveMeetingRecording`, which shows the alert "Keep meeting audio?" with the buttons "Keep Audio" and "Don't Keep Audio" and returns the first button as a keep.
- When the meeting has a screen recording, `.prompt` keeps the audio without the alert.
- The alert says that the notes and the transcript are saved either way.

#### After a keep or discard answer

- A keep answer reaches `persistTemporaryRecordingAsync`.
- With the WAV format the file stays where it grew.
- With M4A that function encodes a copy in the temporary folder, moves it into `meeting-recordings` with its own reference and only then deletes the WAV file.
- The extension follows `resolvedMeetingRecordingFileFormat`, the value of the "Recording format" setting.
- The saved path is attached to the meeting.
- A discard answer removes the file and its reference, unless a final pass still has to read it. That pass keeps the audio in a private temporary folder until it is done.

#### Deleting a saved meeting

- Deleting a saved meeting commits the row tombstone and queues its recording paths in one transaction, then removes each file and its waveform cache.
- A recording that another meeting shares stays until no live meeting names it.

#### Sleep, resume and a held refusal

- A recording that the sleep of the Mac stopped is saved first and the alert comes after the wake.
- "Don't Keep Audio" then goes through `removeRefusedMeetingRecording`. It deletes the saved file and puts the recording of an earlier session back on the row of a resumed meeting.
- A required final pass that failed or still waits gets a private copy first through `releaseFinalPass`.
- The pass still looks up its place in the transcript by the saved recording, so its text replaces the live text.
- While a pass over the recording runs, or while the meeting records again, `settleMeetingRecordingDecision` holds the refusal and tries every three seconds until the audio is free.
- Until then the recording stays playable.
- When a resumed session saved a newer recording by then, only the refused file and its entry in the list of sessions go.
- When the app quits first, the next launch asks again.
- The question stays in a small recovery file beside the audio. `recoverRetainedMeetingRecordings` accepts it when the library names that audio for the meeting, or when the meeting still has the start time in that file.

#### Disk space

- Every live audio file goes through `WavRecordingFile`.
- A write that fails, most often because the disk is full, ends that file only: the audio written before it stays, the microphones and the live text go on, and the meeting page and the floating transcript show one line about it.
- `MeetingRecordingDiskSpace` looks at the free space when a meeting starts and once a minute, and the same line warns below 1 GB and goes away at the first look that finds 1.2 GB again.

#### After a crash

- A crash, a force quit or a power loss leaves the WAV file and its reference.
- At the next launch `recoverRetainedMeetingRecordings` repairs the header and attaches the file to its meeting.
- With Always that is all. With any other setting it then asks "Keep meeting audio?", and only "Don't Keep Audio" deletes the file.
- Never asks too, because the recording began under a setting that may keep it.
- The answer holds, so no later launch asks again.
- A recovered file stays WAV whatever the format setting says.
- The interrupted part of a resumed meeting stays a file of its own, because a second pass takes a recording for one session.
- When the live transcript has text of that part, the meeting plays it and lists the earlier recording. Without such text the meeting plays the earlier recording and lists the part.
- The rate and the channels of the two files do not matter, so an imported recording works too.
- The end of the resume stores in `meeting_recording_text` which session each file holds.
- A step that fails, for example because the disk is full, leaves the file and its reference for the next launch. That holds as well for a recording that could not be saved at Stop.
- The stop stores which session such a file holds, because the launch that attaches it no longer knows.
- When the stop itself fails, the live text is saved as after a crash. Without live text the draft of the meeting stays for its audio.
- A file without any sound is removed, and so is a waiting file whose meeting was deleted, unless another meeting plays it.
- Quit Anyway during a recording flushes queued microphone audio and the echo canceller into the file, closes it and leaves the meeting as a crash does, so the next launch handles it the same way.
- If the recordings folder cannot be written when a meeting starts, the recording grows in the temporary folder instead, and a crash then takes it.

### Limits

- When no window is free for the alert, the recording is kept and a line goes to stderr.
- When the M4A copy fails, for example on a full disk, the WAV file is the saved recording.
- A file that cannot be removed stays queued for the next launch or for clearing meeting history, and the app shows "Some meeting files are left" with the reason.
- Text that comes from recorded chunks can still miss a part while there is no room.
- Only the last frames before a power loss can be missing.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 2260: meetingRecordingSavePolicy stores the choice and defaults to never |
| `native/sources/native-app/settings-definitions.swift` | Code | line 148: settingsDefinitions declares the `recording_policy` menu behind the "Keep meeting audio" row |
| `native/sources/native-app/controller.swift` | Code | line 13499: shouldRetainMeetingRecording maps the policy and the file state to a keep or discard answer |
| `native/sources/native-app/meeting-session.swift` | Code | line 2060: setupRetainedRecordingWriterIfNeeded opens the temporary track, with never as well when a final pass can still need it |
| `native/sources/native-app/meeting-recording-writer.swift` | Code | line 291: persistTemporaryRecordingAsync validates the temporary audio and writes the recording file |
| `native/tests/transcriber-tests/meeting-crash-recovery-tests.swift` | Test | Leaves half written recordings behind and checks what the next launch attaches, asks, lists, keeps and deletes |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Test | Calls `shouldRetainMeetingRecording` for the `prompt` and `never` policies and sets `meetingRecordingSavePolicy` before a stop |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks the default of `meetingRecordingSavePolicy` and its round trip through the stored config |

Origin: upstream

### Related

- [Recording file format](#recording-file-format)
- [Discard a recording](features--meeting-recording-recording-control.md#discard-a-recording)

---

## Recording file format

Use this setting to pick the audio file type of a meeting recording saved to disk. You set it in the "Meetings" pane of Settings, under the "Recording" group.

### How it works

#### The setting

- `MeetingRecordingFileFormat` has the cases `m4a` and `wav`. The menu labels are "M4A (AAC, smaller)" and "WAV (lossless)".
- In this fork the default is WAV (lossless), and a saved recording keeps the microphone and the system audio on separate channels. M4A still takes less space.
- The choice is stored in `meetingRecordingFileFormat` and read back as `resolvedMeetingRecordingFileFormat`.
- A new config saves `wav`, and an unknown stored value falls back to `wav`. A config that stores `m4a` keeps it.

#### The two-channel file

- While a meeting runs, `MeetingRecordingWriter(channels: 2)` in `meeting-session.swift` writes the microphone to channel 0 and the system audio to channel 1.
- `writeMixedSamples` interleaves the two sides instead of averaging them.
- When one side runs five seconds ahead, silence stands in for the other, so an in-person meeting is written while it runs. `appendGap` adds silence for time a source did not deliver.
- `WavWriter.header(dataSize:channels:)` writes the channel count into the format chunk.
- `repairIncrementalWAV` reads that count, cuts the file to whole frames of two bytes per channel and rewrites the header.

#### At the stop

- At stop, `persistTemporaryRecordingAsync` repairs the incremental WAV header and validates the file.
- It publishes the result into `meeting-recordings` under the support folder with a name built from the start time and the meeting title.
- For `wav` the repaired file moves into place. For `m4a` the file is transcoded with `transcodeWAVToM4AAsync`.
- `applicableAACBitRates` asks the encoder for the rates it accepts, and `aacBitRate` asks for 64 kbps per channel and takes the highest listed rate at or below it.
- At 16 kHz the encoder tops out at 48 kbps per channel, so a two-channel file gets 96 kbps.

#### Reading the file back

- An older one-channel recording still transcribes. `RecordingAudioWindowReader` writes mono chunks and averages all channels or narrows to a chosen one.
- `DiarizationPCMWindowReader` averages or picks a channel before it resamples.
- In headphones a two-channel recording plays the microphone on the left and the system audio on the right.

### Limits

- The row appears only when "Keep meeting audio" is not "Never".
- If the explicit encode fails, the export falls back to the `AVAssetExportPresetAppleM4A` preset and removes the temporary WAV once a file is written.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-recording-writer.swift` | Code | line 83: MeetingRecordingFileFormat declares the saved audio formats |
| `native/sources/native-app/meeting-recording-writer.swift` | Code | line 105: resolved falls back to WAV for an unknown value |
| `native/sources/native-app/meeting-recording-writer.swift` | Code | line 291: persistTemporaryRecordingAsync repairs the WAV and writes the chosen format |
| `native/sources/native-app/meeting-recording-writer.swift` | Code | line 397: writeMixedSamples interleaves the microphone and the system side for two channels |
| `native/sources/native-app/meeting-recording-writer.swift` | Code | line 462: targetAACBitRatePerChannel asks for 64 kbps per channel |
| `native/sources/native-app/meeting-recording-writer.swift` | Code | line 540: transcodeWAVToM4AAsync falls back to the preset export |
| `native/sources/native-app/wav-writer.swift` | Code | line 14: header writes the channel count into the format chunk |
| `native/sources/native-app/wav-writer.swift` | Code | line 42: repairIncrementalWAV keeps whole frames of the declared channels |
| `native/sources/native-app/meeting-session.swift` | Code | line 324: MeetingRecordingWriter opens the retained writer with two channels |
| `native/sources/native-app/meeting-recording-transcriber.swift` | Code | line 16: RecordingAudioWindowReader writes mono chunks from a stereo or mono file |
| `native/sources/native-app/meeting-recording-transcriber.swift` | Code | line 133: DiarizationPCMWindowReader averages or picks a channel before resampling |
| `native/sources/native-app/models.swift` | Code | line 2277: meetingRecordingFileFormat stores the choice and defaults to wav |
| `native/sources/native-app/models.swift` | Code | line 3084: resolvedMeetingRecordingFileFormat resolves the stored value |
| `native/sources/native-app/settings-definitions.swift` | Code | line 654: recording_format exposes the format menu |
| `native/sources/native-app/settings-view.swift` | Code | line 3441: settingsRow renders the "Recording format" menu |
| `native/sources/native-app/controller.swift` | Code | line 13464: persistTemporaryRecordingAsync receives the resolved format on the stop path |
| `native/tests/transcriber-tests/wav-writer-channel-tests.swift` | Test | Checks the stereo header and that repair keeps only whole stereo frames |
| `native/tests/transcriber-tests/meeting-recording-stereo-writer-tests.swift` | Test | Checks the interleave, the pause padding, the mono average and the stereo file |
| `native/tests/transcriber-tests/meeting-recording-aac-bitrate-tests.swift` | Test | Checks the chosen AAC rates and the two-channel M4A |
| `native/tests/transcriber-tests/meeting-recording-format-default-tests.swift` | Test | Checks the WAV default, a stored M4A choice and the round trip |
| `native/tests/transcriber-tests/meeting-recording-channel-tests.swift` | Test | Checks the mono chunk reader and the diarization reader for a chosen channel |
| `native/tests/transcriber-tests/meeting-recording-writer-tests.swift` | Test | Checks that a WAV publication repairs the header and keeps invalid sources |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks the stored format and the resolved fallback |

Origin: fork-changed (two-channel-recording)

### Related

- [Keep meeting audio](#keep-meeting-audio)
- [Discard a recording](features--meeting-recording-recording-control.md#discard-a-recording)
- [Re-transcribe a recording](features--meetings-library-processing.md#re-transcribe-a-recording) - Re-transcribe a recording reads a saved two-channel file
