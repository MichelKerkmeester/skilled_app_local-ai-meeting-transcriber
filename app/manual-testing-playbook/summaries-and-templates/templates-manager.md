---
title: "MUE-103 -- Templates manager"
description: "This scenario checks Templates manager for MUE-103: the Auto and starter notes read in the blocks workspace, a custom template gets its output layout from headings and the Insert placeholder menu, shows invented sample notes in the Example, duplicates, moves, sets default and deletes it."
version: 1.0.0.0
---

# MUE-103 -- Templates manager

---

## 1. OVERVIEW

The Templates page is the dedicated management page for meeting templates. Its caret menu opens the custom templates and the read-only starters, and it edits a template in a blocks workspace beside a live Example: the stored prompt is labelled **Instructions** and the stored skeleton **Output layout**, and the action bar carries the shared edit session with one Cancel and one Save. This scenario reads the Auto starter, creates one custom template from headings, inserts a placeholder with the Insert placeholder menu, reads its Example, duplicates it, moves it, sets it as default, checks that an unsaved edit survives a way out and deletes both copies again. A name match on import merges by name, so a file that already matches the saved templates changes nothing.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Skilled Transcriber is installed and open.
- The Templates page holds no custom template before step 1. Record `SKIP` otherwise, so ordering, deletion, default selection and the duplicate name stay deterministic.
- The default template is noted before step 12 so it can be restored.

- Feature ID: MUE-103
- Feature Name: Templates manager
- Scenario Objective: The page opens Auto and the starters read only and lists custom templates in the caret menu. A new custom template builds its output layout from level-two and level-three headings, takes placeholders at the cursor, shows a deterministic Example, duplicates with a unique name, moves within the custom templates, becomes the default and disappears again on delete.
- Exact Prompt: `I want to make my own structured meeting template on a Templates page and manage it there.`

### Exact Command Sequence

1. Click **Templates** under **Library** in the sidebar.
2. Open the caret menu beside the name in the page bar and choose **Auto** under **Starters**. Read the page.
3. Click **New template**.
4. Click the name in the page bar, replace **Untitled template** with `Orchard recap` and press Return.
5. Click the **Instructions** box and type `## Lantern Budget`, then a new line and `### Path Decision`.
6. Switch to **Text** in the page bar. In the callout under **Instructions**, click **Create layout from headings**.
7. Click at the end of the **Lantern Budget** heading in the **Output layout** document, press Return, then open **Insert placeholder** and choose **Summary**.
8. In the **Example** panel open the example source menu and choose **Customer call** and then **Planning session**. Switch to **Blocks** and back to **Text** and read the same stored words.
9. Press Command-S.
10. Open the caret menu beside the name and choose **Duplicate**. Keep the automatic unique name `Orchard recap Copy` and just press Command-S.
11. Open the caret menu, choose `Orchard recap` under **Your templates**, then open the caret menu again and choose **Move down**.
12. With `Orchard recap` open, switch on **Use for new meetings** in the page bar. Keep the switch staged as **Unsaved** until you press Command-S. Then open **Settings → Meetings** and verify **Default template** before continuing to step 13.
13. Click **Meetings** in the sidebar, press Command-K, choose **Meeting templates…**, then read that the **Templates** page opens again with the same templates in the caret menu.
14. Open `Orchard recap` from the caret menu, add ` Kept` to **Instructions**, click **Meetings** and then **Templates**, and read that the edit and **Unsaved** return without a question. Press Command-S.
15. Open the caret menu and choose **Delete…** for `Orchard recap`, then confirm **Delete**.
16. Open `Orchard recap Copy` from the caret menu and delete it the same way.

### Expected Signals

