---
title: "MUE-020 -- Models page"
description: "This scenario checks Models page for MUE-020: the four job cards with their stored models, tables, scores and effect lines, then one searchable list grouped by category under All models, a fixed status column and setting chips per row, a language change from the row and the selected model's actions in the pane, on Return and in Command K. It also checks idle release and the next model load."
version: 1.2.0.0
---

# MUE-020 -- Models page

---

## 1. OVERVIEW

This scenario checks the screen where a model is installed, compared and chosen. It reads the four job cards, opens another card, reads the scores line in the pane and goes to All models. It then searches and scopes the one list, reads the fixed status column and setting chips, changes the Language chip from the row, changes a variant in the pane, opens the Command K panel and opens one delete confirmation to see that it asks before it removes anything. The category headings use the prominent shared form, with larger semibold primary ink and a hairline above every section but the first. Each heading and its rule stay with the first row in a short list. The "Unavailable on this Mac" group appears only when a model installed for a newer macOS runs on an older one, which you cannot create from the app, so the scenario leaves that group alone. It also opens the comparison of two models on one minute of a saved recording from the Meetings card and returns with Escape. The last steps leave the app quiet long enough for idle release and check that dictation and a meeting load their models again.

---

## 2. SCENARIO CONTRACT

Needs: recording, model-download, permission

Preconditions:
- Skilled Transcriber is installed and open on macOS 15 or later.
- Parakeet Unified is the active dictation model and it is downloaded.
- Whisper Small Multilingual is downloaded and Parakeet v3 is not downloaded.
- **Bodhan Core** is not downloaded on this Mac.
- No model download and no model delete is running.
- A finished meeting with a saved recording stands in the library and two models that can transcribe meetings are downloaded.
- Skilled Transcriber has Microphone, System Audio and Accessibility access.
- The downloaded live caption, voice detection and speaker models needed by your normal meeting setup are available.
- You know your dictation shortcut and can leave the app untouched for a little over thirty minutes.

- Feature ID: MUE-020
- Feature Name: Models page
- Scenario Objective: The four job cards name their stored models and only one card stands open, a table row shows its maker and place with its one action, the pane says what a switch changes beside the scores or their absence, the prominent category headings and their rules stay with the first rows in the full list, the list finds and scopes models, the status column and setting chips line up, the Language chip changes and restores the setting from the row, the pane changes a variant, Return and Command K run the selected model's actions and a delete asks for confirmation before it removes a downloaded model. Idle release keeps the downloaded status and the next dictation and meeting load their models again.
- Exact Prompt: `I want to see the models Skilled Transcriber offers, find one, and check what I can do with each from the list.`

### Exact Command Sequence

1. Press Command-comma, click the **Models** tab in the Settings page's section navigation, and read the four job cards.
2. Click the **Dictation** card, read its table and its pane, then open the **Meetings** card again and click the **Parakeet** row.
3. Read the pane scores and the line under them, then press **All models** in the page bar, open the category chip and choose **All categories**.
4. Read the list, then type `whisper` in **Search settings and models…**.
5. Clear the search, open the category chip and choose **Cleanup**, then choose **All categories** again.
6. Read the **Transcription** rows: the fixed status column before each logo, the model name, the Language, Precision or Output value chips after the name where the model exposes them and the size at the right edge.
7. Click the **Parakeet** row and note the current value shown on the **Whisper** row's **Language** chip.
8. Click the **Language** chip on the **Whisper** row without selecting the row, and choose **English** in the Menu panel that opens at the chip.
9. Click the same **Language** chip and choose the value you noted in step 7.
10. Click the **Parakeet** row, open the **Variant** menu in the pane, read its entries, then choose **Parakeet v3**.
11. Choose **Parakeet Unified** in the **Variant** menu again.
12. Click the **Whisper** row and press Command K.
13. In the panel choose **Delete…**, then click **Cancel** in the alert.
14. Click the **Bodhan Core** row and read the **Precision** label and the **Download** button in the pane.
15. Click the **Parakeet** row and read the active dictation model's status. Leave the app untouched for a little over thirty minutes, with no dictation, meeting or import.
16. Read the active dictation model's status again.
17. Open TextEdit, click in a new document, hold the dictation shortcut and say `We keep the Kestrelite frames.` Then release and read the inserted text.
18. Press Command-N to start a meeting with live text, read `The north path has no power.` aloud, click **Stop** and wait for the meeting to finish.
19. Read the app's log lines for the idle release and the models loading again, without any transcript content.
20. Pull the details pane edge wider and narrower, then double click it to reset it, and narrow the window until the pane replaces the list.
21. Open the **Meetings** card and click **Compare two on my recording**.
22. Read the player title, the minute label and both columns. Click **Play** in the player, then press the Right arrow twice and the Left arrow once, then pause.
23. Click **Other minute** and read the minute label that follows.
24. Open the right column model menu, read its models, then press Escape.
25. Read the effect line under the columns, then click **Use** for meetings of the right column.
26. Click **Use** for meetings of the left column to restore the old model, then press Escape.

### Expected Signals

