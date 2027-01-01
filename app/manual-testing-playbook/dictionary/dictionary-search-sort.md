---
title: "MUE-128 -- Dictionary search, sort and filters"
description: "This scenario checks Dictionary search, sort and filters for MUE-128: search text, a column header, the Sort page and a replacement filter narrow and reorder the grouped word list without changing the words, and the shared search bar tints matches and clears with one click."
version: 1.0.0.0
---

# MUE-128 -- Dictionary search, sort and filters

---

## 1. OVERVIEW

This scenario checks that the bar above the word list searches words and replacements, sorts the rows by a column header and filters by replacement. The two fixture words carry a replacement that holds `lantern`, so each control has something to show. No word, tag or setting of the user is changed.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Skilled Transcriber is installed and open.
- No dictionary word is spelled `Velmoor` or `Kestrelite` and no other word or replacement contains `lantern`.
- The Dictionary screen shows no active filter and the **All** category chip is chosen.

- Feature ID: MUE-128
- Feature Name: Dictionary search, sort and filters
- Scenario Objective: A search for `lantern` leaves the two fixture rows, a column header and the Sort page order them both ways and the replacement filter hides both until the filters are cleared, and the clear button empties the search field.
- Exact Prompt: `I want to narrow my dictionary to a few words and change the order they appear in.`

### Exact Command Sequence

1. Open Skilled Transcriber and click **Dictionary** in the sidebar.
2. Press Shift-Command-N, type `Velmoor` into the **New word** field, press Tab, type `lantern` into the **Write as** field and press Return.
3. Type `Kestrelite` into **New word**, which kept the caret, press Tab, type `lantern frame` into **Write as**, press Return and then Escape.
4. Type `lantern` into the search field at the top of the page.
5. Click the **Heard as** column header.
6. Click the **Heard as** column header again and confirm that VoiceOver announces the column and order.
7. Press Command-K, open **Show** with the arrow keys and Return, then choose **Plain words** and press Return.
8. Press Command-K and choose **Clear filters**.
9. Without the mouse, press Command-K, choose **Sort** with the arrow keys and Return, then choose **Word, Z to A** and press Return.
10. Type `lantern` into the search field, click the clear button at the right end of the field, then type `x`.

### Expected Signals

- Step 2: a row for `lantern` appears with `Velmoor` under **Heard as**.
- Step 3: a row for `lantern frame` appears with `Kestrelite` under **Heard as**.
- Step 4: only the two fixture rows remain and the foot counts two words. The word cells show the light highlight tint on `lantern` and `lantern frame`, the field shows only its caret with no focus ring, and a clear button sits at its right end.
- Step 5: `lantern frame` sits above `lantern`, **Heard as** shows an up arrow, and VoiceOver announces the sort by Heard as.
- Step 6: `lantern` sits above `lantern frame` and the arrow points down.
- Step 7: neither fixture row is shown, and the empty state reads **No words match “lantern”** with a **Show all words** button.
- Step 8: both fixture rows return, the search field still holds `lantern` and the order stays reversed.
- Step 9: the **Sort** page of Command-K shows the check on **Word, Z to A** and the Word header shows a down arrow.
- Step 10: the clear button empties the field and goes away, every row comes back, and the typed `x` lands in the field because the caret stayed there.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the search leaves exactly the two fixture rows, two clicks on one header order them in opposite ways, **Plain words** hides both and **Clear filters** brings the whole list back, and the **Sort** page of Command-K sorts without the mouse, and the clear button empties the field with the caret kept in it.
- FAIL when the search leaves a row without `lantern`, or both header clicks give the same order, or a fixture row survives **Plain words**, or **Clear filters** leaves the list narrowed, or the focused field draws a ring, or the clear button leaves text or takes the caret away.

### Failure Triage

1. Press Escape in the search field or click its clear button, then check that both fixture rows are still in the list before trying again.
2. Check that no other word or replacement holds `lantern`, which would keep that word in the search result.
3. Check that the **All** category chip is chosen and no filter chip stands in the page bar.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example a dictionary word already uses the spelling `Velmoor` and must stay.
- Undo: Press Escape in the search field to clear `x` (or click its clear button), click the `Velmoor` row, Command-click the `Kestrelite` row, click **Delete…** and confirm **Delete**.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Dictionary search, sort and filters](../../feature-catalog/features--dictionary-dictionary-screen.md#dictionary-search-sort-and-filters) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Dictionary
- Playbook ID: MUE-128
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `dictionary/dictionary-search-sort.md`
