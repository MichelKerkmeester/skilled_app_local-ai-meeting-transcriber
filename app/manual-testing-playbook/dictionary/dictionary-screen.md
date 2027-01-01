---
title: "MUE-122 -- Dictionary screen"
description: "This scenario checks the Dictionary screen for MUE-122: adding two words in the insertion row, editing one word in its pane with a category and a tag, then sorting by a column heading, searching and filtering by category"
version: 1.1.0.0
---

# MUE-122 -- Dictionary screen

---

## 1. OVERVIEW

This scenario checks the **Dictionary** page. The page lists one row per written word. It shows the word, its category, its heard forms and its correction count. The pane beside the list shows the chosen word. That pane holds the edit of the word. The category chips and the column headings narrow and sort the list. The foot of the page reads the count of words and of corrections.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Skilled Transcriber is installed and open.
- No word in the dictionary is spelled `vel more` and no word is spelled `Kestrelite`.
- The **Dictionary suggestions** switch is off. You find it under **To review** and in Actions.

- Feature ID: MUE-122
- Feature Name: Dictionary screen
- Scenario Objective: Two words added in the insertion row stand as one row each. One of them gets a category and a tag in its pane. The headings sort the list. Search and a category chip each narrow it.
- Exact Prompt: `I want to sort and filter my dictionary so I can find one word quickly.`

### Exact Command Sequence

1. Click **Dictionary** in the sidebar.
2. Press Shift-Command-N, type `Kestrelite` into the **New word** field and press Return.
3. The **New word** field keeps the caret. Type `vel more`, press Tab, type `Velmoor` into the **Write as** field and press Return. Then press Escape.
4. Click the `Velmoor` row. Click **Edit** at the head of the pane. Click the `Product` chip under **Category**. Under the heard form `vel more`, click **Add tag**, type `lantern` into the tag field and click **Create tag “lantern”**. Then click **Save**.
5. Click the **Word** column heading.
6. Type `Kestr` into the search field at the top of the page.
7. Press Escape to clear the search field.
8. Click the `Product` chip in the page bar.

### Expected Signals

- Step 2: Shift-Command-N opens the insertion row above the words. The header reads "New word" with **Cancel** and **Save**. After Return a row for `Kestrelite` appears. It has no category and no heard form. Its correction count is 0. The insertion row is empty again with the caret in **New word**.
- Step 3: a second row for `Velmoor` appears. Its Heard as cell reads `vel more`. The foot of the page counts both new words in its total.
- Step 4: the pane follows the click. It shows `Velmoor`, the count of its corrections and the chip `vel more` under **Heard as**. After Save the row reads `Product` in the Category column. The pane shows the tag `lantern` under the form when you click the chip `vel more`.
- Step 5: the `Kestrelite` row stands above the `Velmoor` row. The **Word** heading shows a down arrow. A second click would reverse the order.
- Step 6: only the `Kestrelite` row is listed. The search field shows `Kestr`.
- Step 7: every word is listed again.
- Step 8: only the `Velmoor` row is listed. The `Product` chip is filled as the chosen one.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when both rows carry the text you typed, the `Velmoor` row carries the category `Product` and the tag `lantern` after the pane edit, and the heading sort, the search and the category chip each change the list as listed.
- FAIL when a row is missing after a step, a pane edit is lost when you save it, the foot counts a number that does not match the words, or the heading sort, the search or the category chip leaves the list unchanged.

### Failure Triage

1. Click the `All` chip or choose **Clear filters** in Actions, and check that both rows are listed again.
2. Quit and reopen Skilled Transcriber, open **Dictionary** and check that both rows and the `Product` category are still there.
3. Check that no other word in the dictionary carries the category `Product`, which would make the chip list more than one row.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example a word spelled `vel more` or `Kestrelite` already exists and must stay.
- Undo: click the `All` chip, click the `Kestrelite` row, then Command-click the `Velmoor` row, click **Delete…** and confirm **Delete**. Open Actions, open the **Sort** page and choose **Added, Newest first**.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Dictionary screen](../../feature-catalog/features--dictionary-dictionary-screen.md#dictionary-screen) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Dictionary
- Playbook ID: MUE-122
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `dictionary/dictionary-screen.md`
