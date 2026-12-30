---
title: "Acceptance Criteria: Proof without a second Mac"
description: "Evidence for proof without a second mac."
trigger_phrases:
  - "download and updates proof without a second mac acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Proof without a second Mac

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/007-proof-without-a-second-mac`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: Every matrix case runs on a named venue without developer tools in its path, or records why that venue is unavailable as an UNKNOWN with its settling check, and its row quotes the observed words, not a paraphrase. | One row per case with venue, macOS version and quoted words, or an UNKNOWN with its settling check. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: The venue judgement is applied per case: the VM guest carries Gatekeeper rescue, install, translocation, Sparkle update, permission prompts and grant persistence, corruption, wrong-signature and no-disk cases; microphone, system-audio and speech rows run on the host second account and are never claimed from the guest. | The judgement column assigns each case to guest or host account with its reason, and no speech row claims the guest. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: The update case read-backs the library (meeting count, a setting, a downloaded model) before and after, states whether any Open Anyway or Gatekeeper step repeated after the Sparkle update, and matches phase 005's backup-and-migrate record. | Library counts and a setting read back identical around the update, and the repeated-Gatekeeper question is answered in the row. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: The corrupted DMG and the wrong-signature feed are both refused with the previous version still running and its library intact, and the refusal sentences are quoted. | Both refusals quote their sentences with the previous version running and its library intact afterwards. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: The no-disk-space case ends with the app and library intact and the same step succeeding after space is freed, or the block is recorded as a defect for its owning phase. | The no-disk row ends intact and succeeds after freeing space, or names its owning-phase defect. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: Guest capabilities are enumerated, not assumed: microphone and audio-input devices, screen-capture content, and restorable older macOS versions are each recorded observed or UNKNOWN with the settling check, and phase 008's requirements line carries any gap. | Guest audio devices, capture content and restorable versions are recorded observed or UNKNOWN with checks. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: The translocated-launch row quotes the app's offer and Sparkle's refusal from the guest, proving phase 005's detection fix on the path that motivated it. | The translocated row quotes the app offer and Sparkle's refusal from the guest launch. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
