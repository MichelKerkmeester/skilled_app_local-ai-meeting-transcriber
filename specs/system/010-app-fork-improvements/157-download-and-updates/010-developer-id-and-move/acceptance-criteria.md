---
title: "Acceptance Criteria: Developer ID, notarization and the move"
description: "Evidence for developer id, notarization and the move."
trigger_phrases:
  - "download and updates developer id and move acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Developer ID, notarization and the move

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/010-developer-id-and-move`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: The company build carries a Developer ID Application signature on the phase 009 team, `codesign -dvvv` shows the hardened-runtime flag and a timestamp, nested Sparkle helpers, frameworks and bundled libraries pass `codesign --verify --deep --strict`, and the entitlements are exactly the approved set with `verify_local_only_entitlements.sh` passing. | `codesign -dvvv` shows Developer ID, runtime and timestamp; deep verification and local-only entitlements pass. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: `verify_update_flow.sh --require-notarized` passes on the company build: app notarized and stapled before DMG creation, DMG signed, notarized and stapled in that order, `spctl` accepts app and DMG, staples validate, and local and hosted SHA-256 hashes match after a draft re-download. | Notarized verifier output, staple validations and hosted hash match are recorded in order. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: A free install takes the first company build as a Sparkle update through the served feed with the EdDSA key unchanged: no DMG reinstall and no Open Anyway step, proved on a test venue with the previous free version's library present. | The moved test install read-backs the company version with no reinstall or rescue step in its log. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: What the person notices is recorded verbatim: each re-asked permission with its in-context sentence, the one keychain Allow prompt if it appears, and the clear statement of what survived, so phase 008's successor wording can be written from evidence. | Each prompt at the move is quoted with its sentence, or its absence is stated per permission. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: Library survival is read back on the test venue: meeting counts, a setting and a downloaded model identical before and after the move, and one vault credential readable after any Allow prompt, with the bundle ID unchanged throughout. | Before-and-after counts, setting, model and credential read-backs are recorded and match. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: The way back is proved manual: Sparkle refuses the downgrade to the free build, the last free DMG reinstalls over the moved library on the test copy and opens it with the same read-backs, and the refusal and reinstall words are quoted. | The downgrade refusal and the free-reinstall read-backs are quoted in `rehearsal.md`. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: Unless a bundled library or helper fails under hardened runtime, in which case the smallest entitlement exception is named with the failing load as evidence, or the library is signed to the company team instead; no blanket exception. | Either no exception exists, or the named exception cites its failing-load evidence. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
