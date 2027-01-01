---
title: "Skilled Transcriber app: COMMAND LINE"
description: "Feature catalog for the COMMAND LINE category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "list meetings"
  - "transcriber-cli meetings list"
  - "recent meetings command"
  - "meeting ids for the cli"
  - "get a meeting"
  - "transcriber-cli meetings get"
  - "meeting transcript json"
  - "read one meeting record"
  - "search meetings"
  - "transcriber-cli meetings search"
  - "find a meeting by word"
  - "read only meeting search"
  - "update meeting notes"
  - "transcriber-cli meetings update-notes"
  - "replace meeting notes"
  - "meeting notes from a file"
  - "Manage meeting folders from the command line"
  - "transcriber-cli folders"
  - "create a meeting folder from the command line"
  - "delete a meeting folder from the command line"
  - "file meetings from the command line"
  - "transcriber-cli import"
  - "import files from the command line"
  - "preview file import"
---

# Skilled Transcriber app: COMMAND LINE

## List meetings

**List meetings (transcriber-cli meetings list)**

The meetings list command prints recent meetings with the id, title, start time, duration, word count, folder, status and applied template.

A caller uses it to find the id that `meetings get` and `meetings update-notes` need.

### How It Works

`transcriber-cli meetings list` builds a `CLIContext` from the global options. `--limit` defaults to 10 and must be greater than zero. `--folder-id` narrows the result to one folder and the folders below it.

When the database file is absent the command still succeeds. It prints an empty list and the warning "No Skilled Transcriber database exists at the resolved path."

Otherwise it runs `recentMeetings(limit:folderID:)` inside `withMigration` and maps each `MeetingRecord` to a `MeetingListRow`. The store skips deleted meetings and orders rows by start time, newest first. A row also carries `manualNotes`, `notesState`, `captureMode` and the applied template as `selectedTemplateID`, `selectedTemplateName` and `selectedTemplateKind`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Handler | line 614: MeetingsListCommand declares the options and emits the rows |
| `native/sources/transcriber-cli/cli.swift` | Shared | line 271: MeetingListRow shapes one meeting for the envelope |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 1274: recentMeetings reads live meeting rows ordered by start time |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | `meetingPayloadIncludesTemplateMetadata` checks that `MeetingListRow` carries the applied template fields |

### Related

