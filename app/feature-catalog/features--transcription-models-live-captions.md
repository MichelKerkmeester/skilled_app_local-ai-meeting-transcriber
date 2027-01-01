---
title: "Skilled Transcriber app: Transcription models, live captions"
description: "Feature catalog for the transcription models category of the app skill."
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

# Skilled Transcriber app: Transcription models, live captions

[All features](feature-catalog.md) · [Nemotron streaming backend](#nemotron-streaming-backend) · [Parakeet Live live caption model](#parakeet-live-live-caption-model) · [Preview of the final model live caption backend](#preview-of-the-final-model-live-caption-backend)

---

## Nemotron streaming backend

Use this backend to turn speech into live text while you dictate or while a meeting runs. You meet it as the "Nemotron 3.5 Multilingual" card on the "Models" screen and as the "Language" row under "Final transcript" in Settings.

### How it works

#### The card on the Models screen

- The "Nemotron 3.5 Multilingual" row sits under the "Live meetings" heading of the "Models" list. Selecting it shows its card in the pane.
- "Set active" makes it the live caption backend and turns on live streaming partials.
- This backend supplies both the live text and the saved transcript.

#### Updates

- When the installed revision differs from the repository revision, the row's chip reads "Update" and the pane shows the `ModelsUpdateNoticeLogic` notice. It says whether updating switches Dictation to the new build and carries an "Update" button.
- That button, Return and Command K all open one confirmation first, because the update removes the installed files before the new build downloads.
- `resolveManifest` asks for the current commit first and downloads the files of that commit, so the recorded revision is always the one that was installed.
- The large files are checked against their SHA-256 digest. The repository gives no such digest for the small text files, which are checked by size.
- A download needs that answer and stops with an error without it.

#### Streaming

- `Nemotron35StreamingTranscriber` loads the preprocessor, encoder, decoder and joint Core ML models. It keeps a stream state and decodes one `chunkSamples` chunk at a time.
- The meeting engine buffers captured audio, appends each decoded chunk to the running text and sends the text of the open part to the caption handler.
- At the end of each part of speech it fills the last chunk with silence, reads it and starts empty, so no word that was still held back is written again in the next part.
- A pause, a break in the source and a change of live model start it empty too.
- A part that the model only half heard, or heard no words in, takes its text from the recording.
- The full-file path walks the same chunks and returns the joined text.

#### Language and dictation

- The "Language" menu on the card and the "Language" row in Settings map a choice to a `promptId`. `auto` selects the auto-detect id.
- When Nemotron is the dictation model, a hands-free session starts a streaming dictation session, and in paste mode words appear in the active app while the user speaks, unless an app formatting rule buffers the session.
- A held key records first and transcribes on release.
- A language change calls `setNemotron35PromptId` before the next session starts.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/nemotron35-streaming-backend.swift` | Code | line 20: Nemotron35StreamingTranscriber loads the Core ML bundle, decodes streaming chunks and transcribes full files |
| `native/sources/transcriber-core/nemotron35-model-store.swift` | Code | Stores the model files and records the installed revision |
| `native/sources/native-app/meeting-streaming-partial-session.swift` | Code | Feeds meeting audio to the Nemotron transcriber and publishes the running text |
| `native/sources/native-app/models-view.swift` | Code | Draws the "Nemotron 3.5 Multilingual" card with the "Language" menu and the update control |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "Language" row under "Final transcript" with the `nemotron_language` control |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `nemotron_language` setting |
| `native/sources/native-app/transcription-runtime.swift` | Code | Holds the selected prompt id and routes full-file dictation to the transcriber |
| `native/sources/native-app/controller.swift` | Code | Saves the language choice and starts the streaming dictation session |
| `native/sources/native-app/models.swift` | Code | Defines `BackendOption.nemotron35Multilingual`, `Nemotron35Language` and `MeetingLiveCaptionBackend` |
| `native/tests/transcriber-tests/model-download-coordinator-tests.swift` | Test | Covers the commit, the file list and the digests of a Nemotron download |
| `native/tests/transcriber-tests/nemotron-streaming-tests.swift` | Test | Covers `Nemotron35StreamingTranscriber` stream state, chunk decoding and file ownership |

Origin: upstream

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls
- [Apple Speech backend](features--transcription-models-local-backends.md#apple-speech-backend) - Covers the other live caption backend that also writes the saved transcript

---

## Parakeet Live live caption model

Use Parakeet Live for fast English captions while a meeting runs. The app picks it when nothing else is chosen. You meet it as the "Parakeet Live" card under the "Live meetings" heading of the "Models" screen, with a "~430 MB" size label.

### How it works

- `MeetingLiveCaptionBackend.parakeetRealtimeEOU` declares the backend with the raw value `parakeet_realtime_eou`, and `defaultBackend` returns it, so a setup that never chose a live caption backend uses this one.
- The model store `MeetingLiveCaptionModelStore` holds the label "Parakeet Live", the size label "~430 MB", the model id `ModelSourceTable.parakeetRealtimeEOU320` and the repository `Repo.parakeetEou320`. Its download plan is `ManagedASRModelPlans.parakeetRealtimeEOU320()`.
- The "Models" screen draws the card under the "Live meetings" heading with the pane text "Fast English captions during meetings. This is a preview. Your meeting model creates the transcript you keep."
- When the model is downloaded but not active, the pane offers "Set active" (and the action panel offers the same action), which sets `meetingLiveCaptionBackend` to `parakeet_realtime_eou` and turns on `enableLiveStreamingPartials`.
- A "Delete" action removes the downloaded files after a confirmation.
- The command line accepts the model as `parakeet-eou-320ms` in `transcriber-cli transcribe --model` and routes it to the streaming transcriber.

### Limits

- The model supports English only, which `MeetingModelLanguages.supported(by:)` reports for this backend.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 1084: parakeetRealtimeEOU declares the backend, line 1090: defaultBackend returns it |
| `native/sources/native-app/meeting-streaming-partial-session.swift` | Code | line 14: MeetingLiveCaptionModelStore holds the label, size, model id and repository |
| `native/sources/native-app/models-view.swift` | Code | line 258: ModelsListEntry draws the "Parakeet Live" card under "Live meetings", line 2607: liveCaptionActions offers Set active and Delete |
| `native/sources/native-app/meeting-model-menu.swift` | Code | line 30: parakeetRealtimeEOU reports English as the only supported language |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Code | line 385: parakeetRealtimeEOU320 defines the download plan |
| `native/sources/transcriber-cli/transcribe-command.swift` | Code | line 28: parakeetEou320ms accepts the CLI value "parakeet-eou-320ms" |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | Checks that the CLI accepts "parakeet-eou-320ms" as a model argument |

Origin: upstream

### Related

- [Nemotron streaming backend](#nemotron-streaming-backend) - Covers the other streaming live caption backend
- [Apple Speech backend](features--transcription-models-local-backends.md#apple-speech-backend) - Covers the system managed live caption backend
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls

---

## Preview of the final model live caption backend

Use this to preview the model you chose for the final transcript as live text while a meeting runs. You meet it as the "Preview of the final model" row of the live model list behind the meeting model control and as a choice of the "Live transcript model" setting in the "Meetings" pane, where the line under its name reads "Experimental preview".

### How it works

- `MeetingLiveCaptionBackend.selectedModelBuffered` declares the backend with the raw value `selected_model_buffered` and the label "Preview of the final model".

#### Availability

- The backend is available only when the final model can preview. `supportsBufferedLiveTranscription` holds for the Parakeet, Whisper and Bodhan families, and the live model list and the Settings choice ask for that support together with a downloaded final model.

#### Running the preview

- When the backend runs, `MeetingLiveCaptionModelStore.makeEngines` builds a `BufferedMeetingPartialEngine` for the microphone and one for the system audio from the final model's buffered session factory.
- The segment finalizer returns the committed segments untouched for this backend, so the preview never replaces what the final model already wrote.
- The Settings description reads "Previews the selected Parakeet or Whisper model while recording. Completed segments remain authoritative." and, when the final model cannot preview, "Choose Parakeet or Whisper as the final model to enable this preview."

#### Hosted fallback

- A hosted live model that drops out hands live text to a local one through `MeetingModelResolver.liveFallback`: Parakeet Live when it is downloaded, else the preview of the final model when the final model supports it, else no live text.

### Limits

- When the final model cannot preview, the list keeps the row with the blocked reason "The final model on this Mac has no preview" and the Settings choice says "Needs a downloaded Parakeet, Whisper or Bodhan final model".
- The preview is a way to show text and not a model. Its `maker` is nil, it has no files of its own, it is not hosted and it writes no final transcript, because `producesFinalTranscript` holds only for the Nemotron and Apple Speech backends.
- A missing factory stops the live captions with an error.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 1087: selectedModelBuffered declares the backend with the raw value selected_model_buffered, line 153: its label is "Preview of the final model" |
| `native/sources/native-app/models.swift` | Code | line 371: supportsBufferedLiveTranscription names the Parakeet, Whisper and Bodhan families that can preview |
| `native/sources/native-app/models.swift` | Code | line 1087: selectedModelBuffered returns a nil maker, because the preview is a way to show text and not a model |
| `native/sources/native-app/meeting-model-menu.swift` | Code | line 288: finalModelHasPreview blocks the row with the no-preview reason from MeetingCopy.Model |
| `native/sources/native-app/meeting-model-surfaces.swift` | Code | line 101: finalModelHasPreview asks for buffered support and a downloaded final model |
| `native/sources/native-app/meeting-streaming-partial-session.swift` | Code | line 80: selectedModelBuffered builds the buffered engines from the final model's session factory |
| `native/sources/native-app/meeting-model-choice.swift` | Code | line 406: selectedModelBuffered takes over live text when a hosted model drops out and the final model supports the preview |
| `native/sources/native-app/settings-definitions.swift` | Code | line 721: selectedModelBuffered stays unavailable without a downloaded Parakeet, Whisper or Bodhan final model |
| `native/sources/native-app/settings-view.swift` | Code | line 285: selectedModelBuffered draws the description line under the live transcript setting |
| `native/sources/native-app/meeting-session.swift` | Code | line 1010: selectedModelBuffered keeps the committed segments authoritative |
| `native/tests/transcriber-tests/buffered-live-transcription-policy-tests.swift` | Test | Checks that a stored choice of the preview resolves back to it and writes no final transcript |
| `native/tests/transcriber-tests/model-maker-tests.swift` | Test | Checks that every live caption backend but the preview names a maker |

Origin: upstream

### Related

- [Parakeet Live live caption model](#parakeet-live-live-caption-model) - Covers the default live caption backend the fallback prefers
- [Model choice per meeting](features--meeting-recording-live-recording.md#model-choice-per-meeting) - Describes the control whose live model list holds this row
- [Watch text appear](features--dictation-live.md#watch-text-appear) - Covers the buffered preview the dictation screen offers
