---
title: "Skilled Transcriber app: TRANSCRIPTION MODELS"
description: "Feature catalog for the TRANSCRIPTION MODELS category of the app skill."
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

# Skilled Transcriber app: TRANSCRIPTION MODELS

## MedASR license terms

MedASR requires an explicit acceptance of Google's terms, which the app collects in a scrollable alert and records in a versioned local file.

A person meets the alert when they download MedASR from the "Models" screen or when they select it while the record is missing.

### How It Works

`MedASRTermsPresentation.request` reads the `isAccepted` record from `MedASRLicense` off the main actor. When the record is already accepted it calls `onAccepted()` at once. Otherwise it loads `MedASRLicense.agreementText()` and builds an alert titled "MedASR terms" with the text "Review Google's terms before using MedASR.", the buttons "Agree & Continue" and "Cancel", and a scroll view that holds the agreement. The call returns before the person answers, so the caller is not blocked.

Only the first button records acceptance. It runs `license.accept()`, which writes the version and the acceptance time to the record file, and then calls `onAccepted()`, which resumes the action the person started. Any other answer records nothing and resumes nothing. An agreement-text read failure opens an error alert directly; a failure while recording acceptance opens a second error alert after the terms alert.

`MedASRTermsState` holds the snapshot the views read. `refresh` reads the record on a detached task and ignores a result that a newer refresh or an explicit `didAccept()` has replaced. In `ModelsView` the MedASR card shows a "Review terms" button while the model is active and the record is missing, and `startDownload` asks for acceptance before it begins a MedASR download.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/med-asr-terms-presentation.swift` | Handler | line 33: MedASRTermsPresentation builds the terms alert, records the answer and lays out the scroll view |
| `native/sources/transcriber-core/med-asr-license.swift` | Shared | line 9: MedASRLicense reads and writes the versioned acceptance record and returns the agreement text |
| `native/sources/native-app/controller.swift` | Handler | line 3792: requestMedASRLicense presents the alert and refreshes MedASRTermsState after acceptance |
| `native/sources/native-app/models-view.swift` | Handler | Shows the "Review terms" button and asks for acceptance before a MedASR download |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/med-asr-tests.swift` | Automated test | Suite "MedASR" checks the scroll view, the non-blocking answer and the acceptance snapshot |

### Related

- Origin: upstream
- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the MedASR card
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - The transfer that waits for acceptance

## Parakeet speech backend

The Parakeet backend loads a FluidAudio Core ML model and decodes dictation, live caption windows and meeting audio on the Mac.

A person selects the "Parakeet" row of the "Models" list, picks a variant in the pane and then sets it active. Dictation uses that variant until another model is chosen. Meetings use the backend and the model saved in `meetingTranscriptionBackend` and `meetingTranscriptionModel`.

### How It Works

#### FluidAudio variants

The `loadModels` method on `FluidAudioTranscriber` keeps one loaded model per transcriber. Two callers that ask for the same model and the same download setting share one pending preparation, so dictation and a meeting can wait on the same download. A newer selection cancels the pending preparation and wins even when the older one finishes last. `shutdown(ifLoadedModelID:)` leaves an unrelated pending load alone and clears the loaded manager only when the deleted model is the loaded one, which `FluidAudioUnloadPolicy.shouldUnload` decides.

`FluidAudioModel.modelID` maps an `AsrModelVersion` to a catalog entry: `.v2` gives `BackendOption.parakeetEnglish`, `.redux` gives `BackendOption.parakeetRedux` and `.v3` gives `BackendOption.parakeetMultilingual`. `FluidAudioModel.plan` returns the matching `ManagedASRModelPlans` plan, which `ManagedASRModelDownloader.loadValidated` downloads and checks before the model loads. `ParakeetRuntimePolicy.encoderComputeUnits` picks the encoder compute units per model, and `ParakeetRuntimePolicy.requiresMacOS15` rejects a model on an older macOS with `TranscriberError.requiresMacOS15`.

