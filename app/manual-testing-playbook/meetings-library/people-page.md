---
title: "MUE-217 -- People page"
description: "This scenario checks People page for MUE-217: the table lists the voice this Mac remembers for the fixture person with every field on its row and a contact bar, sorts by a heading, opens the person in a panel with a card, typed details, a timeline and their voice, edits the name by double click, plays the voice on Space, points to the speaker name switches in Settings and keeps the stored voices when the forget dialog is cancelled."
version: 1.0.0.0
---

# MUE-217 -- People page

---

## 1. OVERVIEW

This scenario checks the **People** screen of the sidebar. It reads the table of voices with its contact bars, sorts it by a heading, opens one person in the panel and reads the card, the timeline and the voice tab, plays a sample, renames by double click and puts the name back, follows the voice settings sheet to the speaker name switches in **Settings**, opens the review from that sheet, and cancels the dialog that would forget every voice. It matters because this screen is where a person sees which voices the Mac keeps, how often each person was met lately and where the switches that decide that are.

Design wave check: an empty People page shows the shared borderless empty state No people yet with Name a speaker in a meeting to keep a voice sample on this Mac., Import audio and Review unnamed speakers in the empty state, no search bar, and the action bar heading the page with People and the Start meeting primary action with Command-N, Ask and Actions.

---

## 2. SCENARIO CONTRACT

Needs: recording, model-download

Preconditions:
- Skilled Transcriber is installed and open.
- A meeting transcription model is downloaded, so an import can run.
- The fixture audio file of the fixture script exists in a folder you choose. One person reads part A and another person reads part B, so the file holds two voices.
- **Remember voices** and **Name speakers automatically** are on while you import that file. Both switches sit in **Settings** under **Meetings**, in **During a meeting**. Note their values first.
- Press Command-K and choose **Import audio file…** to import that file. The new meeting is completed. Open it and click **Transcript**, where the two voices appear as `Speaker 1` and `Speaker 2`.
- That meeting lists `Captain Teasel`. Add it with **Edit people…** (Shift-Command-P) on the meeting page, then **Add person**, **Enter a name…**, type `Captain Teasel` and click **Add**, if it is missing.
- `Speaker 1` carries the name `Captain Teasel`. With **Transcript** open, click the `Speaker 1` label above a transcript line, then type `Teasel` in **Search people** and click `Captain Teasel`, if it does not.
- That meeting is the only meeting on this Mac that names a voice.

- Feature ID: MUE-217
- Feature Name: People page
- Scenario Objective: The table lists the fixture person with one stored voice and every field on the row, a heading click sorts it, a click opens the panel with the card, the timeline and the voice, Return opens and closes the panel, a double click edits the name and Escape puts it back, Space plays the voice, its voice settings sheet leads to the switches in Settings and to the review, a cancelled forget dialog leaves the voices in place, and a typed email saves with the Manual source while a malformed one is refused inline.
- Exact Prompt: `Show me the voices this Mac remembers and where the speaker name switches are.`

### Exact Command Sequence

1. Click **People** in the sidebar.
2. Click the chevron on the **Meetings** sidebar row so its folder list is closed, then read the rows above and below **People**.
3. Read the action bar at the top, the search bar, the table header, the groups, the footnote under the table and the rows. Move the pointer over the contact bar of `Captain Teasel` and read its words.
4. Click the **Meetings** column heading, read the headings, then click **Name** twice and read them again.
5. With `Captain Teasel` selected, press Return and read the panel. Press Return again and read the page. Press Command-R, type ` Test`, press Escape, read the name, then press Escape again. Double-click the name, type ` Test`, press Escape and read the field, then press Escape again.
6. Press Space, listen, then press Space again. Click the **Timeline** tab of the open panel and read it, then click **Voice** and play the sample there and stop it. Press Up to select **Speaker 2**, click its play button and then its stop button, then press Down to select `Captain Teasel` again.
7. Press Command-K and read the panel, then press Escape.
8. Press Command-K, choose **Voice settings and calibration…** and read the **Speaker names** section of the sheet.
9. Click **Open Settings** in that section.
10. Read the **During a meeting** section of the **Meetings** page in **Settings**.
11. Click **People** in the sidebar, press Command-K, choose **Voice settings and calibration…**, click **Review…** in **Older meetings**, read the sheet that opens and press Escape to close it. Then press Command-K, choose **Voice settings and calibration…** again and read the **Calibration** section.
12. Click **Forget all voices** in the **Voice data** section, click **Cancel** in the dialog and click **Done**.
13. Double-click the **Email** cell of `Captain Teasel`, type `teasel-at-example`, press Return and read the row. Then replace it with `captain.teasel`, an at sign and `example.com`, press Return and read the row. Press Command-K, choose **Edit email**, delete the text, press Return and read the row.
14. With `Captain Teasel` selected in the table, press Return to open the panel and click the **Details** tab. Read the groups Work and Personal and Contact. Click **Add** beside **Phone**, type a number, and press Command-Return. Read the row and the two lines under the groups. Click **Edit** at the head of the panel, change the **Job title**, press Escape, and read the row again. On the **Card** tab, click **Add a note** under **Recent meetings**, type one line, and click **Save**. Search the People search field for the company you typed in step 14, then clear it. Open the global search and search the same company.

