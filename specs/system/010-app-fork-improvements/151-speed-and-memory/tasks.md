---
title: "Tasks: Measure and repair the speed and memory of the app"
description: "The time marks, the hidden release script, the ten memory findings and the lasting suite."
trigger_phrases:
  - "speed and memory tasks"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
# Tasks: Measure and repair the speed and memory of the app

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:notation -->
## Task Notation

| Prefix | Meaning |
|--------|---------|
| `[ ]` | Pending |
| `[x]` | Completed |
| `[P]` | Parallelizable |
| `[B]` | Blocked |

**Task Format**: `T### [P?] Description (file path). Verify: <command> prints <expected output>`.
<!-- /ANCHOR:notation -->

---

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Read the two Astra reports and check each of the ten memory findings and the five speed paths in the fresh code (lane notes). Verify: each finding carries its file, line and a verdict of confirmed or refuted.
- [ ] T002 Add the `OSSignposter` intervals in one small file (`app/native/sources/native-app/`). Verify: `SpeedSignpostTests` prints `issues 0` and `git grep -n "OSSignposter" app/native/sources` names the file.
- [ ] T003 Build `app/scripts/speed/run.sh` and its README. Verify: the script takes or builds a release with its own bundle id and name, starts hidden in its own home with the invented library, walks the ten actions 30 times, writes the table and JSON, compares two runs, and reads `footprint` and `leaks` at the four points.
- [ ] T004 Run the script once on the joined version and file `reports/speed.json` and `reports/speed.md`, including the Mac state and the three largest gaps with their functions. Verify: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py speed-marks` prints PASS.
<!-- /ANCHOR:phase-1 -->

---

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T005 Finding M5: the local Gemma chat starts the idle countdown and a skipped release is planned again (`meeting-text-generation-client.swift`, `model-idle-keeper.swift`, `gemma-native-audio-transcriber.swift`). Verify: the fake-clock test passes with cancel and a busy engine, and a ready dictation model keeps its exception.
- [ ] T006 Finding M6: the fallback reads the recording in bounded windows (`meeting-session.swift`, `transcription-runtime.swift`, backends). Verify: the invented recording keeps its words and times whole and in windows, and peak audio stays about constant.
- [ ] T007 Finding M1: undo in notes is bounded by groups of at least 100 and bytes (`notes-block-editor.swift`, `notes-block-page.swift`). Verify: 1,000 edits of 100 KB notes keep bounded history and recent undo works.
- [ ] T008 Finding M2: both Terminal observers are removed when a tab closes (`agent-terminal-view.swift`, `terminal-page-view.swift`). Verify: 1,000 tabs leave the active observer count at its baseline.
- [ ] T009 Finding M9: video maintenance runs at start, after changes and at growing idle intervals (`meeting-screen-recording-controller.swift`, `meeting-video-store.swift`, `controller.swift`). Verify: a fake clock of eight idle hours runs at most eight passes.
- [ ] T010 Finding M3: finished screen-recording bookkeeping clears (`meeting-screen-recording-controller.swift`). Verify: 1,000 simulated sessions leave only unfinished ones in the collections.
- [ ] T011 Finding M4: the diarization failure log rotates at 1 MB with one older file (`system-diarization-failure-log.swift`). Verify: 20,000 failures stay under about 2 MB.
- [ ] T012 Finding M7: diagnostics compute statistics and RMS envelopes from windows (`meeting-session-diagnostics.swift`). Verify: envelopes match the old results and allocation stays constant with recording length.
- [ ] T013 Finding M8: failed SQLite opens close their handles exactly once (`meeting-split-service.swift`, `person-details-store.swift`). Verify: injected failed opens return non-null handles and every one is closed once.
- [ ] T014 Finding M10: playback timers subscribe only while playing (`meeting-recording-player-view.swift`, `meeting-transcript-player-view.swift`). Verify: 60 paused seconds count zero recurring ticks, visible and hidden.
- [ ] T015 Write `reports/memory-findings.md` with the verdict of each finding M1 to M10 and its test or refutation reason. Verify: `verify_item.py memory` prints PASS once the receipts stand.
- [ ] T016 Scan the whole app for the four classes and write `reports/memory-scan.md` (`app/native/sources/`). Verify: the report lists each item with file, line and verdict, and names `addObserver`, `Timer`, `sqlite3_open` and growing collections.
- [ ] T017 Add the lasting `MemoryRegressionTests` suite (`app/native/tests/transcriber-tests/memory-regression-tests.swift`). Verify: it opens and closes a page, a meeting, a Terminal tab, a panel and a sheet many times, returns counters and weak references to start, and takes under one minute.
<!-- /ANCHOR:phase-2 -->

---

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T018 Run the suites of the ordered filter and record the run (`app/native/tests/transcriber-tests/`). Verify: `Model|Idle|Memory|Undo|Notes|Terminal|Split|Recording|Playback|Diariz|PersonDetails|Runtime|Transcri` suites print `issues 0`; record with `receipt.py write memory <run folder>`.
- [ ] T019 Run the speed script again on the joined version and compare with the baseline (`reports/speed.json`). Verify: the table shows before and after with the state of the Mac; a step without gain is taken out again.
- [ ] T020 Update feature catalog, playbook, README, architecture page and code skill where a promise changes; write changelog lines for a person in the report under "Changelog" (`app/`, `sk-code--skilled-transcriber/`). Verify: convention, catalog and playbook checkers print `violations=0`.
- [ ] T021 Validate this packet (`spec.md`). Verify: `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/151-speed-and-memory --strict --quiet` prints `RESULT: PASSED`.
<!-- /ANCHOR:phase-3 -->

---

<!-- ANCHOR:completion -->
## Completion Criteria

- [ ] All tasks marked `[x]`
- [ ] No `[B]` blocked tasks remaining
- [ ] Manual verification passed
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:cross-refs -->
## Cross-References

- **Specification**: See `spec.md`
- **Plan**: See `plan.md`
<!-- /ANCHOR:cross-refs -->

---

## Verification Checklist

<!-- ANCHOR:protocol -->
## Verification Protocol

| Priority | Handling | Completion Impact |
|----------|----------|-------------------|
| **[P0]** | HARD BLOCKER | Cannot claim done until complete |
| **[P1]** | Required | Must complete OR get user approval |
| **[P2]** | Optional | Can defer with documented reason |
<!-- /ANCHOR:protocol -->

---

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [ ] CHK-001 [P0] Requirements documented in `spec.md`. Evidence: `spec.md` section 4
- [ ] CHK-002 [P0] Technical approach defined in `plan.md`. Evidence: `plan.md` section 3
- [ ] CHK-003 [P1] Each memory finding checked in the code before its test. Evidence: `reports/memory-findings.md`
<!-- /ANCHOR:pre-impl -->

---

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] `scripts/checks/convention_check.py app` prints `violations=0`. Evidence: its output
- [ ] CHK-011 [P0] The build and touched suites print `issues 0`. Evidence: `receipt.py check memory`
- [ ] CHK-012 [P1] Comments give the durable why and name no packet or task. Evidence: convention checker
<!-- /ANCHOR:code-quality -->

---

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] `MemoryRegressionTests` prints `issues 0` under one minute. Evidence: its run log
- [ ] CHK-021 [P0] Every repaired finding has a test that failed on the old code. Evidence: `reports/memory-findings.md`
- [ ] CHK-022 [P1] `SpeedSignpostTests` prints `issues 0`. Evidence: its run log
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:security -->
## Security
- [ ] CHK-030 [P0] The release script never touches the installed app, the real library or its settings. Evidence: own bundle id and home; hidden start; no visible window
- [ ] CHK-031 [P0] A signpost mark holds no title, name or text. Evidence: `SpeedSignpostTests`
<!-- /ANCHOR:security -->

---

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P0] Feature catalog and playbook name changed promises only. Evidence: checkers print `violations=0`
- [ ] CHK-041 [P1] `app/scripts/speed/README.md` says how to run and compare two runs. Evidence: the file and `verify_item.py speed-marks`
- [ ] CHK-042 [P1] The report names what a person can no longer undo and the three largest gaps. Evidence: the reports under `reports/`
<!-- /ANCHOR:docs -->

---

<!-- ANCHOR:file-org -->
## File Organization
- [ ] CHK-050 [P1] Speed logs and leak files stay outside the tracked tree. Evidence: `git status --short`
<!-- /ANCHOR:file-org -->

---

<!-- ANCHOR:summary -->
## Verification Summary

| Category | Total | Verified |
|---|---|---|
| P0 Items | 9 | 0/9 |
| P1 Items | 6 | 0/6 |
| P2 Items | 0 | 0/0 |

**Verification Date**: Pending
<!-- /ANCHOR:summary -->

---
