---
title: "sk-code scripts: Routing Checks"
description: "Three read-only checks that show which rules a request loads and whether the TRANSCRIBER surface is found, plus the repin script that writes the pinned frontend copy."
trigger_phrases:
  - "transcriber routing checks"
  - "probe resource route"
version: 1.0.0.0
---

# sk-code scripts: Routing Checks

---

## 1. OVERVIEW

`scripts/` answers two questions: does Skilled see that a file or folder belongs to this app, and which rules does a request load? The three checks only read and print. `repin-frontend.sh` writes the pinned `sk-code-frontend/` copy and its pin file `frontend-pin.json`.

---

## 2. KEY FILES

| File | What it does | Needs |
|---|---|---|
| [`probe-resource-route.py`](./probe-resource-route.py) | Runs the router on one request and prints the intent and its files | Python 3 |
| [`detect-workspace-surface.cjs`](./detect-workspace-surface.cjs) | Prints the surface Skilled finds for a folder, or `null` | Node and `SKILLED_ROOT` |
| [`check-file-labels.cjs`](./check-file-labels.cjs) | Checks that each file in `file-labels.json` gets the labels it needs | Node and `SKILLED_ROOT` |
| [`file-labels.json`](./file-labels.json) | The cases of that check: a path and its labels | |
| [`repin-frontend.sh`](./repin-frontend.sh) | Rebuilds the pinned `../sk-code-frontend/` copy from the linked Skilled checkout and records the commit and its hash | Bash, Python 3, git and the `.skilled` link |
| [`frontend-pin.json`](./frontend-pin.json) | The recorded pin of that copy: source repository, source path, commit and hash | |

`SKILLED_ROOT` is the folder of your Skilled checkout.

---

## 3. ENTRYPOINTS

Run from the repository root:

```bash
python3 sk-code--skilled-transcriber/scripts/probe-resource-route.py "change the words on a button"
node sk-code--skilled-transcriber/scripts/detect-workspace-surface.cjs "$PWD"
node sk-code--skilled-transcriber/scripts/check-file-labels.cjs "$PWD"
bash sk-code--skilled-transcriber/scripts/repin-frontend.sh --check
```

The first prints `DESIGN_CHANGE` with the words recipe, the second `TRANSCRIBER` and the third a line per file with an empty `missing` list. The `--check` call prints the pinned commit and exits 0 when the copy matches the hash recorded in `frontend-pin.json`, or exits 1 when the copy differs.

The two Node checks exit `0` when all is well, `1` on a failure and `3` when they were skipped because Skilled was not found.

---

## 4. RELATED

- [Routing scenario](../manual-testing-playbook/routing/workspace-surface-routing.md)
- [`ROUTER.md`](../sk-code-app/ROUTER.md)
- [App skill](../sk-code-app/README.md)
