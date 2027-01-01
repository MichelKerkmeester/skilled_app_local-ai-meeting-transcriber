---
title: "Skilled Transcriber app: Command line, meetings"
description: "Feature catalog for the command line category of the app skill."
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

# Skilled Transcriber app: Command line, meetings

[All features](feature-catalog.md) · [List meetings](#list-meetings) · [Get a meeting](#get-a-meeting) · [Search meetings](#search-meetings) · [Update meeting notes](#update-meeting-notes) · [Manage meeting folders from the command line](#manage-meeting-folders-from-the-command-line) · [Import files from the command line](#import-files-from-the-command-line)

---

## List meetings

Find the id of a recent meeting. A caller passes that id to `meetings get` and `meetings update-notes`.

**Example:** `transcriber-cli meetings list`

### How it works

- `transcriber-cli meetings list` builds a `CLIContext` from the global options.
- `--limit` defaults to 10 and must be greater than zero.
- `--folder-id` narrows the result to one folder and the folders below it.
- It prints recent meetings, each with the id, title, start time, duration, word count, folder, status and applied template.
- When the database file exists it runs `recentMeetings(limit:folderID:)` inside `withMigration` and maps each `MeetingRecord` to a `MeetingListRow`.
- The store skips deleted meetings and orders rows by start time, newest first.
- A row also carries `manualNotes`, `notesState`, `captureMode` and the applied template as `selectedTemplateID`, `selectedTemplateName` and `selectedTemplateKind`.

### Limits

- When the database file is absent the command still succeeds. It prints an empty list and the warning "No Skilled Transcriber database exists at the resolved path."

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Code | line 614: MeetingsListCommand declares the options and emits the rows |
| `native/sources/transcriber-cli/cli.swift` | Code | line 271: MeetingListRow shapes one meeting for the envelope |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 1274: recentMeetings reads live meeting rows ordered by start time |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | `meetingPayloadIncludesTemplateMetadata` checks that `MeetingListRow` carries the applied template fields |

Origin: upstream

### Related

- [Get a meeting](#get-a-meeting) - Returns one full meeting record
- [Search meetings](#search-meetings) - Searches meetings by word

---

## Get a meeting

Read one full meeting record by its id. A caller runs it with an id from `meetings list` to read the detail payload of that meeting.

**Example:** `transcriber-cli meetings get <id>`

### How it works

#### Meeting payload

- The command returns one stored meeting as JSON, with the raw transcript, the formatted notes and the audio and recording paths.
- `transcriber-cli meetings get <id>` builds a `CLIContext` and calls `ensureDatabaseAvailable`.
- The command reads the meeting through `withMigration` and `meeting(id:)`, then prints a `MeetingDetailPayload` in the success envelope.
- The payload holds `id`, `title`, `startTime`, `durationSeconds`, `rawTranscript`, `formattedNotes`, `wordCount`, `folderID`, `status`, `manualNotes`, `notesState`, `calendarEventID`, `micAudioPath`, `systemAudioPath`, `savedRecordingPath`, `selectedTemplateID`, `selectedTemplateName`, `selectedTemplateKind`, `selectedTemplatePrompt`, `visualContext`, `captureMode`, `captureModeSegments` and `transcriptionModel`.

#### Speaker names

- `MeetingDetailPayload` fills `rawTranscript` through `SpeakerNameLayer.resolve` with the names the command reads through `speakerDisplayNames`.
- `data.rawTranscript` shows an applied name on the label at the start of a line.
- A name that is empty or is only an address or a phone number is left out.

### Limits

- When the database file is missing the command fails with a database unavailable error instead of an empty result.
- When no live meeting has that id the command fails with a not found error. The `fix` text points the caller at `transcriber-cli meetings list`.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Code | line 637: MeetingsGetCommand takes the id, reads the applied speaker names and emits the detail payload |
| `native/sources/transcriber-cli/cli.swift` | Code | line 312: MeetingDetailPayload maps a MeetingRecord to the response fields and resolves the transcript through the applied speaker names |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 2030: meeting returns one meeting that is not deleted |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | `meetingPayloadIncludesTemplateMetadata` checks that `MeetingDetailPayload` carries `selectedTemplatePrompt` |

Origin: fork-changed (speaker-identification)

### Related

- [List meetings](#list-meetings) - Lists the ids this command accepts
- [Search meetings](#search-meetings) - Finds a meeting by word
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - The full story of the applied names in exports and command output

---

## Search meetings

Find a meeting by a word you remember, such as the word budget.

**Example:** `transcriber-cli meetings search budget`

### How it works

- The meetings search command finds stored meetings that hold every word of a query and prints the id, title, start time and an excerpt.

#### Query and index

- In this fork the command is new.
- It is read-only and answers from the global search index, not from the meeting tables.
- `transcriber-cli meetings search <query>` takes `--limit` from 1 to 50 with a default of 10, plus the optional `--from` and `--until` bounds in ISO-8601.
- The command parses the two dates and calls `MeetingsSearchCommand.rows(context:query:limit:from:until:)`.
- That function opens `GlobalSearchIndex` with `readOnly` set, asks for the `meeting` kind only and never migrates the store, so a read-only database file works.

#### Matching and rows

- `matchExpression(for:)` turns each term into one quoted phrase and joins the phrases. A meeting matches when it holds all the terms in any position, and the words need not sit next to each other.
- Rows come with title matches first, then the newest meeting, then the lowest id.
- Each row is a `MeetingSearchRow` with `id`, `title`, `startTime` and `excerpt`.

### Limits

- A blank query and a limit outside the 1 to 50 range are input errors.
- A missing database is a database unavailable error.
- A missing index is a not found error whose fix asks the caller to open Skilled Transcriber once so it builds the index.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Code | line 655: MeetingsSearchCommand declares the query options and prints the rows |
| `native/sources/transcriber-core/global-search-index.swift` | Code | line 85: GlobalSearchIndex opens the index read-only and runs the query |
| `native/sources/transcriber-core/global-search-index.swift` | Code | line 136: matchExpression makes each term a literal phrase |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | `meetingsSearchReturnsBoundedRows` and `meetingsSearchWithoutIndexReportsFix` exercise `MeetingsSearchCommand.rows` |
| `native/tests/transcriber-tests/global-search-tests.swift` | Test | `operatorCharactersAreEscaped` checks that `matchExpression` keeps words literal |

Origin: fork-added (global-search-terms-and-cli-search)

### Related

- [List meetings](#list-meetings) - Lists recent meetings with their ids
- [Get a meeting](#get-a-meeting) - Reads the record a hit points at

---

## Update meeting notes

Put new notes on a meeting with `transcriber-cli meetings update-notes`. An agent or a script uses it when it already holds the full notes body for an existing meeting.

### How it works

- The command replaces the stored notes of one meeting with text supplied on standard input or in a file.

#### Input

- The caller passes the meeting ID as an argument and supplies the new body with `--stdin` or `--file`.
- Before the write, the command calls `ensureDatabaseAvailable` and reads the meeting by ID.
- The global `--db-path` or `--support-dir` option selects the database.
- `--stdin` reads all of standard input and decodes it as UTF8. `--file` reads the path as UTF8.
- The command trims the body only to test it.

#### Write and response

- The command merges the body over the stored notes before `updateMeetingNotes` saves it.
- `postDataDidChange` posts the data-change notification and the success envelope carries a fresh `MeetingDetailPayload`.
- The command updates `formatted_notes` and leaves the title, transcript and manual notes untouched.

#### Stored colors

- Stored notes can hold text colors as `<span data-color="...">` tags and other inline marks. The CLI prints notes without color tags.
- On a write, a line whose words did not change keeps its stored colors, wherever it stands in the new body.
- A changed line keeps the stored colors of words that stayed the same in the same order, and drops the colors of changed words instead of guessing.
- Bold, links and every other mark follow the new body.
- A deleted line takes its colors with it. A new line keeps the marks in the body.
- Code fence lines stay literal.

#### Speaker names

- The command reads the meeting's applied speaker names and the fresh payload resolves `rawTranscript` through `SpeakerNameLayer.resolve`.
- The response reports the same names as `meetings get`.

### Limits

- `validate()` accepts exactly one of the two options and rejects a call that uses both or neither with "Use exactly one of --stdin or --file."
- An unknown ID fails with `not_found` and "No meeting exists with id ...".
- A body of whitespace alone fails with "Meeting notes cannot be empty."
- The command still refuses an empty body and leaves the stored notes unchanged.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/cli.swift` | Code | line 747: MeetingsUpdateNotesCommand declares the command, its ID argument and its notes source options, merges stored colors and emits a fresh payload with the meeting's applied speaker names |
| `native/sources/native-app/notes-markup-merge.swift` | Code | NotesMarkupMerge keeps stored colors on unchanged lines and unchanged words of a changed line |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 4704: updateMeetingNotes writes `formatted_notes` for the meeting row |
| `native/sources/transcriber-core/paths.swift` | Code | line 78: postDataDidChange posts the local data-change notification after the write |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Test | Checks that `updateMeetingNotes` changes `formattedNotes` and keeps the meeting title |
| `native/tests/transcriber-tests/update-notes-command-tests.swift` | Test | Runs the built CLI on a temporary library: reads notes, changes one line, writes back and compares every mark. It covers a repeated word, a moved line, a deleted line and an empty note |

Origin: fork-changed (speaker-identification)

### Related

- [Get a meeting](#get-a-meeting) - Reads a full meeting record by ID
- [Search meetings](#search-meetings) - Searches meeting words from the command line
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - The full story of the applied names in exports and command output

---

## Manage meeting folders from the command line

Manage meeting folders from the command line: list, create, rename, move, reorder and delete folders and file meetings. The `folders` commands manage the same folder tree and meeting placements as the app and work while Skilled Transcriber runs.

**Example:** `transcriber-cli folders list`

### How it works

#### Listing and writes

- `folders list` prints every folder with its id, name, parent, depth-first order, depth, recursive meeting count and direct meeting count.
- A broken tree still lists every row. A folder missing from `folder_order` stands last by id.
- The commands answer in the present JSON envelope with `before` and `after`.
- `folders create`, `rename`, `move`, `reorder`, `file` and `delete` take `--dry-run`.
- Unknown folder, parent and meeting ids, an empty name, a sibling name compared without case or outer spaces, a cycle and a reorder target outside the siblings are refused with a code and a fix.
- A meeting list is checked and written in one transaction, so one unknown id changes none of them.
- Moving a folder to its present parent or position is a no-op with no backup and no notice.
- Every real write first makes a dated `folders-backup-<stamp>.json` beside the database, mode 0600.
- The backup holds every folder row and only the touched meeting ids and folder ids, never a meeting title.
- The write reads back before it posts `com.skilled.transcriber.foldersChanged` once, with no object or user info and immediate delivery.

#### Reorder, filing and rules

- `folders reorder` moves a folder and its descendants before or after a sibling.
- It also copies the settings file to a dated backup and changes only `folder_order`, preserving every other key's bytes.
- It reads the key back after 1.5 seconds when the app runs, retries once from the current file and tree and fails loudly with both backups on a second miss.
- `folders file` puts one or more meetings in a folder or makes them unfiled in one transaction.
- `folders delete` without `--confirm` writes nothing. It lists the meeting ids and count that become unfiled and every subfolder with its new parent.
- The list names the subfolders that will stand beside a folder with the same name, says that no meeting and no recording is deleted and names the confirming command.
- `--confirm` deletes only the folder row, makes its meetings unfiled and moves its subfolders one level up.
- Rename and delete read `filing_rules` only from the file that `--filing-rules` names.
- A rule that names the old folder produces a warning with its rule number only, never the rule text. A missing file produces no warning.

#### Open-app relay

- `DictionaryExternalChangeRelay` hears the folder notice and calls `FolderExternalChangeRelay.reload`.
- It reads folders and meetings again and takes `folder_order` from disk into memory without saving the older order over it.
- Selection, browser history, page history and visible undo drop references to a folder that is gone.
- Registered filing closures check the current tree before they write.
- The speaker commands may also write while the app is open. The remove-person undo note recommends `sqlite3 <db> '.backup <copy>'` before the real run.

### Limits

- Create, rename, move or delete a folder only through transcriber-cli folders and only when the operator asks for it. A delete also needs a yes after the list of what will move.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/folders-command.swift` | Code | line 634: FoldersCommand registers list, create, rename, move, reorder, file and delete |
| `native/sources/transcriber-cli/folders-command.swift` | Code | line 153: FoldersCLI maps commands, payloads, errors, backups, notices and retry |
| `native/sources/transcriber-core/folder-change-store.swift` | Code | line 205: applyFolderChange checks and writes in one transaction |
| `native/sources/transcriber-core/folder-change-store.swift` | Code | line 237: changeFolderOrder validates siblings and writes the order inside the same transaction |
| `native/sources/transcriber-core/folder-order-config-file.swift` | Code | line 46: FolderOrderConfigFile changes only `folder_order` |
| `native/sources/transcriber-core/folder-tree.swift` | Code | line 9: FolderTree orders broken trees and moves branches |
| `native/sources/transcriber-core/dictionary-config-file.swift` | Code | The exclusive backup creator and byte-layout helpers shared with folder backups and order |
| `native/sources/transcriber-core/json-config-file.swift` | Code | JSONConfigSnapshot, JSONConfigWrite and the shared raw reader, one-key renderer and atomic writer |
| `native/sources/native-app/folder-external-change-relay.swift` | Code | line 11: FolderExternalChangeRelay refreshes the open app without saving old order |
| `native/sources/native-app/dictionary-external-change-relay.swift` | Code | line 12: DictionaryExternalChangeRelay subscribes to the dictionary and folder notices and calls both reloads |
| `native/sources/native-app/controller+folders.swift` | Code | line 13: reconcileExternalFolderReferences drops gone folder references |
| `native/tests/transcriber-tests/folders-command-tests.swift` | Test | line 57: FoldersCommandTests covers every command, refusals, private backups, delete confirmation, order retry, rule warnings and relay reconciliation on synthetic stores, registered in the gate and meetings shard |

Origin: fork-added (cli-meeting-folders)

### Related

- [Meeting folders](features--meetings-library-folders.md#meeting-folders) - Folder controls in the app
- [Name a speaker label](features--command-line-speakers.md#name-a-speaker-label) - Speaker writes while the app runs

---

## Import files from the command line

Import files as meetings from the command line. The command shows you a preview first and writes only after you confirm.

**Example:** `transcriber-cli import <path>...`

### How it works

#### Preview

- `transcriber-cli import <path>...` runs the file import reader over files or folders and prints the preview as JSON.
- It reads markdown, text, VTT and SRT files or a folder with the same reader as the app.
- Without `--yes` it writes nothing and names the confirming command.
- The command resolves the support folder and store like the other commands.
- It reads the earlier file import identities from `meeting_imports` for the duplicate and same-name warnings.
- It then calls `FileImportReader.read` and shapes `ImportPayload`.
- Each item carries id, file names, kind, title, date and confidence, suggested date, notes, transcript, duration, people, tags, identity, warnings and readiness.
- Skipped files stand in their own list.

#### The confirmed write

- With `--yes` it stores the ready items in one transaction in the Imported folder and reads the new meetings back.
- It calls `DictationStore.importFiles`, checks that every returned meeting exists with source `file_import` and posts the data change notice when something arrived.
- It prints `written`, `imported`, `skippedMeetings`, `meetingIDs` and `verified`.

### Limits

- The limits are 50 MB and 10,000 files with an `invalid_input` refusal.
- A missing path or an empty list is refused the same way.
- No model summary runs and nothing is sent anywhere.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-cli/import-command.swift` | Code | line 205: ImportCommand declares import with --yes |
| `native/sources/transcriber-cli/import-command.swift` | Code | line 65: ImportCLI previews and writes through FileImportReader and importFiles |
| `native/sources/transcriber-cli/cli.swift` | Code | line 416: TranscriberCLI registers the import command |
| `native/sources/transcriber-core/file-import-reader.swift` | Code | line 9: FileImportReader is the shared reader behind the app and command |
| `native/tests/transcriber-tests/file-import-command-tests.swift` | Test | FileImportCommandTests covers preview, confirmed write, repeat skip, same-name warning and refusals |
| `native/tests/transcriber-tests/cli-tests.swift` | Test | TranscriberCLITests checks the spec payload lists the command set |

Origin: fork-added (file-import)

### Related

- [Import files as meetings](features--meetings-library-folders.md#import-files-as-meetings) - The reader, preview value and storage
- [Read and change app settings from the command line](features--command-line-tools.md#read-and-change-app-settings-from-the-command-line) - The same preview-first and --yes write pattern
