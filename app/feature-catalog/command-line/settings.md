---
title: "Read and change app settings from the command line"
description: "The settings commands list, read, change and reset plain app settings by section, through the running app relay or one key of config.json, and refuse secrets, paths and settings-only rows."
trigger_phrases:
  - "Read and change app settings from the command line"
  - "transcriber-cli settings"
  - "change a setting from the command line"
  - "reset a setting from the command line"
version: 1.0.0.0
---

# Read and change app settings from the command line

## 1. OVERVIEW

The `settings` commands read and change the settings Settings shows. They share one table in TranscriberCore with the app. The app keeps each applier.

A session changes a setting only when the operator asks for it. `set` and `reset` write only with `--yes`.

---

## 2. HOW IT WORKS

### Listing and reads

`settings list` groups every row by Settings section, with id, label, value now, default, choices, access, reason, place, recordingSensitive and changed. `--changed` keeps only rows that differ from the default. `list` and `get` print text unless `--json` asks for the envelope. A missing `config.json` reads every value as its default and warns. A row whose value stands outside `config.json` prints no value. One group row stands for each family of per-item rows.

### Writes

`set` and `reset` print `before` and `after` and change nothing without `--yes`. With `--yes` they read the change back and print `verified: true`. A wrong id exits 3 with `not_found` and names the nearest ids. A wrong value exits 4 with `invalid_input` and names the choices.

When Skilled Transcriber runs, the command posts one request as `com.skilled.transcriber.settingsApply.request` and waits up to 10 seconds for the reply file in a private folder. The app applies the change through the shared setting executor, so the effects match a click in Settings. A recording-sensitive row is refused while a meeting records. When no answer comes, the command exits 5 with `database_unavailable` and writes nothing. It never writes the settings file beside a running app.

When Skilled Transcriber is closed, the command writes only the one config key through the shared one-key config writer. Every other key keeps its bytes, the file mode stays and a dated backup stands beside `config.json`. `config_changed` exits 7 when the file changed between the read and the swap.

### Refusals

Keys, tokens, sign-ins and paths to private files show as set or not set. They are not settable here and no value of theirs stands in any output or error. A setting that deletes data, asks macOS for a permission or needs a download is listed, and `set` refuses it with the place in Settings. Model, shortcut, microphone, calendar, language and prompt rows stay in Settings and Models.

To undo a closed-app write, close Skilled Transcriber, copy the backup over `config.json` and keep its mode, or run `settings reset <id> --yes`. A relay write has no backup file. Its undo is `set` back to the old value or `reset`.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/settings-command.swift` | Handler | line 409: SettingsCommand registers list, get, set and reset |
| `native/sources/transcriber-cli/settings-command.swift` | Shared | line 74: SettingsCLI reads values, refuses unsafe rows, relays or writes one key |
| `native/sources/transcriber-core/settings-catalog.swift` | Shared | line 148: SettingsCatalog holds id, label, section, key, kind, choices and default for every row |
| `native/sources/transcriber-core/settings-catalog.swift` | Shared | line 409: SettingsApplyRelay names the request notice and the reply file |
| `native/sources/native-app/settings-apply-relay.swift` | Handler | line 14: SettingsApplyRelayServer applies a relayed change through the shared executor |
| `native/sources/native-app/settings-definitions.swift` | Shared | line 148: settingsDefinitions reads shared labels and choices from the catalog |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/settings-catalog-tests.swift` | Automated test | line 12: SettingsCatalogTests covers table parity, defaults and the relay rules on synthetic controllers, registered in the gate and the CLI shard |
| `native/tests/transcriber-tests/settings-command-tests.swift` | Automated test | line 11: SettingsCommandTests covers list, get, set and reset, refusals, secrets, backups, mode and a fake relay on invented folders, registered in the gate and the CLI shard |

---

## 4. SOURCE METADATA

- Group: Command line
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `command-line/settings.md`
- Origin: fork-added (cli-settings)

Related references:
- [folders.md](folders.md) - Folder commands with the same envelope and relay shape
- [dictionary-list.md](dictionary-list.md) - Dictionary commands over the same settings file
