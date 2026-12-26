---
title: "Implementation Plan: Show the meeting recorder on one line with more on hover"
description: "One SwiftUI view draws line and card inside the present floating panel."
trigger_phrases:
  - "floating recorder plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Show the meeting recorder on one line with more on hover

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI and AppKit on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | One new setting for the Notch style. Notes and the custom place are stored as today. |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The meeting presentation of the floating controller is replaced by one view with two sizes. Places, drag, pause and stop stay the calls of today.

### Steps
1. Write the place and frame rules for line and card as pure functions.
2. Build the view with the fixed theme.
3. Host it in the floating panel and route the notch meeting to it.
4. Add title and time providers, then Mark and Note.
5. Move the transcript under the card and Discard to the menu.
6. Pictures, budgets, documents and changelog.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Phase 001-shared-page-parts is built
- [ ] Any item marked OPEN in `spec.md` is answered or its default is taken
- [ ] The budget numbers of today are written down

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `swift test --package-path app/native --filter FloatingRecorderTests` passes
- [ ] `swift test --package-path app/native --filter PerformanceBudgetTests` passes
- [ ] `python3 scripts/checks/convention_check.py app` prints `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One view, two sizes, present calls

### Key Components
- **Recorder view**: line and card at actual size
- **Frame rules**: where each stands for a place, a screen and a notch
- **Note writer**: one path into My notes

### Reused Parts
- `InteractiveFloatingPanel`, drag, custom place and hover exit of the floating controller
- The island geometry for the place under the notch
- `NotchWaveformView` or the pill waveform
- `MeetingMark`, `manualNotesEditor.addMark` and `updateMeetingManualNotes`
- `toggleMeetingRecordingPause`, `requestStopMeetingRecording`, `openActiveMeetingNotes`, `discardMeetingWithConfirmation`

### Data Flow
The controller gives the view the title, the recorded time and the sound level. Buttons call the controller. Mark and Note reach the open notes editor or the stored notes.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Meeting pill | Discard, bars, stop | Replaced by the line and card | Recorder tests |
| Notch island | Meeting wings | Line by default, wings by choice | Notch tests |
| Transcript panel | Opens on hover | Opens under the card | Floating surface tests |
| Dictation and instruction indicators | Own forms | Unchanged | Present suites |

Required inventories:
- Every caller of the indicator that depends on `isMeetingRecording`.
- Every test that pins the meeting pill size.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup measures and writes the frame rules. Implementation builds the view and moves the meeting functions. Verification draws the states and checks that size never follows zoom. The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Frames, hover, pause, stop, notes writes, zoom | `FloatingRecorderTests` |
| Regression | Notch, floating surfaces, marks | `NotchIndicatorTests`, `FloatingSurfacesTests`, `MeetingMarkMomentTests` |
| Performance | Cost while recording | `PerformanceBudgetTests`, `while-recording-performance-tests.swift` |
| Visual | Named states | `floating-state-shots.swift` through the picture run |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| 001-shared-page-parts | Internal | Not built | Order only, this surface can be built without it |
| Answer on the Notch place | Internal | Given on 2026-12-26 | None, the line is the standard |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a meeting cannot be paused or stopped from the recorder, notes lose text or an indicator suite fails.
- **Procedure**: revert its commits. The pill and island return as before.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
001-shared-page-parts ──► Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | 001-shared-page-parts | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close of the floating drawing |
<!-- /ANCHOR:phase-deps -->

---
