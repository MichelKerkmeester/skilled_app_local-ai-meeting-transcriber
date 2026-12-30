---
title: "Acceptance Criteria: First launch on a clean machine"
description: "Evidence for first launch on a clean machine."
trigger_phrases:
  - "download and updates first launch clean machine acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: First launch on a clean machine

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/003-first-launch-clean-machine`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: The clean walkthrough installs the app to Applications through the app's own offer or the documented drag, and the relaunched app is proved to be the Applications copy by its bundle path. | The relaunched bundle path is quoted and is the Applications copy. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: The Open Anyway rescue is executed from a downloaded copy and every dialog sentence is quoted with the macOS version and venue named. | Blocked dialog, Open Anyway location, authentication and confirmation are quoted with version and venue. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: Each permission is recorded with the sentence the app shows, the macOS prompt, the Deny consequence and the later System Settings path, including microphone, screen recording, accessibility and input monitoring. | Four permission rows each quote the app sentence, the prompt, the Deny consequence and the later path. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: A first model downloads through the Models flow and a short test meeting records and transcribes on a venue that honestly has a microphone, or the record names the venue limit and the host-account row that carries the speech step. | A transcribed short meeting is recorded, or the venue limit and host-account row are named instead of a claim. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: With the network off, the model step fails with a plain message naming the retry, leaves no half-downloaded model marked usable, and succeeds on the next online attempt. | Offline failure words, the unusable-partial state and the successful retry are all quoted or read back. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: The declined-install path records what the app says and what must change in phase 005 so a DMG-resident or translocated copy is never silently stranded without updates. | The declined-install words and the phase 005 correction are recorded with file and line evidence. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: First launch never blocks onboarding on an update check: this phase's build carries no production feed yet, and the record states that phase 005 proves the fed build stays calm. | The record states this build has no production feed and names phase 005 as the calm-check owner. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
