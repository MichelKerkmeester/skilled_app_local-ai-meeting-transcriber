---
title: "Skilled Transcriber app: MEETINGS LIBRARY"
description: "Feature catalog for the MEETINGS LIBRARY category of the app skill."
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

# Skilled Transcriber app: MEETINGS LIBRARY

## Meeting participants

The meeting participants control lists the people attached to a meeting and lets the user add, remove and find them.

The user opens it with "Add people" in the header of a meeting without people, with "Edit people…" in the menu under the people count, with Shift-Command-P, or with "Edit people…" on a row of the Meetings list, which opens the meeting with the sheet up.

### How It Works

The header reads "Add people" when the meeting has no participants. Otherwise it shows the faces and a count. A face opens the card of that person. The count opens a menu with one row per person, drawn with their initials, and "Edit people…" as the last row. The editor is a "People" sheet with a row per participant and a remove button on each. The sheet stays inside the window at every zoom and its list scrolls.

A recording that starts for a calendar meeting takes over the people invited to it, from macOS Calendar or from a connected account. When both have the meeting, the people of both copies count once each, whichever copy the list shows. A meeting page made before the start follows a change of the invited people when macOS Calendar reports one. It loses people only once every calendar has answered about the time of the meeting since the app started. Until then, such as after a start without a connection, people are only added. The page follows once more when the last answer arrives. A person you removed stays removed.

The "Add person" menu offers "Enter a name…", "Choose from Contacts…" and "Create new contact…". A typed name is attached as a manual participant. A chosen contact is resolved through `MeetingContactResolver` and attached with `attachMeetingParticipant`. Attaching or removing a person posts `.meetingParticipantsDidChange` and the view reloads.

The "Find participants" button sends part of the transcript and manual notes to the configured provider. Each suggestion shows an info button that opens its excerpt on a line under the row, an "Add" menu with "Add as new person" or a matching person and a dismiss button. The sheet always shows "AI may send part of this meeting to your provider."

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-participants-view.swift` | Handler | line 24: MeetingPeopleSheet shows the people, the ways to add one and the suggestions |
| `native/sources/native-app/meeting-contact-resolver.swift` | Shared | `MeetingContactResolver` resolves a contact through the contacts store before it is attached |
| `native/sources/native-app/controller.swift` | Handler | Reads and writes participants off the main actor and posts the change notification |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | `attachMeetingParticipant` and `removeMeetingParticipant` store the people rows |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-participant-store-tests.swift` | Automated test | Covers attach, remove, suggestions and merge behavior |
| `native/tests/transcriber-tests/meeting-detail-chrome-tests.swift` | Automated test | Opens the sheet from Add people and from the Meetings list, and holds its size inside the window |
| `native/tests/transcriber-tests/meeting-notification-controller-tests.swift` | Automated test | Checks that a meeting an account showed first is recorded with the guests of the Mac's copy |

### Related

