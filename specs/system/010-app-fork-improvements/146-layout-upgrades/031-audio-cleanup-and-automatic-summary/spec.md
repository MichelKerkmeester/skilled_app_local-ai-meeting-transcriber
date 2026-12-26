---
title: "Feature Specification: Delete meeting audio after a set time and choose automatic summaries"
description: "Old meeting recordings can be deleted after a chosen time, off at first, and a new switch decides whether a summary is written by itself, on at first."
trigger_phrases:
  - "audio cleanup and automatic summary"
  - "phase 31 audio cleanup and automatic summary"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Delete meeting audio after a set time and choose automatic summaries

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved layout |
| **Status** | Planned |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 31 of 33 |
| **Predecessor** | 030-meetings-desk-and-cards |
| **Successor** | None |
| **Handoff Criteria** | No recording is deleted without a confirmed setting and a meeting that needs its audio keeps it |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 31** of the Build the approved page layouts specification.

**Scope Boundary**: The two rows that phase 023 leaves to this phase, the clean up of meeting recordings and the start of summaries. Dictation audio and screen recording videos are not touched.

**Dependencies**:
- Phase `023-settings-grouped-cards` for the cards the two rows stand in

**Deliverables**:
- "Delete audio after" with a count and size before it starts
- Keep the audio of one meeting and a plain reason where audio is gone
- "Write a summary automatically", on at first
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Asked on 2026-12-26 about the two drawn settings that the app lacks, the operator answered "Build both" ("Two new functions are planned as a new phase. Deleting audio would start switched off.").

### Problem Statement
Saved meeting audio stays until the meeting is deleted, so it only grows. A summary is requested after every meeting with no way to say no. The settings drawing shows a row for each and the app has neither.

### Purpose
A person frees disk space without losing a transcript and decides when a summary is written.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ grep -rniE 'audioRetention|delete audio after' app/native/sources || echo 'no match'
no match

$ grep -n -A4 'enum MeetingRecordingSavePolicy' app/native/sources/transcriber-core/storage-models.swift
32:public enum MeetingRecordingSavePolicy: String, Codable, CaseIterable, Sendable {
33-    case never
34-    case prompt
35-    case always
36-}

$ grep -n 'CREATE TABLE IF NOT EXISTS meeting_session_recordings' -A5 app/native/sources/transcriber-core/dictation-store.swift
275:        CREATE TABLE IF NOT EXISTS meeting_session_recordings (
276-            id INTEGER PRIMARY KEY AUTOINCREMENT,
277-            meeting_id INTEGER NOT NULL REFERENCES meetings(id) ON DELETE CASCADE,
278-            path TEXT NOT NULL,
279-            UNIQUE(meeting_id, path)
280-        );

