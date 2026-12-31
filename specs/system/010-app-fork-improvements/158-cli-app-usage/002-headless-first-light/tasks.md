---
title: "Tasks: Phase 2: headless-first-light"
description: "Task Format: T### [P?] Description (file path). Verify: <command> prints <expected output>"
trigger_phrases:
  - "headless first light tasks"
importance_tier: "normal"
contextType: "general"
---

<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Headless first light
<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence. A task line that starts with `Owner:` is done in person by the owner; every other line is a worker task.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Owner: pick the way (parent open question 1) and build the Debug dev build the CLI will launch (parent spec.md). Verify: the way decision is recorded and the build prints its ok line — the way was picked in person on 2026-12-30 (recorded in `../spec.md` section 4, commit `6a22b99d9`); the Debug build the CLI launches is the lane build, final `runs/drive/bot16` printing `build 1 exit 0` / `RESULT PASSED`
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Write the bot mode entry check beside SpeedWalk (app/native/sources/native-app/app-entry.swift). Verify: BotModeTests entry-order test — suite test `entriesAreDebugOnly` in BotCLITests proves the bot check sits inside `#if DEBUG` before `SpeedWalk.isRequested`
- [x] T003 Write the guards, fixture, off-screen hosting and session server (app/native/sources/native-app/bot-mode.swift). Verify: BotModeTests guards, fixture, hiddenness, channel — all pass in `runs/joined/joined-drive-6`
- [x] T004 Write the request, reply, tree and diff types (app/native/sources/transcriber-core/bot-session.swift). Verify: encoding tests — `requestRoundTrip`, `serverTokenAndReply`, `diffLines` pass
- [x] T005 Write start, status, stop, tree, find, click, snapshot, navigate (app/native/sources/transcriber-cli/bot-command.swift). Verify: BotCLITests parsing, envelopes, exit codes — all pass
- [ ] T006 Link the off-screen guard for bot mode only (app/native/Package.swift). Verify: the running app target does not link it — **not done as written, gap recorded**: SwiftPM links target dependencies unconditionally, so the guard's load-time constructor would swizzle window ordering in every build including Release. The never-ordered-in SpeedWalk window pattern covers tree, click and snapshot headless (measured, session-run9); the transparent order-in for gesture-driven input belongs to phase 003. Recorded in `implementation-summary.md` and the corrected scope bullet of `spec.md`
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T007 Run BotModeTests and BotCLITests through the shared pool (app/native/tests/transcriber-tests/). Verify: both suites pass and each fails without its code — `runs/joined/joined-drive-6`: 10 named suites, 210 tests, `rc=0 issues=0` in all four groups, `RESULT PASSED`
- [x] T008 Validate this folder (specs/system/010-app-fork-improvements/158-cli-app-usage/002-headless-first-light). Verify: validate.sh --strict prints RESULT: PASSED — see the Verification Summary below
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

- [x] CHK-001 [P0] Record that the entry condition holds (this folder `spec.md`). Verify: the waits-for line of `spec.md` names only phases marked Planned or Complete in `../spec.md`. — the waits-for line names the operator's way decision, settled 2026-12-30 and recorded in `../spec.md` section 4 and `001-research-and-way` (Research done)
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Only the named files changed, or the extra one is reported (the phase files list). Verify: `git status --porcelain` names no file outside the files list of `spec.md`. — extras reported in `implementation-summary.md` Files Changed: `cli.swift`, `meeting-sharing.swift`, `ui-inspection.swift`, `ui-inspection-server.swift`; `Package.swift` not changed (T006)
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] Every requirement has its proof in `acceptance-criteria.md`. Verify: each row of `acceptance-criteria.md` section 2 names a check that was run and where its output is recorded. — all eleven rows name their check and evidence location
- [x] CHK-021 [P0] Name the tests that did not run (the implementation summary). Verify: the summary lists each skipped check with its reason. — `implementation-summary.md` Limitations 7
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] No key, password, certificate name or private file content in any tracked file (the phase diff). Verify: the diff is read once end to end and holds no secret, no email address and no key material. — scanned the full phase diff (2838 lines, `1b43c9c35..HEAD` plus working tree): no email pattern, no key or secret pattern, no person name; the invented names in the tests (Ada Example, Bram Sample, Cleo Invented) are the app's own fixture names already tracked at the merge base
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Every visible sentence this phase proves wrong is corrected in the same change. Verify: the corrected sentence and its evidence row appear together, or the summary names the phase that owns the correction. — the scope bullet claiming the off-screen guard is linked for bot mode only is corrected in `spec.md` with its evidence (T006 deviation); the pointer sentence of the handoff criteria stands as measured (proof test measures the pointer across the input calls; runtime reports)
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Keep evidence names in the implementation summary (`implementation-summary.md`). Verify: every proof the summary claims names the file or command output that holds it. — every row of the summary names its log, run directory or suite test
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

Run on 2026-12-30, lane drive, final build `runs/drive/bot16` (COMMIT `675e4f3b8ff0fa54d0a4320b712279041438e77e`):

```text
build    bash L/lane.sh start drive bot16 - -  + wait
         build 1 exit 0 / COMMIT 675e4f3b8… / RESULT PASSED
suites   python3 pool.py run drive/5-tests -- python3 batch.py ~/Library/Caches/transcriber/layout-drive \
           runs/joined/joined-drive-6 'BotMode|BotCLI|MeetingSharing|IdentityMigration|TranscriberCLITests|UIInspection|PendingDelete' -
         10 suites, 210 tests, tests-0..3 all rc=0 issues=0, RESULT PASSED
session  bash L/live/drive/bot-session-run.sh L/live/drive/session-run9
         every leg rc as wanted (start 0, tree 0, find 0, click-row 0, click-id 0,
         navigate 0, settings 0, snapshot 0, outside 13, second 4, stop 0, after-stop 9,
         refusals 13/13/13, idle gone+removed, stop --keep kept+gone+9)
         external no-window check windowsOnScreen=0 during and after the clicks
release  bash L/live/drive/bot-release-search.sh L/live/drive/release-search2
         16 marker searches 0 matches; controls 2/0/0; rigorous source gate clean
validate bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh <this folder> --strict
         RESULT: PASSED (run from the Skilled checkout root, after repair-derived --apply)
```

Tests that did not run: every suite outside the named filter (named suites only, per the order),
all performance/speed suites (never pulled), the full-package gate; the settings leg of navigate
and `stop --keep` are proven in the real session only. Gaps recorded for the owner: T006 (guard
link, not done as written), row ids (phase 005), pointer attribution across long spans
(reported, not refused; construction + host measurement).
<!-- /ANCHOR:summary -->