`transcribe` takes a decode permit, so only one decode runs at a time, and the optional language code reaches the joint decoder. `transcribePreview` passes `allowDownload: false`, so a live caption window restores an installed model and never downloads one. In the "Models" screen the "Parakeet" row's pane has a "Variant" menu with "Parakeet Unified", "Parakeet v3", "Parakeet Redux" and "Parakeet v2". Parakeet v3, Parakeet Redux and Parakeet v2 also show a "Language" menu that filters the writing script, and Parakeet v2 ignores the setting.

#### Parakeet Unified

Parakeet Unified is a separate default implementation. `ParakeetUnifiedTranscriber` loads `UnifiedAsrManager` with `ManagedASRModelPlans.parakeetUnified()`, then uses its final `transcribe(wavURL:)` for audio files and `transcribePreview` for buffered windows. The `routePrepared` case for `parakeet-unified` in `transcription-runtime.swift` calls this transcriber. `TranscribeModel.parakeetUnified` has raw value `parakeet-unified` and is the CLI default, while `BackendOption.parakeetUnified` supplies the AppConfig dictation default. This path is distinct from `FluidAudioTranscriber` for v2, v3 and Redux.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/fluid-audio-backend.swift` | Shared | line 13: FluidAudioTranscriber loads Parakeet v2, v3 and Redux, shares pending preparation and decodes audio |
| `native/sources/native-app/parakeet-unified-backend.swift` | Shared | ParakeetUnifiedTranscriber loads UnifiedAsrManager and runs final and preview transcription |
| `native/sources/native-app/transcription-runtime.swift` | Handler | The routePrepared case for parakeet-unified calls ParakeetUnifiedTranscriber |
| `native/sources/transcriber-cli/transcribe-command.swift` | Handler | TranscribeModel.parakeetUnified has raw value parakeet-unified and is the CLI default |
| `native/sources/transcriber-core/parakeet-runtime-policy.swift` | Shared | line 8: ParakeetRuntimePolicy sets the encoder compute units, the local component choice and the macOS requirement per model |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Shared | ManagedASRModelDownloader and ManagedASRModelPlans download and validate the files the transcriber loads |
| `native/sources/native-app/models.swift` | Shared | BackendOption declares the Parakeet family, its labels and its compatibility checks |
| `native/sources/native-app/models-view.swift` | Handler | The "Parakeet" row's pane selects a variant and a language |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/fluid-audio-model-load-tests.swift` | Automated test | Suite "FluidAudio load ownership" checks shared preparation, independent cancellation and unload ownership |
| `native/tests/transcriber-tests/backend-tests.swift` | Automated test | Suite "FluidAudioTranscriber" checks the runtime policy for each Parakeet and Phonon model |
| `native/tests/transcriber-tests/buffered-transcription-backend-integration-tests.swift` | Automated test | Checks Parakeet Unified preview and final transcription beside the FluidAudio variants when its opt-in fixture is set |

### Related

- Origin: upstream
- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the "Parakeet" row
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - Transfers the model files this backend loads

## Phonon-2.5 backend

The Phonon-2.5 backend loads a FluidAudio Core ML model and transcribes dictation and meeting audio in 25 languages on the Mac.

A person meets it as the "Phonon-2.5" card on the "Models" screen. The card carries a "~290 MB" size label, a Fermion Research attribution line with a CC BY 4.0 license link and the same "Language" menu as the other FluidAudio models. The command line accepts it as `phonon-2.5`.

### How It Works

`BackendOption.phonon25` declares the model with the `fluidaudio` backend, the model id `ParakeetRuntimePolicy.phonon25ModelID`, the label "Phonon-2.5", the size label "~290 MB" and the description "Compact multilingual transcription in 25 languages." The "Models" screen lists it in the dictation group alongside MedASR and Cohere Transcribe, each with its own card. `BackendOption.supportsMeetingTranscription` explicitly includes `self == .phonon25`, so the meeting model selector offers it for meeting audio. `MeetingModelLanguages.supported(by:)` groups `.phonon25` with `.parakeetMultilingual` and `.parakeetRedux` for the Parakeet language set and reports unsupported meeting languages.

