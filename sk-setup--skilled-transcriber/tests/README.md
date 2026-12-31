---
title: "sk-setup tests: Local Skill and Commands"
description: "Tests for the scaffolder, the check, the command linker and the contract of the command files, on an invented library."
trigger_phrases:
  - "local skill tests"
  - "command linker tests"
version: 1.0.0.0
---

# sk-setup tests: Local Skill and Commands

---

## 1. OVERVIEW

`tests/` proves the three setup scripts from the outside. Each case starts a script as its own process in a temporary folder and reads its lines and exit code. No case opens your library or your private skill.

---

## 2. KEY FILES

| File | What it proves |
|---|---|
| [`test_local_skill.py`](./test_local_skill.py) | A fresh scaffold fails until it is filled. A filled one passes and stays out of git. A renamed folder, an old copy of the rules or a missing file is found |
| [`test_link_commands.py`](./test_link_commands.py) | Each agent gets every command, and a file of yours is kept. It also reads the command files: their paths exist, their form is right and each has a playbook scenario |

The library in `test_local_skill.py` has two folders and three meetings, all invented.

---

## 3. VALIDATION

Run from the repository root:

```bash
python3 -m unittest discover -s sk-setup--skilled-transcriber/tests
```

Expected output: `OK`. For one file, add `-p test_local_skill.py`.

A new command under `commands/transcriber/` needs a line in [the commands page](../../commands/README.md) and a playbook scenario, or this suite fails.

---

## 4. RELATED

- [Scripts](../scripts/README.md)
- [Setup skill](../README.md)
