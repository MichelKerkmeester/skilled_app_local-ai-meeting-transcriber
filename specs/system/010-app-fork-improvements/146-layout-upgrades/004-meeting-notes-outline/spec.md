---
title: "Feature Specification: Meeting notes with an outline and the words behind a sentence"
description: "The notes tab gets an outline, times that open the lines behind a sentence and a details pane with people, facts and the recording."
trigger_phrases:
  - "meeting notes outline"
  - "notes outline with proof"
  - "words behind a sentence"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Meeting notes with an outline and the words behind a sentence

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 4 of 33 |
| **Predecessor** | 003-meetings-timeline-view |
| **Successor** | 005-meeting-transcript-player |
| **Handoff Criteria** | Notes and transcript share one title row and one tab line, checked by the meeting page suite |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 4** of the Build the approved page layouts specification.

**Scope Boundary**: The notes tab of a finished meeting page. The transcript tab belongs to phase 005. The pages of a live, processing or failed meeting do not change.

**Dependencies**:
- 001-shared-page-parts comes first and gives the shared title row, side pane and avatar parts
- 005 shares the title row and the tab line with this page

**Deliverables**:
- Outline pane, note column with times, details pane and proof pane
- Fold rules for narrow windows
- Tests, pictures and documents
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator picked the notes layout on 2026-12-25: "B but also add the C feature". On the common note of 2026-12-26 the operator wrote: "Improve design make more consistent and balanced, details etc Check sk code frontend and apply good design principles". The redrawn page was approved without a note on 2026-12-26.

### Problem Statement
A finished meeting shows its recording player above the tabs and a right rail with people and chapters. The notes have no outline. A time in the notes leaves the page for the Transcript tab, so a person cannot read what was said beside the sentence. The app never asks the summary model for a time, so a new summary holds none by itself.

### Purpose
A person reads the note with an outline beside it and presses a time to see the lines behind a sentence without leaving the note.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on 2026-12-26.

```text
$ grep -c 'mm:ss\|#t=\|timestamp' app/native/sources/native-app/meeting-summary-client.swift
0

$ grep -n 'static let contentColumnWidth\|static let narrowBreakpoint' app/native/sources/native-app/design-system/tokens/meeting-page-metrics.swift
14:    static let contentColumnWidth: CGFloat = 760
21:    static let narrowBreakpoint: CGFloat = 760

$ grep -rn '"In this note"\|"Said at' app/native/sources/native-app | wc -l
       0

$ grep -n 'speech_seconds REAL\|sample_start REAL\|sample_end REAL' app/native/sources/transcriber-core/speaker-identity-store.swift
242:            speech_seconds REAL NOT NULL,
243:            sample_start REAL,
244:            sample_end REAL,

$ grep -n 'if documentMode != .transcript { documentMode = .transcript }' app/native/sources/native-app/meeting-detail-view.swift
3858:        if documentMode != .transcript { documentMode = .transcript }
```

No time per summary sentence is stored. The notes are markdown in one column of the meeting. A time exists only where the text holds a link such as `[00:31](#t=31)`, which a person inserts at the playhead or with Add to notes, or where an imported note carries it. A decision or a chapter line may carry a clock token. The summary request sends the transcript with its stamps and never asks for a time back. Talk time is stored per speaker as `speech_seconds`, only for meetings whose voices were measured.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- An outline pane "In this note" with the headings and chapter lines of the shown note. The entry of the section being read is chosen. A press scrolls to it.
- Times at the end of a sentence, decision or task where the note holds one. A press opens the proof pane in the place of the details pane and marks the sentence.
- The proof pane: "Said at" with the time, the speaker and the section, the two lines before, the line itself chosen and the two lines after, Play, Close and "Open the whole transcript".
- The details pane: "Details" with the count of people and open tasks, People with talk time bars, Facts (Date, Started, Length, Folder) and Recording with a play button, a waveform and the length.
- One title row with title, date line, faces, Template and Export. The Notes and Transcript tabs stand under it.

### Out of Scope
- Matching sentences to words in the app. Guessing a time from shared words would show wrong proof.
- A new store of times per sentence. A time lives in the note text as a link, as today.
- The live, processing, note-only and failed pages.
- The transcript tab and its player, which phase 005 owns.

