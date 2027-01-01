---
title: "Skilled Transcriber app: MEETING RECORDING"
description: "Feature catalog for the MEETING RECORDING category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meeting microphone capture"
  - "meeting microphone"
  - "record the microphone in a meeting"
  - "automatic microphone"
  - "system audio capture"
  - "system audio recorder"
  - "record other participants"
  - "screen audio capture"
  - "core audio tap capture"
  - "core audio tap"
  - "process tap"
  - "system audio recording permission"
  - "echo cancellation"
  - "remove speaker echo from the microphone"
  - "acoustic echo cancellation"
  - "neural aec"
  - "microphone bleed filter"
  - "you line duplicate of system audio"
  - "speaker bleed transcript"
  - "repair transcript"
  - "bleed filter"
  - "microphone bleed repair"
  - "chunk cut waits for the speech end"
  - "forced chunk rotation"
  - "maximum chunk duration"
  - "streaming vad chunk boundary"
  - "microphone recovery"
  - "microphone audio missing"
  - "microphone capture degraded"
  - "no microphone samples"
---

# Skilled Transcriber app: MEETING RECORDING

## Meeting microphone capture

Skilled Transcriber records the meeting microphone on its own capture graph and follows the input route while the meeting runs.

The "Microphone" row in the "During a meeting" section of the Meetings settings pane chooses the input. "Automatic" follows the system default input.

### How It Works

The controller installs a `RouteAwareMeetingMicRecorder` for the meeting and assigns the input route before capture starts. During the recording the recorder keeps a capture graph for that input and forwards blocks of `MicrophoneCaptureAudio` through `onRawPCMSamples`.

With "Automatic" the recorder follows the system default input through `StreamingMicRecorder`. A chosen device uses `AudioQueueInputRecorder` and falls back to `StreamingMicRecorder` through `FallbackStreamingDictationRecorder`. A change to the row applies to the running meeting and to later meetings.

When the system default input moves during a live recording, the recorder prepares a replacement graph and promotes it after the new graph starts and produces audio. A replacement that produces no audio within the `handoffTimeout` of 5 seconds fails with "The selected microphone did not produce audio." and the current route keeps recording.

On Stop the capture lifecycle freezes a native drain range before it invalidates the recorder. The automatic recorder keeps tap admission open while that frozen range exists, so the last native buffer captured inside it reaches the recorded file and a buffer outside it is refused. Native teardown closes admission once the engine stops. A route handoff and a reused recorder keep their existing admission rules.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-mic-recording.swift` | Shared | line 50: MeetingMicRecording declares the recorder contract the session uses |
| `native/sources/native-app/meeting-mic-recording.swift` | Shared | line 209: RouteAwareMeetingMicRecorder builds the graph for the chosen input and swaps it on route changes |
| `native/sources/native-app/controller.swift` | Handler | line 11277: installMeetingCapture creates the recorder and assigns the meeting input route |
| `native/sources/native-app/settings-view.swift` | Handler | Renders the "Microphone" row in the "During a meeting" section of the Meetings settings pane with its "Automatic" choice |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/route-aware-meeting-mic-recorder-tests.swift` | Automated test | Exercises route handoffs and promotion on `RouteAwareMeetingMicRecorder` |
| `native/tests/transcriber-tests/meeting-capture-lifecycle-tests.swift` | Automated test | Runs a `RouteAwareMeetingMicRecorder` through pause and stop under the lifecycle |

### Related