### Expected Signals

- Step 1: the screen opens with a search field reading **Search people or emails…** and a chip reading **Everyone** on its right. There is no sort chip.
- Step 2: with the default order the row directly above **People** reads **Templates** and the row directly below reads **Dictionary**. With a sidebar order saved before this page existed, **People** sits at the end.
- Step 3: the header reads **Name**, **Email**, **Source**, **Contact · 30 days**, **Meetings**, **Last met** and **Voice**, with a down arrow after **Last met**, because a new install sorts by the newest meeting first. Under it a plain heading reads **Needs a name 1** with **Play a sample to identify the speaker**, over one row with a dashed circle, **Speaker 2** over the fixture meeting title, dashes under Email, Source and Contact, **1**, a day, a play button and **1 sample**. A heading reads **People 1**, over one row with the initials in a circle, `Captain Teasel`, **No email**, **Local**, a contact bar, **1**, a day, a play button and **1 sample**. The **Speaker 2** row is selected and the bar reads **People** with **1 person · 1 unnamed** beside it on the left and **Name voice** with the Return key on the right. The line under the table says what the bars mean. Hover on the bar of `Captain Teasel` reads **1 of 1 meeting in the last 30 days**.
- Step 4: the **Meetings** click puts a down arrow after **Meetings** while **Speaker 2** stays on top. Two clicks on **Name** bring an up arrow after **Name** and then a down arrow. No chip names the sort. Selecting `Captain Teasel` shows **Open card** with the Return key in the bar.
- Step 5: Return opens the panel on the **Card** tab. It shows **No email** with **From Local**, the figures **Talk time** and **Together, 30 days**, **Open with Captain Teasel** with no open task, **Recent meetings** with the fixture meeting and **Note** with **Add a note**. A second Return closes the panel. Command-R and a double click on the name each put the caret in the name inside the field well and the bar reads **People**, `Captain Teasel · Name` and **Unsaved** once ` Test` is typed, with one **Cancel** and **Save** with Command-S. After the first Escape the field reads `Captain Teasel` again, and after the second the field closes and the row still reads `Captain Teasel`.
- Step 6: the first Space plays the stored sample and the play button turns into a stop button. The second Space stops it. The **Timeline** tab lists the fixture meeting with its date and title. The **Voice** tab lists the sample with its meeting title, date and length, and its play button plays and stops it. The play button of **Speaker 2** plays its own sample.
- Step 7: with `Captain Teasel` open and selected the panel lists **Close card**, **Ask about Captain**, **Rename**, **Edit email**, **Play sample**, **Merge with**, **Open a meeting**, **Delete a sample** and **Forget voice…**, then **Ask about meetings**, **Review older meetings…**, **Voice settings and calibration…** and **Forget all voices…**. **Delete a sample**, **Forget voice…** and **Forget all voices…** are drawn in red. The table hides the Email and Voice columns while the panel is open.
- Step 8: a sheet opens whose **Speaker names** section names **Remember voices, Name speakers automatically, Show live speaker names** with the line **These switches are in Settings, under Meetings.** and an **Open Settings** button. The sheet holds no switch.
- Step 9: the sheet closes and **Settings** opens on its **Meetings** page.
- Step 10: the **During a meeting** section holds the rows **Remember voices**, **Name speakers automatically** and **Show live speaker names**, each with a switch.
- Step 11: the voice settings sheet closes and a sheet titled **Review older meetings** opens in its place. Escape closes it. **Calibration** shows **Calibration needs confirmed voice samples from at least two meetings.**
- Step 12: a dialog titled **Forget all voices?** opens with a **Forget all voices** button and a **Cancel** button. After **Cancel** and **Done** the table still shows `Captain Teasel` under **People**.
- Step 13: the malformed address keeps the field open with the warning **Enter a full address like** and a sample address under the row, and the bar shows **1 error** with Save off until the text changes. The good address saves, shows on the row and the source reads **Manual**. After clearing, the row shows the calendar or contact address it had before, or **No email**.
- Zoom review: with the panel open, shrink the window until the panel covers the page. The table is behind it. Close the panel and the same row is selected. With an address half typed, zoom in until the **Email** column leaves and back again. The field moves under the name and back, the caret and the typed text stay, and nothing is saved by the change.
- Step 14: the **Details** tab shows the groups **Work**, **Personal** and **Contact** with **Add** on empty fields and the phone number after the save, **Stored like your meetings, so a program that runs as you, such as an agent in the Terminal page, can read it.** under the groups, **Edit** at the head of the panel in sight without a scroll and the line **Only on this Mac. You fill this in, the app never guesses it.** under the groups, and the bar above the page shows **Save**, **Cancel** and **Actions** while the form is open. After Escape the job title reads as it stood before the edit. The saved note stands on **Card** under **Recent meetings**. The row in the table shows the typed job title and company under the name. The People search finds the person by the company, and the global search finds nobody by it.
- Layout: the action bar is the first row of the page with a small title, the page bar under it holds the search field and the scope chip, the counts and dates right-align in one column each, the contact bars line up down the table, the footnote stands under the table while the contact column shows, and the panel stands beside the table with Card, Details, Timeline and Voice under the name of the open person.
- Library page review: unnamed voices show the speaker label and the meeting title on two lines at 200 percent and 520 pt, the panel keeps the chosen tab while the selection moves, the search highlight uses the shared component, and the empty state holds Import audio and, while an unnamed voice stands, Review unnamed speakers.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the table shows `Captain Teasel` with one stored voice and every field on its row, a heading sorts and reverses, Return opens and closes the panel, the Card tab shows the figures and the open tasks, the Details tab saves typed fields on Command-Return and puts them back on Escape, the note saves on Card, the Timeline lists the meeting, the Voice tab plays and deletes with its confirmation, Command-R and Escape edit and restore the name, Space plays and stops the voice, Command-K works, **Cancel** on **Forget all voices?** leaves that row in place, a typed email saves with the **Manual** source and a malformed one is refused inline, the People search finds the typed company and the global search does not, **Open Settings** reaches the three switches and **Review…** opens the review sheet.
- FAIL when the sidebar has no **People** row, a group or a column is missing, the unnamed voice moves under the people after a sort, Return renames instead of opening the panel, Escape keeps the typed text, the sheet holds a switch or **Open Settings** lands elsewhere, **Review…** opens nothing, Space plays nothing or **Cancel** empties the voice list.

### Failure Triage

1. Check that the `Speaker 1` label in the fixture meeting reads `Captain Teasel`. A stored voice comes only from a named label, so a label that still reads `Speaker 1` leaves the person without a sample.
2. Check that **Remember voices** is on now and was on during the import, since voice memory off stores no sample. Turn it on in **Settings** under **Meetings**, in **During a meeting**.
3. Check the speech behind `Speaker 1`. A label with a few seconds of speech makes a weak sample, so read part A again at a normal pace, import the file once more and name `Speaker 1` in the new meeting.
4. If the screen shows **Voices could not be loaded.**, quit and reopen Skilled Transcriber and open **People** again.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example no meeting on this Mac names a voice.
- Undo: click the chevron on the **Meetings** sidebar row to reopen its folder list. Open the fixture meeting, press Command-K, choose **Delete meeting…** and confirm **Delete**, which removes its voice samples. Set **Remember voices** and **Name speakers automatically** back to your noted values.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [`meetings-library/people-page.md`](../../feature-catalog/meetings-library/people-page.md) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: Meetings library
- Playbook ID: MUE-217
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `meetings-library/people-page.md`
