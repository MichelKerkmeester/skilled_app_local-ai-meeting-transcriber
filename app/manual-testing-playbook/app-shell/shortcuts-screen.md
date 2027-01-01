---
title: "MUE-195 -- Shortcuts screen"
description: "This scenario checks Shortcuts screen for MUE-195: the rows list every shortcut with one line of help, Edit records in the row, Escape keeps the saved key and a non-exempt taken key shows its clash under the row."
version: 1.1.0.0
---

# MUE-195 -- Shortcuts screen

---

## 1. OVERVIEW

This scenario checks the **Shortcuts** page: every shortcut grouped by prominent area headings in two-line rows with one line of help, the Edit button and keys that take the next key press in the row, the cancel path that must keep the saved key, the clash sentence for a non-exempt key that is already taken and the search by key. One conflict starts Replace shortcut, and several conflicts are visited in table order. The exact shipped meeting-recording key is exempt only from the common-key warning on a fresh default configuration. Other global, menu and list conflicts still apply, and custom chords undergo the common-key check normally. It matters because a capture that goes wrong rewrites a global key for every app on the Mac, and the only way back is another capture.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Skilled Transcriber is installed and open, and setup is finished.
- Push to Talk is on for this copy, which the **Dictation** choice during setup sets, so the **Hold to dictate** row shows a key to change.
- No dictation and no meeting recording is running.
- The **Hold for a computer use command** row is off, so it shows Add shortcut.
- The **Start or stop meeting recording** row is off, so it shows Add shortcut.
- Microphone, Accessibility and Input Monitoring access are granted for this copy, so Add shortcut records at once.
- A separate fresh default configuration is available for steps 15 and 16.
- Note the key cap of the **Hold to dictate** row before step 3, so that Undo can put it back.

- Feature ID: MUE-195
- Feature Name: Shortcuts screen
- Scenario Objective: Escape during a capture keeps the saved dictation key, and a captured chord replaces it in its cell. One conflict starts Replace shortcut and Escape keeps the old keys. Several conflicts are visited in table order and wrap. The search finds rows by key. The shipped meeting-recording key is exempt only from the common-key warning on a fresh default configuration.
- Exact Prompt: `I want to give dictation a different key and see what happens when I change my mind halfway.`
- Filters: click **Changed** and read the empty text with its **Show all** button. Click **Free** and find the off shortcuts. Click **All**.

### Exact Command Sequence

1. Click **Settings** in the sidebar, then choose **Shortcuts** in the Settings page section navigation.
2. Note the key cap of the **Hold to dictate** row.
3. Click **Edit** beside the keys of that row.
4. Press Escape.
5. Click **Edit** again and then press and release Control-Option-J.
6. Wait a few seconds and then read the keys again.
7. Click **Add shortcut** on the **Hold for a computer use command** row and press and release Command-J.
8. Type `command j` into the **Search settings…** field.
9. Replace the search with `meeting` and click **1 conflict**.
10. Press Escape, type `meeting` again, press Command-K and choose **Show first conflict**.
11. Type `zoom` into the search field, read the rows, then click the **x** at the end of the field.
12. Press Command-K, type `mode` and press Escape.
13. Clear the search, click **Add shortcut** on **Start or stop meeting recording** and press and release Command-J. Wait until the caps read `⌘J`.
14. Click **2 conflicts** three times, reading the selected row after each press.
15. In the separate fresh default configuration, select **Start or stop meeting recording**, press Command-K and choose **Reset to default**, then press Command-K and choose **Turn on**.
16. In that fixture, click **Edit** on **Start or stop meeting recording** and press and release Command-Option-R. Wait until the caps change.
17. Clear the search, click **All**, press the Down arrow until the selection reaches **Hold for a computer use command**, then press Down once more and read the selected row.
18. Click a row marked **Fixed**, such as **Mark this moment**, and read the page.

### Expected Signals

