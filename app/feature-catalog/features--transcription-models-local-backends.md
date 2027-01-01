---
title: "Skilled Transcriber app: Transcription models, local backends"
description: "Feature catalog for the transcription models category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "medasr license terms"
  - "medasr terms"
  - "review terms"
  - "accept medasr terms"
  - "parakeet speech backend"
  - "parakeet family"
  - "parakeet v3"
  - "use parakeet for dictation"
  - "phonon-2.5 backend"
  - "phonon 2.5"
  - "phonon dictation model"
  - "fermion research model"
  - "whisper speech backend"
  - "whisper model size"
  - "download whisper"
  - "whisper variant"
  - "qwen3 asr backend"
  - "qwen3 asr"
  - "qwen language"
  - "download qwen3 asr"
  - "sensevoice backend"
  - "sensevoice small"
  - "sensevoice model"
  - "local transcription model"
  - "medasr backend"
  - "medasr model"
  - "medasr terms"
  - "medical dictation model"
  - "apple speech backend"
  - "apple speech"
  - "apple speech language"
  - "system speech analyzer"
  - "whisper language"
  - "whisper decode language"
  - "auto-detect whisper language"
  - "whisper cantonese"
---

# Skilled Transcriber app: Transcription models, local backends

[All features](feature-catalog.md) · [MedASR license terms](#medasr-license-terms) · [Parakeet speech backend](#parakeet-speech-backend) · [Phonon-2.5 backend](#phonon-25-backend) · [Whisper speech backend](#whisper-speech-backend) · [Qwen3 ASR backend](#qwen3-asr-backend) · [SenseVoice backend](#sensevoice-backend) · [MedASR backend](#medasr-backend) · [Apple Speech backend](#apple-speech-backend) · [Whisper language](#whisper-language)

---

## MedASR license terms

Use this to accept Google's terms for MedASR. The app shows the terms in a scrollable alert and saves your answer in a versioned local file. You meet the alert when you download MedASR from the "Models" screen or select it while the record is missing.

### How it works

#### The alert

- `MedASRTermsPresentation.request` reads the `isAccepted` record from `MedASRLicense` off the main actor.
- An already accepted record calls `onAccepted()` at once.
- Otherwise it loads `MedASRLicense.agreementText()` and builds an alert titled "MedASR terms" with the text "Review Google's terms before using MedASR."
- The alert has the buttons "Agree & Continue" and "Cancel" and a scroll view that holds the agreement.
- The call returns before you answer, so the caller is not blocked.

#### Recording the answer

- Only the first button, "Agree & Continue", records acceptance. It runs `license.accept()`, which writes the version and the acceptance time to the record file, and then calls `onAccepted()`.
- `onAccepted()` resumes the action you started.

#### The views

- `MedASRTermsState` holds the snapshot the views read.
- `refresh` reads the record on a detached task and ignores a result that a newer refresh or an explicit `didAccept()` has replaced.
- In `ModelsView` the MedASR card shows a "Review terms" button while the model is active and the record is missing.
- `startDownload` asks for acceptance before it begins a MedASR download.

### Limits

- Any answer other than "Agree & Continue" records nothing and resumes nothing.
- An agreement-text read failure opens an error alert directly.
- A failure while recording acceptance opens a second error alert after the terms alert.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/med-asr-terms-presentation.swift` | Code | line 33: MedASRTermsPresentation builds the terms alert, records the answer and lays out the scroll view |
| `native/sources/transcriber-core/med-asr-license.swift` | Code | line 9: MedASRLicense reads and writes the versioned acceptance record and returns the agreement text |
| `native/sources/native-app/controller.swift` | Code | line 3792: requestMedASRLicense presents the alert and refreshes MedASRTermsState after acceptance |
| `native/sources/native-app/models-view.swift` | Code | Shows the "Review terms" button and asks for acceptance before a MedASR download |
| `native/tests/transcriber-tests/med-asr-tests.swift` | Test | Suite "MedASR" checks the scroll view, the non-blocking answer and the acceptance snapshot |

Origin: upstream

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the MedASR card
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - The transfer that waits for acceptance

---

## Parakeet speech backend

Use this to pick a Parakeet variant that loads a FluidAudio Core ML model for dictation, live captions and meetings on the Mac. You choose the "Parakeet" row of the "Models" list, pick a variant in the pane and set it active. Dictation keeps that variant until you choose another model. Meetings use the backend and the model saved in `meetingTranscriptionBackend` and `meetingTranscriptionModel`.

**Example:** `transcriber-cli transcribe ~/fixture-audio.m4a --model parakeet-v3 --format json`

### How it works

#### FluidAudio variants

- `loadModels` on `FluidAudioTranscriber` keeps one loaded model per transcriber.
- Two callers that ask for the same model and the same download setting share one pending preparation, so dictation and a meeting can wait on the same download.
- A newer selection cancels the pending preparation and wins even when the older one finishes last.
- `shutdown(ifLoadedModelID:)` leaves an unrelated pending load alone and clears the loaded manager only when the deleted model is the loaded one, which `FluidAudioUnloadPolicy.shouldUnload` decides.
- `FluidAudioModel.modelID` maps an `AsrModelVersion` to a catalog entry. `.v2` gives `BackendOption.parakeetEnglish`, `.redux` gives `BackendOption.parakeetRedux` and `.v3` gives `BackendOption.parakeetMultilingual`.
- `FluidAudioModel.plan` returns the matching `ManagedASRModelPlans` plan, which `ManagedASRModelDownloader.loadValidated` downloads and checks before the model loads.
- `ParakeetRuntimePolicy.encoderComputeUnits` picks the encoder compute units per model.
- `transcribe` takes a decode permit, so only one decode runs at a time, and the optional language code reaches the joint decoder.
- `transcribePreview` passes `allowDownload: false`, so a live caption window restores an installed model and never downloads one.
- The "Parakeet" row's pane in the "Models" screen has a "Variant" menu with "Parakeet Unified", "Parakeet v3", "Parakeet Redux" and "Parakeet v2".
- Parakeet v3, Parakeet Redux and Parakeet v2 also show a "Language" menu that filters the writing script.

#### Parakeet Unified

- Parakeet Unified is a separate default implementation.
- `ParakeetUnifiedTranscriber` loads `UnifiedAsrManager` with `ManagedASRModelPlans.parakeetUnified()`.
- It uses the final `transcribe(wavURL:)` for audio files and `transcribePreview` for buffered windows.
- The `routePrepared` case for `parakeet-unified` in `transcription-runtime.swift` calls this transcriber.
- `TranscribeModel.parakeetUnified` has raw value `parakeet-unified` and is the CLI default, while `BackendOption.parakeetUnified` supplies the AppConfig dictation default.
- This path is distinct from `FluidAudioTranscriber` for v2, v3 and Redux.

### Limits

- `ParakeetRuntimePolicy.requiresMacOS15` rejects a model on an older macOS with `TranscriberError.requiresMacOS15`.
- Parakeet v2 ignores the "Language" menu setting.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/fluid-audio-backend.swift` | Code | line 13: FluidAudioTranscriber loads Parakeet v2, v3 and Redux, shares pending preparation and decodes audio |
| `native/sources/native-app/parakeet-unified-backend.swift` | Code | ParakeetUnifiedTranscriber loads UnifiedAsrManager and runs final and preview transcription |
| `native/sources/native-app/transcription-runtime.swift` | Code | The routePrepared case for parakeet-unified calls ParakeetUnifiedTranscriber |
| `native/sources/transcriber-cli/transcribe-command.swift` | Code | TranscribeModel.parakeetUnified has raw value parakeet-unified and is the CLI default |
| `native/sources/transcriber-core/parakeet-runtime-policy.swift` | Code | line 8: ParakeetRuntimePolicy sets the encoder compute units, the local component choice and the macOS requirement per model |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Code | ManagedASRModelDownloader and ManagedASRModelPlans download and validate the files the transcriber loads |
| `native/sources/native-app/models.swift` | Code | BackendOption declares the Parakeet family, its labels and its compatibility checks |
| `native/sources/native-app/models-view.swift` | Code | The "Parakeet" row's pane selects a variant and a language |
| `native/tests/transcriber-tests/fluid-audio-model-load-tests.swift` | Test | Suite "FluidAudio load ownership" checks shared preparation, independent cancellation and unload ownership |
| `native/tests/transcriber-tests/backend-tests.swift` | Test | Suite "FluidAudioTranscriber" checks the runtime policy for each Parakeet and Phonon model |
| `native/tests/transcriber-tests/buffered-transcription-backend-integration-tests.swift` | Test | Checks Parakeet Unified preview and final transcription beside the FluidAudio variants when its opt-in fixture is set |

Origin: upstream

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the "Parakeet" row
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - Transfers the model files this backend loads

---

## Phonon-2.5 backend

Use this when you want the Phonon-2.5 model for dictation and meeting audio in 25 languages on the Mac. You meet it as the "Phonon-2.5" card on the "Models" screen. The card carries a "~290 MB" size label, a Fermion Research attribution line with a CC BY 4.0 license link and the same "Language" menu as the other FluidAudio models.

**Example:** `transcriber-cli transcribe ~/fixture-audio.m4a --model phonon-2.5 --format json`

### How it works

#### The model

- The backend loads a FluidAudio Core ML model. `BackendOption.phonon25` declares it with the `fluidaudio` backend, the model id `ParakeetRuntimePolicy.phonon25ModelID`, the label "Phonon-2.5", the size label "~290 MB" and the description "Compact multilingual transcription in 25 languages."
- The "Models" screen lists it in the dictation group alongside MedASR and Cohere Transcribe, each with its own card.
- `BackendOption.supportsMeetingTranscription` explicitly includes `self == .phonon25`, so the meeting model selector offers it for meeting audio.
- `MeetingModelLanguages.supported(by:)` groups `.phonon25` with `.parakeetMultilingual` and `.parakeetRedux` for the Parakeet language set and reports unsupported meeting languages.
- `FluidAudioModel.plan` maps the model id to `ManagedASRModelPlans.phonon25()`, which downloads the preprocessor, encoder, decoder, joint decision and vocabulary files from the project's mirror and validates them before the model loads.
- `ParakeetRuntimePolicy.encoderComputeUnits` picks the CPU and GPU compute units for its dense encoder.

#### The card and the command line

- The card's pane shows a "Language" menu that filters the writing script, the same control the other FluidAudio models carry.
- Under the Size and Status facts the card shows a terms line that names Fermion Research, links to the model page on Hugging Face and states the Core ML conversion under CC BY 4.0, above the "Language" menu and the action buttons.
- The command line accepts the model as `phonon-2.5` in `transcriber-cli transcribe --model`.

### Limits

- `ParakeetRuntimePolicy.requiresMacOS15` returns true for this model, so `FluidAudioTranscriber` throws `TranscriberError.requiresMacOS15("Phonon-2.5")` on an older macOS before it downloads anything.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 53: phonon25 declares the backend, label, size and description. supportsMeetingTranscription explicitly includes it |
| `native/sources/native-app/meeting-model-menu.swift` | Code | MeetingModelLanguages.supported(by:) gives Phonon-2.5 the Parakeet meeting language set |
| `native/sources/native-app/models-view.swift` | Code | line 90: BackendOption lists the Phonon-2.5 card in the dictation group, line 2203: phonon25 shows the Fermion Research terms line |
| `native/sources/native-app/fluid-audio-backend.swift` | Code | line 281: ManagedASRModelPlans maps the model to its download plan, line 117: TranscriberError throws requiresMacOS15 on an older macOS |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Code | line 264: phonon25 defines the download plan and its required files |
| `native/sources/transcriber-core/parakeet-runtime-policy.swift` | Code | line 44: requiresMacOS15 includes the Phonon-2.5 model id |
| `native/sources/transcriber-cli/transcribe-command.swift` | Code | line 26: phonon25 accepts the CLI value "phonon-2.5" |
| `native/tests/transcriber-tests/backend-tests.swift` | Test | Suite "FluidAudioTranscriber" checks the runtime policy for each Parakeet and Phonon model |
| `native/tests/transcriber-tests/models-tests.swift` | Test | The Phonon routing test checks its distinct identity and meeting transcription support |

Origin: upstream

### Related

- [Parakeet speech backend](#parakeet-speech-backend) - Covers the other FluidAudio backends that share the load and decode path
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls

---

## Whisper speech backend

Use this to transcribe dictation, live captions and meetings with a WhisperKit Core ML model. You pick a size in the "Whisper" card of the "Models" screen. The multilingual variants also offer a language and the English-only variants keep English decoding.

### How it works

- `loadModel` on `WhisperKitTranscriber` loads one model per transcriber and returns at once when that same model is already loaded.
- `makeWhisperKit` asks `ManagedASRModelDownloader.loadValidated` for the files, then builds a `WhisperKitConfig` whose audio encoder and text decoder run on the Neural Engine.
- The transcriber holds a decode permit across model selection and inference, so only one decode runs at a time.
- `makeDecodeOptions` reads `WhisperKitLanguage.preferenceForLoadedModel`. A multilingual model with `.auto` turns on detection and a pinned value becomes the decode language.
- `transcribe` returns the joined text with optional segment and word timings. In this fork it first adds the meeting vocabulary as `promptTokens`.
- `transcribePreview` passes `allowDownload: false` and sets `temperatureFallbackCount` to zero, so a live window hands back its hypothesis and waits for more audio.
- `isModelDownloaded` and `deleteModel` go through `ManagedASRModelPlans.whisperKit`, so the installed check, the download and the delete share one directory rule.
- In the "Models" screen the "Whisper" card has a "Variant" menu and a "Language" menu.

### Limits

- An English-only model keeps default English decoding.
- `supportsWhisperLanguageSelection` on `BackendOption` hides the language menu on those English-only variants.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/whisper-cpp-backend.swift` | Code | line 10: WhisperKitTranscriber loads a WhisperKit model, builds the decode options and decodes audio |
| `native/sources/native-app/models.swift` | Code | WhisperKitLanguage and BackendOption declare the language choices, the Whisper variants and the language menu rule |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Code | ManagedASRModelPlans.whisperKit resolves the install directory, the download and the delete path |
| `native/sources/native-app/models-view.swift` | Code | The "Whisper" card shows the "Variant" and "Language" menus and the download controls |
| `native/tests/transcriber-tests/backend-tests.swift` | Test | Suite "WhisperKitTranscriber" checks that every Whisper option uses the whisper backend and a WhisperKit variant name |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks the decode options that WhisperKitTranscriber.makeDecodeOptions builds for multilingual models |

Origin: fork-changed (meeting-custom-words)

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the "Whisper" card
- [Whisper language](#whisper-language) - The language choice this backend applies

---

## Qwen3 ASR backend

Use this to transcribe audio with the Qwen3 ASR model, which detects the language itself or uses a language you pin. You find the "Qwen3 ASR" row under the "Transcription · Experimental" heading of the "Models" list, or you search for it. Selecting the row shows its card in the pane and the heading has nothing to open.

### How it works

- `loadModels` on `Qwen3AsrTranscriber` returns at once when a manager is already loaded.
- Otherwise it asks `ManagedASRModelDownloader.loadValidated` for the `ManagedASRModelPlans.qwen3ASRInt8` plan, creates a `TranscriberQwen3AsrManager` and runs a silent buffer through it. The warmup moves the first Core ML compilation off the first dictation.
- `transcribe` requires a loaded manager, resamples the file with `AudioConverter` and passes the optional ISO code to the manager. A nil value keeps automatic detection.
- `Qwen3AsrLanguage` supplies that code. `.auto` sends nothing and a pinned case sends its `pinnedCode`.
- `Qwen3AsrModelStore.isModelDownloaded` reports installed state through `ManagedASRModelPlans.qwen3ASRInt8`, so the card and the runtime agree on what counts as ready.
- `Qwen3AsrModelStore.deleteModelFiles` removes every directory name in `cacheDirectoryNames`.
- The card's "Language" menu lists "Auto-detect" and the model's languages, and `transcribeWithQwen3` in the transcription runtime passes the choice to `Qwen3AsrTranscriber`.

### Limits

- The model takes at most 30 seconds at once.
- `DictationAudioWindow` splits a longer dictation into windows of 28 seconds and joins the text, also on "Retry" and when a hosted dictation falls back to this model.
- A failed warmup clears the manager and rethrows the error.
- `Qwen3AsrWarmupReadiness.validate` throws `CancellationError` when the load was cancelled or a newer load replaced it.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/qwen3-asr-backend.swift` | Code | line 66: Qwen3AsrTranscriber loads the Core ML model, warms it up and transcribes audio |
| `native/sources/native-app/models.swift` | Code | BackendOption.qwen3Asr declares the card and Qwen3AsrLanguage declares the automatic and pinned choices |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Code | ManagedASRModelPlans.qwen3ASRInt8 gives the install plan and the installed check |
| `native/sources/native-app/transcription-runtime.swift` | Code | transcribeWithQwen3 selects the backend and passes the pinned language code |
| `native/sources/native-app/models-view.swift` | Code | The "Qwen3 ASR" card shows the "Language" menu and the download controls |
| `native/tests/transcriber-tests/dictation-audio-window-tests.swift` | Test | Checks that a dictation above 30 seconds reaches the model in windows it accepts |
| `native/tests/transcriber-tests/qwen3-vendor-tests.swift` | Test | Checks the install directory against the managed plan and the Qwen3AsrLanguage parsing, labels and stored round-trip |

Origin: upstream

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the "Qwen3 ASR" card
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - Transfers the model files this backend loads

---

## SenseVoice backend

Use this when you want local transcription with the SenseVoice Small model. You meet it as the "SenseVoice Small" row under the "Transcription · Experimental" heading of the "Models" list. Selecting the row shows its card in the pane.

### How it works

- "Download" fetches the FluidAudio model files and "Set active" makes it the dictation model.
- Deleting the model removes the cached files.
- `SenseVoiceTranscriber` loads the model through `ManagedASRModelPlans.senseVoice()` at int8 precision, creates a `SenseVoiceManager` and warms it up with silent audio.
- `SenseVoiceTranscriber` passes a dictation to `SenseVoiceManager` and returns the text with a processing time.

### Limits

- The backend has no language menu and no timestamped segments.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/sense-voice-backend.swift` | Code | line 10: SenseVoiceTranscriber downloads or loads the model, warms it up and transcribes files |
| `native/sources/native-app/transcription-runtime.swift` | Code | Routes dictation to SenseVoice and returns plain text |
| `native/sources/native-app/models-view.swift` | Code | Draws the "SenseVoice Small" row and its card in the pane |
| `native/sources/native-app/models.swift` | Code | Defines `BackendOption.senseVoiceSmall` |
| `native/tests/transcriber-tests/backend-tests.swift` | Test | Checks `SenseVoiceTranscriber` cache paths, download label and experimental catalog placement |

Origin: upstream

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - Covers model file downloads and deletion

---

## MedASR backend

Use this for English medical dictation on this Mac. The model runs locally after you accept its terms. You meet it as the "MedASR" card on the "Models" screen, which marks the model as English and links to the model terms.

### How it works

- A download or a model selection checks whether `MedASRLicense` reports `isAccepted`.
- If the terms are not accepted, `MedASRTermsPresentation` opens the "MedASR terms" alert with the agreement text and the "Agree & Continue" and "Cancel" buttons.
- Acceptance writes a versioned record and resumes the action.
- `MedASRTranscriber` calls `requireAcceptance()` in `prepare` before it loads anything.
- The runtime reads the config and vocabulary, compiles `MedASR.mlpackage` and loads it for the CPU and Neural Engine.
- `prepare` then runs one prediction on a silent window as a warmup.
- `transcribe` reads the recording in `DiarizationPCMWindowReader` windows, decodes the CTC token ids and formats the text with `MedASRFormatting.render`.
- The model is offered for dictation.

### Limits

- Meeting model selection rejects MedASR because it is optimized for dictation.
- The terms record is separate from the model files, so deleting the model does not clear the acceptance.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/med-asr-backend.swift` | Code | line 112: MedASRTranscriber requires the accepted terms, prepares the runtime and decodes windowed audio |
| `native/sources/transcriber-core/med-asr-license.swift` | Code | Stores and checks the versioned terms acceptance record |
| `native/sources/native-app/med-asr-terms-presentation.swift` | Code | Shows the "MedASR terms" alert and records acceptance |
| `native/sources/transcriber-core/med-asr-model.swift` | Code | Defines the model ID, window sizes and required files |
| `native/sources/native-app/med-asr-frontend.swift` | Code | Defines `MedASRAudioWindows` and `MedASRFormatting` |
| `native/sources/native-app/models-view.swift` | Code | Draws the "MedASR" card with the "Review terms" action |
| `native/sources/native-app/controller.swift` | Code | `requestMedASRLicense` runs the terms alert before selection |
| `native/sources/native-app/transcription-runtime.swift` | Code | Requires the terms before preparing MedASR and routes dictation |
| `native/sources/native-app/models.swift` | Code | Defines `BackendOption.medASR` |
| `native/tests/transcriber-tests/med-asr-tests.swift` | Test | Checks `MedASRTranscriber` preparation, `MedASRLicense` acceptance and the model plan |

Origin: upstream

### Related

- [MedASR license terms](#medasr-license-terms) - Covers the MedASR license terms and acceptance
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls

---

## Apple Speech backend

Use this when you want transcripts from the speech analyzer and the language assets that the operating system manages. You meet it as the "Apple Speech" card on the "Models" screen. When it supplies the final transcript, Settings shows "Set in Models → Apple Speech".

### How it works

- The card appears on the "Models" screen only when the system speech analyzer is available. The operating system manages the model, so the card shows "Available" and has no Delete button.
- "Set active" makes it the dictation model. The same card under "Live meetings" can make it the live caption model.
- The card's "Language" menu lists a system language entry and the locales that the speech analyzer reports.
- `AppleSpeechAnalyzerTranscriber` resolves the requested locale in `prepare`, reserves it with `AssetInventory`, installs missing assets and verifies the analyzer.
- `prepareAndRetain` keeps a lease for each active use and `releaseUse` ends it.
- `AppleSpeechAnalyzerTranscriber` uses `transcribe` to run `SpeechAnalyzer` over the file with a `SpeechTranscriber`.
- `AppleSpeechTranscriptAccumulator` keeps final results and replaces provisional text that overlaps them.
- The result carries the joined text and the final segments.

### Limits

- When `ManagedASRModelDownloader.localOnly` is set, `prepare` only resolves the locale and fails unless its assets are installed.
- An empty result raises `AppleSpeechAnalyzerError.emptyTranscript`.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/apple-speech-analyzer-backend.swift` | Code | line 280: AppleSpeechAnalyzerTranscriber prepares locales, runs the system analyzer and accumulates results |
| `native/sources/native-app/models-view.swift` | Code | Draws the "Apple Speech" card and its "Language" menu |
| `native/sources/native-app/settings-view.swift` | Code | Shows "Set in Models → Apple Speech" for the final transcript language |
| `native/sources/native-app/models.swift` | Code | Defines `BackendOption.appleSpeechAnalyzer` and `MeetingLiveCaptionBackend` |
| `native/sources/native-app/controller.swift` | Code | `selectAppleSpeechLanguage` saves the chosen locale identifier |
| `native/sources/native-app/settings-definitions.swift` | Code | Defines the `apple_speech_language` setting |
| `native/sources/native-app/meeting-streaming-partial-session.swift` | Code | Builds the Apple Speech meeting engines with retained locale leases |
| `native/sources/native-app/transcription-runtime.swift` | Code | Prepares and transcribes with Apple Speech and manages use leases |
| `native/tests/transcriber-tests/apple-speech-analyzer-backend-tests.swift` | Test | Checks `AppleSpeechTranscriptAccumulator` result handling, `AppleSpeechLanguageOption` locale rules and `AppleSpeechInitialReservationPolicy` |

Origin: upstream

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls
- [Nemotron streaming backend](features--transcription-models-live-captions.md#nemotron-streaming-backend) - Covers the other live caption backend that also writes the saved transcript

---

## Whisper language

Use this to pin the spoken language that a Whisper model decodes, or to let WhisperKit detect it. You meet it in the "Whisper language" row, which appears only while a multilingual Whisper model is the selected speech model.

### How it works

- `WhisperKitLanguage` holds one case per language code plus `auto`, labeled "Auto-detect". `defaultLanguage` is `auto`.
- The choice is stored in `whisperLanguage` under the config key `whisper_language`, and `resolvedWhisperLanguage` reads it back.
- The "Whisper language" row is shown when `supportsWhisperLanguageSelection` is true, which needs the `whisper` backend and a model name that does not end in `.en`.
- When a decode starts, `makeDecodeOptions` asks `preferenceForLoadedModel` for the effective language.
- `auto` produces options with `detectLanguage` set, so WhisperKit detects the language. An explicit case produces options with that ISO code.
- `isSupported` decides which choices a model offers. An English-only model offers only `auto`. `cantonese` is offered only for a model whose name contains "large-v3".
- The control is registered as `whisper_language`. `whisperLanguageMenu` passes the allowed choices for the loaded model.

### Limits

- An English-only model returns no preference, so the default decode options stay in English and the saved choice has no effect.
- Voice control refuses Cantonese on a model whose name does not contain "large-v3". It says "Cantonese requires Whisper Large Turbo. Change the Whisper model in Models first."

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 2225: whisperLanguage stores the chosen code in the config |
| `native/sources/native-app/whisper-cpp-backend.swift` | Code | line 135: makeDecodeOptions turns the choice into WhisperKit decode options |
| `native/sources/native-app/settings-definitions.swift` | Code | Registers the "Whisper language" setting and its choices |
| `native/sources/native-app/settings-view.swift` | Code | line 1436: whisperLanguageMenu limits the control to the languages the loaded model can decode |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks which models offer the setting and that the decode options carry the pinned code |
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Test | Checks that the `whisper_language` setting lists every `WhisperKitLanguage` case |

Origin: upstream

### Related

- [Whisper speech backend](#whisper-speech-backend) - The Whisper speech backend this setting applies to
- [Bodhan language](features--transcription-models-hosted-backends.md#bodhan-language) - The language setting for the Bodhan models
