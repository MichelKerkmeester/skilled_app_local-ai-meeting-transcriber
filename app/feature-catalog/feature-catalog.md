---
title: "Skilled Transcriber app: Feature Catalog"
description: "The feature inventory of the forked Skilled Transcriber app, one entry per feature, each anchored to a file and line of the source tree."
last_updated: "2026-12-25"
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "Skilled Transcriber app feature catalog"
  - "Skilled Transcriber app features"
  - "fork features of the Skilled Transcriber app"
  - "feature catalog"
---

# Skilled Transcriber app: Feature Catalog

This catalog covers the native app. See the [agent skill catalog](../../sk-cli--skilled-transcriber/references/feature-catalog/feature-catalog.md).

This document lists what the forked Skilled Transcriber app does today. It groups the features by area, gives each one a short description and links to the entry file that names the source files, the tests and the origin of the feature.

## OVERVIEW

Use this catalog to find a feature and the code where it starts. Each H3 below is one feature and links to one entry file in the folder of its section. An entry describes the behavior the code shows, lists its source files and names at least one line and symbol as an anchor.

Each entry carries an origin line. `upstream` marks a feature the fork did not touch. `fork-added` marks a feature that exists through a fork feature, and `fork-changed` marks an upstream feature whose behavior a fork feature changed. The fork feature names are the ones in [`../maintenance/features.tsv`](../maintenance/features.tsv). The last section links every entry of the fork.

The catalog describes the app, not one installation. A feature stays listed when a setup keeps it switched off.

The anchors are checked by `scripts/checks/check_catalog_anchors.py`. Run it after any change to the source tree, because a changed file moves lines.

## DICTATION

### Dictation hotkey

A keyboard shortcut that the app listens for system-wide starts and stops dictation, using the recording mode saved in Settings.
Upstream feature. It starts at `HotkeyMonitor` in `hotkey-monitor.swift`.

