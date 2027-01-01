---
title: "Skilled Transcriber app: Command line, tools"
description: "Feature catalog for the command line category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "read model terms"
  - "transcriber-cli model-terms"
  - "medasr license"
  - "accept medasr terms"
  - "transcribe an audio file"
  - "transcriber-cli transcribe"
  - "transcribe mp3 to text"
  - "save transcript as meeting"
  - "Read and change app settings from the command line"
  - "transcriber-cli settings"
  - "change a setting from the command line"
  - "reset a setting from the command line"
  - "inspect the running Skilled Transcriber window"
  - "Inspect and drive the running window"
  - "transcriber-cli ui"
  - "screenshot Skilled Transcriber without screen recording"
  - "check focus in Skilled Transcriber from the command line"
---

# Skilled Transcriber app: Command line, tools

[All features](feature-catalog.md) · [Read model terms](#read-model-terms) · [Transcribe an audio file](#transcribe-an-audio-file) · [Read and change app settings from the command line](#read-and-change-app-settings-from-the-command-line) · [Inspect and drive the running window](#inspect-and-drive-the-running-window)

---

## Read model terms

Use this to read the MedASR terms and the prohibited use policy in a terminal before you decide to use the model, or to record your acceptance without opening the app.

**Example:** `transcriber-cli model-terms medasr`

### How it works

- `transcriber-cli model-terms medasr` writes the text that `MedASRLicense.agreementText()` returns to standard output as plain text. The output is not a JSON envelope. The text holds a short introduction, the bundled license and the bundled prohibited use policy.
- With `--accept` the command calls `MedASRLicense.accept()`, which writes the `version` and `acceptedAt` record to `ModelLicenses/medasr.json` under the default support folder and then prints "MedASR terms accepted."
- Without the flag the last line reads "To accept: transcriber-cli model-terms medasr --accept".
- `isAccepted` reads that record back. It returns false when the file is missing, when it cannot be decoded or when the stored `version` differs from the current one.

### Limits

- Reading never grants acceptance. Only `--accept` records it.
- `validate()` rejects any model name other than `medasr` with the message "Terms are available for medasr."
- The command declares no path options, so the record always lands in the default support folder.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/model-terms-command.swift` | Code | line 9: ModelTermsCommand parses the model name and `--accept` and prints the terms |
| `native/sources/transcriber-core/med-asr-license.swift` | Code | line 9: MedASRLicense loads the bundled agreement and stores the acceptance record |
| `native/tests/transcriber-tests/med-asr-tests.swift` | Test | `cliAcceptance` checks that reading records nothing and that `--accept` stores the acceptance |
| `manual-testing-playbook/command-line/model-terms.md` | Playbook | Tries the read call, the accept hint on the last line and the refusal of another model name |

Origin: upstream

### Related

- [Transcribe an audio file](#transcribe-an-audio-file) - Transcribes a local audio file with a bundled model
- [Show resolved paths](features--command-line-history.md#show-resolved-paths) - Reports the resolved support folder

---

## Transcribe an audio file

Use this to turn a recording you already have, such as a weekly planning call, into a transcript without opening the app. It runs with a local model on this Mac, or with Mistral when you ask for it.

**Example:** `transcriber-cli transcribe ~/Desktop/lantern-orchard.m4a`

### How it works

#### Reading the file

- `transcriber-cli transcribe <file>` accepts only the extensions in `supportedExtensions`: `m4a`, `mp4`, `wav` and `mp3`.
- `validate()` throws "Unsupported audio file extension. Supported extensions: mp3, mp4, m4a, wav." for anything else.
- `run()` reports a path that does not exist as a not found error, and its fix names the accepted extensions.

#### Transcription

- The command hands the file to `TranscriberAudioTranscriptionPipeline.run`. The pipeline prepares a temporary WAV through `TranscriberAudioFilePreparer`, transcribes that WAV with `RoutingAudioTranscriber` and the `--model` value and then trims the text. Progress lines go to standard error.
- `--model` accepts every case of `TranscribeModel`, the enum `transcribe-command.swift` declares, with `parakeet-unified` as the default.
- The accepted values, in enum order, are `parakeet-v3`, `parakeet-v2`, `parakeet-redux`, `phonon-2.5`, `parakeet-unified`, `parakeet-eou-320ms`, `sensevoice`, `qwen3-asr`, `granite-speech-4.1`, `voxtral-mini`, `nemotron35`, `apple-speech`, `medasr`, `cohere-transcribe`, `bodhan-core`, `bodhan-flex`, `bodhan-core-int8`, `bodhan-flex-int8`, `gemma4-e2b`, `gemma4-e4b`, `whisper-tiny`, `whisper-tiny-english`, `whisper-small`, `whisper-small-english`, `whisper-medium-english`, `whisper-large-turbo` and `voxtral-small-3.1`.
- `transcriber-cli spec` and `transcriber-cli transcribe --help` enumerate the same set, both built from `TranscribeModel.allCases`.
- Among these values, `granite-speech-4.1` and `voxtral-mini` reach the `mlx-speech` backend and need the MLX shader library.
- `voxtral-small-3.1` sends the file to Mistral with the key from the app. It needs the confirmation given in the app or `--send-audio-to-mistral`. It prints one line per speaker turn and sends the `--dictionary` words along.
- `transcriber-cli mistral-check` is a separate check with real audio, run by hand.
- `--dictionary` loads a JSON file through `loadCustomWords` and applies its entries to the transcript. The payload counts words with `DictationStore.countWords`.

#### Output and saving

- `--format` chooses `text`, `markdown` or `json`. The `json` form wraps `TranscribeJSONPayload` in the success envelope.
- `--output` creates the parent folder and writes the text there, otherwise the text goes to standard output. When the write fails after all, the text goes to standard error and the command ends with an input error.
- `--summarize` asks the configured summary backend. A failure becomes a warning instead of an error.
- `--save-meeting` opens and migrates an existing database before the transcription and stops when it cannot be written. After it, the command copies the audio into the `meeting-recordings` folder and inserts a meeting with the template id `cli-audio-import`.
- A failed copy becomes a warning and the meeting is still inserted. A meeting that cannot be saved becomes a warning too, the text is still returned and the copy is removed. The saved meeting names the model that made it. The title comes from `--title`, else from the file name.

### Limits

- The pipeline stops with an input error when no speech is left.
- `--output` is checked before the audio is read. A folder or a place that cannot be written is an input error.
- `voxtral-small-3.1` refuses while Privacy mode is on in the app.
- A `--dictionary` entry set that empties the transcript is an input error.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/transcribe-command.swift` | Code | line 31: graniteSpeech41 declares `--model granite-speech-4.1` and voxtralMini declares `--model voxtral-mini` |
| `native/sources/transcriber-cli/transcribe-command.swift` | Code | line 136: TranscribeCommand declares the options and writes the chosen format |
| `native/sources/transcriber-cli/cli.swift` | Code | line 12: CLIContext resolves the support folder and the store the pipeline writes to |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 7607: countWords counts the words reported in the payload |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | `transcribeRejectsUnsupportedExtension` and `dictionaryOptionParses` exercise `TranscribeCommand` parsing |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | `transcribeEnumsAcceptDocumentedValues` checks the `--model` and `--format` values |
| `manual-testing-playbook/command-line/transcribe.md` | Playbook | Transcribes the fixture audio as text, JSON and a Markdown file and saves it as a meeting |

Origin: fork-changed (mlx-speech-models)

### Related

- [Mistral transcription](features--transcription-models-hosted-backends.md#mistral-transcription) - The hosted model and the live check
- [Read model terms](#read-model-terms) - Reads and accepts the MedASR terms
- [List meetings](features--command-line-meetings.md#list-meetings) - Lists the meetings a saved import joins

---

## Read and change app settings from the command line

Use this to read and change the plain app settings that the Settings page shows, from the command line. The commands share one table in TranscriberCore with the app, and the app keeps each applier. A session changes a setting only when the operator asks for it.

**Example:** `transcriber-cli settings list`

### How it works

#### Listing and reads

- `settings list` groups every row by Settings section, with id, label, value now, default, choices, access, reason, place, recordingSensitive and changed. `--changed` keeps only rows that differ from the default.
- `list` and `get` print text unless `--json` asks for the envelope.
- One group row stands for each family of per-item rows.

#### Writes

- `set` and `reset` print `before` and `after` and change nothing without `--yes`. With `--yes` they read the change back and print `verified: true`.
- When Skilled Transcriber runs, the command posts one request as `com.skilled.transcriber.settingsApply.request` and waits up to 10 seconds for the reply file in a private folder. The app applies the change through the shared setting executor, so the effects match a click in Settings.
- When Skilled Transcriber is closed, the command writes only the one config key through the shared one-key config writer. Every other key keeps its bytes, the file mode stays and a dated backup stands beside `config.json`.
- To undo a closed-app write, close Skilled Transcriber, copy the backup over `config.json` and keep its mode, or run `settings reset <id> --yes`. A relay write has no backup file. Its undo is `set` back to the old value or `reset`.

### Limits

- A missing `config.json` reads every value as its default and warns. A row whose value stands outside `config.json` prints no value.
- A wrong id exits 3 with `not_found` and names the nearest ids. A wrong value exits 4 with `invalid_input` and names the choices.
- A recording-sensitive row is refused while a meeting records. When no answer comes, the command exits 5 with `database_unavailable` and writes nothing. It never writes the settings file beside a running app.
- `config_changed` exits 7 when the file changed between the read and the swap.
- Keys, tokens, sign-ins and paths to private files show as set or not set. They are not settable here and no value of theirs stands in any output or error.
- A setting that deletes data, asks macOS for a permission or needs a download is listed, and `set` refuses it with the place in Settings. Model, shortcut, microphone, calendar, language and prompt rows stay in Settings and Models.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/settings-command.swift` | Code | line 409: SettingsCommand registers list, get, set and reset |
| `native/sources/transcriber-cli/settings-command.swift` | Code | line 74: SettingsCLI reads values, refuses unsafe rows, relays or writes one key |
| `native/sources/transcriber-core/settings-catalog.swift` | Code | line 148: SettingsCatalog holds id, label, section, key, kind, choices and default for every row |
| `native/sources/transcriber-core/settings-catalog.swift` | Code | line 409: SettingsApplyRelay names the request notice and the reply file |
| `native/sources/native-app/settings-apply-relay.swift` | Code | line 14: SettingsApplyRelayServer applies a relayed change through the shared executor |
| `native/sources/native-app/settings-definitions.swift` | Code | line 148: settingsDefinitions reads shared labels and choices from the catalog |
| `native/tests/transcriber-tests/settings-catalog-tests.swift` | Test | line 12: SettingsCatalogTests covers table parity, defaults and the relay rules on synthetic controllers, registered in the gate and the CLI shard |
| `native/tests/transcriber-tests/settings-command-tests.swift` | Test | line 11: SettingsCommandTests covers list, get, set and reset, refusals, secrets, backups, mode and a fake relay on invented folders, registered in the gate and the CLI shard |
| `manual-testing-playbook/command-line/settings.md` | Playbook | Tries listing, changed-only rows, the yes rule, refusals, secret masking, a dated backup and the relay to a running app |

Origin: fork-added (cli-settings)

### Related

- [Manage meeting folders from the command line](features--command-line-meetings.md#manage-meeting-folders-from-the-command-line) - Folder commands with the same envelope and relay shape
- [List the dictionary words](features--command-line-dictionary-tools.md#list-the-dictionary-words) - Dictionary commands over the same settings file

---

## Inspect and drive the running window

Use this to let an agent check a layout, a selection or a focus change in the installed app, without macOS computer-use tools. The app does the drawing and the input itself, so no helper process needs Screen Recording or Accessibility and macOS shows no window picker for an unknown app. The commands are off unless UI inspection is on.

**Example:** `transcriber-cli ui tree`

### How it works

#### Commands and request channel

- `transcriber-cli ui` has seven commands: `snapshot --out <path.png>`, `tree`, `focus`, `key <combo>`, `click (--id <identifier> | --label <text> | --point x,y)`, `navigate <screen>` and `windows`.
- `snapshot`, `tree`, `focus`, `key` and `click` take `--window main|search|sheet|settings|key|front|#<number>`: `main` is the dashboard window, `search` the sheet on it, `sheet` an alias of `search`, `settings` the Settings page while it is open, `key` the key window, `front` the frontmost visible window and `#<number>` a window number from `windows`.
- `snapshot` and `tree` default to `main`, the others to `key`. Every command takes `--json` for the JSON envelope instead of text, `--timeout <seconds>` (5 by default, above 0 and at most 120) and `--app <bundle-id>` to ask one Skilled Transcriber, such as a dev lane, when more than one runs.
- The command makes a folder only the user can read, named `transcriber-ui-` and a random id in the temporary folder. It posts one request as the distributed notice `com.skilled.transcriber.uiInspection.request` for immediate delivery, the channel the dictionary and speaker commands already use, and waits for `reply.json` in that folder.
- The reply never travels in the notice, because every process of the user can read notices and a tree can name a meeting.
- The app writes the reply beside its final name and renames it without replacing a reply already there, so the first app to answer wins. It drops a request whose reply path is not `reply.json` in a real `transcriber-ui-` folder. The command deletes the folder when it returns. No port is opened.
- The app reads its switch once at launch: the environment variable `TRANSCRIBER_UI_INSPECTION=1` or the default `TranscriberUIInspection` set with `defaults write com.skilled.transcriber TranscriberUIInspection -bool true`.

#### Window reading and input

- `snapshot` draws the window's frame view, title bar and traffic lights included, with `cacheDisplay` at the window's backing scale and writes a PNG only to the path given. The path must end in `.png` and its folder must exist.
- It prints the path, the pixel size, the size in points with the scale, the window number and the window frame in screen points. It prints a warning on standard error first, because the picture can show real meetings.
- `tree` prints one line per accessibility element: role and subrole, label or title, value, `#identifier`, the frame in points from the window's top-left corner, which is the snapshot's corner, and the words `focused`, `selected` and `disabled`. A cell reports the identifier and label of its control.
- `focus` prints the window, whether it is key and whether the app is active, the AppKit responder, whether it is a field editor, whether AppKit draws a focus ring and the deepest focused element.
- `key` posts a key down and a key up with the US key code, the characters and the modifiers of a combo such as `cmd+k`, `shift+cmd+f`, `esc` or `return`.
- `click --id` or `--label` finds the first element in the tree with that identifier, label or title and runs its press action, and an element without one gets a click at its center. `click --point` posts a left click at the point.
- `key`, `click` and `focus` default to the key window and fall back to the main window while Skilled Transcriber is inactive and has none.
- `key` and a mouse click bring Skilled Transcriber to the front, wait a quarter of a second and send nothing, failing with `ui_failed`, when the window is still not key, and otherwise reply a quarter of a second after the input, so a `focus` that follows reads the result.
- A press by identifier or label replies first and runs the press right after, so a press that opens an alert cannot make the command time out.
- `navigate` opens a sidebar destination as its row does: `dictations`, `insights`, `meetings`, `templates`, `chat`, `people`, `dictionary`, `models`, `shortcuts`, `settings` or `about`. `models`, `shortcuts`, `settings` and `about` open the Settings page on their tab, Settings on the last one. `timeline` opens Meetings, where the activity feed lives. `meeting-chat` opens Chat.

### Limits

- The snapshot file is created readable by the user alone. An existing file or a link at the path is refused unless `--force` is given, and `--force` renames a private file over the path instead of writing through a link.
- AppKit draws a ring only for a responder whose ring type is not none and whose ring mask has an area, so a SwiftUI focus effect does not show there and a snapshot settles what the views draw.
- A snapshot can differ from the screen where a view draws with behind-window vibrancy or a Metal or video layer.
- While inspection is off the app touches no window and, after half a second, answers `ui_inspection_disabled`, so a second Skilled Transcriber that has it on answers first. An app whose bundle id is not the `--app` value ignores the request.
- A refused call or unknown window name exits 4 with `invalid_input`. A valid window selector whose window is not open or an unknown element exits 3 with `not_found`.
- No answer exits 9 with `app_unavailable`. Inspection off exits 10 with `ui_inspection_disabled`. Other failures exit 11 with `ui_failed`, each with the failure envelope.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/ui-command.swift` | Code | line 14: UICommand declares the seven commands and their spec entries |
| `native/sources/transcriber-cli/ui-command.swift` | Code | line 75: send makes the private reply folder, posts the request and waits for the reply |
| `native/sources/transcriber-cli/ui-command.swift` | Code | line 45: exitCode maps each failure code to its exit status |
| `native/sources/transcriber-cli/ui-command.swift` | Code | line 176: UISnapshotCommand checks the output path and prints the privacy warning |
| `native/sources/transcriber-cli/ui-command.swift` | Code | line 270: UIClickCommand takes exactly one of the identifier, the label and the point |
| `native/sources/transcriber-core/ui-inspection.swift` | Code | line 25: isEnabled reads the environment variable and the default |
| `native/sources/transcriber-core/ui-inspection.swift` | Code | line 35: isAcceptableReplyPath admits only reply.json in a real transcriber-ui folder |
| `native/sources/transcriber-core/ui-inspection.swift` | Code | line 254: textLines prints one indented line per element |
| `native/sources/transcriber-core/ui-inspection.swift` | Code | line 401: UIKeyCombo parses a combo into modifiers, a key code and characters |
| `native/sources/native-app/ui-inspection-server.swift` | Code | line 59: start begins listening at launch with the switch read once |
| `native/sources/native-app/ui-inspection-server.swift` | Code | line 88: handle answers each request, or ignores it for another bundle id |
| `native/sources/native-app/ui-inspection-server.swift` | Code | line 223: write puts the reply in place without replacing one already there |
| `native/sources/native-app/ui-inspection-server.swift` | Code | line 287: snapshot draws the frame view into a PNG readable by the user alone |
| `native/sources/native-app/ui-inspection-server.swift` | Code | line 419: focus reads the responder, the ring and the focused element |
| `native/sources/native-app/ui-inspection-server.swift` | Code | line 489: clickTarget chooses an element's press or a mouse click at a point |
| `native/sources/native-app/app-delegate.swift` | Code | line 70: UIInspectionServer starts listening once the controller has started |
| `native/tests/transcriber-tests/ui-inspection-tests.swift` | Test | `UIInspectionTests` checks the switch, the reply path rule, the notice payload, an app that is off, the bundle id filter, the first reply winning, the tree with its frames, a snapshot with its size and its refusals, focus on a field editor without a ring, the key and mouse events, the tree and focus encoding, the combo, point, window and screen parsing, each command's request and refusals, the client's reply, refusal and timeout, and the spec entries |
| `manual-testing-playbook/command-line/ui-inspection.md` | Playbook | Tries the commands with inspection off and on, a snapshot, the tree, a key press, a click and a navigate call |

Origin: fork-added (cli-ui-inspection)

### Related

- [Show the command spec](features--command-line-history.md#show-the-command-spec)
