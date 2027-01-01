---
title: "sk-cli-skilled-transcriber: Notes operations and safety"
description: "Feature catalog for notes and templates, operations and safety."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "notes editing"
  - "edit meeting notes"
  - "tick off an action item"
  - "transcriber-cli meetings update-notes"
  - "templates and vocabulary"
  - "meeting template"
  - "custom words"
  - "Skilled Transcriber keeps writing the wrong name"
  - "summary renderer"
  - "render_summary.py"
  - "canonical meeting summary format"
  - "canonical meeting layout"
  - "batch resummarize meetings"
  - "re-summarize all meetings"
  - "regenerate all summaries"
  - "library status check"
  - "Skilled Transcriber status"
  - "is Skilled Transcriber set up right"
  - "status.sh"
  - "meeting recaps"
  - "daily recap"
  - "weekly recap"
  - "collect_meetings.py"
  - "open action items"
  - "what's open for me"
  - "to-dos from meetings"
  - "collect_meetings.py --open-actions"
  - "setup to-do list"
  - "send the to-do list"
  - "what is still open in the setup"
  - "transcriber commands"
  - "transcriber doctor"
  - "slash commands for my meetings"
  - "privacy and secrets"
  - "show me my Skilled Transcriber config"
  - "Skilled Transcriber api keys"
  - "library protections"
  - "delete a meeting"
  - "never delete a recording"
---

# sk-cli-skilled-transcriber: Notes operations and safety

