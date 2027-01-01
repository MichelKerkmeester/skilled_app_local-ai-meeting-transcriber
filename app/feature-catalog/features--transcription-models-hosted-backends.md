---
title: "Skilled Transcriber app: TRANSCRIPTION MODELS"
description: "Feature catalog for the TRANSCRIPTION MODELS category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "bodhan speech backend"
  - "bodhan core"
  - "bodhan flex"
  - "bodhan language"
  - "bodhan output script"
  - "cohere transcribe backend"
  - "cohere transcribe"
  - "cohere language"
  - "cohere model"
  - "openai dictation backend"
  - "openai dictation model"
  - "openai api key dictation"
  - "gpt-live-transcribe"
  - "gpt-transcribe"
  - "mistral transcription"
  - "voxtral small transcribe 3.1"
  - "voxtral realtime"
  - "mistral api key"
  - "sends audio to mistral"
  - "bodhan language"
  - "bodhan language menu"
  - "bodhan auto-detect"
  - "indic asr language"
---

# Skilled Transcriber app: TRANSCRIPTION MODELS

## Bodhan speech backend

The Bodhan backend transcribes Indian-language speech with the Core and Flex models and an output script choice.

Users choose the "Bodhan Core" or "Bodhan Flex" card on the "Models" screen and set the language there or in Settings. Flex also carries an output script menu.

### How It Works

The "Bodhan Core" and "Bodhan Flex" cards each offer a "Precision" picker with the Pro and Lite variants and a "Language" menu. "Download" fetches the model files and "Set active" makes the selected variant the dictation model.

`BodhanTranscriber` loads the selected model and warms it up with silent audio. It decodes a full recording in overlapping windows and `BodhanTranscriptMerger` joins the window texts. Core models force the `native` output mode. Flex models also accept `mixed` and `romanized`. If the selected model does not offer the saved language, `BodhanLanguage` uses `automatic`.

With "Watch text appear during hands-free mode" enabled, the hands-free preview calls `transcribePreview`. The preview reuses a prepared runtime or validated cached files and never starts a download. Settings shows "Bodhan language" and, for Flex, "Bodhan output". The model card limits the language menu to the values that `BodhanLanguage.choices` returns.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/bodhan-backend.swift` | Shared | line 249: BodhanTranscriber loads the selected model, decodes preview and full recordings and merges overlapping text |
| `native/sources/native-app/bodhan-model-store.swift` | Shared | Defines `BodhanModel` model IDs, tier names, cache folders and downloads |
| `native/sources/native-app/models-view.swift` | Handler | Draws the "Bodhan Core" and "Bodhan Flex" cards with the "Precision", "Language" and "Output" controls |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Bodhan language" and "Bodhan output" rows |
| `native/sources/native-app/settings-definitions.swift` | Shared | Defines the `bodhan_language` and `bodhan_output` settings |
| `native/sources/native-app/transcription-runtime.swift` | Shared | Routes dictation and meeting audio to the Bodhan transcriber and reports language samples |
| `native/sources/native-app/models.swift` | Shared | Defines the `BackendOption` entries and the `resolvedBodhanLanguage` and `resolvedBodhanOutputMode` values |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/bodhan-lifecycle-tests.swift` | Automated test | Exercises `BodhanTranscriber` preview loading, language and output-mode selection and shutdown during preparation |
| `native/tests/transcriber-tests/bodhan-backend-tests.swift` | Automated test | Checks `BodhanModel` tier names, `BodhanOutputMode` token limits and `BodhanPreviewMetadata` measurements |

### Related

