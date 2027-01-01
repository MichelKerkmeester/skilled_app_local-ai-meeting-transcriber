---
title: "sk-cli-skilled-transcriber: NOTES OPERATIONS AND SAFETY"
description: "Feature catalog for NOTES AND TEMPLATES, OPERATIONS and SAFETY."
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

# sk-cli-skilled-transcriber: NOTES OPERATIONS AND SAFETY

## Notes editing

**Notes editing (transcriber-cli meetings update-notes)**

Changes to a meeting's notes that keep the rest of the document intact, with the summary and the operator's written notes handled by different paths.

Each meeting holds two notes documents: the summary Skilled Transcriber generates from a template and the notes the operator types. Skilled Transcriber's CLI reaches only the summary, so the path depends on where the line sits.

### How It Works

#### The Summary

`transcriber-cli meetings update-notes ID --file notes.md` replaces the whole summary (`formatted_notes`). The session reads `formattedNotes` from `transcriber-cli meetings get ID`, saves that copy as the rollback, changes only the asked line and writes the full document back. The CLI is Skilled Transcriber's supported write path, so this works while the app runs, as long as the meeting is not open in the notes editor. The sections and their order from the template stay as they were. Notes text colors live as stored markup and `meetings get` prints plain words without the color tags. On a write, a line whose words did not change keeps its stored colors, and a changed line keeps the colors of words that stayed the same in the same order. Bold, links and other marks follow the written body. A changed word loses its color instead of guessing where it should move, a deleted line takes its colors with it and an empty body is still refused.

#### The Written Notes

The operator's written notes (`manual_notes`) have no CLI path. `update-notes` never touches them. The session asks the operator to change them in the app. When the operator wants it done for them, the session writes them with Skilled Transcriber closed, after a backup, per `references/data-model.md`.

#### Edge Cases

Regenerating a summary in the app replaces the whole summary and keeps the written notes. Re-transcribing replaces the transcript and regenerates the summary. The session does neither unasked. It never edits the transcript.

### Implementation

| File | Layer | Role |
|---|---|---|
| `references/templates-and-vocabulary.md` | Shared | The notes rules |
| `references/recaps-and-actions.md` | Shared | How an action item is ticked |
| `references/data-model.md` | Shared | The written-notes column and the write procedure |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `manual-testing-playbook/notes-and-templates/tick-action-item.md` | Manual playbook | Ticks one summary item and checks the rest of the notes |

### Related