- Step 1: the action bar reads **Templates**. With no custom template the page shows **Create your first template** with a filled **New template**, and the action bar shows the same filled button. The page bar holds the **Select a template** caret menu and a New template button.
- Step 2: the action bar reads **Templates** with **Auto** as its context. The page shows the **Auto is the general fallback.** notice with "It does not choose a template for you.", the **Instructions** heading over the prompt, and the **Output layout** help "None. Auto uses the layout written in its instructions.". The workspace is read only and the cards show plain, with no grips. The **Use for new meetings** switch is on while Auto is the default.
- Step 3: the action bar shows one **Cancel** with Escape and a disabled **Save** with Command-S. The page bar holds the name **Untitled template**, the caret menu, **0 blocks**, the **Use for new meetings** switch, the **Blocks** and **Text** switch, Duplicate and New template. The blocks workspace shows the Instructions box, the cards and the Example. Escape before anything is typed closes the draft, as **Cancel** does. Click **New template** again to go on.
- Step 4: the page bar reads `Orchard recap` over the workspace.
- Step 5: the Instructions box holds the two heading lines.
- Step 6: a callout reads "Your instructions contain 2 headings." and names that the other section would keep the text you write under it, with **Create layout from headings** and **Keep instructions only**. The Example lists `Lantern Budget` and `Path Decision` as the sections the model is asked for. After the click the cards show the title, date and attendees lines and both headings at their own levels, and the callout disappears.
- Step 7: a **Summary** chip lands on the new line under **Lantern Budget**, at the cursor, not at the end of the layout. Command-Z removes it. The action bar reads **Templates** with a warning dot and **Unsaved**, and **Save** is filled.
- Step 8: the Example shows invented lines for `Customer call` and then `Planning session` without saving. Switching to **Blocks** and back to **Text** shows the same stored words, and the text view shows `## Lantern Budget` with `{{summary}}` under it.
- Step 9: the caret menu lists `Orchard recap` under **Your templates** and **Unsaved** leaves the action bar.
- Step 10: the second template keeps the automatic unique name `Orchard recap Copy` and shows the same layout and instructions.
- Step 11: `Orchard recap` sits below `Orchard recap Copy` in **Your templates**.
- Step 12: the switch is staged as **Unsaved** until Command-S. After Command-S **Settings → Meetings** shows `Orchard recap` as the **Default template**.
- Step 13: the **Templates** page opens again with the same templates in the caret menu.
- Step 14: the added word and **Unsaved** return when the page reopens, with no leave question. Command-S saves the edit and **Unsaved** leaves.
- Step 16: both custom templates leave the caret menu and the page shows **Create your first template**.
- With unsaved changes, choosing another template shows the inline **Leave this draft?** banner under the header naming the destination, with **Keep editing** and **Discard changes**. Escape and the header's **Cancel** keep editing, and either again discards the draft. **Save** and Command-S save the draft and close the banner.
- An unknown placeholder such as `{{owner}}` in the layout marks the error line, blocks **Save** and names the nearest allowed placeholder.
- Library page review: an unknown placeholder shows its notice with Remove line and a marked line, Save is disabled and the bar's **1 error** jumps to the line. The Example shows the reading-type sample notes card with the model input behind What is sent to the model. Under 900 points the Example folds behind the Example button. Under the width the least list and editor need together, the list folds away behind the name caret.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the Templates page opens Auto read only with the fallback note, the heading helper reads both heading levels, the Insert placeholder menu inserts at the cursor, the template saves and shows its Example with invented notes, the action bar shows one Cancel and one Save, duplicate names are unique, Move down changes the custom order, the default switch follows Settings, an unsaved edit survives a way out and deletes remove both custom templates
- FAIL when the Auto note is missing, Cancel shows twice, the helper drops a `###` heading, a placeholder appends at the end while the cursor sat elsewhere in the layout, **Save** accepts an unknown placeholder, a duplicate name appears, or a deleted template survives

### Failure Triage

1. Click **Meetings** in the sidebar, press Command-K, choose **Meeting templates…** and check that it opens the **Templates** page in the sidebar.
2. Reopen **New template** and check the **Output layout** document for a red error line and the bar's error count before saving.
3. Try Delete once more from the caret menu and read the confirmation alert.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example the Templates page does not open or **Custom** already contains a template.
- Undo: choose **Delete…** in the caret menu for each custom template and confirm **Delete**, then set the **Default template** row back to the name noted before step 12.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [`summaries-and-templates/templates-manager.md`](../../feature-catalog/summaries-and-templates/templates-manager.md) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Summaries and templates
- Playbook ID: MUE-103
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `summaries-and-templates/templates-manager.md`
