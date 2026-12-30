---
title: "Tasks: Updates in the app"
description: "Automatic checks behind the person's switch, never install during a recording, plain status words, library backup on update, and help to leave a translocated copy"
trigger_phrases:
  - "download and updates updates in the app tasks"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Updates in the app

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence. A task line that starts with `Owner:` is done in person by the owner; every other line is a worker task.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Record the Sparkle 2.9.5 switch keys and status states from the pinned headers (`005-updates-in-the-app/spec.md`). Verify: the keys and states are named with their header files before any wiring
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T002 Wire the person's switch and every plain status sentence (`app/native/sources/native-app/about-view.swift`). Verify: toggling read-backs match the pinned keys and each state renders its sentence on preprod
- [ ] T003 Add the recording and processing guard with install-on-quit (`app/native/sources/native-app/sparkle-update-presentation.swift`). Verify: a downloaded update waits as Ready during a live recording and installs only on quit
- [ ] T004 Extend stranded-copy detection to translocated and read-only paths (`app/native/sources/native-app/post-install-checker.swift`). Verify: DMG-mount, translocated and Downloads launches each offer the Applications copy once and never force-move
- [ ] T005 Prove backup-before-migrate on a copied library (`005-updates-in-the-app/spec.md`). Verify: the dated backup exists before migration, the applied version is logged, and the older-build verdict is recorded from the test
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Owner: prove the live-meeting cases on preprod (`005-updates-in-the-app/spec.md`). Verify: recording and manual mid-meeting check leave the meeting untouched and the Ready sentence names the meeting
- [ ] T007 Run the touched suites and design-system checks (`app/design-system/`). Verify: named suites pass and every design-system check prints `issues 0`
- [ ] T008 Write the implementation summary and validate this folder (`005-updates-in-the-app/implementation-summary.md`). Verify: `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/157-download-and-updates/005-updates-in-the-app --strict --quiet` prints `RESULT: PASSED`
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

- [ ] CHK-001 [P0] Record that the entry condition holds (this folder `spec.md`). Verify: the waits-for line of `spec.md` names only phases marked Planned or Complete in `../spec.md`.
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [ ] CHK-010 [P0] Only the named files changed, or the extra one is reported (the phase files list). Verify: `git status --porcelain` names no file outside the files list of `spec.md`.
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [ ] CHK-020 [P0] Every requirement has its proof in `acceptance-criteria.md`. Verify: each row of `acceptance-criteria.md` section 2 names a check that was run and where its output is recorded.
- [ ] CHK-021 [P0] Name the tests that did not run (the implementation summary). Verify: the summary lists each skipped check with its reason.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [ ] CHK-030 [P0] No key, password, certificate name or private file content in any tracked file (the phase diff). Verify: the diff is read once end to end and holds no secret, no email address and no key material.
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [ ] CHK-040 [P1] Every visible sentence this phase proves wrong is corrected in the same change. Verify: the corrected sentence and its evidence row appear together, or the summary names the phase that owns the correction.
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [ ] CHK-050 [P1] Keep evidence names in the implementation summary (`implementation-summary.md`). Verify: every proof the summary claims names the file or command output that holds it.
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

Planned: nothing has run. Fill this section when the phase runs, with the commands and their outputs.
<!-- /ANCHOR:summary -->
