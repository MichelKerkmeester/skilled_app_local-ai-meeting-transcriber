---
title: "Skilled Transcriber app: MEETING RECORDING"
description: "Feature catalog for the MEETING RECORDING category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "speaker labels"
  - "who spoke in the transcript"
  - "speaker attribution"
  - "local speaker label"
  - "identify in-room speakers"
  - "diarize the microphone"
  - "local speaker labels"
  - "in-person meeting speakers"
  - "speaker labeling failure signal"
  - "system diarization failed"
  - "meeting diarization failure log"
  - "why are all speakers labelled others"
  - "voice memory"
  - "remember voices"
  - "keep voice samples per speaker"
  - "voice samples after a meeting"
  - "automatic speaker naming"
  - "name speakers automatically"
  - "speaker matched by voice"
  - "voice match at stop"
---

# Skilled Transcriber app: MEETING RECORDING

## Speaker labels

The meeting transcript puts a speaker label at the start of every line so a reader can tell who spoke.

A user reads the labels in the transcript of a meeting. The labels come from the diarizer that runs on the captured audio.

### How It Works

`TranscriptFormatter` builds a label map from the diarization segments in first-appearance order with the prefix "Speaker", so the voices of the call read "Speaker 1" and "Speaker 2". A system audio segment with no diarization to match takes the label "Others", or the label of the only speaker when the map holds one. Microphone segments take the label "You" unless `SpeakerAttribution.localDiarization` finds more than one significant in-room voice. In that case the microphone labels use the prefix "Local speaker" and read "Local speaker 1" and "Local speaker 2". Each transcript line carries the time of day and the speaker label before the text. The meeting screen reads those lines through `TranscriptChatMessage` and `TranscriptTurns`. Numbered Speaker N and Local speaker N chips show the assigned name and open the person picker. You, Others, Multiple speakers, Unknown speaker and channel, group or other unnumbered fallback labels stay quiet text without opening the picker, matching `SpeakerNameLayer.isGenericSpeakerLabel` and `MeetingSpeakerChip.isAssignable`. The stored transcript keeps its "Speaker 1" and "Local speaker 1" labels, and the assigned names appear on copy, on export and in the raw-transcript notes.

`SpeakerAttribution.speakerID` matches a recognized segment to the diarized speaker with the largest total time overlap. When the segment overlaps no diarized speech, the nearest diarized speaker counts if the gap is within `nearestSpeakerMaxGapSeconds`. `significantSpeakerIDs` keeps only the voices that spoke at least `minimumLocalSpeakerSeconds`, so a brief remark does not split the microphone channel into speakers. `TranscriptReconciler` asks the same question before it merges microphone turns, so turns from two local speakers stay on separate lines.

`TranscriptFormatter` also has a conservative mode. In that mode a segment that spans several diarized speakers takes the label "Multiple speakers", and a segment with no match takes "Unknown speaker". `AudioFileImportController` passes the conservative mode when it builds the transcript of an imported file.

The "You" fallback is what made microphone bleed read as the local user. `TranscriptReconciler` now calls `MicrophoneBleedFilter` before formatting, so a microphone sentence that repeats the system route in the padded window is dropped before attribution. A microphone sentence that survives keeps its local speaker label or falls back to "You".

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/speaker-attribution.swift` | Shared | line 11: SpeakerAttribution matches a recognized segment to a diarized speaker and decides when the microphone channel holds several voices |
| `native/sources/native-app/transcript-formatter.swift` | Shared | line 11: TranscriptFormatter turns diarizer IDs into the labels written on each transcript line |
| `native/sources/native-app/transcript-reconciler.swift` | Shared | line 26: TranscriptReconciler keeps microphone turns apart when the local speaker changes |
| `native/sources/native-app/meeting-transcript-view.swift` | Handler | line 13: TranscriptChatMessage splits each stored line into the speaker and the text the meeting screen shows |
| `native/sources/native-app/meeting-speaker-assignment-view.swift` | Handler | `MeetingSpeakerChip.isAssignable` opens the person picker only for numbered speaker labels |
| `native/sources/transcriber-core/speaker-name-layer.swift` | Shared | `SpeakerNameLayer.isGenericSpeakerLabel` accepts numbered Speaker N and Local speaker N labels only |
| `native/sources/native-app/audio-file-import-controller.swift` | Handler | Passes the conservative attribution mode when it builds the transcript of an imported file |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-attribution-tests.swift` | Automated test | Names `SpeakerAttribution` in overlap, tie, nearest speaker and significant speaker checks |
| `native/tests/transcriber-tests/transcript-formatter-tests.swift` | Automated test | Names `TranscriptFormatter` and checks the "Speaker 1", "You" and "Others" labels |
| `native/tests/transcriber-tests/transcript-reconciler-tests.swift` | Automated test | Names `TranscriptReconciler` and checks that local speaker turns keep separate labels |

