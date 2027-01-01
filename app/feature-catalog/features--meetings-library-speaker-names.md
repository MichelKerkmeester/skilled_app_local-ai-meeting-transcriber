---
title: "Skilled Transcriber app: MEETINGS LIBRARY"
description: "Feature catalog for the MEETINGS LIBRARY category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "name a speaker"
  - "who is this speaker"
  - "click a speaker label"
  - "clear a speaker name"
  - "speaker name suggestions"
  - "suggested speaker name"
  - "accept a suggested name"
  - "reject a suggested name"
  - "speaker names in exports, summaries and chat"
  - "speaker names in exports"
  - "speaker names in the summary"
  - "speaker names in chat"
  - "speaker names after a re-transcription"
  - "re-transcription speaker names"
  - "names lost after re-transcription"
  - "assign a dropped name"
  - "review older meetings for speaker names"
  - "review older meetings"
  - "older meeting speaker review"
  - "name speakers in older meetings"
---

# Skilled Transcriber app: MEETINGS LIBRARY

## Name a speaker

The avatar or name in a transcript row's speaker column opens the shared people panel that names the person who spoke.

A user meets it on the approved meeting page. Every saved turn keeps its time link in the leading gutter, its avatar and name in the speaker column and its message text beside them.

### How It Works

#### The speaker column

`MeetingTranscriptView.transcriptTurn` builds each saved row through `TranscriberTranscriptTurn`. It wraps the avatar and name in `TranscriptSpeakerPicker.trigger`, so a click on either one opens the shared action panel. `MeetingSpeakerChip.title` only supplies the display name for that column. It does not draw a separate chip above the message.

Whole-speaker picks apply only to generic numbered labels. Reserved labels such as You or Others and labels that already hold a name use per-line picks instead. The panel explains when only one line can change.

#### The shared action panel

The panel has the query label "Search people" and the placeholder "Search people…". It lists the people, "New person…" and "Just this line". A named speaker also has "Clear name". "New person…" opens the "New person" alert with a Name field and Add and Cancel buttons. An existing typed name chooses that person instead of creating a duplicate.

A whole-speaker pick assigns and locks the name and teaches the voice. The applied name appears in the speaker column without changing the stored words. "Clear name" removes the applied name and stops that label's stored voice from teaching the person.

#### One stored line

"Just this line" opens the same people choices for one stored line. The writer moves that line to a fresh numbered label before it assigns the person, so the other lines keep their speaker. The saved toast offers Undo. Undo restores the earlier label and name when the store accepts the write.

A failed write leaves the stored label and name as they were and shows the failure in the toast. A line that moved or changed before the write is not rewritten.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-transcript-view.swift` | Handler | line 320: MeetingTranscriptView.transcriptTurn wraps the row avatar and name in the speaker picker trigger |
| `native/sources/native-app/transcript-speaker-picker.swift` | Handler | line 63: TranscriptSpeakerPicker.trigger opens Search people and TranscriptSpeakerPicker.sections builds the people, New person, Just this line and Clear name choices |
| `native/sources/native-app/transcript-speaker-picker.swift` | Handler | line 249: TranscriptSpeakerPickWriter saves a whole-speaker or one-line pick and its Undo |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | `speakerSections` supplies the people and `applySpeakerPick` writes the choice and offers Undo |
| `native/sources/native-app/design-system/molecules/transcript-turn.swift` | Shared | line 17: TranscriberTranscriptTurn draws the leading time gutter, speaker column and message text |
| `native/sources/native-app/meeting-speaker-assignment-view.swift` | Shared | line 793: MeetingSpeakerChip.title is only the display-name helper |
| `native/sources/native-app/meeting-speaker-assignment-view.swift` | Handler | line 22: MeetingSpeakerNamesModel.assign assigns a person and addOrChoosePerson adds or chooses a typed name |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/transcript-turns-tests.swift` | Automated test | Checks the speaker-column choices, whole-speaker and one-line picks, Clear name and label restoration |
| `native/tests/transcriber-tests/speaker-picker-add-person-tests.swift` | Automated test | Checks New person, an existing typed name, saved writes, Undo and refused writes |
| `native/tests/transcriber-tests/speaker-assignment-service-tests.swift` | Automated test | Checks that a chosen name is applied and locked and that it teaches the voice |
| `native/tests/transcriber-tests/meeting-page-tests.swift` | Automated test | Checks the saved gutter row and its speaker picker on the meeting page |

