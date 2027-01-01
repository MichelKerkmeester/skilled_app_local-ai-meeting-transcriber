---
title: "Skilled Transcriber app: Transcription models, MLX backends"
description: "Feature catalog for the transcription models category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "granite speech backend"
  - "granite speech 4.1"
  - "mlx speech model"
  - "download granite speech"
  - "voxtral backend"
  - "voxtral mini"
  - "mlx speech model"
  - "download voxtral mini"
  - "gemma audio backend"
  - "gemma 4 dictation model"
  - "gemma 4 e2b"
  - "gemma 4 e4b"
  - "local gemma transcription"
---

# Skilled Transcriber app: Transcription models, MLX backends

[All features](feature-catalog.md) · [Granite Speech backend](#granite-speech-backend) · [Voxtral backend](#voxtral-backend) · [Gemma audio backend](#gemma-audio-backend)

---

## Granite Speech backend

Use the Granite Speech backend to transcribe audio on the GPU with IBM's Granite Speech 4.1 model through MLX. The "Models" list shows the "Granite Speech 4.1" row under the "Transcription · Experimental" heading, or you search for it. Selecting the row shows its card in the pane while the heading has nothing to open.

### How it works

#### Loading and download

- `MLXSpeechTranscriber.loadModels` returns at once when the same model is already loaded.
- Otherwise it asks `ManagedASRModelDownloader.loadValidated` for the `ManagedASRModelPlans.graniteSpeech41` plan and materializes the files with `GraniteSpeechModel.fromModelDirectory`.
- A warm model stays in one actor. A load for the other MLX model replaces it.
- The model downloads about 4.6 GB into `~/.cache/transcriber/models/mlx-speech/granite-speech-4.1-2b`. `MLXSpeechModel.isDownloaded` checks that plan. `deleteModelFiles` removes the folder.
- The card shows the "~4.6 GB" size label and offers "Download".

#### Language

- Granite is strongest on English, with French, German, Spanish, Portuguese and Japanese, so the card lists no language menu.
- `granite.generate(audio:punctuate:)` asks for punctuation. The measured English sample still came back in lower case without it.

#### Transcription and wiring

- `MLXSpeechTranscriber.transcribe` loads the model when it is not the loaded one, resamples the file to 16 kHz through `loadAudioArray` and calls `granite.generate(audio:punctuate:)`.
- `transcribeWithMLXSpeech` sends the model with a nil language, so Granite ignores a language choice.
- The transcriber returns the text alone. `transcribeWithMLXSpeech` wraps it in one segment, which the recording replay times by its window.
- `BackendOption.graniteSpeech41` declares the "Granite Speech 4.1" card and lists it in `experimental`.
- `supportsMeetingTranscription` accepts the `mlx-speech` backend, so a re-transcription and the Final transcript menu accept the model.
- `NativeFileTranscriptionModel.graniteSpeech41` names the stable `granite-speech-4.1` value of `transcriber-cli transcribe`. `TranscribeModel.graniteSpeech41` parses it.

#### The shader library

- MLX aborts the process without its shader library, so `MLXShaderLibrary.prepare` runs before MLX loads and throws `MLXSpeechError.shaderLibraryMissing` when none is found.
- `locate` reads `TRANSCRIBER_MLX_METALLIB`, then the app bundle, then `mlx.metallib` in `~/.cache/transcriber/models/mlx-speech/` through `userShaderLibraryURL`. `prepare` sets `GPU.metallib` once.

#### Measured on this Mac

- Measured on this Mac with the Homebrew MLX shader library. Granite transcribed an English sample word for word in lower case without punctuation. It also transcribed a French sample.

### Limits

- The model stops at 4,096 tokens without an error. A dictation up to eight minutes goes to it whole.
- `DictationAudioWindow` splits a longer dictation into windows and joins the text.
- When the model still reaches its limit, the dictation fails with `MLXSpeechError.outputLimitReached`, so the recording is kept.
- This fork's build ships no library because the Metal Toolchain is not installed.
- Both MLX models refuse until a library is provided, either by a rebuild with the toolchain or by an `mlx.metallib` that `locate` finds.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/mlx-speech-backend.swift` | Code | line 12: MLXSpeechModel names Granite Speech 4.1 and Voxtral Mini and maps each to its plan |
| `native/sources/native-app/mlx-speech-backend.swift` | Code | line 64: MLXShaderLibrary finds the Metal shader library or refuses before MLX loads |
| `native/sources/native-app/mlx-speech-backend.swift` | Code | line 160: MLXSpeechTranscriber holds one MLX model and transcribes audio on the GPU |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Code | line 348: graniteSpeech41 downloads the pinned Granite Speech files into the MLX speech folder |
| `native/sources/native-app/models.swift` | Code | line 11: BackendOption.graniteSpeech41 declares the "Granite Speech 4.1" row in the `experimental` list, shown under the "Transcription · Experimental" heading |
| `native/sources/native-app/models.swift` | Code | line 355: supportsMeetingTranscription accepts the `mlx-speech` backend |
| `native/sources/native-app/transcription-runtime.swift` | Code | line 2449: transcribeWithMLXSpeech sends the model and a nil language to MLXSpeechTranscriber |
| `native/sources/native-app/models-view.swift` | Code | line 4238: deleteModelFiles removes the Granite Speech 4.1 cache folder |
| `native/sources/native-app/native-file-transcriber.swift` | Code | line 21: graniteSpeech41 maps `granite-speech-4.1` to the MLX speech backend |
| `native/sources/transcriber-cli/transcribe-command.swift` | Code | line 31: graniteSpeech41 accepts `--model granite-speech-4.1` |
| `native/Package.swift` | Code | line 25: mlx-audio-swift is pinned by revision 6fd938669e45412f5c35e011e7086ecd20397dbd, the v0.1.7 release named in the line-28 comment, the last that accepts the pinned mlx-swift 0.32.3 (line 27) and swift-transformers 1.3.2 (line 26) |
| `native/tests/transcriber-tests/mlx-speech-backend-tests.swift` | Test | Checks the pinned repositories and cache folders, the environment override, the candidate order, the missing library refusal and the model metadata |
| `native/tests/transcriber-tests/dictation-audio-window-tests.swift` | Test | Checks that a long dictation reaches the model in windows it can hold and that a full output limit is an error |
| `native/tests/transcriber-tests/mlx-speech-wiring-tests.swift` | Test | Checks that both cards join the catalog, support meeting transcription and map the native file models |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks that every backend is known and that the MLX models support meeting transcription |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | Checks the `--model` values of `transcriber-cli transcribe` and the native file models on macOS 14 |

Origin: fork-added (mlx-speech-models)

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the "Granite Speech 4.1" card
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - Transfers the model files this backend loads
- [Transcribe an audio file](features--command-line-tools.md#transcribe-an-audio-file) - Transcribes an audio file with `--model granite-speech-4.1`

---

## Voxtral backend

Use the Voxtral backend to transcribe audio on the GPU with Mistral's Voxtral Mini model through MLX. The "Models" list shows the "Voxtral Mini" row under the "Transcription · Experimental" heading, or you search for it. Selecting the row shows its card in the pane while the heading has nothing to open.

### How it works

#### Loading and download

- `MLXSpeechTranscriber.loadModels` returns at once when the same model is already loaded.
- Otherwise it asks `ManagedASRModelDownloader.loadValidated` for the `ManagedASRModelPlans.voxtralMini4Bit` plan and materializes the files with `VoxtralModel.fromModelDirectory`.
- A warm model stays in one actor. A load for the other MLX model replaces it.
- The model downloads about 3.2 GB into `~/.cache/transcriber/models/mlx-speech/voxtral-mini-3b-4bit-mixed`. `MLXSpeechModel.isDownloaded` checks that plan. `deleteModelFiles` removes the folder.
- The card shows the "~3.2 GB" size label and offers "Download".

#### Language detection

- Voxtral is a multilingual model that covers Dutch, with automatic language detection, so the card lists no language menu.
- `voxtral.generate(audio:generationParameters:)` sends `STTGenerateParameters(maxTokens: 1024, language:)` with the language it is given. A nil value keeps detection on.

#### Transcription and wiring

- `MLXSpeechTranscriber.transcribe` loads the model when it is not the loaded one, resamples the file to 16 kHz through `loadAudioArray` and calls `voxtral.generate(audio:generationParameters:)`.
- `transcribeWithMLXSpeech` sends the model with a nil language, so Voxtral detects the language itself.
- The transcriber returns the text alone. `transcribeWithMLXSpeech` wraps it in one segment, which the recording replay times by its window.
- `BackendOption.voxtralMini` declares the "Voxtral Mini" card and lists it in `experimental`.
- `supportsMeetingTranscription` accepts the `mlx-speech` backend, so a re-transcription and the Final transcript menu accept the model.
- `NativeFileTranscriptionModel.voxtralMini` names the stable `voxtral-mini` value of `transcriber-cli transcribe`. `TranscribeModel.voxtralMini` parses it.

#### The shader library

- MLX aborts the process without its shader library, so `MLXShaderLibrary.prepare` runs before MLX loads and throws `MLXSpeechError.shaderLibraryMissing` when none is found.
- `locate` reads `TRANSCRIBER_MLX_METALLIB`, then the app bundle, then `mlx.metallib` in `~/.cache/transcriber/models/mlx-speech/` through `userShaderLibraryURL`. `prepare` sets `GPU.metallib` once.

#### Measured on this Mac

- Measured on this Mac with the Homebrew MLX shader library: Voxtral transcribed a Dutch sample exactly and dropped the first sentence of an English sample in two of two runs.

### Limits

- The model stops at 1,024 tokens without an error. A dictation up to two minutes goes to it whole.
- `DictationAudioWindow` splits a longer dictation into windows of 118 seconds and joins the text.
- When the model still reaches its limit, the dictation fails with `MLXSpeechError.outputLimitReached`, so the recording is kept and can be retried with another model.
- This fork's build ships no library because the Metal Toolchain is not installed.
- Both MLX models refuse until a library is provided, either by a rebuild with the toolchain or by an `mlx.metallib` that `locate` finds.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/mlx-speech-backend.swift` | Code | line 12: MLXSpeechModel names Granite Speech 4.1 and Voxtral Mini and maps each to its plan |
| `native/sources/native-app/mlx-speech-backend.swift` | Code | line 64: MLXShaderLibrary finds the Metal shader library or refuses before MLX loads |
| `native/sources/native-app/mlx-speech-backend.swift` | Code | line 160: MLXSpeechTranscriber holds one MLX model and transcribes audio on the GPU |
| `native/sources/transcriber-core/managed-asr-model-downloads.swift` | Code | line 368: voxtralMini4Bit downloads the pinned Voxtral Mini files into the MLX speech folder |
| `native/sources/native-app/models.swift` | Code | line 11: BackendOption.voxtralMini declares the "Voxtral Mini" row in the `experimental` list, shown under the "Transcription · Experimental" heading |
| `native/sources/native-app/models.swift` | Code | line 355: supportsMeetingTranscription accepts the `mlx-speech` backend |
| `native/sources/native-app/transcription-runtime.swift` | Code | line 2449: transcribeWithMLXSpeech sends the model and a nil language to MLXSpeechTranscriber |
| `native/sources/native-app/models-view.swift` | Code | line 4238: deleteModelFiles removes the Voxtral Mini cache folder |
| `native/sources/native-app/native-file-transcriber.swift` | Code | line 22: voxtralMini maps `voxtral-mini` to the MLX speech backend |
| `native/sources/transcriber-cli/transcribe-command.swift` | Code | line 32: voxtralMini accepts `--model voxtral-mini` |
| `native/Package.swift` | Code | line 25: mlx-audio-swift is pinned by revision 6fd938669e45412f5c35e011e7086ecd20397dbd, the v0.1.7 release named in the line-28 comment, the last that accepts the pinned mlx-swift 0.32.3 (line 27) and swift-transformers 1.3.2 (line 26) |
| `native/tests/transcriber-tests/mlx-speech-backend-tests.swift` | Test | Checks the pinned repositories and cache folders, the environment override, the candidate order, the missing library refusal and the model metadata |
| `native/tests/transcriber-tests/dictation-audio-window-tests.swift` | Test | Checks that a long dictation reaches the model in windows it can hold and that a full output limit is an error |
| `native/tests/transcriber-tests/mlx-speech-wiring-tests.swift` | Test | Checks that both cards join the catalog, support meeting transcription and map the native file models |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks that every backend is known and that the MLX models support meeting transcription |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | Checks the `--model` values of `transcriber-cli transcribe` and the native file models on macOS 14 |

Origin: fork-added (mlx-speech-models)

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - The screen that offers the "Voxtral Mini" card
- [Model downloads](features--transcription-models-models-page.md#model-downloads) - Transfers the model files this backend loads
- [Transcribe an audio file](features--command-line-tools.md#transcribe-an-audio-file) - Transcribes an audio file with `--model voxtral-mini`

---

## Gemma audio backend

Dictate with a Gemma 4 model and the app transcribes the recording on this Mac with the native MLX engine. You meet the model cards on the "Models" screen and pick the model in the "Dictation model" row in Settings.

### How it works

#### Choosing the engine

- `gemma4E2BLiteRT` and `gemma4E4BLiteRT` define the dictation options for the Gemma 4 models.
- A recording goes to a shared `GemmaNativeAudioTranscriber` engine for the selected model when `GemmaNativeAudioPolicy` enables it. It goes to `Gemma4LiteRTTranscriber` otherwise.
- That actor loads the model files before the first decode.

#### The transcribe check

- The `transcribe` function reads the recording as a mono WAV.
- The check at the top of the function requires a 16 kHz sample rate and at most 480000 samples.
- It throws `GemmaAudioError.invalid` with the message "Native Gemma expects 16 kHz mono audio up to 30 seconds".
- A longer dictation does not reach that check whole.
- `DictationAudioWindow` splits it into windows of 28 seconds and joins the text, also on "Retry" and when a hosted dictation falls back to Gemma.

#### Silence detection

- `isDigitalSilence` short-circuits the decode: when the absolute value of every sample is at or below 0.0000001, the function returns an empty result with `skippedSilence` set.
- Otherwise the Silero detector runs. The same empty result comes back when no window scores above 0.5 probability.

#### Where you meet it

- The "Models" screen lists the Gemma 4 rows under the "Transcription · Experimental" heading.
- Settings shows the selected model in the "Dictation model" row.
- The engine is declared for macOS 15 and later.

### Limits

- When Gemma 4 is also the cleanup backend, the "Dictation model" row adds the note "Gemma 4 dictation is unavailable while Gemma 4 cleans up your text."
- Generated text is rejected when the decode did not complete or contains a control token, a prompt leak or an assistant reply.
- When the text is rejected, the user sees "Gemma could not produce a complete transcription. Please try again."

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/gemma-native-audio-transcriber.swift` | Code | line 57: GemmaNativeAudioTranscriber holds the engine per model, the silence checks and the output check |
| `native/sources/native-app/gemma4-litert-backend.swift` | Code | line 54: Gemma4LiteRTModel declares the model cases with the labels "Gemma 4 E2B" and "Gemma 4 E4B" |
| `native/sources/native-app/models.swift` | Code | line 182: gemma4E2BLiteRT describes the dictation option the models list and the dictation menu show |
| `native/sources/native-app/models-view.swift` | Code | Lists the Gemma 4 rows under the "Transcription · Experimental" heading of the "Models" screen |
| `native/sources/native-app/settings-view.swift` | Code | line 1051: dictationModelSettingsSection shows the "Dictation model" row and its note |
| `native/tests/transcriber-tests/dictation-audio-window-tests.swift` | Test | Checks that a dictation above 30 seconds reaches the model in windows it accepts |
| `native/tests/transcriber-tests/gemma-native-audio-tests.swift` | Test | Builds `GemmaNativeAudioTranscriber` engines and checks quiet speech, rejected output and the shared engine lifecycle |

Origin: upstream

### Related

- [Models page](features--transcription-models-models-page.md#models-page) - Lists every model and starts its download
- [Qwen3 ASR backend](features--transcription-models-local-backends.md#qwen3-asr-backend) - Another local model under the same Transcription · Experimental heading
