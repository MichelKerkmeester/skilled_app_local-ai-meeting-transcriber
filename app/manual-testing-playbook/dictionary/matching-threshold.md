---
title: "MUE-124 -- Matching threshold"
description: "This scenario checks Matching threshold for MUE-124: a typed percentage is clamped to the range the threshold control offers"
version: 1.0.0.0
---

# MUE-124 -- Matching threshold

---

## 1. OVERVIEW

This scenario checks the Match cell of a heard form in the dictionary pane and the small panel behind it. Typed percentages above and below the range must each land on the nearest end of the range. The import message that reports adjusted thresholds is left out, because a dictionary exported by the app always holds values inside the range.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Skilled Transcriber is installed and open.
- No word in the dictionary is spelled `Kestrelite`.

- Feature ID: MUE-124
- Feature Name: Matching threshold
- Scenario Objective: A typed `99` lands on `95`, a typed `10` lands on `70` and the saved word shows the percentage that was kept.
- Exact Prompt: `I want to set how close a word has to be before my dictionary replaces it.`

### Exact Command Sequence

1. Click **Dictionary** in the sidebar.
2. Press Shift-Command-N, type `Kestrelite` into the **New word** field, press Return and then press Escape.
3. Click the `Kestrelite` row, then click **Edit** at the head of the pane.
4. Click the **Match** cell under the heard form `Kestrelite`, which reads `85%` and `Default`.
5. Type `99` into the field beside the **Match threshold** caption and press Return.
6. Type `10` into the same field and press Return.
7. Type `90` into the same field, press Return, click outside the panel and press Command-S.
8. Press Command-K, open **Threshold** and choose **Strict, above 85%** with Return.

### Expected Signals

- Step 3: the pane opens the edit with the written word `Kestrelite` and one heard form.
- Step 4: a panel opens under the cell with the **Match threshold** caption, a field reading `85`, a slider, the three presets **Loose 75**, **Default 85** and **Strict 95** with **Default 85** filled, and a line that says the arrow keys step by one.
- Step 5: the field shows `95` and the slider handle sits at the right end.
- Step 6: the field shows `70` and the slider handle sits at the left end.
- Step 7: the field shows `90`, and once the panel and edit close the pane facts read **Match 90% Strict**.
- Step 8: the `Kestrelite` row stays in the list, next to any word of yours with a threshold above 85%.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when typing `99` leaves `95` in the field, typing `10` leaves `70`, the saved word shows **Match 90% Strict** and the threshold filter keeps the row.
- FAIL when a typed percentage stays in the field above `95` or below `70`, the saved word carries a percentage outside that range or the filter hides the word.

### Failure Triage

1. Click **Edit** on the `Kestrelite` pane again, open its **Match** cell and check that its field matches the percent the cell shows. Press Escape after.
2. Open **Threshold** in Command-K, choose **Default, 85%** and check that the row disappears, then choose **Strict, above 85%** again.
3. Set the value with the slider instead of the field and check that the field and the form's **Match** cell keep the same whole percentage.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example a word spelled `Kestrelite` already exists and must stay.
- Undo: choose **Clear filters** from Command-K, then select the `Kestrelite` row, press Control-X and click **Delete** in the dialog.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Matching threshold](../../feature-catalog/features--dictionary-word-matching.md#matching-threshold) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Dictionary
- Playbook ID: MUE-124
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `dictionary/matching-threshold.md`
