---
title: "MUE-252 -- Meeting now overlay"
description: "This scenario checks Meeting now overlay for MUE-252: a veil over every display shows a due calendar meeting before it starts with the selected theme artwork, offers its capture choice and join or transcribe action on every display, and yields to Dismiss, Snooze and Reduce Motion."
version: 1.3.0.0
---

# MUE-252 -- Meeting now overlay

---

## 1. OVERVIEW

This scenario checks that a calendar meeting one minute away raises the Meeting now veil over every display, above every app, with its title, time, countdown, capture choice, join actions and the selected theme's artwork behind the card on each display. It matters because the veil is the loudest prompt for a meeting about to start, it must not hide behind another app, and it must be answerable on the display the person looks at. Escape closes it without a click first. The no-stop rule for Escape remains covered by automated `MeetingNowLogic.action(for: .escape, isRecording: true) == .dismissOverlay`, so this run does not start a recording to set up that case.

---

## 2. SCENARIO CONTRACT

Needs: calendar-event, model-download, permission

Preconditions:
- Skilled Transcriber is installed and open.
- Calendar access is granted, so Skilled Transcriber can read the calendar that holds the fixture event.
- A meeting transcription model is downloaded with **Models**.
- Microphone access is granted for Skilled Transcriber in System Settings. Record this original grant for the blocked variants.
- On the **Meetings** pane under **Before a meeting**, **Show a full-screen notice** is on and **Reminder time** reads **1 minute before**.
- **Auto-record calendar meetings** is off and no meeting recording is running.
- Note the original value of **Only show events with a meeting link** for restoration after the no-link variant.

- Feature ID: MUE-252
- Feature Name: Meeting now overlay
- Scenario Objective: The veil covers every display one minute before the fixture event starts, shows the selected theme artwork behind the card on each, shows the title, time, people, countdown, split action, capture switch, **Snooze 1 min** and **Dismiss** on every display, closes every panel on an action or Escape and turns the artwork and urgency motion still under Reduce Motion. The blocked linked variant offers Join only and the blocked no-link variant offers no primary action.
- Exact Prompt: `I want Skilled Transcriber to stop me with a prompt over my whole screen when my meeting is about to start, whatever app I am in.`

### Exact Command Sequence

1. Open **Settings…** from the Skilled Transcriber menu and click the **Meetings** tab in the Settings page's section navigation.
2. Under **Before a meeting**, read **Show a full-screen notice** and **Reminder time** and note their values. In **Calendar**, under **Upcoming meetings**, note the value of **Only show events with a meeting link**.
3. In Calendar, create the fixture calendar event with a start about one minute from now, a length of 15 minutes and the link in the location field.
4. Bring another app such as Safari to the front, leave Skilled Transcriber in the background and watch the screen for the minute before the start.
5. Read the overlay title, time, people, countdown, primary button, dropdown, capture switch, **Snooze 1 min** and **Dismiss**. Turn off **Microphone access** for Skilled Transcriber in System Settings, let another fixture event with a link come due and read the blocked variant. Restore the original microphone grant afterward.
6. Click **Snooze 1 min** and wait 60 seconds while the event still runs.
7. Let a fixture event come due again while you type in the other app, type a few more letters, then press Escape while the overlay is up.
8. In **Settings**, **Appearance**, select the **Aurora** theme and let another fixture event come due and check the overlay artwork. Set **Overlay artwork quality** to **Static** and let a fixture event come due again, then turn on **Reduce Motion** in System Settings, Accessibility, Display and let a fixture event come due again.
9. Let a fixture event come due, press Command-Tab to another app while the veil is up, wait a second, type a few letters and press Escape.
10. Let a fixture event come due while you dictate a sentence into a text field of another app, and finish the dictation after the lead time passed.
11. With a second display connected, let a fixture event come due with the pointer on one display and check that both displays show the full card while only the panel under the pointer has the keyboard. Click a button on the second card and check it answers in one click and becomes the key panel. Click into a document on the second display and type a sentence, type in a search panel that opens there, and type in a document there while a floating video plays on the other display. Last, press Command-Tab to an app whose document is behind a veil, type a few letters and press Escape. Then disconnect the second display while the veil is up and check no veil stays behind, connect it again and check the veil returns.
12. Open the delete confirmation of a meeting in Skilled Transcriber before the lead time, let a fixture event come due, and cancel the confirmation.
13. Turn **Only show events with a meeting link** off and turn off **Microphone access** for Skilled Transcriber. Let an event without a link come due and watch the card from the countdown until two minutes after the start. Restore the original microphone grant afterward.
14. Restore **Only show events with a meeting link** to the value noted in step 2. Restore the theme, the **Overlay artwork quality** tier and the Reduce Motion setting noted before the check.

