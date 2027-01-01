---
title: "sk-cli-skilled-transcriber: Filing and improvement"
description: "Feature catalog for filing and improvement."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "filing rules"
  - "file my new meetings"
  - "which folder does this meeting go in"
  - "strategy person rule"
  - "guarded folder move"
  - "move meetings to a folder"
  - "move_meetings.py"
  - "transcriber-cli folders"
  - "create a folder from the command line"
  - "delete a folder from the command line"
  - "post-meeting hook"
  - "file new meetings automatically"
  - "file_new_meeting.py"
  - "notes export tree"
  - "export notes into folders"
  - "export_notes.py"
  - "cli capability reference"
  - "what can transcriber-cli do"
  - "Skilled Transcriber transcription models"
  - "improve a meeting"
  - "label speakers"
  - "review the summary"
  - "vocabulary review"
  - "mishearing scan"
  - "custom words not working"
  - "folder structure review"
  - "reorganize Skilled Transcriber folders"
---

# sk-cli-skilled-transcriber: Filing and improvement

[All features](feature-catalog.md) · [Filing rules](#filing-rules) · [Guarded folder move](#guarded-folder-move) · [CLI meeting folders](#cli-meeting-folders) · [Post-meeting filing hook](#post-meeting-filing-hook) · [Notes export tree](#notes-export-tree) · [CLI capability reference](#cli-capability-reference) · [Repair a transcript](#repair-a-transcript) · [Improving one meeting](#improving-one-meeting) · [Vocabulary review](#vocabulary-review) · [Folder structure review](#folder-structure-review)

---

## Filing rules

Use this to decide which folder a meeting goes to. The operator states the rules, and the session applies them one by one. When the rules give no clear answer, the session asks a question instead of moving the meeting.

### How it works

- The rules came from the operator and change when the operator states a new one.
- The session records a new rule in `references/filing.md` before it applies it.

#### Rule order

- `references/filing.md` lists the rules in the order they apply. The first rule that matches decides the folder.
- The rules themselves sit in `filing_rules` in the git-ignored `local-settings.json`, and the tracked `local-settings.example.json` shows rules 1 to 10 with invented folders.
- In the example, Partnerships comes first, so a partnership meeting stays there even when the strategy person attended.
- The strategy person rule follows: a meeting the strategy person took part in goes to Roadmap Planning.
- The Daily rules split stand-ups into their subfolders.
- Rule 11 (Random) is never written down in `filing_rules`, so the hook never applies it and what nothing else claims stays unfiled for the hook.
- In a manual "file my new meetings" pass the session still decides from the rule table in `references/filing.md` §2, which lists rule 11 as Random.

#### Reading the live tree

- The operator renames and restructures folders through `transcriber-cli folders` or in the app, so the session reads the live tree from `status.sh` before filing.
- It picks the meetings with `collect_meetings.py --unfiled`, `--person` or `--folder`.
- It shows the plan when it moves more than a few meetings.

### Limits

- A meeting that matches two rules, a person named only in the title and a rule whose folder no longer exists each stop the session with a question.
- Create, rename, move or delete a folder only through transcriber-cli folders and only when the operator asks for it. A delete also needs a yes after the list of what will move.

### Source

| File | Type | Role |
|---|---|---|
| `references/filing.md` | Document | The ordered rules, the settings keys and the filing procedure |
| `local-settings.example.json` | Config | The rules with invented folders and titles. The real ones stay in the git-ignored `local-settings.json` |
| `sk-cli--skilled-transcriber/scripts/collect_meetings.py` | Code | Picks meetings by person, folder or no folder |
| `manual-testing-playbook/filing/strategy-person-rule.md` | Playbook | Applies the strategy person rule and its Partnerships exception on a copy |

### Related

- [Guarded folder move](#guarded-folder-move) - the write path the rules end in

---

## Guarded folder move

Use this legacy script to move meetings between folders while Skilled Transcriber is closed. It leaves a backup that undoes the move. New work uses `transcriber-cli folders file` instead, which may run while the app is open with its own backup and read-back.

### How it works

- `python3 -I sk-cli--skilled-transcriber/scripts/move_meetings.py --to "Folder" IDS` takes a folder name or a `Parent / Child` path and one or more meeting ids.
- It prints the old and new folder per meeting, backs up the database beside it as `transcriber-backup-<stamp>-before-move.db` and moves the meetings in one transaction.
- It then reads every id back and prints `Updated N of N` with the backup path.
- When the read-back finds an id outside the target folder, the script exits 1, prints the backup path and says to restore it, removing `transcriber.db-wal` and `transcriber.db-shm` beside it.
- The restore steps of `references/filing.md` §3 are:
  1. Quit Skilled Transcriber.
  2. Copy the backup over `transcriber.db`.
- `--db PATH` points the script at a copy, which is how a move is rehearsed without touching the library.

### Limits

- The script makes the move only with the app closed. It refuses when Skilled Transcriber is running and the target is the live library.
- It refuses when the schema lacks a column it writes, when the folder name is unknown or ambiguous and when an id is unknown or deleted.
- Each refusal exits 1 and writes nothing.
- `--dry-run` prints the plan, writes nothing and stops.

### Source

| File | Type | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/move_meetings.py` | Code | Guards, backup, transaction and per-id read-back |
| `references/filing.md` | Document | The move procedure and the rollback |
| `references/data-model.md` | Document | The columns a move writes |
| `manual-testing-playbook/filing/move-while-running.md` | Playbook | Checks the refusal under a running app and a move on a copy |
| `manual-testing-playbook/filing/strategy-person-rule.md` | Playbook | Rehearses a rule-driven move with a dry run |

### Related

- [Filing rules](#filing-rules) - the rules that decide where a meeting goes

---

## CLI meeting folders

Use this to manage the folder tree and where meetings sit, from the command line, while Skilled Transcriber runs. Every write takes `--dry-run` and answers with `before` and `after`.

**Example:** `transcriber-cli folders list`

### How it works

- `list` prints ids, parents, order, depth and meeting counts, including every row of a broken tree.
- `create`, `rename`, `move`, `reorder`, `file` and `delete` check unknown ids, empty and duplicate names, cycles and sibling targets in one transaction. A meeting list is all or nothing.
- Every real write keeps a dated mode 0600 JSON backup with folder rows and touched meeting placements, never meeting titles.
- It reads back and posts one content-free notice.
- `reorder` also copies `config.json`, changes only `folder_order` and retries one overwritten write before failing loudly with both backups.
- The open app reads folders, meetings and the new order from disk without saving its older order.
- Navigation and visible undo drop gone folders.
- Speaker writes may also run while the app is open and keep their backup advice.

### Limits

- `delete` without `--confirm` writes nothing and lists meeting ids and count and subfolder parents. It says that no meeting and no recording is deleted and names the confirming command. `--confirm` deletes only the folder.
- Rename and delete warn with filing rule numbers only, never rule text.
- Create, rename, move or delete a folder only through transcriber-cli folders and only when the operator asks for it. A delete also needs a yes after the list of what will move.

### Source

| File | Type | Role |
|---|---|---|
| `references/cli-capabilities.md` | Document | The command contract and verdicts in section 7 |
| `references/filing.md` | Document | The filing and structure review procedures |
| `app/native/sources/transcriber-cli/folders-command.swift` | Code | The commands and payloads |
| `app/native/sources/transcriber-core/folder-change-store.swift` | Code | Checked transactions and private backups |
| `app/native/sources/native-app/folder-external-change-relay.swift` | Code | The open-app refresh |
| `app/native/tests/transcriber-tests/folders-command-tests.swift` | Test | Every command, refusals, backups, retry, warnings and relay on synthetic stores |
| `manual-testing-playbook/filing/cli-folders.md` | Playbook | FIL-005, runs every folders command on an invented library with dry runs, refusals, private backups and the two-step delete |

### Related

- [Filing rules](#filing-rules) - The rules that decide where a meeting goes
- [Guarded folder move](#guarded-folder-move) - The legacy closed-app move script

---

## Post-meeting filing hook

This files each finished meeting into its folder on its own, by the standing rules. New meetings used to wait in no folder until the operator asked to file them. When the rules cannot decide, the meeting stays unfiled for a reading.

### How it works

#### Core behavior

- Skilled Transcriber starts `sk-cli--skilled-transcriber/scripts/file_new_meeting.py` after a recorded or imported meeting and writes `{"schemaVersion":1,"event":"meeting.completed","kind":"meeting","id":N,...}` to its stdin.
- The script reads the meeting's title and participants and applies the rules of `filing_rules` in the git-ignored `local-settings.json` in order, as `references/filing.md` §2 describes: Partnerships by title, the strategy person by participant list, then the title patterns of rules 3 to 10.
- Title rules match by their match keys. Company-wide sessions match by title.
- With no settings it files nothing.
- It sets the folder only when the meeting has none.
- Then it starts two detached helpers.
- `sk-cli--skilled-transcriber/scripts/export_notes.py --wait-for N` currently sweeps after the first new export into the meeting's folder under `meeting-notes/` ([Notes export tree](#notes-export-tree)).
- `sk-cli--skilled-transcriber/scripts/render_summary.py --wait-for N` currently waits for completed status, structured notes and stable transcript and notes hashes before writing the canonical summary format ([Summary renderer](features--notes-operations-and-safety.md#summary-renderer)).
- The first export and quiet hashes can precede the automatic full pass, so neither proves final settlement.

#### Undo and dry run

- Every decision is a line in `meeting-hook-filing.jsonl` beside the database.
- A filed meeting had no folder before, so moving it with `transcriber-cli folders file ID --unfiled`, `move_meetings.py` or in the app undoes it.
- `--dry-run` decides and journals but writes nothing to the database.
- The journal line and one timestamp line in each hook log (meeting-hook-export.log, meeting-hook-summary-format.log) are still written beside the database.
- The export move and the summary formatter still start, with --dry-run passed on.
- `--db PATH` points the script at a copy, and the export move it starts then works in a `meeting-notes/` folder beside that copy.
- The export move starts only after the filing returned, so a filing that failed leaves the export folder alone.

### Limits

- A meeting already in a folder is left alone.
- When evaluation reaches the strategy-person rule and no earlier rule has filed the meeting, a title naming that person without participation returns `ask-operator` and stays unfiled for a reading. An earlier matching rule still wins.
- Rule 11 is never applied. A one-off topic waits for "file my new meetings". Anything rule 11 would catch also stays unfiled.
- The script finds folders by their own name. A missing folder exits 1 with the reason, which Skilled Transcriber logs to `meeting-hook.log`.
- An event it does not understand exits 2.
- Skilled Transcriber writes a folder only through a one-column update, so the hook's write survives the app running.

### Source

| File | Type | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/file_new_meeting.py` | Code | Event check, rules read from local settings, guarded write and journal |
| `local-settings.example.json` | Config | The settings shape with invented folders and titles |
| `sk-cli--skilled-transcriber/scripts/render_summary.py` | Code | Waits for the meeting to settle and formats the summary |
| `references/filing.md` | Document | The rules and the hook's section 5 |
| `sk-cli--skilled-transcriber/scripts/status.sh` | Code | Fails when the hook points at any other file |
| `manual-testing-playbook/filing/filing-hook.md` | Playbook | Runs the hook on a copy: a filed meeting, a rerun and a bad event |
| `tests/test_file_new_meeting.py` | Test | Every rule kind from the example settings, the ask case, the no-settings fallback and a filing run on a copy |

### Related

- [Filing rules](#filing-rules) - the rules that decide where a meeting goes
- [Guarded folder move](#guarded-folder-move) - the move that undoes a hook decision

---

## Notes export tree

This keeps the notes exports beside the meetings they belong to, in Skilled Transcriber's own export format. The app itself auto-exports every new meeting's notes flat into one folder and never re-exports after notes change. The tree under `meeting-notes/` mirrors the app's folders, so a session can refresh the files after a summary review.

**Example:** `sk-cli--skilled-transcriber/scripts/export_notes.py --all`

### How it works

#### Core behavior

- `sk-cli--skilled-transcriber/scripts/export_notes.py` reads the library read-only.
- For every live meeting whose notes have a section, it builds Skilled Transcriber's export: the title, the date, duration, word count and template, the notes and the footer kept in `assets/export-footer.txt`.
- The notes must hold a `## ` section for the meeting to be exported, so a meeting without that heading is skipped.
- The path is the meeting's folder path under `meeting-notes/`, with unfiled meetings at the top level, and the file name is Skilled Transcriber's `YYYY-MM-DD-<title slug>-notes.md`.
- A second meeting with the same file name on the same day gets `-2` before `-notes`. It keeps that number when the first one is deleted or moved.
- `--all` writes every notes export that differs and removes the same meeting's older recorded notes exports elsewhere in the tree.
- `--sweep` only moves existing files.
- A newer notes export replaces the same meeting's older one and the run prints a `replaced` line.
- A transcript or a full meeting export moves under its own name, with a number behind it when the name is taken.
- An export that was edited by hand or that no hash proves stays where it is. The run prints a `kept` line for it.
- `--wait-for ID` waits up to five minutes for a new export of one meeting, then sweeps. The post-meeting hook starts it in the background after filing.

#### Rebuild and off switch

- The files of live meetings are copies of notes held in Skilled Transcriber, so `--all` rebuilds them at any time.
- It cannot rebuild the export of a deleted meeting.
- Turning the export move off means removing the `start_export_move` call from the hook and recording the change.

### Limits

#### When a file may change

- A file is replaced, moved or removed only when its bytes are, at that moment, exactly the ones the script or the app last wrote for the same meeting. A stored SHA-256 with the meeting's id and start proves it.
- One function, `change()`, does every write, move and delete in the export folder and asks for that proof right before it acts.
- A test fails when another place in the export script, the hook or the batch helper starts to write files.
- The hashes are in the app's index and in `.notes-export-record.jsonl` in the export folder. An index entry or a record line without a hash and a start proves nothing.
- A file no hash knows becomes known only when it holds exactly what the script would write for one meeting now. It does not become known when a deleted meeting or another one with the title can have shown that date and time.
- Bytes that two meetings share prove neither.
- The scan also reads a meeting folder that is a link.

#### Versions and records

- Each write makes the bytes before it an earlier version. The record is saved before a file is replaced or deleted, so a version put back stays, also after a killed run.
- When that save fails, nothing is replaced.
- A new entry in the app's index does the same for a version the app wrote over its own file. It names the versions it wrote over by their hashes.

#### Names and files that stay

- In every other case the file stays, the run prints one `kept` line for it and the meeting takes the next free number.
- A name is free when no entry of the folder has it, compared without case and accents.
- A file that was written for a deleted or another meeting gets a `left` line and the run exits 1. A lost record loses no file.
- A page the app writes when a summary failed, or its raw transcript, never replaces anything.
- The app keeps it under an index entry of its own, beside the last good export. The next good summary replaces both with `--all`.
- A file whose name is not one an export gets, a capital or an accent is enough, is the operator's own and is never moved, replaced or removed.
- A free name is claimed in one step that fails when a file appeared there, also on a disk without that rename.
- Each export is written whole and recorded before it gets its name, so a run that is cut off loses nothing.
- Two runs hold the folder one after the other. When a write fails, the older copies stay.
- `--dry-run` reports and writes nothing.
- With `--db` on a copy of the library the script stops with exit 2 when its export folder is, holds or lies in the live one.
- A folder named `.` or `..` exports as `Untitled`, so no folder name writes outside the export folder.
- The script reads one named setting from `config.json`, the export folder. It never prints the file.

### Source

| File | Type | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/export_notes.py` | Code | Format, paths, write, sweep and wait |
| `sk-cli--skilled-transcriber/scripts/file_new_meeting.py` | Code | Starts the export move after filing |
| `assets/export-footer.txt` | Code | Skilled Transcriber's export footer, byte for byte |
| `references/filing.md` | Document | Section 5, the notes export tree |
| `tests/test_export_notes.py` | Test | Runs the script on invented libraries: deleted meetings, restored folders, an id given out again, an upgrade without a record, names that differ in case or accents, an earlier version put back after an app export, a killed run or in a linked folder, a copy of the library, a list of every call that writes a file, two runs at once, time zones, foreign files, files edited by hand, typed notes and other export kinds, a failed summary after a resume or beside an unfiled export, a summary that reads like the typed notes, repeated edits, changed titles, renamed folders, dry runs and the header format |
| `manual-testing-playbook/filing/notes-export.md` | Playbook | Rebuilds the tree into a scratch folder and checks one file against Skilled Transcriber's own export |

### Related

- [Post-meeting filing hook](#post-meeting-filing-hook) - the hook that starts the export move
- [Filing rules](#filing-rules) - the rules that decide a meeting's folder, and so its export's folder

---

## CLI capability reference

Use this to see what the installed transcriber-cli can do and what this setup allows. Every command, transcription model and dictionary format gets a verdict.

**Example:** `transcriber-cli spec`

### How it works

- `references/cli-capabilities.md` lists the commands the installed `transcriber-cli spec` prints, the JSON envelope and error fields, the 27 models `transcribe --help` names and both dictionary formats.
- Each command is allowed, ask first or off by decision.
- The `ui` commands check the running app itself. With UI inspection switched on by the operator, `ui tree`, `ui focus`, `ui windows` and a `ui snapshot` to `$TMPDIR` are allowed.
- The installed `spec` outranks the file.

### Limits

- `--save-meeting`, `--title`, `--summarize` and `model-terms --accept` wait for the operator.
- `ui key`, `ui click` and `ui navigate` ask first.
- No screen capture command remains.

### Source

| File | Type | Role |
|---|---|---|
| `references/cli-capabilities.md` | Document | The CLI contract and verdicts |
| `references/system-map.md` | Document | Everyday commands and the pointer |
| `manual-testing-playbook/improvement/best-model.md` | Playbook | IMP-001, answers which transcription model is best from the installed CLI and a measured clip |
| `manual-testing-playbook/improvement/check-running-window.md` | Playbook | IMP-005, checks the running app's window and focus through the ui commands and changes nothing |

---

## Repair a transcript

Use this to clean microphone bleed out of a stored meeting transcript. The recording and the summary stay untouched.

**Example:** `transcriber-cli meetings repair-transcript ID --dry-run`

### How it works

- The skill procedure lives in `references/improving-meetings.md` under Repair Microphone Bleed.
- The repair runs after a dry run and a sidecar backup.
- The `--dry-run` path is allowed.
- `--apply` waits for the operator's yes and writes one compare-and-swap change.

### Limits

- `--apply` refuses a drop above 60 percent without `--force`.
- It refuses a missing recording in recording mode and a stale transcript.

### Source

| File | Type | Role |
|---|---|---|
| `references/improving-meetings.md` | Document | The Repair Microphone Bleed procedure |
| `manual-testing-playbook/improvement/repair-transcript.md` | Playbook | IMP-006, dry run first, then filter or recording mode with the sidecar backup, the refusal guards and the operator's yes |

---

## Improving one meeting

This holds the workflows for improving one recorded meeting. Every change goes through a guarded write path.

### How it works

- `references/improving-meetings.md` holds five workflows.
- Section 3 has Check a meeting. Section 4 has Corrected Reading Copy, Compare Models On A Clip, Repair Microphone Bleed and Re-transcribe In The App. Section 5 has Name Lines In The Summary and Name Speakers In Past Meetings. Section 6 has Summary Review.
- The check reads notes state, speaker labels, doubled lines, vocabulary misses and summary hedges.
- A reading copy transcribes the saved recording with the exported dictionary into `$TMPDIR`.
- A model comparison runs candidates on a clip.
- Microphone bleed repair dry-runs `transcriber-cli meetings repair-transcript`, then applies filter or recording mode on the operator's yes after a sidecar backup and the compare-and-swap guard.
- Recording mode needs a saved two-channel recording and handles a resumed meeting one session at a time.
- CLI repair leaves the summary and recording untouched.
- App re-transcription replaces the transcript and regenerates the summary while keeping written notes.
- Speaker names go into the summary only where the transcript ties a line to a person.
- The summary review saves the original, writes through `update-notes` and reads it back.

### Limits

- Never edit `raw_transcript` directly. Only approved app re-transcription or guarded `transcriber-cli meetings repair-transcript` may replace it.

### Source

| File | Type | Role |
|---|---|---|
| `references/improving-meetings.md` | Document | The five workflows |
| `sk-cli--skilled-transcriber/scripts/vocabulary.py` | Code | Exports the dictionary the reading copy uses |
| `manual-testing-playbook/improvement/label-speakers.md` | Playbook | IMP-002, names the speakers of one meeting on evidence and writes the summary through update-notes after a backup |
| `manual-testing-playbook/improvement/repair-transcript.md` | Playbook | IMP-006, repairs microphone bleed with a dry run first and the operator's yes |

---

## Vocabulary review

Use this to review the custom words. It shows where misheard names still appear in meetings, turns new ones into proposed words and states the app's real reach.

**Example:** `sk-cli--skilled-transcriber/scripts/vocabulary.py scan`

### How it works

- The scan opens the library read-only and counts the misheard form of each custom word that carries a replacement, plus any `--term` candidate, per meeting in transcripts and summaries.
- `export` writes the key-free dictionary.
- `references/templates-and-vocabulary.md` §5 sorts the hits: covered entries still in meetings from transcripts written before the entry was added, new mishearings to propose and spellings that may be real people to ask about.

### Source

| File | Type | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/vocabulary.py` | Code | Export and scan |
| `references/templates-and-vocabulary.md` | Document | Scope of custom words and the review |
| `manual-testing-playbook/improvement/vocabulary-review.md` | Playbook | IMP-003, counts misses with the scan across a week, explains why covered entries still appear and proposes only new entries |

---

## Folder structure review

Use this to review the folder tree against the library. The operator gets three lists of proposed changes.

### How it works

- `references/filing.md` §4 reads the tree and counts. It lists recurring series with the folders they sit in. It looks for series without a rule, strays, empty folders, an overfull `Random` or folder and rules that name a missing folder.
- The output is three lists for the operator: folder changes to run through `transcriber-cli folders` on their ask, rule changes and moves.

### Limits

- Nothing changes before the operator answers.
- Create, rename, move or delete a folder only through transcriber-cli folders and only when the operator asks for it. A delete also needs a yes after the list of what will move.

### Source

| File | Type | Role |
|---|---|---|
| `references/filing.md` | Document | Structure review and move procedure |
| `sk-cli--skilled-transcriber/scripts/status.sh` | Code | Live tree and counts |
| `manual-testing-playbook/improvement/structure-review.md` | Playbook | IMP-004, reads the live tree and series and returns a proposal in three lists without changing anything |