- Step 1: the Settings page shows the **Models** tab with the **Models** page bar over the four job cards. Only **Meetings** stands open, with its stored model at the right of its card. The other cards read **Closed** to VoiceOver and name their stored models.
- Step 2: only the **Dictation** card stands open while it is chosen, with its rows under the Model column, the Speed column once a visible model has a measured speed, the Accuracy column where a published figure stands, and For dictation. Opening **Meetings** again closes **Dictation**, and clicking the **Parakeet** row shows **Parakeet** in the pane.
- Step 3: the pane facts stand in two columns. Parakeet reads **Downloaded** under **Status** and **Dictation** under **Used for**. The pane scores read **Not measured yet** with the runs so far while no speed stands, and **No published figure known** while no record stands. The line that says what switching to Parakeet changes stands directly over **Use for meetings** and **Delete** side by side at the foot of the pane. **All models** then shows the list with **All categories** selected.
- Step 4: only rows with Whisper in their name or description remain.
- Step 5: only the **Cleanup** group shows, then every group again.
- Step 6: the list shows **Transcription**, **Live meetings**, **Cleanup** and **Quill** headings in larger semibold primary ink. A hairline stands above every heading but the first, and each heading and its rule stay with the first row in a short list. Every status word shares one column before the logo, every logo and name starts at one x, the **Language**, **Precision** or **Output** chip follows the name where the model exposes one and the size sits at the right edge. The **Parakeet** row reads **Active** in green and the **Whisper** row reads **Downloaded**.
- Step 7: the pane shows **Parakeet** and you have noted the current **Whisper** language value.
- Step 8: the menu opens at the chip with the value you noted in step 7 checked. The **Whisper** row's **Language** chip reads **English**, the pane still shows **Parakeet** because the chip click did not select or open the row and the row keeps its place.
- Step 9: the **Whisper** row's **Language** chip reads the value you noted in step 7.
- Step 10: the menu lists **Parakeet Unified**, **Parakeet v3**, **Parakeet Redux** and **Parakeet v2**. The pane changes to the **Parakeet v3** size and reads **Not downloaded**, and the action bar names **Download** with the Return key. The row still reads **Active**, because it names the variant in use.
- Step 11: the pane reads **Active** again.
- Step 12: the pane shows **Whisper** with **Set active** and **Delete**, and the panel lists **Set active**, **Delete…**, **Choose variant…**, **Ask about meetings** (Command J), **Show category…** and **Check for model updates**.
- Step 13: an alert appears with **Delete** and **Cancel**. **Cancel** closes it and the **Whisper** row still reads **Downloaded**.
- Step 14: **Precision** sits on its own line under **Language**, in the same label column, and **Download** is the same height as the pane's other controls.
- Step 15: the active downloaded model reads **Active** or **Downloaded** before the quiet wait.
- Step 16: the status still reads **Active** or **Downloaded**, never **Not downloaded**, because idle release removes no file.
- Step 17: the microphone starts at once and the text can follow a few seconds later while the model loads again. The insertion matches the short sentence, with no word missing from the start.
- Step 18: live text, voice detection and speaker names work as before because the meeting start loads its helpers again.
- Step 19: one line reports the idle release and one reports the models loading again, without any transcript content.
- Step 20: the pane and the list follow the pointer while pulled and keep the width after the release and after a restart. A double click returns the pane to its fluid width. A wider pane that would take the list under its least width replaces the list instead.
- Step 21: the comparison opens over the job cards with **Back to models** in the page bar. The player names the newest meeting with a saved recording and its first minute with speech. Both columns name downloaded models of this Mac and the left column reads **In use for Meetings**.
- Step 22: the minute plays and pauses. The side arrows move inside the minute. Words that differ stand marked in both columns with their seconds and counts under them.
- Step 23: the label names the next minute with speech and both columns transcribe it again.
- Step 24: the menu lists the downloaded models that can transcribe meetings, without hosted models and without the model of the left column. Escape closes the menu and the page stays.
- Step 25: the effect line says what the switch changes. After **Use**, the right column reads **In use for Meetings** and the left button reads **Use** for meetings.
- Step 26: the old model reads **In use for Meetings** again. Escape returns to the job cards.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the four job cards name their stored models with one card open at a time, the pane scores say Not measured yet and No published figure known while nothing stands behind a bar, the prominent headings and their rules stay with the first rows, the search and the category menu narrow the list, the status column and chips line up, the **Language** chip changes and restores the setting from the row, the **Parakeet** variant menu lists its four variants, the **Precision** label sits on its own line under **Language** with a matching **Download** button, the panel offers the **Whisper** actions and cancelling the delete confirmation leaves the row unchanged. The comparison plays one minute, marks differing words in both columns with their seconds and counts, offers no hosted model in its menus, changes Meetings only on Use and returns on Escape. A model, meeting or minute choice made while a pass runs restarts over the new choice with the old texts gone at once, a meeting or dictation start leaves both columns stopped with Run again, and a busy transcription stands as a notice with Try again over the player and columns. The downloaded status survives idle release and the next dictation and meeting reload their models without losing the opening word.
- FAIL when a category shows no rows, a chip click selects or opens the model, the Language chip does not read back or restore the noted value, a selected model offers no action at all or the precision label wraps or leaves its row. It also fails when **Cancel** removes the model, a downloaded model reads **Not downloaded** after idle release, the first dictation loses its opening word or the meeting helpers do not load again.

### Failure Triage

1. Check that no download or delete is already running, then open **Models** again.
2. Quit and reopen Skilled Transcriber and read the same card once more.
3. Check whether the **Whisper** pane shows a failure line in place of its buttons.
4. For an idle-release failure, check that the quiet wait had no dictation, meeting or import and that no audio session was running when the wait ended.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example only one dictation model is downloaded, a required permission is missing or you cannot leave the app quiet for the idle-release wait.
- Undo: step 19 restores the meeting model from the comparison. If the run stops after step 18, press **Use** for meetings on the other column yourself. Step 9 restores the **Whisper** language value noted in step 7. If the run stops after step 8, choose that noted value yourself. Delete the new dictation and the fixture meeting and recording and any export they produced. The other steps open menus and cancel a confirmation without changing a file.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [`transcription-models/models-page.md`](../../feature-catalog/transcription-models/models-page.md) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Transcription models
- Playbook ID: MUE-020
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `transcription-models/models-page.md`
