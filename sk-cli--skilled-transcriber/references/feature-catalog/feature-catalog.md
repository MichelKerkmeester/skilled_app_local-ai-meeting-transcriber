---
title: "sk-cli-skilled-transcriber: Feature Catalog"
description: "Unified reference combining the complete feature inventory and current-reality reference for the sk-cli-skilled-transcriber skill."
last_updated: "2026-12-25"
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "sk-cli-skilled-transcriber feature catalog"
  - "Skilled Transcriber meetings features"
  - "what can the Skilled Transcriber skill do"
---

# sk-cli-skilled-transcriber: Feature Catalog

This catalog covers the agent skill. See the [native app catalog](../../../app/feature-catalog/feature-catalog.md).

This document combines the current feature inventory for the `sk-cli-skilled-transcriber` skill into a single reference. The root catalog acts as the skill-level directory: it summarizes each capability area, describes what the skill does today and points to the per-feature files that carry the implementation and validation anchors.

## OVERVIEW

Use this catalog as the canonical inventory for what the skill does with the operator's Skilled Transcriber library. The sections group the skill by capability area: operations that read the library, filing that moves meetings between folders, notes and templates that change what Skilled Transcriber writes, the safety rules that hold across all of them, and improvement workflows for a meeting, the vocabulary and the folder tree. Each feature links to its per-feature file. Each per-feature file links to the playbook scenarios that check it in [`../manual-testing-playbook/manual-testing-playbook.md`](../../manual-testing-playbook/manual-testing-playbook.md).

## OPERATIONS

### Library status check

A read-only check that reports whether Skilled Transcriber, its library, its recordings, its folders, its templates and its privacy settings are as the operator set them up.
`sk-cli--skilled-transcriber/scripts/status.sh` prints one `ok` or `FAIL` line per area and exits 0 only when no line fails. It opens the database read-only, reads named settings from `config.json` and never prints a key. Every session runs it before a change and again after.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#library-status-check)

### Meeting recaps

Daily and weekly recaps built from the meetings' notes and written notes.
`sk-cli--skilled-transcriber/scripts/collect_meetings.py` gathers the meetings of a date range, person or folder with their recap sections and the operator's written notes. The session then writes the recap in the order `references/recaps-and-actions.md` sets: headline, decisions, the operator's action items, two lines per meeting and loose ends.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#meeting-recaps)

### Open action items

A roll-up of the unticked action items across a period, grouped by owner, with the meeting each one came from.
`collect_meetings.py --open-actions` returns the unticked checkbox lines (any list mark) from each summary's Action Items section and from the operator's written notes. It drops meetings that have none. Items from written notes carry the label `(written notes)`.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#open-action-items)

### Setup to-do list

The operator's open items and the settled decisions of the setup, read from the history reference when the to-do list is asked for.
A request for the to-do list is answered from `references/history-and-open-items.md`: the open items of its section 2 and the settled decisions of its section 3. An item is ticked or removed only on evidence or the operator's word. Meeting action items are a separate roll-up.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#setup-to-do-list)

### Slash commands

Ten `/transcriber` commands that start the skill's procedures, with a read-only doctor for the whole setup.
Each file in `commands/transcriber/` parses its arguments, hands over to a reference of this skill or the setup skill and ends with one `STATUS=` line. A command that writes asks for a yes first. Claude Code finds them through `.claude/commands/transcriber`, and `link_commands.py` links them for OpenCode and Pi.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#slash-commands)

## FILING

### Filing rules

The operator's standing rules for which folder a meeting belongs in, applied in a fixed order, with the edge cases that need a question instead of a move.
`references/filing.md` holds the ordered rules, from Partnerships first through the strategy person rule and the Daily subfolders to Random last. The session reads the live folder tree before filing because the operator renames folders. It asks when a meeting matches two rules or names a person only in its title.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#filing-rules)

### Guarded folder move

The legacy closed-app write path for moving meetings between folders, beside `transcriber-cli folders file`.
`sk-cli--skilled-transcriber/scripts/move_meetings.py` keeps its closed-app refusal, checks the schema columns it writes, resolves the target folder and the meeting ids, backs up the database and then moves the meetings in one transaction. It reads every id back and fails with the restore steps when one did not land. `--dry-run` shows the plan and writes nothing. New work uses `transcriber-cli folders file`, which may run while the app is open with its own backup and read-back.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#guarded-folder-move)

### CLI meeting folders

`transcriber-cli folders` lists, creates, renames, moves, reorders and deletes folders and files meetings, with dry runs, private backups and an open-app relay.
Every write takes `--dry-run` and answers with `before` and `after`. Checked writes are atomic and keep mode 0600 backups with no meeting titles. Reorder changes only `folder_order` and retries once. Delete without `--confirm` lists what moves and writes nothing, and a separate yes follows the list. Rename and delete warn with rule numbers only. The open app reads the new tree and order without saving its older order.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#cli-meeting-folders)

