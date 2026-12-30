---
title: "Meeting detail view"
description: "The approved meeting page shows one meeting with a path bar, a title row with people, Template and Export, Notes and Transcript tabs under it, an outline beside the notes with times that open the lines behind a sentence, a details pane with people, facts and the recording, the always-editable notes block editor with its block handles and the floating Notes toolbar over a selection, a context rail on the transcript, recording and processing surfaces and a 38 point action bar."
trigger_phrases:
  - "meeting detail view"
  - "meeting page"
  - "meeting notes and transcript"
  - "meeting context rail"
  - "export a meeting"
  - "edit meeting notes"
version: 1.0.0.0
---

# Meeting detail view

## 1. OVERVIEW

The meeting detail view is the approved meeting page: a path bar, a title row with the people faces, Template and Export, Notes and Transcript tabs under it, an outline and a details pane beside the notes of a finished meeting, a context rail on its transcript, live recording and processing surfaces and the action bar in the header under the path bar.

The user reaches it by selecting a row on the "Meetings" screen. The old date meetings column was retired.

---

## 2. HOW IT WORKS

`MeetingDetailView` composes the approved page from shared design-system parts. `TranscriberPathBar` carries back, forward and the trail Meetings, each folder down to the meeting's own, then the title, built by `FolderBrowserLogic.documentCrumbs`. Every part before the title is a link: Meetings opens the library root and each folder opens its own page through `openFolderBrowser`, without the row that was selected before. The chevrons, Command-[ and Command-] walk the app-wide `DashboardVisits` page history through `stepPage`, so back then forward returns to the meeting. Back returns to the chat when the meeting was opened from a chat source, and goes to Meetings when no page came before. The page's `TranscriberActionBar` sits in the header block under the path bar on every state, with Copy notes, Ask and Actions. A finished meeting takes the shared `TranscriberPageBar` title row: the editable `MarqueeTitleTextField` with its date, length and folder line at the left, and the people faces with Template and Export at the right. The folder name still opens the move menu through the shared menu panel. Every other state keeps the 80 point meeting header with its `HeaderPeopleControl` and metadata line.

VoiceOver hears a toast once, on every page: the action bar that draws it says it.

The finished page carries the Notes and Transcript tabs in a second `TranscriberPageBar` under the title row, from `MeetingTabAction` for both documents. Template and Export stand in the title row. Regenerate summary, Add notes and Add to notes stand in the Actions panel instead, with their keys unchanged. On the notes the player stands in the details pane. On the transcript the 58 point inset `TranscriberCard` player still stands over the document. Copy and Ask are page actions and appear once in the header bar, so neither bar repeats them. `MeetingTranscriptView` draws saved turns through `TranscriberTranscriptTurn` in the speaker gutter, each speaker's avatar and name opening the `TranscriptSpeakerPicker` people picker, with a time gutter, a speaker column that starts at 84 points and grows to at most 128 points for the longest shown name, and message text. Its find bar uses `TranscriberSearchField` with the place in the matches from `TranscriberMatchCount.findPosition` inside it, previous and next buttons, the `All speakers` menu and the following playback control. `TranscriptFollowingState` suspends following on manual scroll and resumes on activation, and `TranscriptPlayback` seeks 2 part meeting-relative times in place. `TranscriberSearchHighlightLogic` draws find matches in the transcript and notes search target while citations and the playback row keep separate roles.

The notes surface is the always-editable notes block editor `NotesBlockEditor` with the compact `TranscriberNotesToolbar` floating over a text selection only, hover and focus `TranscriberBlockHandle`, action item rows with owner, due and timestamp chips, and a 720 point prose column. `MeetingNotesView` stays for read-only previews and imports. With no notes the area is the inline `TranscriberEmptyState`, one quiet line with no editor frame or toolbar, on the live, processing and finished pages. `TranscriberPageActions` and the 38 point `TranscriberActionBar` in the header keep the notes and transcript actions visible, with `Notes`, `Saved on this Mac`, Undo and Redo while an editor is open, Copy notes, Ask and Actions on the notes tab. `MeetingNotesStructure` parses decision times, action item owner and due metadata and chapter markers from stored notes without adding schema. `MeetingPageLayout` holds the 760 point narrow breakpoint, column widths and narrow rules.