### Related

- Origin: fork-added (speaker-identification)
- [Speaker name suggestions](#speaker-name-suggestions) - Proposed names that wait above the transcript for review
- [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) - The transcript whose gutter rows carry the speaker column
- [Speaker labels](features--meeting-recording-speakers.md#speaker-labels) - Where the generic labels come from

## Speaker name suggestions

A name the voice matcher is not sure enough to apply waits as a chip above the transcript until the user accepts or rejects it.

A user meets the chips at the top of the transcript of an open meeting, while the "Transcript" side of the document picker is chosen.

### How It Works

#### When a chip appears

The automatic pass stores a waiting suggestion for a label that clears the suggestion floor and the margin but scores under the level that names it on its own. With automatic naming off, a label that clears the floor and the margin waits as a suggestion whatever its score. The meeting detail view draws one chip for every waiting row of the open meeting, in speaker label order. A label can wait on more than one audio route, so one label can hold more than one chip.

#### What a chip says

The chip joins the speaker label, the words "may be" and the display name of the person, so one reads "Speaker 1 may be" followed by that name, which is set in medium weight. When the stored name of the person cannot be read, the chip falls back to "a known voice". A Use button accepts the suggestion, with help text Use this name. The wide form has a Not this person button and the narrow form an xmark, both with help text Not this person.

#### Accepting and rejecting

Accepting writes the person as a stated name on that label of this meeting. The chip passes the person it shows, so a suggestion replaced since the chip was drawn is refused rather than applied for a person the user never saw, and a second press after the first one saved reports no failure. The row keeps the batch of the suggestion, so an undo of the review also takes the accept back. The label's stored voice is marked as that person's, so it can teach later matches. The transcript then shows the name in place of the generic label. Accepting also removes the rows the same label held on other audio routes, so its other chips go. Rejecting records that the label is not that person, takes the waiting name away and stops the label's stored voice from teaching. The rejection is remembered, so every later pass skips that person for that label.

#### No text is changed

A suggestion never changes any text. The saved transcript keeps its generic speaker labels. An applied name reaches the view, the export, the copied text and the summary input. A failed save shows "That change could not be saved." under the chips and the waiting name stays.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-speaker-assignment-view.swift` | Handler | line 956: MeetingSpeakerSuggestionChips draws one row per waiting name with Use and Not this person controls |
| `native/sources/native-app/meeting-speaker-assignment-view.swift` | Handler | line 135: suggestions keeps only the rows that still wait and orders them by speaker label |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Handler | line 60: accept turns the waiting row into a stated name and keeps its batch |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Handler | line 95: reject records the refusal and then lets the store drop the name |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 761: rejectSpeaker stores the rejection and takes the name and the teaching off that label and person |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1595: speakerDisplayNames resolves applied rows only, so a waiting name never reaches a line |
| `native/sources/transcriber-core/speaker-voiceprint-matcher.swift` | Shared | line 141: match proposes a name only above the floor, so a weak lead stays unnamed |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | Places the chips above the transcript while the transcript side of the document picker is chosen |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-assignment-service-tests.swift` | Automated test | Names `SpeakerAssignmentService` and checks that accept applies the suggestion with its batch, that reject removes it and leaves a remembered rejection, and that a suggested name stays out of the transcript |
| `native/tests/transcriber-tests/speaker-store-rule-tests.swift` | Automated test | Names `rejectSpeaker` and checks that a rejection withdraws the name on every route and stays keyed by label |
| `native/tests/transcriber-tests/speaker-meeting-view-tests.swift` | Automated test | Hosts the meeting detail view and checks that a shown name follows a rename while the view is open |

### Related

- Origin: fork-added (speaker-identification)
- [Name a speaker](#name-a-speaker) - Names a speaker from the speaker column through Search people
- [People directory](features--meetings-library-people.md#people-directory) - The people a waiting name can belong to
- [Voice memory](features--meeting-recording-speakers.md#voice-memory) - The stored voices behind a suggestion

## Speaker names in exports, summaries and chat

An applied speaker name stands in for its speaker label wherever the transcript is read, while the saved transcript keeps the label.

A user meets the names in the meeting view, in "Copy transcript" and in the export menu. The same names reach the command line, the generated summary, meeting chat and the answers that cite a meeting.

### How It Works

#### The label rule

`SpeakerNameLayer` rewrites one line at a time and changes only the label at the start of the line. Only a numbered label can take a name. A line that opens with "Speaker 1" or "Local speaker 1" is a candidate, and the label may follow a bracketed time and one space. The same words later in the line are part of what was said and stay as they are. The reserved labels never change, and they are "You", "Others", "Local speaker", "Multiple speakers" and "Unknown speaker". A mapped name that is only an identifier is not shown, so a contact whose only name is an address or a phone number reads as the speaker label. A name that holds an at sign is an address. A phone number is a name with at least one digit, no letter, and only spaces and the characters "+", "-", "(", ")" and "." besides. A name is folded onto one line and trimmed, and an empty name leaves the label.

#### Where the name appears

The meeting view shows the applied name in the fixed speaker column and in the raw-transcript fallback. The Copy transcript button and Shift-Command-C write the named transcript when no edit is in progress. Return runs nothing. The export items "Export transcript", "Export notes" and "Export full meeting" write the named text, the PDF file renders from that same text and the automatic export writes it to its folder when a meeting is saved. `transcriber-cli meetings get` and `transcriber-cli meetings update-notes` return the transcript with the names in their JSON payload. A fresh transcription has no saved meeting, so its summary receives the text as transcribed.

The summary reads the named transcript when a meeting stops and on "Re-summarize". An import names its summary only when voice memory and automatic naming are on and a stored voice matches. A re-transcription names the transcript that its planning step hands to the summary. Meeting chat gives the model named passage text while the stored passage keeps its label. A citation popover, the previews in the sources list and the chat export show the named excerpt, and the history query tool names the meeting rows before it runs the model's SQL.

#### Renames and failed reads

A name belongs to the speaker label, so an applied name from one audio route names that label on every route and the newest decision wins. The text readers ask the store for the names on each call. The meeting view keeps a copy and reads it again when a speaker or a person changes. A rename or an undo therefore reaches every surface, and the saved transcript keeps its labels. An open sources list follows those changes until it closes. When the cited excerpt no longer sits in the current transcript, a citation shows its stored text. When the first name read fails, the surface shows the plain transcript. A later failed read in the meeting view keeps the names already on screen.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/speaker-name-layer.swift` | Shared | line 11: SpeakerNameLayer rewrites the speaker label at the start of a transcript line into its applied name |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 1416: copyContent composes the text that "Copy" puts on the clipboard |
| `native/sources/native-app/meeting-exporter.swift` | Handler | line 176: buildMarkdown resolves the names into the transcript that the Markdown file and the PDF share |
| `native/sources/native-app/meeting-markdown-auto-exporter.swift` | Handler | line 163: performExport writes the named text into the automatic export folder |
| `native/sources/native-app/speaker-name-summary-input.swift` | Shared | line 13: SpeakerNameSummaryInput reads the names per call and returns the plain transcript when the read fails |
| `native/sources/native-app/speaker-stop-naming.swift` | Shared | line 21: captureThenName names the transcript that a stopped meeting summarizes |
| `native/sources/native-app/speaker-name-chat-input.swift` | Shared | line 15: attachingNames reads the applied names for each meeting a chat turn cites |
| `native/sources/native-app/speaker-name-citation-text.swift` | Shared | line 15: displayedExcerpt shows the named excerpt only while the cited text sits in the current transcript |
| `native/sources/native-app/speaker-name-history-sql.swift` | Shared | line 14: SpeakerNameHistorySQL names the meeting rows the history query tool exposes |
| `native/sources/native-app/chat-history-sql.swift` | Handler | line 237: nameMeetingSpeakers replaces the meeting text rows before the model SQL runs |
| `native/sources/transcriber-cli/cli.swift` | Script | line 312: MeetingDetailPayload resolves the names into the transcript the command line prints |
| `native/sources/transcriber-cli/transcribe-command.swift` | Script | line 518: summaryTranscript names the summary input only when the transcription already has a saved meeting |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-name-layer-tests.swift` | Automated test | Checks that a numbered label resolves, a label inside a sentence stays, a reserved label never takes a name and a cleaned name adds no line |
| `native/tests/transcriber-tests/speaker-name-export-tests.swift` | Automated test | Checks the name in every content kind, the named line in the automatic export and no voice data in a file |
| `native/tests/transcriber-tests/speaker-name-cli-tests.swift` | Automated test | Checks the encoded payload, a suggestion held back, a reserved label and the summary seam |
| `native/tests/transcriber-tests/speaker-name-summary-input-tests.swift` | Automated test | Checks the named summary input, a failed read and the next call after a removal |
| `native/tests/transcriber-tests/speaker-name-chat-input-tests.swift` | Automated test | Checks the chat prompt text, a rename without reindexing and a suggestion kept out |
| `native/tests/transcriber-tests/speaker-name-citation-tests.swift` | Automated test | Checks the shown citation text, the stored excerpt kept for lookup and the excerpt that left the transcript |
| `native/tests/transcriber-tests/speaker-name-history-sql-tests.swift` | Automated test | Checks a rename in the history query result and the refusal to read voice tables |
| `native/tests/transcriber-tests/speaker-name-surface-tests.swift` | Automated test | Reads the view label, both exports, the command line payload and the summary input together for a rename, an undo and an address name |
| `native/tests/transcriber-tests/speaker-identifier-name-tests.swift` | Automated test | Checks that an address and a phone number are no name, that a digit of any script counts, that a phone-named label keeps its line, that a live name of an identifier never shows and that the store still returns the stored number |

### Related

- Origin: fork-added (speaker-identification)
- [Name a speaker](#name-a-speaker) - Apply a person to a speaker label
- [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) - Read the transcript in the meeting view
- [Speaker labels](features--meeting-recording-speakers.md#speaker-labels) - The labels every reader starts from

## Speaker names after a re-transcription

Re-transcribing a meeting renumbers its speakers, so the app matches names to voices again instead of keeping the labels they had.

A user meets it in the transcript view of a meeting that was re-transcribed. The confirmed people the new transcript cannot place are listed above the transcript, under the heading "Not matched after re-transcription".

### How It Works

After the new transcript is built, `SpeakerRetranscriptionRemap` plans the speaker rows from the voices of the new pass. It never carries a label over, because a label can hold another voice after the renumbering. A confirmed person keeps a user row on the label whose voice still leads. A confirmed person whose voice only clears the suggestion floor becomes a suggestion again. A confirmed person whose voice matches nothing is dropped and listed by person. An automatic name is computed again from the new prints, so it lands on whichever label holds that voice. With voice memory on, a pass that hears no usable voice, as when every line reads "Multiple speakers", clears the names and keeps the stored prints. A plan that cannot be built or saved also keeps the new transcript and clears the names. Every confirmed person of a cleared meeting is listed as not matched.

The transcript view shows the dropped people under the heading "Not matched after re-transcription". Each row holds the person, an "Assign to…" menu and a dismiss button. The menu offers the numbered labels of the new transcript that carry no name yet, for example "Speaker 2" and "Local speaker 1", and it stays disabled when none is free. Choosing a label names it and the row leaves the list. The dismiss button carries the tooltip "Dismiss" and drops the row without changing a name. A row also goes away when the person gets a name anywhere else, because the list omits every person who holds an applied name in the meeting. A dismissal that cannot be saved shows "That change could not be saved."

With voice memory off a confirmed name still follows its voice to the new label. The app writes no automatic or suggested name for any other voice, and the meeting keeps no prints after the pass.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/speaker-retranscription-naming.swift` | Handler | line 17: SpeakerRetranscriptionNaming plans the new rows before the summary and applies them once the transcript is saved |
| `native/sources/native-app/speaker-retranscription-remap.swift` | Shared | line 11: SpeakerRetranscriptionRemap derives the rows from the voices of the new pass instead of its labels |
| `native/sources/native-app/meeting-dropped-speaker-names-view.swift` | Handler | line 137: MeetingDroppedSpeakerNamesList draws each unmatched person with the "Assign to…" menu and the dismiss button |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 579: droppedSpeakerNames holds the model the transcript view reads |
| `native/sources/native-app/controller.swift` | Handler | Runs the plan after diarization and again after the transcript and the notes are saved |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | Reads the unmatched people of a meeting and deletes one when the user dismisses it |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-retranscription-tests.swift` | Automated test | Checks a confirmed name that follows its voice to a renumbered label, a name that becomes a suggestion, a dropped name, a rejection that follows its voice and the cleared names of a failed plan |
| `native/tests/transcriber-tests/speaker-retranscription-record-tests.swift` | Automated test | Checks the list of dropped people, the dismissal, the merge that moves an entry and that no voice data reaches the model |
| `native/tests/transcriber-tests/speaker-dropped-name-record-tests.swift` | Automated test | Checks that a re-transcription records a dropped confirmed name and that naming that person clears the entry |
| `native/tests/transcriber-tests/speaker-dropped-name-option-tests.swift` | Automated test | Checks which labels the "Assign to…" menu offers and that a name a label already carries is never overwritten |

### Related

- Origin: fork-added (speaker-identification)
- [Re-transcribe a recording](features--meetings-library-processing.md#re-transcribe-a-recording) - Runs the recording through transcription again
- [Name a speaker](#name-a-speaker) - Gives a label of the transcript a person
- [Voice memory](features--meeting-recording-speakers.md#voice-memory) - Stores the voices a re-transcription matches

## Review older meetings for speaker names

The review listens again to meetings that kept their recording and proposes names that the user accepts or rejects.

A user meets it on the "People" screen as "Review older meetings…" in the Command-K panel, and in the "Older meetings" section of the "Voice settings and calibration…" sheet. There the row "Review older meetings" carries the button "Review…", which opens a sheet with the same title. After a review finishes, the section also shows the row "Undo last review" with the button "Undo".

### How It Works

#### Opening the review

The "People" screen opens the review from its panel and draws it in the "Older meetings" section of its voice settings sheet. `reviewSection` puts the row label "Review older meetings" beside the description "Compare the recording with saved voices on this Mac. Names change only when you accept them." and the button "Review…". The button opens a sheet that holds `SpeakerBackfillReviewView` under the title "Review older meetings". The idle footer holds a quiet Cancel and the one primary Start review action, with no duplicate host Done. The host shows Done only once a finished report needs a clear exit. Closing the sheet during a run cancels that run. A finished review keeps its rows until the user undoes them, and the voice settings sheet keeps offering its undo after the review sheet closes.

#### Candidates and skipped meetings

`candidates` offers every stored meeting that is finished, that kept a recording, that holds transcript text and that has no stored voice print. The recording is read only during the review, so a meeting whose file has gone still counts in the idle number and is skipped in the run. The run reads each candidate in turn and diarizes its recording again. The times in the transcript place its lines in the recording, both when they show the time of day and when they count from 00:00:00, as an import and a re-transcription write them. When more than one in ten times fall outside the recording on both clocks, the meeting is skipped, because lines at the wrong place could give a voice the label of somebody else. A resumed meeting is skipped for the same reason: its recording holds one session and its transcript holds all of them. A candidate whose recording, start time or transcript cannot be used is skipped and the run goes on. A store error stops the pass, removes its rows and shows "The review stopped: a meeting could not be read." The pass stores the voice samples it reads, so a reviewed meeting leaves the list until the review is undone. The finished state counts those meetings in a line that reads the number, then "skipped: the recording or the transcript could not be used."

#### Idle, running and cancelling

Idle names each eligible recording before processing by title, date and duration, with the count at the top right reading "1 meeting to review" for one and the number then "meetings to review" for more. The button "Start review" stays off while nothing is offered. Running shows a progress bar and a line that begins with "Meeting" and counts the meeting in hand against the total. The button "Cancel" stops the run and removes the rows the run wrote, so the prints and the names of that pass go with it. The review then returns to idle. "Start review" stays off until that removal ends. A review reopened while an earlier removal still runs also keeps "Start review" off.

#### Finished, decisions and undo

Finished shows one row per suggestion, or the line "No stored voice matched these meetings." when there is none. When every meeting of the pass was skipped, so no voice was compared, the line reads "No meeting could be reviewed." instead. A row reads the meeting title, then the speaker label with "may be" and the name of the person. The row shows the stored name as it is saved, so a person whose only name is an address or a phone number still shows that address or number here, while transcript text keeps the speaker label instead. "Accept" writes that name and the row then reads "Accepted". "Not this person" records a rejection and the row reads "Rejected". The pass asks the matcher for suggestions only, so no meeting is named until the user accepts a row. "Accept all" decides every row that has no decision yet. "Undo this review" removes every row of the pass and the names accepted there go with them. It also drops the rejections the pass recorded. The note under the buttons reads "Undo also removes names you accepted in this review."

A finished pass also leaves a row on the page. Once a review finishes, the "Older meetings" section draws a second row under "Review older meetings", labeled "Undo last review", with the description "Removes the names the last review wrote, including the ones you accepted, and drops the rejections it recorded." and the button "Undo". The row stands on the page rather than in the sheet, so closing the sheet keeps the chance to undo the pass. "Undo" removes the names and the stored voices the last review wrote, including the names the user accepted, and drops the rejections it recorded, then the row goes. An undo that fails keeps the row and shows the caption "The review could not be undone." The caption belongs to that review, so a later review's row starts without it. Only the newest finished review is kept, so a later pass replaces the row of the one before. The page holds no review after the app quits.

With voice memory off the sheet shows "Voice memory is off. Turn it on to review older meetings." in place of the states.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/people-view.swift` | Handler | line 1942: reviewSection draws the "Older meetings" row with its description and the button that opens the sheet |
| `native/sources/native-app/people-view.swift` | Handler | line 1970: lastReviewRow draws "Undo last review" with the button "Undo", reads the entry of the last review for this database and shows the caption of a failed undo |
| `native/sources/native-app/speaker-backfill-review-view.swift` | Handler | line 53: SpeakerBackfillLastReviews keeps the newest finished review and its decisions per database, so the page can undo it after the sheet closes |
| `native/sources/native-app/speaker-backfill-review-view.swift` | Handler | line 119: SpeakerBackfillReviewModel counts the candidates, runs the pass and records each choice |
| `native/sources/transcriber-core/speaker-backfill-service.swift` | Shared | line 134: candidates lists the finished meetings that kept a recording and carry no voice print |
| `native/sources/transcriber-core/speaker-backfill-service.swift` | Shared | line 464: undo drops every row one pass wrote and the rejections named with it |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1624: deleteSpeakerRows removes the prints and the names of one batch |
| `native/sources/transcriber-core/speaker-backfill-alignment.swift` | Shared | line 16: SpeakerBackfillAlignment relates a fresh diarization to the labels a saved transcript shows |
| `native/sources/transcriber-core/speaker-assignment-service.swift` | Shared | line 60: accept keeps the batch of the suggestion, so an undo of the review also removes that name |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/speaker-backfill-service-tests.swift` | Automated test | Names `SpeakerBackfillService` in the candidate list, the prints and suggestions of a run, the undo of a whole batch, a missing recording, a cancel, a store failure and a run with voice memory off |
| `native/tests/transcriber-tests/speaker-backfill-alignment-tests.swift` | Automated test | Names `SpeakerBackfillAlignment` in the clear majority, the even split, the minimum share, the minimum duration and the one label to one speaker checks |
| `native/tests/transcriber-tests/speaker-backfill-review-busy-tests.swift` | Automated test | Checks that "Cancel" keeps the review busy and "Start review" off until the undo of its run ends |
| `native/tests/transcriber-tests/speaker-backfill-review-start-tests.swift` | Automated test | Checks that "Start review" stays off after "Cancel", returns after a failed undo and stays off in a reopened review |
| `native/tests/transcriber-tests/speaker-backfill-write-tests.swift` | Automated test | Checks the transcript lines of a run, a failed write that leaves no prints, the removal of the review rejections and the running state the model takes the moment a review starts |
| `native/tests/transcriber-tests/speaker-backfill-last-review-tests.swift` | Automated test | Checks that a finished pass files its report, that closing the sheet keeps the entry, that the page reads the same registry, that "Undo" removes the rows of the review and its rejections, that a refused undo keeps the row askable, that a newer pass replaces the older one and that two databases never share an entry |

### Related

- Origin: fork-added (speaker-identification)
- [People page](features--meetings-library-people-page.md#people-page) - The People page that opens the review
- [Voice memory](features--meeting-recording-speakers.md#voice-memory) - The stored voices the review matches against
- [Speaker name suggestions](#speaker-name-suggestions) - The names a meeting suggests on its own
