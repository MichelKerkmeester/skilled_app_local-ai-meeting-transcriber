---
title: "Implementation Summary"
description: "Local evidence for the free release command, verifier, checklist and failure/resume rehearsals; hosted and CI work remains open."
trigger_phrases:
  - "download and updates release command and ci implementation summary"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/157-download-and-updates/006-release-command-and-ci"
    last_updated_at: "2026-12-30T11:23:56Z"
    last_updated_by: "free-lane"
    recent_action: "Local free release modes, checklist and failure/resume rehearsals recorded"
    next_safe_action: "Owner settles T001 and hosted approval; worker completes T004, T007 and T008"
    blockers: ["Real hosted rehearsal needs the owner and network approval", "The single pooled build stopped before compilation in the nested sandbox", "CI and full phase validation remain open"]
    key_files: ["implementation-summary.md", "tasks.md", "acceptance-criteria.md", "app/scripts/test_free_release_mode.sh"]
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "packet-157-phase-006-local"
      parent_session_id: null
    completion_pct: 50
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 006-release-command-and-ci |
| **Completed** | Local T002, T003, T005 and T006 on 2026-12-30; T001, T004, T007 and T008 remain open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

`release.sh` now has an explicit free mode, off by default. It uses the phase-002 identity without a team, provisioning profile, notary profile, hardened runtime or timestamp. It refuses a non-terminal run and requires the typed word `yes` before version lookup or any network, push, tag or pull-request step. Free child environments explicitly unset inherited company variables. The existing default branch and its company gates remain the later company-mode seam; no new company mode was added.

`verify_update_flow.sh` accepts `--free` and an explicit `--sha256`. Free verification requires feed shape, bundle metadata, EdDSA, deep code-signing validity, DMG signature, length and the expected digest. `--require-notarized` still demands hardened runtime, Gatekeeper acceptance and app/DMG staples; the two modes cannot be combined.

`build_native_app.sh` strips absolute build-machine rpaths from the packaged CLI before every signing branch. It preserves `@executable_path`, `@loader_path` and `/usr/lib/swift` forms because the CLI needs its bundled frameworks and Swift runtime. `RELEASE_CHECKLIST.md` now follows the actual 13 gates and marks company work Stage B, phase 010, later.

### Files Changed

| File | Action | Purpose |
|------|--------|---------|
| `app/scripts/release.sh` | Modified | Explicit free mode, terminal confirmation, free gates and resume |
| `app/scripts/verify_update_flow.sh` | Modified | Free digest/signature checks and notarized mode gate |
| `app/scripts/build_native_app.sh` | Modified | Ordered CLI rpath cleanup before every signing branch |
| `app/scripts/test_free_release_mode.sh` | Created | Ordered local verifier, rpath and throwaway-repository rehearsals |
| `app/scripts/RELEASE_CHECKLIST.md` | Modified | Free-first command checklist and Stage B labels |
| `app/scripts/README.md` | Modified | Documents the ordered build, verifier and test changes |
| `specs/system/010-app-fork-improvements/157-download-and-updates/006-release-command-and-ci/tasks.md` | Modified | T002/T003/T005/T006 checked with local evidence; other tasks open |
| `specs/system/010-app-fork-improvements/157-download-and-updates/006-release-command-and-ci/acceptance-criteria.md` | Modified | Local verdicts and explicit partial/open criteria |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

All release rehearsals used synthetic fixtures, logged stand-ins first in `PATH`, throwaway git repositories and local bare remotes. No real `gh`, network, keychain, identity, Sparkle key, app launch or installation was used. The default mode also completed against stand-ins, proving its existing identity, notarization, runtime, Gatekeeper, staple and Homebrew gates remain present.

The single permitted real build ran through pool run `free/rpath` with outbound network denied and synthetic paths. It stopped before compilation when SwiftPM could not apply its nested sandbox inside the outer sandbox. No second build was attempted. To test the cleanup itself, the exact functions were extracted from the current build script and applied to a clone of an existing real CLI binary in a cloned build-products layout. The clone was ad-hoc resealed and read back; this is artifact evidence, not a new end-to-end build.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|----------|-----|
| Free mode uses the existing free-signing switch and stays off by default | The default command keeps its previous behavior and company gates |
| Confirmation precedes even automatic version lookup | That lookup can contact the network; a terminal and typed `yes` therefore gate every outbound step |
| Free resume requires the preserved local DMG | It supplies an independent expected SHA-256 instead of hashing the hosted file against itself |
| Only absolute toolchain rpaths are removed | The CLI still needs its bundled-frameworks and Swift runtime paths |
| Local evidence does not close hosted or CI tasks | Stand-ins prove order and failure containment, not real publication or cryptography with the owner's key |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|-------|--------|
| `bash app/scripts/test_free_release_mode.sh` | PASS: 99 checks. Verifier success/failure fixtures, rpath allowlist, terminal refusal, gate order, 13 injected failures, second-run resume, interrupted resume and default-mode gates. Output: `L/live/free/release-test.out` |
| `bash app/scripts/test_update_feed_publication.sh` | PASS before and after the release edits |
| Changed-script `bash -n` and shellcheck | PASS; only pre-existing or false-positive notices were excluded |
| `python3 -I scripts/checks/convention_check.py app` | PASS: `violations=0` |
| `bash L/check.sh . 1` | PASS: convention, catalog anchors, playbook scenarios, changelog shape, design documents and design source all report zero violations/issues. Output: `L/live/free/lane-check.out` |
| Real CLI artifact cleanup and read-back | PASS: two toolchain rpaths removed; `/usr/lib/swift`, `@loader_path` and `@executable_path/../Frameworks` remain; ad-hoc signature verifies; `--help` output is byte-identical before/after. Evidence: `L/live/free/rpath-proof.txt`, `L/live/free/rpath-otool-before.out`, `L/live/free/rpath-otool-after.out` |
| Pool run `free/rpath` | STOP BEFORE COMPILATION: `sandbox_apply: Operation not permitted`; no second build attempted. Output: `L/live/free/rpath-build.out` |
| Strict spec validation and full phase closure | NOT RUN: T008 remains open by the order |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **No completed real build.** The only pooled attempt stopped before compilation. The real CLI artifact rehearsal proves the cleanup functions and CLI behavior, but not their integration in a fresh end-to-end build.
2. **No real hosted proof.** EdDSA, `gh`, signing and mounting stand-ins prove wiring only. T007 needs the owner's approval, real hosted DMG hash and feed read-back.
3. **Open owner and worker tasks.** T001 (test entry and licence-gate wiring), T004 (secret-free CI), T007 (hosted rehearsal) and T008 (remaining summary/validation work) are unchecked.
4. **No full app gate or running-app proof.** The full Swift suite, real identity build, app launch, installation, permissions and company signing were not run.
5. **Default-mode proof is local.** Its full stand-in run preserves the old gate sequence; no real Developer ID, notarization or Homebrew network call was made.
<!-- /ANCHOR:limitations -->