- Origin: upstream
- [Meeting detail view](features--meetings-library-meeting-detail.md#meeting-detail-view) - Shows notes, transcript and media for one meeting
- [People directory](#people-directory) - Browses the people found in meetings

## Save a participant as a contact

The participants menu opens a sheet that writes a new person to Apple Contacts and attaches that person to the meeting.

A user meets it from the "Create new contact…" item in the "Add person" menu of a meeting.

### How It Works

The people popover of a meeting, opened with "Edit people…" (Shift-Command-P), holds the participants control. Its "Add person" menu lists "Enter a name…", "Choose from Contacts…" and "Create new contact…". The last item presents a sheet titled "New contact" with a "First name", a "Last name" and an "Email (optional)" field, and the line "Enter a first or last name" explains when Save enables.

"Save contact" stays disabled until the first or the last name holds a non-blank value. While the write runs the sheet shows "Saving to Contacts…" and blocks the interactive dismissal, while "Cancel" stays enabled.

`MeetingContactCreator.create` requests Contacts access, adds a `CNMutableContact` to the default container and returns a `MeetingParticipantDraft` built by `MeetingContactIdentity`. A refused permission shows the alert "Couldn't Save Contact" with an "Open System Settings" button. The participants view then attaches the returned person to the meeting.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-contact-creator.swift` | Shared | line 48: MeetingContactCreator writes the contact and returns the participant draft |
| `native/sources/native-app/new-meeting-contact-view.swift` | Handler | The "New contact" sheet with its three fields and its save button |
| `native/sources/native-app/meeting-participants-view.swift` | Handler | The "Add person" menu and the attach call that adds the new person to the meeting |
| `native/sources/native-app/meeting-contact-identity.swift` | Shared | Builds the participant snapshot from the saved contact |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-contact-identity-tests.swift` | Automated test | Checks that `NewMeetingContactDraft` requires a name and trims the saved fields |

### Related

- Origin: upstream
- [Meeting participants](#meeting-participants) - Adds the people of a meeting to the detail view
- [People directory](#people-directory) - Browses the people of the meetings

## People directory

The people view of the meetings screen lists the people of the meetings and opens the meetings that each person attended.

A user meets it on the "Meetings" screen, where the "Meetings view" picker switches between "Meetings" and "People".

### How It Works

The "People" side of the picker shows a "Search people…" field, the shared `TranscriberSearchField` with its clear button, and the people of the meetings. Typing filters the list through the people search of `GlobalSearchWorker`. An empty result shows "No people found."

Choosing a person shows the name, the email address when the person has one, and the meetings that person attended. "Show more meetings" appends the next page. Choosing a meeting opens it through `showMeetingDocument`.

The same view lists "Possible duplicates" pairs with a "Review" button. A merge asks "Merge these people?" and keeps the name the user picks. A "Merged people" disclosure lists the earlier merges with an "Undo" button. The merge moves the voice prints and the speaker names of the person it removes onto the person it keeps, so the name in a transcript follows the merge. The merge also moves a place and its time zone as one pair, and its preview names both halves, and undo takes both back. The undo moves them back, except a row that was removed after the merge. A name that was cleared, rejected, withdrawn by the matcher, removed by an undo of a review or deleted with its meeting is not given back to the person it came from.

Each person row starts with a `PeopleMonogram`, a round badge that shows the initials of the name, so a long list has a shape to scan by. A search, a meeting load or a merge that fails writes a `PeopleErrorLine` under the list, a line with a warning triangle and the reason, so the failure never rests on color alone. The global search panel draws the person rows of its "People" scope as one-line rows with the initials of the name.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meetings-view.swift` | Handler | line 1737: MeetingPeopleDirectory holds the search field, the person list and the merge review that the "Meetings view" picker switches to |
| `native/sources/native-app/global-search-worker.swift` | Shared | `duplicatePeople`, `mergePeople` and `undoPeopleMerge` behind the directory |
| `native/sources/transcriber-core/dictation-store.swift` | Shared | `searchMeetingPeople`, `duplicateMeetingPeople`, `mergeMeetingPeople` and `undoMeetingPeopleMerge` |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1910: moveSpeakerRows moves the voice prints and the speaker names onto the kept person, copies the rejections and journals the rows for the undo |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1998: restoreSpeakerRows returns the moved voice prints, names and dropped name entries to their own people when the merge is undone |
| `native/sources/native-app/controller.swift` | Handler | `showMeetingDocument` opens the meeting a person attended |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-participant-store-tests.swift` | Automated test | Checks the people search, the duplicate pairs, a merge and its undo |
| `native/tests/transcriber-tests/speaker-merge-dropped-undo-tests.swift` | Automated test | Checks that a merge undo returns a dropped name to its own person, that a dismissed name stays dismissed and that deleting a meeting removes the record |

### Related

- Origin: fork-changed (speaker-identification)
- [Meetings screen](features--meetings-library-meetings-list.md#meetings-screen) - The meetings screen that carries the picker
- [Meeting participants](#meeting-participants) - Adds the people that the directory lists
- [People page](features--meetings-library-people-page.md#people-page) - The people page, its merges and the undo

## Voice samples of a person

The People table plays the newest stored voice sample of a person from the row, and the Command-K panel deletes the samples one by one.

A user meets it on the People screen, in the Voice column of each row under "Voices" and in the Command-K panel of the selected person.

### How It Works

The Voice cell of a person's row counts the stored samples, such as "3 samples", beside a round play button and the sample drawn as bars. A person whose samples are all gone reads "No voice yet" in the tertiary ink and has no button.

The play button, Space on the selected row and "Play sample" in the Command-K panel play the newest sample of that person. The row reads it on its own when the person is not the selected one, so a row plays without waiting for a selection to load. `SpeakerSamplePlayer` takes the stored start and end, pulls them inside the recording that is still on disk, starts at the first bound and stops itself when the span has played. Only one sample plays at a time, so starting another stops the one before. The button turns into a stop button while the sample plays, and Space, the button or the panel then stops it. A stop pressed while the file opens or right after the sound starts silences the sample at once. A resumed meeting has one recording per session, and the sample plays from the one of the session that shows its label. A recording that is not kept, or a label that more than one session shows, leaves the note "No kept recording is known to hold this sample, so it cannot play." in the bar. A file that cannot be read leaves "The recording of this meeting could not be read." A sample with no stored start and end, or a range outside the file, leaves "This sample has no playable range in the recording." When the sound output refuses to start, the bar says "The sound output could not start, so this sample cannot play." Leaving the screen stops the sound.

"Delete a sample" in the Command-K panel, and in the right-click menu of the row, lists the samples of the person by meeting and day. A choice asks "Delete this voice sample?" and the dialog says "The meeting and its transcript stay as they are." It offers "Delete sample" and "Cancel". A delete removes that one sample and then rebuilds the automatic names the sample backed. The deleted row leaves the list at once, even when the read that follows fails. When no sample of the person is left, the automatic name goes and the label may take the next voice that matches. While voice memory is on, a second stored sample can keep the name and the score follows the samples that remain. While it is off, the matcher does not run and the automatic names of that person are removed. A name a user confirmed stays as it is. The sample removal and the name changes are one write, so a failure leaves both as they were. Deleting the last sample of a person removes the person from "Voices", and the selection moves to the row that took its place. A delete that fails says "That sample could not be deleted." in a note pinned at the bottom of the screen.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/people-table.swift` | Handler | line 397: PeopleVoiceCell shows the play button and the sample count of a row |
| `native/sources/native-app/people-view-model.swift` | Handler | line 818: firstSample finds the sample a row plays, from the open person's list or read on its own |
| `native/sources/native-app/people-view-model.swift` | Handler | line 645: deleteSample removes one sample, reads the person's samples again and keeps a failure message for the page |
| `native/sources/native-app/speaker-sample-player.swift` | Shared | line 91: playableRange decides from the kept recording whether a stored range can play |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Shared | line 204: removeVoiceSample deletes a sample and rebuilds the automatic names it backed in one transaction |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 189: meetingIDsWithAutomaticNames lists the meetings where the matcher, not a user, named the person |
| `native/sources/native-app/people-view.swift` | Handler | Plays the newest sample on Space or the row's button, lists "Delete a sample" in the panel, asks before a delete and pins the error note for a failed delete |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-sample-player-tests.swift` | Automated test | Checks the range pulled inside the file, a missing recording, a missing stored range, a range past the end of the file and a file that is not audio |
| `native/tests/transcriber-tests/speaker-sample-removal-tests.swift` | Automated test | Checks that deleting the only sample behind an automatic name removes that name, that the label then matches the next clear voice, that a second sample keeps the name and that a confirmed name survives |
| `native/tests/transcriber-tests/speaker-sample-removal-atomic-tests.swift` | Automated test | Forces a failing rename and checks that the sample and its automatic name stay as they were |
| `native/tests/transcriber-tests/speaker-playback-export-tests.swift` | Automated test | Checks that a silent sample starts and stops, that the file opens and the sound starts off the main thread, that a stop while the file opens keeps it silent and that a stop while the sample starts silences it |
| `native/tests/transcriber-tests/speaker-people-page-tests.swift` | Automated test | Checks that a failed sample read keeps its note and clears it when another person is selected |

### Related

- Origin: fork-added (people-page)
- [People page](features--meetings-library-people-page.md#people-page) - The page that lists the people and opens their samples
- [Name a speaker](features--meetings-library-speaker-names.md#name-a-speaker) - Teaches the voice that a stored sample keeps
- [Forget stored voices](#forget-stored-voices) - Deletes every sample of a person at once

## Forget stored voices

The People screen forgets the voice of one person or every stored voice on this Mac.

A user meets both in the Command-K panel of the People screen. "Forget voice…" belongs to the selected person and "Forget all voices…" to the screen. The second also sits in the "Voice settings and calibration…" sheet.

### How It Works

#### The voice of one person

"Forget voice…" is drawn in coral and answers Control X; a right click on a person row offers it too. The confirmation title starts with "Forget the voice of", then the name of the person and a question mark. The destructive choice is "Forget voice" and the other is "Cancel". The message reads "Deletes every stored voice sample of this person and the automatic speaker names and rejections that came with them. Names you confirmed and transcripts stay as they are." A forget that lands removes the person from "Voices", the selection moves to the row that took its place, and the action bar says "Voice forgotten".

#### Every stored voice

"Forget all voices…" is drawn in coral in the panel, and the "Forget all voices" button sits in the sheet. Both are disabled when the page lists no person with a stored voice and no unnamed voice, unless the People read failed, because the empty lists then prove nothing. The confirmation asks "Forget all voices?", with the choices "Forget all voices" and "Cancel", and the message reads "Deletes every stored voice sample, automatic speaker name and rejection on this Mac. Names you confirmed, meetings, people and transcripts stay."

#### What stays after a forget

One person's forget removes the samples and the rejections of that person and the automatic names built from them. The meetings that carried such a name are read before the delete, and their labels are matched again when voice memory is on. A label takes another known voice only when automatic naming is on. "Forget all voices" removes every sample, every rejection and every automatic name on this Mac.

Names you confirmed stay in both cases, with the meetings, the people and the transcripts. An undo of an earlier people merge still returns a confirmed name to the person it was confirmed for, because a forget leaves that name alone. It cannot bring back a name that was removed after the merge.

#### When a forget fails

A failed forget leaves the samples and the names as they were. The People screen then pins "That voice could not be forgotten." at its bottom and the person stays selected. A failed "Forget all voices" says "Voices could not be forgotten." and leaves the selected person, the sample list and the calibration table as they were.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/person-voice-detail-view.swift` | Handler | line 60: ForgetAllVoicesButton draws the "Forget all voices" button of the voice settings sheet and its confirmation |
| `native/sources/native-app/people-view.swift` | Handler | Lists "Forget voice…" and "Forget all voices…" in the panel, asks before each and shows the failure note |
| `native/sources/native-app/people-view-model.swift` | Handler | line 678: forgetVoices runs the forget of one person off the main actor, clears the detail on success and keeps it on failure |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Shared | line 216: forgetVoices reads the meetings with automatic names, deletes the voice rows and matches those labels again in one transaction |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1880: forgetAllVoices deletes every voice print, every rejection and every automatic name on this Mac |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-sample-removal-tests.swift` | Automated test | Names `PeopleViewModel` and checks that forgetting a voice lets its labels match another known voice, that automatic names go with "Forget all voices" and that confirmed names stay |
| `native/tests/transcriber-tests/speaker-forget-merge-tests.swift` | Automated test | Checks that "Forget all voices" empties the prints and the rejections, keeps a confirmed name and its merge journal and keeps the undo of that merge |
| `native/tests/transcriber-tests/speaker-people-page-tests.swift` | Automated test | Checks that a failed forget returns false, keeps the selection, the samples and the calibration summary and sets the error message |

### Related

- Origin: fork-added (people-page)
- [People page](features--meetings-library-people-page.md#people-page) - The page that holds both buttons
- [Voice samples of a person](#voice-samples-of-a-person) - The samples a forget removes
- [Voice memory](features--meeting-recording-speakers.md#voice-memory) - The setting that keeps voice samples

## Voice match calibration

The People screen replays every automatic naming threshold over the confirmed voice samples and shows how often each one named them right, wrong or not at all.

A user meets it in the "Calibration" section of the sheet that "Voice settings and calibration…" opens from the Command-K panel of the People screen.

### How It Works

The "Calibration" card opens with a line that gives the number of confirmed samples and the number of meetings they come from, then says that each meeting is held out once and named from the others. Below the line a grid holds one row per threshold and four columns. The columns are "Threshold", "Right", "Wrong" and "No name". The thresholds come from a fixed list of eight values, from 0.40 to 0.75 in steps of 0.05, and each one prints with two decimals. Each rate prints as a whole percentage, rounded on its own, so the three rates of a row need not add up to 100.

Every confirmed sample of every person with a stored voice goes into the replay with the meeting it came from. Each meeting is held out in turn, the samples of the other meetings teach the matcher, and then the held-out samples are named once for each threshold. That value stands in for both the suggestion threshold and the automatic naming threshold, and the replay uses the current match margin and the current speech lengths. A sample named with the person it was taught as counts under "Right". A sample named with another person counts under "Wrong". A sample the pass left unnamed counts under "No name", and that covers a weak score, a close second, a sample too short to name, a sample with no stored voice of the same model and a weaker sample of a person another label already took. The three rates are those counts over the total of the row, so every sample lands in exactly one column.

The row whose threshold sits within a small tolerance of the current automatic naming threshold is drawn in the accent color and carries the word "Current" in a fifth cell, and the line under the grid reads "The row marked Current is the automatic naming threshold. Rates count samples, never names." Until the People list has been read, and while people with voices wait for their first replay, the card shows a small progress indicator. When the stored samples come from fewer than two meetings, the card shows only "Calibration needs confirmed voice samples from at least two meetings." A calibration read that fails, a failed first People read, and a forget whose re-read fails all show "Calibration could not be computed." instead, so the card never blames a shortage of meetings for a read that did not happen and never waits for a replay that will not start. A replay that works again takes back the page note an earlier failed replay left. The card shows two totals and the rates, and no name, no contact and no voice vector. It reads the current settings and changes none of them. The numbers are recomputed when the list of people changes and cleared when voices are forgotten.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/people-view.swift` | Handler | line 2001: calibrationSection draws the "Calibration" card, its notes and the rate grid |
| `native/sources/native-app/people-view-model.swift` | Handler | line 965: loadCalibration replays the thresholds over every confirmed sample off the main actor and keeps only the summary |
| `native/sources/native-app/people-view-model.swift` | Handler | line 326: calibrationSteps lists the thresholds the table replays |
| `native/sources/transcriber-core/speaker-threshold-calibration.swift` | Shared | line 80: leaveOneMeetingOut holds each meeting out in turn and counts the right, wrong and unnamed samples of every step |
| `native/sources/transcriber-core/speaker-voiceprint-matcher.swift` | Shared | line 141: match scores the held-out samples against the people of the other meetings and decides which name each one gets |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-threshold-calibration-tests.swift` | Automated test | Checks one row per step, the counts each step keeps, empty inputs, a clear voice named right, a high threshold that leaves voices unnamed, a confusable voice counted wrong, a meeting that never teaches its own samples, a foreign model key that never matches, rates that add to one and a row that holds counts only |
| `native/tests/transcriber-tests/people-view-model-tests.swift` | Automated test | The "Calibration reports counts without names" test checks the step count, the counts at loose and strict thresholds and that no person name reaches the summary |

### Related

- Origin: fork-added (people-page)
- [People page](features--meetings-library-people-page.md#people-page) - The page that carries the "Calibration" section
- [Voice samples of a person](#voice-samples-of-a-person) - The confirmed samples the table counts
- [Automatic speaker naming](features--meeting-recording-speakers.md#automatic-speaker-naming) - The naming pass whose thresholds the table replays