A finished meeting's notes take an outline at the left, headed In this note, with every heading and chapter line of the shown note in reading order. The section being read stands chosen and a press scrolls there. Below the fold width the outline stands as a menu over the note. A note without headings or chapters takes no outline and the note column takes its place. A time at the end of a sentence, decision or task opens the proof pane in place of the details pane: Said at the time with its speaker and section, the two lines before, the chosen line and the two after, Play, Close and Open the whole transcript. While the recording sounds Play reads Pause and stops it. On a narrow page the pane stands under the note, and the page scrolls to it. A second press or Escape closes it, and the pressed time stands marked in the text. The summary request asks the model for a time per sentence and keeps a time only where a transcript line starts.

The details pane at the right of the finished notes shows the count of people and open tasks, People with talk time bars, Facts and the Recording with its player, waveform and length, then the screen recording and the related meetings. The `TranscriberContextRail` between 284 and 344 points keeps that place on the transcript with people, chapters and related meetings, hides its sections when empty and hides below 760 points and on recording and processing.

A live recording shows the `TranscriberSegmentedControl` layout chooser in the path bar, `TranscriberRecordingBar`, a low row with the state, timer, capture mode, a wave of what is recorded and compact Mark, Pause and Stop controls, two equal panes with `TranscriberPaneHeader` titles, the editable My notes editor and live `TranscriberTranscriptTurn` rows. No part leaves its pane at any window size or zoom: the toolbar moves tools into More formatting, and in the recording row the waveform gives way before the capture mode and the state word, so Pause and Stop stay whole. Below 760 points of page width, scaled by the zoom, one pane shows at a time and the chooser reads Notes and Transcript. Below 600 points of height the header, the player and the recording row are lower. The wave draws the louder of the microphone and the call audio in a Live meeting and the microphone in person, dots where it is quiet and bars where someone speaks, and says No sound heard only after ten seconds in which both are quiet. The words still being written show the running recorded time, and none while paused. A narrow live page shows its models in the date line, and Copy in the bar copies the transcript while that pane is open. A processing meeting shows `TranscriberNotice` in its progress banner presentation with `ProgressStatusRow` rows. `MeetingProcessingBannerModel` derives a determinate transcription row only from reported processed audio seconds and otherwise leaves it indeterminate, and the summary row reads Waiting for transcript, Queued or Summarizing. The editable My notes pane stays editable while processing runs.

The 38 point `TranscriberActionBar` in the header names the open tab or mode and keeps Copy notes or Copy transcript, Ask with Command-J and Actions with Command-K. Completed meetings show the Notes bar with Saved on this Mac or the Transcript bar, while a recorded meeting's bar reads Live meeting in every pane layout and both capture modes and a processing meeting keeps its My notes bar. `MeetingDetailActionLogic` lists every page action in the Command-K panel, which opens under the Actions button at the top trailing corner.

Where the date line wraps, the people control stands at the end of the date and the length and the title takes the whole width. The control shows its faces, else one face with the rest as a plus, else the count alone. A recording that is gone or cannot be read offers no play mark on decisions or chapters. A processing page too low for its empty notes block scrolls as a whole. On two lines the recording bar's wave stands between Pause and Stop while it keeps its floor there, and else on the first line.

