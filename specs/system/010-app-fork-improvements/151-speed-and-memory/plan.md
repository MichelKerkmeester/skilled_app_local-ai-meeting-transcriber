---
title: "Implementation Plan: Measure and repair the speed and memory of the app"
description: "Release time marks and a hidden real-use script first, then ten memory repairs in the order the lane sets, each with a test that fails before the code changes."
trigger_phrases:
  - "speed and memory plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Measure and repair the speed and memory of the app

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI and AppKit on macOS 14.2 or later, a small shell harness for the release script |
| **Framework** | `OSSignposter`, `footprint`, `leaks`, Instruments for the profile |
| **Storage** | One rotated diagnostic log at 1 MB with one older file; no other log or recording deleted |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests`, plus the release script and the two reports |

### Overview
Two orders run in this packet. The marks order builds the measurement only: one small signpost file, `app/scripts/speed/run.sh` with its README, a hidden release build on an invented library and the memory readings. The memory order takes the ten findings of Astra's read-only review in the set order, checks each in the code, writes the failing test, repairs it, then scans the whole app for the same classes. No look changes.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225`
- [ ] The two reports from Astra (`speed.md` and `memory.md`) are read and the code lines checked
- [ ] The earlier joins that touch the same files are known

### Definition of Done
- [ ] `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py speed-marks` prints PASS
- [ ] `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py memory` prints PASS
- [ ] `SpeedSignpostTests`, `MemoryRegressionTests` and the touched suites print `issues 0`
- [ ] Convention, catalog and playbook checkers print `violations=0`
- [ ] `validate.sh --recursive --strict` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Measure in Release first, then repair the lifecycle and bounds

### Key Components
- **`OSSignposter` marks**: one small file with intervals around navigation, refresh, tree and week preparation, editor installation and layout, recording input-to-first-frame and input-to-ready separately. A mark carries a name of an action and no content.
- **`app/scripts/speed/run.sh`**: builds or takes a release build with its own bundle id and name, starts it hidden in its own home with the invented library (at least 300 meetings, 40 folders, one very long meeting), drives the ten actions 30 times, writes median, p95 and worst milliseconds and frames to a table and JSON, compares two runs, and records `footprint` and `leaks` at the four points. It writes nothing to the real library or settings and shows no window.
- **Notes undo bound (`M1`)**: a group count of at least 100 and a byte budget; typing coalesces as today; a long edit cannot keep whole documents without limit.
- **Terminal observers (`M2`)**: both notification tokens are stored and removed when the tab session ends.
- **Finished recordings (`M3`)**: bookkeeping of `recordedSessions` and `sessionClipIDs` is cleared after the retention decision and clip finalisation.
- **Failure log (`M4`)**: rotate at 1 MB and keep one older file, as the meeting-hook logger does.
- **Shared writing model lease (`M5`)**: every use of the shared engine takes a usage lease, starts the idle countdown and reschedules a release skipped because the engine was busy; a ready dictation model keeps its exception.
- **Bounded fallback (`M6`)**: the full-session fallback reads through the bounded recorded-audio reader, keeping timestamps and boundary overlap so words and times at window borders match.
- **Incremental diagnostics (`M7`)**: statistics and 20 ms RMS envelopes are computed from file windows instead of reading both WAVs whole.
- **Failed SQLite opens (`M8`)**: cleanup is installed before opening so a returned handle on failure is closed exactly once.
- **Video maintenance (`M9`)**: launch recovery stays; the 30-second idle scan becomes scheduled work after changes or progressively longer idle intervals.
- **Paused playback (`M10`)**: the player subscribes to its timer only while playing and updates on seek.
- **Lasting suite**: `MemoryRegressionTests` opens and closes a page, a meeting, a Terminal tab, a panel and a sheet many times and expects counters and weak references back at the start, under one minute.