- Step 1: one search field, **Search settings…**, the head **Shortcuts** with the filters **All**, **Changed** and **Free**, groups starting with **Recording**, **Dictation** and **Computer Use** in larger semibold primary ink, a hairline above every area but the first and between the rows of a group, and rows such as **Quit Skilled Transcriber** marked **Fixed**.
- Step 2: the **Hold to dictate** row shows its keys in columns, the help line "Speak and insert text where you type." and the **Edit** and **Clear** buttons.
- Step 3: the row shows the field **Press new keys…** with a caret and **Cancel** with its Esc cap, and the action bar reads **Recording: press the new keys** with **Clear** and **Cancel**. **Actions** in the Settings header shows no key cap.
- Step 4: the row shows the keys from step 2 again and the action bar shows the shortcut count.
- Step 5: the row switches to the new chord and shows **Saving…** for as long as the save takes.
- Step 6: the caps show `⌃⌥J` in three columns.
- Step 7: the **Hold for a computer use command** row shows `⌘J` and the sentence "⌘J is fixed for “Ask about meetings” in Chat." under it, and the chip beside the filters shows **1 conflict**.
- Step 8: the table shows only the rows **Hold for a computer use command** and **Ask about meetings**, both on `⌘J`, and the action bar reads **2 of** the whole count.
- Step 9: the search clears and the **Hold for a computer use command** row is selected and in view. Its row shows the field **Press new keys…** with a caret and the action bar reads **Recording: press the new keys**, so one press starts Replace shortcut even when the row was already selected.
- Step 10: Escape cancels the capture and the caps stay `⌘J`. The search clears again and **Show first conflict** selects **Hold for a computer use command**.
- Step 11: the rows read **Zoom in** and **Zoom out** in sentence case. The **x** empties the field, every row shows again and the caret stays in the field.
- Step 12: the one Actions panel opens under the Settings header and lists **Recording mode** and **Turn on hands-free mode** or **Turn off hands-free mode**. Escape closes it.
- Step 13: **Start or stop meeting recording** shows `⌘J` with its clash sentence under the row, and the chip beside the filters reads **2 conflicts**.
- Step 14: the selection moves to **Start or stop meeting recording**, then **Hold for a computer use command**, then **Start or stop meeting recording** again in table order and with a wrap. No capture starts.
- Step 15: on the fresh default configuration, **Start or stop meeting recording** shows its shipped `⌘⇧R` key without the common-key warning. Other global, menu and list checks still apply.
- Step 16: the custom `⌘⌥R` chord shows the common-key warning, because the default-key exception does not extend to a custom chord.
- Step 17: the selection moves only over the three global rows and walks over every **Fixed** row between them; one more Down at the last global row keeps it there or steps into the settings listed under the table.
- Step 18: no row shows the selected plate, the pointer stays an arrow over the **Fixed** row, and no toast appears; VoiceOver still reads the row's title, help, keys and **Fixed** word.
- Filters: **Changed** on a fresh configuration shows "No changed shortcuts" with **Show all**. **Free** lists the off shortcuts. **All** brings every row back.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the prominent headings are distinct and the row takes the captured chord. Escape leaves the key from step 2 in place. Command-J on the computer use row shows the clash sentence and the count. One conflict starts Replace shortcut and Escape keeps `⌘J`. Two conflicts are visited in table order and wrap. The search finds both Command-J rows, and the chip and **Show first conflict** select **Hold for a computer use command**.
- PASS when the shipped meeting key has no common-key warning on the fresh default configuration and the custom chord does.
- PASS when the arrows walk over the Fixed rows and a clicked Fixed row selects nothing, draws no plate and shows no toast.
- FAIL when the row keeps the old key after a captured chord. Escape must not replace the saved key. The row must prompt while a capture runs. A non-exempt taken key must show its sentence.
- FAIL when the shipped default key or a custom chord gets the wrong common-key treatment. One conflict must not only select its row. Several conflicts must not skip a row or fail to wrap. A multiple-conflict press must not start a capture. The search must find every row with that key. The chip and **Show first conflict** must select **Hold for a computer use command**.
- FAIL when a Fixed row takes the selection, draws a plate on click or hover, or shows a toast.

### Failure Triage

1. Read any line under the row, because a chord macOS already owns is refused with a message instead of being saved.
2. Press Escape once in case a capture is still running, then click **Edit** again.
3. Check that no dictation and no meeting is running, because a change is refused while the app is busy.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example a dictation or a meeting is running, so a key capture is refused.
- Undo: click **Edit** on the **Hold to dictate** row and press the key noted in step 2 again. If that key was a single modifier, press and release that modifier alone. Select **Hold for a computer use command**, press Command-K and choose **Reset to default**, then press Command-K and choose **Turn off**. Select **Start or stop meeting recording**, press Command-K and choose **Reset to default**, then press Command-K and choose **Turn off**. Repeat that meeting-row reset and turn-off in the separate fresh default fixture.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Shortcuts screen](../../feature-catalog/features--app-shell-settings.md#shortcuts-screen) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: App shell
- Playbook ID: MUE-195
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `app-shell/shortcuts-screen.md`
