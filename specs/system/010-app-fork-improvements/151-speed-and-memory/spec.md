---
title: "Feature Specification: Measure and repair the speed and memory of the app"
description: "Release time marks and a hidden real-use script measure the ten most used actions in milliseconds, and the ten memory findings are checked in the code and repaired with tests that fail first."
trigger_phrases:
  - "speed and memory"
  - "measure app speed and repair memory"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Measure and repair the speed and memory of the app

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator decision of 2026-12-28 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent** | `specs/system/010-app-fork-improvements` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator said: "the app in general is sluggish, slowish", that the app feels slow in general, and that memory leaks must be looked for. The approved plan adds: "Astra medium only advises, one at a time and without sub-agents. No handover for this work." and "use deepseek flash high agents for implementation, 4 parallel max".

### Problem Statement
Our speed tests count instructions of the whole test process in a debug build and cannot say milliseconds or frames in the real app. Astra's read-only review found four paths with unlimited growth, a model-release gap, two substantial audio memory peaks and smaller resource problems; the strongest opportunity for speed is to stop the interface doing so much work per interaction.

### Purpose
The release app is measured in milliseconds and frames on an invented library without touching the installed app, and every real memory finding is repaired with a test that fails first, leaving the look unchanged.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -c "addObserver" app/native/sources/native-app/agent-terminal-view.swift
2
$ grep -n "recordedSessions\|sessionClipIDs" app/native/sources/native-app/meeting-screen-recording-controller.swift | head -3
20:    private var recordedSessions: Set<UUID> = []
21:    private var sessionClipIDs: [UUID: Set<String>] = [:]
226:                recordedSessions.insert(sessionID)
$ grep -n "Timer.publish(every" app/native/sources/native-app/meeting-recording-player-view.swift
407:    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()
```
The two Terminal observers keep no token, the finished recording collections keep growing, and the player ticks ten times a second even when paused.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Time marks with `OSSignposter` in one small file: from the input to the first frame that shows the result and to ready, for ten actions: go to Meetings, back to the list, open a folder, open a meeting, open the longest meeting, open Chat, open a long chat, a letter in the list search, one step of dragging a panel edge, one step of resizing the window. In a release build a mark costs nothing measurable when nobody records it and holds no title, name or text.
- `app/scripts/speed/run.sh` with a README: builds or takes a release build with its own bundle id and name, starts it hidden with an invented library in its own home (at least 300 meetings, 40 folders, one very long meeting, reusing the library maker of `performance-budget-tests.swift`), walks the ten actions 30 times, writes median, p95 and worst in milliseconds and frames as a table and JSON, and compares two runs. It never touches the installed app, the real library, its settings, the front window, the pointer or the active Space; no window on a visible screen and nothing comes to the front. An action that cannot be driven hidden and true is named, not faked.
- The same script reads memory with `footprint` and `leaks` at start, after the walk, after 50 meetings opened and closed, and after ten idle minutes (that one only when asked).
- The state of the Mac belongs to the result: load, power and number of builds. A run with a load above 8 is marked `busy`; nothing of others is changed or stopped to get quiet.
- The three actions with the largest gap to the goal and the functions on top of them from a time profile are named in the report. No page is repaired in the marks order.
- Memory findings from Astra's review, in this order: 5 local Gemma chat never starts the idle countdown and a skipped release is never planned again; 6 whole recording read at once in the fallback; 1 undo in notes without a limit; 2 observers of closed Terminal tabs; 9 video clean-up every 30 seconds at rest; 3 finished screen-recording sessions; 4 diarization failure log; 7 whole-file diagnostics; 8 failed SQLite opens; 10 paused playback timer.
- Whole-app scan for the same classes: every `addObserver` and `addLocalMonitorForEvents` without removal, every `Timer`, `Timer.publish` and `while` loop with sleep, every `sqlite3_open` without a close on failure, every dictionary or array in a long-living object that only grows. Each listed with file, line and verdict; real ones repaired.
- One lasting suite that opens and closes a page, a meeting, a Terminal tab, a panel and a sheet many times and expects counters and weak references back at the start, under one minute.
- Memory measured before and after with Apple's `leaks` and `footprint` on the test app, never on the real library.

### Out of Scope
- Any change of look. The app stays as it looks after the layout repairs.
- Repairing a page for speed here, or introducing Rust, Electron, Tauri or a full switch of language; the plan says Rust cannot reduce SwiftUI drawing passes.
- Restoring the stale caches packet 133 took out (row hover, header cache).
- Deleting any recording, clip or log of a person earlier than today; only the diagnostic log gets a limit of 1 MB with one older file.
- Installing or pushing without a new yes; the push needs a new yes after version 2.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/` (one small signpost file) | Create | `OSSignposter` intervals for the ten actions |
| `app/scripts/speed/run.sh`, `app/scripts/speed/README.md` | Create | Hidden release build and invented-library walk, table and JSON, memory readings |
| `app/native/sources/native-app/notes-block-editor.swift`, `notes-block-page.swift` | Modify | Bounded undo history (`M1`) |
| `app/native/sources/native-app/agent-terminal-view.swift`, `terminal-page-view.swift` | Modify | Remove the two observers on close (`M2`) |
| `app/native/sources/native-app/meeting-screen-recording-controller.swift` | Modify | Clear finished recording bookkeeping (`M3`) |
| `app/native/sources/native-app/system-diarization-failure-log.swift` | Modify | Rotate the log at 1 MB with one older file (`M4`) |
| `app/native/sources/native-app/meeting-text-generation-client.swift`, `model-idle-keeper.swift`, `gemma-native-audio-transcriber.swift` | Modify | Common usage lease and rescheduled idle release (`M5`) |
| `app/native/sources/native-app/meeting-session.swift`, `transcription-runtime.swift`, `cohere-transcribe-backend.swift`, `parakeet-unified-backend.swift` | Modify | Bounded full-session fallback (`M6`) |
| `app/native/sources/native-app/meeting-session-diagnostics.swift` | Modify | Incremental diagnostics (`M7`) |
| `app/native/sources/native-app/meeting-split-service.swift`, `app/native/sources/transcriber-core/person-details-store.swift` | Modify | Close handles on failed SQLite opens (`M8`) |
| `app/native/sources/native-app/controller.swift`, `meeting-screen-recording-controller.swift`, `meeting-video-store.swift` | Modify | Scheduled video maintenance instead of 30-second idle scans (`M9`) |
| `app/native/sources/native-app/meeting-recording-player-view.swift`, `meeting-transcript-player-view.swift` | Modify | Subscribe to the playback timer only while playing (`M10`) |
| `app/native/tests/transcriber-tests/memory-regression-tests.swift`, `speed-signpost-tests.swift` | Create | Lasting bounds and mark facts |
| `specs/system/010-app-fork-improvements/151-speed-and-memory/reports/` | Create | `speed.json`, `speed.md`, `memory-findings.md`, `memory-scan.md` |
| `app/README.md`, `app/ARCHITECTURE.md`, `sk-code--skilled-transcriber/`, `app/feature-catalog/`, `app/manual-testing-playbook/` | Modify | Documents where a promise changes |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/scripts/speed/run.sh
app/native/sources/native-app/meeting-text-generation-client.swift
app/native/sources/native-app/notes-block-editor.swift
app/native/sources/native-app/agent-terminal-view.swift
app/native/tests/transcriber-tests/memory-regression-tests.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | One small signpost file measures the ten actions from input to first visible frame and to ready. A mark adds no measurable cost in a release build when nobody records it and holds no title, name or text. |
| REQ-002 | `app/scripts/speed/run.sh` and its README build or take a release build with their own bundle id and name, start it hidden with the invented library in its own home, walk the ten actions 30 times and write median, p95 and worst milliseconds and frames as a table and JSON, and compare two runs. |
| REQ-003 | The script never touches the installed app, the real library, its settings, the front window, the pointer or the active Space; no window appears on a visible screen and nothing comes to the front. An action that cannot be driven hidden and true is named, not faked. |
| REQ-004 | The script reads `footprint` and `leaks` at start, after the walk, after 50 meetings opened and closed, and after ten idle minutes when asked; the state of the Mac (load, power, builds) stands in the result and a load above 8 marks the run `busy`. |
| REQ-005 | The memory findings named M5, M6, M1, M2, M9, M3, M4, M7, M8 and M10 are each checked in the code; a real one gets a test that fails first and a repair, and a wrong one stays unchanged with its reason. |
| REQ-006 | Undo in notes keeps recent steps exactly as today, at least 100 groups, plus a limit in bytes; the report says what a person can no longer undo. |
| REQ-007 | Every dictation, meeting, summary or chat that runs never loses its model, also on cancel or error; the ready-dictation exception stays. The fallback transcription keeps its words and times at the borders of the windows, compared on an invented recording whole and in windows. |
| REQ-008 | No recording, clip or log of a person is deleted earlier than today; only the diagnostic log gets a limit of 1 MB with one older file. Video cleanup still runs at start, after a recording and after a deletion. |
| REQ-009 | The whole-app scan covers every observer, timer, `sqlite3_open` and growing collection of the named classes with file, line and verdict; real ones are repaired. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-010 | One lasting suite opens and closes a page, a meeting, a Terminal tab, a panel and a sheet many times and expects counters and weak references back at the start; it takes under one minute. |
| REQ-011 | Memory is measured before and after with Apple's `leaks` and `footprint` on the test app, never on the real library. |
| REQ-012 | No look changes. The feature catalog, playbook, README and architecture page follow where a promise changes; changelog lines for a person stand in the report under "Changelog" because `app/changelog/v0.1.2.0.md` does not exist yet. |
| REQ-013 | The reports stand under the packet: `reports/speed.json`, `reports/speed.md`, `reports/memory-findings.md` and `reports/memory-scan.md`. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py speed-marks` prints PASS, and `reports/speed.json` holds the ten actions, the Mac state and the memory readings.
- **SC-002**: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py memory` prints PASS with the ten findings and the scan in `reports/`.
- **SC-003**: `MemoryRegressionTests` and `SpeedSignpostTests` print `issues 0`, and the touched suites print `issues 0`.
- **SC-004**: Convention, catalog and playbook checkers print `violations=0`, and no look changed.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | A hidden release build on the shared machine | Measurements vary with build load | Record load, power and builds; mark a load above 8 as `busy`; do not stop others |
| Dependency | Packets 148, 150 and 149 share app files | A clash at the join | Small edits in the named files; join one at a time |
| Risk | A memory repair changes behaviour a person relies on | Medium | Limits in the order: recent undo works, models never lost, words and times equal at window borders, no early delete |
| Risk | A timer or model release looks fixed but leaks on cancel | Medium | Tests with a fake clock and engine cover cancel, error and busy cases |
| Risk | A measured gain is noise | Medium | Same script before and after, 30 runs, median p95 and worst; a step without gain is taken out again |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: Drag, scroll and resize stay within one frame; page or folder within 50 ms; a meeting or Chat within 100 ms as measured by the release script.
- **NFR-P02**: A signpost mark costs nothing measurable when nobody records it, and the memory regression suite takes under one minute.