### Data Flow
The marks order writes only code, scripts and reports. The memory order reads each finding against the fresh code, writes a test that fails, repairs, sees it pass, and records interaction between fixes. The main session joins, tests and installs. No new dense measurement happens in a debug test process.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| `notes-block-editor.swift`, `notes-block-page.swift` | Undo keeps whole documents without limit | limit groups and bytes; keep recent steps | new undo bound test, `Notes` suites |
| `agent-terminal-view.swift`, `terminal-page-view.swift` | Two observers per tab, tokens dropped | store tokens, remove on close | `MemoryRegressionTests` and Terminal suites |
| `meeting-text-generation-client.swift`, `model-idle-keeper.swift`, `gemma-native-audio-transcriber.swift` | Chat bypasses idle countdown; busy release not rescheduled | common usage lease and reschedule | fake clock and engine test |
| `meeting-session.swift`, `transcription-runtime.swift`, `cohere-transcribe-backend.swift`, `parakeet-unified-backend.swift` | Fallback reads the whole file | bounded reader with timestamps and overlap | invented recording before/after whole and in windows |
| `meeting-session-diagnostics.swift` | Reads both WAVs whole | incremental statistics and envelopes | compare with old results and constant allocation |
| `meeting-split-service.swift`, `person-details-store.swift` | Failed `sqlite3_open` leaks handle | cleanup before open | injected failed opens count closes |
| `meeting-screen-recording-controller.swift`, `meeting-video-store.swift`, `controller.swift` | 30-second idle maintenance and growing sessions | scheduled maintenance and cleared bookkeeping | fake clock 8 hours at most 8 passes; 1,000 simulations |
| `meeting-recording-player-view.swift`, `meeting-transcript-player-view.swift` | Tick subscriptions while paused | subscribe only while playing | zero ticks over 60 paused seconds |
| `system-diarization-failure-log.swift` | Log grows without limit | rotate 1 MB + one older | 20,000 failures stay under about 2 MB |
| `app/scripts/speed/` | None | add hidden release harness | report table and JSON; no visible window |

Required inventories:
- Every `addObserver` and `addLocalMonitorForEvents` without removal: `git grep -n "addObserver\|addLocalMonitorForEvents" -- app/native/sources`.
- Every `Timer`, `Timer.publish` and `while` loop with sleep: `git grep -n "Timer\|Timer.publish\|sleep" -- app/native/sources`.
- Every `sqlite3_open` and close: `git grep -n "sqlite3_open\|sqlite3_close" -- app/native/sources`.
- Every dictionary or array in a long-living object that only grows: read the owners named in `memory.md`.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. The marks order and the memory order run as two tracks; the speed baseline runs before any page repair and the memory repairs run in the order M5, M6, M1, M2, M9, M3, M4, M7, M8, M10.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Signpost facts, undo bound, observer cleanup, model idle and lease, fallback words, diagnostics, SQLite close, recording bookkeeping, playback ticks, log rotation | `SpeedSignpostTests`, `MemoryRegressionTests`, present suites |
| Harness | Hidden release walk on the invented library, table and JSON, compare two runs, memory readings | `app/scripts/speed/run.sh` |
| Leak and footprint | Before and after on the test app only | `footprint`, `leaks` |
| Documents | Feature catalog, playbook, README, architecture page and code skill where a promise changes | convention, catalog and playbook checkers |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Earlier joins that touch the same files | Internal | Known before the lane | Small edits; join one at a time |
| Shared heavy build slot | External | One line at low priority | Build and release build wait |
| A hidden release build on the operator's machine | Internal | Allowed by the order | Needs no front window and no visible screen |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a repaired finding loses a model, a recent undo step, a word or time at a window border, deletes data earlier than today, or breaks a page; a speed step without measured gain.
- **Procedure**: revert the commit of that finding or step. No saved data changes; the log rotation keeps older files.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► speed-marks ──┬──► baseline on the joined version
                         │
            memory M5 ──► M6 ──► M1 ──► M2 ──► M9 ──► M3 ──► M4 ──► M7 ──► M8 ──► M10
                         │
                         └──► whole-app scan and lasting suite ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Earlier joins and the two Astra readings | Both tracks |
| Speed marks | Setup | The baseline table, JSON and memory readings |
| Memory order | Setup; each finding after the one before | The next finding and the lasting suite |
| Verification | Both tracks | Close and version-2 gate |
<!-- /ANCHOR:phase-deps -->

---