`FluidAudioModel.plan` maps the model id to `ManagedASRModelPlans.phonon25()`, which downloads the preprocessor, encoder, decoder, joint decision and vocabulary files from the project's mirror and validates them before the model loads. `ParakeetRuntimePolicy.requiresMacOS15` returns true for this model, so `FluidAudioTranscriber` throws `TranscriberError.requiresMacOS15("Phonon-2.5")` on an older macOS before it downloads anything. `ParakeetRuntimePolicy.encoderComputeUnits` picks the CPU and GPU compute units for its dense encoder.

The card's pane shows a "Language" menu that filters the writing script, the same control the other FluidAudio models carry. Under the Size and Status facts the card shows a terms line that names Fermion Research, links to the model page on Hugging Face and states the Core ML conversion under CC BY 4.0, above the "Language" menu and the action buttons. The command line accepts the model as `phonon-2.5` in `transcriber-cli transcribe --model`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 53: phonon25 declares the backend, label, size and description. supportsMeetingTranscription explicitly includes it |
| `native/sources/native-app/meeting-model-menu.swift` | Shared | MeetingModelLanguages.supported(by:) gives Phonon-2.5 the Parakeet meeting language set |
| `native/sources/native-app/models-view.swift` | Handler | line 90: BackendOption lists the Phonon-2.5 card in the dictation group, line 2203: phonon25 shows the Fermion Research terms line |
| `native/sources/native-app/fluid-audio-backend.swift` | Shared | line 281: ManagedASRModelPlans maps the model to its download plan, line 117: TranscriberError throws requiresMacOS15 on an older macOS |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Shared | line 264: phonon25 defines the download plan and its required files |
| `native/sources/transcriber-core/parakeet-runtime-policy.swift` | Shared | line 44: requiresMacOS15 includes the Phonon-2.5 model id |
| `native/sources/transcriber-cli/transcribe-command.swift` | Shared | line 26: phonon25 accepts the CLI value "phonon-2.5" |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/backend-tests.swift` | Automated test | Suite "FluidAudioTranscriber" checks the runtime policy for each Parakeet and Phonon model |
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | The Phonon routing test checks its distinct identity and meeting transcription support |

### Related

- Origin: upstream
- [Parakeet speech backend](#parakeet-speech-backend) - Covers the other FluidAudio backends that share the load and decode path
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls

## Whisper speech backend

The Whisper backend loads a WhisperKit Core ML model and returns text with optional segment and word timings for dictation, live captions and meetings.

A person picks a size in the "Whisper" card of the "Models" screen. The multilingual variants also offer a language, and the English-only variants keep English decoding.

### How It Works

The `loadModel` method on `WhisperKitTranscriber` loads one model per transcriber and returns at once when that same model is already loaded. `makeWhisperKit` asks `ManagedASRModelDownloader.loadValidated` for the files, then builds a `WhisperKitConfig` whose audio encoder and text decoder run on the Neural Engine. The transcriber holds a decode permit across model selection and inference, so only one decode runs at a time.

`makeDecodeOptions` reads `WhisperKitLanguage.preferenceForLoadedModel`. A multilingual model with `.auto` turns on detection, a pinned value becomes the decode language, and an English-only model keeps default English decoding. `supportsWhisperLanguageSelection` on `BackendOption` hides the language menu on those English-only variants.

`transcribe` returns the joined text with optional segment and word timings. In this fork it first adds the meeting vocabulary as `promptTokens`. `transcribePreview` passes `allowDownload: false` and sets `temperatureFallbackCount` to zero, so a live window hands back its hypothesis and waits for more audio. `isModelDownloaded` and `deleteModel` go through `ManagedASRModelPlans.whisperKit`, so the installed check, the download and the delete share one directory rule. In the "Models" screen the "Whisper" card has a "Variant" menu and a "Language" menu.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/whisper-cpp-backend.swift` | Shared | line 10: WhisperKitTranscriber loads a WhisperKit model, builds the decode options and decodes audio |
| `native/sources/native-app/models.swift` | Shared | WhisperKitLanguage and BackendOption declare the language choices, the Whisper variants and the language menu rule |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Shared | ManagedASRModelPlans.whisperKit resolves the install directory, the download and the delete path |
| `native/sources/native-app/models-view.swift` | Handler | The "Whisper" card shows the "Variant" and "Language" menus and the download controls |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/backend-tests.swift` | Automated test | Suite "WhisperKitTranscriber" checks that every Whisper option uses the whisper backend and a WhisperKit variant name |
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks the decode options that WhisperKitTranscriber.makeDecodeOptions builds for multilingual models |

### Related

- Origin: fork-changed (meeting-custom-words)
- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the "Whisper" card
- [Whisper language](#whisper-language) - The language choice this backend applies

## Qwen3 ASR backend

The Qwen3 ASR backend loads a Core ML model and transcribes audio with automatic detection or a pinned language.

A person finds the "Qwen3 ASR" row under the "Transcription · Experimental" heading of the "Models" list, or searches for it. Selecting the row shows its card in the pane; the heading has nothing to open.

### How It Works

#### Loading and warmup

The `loadModels` method on `Qwen3AsrTranscriber` returns at once when a manager is already loaded. Otherwise it asks `ManagedASRModelDownloader.loadValidated` for the `ManagedASRModelPlans.qwen3ASRInt8` plan, creates a `TranscriberQwen3AsrManager`, and runs a silent buffer through it. The warmup moves the first Core ML compilation off the first dictation. A failed warmup clears the manager and rethrows the error.

#### Transcription and language

The `transcribe` method requires a loaded manager, resamples the file with `AudioConverter`, and passes the optional ISO code to the manager. A nil value keeps automatic detection. `Qwen3AsrLanguage` supplies that code: `.auto` sends nothing and a pinned case sends its `pinnedCode`. `Qwen3AsrWarmupReadiness.validate` throws `CancellationError` when the load was cancelled or a newer load replaced it.

#### Length limit

The model takes at most 30 seconds at once. `DictationAudioWindow` splits a longer dictation into windows of 28 seconds and joins the text, also on "Retry" and when a hosted dictation falls back to this model.

#### Installed state and card

`Qwen3AsrModelStore.isModelDownloaded` reports installed state through `ManagedASRModelPlans.qwen3ASRInt8`, so the card and the runtime agree on what counts as ready. `Qwen3AsrModelStore.deleteModelFiles` removes every directory name in `cacheDirectoryNames`. The card's "Language" menu lists "Auto-detect" and the model's languages, and `transcribeWithQwen3` in the transcription runtime passes the choice to `Qwen3AsrTranscriber`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/qwen3-asr-backend.swift` | Shared | line 66: Qwen3AsrTranscriber loads the Core ML model, warms it up and transcribes audio |
| `native/sources/native-app/models.swift` | Shared | BackendOption.qwen3Asr declares the card and Qwen3AsrLanguage declares the automatic and pinned choices |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Shared | ManagedASRModelPlans.qwen3ASRInt8 gives the install plan and the installed check |
| `native/sources/native-app/transcription-runtime.swift` | Shared | transcribeWithQwen3 selects the backend and passes the pinned language code |
| `native/sources/native-app/models-view.swift` | Handler | The "Qwen3 ASR" card shows the "Language" menu and the download controls |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictation-audio-window-tests.swift` | Automated test | Checks that a dictation above 30 seconds reaches the model in windows it accepts |
| `native/tests/transcriber-tests/qwen3-vendor-tests.swift` | Automated test | Checks the install directory against the managed plan and the Qwen3AsrLanguage parsing, labels and stored round-trip |

### Related

- Origin: upstream
- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the "Qwen3 ASR" card
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - Transfers the model files this backend loads

## SenseVoice backend

The SenseVoice backend transcribes audio locally with the SenseVoice Small model.

Users meet it as the "SenseVoice Small" row under the "Transcription · Experimental" heading of the "Models" list.

### How It Works

The "SenseVoice Small" row sits under the "Transcription · Experimental" heading of the "Models" list, and selecting it shows its card in the pane. "Download" fetches the FluidAudio model files and "Set active" makes it the dictation model. Deleting the model removes the cached files.

`SenseVoiceTranscriber` loads the model through `ManagedASRModelPlans.senseVoice()` at int8 precision, creates a `SenseVoiceManager` and warms it up with silent audio. `SenseVoiceTranscriber` passes a dictation to `SenseVoiceManager` and returns the text with a processing time. The backend has no language menu and no timestamped segments.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/sense-voice-backend.swift` | Shared | line 10: SenseVoiceTranscriber downloads or loads the model, warms it up and transcribes files |
| `native/sources/native-app/transcription-runtime.swift` | Shared | Routes dictation to SenseVoice and returns plain text |
| `native/sources/native-app/models-view.swift` | Handler | Draws the "SenseVoice Small" row and its card in the pane |
| `native/sources/native-app/models.swift` | Shared | Defines `BackendOption.senseVoiceSmall` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/backend-tests.swift` | Automated test | Checks `SenseVoiceTranscriber` cache paths, download label and experimental catalog placement |

### Related

- Origin: upstream
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - Covers model file downloads and deletion

## MedASR backend

The MedASR backend transcribes English medical dictation locally after the user accepts the model terms.

Users meet it as the "MedASR" card on the "Models" screen, which marks the model as English and links to the model terms.

### How It Works

A download or a model selection checks whether `MedASRLicense` reports `isAccepted`. If the terms are not accepted, `MedASRTermsPresentation` opens the "MedASR terms" alert with the agreement text and the "Agree & Continue" and "Cancel" buttons. Acceptance writes a versioned record and resumes the action.

`MedASRTranscriber` calls `requireAcceptance()` in `prepare` before it loads anything. The runtime reads the config and vocabulary, compiles `MedASR.mlpackage` and loads it for the CPU and Neural Engine. `prepare` then runs one prediction on a silent window as a warmup. `transcribe` reads the recording in `DiarizationPCMWindowReader` windows, decodes the CTC token ids and formats the text with `MedASRFormatting.render`.

The model is offered for dictation. Meeting model selection rejects MedASR because it is optimized for dictation. The terms record is separate from the model files, so deleting the model does not clear the acceptance.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/med-asr-backend.swift` | Shared | line 112: MedASRTranscriber requires the accepted terms, prepares the runtime and decodes windowed audio |
| `native/sources/transcriber-core/med-asr-license.swift` | Shared | Stores and checks the versioned terms acceptance record |
| `native/sources/native-app/med-asr-terms-presentation.swift` | Handler | Shows the "MedASR terms" alert and records acceptance |
| `native/sources/transcriber-core/med-asr-model.swift` | Shared | Defines the model ID, window sizes and required files |
| `native/sources/native-app/med-asr-frontend.swift` | Shared | Defines `MedASRAudioWindows` and `MedASRFormatting` |
| `native/sources/native-app/models-view.swift` | Handler | Draws the "MedASR" card with the "Review terms" action |
| `native/sources/native-app/controller.swift` | Handler | `requestMedASRLicense` runs the terms alert before selection |
| `native/sources/native-app/transcription-runtime.swift` | Shared | Requires the terms before preparing MedASR and routes dictation |
| `native/sources/native-app/models.swift` | Shared | Defines `BackendOption.medASR` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/med-asr-tests.swift` | Automated test | Checks `MedASRTranscriber` preparation, `MedASRLicense` acceptance and the model plan |

### Related

- Origin: upstream
- [MedASR license terms](#medasr-license-terms) - Covers the MedASR license terms and acceptance
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls

## Apple Speech backend

The Apple Speech backend transcribes audio with the system speech analyzer and the language assets that the operating system manages.

Users meet it as the "Apple Speech" card on the "Models" screen. When it supplies the final transcript, Settings shows "Set in Models → Apple Speech".

### How It Works

The "Apple Speech" card appears on the "Models" screen only when the system speech analyzer is available. The operating system manages the model, so the card shows "Available" and has no Delete button. "Set active" makes it the dictation model. The same card under "Live meetings" can make it the live caption model.

The card's "Language" menu lists a system language entry and the locales that the speech analyzer reports. `AppleSpeechAnalyzerTranscriber` resolves the requested locale in `prepare`, reserves it with `AssetInventory`, installs missing assets and verifies the analyzer. When `ManagedASRModelDownloader.localOnly` is set, `prepare` only resolves the locale and fails unless its assets are installed. `prepareAndRetain` keeps a lease for each active use and `releaseUse` ends it. Settings shows "Set in Models → Apple Speech" when Apple Speech supplies the final transcript.

`AppleSpeechAnalyzerTranscriber` uses `transcribe` to run `SpeechAnalyzer` over the file with a `SpeechTranscriber`. `AppleSpeechTranscriptAccumulator` keeps final results and replaces provisional text that overlaps them. The result carries the joined text and the final segments. An empty result raises `AppleSpeechAnalyzerError.emptyTranscript`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/apple-speech-analyzer-backend.swift` | Shared | line 280: AppleSpeechAnalyzerTranscriber prepares locales, runs the system analyzer and accumulates results |
| `native/sources/native-app/models-view.swift` | Handler | Draws the "Apple Speech" card and its "Language" menu |
| `native/sources/native-app/settings-view.swift` | Handler | Shows "Set in Models → Apple Speech" for the final transcript language |
| `native/sources/native-app/models.swift` | Shared | Defines `BackendOption.appleSpeechAnalyzer` and `MeetingLiveCaptionBackend` |
| `native/sources/native-app/controller.swift` | Handler | `selectAppleSpeechLanguage` saves the chosen locale identifier |
| `native/sources/native-app/settings-definitions.swift` | Shared | Defines the `apple_speech_language` setting |
| `native/sources/native-app/meeting-streaming-partial-session.swift` | Shared | Builds the Apple Speech meeting engines with retained locale leases |
| `native/sources/native-app/transcription-runtime.swift` | Shared | Prepares and transcribes with Apple Speech and manages use leases |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/apple-speech-analyzer-backend-tests.swift` | Automated test | Checks `AppleSpeechTranscriptAccumulator` result handling, `AppleSpeechLanguageOption` locale rules and `AppleSpeechInitialReservationPolicy` |

### Related

- Origin: upstream
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls
- [Nemotron streaming backend](features--transcription-models-live-captions.md#nemotron-streaming-backend) - Covers the other live caption backend that also writes the saved transcript

## Whisper language

The Whisper language setting pins the spoken language that a Whisper model decodes, or lets WhisperKit detect it.

The user meets it in the "Whisper language" row, which appears only while a multilingual Whisper model is the selected speech model.

### How It Works

`WhisperKitLanguage` holds one case per language code plus `auto`, labeled "Auto-detect". `defaultLanguage` is `auto`. The choice is stored in `whisperLanguage` under the config key `whisper_language`, and `resolvedWhisperLanguage` reads it back. The "Whisper language" row is shown when `supportsWhisperLanguageSelection` is true, which needs the `whisper` backend and a model name that does not end in `.en`.

When a decode starts, `makeDecodeOptions` asks `preferenceForLoadedModel` for the effective language. `auto` produces options with `detectLanguage` set, so WhisperKit detects the language. An explicit case produces options with that ISO code. An English-only model returns no preference, so the default decode options stay in English and the saved choice has no effect.

`isSupported` decides which choices a model offers: an English-only model offers only `auto`, and `cantonese` is offered only for a model whose name contains "large-v3". Voice control refuses Cantonese on other models with "Cantonese requires Whisper Large Turbo. Change the Whisper model in Models first." The control is registered as `whisper_language`. `whisperLanguageMenu` passes the allowed choices for the loaded model.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2225: whisperLanguage stores the chosen code in the config |
| `native/sources/native-app/whisper-cpp-backend.swift` | Shared | line 135: makeDecodeOptions turns the choice into WhisperKit decode options |
| `native/sources/native-app/settings-definitions.swift` | Shared | Registers the "Whisper language" setting and its choices |
| `native/sources/native-app/settings-view.swift` | Handler | line 1436: whisperLanguageMenu limits the control to the languages the loaded model can decode |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks which models offer the setting and that the decode options carry the pinned code |
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Automated test | Checks that the `whisper_language` setting lists every `WhisperKitLanguage` case |

### Related

- Origin: upstream
- [Whisper speech backend](#whisper-speech-backend) - The Whisper speech backend this setting applies to
- [Bodhan language](features--transcription-models-hosted-backends.md#bodhan-language) - The language setting for the Bodhan models
