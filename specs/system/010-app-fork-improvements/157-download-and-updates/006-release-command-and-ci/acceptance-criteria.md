---
title: "Acceptance Criteria: One release command and CI"
description: "Evidence for one release command and ci."
trigger_phrases:
  - "download and updates release command and ci acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: One release command and CI

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/006-release-command-and-ci`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: One command (`bash app/scripts/release.sh <version>` from a clean exact `main`) runs every free-mode gate in order and stops at the first failure with the GitHub release still a draft; the preprod command does the same for its channel. | Local stand-ins prove stable-command gate order and draft containment; preprod, real hosting and the owner's publication yes remain open (`L/live/free/release-test.out`). | Partial (local only) | T007 and owner publication | 2026-12-30 |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: The test gate is the repository's CI entry or plain `swift test` as phase 001 decided, and the privacy gates (`check_licenses.sh`, local-only entitlements on bundle and in-DMG app) run before any upload. | Not proved: the owner's test entry and licence-gate wiring remain open; local entitlement checks used stand-ins. | Pending | T001 | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: The hosted DMG is re-downloaded and hash-compared, the feed is uploaded and read back, and only then does the release turn public, reusing the publication gate's existing order checks. | Stand-ins prove hosted-hash and feed-readback order before publication; no real hosted artifact or feed was contacted (`L/live/free/release-test.out`). | Partial (local only) | T007 | 2026-12-30 |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: Free-mode verification requires the EdDSA signature, deep code-signing validity, feed shape and DMG hash, and does not require the hardened-runtime flag or Gatekeeper/staple acceptance; company mode (phase 010) requires both. | Local fixtures prove runtime-less free checks, deep-signature/EdDSA/feed/hash gates, and the notarized runtime/staple demands (`L/live/free/release-test.out`). No real update key was used. | Met (local rehearsal) | Real hosted proof: T007 | 2026-12-30 |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: CI holds no certificate, notary password or Sparkle key and never signs; its workflow builds unsigned, runs the secret-free suites, and validates a fixture appcast in `--skip-dmg` mode. | The workflow file names no secret, builds unsigned, and its fixture appcast check passes in `--skip-dmg` mode. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: A deliberate failure rehearsal (dirty tree or a failing gate) proves the command refuses before publication, and a rerun after success-in-progress resumes instead of duplicating the release. | Thirteen injected failures leave nothing public; post-draft failures remain draft. Second-run and interrupted resume create no duplicate release, tag, feed item or metadata PR (`L/live/free/release-test.out`). | Met (local rehearsal) | Real hosted proof: T007 | 2026-12-30 |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: `RELEASE_CHECKLIST.md` matches the adapted command section by section, with the upstream site steps and the official-cask step removed or retargeted exactly as decided, and company sections marked Stage B. | `RELEASE_CHECKLIST.md` was rewritten against all 13 command gates; free behavior is current and company sections are marked Stage B, phase 010, later. | Met | - | 2026-12-30 |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

T002, T003, T005 and T006 have local rehearsal evidence. AC-001 and AC-003 are partial because real hosting is unproved; AC-002 and AC-005 remain pending. T001, T004, T007 and T008 stay open, and the single pooled build stopped before compilation.
<!-- /ANCHOR:closure -->
