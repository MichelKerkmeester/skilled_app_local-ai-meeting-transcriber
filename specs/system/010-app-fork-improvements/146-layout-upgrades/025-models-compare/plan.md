---
title: "Implementation Plan: Compare two models on one minute of your own recording"
description: "Two passes over a temporary one minute clip, one after the other, with no write to the library."
trigger_phrases:
  - "models compare plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Compare two models on one minute of your own recording

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | Nothing stored. Temporary files only |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The clip is cut from the saved recording into a temporary mono file. A run object transcribes it with model A and then model B through `transcribeRecordedAudio`, applies the dictionary as re-transcription does and aligns the words.

### Sizes from the drawing

The drawing is a 1120 point frame. Each size maps to a step or a named length.

| Drawn | Used in the app |
|---|---|
| Gap between cards 12 | `spacing12` |
| Page inset 20 | `spacing20` |
| Card inset 16 | `spacing16`, corner `cornerLarge` |
| Play button and buttons 28 | `TranscriberControlSize.regular` |
| Text block gaps 12 | `spacing12` |
| Two equal columns | Flexible columns that stack when narrow |
| Waveform | Takes the free width of the player card |

### Reused parts

- `TranscriptionCoordinator.transcribeRecordedAudio`
- `RecordingAudioWindowReader` and `MeetingRecordingTranscriber`
- `MeetingPlaybackModel`
- `MeetingVocabulary.applyOffMain`
- The effect line and buttons of phase 024
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phase `001-shared-page-parts` is built
- [ ] The open questions that block a step have an answer

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `swift test --package-path app/native --filter ModelsCompare` prints `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One run, no write

### Key Components
- **Run**: owns order, cancel, temporary files and reload
- **Diff**: pure word alignment
- **Page**: player, two columns and empty states
- **Busy gate**: the present re-transcription condition, shared with the run

### Data Flow
Saved recording, one minute clip in a temporary folder, pass A, release, pass B, alignment, view. Nothing flows back to the store. Only the Use button writes, through `setDefaultFinalModel`.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Re-transcription and import | Refuse when busy | Also refuse while comparing | Busy tests |
| Dictation | Uses a loaded model | Cancels a comparison first | Run tests |
| Model removal | Needs no run of the model | Waits while comparing | Run tests |
| Idle model release | Counts uses | Unchanged, the pass counts as a use | Model idle keeper suite |
| Product analytics | Counts meeting transcriptions | A comparison is not counted | Analytics suite |

Required inventories:
- Every condition of `canRetranscribeMeeting` and `canModifyModelFiles`.
- Every loaded model slot that a pass can replace.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the alignment and the clip reader with tests.
2. Write the run with the busy gate and test store, order and cancel.
3. Draw the page and the states.
4. Wire the button of phase 024.
5. Pictures, documents and checks.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Alignment, clip start and length | `models-compare-tests.swift` |
| Integration | Store unchanged, order, cancel, reload, busy states | `models-compare-tests.swift` with a test transcriber |
| Regression | Re-transcription, recording transcriber, idle release | `meeting-recording-transcriber-tests.swift`, `speaker-retranscription-tests.swift`, `model-idle-keeper-tests.swift` |
| Visual | Waiting, running, done, failed, empty, narrow | `models-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `024-models-jobs` | Internal | Planned | No way in |
| A downloaded second model | External | Depends on the person | The page says so |

### Order against the other phases

After 001 and 024. It does not block any later phase.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a comparison changes a stored meeting or leaves dictation on the wrong model.
- **Procedure**: Revert the commits of this phase. Nothing was stored.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `001-shared-page-parts` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
