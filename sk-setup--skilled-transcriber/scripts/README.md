---
title: "sk-setup scripts: Scaffolder, Check and Command Linker"
description: "Three small Python programs that make a private local skill, check it and link the slash commands into an agent."
trigger_phrases:
  - "local skill scripts"
  - "init local skill"
  - "link transcriber commands"
version: 1.0.0.0
---

# sk-setup scripts: Scaffolder, Check and Command Linker

---

## 1. OVERVIEW

`scripts/` holds the programs behind the setup skill. They need the Python that macOS ships and no package. None of them replaces a file that exists, and the check only reads.

---

## 2. KEY FILES

| File | What it does | Writes |
|---|---|---|
| [`init_local_skill.py`](./init_local_skill.py) | Makes `sk-local--skilled-transcriber/` from the templates and links its changelog | The new folder and one link |
| [`check_local_skill.py`](./check_local_skill.py) | Compares the private skill with git, its own files, the filing rules and the library | Nothing |
| [`link_commands.py`](./link_commands.py) | Links `commands/transcriber/` into the folder Claude Code, OpenCode or Pi reads | Links only |

```text
assets/templates/ ──▶ init_local_skill.py ──▶ sk-local--skilled-transcriber/
                              │                          │
                              │ git check                ▼
                              └───────────────▶ check_local_skill.py ◀── library, read-only

commands/transcriber/ ──▶ link_commands.py ──▶ the commands folder of an agent
```

`check_local_skill.py` imports the git check and the folder name from `init_local_skill.py`, so both always agree on what is private.

---

## 3. ENTRYPOINTS

Run from the repository root:

```bash
python3 -I sk-setup--skilled-transcriber/scripts/init_local_skill.py --dry-run
python3 -I sk-setup--skilled-transcriber/scripts/check_local_skill.py
python3 -I sk-setup--skilled-transcriber/scripts/link_commands.py --check
```

| Script | Options | Exit codes |
|---|---|---|
| `init_local_skill.py` | `--root DIR`, `--dry-run` | `0` written, `1` the folder exists or git would pick it up |
| `check_local_skill.py` | `--root DIR`, `--db PATH` | `0` no `FAIL` line, also without a local skill, `1` at least one |
| `link_commands.py` | `--runtime claude`, `opencode` or `pi`, `--check`, `--target DIR` | `0` no `FAIL` line, `1` at least one |

A wrong option exits `2`.

---

## 4. CODE STYLE

The files follow the Python rules of `sk-code-skilled`: a `COMPONENT` header, numbered sections, type hints and a docstring with `Args` and `Returns` on each public function. The [Python and shell rules](../../sk-code--skilled-transcriber/sk-code-app/references/python-and-shell.md) name what is special in this repository.

---

## 5. VALIDATION

```bash
python3 -m unittest discover -s sk-setup--skilled-transcriber/tests
```

Expected output: `OK`.

---

## 6. RELATED

- [Tests](../tests/README.md)
- [Templates](../assets/templates/README.md)
- [Setup skill](../README.md)
