---
title: "Skilled Transcriber app: Export and hooks"
description: "Feature catalog for the export and hooks category of the app skill."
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

# Skilled Transcriber app: Export and hooks

[All features](feature-catalog.md) · [Export a meeting](#export-a-meeting) · [Automatic Markdown export](#automatic-markdown-export) · [Post-meeting hook](#post-meeting-hook) · [Import from Granola](#import-from-granola) · [iCloud sync](#icloud-sync) · [Sync with iPhone or iPad](#sync-with-iphone-or-ipad) · [Record origin badge](#record-origin-badge)

---

## Export a meeting

Save a meeting as a file, to read it outside the app or send it to someone.

### How it works

- "Export" sits in the Command-K panel of an open meeting, with Command-E.
- The Meetings page also offers Export for the selected meeting from its page actions and its action panel.
- The Export page offers the current document under a "Notes" or "Transcript" header.
- Under that header sit "Export notes as PDF" and "Export notes as Markdown" or "Export transcript as PDF" and "Export transcript as Markdown".
- A "Full meeting" header holds "Export full meeting as PDF" and "Export full meeting as Markdown".
- `MeetingExporter.export` builds the Markdown with `buildMarkdown` and opens a save panel named after the meeting.
- `suggestedFilename` keeps the alphanumeric parts of the title in lowercase and adds `-notes`, `-transcript` or nothing.
- For a note-only meeting or a Granola import the notes item exports the notes the meeting view displays, through `notesExportOverride`.
- A note-only meeting keeps its written notes in "Export full meeting as PDF" and "Export full meeting as Markdown" too.
- Automatic export includes those notes for a note-only meeting as well.

#### Speaker names

- The meeting view passes the applied speaker names to the export.
- `buildMarkdown` runs the stored transcript through `SpeakerNameLayer.resolve`, so a label such as "Speaker 2" at the start of a line shows the applied name.
- A name that is empty or is only an address or a phone number is left out.
- The stored transcript keeps its numbered labels.
- Notes that a person typed into the transcript of a meeting without a summary export with the applied names.
- When their copy of the transcript is older or cut, the whole transcript follows them.

#### Formats

- The format is chosen on the Export page, where each content has a row for PDF and one for Markdown, and the save panel opens with that format.
- Markdown writes a `.md` file and keeps a divider line as written.
- PDF renders the Markdown through `buildAttributedString` and `writePDF` and draws a divider line outside code blocks as a thin rule across the page.
- A divider mark inside fenced or indented code stays as text, as it does in HTML.
- Both paths open the finished file, and both report "Export Failed" when the write fails.

#### File header

- The header of the file holds the title, the date, the duration and the word count, and it adds the template name when the meeting has one.
- A Granola import shows "Created in Granola" and "Source: Imported from Granola" in place of the date and the duration.
- `MeetingExportBranding` appends a logo footer to the Markdown and stamps the same footer on each PDF page.

### Limits

- Export is disabled while the transcript is being edited.
- A meeting with an AI summary keeps the existing export text, so newer My notes beside that summary are not added to the full export.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-exporter.swift` | Code | line 88: MeetingExporter builds the Markdown, resolves each transcript block through the applied speaker names, presents the save panel and writes the file |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 2262: exportPage offers the current document and the full meeting as PDF and Markdown before the save panel opens |
| `native/sources/native-app/meeting-export-branding.swift` | Code | line 12: MeetingExportBranding adds the logo footer to Markdown and PDF output |
| `native/tests/transcriber-tests/meeting-exporter-tests.swift` | Test | Checks the metadata header, the notes and transcript Markdown and the branded PDF pages |

Origin: fork-changed (speaker-identification)

### Related

- [Automatic Markdown export](#automatic-markdown-export) - Writes a finished meeting to a folder without a save panel
- [Post-meeting hook](#post-meeting-hook) - Runs an executable after a meeting ends
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - The full story of the applied names in exports and command output

---

## Automatic Markdown export

Set it once in Settings and every finished meeting lands in a folder you choose.

### How it works

- You meet it in Settings, in the "After a meeting" section, with the "Auto-export meetings" switch, the "Destination folder" picker, the "Content" menu and the "File format" menu.
- `MeetingMarkdownAutoExporter` returns from `exportIfConfigured` at once unless `autoExportMarkdownEnabled` is on.
- `performExport` trims `autoExportMarkdownFolderPath`, creates the folder and builds the Markdown with `MeetingExporter.buildMarkdown`.
- A note-only meeting includes its written notes in the exported file for both the "Notes" and "Full Meeting" content.
- A meeting with an AI summary keeps its existing text.
- `persistCompletedMeetingResultAndDispatchHook` reads the meeting's applied speaker names and hands them to the exporter.
- `performExport` passes them to `MeetingExporter.buildMarkdown`, so a "Transcript" or "Full Meeting" file shows an applied name on the label at the start of a line.
- A name that is empty or is only an address or a phone number is left out.
- The exporter writes the formats that `resolvedAutoExportFileFormat` includes.
- The file name adds a date from the meeting `startTime` when the app can parse it, and continues with the title stem from `suggestedFilename`.
- An audio file that a person imports is a finished meeting too.
- `persistImportedAudioMeeting` stores the names a voice match applies to the import and then starts the same export, so the file shows them too.

#### Repeated exports

- In this fork, a repeated export of the same meeting replaces its earlier export file and the export log rotates into a second file.
- The exporter keeps `meeting-markdown-export-index.json` beside its log.
- An entry records the path, the content kind, the size and the modification date.
- A Markdown entry also has a SHA-256 of the written text and the start of the meeting, by which the notes export script proves whose file it is, and the hashes of the versions the app wrote over.
- When the indexed file still matches the first four, the next export of the same meeting replaces that file.
- When the file changed, moved or holds another content kind, the export takes the next free name.
- `lacksSummary` in `MeetingExporter` recognises a failure page, the raw transcript, the empty-recording line and empty notes.
- Such a page gets an entry of its own, `<id>.page.md` or `<id>.page.pdf`, and the next free name.
- A later page replaces that page.
- A summary replaces the earlier summary, or the page when there is no earlier summary it may replace.
- This holds for the "Notes" and "Full Meeting" content.
- An entry with a hash stays in the index after its file is gone.
- When another export gets its path, the entry is marked `retired` and that file is no longer its own to replace.
- An entry without a hash is dropped as before.
- The automatic full pass can replace the transcript and the notes after the first export.
- The exporter then runs again on the new text and replaces the file under the same rule.
- Exports run one after the other, so an older text never lands over a newer one.

#### Log

- Each export attempt appends a line to `meeting-markdown-export.log`.
- `rotateLogIfNeeded` moves the log to `meeting-markdown-export.log.1` once its size passes `maxLogBytes`.

#### Settings

- "Content" comes from `MeetingExportContent` with the labels "Notes", "Transcript" and "Full Meeting".
- "File format" comes from `MeetingAutoExportFileFormat` with the labels "Markdown", "PDF" and "Markdown and PDF".

### Limits

- `performExport` refuses an empty path and a path that is not absolute.
- An export without a summary never replaces one that has it, because the library may no longer hold the earlier summary.
- Meetings that come from Granola or from `transcriber-cli transcribe --save-meeting` are left out.
- A later edit, a new summary and a re-transcription a person starts do not write the file again.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-markdown-auto-exporter.swift` | Code | line 99: MeetingMarkdownAutoExporter writes each export from the speaker names it is given, keeps the index and rotates the log |
| `native/sources/native-app/controller.swift` | Code | line 13230: persistCompletedMeetingResultAndDispatchHook starts the export after the meeting is stored and passes its applied speaker names |
| `native/sources/native-app/meeting-exporter.swift` | Code | line 176: buildMarkdown composes the text the exporter writes and resolves the transcript through the applied speaker names |
| `native/sources/native-app/settings-view.swift` | Code | line 3750: autoExportFolderPicker chooses and clears the destination folder |
| `native/sources/native-app/settings-definitions.swift` | Code | Declares the auto-export switch and the content and format menus |
| `native/tests/transcriber-tests/meeting-markdown-auto-exporter-tests.swift` | Test | Covers the destination rules, the replacement of an earlier file, pages without a summary, the hashes in the index and the log rotation |

Origin: fork-changed (auto-export-overwrite-and-log-rotation)

### Related

- [Export a meeting](#export-a-meeting) - Writes one meeting from its Export menu
- [Post-meeting hook](#post-meeting-hook) - Runs an executable after a meeting ends
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - The full story of the applied names in exports and command output

---

## Post-meeting hook

Run a script of your own each time a meeting finishes.

### How it works

- You meet it in Settings, in the "After a meeting" section, where "Enable post-meeting hook" turns it on, "Hook script" picks the file and "Timeout" sets the limit.
- In this fork, the log reports the real exit status and rotates into `meeting-hook.log.1`.
- The payload carries optional meeting details.
- A timeout signals the process group the hook leads.
- `MeetingHookRunner` builds a `MeetingHookEvent` in `dispatchCompletedMeetingHook`, with `schemaVersion` 1, the event "meeting.completed", the kind "meeting", the meeting id and the completion time.
- It then runs the hook away from the work that saved the meeting.
- `executeIfConfigured` needs `meetingHookEnabled` and an absolute `meetingHookPath` that names an existing runnable file.
- It starts the file directly, writes the JSON payload to standard input, discards standard output and keeps up to `maxLoggedStandardErrorBytes` of standard error.
- It closes standard input after the write.

#### When the hook cannot run

- A hook that is on and cannot run is not only a log line.
- The Meetings page shows the notice "Your post-meeting script needs attention" with the reason and **Open settings**.
- The notice goes when the script can run or the hook is off.

#### The moved filing script

- `MovedSkillPaths` follows one known move.
- The filing script `scripts/file_new_meeting.py` of the Skilled Transcriber skill went into the folder `sk-cli--skilled-transcriber/` of the same repository.
- When the file at the stored path is gone and the stored path still names the old script location, and the script is at the new place, the app runs it there and stores the new path.
- No other path is changed.
- When the repository still holds the earlier script, the app passes `--db` with its own library, so the meeting is filed in the library that holds it.

#### Timeout and log

- The runner waits up to `meetingHookTimeoutSeconds`, never less than 1.
- On timeout it sends `SIGTERM` to the process group the hook leads or to the hook alone when it does not lead a group.
- It waits up to one second and then sends `SIGKILL`, to a group in every case and to a lone hook only when it still runs.
- The log names each step.
- A successful run writes "started" and then "completed" with `exit=0`.
- A failed run writes "failed" with the exit status or the signal.
- A timeout writes "timed out".
- A failed or timed out run adds a bounded `stderr=` excerpt.
- The system log gets the same lines without the path of the script, the excerpt and the text of an error, because those can name the account or a meeting.
- Past `maxLogBytes` the log moves to `meeting-hook.log.1`.

### Limits

- An empty path, a relative path, a missing file or a file that is not runnable each end the run with a log line.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-hook-runner.swift` | Code | line 65: MeetingHookRunner builds the payload, runs the executable and writes the log |
| `native/sources/native-app/controller.swift` | Code | line 13230: persistCompletedMeetingResultAndDispatchHook dispatches the hook after the meeting is stored |
| `native/sources/native-app/settings-view.swift` | Code | line 3807: meetingHookPathPicker chooses and clears the hook executable |
| `native/sources/native-app/moved-skill-paths.swift` | Code | MovedSkillPaths follows the one known move of the filing script |
| `native/sources/native-app/meetings-view.swift` | Code | Shows the notice when the hook cannot run |
| `native/sources/native-app/settings-definitions.swift` | Code | Declares the `meeting_hook` switch |
| `native/tests/transcriber-tests/meeting-hook-runner-tests.swift` | Test | Covers the payload, the timeout kill and the log rotation, and checks the recorded exit status and signal. Also covers the moved filing script, the library argument and the reason a hook cannot run |
| `native/tests/transcriber-tests/meeting-hook-integration-tests.swift` | Test | Checks that one hook event follows a stored meeting and carries its id and end time, and that the new path of a moved script is stored |

Origin: fork-changed (harden-meeting-hook-runner)

### Related

- [Automatic Markdown export](#automatic-markdown-export) - Writes each finished meeting to a folder
- [Export a meeting](#export-a-meeting) - Writes one meeting from its Export menu

---

## Import from Granola

Bring meetings out of Granola into this app from an export file, each document as a meeting with its summary, notes and transcript.

### How it works

- You meet it on the "Meetings" list through "Import meetings…" in the action panel (Command-K), which also answers to "Import from Granola".
- The sheet "Import meetings" takes a ZIP or CSV export beside meeting files.
- Its three export steps fold behind "How to export from Granola".
- The user drops the export on the sheet or picks "Choose files…", then "Preview meetings".
- `GranolaImport.read` accepts CSV and ZIP files, limits the input to `maximumBytes`, limits the uncompressed CSV to the same total and stops after `maximumMeetings`.
- The sheet lists the first 50 parsed records, marks the ones an earlier import stored and its import button names only the number that will be stored.
- `importGranolaMeetings` then calls `importGranola` on a `DictationStore`, refreshes the app state and schedules an iCloud sync when at least one meeting arrived.
- A CSV must carry the expected Granola header.
- The parser requires `document_id`, `user_email`, `document_title`, `workspace_name`, `document_created`, `summary`, `notes` and `transcript`.
- Imported meetings land in a folder named "Granola".
- A document whose `syncIdentity` is already stored is skipped, and the report counts the imported and skipped records.

### Limits

- For a ZIP `GranolaImport.read` reads the archive directory first and rejects a damaged, encrypted or unsupported archive.
- A row with no summary, notes or transcript fails the file.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/import-meetings-view.swift` | Code | line 31: ImportMeetingsView shows the drop area, the export steps and the preview |
| `native/sources/native-app/meetings-view.swift` | Code | line 1146: screenActions opens the sheet from "Import meetings…" in the action panel |
| `native/sources/native-app/controller.swift` | Code | line 1684: importGranolaMeetings stores the records and schedules a sync |
| `native/sources/transcriber-core/granola-import.swift` | Code | line 39: GranolaImport parses CSV and ZIP exports and bounds their size |
| `native/sources/transcriber-core/dictation-store.swift` | Code | line 8686: importGranola writes the meetings, reuses the "Granola" folder and skips known documents |
| `native/tests/transcriber-tests/granola-import-tests.swift` | Test | Covers CSV parsing, ZIP entry checks, duplicate skipping and the import report |

Origin: upstream

### Related

- [Export a meeting](#export-a-meeting) - Writes an imported meeting to a file
- [iCloud sync](#icloud-sync) - Sends imported meetings through the private iCloud database

---

## iCloud sync

Check the sync state and the last sync time in Settings.

### How it works

- You meet it in Settings, in the "Sync and storage" section, where the app shows the private text sync state, the last sync time and the action for the current state.
- `TranscriberICloudSyncEngine` ships without an iCloud container.
- `hasRequiredEntitlement` answers no while no container is set.
- The `TextRecords` zone and the `TextRecord` and `BridgeDevice` record types only label the local sync bookkeeping.
- With a container the app would sync after a local change and when the user presses "Sync now".
- `TranscriberCKSyncEngine` holds the code that sends local text records and applies remote ones, and it reports sync as unavailable without a container.
- `ICloudSyncResult` counts the uploaded and downloaded dictations and meetings.
- The settings pane shows the last sync time as "Last synced:".

### Limits

- This local-only build has no iCloud container, so sync stays off and no text leaves the Mac through iCloud sync.
- `verify_local_only_entitlements.sh` refuses a signed app that carries an iCloud entitlement.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/icloud-sync-engine.swift` | Code | line 435: TranscriberICloudSyncEngine defines the sync zone, the record types and the entitlement check |
| `native/sources/native-app/ck-sync-engine.swift` | Code | Runs the CloudKit sync engine for the private zone |
| `native/sources/native-app/controller.swift` | Code | line 2837: performICloudSync starts a sync the user asked for |
| `native/sources/native-app/settings-view.swift` | Code | line 832: syncSettingsPane shows the sync state and its actions |
| `native/tests/transcriber-tests/ck-sync-engine-tests.swift` | Test | Checks the sync record encoding and the account and conflict error checks |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Test | Checks the sync zone record encoding, the upload ordering of a fetched remote record and the expired change token check |

Origin: fork-changed (local-build-settings)

### Related

- [Sync with iPhone or iPad](#sync-with-iphone-or-ipad) - Pairs a phone or tablet with the same sync
- [Record origin badge](#record-origin-badge) - Marks a record that arrived from another device

---

## Sync with iPhone or iPad

Open the setup sheet for linking an iPhone or iPad to this Mac.

### How it works

- You meet it in Settings, in the "Sync and storage" section, in the row "Sync with iPhone or iPad".
- The same flow appears on the sync notice in the action bar of the Dictations screen.
- `ICloudSyncFlowPolicy.action` picks the button from the bridge state, the enabled flag, the known companion device and the discovery state.
- The result is one of "Set up sync", "Continue setup", "Connect device", "Sync now", "Reconnect", "Reset", "Try again", "Working…" or "Checking…".
- "Reconnect" and "Reset" ask for confirmation in an alert before they repair or clear the local sync state.
- "Set up sync" and "Continue setup" present `IPhoneBridgeQRCodeSheet` and call `beginIPhoneBridgeDeviceDiscovery`.
- The sheet holds the QR code built from `IPhoneBridgeLinks.iOSSyncDeepLinkURL` and lists "Same iCloud account", "Text sync only" and "Audio stays local".
- It also offers "Copy setup link" with the note that the copied link opens on the iPhone or iPad and shows a visible Copied confirmation on the copy button.
- Escape closes the sheet.
- In a build with an iCloud container, the sheet counts down a timed waiting status, covers the code with a **Try again** button once setup expires and closes automatically when a companion device appears.
- In a build with an iCloud container, discovery asks for a bridge device refresh every `retryInterval` until `timeout`.
- Expiry reports "Couldn't find your device. Open Skilled Transcriber there, then try again." in the Settings row and the full card.

### Limits

- In this local-only build `beginIPhoneBridgeDeviceDiscovery` turns sync off and returns before discovery starts, so the sheet cannot pair a device.
- The link to upstream's iPhone app page is gone, because this fork has no iPhone companion of its own.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/iphone-bridge-card.swift` | Code | line 81: ICloudSyncFlowPolicy selects the sync button for the bridge state |
| `native/sources/native-app/settings-view.swift` | Code | line 832: syncSettingsPane repeats the flow in Settings |
| `native/sources/native-app/controller.swift` | Code | line 2841: beginIPhoneBridgeDeviceDiscovery waits for the device |
| `native/sources/native-app/iphone-bridge-links.swift` | Code | line 7: IPhoneBridgeLinks builds the deep link the QR code carries |
| `native/tests/transcriber-tests/icloud-sync-callback-deadline-tests.swift` | Test | Checks the flow action chosen for each bridge state and the linked device copy |

Origin: upstream

### Related

- [iCloud sync](#icloud-sync) - Moves the text records through the private iCloud database
- [Record origin badge](#record-origin-badge) - Marks a record that arrived from the phone or tablet

---

## Record origin badge

See at a glance where each dictation and meeting came from.

### How it works

- The badge appears in the dictation rows and in the meeting list.
- A "Record source" picker narrows the lists to "All", "This Mac" or "From iPhone".
- `SyncOriginDisplay` maps a dictation source of "ios" to "iOS" after trimming and lowercasing.
- It maps a Granola import to "Imported from Granola" and an iOS meeting to "iOS".
- `SyncOriginBadge` draws the label in a small monospaced text on a rounded background and shows the help text that `SyncOriginDisplay` returns for the source.
- On the rows of the Meetings activity feed and Dictations the label is an accent tag among the accessories.
- `RecordOriginPicker` is a segmented picker titled "Record source" with the help "Filter by the device where the recording was created".
- It appears only while `showsDeviceOriginFilter` is true, which needs a known iPhone or iPad companion or mobile origin history.
- Its choices set the timeline or the dictation origin filter.
- The meeting origin filter is chosen in the Meetings scope menu beside the search field, under Sources.

### Limits

- `SyncOriginDisplay` returns no label for every other source.
- A row recorded on this Mac carries no device tag.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/sync-origin-display.swift` | Code | line 8: SyncOriginDisplay maps a source to its badge label and help text |
| `native/sources/native-app/activity-list-layout.swift` | Code | line 75: ActivityListLogic adds the label as a tag on an activity feed or Dictations row |
| `native/sources/native-app/meetings-list-layout.swift` | Code | line 64: MeetingsListLogic adds the label as a tag on a meeting list row |
| `native/sources/native-app/app-state.swift` | Code | line 464: showsDeviceOriginFilter decides when the picker is offered |
| `native/tests/transcriber-tests/dictation-store-tests.swift` | Test | Checks the iOS badge label for a dictation source and a meeting source |

Origin: upstream

### Related

- [iCloud sync](#icloud-sync) - Moves the text records through the private iCloud database
- [Sync with iPhone or iPad](#sync-with-iphone-or-ipad) - Pairs a phone or tablet with the same sync
