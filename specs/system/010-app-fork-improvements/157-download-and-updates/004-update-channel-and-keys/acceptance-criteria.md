---
title: "Acceptance Criteria: Update channel and keys"
description: "Evidence for update channel and keys."
trigger_phrases:
  - "download and updates update channel and keys acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Update channel and keys

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/004-update-channel-and-keys`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: The key decision is recorded with the pair's home, the backup's location (no contents), who may sign, the loss consequence for installs pinning the public key, and the rule that the same public key ships in Stage A and Stage B; a new pair's fresh public key is the only key material in any tracked file. | The record names home, backup location, signers, loss consequence and the both-stages rule, with no key material in the diff. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: A free-signed preprod build updates to a newer preprod build through the served feed, with the EdDSA signature verified against the bundle's `SUPublicEDKey` before the test install. | Verification output precedes the install record and the updated version reads back from the test build. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: The production feed address is the `releases/latest/download/appcast.xml` the scripts already default to for both stages, and the committed `app/docs/appcast.xml` copy is byte-identical to the asset served on the release, proved by the gate's read-back at publication. | The record names the production address and the byte-identical read-back phase 006 must perform. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: Delta hosting is decided in writing: full updates only until the merge helper and verifier change together, and `generate_appcast` output is never published with unhosted delta enclosures. | The full-only decision is written and no delta enclosure appears in any served preprod item. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: A bad release withdrawal is rehearsed on the preprod channel: after withdrawal, a client on the previous version is offered no broken update and keeps working. | After withdrawal the previous-version client is offered nothing and keeps working, quoted in the record. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: Release notes ride inside the appcast item via `update_appcast_release_notes.py`, so the update dialog and the release page say the same thing in plain words. | Release notes in the served item match the words the release page will carry. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: The channel record names each UNKNOWN it carries with its settling check and owner, so no later phase inherits a silent assumption. | The record named in the requirement is written and a reader can check it against the named command output. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
