---
title: "Skilled Transcriber app: EXPORT AND HOOKS"
description: "Feature catalog for the EXPORT AND HOOKS category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "export a meeting"
  - "export meeting notes"
  - "export meeting transcript"
  - "export full meeting"
  - "automatic markdown export"
  - "auto-export meetings"
  - "meeting export folder"
  - "automatic meeting export"
  - "post-meeting hook"
  - "enable post-meeting hook"
  - "meeting hook script"
  - "meeting hook timeout"
  - "import from granola"
  - "granola csv import"
  - "granola zip export"
  - "import granola meetings"
  - "icloud sync"
  - "sync with icloud"
  - "sync now"
  - "private icloud text sync"
  - "sync with iphone or ipad"
  - "connect device"
  - "icloud sync qr code"
  - "set up sync"
  - "record origin badge"
  - "record source filter"
  - "from iphone"
  - "imported from granola badge"
---

# Skilled Transcriber app: EXPORT AND HOOKS

## Export a meeting

The Export menu on a meeting writes its notes, transcript or full record to a Markdown or PDF file.

"Export" sits in the Command-K panel of an open meeting, with Command-E. Its page offers the current document under a "Notes" or "Transcript" header as "Export notes as PDF" and "Export notes as Markdown" or "Export transcript as PDF" and "Export transcript as Markdown", plus "Export full meeting as PDF" and "Export full meeting as Markdown" under a "Full meeting" header. It is disabled while the transcript is being edited. The Meetings page also offers Export for the selected meeting from its page actions and its action panel.

### How It Works

#### Core behavior

`MeetingExporter.export` builds the Markdown with `buildMarkdown` and opens a save panel named after the meeting. `suggestedFilename` keeps the alphanumeric parts of the title in lowercase and adds `-notes`, `-transcript` or nothing. For a note-only meeting or a Granola import the notes item exports the notes the meeting view displays, through `notesExportOverride`.

A note-only meeting keeps its written notes in "Export full meeting as PDF" and "Export full meeting as Markdown" too. Automatic export includes those notes for a note-only meeting as well. A meeting with an AI summary keeps the existing export text, so newer My notes beside that summary are not added to the full export.

#### Speaker names

The meeting view passes the applied speaker names to the export. `buildMarkdown` runs the stored transcript through `SpeakerNameLayer.resolve`, so a label such as "Speaker 2" at the start of a line shows the applied name. A name that is empty or is only an address or a phone number is left out. The stored transcript keeps its numbered labels.

Notes that a person typed into the transcript of a meeting without a summary export with the applied names. When their copy of the transcript is older or cut, the whole transcript follows them.

#### Formats

The format is chosen on the Export page, where each content has a row for PDF and one for Markdown, and the save panel opens with that format. Markdown writes a `.md` file and keeps a divider line as written. PDF renders the Markdown through `buildAttributedString` and `writePDF` and draws a divider line outside code blocks as a thin rule across the page. A divider mark inside fenced or indented code stays as text, as it does in HTML. Both paths open the finished file, and both report "Export Failed" when the write fails.

#### File header

The header of the file holds the title, the date, the duration and the word count, and it adds the template name when the meeting has one. A Granola import shows "Created in Granola" and "Source: Imported from Granola" in place of the date and the duration. `MeetingExportBranding` appends a logo footer to the Markdown and stamps the same footer on each PDF page.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-exporter.swift` | Handler | line 88: MeetingExporter builds the Markdown, resolves each transcript block through the applied speaker names, presents the save panel and writes the file |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 2262: exportPage offers the current document and the full meeting as PDF and Markdown before the save panel opens |
| `native/sources/native-app/meeting-export-branding.swift` | Shared | line 12: MeetingExportBranding adds the logo footer to Markdown and PDF output |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-exporter-tests.swift` | Automated test | Checks the metadata header, the notes and transcript Markdown and the branded PDF pages |

### Related

