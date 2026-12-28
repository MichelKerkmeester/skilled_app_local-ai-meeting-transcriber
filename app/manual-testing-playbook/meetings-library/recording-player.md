---
title: "MUE-087 -- Recording player"
description: "This scenario checks Recording player for MUE-087: the saved audio of a completed meeting plays at the foot of the transcript and in the Recording block of the details pane on the notes, and a drag on its waveform moves the position."
version: 1.0.0.0
---

# MUE-087 -- Recording player

---

## 1. OVERVIEW

This scenario checks the player of a completed meeting: the foot player at the bottom of the transcript and the Recording block of the details pane on the notes, each with its controls, waveform, times and speed control. It plays the fixture recording, pauses it and seeks by dragging on the waveform. It opens the speaker lanes and turns on **Skip silence**. It matters because the saved audio is the only way back to a passage that the transcript got wrong.

---

## 2. SCENARIO CONTRACT

Needs: recording

Preconditions:
- Skilled Transcriber is installed and open.
- **Keep meeting audio** in **Settings** under **Meetings** is set to **Always**. The default is **Never**, which keeps no audio. Note your value first.
- A fixture recording of the fixture script exists in **Meetings**, it is completed, it kept its audio and it was captured without a screen recording. Record the fixture script through the app after the setting above if the library has none.

- Feature ID: MUE-087
- Feature Name: Recording player
- Scenario Objective: The saved audio plays from the media bar, pauses and seeks to another time by a drag on the waveform.
- Exact Prompt: `I want to play back the recording of my meeting and jump to a later part.`

### Exact Command Sequence

1. Click **Meetings** in the sidebar and open the fixture recording.
2. On the Transcript tab click the round play button at the left of the player at the foot of the transcript. Then switch to the Notes tab and find the same player in the Recording block of the details pane, still playing.
3. Click the same button again.
4. Hover over the waveform, then drag across it to the right.
5. Click the play button once more.
6. Click the button whose help text reads **Back 15 seconds** twice.
7. Read the speed menu at the right of the bar.
8. Choose **1.5×** from that menu.
9. Press Space.
10. Click in the notes area and press Space.
11. Switch back to the Transcript tab and choose **Show lanes**.
12. Press a lane name, then press the remove mark in the speaker button.
13. Turn on **Skip silence** and play a quiet stretch of the fixture recording.
14. Press Command-K and choose **Keep this meeting's audio**. Check the button under the player, then press Command-K and choose it again to take the choice back.
15. Open Settings under Meetings, set **Delete audio after** to 30 days and read the dialog. Click **Cancel**. Set it again and click **Turn on and delete** only on a copy of the library you made for this check. With a library that cannot be read open for this check, the dialog says so and offers no confirmation.
16. Open the fixture meeting again. Restart the app once and open it again.

### Expected Signals

- Step 1: the player at the foot of the transcript shows **Back 15 seconds**, a dark play button with a light icon and the strong edge, and **Forward 15 seconds** as one group, a waveform in gray, the current time in white and the full length in gray. On the notes the Recording block of the details pane holds the same player.
- Step 2: the button shows a pause icon, the waveform fills light gray, brighter than the rest, from the left and the readout counts up.
- Step 3: the readout stops changing and the button shows a play icon again.
- Step 4: while hovering, a thin line follows the pointer, the bars up to it brighten and a small tag shows the time there; after the drag the readout jumps to a later time and the bright part of the waveform ends where you dragged.
- Step 5: the audio plays on from that later time.
- Step 6: the readout falls by about half a minute and the filled part of the waveform moves back with it.
- Step 7: the menu reads `1×`, and its list holds `1×`, `1.25×`, `1.5×` and `2×` with a checkmark beside `1×`.
- Step 8: the menu reads `1.5×` and the audio runs faster.
- Step 9: the audio swaps between playing and paused with no click on a button.
- Step 10: a space appears in the notes and the audio keeps the state it had.
- Step 11: a lane stands under the player for each speaker, with a face, a name and a talk time. The button now reads **Hide lanes**.
- Step 12: only the chosen speaker rows and lane stand, and the player says **Playing only** the name. The remove mark restores every speaker.
- Step 13: the readout jumps over the quiet stretch instead of counting through it.
- Step 14: the button under the player reads **Keeping this meeting's audio** while the choice holds and **Keep this meeting's audio** when it does not.
- Step 15: the dialog names the meetings, recordings, space and oldest date. Cancel stores nothing. Confirming deletes only counted audio on the copy. While a run deletes on the copy, setting **Delete audio after** to Off stops it before the next recording goes, and only one run goes at a time. Confirming a new time during a run waits for the run and then deletes only what its dialog counted.
- Step 16: a meeting whose audio was deleted shows "The audio was deleted on <date> by the clean up in Settings. The transcript and notes are kept." where the player stood. Its notes and transcript still open.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the audio plays, the readout follows it and a drag on the waveform moves the readout to another time.
- FAIL when no player shows in the meeting, or the readout stays at `0:00` after play, or a drag on the waveform leaves the readout where it was.

### Failure Triage

1. Check whether the bar reads **Recording unavailable**, which means the saved audio is gone.
2. Open another completed fixture recording and try its player.
3. Check the Mac output volume and the output device.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no fixture recording exists to play.
- Undo: click the key-cap play button to pause the audio and set **Keep meeting audio** back to your value. Playback changes no meeting.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [`meetings-library/recording-player.md`](../../feature-catalog/meetings-library/recording-player.md) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-087
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/recording-player.md`
