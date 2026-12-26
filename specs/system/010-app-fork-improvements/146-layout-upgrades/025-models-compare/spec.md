---
title: "Feature Specification: Compare two models on one minute of your own recording"
description: "One minute of a saved recording is written by two models on this Mac and the words that differ are marked."
trigger_phrases:
  - "models compare"
  - "phase 25 models compare"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Compare two models on one minute of your own recording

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
| **Phase** | 25 of 33 |
| **Predecessor** | 024-models-jobs |
| **Successor** | 026-shortcuts-in-row |
| **Handoff Criteria** | A comparison leaves the library and the settings byte for byte unchanged |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 25** of the Build the approved page layouts specification.

**Scope Boundary**: The comparison view opened from the Models section, its run and its word marking.

**Dependencies**:
- Phase `024-models-jobs` for the button and the way back
- Phase `001-shared-page-parts`

**Deliverables**:
- A player for one minute of a saved meeting
- Two columns of text with differing words marked
- A button that sets the chosen model for the job
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Round 1, for Models: "I like a but also want features of b and c". Approved without a note in round 5, with the comparison drawn.

### Problem Statement
A person can only judge a model by switching to it and transcribing a whole meeting again, which replaces the stored transcript. The app has no way to run a model on a recording without saving the result.

### Purpose
A person hears one minute of their own recording, reads it from two models and picks one, with nothing stored and nothing sent.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ grep -n 'static let windowSeconds: Double = 5\|actor MeetingRecordingTranscriber' app/native/sources/native-app/meeting-recording-transcriber.swift
293:actor MeetingRecordingTranscriber {
294:    static let windowSeconds: Double = 5

$ grep -n -A3 'func canRetranscribeMeeting' app/native/sources/native-app/controller.swift
8092:    func canRetranscribeMeeting(_ meeting: MeetingRecord) -> Bool {
8093-        !isShuttingDown && meetingRetranscriptionTasks.isEmpty && appState.modelFileMutationCount == 0 && appState.activeAudioImportCount == 0 && !isMeetingRecording() && !isStartingMeetingRecording
8094-            && backgroundMeetingProcessingCount == 0 && importTask == nil
8095-            && !isInteractiveAudioActivityInProgress

$ grep -n 'func transcribeRecordedAudio\|private func withModelReservation\|nonisolated let inferenceGate' app/native/sources/native-app/transcription-runtime.swift
220:    nonisolated let inferenceGate = InferenceGate()
1196:    private func withModelReservation<T>(for backend: String, _ operation: () async throws -> T) async throws -> T {
1867:    func transcribeRecordedAudio(

$ grep -n 'modelUseGates\[' app/native/sources/native-app/transcription-runtime.swift
1198:        let gate = modelUseGates[backend] ?? modelUseGates["fluidaudio"]!
```

`transcribeRecordedAudio` returns a result and writes nothing to the library. `controller.retranscribe` is the path that stores, and this phase does not call it. The model gates of the coordinator are one per backend, so they do not stop two different backends from running at once. The comparison has to order its own two passes.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Open "Compare for meetings" from the button on the Meetings card, with "Back to models" and Escape
- Play one minute of a saved recording with its waveform and offer "Other minute"
- Write the minute with two downloaded models one after the other and mark the words that differ
- Show the measured seconds and the number of differing words per model
- Mark dictionary names that one text has and the other lacks
- Set the chosen model for Meetings from its column

### Out of Scope
- Saving a comparison, because it is a trial
- Hosted models, because the page says both ran on this Mac
- Downloading a model from this view
- A count of wrong names, because the app cannot know the right words
- Comparing dictation, summaries or live captions

### What changes for the person
- Nothing is taken away. The view is new and opens from the Models section.

### The page, as drawn

The line at the top reads "Models" then "Compare for meetings", with "Both ran on this Mac" at the right and "Back to models" with Escape in the page bar. The player card has play or pause, the meeting title, "date · One minute from 04:00", the waveform and "Other minute". The title is a menu that picks the meeting. The minute starts at the first minute with speech, so "04:00" in the drawing is a sample. The left column is the model in use, marked "In use for Meetings", with "Keep" and its name. The right column is the other model with "Use", its name and "for meetings". Each column has a menu of model names, the maker, the text in paragraphs with differing words marked, the seconds for this minute and the number of differing words. Phase 024 owns speed and accuracy, measured on this Mac and from a named source. This view draws no bars of its own. The effect line of phase 024 stands below both.

The drawing shows "1 name wrong" and "All names right". The app has no right answer to check against. The line counts the differing words instead, and a dictionary name that one text has and the other lacks gets its own mark with the words "name from your dictionary".

### Decisions of the planner

- No count of wrong names. The page counts differing words and marks dictionary names that one text has and the other lacks. Reason: the app cannot know which text is right.
- A menu on the title picks the meeting. Reason: the drawing shows the title and no other picker.
- The minute starts at the first minute with speech. Reason: a fixed start can be silent or past the end.
- Only Meetings gets the comparison first. Reason: the drawing shows it for Meetings and dictation and captions work differently.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/models-compare-view.swift` | Create | The page |
| `app/native/sources/native-app/models-compare-run.swift` | Create | The two passes, cancel and clean up |
| `app/native/sources/native-app/models-compare-diff.swift` | Create | Word alignment as a pure function |
| `app/native/sources/native-app/meeting-recording-transcriber.swift` | Modify | Read a window of one minute from a start time |
| `app/native/sources/native-app/transcription-runtime.swift` | Modify | A pass that is not counted as a meeting transcription and can unload after |
| `app/native/sources/native-app/controller.swift` | Modify | One gate for comparison, recording, import and re-transcription |
| `app/native/sources/native-app/models-view.swift` | Modify | The button and the way in and back |
| `app/native/sources/native-app/settings-page.swift` | Modify | Way back in the page bar |
| `app/native/tests/transcriber-tests/models-compare-tests.swift` | Create | Store untouched, order, cancel, marking |
| `app/native/tests/transcriber-tests/models-state-shots.swift` | Modify | Pictures |
| `app/design-system/README.md` | Modify | Comparison columns |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-recording-transcriber.swift
app/native/sources/native-app/transcription-runtime.swift
app/native/sources/native-app/controller.swift
app/native/sources/native-app/meeting-playback-model.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | A comparison writes nothing to the library, the config or the meeting. The clip and its chunks are temporary files that are removed when the view closes, on cancel and on failure. | `swift test --package-path app/native --filter ModelsCompare` hashes a fixture store and config before and after and lists the temporary folder, and prints `issues 0` |
| REQ-002 | The two passes run one after the other in one task. A second comparison cannot start. The first model is released before the second loads, unless it is a model in use. | `--filter ModelsCompare` records load and inference times with a test transcriber and prints `issues 0` |
| REQ-003 | No comparison starts while a meeting records or starts, a recording is re-transcribed, a file is imported or a model file is changed. Starting a meeting or a dictation cancels a running comparison. While it runs, re-transcription, import and model removal wait. Afterwards the models in use are ready again. | `--filter ModelsCompare` drives each case and prints `issues 0` |
| REQ-004 | Both texts come from models on this Mac. No hosted model is offered and no network request is made. | `--filter ModelsCompare` asserts the offered list holds no hosted model and prints `issues 0` |
| REQ-005 | Use for meetings sets the final model of Meetings only and Keep changes nothing. | `--filter ModelsCompare` compares stored keys and prints `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-006 | Words that differ are marked in both columns with underline and a plate, never by colour alone. Case and punctuation do not count as a difference. | `--filter ModelsCompare` checks the alignment on fixed texts and prints `issues 0` |
| REQ-007 | The default is the newest meeting with a saved recording. The title is a menu of meetings with a recording. The clip starts at the first minute with speech, found with the speech detection of the meeting path. "Other minute" moves on to the next minute with speech and wraps at the end. | `--filter ModelsCompare` prints `issues 0` |
| REQ-008 | Each column counts its differing words. A name from the dictionary that one text has and the other lacks is marked as such and no line says a name is wrong or right. | `--filter ModelsCompare` checks count and name marks on fixed texts and a fixed dictionary and prints `issues 0` |
| REQ-009 | Without a saved recording, or with fewer than two usable models, the page says which is missing and offers the way to Models or Settings. | `--filter ModelsCompare` prints `issues 0` |
| REQ-010 | Each column shows that it waits, runs, is done or failed, with "Try again" on failure. The seconds are the measured time of its pass without model loading. | `--filter ModelsCompare` prints `issues 0` |
| REQ-011 | The page follows the window width. Lengths are rem tokens, size ladder steps or named constants of their component. Page lengths use `TranscriberFluidLength`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. Below a 760 point content width the two columns stack and "Other minute" moves under the waveform. | `swift test --package-path app/native --filter ModelsCompare` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-012 | Every control can be reached and used from the keyboard. Space plays or pauses, Left and Right move within the minute, Tab reaches both menus and buttons and Escape goes back and cancels. | `swift test --package-path app/native --filter ModelsCompare` prints `issues 0`, then the operator tries it |
| REQ-013 | VoiceOver reads every control with its name, value and state. Each column is a named group. A marked word adds "differs". The player says the meeting and the start time. | Accessibility expectations in `app/native/tests/transcriber-tests/models-compare-tests.swift` print `issues 0`, then one pass with VoiceOver |
| REQ-014 | With Reduce Motion on, the waveform does not animate and progress shows as words. | `app/native/tests/transcriber-tests/models-compare-tests.swift` checks the reduced motion path and prints `issues 0` |
| REQ-015 | No search, scroll or resize step is slower than before this phase. | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after |
| REQ-016 | The picture run holds these states: both columns done, running, one failed, no recording, one model only, a silent minute and the narrow stacked view. | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/models-state-shots.swift` |
| REQ-017 | Documents and the changelog say what was built and nothing more: `app/design-system/README.md`, `app/feature-catalog/transcription-models/models-page.md`, its playbook file and `app/changelog/`. | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes |
| REQ-018 | Blocks the phase: the built page matches its approved drawings `models-2` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 025` prints `RESULT: PASSED` |
| REQ-019 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A person compares two models without changing a stored meeting.
- **SC-002**: The store test and the order test pass.
- **SC-003**: A dictation right after a comparison uses the stored model.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Two models of one family replace each other in one loaded slot and leave the wrong one for dictation | High | Load the models in use again after the run and test it |
| Risk | Two large models fill the memory | Medium | Release the first before the second |
| Risk | A minute from one channel only hides the other side | Medium | Mix both channels into the clip |
| Dependency | Phase 024 | High | Build after it |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The alignment runs off the main thread and the page stays responsive during both passes.

### Security

- **NFR-S01**: The clip and both texts stay on this Mac and are never logged.

### Reliability

- **NFR-R01**: A recording that is deleted while the view is open ends the run with a plain message.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- No minute holds speech, so the page says so and no run starts.
- The recording is stereo or M4A.
- A recording kept only for a resumed meeting with several sessions.
- Apple Speech as one of the two on macOS 26 or later.
- Both menus set to the same model, which is not offered.
- The app quits during a run.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 16/25 | One new view and run, small changes in three files |
| Risk | 18/25 | Shared model slots and busy states |
| Research | 10/20 | How runs share memory and gates |
| **Total** | **44/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. Each question is settled under Decisions of the planner.
<!-- /ANCHOR:questions -->

---