- Origin: upstream
- [Start and stop a meeting recording](features--meeting-recording-recording-control.md#start-and-stop-a-meeting-recording) - Starts and stops the meeting capture
- [Microphone recovery](#microphone-recovery) - Recovers a microphone that stops delivering audio

## System audio capture

Skilled Transcriber captures the audio that other apps play and adds it to the meeting as the system audio track.

`MeetingSession` creates this backend when `useCoreAudioTap` is false. With the default configuration the Core Audio tap backend records system audio instead.

### How It Works

`SystemAudioRecorder` opens a temporary WAV file in the `transcriber-system-audio` directory through `start` and starts an `SCStream` on the first display. The recorder registers an audio output only. `capturesAudio` is true, `minimumFrameInterval` is one frame per second and the configuration sets `width` and `height` to 2.

`sampleRate` sets the stream to 16 kHz and `channels` sets mono output. `excludesCurrentProcessAudio` keeps Skilled Transcriber's own playback out of the capture. Each buffer is converted to Int16 and mixed to mono. An integer buffer that is not 16 bit interleaved PCM at the stream rate is counted as unsupported and dropped. The samples are written to the WAV and passed to `onPCMSamples`.

`start` allows 5 seconds for the stream to begin. It fails after that deadline and removes the partial file. `pause` and `resume` gate the callback without stopping the stream. When macOS ends the stream, `noteStreamEnded` reports it, the meeting shows a line about the missing call audio and the next `resume` starts a new stream in the same file. `stop` stops the capture and writes the final WAV header. It returns the file URL.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/system-audio-recorder.swift` | Shared | line 11: SystemAudioRecorder runs the ScreenCaptureKit audio stream |
| `native/sources/native-app/core-audio-system-recorder.swift` | Shared | line 15: SystemAudioCapturing declares the contract both system audio backends implement |
| `native/sources/native-app/meeting-session.swift` | Shared | Creates this backend when `useCoreAudioTap` is false |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/core-audio-system-recorder-tests.swift` | Automated test | Checks that `SystemAudioRecorder` reports no capture failure recovery |

### Related

- Origin: upstream
- [Core Audio tap capture](#core-audio-tap-capture) - Records system audio with a Core Audio process tap
- [Start and stop a meeting recording](features--meeting-recording-recording-control.md#start-and-stop-a-meeting-recording) - Starts and stops the meeting capture

## Core Audio tap capture

The Core Audio tap backend records the system audio mix from a private aggregate device during a meeting.

`MeetingSession` creates this backend when `useCoreAudioTap` is true, which is the default.

### How It Works

#### Capture

`CoreAudioSystemRecorder` creates a global stereo process tap through `start` that excludes Skilled Transcriber's own process. The tap feeds a private aggregate device named "Skilled Transcriber System Audio". The device uses the UID `com.skilled.transcriber.system-audio-tap`. A second attempt uses `com.skilled.transcriber.system-audio-tap-fallback` when the first UID is taken.

`makeAggregateDeviceDescription` sets `kAudioAggregateDeviceTapAutoStartKey` to false, so the recorder starts the device with `AudioDeviceStart` even while the mix is silent. Buffers are mixed to mono. When the tap rate differs from `targetSampleRate` of 16 kHz, `AVAudioConverter` resamples them. Converted samples go to a temporary WAV and to `onPCMSamples`.

#### Permissions

`checkSystemAudioPermission` reads the answer macOS stored. A question nobody answered counts as not granted, so setup and Settings ask it before a meeting does. Where macOS does not give that answer, creating and destroying a tap decides. `requestSystemAudioAccess` starts a short tap recording, which brings up the question, and `waitForAnswer` reads the answer every 300 milliseconds. It gives up after 12 seconds, not counting the time the question is open. macOS asks only once, so after a refusal the button opens System Settings instead. The General settings pane shows a "System Audio" permission row while `useCoreAudioTap` is on.

The first meeting under a new app identity can open the macOS question for system audio. The start of the tap hangs while that question is open, and Core Audio gives up on it after 30 seconds, answered or not. The meeting records the microphone meanwhile. When the start ended before the answer, the meeting starts the tap again once the question is gone.

A refusal does not have to come as an error. Public reports describe a refused tap that starts and gives only zeros. `access` therefore reads the answer macOS stored, through `TCCAccessPreflight` of the private TCC framework, and asks for nothing. It returns `unknown` where that call is missing or nobody answered yet. When that unanswered tap writes zeros before the microphone starts, Stop trims only the proven leading silence from the system file so call audio lands on the meeting clock.

#### Recovery

A default output change does not rebuild the tap. `restartTapForDefaultOutputDeviceChange` records the transition and calls `onRouteChange`. A restart of the audio service or the end of the aggregate device does: `noteCaptureGraphLost` starts a rebuild, and one that comes during a pause waits for Resume. Silence alone never starts a rebuild. A failed rebuild retries after 2 seconds and then 5 seconds under `RebuildRetryPolicy`. When the budget runs out, `captureIsDead` becomes true and `onCaptureFailure` reports the error. The meeting page and the floating transcript then say that the other side of the call is not recorded anymore, until call audio arrives again or the meeting switches to In person. A later loss is told again. Pause and resume tries once more.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/core-audio-system-recorder.swift` | Shared | line 117: CoreAudioSystemRecorder creates the tap and the aggregate device |
| `native/sources/native-app/meeting-session.swift` | Shared | Creates this backend when `useCoreAudioTap` is true |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "System Audio" permission row and requests access |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/core-audio-system-recorder-tests.swift` | Automated test | Checks the stored permission, the wait for an answer, the tap description, the aggregate description and the rebuild retry policy |

### Related

- Origin: upstream
- [System audio capture](#system-audio-capture) - Records system audio with ScreenCaptureKit
- [Echo cancellation](#echo-cancellation) - Removes speaker playback from the microphone input

## Echo cancellation

Echo cancellation removes the meeting audio that the speakers play back from the microphone track before it is transcribed and saved.

The user does not switch it on. It runs inside every meeting recording that captures the microphone.

### How It Works

`MeetingSession` calls `preload` before the audio pipeline starts and calls `resetForStreaming` when a recording begins. Microphone audio arrives on one callback and system audio on another, so `feedSystemSamples` keeps the system audio as a far-end reference and `processStreamingMic` queues microphone frames. A frame waits for the system audio that lines up with it, unless the queue has grown past the wait limit. Each processed frame is cleaned against the reference frame at the estimated delay. In person, or while a call tap has not joined, no reference is expected, so frames are cleaned immediately against silence and live captions do not wait for call audio. When call audio joins, the canceller keeps its host-time alignment or resets after a mode switch and starts clean. At Quit and at Stop, pending microphone frames and the echo canceller flush before the recording writer closes, so the sound it still holds reaches the kept file.

The delay comes from `MeetingAecDelayEstimator`, which compares loudness envelopes of the microphone window and the system window across a set of candidate delays and applies an accepted result. Both streams carry an absolute host-time sample position: `MeetingSession` passes `audio.startFrame` with each microphone block and `screenStart` with each system block, and `feedSystemSamples` and `processStreamingMic` anchor both timelines at those positions and count samples from there. A source that was away for a quarter of a second or longer leaves a gap: `MeetingCaptureGap` finds it from the capture times, `skipMicrophone` or `skipSystemAudio` moves that timeline past it, and the chunks and the recording get silence of the same length. A pause and a return from In person start both timelines again. `referenceDelaySamples` applies the estimate to the active processor, LocalVQE and DTLN alike. Microphone history stays bounded, so a meeting that starts before system audio arrives does not grow the buffer without end.

`StreamingMicRecorder` takes an optional `usesVoiceProcessing` flag, off by default. When it is on, `startEngineWithTapLocked` calls `setVoiceProcessingEnabled(true)` before it reads the input format and before it installs the tap, because the property cannot change after the tap exists. Only the Automatic input path uses it; a chosen device runs `AudioQueueInputRecorder`, which has no voice-processing unit. The Automatic recorder reads `TRANSCRIBER_VOICE_PROCESSING=1` to set the flag for a measurement run, and stays off without it.

`preload` loads `LocalVQEAudioProcessor` first and falls back to the DTLN model when that load fails. The environment value `TRANSCRIBER_AEC_PROCESSOR` with `dtln` forces the DTLN model, and `localvqe-strict` keeps the local VQE processor without the fallback. With no loaded processor the raw microphone samples pass through, and a frame whose processing throws also passes through raw. `appendCleanedMicSamplesOnQueue` sends the cleaned samples to the streaming transcript, the microphone chunk recorder and the retained recording writer. `diagnosticsSnapshot` adds the processor state, the reference frame counters, the delay observations and the microphone bleed filter counts to the meeting diagnostics.

#### Voice processing verdict

The `usesVoiceProcessing` flag stays off by default and no setting exposes it. As of 2026-12-16 voice processing has no recorded listening verdict: the operator's measurement of before and after microphone bleed counts on the generated audio fixture is still open in `references/history-and-open-items.md` item 20, and the default path does not change until that verdict is read.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-neural-aec.swift` | Shared | line 107: MeetingNeuralAec aligns microphone frames with the host-time anchored system reference and returns the cleaned samples |
| `native/sources/native-app/meeting-session.swift` | Handler | line 2274: enqueueRealtimeMicSamples passes the microphone audio and its start frame through the cleaner before the recorders see it |
| `native/sources/native-app/streaming-mic-recorder.swift` | Shared | line 98: usesVoiceProcessing gates the optional operating system voice-processing experiment |
| `native/sources/native-app/local-vqe-processor.swift` | Shared | line 157: LocalVQEAudioProcessor runs the local VQE model as the preferred processor |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-neural-aec-tests.swift` | Automated test | Names `MeetingNeuralAec`, `MeetingAecDelayEstimator` and `MeetingAecModelBundle` in delay, buffer bound and bundle resolution checks |

### Related

- Origin: fork-changed (mic-bleed-transcript)
- [Meeting microphone capture](#meeting-microphone-capture)
- [Speaker labels](features--meeting-recording-speakers.md#speaker-labels)

## Microphone bleed filter

The microphone route drops its own sentences when their words repeat the system route in the same moment, and every transcript line is capped at 600 characters and 90 seconds.

The filter is on by default. The threshold is a menu in Settings, from 0.4 to 0.9 with 0.6 as the default.

### How It Works

`MicrophoneBleedFilter.filter` runs in `TranscriptReconciler.reconcile` after the microphone turns are normalised and before the overlap windows are built. A microphone turn that overlaps a system segment in the padded window is split into sentences with `SentenceTimeline.split`. A sentence with at least 4 words is dropped when it shares at least 2 word trigrams with the system segments in the window and the shared share of its trigrams is at or above the threshold. Trigrams are built inside one system segment only, never across a segment boundary. The normaliser `MicrophoneBleedFilter.normalizedText` is the one implementation the reconciler uses as well.

The reconciler logs `[meeting] bleed filter dropped N mic sentences (M words)` when it drops a sentence, and the meeting diagnostics record the dropped sentence, word and character counts beside the AEC processor and reference frame counters. The app reads the switch and the threshold from `AppConfig` through `microphoneBleedFilterEnabled` and `microphoneBleedFilterThreshold`. The settings definitions are `microphone_bleed_filter` and `microphone_bleed_filter_threshold`.

`TranscriptFormatter.consolidate` splits any line that would exceed 600 characters or 90 seconds, on a sentence boundary when there is one and on word chunks otherwise, with interpolated starts that never go backwards.

`MeetingTranscriptRepair` and `transcriber-cli meetings repair-transcript` reuse the filter on a stored transcript. The command offers `--dry-run`, `--apply`, `--mode filter|recording`, `--threshold` and `--force`. Filter mode reads each session of a resumed meeting alone and leaves every line as it is that loses no sentence. Recording mode replaces only the session the recording holds when the meeting was resumed. Its pass numbers the speakers again, so the names move with their voices as in a re-transcription, and without voices they go to the list of names without a speaker. It writes a sidecar backup before one compare-and-swap write to `raw_transcript`, refuses a drop above 60 percent of microphone words without `--force`, a missing recording in recording mode, a recording that is not two-channel, a transcript that changed since it was read and, with `--apply`, a meeting that is being recorded or transcribed. The meeting page offers **Repair transcript** in its Command-K panel with the kept-versus-dropped result and leaves the summary untouched.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/microphone-bleed-filter.swift` | Shared | line 8: BleedFilterConfiguration holds the switch, threshold, padding and word floor; line 44: MicrophoneBleedFilter drops matching sentences and returns the counts |
| `native/sources/native-app/sentence-timeline.swift` | Shared | line 9: SentenceTimeline splits text into sentences with proportional times |
| `native/sources/native-app/transcript-reconciler.swift` | Shared | line 62: MicrophoneBleedFilter.filter drops matching microphone sentences before overlap windows are built |
| `native/sources/native-app/transcript-formatter.swift` | Shared | line 107: maxLineCharacters caps every line at 600 characters and 90 seconds |
| `native/sources/native-app/meeting-transcript-repair.swift` | Shared | line 132: MeetingTranscriptRepair runs filter and recording repair with backup and refusal guards |
| `native/sources/native-app/models.swift` | Shared | line 2284: microphoneBleedFilterEnabled and microphoneBleedFilterThreshold store the filter settings |
| `native/sources/native-app/settings-definitions.swift` | Handler | line 623: microphone_bleed_filter toggle and microphone_bleed_filter_threshold menu in the settings catalog |
| `native/sources/native-app/settings-view.swift` | Handler | line 3520: settingsControl renders the microphone_bleed_filter row in the Meetings pane |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 1204: repairSummary formats the kept-versus-dropped result |
| `native/sources/native-app/controller.swift` | Handler | line 8957: repairMeetingTranscript runs the repair from the meeting page and stores progress |
| `native/sources/transcriber-cli/cli.swift` | Handler | line 810: MeetingsRepairTranscriptCommand declares repair-transcript and its flags |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 4763: updateRawTranscript writes one compare-and-swap transcript change after a backup |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/microphone-bleed-filter-tests.swift` | Automated test | Names `MicrophoneBleedFilter` and checks the fixture, boundary, word floor, time window and normalisation cases |
| `native/tests/transcriber-tests/microphone-bleed-filter-fixtures.swift` | Fixture | Invented sentences in the measured shape with no real meeting content |
| `native/tests/transcriber-tests/meeting-transcript-repair-tests.swift` | Automated test | Names `MeetingTranscriptRepair` and checks dry run, apply, second apply, each session alone, a clean transcript, a mixed line, names after a new pass, the refusal guards and the JSON envelope |
| `native/tests/transcriber-tests/transcript-formatter-tests.swift` | Automated test | Names `TranscriptFormatter` and checks the 600 character and 90 second caps |
| `native/tests/transcriber-tests/transcript-reconciler-tests.swift` | Automated test | Names `TranscriptReconciler` and checks the duplicate drop beside the kept local cases |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Names `DictationStore.updateRawTranscript` and checks compare-and-swap and unchanged refusal |

### Related

- Origin: fork-added (mic-bleed-transcript)
- [Echo cancellation](#echo-cancellation)
- [Speaker labels](features--meeting-recording-speakers.md#speaker-labels)
- [Identify in-room speakers](features--meeting-recording-speakers.md#identify-in-room-speakers)
- [Chunk cut waits for the speech end](#chunk-cut-waits-for-the-speech-end)

## Chunk cut waits for the speech end

When a meeting audio chunk reaches its maximum length during speech, the cut waits for the end of speech before it rotates.

In this fork, a forced audio chunk cut that falls during speech waits for the end of speech, for at most `hardLimitExtension` more, and then cuts anyway. A user does not operate it. It decides where a long meeting chunk ends, so a new live transcript segment starts after the speech ends, unless the speech runs past that extra time.

### How It Works

`configureRealtimeAudioCallbacks` creates one `StreamingVadController` for the microphone stream and one for the system stream. Every audio block goes to `processAudio`, and the controller drains its queue one chunk at a time so a single chunk is in flight against the mutable stream state. A speech end from the VAD calls `onChunkBoundary`, and `rotateChunkOnQueue` closes the microphone chunk and sends it to transcription.

`start` schedules `rotationTimer` with `maxChunkDuration`. On each fire, `handleMaxDurationTimer` compares the elapsed time with `minChunkDuration`. When no speech is active it rotates at once. During speech it sets `rotationPending` and moves the timer forward by `hardLimitExtension`, and it writes `[vad] max chunk duration reached during speech, waiting for speech end` to stderr. When speech never ends, that later fire performs the rotation and writes `[vad] max chunk duration reached, forcing rotation`.

A speech end while `rotationPending` is set rotates the chunk and clears the flag, so the pending cut is spent on the sentence it was waiting for. The convenience initializer for a meeting sets the minimum and the maximum chunk duration, and the hard limit extension keeps its default value. The VAD chunk is not the transcript line: the transcript line cap of 600 characters and 90 seconds lives in `TranscriptFormatter`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/streaming-vad-controller.swift` | Shared | line 85: StreamingVadController holds the speech state and defers the forced cut until speech ends |
| `native/sources/native-app/meeting-session.swift` | Handler | line 1876: rotateChunkOnQueue closes the microphone chunk when the controller reports a boundary |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/streaming-vad-controller-tests.swift` | Automated test | Names `StreamingVadController` and checks that a forced cut during speech waits, that the hard limit still cuts and that silence cuts at once |

### Related

- Origin: fork-changed (defer-forced-chunk-rotation-to-speech-end)
- [Live transcript](features--meeting-recording-live-recording.md#live-transcript)
- [Meeting microphone capture](#meeting-microphone-capture)

## Microphone recovery

When the microphone track stops delivering samples during a meeting, Skilled Transcriber opens a recovery episode and asks the microphone recorder for a new capture attempt.

The person does not start it. A warning on the live meeting page, and under the sidebar's recording row on every other page, names the missing or silent microphone audio. A window too narrow to draw the sidebar shows it at the head of the page.

### How It Works

#### Core behavior

`MeetingMicRecoveryCoordinator` reads each snapshot from the microphone health tracker. A state of `micCallbacksMissing` or `micAllZeroWhileSystemActive` opens one episode, and flaps inside a degraded period stay in the same episode.

The episode reserves an attempt when `attemptCooldown` allows it, up to `maxAttemptsPerEpisode`. Each attempt calls the `recoveryRequest` hook, which the meeting session wires to `requestHealthRecovery` on the microphone recorder. That call starts a handoff to the other capture backend when the system default route is in use. It reports unavailable or busy without a handoff when the recorder is neither running nor failed, or another handoff is under way. During a meeting the episode closes as recovered after `sustainedHealthySeconds` of healthy delivery. When the meeting ends first, `finishMeeting` closes it as recovered if healthy delivery has started and as unrecovered otherwise.

An in-person meeting has no call audio whose arrival could show that the microphone went quiet. `watchMicrophoneArrival` therefore looks once a second whether a new microphone block came. Three looks in a row without one, or six after a start, a pause or a switch to In person, mark the microphone as missing and open the episode. A silent room still delivers blocks and a pause stops the count, so neither raises it.

While a route transition is settling, the dispatch waits and retries. When the input is muted at the source before an episode opens, Skilled Transcriber treats the silence as user intent and skips recovery.

#### What the user sees

While the meeting records and the microphone state carries a message, the live meeting page shows an amber notice directly under the recording bar. It takes its room from the notes and transcript panes, so Pause and Stop stay where they are. The text comes from `userMessage` on `MeetingMicHealthState`, for example "Microphone audio is silent. This meeting transcript may miss your side. Check the microphone in System Settings." A warning about the microphone carries "Open sound settings", which opens the Sound pane of the Mac. In the collapsed sidebar a press on the warning glyph opens it.

Outside the window the floating recorder and the notch panel show one short line with the full words in its tooltip, for this warning, for a lost or missing call side and for a full disk. It leaves them when the trouble clears.

On every other page the same words stand under the sidebar's recording row, and the collapsed sidebar shows a warning glyph there that carries the words in its tooltip.

Under 600 points of width times the zoom, a window with a meeting still open draws no sidebar. Every page but the live meeting's own then shows the same amber notice at its head, and the page starts below it. That covers Dictionary or Settings reached by a menu or a key, and the page of another meeting.

The notice has no action. It goes when the microphone is heard again or the meeting stops, and VoiceOver says it once each time it appears or its words change.

When the meeting ends with the episode still degraded, Skilled Transcriber records the `meetingMicrophoneCaptureFailed` diagnostic incident.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-mic-recovery-coordinator.swift` | Shared | line 28: MeetingMicRecoveryTrigger carries the reason and the sample requirement |
| `native/sources/native-app/meeting-session.swift` | Shared | Wires the coordinator to the recorder and the health tracker |
| `native/sources/native-app/meeting-mic-recording.swift` | Shared | requestHealthRecovery starts the handoff to another backend |
| `native/sources/native-app/meeting-mic-health-tracker.swift` | Shared | Classifies the microphone state and the user message |
| `native/sources/native-app/meeting-audio-warning-notice.swift` | Handler | The warning on the meeting page, in the sidebar and at the page head, and what VoiceOver says |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | Places the warning under the recording bar |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Handler | Places the warning under the recording row |
| `native/sources/native-app/dashboard-root-view.swift` | Handler | Places the warning at the head of the page while the window draws no sidebar |
| `native/sources/native-app/app-state.swift` | Handler | Holds the warning and says it when it appears |
| `native/sources/native-app/controller.swift` | Handler | Routes the health snapshot to the active meeting warning |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-mic-recovery-coordinator-tests.swift` | Automated test | Checks the recovery episodes, the attempt cap and the cooldown |
| `native/tests/transcriber-tests/meeting-mic-health-tracker-tests.swift` | Automated test | Checks the microphone health states and the warning messages |
| `native/tests/transcriber-tests/meeting-audio-warning-view-tests.swift` | Automated test | Checks that the page, the sidebar and the page head show the warning while the state holds |
| `native/tests/transcriber-tests/meeting-audio-warning-tests.swift` | Automated test | Checks the VoiceOver rule and, in a run of its own, the room at each zoom |
| `native/tests/transcriber-tests/meeting-microphone-arrival-tests.swift` | Automated test | Stops the microphone of an in-person meeting and checks the notice, the handoff and the quiet cases |

### Related

- Origin: upstream
- [Meeting microphone capture](#meeting-microphone-capture)
- [Speaker labeling failure signal](features--meeting-recording-speakers.md#speaker-labeling-failure-signal)
