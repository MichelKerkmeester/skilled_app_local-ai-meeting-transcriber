---
title: "Implementation Plan: Meeting notes with an outline and the words behind a sentence"
description: "A third column and a proof pane around the present editor, with pure rules for outline and proof."
trigger_phrases:
  - "meeting notes outline plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Meeting notes with an outline and the words behind a sentence

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | None new. Times stay as links in the note text |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The finished notes page gets an outline to the left of the note and a details pane to the right. A press on a time swaps the details pane for a proof pane fed by the turns the transcript already parses.

### Reused parts

- `TranscriptTurns.cachedTurns` and `TranscriptPlayback.offsets` give the lines and their place in the recording.
- The `#t=` link of the notes editor and its `onSeek` call give the press on a time.
- `MeetingNotesStructure` gives open tasks and `ContextRailModel` gives people, talk time, chapters and related meetings.
- `MeetingPlaybackModel`, the waveform of `meeting-recording-player-view.swift` and `TranscriberContextRail` give Recording and People.

### Sizes

The drawing is made for a 1120 point frame. Each size maps to a named step.

| Drawing | Step or role |
|---|---|
| Outline pane 168 wide | `TranscriberFluidLength.sideColumn` |
| Details and proof pane 300 wide | `TranscriberFluidLength.sidePanel` |
| Note column | The rest, at most the 760 point reading column, never under 400 where the window has room |
| Title 20, section 14, body 13, time and labels 11 | Type steps 20, 14, 13 and 11 |
| Outline rows 32 | Menu row 32 |
| Fact rows 28 | Sidebar row 28 |
| Person rows 44 | Two line row 44 |
| Faces 28 and 18 | Ringed face 24 and chip face 18 |
| Buttons 28 | Regular control 28 |
| Pane padding 20, section gap 24 | `spacing20` and `spacing24` |
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] An invented transcript and model answer for the time request are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The suites of the changed files print `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Pure rules with plain views around the present editor

### Key Components
- **Outline rules**: entries from headings and chapter lines and the current one from the scroll position.
- **Proof rules**: from a place in seconds to the five turns, the chosen one and the speaker.
- **Fold rules**: the details pane folds under 760 unzoomed points, the outline folds when the note column would fall under 400.
- **Time request**: the model gets the stamped transcript and cites a stamp. The app turns each stamp into a `#t=` link with `TranscriptPlayback.place` and drops any where no line starts.

### Data Flow
The note text gives the links. A press gives a place in seconds. The proof rules pick turns from the parsed transcript and the pane draws them. Play seeks the shared playback model.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Finished notes page | Player above, rail right | Three columns | Page tests and pictures |
| Notes editor | Draws time links | Press opens proof, marked sentence | Editor suites |
| Summary request | No times asked | Asks for a time per sentence | `meeting-summary-client-tests.swift` |
| Transcript tab | Seek target | unchanged here | Phase 005 |

Required inventories:
- Every place that draws or follows a `#t=` link.
- Every test that pins the rail, the chapters menu or the player above the tabs.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Setup: measure the page.
2. Outline and fold rules with their tests.
3. Details pane from the parts of the rail.
4. Proof pane and time press.
5. Times from the summary.
6. Narrow windows, keyboard, VoiceOver, pictures and documents.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Outline entries, proof lines, fold rules | `meeting-notes-outline-tests.swift` |
| Regression | Page, editor and playback | `meeting-page-tests.swift`, `meeting-notes-page-tests.swift`, `meeting-playback-model-tests.swift` |
| Layout | 520 to 1920 points at three zoom steps | `window-resize-meeting-page-tests.swift` |
| Performance | Scroll and resize | `performance-budget-tests.swift` |
| Visual | At rest, proof open, narrow | `meeting-page-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phase 001-shared-page-parts | Internal | Planned | Shared parts missing |
| Chosen summary model | External | Set by the person | A summary without usable times shows none |
| Packet 144-resizable-panels | Internal | Planned | Panes keep fluid widths |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: typing, scrolling or resizing costs more than before, or a note loses text.
- **Procedure**: Revert the commits of this phase. Notes keep their links, which the old page follows as before.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phase 001 | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---