- Origin: upstream
- [Bodhan language](#bodhan-language) - Explains the Bodhan language preference
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls

## Cohere Transcribe backend

The Cohere Transcribe backend transcribes dictation with a selected language and returns the text when processing finishes.

Users meet it as the "Cohere Transcribe" card on the "Models" screen, which carries a "Language" menu.

### How It Works

#### Card and settings

The "Cohere Transcribe" card on the "Models" screen carries a "Language" menu. Settings shows "Cohere language" when Cohere is the dictation model. `selectCohereLanguage` saves the choice and `CohereTranscribeLanguage` turns it into the prompt token ids for the decoder.

#### Download and verification

A download takes every file from one fixed commit and checks its size and SHA-256 digest. A complete model that was installed before is used as it is.

#### Transcription and chunking

`CohereTranscribeTranscriber` resolves the model folder, loads the encoder plus the prefill and decode decoders and starts a background warmup. A dictation is resampled, split into chunks with overlap and converted to mel spectrograms. The chunks are sliced one at a time, so a long recording never holds a second copy of every chunk at once. The models generate token ids and `CohereTranscribeUtils` merges the chunk texts and removes special tokens and repeated tails.

The seam between two chunks is aligned word by word, with numbers counted as words. A credible alignment drops only the overlapping prefix of the next chunk and keeps a substituted word single. When the parts do not clearly match, both parts stay whole, so a word twice is preferred over a word lost. An empty recording returns empty text with no chunks and no crash. Cancellation is checked before resampling, before each chunk and before each decoded token, so a cancelled dictation stops within one step and releases the Cohere slot for the next request.

#### Live preview

The "Watch text appear during hands-free mode" control does not appear when Cohere is the dictation model, so the text arrives after the recording is processed. During dictation, a voice activity check skips Cohere for silent audio when voice activity detection is available.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/cohere-transcribe-backend.swift` | Shared | line 1300: CohereTranscribeTranscriber downloads or resolves the model, transcribes files and runs the background warmup |
| `native/sources/native-app/transcription-runtime.swift` | Shared | Routes dictation to Cohere and skips silent audio before inference |
| `native/sources/native-app/models-view.swift` | Handler | Draws the "Cohere Transcribe" card with its "Language" menu |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Cohere language" row |
| `native/sources/native-app/settings-definitions.swift` | Shared | Defines the `cohere_language` setting |
| `native/sources/native-app/controller.swift` | Handler | `selectCohereLanguage` saves the language code |
| `native/sources/native-app/models.swift` | Shared | Defines `BackendOption.cohereTranscribe` and `resolvedCohereLanguage` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/transcription-runtime-tests.swift` | Automated test | Checks the fixed commit and digests of a download, `CohereTranscribeLanguage` prompt ids and `CohereTranscribeUtils` seam merge and cleanup rules |
| `native/tests/transcriber-tests/cleanup-v2-tests.swift` | Automated test | Checks the `CohereTranscribeModelStore` cache folder and the `CohereTranscribeTranscriber` load path |
| `native/tests/transcriber-tests/cohere-chunk-schedule-tests.swift` | Automated test | Checks the borders of the chunk schedule and that a long input leaves no gap |
| `native/tests/transcriber-tests/cohere-transcribe-cancellation-tests.swift` | Automated test | Checks chunk cancellation releases the slot, an empty mel does not trap and an empty recording returns empty text |

### Related

- Origin: upstream
- [Models page](features--transcription-models-models-page.md#models-page) - Describes the model cards and activation controls
- [Whisper language](features--transcription-models-local-backends.md#whisper-language) - Covers another per-model language choice

## OpenAI dictation backend

The OpenAI dictation backend streams microphone audio to OpenAI over a WebSocket and uses the returned transcript as the dictation result.

The user picks "OpenAI" in the "Provider" row of the "Speech recognition" section in Settings, then adds a key.

### How It Works

`DictationProvider` offers the choice labeled "OpenAI". With that provider selected, the "API key" row stores the key in `openAIAPIKey`. `resolvedOpenAIAPIKey` falls back to the `OPENAI_API_KEY` environment variable when the field is empty.

`makeSelectedHostedDictationSession` builds an `OpenAIHostedDictationSession` for the dictation run. The recorder buffers are forwarded while the user speaks. `OpenAIRealtimeTranscriptionSession` opens the `endpoint` of `OpenAIRealtimeProtocol` and sends the chosen model in the `session.update` message. `OpenAIRealtimePCMEncoder` turns the 16 kHz samples into 24 kHz PCM16 audio. When dictation stops, `finish` sends `input_audio_buffer.commit` and waits for the final transcript with the default 30 second timeout.

The "Model" row appears once a key is set and offers the presets from `modelPresets` on `OpenAITranscriptionClient`, with `defaultModel` used when the value is empty. The "Connection" row has a "Test connection" button that opens a session through `testConnection` and closes it again. A missing key blocks the start of dictation with the message "OpenAI API key not configured. Add one in Settings → Dictation." When the hosted call fails, `shouldFallback` on `HostedDictationFallbackPolicy` allows the recorded WAV to be transcribed by the local fallback model. A successful hosted transcript skips transcript cleanup.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/openai-transcription-client.swift` | Shared | line 378: OpenAITranscriptionClient holds the model presets, the default model and the connection test |
| `native/sources/native-app/hosted-dictation-session.swift` | Shared | line 22: OpenAIHostedDictationSession forwards live audio and reports the backend as `openai-realtime` |
| `native/sources/native-app/dictation-provider.swift` | Shared | line 12: DictationProvider declares the provider choice labeled "OpenAI" |
| `native/sources/native-app/controller.swift` | Handler | line 16405: makeSelectedHostedDictationSession builds the OpenAI session for a dictation run |
| `native/sources/native-app/settings-view.swift` | Handler | line 1126: openAIDictationSettingsRows lays out the "API key", "Model" and "Connection" rows |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks model normalization, the realtime session payload and the PCM encoder output |

### Related

- Origin: upstream
- [Mistral transcription](#mistral-transcription) - The other hosted dictation provider
- [Models page](features--transcription-models-models-page.md#models-page) - Lists the local models used as the fallback

## Mistral transcription

With a Mistral key, dictation, live meeting text and finished transcripts can use the Voxtral 3.1 models that Mistral runs, after one confirmation that audio leaves this Mac.

A user pastes a key in the "Mistral" section of Settings, Dictation, and presses "Connect", which saves the key and tests it at once. Switches in the same section then turn Mistral on for dictation, live text and final transcripts. The Models page lists both models too. Models on this Mac stay the default everywhere. `voxtral-mini` in the model list is another model, one that runs on this Mac.

### How It Works

#### Key, consent and Privacy mode

One key serves every use. It lives in the app's Keychain item with the other provider keys, and `mistralAPIKey` has no coding key, so no path writes it to `config.json`. "Connect", or Return in the field, saves the key and asks Mistral which models it can use, which sends no audio. "Test connection" repeats that check. "Remove" deletes the key and the consent, and puts every default and every stored choice that used Mistral back on this Mac. Live text goes to a downloaded live model, or to "Off" when there is none. During a dictation the provider goes back at once, and the local model loads when that dictation is over. Emptying the key field does the same.

Every row that offers a hosted model says that it sends audio to Mistral. The first choice opens the question "Send audio to Mistral?" with the answers "Send audio to Mistral" and "Keep audio on this Mac". Nothing changes until the first answer. A voice command cannot make that first choice. `MistralAccess` holds the one rule for every send from the app: a key, a yes and no Privacy mode. The command line tool reads the same three, and a flag can stand in for the yes. It refuses `transcribe` with the hosted model and `mistral-check` while Privacy mode is on. Turning Privacy mode on, or "Remove", stops what is being sent. The live text of a meeting moves to a model on this Mac, a running dictation is written on this Mac from its recording and a final pass stops with a note that says so.

#### Finished recordings

`voxtral-small-transcribe-3-1` transcribes a whole recording. `MistralRecordedTranscriber` writes each side of a two-channel recording to its own 16 kHz mono WAV and sends it in one request. A silent side is not sent. The request asks for segment times and speaker labels, names the languages from "Languages you speak" and sends the dictionary as the bias list. The labels become the app's own speakers, and a short clip per speaker is turned into a voice print on this Mac, so known people are still recognized.

The strip shows the share that was sent, then that Mistral is transcribing. Cancel stops the request. The copies that are sent live in one temporary folder. Each is deleted after its send, and the launch of the app empties that folder. A file above 2 GB is refused before the upload. A failed pass offers "Retry" and does not send a side again that Mistral already answered.

#### Live text and dictation

`voxtral-mini-transcribe-realtime-3-1` streams text over a WebSocket. In dictation it stands beside OpenAI as a provider. When the connection fails, a model on this Mac transcribes the saved audio. When no local model can, the message says what went wrong with Mistral. In a meeting, each side has its own connection. When one drops, the recording continues, a model on this Mac takes over the live text and one quiet line says so. A session that the service ends by itself counts as dropped. After a change of live model, a piece of speech that the new model only half heard takes its text from the recording. The app calls the two models "Voxtral Small 3.1" and "Voxtral Realtime 3.1" everywhere.

#### Errors

A missing key, a refused key, no access, a payment that is needed, a rate limit, no network, a file Mistral cannot read and a file that is too large each have their own message. At most four attempts are made only for retryable rate limits (never Free mode or Retry-After above the 60-second maximumDelay), dropped connections, timeouts and server errors. Payment errors are not retried.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/mistral-transcription.swift` | Shared | line 11: MistralTranscription holds the model names, the addresses and the documented limits |
| `native/sources/transcriber-core/mistral-transcription.swift` | Shared | line 186: MistralTranscriptionError names every failure in words a person can act on |
| `native/sources/transcriber-core/mistral-transcription.swift` | Shared | line 329: MistralRetryPolicy decides which failures are tried again |
| `native/sources/transcriber-core/mistral-transcription-client.swift` | Shared | line 123: MistralTranscriptionClient uploads one file, checks the connection and never follows a redirect |
| `native/sources/native-app/mistral-recorded-transcription.swift` | Shared | line 85: MistralRecordedTranscriber runs a saved recording side by side and maps the speakers |
| `native/sources/native-app/mistral-realtime-client.swift` | Shared | line 161: MistralRealtimeSession keeps one realtime connection from greeting to final text |
| `native/sources/native-app/mistral-realtime-client.swift` | Shared | line 384: MistralHostedDictationSession is the dictation provider |
| `native/sources/native-app/mistral-realtime-client.swift` | Shared | line 421: MistralMeetingPartialEngine writes the live text of one side of a meeting |
| `native/sources/native-app/meeting-model-choice.swift` | Shared | line 293: MistralAccess holds the one rule for key, consent and Privacy mode |
| `native/sources/native-app/mistral-connection-settings.swift` | Handler | line 80: MistralConnectionSection draws the key, the connection and the languages |
| `native/sources/native-app/mistral-connection-settings.swift` | Handler | line 456: MistralConsentNotice asks the one question under a settings row |
| `native/sources/transcriber-core/credential-vault.swift` | Shared | line 21: ConfigCredentials keeps the key in the Keychain item |
| `native/sources/transcriber-cli/mistral-command.swift` | Handler | line 168: MistralCheckCommand is the live check a person runs by hand |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/mistral-transcription-tests.swift` | Automated test | Checks the form fields, languages, bias list, speakers, errors, retries, limits and that the key never shows, with a stand-in for the network |
| `native/tests/transcriber-tests/mistral-realtime-tests.swift` | Automated test | Checks the messages, a dropped connection, the dictation session and the meeting live text with scripted sockets |
| `native/tests/transcriber-tests/mistral-cli-tests.swift` | Automated test | Checks the consent and key guards of the command line tool and the report of the live check |
| `native/tests/transcriber-tests/meeting-model-controller-tests.swift` | Automated test | Checks the connection states, the consent and what Privacy mode stops |

### Related

- Origin: fork-added (mistral-transcription)
- [Model choice per meeting](features--meeting-recording-live-recording.md#model-choice-per-meeting) - Chooses the model for one meeting or for all
- [OpenAI dictation backend](#openai-dictation-backend) - The other hosted dictation provider
- [Voxtral backend](features--transcription-models-mlx-backends.md#voxtral-backend) - The Voxtral model that runs on this Mac
- [Hosted dictation fallback](features--dictation-history.md#hosted-dictation-fallback) - Takes over when a hosted dictation fails

## Bodhan language

The Bodhan language setting tells a Bodhan model which Indian language to expect, or lets the model detect it.

The user meets it in the "Bodhan language" row while a Bodhan model is the selected speech model.

### How It Works

`BodhanLanguage` holds one case per language code plus `automatic`, labeled "Auto-detect". `defaultLanguage` is `hindi`. The choice is stored in `bodhanLanguage` under the config key `indic_asr_language`, and `resolvedBodhanLanguage` reads it back.

The row is registered as `bodhan_language` and lists every case of `BodhanLanguage`. `choices` limits what a model can decode: the core models drop `chhattisgarhi` and `haryanvi`, the flex models keep every case, and an unknown model returns nothing. `supported` returns `automatic` when the saved choice does not fit the model, so a Flex-only language falls back without losing the saved preference. `indicLanguageMenu` builds the menu from the choices for the selected model.

`transcribe` and `transcribePreview` pass the resolved code to the runtime. `automatic` becomes no language at all, and the recorded sample reports `wasAutoDetected` as true. The script is a separate setting. `BodhanOutputMode` offers `native`, `mixed` and `romanized`. Its `supported` keeps a core model on `native`. The "Bodhan output" row appears only for a flex model.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/bodhan-backend.swift` | Shared | line 77: BodhanLanguage declares the language cases, the per-model choices and the fallback |
| `native/sources/native-app/models.swift` | Shared | line 2223: bodhanLanguage stores the chosen code in the config |
| `native/sources/native-app/settings-definitions.swift` | Shared | Registers the "Bodhan language" setting with an activation that checks model support |
| `native/sources/native-app/settings-view.swift` | Handler | line 1450: indicLanguageMenu shows the control with the choices for the selected model |
| `native/sources/native-app/controller.swift` | Handler | line 4234: selectBodhanLanguage writes the choice into the config |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/bodhan-backend-tests.swift` | Automated test | Checks the per-model choice lists, the Flex-only fallback and the default `hindi` |

### Related

- Origin: upstream
- [Bodhan speech backend](#bodhan-speech-backend) - The Bodhan speech backend this setting applies to
- [Whisper language](features--transcription-models-local-backends.md#whisper-language) - The language setting for the Whisper models