### Security
- **NFR-S01**: The speed and memory script uses an invented library in its own home and never touches the installed app, the real library or its settings.
- **NFR-S02**: A time mark holds no title, name or text.

### Reliability
- **NFR-R01**: No recording, clip or log of a person is deleted earlier than today.
- **NFR-R02**: A running dictation, meeting, summary or chat never loses its model on cancel or error.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: an action that cannot be driven hidden is named in the report and left out of the table; the run still reports what it measured.
- Maximum input: the invented library holds at least 300 meetings, 40 folders and one very long meeting; a 4-hour recording keeps its fallback peak constant.
- Failure path: a busy machine (load above 8) marks the run `busy` and keeps the numbers with the state; a failed SQLite open returns a non-null handle and is closed exactly once; a busy shared engine reschedules the skipped idle release.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 23/25 | Signposts, a hidden release harness, ten memory repairs and a lasting suite |
| Risk | 16/25 | Memory lifecycle, audio peaks and undo behaviour touch core flows |
| Research | 8/20 | Astra's two reports already name the paths and line numbers |
| **Total** | **47/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** the exact byte budget of undo beyond at least 100 groups; the test and the report set it with the reason.
- **Not decided:** which of the ten memory findings turn out wrong on a fresh read of the code; a wrong finding stays unchanged with the reason in `reports/memory-findings.md`.
- **Not decided:** whether a page needs its own state or an AppKit layer after the repairs; the plan says a trial on Chat first is kept only at 15 percent gain or more, and where frames still fail one list or the Calendar layer gets a trial in AppKit.
- **Not decided:** which actions remain above the goal after version 2; the release script names the three largest gaps.
<!-- /ANCHOR:questions -->

---
