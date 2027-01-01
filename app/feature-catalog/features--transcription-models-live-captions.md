---
title: "Skilled Transcriber app: TRANSCRIPTION MODELS"
description: "Feature catalog for the TRANSCRIPTION MODELS category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "nemotron streaming backend"
  - "nemotron 3.5"
  - "nemotron 3.5 multilingual"
  - "nemotron language"
  - "live transcript model"
  - "parakeet live"
  - "parakeet live caption"
  - "default live caption model"
  - "parakeet-eou-320ms"
  - "preview of the final model"
  - "final model live preview"
  - "live caption preview of the final model"
  - "selected_model_buffered"
---

# Skilled Transcriber app: TRANSCRIPTION MODELS

## Nemotron streaming backend

The Nemotron streaming backend turns speech into live text while dictation or a meeting is running.

Users meet it as the "Nemotron 3.5 Multilingual" card on the "Models" screen and as the "Language" row under "Final transcript" in Settings.

### How It Works

The "Nemotron 3.5 Multilingual" row sits under the "Live meetings" heading of the "Models" list, and selecting it shows its card in the pane. "Set active" makes it the live caption backend and turns on live streaming partials. This backend supplies both the live text and the saved transcript. When the installed revision differs from the repository revision, the row's chip reads "Update" and the pane shows the `ModelsUpdateNoticeLogic` notice saying whether updating switches Dictation to the new build, with an "Update" button. That button, Return and Command K all open one confirmation first, because the update removes the installed files before the new build downloads. `resolveManifest` asks for the current commit first and downloads the files of that commit, so the recorded revision is always the one that was installed. The large files are checked against their SHA-256 digest. The repository gives no such digest for the small text files, which are checked by size. A download needs that answer and stops with an error without it.

`Nemotron35StreamingTranscriber` loads the preprocessor, encoder, decoder and joint Core ML models. It keeps a stream state and decodes one `chunkSamples` chunk at a time. The meeting engine buffers captured audio, appends each decoded chunk to the running text and sends the text of the open part to the caption handler. At the end of each part of speech it fills the last chunk with silence, reads it and starts empty, so no word that was still held back is written again in the next part. A pause, a break in the source and a change of live model start it empty too. A part that the model only half heard, or heard no words in, takes its text from the recording. The full-file path walks the same chunks and returns the joined text.

The "Language" menu on the card and the "Language" row in Settings map a choice to a `promptId`. `auto` selects the auto-detect id. When Nemotron is the dictation model, a hands-free session starts a streaming dictation session, and in paste mode words appear in the active app while the user speaks, unless an app formatting rule buffers the session. A held key records first and transcribes on release. A language change calls `setNemotron35PromptId` before the next session starts.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/nemotron35-streaming-backend.swift` | Shared | line 20: Nemotron35StreamingTranscriber loads the Core ML bundle, decodes streaming chunks and transcribes full files |
| `native/sources/transcriber-core/nemotron35-model-store.swift` | Shared | Stores the model files and records the installed revision |
| `native/sources/native-app/meeting-streaming-partial-session.swift` | Shared | Feeds meeting audio to the Nemotron transcriber and publishes the running text |
| `native/sources/native-app/models-view.swift` | Handler | Draws the "Nemotron 3.5 Multilingual" card with the "Language" menu and the update control |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Language" row under "Final transcript" with the `nemotron_language` control |
| `native/sources/native-app/settings-definitions.swift` | Shared | Defines the `nemotron_language` setting |
| `native/sources/native-app/transcription-runtime.swift` | Shared | Holds the selected prompt id and routes full-file dictation to the transcriber |
| `native/sources/native-app/controller.swift` | Handler | Saves the language choice and starts the streaming dictation session |
| `native/sources/native-app/models.swift` | Shared | Defines `BackendOption.nemotron35Multilingual`, `Nemotron35Language` and `MeetingLiveCaptionBackend` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/model-download-coordinator-tests.swift` | Automated test | Covers the commit, the file list and the digests of a Nemotron download |
| `native/tests/transcriber-tests/nemotron-streaming-tests.swift` | Automated test | Covers `Nemotron35StreamingTranscriber` stream state, chunk decoding and file ownership |

### Related