$ grep -rn 'MeetingSummaryClient.summarize(' app/native/sources/native-app
app/native/sources/native-app/audio-file-import-controller.swift:254:            formattedNotes = try await MeetingSummaryClient.summarize(
app/native/sources/native-app/controller.swift:7992:            let notes = try await MeetingSummaryClient.summarize(
app/native/sources/native-app/controller.swift:8389:                    formattedNotes = try await MeetingSummaryClient.summarize(
app/native/sources/native-app/controller.swift:12516:            regeneratedNotes = try await MeetingSummaryClient.summarize(
app/native/sources/native-app/meeting-session.swift:1615:                formattedNotes = try await MeetingSummaryClient.summarize(

$ grep -n 'static func defaultDocumentMode' -A10 app/native/sources/native-app/meeting-detail-view.swift | grep -n 'structuredNotes' 
9:1553-        return meeting.notesState == .structuredNotes
```

Nothing deletes audio by age. A meeting can hold several session recordings. A summary is requested from four places: the stop of a recording, a file import, a re-transcription or full pass and the join of a resumed meeting. A meeting without a written summary opens on its transcript.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Add "Delete audio after" under "Keep meeting audio", with Off, 30 days, 90 days, 180 days and 1 year, starting at Off
- Count the recordings and their size and ask before it is switched on or shortened
- Delete old recordings at launch and once a day, with their waveform files, and keep transcript and notes
- Keep the audio of one meeting from its page
- Say on a meeting when and why its audio was deleted
- Add "Write a summary automatically" under "After a meeting", starting on

### Out of Scope
- Dictation audio, which phase `017-dictations-feed` keeps and cleans with its own setting
- Screen recording videos in `meeting-recordings/videos`
- Moving files to the Trash or any way to bring deleted audio back
- Running the clean up from the command line tool or a chat tool
- Changing the default summary behaviour or the title of a meeting

### What changes for the person
- Nothing changes until the person switches the clean up on or the summary switch off.
- After a clean up a meeting can no longer be played, transcribed again, split, repaired from its audio or used for a voice sample.
- With the summary switch off, a new meeting opens on its transcript.
- The page action reads "Write summary" on a meeting that has none.

### Deleting audio, what happens

The row reads "Delete audio after" with "You keep the notes and transcript.". Choosing a time first shows a dialog with the number of meetings, the size on disk, the date of the oldest and what stops working for them. It says that this cannot be undone. The buttons are "Cancel", which is the default, and "Turn on and delete". Today a stop counts failed microphone parts for analytics only and stores nothing. This phase stores for each new meeting whether a part of either side failed. A later transcription without a failure clears the gap. Meetings from before have no mark. The dialog counts them apart and offers the box "Also delete audio of older meetings, whose transcripts the app cannot check for gaps", not ticked.

With nothing old enough the dialog says so and the second button reads "Turn on". When the library or a resume snapshot cannot be read, the dialog says the library could not be read and offers no confirmation. A confirmation that cannot count stores nothing. A shorter time asks again. A longer time and Off do not ask. A longer time moves a confirmed time with it when the stored time was the confirmed one, because it can only keep more audio. A stored time that was never confirmed stays unconfirmed.

The row stays usable when "Keep meeting audio" is Never, because older recordings can still be there. Below the row one line gives the last clean up with its count and size.

A recording is deleted only when every one of these holds for every meeting that uses the file:

| Guard | Why |
|---|---|
| The meeting is completed, not recording, processing, failed or a note only | It may still need the audio |
| Its transcript holds text | Without it the audio is the only record |
| Its transcript has no known gap from a failed part | The audio is the only copy of that part |
| It has a gap mark, or the person ticked the box for older meetings | For older meetings the app cannot tell |
| No re-transcription, full pass, import, split, comparison, playback, resume, repair from audio, voice sample play, review of speakers or waveform read of it is running or queued | The file is in use |
| No recovery file stands beside the recording and no resume snapshot names it | A stop, a crash or a format change is not finished |
| "Keep this meeting's audio" is off | The person asked to keep it |
| The meeting ended and the file was last changed longer ago than the chosen time | A wrong date on one of the two must not delete |
| The clock is not earlier than at the last run | A clock that was set back or forward and back is not trusted |
| The file lies inside the app's `meeting-recordings` folder, outside `videos` | Nothing else on the disk is ever removed |
| The confirmed time equals the stored time | A copied or edited config cannot start deleting by itself |

Each file is checked again right before it is removed, and the removal claims every meeting that names it in the busy registry before that recheck. A deleted meeting names no recording, because deleting a meeting clears its paths and its session rows in the same step, so it shares no file with a live meeting. The first run after the dialog removes only files that the dialog counted. The paths stay stored, so a resumed meeting still knows which part of the transcript came from which session. A record per removed file and stored path holds the meeting, the date and the size, so a meeting that names one file by two stored paths gets a record for each path. A recovery file is read beside the resolved path and beside every stored path of the entry.

Only one run goes at a time. A confirmation during a run waits for it and then runs with the bound it counted, and a run clears the counted bound in the config only when that bound is still the one it began with. Every recheck reads the live choice through a thread safe value that the main actor writes in the same step as the config. Turning the clean up off during a run ends it before the next removal. A longer time and an unticked box for older meetings count from the next file on. A choice that would remove more than the run began with ends that run, and the next run follows it under the new choice. Keeping a meeting whose removal is claimed answers that the choice came too late and saves nothing, so the page never shows kept over a removed file.

"Keep this meeting's audio" is in the page actions and beside the player. It is local and is not synced.

A meeting with removed audio shows "The audio was deleted on <date> by the clean up in Settings. The transcript and notes are kept." where the player stood. Re-transcribe, split and repair are disabled with that reason. Times in the notes do not play. A voice sample from that meeting says that its audio was deleted. Known voices stay known.

### Dictation audio

Phase 017 plans its own setting "Keep dictation sound" (Off, 1, 7, 30 or 90 days, starting at 7) with its own folder and button in the local storage settings. This clean up never reads that folder and that setting never touches a meeting. The two rows name what they delete.

### Summaries, today and with the switch

Today every finished recording and every imported file asks the chosen summary service for a summary. A re-transcription and the automatic full pass write it again. A resumed meeting gets a new one over the joined transcript. When the request fails, also when no service is set up, the notes hold "Summary failed", the reason and the raw transcript. A title is asked from the same service when neither the person nor the calendar gave one.

| Case | Switch on, the default | Switch off |
|---|---|---|
| Recording stops | As today | No summary request. Notes stay empty |
| File import | As today | No summary request. Notes stay empty |
| Resume, full pass or re-transcribe of a meeting with a written summary | As today | As today, the existing summary is rewritten |
| The same for a meeting without one | As today | No request. Notes are left as they are |
| "Write summary" or "Regenerate summary" pressed | As today | As today |
| Title of a new meeting | As today | As today |
| Command line tool with its summarize option | As today | As today, the option is its own choice |

Own notes, speaker names, the automatic export and the post meeting hook run as today.

### Decisions of the planner

- Older meetings without a gap mark are deleted only when the person ticks their box. Reason: the app cannot tell whether their transcripts are whole and deletion is final.
- The times are Off, 30, 90, 180 days and 1 year and nothing shorter. Reason: a short time would delete audio a person has not had a chance to check.
- Files are removed, not moved to the Trash. Reason: the purpose is to free space and the operator was told it cannot be undone.
- The age counts from the end of the meeting and the change date of the file, whichever is later. Reason: one wrong date must not delete.
- With the switch off, an existing written summary is still rewritten after a re-transcription or resume. Reason: a stale summary would describe an older transcript.
- Dictation audio keeps its own setting from phase 017. Reason: the two have different lengths and uses.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meeting-audio-cleanup.swift` | Create | The guards as a pure plan, the preview, the run and the daily timer |
| `app/native/sources/native-app/meeting-summary-policy.swift` | Create | One function that says whether a run may request a summary |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | Keep flag, gap mark, removal records and the queries of the plan |
| `app/native/sources/transcriber-core/storage-models.swift` | Modify | Keep flag and gap mark of a meeting |
| `app/native/sources/native-app/models.swift` | Modify | Cleanup time, confirmed time and the summary switch in the config |
| `app/native/sources/native-app/controller.swift` | Modify | Run at launch and daily, busy states, resume and full pass rule |
| `app/native/sources/native-app/meeting-session.swift` | Modify | Store the gap mark and ask the summary policy at stop |
| `app/native/sources/native-app/audio-file-import-controller.swift` | Modify | Ask the summary policy on import |
| `app/native/sources/native-app/meeting-detail-view.swift` | Modify | Reason line, keep control and disabled actions |
| `app/native/sources/native-app/meeting-detail-chrome.swift` | Modify | Keep action and "Write summary" |
| `app/native/sources/native-app/meetings-list-layout.swift` | Modify | A removed file does not count as saved audio |
| `app/native/sources/native-app/settings-view.swift` | Modify | The two rows, the dialog and the last run line |
| `app/native/sources/native-app/settings-section-list.swift` | Modify | Search entries |
| `app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift` | Create | Every guard, preview equals run, records |
| `app/native/tests/transcriber-tests/meeting-summary-policy-tests.swift` | Create | Every case of the table |
| `app/native/tests/transcriber-tests/settings-state-shots.swift` | Modify | Pictures |
| `app/design-system/README.md` | Modify | The reason line and the dialog |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/controller.swift
app/native/sources/native-app/meeting-session.swift
app/native/sources/native-app/audio-file-import-controller.swift
app/native/sources/native-app/meeting-detail-view.swift
app/native/sources/transcriber-core/dictation-store.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | The clean up is off for every new and every updated install. It runs only when the stored time equals the time confirmed in the dialog. No chat tool, settings definition or command line path can set the confirmed time. | `swift test --package-path app/native --filter MeetingAudioCleanup` prints `issues 0` |
| REQ-002 | Switching on or shortening the time first shows how many meetings and how much space are affected. Cancel changes nothing. The first run removes no file the dialog did not count. | `--filter MeetingAudioCleanup` compares the preview set with the removed set and prints `issues 0` |
| REQ-003 | A file is removed only when every guard of the table in scope holds. Each guard is checked again right before the removal. | `--filter MeetingAudioCleanup` breaks one guard at a time in a temporary folder and prints `issues 0` |
| REQ-004 | Removal takes only the audio file and its waveform file. Transcript, notes, own notes, speakers, folder and screen recordings are unchanged. | `--filter MeetingAudioCleanup` compares the store and the folder before and after and prints `issues 0` |
| REQ-005 | A meeting with a failed part of the microphone or the other side keeps its audio. A meeting from before the gap mark keeps its audio unless the box in the dialog was ticked. | `--filter MeetingAudioCleanup` and `--filter MeetingSession` print `issues 0` |
| REQ-006 | A removal that fails keeps the record unwritten, is tried again on a later run and is counted as failed in the last run line. A crash between removal and record is found by the next run and recorded. | `--filter MeetingAudioCleanup` injects a failing removal and a missing file and prints `issues 0` |
| REQ-007 | Dictation audio is never read or removed by this clean up. | `--filter MeetingAudioCleanup` places a dictation folder beside the meetings and prints `issues 0` |
| REQ-008 | With the summary switch on, every summary request happens as today. With it off no request is made by stop or import and no run writes the first summary of a meeting. | `--filter MeetingSummaryPolicy` walks every row of the table with a counting client and prints `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-009 | "Keep this meeting's audio" keeps all recordings of that meeting, also a file it shares with another meeting. It can be set before the clean up is on. | `--filter MeetingAudioCleanup` prints `issues 0` |
| REQ-010 | A meeting with removed audio says when and why in place of the player. Play, re-transcribe, split, repair and voice sample are absent or disabled with the reason. The meeting list and the review of speakers no longer count it as holding audio. | `--filter MeetingAudioCleanup` and `--filter Meetings` print `issues 0` |
| REQ-011 | A resumed meeting whose older audio was removed still replaces only the text of the session in the new recording. | `--filter MeetingResume` and `--filter SpeakerRetranscription` print `issues 0` |
| REQ-012 | Both rows are found by the settings search, stand where phase 023 names them and are saved per config key. | `--filter SettingsSectionList` prints `issues 0` |
| REQ-013 | A meeting without a summary offers "Write summary" and says which service to set up when none is. | `--filter MeetingDetail` prints `issues 0` |
| REQ-014 | The page follows the window width. Lengths are rem tokens, size ladder steps or named constants of their component. Page lengths use `TranscriberFluidLength`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. The two rows and the reason line wrap as the other rows do and the dialog keeps its two buttons in view at 520 points. | `swift test --package-path app/native --filter MeetingAudioCleanup` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-015 | Every control can be reached and used from the keyboard. Both rows are reached with Tab, Escape and Return in the dialog cancel and the keep control is in Command-K of the meeting. | `swift test --package-path app/native --filter MeetingAudioCleanup` prints `issues 0`, then the operator tries it |
| REQ-016 | VoiceOver reads every control with its name, value and state. The dialog reads the counts and that it cannot be undone. The keep control says whether the audio is kept. | Accessibility expectations in `app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift` print `issues 0`, then one pass with VoiceOver |
| REQ-017 | With Reduce Motion on, rows and the dialog change without movement. | `app/native/tests/transcriber-tests/meeting-audio-cleanup-tests.swift` checks the reduced motion path and prints `issues 0` |
| REQ-018 | No search, scroll or resize step is slower than before this phase. | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after |
| REQ-019 | The picture run holds these states: both rows with their defaults, the dialog with counts, the dialog with nothing to delete, a meeting with removed audio, a kept meeting and a meeting without summary. | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/settings-state-shots.swift` |
| REQ-020 | Documents and the changelog say what was built and nothing more: `app/design-system/README.md`, `app/feature-catalog/app-shell/settings-window.md`, the meeting pages of the catalog and playbook and `app/changelog/`. | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes |
| REQ-021 | Blocks the phase: the built page matches its approved drawings `settings-1` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 031` prints `RESULT: PASSED` |
| REQ-022 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: No recording is removed before a person confirmed it with its count and size.
- **SC-002**: Every transcript and note is unchanged after a clean up.
- **SC-003**: With the switch off a finished meeting shows its transcript and no summary was requested.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Audio is deleted that someone needed, which cannot be undone | High | Off at first, a dialog with numbers, the guards, a keep control and tests per guard |
| Risk | A transcript with failed parts counts as present and its audio goes | High | A stored gap mark for new meetings and a separate box for older ones |
| Risk | A shared file of a split meeting is removed for one of them | High | The guards hold for every meeting that names the file |
| Risk | A path that reads "has a recording" from the stored string offers missing audio | Medium | One helper answers it and every reader uses it |
| Dependency | Phase 023 | Medium | Build after it |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The run works off the main thread and never delays launch or a recording.

### Security

- **NFR-S01**: Only counts, sizes and dates are logged, never titles or paths. Nothing leaves the Mac.

### Reliability

- **NFR-R01**: Quitting during a run leaves every file either whole or recorded as removed on the next run.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- The recordings folder is moved or on a disk that is not there, so nothing is recorded as removed.
- A recording stored outside the folder by an older version, which is kept.
- A file already deleted by hand, which keeps the present missing audio text.
- A recording made before the clean up existed.
- A meeting on the playing page when the daily run starts.
- A summary switch turned off while a meeting is processing, which the request reads at the moment it would start.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 21/25 | Two functions, store changes and several readers of audio |
| Risk | 23/25 | Irreversible deletion of user data |
| Research | 10/20 | Every reader of a recording path and every summary path |
| **Total** | **54/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The operator answered on 2026-12-26 "Keep the title request": a new meeting without a title still asks the summary service for a name, and the setting says so.
<!-- /ANCHOR:questions -->

---