- Origin: upstream
- [Get a meeting](#get-a-meeting) - Returns one full meeting record
- [Search meetings](#search-meetings) - Searches meetings by word

## Get a meeting

**Get a meeting (transcriber-cli meetings get)**

The meetings get command returns one stored meeting as JSON, with the raw transcript, the formatted notes and the audio and recording paths.

A caller runs it with an id from `meetings list` to read the detail payload of that meeting.

### How It Works

#### Meeting payload

`transcriber-cli meetings get <id>` builds a `CLIContext` and calls `ensureDatabaseAvailable`. When the database file is missing the command fails with a database unavailable error instead of an empty result.

The command reads the meeting through `withMigration` and `meeting(id:)`, then prints a `MeetingDetailPayload` in the success envelope. The payload holds `id`, `title`, `startTime`, `durationSeconds`, `rawTranscript`, `formattedNotes`, `wordCount`, `folderID`, `status`, `manualNotes`, `notesState`, `calendarEventID`, `micAudioPath`, `systemAudioPath`, `savedRecordingPath`, `selectedTemplateID`, `selectedTemplateName`, `selectedTemplateKind`, `selectedTemplatePrompt`, `visualContext`, `captureMode`, `captureModeSegments` and `transcriptionModel`.

#### Names and refusals

`MeetingDetailPayload` fills `rawTranscript` through `SpeakerNameLayer.resolve` with the names the command reads through `speakerDisplayNames`. `data.rawTranscript` shows an applied name on the label at the start of a line. A name that is empty or is only an address or a phone number is left out.

When no live meeting has that id the command fails with a not found error. The `fix` text points the caller at `transcriber-cli meetings list`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Handler | line 637: MeetingsGetCommand takes the id, reads the applied speaker names and emits the detail payload |
| `native/sources/transcriber-cli/cli.swift` | Shared | line 312: MeetingDetailPayload maps a MeetingRecord to the response fields and resolves the transcript through the applied speaker names |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 2030: meeting returns one meeting that is not deleted |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | `meetingPayloadIncludesTemplateMetadata` checks that `MeetingDetailPayload` carries `selectedTemplatePrompt` |

### Related

- Origin: fork-changed (speaker-identification)
- [List meetings](#list-meetings) - Lists the ids this command accepts
- [Search meetings](#search-meetings) - Finds a meeting by word
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - The full story of the applied names in exports and command output

## Search meetings

**Search meetings (transcriber-cli meetings search)**

The meetings search command finds stored meetings that hold every word of a query and prints the id, title, start time and an excerpt.

In this fork the command is new. It is read-only and answers from the global search index, not from the meeting tables.

A caller runs it to find a meeting by a word it remembers, such as the word budget.

### How It Works

`transcriber-cli meetings search <query>` takes `--limit` from 1 to 50 with a default of 10, plus the optional `--from` and `--until` bounds in ISO-8601. A blank query and a limit outside that range are input errors.

The command parses the two dates and calls `MeetingsSearchCommand.rows(context:query:limit:from:until:)`. That function opens `GlobalSearchIndex` with `readOnly` set, asks for the `meeting` kind only and never migrates the store, so a read-only database file works. A missing database is a database unavailable error. A missing index is a not found error whose fix asks the caller to open Skilled Transcriber once so it builds the index.

`matchExpression(for:)` turns each term into one quoted phrase and joins the phrases, so a meeting matches when it holds all the terms in any position and the words need not sit next to each other. Rows come with title matches first, then the newest meeting, then the lowest id. Each row is a `MeetingSearchRow` with `id`, `title`, `startTime` and `excerpt`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Handler | line 655: MeetingsSearchCommand declares the query options and prints the rows |
| `native/sources/transcriber-core/global-search-index.swift` | Shared | line 85: GlobalSearchIndex opens the index read-only and runs the query |
| `native/sources/transcriber-core/global-search-index.swift` | Shared | line 136: matchExpression makes each term a literal phrase |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | `meetingsSearchReturnsBoundedRows` and `meetingsSearchWithoutIndexReportsFix` exercise `MeetingsSearchCommand.rows` |
| `native/tests/transcriber-tests/global-search-tests.swift` | Automated test | `operatorCharactersAreEscaped` checks that `matchExpression` keeps words literal |

### Related

- Origin: fork-added (global-search-terms-and-cli-search)
- [List meetings](#list-meetings) - Lists recent meetings with their ids
- [Get a meeting](#get-a-meeting) - Reads the record a hit points at

## Update meeting notes

**Update meeting notes (transcriber-cli meetings update-notes)**

The meetings update-notes command replaces the stored notes of one meeting with text supplied on standard input or in a file.

An agent or a script uses it when it already holds the full notes body for an existing meeting. The command updates `formatted_notes` and leaves the title, transcript and manual notes untouched.

### How It Works

#### Input and validation

The caller passes the meeting ID as an argument and supplies the new body with `--stdin` or `--file`. `validate()` accepts exactly one of the two options and rejects a call that uses both or neither with "Use exactly one of --stdin or --file."

Before the write, the command calls `ensureDatabaseAvailable` and reads the meeting by ID. An unknown ID fails with `not_found` and "No meeting exists with id ...". The global `--db-path` or `--support-dir` option selects the database.

#### Write and response

`--stdin` reads all of standard input and decodes it as UTF8. `--file` reads the path as UTF8. The command trims the body only to test it. A body of whitespace alone fails with "Meeting notes cannot be empty." Otherwise the command merges the body over the stored notes before `updateMeetingNotes` saves it, `postDataDidChange` posts the data-change notification and the success envelope carries a fresh `MeetingDetailPayload`.

Stored notes can hold text colors as `<span data-color="...">` tags and other inline marks. The CLI prints notes without color tags. On a write, a line whose words did not change keeps its stored colors, wherever it stands in the new body. A changed line keeps the stored colors of words that stayed the same in the same order, and drops the colors of changed words instead of guessing. Bold, links and every other mark follow the new body. A deleted line takes its colors with it. A new line keeps the marks in the body. Code fence lines stay literal. The command still refuses an empty body and leaves the stored notes unchanged.

The command reads the meeting's applied speaker names and the fresh payload resolves `rawTranscript` through `SpeakerNameLayer.resolve`. The response reports the same names as `meetings get`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Handler | line 747: MeetingsUpdateNotesCommand declares the command, its ID argument and its notes source options, merges stored colors and emits a fresh payload with the meeting's applied speaker names |
| `native/sources/native-app/notes-markup-merge.swift` | Shared | NotesMarkupMerge keeps stored colors on unchanged lines and unchanged words of a changed line |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 4704: updateMeetingNotes writes `formatted_notes` for the meeting row |
| `native/sources/transcriber-core/paths.swift` | Shared | line 78: postDataDidChange posts the local data-change notification after the write |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Checks that `updateMeetingNotes` changes `formattedNotes` and keeps the meeting title |
| `native/tests/transcriber-tests/update-notes-command-tests.swift` | Automated test | Runs the built CLI on a temporary library: reads notes, changes one line, writes back and compares every mark; covers a repeated word, a moved line, a deleted line and an empty note |

### Related

- Origin: fork-changed (speaker-identification)
- [Get a meeting](#get-a-meeting) - Reads a full meeting record by ID
- [Search meetings](#search-meetings) - Searches meeting words from the command line
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - The full story of the applied names in exports and command output

## Manage meeting folders from the command line

The folders commands list, create, rename, move, reorder and delete meeting folders and file meetings, with dry runs, private backups, a confirmed delete and an open-app relay.

The `folders` commands manage the same folder tree and meeting placements as the app. They work while Skilled Transcriber runs and answer in the present JSON envelope with `before` and `after`.

Create, rename, move or delete a folder only through transcriber-cli folders and only when the operator asks for it. A delete also needs a yes after the list of what will move.

### How It Works

#### Listing and writes

`folders list` prints every folder with its id, name, parent, depth-first order, depth, recursive meeting count and direct meeting count. A broken tree still lists every row. A folder missing from `folder_order` stands last by id.

`folders create`, `rename`, `move`, `reorder`, `file` and `delete` take `--dry-run`. Unknown folder, parent and meeting ids, an empty name, a sibling name compared without case or outer spaces, a cycle and a reorder target outside the siblings are refused with a code and a fix. A meeting list is checked and written in one transaction, so one unknown id changes none of them. Moving a folder to its present parent or position is a no-op with no backup and no notice.

Every real write first makes a dated `folders-backup-<stamp>.json` beside the database, mode 0600. It holds every folder row and only the touched meeting ids and folder ids, never a meeting title. The write reads back before it posts `com.skilled.transcriber.foldersChanged` once, with no object or user info and immediate delivery.

#### Reorder, filing and rules

`folders reorder` moves a folder and its descendants before or after a sibling. It also copies the settings file to a dated backup and changes only `folder_order`, preserving every other key's bytes. It reads the key back after 1.5 seconds when the app runs, retries once from the current file and tree and fails loudly with both backups on a second miss.

`folders file` puts one or more meetings in a folder or makes them unfiled in one transaction. `folders delete` without `--confirm` writes nothing. It lists the meeting ids and count that become unfiled and every subfolder with its new parent, names the subfolders that will stand beside a folder with the same name, says that no meeting and no recording is deleted and names the confirming command. `--confirm` deletes only the folder row, makes its meetings unfiled and moves its subfolders one level up.

Rename and delete read `filing_rules` only from the file that `--filing-rules` names. A rule that names the old folder produces a warning with its rule number only, never the rule text. A missing file produces no warning.

#### Open-app relay

`DictionaryExternalChangeRelay` hears the folder notice and calls `FolderExternalChangeRelay.reload`. It reads folders and meetings again and takes `folder_order` from disk into memory without saving the older order over it. Selection, browser history, page history and visible undo drop references to a folder that is gone. Registered filing closures check the current tree before they write.

The speaker commands may also write while the app is open. The remove-person undo note recommends `sqlite3 <db> '.backup <copy>'` before the real run.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/folders-command.swift` | Handler | line 634: FoldersCommand registers list, create, rename, move, reorder, file and delete |
| `native/sources/transcriber-cli/folders-command.swift` | Shared | line 153: FoldersCLI maps commands, payloads, errors, backups, notices and retry |
| `native/sources/transcriber-core/folder-change-store.swift` | Shared | line 205: applyFolderChange checks and writes in one transaction |
| `native/sources/transcriber-core/folder-change-store.swift` | Shared | line 237: changeFolderOrder validates siblings and writes the order inside the same transaction |
| `native/sources/transcriber-core/folder-order-config-file.swift` | Shared | line 46: FolderOrderConfigFile changes only `folder_order` |
| `native/sources/transcriber-core/folder-tree.swift` | Shared | line 9: FolderTree orders broken trees and moves branches |
| `native/sources/transcriber-core/dictionary-config-file.swift` | Shared | The exclusive backup creator and byte-layout helpers shared with folder backups and order |
| `native/sources/transcriber-core/json-config-file.swift` | Shared | JSONConfigSnapshot, JSONConfigWrite and the shared raw reader, one-key renderer and atomic writer |
| `native/sources/native-app/folder-external-change-relay.swift` | Handler | line 11: FolderExternalChangeRelay refreshes the open app without saving old order |
| `native/sources/native-app/dictionary-external-change-relay.swift` | Handler | line 12: DictionaryExternalChangeRelay subscribes to the dictionary and folder notices and calls both reloads |
| `native/sources/native-app/controller+folders.swift` | Handler | line 13: reconcileExternalFolderReferences drops gone folder references |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/folders-command-tests.swift` | Automated test | line 57: FoldersCommandTests covers every command, refusals, private backups, delete confirmation, order retry, rule warnings and relay reconciliation on synthetic stores, registered in the gate and meetings shard |

### Related

- Origin: fork-added (cli-meeting-folders)
- [Meeting folders](features--meetings-library-folders.md#meeting-folders) - Folder controls in the app
- [Name a speaker label](features--command-line-speakers.md#name-a-speaker-label) - Speaker writes while the app runs

## Import files from the command line

transcriber-cli import reads markdown, text, VTT and SRT files or a folder with the same reader as the app, prints the preview and writes only with --yes.

`transcriber-cli import <path>...` runs the file import reader over files or folders and prints the preview as JSON. Without `--yes` it writes nothing and names the confirming command. With `--yes` it stores the ready items in one transaction in the Imported folder and reads the new meetings back.

### How It Works

The command resolves the support folder and store like the other commands. It reads the earlier file import identities from `meeting_imports` for the duplicate and same-name warnings, then calls `FileImportReader.read` and shapes `ImportPayload`. Each item carries id, file names, kind, title, date and confidence, suggested date, notes, transcript, duration, people, tags, identity, warnings and readiness. Skipped files stand in their own list.

With `--yes` it calls `DictationStore.importFiles`, checks that every returned meeting exists with source `file_import`, posts the data change notice when something arrived and prints `written`, `imported`, `skippedMeetings`, `meetingIDs` and `verified`. Limits are 50 MB and 10,000 files with an `invalid_input` refusal. A missing path or an empty list is refused the same way. No model summary runs and nothing is sent anywhere.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-cli/import-command.swift` | Handler | line 205: ImportCommand declares import with --yes |
| `native/sources/transcriber-cli/import-command.swift` | Shared | line 65: ImportCLI previews and writes through FileImportReader and importFiles |
| `native/sources/transcriber-cli/cli.swift` | Handler | line 416: TranscriberCLI registers the import command |
| `native/sources/transcriber-core/file-import-reader.swift` | Shared | line 9: FileImportReader is the shared reader behind the app and command |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/file-import-command-tests.swift` | Automated test | FileImportCommandTests covers preview, confirmed write, repeat skip, same-name warning and refusals |
| `native/tests/transcriber-tests/cli-tests.swift` | Automated test | TranscriberCLITests checks the spec payload lists the command set |

### Related

- Origin: fork-added (file-import)
- [Import files as meetings](features--meetings-library-folders.md#import-files-as-meetings) - The reader, preview value and storage
- [Read and change app settings from the command line](features--command-line-tools.md#read-and-change-app-settings-from-the-command-line) - The same preview-first and --yes write pattern
