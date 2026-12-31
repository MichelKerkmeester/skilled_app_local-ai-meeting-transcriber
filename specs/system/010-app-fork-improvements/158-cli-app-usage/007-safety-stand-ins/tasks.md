---
title: "Tasks: Phase 7: safety-stand-ins"
description: "Task Format: T### [P?] Description (file path). Verify: <command> prints <expected output>"
trigger_phrases:
  - "safety stand ins tasks"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Safety and stand-ins
<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence. A task line that starts with `Owner:` is done in person by the owner; every other line is a worker task.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Owner: read the refusal matrix and answer the real-library question (parent open question 2). Verify: the answer is recorded in the parent spec — answered 2026-12-30, `../spec.md` section 4 (made-up meetings only)
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Write the stand-ins, network gate, token check and compile-out (app/native/sources/native-app/bot-mode.swift, bot-safety.swift, controller-external-services.swift). Verify: BotSafetyTests stand-ins — 27 tests passed in runs/joined/joined-drive-10
- [x] T003 Wire the exit-13 paths and the real-library word handling (app/native/sources/transcriber-cli/bot-command.swift). Verify: refusal tests — BotSafetyTests appValidation, removerRefusesImpostors, stopRefusesArbitraryPointer; session-run12 stop rc=0 with the guarded remover
- [x] T004 Add the Release build check for bot symbols (L/live/drive/bot-release-search3.sh, run against the existing release stage; no release build made, per the order). Verify: 19 marker searches 0 matches in both binaries, controls behave (speed walk present, SampleLibrary/interfaceFact absent), rigorous source gate clean over 19 changed files — L/live/drive/release-search3/search.log
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Write BotSafetyTests, one test per safety.md row (app/native/tests/transcriber-tests/bot-safety-tests.swift). Verify: all 27 pass in runs/joined/joined-drive-10; the fail-first evidence for the order-3 repairs is L/live/drive/fail-first-before.txt (9/9 FAIL on the old code) against fail-first-after.txt (9/9 PASS); the call-site inventory test fails when a new external call site appears (230 catalogued)
- [x] T006 Run BotSafetyTests through the shared pool with another app frontmost. Verify: hiddenness holds — runs/joined/joined-drive-10 all rc=0; session-run12 external checks with Figma frontmost: windowsOnScreen=0 during and after the clicks, pointer byte-identical, frontmost unchanged
- [x] T007 Validate this folder. Verify: validate.sh --strict prints RESULT: PASSED — RESULT: PASSED, Errors: 0 (packet root and all eight phase folders, run from the Skilled checkout root after repair-derived --apply re-derived the graph metadata)
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Every P0 requirement is Met or the gap is recorded and accepted by the owner.
<!-- /ANCHOR:completion -->

<!-- ANCHOR:cross-refs -->
## Cross-References

[Requirements](spec.md) · [Plan](plan.md) · [Acceptance](acceptance-criteria.md)

## Verification Checklist
<!-- /ANCHOR:cross-refs -->

<!-- ANCHOR:protocol -->
## Verification Protocol

Use the [shared gates](../spec.md#shared-gates). Name every test that did not run.
<!-- /ANCHOR:protocol -->

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Record that the entry condition holds (this folder `spec.md`). Verify: the waits-for line of `spec.md` names only phases marked Planned or Complete in `../spec.md` — met: the operator brought 007 forward before 003-006 (parent transition rule 5, `../spec.md`), recorded in this folder's spec.md Phase Context and the parent phase map
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Only the named files changed, or the extra one is reported (the phase files list). Verify: `git status --porcelain` names no file outside the files list of `spec.md` — the phase list named four files; the delivery touched more (backstops, factory, call-site guards, vault, calendar monitor, controller, tests), each reported in `implementation-summary.md` Files Changed
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] Every requirement has its proof in `acceptance-criteria.md`. Verify: each row of `acceptance-criteria.md` section 2 names a check that was run and where its output is recorded — all eight rows carry their check and output location (runs/joined/joined-drive-10, session-run12, release-search3)
- [x] CHK-021 [P0] Name the tests that did not run (the implementation summary). Verify: the summary lists each skipped check with its reason — `implementation-summary.md` Known Limitations item 4
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No key, password, certificate name or private file content in any tracked file (the phase diff). Verify: the diff is read once end to end and holds no secret, no email address and no key material — all fixtures invented (Ada Example, Bram Sample, Cleo Invented, invented.invalid), no real names, keys or paths
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Every visible sentence this phase proves wrong is corrected in the same change. Verify: the corrected sentence and its evidence row appear together, or the summary names the phase that owns the correction — this folder's spec.md Measured Behavior and Status corrected from planning to measured, with the evidence rows beside them
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Keep evidence names in the implementation summary (`implementation-summary.md`). Verify: every proof the summary claims names the file or command output that holds it — every row names its log or transcript file
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

Run on 2026-12-30, lane drive, final build `runs/drive/bot19` (COMMIT `28caf6c72…`):

```text
build    python3 pool.py run drive/bot19 -- bash L/lane.sh body drive bot19 - -
         Build complete! (37,63 sec) / RUN-ENDED 0, 0 errors
suites   python3 pool.py run drive/joined-drive-10 -- python3 batch.py ~/Library/Caches/transcriber/layout-drive \
           runs/joined/joined-drive-10 'BotMode|BotCLI|BotSafety|UIInspection|MeetingSharing|TranscriberCLITests|Controller|CalendarAccount|CalendarMonitor|Credential' -
         26 suites, 507 tests, tests-0..3 all rc=0 issues=0, RESULT PASSED
session  transcriber-cli bot start --app ./TranscriberApp from the build folder, then three clicks
         Start meeting -> safety_refused exit 13 (no recorder or microphone started)
         Join (calendar event) -> ok: would open https://invented.invalid/meeting; no browser or workspace call was made
         Terminal -> ok: would start the terminal or shell for Terminal; no process was started
         external checks: windowsOnScreen=0, no child process, no listening socket, pointer
         byte-identical, frontmost unchanged; stop rc=0 home removed, process gone, status rc=9
         transcript: L/live/drive/session-run12/session.log
release  bash L/live/drive/bot-release-search3.sh L/live/drive/release-search3
         19 marker searches 0 matches in both binaries; controls 2/0/0; rigorous source gate clean
validate bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh <this folder> --strict
         RESULT: PASSED (run from the Skilled checkout root)
```

Tests that did not run: every suite outside the named filter (named suites only, per the order),
all performance/speed suites (never pulled), the full-package gate. Earlier evidence on the same
code path: runs/joined/joined-drive-8 and joined-drive-9 (26 suites / 507 tests PASSED each);
build bot17 passed on its fourth try after three repair commits (factory MainActor isolation,
init default parameters, one test closure invocation), each repaired inside the held turn.
<!-- /ANCHOR:summary -->
