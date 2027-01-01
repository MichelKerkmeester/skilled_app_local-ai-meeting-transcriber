---
title: "Skilled Transcriber app: Command line, history"
description: "Feature catalog for the command line category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "show the command spec"
  - "transcriber-cli spec"
  - "list transcriber-cli commands"
  - "command spec json"
  - "show resolved paths"
  - "transcriber-cli info"
  - "where is the Skilled Transcriber database"
  - "Skilled Transcriber support folder"
  - "list dictations"
  - "transcriber-cli dictations list"
  - "recent dictations"
  - "dictation history"
  - "get a dictation"
  - "transcriber-cli dictations get"
  - "full dictation record"
  - "dictation by id"
  - "sample history"
  - "transcriber-cli history sample"
  - "read history for a time range"
  - "read a history record"
  - "transcriber-cli history read"
  - "read a dictation record"
  - "read a saved history source"
  - "list skills"
  - "transcriber-cli skills list"
  - "list meeting templates"
  - "discover history tasks"
  - "get a skill"
  - "transcriber-cli skills get"
  - "export a skill markdown"
  - "read skill instructions"
---

# Skilled Transcriber app: Command line, history

[All features](feature-catalog.md) · [Show the command spec](#show-the-command-spec) · [Show resolved paths](#show-resolved-paths) · [List dictations](#list-dictations) · [Get a dictation](#get-a-dictation) · [Sample history](#sample-history) · [Read a history record](#read-a-history-record) · [List skills](#list-skills) · [Get a skill](#get-a-skill)

---

## Show the command spec

Use this to read what every transcriber-cli command does before you run one. The CLI also points at it in the fix text of a usage error.

**Example:** `transcriber-cli spec`

### How it works

- Prints every transcriber-cli command with its usage line, summary and examples as JSON.
- Builds a `CLIContext` from the global options and prints one JSON success envelope through `emitSuccess`.
- The payload is a `CommandSpecPayload`, which holds `schemaVersion` and a `commands` list. Each `SpecCommand` entry carries `name`, `usage`, `summary` and `examples`.
- The entries come from `TranscriberCLI.specPayload()`. In this fork the list also holds `meetings search`.
- Running `transcriber-cli` with no subcommand reaches `TranscriberCLI.run()` and prints the same payload under the command name `transcriber-cli`.
- When a caller passes an argument that the parser rejects, `TranscriberCLI.exit(withError:)` prints a failure envelope whose `fix` field tells the caller to run `transcriber-cli spec`.

### Limits

- A rejection under `speakers`, `dictionary` or `folders` prints an `invalid_input` envelope with exit 4. Its fix reads "Run `transcriber-cli spec` for valid usage."
- Every other parser rejection keeps that spec fix under the parser's own usage exit.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Code | line 403: SpecCommand declares the `spec` command and emits the payload |
| `native/sources/transcriber-cli/cli.swift` | Code | line 401: CommandSpecPayload shapes the payload and its per-command entries |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | `specPayloadIncludesCommands` checks that the payload names the command set and advertises every transcribe model |
| `native/tests/transcriber-tests/history-skill-tests.swift` | Test | `registryAndCLIDiscoveryAgree` checks that the payload lists the skills and history commands |
| `manual-testing-playbook/command-line/spec.md` | Playbook | Checks that the printed JSON lists every command and carries a meetings search entry |

Origin: fork-changed (global-search-terms-and-cli-search)

### Related

- [Show resolved paths](#show-resolved-paths) - Reports the paths a command resolves
- [Search meetings](features--command-line-meetings.md#search-meetings) - Searches stored meetings by word

---

## Show resolved paths

Run this before a read command to learn which library that command will open. It opens no database and only checks whether the database file exists.

**Example:** `transcriber-cli info`

### How it works

- Reports the support folder and the database file that transcriber-cli resolved, with the bundle and executable paths it found.
- Builds a `CLIContext` from the global options and prints one JSON success envelope through `emitSuccess`. The `Payload` holds `supportDirectory`, `databasePath`, `databaseExists`, `appBundlePath`, `executablePath` and `schemaVersion`.
- `CLIContext` resolves the paths in a fixed order. `--db-path` wins first, then `--support-dir`, then `TRANSCRIBER_DB_PATH`, then `TRANSCRIBER_SUPPORT_DIR`.
- With none of them set it uses the default support folder that `TranscriberPaths.defaultSupportDirectoryURL()` returns. Without a database path the database file is `transcriber.db` inside the support folder.
- `appBundlePath()` walks the executable path for a `Contents` component and returns the enclosing `.app` path.

### Limits

- When it finds no `Contents` component, `appBundlePath()` returns `/Applications/Skilled Transcriber.app` if that folder exists and nil if not, so the payload can lack `appBundlePath`.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Code | line 578: InfoCommand declares the command, the Payload and the print call |
| `native/sources/transcriber-core/paths.swift` | Code | line 66: defaultSupportDirectoryURL returns the fallback support folder |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | `makeSearchDatabase` builds `CLIContext(dbPath:supportDir:)` with a database path and a support folder |
| `manual-testing-playbook/command-line/info.md` | Playbook | Tries the default call and a call with `--support-dir` that points at an empty folder |

Origin: upstream

### Related

- [Show the command spec](#show-the-command-spec) - Prints every command as JSON
- [List meetings](features--command-line-meetings.md#list-meetings) - Lists stored meetings

---

## List dictations

Use this to find a dictation ID before a detailed read. The rows carry no transcript text.

**Example:** `transcriber-cli dictations list`

### How it works

- Returns recent dictations as JSON rows with their ID, timestamp, duration, word count and app context.
- The `list` subcommand takes `--limit`, which defaults to 10.
- `recentDictations` selects non-deleted rows ordered by `timestamp` and `id` descending.
- `DictationListRow` keeps `id`, `timestamp`, `durationSeconds`, `wordCount` and `appContext`. It drops `rawText`, `source` and the target app fields.
- The global `--db-path` and `--support-dir` options choose the database. `TRANSCRIBER_DB_PATH` and `TRANSCRIBER_SUPPORT_DIR` do the same when the options are absent.

### Limits

- A `--limit` value of zero or less fails. The message is "--limit must be greater than zero."
- When no database exists at the resolved path, the command returns an empty `data` array with the warning "No Skilled Transcriber database exists at the resolved path." and reads no dictation rows.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Code | line 887: DictationsListCommand declares the subcommand, the limit option and the response rows |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 913: recentDictations reads the most recent dictation records |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | Checks that `DictationListRow` omits target app metadata from the encoded payload |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Test | Exercises `recentDictations` ordering, limits and origin filters |
| `manual-testing-playbook/command-line/dictations-list.md` | Playbook | Checks that a new dictation is the first row with its metadata and no transcript text |

Origin: upstream

### Related

- [Get a dictation](#get-a-dictation) - Reads one dictation with its raw text
- [List meetings](features--command-line-meetings.md#list-meetings) - Lists recent meetings from the command line

---

## Get a dictation

Use this after `dictations list` to read the transcript of one entry. The payload keeps the ID, timestamp, duration, word count and app context.

**Example:** `transcriber-cli dictations get <id>`

### How it works

- Takes the dictation ID as its argument and returns one dictation record, including its raw text.
- It calls `ensureDatabaseAvailable` first. A missing database fails with `database_unavailable` and the message "No Skilled Transcriber database exists at the resolved path."
- `dictation` selects a row where `deleted_at` is null. The success envelope carries a `DictationDetailPayload`.
- `DictationDetailPayload` adds `rawText` to the list fields and omits `source` and the target app fields. The global `--db-path` and `--support-dir` options choose the database.

### Limits

- An unknown or deleted ID fails with `not_found` and the message "No dictation exists with id ...".

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Code | line 909: DictationsGetCommand declares the subcommand and prints the detail payload |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 1008: dictation reads one dictation record by ID |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | Checks that `DictationDetailPayload` omits target app metadata from the encoded payload |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Test | Reads a dictation back by ID, including the stored raw text |
| `manual-testing-playbook/command-line/dictations-get.md` | Playbook | Checks one dictation with its stored text and an unknown id |

Origin: upstream

### Related

- [List dictations](#list-dictations) - Lists recent dictations with metadata
- [Get a meeting](features--command-line-meetings.md#get-a-meeting) - Reads a full meeting record by ID

---

## Sample history

Use this to gather evidence for a question about past work without asking a model to answer that question.

**Example:** `transcriber-cli history sample --from 2026-11-04T00:00:00Z --until 2026-11-05T00:00:00Z --sources meetings,dictations`

### How it works

- Returns bounded samples of the selected saved sources for a fixed interval.
- Takes `from` and `until` timestamps, an inclusive start and an exclusive end. Both must carry a timezone, and `HistorySample.date` rejects a value without one.
- The interval may span at most 31 days, and `query` accepts at most 300 UTF-8 bytes.
- `sources` takes a comma-separated list from `meetings`, `dictations`, `commands` and `chat`.
- The command reads only the local database, each source when a chosen kind needs it, and makes no model call.
- The payload holds `from`, `until`, `meetings`, `history` and `coverage`. `coverage` states that the result is partial and not exhaustive history.
- `TranscriberHistoryAccess` rechecks every returned source in `sample` before it answers, and a changed source raises `GlobalSearchError.changedSources`.

### Limits

- Omitting `--sources` or passing an empty list fails with `invalid_input` and exit 4. The message is "Choose at least one source with --sources, such as meetings,dictations."
- An unknown source name still fails with `invalid_input` and the message "Unknown history source: <name>".

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/history-command.swift` | Code | line 22: HistorySample declares the interval options and the source list and prints the history packet |
| `native/sources/transcriber-core/history-access.swift` | Code | Buckets the interval, retrieves meetings and revalidates every source |
| `native/sources/transcriber-core/history-reader.swift` | Code | Reads each optional source class over the interval |
| `native/sources/transcriber-core/history-kind.swift` | Code | Declares the accepted source names |
| `native/tests/transcriber-tests/history-skill-tests.swift` | Test | Checks that a timestamp without a zone fails and that a zoned value equals the matching UTC value |
| `manual-testing-playbook/command-line/history-sample.md` | Playbook | Checks a sampled interval and the refusals for no source, an unknown source and a timestamp without a zone |

Origin: upstream

### Related

- [Read a history record](#read-a-history-record) - Reads one current text record

---

## Read a history record

Use this to confirm the current text of a sampled record before quoting it, because the revision shows whether the record changed since the sample.

**Example:** `transcriber-cli history read dictations <id>`

### How it works

- Returns one current text record from a selected history source together with the revision that identifies it.
- Takes a source name and a record id. The accepted names are `dictations`, `commands` and `chat`.
- `TranscriberHistoryReader` opens the database read-only and its `read` method returns `kind`, `id`, `parentID`, `date`, `title`, `text`, `revision` and `textIsTruncated`.
- The text stops at 16_000 bytes and `textIsTruncated` marks a shortened body. `revision` is a SHA256 digest of the record fields.

### Limits

- A request for `meetings` is refused with the message "Choose dictations, commands or chat."
- A chat record needs completed turns with current dependencies, and a chat turn that lists file dependencies or file attachments is also refused.
- A record that is missing, deleted or no longer current raises a not-found error with the message "Source is missing, deleted, or no longer valid."

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/history-command.swift` | Code | line 65: HistoryRead declares the kind and id arguments and the rejection of meeting reads |
| `native/sources/transcriber-core/history-reader.swift` | Code | Reads one record read-only, builds its revision and validates chat turns |
| `native/sources/transcriber-core/history-kind.swift` | Code | Declares the accepted source names |
| `native/tests/transcriber-tests/history-skill-tests.swift` | Test | Reads dictation records through the reader and checks the returned source |
| `manual-testing-playbook/command-line/history-read.md` | Playbook | Checks one dictation record with its text and revision and the refusal of a meeting source |

Origin: upstream

### Related

- [Sample history](#sample-history) - Samples an interval across the selected sources
- [Get a dictation](#get-a-dictation) - Gets one dictation

---

## List skills

Use this to find the identifier that `transcriber-cli skills get` expects.

**Example:** `transcriber-cli skills list`

### How it works

- Prints the built-in history tasks and the meeting templates that a caller can run over local history.
- Prints one row per entry with `id`, `version`, `title`, `summary` and `requiresQuery`. `requiresQuery` is true only for the project brief task.
- The rows come from `TranscriberHistoryTask.catalog`, which holds the built-in tasks plus one row for each meeting template. A template row takes the id `template-` followed by the template id.
- The summary of a template row is the template's own summary when it has one.
- Without one the fallback names the template: "A <category> meeting template." with the category lowercased for a built-in template that has a category, "A meeting template." for a built-in without one, "A template you made." for a personal template and "Imported from a SKILL.md file." for an imported one.
- `skillCatalog` reads `config.json` in the support directory for `custom_meeting_templates`. A missing file yields the built-in catalog alone. The envelope carries no database path.

### Limits

- A file that cannot be decoded raises a database error with the message "Could not read skill preferences:"

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/history-command.swift` | Code | line 112: SkillsList declares the command and the preference lookup |
| `native/sources/transcriber-core/history-skill.swift` | Code | Declares the built-in tasks and builds the catalog that adds the meeting templates |
| `native/tests/transcriber-tests/history-skill-tests.swift` | Test | Checks the task catalog and that the spec payload lists the skills commands |
| `manual-testing-playbook/command-line/skills-list.md` | Playbook | Checks the built-in task ids and the template rows, including a template created in the app |

Origin: upstream

### Related

- [Get a skill](#get-a-skill) - Reads the instructions of one skill
- [Sample history](#sample-history) - Samples an interval across the selected sources

---

## Get a skill

Use this to load the instructions for a task before running that task with its own model.

**Example:** `transcriber-cli skills get transcriber-history`

### How it works

- Prints the instructions of one history skill or one meeting template.
- Looks the id up in the catalog that `skills list` prints. The id `transcriber-history` returns `TranscriberHistorySkill.markdown`.
- A built-in task returns the text of `loadInstructions` joined with `TranscriberHistorySkill.guide`. A meeting template returns a front matter block with `name` and `description` followed by the template prompt.
- `--markdown` writes that text to standard output. Without the flag the payload holds `id` and `instructions`.

### Limits

- An unknown id raises a not-found error with the message "Unknown skill:"
- The command does not install or run the skill.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/history-command.swift` | Code | line 119: SkillsGet declares the id argument, the markdown flag and the instruction selection |
| `native/sources/transcriber-core/history-skill.swift` | Code | Loads the task instructions and holds the shared guide and the markdown export |
| `native/tests/transcriber-tests/history-skill-tests.swift` | Test | Parses skill ids, checks the exported markdown and checks the error for a malformed preferences file |
| `manual-testing-playbook/command-line/skills-get.md` | Playbook | Checks a task and a template, the markdown flag and an unknown id |

Origin: upstream

### Related

- [List skills](#list-skills) - Lists the skills and meeting templates
- [Read a history record](#read-a-history-record) - Reads one current text record
