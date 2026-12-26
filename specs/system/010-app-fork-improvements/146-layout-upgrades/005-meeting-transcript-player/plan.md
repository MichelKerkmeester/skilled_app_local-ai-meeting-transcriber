---
title: "Implementation Plan: Transcript with rows, speaker choice and a player with lanes"
description: "Rows and a foot player built on the present transcript view and playback model."
trigger_phrases:
  - "meeting transcript player plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Transcript with rows, speaker choice and a player with lanes

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | Two settings, lanes shown and skip silence, in the app settings |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
Turns already give speaker and start. A span rule turns them into lane bars. The playback model gains a list of spans to pass over, fed by silence gaps or by the turns of other speakers.

### Reused parts

- `TranscriptTurns`, `TranscriptFind` and `TranscriptPlayback.offsets` for rows, find and line times.
- `MeetingPlaybackModel` for transport, seek and the speeds 1, 1.25, 1.5 and 2.
- `RecordingWaveformView` for the closed player.
- `MeetingSilenceScanner` for quiet runs.
- Voice measures for the talk time beside a lane, as the rail reads them.

### Sizes

The drawing is made for a 1120 point frame. Each size maps to a named step.

| Drawing | Step or role |
|---|---|
| Find field and speaker button 28 high | Regular control 28 |
| Row 32 high | Menu row 32, growing with wrapped words |
| Play column 28, time 40, face 20, name 56 | Regular control 28, named constants of the row and ringed face 24 |
| Lane rows 24 | Named constant of the lanes view |
| Foot padding 12 by 20 | `spacing12` and `spacing20` |
| Buttons 28 | Regular control 28 |
| Type 13, 12 and 11 | Type steps 13, 12 and 11 |
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] A made audio file with known quiet runs exists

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
Pure span rules feeding the present player

### Key Components
- **Lane spans**: per speaker, start of a turn to start of the next, clipped to the recording.
- **Skip spans**: silence gaps over the floor, or all turns not by the chosen speaker.
- **Foot player**: one view with waveform or lanes, observing the clock only for the playhead.

### Data Flow
Turns and offsets give spans. Spans feed lanes and the skip list. The playback tick passes over a skip span. A press on a lane or row seeks the shared model.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Transcript view | Find, filter, rows | New line and rows | Transcript suites |
| Player | Above tabs | At the foot on Transcript | Playback suite |
| Silence scanner | Split floor of 90 seconds | Second floor for playback, split unchanged | `meeting-split-service-tests.swift` |
| Actions panel | No Add to notes row | Add the row | Page tests |

Required inventories:
- Every caller of the player card and of the silence scanner.
- Every test that pins the find bar or the player place.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Setup: measure scroll and playback drawing.
2. Span rules and tests.
3. Rows and find line.
4. Foot player with waveform, lanes and toggles.
5. Skip silence and one speaker playback.
6. Narrow windows, keyboard, VoiceOver, pictures and documents.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Lane and skip spans | `meeting-speaker-lanes-tests.swift` |
| Regression | Find, rows, play from line | `transcript-find-tests.swift`, `transcript-play-from-line-tests.swift`, `meeting-playback-model-tests.swift`, `meeting-split-service-tests.swift` |
| Layout | 520 to 1920 points at three zoom steps | `window-resize-meeting-page-tests.swift` |
| Performance | Scroll while playing | `performance-budget-tests.swift`, `while-recording-performance-tests.swift` |
| Visual | Lanes open, closed, one speaker | `meeting-page-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Phases 001 and 004 | Internal | Planned | No shared title row |
| Saved recordings | Internal | Present | No player for meetings without one |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: scrolling or playback costs more than before, or a jump lands at the wrong place.
- **Procedure**: Revert the commits of this phase. Stored settings are then ignored.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Phases 001 and 004 | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---

