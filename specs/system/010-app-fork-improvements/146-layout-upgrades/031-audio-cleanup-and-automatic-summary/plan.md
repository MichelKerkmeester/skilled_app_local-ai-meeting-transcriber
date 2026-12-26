---
title: "Implementation Plan: Delete meeting audio after a set time and choose automatic summaries"
description: "A pure plan decides what may be removed, a run applies it and one policy function gates every summary request."
trigger_phrases:
  - "audio cleanup and automatic summary plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Delete meeting audio after a set time and choose automatic summaries

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | A keep flag, a gap mark and removal records in the library and three config keys |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The clean up is split in a pure plan over the library and the folder and a run that applies it. The dialog and the run use the same plan. The summary rule is one function that all four request places ask.

### Sizes from the drawing

The drawing is a 1120 point frame. Each size maps to a step or a named length.

| Drawn | Used in the app |
|---|---|
| Rows in the cards | As phase 023, child indent `spacing24` |
| Menu | The card menu width of phase 023 |
| Dialog | The present confirmation dialog with a destructive button |
| Reason line | The place and type step of the present missing audio line |

### Reused parts

- `shouldDeleteSavedMeetingRecording` and `deleteSavedMeetingRecording` of the controller
- `MeetingRecordingRecoveryReference` as the sign of unfinished audio
- `RecordingWaveformCacheFiles`
- The present missing audio line and dialog styles
- `resummarize` for "Write summary"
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
- [ ] `swift test --package-path app/native --filter MeetingAudioCleanup` prints `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Plan, confirm, apply

### Key Components
- **Plan**: pure function from meetings, files, clock and config to files to remove
- **Run**: rechecks, removes and records
- **Preview**: the plan shown in numbers
- **Summary policy**: one yes or no per request

### Data Flow
Config, library and folder give the plan. The dialog shows it. The run applies it at launch and daily. Pages read the removal records. A summary request first asks the policy with the switch and the present notes.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Player and waveform | Read the file | Show the reason line | Cleanup tests |
| Re-transcribe, full pass, repair, split, compare | Need the file | Disabled with the reason | Their suites |
| Speaker review and voice samples | Read the file | Skip and say why | Speaker suites |
| Resume and session text mapping | Map paths to text | Paths stay stored | Resume suites |
| Deleting a meeting and clearing history | Remove files | Also remove records | Store suite |
| Command line tool | Shows the stored path | Also says removed | Command line tests |
| Summary request places | Always request | Ask the policy | Policy tests |

Required inventories:
- Every reader of `savedRecordingPath` and of the session recordings.
- Every call of `MeetingSummaryClient.summarize`.
- Every place that transcribes a meeting and can fail for one part.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Store the gap mark at stop and after a later pass.
2. Write the plan with one test per guard.
3. Add the keep flag and the removal records.
4. Write the run and the preview.
5. Add the rows, the dialog, the keep control and the reason line.
6. Write the summary policy and use it in the four places.
7. Pictures, documents and checks.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Every guard, age rule, clock rule, preview | `meeting-audio-cleanup-tests.swift` with its own store, folder and clock |
| Unit | Every summary case | `meeting-summary-policy-tests.swift` |
| Regression | Resume, re-transcription, split, samples, storage usage | `meeting-resume-policy-tests.swift`, `speaker-retranscription-tests.swift`, `meeting-split-service-tests.swift`, `speaker-sample-player-tests.swift`, `local-storage-usage-tests.swift` |
| Manual | A copy of a library on a development build | The operator |
| Visual | Dialog, reason line, rows | `settings-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `023-settings-grouped-cards` | Internal | Planned | No card for the rows |
| `017-dictations-feed` | Internal | Planned | None, the two are separate |

### Order against the other phases

After 001 and 023. Phase 025 reads recordings too, so the second of the two to land adds the comparison to the busy guard.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a file is removed that a guard should have kept.
- **Procedure**: Switch the clean up off in the config and revert the commits. Removed audio cannot be restored, which is why the guard tests come first.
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