### What changes for the person
- The player above the tabs moves to the Recording block of the details pane on Notes and to the foot of the page on Transcript.
- The People list of the right rail becomes People in the details pane, with naming of a speaker as today.
- The Chapters list of the rail and the "Chapters" menu become entries of the outline.
- Regenerate summary, Add notes and the recording skip buttons leave the tab line. Regenerate and Add notes stay in the Actions panel and keep their keys.
- The related meetings of the rail stay in the details pane under Recording, since the drawing does not show them and does not remove them.
- A press on a time no longer switches to the Transcript tab. The proof pane opens and holds the button that switches.
- The AI notes and My notes switch stays above the note column.
- Editing the note in place, undo, the block menu and the handles stay as today.
- Follow-up links under the title, the screen recording, the part chooser of a resumed meeting and the processing notices stay. The screen recording stands under Recording and the part chooser stands in it.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/meeting-detail-view.swift` | Modify | Three columns, proof pane state, Escape, seek from a time |
| `app/native/sources/native-app/meeting-page-models.swift` | Modify | Fold rules, outline entries and proof lines as pure rules |
| `app/native/sources/native-app/meeting-page-shells.swift` | Modify | Column widths of the finished page |
| `app/native/sources/native-app/design-system/organisms/context-rail.swift` | Modify | People, facts and recording blocks of the details pane |
| `app/native/sources/native-app/notes-block-editor.swift` | Modify | Current section for the outline, marked sentence, time press |
| `app/native/sources/native-app/meeting-summary-client.swift` | Modify | Ask for a time per sentence and keep only times where a line starts |
| `app/native/sources/native-app/design-system/tokens/meeting-page-metrics.swift` | Modify | Named sizes of the new rows |
| `app/native/sources/native-app/meeting-notes-outline.swift` | Create | Outline pane and proof pane views |
| `app/native/tests/transcriber-tests/meeting-notes-outline-tests.swift` | Create | Outline, proof and fold rules |
| `app/native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Modify | Time request and dropped times |
| `app/native/tests/transcriber-tests/meeting-page-state-shots.swift` | Modify | Pictures of the new states |
| `app/feature-catalog/meetings-library/meeting-detail.md` | Modify | Page description |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-detail-view.swift
app/native/sources/native-app/meeting-page-models.swift
app/native/sources/native-app/meeting-page-shells.swift
app/native/sources/native-app/design-system/organisms/context-rail.swift
app/native/sources/native-app/notes-block-editor.swift
app/native/sources/native-app/meeting-summary-client.swift
app/native/sources/native-app/design-system/tokens/meeting-page-metrics.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | The finished notes page shows from left to right the outline "In this note", the note and the details pane, under one title row with title, date, length, folder, faces, Template and Export and the Notes and Transcript tabs. | A layout test at 1120 points prints `issues 0` and the first picture is compared with the drawing |
| REQ-002 | The outline lists every heading and chapter line of the shown note in order, chooses the section being read and scrolls to a section on press. A note with none has no pane. | Outline tests print `issues 0` |
| REQ-003 | A time stands after its sentence where the note holds one and never starts a line. A press marks the sentence and opens the proof pane, a second press or Escape closes it. | Proof tests and editor tests print `issues 0` |
| REQ-004 | The proof pane shows "Said at" the time, the speaker and the section, two lines before, the line chosen and two lines after, Play, Close and "Open the whole transcript", which switches tab and shows that line. | Proof tests print `issues 0` |
| REQ-005 | The details pane shows the count of people and open tasks, People with talk time and a bar, Date, Started, Length and Folder and Recording with Play, waveform and length. A person without measured speech shows no bar. | Page tests print `issues 0` |
| REQ-006 | Nothing the person can do today is lost: editing, undo, My notes, speaker naming, related meetings, follow-up links, screen recording, part chooser and every Actions panel command stay reachable. | The page, editor and action suites print `issues 0` and the loss list in this spec is walked by hand |
| REQ-007 | A new summary asks the model for the time of each sentence, decision and task. A time is kept only when a transcript line starts there and any other is dropped. Old notes are not run again. Copy and export treat time links as today. | `meeting-summary-client-tests.swift` prints `issues 0`, with a time where no line starts dropped |
| REQ-008 | Fluid scale: the page follows the window width, takes rem tokens, size ladder steps and `TranscriberFluidLength` for page lengths, and holds from the smallest window of 520 by 600 to 1920 points at 100, 150 and 200 percent. The details pane folds below 760 unzoomed points and its blocks then stand below the note. The outline folds when the note column would be under 400 points and then stands as a menu above the note. The proof pane then takes the note column with its Close button. | A layout sweep test over window widths 520 to 1920 at the three zoom steps prints `issues 0` and `convention_check.py app` prints `violations=0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-009 | Empty, long and many: no headings, no times, no transcript, no recording, long names and many entries look as the edge cases say. | Tests of each case print `issues 0` |
| REQ-010 | Keyboard and VoiceOver: Tab reaches outline, note, times and pane in reading order, a time is a button named "Said at 00:31", Escape closes the proof pane and the focus returns to the time, and `Copy notes`, `Ask` and `Actions` keep their keys. | Accessibility and key routing tests print `issues 0`, then one pass with VoiceOver by hand |
| REQ-011 | Reduce Motion: Opening and closing the proof pane and scrolling from the outline jump without motion. | A test of the motion choice prints `issues 0` |
| REQ-012 | No search and no scroll is slower than before, and no resize step costs more. | `performance-budget-tests.swift` and the window resize suite of the meeting page print `issues 0`, with the numbers before and after in the summary |
| REQ-013 | The picture run holds these states: at rest, a time open, a note without times, a narrow window and 200 percent. | The picture run with `TRANSCRIBER_SCREENSHOT_RENDER` writes one picture per state from `meeting-page-state-shots.swift` |
| REQ-014 | Documents and changelog are true: feature catalog, manual testing playbook, design system and the pending entry in `app/changelog/`. | `check_catalog_anchors.py` and `check_playbook_scenarios.py` print `violations=0` and `check_changelog_shape.py` passes |
| REQ-015 | Blocks the phase: the built page matches its approved drawings `notes-1`, `notes-2` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 004` prints `RESULT: PASSED` |
| REQ-016 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: At 1120 points the page shows outline, note and details pane in that order, as in the first drawing.
- **SC-002**: A press on a time shows the lines around that time with the right speaker, checked on the invented meeting.
- **SC-003**: The operator reads a real meeting in the next installed version and finds the proof quick to reach.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A summary holds no times, so the proof pane is rarely reached | High | New summaries ask for times. Old notes show times only where they have them |
| Risk | A model names a wrong time for a sentence | High | A time is kept only when a transcript line starts there. The pane shows the real lines, so a person can tell |
| Risk | A third column slows typing or resizing | High | Outline and side pane are drawn beside the editor, never around it. The editor is not rebuilt |
| Dependency | Phase 001-shared-page-parts | High | Its parts are built first |
| Dependency | Packet 144-resizable-panels | Low | If built first, the details pane takes its divider |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Opening the proof pane reads the turns already parsed for the transcript and parses nothing again.

