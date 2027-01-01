---
title: "Skilled Transcriber app: Meetings library, people"
description: "Feature catalog for the meetings library category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meeting participants"
  - "add people to a meeting"
  - "find participants"
  - "meeting attendees"
  - "save a participant as a contact"
  - "create new contact"
  - "add a meeting participant to contacts"
  - "save contact"
  - "people directory"
  - "people view"
  - "meetings view people"
  - "browse meeting people"
  - "voice samples of a person"
  - "play a voice sample"
  - "delete a voice sample"
  - "person voice samples"
  - "forget stored voices"
  - "forget this voice"
  - "forget all voices"
  - "remove stored voices"
  - "voice match calibration"
  - "calibration of voice thresholds"
  - "speaker naming rates"
  - "threshold table for voice matches"
---

# Skilled Transcriber app: Meetings library, people

[All features](feature-catalog.md) · [Meeting participants](#meeting-participants) · [Save a participant as a contact](#save-a-participant-as-a-contact) · [People directory](#people-directory) · [Voice samples of a person](#voice-samples-of-a-person) · [Forget stored voices](#forget-stored-voices) · [Voice match calibration](#voice-match-calibration)

---

## Meeting participants

Use this control to see the people of a meeting and to add, remove or find them.

### How it works

#### Opening the control

- A meeting without people opens the control from "Add people" in its header.
- The menu under the people count opens it from "Edit people…".
- Shift-Command-P opens it too.
- "Edit people…" on a row of the Meetings list opens the meeting with the sheet up.

#### What the control shows

- The header reads "Add people" when the meeting has no participants. Otherwise it shows the faces and a count.
- A face opens the card of that person.
- The count opens a menu with one row per person, drawn with their initials and "Edit people…" as the last row.
- The editor is a "People" sheet with a row per participant and a remove button on each.
- The sheet stays inside the window at every zoom and its list scrolls.

#### People from a calendar

- A recording that starts for a calendar meeting takes over the people invited to it, from macOS Calendar or from a connected account.
- When both have the meeting, the people of both copies count once each, whichever copy the list shows.
- A meeting page made before the start follows a change of the invited people when macOS Calendar reports one.
- It loses people only once every calendar has answered about the time of the meeting since the app started.
- Until then, such as after a start without a connection, people are only added. The page follows once more when the last answer arrives.
- A person you removed stays removed.

#### Adding and finding people

- The "Add person" menu offers "Enter a name…", "Choose from Contacts…" and "Create new contact…".
- A typed name is attached as a manual participant.
- A chosen contact is resolved through `MeetingContactResolver` and attached with `attachMeetingParticipant`.
- Attaching or removing a person posts `.meetingParticipantsDidChange` and the view reloads.
- The "Find participants" button sends part of the transcript and manual notes to the configured provider.
- Each suggestion shows an info button that opens its excerpt on a line under the row.
- It shows an "Add" menu with "Add as new person" or a matching person and a dismiss button.
- The sheet always shows "AI may send part of this meeting to your provider."

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-participants-view.swift` | Code | line 24: MeetingPeopleSheet shows the people, the ways to add one and the suggestions |
| `native/sources/native-app/meeting-contact-resolver.swift` | Code | `MeetingContactResolver` resolves a contact through the contacts store before it is attached |
| `native/sources/native-app/controller.swift` | Code | Reads and writes participants off the main actor and posts the change notification |
| `native/sources/transcriber-core/dictation-store.swift` | Code | `attachMeetingParticipant` and `removeMeetingParticipant` store the people rows |
| `native/tests/transcriber-tests/meeting-participant-store-tests.swift` | Test | Covers attach, remove, suggestions and merge behavior |
| `native/tests/transcriber-tests/meeting-detail-chrome-tests.swift` | Test | Opens the sheet from Add people and from the Meetings list, and holds its size inside the window |
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Test | Checks that a meeting an account showed first is recorded with the guests of the Mac's copy |

Origin: upstream

### Related

- [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) - Shows notes, transcript and media for one meeting
- [People directory](#people-directory) - Browses the people found in meetings

---

## Save a participant as a contact

Make a new contact in Apple Contacts without leaving the meeting.

### How it works

- A user meets it from the "Create new contact…" item in the "Add person" menu of a meeting.
- The people popover of a meeting, opened with "Edit people…" (Shift-Command-P), holds the participants control.
- Its "Add person" menu lists "Enter a name…", "Choose from Contacts…" and "Create new contact…".
- The last item presents a sheet titled "New contact" with a "First name", a "Last name" and an "Email (optional)" field.
- The line "Enter a first or last name" explains when Save enables.
- While the write runs the sheet shows "Saving to Contacts…" and blocks the interactive dismissal, while "Cancel" stays enabled.
- `MeetingContactCreator.create` requests Contacts access, adds a `CNMutableContact` to the default container and returns a `MeetingParticipantDraft` built by `MeetingContactIdentity`.
- The participants view then attaches the returned person to the meeting.

### Limits

- "Save contact" stays disabled until the first or the last name holds a non-blank value.
- A refused permission shows the alert "Couldn't Save Contact" with an "Open System Settings" button.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-contact-creator.swift` | Code | line 48: MeetingContactCreator writes the contact and returns the participant draft |
| `native/sources/native-app/new-meeting-contact-view.swift` | Code | The "New contact" sheet with its three fields and its save button |
| `native/sources/native-app/meeting-participants-view.swift` | Code | The "Add person" menu and the attach call that adds the new person to the meeting |
| `native/sources/native-app/meeting-contact-identity.swift` | Code | Builds the participant snapshot from the saved contact |
| `native/tests/transcriber-tests/meeting-contact-identity-tests.swift` | Test | Checks that `NewMeetingContactDraft` requires a name and trims the saved fields |

Origin: upstream

### Related

- [Meeting participants](#meeting-participants) - Adds the people of a meeting to the detail view
- [People directory](#people-directory) - Browses the people of the meetings

---

## People directory

Browse the people of your meetings and open the meetings a person attended.

### How it works

#### Finding a person

- A user meets it on the "Meetings" screen, where the "Meetings view" picker switches between "Meetings" and "People".
- The "People" side of the picker shows a "Search people…" field, the shared `TranscriberSearchField` with its clear button and the people of the meetings.
- Typing filters the list through the people search of `GlobalSearchWorker`. An empty result shows "No people found."
- Choosing a person shows the name, the email address when the person has one and the meetings that person attended.
- "Show more meetings" appends the next page. Choosing a meeting opens it through `showMeetingDocument`.

#### Merging duplicates

- The same view lists "Possible duplicates" pairs with a "Review" button.
- A merge asks "Merge these people?" and keeps the name the user picks.
- A "Merged people" disclosure lists the earlier merges with an "Undo" button.
- The merge moves the voice prints and the speaker names of the person it removes onto the person it keeps, so the name in a transcript follows the merge.
- The merge also moves a place and its time zone as one pair. The preview names both halves. Undo takes both back.

#### How the rows look

- Each person row starts with a `PeopleMonogram`, a round badge that shows the initials of the name, so a long list has a shape to scan by.
- A search, a meeting load or a merge that fails writes a `PeopleErrorLine` under the list.
- The line carries a warning triangle and the reason, so the failure never rests on color alone.
- The global search panel draws the person rows of its "People" scope as one-line rows with the initials of the name.

### Limits

- The undo moves the voice prints and the speaker names back, except a row that was removed after the merge.
- A name that was cleared, rejected, withdrawn by the matcher, removed by an undo of a review or deleted with its meeting is not given back to the person it came from.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meetings-view.swift` | Code | line 1737: MeetingPeopleDirectory holds the search field, the person list and the merge review that the "Meetings view" picker switches to |
| `native/sources/native-app/global-search-worker.swift` | Code | `duplicatePeople`, `mergePeople` and `undoPeopleMerge` behind the directory |
| `native/sources/transcriber-core/dictation-store.swift` | Code | `searchMeetingPeople`, `duplicateMeetingPeople`, `mergeMeetingPeople` and `undoMeetingPeopleMerge` |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Code | line 1910: moveSpeakerRows moves the voice prints and the speaker names onto the kept person, copies the rejections and journals the rows for the undo |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Code | line 1998: restoreSpeakerRows returns the moved voice prints, names and dropped name entries to their own people when the merge is undone |
| `native/sources/native-app/controller.swift` | Code | `showMeetingDocument` opens the meeting a person attended |
| `native/tests/transcriber-tests/meeting-participant-store-tests.swift` | Test | Checks the people search, the duplicate pairs, a merge and its undo |
| `native/tests/transcriber-tests/speaker-merge-dropped-undo-tests.swift` | Test | Checks that a merge undo returns a dropped name to its own person, that a dismissed name stays dismissed and that deleting a meeting removes the record |

Origin: fork-changed (speaker-identification)

### Related

- [Meetings screen](features--meetings-library-meetings-list.md#meetings-screen) - The meetings screen that carries the picker
- [Meeting participants](#meeting-participants) - Adds the people that the directory lists
- [People page](features--meetings-library-people-page.md#people-page) - The people page, its merges and the undo

---

## Voice samples of a person

Listen to the stored voice of a person and delete samples you no longer need.

### How it works

#### The Voice cell

- A user meets it on the People screen, in the Voice column of each row under "Voices" and in the Command-K panel of the selected person.
- The Voice cell of a person's row counts the stored samples, such as "3 samples", beside a round play button and the sample drawn as bars.
- A person whose samples are all gone reads "No voice yet" in the tertiary ink and has no button.

#### Playing a sample

- The play button, Space on the selected row and "Play sample" in the Command-K panel play the newest sample of that person.
- The row reads it on its own when the person is not the selected one, so a row plays without waiting for a selection to load.
- `SpeakerSamplePlayer` takes the stored start and end, pulls them inside the recording that is still on disk, starts at the first bound and stops itself when the span has played.
- Only one sample plays at a time, so starting another stops the one before.
- The button turns into a stop button while the sample plays. Space, the button or the panel then stops it.
- A stop pressed while the file opens or right after the sound starts silences the sample at once.
- A resumed meeting has one recording per session. The sample plays from the one of the session that shows its label.
- Leaving the screen stops the sound.

#### Deleting a sample

- "Delete a sample" sits in the Command-K panel and in the right-click menu of the row. It lists the samples of the person by meeting and day.
- A choice asks "Delete this voice sample?" and the dialog says "The meeting and its transcript stay as they are." It offers "Delete sample" and "Cancel".
- A delete removes that one sample and then rebuilds the automatic names the sample backed.
- The deleted row leaves the list at once, even when the read that follows fails.
- When no sample of the person is left, the automatic name goes and the label may take the next voice that matches.
- While voice memory is on, a second stored sample can keep the name and the score follows the samples that remain.
- While it is off, the matcher does not run and the automatic names of that person are removed.
- A name a user confirmed stays as it is.
- The sample removal and the name changes are one write, so a failure leaves both as they were.
- Deleting the last sample of a person removes the person from "Voices". The selection moves to the row that took its place.

### Limits

- A recording that is not kept or a label that more than one session shows leaves a note in the bar.
- The note reads "No kept recording is known to hold this sample, so it cannot play."
- A file that cannot be read leaves "The recording of this meeting could not be read."
- A sample with no stored start and end or a range outside the file leaves "This sample has no playable range in the recording."
- When the sound output refuses to start, the bar says "The sound output could not start, so this sample cannot play."
- A delete that fails says "That sample could not be deleted." in a note pinned at the bottom of the screen.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/people-table.swift` | Code | line 397: PeopleVoiceCell shows the play button and the sample count of a row |
| `native/sources/native-app/people-view-model.swift` | Code | line 818: firstSample finds the sample a row plays, from the open person's list or read on its own |
| `native/sources/native-app/people-view-model.swift` | Code | line 645: deleteSample removes one sample, reads the person's samples again and keeps a failure message for the page |
| `native/sources/native-app/speaker-sample-player.swift` | Code | line 91: playableRange decides from the kept recording whether a stored range can play |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Code | line 204: removeVoiceSample deletes a sample and rebuilds the automatic names it backed in one transaction |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Code | line 189: meetingIDsWithAutomaticNames lists the meetings where the matcher, not a user, named the person |
| `native/sources/native-app/people-view.swift` | Code | Plays the newest sample on Space or the row's button, lists "Delete a sample" in the panel, asks before a delete and pins the error note for a failed delete |
| `native/tests/transcriber-tests/speaker-sample-player-tests.swift` | Test | Checks the range pulled inside the file, a missing recording, a missing stored range, a range past the end of the file and a file that is not audio |
| `native/tests/transcriber-tests/speaker-sample-removal-tests.swift` | Test | Checks that deleting the only sample behind an automatic name removes that name, that the label then matches the next clear voice, that a second sample keeps the name and that a confirmed name survives |
| `native/tests/transcriber-tests/speaker-sample-removal-atomic-tests.swift` | Test | Forces a failing rename and checks that the sample and its automatic name stay as they were |
| `native/tests/transcriber-tests/speaker-playback-export-tests.swift` | Test | Checks that a silent sample starts and stops, that the file opens and the sound starts off the main thread, that a stop while the file opens keeps it silent and that a stop while the sample starts silences it |
| `native/tests/transcriber-tests/speaker-people-page-tests.swift` | Test | Checks that a failed sample read keeps its note and clears it when another person is selected |

Origin: fork-added (people-page)

### Related

- [People page](features--meetings-library-people-page.md#people-page) - The page that lists the people and opens their samples
- [Name a speaker](features--meetings-library-speaker-names.md#name-a-speaker) - Teaches the voice that a stored sample keeps
- [Forget stored voices](#forget-stored-voices) - Deletes every sample of a person at once

---

## Forget stored voices

Remove a stored voice you no longer want, for one person or for this whole Mac.

### How it works

#### Where you meet it

- A user meets both in the Command-K panel of the People screen. "Forget voice…" belongs to the selected person and "Forget all voices…" to the screen.
- The second also sits in the "Voice settings and calibration…" sheet.

#### The voice of one person

- "Forget voice…" is drawn in coral and answers Control X. A right click on a person row offers it too.
- The confirmation title starts with "Forget the voice of", then the name of the person and a question mark.
- The destructive choice is "Forget voice" and the other is "Cancel".
- The message reads "Deletes every stored voice sample of this person and the automatic speaker names and rejections that came with them. Names you confirmed and transcripts stay as they are."
- A forget that lands removes the person from "Voices". The selection moves to the row that took its place. The action bar says "Voice forgotten".

#### Every stored voice

- "Forget all voices…" is drawn in coral in the panel. The "Forget all voices" button sits in the sheet.
- The confirmation asks "Forget all voices?", with the choices "Forget all voices" and "Cancel".
- The message reads "Deletes every stored voice sample, automatic speaker name and rejection on this Mac. Names you confirmed, meetings, people and transcripts stay."

#### What stays after a forget

- One person's forget removes the samples and the rejections of that person and the automatic names built from them.
- The meetings that carried such a name are read before the delete. Their labels are matched again when voice memory is on.
- A label takes another known voice only when automatic naming is on.
- "Forget all voices" removes every sample, every rejection and every automatic name on this Mac.
- Names you confirmed stay in both cases, with the meetings, the people and the transcripts.
- An undo of an earlier people merge still returns a confirmed name to the person it was confirmed for, because a forget leaves that name alone.
- It cannot bring back a name that was removed after the merge.

### Limits

- Both "Forget all voices" controls are disabled when the page lists no person with a stored voice and no unnamed voice, unless the People read failed, because the empty lists then prove nothing.
- A failed forget leaves the samples and the names as they were. The People screen then pins "That voice could not be forgotten." at its bottom and the person stays selected.
- A failed "Forget all voices" says "Voices could not be forgotten." and leaves the selected person, the sample list and the calibration table as they were.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/person-voice-detail-view.swift` | Code | line 60: ForgetAllVoicesButton draws the "Forget all voices" button of the voice settings sheet and its confirmation |
| `native/sources/native-app/people-view.swift` | Code | Lists "Forget voice…" and "Forget all voices…" in the panel, asks before each and shows the failure note |
| `native/sources/native-app/people-view-model.swift` | Code | line 678: forgetVoices runs the forget of one person off the main actor, clears the detail on success and keeps it on failure |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Code | line 216: forgetVoices reads the meetings with automatic names, deletes the voice rows and matches those labels again in one transaction |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Code | line 1880: forgetAllVoices deletes every voice print, every rejection and every automatic name on this Mac |
| `native/tests/transcriber-tests/speaker-sample-removal-tests.swift` | Test | Names `PeopleViewModel` and checks that forgetting a voice lets its labels match another known voice, that automatic names go with "Forget all voices" and that confirmed names stay |
| `native/tests/transcriber-tests/speaker-forget-merge-tests.swift` | Test | Checks that "Forget all voices" empties the prints and the rejections, keeps a confirmed name and its merge journal and keeps the undo of that merge |
| `native/tests/transcriber-tests/speaker-people-page-tests.swift` | Test | Checks that a failed forget returns false, keeps the selection, the samples and the calibration summary and sets the error message |

Origin: fork-added (people-page)

### Related

- [People page](features--meetings-library-people-page.md#people-page) - The page that holds both buttons
- [Voice samples of a person](#voice-samples-of-a-person) - The samples a forget removes
- [Voice memory](features--meeting-recording-speakers.md#voice-memory) - The setting that keeps voice samples

---

## Voice match calibration

Test the voice naming thresholds against the voices this Mac has confirmed.

### How it works

#### The card

- A user meets it in the "Calibration" section of the sheet that "Voice settings and calibration…" opens from the Command-K panel of the People screen.
- The "Calibration" card opens with a line that gives the number of confirmed samples and the number of meetings they come from, then says that each meeting is held out once and named from the others.
- Below the line a grid holds one row per threshold and four columns. The columns are "Threshold", "Right", "Wrong" and "No name".
- The thresholds come from a fixed list of eight values, from 0.40 to 0.75 in steps of 0.05. Each one prints with two decimals.
- Each rate prints as a whole percentage, rounded on its own, so the three rates of a row need not add up to 100.
- The row whose threshold sits within a small tolerance of the current automatic naming threshold is drawn in the accent color and carries the word "Current" in a fifth cell.
- The line under the grid reads "The row marked Current is the automatic naming threshold. Rates count samples, never names."

#### The replay

- Every confirmed sample of every person with a stored voice goes into the replay with the meeting it came from.
- Each meeting is held out in turn. The samples of the other meetings teach the matcher. The held-out samples are then named once for each threshold.
- That value stands in for both the suggestion threshold and the automatic naming threshold. The replay uses the current match margin and the current speech lengths.
- A sample named with the person it was taught as counts under "Right". A sample named with another person counts under "Wrong".
- A sample the pass left unnamed counts under "No name".
- That covers a weak score, a close second, a sample too short to name, a sample with no stored voice of the same model and a weaker sample of a person another label already took.
- The three rates are those counts over the total of the row, so every sample lands in exactly one column.
- The card shows a small progress indicator until the People list has been read and while people with voices wait for their first replay.
- A replay that works again takes back the page note an earlier failed replay left.
- The numbers are recomputed when the list of people changes and cleared when voices are forgotten.

### Limits

- When the stored samples come from fewer than two meetings, the card shows only "Calibration needs confirmed voice samples from at least two meetings."
- A calibration read that fails, a failed first People read and a forget whose re-read fails all show "Calibration could not be computed." instead.
- The card never blames a shortage of meetings for a read that did not happen and never waits for a replay that will not start.
- The card shows two totals and the rates. It shows no name, no contact and no voice vector. It reads the current settings and changes none of them.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/people-view.swift` | Code | line 2001: calibrationSection draws the "Calibration" card, its notes and the rate grid |
| `native/sources/native-app/people-view-model.swift` | Code | line 965: loadCalibration replays the thresholds over every confirmed sample off the main actor and keeps only the summary |
| `native/sources/native-app/people-view-model.swift` | Code | line 326: calibrationSteps lists the thresholds the table replays |
| `native/sources/transcriber-core/speaker-threshold-calibration.swift` | Code | line 80: leaveOneMeetingOut holds each meeting out in turn and counts the right, wrong and unnamed samples of every step |
| `native/sources/transcriber-core/speaker-voiceprint-matcher.swift` | Code | line 141: match scores the held-out samples against the people of the other meetings and decides which name each one gets |
| `native/tests/transcriber-tests/speaker-threshold-calibration-tests.swift` | Test | Checks one row per step, the counts each step keeps, empty inputs, a clear voice named right, a high threshold that leaves voices unnamed, a confusable voice counted wrong, a meeting that never teaches its own samples, a foreign model key that never matches, rates that add to one and a row that holds counts only |
| `native/tests/transcriber-tests/people-view-model-tests.swift` | Test | The "Calibration reports counts without names" test checks the step count, the counts at loose and strict thresholds and that no person name reaches the summary |

Origin: fork-added (people-page)

### Related

- [People page](features--meetings-library-people-page.md#people-page) - The page that carries the "Calibration" section
- [Voice samples of a person](#voice-samples-of-a-person) - The confirmed samples the table counts
- [Automatic speaker naming](features--meeting-recording-speakers.md#automatic-speaker-naming) - The naming pass whose thresholds the table replays
