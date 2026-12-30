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
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: One command (`bash app/scripts/release.sh <version>` from a clean exact `main`) runs every free-mode gate in order and stops at the first failure with the GitHub release still a draft; the preprod command does the same for its channel. | The rehearsal log shows gate order, draft state on failure, and the owner's yes before any publication. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: The test gate is the repository's CI entry or plain `swift test` as phase 001 decided, and the privacy gates (`check_licenses.sh`, local-only entitlements on bundle and in-DMG app) run before any upload. | Test and privacy gate outputs precede the upload step in the log. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: The hosted DMG is re-downloaded and hash-compared, the feed is uploaded and read back, and only then does the release turn public, reusing the publication gate's existing order checks. | Hosted DMG hash and feed read-back are recorded before the release turns public. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: Free-mode verification requires the EdDSA signature, deep code-signing validity, feed shape and DMG hash, and does not require the hardened-runtime flag or Gatekeeper/staple acceptance; company mode (phase 010) requires both. | Free-mode verification passes without runtime or staples; the notarized mode still requires both, by reading its gate code and a failing fixture. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: CI holds no certificate, notary password or Sparkle key and never signs; its workflow builds unsigned, runs the secret-free suites, and validates a fixture appcast in `--skip-dmg` mode. | The workflow file names no secret, builds unsigned, and its fixture appcast check passes in `--skip-dmg` mode. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: A deliberate failure rehearsal (dirty tree or a failing gate) proves the command refuses before publication, and a rerun after success-in-progress resumes instead of duplicating the release. | The failure rehearsal quotes its refusal with the release still draft, and the resume log shows no duplicate release or feed item. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: `RELEASE_CHECKLIST.md` matches the adapted command section by section, with the upstream site steps and the official-cask step removed or retargeted exactly as decided, and company sections marked Stage B. | Checklist sections match the command step by step, company sections marked Stage B. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