### Security

- **NFR-S01**: Nothing leaves the Mac. A time request goes only to the summary model the person chose.

### Reliability

- **NFR-R01**: A missing recording or a time outside it shows the lines without a Play button.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A note without headings has no outline pane. The note column takes its place.
- A note with no time shows no chips and the details pane stays.
- A meeting without a transcript shows no proof pane, and a time does what a chapter does today.
- A meeting without voice measures shows people without bars and without "Talk time".
- Twelve people: the People list scrolls inside the pane. A long name takes one line with a tail ellipsis and keeps the full name in its help text.
- A time before the first line or after the last shows the nearest five lines.
- Editing the sentence moves or removes its link, and the open proof pane closes.
- A resumed meeting with two recordings keeps the part chooser and each time plays in the right part.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 19/25 | Page layout, two panes and one rule set |
| Risk | 17/25 | Editor, speed and narrow windows |
| Research | 11/20 | Times from the summary need a trial |
| **Total** | **47/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None.

### Decisions of the planner

- New summaries ask the model for the time of a sentence. Reason: the approved drawing rests on it.
- A time is kept only when a transcript line starts there and a wrong one is dropped. Reason: a time without a line would show wrong proof.
- Old notes are not run again and show times where they have them. Reason: a new run would replace text the person may have edited.
- Copy and export treat time links as today. Reason: the layout changes no output.
- Related meetings stay under Recording. Reason: the drawing does not show them and does not remove them.
- The outline takes the fluid width of the app, `TranscriberFluidLength.sideColumn`. Reason: no page length is a free number.
- The talk time is the stored speech time and a person without it shows the name only. Reason: it is the time the rail shows today.
<!-- /ANCHOR:questions -->

---