- Origin: upstream
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls
- [Apple Speech backend](features--transcription-models-local-backends.md#apple-speech-backend) - Covers the other live caption backend that also writes the saved transcript

## Parakeet Live live caption model

The Parakeet Live model is the default live caption backend and writes fast English captions during meetings.

A person meets it as the "Parakeet Live" card under the "Live meetings" heading of the "Models" screen. The card carries a "~430 MB" size label and its pane reads "Fast English captions during meetings. This is a preview. Your meeting model creates the transcript you keep." It is the backend the app picks when nothing else is chosen, and the command line accepts it as `parakeet-eou-320ms`.

### How It Works

`MeetingLiveCaptionBackend.parakeetRealtimeEOU` declares the backend with the raw value `parakeet_realtime_eou`, and `defaultBackend` returns it, so a setup that never chose a live caption backend uses this one. The model store `MeetingLiveCaptionModelStore` holds the label "Parakeet Live", the size label "~430 MB", the model id `ModelSourceTable.parakeetRealtimeEOU320` and the repository `Repo.parakeetEou320`. Its download plan is `ManagedASRModelPlans.parakeetRealtimeEOU320()`.

The "Models" screen draws the card under the "Live meetings" heading with the pane text "Fast English captions during meetings. This is a preview. Your meeting model creates the transcript you keep." When the model is downloaded but not active, the pane offers "Set active" (and the action panel offers the same action), which sets `meetingLiveCaptionBackend` to `parakeet_realtime_eou` and turns on `enableLiveStreamingPartials`. A "Delete" action removes the downloaded files after a confirmation. The model supports English only, which `MeetingModelLanguages.supported(by:)` reports for this backend.

The command line accepts the model as `parakeet-eou-320ms` in `transcriber-cli transcribe --model` and routes it to the streaming transcriber.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 1084: parakeetRealtimeEOU declares the backend, line 1090: defaultBackend returns it |
| `native/sources/native-app/meeting-streaming-partial-session.swift` | Shared | line 14: MeetingLiveCaptionModelStore holds the label, size, model id and repository |
| `native/sources/native-app/models-view.swift` | Handler | line 258: ModelsListEntry draws the "Parakeet Live" card under "Live meetings", line 2607: liveCaptionActions offers Set active and Delete |
| `native/sources/native-app/meeting-model-menu.swift` | Shared | line 30: parakeetRealtimeEOU reports English as the only supported language |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Shared | line 385: parakeetRealtimeEOU320 defines the download plan |
| `native/sources/transcriber-cli/transcribe-command.swift` | Shared | line 28: parakeetEou320ms accepts the CLI value "parakeet-eou-320ms" |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | Checks that the CLI accepts "parakeet-eou-320ms" as a model argument |

### Related

- Origin: upstream
- [Nemotron streaming backend](#nemotron-streaming-backend) - Covers the other streaming live caption backend
- [Apple Speech backend](features--transcription-models-local-backends.md#apple-speech-backend) - Covers the system managed live caption backend
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls

## Preview of the final model live caption backend

The live model list offers a preview of the final model, which writes live text from the model chosen for the final transcript while a meeting runs.

The live model list offers "Preview of the final model", a live caption backend that writes live text from the model chosen for the final transcript while a meeting runs.

A user meets it as a row of the live model list behind the meeting model control and as a choice of the "Live transcript model" setting in the "Meetings" pane, where the line under its name reads "Experimental preview".

### How It Works

#### The backend

`MeetingLiveCaptionBackend.selectedModelBuffered` declares the backend with the raw value `selected_model_buffered` and the label "Preview of the final model". It is a way to show text and not a model: its `maker` is nil, it has no files of its own, it is not hosted and it writes no final transcript, because `producesFinalTranscript` holds only for the Nemotron and Apple Speech backends.

#### Availability

The backend is available only when the final model can preview. `supportsBufferedLiveTranscription` holds for the Parakeet, Whisper and Bodhan families, and the live model list and the Settings choice ask for that support together with a downloaded final model. When the final model cannot preview, the list keeps the row with the blocked reason "The final model on this Mac has no preview" and the Settings choice says "Needs a downloaded Parakeet, Whisper or Bodhan final model"

#### Running the preview

When the backend runs, `MeetingLiveCaptionModelStore.makeEngines` builds a `BufferedMeetingPartialEngine` for the microphone and one for the system audio from the final model's buffered session factory, and a missing factory stops the live captions with an error. The segment finalizer returns the committed segments untouched for this backend, so the preview never replaces what the final model already wrote. The Settings description reads "Previews the selected Parakeet or Whisper model while recording. Completed segments remain authoritative." and, when the final model cannot preview, "Choose Parakeet or Whisper as the final model to enable this preview."

#### Hosted fallback

A hosted live model that drops out hands live text to a local one through `MeetingModelResolver.liveFallback`: Parakeet Live when it is downloaded, else the preview of the final model when the final model supports it, else no live text.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 1087: selectedModelBuffered declares the backend with the raw value selected_model_buffered, line 153: its label is "Preview of the final model" |
| `native/sources/native-app/models.swift` | Shared | line 371: supportsBufferedLiveTranscription names the Parakeet, Whisper and Bodhan families that can preview |
| `native/sources/native-app/models.swift` | Shared | line 1087: selectedModelBuffered returns a nil maker, because the preview is a way to show text and not a model |
| `native/sources/native-app/meeting-model-menu.swift` | Shared | line 288: finalModelHasPreview blocks the row with the no-preview reason from MeetingCopy.Model |
| `native/sources/native-app/meeting-model-surfaces.swift` | Shared | line 101: finalModelHasPreview asks for buffered support and a downloaded final model |
| `native/sources/native-app/meeting-streaming-partial-session.swift` | Shared | line 80: selectedModelBuffered builds the buffered engines from the final model's session factory |
| `native/sources/native-app/meeting-model-choice.swift` | Shared | line 406: selectedModelBuffered takes over live text when a hosted model drops out and the final model supports the preview |
| `native/sources/native-app/settings-definitions.swift` | Handler | line 721: selectedModelBuffered stays unavailable without a downloaded Parakeet, Whisper or Bodhan final model |
| `native/sources/native-app/settings-view.swift` | Handler | line 285: selectedModelBuffered draws the description line under the live transcript setting |
| `native/sources/native-app/meeting-session.swift` | Shared | line 1010: selectedModelBuffered keeps the committed segments authoritative |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/buffered-live-transcription-policy-tests.swift` | Automated test | Checks that a stored choice of the preview resolves back to it and writes no final transcript |
| `native/tests/transcriber-tests/model-maker-tests.swift` | Automated test | Checks that every live caption backend but the preview names a maker |

### Related

- Origin: upstream
- [Parakeet Live live caption model](#parakeet-live-live-caption-model) - Covers the default live caption backend the fallback prefers
- [Model choice per meeting](features--meeting-recording-live-recording.md#model-choice-per-meeting) - Describes the control whose live model list holds this row
- [Watch text appear](features--dictation-live.md#watch-text-appear) - Covers the buffered preview the dictation screen offers
