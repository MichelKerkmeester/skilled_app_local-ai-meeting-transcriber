---
title: "Skilled Transcriber app: COMMAND LINE"
description: "Feature catalog for the COMMAND LINE category of the app skill."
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

# Skilled Transcriber app: COMMAND LINE

## Show the command spec

**Show the command spec (transcriber-cli spec)**

The spec command prints every transcriber-cli command with its usage line, summary and examples as JSON.

A caller reads it before running a command. The CLI also points at it in the fix text of a usage error.

### How It Works

`transcriber-cli spec` builds a `CLIContext` from the global options and prints one JSON success envelope through `emitSuccess`. The payload is a `CommandSpecPayload`, which holds `schemaVersion` and a `commands` list. Each `SpecCommand` entry carries `name`, `usage`, `summary` and `examples`.

The entries come from `TranscriberCLI.specPayload()`. In this fork the list also holds `meetings search`. Running `transcriber-cli` with no subcommand reaches `TranscriberCLI.run()` and prints the same payload under the command name `transcriber-cli`.

When a caller passes an argument that the parser rejects, `TranscriberCLI.exit(withError:)` prints a failure envelope whose `fix` field tells the caller to run `transcriber-cli spec`. A rejection under `speakers`, `dictionary` or `folders` prints an `invalid_input` envelope with exit 4 and the fix "Run `transcriber-cli spec` for valid usage.", while every other parser rejection keeps that spec fix under the parser's own usage exit.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Handler | line 403: SpecCommand declares the `spec` command and emits the payload |
| `native/sources/transcriber-cli/cli.swift` | Shared | line 401: CommandSpecPayload shapes the payload and its per-command entries |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | `specPayloadIncludesCommands` checks that the payload names the command set and advertises every transcribe model |
| `native/tests/transcriber-tests/history-skill-tests.swift` | Automated test | `registryAndCLIDiscoveryAgree` checks that the payload lists the skills and history commands |

### Related

