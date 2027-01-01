---
title: "MUE-275 -- Hide the recording window"
description: "This scenario checks Hide the recording window for MUE-275: the window becomes a small dot, the dot opens the card and the next meeting follows the setting."
version: 1.0.0.0
---

# MUE-275 -- Hide the recording window

---

## 1. OVERVIEW

This scenario checks that the floating recording window can be hidden during a meeting and comes back. It matters because the window can cover what the user reads, and a hidden recording must still be seen and stopped.

---

## 2. SCENARIO CONTRACT

Needs: recording, model-download, permission

Preconditions:
- Skilled Transcriber is installed and open.
- A meeting transcription model is downloaded with **Models**.
- Microphone access is granted for Skilled Transcriber in System Settings.
- **During a meeting** reads **Show window** in Settings, Appearance.
- Another app with text is in front.

- Feature ID: MUE-275
- Feature Name: Hide the recording window
- Scenario Objective: The eye button turns the window into a dot, the dot opens the card and returns, and the next meeting follows the setting.
- Exact Prompt: `The recording window is in my way. Can I hide it and still stop the meeting?`

### Exact Command Sequence

1. Start a meeting from the menu bar icon.
2. Put the pointer on the recording line and click the eye button beside **Open**.
3. Pass the pointer over the dot without stopping, then rest it on the dot.
4. Move the pointer away from the card.
5. Click the text of the other app right beside the dot.
6. Open the menu bar icon and choose **Pause meeting recording**, then read the dot.
7. Open the menu bar icon and choose **Show recording window**, then stop the meeting.
8. Set **During a meeting** to **Small dot** and start a second meeting. Stop it.

### Expected Signals

- Step 2: the window becomes a small dot with a red mark in the same place.
- Step 3: the passing pointer opens nothing and the resting pointer opens the card with **Keep shown**.
- Step 4: the card goes back to the dot.
- Step 5: the other app takes the click and keeps the keyboard.
- Step 6: the mark in the dot turns amber.
- Step 7: the line comes back and the meeting ends once.
- Step 8: the second meeting starts as the dot.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the window hides to the dot, the dot opens the card and returns to the dot, the other app keeps the click beside it and the second meeting starts as the dot.
- FAIL when the dot takes the keyboard, a passing pointer opens the card, Stop cannot be reached from the hidden state or the second meeting starts with the line.

### Failure Triage

1. Check the setting row, because it says what a new meeting starts with.
2. Check the menu bar items, because they reach the window when the dot cannot be found.
3. Check for a standing warning, because it holds the card open.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no microphone access.
- Undo: delete the two fixture meeting rows and set **During a meeting** back to **Show window**.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Hide the recording window](../../feature-catalog/features--meeting-recording-recording-control.md#hide-the-recording-window) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meeting recording
- Playbook ID: MUE-275
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meeting-recording/hide-recording-window.md`