### Related

- Origin: fork-changed (speaker-identification)
- [Identify in-room speakers](#identify-in-room-speakers)
- [Import an audio file](features--meeting-recording-meeting-lifecycle.md#import-an-audio-file)
- [Name a speaker](features--meetings-library-speaker-names.md#name-a-speaker) - Assign a person to a speaker label

## Identify in-room speakers

With the option on, a meeting recording diarizes the microphone track so the transcript can name each person in the room.

The user turns it on with the "Identify in-room speakers" toggle in Settings. It applies to meetings that record the microphone while several people sit in the same room.

### How It Works

The toggle is declared as `diarize_microphone` and writes `diarizeMicrophoneAudio`. When the flag is set, `setupMicDiarizationRecorderIfNeeded` opens a `PCMChunkRecorder` for a whole-meeting copy of the cleaned microphone audio, and `appendCleanedMicSamplesOnQueue` appends every cleaned block to it. When the flag is off, no such track exists.

After capture stops, a session with that track reports the `diarizingSpeakers` stage, which the status item shows as "Identifying Speakers". `diarizeRecordedAudioWithPrints` reads the track window by window through `RecordedAudioDiarizationSession` and returns the `TimedSpeakerSegment` values. It also returns one voice print per local speaker. The session keeps the segments as `micDiarizationSegments` and the prints as `micSpeakerPrints`, and passes only the segments into the transcript reconciliation. With voice memory on, the stop naming pass (`SpeakerStopNaming.captureThenName`) writes nothing. It only previews in the summary transcript the names these prints would produce. Once the meeting row has been saved, `captureSpeakerIdentity` calls `SpeakerIdentityCapture.capture`, which stores each print as the voice sample of its `Local speaker` label and its name assignments, so a matched name can sit on that label.

A failed diarization run keeps the single microphone speaker and writes the reason to stderr. The same happens when the diarizer is unavailable, because `diarizeRecordedAudio` throws `DiarizerError` in that case. When several voices remain, `TranscriptFormatter` labels the microphone lines "Local speaker 1" and onward. The meeting diagnostics record the segment count, the speaker counts and the error when meeting diagnostics are enabled.

An In person capture resolves `MeetingMicDiarizationResolution` with microphone diarization on for that meeting only, even when the stored global toggle is off. The stored global setting is unchanged, and the diagnostics record `micDiarizationDefaultApplied` when the per-meeting default was applied. Live meetings keep the stored toggle as it is.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2282: diarizeMicrophoneAudio holds the setting and is decoded from `diarize_microphone_audio` |
| `native/sources/native-app/settings-definitions.swift` | Handler | line 148: settingsDefinitions declares the "Identify in-room speakers" toggle |
| `native/sources/native-app/meeting-session.swift` | Handler | line 201: MeetingMicDiarizationResolution turns microphone diarization on for an In person capture without changing the stored toggle |
| `native/sources/native-app/meeting-session.swift` | Handler | line 2190: setupMicDiarizationRecorderIfNeeded opens the whole-meeting microphone track |
| `native/sources/native-app/meeting-session.swift` | Handler | line 1553: diarizeRecordedAudioWithPrints returns the local speaker prints the session keeps as `micSpeakerPrints` |
| `native/sources/native-app/transcription-runtime.swift` | Shared | line 1866: diarizeRecordedAudio runs the diarizer over a recorded file and returns the speaker segments, and diarizeRecordedAudioWithPrints also returns one voice print per speaker |
| `native/sources/native-app/meeting-recording-transcriber.swift` | Shared | line 147: RecordedAudioDiarizationSession feeds the diarizer one audio window at a time |
| `native/sources/native-app/pcm-chunk-recorder.swift` | Shared | line 8: PCMChunkRecorder writes the whole-meeting microphone track to disk |
| `native/sources/native-app/transcript-formatter.swift` | Shared | Puts the "Local speaker" labels on the microphone lines |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-microphone-delivery-tests.swift` | Automated test | Turns `diarizeMicrophoneAudio` on and reads `testingMicDiarizationFileURL` while capture runs |
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks the default of `diarizeMicrophoneAudio` and its round trip through the stored key |

### Related

- Origin: fork-changed (speaker-identification)
- [Speaker labels](#speaker-labels)
- [Meeting microphone capture](features--meeting-recording-audio-capture.md#meeting-microphone-capture)
- [Voice samples of a person](features--meetings-library-people.md#voice-samples-of-a-person) - Keep a voice sample for each speaker

## Speaker labeling failure signal

When speaker labeling of the system audio fails, the meeting writes the reason to stderr and appends it to a log file in the support folder.

In this fork, a failure of system audio speaker labeling is written to stderr and to a log file. A user sees the effect in the transcript of that meeting, where the remote lines keep the label "Others".

### How It Works

After capture stops, the meeting session hands the system audio file to `diarizeSystemAudioWithPrints`. When that call throws, the session writes `[meeting] system diarization failed: ` with the privacy description of the error to stderr and calls `MeetingSessionDiagnostics.recordSystemDiarizationFailure`. With no diarization segments the transcript formatter labels every remote line "Others", so the stderr line and the log line are the only traces of the reason.

`recordSystemDiarizationFailure` flattens a multi-line description into one line, prefixes the ISO 8601 time and the text `system diarization failed: `, and appends the line to `meeting-diarization-failures.log` in the support folder. `systemDiarizationFailureLogName` holds that file name and `AppIdentity.supportDirectoryURL` is the default folder. The function creates the folder and the file when they are missing. When the log passes 1 MiB, it moves to `meeting-diarization-failures.log.1` and one older generation is kept.

The diagnostics bundle is written only when its flag file exists, so this log file carries the reason by default. When the append itself fails, the function writes `[meeting] diarization failure log write failed: ` with the reason to stderr and returns without a crash.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/system-diarization-failure-log.swift` | Shared | `recordSystemDiarizationFailure` writes one timestamped line for a failed system speaker labeling run and rotates the log past 1 MiB |
| `native/sources/native-app/meeting-session.swift` | Handler | Reports the system speaker labeling failure and passes it to the recorder |
| `native/sources/native-app/meeting-session-diagnostics.swift` | Shared | line 173: MeetingSessionDiagnostics carries the failure log helper as an extension |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-session-diagnostics-tests.swift` | Automated test | Calls `recordSystemDiarizationFailure` with a temporary folder and checks the written line, its order and the rotation at 1 MiB |

### Related

- Origin: fork-added (system-diarization-failure-signal)
- [Speaker labels](#speaker-labels)
- [Identify in-room speakers](#identify-in-room-speakers)

## Voice memory

The app keeps one voice sample per speaker of a finished meeting in local tables so it can recognize those voices later.

A user meets it in Settings on the "Meetings" pane, in the "Transcription" section, as the row "Remember voices" with the description "Keeps one voice sample per speaker on this Mac to recognize people later." The row shows a switch that starts on. A voice request answers with "Voice memory can only be changed manually in Settings."

### How It Works

#### What gets a sample

Once the meeting row exists, `captureSpeakerIdentity` hands the diarized voices of the meeting to `SpeakerIdentityCapture.capture`. A voice becomes one sample only when the saved transcript shows its label. The system audio voices take the transcript labels "Speaker 1", "Speaker 2" and so on. An imported file stores its samples on the "mixed" route and labels them the same way. The microphone route stores a sample only when the room held several local voices, and those labels read "Local speaker 1" and "Local speaker 2". A label that stands for a channel or a group never gets a sample. Those labels are "You", "Others", "Local speaker", "Multiple speakers" and "Unknown speaker". One label holds one sample, a label that already holds a sample the user confirmed is left alone, and a vector that is empty or unusable is never written. A capture writes every sample unconfirmed and with no person. Only a sample that the user confirmed is used to recognize a voice.

#### A resumed meeting

A resumed meeting stores samples only for the labels its own session shows. Each session numbers its speakers from one, so the stop step compares the new voices with the stored samples and keeps an earlier label for a new voice only when the match reaches the automatic floor. When more than one earlier label could take it, the best one must also lead the next by the margin. Every other new label takes a number past the ones the earlier transcript uses. The new samples are then written against the labels the joined transcript shows, and a label the user confirmed keeps its sample untouched. With the switch off the join still happens but no voices are compared.

#### Writing and removing

The stop step writes nothing. It reads the stored samples and shows the names a save would apply in the summary. The samples and the matched names land in one transaction once the meeting row is saved, so a failure stores neither. A failed save of a new meeting leaves no speaker row at all. A failed save of a resumed meeting leaves the rows it already had. Deleting a meeting removes its samples, its name rows, its rejections and its dropped names. Clearing the meeting history takes those rows from every meeting and the merge journal that deleting one meeting leaves behind.

#### Where the voices stay

The samples live in the local tables alone. They never enter the iCloud sync record of a meeting, a markdown export, the CLI output, the summary prompt or the insights payload. The stored transcript of a meeting carries speaker labels and no voice data.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/speaker-identity-capture.swift` | Shared | line 37: SpeakerIdentityCapture picks the labels of a finished meeting that get a sample and writes them with the names they match |
| `native/sources/native-app/speaker-print-accumulator.swift` | Shared | line 12: SpeakerPrintAccumulator folds the diarized segments of one voice into a single centroid with its longest span |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 394: insertSpeakerCapture writes the samples and the names in one transaction and skips a vector that cannot describe a voice |
| `native/sources/native-app/controller.swift` | Handler | line 13159: captureSpeakerIdentity runs the capture once the meeting row is saved |
| `native/sources/native-app/speaker-stop-naming.swift` | Shared | line 21: captureThenName shows the names a save would apply and writes nothing |
| `native/sources/native-app/speaker-resume-labels.swift` | Shared | line 24: setApart moves the labels of a resumed session past the earlier ones and keeps an earlier label only for a voice that matches |
| `native/sources/native-app/audio-file-import-controller.swift` | Handler | Captures the voices of an imported file on the "mixed" route after the import saves the meeting |
| `native/sources/native-app/settings-view.swift` | Handler | line 1268: duringMeetingSettingsSection holds the "Remember voices" row and its description |
| `native/sources/native-app/settings-definitions.swift` | Shared | Defines the "speaker_voice_memory" setting with its two choices and the manual-only restriction |
| `native/sources/native-app/models.swift` | Shared | line 2436: speakerVoiceMemoryEnabled is the stored switch and starts at true |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 4430: deleteMeeting drops the speaker rows of one meeting, and clearMeetings at line 4602 drops the speaker rows of every meeting |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-identity-capture-tests.swift` | Automated test | Checks that a stored label matches the transcript, that a label the transcript does not show is dropped, that a switch set to off stores nothing and that an import stores on the "mixed" route |
| `native/tests/transcriber-tests/speaker-print-accumulator-tests.swift` | Automated test | Checks that speech time weights the centroid, that a segment crossing the window keeps only its clipped seconds, that an invalid vector is skipped and counted, and that a long meeting still keeps one entry per voice |
| `native/tests/transcriber-tests/speaker-identity-store-tests.swift` | Automated test | Checks that a sample reads back with its label and vector, that deleting a meeting drops its rows, that clearing the meetings drops every row and that a discarded batch removes only its own rows |
| `native/tests/transcriber-tests/speaker-identity-privacy-tests.swift` | Automated test | Checks that the sync record, the markdown export, the CLI output, the summary prompt and the insights payload carry no vector bytes and no field name of the samples |
| `native/tests/transcriber-tests/speaker-identity-settings-tests.swift` | Automated test | Checks that a fresh config remembers voices, that a config written without the key reads as on and that a voice request cannot flip the switch |
| `native/tests/transcriber-tests/speaker-stop-save-failure-tests.swift` | Automated test | Checks that a failed save of a new meeting stores no speaker row and that a failed save of a resumed meeting keeps the rows it had |

### Related

- Origin: fork-added (speaker-identification)
- [Automatic speaker naming](#automatic-speaker-naming) - A name follows a stored sample only when the voice matches
- [Import an audio file](features--meeting-recording-meeting-lifecycle.md#import-an-audio-file) - The import that stores its voices on the "mixed" route
- [Voice samples of a person](features--meetings-library-people.md#voice-samples-of-a-person) - The samples that one person holds

## Automatic speaker naming

A finished meeting or an imported audio file names a speaker label after the person whose confirmed voice the label matches.

A user meets it in the transcript of a finished meeting and in the Settings switch "Name speakers automatically".

### How It Works

A saved meeting runs the pass at stop before its summary. An imported audio file matches its labels for the summary before its meeting is saved, and it stores the samples and names once the meeting is saved. The saved transcript keeps its generic labels. The pass runs only while the "Remember voices" switch is on. A label needs at least 3 seconds of speech to be considered. A confirmed sample counts only when its own label carried at least 10 seconds of speech. The app config sets the suggest floor at 0.50, the automatic floor at 0.60 and the margin at 0.05. The "Name speakers automatically" switch in Settings decides whether a label at or above the automatic floor takes the name or waits as a suggestion. A lead of less than the margin over the runner up leaves the label unnamed.

One person may name only one label, so the strongest claim wins and the other labels of that person stay unnamed. A person already fixed to a label of the meeting is not proposed for a second one. A new pass skips a label that holds a locked name. An automatic write never changes a locked row. A failing store never blocks the meeting or its summary. A person the user rejected for a label is never proposed for that label again.

The labels "You", "Others", "Local speaker", "Multiple speakers" and "Unknown speaker" are never named. Only a confirmed name teaches. A capture stores every print unconfirmed and without a person, so a label enters the samples of a person only after a user confirms that name for it. A name that waits as a suggestion leaves the transcript on its generic label.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/speaker-voiceprint-matcher.swift` | Shared | line 32: SpeakerVoiceprintMatcher scores each label against the confirmed samples and returns no name, a suggestion or an automatic name |
| `native/sources/transcriber-core/speaker-voiceprint-matcher.swift` | Shared | line 106: `reservedLabels` holds the labels that are never named |
| `native/sources/native-app/speaker-identity-capture.swift` | Shared | line 95: `thresholds(from:)` copies the floors and the margin from the app config into the matcher |
| `native/sources/native-app/speaker-stop-naming.swift` | Shared | line 21: `captureThenName` runs the naming pass of a stopped meeting and renders the names into the transcript the summary reads |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | `personVoiceSamples` returns confirmed samples only. `writeSpeakerAssignment` leaves a locked row alone for an automatic write |
| `native/sources/native-app/models.swift` | Shared | line 2563: `speakerSuggestSimilarity` holds the default suggest floor beside the other voice defaults |
| `native/sources/native-app/settings-definitions.swift` | Handler | Carries the "Name speakers automatically" switch with the setting id "speaker_auto_naming" |
| `native/sources/native-app/audio-file-import-controller.swift` | Handler | line 145: `importAudioFile` names the labels of an import in the summary and stores the prints of the saved meeting |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-voiceprint-matcher-tests.swift` | Automated test | Names `SpeakerVoiceprintMatcher` and checks the suggest floor, the automatic floor, the margin, a rejection, a locked label, a reserved label and the one person per label rule |
| `native/tests/transcriber-tests/speaker-stop-naming-tests.swift` | Automated test | Names `SpeakerStopNaming` and checks the name a save applies, voice memory off, automatic naming off, a failing store and the import preview |
| `native/tests/transcriber-tests/speaker-capture-confirmed-sample-tests.swift` | Automated test | Checks that a capture keeps a confirmed sample on its label and stores the labels beside it |
| `native/tests/transcriber-tests/speaker-naming-rule-tests.swift` | Automated test | Checks the reserved local speaker label and the label reading of a transcript that carries carriage returns |

### Related

- Origin: fork-added (speaker-identification)
- [Voice memory](#voice-memory) - The stored voices this pass matches against
- [Speaker name suggestions](features--meetings-library-speaker-names.md#speaker-name-suggestions) - The proposals a match leaves for review
- [Name a speaker](features--meetings-library-speaker-names.md#name-a-speaker) - Confirms the name that teaches a voice