### Post-meeting filing hook

Skilled Transcriber runs a script after each meeting that files it by the standing rules, or leaves it unfiled when the rules cannot decide.
Skilled Transcriber starts `sk-cli--skilled-transcriber/scripts/file_new_meeting.py` and writes the JSON event `{"schemaVersion":1,"event":"meeting.completed","kind":"meeting","id":N,...}` to its stdin. The script files a meeting that has no folder by the rules of `references/filing.md` §2: Partnerships by title, the strategy person by participant list, then the title patterns of rules 3 to 10. When evaluation reaches the strategy-person rule and no earlier rule has filed the meeting, a title naming that person without participation returns `ask-operator` and stays unfiled for a reading. An earlier matching rule still wins. Anything rule 11 would catch also stays unfiled. Each decision is a line in `meeting-hook-filing.jsonl` beside the database.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#post-meeting-filing-hook)

### Notes export tree

Each meeting's notes export sits in a folder under `meeting-notes/` that mirrors its folder in Skilled Transcriber, in Skilled Transcriber's own export format.
`sk-cli--skilled-transcriber/scripts/export_notes.py --all` writes every meeting whose notes hold a `## ` section into its mirrored folder, with unfiled meetings at the top level, and removes the same meeting's older notes exports. The post-meeting hook starts `--wait-for ID` in the background, which currently sweeps after the first new export. That export can precede the automatic full pass export, so it does not prove final settlement. A file is replaced, moved or removed only when a stored hash proves its bytes to be the last ones written for that meeting. Any other file, such as one edited by hand or under a name of your own, is kept and reported.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#notes-export-tree)

## NOTES AND TEMPLATES

### Notes editing

Changes to a meeting's notes that keep the rest of the document intact, with the summary and the operator's written notes handled by different paths.
The summary (`formatted_notes`) changes through `transcriber-cli meetings update-notes`, which replaces the whole document, so the session starts from `formattedNotes` in `transcriber-cli meetings get ID` and changes only the asked line. Stored text colors stay on unchanged words; changed words drop their color. Other marks follow the written body. The written notes (`manual_notes`) have no CLI path. The session asks the operator to change them in the app. With the operator's go-ahead, it writes them with Skilled Transcriber closed and a backup taken.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#notes-editing)

### Templates and vocabulary

The meeting templates and the custom vocabulary that shape what Skilled Transcriber writes, kept with a snapshot for restoring after a reset.
`config.json` holds the Meeting template as the default and the Daily template, plus the custom words that correct names and product terms Skilled Transcriber mishears. `assets/config-snapshot/` keeps a copy of the templates, the custom words and the meeting-recording defaults without any key. A change to either needs Skilled Transcriber closed and a backup of `config.json`. Skilled Transcriber applies custom words to dictation, CLI transcription and meeting transcripts, including re-transcribed and imported ones. A transcript stored before a word was added keeps its old spelling. The Meeting prompt now follows the canonical layout: Meeting Summary, In Short, Action Items, Discussion Points, Decisions Made, Notable Quotes and Meeting Feedback.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#templates-and-vocabulary)

### Summary renderer

Deterministic canonical Meeting markdown renderer for Skilled Transcriber meeting summaries.
`sk-cli--skilled-transcriber/scripts/render_summary.py` parses `formattedNotes` and maps speaker labels through `transcriber-cli speakers show`. It groups action items by owner and turns bold discussion topics into `#### **Topic**` subheadings. It groups quotes by speaker and emits the canonical section order and dividers. No text is dropped. Written notes stay word for word. Sections outside the template follow at the end. Failed summaries and other templates' notes are left alone. `--write` backs up the previous notes and writes through `transcriber-cli meetings update-notes`. `--wait-for ID` is started detached by the post-meeting hook and currently waits for completed status, structured notes and stable hashes. An automatic full pass can still write after that signal. Existing notes were converted with `--all --write`, and the template prompt was updated with Skilled Transcriber closed and a dated `config.json` backup.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#summary-renderer)

### Batch resummarize

Re-summarize many or all existing Skilled Transcriber meetings from updated Meeting and Daily templates with target discovery, guarded apply, template metadata update and canonical render.
`sk-cli--skilled-transcriber/scripts/resummarize_meetings.py` lists targets with transcripts and maps meetings in the stand-up folder to Daily and others to Meeting; it generates summaries through the configured Claude Code backend or an operator-approved alternate engine, validates headings and order, backs up and applies notes via `transcriber-cli meetings update-notes`, and updates template metadata in one closed-app transaction after a backup. The reference holds the full approvals, batch orchestration, rollback and re-export procedure.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#batch-resummarize)

