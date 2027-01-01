---
title: "Skilled Transcriber app: Transcript cleanup"
description: "Feature catalog for the transcript cleanup category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "ai transcript cleanup"
  - "transcript cleanup"
  - "clean up my dictation"
  - "transcript_cleanup"
  - "filler word removal"
  - "remove um and uh"
  - "filler words"
  - "remove fillers from dictation"
  - "cleanup prompts manager"
  - "cleanup presets"
  - "manage cleanup presets"
  - "custom cleanup prompt"
  - "cleanup model source"
  - "cleanup model catalog"
  - "cleanup model update"
  - "where do cleanup models come from"
  - "on-device cleanup model"
  - "local cleanup model"
  - "download a cleanup model"
  - "cleanup model files"
  - "cleanup thinking level"
  - "transcript cleanup thinking"
  - "cleanup reasoning effort"
  - "thinking level for cleanup"
  - "per-app dictation formatting"
  - "formatting by app"
  - "lowercase dictation per app"
  - "app formatting rules"
  - "formatting by app settings"
  - "app formatting settings"
  - "set a writing style for each app"
  - "dictation formatting template"
---

# Skilled Transcriber app: Transcript cleanup

[All features](feature-catalog.md) · [AI transcript cleanup](#ai-transcript-cleanup) · [Filler word removal](#filler-word-removal) · [Cleanup prompts manager](#cleanup-prompts-manager) · [Cleanup model source](#cleanup-model-source) · [On-device cleanup model](#on-device-cleanup-model) · [Cleanup thinking level](#cleanup-thinking-level) · [Per-app dictation formatting](#per-app-dictation-formatting) · [Formatting by app settings](#formatting-by-app-settings)

---

## AI transcript cleanup

Use this to have a language model clean up dictated text before the app inserts it. A user meets the feature as the "AI transcript cleanup" switch in the "When you stop" section of the "Dictation" settings pane. The stored value is `enablePostProcessor`.

### How it works

#### The request

- `TranscriptCleanupClient.clean` builds the request.
- `formatInput` wraps the transcript in a `<USER-INPUT>` block and adds an `<APP-CONTEXT>` block when app context exists.
- The system prompt gains guidance to use that context only for obvious transcription errors, names, acronyms and formatting intent, and never to copy it into the output unless the user dictated it.
- The client then calls `generate`, which picks the transport from the selected backend: ChatGPT, OpenAI, Anthropic, Ollama, LM Studio or a custom endpoint.
- The reply passes through `cleanOutput`, which trims the ends and collapses runs of blank lines.

#### Cut and refused replies

- The room for the reply grows with the length of the dictation, up to 16,000 tokens. ChatGPT gets no limit.
- Each provider names why it stopped. A server that names no reason counts as finished.
- When a reply ended at a limit, or was cut off by a filter, `clean` raises `TranscriptCleanupError.incompleteOutput` and the dictation keeps its raw words, so a cut reply never replaces what was said.
- A reply that the output cleaner judges unusable raises `TranscriptCleanupError.rejectedOutput`.
- `postProcessDictationWithHostedBackend` turns a refused empty reply and a rejected output into a nil result, so the dictation keeps its raw words and the runtime applies `FillerWordFilter` instead.
- ChatGPT is stricter, because it streams its reply. `collectReply` on `ChatGPTResponsesClient` uses the text after the `response.completed` event. When the stream ends without it, a finished answer message with nothing after it is enough.
- A stop at a limit or a filter, a reported failure and a stream that just ends raise a `ChatGPTResponsesError`, and the raw words stay as well.
- An Ollama model too small for that room gets what it can hold. When the dictation and a reply of the same length do not fit, nothing is sent and the raw words stay.
- S1-mini and Qwen Basic Cleanup follow the same rule on this Mac. Prompt, dictation and reply share 4,096 tokens. `acceptedText` uses a reply only when the model reached its own end, also an empty S1-mini reply. A dictation that does not fit keeps its raw words.

#### Notices

- When a cloud provider, a local server, S1-mini or Qwen Basic Cleanup stopped a reply early, the app shows the notice "Cleanup stopped early. Your original words were used." after the text is inserted.
- A ChatGPT reply counts as begun after its first words, so a connection that is lost or times out after them shows the notice too. A connection error before the first words keeps the raw words without a notice.
- An empty or prematurely ended stream and a reported response failure are treated as cut replies and show the notice. A rejected output still keeps the raw words without a notice.
- After "Retry locally" on a failed dictation the notice stands in the alert that reports the result.

#### Cancellation and settings

- Cancelling a dictation stops local GGUF cleanup before the next token, reports the reply as interrupted and releases the cleanup gate, so the next request is admitted without waiting for the old budget. Finished replies, token budgets and stop words keep their behavior.
- "Cleanup source" chooses the backend. The ChatGPT and OpenAI sources add a "Cleanup model" row and an account or API key row. They also add a "Thinking" row when the chosen model lists selectable efforts. The other hosted sources show their own URL or key row and a model row. "Cleanup preset" picks the instructions that travel with the transcript.
- `setPostProcessorEnabled` clears the switch again when the chosen backend cannot run with the transcription model. When the on-device model is missing it clears the switch and offers "Choose Model…".

### Limits

- An empty reply is accepted only when the dictated words carried a deletion cue.
- Meeting transcripts do not go to the cleanup model. The recording path calls `cleanMeetingTranscript`, which removes engine artifacts and filler words.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/transcript-cleanup-client.swift` | Code | line 62: TranscriptCleanupClient sends the transcript to the selected backend and cleans the reply |
| `native/sources/native-app/transcription-runtime.swift` | Code | line 1665: finalizeDictationTranscript runs cleanup for a dictation and keeps the raw words when cleanup returns nil |
| `native/sources/native-app/qwen3-post-processor.swift` | Code | line 60: Qwen3PostProcessorOutputCleaner strips model scaffolding and decides when the reply is unusable |
| `native/sources/native-app/settings-view.swift` | Code | line 1351: whenYouStopSettingsSection draws the switch and the cleanup rows in the "Dictation" pane |
| `native/sources/native-app/controller.swift` | Code | line 4306: setPostProcessorEnabled checks the model and stores the switch value |
| `native/tests/transcriber-tests/cleanup-formatting-tests.swift` | Test | Checks that `TranscriptCleanupClient.cleanOutput` keeps lists, paragraphs and inline spacing |
| `native/tests/transcriber-tests/cleanup-length-stop-tests.swift` | Test | Checks that every provider except ChatGPT refuses a cut reply here and that the output limit grows with the dictation |
| `native/tests/transcriber-tests/chatgpt-codex-transport-tests.swift` | Test | Checks that a whole ChatGPT reply is used, also without its closing event, and that a cut, failed or ended stream is refused |
| `native/tests/transcriber-tests/dictation-app-formatting-tests.swift` | Test | Checks that a cut cleanup shows its notice after the paste |
| `native/tests/transcriber-tests/local-cleanup-stop-tests.swift` | Test | Checks that S1-mini and Qwen Basic Cleanup refuse a cut reply and an input that did not fit |
| `native/tests/transcriber-tests/llm-generation-limit-tests.swift` | Test | Checks cleanup token budgets, stop reasons and that cancellation stops the local GGUF loop within one step |
| `native/tests/transcriber-tests/cleanup-v2-tests.swift` | Test | Checks that `TranscriptCleanupClient.cleanOutput` pulls spaces before punctuation and leaves relative paths alone |
| `manual-testing-playbook/transcript-cleanup/transcript-cleanup.md` | Playbook | Turns the switch on and checks that a spoken correction leaves the inserted text |

Origin: upstream

### Related

- [Filler word removal](#filler-word-removal) - Removes filler words when no cleanup reply is used
- [Cleanup prompts manager](#cleanup-prompts-manager) - Edits the preset that supplies the cleanup instructions

---

## Filler word removal

This step drops spoken filler words from dictation text and from meeting transcripts. It runs for every user and has no setting, so the only way to see its effect is to compare the spoken words with the inserted text.

### How it works

#### The filter

- `FillerWordFilter.apply` removes two kinds of material from a text.
- The filter first deletes the multi-word phrases of `fillerPatterns`, as whole words and without regard to case.
- "sort of" and "kind of" stay when a word that introduces a thing stands directly before them, or with one word between, in the same clause, as in "what kind of car" or "a strange kind of car". Otherwise they go, so "this kind of works" also stays, because when in doubt the words stay.
- The filter then splits the remaining text on single spaces and drops every word that matches an entry of `fillers`. The entries cover uh, um, hmm, ah, err and the comma forms of a few of them.
- After the removal the filter collapses repeated spaces, trims the ends and capitalizes the first letter when the first word has no capital of its own.
- Some words are kept. "er" is absent from `fillers` so that the Norwegian and Danish verb survives.
- "um" without a comma stays in a sentence that is clearly German or Portuguese, judged per sentence, and where German and English are doubtful it stays only beside German or Portuguese words.
- "mm" stays after a number, in digits or spelled out in English, Dutch or German, also after decimal and half forms such as "eight point five", "acht Komma fünf" and "two and a half".

#### Where it runs

- `finalizeDictationTranscript` calls `removeFillersWithLogging` whenever the cleanup step returns no result, so a dictation that skips the model still loses its fillers.
- A meeting transcript made from recorded audio passes through `cleanMeetingTranscript`, which removes engine artifacts and then fillers.
- The streamed Nemotron stop applies `FillerWordFilter.apply` to its final text.

### Limits

- A chunk whose final text comes from the live caption backend is used as it is.
- The streamed Nemotron stop skips the filter when the session recovered from a failure and keeps every word it heard.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/filler-word-filter.swift` | Code | line 11: FillerWordFilter holds the filler lists and rewrites the text |
| `native/sources/native-app/transcription-runtime.swift` | Code | line 1973: removeFillers applies the filter to a dictation or meeting transcript and keeps the segments |
| `native/sources/native-app/controller.swift` | Code | line 17285: finishNemotronStreamingStop filters the final text of a streamed dictation |
| `native/tests/transcriber-tests/filler-word-filter-tests.swift` | Test | Checks removal of uh, um and hmm, the surviving er, the collapsed spaces and the capitalized first letter |
| `manual-testing-playbook/transcript-cleanup/filler-words.md` | Playbook | Dictates spoken fillers and checks they are gone from the inserted text |

Origin: upstream

### Related

- [AI transcript cleanup](#ai-transcript-cleanup) - Sends the transcript to a model and keeps the raw words when it fails
- [Per-app dictation formatting](#per-app-dictation-formatting) - Changes capitalization and the final period per app

---

## Cleanup prompts manager

Use this to write the cleanup instructions as named presets and choose which preset the cleanup model receives. The manager opens as a sheet from the "Manage presets…" button under the "Cleanup preset" row in the "When you stop" section of the "Dictation" settings pane.

### How it works

#### Presets and editor

- The sheet is titled "Manage cleanup presets" and carries the line "Create reusable prompts for local and cloud dictation cleanup."
- It lists "Built-in presets" and "Custom presets" under gray sentence-case headings.
- `TranscriptCleanupPrompts.builtIns` holds "Default Cleanup", which carries `PostProcessorOption.defaultSystemPrompt`.
- The active preset is marked "Active".
- Each row clips its prompt to three lines, with blank lines dropped, and a longer prompt carries a "Show full prompt" button that expands it and a "Show less" button that folds it again.
- A row offers "Use" only while its preset is inactive. An active built-in row offers only "Duplicate" and an inactive built-in row adds "Use". An active custom row offers only "Edit" and "Delete" and an inactive custom row adds "Use" to them.
- "Default Cleanup" is active by default, so a first open shows only "Duplicate" on its row.
- "New preset" opens an editor that takes the title of the sheet, with a "Name" field and a "Prompt" field.
- The "Create preset" and "Save changes" buttons rest until the draft can be saved. An empty name, a name that repeats another preset, an empty prompt or an edit that changes nothing keeps the button disabled.
- A taken name is named while it is typed: "Use a unique preset name." A field that had text and lost it asks for text under the field: "Enter a preset name." for the name and "Enter cleanup instructions for this preset." for the prompt.
- Duplicate seeds the editor with the source prompt and '<name> Copy'. If that name is taken, it tries '<name> Copy 2' through '<name> Copy 99', then falls back to '<name> Copy ' plus the first four characters of `UUID().uuidString`.

#### What saving changes

- `createTranscriptCleanupPrompt` appends the preset to `customTranscriptCleanupPrompts` through `updateConfig`, makes it the active preset (`activeTranscriptCleanupPromptId`) and writes its prompt to `postProcessorSystemPrompt`, which is the text the cleanup request carries.
- `updateTranscriptCleanupPrompt` stores the edited name and prompt, and also refreshes `postProcessorSystemPrompt` when the edited preset is active.
- `selectTranscriptCleanupPrompt` sets the active preset and writes its text to `postProcessorSystemPrompt`.
- `deleteTranscriptCleanupPrompt` removes the preset and, if it was active, falls back to `TranscriptCleanupPrompts.defaultID` with the default prompt. The delete alert states that existing dictations are not affected.

### Limits

- When the selected cleanup model uses trained instructions, the section shows a "Cleanup prompt" row with "Built in" instead of this manager.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/transcript-cleanup-prompts-manager-view.swift` | Code | line 101: TranscriptCleanupPromptsManagerView draws the preset list, the editor and the delete alert |
| `native/sources/native-app/controller.swift` | Code | line 4449: selectTranscriptCleanupPrompt stores the active preset and copies its text into the cleanup prompt |
| `native/sources/native-app/models.swift` | Code | line 1677: TranscriptCleanupPrompts resolves a preset id to its name and prompt |
| `native/sources/native-app/settings-view.swift` | Code | line 1586: cleanupPromptSettings shows the "Cleanup preset" row and opens the manager |
| `native/sources/native-app/settings-definitions.swift` | Code | Declares the `cleanup_preset` setting over `TranscriptCleanupPrompts.presets(custom:)` |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks that a saved custom preset survives a config round trip and that a deleted preset resolves to the default |
| `manual-testing-playbook/transcript-cleanup/cleanup-prompts.md` | Playbook | Duplicates a preset, renames it, makes it active and deletes it again |

Origin: upstream

### Related

- [AI transcript cleanup](#ai-transcript-cleanup) - Sends the transcript through the selected preset
- [Cleanup model source](#cleanup-model-source) - Supplies the cleanup model releases this preset runs on

---

## Cleanup model source

Use this to get newer builds of the on-device cleanup models. A user meets the result in the "Cleanup" category of the "Models" screen, where an installed model with a newer build shows an update card.

### How it works

#### Fetching and verifying

- The app reads the newest on-device cleanup model builds from a signed catalog and keeps the last verified release set, initially the bundled builds, when that catalog cannot be verified.
- `CleanupModelCatalog.fetchLatest` downloads `cleanup-models.json` and its detached signature file from `defaultURL`.
- The `TRANSCRIBER_CLEANUP_MODEL_CATALOG_URL` environment variable overrides that URL.
- The fetch checks the signature with `Curve25519.Signing.PublicKey`, using the `SUPublicEDKey` value of the bundle or `productionPublicKey`.
- `latestReleases` merges the accepted releases over `bundledLatest`, which holds the build each slot ships with.
- A release is kept only when `validationFailure` passes. That check requires a matching slot and runtime, a positive sequence and a version, a repository under `skilled-transcriber/`, a full hex revision, flat and unique file names whose first file is the one the runtime loads, a size and a lower-case SHA-256 digest for each file. When a `minimumAppVersion` is given, it must be one the app meets.
- A wrong signature raises `CatalogError.badSignature` and a schema other than 1 raises `CatalogError.unsupportedSchema`.
- `fetchLatest` returns nil on any failure, so the previous set stays in place.

#### Updates

- `checkCleanupModelUpdates` calls `fetchLatest` at most once per `6 * 3600` seconds after a fetch that worked, unless `force` is set.
- `ModelLibraryState` starts `latestCleanupReleases` from `bundledLatest`.
- `cleanupModelUpdates` lists the installed models whose catalog release has a higher `sequence`.
- The update prompt names the download size and states that cleanup keeps using the current model until the update finishes.

### Limits

- A non-production build also accepts an unsigned catalog when `TRANSCRIBER_CLEANUP_MODEL_CATALOG_ALLOW_UNSIGNED` is set to 1.
- The update check never downloads weights.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/cleanup-model-catalog.swift` | Code | line 16: CleanupModelCatalog fetches and verifies the signed release list |
| `native/sources/native-app/cleanup-model-release.swift` | Code | line 74: validationFailure rejects a release that the app could not run |
| `native/sources/native-app/controller.swift` | Code | line 760: checkCleanupModelUpdates refreshes the catalog on the controller's schedule |
| `native/sources/native-app/model-library-state.swift` | Code | line 21: cleanupModelUpdates compares catalog releases with the installed ones |
| `native/sources/native-app/models-view.swift` | Code | line 2713: postProcessorUpdateMessage describes the download and the running model it keeps |
| `native/tests/transcriber-tests/cleanup-model-update-tests.swift` | Test | Checks signature verification, the rejected release fields and the fallback to the bundled set |
| `manual-testing-playbook/transcript-cleanup/cleanup-source.md` | Playbook | Checks the active state in the Cleanup category and that an update needs a newer signed release |

Origin: upstream

### Related

- [On-device cleanup model](#on-device-cleanup-model) - Holds the pinned files that a release installs
- [Cleanup prompts manager](#cleanup-prompts-manager) - Edits the instructions that run on the model

---

## On-device cleanup model

Use this to run transcript cleanup on this Mac with a downloaded model. A user meets it as the "Cleanup model" row under an on-device "Cleanup source" in the "When you stop" section of the "Dictation" settings pane and as a card in the "Cleanup" category of the "Models" screen.

### How it works

#### The pinned files

- An on-device cleanup model is a pinned set of files that the app checks by size and SHA-256 before it loads the weights.
- `ManagedCleanupModel` stores the repository id, a fixed revision and the file list. Each entry becomes a `ModelDownloadFile` with an expected byte count and a SHA-256 digest.
- `ModelSourceTable.fileURL` builds the remote URL of each entry. A repository under `skilled-transcriber/`, which covers Cleanup Lite and Pro Cleanup (Qwen 3.5), downloads from the project's GitHub release mirror. Any other repository, such as S1-mini, Qwen Basic Cleanup and the Gemma 4 cleanup model, downloads from huggingface.co with a URL built from the repository id, the revision and the file name.
- The initializer requires a non-empty artifact list and takes the first artifact as the model file, exposed as `modelFilename`. `sizeLabel` and `downloadSizeLabel` produce the size strings the interface shows.

#### Checking a download

- `manifest` builds the download request for the listed files.
- `isPresent` accepts a folder only when every listed path is a regular file of the expected size.
- `validate(modelURL:)` repeats that type and size check and then hashes each file, so a wrong size, a wrong file type or a different digest stops the load.

#### The descriptors in the app

- The app carries the archived GGUF descriptors `qwen08` and `qwen` in `managed-cleanup-model.swift`, the releases in `cleanup-model-release.swift`, the Gemma 4 descriptors in `gemma-native-audio-models.swift` and the archived MLX descriptors `qwen08MLX` and `qwenMLX` in `qwen-cleanup-mlx-artifacts.swift`.
- The local post-processor calls `validate(modelURL:)` on the matching descriptor before it builds the `LLM`.
- S1-mini and Qwen Basic Cleanup have a descriptor of their own, so a download asks for one fixed revision and `pinnedBuilds` names the files that may load. The first published S1-mini build is on that list too, because the app followed the newest build before it pinned one.
- `artifact` turns a release from the catalog into the same descriptor shape, so an installed release and the pinned constant are checked alike.

#### The model choice

- `PostProcessorOption.all` offers Cleanup Lite, Pro Cleanup (Qwen 3.5), S1-mini and Qwen Basic Cleanup, and `Gemma4LiteRTModel` adds the Gemma 4 models with Pro Cleanup (Gemma 4).
- A stored choice of a retired model, listed in `PostProcessorOption.retiredIDs`, loads as Cleanup Lite and leaves cleanup on or off as it was.
- While the chosen model is not downloaded, `PostProcessorOption.runtimeOption` uses the first downloaded model that works with the dictation model, so S1-mini is never the fallback for Bodhan. When none is left, the app shows "Local cleanup needs a model" once per launch for that choice.
- On its one cleanup pass, `RetiredFeatureCleanup.removeRetiredModel` deletes the retired LFM 2.5 model when its install record names its repository, and also deletes an already renamed .removing folder without requiring that record so an interrupted removal can finish.

### Limits

- A file that matches no build is refused, and the dictation keeps its raw words.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/managed-cleanup-model.swift` | Code | line 10: ManagedCleanupModel pins the repository files and validates a local copy |
| `native/sources/native-app/qwen-cleanup-mlx-artifacts.swift` | Code | lines 10 and 18: ManagedCleanupModel.qwen08MLX and ManagedCleanupModel.qwenMLX, the archived MLX descriptors that CleanupModelRelease.qwen08V12 and qwen2BV12 are built from (cleanup-model-release.swift:294-297) for the unmarkedLegacy slots (cleanup-model-release.swift:136-137) that CleanupModelInstallation.installedRelease identifies on disk via artifact.isPresent(at:) (cleanup-model-release.swift:160) |
| `native/sources/native-app/qwen3-post-processor.swift` | Code | line 511: loadBot validates the descriptor before it creates the LLM |
| `native/sources/native-app/cleanup-model-release.swift` | Code | line 61: artifact maps a catalog release onto a ManagedCleanupModel |
| `native/sources/transcriber-core/retired-feature-cleanup.swift` | Code | RetiredFeatureCleanup deletes the files of the retired cleanup model on the first launch |
| `native/sources/native-app/settings-view.swift` | Code | Draws the "Cleanup model" row or the "View cleanup models" button when no model fits |
| `native/sources/native-app/settings-definitions.swift` | Code | line 87: cleanupModelDefinitions builds the choices for the `cleanup_on_device_model` setting |
| `native/tests/transcriber-tests/cleanup-v2-tests.swift` | Test | Calls `ManagedCleanupModel.qwen08.validate` on a downloaded copy when `TRANSCRIBER_QWEN08_VERIFY_FILE` and `TRANSCRIBER_V12_GOLDEN_ROOT` are set |
| `native/tests/transcriber-tests/pinned-cleanup-model-tests.swift` | Test | Checks that every offered cleanup model is pinned with size and digest and that a damaged file is refused |
| `native/tests/transcriber-tests/llm-generation-limit-tests.swift` | Test | Calls `ManagedCleanupModel.qwen.validate` on a downloaded copy when `TRANSCRIBER_V12_GOLDEN_ROOT` is set |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks that a stored choice of a retired model loads as Cleanup Lite and keeps cleanup on or off, and that the fallback skips a model the dictation model cannot use |
| `native/tests/transcriber-tests/retired-feature-cleanup-tests.swift` | Test | Checks deletion when the record names the retired model and when an interrupted removal left a .removing folder |
| `manual-testing-playbook/transcript-cleanup/on-device-cleanup-model.md` | Playbook | Downloads a model, checks its pinned size and cleans a dictation once the files pass |

Origin: upstream

### Related

- [Cleanup model source](#cleanup-model-source) - Supplies the newer releases of these files
- [Cleanup thinking level](#cleanup-thinking-level) - Sets the thinking level the hosted cleanup models use

---

## Cleanup thinking level

Use this to control how much reasoning the hosted cleanup model does before it answers. The choice is the "Thinking" row in the "When you stop" section of the "Dictation" settings pane. The row appears only for a cleanup source whose selected model lists thinking levels.

### How it works

- The row renders the `cleanup_thinking` setting, which the settings definitions label "Transcript cleanup thinking" and draw as a discrete slider.
- Its options come from `selectableEfforts` on `ReasoningEffortPolicy`, so the slider offers only the levels that the current cleanup model accepts.
- The stored value is `transcriptCleanupReasoningEffort`, a `ReasoningEffort` that can also be empty.
- `TranscriptCleanupClient` passes the stored level to `generate`, which hands it to the ChatGPT and OpenAI transports.
- `openAIRequestBody` adds a `reasoning` object with an `effort` value when the effort policy returns one for that model.
- A level outside the model list resolves to that model's default level.
- A model with no listed levels sends no `reasoning` field.

### Limits

- The setting covers the ChatGPT and OpenAI cleanup sources. The Anthropic cleanup path asks for `AnthropicModelPolicy.briefTaskEffort(for:)` instead and does not read the stored level.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 2414: transcriptCleanupReasoningEffort stores the chosen level on the app config |
| `native/sources/native-app/transcript-cleanup-client.swift` | Code | line 217: generate forwards the level to the hosted cleanup request |
| `native/sources/native-app/settings-definitions.swift` | Code | Declares the `cleanup_thinking` setting over the levels the model accepts |
| `native/sources/native-app/settings-view.swift` | Code | line 1457: hostedCleanupSettings draws the "Thinking" row for the ChatGPT and OpenAI sources |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks the per-model defaults of `ReasoningEffortPolicy` and the config round trip of `transcriptCleanupReasoningEffort` |
| `manual-testing-playbook/transcript-cleanup/cleanup-thinking.md` | Playbook | Opens the Thinking row for an OpenAI cleanup model and keeps the chosen level |

Origin: upstream

### Related

- [AI transcript cleanup](#ai-transcript-cleanup) - Runs the request that carries the thinking level
- [Cleanup prompts manager](#cleanup-prompts-manager) - Sets the instructions the model reasons about

---

## Per-app dictation formatting

Use this to give each app its own writing style for dictated text. A user sets the rules in the "App formatting" section of the "Dictation" settings pane and meets the result in the app where the dictation lands.

### How it works

- Dictated text takes the capitalization and the final period of the saved rule for the app that receives it.
- `DictationAppFormatting` holds a letter case and a final period choice. `letterCase` keeps the original case or lowercases the whole text. `finalPeriod` keeps the last period or removes it.
- `apply(to:)` lowercases first, then drops a final period only when that period is the last non-whitespace character and is not part of an ellipsis, so questions and exclamations survive.
- `DictationAppFormattingRule.apply` matches one rule by bundle id and returns the text untouched when no rule matches.
- `activeRules` keeps only rules with a bundle id and a formatting other than unchanged.
- `captureDictationFormatting` snapshots those rules when a dictation starts and asks `shouldBufferStreaming` whether the session must wait for the stop. In paste mode an app with a rule waits, so the words are formatted for the app that receives them. The paste path applies the rule through `prepareTextForTarget`.
- `DictationFormattingTemplate.builtIns` supplies the starting points "Original", "Casual" and "Lowercase chat". A rule can also carry a saved template id.

### Limits

- The rules change capitalization and punctuation only. The code leaves the wording and the cleanup prompt alone.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/dictation-app-formatting.swift` | Code | line 10: DictationAppFormatting defines the two styles and rewrites a text |
| `native/sources/native-app/controller.swift` | Code | line 16766: captureDictationFormatting freezes the active rules and the streaming mode at dictation start |
| `native/sources/native-app/controller+dictation-formatting.swift` | Code | line 10: updateDictationFormatting stores a change and drops a rule that returns to unchanged |
| `native/tests/transcriber-tests/dictation-app-formatting-tests.swift` | Test | Checks the lowercasing cases, the kept punctuation, the exact bundle match and the buffering decision |
| `manual-testing-playbook/transcript-cleanup/app-formatting.md` | Playbook | Dictates one sentence into an app with a rule and into an app without one |

Origin: upstream

### Related

- [Formatting by app settings](#formatting-by-app-settings) - Edits a rule and saves a template
- [Filler word removal](#filler-word-removal) - Removes the spoken fillers before the formatting runs

---

## Formatting by app settings

Use this to give one app its own writing style. A user reaches it under "App formatting" in the "Dictation" settings pane, or through "Set up" on the one-time notice in the action bar of the Dictations screen.

### How it works

#### The app rows

- The section lets a user add an app, pick a template and set capitalization and the final period for that app.
- The section opens with the line "Set a writing style for each app." and lists one expandable row per app whose rule changes the text or whose row is expanded.
- The row shows the app icon, its name and the name of the template it follows, or "Custom".
- Expanding a row shows the "Template" menu, a "Preview" of `DictationFormattingTemplate.previewText` in the chosen style and a "Customize style" group with "Capitalization" and "Final period".
- The note under that group reads "Lowercase includes names, acronyms and links." and "Removing the final period keeps other punctuation."

#### Adding and removing apps

- "Add app…" opens a panel that accepts an application bundle. `addDictationFormattingApp` stores the bundle id and display name.
- The "Most-used apps" list ranks the apps that appear in recent dictation usage and marks a messaging app with a hint to try lowercase chat. A row offers "Customize" and a dismiss button that hides the suggestion for that app. "Remove app" deletes the rule.

#### Templates

- "Save as template…" opens a sheet with a "Template name" field and a "Save template" button.
- The "My templates" group lists saved templates with a "Remove" button and states that removing a template keeps the formatting already applied to apps.

### Limits

- `saveDictationFormattingTemplate` rejects an empty name, a name that repeats a built-in or saved template and a rule whose formatting changed in the meantime.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/dictation-formatting-settings-view.swift` | Code | line 10: DictationFormattingSettingsView draws the app rows, the suggestions and the template sheet |
| `native/sources/native-app/controller+dictation-formatting.swift` | Code | line 35: saveDictationFormattingTemplate stores a named template and links it to the app rule |
| `native/sources/native-app/dictation-app-formatting.swift` | Code | line 73: DictationFormattingTemplate holds the built-in templates and the preview text the sheet renders |
| `native/sources/native-app/settings-definitions.swift` | Code | Declares the per-app `dictation_format_case_` and `dictation_format_period_` settings that the rows render |
| `native/sources/native-app/settings-view.swift` | Code | Mounts the view as the "App formatting" section of the "Dictation" pane |
| `native/tests/transcriber-tests/dictation-app-formatting-tests.swift` | Test | Drives `dictation_format_preset_` and `dictation_format_case_` and the template save rules this screen uses |
| `manual-testing-playbook/transcript-cleanup/app-formatting-settings.md` | Playbook | Adds an app rule, styles it with a template, saves a named template and removes it |

Origin: upstream

### Related

- [Per-app dictation formatting](#per-app-dictation-formatting) - Applies the rule to the dictated text
- [Cleanup prompts manager](#cleanup-prompts-manager) - Manages the neighbouring preset list of the cleanup section
