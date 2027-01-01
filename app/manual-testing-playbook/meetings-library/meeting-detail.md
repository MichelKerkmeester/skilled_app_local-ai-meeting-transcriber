---
title: "MUE-081 -- Meeting detail view"
description: "This scenario checks Meeting detail view for MUE-081: the approved page has a title row with faces, Template and Export, tabs under it, an outline and details pane beside the notes, an inset player on the transcript. Shift-Command-C or the Copy button copies and Escape goes back."
version: 1.0.0.0
---

# MUE-081 -- Meeting detail view

---

## 1. OVERVIEW

This scenario checks the approved meeting page: the path bar, the title row with the title, date line, faces, Template and Export, the Notes and Transcript tabs under it, the notes reading surface with decision and action item rows between an outline and a details pane, the inset player card on the transcript and the action bar in the header under the path bar. It also checks that the Command-K action panel opens under the Actions button, Shift-Command-C or the Copy button copies the shown document and Escape goes back. The meeting page shows the notes block editor with its block handle and the floating notes toolbar that comes with a selection.

---

## 2. SCENARIO CONTRACT

Needs: recording

Preconditions:
- Skilled Transcriber is open.
- The fixture recording is in the library with the title `Lantern Orchard check-in` and it is finished. Record the fixture script through the app if no such recording is there yet and set that title on the meeting.
- That meeting was never summarized, so its notes still hold the transcript.
- No folder holds that meeting.
- No person is attached to that meeting.

- Feature ID: MUE-081
- Feature Name: Meeting detail view
- Scenario Objective: The title row shows the editable title with its date line, the faces, Template and Export, and the Notes and Transcript tabs stand under it. The notes stand between an outline and a details pane with the recording. Shift-Command-C or the Copy button copies the shown document, Command-K lists every action and Escape goes back.
- Exact Prompt: `I want to read one meeting and drive its page from the keyboard.`

### Exact Command Sequence

1. Click **Meetings** in the sidebar.
2. Select the row of `Lantern Orchard check-in` and press Return.
3. Read the top of the page, the tabs, the notes surface and the rail.
4. Click an empty part of the page and press Shift-Command-C (or click the bar's Copy notes/Copy transcript button), then read the bar.
5. Press Option-Command-1 and read the pane and the bar.
6. Press Command-K, read the panel, type `export` and read what is left, then press Escape once to close the panel.
7. Narrow the window below 760 points and read the header padding, the player card width and the rail.
8. Widen the window again, then click the **Meetings** crumb in the path bar.
9. Click the back chevron, then the forward chevron, then press Command-[ and Command-].
10. Open `Lantern Orchard check-in` again, click the **Transcript** tab, then click the avatar or name of `Speaker 2` on any row.
11. Type the first letters of a person, choose them, then click **Undo** on the toast.
12. Press Command-K, then press Escape twice.
13. On a finished meeting page, pull the details rail edge wider and narrower, then double click it to reset it.

### Expected Signals

- Step 2: the list is replaced by the meeting page.
- Step 3: the path bar carries back, forward and the trail Meetings, each folder down to the meeting's own, then the meeting title. The title row gives the editable title its line with the date, length and folder under it, the faces at the trailing edge and **Template** and **Export** beside them. Below it the **Notes** and **Transcript** tabs stand with their underline on the rule. On the notes the outline stands at the left and the details pane at the right with People, Facts and Recording, its player holding the transport, waveform and length. On the transcript the 58 point inset player card stands over the document and the context rail at the right. The transcript opens as speaker gutter turns with a time link gutter, a fixed speaker column and message text. Directly under the path bar the page's action bar reads the open tab with **Copy notes** or **Copy transcript**, **Ask** `⌘J` and **Actions** `⌘K`, and nothing runs along the bottom edge.
- Step 4: the bar shows the copy confirmation toast for about three seconds.
- Step 5: the **Notes** tab turns active with its indicator under the line and the pane shows the reading surface between the outline and the details pane. Pressing a time in the notes opens the proof pane in place of the details pane with the lines around that time, and pressing it again or Escape closes it.
- Step 6: the panel opens at the top right, directly under the **Actions** button, and lists **Copy notes** `⇧⌘C`, **Show notes**, **Show transcript**, **Ask about this meeting**, then **Export** `⌘E`, **Regenerate summary** `⌃⌘R`, **Regenerate with**, **Change template** `⌘T`, then **Rename…** `⌘R`, **Move to folder** `⇧⌘M`, **Edit people…** `⇧⌘P`, and **Delete meeting…** `⌃X` in coral as the last of the meeting's own rows. The panel holds no edit item while the notes show. While the transcript shows, its Notes group ends with **Edit transcript** `⌥⌘E`, titled **Done editing** during an edit and greyed during a re-transcription or split. Typing `export` leaves **Export** alone. The Escape closes the panel and leaves the meeting page open for the narrow-window check.
- Step 7: the sidebar collapses to the 68 point icon rail, the title bar takes its second line, the outline folds to a menu over the note and the details pane stands below the note so one column fills the width. Nothing clips or scrolls horizontally.
- Step 8: the Meetings part is a link, and clicking it opens the library root with no meeting carried over as the selection. Each folder part opens that folder.
- Step 9: back returns to the meeting page, forward returns to Meetings, and the two shortcuts do the same.
- Step 10: the shared action panel has the query label **Search people** and the placeholder **Search people…**. It lists everyone in People, **New person…** and **Just this line**.
- Step 11: every line of `Speaker 2` shows the chosen name, the All speakers filter lists it, and Undo puts `Speaker 2` back.
- Step 12: The first Escape closes the panel and the second returns to Meetings when no text input holds the keyboard.
- Step 13: the rail and the document column follow the pointer while pulled and keep the width after the release and after a restart. A double click returns the rail to its fluid width.
- On a meeting whose recording is gone, decisions and chapters show no play mark and chapter times stay as text.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the page draws the path bar with linked crumbs and working history, the title row with its faces, Template and Export, the Notes and Transcript tabs under it, the notes reading surface between the outline and the details pane, and the inset player card and context rail on the transcript. Shift-Command-C or the Copy button copies the shown document, the narrow rules hold below 760 points and the final Escape returns to Meetings.
- FAIL when an old date meetings column shows, the recording is missing from the details pane on the notes and from above the document on the transcript, Shift-Command-C or the Copy button copies the other document or nothing, a listed key does nothing, the details pane or context rail stays beside the note on a narrow window, or the final Escape stays on the page while no field holds the keyboard.

### Failure Triage

1. Click an empty part of the page before Shift-Command-C or Escape, since the title field keeps Return while it holds the caret.
2. Check whether the meeting was summarized earlier, since a summarized meeting shows AI notes and the My notes switch.
3. Widen the window past 760 points when the context rail is missing, since the rail hides below the narrow breakpoint.
4. Confirm the saved recording exists when the player is missing, since it shows only for a saved recording.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example the fixture recording is missing from the library.
- Undo: Nothing to undo, because the scenario only reads the page and copies its text to the clipboard.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Meeting detail view](../../feature-catalog/features--meetings-library-meeting-detail.md#meeting-detail-view) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-081
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/meeting-detail.md`
