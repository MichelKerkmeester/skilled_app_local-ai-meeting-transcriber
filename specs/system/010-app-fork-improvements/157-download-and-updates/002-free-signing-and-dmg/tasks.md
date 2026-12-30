---
title: "Tasks: Free signing and the DMG"
description: "Build and DMG the app with the free self-signed identity, no hardened runtime, and rehearse the first open and the Sparkle update"
trigger_phrases:
  - "download and updates free signing and dmg tasks"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Free signing and the DMG

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence. A task line that starts with `Owner:` is done in person by the owner; every other line is a worker task.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Owner: create the self-signed code-signing certificate in person, neutral role name, ten-year validity (`002-free-signing-and-dmg/rehearsal.md`). Verify: the record names the validity years and the backup location only, with no key material and no personal subject detail
- [x] T002 Add the free signing mode to the build script (`app/scripts/build_native_app.sh`). Verify: a free build signs every nested binary, framework, library and the CLI with the chosen identity, carries no runtime flag and no timestamp, and passes `codesign --verify --deep --strict` (proved with the throwaway identity in `rehearsal.md` §2)
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [ ] T003 Add the free mode to the DMG script (`app/scripts/create_dmg.sh`). Verify: the DMG is signed with the same identity, carries no runtime flag, and shows the background, both icons and the Applications link in a screenshot (free mode and plain image proved in `rehearsal.md` §5; Finder layout and screenshot deferred to phase 003)
- [x] T004 Run the two-build designated-requirement readback (`002-free-signing-and-dmg/rehearsal.md`). Verify: `codesign -dvvv` requirements from both builds are quoted and compared identical or the fallback is recorded (identical, `rehearsal.md` §3)
- [ ] T005 Run the preprod A-to-A Sparkle update rehearsal (`002-free-signing-and-dmg/rehearsal.md`). Verify: the update is accepted or its refusal quoted, and each permission plus one vault credential is recorded survived or re-asked
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [ ] T006 Record the first-open rescue step by step (`002-free-signing-and-dmg/rehearsal.md`). Verify: every dialog word is quoted with the macOS version named, and the Open Anyway location is stated from observation
- [ ] T007 Record translocation from DMG mount and from Downloads (`002-free-signing-and-dmg/rehearsal.md`). Verify: bundle paths seen and Sparkle refusal words are quoted, and the checker gap names its file and line
- [x] T008 Write the implementation summary and validate this folder (`002-free-signing-and-dmg/implementation-summary.md`). Verify: `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/157-download-and-updates/002-free-signing-and-dmg --strict --quiet` prints `RESULT: PASSED`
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
