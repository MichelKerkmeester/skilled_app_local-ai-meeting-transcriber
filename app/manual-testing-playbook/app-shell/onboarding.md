---
title: "MUE-191 -- Onboarding"
description: "This scenario checks the first-start checklist page: one page with the count and progress bar, seven steps for dictation and meetings, cards that open and reopen, the name and use choice behind Change, skip per step, Finish setup later, Close when all steps are done, and reopening setup from Settings."
version: 1.2.0.0
---

# MUE-191 -- Onboarding

---

## 1. OVERVIEW

This scenario checks the setup window a new user meets on the first launch: one checklist page in a resizable window, the title "Set up in three minutes", the count and progress bar, the "What you use it for" line with Change, and seven step rows for dictation and meetings. Each step opens in a card under its row. A step can be skipped and opened again. Finish setup later leaves setup at any point and keeps the done and skipped steps. A finished user reopens the same page from Settings, General, under "Set up again", and opening and closing it changes no setting by itself.

---

## 2. SCENARIO CONTRACT

Needs: model-download

Preconditions:
- Skilled Transcriber is installed and setup has not been finished on this Mac. Use a fresh install or a fresh macOS user account.
- The speech model `Parakeet Unified` is already on disk, so its card shows the ready state.
- No system permission is granted to this Skilled Transcriber copy yet.
- No meeting is recording and no dictation is running.

- Feature ID: MUE-191
- Feature Name: Onboarding
- Scenario Objective: See all of setup on one page, skip the microphone step, finish setup later, reopen setup from Settings and see the same marks, then finish every step and open Transcriber on the Meetings page.
- Exact Prompt: `I am starting Skilled Transcriber for the first time and want setup for meeting notes and dictation without granting every permission now.`

### Exact Command Sequence

1. Start Skilled Transcriber and look at the checklist page that opens.
2. Click **Change** beside **What you use it for**. Type `Captain Teasel` into **Your name**, click the **Meetings** card so that **Dictation** and **Meetings** are selected, then click **Done**.
3. Open the **Speech model** row and look at the two model cards and the download block.
4. Open the **Microphone** row. Click **Skip for now**.
5. Press **Finish setup later** in the top bar and look at the dashboard. Quit the app.
6. Start Skilled Transcriber again. Open Settings, General, and click **Open** beside **Set up again**. Check that the Speech model row is done and the Microphone row says Skipped.
7. Open the **Dictation key** row, look at the keyboard preview, press and release **Right Option**, then hold **Right Option** and say a sentence in the practice section below the recorder, then open each other row once.
8. Grant the microphone in its card, open **Try your voice**, read the sentence shown there aloud with no key held, pause after speaking and press **That works** when it is enabled, then grant the remaining permissions and allow calendar access so every row shows a check.
9. Click **Open Transcriber** and look at the window that opens. Reopen setup from Settings once more and close it with **Close** without changing a step.

### Expected Signals

- Step 1: a dark window opens on one page. The top bar shows the Transcriber mark and **Finish setup later**. The title reads **Set up in three minutes**, the count reads **0 of 5 done** with **Your audio and text go only to services you set up.** at the right, the bar is empty, and five rows follow for the default Dictation use case with circled numbers.
- Step 2: **Change** opens the name field and the four use cards. The **Dictation** and **Meetings** cards show selected. **Done** closes the editor and the list still shows seven steps.
- Step 3: the Speech model card shows **Parakeet Unified** and **Parakeet v3** with sizes and features, and the download block shows the ready state.
- Step 4: the Microphone card shows **Record your voice**, its reason, **Allow microphone**, **Skip for now** and the line about the macOS question. **Skip for now** closes the card, the Microphone row says **Skipped**, and the count does not rise for it.
- Step 5: the dashboard opens. Nothing asks for a permission on its own.
- Step 6: setup reopens on the same page. The Speech model row shows its check and result, the Microphone row says **Skipped**, and the count matches the done rows.
- Step 7: the Dictation key card shows the recorder panel, the enlarged key caps and the supported keys. Pressing **Right Option** fills its cap and names it.
- Step 8: rows turn done one by one as their permission or test succeeds. The voice test card shows the words while speaking, says Loud enough and That matches after a pause, and That works marks the row Voice test passed. Closing the card, skipping the step or closing the window stops the recording mark at once. The recording mark also stops at a match. Starting a meeting or a dictation stops the test too and the card names the owner instead of recording beside it. When every row shows a check, the title reads **You're ready**, the count reads **7 of 7 done**, the key at the right reads **Select a step to change it.**, and **Start meeting** and **Open Transcriber** stand under the list with the quick reference under them.
- Step 9: the dashboard opens on **Meetings**. Reopened setup closes with **Close** and no setting changes by itself.
- A speech model this Mac cannot run is dimmed while its reason stays red.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the page shows the title, count, bar and seven rows at once, Change opens the name and use cards, a skipped row says Skipped and is not counted, Finish setup later opens the dashboard and keeps the marks, setup reopens from Settings in the same state, and Open Transcriber ends on the **Meetings** page.
- FAIL when a step can only be reached in order, a skipped step counts as done, Finish setup later loses the marks, the window cannot be resized or closed, or reopening setup overwrites a setting the person did not change in a step.

### Failure Triage

1. Check that setup really was unfinished before step 1, because a finished setup opens the dashboard first and setup is then under Settings, General.
2. Read the count against the checks: only done rows count, and a skipped row never does.
3. Check whether the name field already held text, because a setup that was quit halfway saves the name before you type.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example setup is already finished on this Mac and the run needs the Settings entry instead of a first launch.
- Undo: Nothing to undo. The run leaves setup finished, so use a spare macOS account when you need to run it again.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Onboarding](../../feature-catalog/features--app-shell-onboarding.md#onboarding) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: App shell
- Playbook ID: MUE-191
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `app-shell/onboarding.md`