The details rail has a draggable leading edge between 240 and 560 points. A pull previews the rail and the document column beside it and the release stores the width in unzoomed points. A double click forgets the stored width and the fluid side panel width returns. The outline beside the notes folds to its menu where the wider rail leaves the note column narrow.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 365: MeetingDetailView builds the approved page, its header and its actions |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 2708: meetingPageContent composes the path bar, header, body and action bar |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 2850: pageHeader draws the title, people control, metadata, duration and folder chip |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 3585: finishedPage lays out the player card, tabs, document and context rail |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 4911: recordingPage draws the recording bar, layout chooser and the notes and live transcript panes |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 5246: processingPage draws the progress banner and editable My notes |
| `native/sources/native-app/meeting-transcript-view.swift` | Handler | line 320: MeetingTranscriptView draws the speaker gutter, find bar and following playback |
| `native/sources/native-app/meeting-transcript-view.swift` | Shared | line 210: TranscriptPlayback places transcript times in the saved recording |
| `native/sources/native-app/meeting-notes-view.swift` | Handler | line 8: MeetingNotesView draws read-only list previews and imported manual notes |
| `native/sources/native-app/notes-block-editor.swift` | Handler | line 3443: NotesBlockEditor hosts the always-editable meeting notes surface |
| `native/sources/native-app/meeting-page-models.swift` | Shared | line 14: MeetingPageLayout holds the breakpoints and narrow rules |
| `native/sources/native-app/design-system/molecules/underline-tabs.swift` | Shared | line 221: TranscriberUnderlineTabs draws the document tabs with their Mist rule, key caps, tooltips and focus ring |
| `native/sources/native-app/meeting-detail-view.swift` | Handler | line 365: MeetingDetailView builds the header, the content modes and the actions |
| `native/sources/native-app/meeting-detail-chrome.swift` | Shared | line 126: MeetingDetailPrimaryAction picks what Shift-Command-C and the bar's Copy button copy. Return runs nothing. |
| `native/sources/native-app/meeting-detail-chrome.swift` | Shared | line 188: MeetingDetailActionLogic lists the panel actions for each state |
| `native/sources/native-app/meeting-detail-chrome.swift` | Shared | line 15: MeetingDetailShortcuts names every key of the page |
| `native/sources/native-app/design-system/atoms/time-link.swift` | Shared | line 40: TranscriberTimeLink draws the shared source-time control |
| `native/sources/native-app/design-system/molecules/decision-row.swift` | Shared | line 11: TranscriberDecisionRow draws a numbered decision with its time link |
| `native/sources/native-app/design-system/molecules/action-item-row.swift` | Shared | line 135: TranscriberActionItemRow draws an action item with owner and due columns |
| `native/sources/native-app/design-system/molecules/transcript-turn.swift` | Shared | line 17: TranscriberTranscriptTurn draws a saved gutter turn or live turn |
| `native/sources/native-app/design-system/organisms/recording-bar.swift` | Shared | line 183: TranscriberRecordingBar draws the recording state row and controls |
| `native/sources/native-app/design-system/organisms/context-rail.swift` | Shared | line 273: TranscriberContextRail draws People, Chapters and In folder sections, with the details people, fact and related rows beside it |
| `native/sources/native-app/meeting-notes-outline.swift` | Handler | MeetingNotesOutlinePane and MeetingNotesProofPane draw the outline and the lines behind a pressed time |
| `native/sources/native-app/design-system/molecules/notice.swift` | Shared | line 158: TranscriberNotice draws the progress banner and status rows |
| `native/sources/native-app/design-system/tokens/meeting-page-metrics.swift` | Shared | line 17: MeetingPageMetrics holds the shared meeting page sizes |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-page-tests.swift` | Automated test | Checks the page frame, header, player, notes, decisions, action items, rail, transcript, find bar, following playback, recording, processing and narrow rules |
| `native/tests/transcriber-tests/meeting-exporter-tests.swift` | Automated test | Checks the default document mode and the notes content choice |
| `native/tests/transcriber-tests/meeting-chat-notes-action-tests.swift` | Automated test | Checks notes saving and citation handling |
| `native/tests/transcriber-tests/meeting-detail-chrome-tests.swift` | Automated test | Checks that Return runs nothing, the panel actions for each state, Escape and the page keys against the app menu |

---

## 4. SOURCE METADATA

- Group: Meetings library
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `meetings-library/meeting-detail.md`
- Origin: fork-changed (raycast-layout-meeting-detail)

Related references:
- [meeting-notes.md](meeting-notes.md) - Edits the notes stored with a meeting
- [transcript-view.md](transcript-view.md) - Switches a meeting between notes and transcript
- [related-meetings.md](related-meetings.md) - The In folder and shared people rail section
- [speaker-names-in-outputs.md](speaker-names-in-outputs.md) - Carries the speaker names into the transcript, the copies and the exports
