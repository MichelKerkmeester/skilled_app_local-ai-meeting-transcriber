---
title: "MUE-203 -- App data and downloaded models"
description: "This scenario checks App data and downloaded models for MUE-203: the Sync and storage section of Settings measures the app data and the downloaded models and gives each category its own row"
version: 1.0.0.0
---

# MUE-203 -- App data and downloaded models

---

## 1. OVERVIEW

This scenario checks that the "Sync and storage" section of Settings measures the app data and the downloaded models and gives each category its own row. The section is the only place a user can see what on disk belongs to the app, so a stalled total hides real usage.

---

## 2. SCENARIO CONTRACT

Needs: model-download

Preconditions:
- Skilled Transcriber is installed and its dashboard window is open.
- At least one local model is downloaded from the Models page.

- Feature ID: MUE-203
- Feature Name: App data and downloaded models
- Scenario Objective: The "Sync and storage" section shows a total size, one row per category and a named list of the downloaded models.
- Exact Prompt: `I want to see how much disk space Skilled Transcriber and its downloaded models use.`

### Exact Command Sequence

1. Click **Settings** in the sidebar.
2. Choose the **General** tab in the Settings page's section navigation.
3. Scroll down to the "Sync and storage" section, wait until the size stops reading `Calculating…`, then click the **App data and downloaded models** row.
4. Count the category rows that sit under the colored bar.
5. Click the **Downloaded models** row.
6. Click the refresh button whose help text reads **Refresh storage usage**.

### Expected Signals

- Step 1: the Settings page opens on the tab it showed last, with its section navigation (the side list, or one section menu below 1024 points).
- Step 2: the **General** pane shows the **When the app starts** heading, then the "Sync and storage" section with the **App data and downloaded models** row.
- Step 3: the **App data and downloaded models** row shows a size such as `2.4 GB` on its right. Once the row is open, a colored bar and the category rows show under it.
- Step 4: six rows show, each with its own size. The line under them reads **Includes shared model caches**.
- Step 5: the row opens and lists each downloaded model by name with its size.
- Step 6: a small spinner shows beside the size and the numbers are measured again.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when a total size shows, all six category rows carry a size and the model row opens into a named list
- FAIL when the total stays on `Calculating…` after a refresh, a category row is missing or the model row does not open while a model is on disk

### Failure Triage

1. Click the refresh button whose help text reads **Refresh storage usage** and wait ten seconds.
2. Quit and reopen Skilled Transcriber, then open the "Sync and storage" section again.
3. Open the Models page and check that one model shows as downloaded.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no local model is downloaded and the model row has nothing to list.
- Undo: Nothing to undo. The section only reads sizes.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [App data and downloaded models](../../feature-catalog/features--app-shell-preferences.md#app-data-and-downloaded-models) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: App shell
- Playbook ID: MUE-203
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `app-shell/storage-usage.md`
