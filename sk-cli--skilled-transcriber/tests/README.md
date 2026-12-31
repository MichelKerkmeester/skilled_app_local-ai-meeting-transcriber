---
title: "sk-cli tests: Meeting Library Scripts"
description: "Tests for filing, export, summaries, recaps and custom words, on invented meetings and a stand-in for the command line."
trigger_phrases:
  - "meeting script tests"
  - "stand in transcriber-cli"
version: 1.0.0.0
---

# sk-cli tests: Meeting Library Scripts

---

## 1. OVERVIEW

`tests/` proves the scripts that read and write a meeting library. Every meeting, folder and name in it is invented. The tests make their own library in a temporary folder and never open the real one.

---

## 2. KEY FILES

| File | What it proves |
|---|---|
| [`test_file_new_meeting.py`](./test_file_new_meeting.py) | The filing rules, read from `local-settings.example.json`, in their order |
| [`test_export_notes.py`](./test_export_notes.py) | The note files follow the folders. A file is replaced or removed only when it is proven to be ours |
| [`test_export_footer.py`](./test_export_footer.py) | The export footer stands in the repository |
| [`test_render_summary.py`](./test_render_summary.py) | The fixed layout of a summary, and a write that stops when the notes changed |
| [`test_resummarize_meetings.py`](./test_resummarize_meetings.py) | Targets, templates, checks and backups when many summaries are made again |
| [`test_collect_meetings.py`](./test_collect_meetings.py) | The sections a recap reads |
| [`test_vocabulary.py`](./test_vocabulary.py) | The search for misheard words |
| [`stand_in_cli.py`](./stand_in_cli.py) | No test. A small `transcriber-cli` that answers from the invented library |

The stand-in copies only the answers the scripts read. It does not show how the real command line reports an error.

---

## 3. VALIDATION

Run from the repository root:

```bash
python3 -m unittest discover -s sk-cli--skilled-transcriber/tests
```

Expected output: `OK`. For one file, add `-p test_vocabulary.py`.

---

## 4. RELATED

- [Scripts](../scripts/README.md)
- [Meeting library skill](../README.md)
