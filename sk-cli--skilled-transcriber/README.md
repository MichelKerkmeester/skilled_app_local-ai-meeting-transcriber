---
title: "sk-cli-skilled-transcriber"
description: "Turns a Skilled Transcriber meeting library into recaps, open action items and tidy folders, with a backup before each write."
trigger_phrases:
  - "sk-cli-skilled-transcriber"
  - "meeting library skill"
  - "transcriber skill readme"
version: 0.1.20.1
---

# sk-cli-skilled-transcriber

> Ask your agent what was decided, what is still open and where a meeting belongs. It answers from your own meetings.

**[Quick Start](#2-quick-start)** · [What You Can Ask](#3-what-you-can-ask) · [How It Works](#4-how-it-works) · [Safety](#5-what-keeps-your-meetings-safe) · [Troubleshooting](#6-troubleshooting)

You come out of a day with five calls. Ask for a recap and you get the decisions first, then who owes what, each with the meeting it came from. New meetings already stand in the right folder, because your own rules put them there.

---

## 1. OVERVIEW

### At a Glance

| Aspect | What you get |
|---|---|
| **Use it for** | Recaps, action items, filing, better notes and questions across all your meetings |
| **Invoke with** | Plain words such as "weekly recap", or one of the `/transcriber:*` commands |
| **Works on** | The library of the Skilled Transcriber app on this Mac |
| **Produces** | Answers in the chat, filed meetings, improved notes and an optional folder of note files |

### What It Does

The app records and transcribes. This skill does the work afterwards. It reads the library through `transcriber-cli`, the command line that ships inside the app, and follows your own filing rules, templates and custom words.

It does not record, join or stop a meeting. You do that in the app.

### Why This Skill Exists

A long list of transcripts is hard to use. The answer you need is spread over several meetings, names are misheard and folders fill up at random. A general agent can read the text, but it does not know your folders and could overwrite a note. This skill gives it a map of the library, a fixed way to write and clear limits.

---

## 2. QUICK START

You need a Mac with Skilled Transcriber installed and at least one meeting in it. Python 3 and SQLite come with macOS.

**Step 1: Check the setup.** Run this from the repository root. It only reads.

```bash
bash sk-cli--skilled-transcriber/scripts/status.sh
```

Each area prints one `ok` or `FAIL` line. A good setup has no `FAIL` line and exits 0.

**Step 2: Ask something.** Open your agent in this repository and say:

```text
Give me a recap of today
```

You get the decisions first, then the open items with their owners.

**Step 3: Teach it your names.** Run `/transcriber:local-skill` once. It keeps your colleagues, folders and meeting names in a private skill that git ignores.

---

## 3. WHAT YOU CAN ASK

| You say | You get | Command |
|---|---|---|
| "Weekly recap" | Decisions, progress and open points of the week | `/transcriber:recap` |
| "What is open for me?" | Action items per owner, each with its meeting | `/transcriber:actions` |
| "File my new meetings" | Each meeting in the folder your rules name | `/transcriber:file` |
| "Review my folder structure" | A proposal, with nothing moved before your yes | `/transcriber:folders` |
| "Check this meeting" | Better speaker names, words and summary | `/transcriber:improve` |
| "Redo all summaries with the new template" | New summaries, checked and backed up | `/transcriber:resummarize` |
| "It keeps writing this name wrong" | The misheard forms and a custom word | `/transcriber:vocabulary` |
| "Is my setup all right?" | A check of every part, with each repair named | `/transcriber:doctor` |

The [commands page](../commands/README.md) lists all ten and shows how to use them in OpenCode and Pi.

### Work That Runs By Itself

The app can start `file_new_meeting.py` after each meeting. It files the meeting by your rules and writes down why. When no rule decides, it leaves the meeting where it is. It then starts two helpers: one renders the summary in the fixed layout, the other puts the exported note in the matching folder.

---

## 4. HOW IT WORKS

```text
┌──────────────────────────────────┐
│ Your question or a command       │
└────────────────┬─────────────────┘
                 ▼
┌──────────────────────────────────┐
│ ROUTER.md picks one or two guides│
└────────────────┬─────────────────┘
                 ▼
┌──────────────────────────────────┐
│ Read: transcriber-cli and the    │
│ digest script                    │
└────────────────┬─────────────────┘
                 ▼
┌──────────────────────────────────┐
│ Write, only when asked: backup,  │
│ change, read back                │
└────────────────┬─────────────────┘
                 ▼
┌──────────────────────────────────┐
│ Answer, with the meeting of each │
│ point                            │
└──────────────────────────────────┘
```

A session loads the map of the library first, then only the guide your question needs. A recap never loads the database guide, so answers stay quick.

### Filing Rules

Your rules stand in `local-settings.json` at the repository root. Each rule names a folder and what the title must hold. The first rule that fits wins. [`local-settings.example.json`](./local-settings.example.json) shows ten rules with invented names, and [filing](./references/filing.md) explains the order.

---

## 5. WHAT KEEPS YOUR MEETINGS SAFE

- **Reading changes nothing.** Recaps, lists and checks only read
- **A write has a way back.** The old notes or a dated copy of the library are saved first, and the change is read back
- **Nothing is thrown away.** The skill never deletes a meeting or a recording
- **Folders are yours.** It makes, renames or moves one only when you ask. A delete also needs your yes after the list of what will move
- **Do not share means just that.** A marked meeting stays out of each export and recap. Only you remove the mark, in the app
- **Keys stay hidden.** The settings file is never printed

⚠️ This skill can send meeting content out in two cases. A summary goes to the provider you chose in the app, which can be a remote one. Audio goes to a hosted model only after your yes for that file. Privacy mode refuses the second one always.

The complete rules are in [`SKILL.md`](./SKILL.md).

---

## 6. TROUBLESHOOTING

| What you see | Why | Fix |
|---|---|---|
| A `FAIL` line in the status check | One part of the setup is missing or changed | Run `/transcriber:doctor`, which names each repair |
| A new meeting is not filed | No rule fits its title | Ask to file it, or add a rule with `/transcriber:local-skill` |
| A filing rule stopped working | You renamed the folder it names | Change the name in `local-settings.json` |
| A write refuses to start | That write needs a closed app | Quit Skilled Transcriber and run it again |
| A meeting is missing from a recap | It is marked Do not share | Nothing to repair. The recap says how many it left out |

---

## 7. WHAT IS IN THE PACKAGE

| Path | Holds |
|---|---|
| `references/` | The guides: library map, filing, recaps, templates, command line and data model |
| [`scripts/`](./scripts/README.md) | The programs behind the status check, digest, filing, export and summaries |
| [`tests/`](./tests/README.md) | Their tests, on invented meetings |
| [`assets/`](./assets/README.md) | Saved templates, custom words and recording settings, to restore after a reset |
| `references/feature-catalog/feature-catalog.md` | The feature index, with one category file per group |
| `manual-testing-playbook/` | A scenario for each feature that a person or agent can run |
| `manual-testing-playbook/z_benchmark/` | Saved results of those runs |
| `changelog/` | One file per version |

---

## 8. VERIFICATION

```bash
python3 -m unittest discover -s sk-cli--skilled-transcriber/tests
```

It ends with `OK`. The tests never open your real library.

---

## 9. RELATED DOCUMENTS

| Document | What it gives you |
|---|---|
| [User guide](./references/user-guide.md) | Daily use, step by step |
| [Command line reference](./references/cli-capabilities.md) | Each `transcriber-cli` command |
| [Improving meetings](./references/improving-meetings.md) | Speaker names, transcripts and model choice |
| [`SKILL.md`](./SKILL.md) | The instructions an agent follows |
| [Local skill setup](../sk-setup--skilled-transcriber/README.md) | Your own names and folders, kept private |
| [App code skill](../sk-code--skilled-transcriber/README.md) | For changes to the app itself |
