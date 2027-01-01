---
title: "MUE-274 -- Read and change app settings from the command line"
description: "This scenario checks the settings commands on an invented support folder, including changed-only listing, the yes rule, refusals, secret masking, a dated backup with the file mode kept and the open lane app relay."
version: 1.0.0.0
---

# MUE-274 -- Read and change app settings from the command line

---

## 1. OVERVIEW

This scenario checks the settings commands on invented data only. It proves that a changed-only list shows only differing rows, a set without `--yes` writes nothing, a set with `--yes` writes one key with a dated backup and reads it back, secrets print only as set, unsafe rows refuse with their place in Settings, and the open lane app applies a change and refuses a recording-sensitive one while it records.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Use a scratch support folder `S` with an invented settings file only. Never use the operator's settings, library or notification bus for a write. Every command carries `--support-dir "$S"`.
- The invented file holds `sound_enabled` false, `call_end_countdown_seconds` 10, an invented API key value, an invented hook path, one unknown key and `folder_order` [3, 1]. Its mode is 0644.
- For the relay steps the lane app is open on the scratch support folder. No meeting recording or model download runs, except step 12 which needs a synthetic recording in the lane app.

- Feature ID: MUE-274
- Feature Name: Read and change app settings from the command line
- Scenario Objective: Every read returns the invented values, refusals write nothing and print no secret, the closed write keeps every other key and the file mode, and the open lane app applies or refuses as Settings would.
- Exact Prompt: `I want to see and change plain app settings from the command line and see the change in the open app.`

### Exact Command Sequence

1. Run `transcriber-cli settings list --support-dir "$S"` and note the sections and the `sound` and `call_end_countdown_seconds` rows.
2. Run `transcriber-cli settings list --changed --json --support-dir "$S"` and note the shown count.
3. Run `transcriber-cli settings get sound --json --support-dir "$S"`.
4. Run `transcriber-cli settings get snd --support-dir "$S"` and read the error.
5. Run `transcriber-cli settings set call_end_countdown_seconds 15 --support-dir "$S"` and read `written`, `before` and `after`.
6. Run `transcriber-cli settings set call_end_countdown_seconds 99 --yes --support-dir "$S"` and read the error.
7. Run `transcriber-cli settings set openai_api_key on --yes --support-dir "$S"` and read the error. Search every output so far for the invented key value and the invented hook path.
8. Run `transcriber-cli settings set keep_dictation_sound off --yes --support-dir "$S"` and read the error.
9. Close the lane app. Run `transcriber-cli settings set call_end_countdown_seconds 15 --yes --support-dir "$S"`, then `transcriber-cli settings get call_end_countdown_seconds --support-dir "$S"`, then `transcriber-cli settings reset call_end_countdown_seconds --yes --support-dir "$S"`.
10. List the backup files beside the settings file and read the mode of the settings file and the unknown key and `folder_order` values.
11. Open the lane app on the scratch support folder. Run `transcriber-cli settings set sound on --yes --support-dir "$S"` and look at the open lane app at once.
12. Start a synthetic recording in the lane app. Run `transcriber-cli settings set call_end_countdown_seconds 15 --yes --support-dir "$S"` and read the error. Stop the recording.

### Expected Signals

- Step 1: sections stand in Settings order. `sound` reads off with default on. `call_end_countdown_seconds` reads 10 with default 30. The API key row and the hook path row read as set.
- Step 2: only `sound` and `call_end_countdown_seconds` stand changed. No secret value or invented path stands in the output.
- Step 3: `ok` is true. The row gives value off, default on, changed true and choices on and off.
- Step 4: exit 3 with `not_found`. The fix names `sound` among the nearest ids.
- Step 5: `written` is false, `before` is 10, `after` is 15 and `confirmationCommand` names the `--yes` call. The file still holds 10.
- Step 6: exit 4 with `invalid_input`. The fix names the choices 5, 10, 15, 20 and 30. The file still holds 10.
- Step 7: exit 4 with `invalid_input`. The fix sends the key to Settings. No output holds the invented key value or path.
- Step 8: exit 4 with `invalid_input`. The message says a shorter or off choice deletes dictation sound. The fix names Settings / Dictation.
- Step 9: the set prints `appliedThrough` config, `verified` true and a dated backup path. The get then reads 15. The reset prints before 15 and after 30 and writes 30.
- Step 10: two dated backups stand beside the file. The mode is still 0644. The unknown key and `folder_order` [3, 1] are unchanged.
- Step 11: the reply prints `appliedThrough` relay and `verified` true with no backup path. The open lane app shows sound on without a restart.
- Step 12: exit 4 with `invalid_input`. The message says the countdown cannot change while a meeting records. The value is unchanged.

### Evidence

The verdict and one line of reason. Copy no key value, path, meeting title or real settings value.

### Pass/Fail Criteria

- PASS when every read, refusal and write behaves as above, no secret or path is printed, backups are dated and the mode and unknown keys stay.
- FAIL when a dry print writes, a secret is printed or set, a refusal changes a value, a write beside the running app happens, or a recording-sensitive change lands while recording.

### Failure Triage

1. Confirm `S` names the scratch folder before any write.
2. Read `error.code` and `error.fix` and compare with `settings get`.
3. Keep every backup path in the evidence. Do not restore over the scratch file while the lane app is open.

---

## 3. TEST EXECUTION

- Run: do the numbered steps once in order on the scratch folder. Judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when the scratch folder or fixture is missing and name the blocker.
- Undo: close the lane app before restoring any scratch backup. Delete only the synthetic scratch folder afterwards.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and run rules |
| [Read and change app settings from the command line](../../feature-catalog/features--command-line-tools.md#read-and-change-app-settings-from-the-command-line) | Feature catalog entry with behavior, sources and tests |

---

## 5. SOURCE METADATA

- Group: Command line
- Playbook ID: MUE-274
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `command-line/settings.md`