## SAFETY

### Privacy and secrets

The rules that keep API keys, meeting content and screen capture under the operator's control.
The session reads named settings only and never prints `config.json` or a key. Meeting content, names and email addresses stay in the chat, Skilled Transcriber and the private folder. Meeting content stays there except for Skilled Transcriber's own summary call to the operator-configured backend. `transcribe --summarize` waits for the operator's yes. Audio sent by `transcribe --model voxtral-small-3.1` or `mistral-check` also requires the operator's approval for that file and is refused while Privacy mode is on. iCloud sync stays off unless the operator says yes. The post-meeting hook may run `sk-cli--skilled-transcriber/scripts/file_new_meeting.py` only, and notes may auto-export only to `meeting-notes/`. `status.sh` fails otherwise.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#privacy-and-secrets)

### Library protections

What a session never does to the library, and when a write to the database or the settings has to wait.
A session never edits `raw_transcript` directly or deletes a meeting or a recording. Only approved app re-transcription or guarded `transcriber-cli meetings repair-transcript` may replace the transcript. Create, rename, move or delete a folder only through transcriber-cli folders and only when the operator asks for it. A delete also needs a yes after the list of what will move. Folders and speakers may be written while the app is open with their command backups. `transcriber-cli meetings update-notes` may also run while the app is open after the original `formattedNotes` is saved and the operator has approved the edit. Every other write still waits for a closed app and a dated backup. The post-meeting filing hook sets the folder of an unfiled meeting while the app runs and logs each decision.

See [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md#library-protections)

## IMPROVEMENT

### CLI capability reference

Every transcriber-cli command, transcription model and dictionary format, with this setup's verdict for each.
`references/cli-capabilities.md` lists the commands the installed `transcriber-cli spec` prints, the JSON envelope and error fields, the 27 models `transcribe --help` names and both dictionary formats. Each command is allowed, ask first or off by decision: `--save-meeting`, `--title`, `--summarize` and `model-terms --accept` wait for the operator, and no screen capture command remains. The `ui` commands check the running app itself: with UI inspection switched on by the operator, `ui tree`, `ui focus`, `ui windows` and a `ui snapshot` to `$TMPDIR` are allowed, and `ui key`, `ui click` and `ui navigate` ask first. The installed `spec` outranks the file.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#cli-capability-reference)

### Repair a transcript

Remove microphone bleed from a stored meeting transcript through `transcriber-cli meetings repair-transcript`, after a dry run and a sidecar backup, without changing the recording or the summary.
The skill procedure lives in `references/improving-meetings.md` under Repair Microphone Bleed. The `--dry-run` path is allowed; `--apply` waits for the operator's yes, refuses a drop above 60 percent without `--force`, a missing recording in recording mode and a stale transcript, and writes one compare-and-swap change.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#repair-a-transcript)

### Improving one meeting

Check a recorded meeting, get a corrected reading of its audio, compare models, name speakers on evidence and review the summary through guarded write paths.
`references/improving-meetings.md` holds these workflows. Section 3 has Check a meeting. Section 4 has Corrected Reading Copy, Compare Models On A Clip, Repair Microphone Bleed and Re-transcribe In The App. Section 5 has Name Lines In The Summary and Name Speakers In Past Meetings. Section 6 has Summary Review. The check reads notes state, speaker labels, doubled lines, vocabulary misses and summary hedges. A reading copy transcribes the saved recording with the exported dictionary into `$TMPDIR`. A model comparison runs candidates on a clip. Speaker names go into the summary only where the transcript ties a line to a person. The summary review saves the original, writes through `update-notes` and reads it back.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#improving-one-meeting)

### Vocabulary review

Counts where misheard names still appear across meetings and turns new ones into proposed custom words, with the app's real reach stated.
`sk-cli--skilled-transcriber/scripts/vocabulary.py scan` opens the library read-only and counts the misheard form of each custom word that carries a replacement, plus any `--term` candidate, per meeting in transcripts and summaries. `export` writes the key-free dictionary. `references/templates-and-vocabulary.md` §5 sorts the hits: covered entries still in meetings from transcripts written before the entry was added, new mishearings to propose, and spellings that may be real people to ask about.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#vocabulary-review)

### Folder structure review

Checks whether the folder tree still fits the library and proposes folder, rule and move changes for the operator.
`references/filing.md` §4 reads the tree and counts, lists recurring series with the folders they sit in, and looks for series without a rule, strays, empty folders, an overfull `Random` or folder, and rules that name a missing folder. The output is three lists for the operator: folder changes to run through `transcriber-cli folders` on their ask, rule changes and moves. Nothing changes before the operator answers. A delete also needs a yes after the list of what will move.

See [features--filing-and-improvement.md](features--filing-and-improvement.md#folder-structure-review)