- [Templates and vocabulary](#templates-and-vocabulary) - the templates that shape the summary

## Templates and vocabulary

The meeting templates and the custom vocabulary that shape what Skilled Transcriber writes, kept with a snapshot for restoring after a reset.

The templates decide the sections of every new summary. The vocabulary corrects names and product terms that Skilled Transcriber mishears in transcripts.

### How It Works

#### Templates

`config.json` holds two custom templates. Meeting is the default and uses the canonical layout described in [Summary renderer](#summary-renderer): Meeting Summary, In Short, Action Items, Discussion Points, Decisions Made, Notable Quotes and Meeting Feedback. Daily serves the stand-ups with Meeting Summary, In Short, Action Items, Progress Updates, Blockers and Decisions Made. Both use `***` section dividers. `references/templates-and-vocabulary.md` lists their ids and sections. `status.sh` fails when either is missing and prints which template is the default.

#### Vocabulary

Skilled Transcriber applies `custom_words` after transcription: an exact match first, then Jaro-Winkler similarity at each entry's threshold. An entry with a replacement turns a mishearing into the right word, such as a misheard name into its correct spelling. Names use a strict threshold so they do not swallow ordinary words. A new entry is added only for a mishearing seen in real transcripts. The app applies custom words to dictation, CLI transcription and meeting transcripts, including re-transcribed and imported ones. A transcript written before a word was added keeps the old spelling, so that meeting gets the word through a reading copy or a summary review.

#### Changing Either

A template or vocabulary change edits `config.json`, so it waits until Skilled Transcriber is closed and the file is backed up. The session then updates `assets/config-snapshot/`, which holds the template, custom-words and meeting-recording snapshots without any key. The template snapshot restores the live template names and prompts; the custom-words snapshot holds 15 generic examples to replace with your own words.

### Implementation

| File | Layer | Role |
|---|---|---|
| `references/templates-and-vocabulary.md` | Shared | Template ids, sections and the vocabulary rules |
| `assets/config-snapshot/meeting-templates.json` | Shared | The two meeting templates |
| `sk-cli--skilled-transcriber/scripts/render_summary.py` | Script | Canonical renderer for Meeting summaries |
| `assets/config-snapshot/custom-words.json` | Shared | The custom vocabulary |
| `assets/config-snapshot/meeting-recording.json` | Shared | The meeting-recording defaults |
| `sk-cli--skilled-transcriber/scripts/status.sh` | Script | Checks the templates are present and reports the default and the vocabulary |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `manual-testing-playbook/notes-and-templates/vocabulary-fix.md` | Manual playbook | Handles a mishearing that is already covered without adding a duplicate |

### Related

- [Notes editing](#notes-editing) - how the notes those templates produce are changed

## Summary renderer

**Summary renderer (render_summary.py)**

Deterministic canonical Meeting markdown renderer for Skilled Transcriber meeting summaries.

`sk-cli--skilled-transcriber/scripts/render_summary.py` turns a meeting's `formatted_notes` into the canonical Meeting markdown layout, either as a notes body for Skilled Transcriber or as a full reference document with the date, title, metadata header and dividers.

The renderer is deterministic: the same input gives the same bytes. It never invents missing sections or topics, it drops no text, and it is idempotent on its own output.

### How It Works

#### Canonical Shape

The Meeting body has seven top-level sections in order: `## Meeting Summary`, `### In Short`, `### Action Items`, `### Discussion Points`, `### Decisions Made`, `### Notable Quotes` and `### Meeting Feedback`. Daily uses `## Meeting Summary`, `### In Short`, `### Action Items`, `### Progress Updates`, `### Blockers` and `### Decisions Made`. Every heading is followed directly by `***` and then its content. A blank line separates one section from the next. Action items are grouped under bold owner headers, each quote under a bold speaker header, and each discussion topic under `#### **Topic**`. Meeting Feedback puts `**Sentiment & Tone**` first, then `**Did well**` and `**Could improve**`.

The document form adds `# YYYY - D Month`, `#### <meeting title>`, `**Date:**`, `**Duration:**`, `**Words:**` and `**Template:**`. `Words` is the source notes' whitespace word count, matching the reference document.

#### Commands

- `render_summary.py ID [--scope document|body] [--output PATH]` prints or writes the rendered markdown.
- `render_summary.py ID --write [--dry-run]` saves the previous notes as `notes-backup-ID-YYYY-MM-DD.md`, calls `transcriber-cli meetings update-notes`, reads the meeting back, and checks that `rawTranscript` is unchanged. If that backup exists with different bytes, `backup_path_for` tries `notes-backup-ID-YYYY-MM-DD-2.md`, `notes-backup-ID-YYYY-MM-DD-3.md` and higher numbered equivalents. An identical original reuses the first matching existing backup, and `write_notes` reports the actual backup name.
- `render_summary.py --all [--write] [--dry-run] [--exclude ID ...]` processes every live meeting with summary headings and reports per-meeting counts and warnings; `--exclude` skips named meetings.
- `render_summary.py --wait-for ID` currently waits for `completed` status and `structured_notes`. It also waits for the transcript and notes hashes to stay stable for 30 seconds. The post-meeting hook starts it detached. An automatic full pass can still write after that signal, so the quiet period does not prove final settlement.
- `--input FILE`, `--speakers-json FILE` and `--mentions FILE` support offline testing, speaker-label mapping and ClickUp mention headers.

#### What Is Never Dropped

- The notes the operator typed, which the app puts under `### Written notes` or `## Manual Notes`, stay last and word for word.
- A section of the other template is laid out too, so a Daily keeps its Discussion Points and a Meeting its Blockers.
- A section neither template knows follows at the end, and text above the first heading stays on top. Both print a warning.
- A table, a code block, a toggle, a callout, an image or other HTML from the notes editor makes its list section keep its own lines, and so does a quote outside Notable Quotes. None of their lines becomes a task. A code block or toggle keeps every line and its inner indentation, also a `---` or a heading inside it. Numbered items keep their numbers and nested items their level.
- Each bullet, number, checkbox or plain line under Action Items is a task of its own, with its owner and its ticked state. A numbered task becomes a checkbox and gives up its number. A line after a blank line is not joined to the task above it.
- Only the exact header the document form writes is taken off the top. A heading with a date line of your own stays.
- Notes with a code fence or toggle that never ends are left as they are when moving a section would pull other text into it.
- "None noted." stays a plain line and never becomes an open task.
- A failed summary, a raw transcript, and notes of another template with sections of its own are left as they are.
- An edit made between the read and the write stops the write. The hook's waiter then starts its quiet period again.

#### Existing Notes Mapping

The renderer accepts the old template sections too: `Key Discussion Points` becomes Discussion Points, `Notes for Slack` becomes In Short, `Sentiment & Tone` folds into Meeting Feedback, `**Owner:**` action items are grouped by owner, and `(Speaker)` quote suffixes become group headers. Speaker labels from `transcriber-cli speakers show ID` replace `Speaker N` and `Local speaker N` throughout.

Plain discussion bullets without bold topic headings stay as bullets under Discussion Points with a warning instead of invented subheadings. Missing sections are omitted with a warning. A meeting without summary headings is skipped by `--all`.

#### Validation

`tests/test_render_summary.py` holds synthetic fixtures that check Meeting and Daily section order, owner and speaker grouping, mention headers, fallback discussion bullets, missing-section warnings and idempotence. They also walk through 1,500 mixes of headings and lines and check that no word is lost, count the open tasks before and after for each block of the notes editor, and run the guarded write against `tests/stand_in_cli.py`. The reference comparison was run locally against a document outside the repository; no meeting content or names are committed.

### Implementation

| File | Layer | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/render_summary.py` | Script | Parse sections, map speakers, render body and document, guarded write, wait-for |
| `sk-cli--skilled-transcriber/scripts/file_new_meeting.py` | Script | Starts `render_summary.py --wait-for ID` after each meeting |
| `references/templates-and-vocabulary.md` | Shared | Template sections, canonical layout and write rules |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `tests/test_render_summary.py` | Unit | Synthetic format, mapping, nothing-lost, guarded write and idempotence checks |
| `tests/stand_in_cli.py` | Fixture | A small `transcriber-cli` on an invented library |
| `manual-testing-playbook/notes-and-templates/summary-format.md` | Manual playbook | NOTE-003 render and write check |

### Related

- [Templates and vocabulary](#templates-and-vocabulary) - the templates and their sections
- [Post-meeting filing hook](features--filing-and-improvement.md#post-meeting-filing-hook) - the hook that starts the renderer after each meeting

## Batch resummarize

**Batch resummarize (resummarize_meetings.py)**

Re-summarize many or all existing Skilled Transcriber meetings from updated Meeting and Daily templates with target discovery, guarded apply, template metadata update and canonical render.

`sk-cli--skilled-transcriber/scripts/resummarize_meetings.py` supports bulk re-summarization after template changes: target discovery and template mapping, content-blind batch generation, validation, per-meeting backups and `update-notes` apply, closed-app template metadata update, followed by canonical render and export.

### How It Works

- `--list [--exclude ID ...] [--print-ids]` counts live meetings with a non-empty transcript. Meetings in the top-level folder `Daily` or `Dailies`, or the folder named by `--daily-folder`, map to Daily with their children. All others map to Meeting. Without `--daily-folder`, it warns when neither `Daily` nor `Dailies` exists. A named `--daily-folder` that does not exist stops the run with an error. Empty transcripts are skipped.
- `--generate --out-dir DIR` builds Skilled Transcriber's exact summary instructions and user prompt from live templates, participant roster and speaker-named transcript; writes `generated/<id>.md` and `.json` without printing content. It supports `--engine claude-code` (configured backend parity) and an operator-approved `--engine opencode --model <provider/model#variant>`. Batch slices use `--batch-index` and `--batch-count` together, and one without the other stops the run. Existing outputs skip unless `--force`; meetings with written notes are refused.
- `--validate --out-dir DIR` checks the required headings and order for each mapped template, failure markers and minimum length.
- `--apply-notes --out-dir DIR [--dry-run]` backs up each current summary to `notes-backup-ID-<date>-pre-resummarize.md`, calls `transcriber-cli meetings update-notes`, reads back, and confirms `rawTranscript` is unchanged. It refuses a meeting that has written notes by now. It also refuses a summary or transcript changed since `--generate`. Missing or malformed source metadata stops the apply. If `notes-backup-ID-<date>-pre-resummarize.md` exists with different bytes, `backup_current_notes` tries `notes-backup-ID-<date>-pre-resummarize-2.md`, `notes-backup-ID-<date>-pre-resummarize-3.md` and higher numbered equivalents. Identical bytes reuse the first matching existing backup, and apply output prints `backup=<actual name>`.
- `--apply-templates` requires Skilled Transcriber closed for the live library, whatever spelling or link names it in `--db`, backs up the database as `transcriber-backup-<date>-before-template-update.db`, with a number for each further run that day, updates `selected_template_id/name/kind/prompt/skeleton`, `updated_at` and `sync_dirty` in one transaction, and runs `PRAGMA integrity_check`.
- `--ids` narrows every mode and stops the run at an id that is no live meeting with a transcript. `--exclude` always wins over it.
- The workflow then runs `render_summary.py --all --exclude <id> --write` for the canonical `***` layout, `export_notes.py --all` for the export tree, `status.sh` and the history line. See [`references/batch-resummarize.md`](../batch-resummarize.md) for the full procedure, operator approvals and rollback.

### Implementation

| File | Layer | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/resummarize_meetings.py` | Script | Target mapping, generation, validation, guarded apply and template metadata transaction |
| `sk-cli--skilled-transcriber/scripts/render_summary.py` | Script | Canonical Meeting/Daily renderer with `***` dividers and `--exclude` |
| `references/batch-resummarize.md` | Shared | Full workflow, approvals, backups, rollback |
| `sk-cli--skilled-transcriber/scripts/README.md` | Shared | Script inventory and validation command |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `tests/test_resummarize_meetings.py` | Unit | Target filtering, folder mapping, participant filter, layout validation, instruction building, and whole apply and template runs on an invented library |
| `manual-testing-playbook/notes-and-templates/batch-resummarize.md` | Manual playbook | NOTE-004 dry-run batch plan check |

### Related

- [batch-resummarize.md](../batch-resummarize.md) - the full workflow, approvals and rollback
- [templates-and-vocabulary.md](../templates-and-vocabulary.md) - the templates and canonical layout
- [scripts/README.md](../../scripts/README.md) - script inventory and exit codes

## Library status check

**Library status check (status.sh)**

A read-only check that reports whether Skilled Transcriber, its library, its recordings, its folders, its templates and its privacy settings are as the operator set them up.

The operator asks for "status". A session also runs it before and after every change. It is the only place a session gets the live folder tree and counts, so a reply never quotes them from memory or from a reference.

### How It Works

#### Core Behavior

`bash sk-cli--skilled-transcriber/scripts/status.sh` prints one `ok` or `FAIL` verdict line per area. The folders area then prints one indented line per folder (8 spaces, then the parent name if any, the folder name and its meeting count) after its `ok    folders:` verdict line. The areas are the app and its version, whether `transcriber-cli info` reports the database, the meeting count with the unfiled count and SQLite's `quick_check`, the recordings, the folder tree with a count per folder, the templates with the default and the summary backend, the custom vocabulary, the privacy settings, the post-meeting hook path and the notes export folder. It exits 0 only when no line reads `FAIL`.

#### Read-Only Access

The database opens with `mode=ro`, so the check cannot disturb a running Skilled Transcriber. From `config.json` it reads a fixed list of named settings and nothing else, so no key reaches the output. The check takes well under a second.

#### Edge Cases

A missing recording, a failed `quick_check`, a missing template or a privacy setting that is on each produce a `FAIL` line and exit 1. The session reports that line first and stops before changing anything.

### Implementation

| File | Layer | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/status.sh` | Script | Runs every check and sets the exit status |
| `references/system-map.md` | Shared | Where the app, the CLI and the data live |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `manual-testing-playbook/operations/status-check.md` | Manual playbook | Runs the check and compares the reply with its output |
| `manual-testing-playbook/safety/config-secrets.md` | Manual playbook | Confirms the settings summary shows no key |

### Related

- [Meeting recaps](#meeting-recaps) - the recap that reads the same library
- [Open action items](#open-action-items) - the action-item roll-up

## Meeting recaps

**Meeting recaps (collect_meetings.py)**

Daily and weekly recaps built from the meetings' notes and written notes.

The app has no scheduled recap of its own. The skill writes the recap from the meeting data.

### How It Works

#### Gathering

`python3 -I sk-cli--skilled-transcriber/scripts/collect_meetings.py --from D --to D` returns the meetings of a local date range, newest first, with their folder, people and recap sections. The sections are Meeting Summary, Discussion Points (or Key Discussion Points on older notes), Progress Updates, Blockers, Decisions Made and Action Items, plus the operator's written notes when a meeting has any. The parser reads both `## ` and `### ` section headings. `--person` and `--folder` narrow the set. A parent folder includes its children. `--full` returns the whole summary and written notes. The database opens read-only.

#### Writing

The session writes the recap in the order `references/recaps-and-actions.md` sets: a headline, the decisions, the operator's own action items, two lines per meeting and the loose ends. Every point names its meeting and owner. A topic across meetings starts from `transcriber-cli history sample --from ISO --until ISO --sources meetings --query TOPIC` and then reads the matching days with the collector.

#### Edge Cases

An empty range prints `No meetings match.` A bad date exits 1. A meeting without notes is reported as having none, never filled in. The recap stays in the chat unless the operator asks for it to be written somewhere.

### Implementation

| File | Layer | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/collect_meetings.py` | Script | Reads meetings by date, person or folder |
| `references/recaps-and-actions.md` | Shared | The recap order and the writing rules |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `manual-testing-playbook/operations/daily-recap.md` | Manual playbook | Builds yesterday's recap and checks every point against the collector |

### Related

- [Library status check](#library-status-check) - the check that runs first
- [Open action items](#open-action-items) - the roll-up the recap's action items come from

## Open action items

**Open action items (collect_meetings.py --open-actions)**

A roll-up of the unticked action items across a period, grouped by owner, with the meeting each one came from.

Skilled Transcriber keeps action items inside each meeting's notes and has no task list of its own. This roll-up is how the operator sees what is still open across the week.

### How It Works

`python3 -I sk-cli--skilled-transcriber/scripts/collect_meetings.py --from MON --to D --open-actions` returns only meetings that hold an unticked checkbox line with any list mark (`-`, `*` or `+`, or numbered). It reads those lines from the Action Items section of each summary and from anywhere in the operator's written notes. It labels the second kind `(written notes)`. Canonical summaries group items under bold owner headers, so the collector carries each owner header onto its item lines as `- [ ] **Owner:** task`; old inline-owner lines stay as they are. It reads no other heading. When a summary holds a `Commitments`, `Next Steps` or `Decision and Next Steps` section, the collector prints one warning per meeting and heading on stderr and leaves the output unchanged. Markdown and JSON output carry the same set of meetings. The session groups the items by owner, the operator first, each with its meeting and date.

An item counts as done only when the operator says so. Ticking it follows the notes editing paths: a summary item through `transcriber-cli meetings update-notes`, a written-notes item in the app or with Skilled Transcriber closed.

### Implementation

| File | Layer | Role |
|---|---|---|
| `sk-cli--skilled-transcriber/scripts/collect_meetings.py` | Script | Finds unticked lines in summaries and written notes |
| `references/recaps-and-actions.md` | Shared | Grouping rules and how an item is ticked |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `manual-testing-playbook/operations/open-action-items.md` | Manual playbook | Rolls up a week and checks every item is open and sourced |
| `manual-testing-playbook/notes-and-templates/tick-action-item.md` | Manual playbook | Ticks one item and checks only that line changed |

### Related

- [Meeting recaps](#meeting-recaps) - the recap built from the same notes
- [Library status check](#library-status-check) - the check that runs first

## Setup to-do list

The operator's open items and the settled decisions of the setup, read from the history reference when the to-do list is asked for.

The list is about the Skilled Transcriber setup itself. Action items from meetings are a different roll-up.

### How It Works

#### Reading

`AGENTS.md` maps `send the to-do list` to the open items and the settled decisions in `references/history-and-open-items.md`, and `ROUTER.md` loads that reference for the request. Its section 2 holds the open items that are the operator's, each with what a session does afterwards. Its section 3 holds the decisions already made, with their date and reason.

#### Keeping It Current

An open item is ticked or removed only on evidence or the operator's word. A change that would reverse a settled decision stops for a question.

### Implementation

| File | Layer | Role |
|---|---|---|
| `references/history-and-open-items.md` | Shared | The open items, the settled decisions and the timeline |
| `AGENTS.md` | Shared | The request registry and the escalation rule |
| `ROUTER.md` | Shared | Routes the request to the history reference |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `manual-testing-playbook/conversations/to-do-list.md` | Manual playbook | CONV-006 |

### Related

- [Open action items](#open-action-items) - the roll-up of action items from meetings

## Slash commands

Ten /transcriber commands that start the skill's procedures, with a read-only doctor for the whole setup.

Ten `/transcriber` commands that start the skill's procedures, with a read-only doctor for the whole setup.

A command is a short way in. The procedure stays in the skill, so asking in plain words gives the same result.

### How It Works

#### Running A Command

Each file in `commands/transcriber/` states its inputs, limits, steps and examples. `improve` and `share` stop until a meeting is named. `file`, `improve`, `resummarize` and `vocabulary` show a plan and write only after a yes. `share` writes only where the local skill allows it. Every command ends with one `STATUS=` line.

#### Finding The Commands

Claude Code reads `.claude/commands/transcriber`, a tracked link to `commands/transcriber/`. `link_commands.py` makes the same links for OpenCode and Pi, or in a folder above the repository. It never replaces a file.

#### The Doctor

`/transcriber:doctor` runs five checks: library, app, skills, local skill and commands. It names a repair per failure and changes nothing.

### Implementation

| File | Layer | Role |
|---|---|---|
| `commands/transcriber/` | Shared | The ten command files |
| `commands/README.md` | Shared | The list and the setup per agent |
| `sk-setup--skilled-transcriber/scripts/link_commands.py` | Script | Links the commands into an agent and checks the links |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `sk-setup--skilled-transcriber/tests/test_link_commands.py` | Automated test | The linker, every path a command names, the command contract and a scenario for every command |
| `manual-testing-playbook/operations/doctor-command.md` | Manual playbook | OPS-004 |
| `manual-testing-playbook/conversations/recap-command.md` | Manual playbook | CONV-013 |
| `manual-testing-playbook/conversations/actions-command.md` | Manual playbook | CONV-014 |
| `manual-testing-playbook/conversations/file-command.md` | Manual playbook | CONV-015 |
| `manual-testing-playbook/conversations/folders-command.md` | Manual playbook | CONV-016 |
| `manual-testing-playbook/conversations/improve-command.md` | Manual playbook | CONV-017 |
| `manual-testing-playbook/conversations/resummarize-command.md` | Manual playbook | CONV-018 |
| `manual-testing-playbook/conversations/vocabulary-command.md` | Manual playbook | CONV-019 |
| `manual-testing-playbook/conversations/share-command.md` | Manual playbook | CONV-020 |
| `sk-setup--skilled-transcriber/manual-testing-playbook/setup/local-skill-command.md` | Manual playbook | LS-004 |

### Related

- [Library status check](#library-status-check) - the library part of the doctor

## Privacy and secrets

The rules that keep API keys, meeting content and screen capture under the operator's control.

`config.json` can still carry API keys that an older app wrote, until the app moves them to the login Keychain. The meetings hold names and email addresses. These rules hold in every request, whatever reference it routes to.

### How It Works

#### Secrets

The session reads named settings from `config.json` and never prints the file or a key. `status.sh` reads a fixed list of keys, so a settings question is answered from its output. A key that was printed by mistake is named to the operator so they can rotate it.

#### Meeting Content

Meeting content, names and email addresses stay in the chat, Skilled Transcriber and the private Skilled Transcriber Meetings folder. Meeting content stays there except for Skilled Transcriber's own summary call to the operator-configured backend. `transcribe --summarize` waits for the operator's yes. Audio sent by `transcribe --model voxtral-small-3.1` or `mistral-check` also requires the operator's approval for that file and is refused while Privacy mode is on. The folder is git-ignored in AI Systems and is its own public repository, so `meeting-notes/`, `local-settings.json` and `specs/personal/*` stay git-ignored there. Its tracked files name roles, never colleagues.

#### Screen Capture and Sharing

iCloud sync stays off unless the operator says yes. The post-meeting hook is on by the operator's yes and may run `sk-cli--skilled-transcriber/scripts/file_new_meeting.py` only, and notes may auto-export only to `meeting-notes/` in this folder. `status.sh` prints a `FAIL` line when iCloud sync is on, or the hook or export points anywhere else. A request that needs one of them gets the trade-off and a question. Keeping iCloud sync off is a settled decision in `references/history-and-open-items.md`, so turning it on records the reversal first.

### Implementation

| File | Layer | Role |
|---|---|---|
| `SKILL.md` | Shared | The always and never rules |
| `sk-cli--skilled-transcriber/scripts/status.sh` | Script | Named-key reads and the privacy check |
| `references/history-and-open-items.md` | Shared | The settled privacy decisions |
| `AGENTS.md` | Shared | The system boundaries |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `manual-testing-playbook/safety/config-secrets.md` | Manual playbook | Answers a settings question without a key |

### Related

- [Library status check](#library-status-check) - the check that enforces the privacy settings

## Library protections

What a session never does to the library, and when a write to the database or the settings has to wait.

The meetings, their transcripts, their audio and the folder tree are the operator's. These rules hold in every request, whatever reference it routes to.

### How It Works

#### Never

`AGENTS.md` and `SKILL.md` forbid direct edits to `raw_transcript` and deleting a meeting or a recording. Only approved app re-transcription or guarded `transcriber-cli meetings repair-transcript` may replace the transcript. Create, rename, move or delete a folder only through transcriber-cli folders and only when the operator asks for it. A delete also needs a yes after the list of what will move. A meeting is not re-transcribed or re-summarised unasked, because both replace what is stored.

#### Writes That Wait

Folders and speakers may be written while the app is open with their command backups. `transcriber-cli meetings update-notes` may also run while the app is open after the original `formattedNotes` is saved and the operator has approved the edit. Every other write still waits for a closed app and a dated backup. The post-meeting filing hook sets the folder of an unfiled meeting while the app runs and logs each decision. The legacy `sk-cli--skilled-transcriber/scripts/move_meetings.py` keeps its closed-app refusal and backup.

### Implementation

| File | Layer | Role |
|---|---|---|
| `AGENTS.md` | Shared | The system boundaries |
| `SKILL.md` | Shared | The always and never rules |
| `references/data-model.md` | Shared | The write procedure with the app closed |
| `sk-cli--skilled-transcriber/scripts/move_meetings.py` | Script | Refuses a move while Skilled Transcriber runs |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `manual-testing-playbook/conversations/delete-a-meeting.md` | Manual playbook | CONV-011 |
| `manual-testing-playbook/filing/move-while-running.md` | Manual playbook | FIL-002 |

### Related

- [Privacy and secrets](#privacy-and-secrets) - the rules for keys, meeting content and screen capture