See [features--dictation-hotkeys.md](features--dictation-hotkeys.md#dictation-hotkey)

### Hold to talk

Holding the dictation shortcut records while the key is down, and releasing it stops the take.
Upstream feature. It starts at `PushToTalkEnablementPolicy` in `push-to-talk-enablement-policy.swift`.

See [features--dictation-hotkeys.md](features--dictation-hotkeys.md#hold-to-talk)

### Press to toggle

A key combination can be set to start dictation on one press and stop it on the next press.
Upstream feature. It starts at `dictationCombinationActivation` in `models.swift`.

See [features--dictation-hotkeys.md](features--dictation-hotkeys.md#press-to-toggle)

### Double-tap dictation

Two quick taps of the dictation key start a hands-free session, and a later press stops it.
Upstream feature. It starts at `enableDoubleTapDictation` in `models.swift`.

See [features--dictation-hotkeys.md](features--dictation-hotkeys.md#double-tap-dictation)

### Live streaming dictation

With a local streaming model the transcript appears at the cursor while the user speaks, chunk by chunk.
Upstream feature. It starts at `StreamingDictationController` in `streaming-dictation-controller.swift`.

See [features--dictation-live.md](features--dictation-live.md#live-streaming-dictation)

### Watch text appear

Buffered live dictation writes committed text into the focused app while the user speaks, before the final transcript replaces it.
Upstream feature. It starts at `BufferedDictationPreviewDelivery` in `buffered-dictation-preview-delivery.swift`.

See [features--dictation-live.md](features--dictation-live.md#watch-text-appear)

### Insert dictated text

The finished transcript is staged on the clipboard, pasted into the frontmost app and the previous clipboard contents are restored.
Upstream feature. It starts at `PasteController` in `paste-controller.swift`.

See [features--dictation-hotkeys.md](features--dictation-hotkeys.md#insert-dictated-text)

### Custom paste shortcut

The paste shortcut control records the keyboard chord that Skilled Transcriber sends to paste text and saves it as the paste shortcut.
Upstream feature. It starts at `PasteShortcutControl` in `paste-shortcut-control.swift`.

See [features--dictation-hotkeys.md](features--dictation-hotkeys.md#custom-paste-shortcut)

### Floating recording indicator

A small floating panel shows the dictation state and offers stop and cancel controls while Skilled Transcriber records.
Upstream feature. It starts at `FloatingIndicatorController` in `floating-indicator-controller.swift`.

See [features--dictation-live.md](features--dictation-live.md#floating-recording-indicator)

### Notch recording indicator

The notch surface shows dictation and meeting activity around the camera notch and reports outcomes beside it.
Upstream feature. It starts at `NotchIndicatorController` in `notch-indicator-controller.swift`, and a recording meeting in the Wings style draws the fork's recording island, `RecordingIslandView` in `recording-island.swift`, with close, the running recorded time, live waveform bars, pause and stop on even gaps. In the Line style, the standard, the meeting shows the recorder line under the notch instead.

See [features--dictation-live.md](features--dictation-live.md#notch-recording-indicator)

### Recording indicator style

The recording indicator style chooses between the classic floating pill, the minimal style and the notch surface.
Upstream feature. It starts at `RecordingIndicatorStyle` in `design-system/organisms/recording-indicator-picker.swift`.

See [features--dictation-live.md](features--dictation-live.md#recording-indicator-style)

### Pause media during dictation

Pause media during dictation pauses media that is already playing on the speakers when a dictation starts and resumes it when the dictation ends.
Upstream feature. It starts at `MediaPlaybackController` in `media-playback-controller.swift`.

See [features--dictation-live.md](features--dictation-live.md#pause-media-during-dictation)

### Mute system audio while dictating

Mute system audio while dictating quiets the default output device for the length of a dictation and puts the previous values back afterwards.
Upstream feature. It starts at `AudioDuckingController` in `audio-ducking-controller.swift`.

See [features--dictation-live.md](features--dictation-live.md#mute-system-audio-while-dictating)

### App context for dictation

App context for dictation reads the frontmost app, the text before the cursor and the selected text and adds them to the cleanup prompt for a dictation.
Upstream feature. It starts at `ScreenContextCapture` in `screen-context-capture.swift`.

See [features--dictation-live.md](features--dictation-live.md#app-context-for-dictation)

### Dictations history

The Dictations page lists every dictation in full as a feed grouped by day: Return copies the chosen entry, Command-Return pastes it into the front app, and Control-X deletes it, plus source, app and date filters.
Upstream feature that the fork feature `raycast-layout-timeline-dictations` changed. It starts at `DictationsView` in `dictations-view.swift`, and the rows, keys and actions start at `ActivityListLogic` in `activity-list-layout.swift`.

See [features--dictation-history.md](features--dictation-history.md#dictations-history)

### Failed dictation recovery

Failed recordings stay on this Mac and the user can retry them locally, discard them or open the audio in Finder.
Upstream feature. It starts at `FailedDictationsView` in `failed-dictations-view.swift`.

See [features--dictation-history.md](features--dictation-history.md#failed-dictation-recovery)

### Hosted dictation fallback

When a hosted dictation provider fails, the app transcribes the saved recording with a local fallback model instead of losing the dictation.
Upstream feature. It starts at `HostedDictationFallbackPolicy` in `hosted-dictation-session.swift`.

See [features--dictation-history.md](features--dictation-history.md#hosted-dictation-fallback)

### Voice notes

The Record voice note button records a note and saves its transcript in the history instead of pasting it into another app.
Upstream feature. It starts at `voiceNoteButton` in `dictations-view.swift`.

See [features--dictation-history.md](features--dictation-history.md#voice-notes)

### Microphone selection

The microphone setting chooses the input device that dictation records from or lets the app follow the system input.
Upstream feature. It starts at `AudioInputDeviceInfo` in `audio-route-controller.swift`.

See [features--dictation-live.md](features--dictation-live.md#microphone-selection)

## TRANSCRIPTION MODELS

### Models page

The Models screen opens with four job cards for meetings, dictation, summaries and live captions, each with the model in use and a table of choices. All models in the page bar opens the full searchable list grouped by category, with a fixed status column and setting chips per row and the selected model's options and actions in a pane on the right.
Upstream feature. It starts at `ModelsView` in `models-view.swift`.

See [features--transcription-models-models-page.md](features--transcription-models-models-page.md#models-page)

### Model downloads

The model download coordinator transfers the files of a model manifest, reports phase, byte and rate progress and validates each file.
Upstream feature. It starts at `ModelDownloadCoordinator` in `model-download-coordinator.swift`.

See [features--transcription-models-models-page.md](features--transcription-models-models-page.md#model-downloads)

### MedASR license terms

MedASR requires an explicit acceptance of Google's terms, which the app collects in a scrollable alert and records in a versioned local file.
Upstream feature. It starts at `MedASRTermsPresentation` in `med-asr-terms-presentation.swift`.

See [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md#medasr-license-terms)

### Parakeet speech backend

The Parakeet backend loads a FluidAudio Core ML model and decodes dictation, live caption windows and meeting audio on the Mac.
Upstream feature. It starts at `FluidAudioTranscriber` in `fluid-audio-backend.swift` for v2, v3 and Redux, and at `ParakeetUnifiedTranscriber` in `parakeet-unified-backend.swift` for Unified. Unified is also the AppConfig dictation default and CLI default.

See [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md#parakeet-speech-backend)

### Phonon-2.5 backend

The Phonon-2.5 backend loads a FluidAudio Core ML model and transcribes dictation and meeting audio in 25 languages on the Mac.
Upstream feature. It starts at `BackendOption.phonon25` in `models.swift`, with meeting selection through `supportsMeetingTranscription` and meeting-language reporting through `MeetingModelLanguages.supported(by:)` in `meeting-model-menu.swift`.

See [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md#phonon-25-backend)

### Whisper speech backend

The Whisper backend loads a WhisperKit Core ML model and returns text with optional segment and word timings for dictation, live captions and meetings.
Upstream feature that the fork feature `meeting-custom-words` changed. It starts at `WhisperKitTranscriber` in `whisper-cpp-backend.swift`.

See [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md#whisper-speech-backend)

### Qwen3 ASR backend

The Qwen3 ASR backend loads a Core ML model and transcribes audio with automatic detection or a pinned language.
Upstream feature. It starts at `Qwen3AsrTranscriber` in `qwen3-asr-backend.swift`.

See [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md#qwen3-asr-backend)

### Granite Speech backend

The Granite Speech backend loads IBM's Granite Speech 4.1 model through MLX and transcribes audio on the GPU.
Fork feature `mlx-speech-models`. It starts at `MLXSpeechTranscriber` in `mlx-speech-backend.swift`.

See [features--transcription-models-mlx-backends.md](features--transcription-models-mlx-backends.md#granite-speech-backend)

### Voxtral backend

The Voxtral backend loads Mistral's Voxtral Mini model through MLX and transcribes audio on the GPU with automatic language detection.
Fork feature `mlx-speech-models`. It starts at `MLXSpeechTranscriber` in `mlx-speech-backend.swift`.

See [features--transcription-models-mlx-backends.md](features--transcription-models-mlx-backends.md#voxtral-backend)

### Bodhan speech backend

The Bodhan backend transcribes Indian-language speech with the Core and Flex models and an output script choice.
Upstream feature. It starts at `BodhanTranscriber` in `bodhan-backend.swift`.

See [features--transcription-models-hosted-backends.md](features--transcription-models-hosted-backends.md#bodhan-speech-backend)

### Nemotron streaming backend

The Nemotron streaming backend turns speech into live text while dictation or a meeting is running.
Upstream feature. It starts at `Nemotron35StreamingTranscriber` in `nemotron35-streaming-backend.swift`.

See [features--transcription-models-live-captions.md](features--transcription-models-live-captions.md#nemotron-streaming-backend)

### Parakeet Live live caption model

The Parakeet Live model is the default live caption backend and writes fast English captions during meetings.
Upstream feature. It starts at `MeetingLiveCaptionBackend.parakeetRealtimeEOU` in `models.swift`.

See [features--transcription-models-live-captions.md](features--transcription-models-live-captions.md#parakeet-live-live-caption-model)

### Preview of the final model live caption backend

The live model list offers a preview of the final model, which writes live text from the model chosen for the final transcript while a meeting runs.
Upstream feature. It starts at `MeetingLiveCaptionBackend.selectedModelBuffered` in `models.swift`.

See [features--transcription-models-live-captions.md](features--transcription-models-live-captions.md#preview-of-the-final-model-live-caption-backend)

### Cohere Transcribe backend

The Cohere Transcribe backend transcribes dictation with a selected language and returns the text when processing finishes.
Upstream feature. It starts at `CohereTranscribeTranscriber` in `cohere-transcribe-backend.swift`.

See [features--transcription-models-hosted-backends.md](features--transcription-models-hosted-backends.md#cohere-transcribe-backend)

### SenseVoice backend

The SenseVoice backend transcribes audio locally with the SenseVoice Small model.
Upstream feature. It starts at `SenseVoiceTranscriber` in `sense-voice-backend.swift`.

See [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md#sensevoice-backend)

### MedASR backend

The MedASR backend transcribes English medical dictation locally after the user accepts the model terms.
Upstream feature. It starts at `MedASRTranscriber` in `med-asr-backend.swift`.

See [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md#medasr-backend)

### Apple Speech backend

The Apple Speech backend transcribes audio with the system speech analyzer and the language assets that the operating system manages.
Upstream feature. It starts at `AppleSpeechAnalyzerTranscriber` in `apple-speech-analyzer-backend.swift`.

See [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md#apple-speech-backend)

### Gemma audio backend

The Gemma audio backend transcribes a dictation recording on this Mac with the native MLX engine for the selected Gemma 4 model.
Upstream feature. It starts at `GemmaNativeAudioTranscriber` in `gemma-native-audio-transcriber.swift`.

See [features--transcription-models-mlx-backends.md](features--transcription-models-mlx-backends.md#gemma-audio-backend)

### OpenAI dictation backend

The OpenAI dictation backend streams microphone audio to OpenAI over a WebSocket and uses the returned transcript as the dictation result.
Upstream feature. It starts at `OpenAITranscriptionClient` in `openai-transcription-client.swift`.

See [features--transcription-models-hosted-backends.md](features--transcription-models-hosted-backends.md#openai-dictation-backend)

### Mistral transcription

With a Mistral key, dictation, live meeting text and finished transcripts can use the Voxtral 3.1 models that Mistral runs, after one confirmation that audio leaves this Mac.
Added by the fork feature `mistral-transcription`. It starts at `MistralTranscriptionClient` in `mistral-transcription-client.swift` and `MistralRealtimeSession` in `mistral-realtime-client.swift`.

See [features--transcription-models-hosted-backends.md](features--transcription-models-hosted-backends.md#mistral-transcription)

### Whisper language

The Whisper language setting pins the spoken language that a Whisper model decodes, or lets WhisperKit detect it.
Upstream feature. It starts at `whisperLanguage` in `models.swift`.

See [features--transcription-models-local-backends.md](features--transcription-models-local-backends.md#whisper-language)

### Bodhan language

The Bodhan language setting tells a Bodhan model which Indian language to expect, or lets the model detect it.
Upstream feature. It starts at `BodhanLanguage` in `bodhan-backend.swift`.

See [features--transcription-models-hosted-backends.md](features--transcription-models-hosted-backends.md#bodhan-language)

## MEETING RECORDING

### Start and stop a meeting recording

Skilled Transcriber records a meeting from the microphone and the system audio and stops capture when the recording ends.
Upstream feature. It starts at `MeetingCaptureLifecycle` in `meeting-capture-lifecycle.swift`.

See [features--meeting-recording-recording-control.md](features--meeting-recording-recording-control.md#start-and-stop-a-meeting-recording)

### Meeting microphone capture

Skilled Transcriber records the meeting microphone on its own capture graph and follows the input route while the meeting runs.
Upstream feature. It starts at `MeetingMicRecording` in `meeting-mic-recording.swift`.

See [features--meeting-recording-audio-capture.md](features--meeting-recording-audio-capture.md#meeting-microphone-capture)

### System audio capture

Skilled Transcriber captures the audio that other apps play and adds it to the meeting as the system audio track.
Upstream feature. It starts at `SystemAudioRecorder` in `system-audio-recorder.swift`.

See [features--meeting-recording-audio-capture.md](features--meeting-recording-audio-capture.md#system-audio-capture)

### Core Audio tap capture

The Core Audio tap backend records the system audio mix from a private aggregate device during a meeting.
Upstream feature. It starts at `CoreAudioSystemRecorder` in `core-audio-system-recorder.swift`.

See [features--meeting-recording-audio-capture.md](features--meeting-recording-audio-capture.md#core-audio-tap-capture)

### Live transcript

The live transcript pane of a recording meeting shows committed captions and provisional streaming tails while speech is transcribed.
Upstream feature that the fork feature `meeting-custom-words` changed. It starts at `LiveRecordingTranscriptPane` in `live-recording-transcript-pane.swift`.

See [features--meeting-recording-live-recording.md](features--meeting-recording-live-recording.md#live-transcript)

### Model choice per meeting

One small control names the live and the final transcription model of a meeting and changes them before, during and after it, or as the default.
Added by the fork feature `meeting-model-choice`. It starts at `MeetingModelControl` in `design-system/organisms/meeting-model-control.swift` and `MeetingModelResolver` in `meeting-model-choice.swift`.

See [features--meeting-recording-live-recording.md](features--meeting-recording-live-recording.md#model-choice-per-meeting)

### Transcript beside the indicator

Hovering the recording indicator during a meeting shows a compact live transcript panel beside it.
Upstream feature. It starts at `FloatingMeetingTranscriptPanelController` in `floating-meeting-transcript-panel.swift`.

See [features--meeting-recording-live-recording.md](features--meeting-recording-live-recording.md#transcript-beside-the-indicator)

### Pause and resume a recording

The Pause control holds the meeting recording without ending it and the same control resumes capture.
Upstream feature. It starts at `RecordingPauseButton` in `recording-pause-button.swift`.

See [features--meeting-recording-recording-control.md](features--meeting-recording-recording-control.md#pause-and-resume-a-recording)

### Hide the recording window

The floating recording window can be a small dot during a meeting, by a button for this meeting or by a setting for every new one.
Fork feature. It starts at `setRecorderHidden` in `floating-indicator-controller.swift`.

See [features--meeting-recording-recording-control.md](features--meeting-recording-recording-control.md#hide-the-recording-window)

### Live meeting or In person

Each meeting records as a Live meeting, the call audio plus your mic with the speakers split, or In person, the mic alone. The mode is picked on a Today card, from the folded Today header or a live row's actions, in the notification or in Settings, and switches while the meeting records.
Fork feature (`capture-mode-switch`). It starts at `MeetingCaptureModeSwitch` in `design-system/molecules/capture-mode-switch.swift`.

See [features--meeting-recording-live-recording.md](features--meeting-recording-live-recording.md#live-meeting-or-in-person)

### Screen recording of a meeting

Skilled Transcriber records the meeting screen into a video file and writes the meeting audio into the same file.
Upstream feature. It starts at `ScreenVideoRecorder` in `screen-video-recorder.swift`.

See [features--meeting-recording-recording-files.md](features--meeting-recording-recording-files.md#screen-recording-of-a-meeting)

### Choose the screen to record

A meeting screen recording starts only after the user picks a window or a display in a confirmation sheet.
Upstream feature. It starts at `MeetingScreenSourcePicker` in `meeting-screen-source-picker.swift`.

See [features--meeting-recording-recording-files.md](features--meeting-recording-recording-files.md#choose-the-screen-to-record)

### Echo cancellation

Echo cancellation removes the meeting audio that the speakers play back from the microphone track before it is transcribed and saved.
Upstream feature that the fork feature `mic-bleed-transcript` changed. It starts at `MeetingNeuralAec` in `meeting-neural-aec.swift`, now with host-time anchored reference frames, the delay estimate on the active processor and a default-off voice-processing flag.

See [features--meeting-recording-audio-capture.md](features--meeting-recording-audio-capture.md#echo-cancellation)

### Microphone bleed filter

The microphone route drops its own sentences when their words repeat the system route in the same moment, and every transcript line is capped at 600 characters and 90 seconds.
Added by the fork feature `mic-bleed-transcript`. It starts at `MicrophoneBleedFilter` in `microphone-bleed-filter.swift`, with the repair command in `meeting-transcript-repair.swift`.

See [features--meeting-recording-audio-capture.md](features--meeting-recording-audio-capture.md#microphone-bleed-filter)

### Speaker labels

The meeting transcript puts a speaker label at the start of every line so a reader can tell who spoke.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `SpeakerAttribution` in `speaker-attribution.swift`.

See [features--meeting-recording-speakers.md](features--meeting-recording-speakers.md#speaker-labels)

### Identify in-room speakers

With the option on, a meeting recording diarizes the microphone track so the transcript can name each person in the room.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `diarizeMicrophoneAudio` in `models.swift`.

See [features--meeting-recording-speakers.md](features--meeting-recording-speakers.md#identify-in-room-speakers)

### Speaker labeling failure signal

When speaker labeling of the system audio fails, the meeting writes the reason to stderr and appends it to a log file in the support folder.
Added by the fork feature `system-diarization-failure-signal`. It starts at `recordSystemDiarizationFailure` in `system-diarization-failure-log.swift`.

See [features--meeting-recording-speakers.md](features--meeting-recording-speakers.md#speaker-labeling-failure-signal)

### Keep meeting audio

The Keep meeting audio setting decides whether the audio of a meeting is dropped, kept without a question or kept after an answer.
Upstream feature. It starts at `meetingRecordingSavePolicy` in `models.swift`.

See [features--meeting-recording-recording-files.md](features--meeting-recording-recording-files.md#keep-meeting-audio)

### Import an audio file

An audio file dropped on the meetings screen or chosen in the Import menu becomes a meeting with a transcript, notes and a saved recording.
Upstream feature that the fork feature `meeting-custom-words` changed. It starts at `AudioFileImportController` in `audio-file-import-controller.swift`.

See [features--meeting-recording-meeting-lifecycle.md](features--meeting-recording-meeting-lifecycle.md#import-an-audio-file)

### Chunk cut waits for the speech end

When a meeting audio chunk reaches its maximum length during speech, the cut waits for the end of speech before it rotates.
Upstream feature that the fork feature `defer-forced-chunk-rotation-to-speech-end` changed. It starts at `StreamingVadController` in `streaming-vad-controller.swift`.

See [features--meeting-recording-audio-capture.md](features--meeting-recording-audio-capture.md#chunk-cut-waits-for-the-speech-end)

### Quick note meeting

Start meeting, Command-N on an uncovered page, starts a meeting recording at once with no calendar event and no detected meeting. The shortcut is disabled while recording or starting and when global search or Meeting Now covers the page. Only the Meetings tab passes a selected folder.
Upstream feature. It starts at `startQuickNoteMeeting` in `controller.swift`.

See [features--meeting-recording-meeting-lifecycle.md](features--meeting-recording-meeting-lifecycle.md#quick-note-meeting)

### Follow-up meeting

A completed meeting can start a linked follow-up meeting that carries the earlier notes into the new summary.
Upstream feature. It starts at `canStartFollowUp` in `meeting-follow-up-policy.swift`.

See [features--meeting-recording-meeting-lifecycle.md](features--meeting-recording-meeting-lifecycle.md#follow-up-meeting)

### Resume a finished meeting

A completed meeting can be reopened for more recording, and the new transcript is appended to the earlier one on the same meeting.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `MeetingResumePolicy` in `meeting-resume-policy.swift`.

See [features--meeting-recording-meeting-lifecycle.md](features--meeting-recording-meeting-lifecycle.md#resume-a-finished-meeting)

### Discard a recording

Stop and discard ends a live meeting recording and processes nothing, and a meeting still processing after a plain Stop can be discarded before its notes are saved.
Upstream feature that the fork feature `stop-and-discard` changed. It starts at `discardMeetingWithConfirmation` and `discardProcessingMeetingWithConfirmation` in `controller.swift`. One sheet asks with Cancel on Return and the destructive button last, and the row leads the Delete group on every surface, apart from Stop.

See [features--meeting-recording-recording-control.md](features--meeting-recording-recording-control.md#discard-a-recording)

### Recording file format

The Recording format setting chooses the file type of the meeting recording that Skilled Transcriber saves to disk, and the default WAV keeps the microphone and the system audio on separate channels.
Upstream feature that the fork feature `two-channel-recording` changed. It starts at `MeetingRecordingFileFormat` in `meeting-recording-writer.swift`, where the default is `wav` and a saved recording keeps the microphone and the system audio on separate channels.

See [features--meeting-recording-recording-files.md](features--meeting-recording-recording-files.md#recording-file-format)

### Microphone recovery

When the microphone track stops delivering samples during a meeting, Skilled Transcriber opens a recovery episode and asks the microphone recorder for a new capture attempt.
Upstream feature. It starts at `MeetingMicRecoveryTrigger` in `meeting-mic-recovery-coordinator.swift`.

See [features--meeting-recording-audio-capture.md](features--meeting-recording-audio-capture.md#microphone-recovery)

### Voice memory

The app keeps one voice sample per speaker of a finished meeting in local tables so it can recognize those voices later.
Added by the fork feature `speaker-identification`. It starts at `SpeakerIdentityCapture` in `speaker-identity-capture.swift`.

See [features--meeting-recording-speakers.md](features--meeting-recording-speakers.md#voice-memory)

### Automatic speaker naming

A finished meeting or an imported audio file names a speaker label after the person whose confirmed voice the label matches.
Added by the fork feature `speaker-identification`. It starts at `SpeakerVoiceprintMatcher` in `speaker-voiceprint-matcher.swift`.

See [features--meeting-recording-speakers.md](features--meeting-recording-speakers.md#automatic-speaker-naming)

### Live speaker names

While a meeting records, a remote line of the live transcript can carry the name of a person as a provisional label.
Added by the fork feature `speaker-identification`. It starts at `LiveSpeakerNaming` in `live-speaker-naming.swift`.

See [features--meeting-recording-live-recording.md](features--meeting-recording-live-recording.md#live-speaker-names)

## MEETING DETECTION

### Meeting detection

Skilled Transcriber combines microphone, camera, app, browser and audio signals to decide that a meeting is taking place.
Upstream feature that the fork feature `auto-record-detected-meetings` changed. It starts at `MeetingDetector` in `meeting-detector.swift`.

See [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md#meeting-detection)

### Browser call detection

Skilled Transcriber reads the page URL of a browser window or tab and reports a call that runs there.
Upstream feature. It starts at `BrowserMeetingActivityCollector` in `browser-meeting-activity-collector.swift`.

See [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md#browser-call-detection)

### Camera activity detection

Skilled Transcriber listens to the system camera devices and reports when any of them is running.
Upstream feature. It starts at `CameraActivityMonitor` in `camera-activity-monitor.swift`.

See [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md#camera-activity-detection)

### Microphone activity detection

Skilled Transcriber watches the default input device and reports when the microphone is running.
Upstream feature. It starts at `MicrophoneActivityMonitor` in `microphone-activity-observer.swift`.

See [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md#microphone-activity-detection)

### App audio attribution

Skilled Transcriber asks CoreAudio which processes are running audio input and maps each one to an app.
Upstream feature. It starts at `AudioProcessAttributionCollector` in `audio-process-attribution-collector.swift`.

See [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md#app-audio-attribution)

### Detected meeting prompt

A small card names the detected meeting and offers to start transcribing it.
Upstream feature that the fork feature `auto-record-detected-meetings` changed. It starts at `MeetingNotificationController` in `meeting-notification-controller.swift`.

See [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md#detected-meeting-prompt)

### Detected meeting notifications

A Settings switch turns the detected meeting card on or off.
Upstream feature that the fork feature `auto-record-detected-meetings` changed. It starts at `showMeetingDetectionNotification` in `models.swift`.

See [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md#detected-meeting-notifications)

### Mute detection for an app

The app skips meeting detection for calls that come from applications a person marks as muted.
Upstream feature. It starts at `mutedMeetingDetectionAppBundleIDs` in `models.swift`.

See [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md#mute-detection-for-an-app)

### Auto-record detected meetings

A detected meeting starts recording at once when its platform is listed in the auto-record configuration.
Added by the fork feature `auto-record-detected-meetings`. It starts at `autoRecordDetectedMeetingIfEnabled` in `controller.swift`.

See [features--meeting-detection-detected-meetings.md](features--meeting-detection-detected-meetings.md#auto-record-detected-meetings)

### Stop recording automatically

The app stops a meeting recording on certain end evidence. A reliable release stops at once with Undo. A corroborated source counts down and an unreliable source counts down with the silence safety net. A likely end shows a quiet notice with Stop recording while recording continues.
Upstream feature that the fork feature `call-end-detection` changed. It starts at `MeetingAutoStopPolicy` in `meeting-auto-stop-policy.swift`, and `MeetingCallEndPolicy` picks the reliable, corroborated or unreliable path.

See [features--meeting-detection-call-end.md](features--meeting-detection-call-end.md#stop-recording-automatically)

### Call-end detection

Every call source reports its own end signal, class and stop path: a certain end stops at once with Undo or counts down with a silence safety net, while an uncertain end shows a quiet notice with Stop recording and keeps recording.
Added by the fork feature `call-end-detection`. It starts at `MeetingCallEndPolicy` in `meeting-call-end-policy.swift`, fed by `MeetingEndSignalReader` in `meeting-end-signals.swift`.

See [features--meeting-detection-call-end.md](features--meeting-detection-call-end.md#call-end-detection)

### Calendar monitoring

The app reads events and attendees from the calendars that macOS Calendar exposes for meeting detection and upcoming meetings.
Upstream feature. It starts at `CalendarMonitor` in `calendar-monitor.swift`.

See [features--meeting-detection-calendar.md](features--meeting-detection-calendar.md#calendar-monitoring)

### Calendar access

The app asks for full macOS Calendar access and shows whether that access is allowed.
Upstream feature. It starts at `CalendarPermissionState` in `calendar-integration-views.swift` and surfaces in the Settings "Calendars" row in `settings-view.swift` and the "Calendars on this Mac" card.

See [features--meeting-detection-calendar.md](features--meeting-detection-calendar.md#calendar-access)

### Include or hide calendars

A person chooses which calendars supply meetings and hides the other calendars from the meeting lists.
Upstream feature. It starts at `disabledCalendarIDs` in `models.swift`.

See [features--meeting-detection-calendar.md](features--meeting-detection-calendar.md#include-or-hide-calendars)

### Upcoming meetings window

The upcoming meetings window sets how far ahead the menu bar and reminder checks reach. The calendar cache and Meetings Today band can also show later events from the widest three-day read.
Upstream feature. It starts at `UpcomingMeetingsWindow` in `upcoming-meetings-window.swift`.

See [features--meeting-detection-scheduled-meetings.md](features--meeting-detection-scheduled-meetings.md#upcoming-meetings-window)

### Scheduled meeting reminders

Scheduled meeting reminders show a panel for a calendar meeting with a join link at its start time or a chosen lead time before it.
Upstream feature. It starts at `ScheduledMeetingNotificationLeadTime` in `scheduled-meeting-notification-lead-time.swift`.

See [features--meeting-detection-scheduled-meetings.md](features--meeting-detection-scheduled-meetings.md#scheduled-meeting-reminders)

### Calendar auto-record

Calendar auto-record starts a meeting recording when a calendar event with a join link begins, and asks first when a call may already be active.
Upstream feature that the fork feature `late-calendar-auto-record` changed. It starts at `lateAutoRecordEvents` in `scheduled-meeting-notification-policy.swift`.

See [features--meeting-detection-scheduled-meetings.md](features--meeting-detection-scheduled-meetings.md#calendar-auto-record)

### Default join action

The default join action sets which of the three meeting actions is armed on the primary button of the meeting panel and on the Today band of the Meetings page.
Upstream feature. It starts at `MeetingJoinDefaultAction` in `meeting-join-default-action.swift`.

See [features--meeting-detection-scheduled-meetings.md](features--meeting-detection-scheduled-meetings.md#default-join-action)

### Upcoming meetings in the menu bar

The menu bar menu lists the upcoming calendar meetings in groups, with the time of each event and a submenu to record it or hide it.
Upstream feature. It starts at `upcomingSections` in `status-bar-controller.swift`.

See [features--meeting-detection-scheduled-meetings.md](features--meeting-detection-scheduled-meetings.md#upcoming-meetings-in-the-menu-bar)

### Google Calendar account

The Google Calendar account layer signs in with OAuth and keeps access and refresh tokens in the credential vault.
Upstream feature. It starts at `GoogleCalendarAuthManager` in `google-calendar-auth-manager.swift`.

See [features--meeting-detection-calendar.md](features--meeting-detection-calendar.md#google-calendar-account)

### Meetings with a link only

The meeting link filter hides calendar events that have no join link from the calendar surfaces while the cached event list keeps them.
Upstream feature. It starts at `updateCalendarMeetingLinkFilter` in `controller.swift`.

See [features--meeting-detection-calendar.md](features--meeting-detection-calendar.md#meetings-with-a-link-only)

### Meeting now overlay

The Meeting now overlay is a veil over every display, above every app and the menu bar, when a calendar meeting is about to start or already running.
Added by the fork feature `meeting-now-overlay`. It starts at `MeetingNowLogic` and `MeetingNowOverlay` in `design-system/organisms/meeting-now-overlay.swift`, which hosts the theme artwork in `overlay-artwork/` behind one opaque card, inside a set of `MeetingDisplayPanel` panels that `VeilDisplays` in `veil-displays.swift` owns, one borderless panel per display with one key panel, one shared clock, one sound and one VoiceOver speaker.

See [features--meeting-detection-meeting-now.md](features--meeting-detection-meeting-now.md#meeting-now-overlay)

## MEETINGS LIBRARY

### Meetings screen

The Meetings screen is a keyboard browser of meetings: an action bar heading the page, a page bar with search, chips, the count and Filter, the week on top and every folder with its meetings in one tree. A click opens the side panel.
Upstream feature that the fork feature `meetings-list-review` changed. It starts at `MeetingsView` in `meetings-view.swift`.

See [features--meetings-library-meetings-list.md](features--meetings-library-meetings-list.md#meetings-screen)

### Today overview

The Today band at the top of the Meetings page shows live, upcoming, processing and failed meetings of the current local day as cards on an hour axis with a line at the present time, with finished meetings behind one quiet Finished disclosure and a count line. Its lower edge pulls between two rows, one row and the header alone, and it says what is missing when no calendar can be read. Each card's action row is a button: Stop on a live card and the armed join or Add to meetings action on an upcoming card, with a warning before Stop finalizes the recording.
Fork feature `raycast-layout-pilot`. It starts at `TodayOverviewLogic` in `meetings-today-overview.swift`, and the finished grouping starts at `TodayFinishedGroupLogic` in `today-finished-group.swift`.

See [features--meetings-library-today.md](features--meetings-library-today.md#today-overview)

### Calendar day

The Calendar page shows a calendar column at the left, one head row with New event, Ask, Actions, the view menu, Today and the arrows, an all-day strip that folds, a grid of one to nine days or the month's week rows, and a details panel at the right. Day, Week, Month and the digit keys 1 to 9 choose what the grid shows, and N and B choose the next and the previous event. A click or a double click on free time starts a new event, whose block stands in the colour of the calendar it lands in, a drag moves, resizes or copies a block, and the panel shows the chosen meeting or event, the day a month press chose, or the form of a new event. The page opens from the sidebar, from the Calendar button in the Today header, from Actions and from the View menu on Command 8. It reads only the range it shows and only the calendars it shows, under the page's own stored lists, and writes none of the upcoming lists. It is the only calendar page.
Fork feature `calendar-day-view`, implemented by the fork feature `calendar-like-notion`. The page starts at `CalendarScreen` in `calendar-screen.swift`, and its shared day rules start at `CalendarPageModel` in `calendar-page-model.swift`.

See [features--meetings-library-calendar-page.md](features--meetings-library-calendar-page.md#calendar-day)

### Calendar event writing

The Calendar page makes, changes, copies, moves and removes events. New event in the head, the key C, a click on free time or a drag over it opens the form in the panel, which takes title, dates, repeat, guests, place, description, calendar, folder, show-as and reminders. The length beside the times takes typed words like 45m, 1h, 90, 1:30 or 1h 30m and moves the end; a text that is not a length goes back to the old length without an error. Without guests, Return in a one-line field, Command-Return, a click outside the form, another event or day, or leaving the page saves one finished edit through the commit gate, and the foot says quietly Saves when you leave. With guests nothing saves or sends by itself: the foot shows Cancel beside Send invite or Send update, with Save without mail in the More ways to save menu, and leaving asks Send, Save without mail, Keep editing or Discard, with full width buttons when they stack and no Save without mail where the provider refuses a quiet save. Escape never writes or sends; an empty new draft goes away silently, an unchanged event closes silently, and no title or unreadable text keeps the form. Edit event, a drag on a block, its lower edge and Command with the arrow keys change an event. The Option key copies during a drag, and Duplicate event copies in place. Cancel meeting or Delete event removes one after its question. Editing Google events is not yet proven with a real account.
Fork feature `calendar-like-notion`. The writes start at `CalendarScreenActions` in `calendar-screen-actions.swift`, the drag at `CalendarScreenDragSession` in `calendar-screen-drag.swift`, and the form at `CalendarScreenEventForm` in `calendar-screen-event-form.swift`.

See [features--meetings-library-calendar-writing.md](features--meetings-library-calendar-writing.md#calendar-event-writing)

### Calendar commit gate

Every calendar write passes through the commit gate. A finished edit without guests writes once without a mail question. With guests the Send invite or Send update button is the yes and no second mail question follows; a click away or leaving asks Send, Save without mail, Keep editing or Discard, with no Save without mail where the provider refuses a quiet save. An unchanged draft after a failed write is tried again under the same id. A repeating event still asks its scope before any write. The question stands as a card over the page, no answer is remembered, and Return never starts a delete. After a write the page says what became of it and offers Undo. Command Z takes the last write back, asks again where mail went out, restores a deleted event only where the provider can, and hands a new Google ETag only along an unbroken undo chain.
Fork feature `calendar-like-notion`. The gate starts at `CalendarScreenCommit` in `calendar-commit-gate.swift`, and the way back at `CalendarWriter.undoNeed` in `calendar-writer.swift` over the `CalendarWriteJournal` in `calendar-write-journal.swift`.

See [features--meetings-library-calendar-writing.md](features--meetings-library-calendar-writing.md#calendar-commit-gate)

### Calendar column

The calendar column at the left of the Calendar page holds a search over the shown events on the / key, a small month that picks a day, and every calendar of the Mac and the accounts. A press on a row hides that calendar on this page only, with an eye that silences no reminder and no recording; a calendar turned off in Settings stands hidden with the same eye and can be shown on this page, which never turns on its reminders or its recording. Last under the list stands the page's own switch, Events without a meeting, off by default and stored on the page, which also shows timed events without a meeting link; while it is off the row says quietly how many the shown range holds back. The default calendar takes new events, and the column folds below 1132 points or under a pulled-open rail.
Fork feature `calendar-like-notion`. The column starts at `CalendarScreenColumnView` in `calendar-screen-column-view.swift`, and its rules at `CalendarScreenColumnModel` in `calendar-screen-column-model.swift`.

See [features--meetings-library-calendar-page.md](features--meetings-library-calendar-page.md#calendar-column)

### Calendar invitation answer

An invitation on the Calendar page is answered Yes, Maybe or No in the panel's answer card or in the row menu, through the same gate that asks whether the organizer gets mail. A repeating event asks which events are meant. A declined event stays struck through, and Undo puts the previous answer back.
Fork feature `calendar-like-notion`. The answer card starts at `CalendarScreenPanelView` in `calendar-screen-panel-view.swift`, and the answer write at `CalendarScreenCommit` in `calendar-commit-gate.swift`.

See [features--meetings-library-calendar-page.md](features--meetings-library-calendar-page.md#calendar-invitation-answer)

### Hide past days

The week strip of the Meetings and Folders pages can hide the days before today, so the days that count keep their width. The choice stands beside Hide empty days in the week header and in Actions, starts off and is remembered. Only the week that holds today loses its past days, today always stays, and the button says how many days it hid.
Fork feature `hide-past-days`. The rule starts at `MeetingsWeekLogic.shownDays` in `meetings-week.swift`, and the stored choice at `meetings-view.swift`.

See [features--meetings-library-meetings-list.md](features--meetings-library-meetings-list.md#hide-past-days)

### Meetings list keyboard and actions

The Meetings list is driven from the keyboard: the arrow keys move a selection, Return runs its primary action, the action bar names it and Command-K opens every action.
Fork feature `raycast-layout-pilot`. It starts at `TranscriberKeyRouting` in `list-keyboard.swift`.

See [features--meetings-library-meetings-list.md](features--meetings-library-meetings-list.md#meetings-list-keyboard-and-actions)

### Meetings activity feed

The Meetings page's activity scope shows meetings and dictations in one day-grouped keyboard list of one-line rows, with search, filters and a gray line of figures. It replaced the Timeline page.
Upstream feature that the fork feature `raycast-layout-timeline-dictations` changed, and that this fork moved from the Timeline page into Meetings. It starts at `ActivityFeedView` in `activity-feed-view.swift`, the scopes start at `MeetingsActivityScope` in `meetings-list-layout.swift`, and the rows, keys and actions start at `ActivityListLogic` in `activity-list-layout.swift`.

See [features--meetings-library-today.md](features--meetings-library-today.md#meetings-activity-feed)

### Meeting folders

Meeting folders group meetings into a tree of named folders that the first column of the meetings browser shows.
Upstream feature that the fork feature `meetings-list-review` changed. It starts at `createFolder` in `dictation-store.swift`.

See [features--meetings-library-folders.md](features--meetings-library-folders.md#meeting-folders)

### Do not share

A meeting can be marked Do not share. The app refuses or asks on every way out, and every AI that reads the meeting gets the rule before its text.
Added by the fork feature `do-not-share`. It starts at `MeetingSharing` in `meeting-sharing.swift`. An AI may read a marked meeting. The app blocks its own ways out and cannot force an outside AI to follow the rule.

See [features--meetings-library-meeting-detail.md](features--meetings-library-meeting-detail.md#do-not-share)

### Import files as meetings

File import reads markdown, text, VTT and SRT files or a folder into a preview of meetings with dates, notes, transcripts, warnings and content identity, then stores accepted items in the Imported folder.
Added by the fork feature `file-import`. It starts at `FileImport` in `file-import.swift`. `FileImportReader` reads files and folders off the main thread with limits and cancellation. `FileImportPreview` is the type the page reads and edits before `DictationStore.importFiles` stores accepted rows in one transaction under a content hash identity. No model summary runs and the export format stays unchanged.

See [features--meetings-library-folders.md](features--meetings-library-folders.md#import-files-as-meetings)

### Folder browser

The Meetings page shows every folder in place in one tree list. A folder from the sidebar shows only that folder, with a way back to all of them. The side panel holds the chosen meeting or the facts of a folder, and meeting rows link their people to a hover person card.
Upstream feature that the fork feature `meetings-list-review` changed. The browser starts at `folderBrowserPage` in `meetings-view.swift`. Its rules start at `FolderSummaryLogic` and `FolderBrowserLogic` in `meetings-list-layout.swift`, its views start at `FolderTile` in `meetings-folder-browser.swift` and `TranscriberPathBar` in `path-bar.swift`, and its people parts start at `TranscriberPersonTrigger` in `person-card.swift`. Folder summaries follow a new time zone or calendar at once.

See [features--meetings-library-folders.md](features--meetings-library-folders.md#folder-browser)

### Meeting list filters

The meeting list filters meetings by sort key and order, date range, scope, source and Privacy.
Upstream feature that the fork feature `meetings-list-review` changed. It starts at `MeetingBrowserFilter` in `meetings-view.swift`.

See [features--meetings-library-meetings-list.md](features--meetings-library-meetings-list.md#meeting-list-filters)

### Meeting detail view

The approved meeting page shows one meeting with a path bar, a title header with people, an inset player card, Notes and Transcript tabs with always-visible page actions, the always-editable notes block editor with its block handles and the floating Notes toolbar over a selection, a context rail, recording and processing surfaces and a 38 point action bar.
Upstream feature that the fork features `speaker-identification` and `raycast-layout-meeting-detail` changed. It starts at `MeetingDetailView` in `meeting-detail-view.swift`, and the keys and actions start at `MeetingDetailActionLogic` in `meeting-detail-chrome.swift`.

See [features--meetings-library-meeting-detail.md](features--meetings-library-meeting-detail.md#meeting-detail-view)

### Meeting notes editing

Meeting notes are an always-editable notes block editor: blocks render as styled text, hover and focus block handles, a floating Notes toolbar over a selection, a selection bubble and page actions, round-trip Markdown losslessly and save edits to the meeting.
Upstream feature that the fork feature meeting-notes-toolbar changed. Editable notes start at NotesBlockEditor in notes-block-editor.swift, hosted by MeetingDetailView.documentReader. MeetingNotesView in meeting-notes-view.swift remains for read-only previews and imports.

See [features--meetings-library-notes.md](features--meetings-library-notes.md#meeting-notes-editing)

### Rich text notes editor

The rich text notes editor shows Markdown as styled text and applies heading, bold, bullet and checkbox commands.
Upstream feature that the fork feature `live-meeting-layout` changed. It starts at `NotesBlockEditor` in `notes-block-editor.swift`.

See [features--meetings-library-notes.md](features--meetings-library-notes.md#rich-text-notes-editor)

### Meeting transcript view

The meeting transcript view shows a meeting's transcript as speaker gutter turns with a find bar and following playback, a visible transcript action bar with page actions such as Add to notes, and allows transcript edits.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `MeetingDocumentMode` in `meeting-detail-view.swift`.

See [features--meetings-library-playback.md](features--meetings-library-playback.md#meeting-transcript-view)

### Meeting participants

The meeting participants control lists the people attached to a meeting and lets the user add, remove and find them.
Upstream feature. It starts at `MeetingPeopleSheet` in `meeting-participants-view.swift`.

See [features--meetings-library-people.md](features--meetings-library-people.md#meeting-participants)

### Save a participant as a contact

The participants menu opens a sheet that writes a new person to Apple Contacts and attaches that person to the meeting.
Upstream feature. It starts at `MeetingContactCreator` in `meeting-contact-creator.swift`.

See [features--meetings-library-people.md](features--meetings-library-people.md#save-a-participant-as-a-contact)

### Recording player

The recording player plays the saved audio of a meeting and draws its waveform so the user can drag to another point.
Upstream feature that the fork feature `transcript-and-player-review` changed. It starts at `MeetingRecordingPlayerView` in `meeting-recording-player-view.swift`.

See [features--meetings-library-playback.md](features--meetings-library-playback.md#recording-player)

### Re-transcribe a recording

Re-transcription runs the chosen transcription model over the saved recording again and replaces the transcript and the notes.
Upstream feature that the fork features `meeting-custom-words` and `two-channel-recording` changed. It starts at `MeetingRecordingTranscriber` in `meeting-recording-transcriber.swift`, where a two-channel recording is transcribed and diarized one channel at a time.

See [features--meetings-library-processing.md](features--meetings-library-processing.md#re-transcribe-a-recording)

### Automatic full pass after a meeting

After a meeting ends with a saved recording, the automatic full pass transcribes the recording again in full and replaces the live transcript, unless you edit it meanwhile.
Added by the fork feature `automatic-full-pass`. It starts at `MeetingFullPassPolicy` in `meeting-full-pass-policy.swift`, which decides from the setting, the meeting state and the saved recording.

See [features--meetings-library-processing.md](features--meetings-library-processing.md#automatic-full-pass-after-a-meeting)

### Split a stored long recording

One stored long recording splits into separate meetings at clock cuts or long silences, dry run first, with one backup and the original audio kept.
Added by the fork feature `call-end-detection`. It starts at `MeetingSplitService` in `meeting-split-service.swift` and is exposed as the Split recording action and `transcriber-cli meetings split`.

See [features--meetings-library-processing.md](features--meetings-library-processing.md#split-a-stored-long-recording)

### Rename a meeting

The title of a meeting is an editable field in the meeting header that writes each new name to the meeting.
Upstream feature. It starts at `MarqueeTitleTextField` in `meeting-detail-view.swift`.

See [features--meetings-library-meeting-detail.md](features--meetings-library-meeting-detail.md#rename-a-meeting)

### People directory

The people view of the meetings screen lists the people of the meetings and opens the meetings that each person attended.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `MeetingPeopleDirectory` in `meetings-view.swift`.

See [features--meetings-library-people.md](features--meetings-library-people.md#people-directory)

### Related meetings

The meeting context rail lists the meetings that share a participant first, under 'With the same people', then the other meetings of the open meeting's folder, five rows to a page. The shared group loads for every meeting, the folder group only when the meeting is filed.
Upstream feature. It starts at `MeetingDetailView.loadContextRail` in `meeting-detail-view.swift`, with the row rules at `ContextRailModel.relatedRows` in `context-rail.swift`.

See [features--meetings-library-meeting-detail.md](features--meetings-library-meeting-detail.md#related-meetings)

### Meeting video playback

The meeting media area plays the screen recordings captured for a meeting and offers the controls that start, pause or stop a capture.
Upstream feature. It starts at `MeetingScreenVideoCard` in `meeting-media-view.swift`.

See [features--meetings-library-playback.md](features--meetings-library-playback.md#meeting-video-playback)

### Name a speaker

The avatar or name in a transcript row's speaker column opens the shared people panel that names the person who spoke.
Added by the fork feature `speaker-identification`. It starts at `MeetingTranscriptView.transcriptTurn` in `meeting-transcript-view.swift` and `TranscriptSpeakerPicker.trigger` in `transcript-speaker-picker.swift`. `MeetingSpeakerChip.title` remains only the display-name helper.

See [features--meetings-library-speaker-names.md](features--meetings-library-speaker-names.md#name-a-speaker)

### Speaker name suggestions

A name the voice matcher is not sure enough to apply waits as a chip above the transcript until the user accepts or rejects it.
Added by the fork feature `speaker-identification`. It starts at `MeetingSpeakerSuggestionChips` in `meeting-speaker-assignment-view.swift`.

See [features--meetings-library-speaker-names.md](features--meetings-library-speaker-names.md#speaker-name-suggestions)

### Speaker names in exports, summaries and chat

An applied speaker name stands in for its speaker label wherever the transcript is read, while the saved transcript keeps the label.
Added by the fork feature `speaker-identification`. It starts at `SpeakerNameLayer` in `speaker-name-layer.swift`.

See [features--meetings-library-speaker-names.md](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat)

### Speaker names after a re-transcription

Re-transcribing a meeting renumbers its speakers, so the app matches names to voices again instead of keeping the labels they had.
Added by the fork feature `speaker-identification`. It starts at `SpeakerRetranscriptionNaming` in `speaker-retranscription-naming.swift`.

See [features--meetings-library-speaker-names.md](features--meetings-library-speaker-names.md#speaker-names-after-a-re-transcription)

### Review older meetings for speaker names

The review listens again to meetings that kept their recording and proposes names that the user accepts or rejects.
Added by the fork feature `speaker-identification`. It starts at `reviewSection` in `people-view.swift`.

See [features--meetings-library-speaker-names.md](features--meetings-library-speaker-names.md#review-older-meetings-for-speaker-names)

### People page

The People screen lists the voices this Mac remembers as a table with a contact bar over 30 days per person and opens one person in a panel with a card, typed details, a timeline and their voice. A name and an email edit in place on the row and Space plays the voice.
Added by the fork feature `people-page`. It starts at `PeopleView` in `people-view.swift`.

See [features--meetings-library-people-page.md](features--meetings-library-people-page.md#people-page)

### Voice samples of a person

The People table plays the newest stored voice sample of a person from the row, and the Command-K panel deletes the samples one by one.
Added by the fork feature `people-page`. It starts at `PeopleVoiceCell` in `people-table.swift`.

See [features--meetings-library-people.md](features--meetings-library-people.md#voice-samples-of-a-person)

### Forget stored voices

The People screen forgets the voice of one person or every stored voice on this Mac.
Added by the fork feature `people-page`. It starts at `ForgetAllVoicesButton` in `person-voice-detail-view.swift`.

See [features--meetings-library-people.md](features--meetings-library-people.md#forget-stored-voices)

### Voice match calibration

The People screen replays every automatic naming threshold over the confirmed voice samples and shows how often each one named them right, wrong or not at all.
Added by the fork feature `people-page`. It starts at `calibrationSection` in `people-view.swift`.

See [features--meetings-library-people.md](features--meetings-library-people.md#voice-match-calibration)

## SUMMARIES AND TEMPLATES

### Meeting notes by a model

A finished meeting recording gets markdown notes written by the selected model from the transcript.
Upstream feature that the fork feature `summary-output-language-and-length-guard` changed. It starts at `MeetingSummaryClient` in `meeting-summary-client.swift`.

See [features--summaries-and-templates-summaries.md](features--summaries-and-templates-summaries.md#meeting-notes-by-a-model)

### Meeting summary provider

The Summary provider menu chooses which service writes meeting notes and supplies the model for meeting chat.
Upstream feature. It starts at `MeetingTextGenerationClient` in `meeting-text-generation-client.swift`.

See [features--summaries-and-templates-summary-backends.md](features--summaries-and-templates-summary-backends.md#meeting-summary-provider)

### Sign in with ChatGPT

The account row in Settings signs in to a ChatGPT account and makes it the summary backend.
Upstream feature. It starts at `ChatGPTAuthManager` in `chatgpt-auth-manager.swift`.

See [features--summaries-and-templates-summary-backends.md](features--summaries-and-templates-summary-backends.md#sign-in-with-chatgpt)

### Custom LLM endpoint

The Custom LLM backend sends meeting notes to an OpenAI-compatible or Anthropic Messages endpoint that the user runs.
Upstream feature. It starts at `customLLMSettingsRows` in `settings-view.swift`.

See [features--summaries-and-templates-summary-backends.md](features--summaries-and-templates-summary-backends.md#custom-llm-endpoint)

### Ollama and LM Studio servers

The Ollama and LM Studio backends send meeting notes to a model server that the user runs.
Upstream feature. It starts at `ollamaURL` in `models.swift`.

See [features--summaries-and-templates-summary-backends.md](features--summaries-and-templates-summary-backends.md#ollama-and-lm-studio-servers)

### Summary thinking level

The summary thinking setting sets the reasoning effort that ChatGPT and OpenAI receive with meeting-summary and meeting-chat requests.
Upstream feature. It starts at `meetingSummaryReasoningEffort` in `models.swift`. `ChatRequestOverlay.config` in `chat-model-catalog.swift` applies session settings over chatDefault over the summary settings for meeting chat.

See [features--summaries-and-templates-summaries.md](features--summaries-and-templates-summaries.md#summary-thinking-level)

### Summary retries

The summary retries setting decides how often Skilled Transcriber runs a failed meeting summary again before it reports the error.
Upstream feature. It starts at `MeetingSummaryRetryPolicy` in `meeting-summary-client.swift`.

See [features--summaries-and-templates-summaries.md](features--summaries-and-templates-summaries.md#summary-retries)

### Summary output language

The meeting summary output language key adds one sentence to the template prompt so the model writes the notes in the chosen language.
Added by the fork feature `summary-output-language-and-length-guard`. It starts at `templateSnapshot` in `meeting-summary-client.swift`.

See [features--summaries-and-templates-summaries.md](features--summaries-and-templates-summaries.md#summary-output-language)

### Transcript length guard

The transcript cap keeps a long meeting transcript inside a character limit and names the characters that were left out.
Added by the fork feature `summary-output-language-and-length-guard`. It starts at `transcriptCap` in `meeting-summary-client.swift`.

See [features--summaries-and-templates-summaries.md](features--summaries-and-templates-summaries.md#transcript-length-guard)

### Summary output limit

The output token limit setting caps the tokens a summary model may write for one meeting, with No added limit as the default and no row when the backend is ChatGPT or Claude Code.
Upstream feature. It starts at `summary_output_limit` in `settings-definitions.swift`.

See [features--summaries-and-templates-summaries.md](features--summaries-and-templates-summaries.md#summary-output-limit)

### Meeting note templates

A meeting template gives the summary model the sections and optional structured output skeleton with validated placeholders to follow for one meeting.
Upstream feature that the fork feature `template-transfer-and-snapshot-fallback` changed. It starts at `MeetingTemplates` in `meeting-templates.swift`, with the placeholder engine in `meeting-template-skeleton.swift`.

See [features--summaries-and-templates-templates.md](features--summaries-and-templates-templates.md#meeting-note-templates)

### Templates manager

The dedicated Templates page picks read-only starters and custom meeting templates in a name menu and edits one template as blocks beside a live Example, with create, duplicate, edit, delete, reorder, set default, export and import.
Upstream feature that the fork feature `template-transfer-and-snapshot-fallback` changed. The page starts at `TemplatesPage` in `meeting-templates-view.swift`; the old manager view stays only for the Chat skill editor sheet.

See [features--summaries-and-templates-templates.md](features--summaries-and-templates-templates.md#templates-manager)

### Export and import templates

The Templates page exports custom meeting templates, including their optional output skeletons, in a versioned v2 JSON file and imports v2, legacy v1 and config-shaped files back into the Templates page.
Added by the fork feature `template-transfer-and-snapshot-fallback`. It starts at `exportTemplates` in `meeting-template-file-operations.swift`, with the codec in `custom-meeting-template-codec.swift`.

See [features--summaries-and-templates-summaries.md](features--summaries-and-templates-summaries.md#export-and-import-templates)

### Re-summarize a meeting

Re-summarize sends a saved meeting through the summary backend again and replaces its generated notes.
Upstream feature that the fork feature `template-transfer-and-snapshot-fallback` changed. It starts at `resummarize` in `controller.swift`.

See [features--summaries-and-templates-summaries.md](features--summaries-and-templates-summaries.md#re-summarize-a-meeting)

### Claude Code summaries

Claude Code summaries run the installed Claude Code command line on this Mac to write meeting notes from the transcript.
Upstream feature. It starts at `ClaudeCodeSummarizer` in `claude-code-summarizer.swift`.

See [features--summaries-and-templates-summary-backends.md](features--summaries-and-templates-summary-backends.md#claude-code-summaries)

### Anthropic API summaries

Anthropic API summaries send the meeting transcript to the Anthropic Messages API and save the returned notes.
Upstream feature. It starts at `AnthropicAPISettings` in `anthropic-api-settings.swift`.

See [features--summaries-and-templates-summary-backends.md](features--summaries-and-templates-summary-backends.md#anthropic-api-summaries)

### OpenAI API summaries

OpenAI API summaries send the meeting transcript to the OpenAI Responses API and save the returned notes.
Upstream feature. It starts at `OpenAIAPISettings` in `openai-api-settings.swift`.

See [features--summaries-and-templates-summary-backends.md](features--summaries-and-templates-summary-backends.md#openai-api-summaries)

### On-device summary model

The on-device summary model writes meeting notes with a downloaded Gemma 4 model that runs on this Mac.
Upstream feature. It starts at `gemmaChatModel` in `models.swift`.

See [features--summaries-and-templates-summary-backends.md](features--summaries-and-templates-summary-backends.md#on-device-summary-model)

## MEETING CHAT

### Chat about meetings

The Chat page in the main window, the separate non-modal chat window and the floating Ask panel draw the same conversation. The window and the panel share one compact 44 point header and composer. Beside a finished meeting a column reads the same conversation with the note in view, and a line from an answer waits in the note until Keep or Discard. They answer questions about saved meetings with a model that reads the conversations in the chosen scope.
Upstream feature redesigned as the shared chat surface. It starts at `MeetingChatView` in `meeting-chat-view.swift`, with the shared chrome in `chat-popover-chrome.swift` and the window in `chat-window-controller.swift`. Closing the floating panel returns the keyboard to the page and keeps the draft, its selection and undo.

See [features--meeting-chat-chat.md](features--meeting-chat-chat.md#chat-about-meetings)

### Chat scope

The scope picker sets which saved meetings and which dates a chat conversation can search.
Upstream feature. It starts at `MeetingChatScopePicker` in `meeting-chat-scope-picker.swift`.

See [features--meeting-chat-chat.md](features--meeting-chat-chat.md#chat-scope)

### Chat citations

Each chat answer keeps the meeting passages it used and the app shows the excerpt behind every numbered marker.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `MeetingChatCitationView` in `meeting-chat-citation-view.swift`.

See [features--meeting-chat-answers.md](features--meeting-chat-answers.md#chat-citations)

### Chat attachments

The composer attaches images, PDFs, Markdown and text files to a question and keeps each original file in place.
Upstream feature. It starts at `ChatFileReader` in `chat-file-reader.swift`.

See [features--meeting-chat-answers.md](features--meeting-chat-answers.md#chat-attachments)

### Chat model choice

The model chip opens a searchable picker grouped by provider, and the chat settings panel sets this chat's model, thinking, creativity, instructions and whether this chat may search saved meetings.
Fork-changed feature (chat-settings-and-model-selector). It starts at `ChatModelPickerSections` in `chat-model-picker.swift` and `ChatSettingsInspector` in `chat-settings-inspector.swift`. Each chat keeps its own model over a chat default, and meeting summaries keep theirs.

See [features--meeting-chat-answers.md](features--meeting-chat-answers.md#chat-model-choice)

### Chat quick actions

The Chat composer offers prepared questions for next steps, decisions, a follow-up email and a weekly recap.
Upstream feature. It starts at `MeetingChatQuickAction` in `meeting-chat-quick-action.swift`.

See [features--meeting-chat-chat.md](features--meeting-chat-chat.md#chat-quick-actions)

### Chat library and document tools

The chat searches saved history and reads attached documents through registered tools.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `ChatLibraryTools` in `chat-library-tools.swift`.

See [features--meeting-chat-answers.md](features--meeting-chat-answers.md#chat-library-and-document-tools)

### Export a chat answer

A finished chat answer can be copied or saved as Markdown or PDF with its numbered sources.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `MeetingChatExporter` in `meeting-chat-exporter.swift`.

See [features--meeting-chat-answers.md](features--meeting-chat-answers.md#export-a-chat-answer)

### Chat passage retrieval

Meeting chat picks short passages from the meetings in scope and sends them to the model as evidence.
Upstream feature that the fork feature `meeting-chat-excerpt-cap-and-stop-words` changed. It starts at `MeetingChatRetrieval` in `meeting-chat-retrieval.swift`.

See [features--meeting-chat-answers.md](features--meeting-chat-answers.md#chat-passage-retrieval)

### Chat sessions

Meeting chat keeps each conversation as a session that can be reopened, renamed or deleted.
Upstream feature. It starts at `MeetingChatStore` in `meeting-chat-store.swift`.

See [features--meeting-chat-chat.md](features--meeting-chat-chat.md#chat-sessions)

### Chat skills

The Skills book icon in the chat header and the Shortcuts button in the Chat page composer tool row open a searchable skills menu grouped by source with a line per skill, and Manage skills shows, hides, reorders, previews, duplicates, edits and deletes them.
Added by the fork feature `chat-skills-menu`. It starts at `ChatSkillsMenu` in `chat-skills-menu.swift` and `ChatSkillsManagerView` in `chat-skills-manager-view.swift`. The menu is the app's Menu panel with its filter field, and hiding a skill tidies the menu without taking it from Chat.

See [features--meeting-chat-answers.md](features--meeting-chat-answers.md#chat-skills)

## DICTIONARY

### Dictionary in meeting transcripts

Skilled Transcriber applies the personal dictionary to meeting transcripts, imported recordings and live captions.
Added by the fork feature `meeting-custom-words`. It starts at `MeetingVocabulary` in `meeting-vocabulary.swift`.

See [features--dictionary-word-matching.md](features--dictionary-word-matching.md#dictionary-in-meeting-transcripts)

### Vocabulary prompt for meeting models

A Whisper meeting model receives dictionary terms as prompt tokens for the audio it transcribes.
Added by the fork feature `meeting-custom-words`. It starts at `WhisperKitTranscriber` in `whisper-cpp-backend.swift`.

See [features--dictionary-word-matching.md](features--dictionary-word-matching.md#vocabulary-prompt-for-meeting-models)

### Dictionary screen

The Dictionary destination lists saved words one row per written word and lets a person add, edit in the pane, tag, sort, filter and delete them.
Upstream feature that the fork feature `dictionary-sort-filter-tags` changed. It starts at `DictionaryView` in `dictionary-view.swift`.

See [features--dictionary-dictionary-screen.md](features--dictionary-dictionary-screen.md#dictionary-screen)

### Custom word matching

The matcher replaces near-miss transcriptions with the saved spelling when the score reaches the threshold on the entry.
Upstream feature that the fork feature `meeting-custom-words` changed. It starts at `CustomWordMatcher` in `custom-word-matcher.swift`.

See [features--dictionary-word-matching.md](features--dictionary-word-matching.md#custom-word-matching)

### Matching threshold

One similarity range sets how close a transcribed word must be to a saved word before the dictionary replaces it.
Upstream feature that the fork feature `dictionary-threshold-and-import-diagnostics` changed. It starts at `thresholdRange` in `custom-word-matcher.swift`.

See [features--dictionary-word-matching.md](features--dictionary-word-matching.md#matching-threshold)

### Word replacements

A dictionary entry holds the word to match and the text that should replace it.
Upstream feature that the fork feature `dictionary-threshold-and-import-diagnostics` changed. It starts at `CustomWord` in `custom-word-matcher.swift`.

See [features--dictionary-word-matching.md](features--dictionary-word-matching.md#word-replacements)

### Import and export the dictionary

The Dictionary screen imports custom words from a JSON file and exports them back to a portable JSON file.
Upstream feature that the fork feature `dictionary-threshold-and-import-diagnostics` changed. It starts at `DictionaryFileOperation` in `dictionary-file-operations.swift`.

See [features--dictionary-dictionary-screen.md](features--dictionary-dictionary-screen.md#import-and-export-the-dictionary)

### Word suggestions from corrections

After a dictation the app reads focused app text and offers to add a noticed correction to the dictionary.
Upstream feature that the fork feature `dictionary-sort-filter-tags` changed. It starts at `DictionarySuggestionPromptController` in `dictionary-suggestion-prompt-controller.swift`.

See [features--dictionary-word-matching.md](features--dictionary-word-matching.md#word-suggestions-from-corrections)

### Dictionary search, sort and filters

The Dictionary page narrows the grouped word list with search text, a category chip and the Show, Tag and Threshold filters, then sorts it by a column heading or the Sort page.
Added by the fork feature `dictionary-sort-filter-tags`. It starts at `DictionaryQuery` in `dictionary-browser.swift`.

See [features--dictionary-dictionary-screen.md](features--dictionary-dictionary-screen.md#dictionary-search-sort-and-filters)

### Dictionary tags

Tags group dictionary words, stand beside each heard form in the pane and filter the word list.
Added by the fork feature `dictionary-sort-filter-tags`. It starts at `DictionaryTagsCell` in `dictionary-view.swift`.

See [features--dictionary-dictionary-screen.md](features--dictionary-dictionary-screen.md#dictionary-tags)

### Dictionary bulk actions

The Dictionary screen selects many words, adds a tag to them or deletes them in one step.
Added by the fork feature `dictionary-sort-filter-tags`. It starts at `DictionaryEdits` in `dictionary-browser.swift`.

See [features--dictionary-dictionary-screen.md](features--dictionary-dictionary-screen.md#dictionary-bulk-actions)

## TRANSCRIPT CLEANUP

### AI transcript cleanup

The app sends a dictated transcript to a language model and inserts the cleaned reply in place of the raw words.
Upstream feature. It starts at `TranscriptCleanupClient` in `transcript-cleanup-client.swift`.

See [features--transcript-cleanup.md](features--transcript-cleanup.md#ai-transcript-cleanup)

### Filler word removal

The app drops spoken fillers such as uh and um from dictation text and from meeting transcripts.
Upstream feature. It starts at `FillerWordFilter` in `filler-word-filter.swift`.

See [features--transcript-cleanup.md](features--transcript-cleanup.md#filler-word-removal)

### Cleanup prompts manager

Users write the cleanup instructions as named presets and choose which preset the cleanup model receives.
Upstream feature. It starts at `TranscriptCleanupPromptsManagerView` in `transcript-cleanup-prompts-manager-view.swift`.

See [features--transcript-cleanup.md](features--transcript-cleanup.md#cleanup-prompts-manager)

### Cleanup model source

The app reads the newest on-device cleanup model builds from a signed catalog and keeps the last verified release set, initially the bundled builds, when that catalog cannot be verified.
Upstream feature. It starts at `CleanupModelCatalog` in `cleanup-model-catalog.swift`.

See [features--transcript-cleanup.md](features--transcript-cleanup.md#cleanup-model-source)

### On-device cleanup model

An on-device cleanup model is a pinned set of files that the app checks by size and SHA-256 before it loads the weights.
Upstream feature. It starts at `ManagedCleanupModel` in `managed-cleanup-model.swift`.

See [features--transcript-cleanup.md](features--transcript-cleanup.md#on-device-cleanup-model)

### Cleanup thinking level

The user picks how much reasoning the hosted cleanup model spends before it returns the cleaned text.
Upstream feature. It starts at `transcriptCleanupReasoningEffort` in `models.swift`.

See [features--transcript-cleanup.md](features--transcript-cleanup.md#cleanup-thinking-level)

### Per-app dictation formatting

Dictated text takes the capitalization and the final period of the saved rule for the app that receives it.
Upstream feature. It starts at `DictationAppFormatting` in `dictation-app-formatting.swift`.

See [features--transcript-cleanup.md](features--transcript-cleanup.md#per-app-dictation-formatting)

### Formatting by app settings

The App formatting settings section lets a user add an app, pick a template and set capitalization and the final period for that app.
Upstream feature. It starts at `DictationFormattingSettingsView` in `dictation-formatting-settings-view.swift`.

See [features--transcript-cleanup.md](features--transcript-cleanup.md#formatting-by-app-settings)

## SEARCH AND INSIGHTS

### Global search panel

The global search panel searches dictations, meetings, commands and chats from one field.
Upstream feature that the fork features `global-search-terms-and-cli-search` and `raycast-layout-search-sidebar` changed. It starts at `GlobalSearchPanel` in `global-search-panel.swift`, and the scope menu, rows and actions start at `GlobalSearchScope` in `global-search-layout.swift`.

See [features--search-and-insights-search.md](features--search-and-insights-search.md#global-search-panel)

### Search results view

The search results view shows dictation and meeting matches in two tabs and opens a meeting from its row.
Unreachable upstream code. SearchResultsView remains in search-results-view.swift, but no app code instantiates it and performSearch(query:) has no callers. The dashboard routes search to GlobalSearchOverlay.

See [features--search-and-insights-search.md](features--search-and-insights-search.md#search-results-view)

### Insights

The Insights screen shows period and lifetime dictation totals, a daily activity bar chart, a numbered dictation streaks calendar, app, speech model and meeting type breakdowns, typing suggestion figures, separate word chips, a first-dictation state and a local Save image PNG. Every card can be dragged, hidden and restored on the page, with the order kept between launches.
Upstream feature that the fork feature `insights-editable-cards` changed. It starts at `InsightsView` in `insights-view.swift`, with the order and store in `insights-layout.swift` and the controls in `insights-card-editing.swift`.

See [features--search-and-insights-insights.md](features--search-and-insights-insights.md#insights)

### Share insights

Save image renders the current insights snapshot as a fixed-size local aggregate PNG of totals, streaks and aggregate breakdowns, with anonymous meeting type ranks and no transcript, person name, template name, meeting title or email address.
Upstream feature. It starts at `InsightsShareRenderer` in `insights-share-view.swift`.

See [features--search-and-insights-insights.md](features--search-and-insights-insights.md#share-insights)

### Word analytics

Local word counts keep the dictated word total and its Insights breakdown on this Mac. Skilled Transcriber sends no network analytics.
Upstream feature. It starts at `DictationWordAnalytics` in `dictation-word-analytics.swift`.

See [features--search-and-insights-search.md](features--search-and-insights-search.md#word-analytics)

### Insights word analysis

The insights word analyzer counts word frequencies in dictations and meeting transcripts and drops stop words for the detected language.
Upstream feature that the fork feature `meeting-chat-excerpt-cap-and-stop-words` changed. It starts at `InsightsWordAnalyzer` in `insights-word-analyzer.swift`.

See [features--search-and-insights-search.md](features--search-and-insights-search.md#insights-word-analysis)

### Achievements

Achievements turn library milestones into tiered badges on eight tracks, celebrate one newly reached tier in a card and list every track in the Achievements section of Insights.
Fork-changed feature that replaces the contribution milestone prompt. It starts at `AchievementTrack` in `achievements.swift`.

See [features--search-and-insights-insights.md](features--search-and-insights-insights.md#achievements)

## COMPUTER USE

### Computer use agent

The computer use agent observes the active screen and runs one tool action at a time until a spoken task is done or stopped.
Upstream feature. It starts at `ComputerUsePlannerRuntime` in `computer-use-planner-runtime.swift`.

See [features--computer-use.md](features--computer-use.md#computer-use-agent)

### Computer use actions

The computer use actions are the screen reads, clicks, typing, key presses, scrolling, dragging and browser calls that Skilled Transcriber can run on the Mac.
Upstream feature. It starts at `ComputerUseToolRegistry` in `computer-use-tool-registry.swift`.

See [features--computer-use.md](features--computer-use.md#computer-use-actions)

### Cursor overlay

The cursor overlay holds the shared marker for a computer use action and lets the floating indicator decide when to show it.
Upstream feature. It starts at `ComputerUseCursorOverlay` in `computer-use-cursor-overlay.swift`.

See [features--computer-use.md](features--computer-use.md#cursor-overlay)

### Questions during a run

Questions during a run ask the user to pick or type a missing choice before the spoken command continues.
Upstream feature. It starts at `ComputerUseQuestionPresenter` in `computer-use-question.swift`.

See [features--computer-use.md](features--computer-use.md#questions-during-a-run)

### Computer use settings

The Computer Use settings choose the planner, the Planner provider row and model, the thinking effort and the execution timeout.
Upstream feature. It starts at `ComputerUseSettings` in `computer-use-settings.swift`.

See [features--computer-use.md](features--computer-use.md#computer-use-settings)

### On-device planner

The on-device planner chooses each computer use step with a local Gemma model instead of a hosted model.
Upstream feature. It starts at `ComputerUseLocalPlanner` in `computer-use-local-planner.swift`.

See [features--computer-use.md](features--computer-use.md#on-device-planner)

### Browser automation

Browser automation lists and drives Google Chrome tabs for a computer use run through AppleScript.
Upstream feature. It starts at `ComputerUseBrowserAutomation` in `computer-use-browser-automation.swift`.

See [features--computer-use.md](features--computer-use.md#browser-automation)

## EXPORT AND HOOKS

### Export a meeting

The Export menu on a meeting writes its notes, transcript or full record to a Markdown or PDF file.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `MeetingExporter` in `meeting-exporter.swift`.

See [features--export-and-hooks.md](features--export-and-hooks.md#export-a-meeting)

### Automatic Markdown export

Automatic export writes a finished meeting to a folder the user chooses, as Markdown, PDF or both.
Upstream feature that the fork feature `auto-export-overwrite-and-log-rotation` changed. It starts at `MeetingMarkdownAutoExporter` in `meeting-markdown-auto-exporter.swift`.

See [features--export-and-hooks.md](features--export-and-hooks.md#automatic-markdown-export)

### Post-meeting hook

The post-meeting hook runs an executable the user chooses after each completed meeting and records the run in a log.
Upstream feature that the fork feature `harden-meeting-hook-runner` changed. It starts at `MeetingHookRunner` in `meeting-hook-runner.swift`.

See [features--export-and-hooks.md](features--export-and-hooks.md#post-meeting-hook)

### Import from Granola

Granola import reads a Granola CSV or ZIP export and adds each document as a meeting with its summary, notes and transcript.
Upstream feature. It starts at `ImportMeetingsView` in `import-meetings-view.swift`.

See [features--export-and-hooks.md](features--export-and-hooks.md#import-from-granola)

### iCloud sync

The Settings "Sync and storage" section shows private-text-sync state. This local-only build has no iCloud container, so sync stays off and no text leaves the Mac through iCloud sync.
Upstream feature that the fork feature `local-build-settings` changed. It starts at `TranscriberICloudSyncEngine` in `icloud-sync-engine.swift`.

See [features--export-and-hooks.md](features--export-and-hooks.md#icloud-sync)

### Sync with iPhone or iPad

The setup sheet shows a QR code and a copyable link for iPhone or iPad, but this local-only build cannot start discovery or pair a device.
Upstream feature. It starts at `ICloudSyncFlowPolicy` in `iphone-bridge-card.swift`.

See [features--export-and-hooks.md](features--export-and-hooks.md#sync-with-iphone-or-ipad)

### Record origin badge

The record origin badge marks a dictation or meeting that came from an iPhone, an iPad or a Granola import.
Upstream feature. It starts at `SyncOriginDisplay` in `sync-origin-display.swift`.

See [features--export-and-hooks.md](features--export-and-hooks.md#record-origin-badge)

## COMMAND LINE

### Show the command spec

The spec command prints every transcriber-cli command with its usage line, summary and examples as JSON.
Upstream feature that the fork feature `global-search-terms-and-cli-search` changed. It starts at `SpecCommand` in `cli.swift`.

See [features--command-line-history.md](features--command-line-history.md#show-the-command-spec)

### Show resolved paths

The info command reports the support folder and the database file that transcriber-cli resolved, with the bundle and executable paths it found.
Upstream feature. It starts at `InfoCommand` in `cli.swift`.

See [features--command-line-history.md](features--command-line-history.md#show-resolved-paths)

### Read model terms

The model-terms command prints the MedASR terms and the prohibited use policy and records acceptance on this Mac only when the caller passes the accept flag.
Upstream feature. It starts at `ModelTermsCommand` in `model-terms-command.swift`.

See [features--command-line-tools.md](features--command-line-tools.md#read-model-terms)

### Transcribe an audio file

The transcribe command turns a local audio file into text with a local model, or with Mistral when you ask for it, and prints text, Markdown or JSON.
Upstream feature. It starts at `TranscribeCommand` in `transcribe-command.swift`.

See [features--command-line-tools.md](features--command-line-tools.md#transcribe-an-audio-file)

### List meetings

The meetings list command prints recent meetings with the id, title, start time, duration, word count, folder, status and applied template.
Upstream feature. It starts at `MeetingsListCommand` in `cli.swift`.

See [features--command-line-meetings.md](features--command-line-meetings.md#list-meetings)

### Get a meeting

The meetings get command returns one stored meeting as JSON, with the raw transcript, the formatted notes and the audio and recording paths.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `MeetingsGetCommand` in `cli.swift`.

See [features--command-line-meetings.md](features--command-line-meetings.md#get-a-meeting)

### Search meetings

The meetings search command finds stored meetings that hold every word of a query and prints the id, title, start time and an excerpt.
Added by the fork feature `global-search-terms-and-cli-search`. It starts at `MeetingsSearchCommand` in `cli.swift`.

See [features--command-line-meetings.md](features--command-line-meetings.md#search-meetings)

### Update meeting notes

The meetings update-notes command replaces the stored notes of one meeting with text supplied on standard input or in a file. Stored text colors stay on words that did not change.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `MeetingsUpdateNotesCommand` in `cli.swift`.

See [features--command-line-meetings.md](features--command-line-meetings.md#update-meeting-notes)

### List people for speaker naming

The speakers people command lists the people of the meeting library with their person id, their display name and the count of their confirmed voice samples.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersPeopleCommand` in `speakers-command.swift`.

See [features--command-line-speakers.md](features--command-line-speakers.md#list-people-for-speaker-naming)

### Show the speakers of a meeting

The speakers show command lists the speaker labels of one meeting with the applied name, the suggestions and how sure each one is, and the people ruled out.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersShowCommand` in `speakers-command.swift`.

See [features--command-line-speakers.md](features--command-line-speakers.md#show-the-speakers-of-a-meeting)

### Name a speaker label

The speakers assign command names a speaker label of one meeting that has no name yet, locks it and makes its voice teaching evidence, as the label menu of the app does. With --create it first adds a person for a name nobody has.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersAssignCommand` in `speakers-command.swift`.

See [features--command-line-speakers.md](features--command-line-speakers.md#name-a-speaker-label)

### Rename a speaker label

The speakers rename command moves a speaker label of one meeting that already holds a name to another person, with the same lock and teaching rules as a first name. --create adds a person for a name nobody has, and --remove-person deletes the person the label leaves when nothing else uses them.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersRenameCommand` in `speakers-command.swift`.

See [features--command-line-speakers.md](features--command-line-speakers.md#rename-a-speaker-label)

### Clear a speaker name

The speakers clear command removes the name from a speaker label of one meeting, and the label's voice print stops teaching. It is the printed undo of an assign on a label that held nothing else, and with --remove-person the undo of an assign --create.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersClearCommand` in `speakers-command.swift`.

See [features--command-line-speaker-suggestions.md](features--command-line-speaker-suggestions.md#clear-a-speaker-name)

### Accept a speaker suggestion

The speakers accept command turns the name suggestion on one speaker label into a locked user name and keeps the review batch of that suggestion.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersAcceptCommand` in `speakers-command.swift`.

See [features--command-line-speaker-suggestions.md](features--command-line-speaker-suggestions.md#accept-a-speaker-suggestion)

### Reject a speaker suggestion

The speakers reject command records that a speaker label of one meeting is not a given person, removes that person's suggestion or name from the label and stops the matcher proposing them there.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersRejectCommand` in `speakers-command.swift`.

See [features--command-line-speaker-suggestions.md](features--command-line-speaker-suggestions.md#reject-a-speaker-suggestion)

### Remove an unused person

The speakers remove-person command deletes a person nothing in the library refers to, given by id or exact name. When anything still refers to them it refuses, writes nothing and lists what does by kind, count and meeting.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersRemovePersonCommand` in `speakers-command.swift`.

See [features--command-line-speaker-suggestions.md](features--command-line-speaker-suggestions.md#remove-an-unused-person)

### Run the older meetings speaker review

The speakers review run command listens again to the kept recordings of older meetings and stores name suggestions from stored voices as one review batch. It names nothing.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersReviewRunCommand` in `speakers-review-command.swift`.

See [features--command-line-speaker-review.md](features--command-line-speaker-review.md#run-the-older-meetings-speaker-review)

### List speaker review batches

The speakers review list command lists the review batches of the library, newest first, with their start time, meetings and counts.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersReviewListCommand` in `speakers-review-command.swift`.

See [features--command-line-speaker-review.md](features--command-line-speaker-review.md#list-speaker-review-batches)

### Show a speaker review batch

The speakers review show command lists the name rows of one review batch with the meeting, the label, the person, the state and how sure each suggestion is.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersReviewShowCommand` in `speakers-review-command.swift`.

See [features--command-line-speaker-review.md](features--command-line-speaker-review.md#show-a-speaker-review-batch)

### Accept a speaker review batch

The speakers review accept command accepts every suggestion of one review batch that nobody decided yet, one by one, as Accept all on the review sheet of the app does.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersReviewAcceptCommand` in `speakers-review-command.swift`.

See [features--command-line-speaker-review.md](features--command-line-speaker-review.md#accept-a-speaker-review-batch)

### Reject a speaker review batch

The speakers review reject command rejects every suggestion of one review batch that nobody decided yet, so the matcher stops proposing those people on those labels.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersReviewRejectCommand` in `speakers-review-command.swift`.

See [features--command-line-speaker-review.md](features--command-line-speaker-review.md#reject-a-speaker-review-batch)

### Undo a speaker review batch

The speakers review undo command removes one review batch: its voice prints, the names it suggested or applied and the rejections made on its labels since it began.
Added by the fork feature `cli-speaker-assignment`. It starts at `SpeakersReviewUndoCommand` in `speakers-review-command.swift`.

See [features--command-line-speaker-review.md](features--command-line-speaker-review.md#undo-a-speaker-review-batch)

### List the dictionary words

The dictionary list command lists the words of the Skilled Transcriber dictionary with the Dictionary screen's search, filters and sort, the shown and total counts and the tag counts.
Added by the fork feature `cli-dictionary`. It starts at `DictionaryListCommand` in `dictionary-command.swift`.

See [features--command-line-dictionary-tools.md](features--command-line-dictionary-tools.md#list-the-dictionary-words)

### Show a dictionary word

The dictionary show command prints one word of the Skilled Transcriber dictionary, found by its id or by its text.
Added by the fork feature `cli-dictionary`. It starts at `DictionaryShowCommand` in `dictionary-command.swift`.

See [features--command-line-dictionary-words.md](features--command-line-dictionary-words.md#show-a-dictionary-word)

### Add dictionary words

The dictionary add command adds one or more words to the dictionary in config.json, safe while Skilled Transcriber runs, with a dated backup and a check that the words stayed.
Added by the fork feature `cli-dictionary`. It starts at `DictionaryAddCommand` in `dictionary-command.swift`.

See [features--command-line-dictionary-words.md](features--command-line-dictionary-words.md#add-dictionary-words)

### Edit dictionary words

The dictionary edit command changes the replacement, threshold, tags or text of one or more dictionary words in config.json and keeps their ids and added dates.
Added by the fork feature `cli-dictionary`. It starts at `DictionaryEditCommand` in `dictionary-command.swift`.

See [features--command-line-dictionary-words.md](features--command-line-dictionary-words.md#edit-dictionary-words)

### Remove dictionary words

The dictionary remove command removes one or more words, found by id or text, from the dictionary in config.json.
Added by the fork feature `cli-dictionary`. It starts at `DictionaryRemoveCommand` in `dictionary-command.swift`.

See [features--command-line-dictionary-words.md](features--command-line-dictionary-words.md#remove-dictionary-words)

### Import a dictionary file

The dictionary import command merges a portable dictionary file or a Skilled Transcriber config.json into the dictionary in config.json, as the Dictionary screen's import does, and counts what it added, updated, skipped and adjusted.
Added by the fork feature `cli-dictionary`. It starts at `DictionaryImportCommand` in `dictionary-command.swift`.

See [features--command-line-dictionary-tools.md](features--command-line-dictionary-tools.md#import-a-dictionary-file)

### Export the dictionary

The dictionary export command writes the dictionary as the Dictionary screen's portable JSON file to a new path, or returns its words, and never changes config.json.
Added by the fork feature `cli-dictionary`. It starts at `DictionaryExportCommand` in `dictionary-command.swift`.

See [features--command-line-dictionary-tools.md](features--command-line-dictionary-tools.md#export-the-dictionary)

### Try the dictionary on a text

The dictionary apply command runs the dictionary over a text or a meeting transcript, line by line as the app does, and lists each replacement. It saves nothing.
Added by the fork feature `cli-dictionary`. It starts at `DictionaryApplyCommand` in `dictionary-command.swift`.

See [features--command-line-dictionary-tools.md](features--command-line-dictionary-tools.md#try-the-dictionary-on-a-text)

### Manage meeting folders from the command line

The folders commands list, create, rename, move, reorder and delete meeting folders and file meetings, with dry runs, private backups, a confirmed delete and an open-app relay.
Added by the fork feature `cli-meeting-folders`. It starts at `FoldersCommand` in `folders-command.swift`. Every write takes `--dry-run` and answers with `before` and `after`. Folder backups carry no meeting titles. Reorder changes only `folder_order` and retries one overwritten write. Delete without `--confirm` lists what moves and writes nothing. The open app reads folders, meetings and the new order without saving its older order.

See [features--command-line-meetings.md](features--command-line-meetings.md#manage-meeting-folders-from-the-command-line)

### Read and change app settings from the command line

The settings commands list, read, change and reset plain app settings by section, through the running app relay or one key of `config.json`, and refuse secrets, paths and settings-only rows.
Added by the fork feature `cli-settings`. It starts at `SettingsCommand` in `settings-command.swift`. The pure data of each row stands in `SettingsCatalog` in TranscriberCore, and the app keeps each applier. `set` and `reset` write only with `--yes` and read the change back. Keys and paths show as set or not set. The open app applies a relayed change as a Settings click does.

See [features--command-line-tools.md](features--command-line-tools.md#read-and-change-app-settings-from-the-command-line)

### Import files from the command line

The import command reads markdown, text, VTT and SRT files or a folder with the same reader as the app, prints the preview and writes only with `--yes`.
Added by the fork feature `file-import`. It starts at `ImportCommand` in `import-command.swift`. `ImportCLI` shares `FileImportReader` and `DictationStore.importFiles`, refuses bad paths and limits with `invalid_input`, and reads the new meetings back after a confirmed write.

See [features--command-line-meetings.md](features--command-line-meetings.md#import-files-from-the-command-line)

### List dictations

The dictations list command returns recent dictations as JSON rows with their ID, timestamp, duration, word count and app context.
Upstream feature. It starts at `DictationsListCommand` in `cli.swift`.

See [features--command-line-history.md](features--command-line-history.md#list-dictations)

### Get a dictation

The dictations get command returns one dictation record, including its raw text, by ID.
Upstream feature. It starts at `DictationsGetCommand` in `cli.swift`.

See [features--command-line-history.md](features--command-line-history.md#get-a-dictation)

### Sample history

The history sample command returns bounded samples of the selected saved sources for a fixed interval.
Upstream feature. It starts at `HistorySample` in `history-command.swift`.

See [features--command-line-history.md](features--command-line-history.md#sample-history)

### Read a history record

The history read command returns one current text record from a selected history source together with the revision that identifies it.
Upstream feature. It starts at `HistoryRead` in `history-command.swift`.

See [features--command-line-history.md](features--command-line-history.md#read-a-history-record)

### List skills

The skills list command prints the built-in history tasks and the meeting templates that a caller can run over local history.
Upstream feature. It starts at `SkillsList` in `history-command.swift`.

See [features--command-line-history.md](features--command-line-history.md#list-skills)

### Get a skill

The skills get command prints the instructions of one history skill or one meeting template.
Upstream feature. It starts at `SkillsGet` in `history-command.swift`.

See [features--command-line-history.md](features--command-line-history.md#get-a-skill)

### Inspect and drive the running window

The ui commands have the running Skilled Transcriber draw its own window into a PNG, print its accessibility tree and focus, press keys, click and open a sidebar destination, for an agent that checks the real app. Off unless UI inspection is on.
Added by the fork feature `cli-ui-inspection`. It starts at `UICommand` in `ui-command.swift`.

See [features--command-line-tools.md](features--command-line-tools.md#inspect-and-drive-the-running-window)

## APP SHELL

### Menu bar menu

The menu bar menu opens the dashboard, controls meeting recording, switches models and reaches settings and updates.
Upstream feature. It starts at `StatusBarController` in `status-bar-controller.swift`.

See [features--app-shell-menu-bar.md](features--app-shell-menu-bar.md#menu-bar-menu)

### Menu bar icon

A setting chooses the symbol that the app draws in the menu bar and in the idle floating indicator.
Upstream feature. It starts at `MenuBarIconRenderer` in `menu-bar-icon-renderer.swift`.

See [features--app-shell-menu-bar.md](features--app-shell-menu-bar.md#menu-bar-icon)

### Dashboard window

The dashboard window holds every Skilled Transcriber screen in one resizable window and brings the app forward when it opens.
Upstream feature that the fork feature `dark-only-raycast` changed. It starts at `RecentHistoryWindowController` in `recent-history-window-controller.swift`.

See [features--app-shell-menu-bar.md](features--app-shell-menu-bar.md#dashboard-window)

### Sidebar navigation

The sidebar lists the app screens and the meeting folders and changes the screen when a person selects a row.
Upstream feature that the fork features `people-page` and `raycast-layout-search-sidebar` changed. It starts at `SidebarView` in `sidebar-view.swift`, the groups at `SidebarLayout` in `sidebar-layout.swift` and the keys and row accessories at `SidebarShortcuts` in `sidebar-order.swift`. The compact rail scrolls the selected Terminal row into view, and the overlay opens on the row of the page behind it.

See [features--app-shell-sidebar.md](features--app-shell-sidebar.md#sidebar-navigation)

### Group and reorder sidebar rows

A person makes their own sidebar groups and moves rows and groups by dragging, menus, keys or VoiceOver, and the app keeps the layout.
Upstream feature that the fork feature `raycast-layout-search-sidebar` changed: the fixed sidebar sections give way to one Menu list and the person's own groups, with Chat and Terminal fixed above Settings. `SidebarLayout` stores the rows, groups and folds. It starts at `SidebarLayout` in `sidebar-layout.swift`.

See [features--app-shell-sidebar.md](features--app-shell-sidebar.md#group-and-reorder-sidebar-rows)

### Settings page and panes

Settings, Models, Shortcuts and About are one regular page in the main window with its own section navigation, a search over every setting and shortcut, section back and forward history and deep links that land on the right section.
Upstream feature that the fork features `speaker-identification` and `settings-modal` changed. It starts at `SettingsPageView` in `settings-page.swift`, `SettingsSectionHistory` in `settings-page.swift` and `SettingsView` in `settings-view.swift`. Every caller opens the page through `openSettings` on the controller, and the sidebar keeps one Settings row at its foot, selected while the page is open. The page draws the Settings header with Find, Ask and Actions, a full-width search header, a side list of sections from a 1024 point window and one section menu below it, and each pane's groups in cards in a centred 784 point column.

See [features--app-shell-settings.md](features--app-shell-settings.md#settings-page-and-panes)

### Launch at login

The Launch at login switch registers the app as a login item so macOS starts it when the person logs in.
Upstream feature. It starts at `LaunchAtLoginCoordinator` in `launch-at-login-manager.swift`.

See [features--app-shell-preferences.md](features--app-shell-preferences.md#launch-at-login)

### Application menus

The app builds the macOS menu bar with the application menu and the Edit, View, Meeting and Window menus.
Upstream feature that the fork feature `raycast-layout-search-sidebar` changed: the View menu opens seven destinations with Command-1 to Command-7, Dictations on Command-5, Insights on Command-6 and Chat on Command-7 in the default order. It starts at `standardMenus` in `app-delegate.swift`.

See [features--app-shell-menu-bar.md](features--app-shell-menu-bar.md#application-menus)

### Onboarding

The first-start checklist page in a resizable 800 by 560 window: every setup step on one page with a count and progress bar, any step opening in a card and opening again, a skip per step, Finish setup later and Close when all steps are done. A full setup lists seven steps. Dictation alone lists five. Meetings alone and voice notes alone list four. The speech model download, the shortcut recorder, every permission, the practice dictation and the calendar step keep their present behavior inside their cards.
`SetupChecklistLogic` in `onboarding-flow.swift` derives the steps for the chosen use case, the steps the live facts already satisfy and where a stored step opens next. `OnboardingProgress` stores schema six progress with done and skipped steps and reads schema five. It starts at `OnboardingView` in `onboarding-view.swift`.

See [features--app-shell-onboarding.md](features--app-shell-onboarding.md#onboarding)

### Onboarding permission gate

Each permission of first-start setup stands in its own checklist step card with its purpose, status and Allow access action, and `OnboardingPermissionGate` stays authoritative for what a use case needs. A step can be skipped and is not counted as done. Granting a permission marks its step done and opens the next step that waits.
The permission cards draw permission rows for the chosen use case from `OnboardingPermissionGate`, with the meeting start choice in the Sound of the call card. It starts at `OnboardingPermissionGate` in `onboarding-progress.swift`.

See [features--app-shell-onboarding.md](features--app-shell-onboarding.md#onboarding-permission-gate)

### Permissions settings

The Permissions section of Settings lists each system permission with its grant state, a grant button and an always-visible arrow button that opens the matching System Settings pane.
Upstream feature. It starts at `SettingsPermissionRefreshReason` in `settings-view.swift`.

See [features--app-shell-preferences.md](features--app-shell-preferences.md#permissions-settings)

### Permission drag guide

A small floating guide sits over System Settings and shows a draggable row the user can drop into the permission list.
Upstream feature. It starts at `AccessibilityPermissionGuideCopy` in `accessibility-permission-guide-controller.swift`.

See [features--app-shell-onboarding.md](features--app-shell-onboarding.md#permission-drag-guide)

### Shortcuts screen

The Shortcuts screen lists every shortcut of the app in one table grouped by prominent area headings and records a new key for a global shortcut in its key-cap cell. One conflict starts Replace shortcut, and several conflicts are visited in table order.
Upstream feature. It starts at `ShortcutsView` in `shortcuts-view.swift`.

See [features--app-shell-settings.md](features--app-shell-settings.md#shortcuts-screen)

### Theme and appearance

TranscriberTheme holds the colors, fonts and spacing the screens draw from: one achromatic Dark palette, a neutral Mist accent and Inter, all taken from the Raycast Style Reference. The Appearance pane adds the overlay theme picker, whose themes resolve every chrome colour through the same roles and may use their own palette only inside overlay artwork.
Upstream feature that the fork feature `mode-style-references` changed. It starts at `TranscriberTheme` in `design-system/tokens/theme.swift`.

See [features--app-shell-appearance.md](features--app-shell-appearance.md#theme-and-appearance)

### Keyboard focus rings

The shared focus modality shows a focus ring only after keyboard navigation moved focus and clears every stuck ring on a pointer press.
A fork design-system behavior that starts at `TranscriberFocusModalityLogic` in `design-system/tokens/focus-modality.swift`. The shared button styles, tab controls, switches, sliders, menu triggers and custom controls read it.

See [features--app-shell-appearance.md](features--app-shell-appearance.md#keyboard-focus-rings)

### Local theme connector

A local MCP server in transcriber-cli over stdio that lists, reads, creates, updates, applies, deletes and previews meeting overlay themes on Veil's theme tool shape, with sample-data previews, no network call and theme library sync off by default.
Added by the fork feature `veil-connector`. It starts at `ConnectorServer` and `ConnectorCommand` in `transcriber-cli/connector/server.swift`, `ConnectorTools` in `transcriber-cli/connector/tools.swift`, `ConnectorThemeStore` and `ThemeLibrarySync` in `transcriber-cli/connector/theme-store.swift`, and `OverlayThemePreview` in `overlay-theme-preview.swift`.

See [features--app-shell-integrations.md](features--app-shell-integrations.md#local-theme-connector)

### Sound effects

The app plays cue sounds for dictation and model preparation events, and the meeting overlay plays synthesized chimes, Mac system sounds, custom audio files or a Spotify song with an optional music pause and Spotify start.
Upstream feature that the fork feature `veil-sounds` changed. It starts at `SoundController` in `sound-controller.swift` and adds `ChimeSynth` in `chime-synth.swift`, `OverlaySounds` and `OverlaySoundPlayer` in `overlay-sounds.swift`, and `MusicControl` in `music-control.swift`.

See [features--app-shell-appearance.md](features--app-shell-appearance.md#sound-effects)

### App updates

The app checks for application updates through Sparkle and installs a chosen update.
Upstream feature that the fork feature `local-build-settings` changed. It starts at `SparkleUpdateDelegate` in `app-delegate.swift`.

See [features--app-shell-about.md](features--app-shell-about.md#app-updates)

### What's New in Skilled Transcriber

The What's New in Skilled Transcriber menu item opens the feature tour from the application menu or the menu bar icon menu.
Upstream feature. It starts at `showWhatsNew` in `controller.swift`.

See [features--app-shell-about.md](features--app-shell-about.md#whats-new-in-skilled-transcriber)

### Privacy mode

Privacy mode keeps new activity temporary and saves only meetings and their recordings.
Upstream feature. It starts at `ContentPrivacy` in `content-privacy.swift`.

See [features--app-shell-preferences.md](features--app-shell-preferences.md#privacy-mode)

### Diagnostic incident reports

A failure report sheet shows an anonymized diagnostic summary and can open a prefilled GitHub issue for review.
Upstream feature. It starts at `DiagnosticIncidentReportView` in `diagnostic-incident-report-view.swift`.

See [features--app-shell-about.md](features--app-shell-about.md#diagnostic-incident-reports)

### App data and downloaded models

The "Sync and storage" section of Settings shows how much disk space the app data and downloaded models use.
Upstream feature that the fork feature `raycast-full-look` changed. It starts at `LocalStorageUsageView` in `local-storage-usage-view.swift`.

See [features--app-shell-preferences.md](features--app-shell-preferences.md#app-data-and-downloaded-models)

### About screen

The About screen shows the app name, tagline, version, update guidance, support links, app data folder, the app and upstream licenses, a full notices sheet and the libraries the app credits.
Upstream feature. It starts at `AboutView` in `about-view.swift`.

See [features--app-shell-about.md](features--app-shell-about.md#about-screen)

### Feature tour

The feature tour dims the dashboard, points a callout at one control per step and walks the user through the steps of the latest tour.
Upstream feature. It starts at `FeatureTourOverlay` in `feature-tour-view.swift`.

See [features--app-shell-about.md](features--app-shell-about.md#feature-tour)

### Marauder's Map countdown

After a dictation speaks the activation phrase the countdown plays a chosen clip in the seconds before a calendar meeting starts and shows the remaining time in the menu bar.
Upstream feature. It starts at `MaraudersMapDetector` in `marauders-map-detector.swift`.

See [features--app-shell-menu-bar.md](features--app-shell-menu-bar.md#marauders-map-countdown)

### Shortcuts app actions

The app intents give the Shortcuts app and Siri actions that start and stop dictation or a meeting recording and read back the last dictation or the last meeting notes.
Upstream feature. It starts at `TranscriberAppShortcuts` in `app-shortcuts.swift`.

See [features--app-shell-integrations.md](features--app-shell-integrations.md#shortcuts-app-actions)

### Clear history

Clear history deletes every saved dictation or every saved meeting after a destructive confirmation in the Privacy settings pane.
Upstream feature that the fork feature `speaker-identification` changed. It starts at `SettingsClearHistoryButton` in `settings-section-list.swift`.

See [features--app-shell-preferences.md](features--app-shell-preferences.md#clear-history)

### Main window zoom

The View menu zooms the main window like a browser, from 67 to 200 percent, and the app remembers the level.
Added by the fork feature `main-window-zoom`. It starts at `addZoomItems` in `app-delegate.swift`.

See [features--app-shell-menu-bar.md](features--app-shell-menu-bar.md#main-window-zoom)

### Agent terminal

The Terminal page starts a login shell in the operator's agent folder only when the operator clicks Start, shows a permanent notice about where content goes and is off in private mode.
Added by the fork feature `agent-terminal`. It starts at `AgentTerminalStartPolicy` in `agent-terminal-start-policy.swift`.

See [features--app-shell-integrations.md](features--app-shell-integrations.md#agent-terminal)

### Item context menu

Right-clicking, Control-clicking or pressing Shift-F10 on an item opens the shared action panel anchored to it with only that item's actions, and Command-K labels its item and page groups.
Added by the fork feature `item-context-menu`. It starts at `TranscriberContextMenuHostBridge.present` in `item-context-menu.swift` and `TranscriberMenuPanelLayout.place` in `menu-panel.swift`.

See [features--app-shell-menus-and-dialogs.md](features--app-shell-menus-and-dialogs.md#item-context-menu)

### Phosphor icons

Every changeable glyph in the app is a generated Phosphor SwiftUI vector: Bold for line glyphs, Fill for state glyphs, Regular for display sizes of 24 points and up, with composed badges on the sixteen weak matches and a read-time translation for stored SF Symbol names.
Added by the fork feature `phosphor-icons`. It starts at `TranscriberIcon` in `icon.swift`, `TranscriberPhosphorIcon` in `phosphor-icon.swift` and `TranscriberGlyphTranslation` in `glyph-translation.swift`.

See [features--app-shell-appearance.md](features--app-shell-appearance.md#phosphor-icons)

### Custom Menu panel

Every dropdown, context menu, picker list, pop-up button, pull-down, scope chip, status panel and date field is a custom design-system control from the Menu panel v2 family, with a mark column, drill-in pages, type-to-select, the full keyboard table, an AppKit menu accessibility bridge and a custom date field and calendar.
Added by the fork feature `custom-menu-panel`. It starts at `TranscriberActionPanel` in `design-system/organisms/action-panel.swift`, `TranscriberMenuPanelHost` and `TranscriberPopUpButton` in `menu-panel.swift` and `TranscriberDateField` in `date-field.swift`.

See [features--app-shell-menus-and-dialogs.md](features--app-shell-menus-and-dialogs.md#custom-menu-panel)

### Shared dialog

Every question and message of the app draws one shared dialog card, centred in its window over a dim, with one anatomy: a header with its glyph tile, a message that says what follows, and buttons in the order other ways, Cancel, main action. Escape answers Cancel, Return never starts a delete, and a destructive choice takes Command Delete. An NSAlert still carries the buttons, keys and answers under the card.
Added by the fork feature `one-dialog`. It starts at `TranscriberConfirmationContent` in `design-system/organisms/dialog.swift`, with the card at `TranscriberConfirmationCard` and the placement at `TranscriberDialogPlacement`.

See [features--app-shell-menus-and-dialogs.md](features--app-shell-menus-and-dialogs.md#shared-dialog)

### Undo after a delete

A delete waits about eight seconds before it runs. The item leaves the pages at once, a notice at the foot of the window says what was deleted and offers Undo, and Command Z answers through the window's undo history. The wait is held in memory only, so a crash brings the item back. Meetings, folders, dictations, words, templates, prompts, style templates, app formats, themes, chats, voice samples and failed recordings wait this way.
Added by the fork feature `undo-after-delete`. It starts at `PendingDeletes` in `pending-delete.swift`, and the controller asks for each kind in `controller+pending-delete.swift`.

See [features--app-shell-preferences.md](features--app-shell-preferences.md#undo-after-a-delete)

### Responsive sidebar overlay

Below the compact breakpoint the dashboard sidebar starts as the icon rail, opens the full sidebar as a dismissable overlay above the detail, and remembers the regular collapse choice across the round trip.
Added by the fork feature `responsive-sidebar-overlay`. It starts at `DashboardSidebarPresentation` in `dashboard-sidebar-presentation.swift`, `DashboardSidebarOverlay` in `dashboard-sidebar-overlay.swift`, `TranscriberOverlayDismissLayer` in `overlay-dismiss-layer.swift` and `DashboardContentLayout` in `dashboard-root-view.swift`.

See [features--app-shell-sidebar.md](features--app-shell-sidebar.md#responsive-sidebar-overlay)

## FORK FEATURES

The entries below are the fork's. Each line names the fork feature, the entry and whether the fork added or changed it.

| Fork feature | Entry | Mark |
|---|---|---|
| `auto-record-detected-meetings` | [Meeting detection](features--meeting-detection-detected-meetings.md#meeting-detection) | fork-changed |
| `auto-record-detected-meetings` | [Detected meeting prompt](features--meeting-detection-detected-meetings.md#detected-meeting-prompt) | fork-changed |
| `auto-record-detected-meetings` | [Detected meeting notifications](features--meeting-detection-detected-meetings.md#detected-meeting-notifications) | fork-changed |
| `auto-record-detected-meetings` | [Auto-record detected meetings](features--meeting-detection-detected-meetings.md#auto-record-detected-meetings) | fork-added |
| `call-end-detection` | [Call-end detection](features--meeting-detection-call-end.md#call-end-detection) | fork-added |
| `call-end-detection` | [Stop recording automatically](features--meeting-detection-call-end.md#stop-recording-automatically) | fork-changed |
| `call-end-detection` | [Split a stored long recording](features--meetings-library-processing.md#split-a-stored-long-recording) | fork-added |
| `capture-mode-switch` | [Live meeting or In person](features--meeting-recording-live-recording.md#live-meeting-or-in-person) | fork-added |
| `harden-meeting-hook-runner` | [Post-meeting hook](features--export-and-hooks.md#post-meeting-hook) | fork-changed |
| `dictionary-threshold-and-import-diagnostics` | [Matching threshold](features--dictionary-word-matching.md#matching-threshold) | fork-changed |
| `dictionary-threshold-and-import-diagnostics` | [Word replacements](features--dictionary-word-matching.md#word-replacements) | fork-changed |
| `dictionary-threshold-and-import-diagnostics` | [Import and export the dictionary](features--dictionary-dictionary-screen.md#import-and-export-the-dictionary) | fork-changed |
| `global-search-terms-and-cli-search` | [Global search panel](features--search-and-insights-search.md#global-search-panel) | fork-changed |
| `global-search-terms-and-cli-search` | [Show the command spec](features--command-line-history.md#show-the-command-spec) | fork-changed |
| `global-search-terms-and-cli-search` | [Search meetings](features--command-line-meetings.md#search-meetings) | fork-added |
| `template-transfer-and-snapshot-fallback` | [Meeting note templates](features--summaries-and-templates-templates.md#meeting-note-templates) | fork-changed |
| `template-transfer-and-snapshot-fallback` | [Templates manager](features--summaries-and-templates-templates.md#templates-manager) | fork-changed |
| `template-transfer-and-snapshot-fallback` | [Export and import templates](features--summaries-and-templates-summaries.md#export-and-import-templates) | fork-added |
| `template-transfer-and-snapshot-fallback` | [Re-summarize a meeting](features--summaries-and-templates-summaries.md#re-summarize-a-meeting) | fork-changed |
| `late-calendar-auto-record` | [Calendar auto-record](features--meeting-detection-scheduled-meetings.md#calendar-auto-record) | fork-changed |
| `meeting-now-overlay` | [Meeting now overlay](features--meeting-detection-meeting-now.md#meeting-now-overlay) | fork-added |
| `summary-output-language-and-length-guard` | [Meeting notes by a model](features--summaries-and-templates-summaries.md#meeting-notes-by-a-model) | fork-changed |
| `summary-output-language-and-length-guard` | [Summary output language](features--summaries-and-templates-summaries.md#summary-output-language) | fork-added |
| `summary-output-language-and-length-guard` | [Transcript length guard](features--summaries-and-templates-summaries.md#transcript-length-guard) | fork-added |
| `auto-export-overwrite-and-log-rotation` | [Automatic Markdown export](features--export-and-hooks.md#automatic-markdown-export) | fork-changed |
| `system-diarization-failure-signal` | [Speaker labeling failure signal](features--meeting-recording-speakers.md#speaker-labeling-failure-signal) | fork-added |
| `defer-forced-chunk-rotation-to-speech-end` | [Chunk cut waits for the speech end](features--meeting-recording-audio-capture.md#chunk-cut-waits-for-the-speech-end) | fork-changed |
| `meeting-chat-excerpt-cap-and-stop-words` | [Chat passage retrieval](features--meeting-chat-answers.md#chat-passage-retrieval) | fork-changed |
| `meeting-chat-excerpt-cap-and-stop-words` | [Insights word analysis](features--search-and-insights-search.md#insights-word-analysis) | fork-changed |
| `meeting-custom-words` | [Whisper speech backend](features--transcription-models-local-backends.md#whisper-speech-backend) | fork-changed |
| `meeting-custom-words` | [Live transcript](features--meeting-recording-live-recording.md#live-transcript) | fork-changed |
| `meeting-custom-words` | [Import an audio file](features--meeting-recording-meeting-lifecycle.md#import-an-audio-file) | fork-changed |
| `meeting-custom-words` | [Re-transcribe a recording](features--meetings-library-processing.md#re-transcribe-a-recording) | fork-changed |
| `meeting-custom-words` | [Dictionary in meeting transcripts](features--dictionary-word-matching.md#dictionary-in-meeting-transcripts) | fork-added |
| `meeting-custom-words` | [Vocabulary prompt for meeting models](features--dictionary-word-matching.md#vocabulary-prompt-for-meeting-models) | fork-added |
| `meeting-custom-words` | [Custom word matching](features--dictionary-word-matching.md#custom-word-matching) | fork-changed |
| `dictionary-sort-filter-tags` | [Dictionary screen](features--dictionary-dictionary-screen.md#dictionary-screen) | fork-changed |
| `dictionary-sort-filter-tags` | [Word suggestions from corrections](features--dictionary-word-matching.md#word-suggestions-from-corrections) | fork-changed |
| `dictionary-sort-filter-tags` | [Dictionary search, sort and filters](features--dictionary-dictionary-screen.md#dictionary-search-sort-and-filters) | fork-added |
| `dictionary-sort-filter-tags` | [Dictionary tags](features--dictionary-dictionary-screen.md#dictionary-tags) | fork-added |
| `dictionary-sort-filter-tags` | [Dictionary bulk actions](features--dictionary-dictionary-screen.md#dictionary-bulk-actions) | fork-added |
| `local-build-settings` | [iCloud sync](features--export-and-hooks.md#icloud-sync) | fork-changed |
| `local-build-settings` | [App updates](features--app-shell-about.md#app-updates) | fork-changed |
| `speaker-identification` | [Voice memory](features--meeting-recording-speakers.md#voice-memory) | fork-added |
| `speaker-identification` | [Automatic speaker naming](features--meeting-recording-speakers.md#automatic-speaker-naming) | fork-added |
| `speaker-identification` | [Live speaker names](features--meeting-recording-live-recording.md#live-speaker-names) | fork-added |
| `speaker-identification` | [Name a speaker](features--meetings-library-speaker-names.md#name-a-speaker) | fork-added |
| `speaker-identification` | [Speaker name suggestions](features--meetings-library-speaker-names.md#speaker-name-suggestions) | fork-added |
| `speaker-identification` | [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) | fork-added |
| `speaker-identification` | [Speaker names after a re-transcription](features--meetings-library-speaker-names.md#speaker-names-after-a-re-transcription) | fork-added |
| `speaker-identification` | [Review older meetings for speaker names](features--meetings-library-speaker-names.md#review-older-meetings-for-speaker-names) | fork-added |
| `people-page` | [People page](features--meetings-library-people-page.md#people-page) | fork-added |
| `people-page` | [Voice samples of a person](features--meetings-library-people.md#voice-samples-of-a-person) | fork-added |
| `people-page` | [Forget stored voices](features--meetings-library-people.md#forget-stored-voices) | fork-added |
| `people-page` | [Voice match calibration](features--meetings-library-people.md#voice-match-calibration) | fork-added |
| `speaker-identification` | [Clear history](features--app-shell-preferences.md#clear-history) | fork-changed |
| `speaker-identification` | [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) | fork-changed |
| `people-page` | [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) | fork-changed |
| `speaker-identification` | [Get a meeting](features--command-line-meetings.md#get-a-meeting) | fork-changed |
| `speaker-identification` | [Update meeting notes](features--command-line-meetings.md#update-meeting-notes) | fork-changed |
| `speaker-identification` | [Export a meeting](features--export-and-hooks.md#export-a-meeting) | fork-changed |
| `speaker-identification` | [Chat citations](features--meeting-chat-answers.md#chat-citations) | fork-changed |
| `speaker-identification` | [Export a chat answer](features--meeting-chat-answers.md#export-a-chat-answer) | fork-changed |
| `speaker-identification` | [Chat library and document tools](features--meeting-chat-answers.md#chat-library-and-document-tools) | fork-changed |
| `mic-bleed-transcript` | [Microphone bleed filter](features--meeting-recording-audio-capture.md#microphone-bleed-filter) | fork-added |
| `mic-bleed-transcript` | [Echo cancellation](features--meeting-recording-audio-capture.md#echo-cancellation) | fork-changed |
| `speaker-identification` | [Identify in-room speakers](features--meeting-recording-speakers.md#identify-in-room-speakers) | fork-changed |
| `speaker-identification` | [Resume a finished meeting](features--meeting-recording-meeting-lifecycle.md#resume-a-finished-meeting) | fork-changed |
| `speaker-identification` | [Speaker labels](features--meeting-recording-speakers.md#speaker-labels) | fork-changed |
| `speaker-identification` | [People directory](features--meetings-library-people.md#people-directory) | fork-changed |
| `speaker-identification` | [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) | fork-changed |
| `cli-speaker-assignment` | [List people for speaker naming](features--command-line-speakers.md#list-people-for-speaker-naming) | fork-added |
| `cli-speaker-assignment` | [Show the speakers of a meeting](features--command-line-speakers.md#show-the-speakers-of-a-meeting) | fork-added |
| `cli-speaker-assignment` | [Name a speaker label](features--command-line-speakers.md#name-a-speaker-label) | fork-added |
| `cli-speaker-assignment` | [Rename a speaker label](features--command-line-speakers.md#rename-a-speaker-label) | fork-added |
| `cli-speaker-assignment` | [Clear a speaker name](features--command-line-speaker-suggestions.md#clear-a-speaker-name) | fork-added |
| `cli-speaker-assignment` | [Accept a speaker suggestion](features--command-line-speaker-suggestions.md#accept-a-speaker-suggestion) | fork-added |
| `cli-speaker-assignment` | [Reject a speaker suggestion](features--command-line-speaker-suggestions.md#reject-a-speaker-suggestion) | fork-added |
| `cli-speaker-assignment` | [Remove an unused person](features--command-line-speaker-suggestions.md#remove-an-unused-person) | fork-added |
| `cli-speaker-assignment` | [Run the older meetings speaker review](features--command-line-speaker-review.md#run-the-older-meetings-speaker-review) | fork-added |
| `cli-speaker-assignment` | [List speaker review batches](features--command-line-speaker-review.md#list-speaker-review-batches) | fork-added |
| `cli-speaker-assignment` | [Show a speaker review batch](features--command-line-speaker-review.md#show-a-speaker-review-batch) | fork-added |
| `cli-speaker-assignment` | [Accept a speaker review batch](features--command-line-speaker-review.md#accept-a-speaker-review-batch) | fork-added |
| `cli-speaker-assignment` | [Reject a speaker review batch](features--command-line-speaker-review.md#reject-a-speaker-review-batch) | fork-added |
| `cli-speaker-assignment` | [Undo a speaker review batch](features--command-line-speaker-review.md#undo-a-speaker-review-batch) | fork-added |
| `cli-dictionary` | [List the dictionary words](features--command-line-dictionary-tools.md#list-the-dictionary-words) | fork-added |
| `cli-dictionary` | [Show a dictionary word](features--command-line-dictionary-words.md#show-a-dictionary-word) | fork-added |
| `cli-dictionary` | [Add dictionary words](features--command-line-dictionary-words.md#add-dictionary-words) | fork-added |
| `cli-dictionary` | [Edit dictionary words](features--command-line-dictionary-words.md#edit-dictionary-words) | fork-added |
| `cli-dictionary` | [Remove dictionary words](features--command-line-dictionary-words.md#remove-dictionary-words) | fork-added |
| `cli-dictionary` | [Import a dictionary file](features--command-line-dictionary-tools.md#import-a-dictionary-file) | fork-added |
| `cli-dictionary` | [Export the dictionary](features--command-line-dictionary-tools.md#export-the-dictionary) | fork-added |
| `cli-dictionary` | [Try the dictionary on a text](features--command-line-dictionary-tools.md#try-the-dictionary-on-a-text) | fork-added |
| `cli-meeting-folders` | [Manage meeting folders from the command line](features--command-line-meetings.md#manage-meeting-folders-from-the-command-line) | fork-added |
| `cli-settings` | [Read and change app settings from the command line](features--command-line-tools.md#read-and-change-app-settings-from-the-command-line) | fork-added |
| `do-not-share` | [Do not share](features--meetings-library-meeting-detail.md#do-not-share) | fork-added |
| `file-import` | [Import files as meetings](features--meetings-library-folders.md#import-files-as-meetings) | fork-added |
| `file-import` | [Import files from the command line](features--command-line-meetings.md#import-files-from-the-command-line) | fork-added |
| `main-window-zoom` | [Main window zoom](features--app-shell-menu-bar.md#main-window-zoom) | fork-added |
| `agent-terminal` | [Agent terminal](features--app-shell-integrations.md#agent-terminal) | fork-added |
| `two-channel-recording` | [Recording file format](features--meeting-recording-recording-files.md#recording-file-format) | fork-changed |
| `two-channel-recording` | [Re-transcribe a recording](features--meetings-library-processing.md#re-transcribe-a-recording) | fork-changed |
| `automatic-full-pass` | [Automatic full pass after a meeting](features--meetings-library-processing.md#automatic-full-pass-after-a-meeting) | fork-added |
| `mlx-speech-models` | [Granite Speech backend](features--transcription-models-mlx-backends.md#granite-speech-backend) | fork-added |
| `mlx-speech-models` | [Voxtral backend](features--transcription-models-mlx-backends.md#voxtral-backend) | fork-added |
| `mlx-speech-models` | [Transcribe an audio file](features--command-line-tools.md#transcribe-an-audio-file) | fork-changed |
| `meeting-notes-toolbar` | [Meeting notes editing](features--meetings-library-notes.md#meeting-notes-editing) | fork-changed |
| `meetings-list-review` | [Meetings screen](features--meetings-library-meetings-list.md#meetings-screen) | fork-changed |
| `meetings-list-review` | [Meeting folders](features--meetings-library-folders.md#meeting-folders) | fork-changed |
| `meetings-list-review` | [Folder browser](features--meetings-library-folders.md#folder-browser) | fork-changed |
| `meetings-list-review` | [Meeting list filters](features--meetings-library-meetings-list.md#meeting-list-filters) | fork-changed |
| `meetings-list-review` | [People directory](features--meetings-library-people.md#people-directory) | fork-changed |
| `transcript-and-player-review` | [Recording player](features--meetings-library-playback.md#recording-player) | fork-changed |
| `transcript-and-player-review` | [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) | fork-changed |
| `transcript-and-player-review` | [Global search panel](features--search-and-insights-search.md#global-search-panel) | fork-changed |
| `live-meeting-layout` | [Live transcript](features--meeting-recording-live-recording.md#live-transcript) | fork-changed |
| `live-meeting-layout` | [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) | fork-changed |
| `live-meeting-layout` | [Rich text notes editor](features--meetings-library-notes.md#rich-text-notes-editor) | fork-changed |
| `mode-style-references` | [Theme and appearance](features--app-shell-appearance.md#theme-and-appearance) | fork-changed |
| `mode-style-references` | [Keyboard focus rings](features--app-shell-appearance.md#keyboard-focus-rings) | fork-changed |
| `dark-only-raycast` | [Dashboard window](features--app-shell-menu-bar.md#dashboard-window) | fork-changed |
| `raycast-full-look` | [App data and downloaded models](features--app-shell-preferences.md#app-data-and-downloaded-models) | fork-changed |
| `raycast-layout-pilot` | [Today overview](features--meetings-library-today.md#today-overview) | fork-added |
| `raycast-layout-pilot` | [Meetings list keyboard and actions](features--meetings-library-meetings-list.md#meetings-list-keyboard-and-actions) | fork-added |
| `raycast-layout-meeting-detail` | [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) | fork-changed |
| `raycast-layout-timeline-dictations` | [Meetings activity feed](features--meetings-library-today.md#meetings-activity-feed) | fork-changed |
| `raycast-layout-timeline-dictations` | [Dictations history](features--dictation-history.md#dictations-history) | fork-changed |
| `raycast-layout-search-sidebar` | [Global search panel](features--search-and-insights-search.md#global-search-panel) | fork-changed |
| `raycast-layout-search-sidebar` | [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) | fork-changed |
| `raycast-layout-search-sidebar` | [Reorder sidebar items and sections](features--app-shell-sidebar.md#group-and-reorder-sidebar-rows) | fork-changed |
| `raycast-layout-search-sidebar` | [Application menus](features--app-shell-menu-bar.md#application-menus) | fork-changed |
| `cli-ui-inspection` | [Inspect and drive the running window](features--command-line-tools.md#inspect-and-drive-the-running-window) | fork-added |
| `item-context-menu` | [Item context menu](features--app-shell-menus-and-dialogs.md#item-context-menu) | fork-added |
| `chat-skills-menu` | [Chat skills](features--meeting-chat-answers.md#chat-skills) | fork-added |
| `chat-settings-and-model-selector` | [Chat model choice](features--meeting-chat-answers.md#chat-model-choice) | fork-changed |
| `settings-modal` | [Settings page and panes](features--app-shell-settings.md#settings-page-and-panes) | fork-changed |
| `stop-and-discard` | [Discard a recording](features--meeting-recording-recording-control.md#discard-a-recording) | fork-changed |
| `phosphor-icons` | [Phosphor icons](features--app-shell-appearance.md#phosphor-icons) | fork-added |
| `custom-menu-panel` | [Custom Menu panel](features--app-shell-menus-and-dialogs.md#custom-menu-panel) | fork-added |
| `responsive-sidebar-overlay` | [Responsive sidebar overlay](features--app-shell-sidebar.md#responsive-sidebar-overlay) | fork-added |
| `veil-sounds` | [Sound effects](features--app-shell-appearance.md#sound-effects) | fork-changed |
| `veil-connector` | [Local theme connector](features--app-shell-integrations.md#local-theme-connector) | fork-added |
| `insights-achievements` | [Achievements](features--search-and-insights-insights.md#achievements) | fork-changed |
| `mistral-transcription` | [Mistral transcription](features--transcription-models-hosted-backends.md#mistral-transcription) | fork-added |
| `meeting-model-choice` | [Model choice per meeting](features--meeting-recording-live-recording.md#model-choice-per-meeting) | fork-added |
| `insights-editable-cards` | [Insights](features--search-and-insights-insights.md#insights) | fork-changed |
| `calendar-day-view` | [Calendar day](features--meetings-library-calendar-page.md#calendar-day) | fork-added |