### Expected Signals

- Step 2: **Show a full-screen notice** reads on and **Reminder time** reads **1 minute before**. The original value of **Only show events with a meeting link** is recorded.
- Step 4: the veil covers every display, including the menu bar, with the same full card on each, above the app in front, and that app stays the active app behind it. Only the panel under the pointer holds the keyboard and moves its artwork; the other panels hold still until clicked. Under the **Midnight** theme the desktop shows through as dim, blurred shapes and colours, and no text on it can be read.
- Step 5: the card shows the status with the clock and **Starts in 42 sec** at the left and the time range at the right, the event title, the platform row, the attendee stack and names without email addresses, the **Capture** label on its own line above the named **Live meeting** and **In person** segments and the source explanation **Records call audio and your microphone.**, then **Join & transcribe** with its dropdown at the left and **Snooze 1 min** and **Dismiss** with its escape cap at the right. In the last three seconds the clock and line turn amber. With microphone access off on an event with a link, it shows **Microphone access is off.** with **Review access** and **Join only** as the sole primary action. The explanation reads **Nothing is recorded until access is on.**
- Step 6: the overlay closes for 60 seconds and returns at the start with **Starting now** while the event still runs.
- Step 7: the letters typed after the veil appears reach neither the other app nor a button on the card, and Escape closes the overlay without a click first.
- Step 8: the card stays opaque over the animated aurora background, with the title, countdown and controls on the app's text and control roles. With **Overlay artwork quality** set to **Static**, the background, the urgency layer and the urgency glow all hold still. With Reduce Motion on, they stay still and the entrance animation does not play.
- Step 9: the veil stays, the letters do not land in the other app, and Escape closes the veil without a click.
- Step 10: no veil shows while the dictation runs, the whole sentence lands in the text field, and the veil appears within about a second after it.
- Step 11: every display shows the full card, only the panel under the pointer has the keyboard at the start, and the second card answers in one click and then holds the keyboard. The sentence, the file name, the text beside the floating video and the search text arrive in full while the veil covers all displays, and the letters typed after Command-Tab do not land in the covered document. Escape closes the whole set. A removed display leaves no veil behind and a connected display gets its veil back while the meeting is due. The search panel needs Accessibility access for Skilled Transcriber.
- Step 12: no veil shows over the confirmation, and it appears within about a second after the confirmation closes.
- Step 13: the buttons keep their place while the line changes from **Starts in** to **Starting now** and **Started 1 min ago**. The **No meeting link** badge may sit on its own line, and then it does so from the start. While the microphone is blocked, this no-link event offers no primary action.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the veil covers every display above the app in front at the configured lead time, every display carries the listed controls with a working card, exactly one panel holds the keyboard and the clicked card takes it, an action on any card or Escape closes all panels, draws the selected theme artwork behind its card with movement on the key panel only, stops the artwork and urgency motion under Reduce Motion, returns after a 60 second snooze and keeps displays added or removed while shown consistent. The blocked linked event offers Join only and the blocked no-link event offers no primary action.
- FAIL when no veil appears at the lead time, any connected display lacks the veil, more than one panel holds the keyboard or the panels take it back from each other, an action closes only one panel, the veil covers only the Skilled Transcriber window or sits behind another app, the Capture label wraps one letter per line, a listed control is missing, Reduce Motion leaves the artwork or urgency motion running, snooze hides it past the event end, Escape does nothing while another app is active, a typed key joins or lands in the covered app, Escape stops working after an app switch, a dictated sentence is lost because the veil appeared, a window on a display with a veil keeps its keys, a veil stays behind on a removed display or does not return with a connected display, the veil stays away after an alert closed, the buttons move while the clock runs or the blocked no-link event shows a primary action.

### Failure Triage

1. Check that the fixture event starts within the next minute and has a link in its location field while **Only show events with a meeting link** is on.
2. Check that **Show a full-screen notice** is on and **Auto-record calendar meetings** is off, because auto-record keeps its own prompt for a linked event.
3. Check whether another event starts at the same time or a recording is already running, because one overlay shows at a time and a running recording owns the surface.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no meeting transcription model is downloaded.
- Undo: set **Show a full-screen notice** and **Reminder time** back to the values noted in step 2. Restore **Only show events with a meeting link** and the original microphone grant. Put back the theme and Reduce Motion setting noted before step 8, stop any recording started by the scenario from the Skilled Transcriber menu, then delete the fixture calendar event.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [`meeting-detection/meeting-now-overlay.md`](../../feature-catalog/meeting-detection/meeting-now-overlay.md) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meeting detection
- Playbook ID: MUE-252
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meeting-detection/meeting-now-overlay.md`
