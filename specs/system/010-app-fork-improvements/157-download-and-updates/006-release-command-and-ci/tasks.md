---
title: "Tasks: One release command and CI"
description: "One command publishes the free DMG and feed from a clean tree, with hosted re-verification; company mode joins in phase 010; CI stays secret-free"
trigger_phrases:
  - "download and updates release command and ci tasks"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: One release command and CI

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence. A task line that starts with `Owner:` is done in person by the owner; every other line is a worker task.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [ ] T001 Owner: confirm the release test-gate entry (`006-release-command-and-ci/spec.md`). Verify: the entry is named and matches what CI runs
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Add explicit free mode and the company-mode seam to the release command (`app/scripts/release.sh`). Verify: a free rehearsal resolves the phase 002 identity before building and never touches a notary profile (local stand-in proof: `L/live/free/release-test.out`)
- [x] T003 Mode-gate the verifier (`app/scripts/verify_update_flow.sh`). Verify: free mode passes a runtime-less free build on EdDSA, deep validity, feed shape and hash, while `--require-notarized` still demands runtime and staples (local fixtures: `L/live/free/release-test.out`; real hosted proof stays T007)
- [ ] T004 Write secret-free CI (`006-release-command-and-ci/spec.md`). Verify: the workflow builds unsigned, runs secret-free suites and a fixture appcast check, and names no secret
- [x] T005 Rewrite the release checklist (`app/scripts/RELEASE_CHECKLIST.md`). Verify: every section matches the command, with company sections marked Stage B and owned by phase 010 (matched against the 13 command gates on 2026-12-30)
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T006 Rehearse a deliberate failure and a resume (`006-release-command-and-ci/spec.md`). Verify: the failure leaves the release a draft with its refusal quoted, and the resume completes without a duplicate (local bare-remote rehearsal: `L/live/free/release-test.out`; hosted rehearsal stays T007)
- [ ] T007 Run one free-mode draft rehearsal with hosted re-verification (`006-release-command-and-ci/spec.md`). Verify: hosted DMG hash and feed read-back match local before any publication step
- [ ] T008 Write the implementation summary and validate this folder (`006-release-command-and-ci/implementation-summary.md`). Verify: `bash .skilled/skills/system-spec-kit/runtime/cli/spec/validate.sh specs/system/010-app-fork-improvements/157-download-and-updates/006-release-command-and-ci --strict --quiet` prints `RESULT: PASSED`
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

- `bash app/scripts/test_free_release_mode.sh`: 99 local checks passed. Synthetic verifier fixtures, rpath fixtures, terminal refusal, gate order, failure injection at 13 gates, second-run and interrupted resume, and the default-mode gate set are recorded in `L/live/free/release-test.out`.
- `bash app/scripts/test_update_feed_publication.sh`: passed before and after the release edits.
- `bash -n` on the changed scripts, shellcheck with only pre-existing/false-positive notices excluded, and `python3 -I scripts/checks/convention_check.py app`: passed; convention result `violations=0`.
- `bash L/check.sh . 1`: all reported violation/issue counts are zero; output is in `L/live/free/lane-check.out`.
- Real CLI artifact rehearsal with the exact extracted cleanup functions: two toolchain rpaths removed, three required runtime paths retained, ad-hoc signature verified, and byte-identical `--help` output before and after. Evidence: `L/live/free/rpath-proof.txt`, `L/live/free/rpath-otool-before.out` and `L/live/free/rpath-otool-after.out`.
- The single permitted pool build `free/rpath` stopped before compilation with `sandbox_apply: Operation not permitted` when SwiftPM applied its nested sandbox. No second build was attempted; end-to-end build integration is therefore not proved.
- Not run: a real identity build, real Sparkle/hosted verification, CI, the full Swift gate, app launch or installation, and company signing. T001, T004, T007 and T008 remain open.
<!-- /ANCHOR:summary -->
