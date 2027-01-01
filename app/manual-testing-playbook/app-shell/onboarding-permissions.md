---
title: "MUE-192 -- Onboarding permission gate"
description: "This scenario checks the permission cards of the first-start checklist: the microphone card with Allow and Skip, the waiting and refused states, each permission row with its purpose and status, and a skipped step that keeps its card when opened again."
version: 1.1.0.0
---

# MUE-192 -- Onboarding permission gate

---

## 1. OVERVIEW

This scenario checks the permission steps of the checklist with the **Dictation** use case. Each permission stands in its own card under its row: Microphone step 2, Input Monitoring in the Dictation key step and Accessibility in Write in other apps. Each card lists its purpose, its status and an action, and a step can be skipped without finishing setup. The gate is the only thing standing between a new user and a dictation shortcut that silently does nothing.

---

## 2. SCENARIO CONTRACT

Needs: model-download, permission

Preconditions:
- Setup has not been finished on this Mac, so the checklist page still opens in place of the dashboard.
- Microphone access is not granted to this Skilled Transcriber copy yet, so macOS still shows its prompt from the microphone card.
- The transcription model on the first card of the model step is already on disk.
- No meeting is recording and no dictation is running.

- Feature ID: MUE-192
- Feature Name: Onboarding permission gate
- Scenario Objective: Grant the microphone permission inside its card and check that a skipped permission step keeps its card and stays out of the count.
- Exact Prompt: `I want to see how Skilled Transcriber asks for microphone access before it lets me continue setup.`

### Exact Command Sequence

1. Start Skilled Transcriber. Click **Change** beside **What you use it for**, click the **Dictation** card so that only **Dictation** is selected, then click **Done**.
2. Open the **Microphone** row and read the card.
3. Click **Allow microphone** and allow the one macOS prompt.
4. Read the card while the prompt is open and after it settles.
5. Open the **Dictation key** row and read **Input Monitoring**. Skip the step with **Skip for now**.
6. Open **Write in other apps** and read **Accessibility**. Leave it off.
7. Open **Try your voice** and read what the card says about the missing steps. Open the Dictation key step from its button.
8. Click **Skip test** in the practice card state that offers it, or **Finish setup later** in the top bar. Reopen setup from Settings, General, and open the Dictation key row again.
9. Refuse the microphone prompt in a second run on a spare account if one is available and read the refused card.

### Expected Signals

- Step 1: the list shows five steps for dictation alone.
- Step 2: the card shows **Record your voice**, the reason, **Allow microphone**, **Skip for now** and the line **When macOS asks for microphone access, choose Allow.**
- Step 3: a macOS dialog asks for microphone access.
- Step 4: the card waits while the prompt is open, then shows **Microphone access allowed**, the Microphone row turns done with that result, and the count rises by one. The next waiting step opens.
- Step 5: the Dictation key card shows **Input Monitoring** with **Notice your dictation shortcut in any app.**, **Off** and **Allow access**. **Skip for now** closes the card and the row says **Skipped**.
- Step 6: the Write in other apps card shows **Accessibility** with **Insert dictated text into other apps.** and its action.
- Step 7: **Try your voice** names the step that grants what the practice needs and its button opens that step.
- Step 8: the reopened Dictation key card is the same card as before, and the skipped mark still stands until the permission is granted.
- Step 9: a refused microphone shows the refused line in its card and **Open Settings** as its button.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when each card shows its purpose, status and action, the microphone card moves from waiting to allowed, a skipped step is not counted and keeps its card, and the practice card names the missing step instead of failing in silence.
- FAIL when a permission can be marked done without granting it, a skipped step counts as done, the refused state says nothing, or the practice test runs without the permissions it needs.

### Failure Triage

1. Check whether microphone access was already granted to this copy, because then the Microphone row is already done and no prompt appears.
2. Give the one second permission poll a moment before judging the row status.
3. Check that Skilled Transcriber is in front when the macOS prompt appears, because a prompt behind another window looks like missing access.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example microphone access is already granted to this copy, so the prompt never appears.
- Undo: Nothing to undo. The run leaves setup finished on this Mac, so use a spare macOS account when you need to run it again.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Onboarding permission gate](../../feature-catalog/features--app-shell-onboarding.md#onboarding-permission-gate) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: App shell
- Playbook ID: MUE-192
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `app-shell/onboarding-permissions.md`
