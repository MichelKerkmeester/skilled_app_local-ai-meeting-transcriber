---
title: "sk-setup-skilled-transcriber"
description: "Teaches your agent your own colleagues, folders and meeting names in a private skill that never enters the public repository."
trigger_phrases:
  - "sk-setup-skilled-transcriber"
  - "local skill setup"
  - "private skill for my meetings"
version: 0.1.4.1
---

# sk-setup-skilled-transcriber

> Teach your agent your own colleagues, folders and meeting names, without putting them in a public repository.

You say "move the call with Robin to planning" and the agent knows who Robin is and which folder you mean. It learned that once, from your library and a few questions, and wrote it down in a place only you have.

---

## 1. OVERVIEW

### At a Glance

| Aspect | What you get |
|---|---|
| **Use it for** | Making, extending or checking a private skill for your own meetings |
| **Invoke with** | "Set up my local skill" or `/transcriber:local-skill` |
| **Works on** | Your Skilled Transcriber library and `local-settings.json` |
| **Produces** | The folder `sk-local--skilled-transcriber/`, which git ignores |

### What It Does

The skill looks in your library first, asks only what it cannot find there and writes the answers into a small skill of your own. From then on each session reads that skill right after the public one.

Without the folder everything works as before. Nothing in this repository depends on it.

### Why This Skill Exists

The public skills must work for everyone, so they cannot name your team. Your agent still needs those names to file a meeting or label a speaker. A private skill beside the public ones solves both: the steps are shared and the facts stay yours.

---

## 2. QUICK START

**Step 1: Ask for it.** Open your agent in this repository and say "set up my local skill". In Claude Code you can run `/transcriber:local-skill`.

**Step 2: Answer the questions.** They come in one message: nicknames and roles, recurring series, the form of a meeting name, where summaries may go and what must never leave the app.

**Step 3: Check the result.**

```bash
python3 -I sk-setup--skilled-transcriber/scripts/check_local_skill.py
```

Each line starts with `ok`, `note` or `FAIL`. A note is something to look at. The skill is ready when no line says `FAIL`.

### Build It By Hand

```bash
python3 -I sk-setup--skilled-transcriber/scripts/init_local_skill.py --dry-run
python3 -I sk-setup--skilled-transcriber/scripts/init_local_skill.py
```

The first command shows the files and writes nothing. The second writes them. Then replace each `{{PLACEHOLDER}}` with a fact and run the check.

---

## 3. HOW IT WORKS

```text
┌──────────────────────────────────┐
│ Look: folders, series and names  │
└────────────────┬─────────────────┘
                 ▼
┌──────────────────────────────────┐
│ Ask: only what is still unknown  │
└────────────────┬─────────────────┘
                 ▼
┌──────────────────────────────────┐
│ Write: templates become your     │
│ private skill                    │
└────────────────┬─────────────────┘
                 ▼
┌──────────────────────────────────┐
│ Check: git, files, rules and     │
│ folders against the library      │
└──────────────────────────────────┘
```

### What Goes Where

| Fact | Its place in the private skill |
|---|---|
| Names, nicknames, roles and regular guests | `references/people.md` |
| Folders, series and the form of a meeting name | `references/folders-and-names.md` |
| Where summaries may go and what stays out | `references/sharing.md` |
| Exceptions you decided, with their date | `references/decisions.md` |
| Which app folder belongs to which shared page | `assets/folder-map.json` |

Transcripts, recordings, email addresses and API keys never go in. The [contract](./references/local-skill-contract.md) has the full list.

### What Keeps It Private

- **Git must ignore it.** The scaffolder refuses to write when git would pick the folder up
- **Nothing is overwritten.** It also refuses when the folder is already there
- **No public file points into it.** A checkout without the folder has no broken link
- **A backup is your choice.** Git skips the folder, so nothing saves it for you. The setup offers a private repository and makes one only after your yes

---

## 4. COMMANDS IN OTHER AGENTS

Claude Code finds the `/transcriber` commands by itself. For another agent, make the links once:

```bash
python3 -I sk-setup--skilled-transcriber/scripts/link_commands.py --runtime opencode
```

Use `pi` for Pi. The script never replaces a file. `--check` shows the links and changes nothing.

---

## 5. TROUBLESHOOTING

| What you see | Why | Fix |
|---|---|---|
| `already exists` | You have a local skill | Edit it, or ask your agent to extend it |
| `git does not ignore` | The ignore rule is gone | Add `/sk-local--skilled-transcriber/` to `.gitignore` |
| `still has a {{PLACEHOLDER}}` | A fact is not filled in | Fill it in, or write `UNKNOWN` |
| `names 'X', and 0 folders have that name` | You renamed a folder | Change the rule in `local-settings.json` |
| `links to another folder, left alone` | Your commands folder belongs to another repository | Use `--target` with the folder you start your agent in |

---

## 6. WHAT IS IN THE PACKAGE

| Path | Holds |
|---|---|
| `references/` | The interview and the contract |
| [`assets/templates/`](./assets/templates/README.md) | The files a private skill starts from |
| [`scripts/`](./scripts/README.md) | The scaffolder, the check and the command linker |
| [`tests/`](./tests/README.md) | Their tests, on an invented library |
| `manual-testing-playbook/` | Scenarios with and without a private skill |
| `benchmark/` | Saved results of those scenarios |
| `changelog/` | One file per version |

---

## 7. RELATED DOCUMENTS

| Document | What it gives you |
|---|---|
| [Setup workflow](./references/setup-workflow.md) | Each question and each build step |
| [Local skill contract](./references/local-skill-contract.md) | What belongs in it and how it loads |
| [Commands](../commands/README.md) | All `/transcriber` commands |
| [Meeting library skill](../sk-cli--skilled-transcriber/README.md) | The public skill that uses your facts |
| [`SKILL.md`](./SKILL.md) | The instructions an agent follows |