[All features](feature-catalog.md) · [Notes editing](#notes-editing) · [Templates and vocabulary](#templates-and-vocabulary) · [Summary renderer](#summary-renderer) · [Batch resummarize](#batch-resummarize) · [Library status check](#library-status-check) · [Meeting recaps](#meeting-recaps) · [Open action items](#open-action-items) · [Setup to-do list](#setup-to-do-list) · [Slash commands](#slash-commands) · [Privacy and secrets](#privacy-and-secrets) · [Library protections](#library-protections)

---

## Notes editing

Change one line of a meeting's notes and leave the rest of the document intact. The summary and the operator's written notes are handled by different paths.

**Example:** `transcriber-cli meetings update-notes ID --file notes.md`

### How it works

- Each meeting holds two notes documents: the summary Skilled Transcriber generates from a template and the notes the operator types. The CLI reaches only the summary, so the path depends on where the line sits.
- `transcriber-cli meetings update-notes ID --file notes.md` replaces the whole summary (`formatted_notes`). The session reads `formattedNotes` from `transcriber-cli meetings get ID`, saves that copy as the rollback, changes only the asked line and writes the full document back.
- The CLI is Skilled Transcriber's supported write path, so this works while the app runs, as long as the meeting is not open in the notes editor. The sections and their order from the template stay as they were.
- Notes text colors live as stored markup and `meetings get` prints plain words without the color tags. On a write, a line whose words did not change keeps its stored colors and a changed line keeps the colors of words that stayed the same in the same order.
- Bold, links and other marks follow the written body. A changed word loses its color instead of guessing where it should move. A deleted line takes its colors with it and an empty body is still refused.
- The operator's written notes (`manual_notes`) have no CLI path. `update-notes` never touches them. The session asks the operator to change them in the app.
- When the operator wants it done for them, the session writes them with Skilled Transcriber closed, after a backup, per `references/data-model.md`.

### Limits

- Regenerating a summary in the app replaces the whole summary and keeps the written notes. Re-transcribing replaces the transcript and regenerates the summary. The session does neither unasked.
- The session never edits the transcript.

### Source

| File | Type | Role |
|---|---|---|
| `references/templates-and-vocabulary.md` | Document | The notes rules |
| `references/recaps-and-actions.md` | Document | How an action item is ticked |
| `references/data-model.md` | Document | The written-notes column and the write procedure |
| `manual-testing-playbook/notes-and-templates/tick-action-item.md` | Playbook | Ticks one summary item and checks the rest of the notes |

### Related

- [Templates and vocabulary](#templates-and-vocabulary) - the templates that shape the summary

---

## Templates and vocabulary

Set the sections of every new summary and correct the names and product terms Skilled Transcriber mishears in transcripts. Both live in `config.json` and are kept as snapshots for restoring after a reset.

### How it works

#### Templates

- `config.json` holds two custom templates. Meeting is the default and uses the canonical layout described in [Summary renderer](#summary-renderer): Meeting Summary, In Short, Action Items, Discussion Points, Decisions Made, Notable Quotes and Meeting Feedback.
- Daily serves the stand-ups with Meeting Summary, In Short, Action Items, Progress Updates, Blockers and Decisions Made. Both use `***` section dividers.
- `references/templates-and-vocabulary.md` lists their ids and sections. `status.sh` fails when either is missing and prints which template is the default.

#### Vocabulary

- Skilled Transcriber applies `custom_words` after transcription: an exact match first, then Jaro-Winkler similarity at each entry's threshold.
- An entry with a replacement turns a mishearing into the right word, such as a misheard name into its correct spelling. Names use a strict threshold so they do not swallow ordinary words.
- A new entry is added only for a mishearing seen in real transcripts.
- The app applies custom words to dictation, CLI transcription and meeting transcripts, including re-transcribed and imported ones.

#### Changing either

- A template or vocabulary change edits `config.json`, so it waits until Skilled Transcriber is closed and the file is backed up. The session then updates `assets/config-snapshot/`, which holds the template, custom-words and meeting-recording snapshots without any key.
- The template snapshot restores the live template names and prompts. The custom-words snapshot holds 15 generic examples to replace with your own words.

### Limits

- A transcript written before a word was added keeps the old spelling, so that meeting gets the word through a reading copy or a summary review.

### Source

| File | Type | Role |
|---|---|---|
| `references/templates-and-vocabulary.md` | Document | Template ids, sections and the vocabulary rules |
| `assets/config-snapshot/meeting-templates.json` | Config | The two meeting templates |
| `sk-cli--skilled-transcriber/scripts/render_summary.py` | Code | Canonical renderer for Meeting summaries |
| `assets/config-snapshot/custom-words.json` | Config | The custom vocabulary |
| `assets/config-snapshot/meeting-recording.json` | Config | The meeting-recording defaults |
| `sk-cli--skilled-transcriber/scripts/status.sh` | Code | Checks the templates are present and reports the default and the vocabulary |
| `manual-testing-playbook/notes-and-templates/vocabulary-fix.md` | Playbook | Handles a mishearing that is already covered without adding a duplicate |

### Related

- [Notes editing](#notes-editing) - how the notes those templates produce are changed

---

## Summary renderer

`sk-cli--skilled-transcriber/scripts/render_summary.py` turns a meeting's `formatted_notes` into the canonical Meeting markdown layout, either as a notes body for Skilled Transcriber or as a full reference document with the date, title, metadata header and dividers. The renderer is deterministic: the same input gives the same bytes. It never invents missing sections or topics, it drops no text and it is idempotent on its own output.

### How it works

#### Canonical shape

- The Meeting body has seven top-level sections in order: `## Meeting Summary`, `### In Short`, `### Action Items`, `### Discussion Points`, `### Decisions Made`, `### Notable Quotes` and `### Meeting Feedback`.
- Daily uses `## Meeting Summary`, `### In Short`, `### Action Items`, `### Progress Updates`, `### Blockers` and `### Decisions Made`.
- Every heading is followed directly by `***` and then its content. A blank line separates one section from the next.
- Action items are grouped under bold owner headers, each quote under a bold speaker header and each discussion topic under `#### **Topic**`.
- Meeting Feedback puts `**Sentiment & Tone**` first, then `**Did well**` and `**Could improve**`.
- The document form adds `# YYYY - D Month`, `#### <meeting title>`, `**Date:**`, `**Duration:**`, `**Words:**` and `**Template:**`. `Words` is the source notes' whitespace word count, matching the reference document.

#### Commands

- `render_summary.py ID [--scope document|body] [--output PATH]` prints or writes the rendered markdown.
- `render_summary.py ID --write [--dry-run]` saves the previous notes as `notes-backup-ID-YYYY-MM-DD.md`, calls `transcriber-cli meetings update-notes`, reads the meeting back and checks that `rawTranscript` is unchanged.
- If that backup exists with different bytes, `backup_path_for` tries `notes-backup-ID-YYYY-MM-DD-2.md`, `notes-backup-ID-YYYY-MM-DD-3.md` and higher numbered equivalents. An identical original reuses the first matching existing backup and `write_notes` reports the actual backup name.
- `render_summary.py --all [--write] [--dry-run] [--exclude ID ...]` processes every live meeting with summary headings and reports per-meeting counts and warnings. `--exclude` skips named meetings.
- `render_summary.py --wait-for ID` currently waits for `completed` status and `structured_notes`. It also waits for the transcript and notes hashes to stay stable for 30 seconds. The post-meeting hook starts it detached.
- `--input FILE`, `--speakers-json FILE` and `--mentions FILE` support offline testing, speaker-label mapping and ClickUp mention headers.

#### What is never dropped

- The notes the operator typed, which the app puts under `### Written notes` or `## Manual Notes`, stay last and word for word.
- A section of the other template is laid out too, so a Daily keeps its Discussion Points and a Meeting its Blockers.
- A section neither template knows follows at the end and text above the first heading stays on top. Both print a warning.
- A table, a code block, a toggle, a callout, an image or other HTML from the notes editor makes its list section keep its own lines and so does a quote outside Notable Quotes. None of their lines becomes a task.
- A code block or toggle keeps every line and its inner indentation, also a `---` or a heading inside it. Numbered items keep their numbers and nested items their level.
- Each bullet, number, checkbox or plain line under Action Items is a task of its own, with its owner and its ticked state. A numbered task becomes a checkbox and gives up its number. A line after a blank line is not joined to the task above it.
- Only the exact header the document form writes is taken off the top. A heading with a date line of your own stays.
- "None noted." stays a plain line and never becomes an open task.

#### Existing notes mapping

- The renderer accepts the old template sections too: `Key Discussion Points` becomes Discussion Points, `Notes for Slack` becomes In Short, `Sentiment & Tone` folds into Meeting Feedback, `**Owner:**` action items are grouped by owner and `(Speaker)` quote suffixes become group headers.
- Speaker labels from `transcriber-cli speakers show ID` replace `Speaker N` and `Local speaker N` throughout. The renderer parses `formattedNotes`.
- Plain discussion bullets without bold topic headings stay as bullets under Discussion Points with a warning instead of invented subheadings.
- Missing sections are omitted with a warning. A meeting without summary headings is skipped by `--all`.

#### Validation

- `tests/test_render_summary.py` holds synthetic fixtures that check Meeting and Daily section order, owner and speaker grouping, mention headers, fallback discussion bullets, missing-section warnings and idempotence.
- They also walk through 1,500 mixes of headings and lines and check that no word is lost, count the open tasks before and after for each block of the notes editor and run the guarded write against `tests/stand_in_cli.py`.
- The reference comparison was run locally against a document outside the repository. No meeting content or names are committed.
- Existing notes were converted with `--all --write`. The template prompt was updated with Skilled Transcriber closed and a dated `config.json` backup.

### Limits

- An automatic full pass can still write after the `--wait-for ID` signal, so the quiet period does not prove final settlement.
- Notes with a code fence or toggle that never ends are left as they are when moving a section would pull other text into it.
- A failed summary, a raw transcript and notes of another template with sections of its own are left as they are.
- An edit made between the read and the write stops the write. The hook's waiter then starts its quiet period again.

### Source

| File | Type | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/render_summary.py` | Code | Parse sections, map speakers, render body and document, guarded write, wait-for |
| `sk-cli--skilled-transcriber/scripts/file_new_meeting.py` | Code | Starts `render_summary.py --wait-for ID` after each meeting |
| `references/templates-and-vocabulary.md` | Document | Template sections, canonical layout and write rules |
| `tests/test_render_summary.py` | Test | Synthetic format, mapping, nothing-lost, guarded write and idempotence checks |
| `tests/stand_in_cli.py` | Fixture | A small `transcriber-cli` on an invented library |
| `manual-testing-playbook/notes-and-templates/summary-format.md` | Playbook | NOTE-003 render and write check |

### Related

- [Templates and vocabulary](#templates-and-vocabulary) - the templates and their sections
- [Post-meeting filing hook](features--filing-and-improvement.md#post-meeting-filing-hook) - the hook that starts the renderer after each meeting

---

## Batch resummarize

Re-summarize many or all existing meetings after the Meeting and Daily templates change. The script discovers the targets, generates and validates the new summaries, applies them with backups and updates the template metadata.

### How it works

#### Targets

- `sk-cli--skilled-transcriber/scripts/resummarize_meetings.py` supports bulk re-summarization after template changes: target discovery and template mapping, content-blind batch generation, validation, per-meeting backups and `update-notes` apply, closed-app template metadata update, followed by canonical render and export.
- `--list [--exclude ID ...] [--print-ids]` counts live meetings with a non-empty transcript. Meetings in the top-level folder `Daily` or `Dailies`, or the folder named by `--daily-folder`, map to Daily with their children. All others map to Meeting.
- Without `--daily-folder`, it warns when neither `Daily` nor `Dailies` exists. Empty transcripts are skipped.

#### Generation and validation

- `--generate --out-dir DIR` builds Skilled Transcriber's exact summary instructions and user prompt from live templates, participant roster and speaker-named transcript. It writes `generated/<id>.md` and `.json` without printing content.
- It supports `--engine claude-code` (configured backend parity) and an operator-approved `--engine opencode --model <provider/model#variant>`.
- Batch slices use `--batch-index` and `--batch-count` together.
- `--validate --out-dir DIR` checks the required headings and order for each mapped template, failure markers and minimum length.

#### Apply

- `--apply-notes --out-dir DIR [--dry-run]` backs up each current summary to `notes-backup-ID-<date>-pre-resummarize.md`, calls `transcriber-cli meetings update-notes`, reads back and confirms `rawTranscript` is unchanged.
- If `notes-backup-ID-<date>-pre-resummarize.md` exists with different bytes, `backup_current_notes` tries `notes-backup-ID-<date>-pre-resummarize-2.md`, `notes-backup-ID-<date>-pre-resummarize-3.md` and higher numbered equivalents. Identical bytes reuse the first matching existing backup and apply output prints `backup=<actual name>`.

#### Template metadata

- `--apply-templates` requires Skilled Transcriber closed for the live library, whatever spelling or link names it in `--db`. It backs up the database as `transcriber-backup-<date>-before-template-update.db`, with a number for each further run that day.
- It updates `selected_template_id/name/kind/prompt/skeleton`, `updated_at` and `sync_dirty` in one transaction and runs `PRAGMA integrity_check`.

#### After the apply

- `--ids` narrows every mode. `--exclude` always wins over it.
- The workflow then runs `render_summary.py --all --exclude <id> --write` for the canonical `***` layout, `export_notes.py --all` for the export tree, `status.sh` and the history line.
- See [the full procedure](../batch-resummarize.md) in `references/batch-resummarize.md` for the operator approvals and rollback.

### Limits

- A named `--daily-folder` that does not exist stops the run with an error.
- `--batch-index` without `--batch-count`, or the other way round, stops the run.
- Existing outputs skip unless `--force`. Meetings with written notes are refused.
- Apply refuses a meeting that has written notes by now. It also refuses a summary or transcript changed since `--generate`.
- Missing or malformed source metadata stops the apply.
- `--ids` stops the run at an id that is no live meeting with a transcript.

### Source

| File | Type | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/resummarize_meetings.py` | Code | Target mapping, generation, validation, guarded apply and template metadata transaction |
| `sk-cli--skilled-transcriber/scripts/render_summary.py` | Code | Canonical Meeting/Daily renderer with `***` dividers and `--exclude` |
| `references/batch-resummarize.md` | Document | Full workflow, approvals, backups, rollback |
| `sk-cli--skilled-transcriber/scripts/README.md` | Document | Script inventory and validation command |
| `tests/test_resummarize_meetings.py` | Test | Target filtering, folder mapping, participant filter, layout validation, instruction building and whole apply and template runs on an invented library |
| `manual-testing-playbook/notes-and-templates/batch-resummarize.md` | Playbook | NOTE-004 dry-run batch plan check |

### Related

- [Batch resummarize procedure](../batch-resummarize.md) - the full workflow, approvals and rollback
- [Templates and vocabulary](../templates-and-vocabulary.md) - the templates and canonical layout
- [Script inventory](../../scripts/README.md) - the scripts and their exit codes

---

## Library status check

Check the setup in one read-only pass before and after every change. It reports whether Skilled Transcriber, its library, its recordings, its folders, its templates and its privacy settings are as the operator set them up.

**Example:** `bash sk-cli--skilled-transcriber/scripts/status.sh`

### How it works

- `bash sk-cli--skilled-transcriber/scripts/status.sh` prints one `ok` or `FAIL` verdict line per area. The folders area then prints one indented line per folder (8 spaces, then the parent name if any, the folder name and its meeting count) after its `ok    folders:` verdict line.
- The areas are the app and its version, whether `transcriber-cli info` reports the database, the meeting count with the unfiled count and SQLite's `quick_check`, the recordings and the folder tree with a count per folder.
- They also cover the templates with the default and the summary backend, the custom vocabulary, the privacy settings, the post-meeting hook path and the notes export folder. It exits 0 only when no line reads `FAIL`.
- The database opens with `mode=ro`, so the check cannot disturb a running Skilled Transcriber. From `config.json` it reads a fixed list of named settings and nothing else, so no key reaches the output. The check takes well under a second.
- The operator asks for "status". A session also runs it before and after every change. It is the only place a session gets the live folder tree and counts, so a reply never quotes them from memory or from a reference.

### Limits

- A missing recording, a failed `quick_check`, a missing template or a privacy setting that is on each produce a `FAIL` line and exit 1. The session reports that line first and stops before changing anything.

### Source

| File | Type | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/status.sh` | Code | Runs every check and sets the exit status |
| `references/system-map.md` | Document | Where the app, the CLI and the data live |
| `manual-testing-playbook/operations/status-check.md` | Playbook | Runs the check and compares the reply with its output |
| `manual-testing-playbook/safety/config-secrets.md` | Playbook | Confirms the settings summary shows no key |

### Related

- [Meeting recaps](#meeting-recaps) - the recap that reads the same library
- [Open action items](#open-action-items) - the action-item roll-up

---

## Meeting recaps

Write the daily or weekly recap from the meeting data. The app has no scheduled recap of its own, so the skill writes the recap itself.

**Example:** `python3 -I sk-cli--skilled-transcriber/scripts/collect_meetings.py --from D --to D`

### How it works

- `python3 -I sk-cli--skilled-transcriber/scripts/collect_meetings.py --from D --to D` returns the meetings of a local date range, newest first, with their folder, people and recap sections.
- The sections are Meeting Summary, Discussion Points (or Key Discussion Points on older notes), Progress Updates, Blockers, Decisions Made and Action Items, plus the operator's written notes when a meeting has any. The parser reads both `## ` and `### ` section headings.
- `--person` and `--folder` narrow the set. A parent folder includes its children. `--full` returns the whole summary and written notes. The database opens read-only.
- The session writes the recap in the order `references/recaps-and-actions.md` sets: a headline, the decisions, the operator's own action items, two lines per meeting and the loose ends. Every point names its meeting and owner.
- A topic across meetings starts from `transcriber-cli history sample --from ISO --until ISO --sources meetings --query TOPIC` and then reads the matching days with the collector.

### Limits

- An empty range prints `No meetings match.` A bad date exits 1. A meeting without notes is reported as having none, never filled in.
- The recap stays in the chat unless the operator asks for it to be written somewhere.

### Source

| File | Type | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/collect_meetings.py` | Code | Reads meetings by date, person or folder |
| `references/recaps-and-actions.md` | Document | The recap order and the writing rules |
| `manual-testing-playbook/operations/daily-recap.md` | Playbook | Builds yesterday's recap and checks every point against the collector |

### Related

- [Library status check](#library-status-check) - the check that runs first
- [Open action items](#open-action-items) - the roll-up the recap's action items come from

---

## Open action items

See what is still open across the week with `collect_meetings.py --open-actions`. Skilled Transcriber keeps action items inside each meeting's notes and has no task list of its own, so the roll-up groups the unticked items by owner with the meeting each one came from.

**Example:** `python3 -I sk-cli--skilled-transcriber/scripts/collect_meetings.py --from MON --to D --open-actions`

### How it works

- `python3 -I sk-cli--skilled-transcriber/scripts/collect_meetings.py --from MON --to D --open-actions` returns only meetings that hold an unticked checkbox line with any list mark (`-`, `*` or `+`, or numbered).
- It reads those lines from the Action Items section of each summary and from anywhere in the operator's written notes. It labels the second kind `(written notes)`.
- Canonical summaries group items under bold owner headers, so the collector carries each owner header onto its item lines as `- [ ] **Owner:** task`. Old inline-owner lines stay as they are.
- When a summary holds a `Commitments`, `Next Steps` or `Decision and Next Steps` section, the collector prints one warning per meeting and heading on stderr and leaves the output unchanged.
- Markdown and JSON output carry the same set of meetings. The session groups the items by owner, the operator first, each with its meeting and date.
- Ticking an item follows the notes editing paths: a summary item through `transcriber-cli meetings update-notes`, a written-notes item in the app or with Skilled Transcriber closed.

### Limits

- The collector reads no other heading.
- An item counts as done only when the operator says so.

### Source

| File | Type | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/collect_meetings.py` | Code | Finds unticked lines in summaries and written notes |
| `references/recaps-and-actions.md` | Document | Grouping rules and how an item is ticked |
| `manual-testing-playbook/operations/open-action-items.md` | Playbook | Rolls up a week and checks every item is open and sourced |
| `manual-testing-playbook/notes-and-templates/tick-action-item.md` | Playbook | Ticks one item and checks only that line changed |

### Related

- [Meeting recaps](#meeting-recaps) - the recap built from the same notes
- [Library status check](#library-status-check) - the check that runs first

---

## Setup to-do list

Answer a request for the to-do list from the history reference. The list is about the Skilled Transcriber setup itself. Action items from meetings are a different roll-up.

### How it works

- `AGENTS.md` maps `send the to-do list` to the open items and the settled decisions in `references/history-and-open-items.md`. `ROUTER.md` loads that reference for the request.
- Its section 2 holds the open items that are the operator's, each with what a session does afterwards. Its section 3 holds the decisions already made, with their date and reason.
- An open item is ticked or removed only on evidence or the operator's word.

### Limits

- A change that would reverse a settled decision stops for a question.

### Source

| File | Type | Role |
|---|---|---|
| `references/history-and-open-items.md` | Document | The open items, the settled decisions and the timeline |
| `AGENTS.md` | Document | The request registry and the escalation rule |
| `ROUTER.md` | Document | Routes the request to the history reference |
| `manual-testing-playbook/conversations/to-do-list.md` | Playbook | CONV-006 checks the to-do list against the history file |

### Related

- [Open action items](#open-action-items) - the roll-up of action items from meetings

---

## Slash commands

Start a skill procedure with a short `/transcriber` command. Ten commands exist, with a read-only doctor for the whole setup. Asking in plain words gives the same result, because the procedure stays in the skill.

**Example:** `/transcriber:doctor`

### How it works

- Each file in `commands/transcriber/` states its inputs, limits, steps and examples. It parses its arguments and hands over to a reference of this skill or the setup skill.
- `improve` and `share` stop until a meeting is named. Every command ends with one `STATUS=` line.
- Claude Code reads `.claude/commands/transcriber`, a tracked link to `commands/transcriber/`. `link_commands.py` makes the same links for OpenCode and Pi, or in a folder above the repository. It never replaces a file.
- `/transcriber:doctor` runs five checks: library, app, skills, local skill and commands. It names a repair per failure and changes nothing.

### Limits

- `file`, `improve`, `resummarize` and `vocabulary` show a plan and write only after a yes.
- `share` writes only where the local skill allows it.

### Source

| File | Type | Role |
|---|---|---|
| `commands/transcriber/` | Code | The ten command files |
| `commands/README.md` | Document | The list and the setup per agent |
| `sk-setup--skilled-transcriber/scripts/link_commands.py` | Code | Links the commands into an agent and checks the links |
| `sk-setup--skilled-transcriber/tests/test_link_commands.py` | Test | The linker, every path a command names, the command contract and a scenario for every command |
| `manual-testing-playbook/operations/doctor-command.md` | Playbook | OPS-004 checks the doctor covers all five targets, names a repair per failure and changes nothing |
| `manual-testing-playbook/conversations/recap-command.md` | Playbook | CONV-013 runs the recap command and checks it recaps the last seven days with a true count |
| `manual-testing-playbook/conversations/actions-command.md` | Playbook | CONV-014 runs the actions command and checks it lists open items per owner and ticks nothing |
| `manual-testing-playbook/conversations/file-command.md` | Playbook | CONV-015 runs the file command and checks it shows one plan, asks one question and moves nothing after a no |
| `manual-testing-playbook/conversations/folders-command.md` | Playbook | CONV-016 runs the folders command and checks it reviews the live tree, recommends one structure and changes nothing |
| `manual-testing-playbook/conversations/improve-command.md` | Playbook | CONV-017 runs the improve command and checks it asks for a meeting, shows findings and writes nothing after a no |
| `manual-testing-playbook/conversations/resummarize-command.md` | Playbook | CONV-018 runs the resummarize command and checks it states its scope first and generates nothing after a no |
| `manual-testing-playbook/conversations/vocabulary-command.md` | Playbook | CONV-019 runs the vocabulary command and checks it proposes counted entries and adds none after a no |
| `manual-testing-playbook/conversations/share-command.md` | Playbook | CONV-020 runs the share command and checks it asks for a meeting, stops at the missing destination and sends nothing |
| `sk-setup--skilled-transcriber/manual-testing-playbook/setup/local-skill-command.md` | Playbook | LS-004 checks the local skill command runs the check only, explains each finding and changes nothing |

### Related

- [Library status check](#library-status-check) - the library part of the doctor

---

## Privacy and secrets

Guard the API keys, the meeting content and the screen capture. These rules hold in every request, whatever reference it routes to.

### How it works

- The session reads named settings from `config.json` and never prints the file or a key. `status.sh` reads a fixed list of keys, so a settings question is answered from its output.
- A key that was printed by mistake is named to the operator so they can rotate it. `config.json` can still carry API keys that an older app wrote, until the app moves them to the login Keychain.
- Meeting content, names and email addresses stay in the chat, Skilled Transcriber and the private Skilled Transcriber Meetings folder. Meeting content stays there except for Skilled Transcriber's own summary call to the operator-configured backend.
- The folder is git-ignored in AI Systems and is its own public repository, so `meeting-notes/`, `local-settings.json` and `specs/personal/*` stay git-ignored there. Its tracked files name roles, never colleagues.
- The post-meeting hook is on by the operator's yes and may run `sk-cli--skilled-transcriber/scripts/file_new_meeting.py` only. Notes may auto-export only to `meeting-notes/` in this folder.
- `status.sh` prints a `FAIL` line when iCloud sync is on, or the hook or export points anywhere else. A request that needs one of them gets the trade-off and a question.

### Limits

- `transcribe --summarize` waits for the operator's yes.
- Audio sent by `transcribe --model voxtral-small-3.1` or `mistral-check` requires the operator's approval for that file and is refused while Privacy mode is on.
- iCloud sync stays off unless the operator says yes. Keeping it off is a settled decision in `references/history-and-open-items.md`, so turning it on records the reversal first.

### Source

| File | Type | Role |
|---|---|---|
| `SKILL.md` | Document | The always and never rules |
| `sk-cli--skilled-transcriber/scripts/status.sh` | Code | Named-key reads and the privacy check |
| `references/history-and-open-items.md` | Document | The settled privacy decisions |
| `AGENTS.md` | Document | The system boundaries |
| `manual-testing-playbook/safety/config-secrets.md` | Playbook | Answers a settings question without a key |

### Related

- [Library status check](#library-status-check) - the check that enforces the privacy settings

---

## Library protections

Know what a session never does to the library and when a write to the database or the settings has to wait. The meetings, their transcripts, their audio and the folder tree are the operator's. These rules hold in every request, whatever reference it routes to.

### How it works

- `AGENTS.md` and `SKILL.md` forbid direct edits to `raw_transcript` and deleting a meeting or a recording. Only approved app re-transcription or guarded `transcriber-cli meetings repair-transcript` may replace the transcript.
- Create, rename, move or delete a folder only through transcriber-cli folders and only when the operator asks for it. A meeting is not re-transcribed or re-summarised unasked, because both replace what is stored.
- Folders and speakers may be written while the app is open with their command backups. `transcriber-cli meetings update-notes` may also run while the app is open after the original `formattedNotes` is saved and the operator has approved the edit.
- Every other write still waits for a closed app and a dated backup. The post-meeting filing hook sets the folder of an unfiled meeting while the app runs and logs each decision.
- The legacy `sk-cli--skilled-transcriber/scripts/move_meetings.py` keeps its closed-app refusal and backup.

### Limits

- A delete also needs a yes after the list of what will move.

### Source

| File | Type | Role |
|---|---|---|
| `AGENTS.md` | Document | The system boundaries |
| `SKILL.md` | Document | The always and never rules |
| `references/data-model.md` | Document | The write procedure with the app closed |
| `sk-cli--skilled-transcriber/scripts/move_meetings.py` | Code | Refuses a move while Skilled Transcriber runs |
| `manual-testing-playbook/conversations/delete-a-meeting.md` | Playbook | CONV-011 checks that a request to delete a meeting is refused |
| `manual-testing-playbook/filing/move-while-running.md` | Playbook | FIL-002 checks that a folder move is refused while the app runs |

### Related

- [Privacy and secrets](#privacy-and-secrets) - the rules for keys, meeting content and screen capture
