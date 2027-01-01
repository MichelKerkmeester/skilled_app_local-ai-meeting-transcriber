---
title: "Skilled Transcriber app: Meetings library, meeting detail"
description: "Feature catalog for the meetings library category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "do not share"
  - "mark a meeting do not export"
  - "keep a meeting out of clickup or notion"
  - "meeting detail view"
  - "meeting page"
  - "meeting notes and transcript"
  - "meeting context rail"
  - "export a meeting"
  - "edit meeting notes"
  - "rename a meeting"
  - "edit the meeting title"
  - "meeting title"
  - "change a meeting name"
  - "related meetings"
  - "in folder meetings"
  - "meetings with shared people"
  - "other meetings with the same people"
---

# Skilled Transcriber app: Meetings library, meeting detail

[All features](feature-catalog.md) · [Do not share](#do-not-share) · [Meeting detail view](#meeting-detail-view) · [Rename a meeting](#rename-a-meeting) · [Related meetings](#related-meetings)

---

## Do not share

Mark a meeting Do not share so the app refuses or asks on every way out. Every AI that reads the meeting gets the rule with the text.

**Example:** `transcriber-cli meetings do-not-share <id>...`

### How it works

#### Set and remove the mark

- You set the mark in the Export menu or the Actions panel of the meeting page, in the Copy group of its row menu, or with `transcriber-cli meetings do-not-share`.
- The item carries a check while the mark is on, and the export rows above it are off.
- A badge stands at the right end of the page header, a Sharing line in the Details facts and a sign after the name in the list.
- Only a person removes the mark, in the app, after a question. Setting it offers Undo.
- A refused export says so in a notice with "Allow sharing…".

#### What refuses and what asks

- Export, the automatic export, the post-meeting hook, the export of a chat answer that used the meeting and UI inspection refuse.
- A copy and "Show recording in Finder" ask each time.
- A file the automatic export wrote before the mark stays, and the app says where it is.

#### How the rule travels

- `MeetingSharing.decide` answers allow, ask or refuse for a way out and a state: open, marked or unknown.
- A meeting that cannot be read is unknown and is treated as marked.
- The mark is stored in `meetings.do_not_share` with its own time, so sync never takes it off for an edit that did not see it.
- A split keeps it on both parts.
- Every command line answer that holds a marked meeting carries `"sharing": {"allowed": false, "rule": "..."}` before the text.
- Chat, the terminal, the repository scripts, the commands and the skills pass the same rule on.
- A test reads the sources and fails when a new way out appears that does not ask the rule.

### Limits

- The mark is not encryption and does not hide the meeting.
- The chosen summary service still receives its text.
- An AI may read a marked meeting. The rule comes before the text. The app cannot force an outside AI that has read it to follow the rule.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/meeting-sharing.swift` | Code | line 43: decide answers for each way out. The states, the ways out, `MeetingSharing.decide`, the store reads and the set of the mark |
| `native/sources/native-app/meeting-sharing-actions.swift` | Code | line 220: toggleDoNotShare sets the mark or asks before it goes. The questions and refusals, the copy gate, set, remove and Undo |
| `native/sources/transcriber-cli/sharing-command.swift` | Code | line 57: MeetingsDoNotShareCommand sets the mark. The mark in front of answers and `meetings do-not-share` |
| `native/tests/transcriber-tests/meeting-sharing-tests.swift` | Test | Rule, upgrade, sync, chat, command line, app refusals and questions |
| `native/tests/transcriber-tests/meeting-sharing-ways-out-tests.swift` | Test | Every way out of the sources asks the rule or is named with its reason |

Origin: fork-added (do-not-share)

### Related

- [Export a meeting](features--export-and-hooks.md#export-a-meeting) - The export a marked meeting refuses

---

## Meeting detail view

Open one meeting to read its notes and transcript, play its recording and reach every page action. You reach the page by selecting a row on the "Meetings" screen. The old date meetings column was retired.

### How it works

#### The page frame

- `MeetingDetailView` composes the approved page from shared design-system parts.
- The fork features `speaker-identification` and `raycast-layout-meeting-detail` changed this upstream page.
- `TranscriberPathBar` carries back, forward and the trail Meetings, each folder down to the meeting's own, then the title, built by `FolderBrowserLogic.documentCrumbs`.
- Every part before the title is a link: Meetings opens the library root and each folder opens its own page through `openFolderBrowser`, without the row that was selected before.
- The chevrons, Command-[ and Command-] walk the app-wide `DashboardVisits` page history through `stepPage`, so back then forward returns to the meeting.
- Back returns to the chat when the meeting was opened from a chat source. It goes to Meetings when no page came before.
- A finished meeting takes the shared `TranscriberPageBar` title row with the editable `MarqueeTitleTextField`.
- The field carries its date, length and folder line at the left. The people faces with Template and Export stand at the right.
- The folder name still opens the move menu through the shared menu panel.
- Every other state keeps the 80 point meeting header with its `HeaderPeopleControl` and metadata line.
- VoiceOver hears a toast once, on every page: the action bar that draws it says it.

#### Action bar

- The page's `TranscriberActionBar` sits in the header block under the path bar on every state, with Copy notes, Ask and Actions.
- The 38 point `TranscriberActionBar` in the header names the open tab or mode and keeps Copy notes or Copy transcript, Ask with Command-J and Actions with Command-K.
- Completed meetings show the Notes bar with Saved on this Mac or the Transcript bar.
- A recorded meeting's bar reads Live meeting in every pane layout and both capture modes.
- A processing meeting keeps its My notes bar.
- `MeetingDetailActionLogic` lists every page action in the Command-K panel, which opens under the Actions button at the top trailing corner.

#### Tabs and transcript

- The finished page carries the Notes and Transcript tabs in a second `TranscriberPageBar` under the title row, from `MeetingTabAction` for both documents.
- Template and Export stand in the title row. Regenerate summary, Add notes and Add to notes stand in the Actions panel instead, with their keys unchanged.
- On the notes the player stands in the details pane. On the transcript the 58 point inset `TranscriberCard` player still stands over the document.
- Copy and Ask are page actions and appear once in the header bar, so neither bar repeats them.
- `MeetingTranscriptView` draws saved turns through `TranscriberTranscriptTurn` in the speaker gutter, with a time gutter and message text.
- Each speaker's avatar and name opens the `TranscriptSpeakerPicker` people picker.
- The speaker column starts at 84 points and grows to at most 128 points for the longest shown name.
- The find bar uses `TranscriberSearchField` with the place in the matches from `TranscriberMatchCount.findPosition` inside it, previous and next buttons, the `All speakers` menu and the following playback control.
- `TranscriptFollowingState` suspends following on manual scroll and resumes on activation.
- `TranscriptPlayback` seeks 2 part meeting-relative times in place.
- `TranscriberSearchHighlightLogic` draws find matches in the transcript and notes search target while citations and the playback row keep separate roles.

#### Notes

- The notes surface is the always-editable notes block editor `NotesBlockEditor` with the compact `TranscriberNotesToolbar` floating over a text selection only.
- Hover and focus show the `TranscriberBlockHandle`, and action item rows carry owner, due and timestamp chips.
- The prose column is 720 points wide.
- `MeetingNotesView` stays for read-only previews and imports.
- With no notes the area is the inline `TranscriberEmptyState`, one quiet line with no editor frame or toolbar, on the live, processing and finished pages.
- `TranscriberPageActions` and the 38 point `TranscriberActionBar` in the header keep the notes and transcript actions visible.
- While an editor is open the bar shows `Notes`, `Saved on this Mac`, Undo and Redo. On the notes tab it shows Copy notes, Ask and Actions.
- `MeetingNotesStructure` parses decision times, action item owner and due metadata and chapter markers from stored notes without adding schema.
- `MeetingPageLayout` holds the 760 point narrow breakpoint, column widths and narrow rules.

#### Outline and proof pane

- A finished meeting's notes take an outline at the left, headed In this note, with every heading and chapter line of the shown note in reading order.
- The section being read stands chosen and a press scrolls there.
- Below the fold width the outline stands as a menu over the note.
- A note without headings or chapters takes no outline and the note column takes its place.
- A time at the end of a sentence, decision or task opens the proof pane in place of the details pane.
- The proof pane shows Said at the time with its speaker and section, the two lines before, the chosen line and the two after, Play, Close and Open the whole transcript.
- While the recording sounds Play reads Pause and stops it.
- A second press or Escape closes it. The pressed time stands marked in the text.
- The summary request asks the model for a time per sentence and keeps a time only where a transcript line starts.

#### Details pane and context rail

- The details pane at the right of the finished notes shows the count of people and open tasks.
- It shows People with talk time bars, Facts and the Recording with its player, waveform and length, then the screen recording and the related meetings.
- The `TranscriberContextRail` between 284 and 344 points keeps that place on the transcript with people, chapters and related meetings.
- It hides its sections when empty and hides below 760 points and on recording and processing.

#### Live recording

- A live recording shows the `TranscriberSegmentedControl` layout chooser in the path bar and the `TranscriberRecordingBar`.
- The recording bar is a low row with the state, timer, capture mode, a wave of what is recorded and compact Mark, Pause and Stop controls.
- Two equal panes with `TranscriberPaneHeader` titles hold the editable My notes editor and live `TranscriberTranscriptTurn` rows.
- No part leaves its pane at any window size or zoom. The toolbar moves tools into More formatting.
- In the recording row the waveform gives way before the capture mode and the state word, so Pause and Stop stay whole.
- Below 760 points of page width, scaled by the zoom, one pane shows at a time and the chooser reads Notes and Transcript.
- Below 600 points of height the header, the player and the recording row are lower.
- The wave draws the louder of the microphone and the call audio in a Live meeting and the microphone in person.
- It draws dots where it is quiet and bars where someone speaks. It says No sound heard only after ten seconds in which both are quiet.
- The words still being written show the running recorded time. While paused they show none.
- A narrow live page shows its models in the date line. Copy in the bar copies the transcript while that pane is open.

#### Processing

- A processing meeting shows `TranscriberNotice` in its progress banner presentation with `ProgressStatusRow` rows.
- `MeetingProcessingBannerModel` derives a determinate transcription row only from reported processed audio seconds and otherwise leaves it indeterminate.
- The summary row reads Waiting for transcript, Queued or Summarizing.
- The editable My notes pane stays editable while processing runs.

#### Wrapping and narrow pages

- Where the date line wraps, the people control stands at the end of the date and the length and the title takes the whole width.
- The control shows its faces, else one face with the rest as a plus, else the count alone.
- A recording that is gone or cannot be read offers no play mark on decisions or chapters.
- A processing page too low for its empty notes block scrolls as a whole.
- On two lines the recording bar's wave stands between Pause and Stop while it keeps its floor there. Else it stands on the first line.

#### Details rail width

- The details rail has a draggable leading edge between 240 and 560 points.
- A pull previews the rail and the document column beside it and the release stores the width in unzoomed points.
- A double click forgets the stored width and the fluid side panel width returns.
- The outline beside the notes folds to its menu where the wider rail leaves the note column narrow.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 369: MeetingDetailView builds the approved page, its header and its actions |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 2698: meetingPageContent composes the path bar, header, body and action bar |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 2839: pageHeader draws the title, people control, metadata, duration and folder chip |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 3572: finishedPage lays out the player card, tabs, document and context rail |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 4898: recordingPage draws the recording bar, layout chooser and the notes and live transcript panes |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 5233: processingPage draws the progress banner and editable My notes |
| `native/sources/native-app/meeting-transcript-view.swift` | Code | line 320: MeetingTranscriptView draws the speaker gutter, find bar and following playback |
| `native/sources/native-app/meeting-transcript-view.swift` | Code | line 210: TranscriptPlayback places transcript times in the saved recording |
| `native/sources/native-app/meeting-notes-view.swift` | Code | line 8: MeetingNotesView draws read-only list previews and imported manual notes |
| `native/sources/native-app/notes-block-editor.swift` | Code | line 3476: NotesBlockEditor hosts the always-editable meeting notes surface |
| `native/sources/native-app/meeting-page-models.swift` | Code | line 14: MeetingPageLayout holds the breakpoints and narrow rules |
| `native/sources/native-app/design-system/molecules/underline-tabs.swift` | Code | line 222: TranscriberUnderlineTabs draws the document tabs with their Mist rule, key caps, tooltips and focus ring |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 369: MeetingDetailView builds the header, the content modes and the actions |
| `native/sources/native-app/meeting-detail-chrome.swift` | Code | line 126: MeetingDetailPrimaryAction picks what Shift-Command-C and the bar's Copy button copy. Return runs nothing. |
| `native/sources/native-app/meeting-detail-chrome.swift` | Code | line 188: MeetingDetailActionLogic lists the panel actions for each state |
| `native/sources/native-app/meeting-detail-chrome.swift` | Code | line 15: MeetingDetailShortcuts names every key of the page |
| `native/sources/native-app/design-system/atoms/time-link.swift` | Code | line 40: TranscriberTimeLink draws the shared source-time control |
| `native/sources/native-app/design-system/molecules/decision-row.swift` | Code | line 11: TranscriberDecisionRow draws a numbered decision with its time link |
| `native/sources/native-app/design-system/molecules/action-item-row.swift` | Code | line 135: TranscriberActionItemRow draws an action item with owner and due columns |
| `native/sources/native-app/design-system/molecules/transcript-turn.swift` | Code | line 17: TranscriberTranscriptTurn draws a saved gutter turn or live turn |
| `native/sources/native-app/design-system/organisms/recording-bar.swift` | Code | line 183: TranscriberRecordingBar draws the recording state row and controls |
| `native/sources/native-app/design-system/organisms/context-rail.swift` | Code | line 273: TranscriberContextRail draws People, Chapters and In folder sections, with the details people, fact and related rows beside it |
| `native/sources/native-app/meeting-notes-outline.swift` | Code | MeetingNotesOutlinePane and MeetingNotesProofPane draw the outline and the lines behind a pressed time |
| `native/sources/native-app/design-system/molecules/notice.swift` | Code | line 158: TranscriberNotice draws the progress banner and status rows |
| `native/sources/native-app/design-system/tokens/meeting-page-metrics.swift` | Code | line 17: MeetingPageMetrics holds the shared meeting page sizes |
| `native/tests/transcriber-tests/meeting-page-tests.swift` | Test | Checks the page frame, header, player, notes, decisions, action items, rail, transcript, find bar, following playback, recording, processing and narrow rules |
| `native/tests/transcriber-tests/meeting-exporter-tests.swift` | Test | Checks the default document mode and the notes content choice |
| `native/tests/transcriber-tests/meeting-chat-notes-action-tests.swift` | Test | Checks notes saving and citation handling |
| `native/tests/transcriber-tests/meeting-detail-chrome-tests.swift` | Test | Checks that Return runs nothing, the panel actions for each state, Escape and the page keys against the app menu |

Origin: fork-changed (raycast-layout-meeting-detail)

### Related

- [Meeting notes editing](features--meetings-library-notes.md#meeting-notes-editing) - Edits the notes stored with a meeting
- [Meeting transcript view](features--meetings-library-playback.md#meeting-transcript-view) - Switches a meeting between notes and transcript
- [Related meetings](#related-meetings) - The In folder and shared people rail section
- [Speaker names in exports, summaries and chat](features--meetings-library-speaker-names.md#speaker-names-in-exports-summaries-and-chat) - Carries the speaker names into the transcript, the copies and the exports

---

## Rename a meeting

The title of a meeting is an editable field in the meeting header that writes each new name to the meeting. You find it at the top of the meeting detail, above the start time and the duration.

### How it works

#### Editing the title

- The header holds `MarqueeTitleTextField` in both the wide and the compact layout.
- The field shows the text "Meeting Title" while the title is empty.
- A click on the text starts editing.
- A title wider than its column scrolls while the pointer rests on it. Reduce Motion keeps the title still.

#### Saving the name

- Each change caches the text and schedules the save, so typing does not write on every key.
- Pressing Return saves at once.
- The "Stop" recording button saves a pending title before it stops the recording.
- Command-Z takes a rename back in one step, however often the field saved while the name was typed.
- `updateMeetingTitle` writes the new name to the meeting and schedules a sync after the local change.
- The "Rename meeting" dialog of the Meetings list and the Folders page says "Renamed to" the title only when the store took it. It says "Not saved" when it did not.
- A delete the app refuses shows its error and no "Deleted" line.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 6036: MarqueeTitleTextField shows and edits the title in the page header |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 6036: MarqueeTitleTextField shows and edits the title, in the header and in the compact header |
| `native/sources/native-app/controller.swift` | Code | `updateMeetingTitle` writes the new name while `cacheMeetingTitle` holds the pending text |
| `native/tests/transcriber-tests/meeting-title-layout-tests.swift` | Test | Checks that `MarqueeTitleTextField` fills its pane width and keeps one line |

Origin: upstream

### Related

- [Meeting detail view](#meeting-detail-view) - The meeting detail view that holds the title field
- [Meeting notes editing](features--meetings-library-notes.md#meeting-notes-editing) - Edits the notes of the same meeting

---

## Related meetings

The right rail of the finished meeting page shows the meetings that share a person with the open meeting, then the other meetings of its folder. A page too narrow for the rail has "Related · N" on the line under the date.

### How it works

#### The two groups

- `ContextRailModel.relatedRows` takes the meetings with shared people and the meetings of the folder and returns two groups, "With the same people" and "In <folder name>", without doubles and without the open meeting.
- The folder group's title falls back to "Related meetings" when the folder has no title.
- `MeetingDetailView.loadContextRail` reads the first group with `controller.relatedMeetings`, which joins participants and orders by shared people count. It reads the second group from the loaded folder rows.
- The shared group loads for every meeting, filed or not. The folder rows are built only when the meeting is filed.

#### Rows and navigation

- The rail shows five rows and "Show more" adds ten.
- The menu of the narrow page starts with ten and its "Show more" page lists them all with a search field.
- Selecting a row calls `controller.showRelatedMeeting`, which opens the chosen meeting only while the origin meeting stays selected.
- The folder heading is one disclosure row over its whole width that folds and unfolds the folder group.
- The last row under the group, "Open <folder name>", returns to that folder in the meetings browser.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/design-system/organisms/context-rail.swift` | Code | line 15: ContextRailModel derives related rows, chapter markers and talk time |
| `native/sources/native-app/design-system/organisms/context-rail.swift` | Code | line 273: TranscriberContextRail renders the In folder section and its 44 point list rows |
| `native/sources/native-app/meeting-links-line.swift` | Code | line 49: MeetingRelatedMenu lists the same two groups on a page without the rail |
| `native/sources/native-app/meeting-detail-view.swift` | Code | line 5423: loadContextRail reads the related rows into the context rail and its navigation opens the chosen meeting |
| `native/sources/native-app/controller.swift` | Code | `relatedMeetings` reads the rows and `showRelatedMeeting` opens the chosen one |
| `native/sources/transcriber-core/dictation-store.swift` | Code | The participant join, the suppression filter and the ordering |
| `native/sources/transcriber-core/storage-models.swift` | Code | `RelatedMeeting` carries the identifier, the title, the start time and the shared names |
| `native/tests/transcriber-tests/meeting-participant-store-tests.swift` | Test | Checks that related meetings use stable identities and ignore removed participants |
| `native/tests/transcriber-tests/meeting-page-tests.swift` | Test | Checks the order of the two groups, that no meeting stands twice and the pages of Show more |

Origin: upstream

### Related

- [Meeting participants](features--meetings-library-people.md#meeting-participants) - The people that decide which meetings are related
- [Meeting detail view](#meeting-detail-view) - The meeting detail view that shows the rail