- Origin: fork-changed (global-search-terms-and-cli-search)
- [Show resolved paths](#show-resolved-paths) - Reports the paths a command resolves
- [Search meetings](features--command-line-meetings.md#search-meetings) - Searches stored meetings by word

## Show resolved paths

**Show resolved paths (transcriber-cli info)**

The info command reports the support folder and the database file that transcriber-cli resolved, with the bundle and executable paths it found.

A caller runs it before a read command to learn which library that command will open. It opens no database and only checks whether the database file exists.

### How It Works

`transcriber-cli info` builds a `CLIContext` from the global options and prints one JSON success envelope through `emitSuccess`. The `Payload` holds `supportDirectory`, `databasePath`, `databaseExists`, `appBundlePath`, `executablePath` and `schemaVersion`.

`CLIContext` resolves the paths in a fixed order. `--db-path` wins first, then `--support-dir`, then `TRANSCRIBER_DB_PATH`, then `TRANSCRIBER_SUPPORT_DIR`. With none of them set it uses the default support folder that `TranscriberPaths.defaultSupportDirectoryURL()` returns. Without a database path the database file is `transcriber.db` inside the support folder.

`appBundlePath()` walks the executable path for a `Contents` component and returns the enclosing `.app` path. When it finds none it returns `/Applications/Skilled Transcriber.app` if that folder exists and nil if not, so the payload can lack `appBundlePath`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Handler | line 578: InfoCommand declares the command, the Payload and the print call |
| `native/sources/transcriber-core/paths.swift` | Shared | line 66: defaultSupportDirectoryURL returns the fallback support folder |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | `makeSearchDatabase` builds `CLIContext(dbPath:supportDir:)` with a database path and a support folder |

### Related

- Origin: upstream
- [Show the command spec](#show-the-command-spec) - Prints every command as JSON
- [List meetings](features--command-line-meetings.md#list-meetings) - Lists stored meetings

## List dictations

**List dictations (transcriber-cli dictations list)**

The dictations list command returns recent dictations as JSON rows with their ID, timestamp, duration, word count and app context.

A caller reads it to find a dictation ID before a detailed read. The rows carry no transcript text.

### How It Works

The `list` subcommand takes `--limit`, which defaults to 10. A value of zero or less fails with "--limit must be greater than zero." When no database exists at the resolved path, the command returns an empty `data` array with the warning "No Skilled Transcriber database exists at the resolved path." and reads no dictation rows.

Otherwise `recentDictations` selects non-deleted rows ordered by `timestamp` and `id` descending. `DictationListRow` keeps `id`, `timestamp`, `durationSeconds`, `wordCount` and `appContext`. It drops `rawText`, `source` and the target app fields.

The global `--db-path` and `--support-dir` options choose the database. `TRANSCRIBER_DB_PATH` and `TRANSCRIBER_SUPPORT_DIR` do the same when the options are absent.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Handler | line 887: DictationsListCommand declares the subcommand, the limit option and the response rows |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 913: recentDictations reads the most recent dictation records |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | Checks that `DictationListRow` omits target app metadata from the encoded payload |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Exercises `recentDictations` ordering, limits and origin filters |

### Related

- Origin: upstream
- [Get a dictation](#get-a-dictation) - Reads one dictation with its raw text
- [List meetings](features--command-line-meetings.md#list-meetings) - Lists recent meetings from the command line

## Get a dictation

**Get a dictation (transcriber-cli dictations get)**

The dictations get command returns one dictation record, including its raw text, by ID.

A caller uses it after `dictations list` to read the transcript of one entry. The payload keeps the ID, timestamp, duration, word count and app context.

### How It Works

The command takes the dictation ID as its argument. It calls `ensureDatabaseAvailable` first, so a missing database fails with `database_unavailable` and "No Skilled Transcriber database exists at the resolved path."

`dictation` selects a row where `deleted_at` is null. An unknown or deleted ID fails with `not_found` and "No dictation exists with id ...". The success envelope carries a `DictationDetailPayload`.

`DictationDetailPayload` adds `rawText` to the list fields and omits `source` and the target app fields. The global `--db-path` and `--support-dir` options choose the database.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Handler | line 909: DictationsGetCommand declares the subcommand and prints the detail payload |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 1008: dictation reads one dictation record by ID |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | Checks that `DictationDetailPayload` omits target app metadata from the encoded payload |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Reads a dictation back by ID, including the stored raw text |

### Related

- Origin: upstream
- [List dictations](#list-dictations) - Lists recent dictations with metadata
- [Get a meeting](features--command-line-meetings.md#get-a-meeting) - Reads a full meeting record by ID

## Sample history

**Sample history (transcriber-cli history sample)**

The history sample command returns bounded samples of the selected saved sources for a fixed interval.

A caller uses it to gather evidence for a question about past work without asking a model to answer that question.

### How It Works

#### Interval and sources

`transcriber-cli history sample` takes `from` and `until` timestamps, an inclusive start and an exclusive end. Both must carry a timezone, and `HistorySample.date` rejects a value without one. The interval may span at most 31 days, and `query` accepts at most 300 UTF-8 bytes.

`sources` takes a comma-separated list from `meetings`, `dictations`, `commands` and `chat`. Omitting `--sources` or passing an empty list fails with `invalid_input` and exit 4, and the message is "Choose at least one source with --sources, such as meetings,dictations." An unknown source name still fails with `invalid_input` and the message "Unknown history source: <name>".

#### Local read and payload

The command reads only the local database, each source when a chosen kind needs it, and makes no model call.

The payload holds `from`, `until`, `meetings`, `history` and `coverage`. `coverage` states that the result is partial and not exhaustive history. `TranscriberHistoryAccess` rechecks every returned source in `sample` before it answers, and a changed source raises `GlobalSearchError.changedSources`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/history-command.swift` | Handler | line 22: HistorySample declares the interval options and the source list and prints the history packet |
| `native/sources/transcriber-core/history-access.swift` | Shared | Buckets the interval, retrieves meetings and revalidates every source |
| `native/sources/transcriber-core/history-reader.swift` | Shared | Reads each optional source class over the interval |
| `native/sources/transcriber-core/history-kind.swift` | Shared | Declares the accepted source names |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/history-skill-tests.swift` | Automated test | Checks that a timestamp without a zone fails and that a zoned value equals the matching UTC value |

### Related

- Origin: upstream
- [Read a history record](#read-a-history-record) - Reads one current text record

## Read a history record

**Read a history record (transcriber-cli history read)**

The history read command returns one current text record from a selected history source together with the revision that identifies it.

A caller uses it to confirm the current text of a sampled record before quoting it, because the revision shows whether the record changed since the sample.

### How It Works

`transcriber-cli history read` takes a source name and a record id. The accepted names are `dictations`, `commands` and `chat`. A request for `meetings` is refused with the message "Choose dictations, commands or chat."

`TranscriberHistoryReader` opens the database read-only and its `read` method returns `kind`, `id`, `parentID`, `date`, `title`, `text`, `revision` and `textIsTruncated`. The text stops at 16_000 bytes and `textIsTruncated` marks a shortened body. `revision` is a SHA256 digest of the record fields.

A chat record needs completed turns with current dependencies, and a chat turn that lists file dependencies or file attachments is also refused. A record that is missing, deleted or no longer current raises a not-found error with the message "Source is missing, deleted, or no longer valid."

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/history-command.swift` | Handler | line 65: HistoryRead declares the kind and id arguments and the rejection of meeting reads |
| `native/sources/transcriber-core/history-reader.swift` | Shared | Reads one record read-only, builds its revision and validates chat turns |
| `native/sources/transcriber-core/history-kind.swift` | Shared | Declares the accepted source names |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/history-skill-tests.swift` | Automated test | Reads dictation records through the reader and checks the returned source |

### Related

- Origin: upstream
- [Sample history](#sample-history) - Samples an interval across the selected sources
- [Get a dictation](#get-a-dictation) - Gets one dictation

## List skills

**List skills (transcriber-cli skills list)**

The skills list command prints the built-in history tasks and the meeting templates that a caller can run over local history.

A caller uses it to find the identifier that `transcriber-cli skills get` expects.

### How It Works

`transcriber-cli skills list` prints one row per entry with `id`, `version`, `title`, `summary` and `requiresQuery`. `requiresQuery` is true only for the project brief task.

The rows come from `TranscriberHistoryTask.catalog`, which holds the built-in tasks plus one row for each meeting template. A template row takes the id `template-` followed by the template id. Its summary is the template's own summary when it has one. Without one the fallback names the template: "A <category> meeting template." with the category lowercased for a built-in template that has a category, "A meeting template." for a built-in without one, "A template you made." for a personal template and "Imported from a SKILL.md file." for an imported one.

`skillCatalog` reads `config.json` in the support directory for `custom_meeting_templates`. A missing file yields the built-in catalog alone. A file that cannot be decoded raises a database error with the message "Could not read skill preferences:". The envelope carries no database path.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/history-command.swift` | Handler | line 112: SkillsList declares the command and the preference lookup |
| `native/sources/transcriber-core/history-skill.swift` | Shared | Declares the built-in tasks and builds the catalog that adds the meeting templates |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/history-skill-tests.swift` | Automated test | Checks the task catalog and that the spec payload lists the skills commands |

### Related

- Origin: upstream
- [Get a skill](#get-a-skill) - Reads the instructions of one skill
- [Sample history](#sample-history) - Samples an interval across the selected sources

## Get a skill

**Get a skill (transcriber-cli skills get)**

The skills get command prints the instructions of one history skill or one meeting template.

A caller uses it to load the instructions for a task before running that task with its own model.

### How It Works

`transcriber-cli skills get` looks the id up in the catalog that `skills list` prints. The id `transcriber-history` returns `TranscriberHistorySkill.markdown`.

A built-in task returns the text of `loadInstructions` joined with `TranscriberHistorySkill.guide`. A meeting template returns a front matter block with `name` and `description` followed by the template prompt.

`--markdown` writes that text to standard output. Without the flag the payload holds `id` and `instructions`. An unknown id raises a not-found error with the message "Unknown skill:". The command does not install or run the skill.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/history-command.swift` | Handler | line 119: SkillsGet declares the id argument, the markdown flag and the instruction selection |
| `native/sources/transcriber-core/history-skill.swift` | Shared | Loads the task instructions and holds the shared guide and the markdown export |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/history-skill-tests.swift` | Automated test | Parses skill ids, checks the exported markdown and checks the error for a malformed preferences file |

### Related

- Origin: upstream
- [List skills](#list-skills) - Lists the skills and meeting templates
- [Read a history record](#read-a-history-record) - Reads one current text record