- Origin: fork-changed (speaker-identification)
- [Automatic Markdown export](#automatic-markdown-export) - Writes a finished meeting to a folder without a save panel
- [Post-meeting hook](#post-meeting-hook) - Runs an executable after a meeting ends
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - The full story of the applied names in exports and command output

## Automatic Markdown export

Automatic export writes a finished meeting to a folder the user chooses, as Markdown, PDF or both.

The user meets it in Settings, in the "After a meeting" section, with the "Auto-export meetings" switch, the "Destination folder" picker, the "Content" menu and the "File format" menu. In this fork, a repeated export of the same meeting replaces its earlier export file and the export log rotates into a second file.

### How It Works

#### Core behavior

`MeetingMarkdownAutoExporter` returns from `exportIfConfigured` at once unless `autoExportMarkdownEnabled` is on. `performExport` trims `autoExportMarkdownFolderPath`, refuses an empty path and a path that is not absolute, creates the folder and builds the Markdown with `MeetingExporter.buildMarkdown`. A note-only meeting includes its written notes in the exported file for both the "Notes" and "Full Meeting" content. A meeting with an AI summary keeps its existing text.

`persistCompletedMeetingResultAndDispatchHook` reads the meeting's applied speaker names and hands them to the exporter. `performExport` passes them to `MeetingExporter.buildMarkdown`, so a "Transcript" or "Full Meeting" file shows an applied name on the label at the start of a line. A name that is empty or is only an address or a phone number is left out.

The exporter writes the formats that `resolvedAutoExportFileFormat` includes. The file name adds a date from the meeting `startTime` when the app can parse it, and continues with the title stem from `suggestedFilename`.

An audio file that a person imports is a finished meeting too. `persistImportedAudioMeeting` stores the names a voice match applies to the import and then starts the same export, so the file shows them too. Meetings that come from Granola or from `transcriber-cli transcribe --save-meeting` are left out.

#### Repeated exports

The exporter keeps `meeting-markdown-export-index.json` beside its log. An entry records the path, the content kind, the size and the modification date. A Markdown entry also has a SHA-256 of the written text and the start of the meeting, by which the notes export script proves whose file it is, and the hashes of the versions the app wrote over. When the indexed file still matches the first four, the next export of the same meeting replaces that file. When the file changed, moved or holds another content kind, the export takes the next free name.

An export without a summary never replaces one that has it, because the library may no longer hold the earlier summary. `lacksSummary` in `MeetingExporter` recognises a failure page, the raw transcript, the empty-recording line and empty notes. Such a page gets an entry of its own, `<id>.page.md` or `<id>.page.pdf`, and the next free name. A later page replaces that page. A summary replaces the earlier summary, or the page when there is no earlier summary it may replace. This holds for the "Notes" and "Full Meeting" content.

An entry with a hash stays in the index after its file is gone. When another export gets its path, the entry is marked `retired` and that file is no longer its own to replace. An entry without a hash is dropped as before.

The automatic full pass can replace the transcript and the notes after the first export. The exporter then runs again on the new text and replaces the file under the same rule. Exports run one after the other, so an older text never lands over a newer one. A later edit, a new summary and a re-transcription a person starts do not write the file again.

#### Log

Each export attempt appends a line to `meeting-markdown-export.log`. `rotateLogIfNeeded` moves the log to `meeting-markdown-export.log.1` once its size passes `maxLogBytes`.

#### Settings

"Content" comes from `MeetingExportContent` with the labels "Notes", "Transcript" and "Full Meeting". "File format" comes from `MeetingAutoExportFileFormat` with the labels "Markdown", "PDF" and "Markdown and PDF".

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-markdown-auto-exporter.swift` | Shared | line 99: MeetingMarkdownAutoExporter writes each export from the speaker names it is given, keeps the index and rotates the log |
| `native/sources/native-app/controller.swift` | Handler | line 13230: persistCompletedMeetingResultAndDispatchHook starts the export after the meeting is stored and passes its applied speaker names |
| `native/sources/native-app/meeting-exporter.swift` | Handler | line 176: buildMarkdown composes the text the exporter writes and resolves the transcript through the applied speaker names |
| `native/sources/native-app/settings-view.swift` | Handler | line 3750: autoExportFolderPicker chooses and clears the destination folder |
| `native/sources/native-app/settings-definitions.swift` | Shared | Declares the auto-export switch and the content and format menus |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-markdown-auto-exporter-tests.swift` | Automated test | Covers the destination rules, the replacement of an earlier file, pages without a summary, the hashes in the index and the log rotation |

### Related

- Origin: fork-changed (auto-export-overwrite-and-log-rotation)
- [Export a meeting](#export-a-meeting) - Writes one meeting from its Export menu
- [Post-meeting hook](#post-meeting-hook) - Runs an executable after a meeting ends
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - The full story of the applied names in exports and command output

## Post-meeting hook

The post-meeting hook runs an executable the user chooses after each completed meeting and records the run in a log.

The user meets it in Settings, in the "After a meeting" section, where "Enable post-meeting hook" turns it on, "Hook script" picks the file and "Timeout" sets the limit. In this fork, the log reports the real exit status and rotates into `meeting-hook.log.1`, the payload carries optional meeting details and a timeout signals the process group the hook leads.

### How It Works

#### Payload

`MeetingHookRunner` builds a `MeetingHookEvent` in `dispatchCompletedMeetingHook`, with `schemaVersion` 1, the event "meeting.completed", the kind "meeting", the meeting id and the completion time. It then runs the hook away from the work that saved the meeting.

#### Running the hook

`executeIfConfigured` needs `meetingHookEnabled` and an absolute `meetingHookPath` that names an existing runnable file. It starts the file directly, writes the JSON payload to standard input, discards standard output and keeps up to `maxLoggedStandardErrorBytes` of standard error. It closes standard input after the write. An empty path, a relative path, a missing file or a file that is not runnable each end the run with a log line.

#### When the hook cannot run

A hook that is on and cannot run is not only a log line. The Meetings page shows the notice "Your post-meeting script needs attention" with the reason and **Open settings**. The notice goes when the script can run or the hook is off.

#### The moved filing script

`MovedSkillPaths` follows one known move. The filing script `scripts/file_new_meeting.py` of the Skilled Transcriber skill went into the folder `sk-cli--skilled-transcriber/` of the same repository. When the file at the stored path is gone and the stored path still names the old script location, and the script is at the new place, the app runs it there and stores the new path. No other path is changed. When the repository still holds the earlier script, the app passes `--db` with its own library, so the meeting is filed in the library that holds it.

#### Timeout and log

The runner waits up to `meetingHookTimeoutSeconds`, never less than 1. On timeout it sends `SIGTERM` to the process group the hook leads or to the hook alone when it does not lead a group. It waits up to one second and then sends `SIGKILL`, to a group in every case and to a lone hook only when it still runs. The log names each step. A successful run writes "started" and then "completed" with `exit=0`. A failed run writes "failed" with the exit status or the signal. A timeout writes "timed out". A failed or timed out run adds a bounded `stderr=` excerpt. The system log gets the same lines without the path of the script, the excerpt and the text of an error, because those can name the account or a meeting. Past `maxLogBytes` the log moves to `meeting-hook.log.1`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-hook-runner.swift` | Shared | line 65: MeetingHookRunner builds the payload, runs the executable and writes the log |
| `native/sources/native-app/controller.swift` | Handler | line 13230: persistCompletedMeetingResultAndDispatchHook dispatches the hook after the meeting is stored |
| `native/sources/native-app/settings-view.swift` | Handler | line 3807: meetingHookPathPicker chooses and clears the hook executable |
| `native/sources/native-app/moved-skill-paths.swift` | Shared | MovedSkillPaths follows the one known move of the filing script |
| `native/sources/native-app/meetings-view.swift` | Handler | Shows the notice when the hook cannot run |
| `native/sources/native-app/settings-definitions.swift` | Shared | Declares the `meeting_hook` switch |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-hook-runner-tests.swift` | Automated test | Covers the payload, the timeout kill and the log rotation, and checks the recorded exit status and signal. Also covers the moved filing script, the library argument and the reason a hook cannot run |
| `native/tests/transcriber-tests/meeting-hook-integration-tests.swift` | Automated test | Checks that one hook event follows a stored meeting and carries its id and end time, and that the new path of a moved script is stored |

### Related

- Origin: fork-changed (harden-meeting-hook-runner)
- [Automatic Markdown export](#automatic-markdown-export) - Writes each finished meeting to a folder
- [Export a meeting](#export-a-meeting) - Writes one meeting from its Export menu

## Import from Granola

Granola import reads a Granola CSV or ZIP export and adds each document as a meeting with its summary, notes and transcript.

The user meets it on the "Meetings" list through "Import meetings…" in the action panel (Command-K), which also answers to "Import from Granola". The sheet "Import meetings" takes a ZIP or CSV export beside meeting files. Its three export steps fold behind "How to export from Granola".

### How It Works

The user drops the export on the sheet or picks "Choose files…", then "Preview meetings". `GranolaImport.read` accepts CSV and ZIP files, limits the input to `maximumBytes`, limits the uncompressed CSV to the same total and stops after `maximumMeetings`. For a ZIP it reads the archive directory first and rejects a damaged, encrypted or unsupported archive.

The sheet lists the first 50 parsed records, marks the ones an earlier import stored and its import button names only the number that will be stored. `importGranolaMeetings` then calls `importGranola` on a `DictationStore`, refreshes the app state and schedules an iCloud sync when at least one meeting arrived.

A CSV must carry the expected Granola header. The parser requires `document_id`, `user_email`, `document_title`, `workspace_name`, `document_created`, `summary`, `notes` and `transcript`, and a row with no summary, notes or transcript fails the file. Imported meetings land in a folder named "Granola". A document whose `syncIdentity` is already stored is skipped, and the report counts the imported and skipped records.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/import-meetings-view.swift` | Handler | line 31: ImportMeetingsView shows the drop area, the export steps and the preview |
| `native/sources/native-app/meetings-view.swift` | Handler | line 1146: screenActions opens the sheet from "Import meetings…" in the action panel |
| `native/sources/native-app/controller.swift` | Handler | line 1684: importGranolaMeetings stores the records and schedules a sync |
| `native/sources/transcriber-core/granola-import.swift` | Shared | line 39: GranolaImport parses CSV and ZIP exports and bounds their size |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | line 8686: importGranola writes the meetings, reuses the "Granola" folder and skips known documents |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/granola-import-tests.swift` | Automated test | Covers CSV parsing, ZIP entry checks, duplicate skipping and the import report |

### Related

- Origin: upstream
- [Export a meeting](#export-a-meeting) - Writes an imported meeting to a file
- [iCloud sync](#icloud-sync) - Sends imported meetings through the private iCloud database

## iCloud sync

The Settings Sync and storage section shows private-text-sync state. This local-only build has no iCloud container, so sync stays off and no text leaves the Mac through iCloud sync.

The Settings "Sync and storage" section shows private-text-sync state. This local-only build has no iCloud container, so sync stays off and no text leaves the Mac through iCloud sync.

The user meets it in Settings, in the "Sync and storage" section, where the app shows the sync state, the last sync time and the action for the current state.

### How It Works

`TranscriberICloudSyncEngine` ships without an iCloud container, so sync stays off and nothing leaves this Mac. `hasRequiredEntitlement` answers no while no container is set, and `verify_local_only_entitlements.sh` refuses a signed app that carries an iCloud entitlement. The `TextRecords` zone and the `TextRecord` and `BridgeDevice` record types only label the local sync bookkeeping.

With a container the app would sync after a local change and when the user presses "Sync now". `TranscriberCKSyncEngine` holds the code that sends local text records and applies remote ones, and it reports sync as unavailable without a container. `ICloudSyncResult` counts the uploaded and downloaded dictations and meetings, and the settings pane shows the last sync time as "Last synced:".

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/icloud-sync-engine.swift` | Shared | line 435: TranscriberICloudSyncEngine defines the sync zone, the record types and the entitlement check |
| `native/sources/native-app/ck-sync-engine.swift` | Shared | Runs the CloudKit sync engine for the private zone |
| `native/sources/native-app/controller.swift` | Handler | line 2837: performICloudSync starts a sync the user asked for |
| `native/sources/native-app/settings-view.swift` | Handler | line 832: syncSettingsPane shows the sync state and its actions |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/ck-sync-engine-tests.swift` | Automated test | Checks the sync record encoding and the account and conflict error checks |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Checks the sync zone record encoding, the upload ordering of a fetched remote record and the expired change token check |

### Related

- Origin: fork-changed (local-build-settings)
- [Sync with iPhone or iPad](#sync-with-iphone-or-ipad) - Pairs a phone or tablet with the same sync
- [Record origin badge](#record-origin-badge) - Marks a record that arrived from another device

## Sync with iPhone or iPad

The setup sheet shows a QR code and a copyable link for iPhone or iPad, but this local-only build cannot start discovery or pair a device.

The user meets it in Settings, in the "Sync and storage" section, in the row "Sync with iPhone or iPad". The same flow appears on the sync notice in the action bar of the Dictations screen.

### How It Works

`ICloudSyncFlowPolicy.action` picks the button from the bridge state, the enabled flag, the known companion device and the discovery state. The result is one of "Set up sync", "Continue setup", "Connect device", "Sync now", "Reconnect", "Reset", "Try again", "Working…" or "Checking…". "Reconnect" and "Reset" ask for confirmation in an alert before they repair or clear the local sync state.

"Set up sync" and "Continue setup" present `IPhoneBridgeQRCodeSheet` and call `beginIPhoneBridgeDeviceDiscovery`. In this local-only build that function turns sync off and returns before discovery starts, so the sheet cannot pair a device. The sheet holds the QR code built from `IPhoneBridgeLinks.iOSSyncDeepLinkURL` and lists "Same iCloud account", "Text sync only" and "Audio stays local". It also offers "Copy setup link" with the note that the copied link opens on the iPhone or iPad and shows a visible Copied confirmation on the copy button. In a build with an iCloud container, the sheet counts down a timed waiting status, covers the code with a **Try again** button once setup expires and closes automatically when a companion device appears. Escape closes the sheet. The link to upstream's iPhone app page is gone, because this fork has no iPhone companion of its own.

In a build with an iCloud container, discovery asks for a bridge device refresh every `retryInterval` until `timeout`. Expiry reports "Couldn't find your device. Open Skilled Transcriber there, then try again." in the Settings row and the full card.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/iphone-bridge-card.swift` | Handler | line 81: ICloudSyncFlowPolicy selects the sync button for the bridge state |
| `native/sources/native-app/settings-view.swift` | Handler | line 832: syncSettingsPane repeats the flow in Settings |
| `native/sources/native-app/controller.swift` | Handler | line 2841: beginIPhoneBridgeDeviceDiscovery waits for the device |
| `native/sources/native-app/iphone-bridge-links.swift` | Shared | line 7: IPhoneBridgeLinks builds the deep link the QR code carries |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/icloud-sync-callback-deadline-tests.swift` | Automated test | Checks the flow action chosen for each bridge state and the linked device copy |

### Related

- Origin: upstream
- [iCloud sync](#icloud-sync) - Moves the text records through the private iCloud database
- [Record origin badge](#record-origin-badge) - Marks a record that arrived from the phone or tablet

## Record origin badge

The record origin badge marks a dictation or meeting that came from an iPhone, an iPad or a Granola import.

The badge appears in the dictation rows and in the meeting list. A "Record source" picker narrows the lists to "All", "This Mac" or "From iPhone".

### How It Works

`SyncOriginDisplay` maps a dictation source of "ios" to "iOS" after trimming and lowercasing. It maps a Granola import to "Imported from Granola" and an iOS meeting to "iOS", and it returns no label for every other source.

`SyncOriginBadge` draws the label in a small monospaced text on a rounded background and shows the help text that `SyncOriginDisplay` returns for the source. On the rows of the Meetings activity feed and Dictations the label is an accent tag among the accessories; a row recorded on this Mac carries no device tag.

`RecordOriginPicker` is a segmented picker titled "Record source" with the help "Filter by the device where the recording was created". It appears only while `showsDeviceOriginFilter` is true, which needs a known iPhone or iPad companion or mobile origin history. Its choices set the timeline or the dictation origin filter. The meeting origin filter is chosen in the Meetings scope menu beside the search field, under Sources.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/sync-origin-display.swift` | Shared | line 8: SyncOriginDisplay maps a source to its badge label and help text |
| `native/sources/native-app/activity-list-layout.swift` | Handler | line 75: ActivityListLogic adds the label as a tag on an activity feed or Dictations row |
| `native/sources/native-app/meetings-list-layout.swift` | Handler | line 64: MeetingsListLogic adds the label as a tag on a meeting list row |
| `native/sources/native-app/app-state.swift` | Shared | line 464: showsDeviceOriginFilter decides when the picker is offered |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Automated test | Checks the iOS badge label for a dictation source and a meeting source |

### Related

- Origin: upstream
- [iCloud sync](#icloud-sync) - Moves the text records through the private iCloud database
- [Sync with iPhone or iPad](#sync-with-iphone-or-ipad) - Pairs a phone or tablet with the same sync
