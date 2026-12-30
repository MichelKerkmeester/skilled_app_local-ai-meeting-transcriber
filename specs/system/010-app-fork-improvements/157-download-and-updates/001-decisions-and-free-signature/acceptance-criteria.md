---
title: "Acceptance Criteria: Decisions and the free signature"
description: "Evidence for decisions and the free signature."
trigger_phrases:
  - "download and updates decisions and free signature acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Decisions and the free signature

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/001-decisions-and-free-signature`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: The decision record states that Stage A is free with no paid membership bought now, that a later membership is the company's and is planned only in phase 009, and that no phase of Stage A waits for a purchase. | A reader can answer from `decisions.md` alone that Stage A buys nothing, Stage B is the company's, and which phase owns each later question. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: The signature comparison judges ad hoc signing, the present Apple Development certificate, and a self-signed certificate kept by the owner on each of: microphone, screen recording, accessibility and input-monitoring permission survival across an update; keychain readability without a new prompt; whether pinned Sparkle 2.9.5 accepts same-identity updates; how long the identity lasts; and what personal data of the owner a downloader can read from the signature, and ends in one recommendation with its reason. | A reader can answer from `signature-choice.md` alone how each identity treats permissions, keychain, Sparkle, duration and personal data, and why one is recommended. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: The decision record reconciles the three licence layers (root Apache-2.0, `app/LICENSE` MIT, and `app/NOTICE` with bundled notices) and lists every model weight file shipped inside the app bundle with its terms, before any DMG is built. | The inventory names every weight file over 1 MB in the installed bundle with its terms or an UNKNOWN and its settling check. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: The decision record settles bundle ID (keep `com.skilled.transcriber` or change), display name and its trademark check with search date, minimum macOS (today 14.2 in `app/xcode/project.yml:13`), architectures (today `arm64` only, `app/scripts/build_native_app.sh:45`), the version scheme every script must agree on including how the first public version compares with the installed `0.1.1.0`, and who may publish. | A reader can answer bundle ID, name, minimum macOS, architectures, first version relationship to `0.1.1.0`, and publisher from `decisions.md` alone. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: The decision record states whether a Sparkle EdDSA private key matching the tracked public key exists on this Mac, where it lives, where its backup lives, who may use it, the consequence of its loss, and the rule that this same key pair serves Stage A and the Stage B move. | The record says present or absent, the key's home and backup location, and the kept-across-stages rule, with no key material anywhere in the diff. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: The decision record decides hardened runtime off in Stage A with its reasons from the build scripts and pinned Sparkle sources, and on in Stage B, so no later phase re-argues it. | The record states hardened runtime off in Stage A and on in Stage B with script and Sparkle line evidence. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: Each decision carries a recommendation with its reason, so a delegated answer is one word from the owner. | Every question in `decisions.md` carries one recommendation with its reason. | Pending | - | - |
| AC-008 | REQ-008 | Given the phase entry condition, when the named check runs, then REQ-008 holds: The script disposition gives a verdict and the concrete free-mode change for every script named in In Scope, including the empty-feed rule in `scripts/app.sh` and the runtime gate in `verify_update_flow.sh`. | One row per named script, each ending usable, needs change with the change, or drop, with a file and line reference. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
