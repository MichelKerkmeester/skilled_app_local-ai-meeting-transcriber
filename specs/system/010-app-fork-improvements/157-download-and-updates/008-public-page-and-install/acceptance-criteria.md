---
title: "Acceptance Criteria: The page for people"
description: "Evidence for the page for people."
trigger_phrases:
  - "download and updates public page and install acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: The page for people

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/008-public-page-and-install`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: Every behavioural sentence on the page (install offer, update promise, rescue steps, requirements) traces to a row of phase 007's matrix or `page-record.md`, or removes itself. | Each page sentence names its matrix row in `page-record.md`, or the sentence was removed. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: The checksum command on the page is copy-paste true against the hosted artifact, proved by running it on a clean download. | The printed checksum command, run verbatim on a clean download, prints the hosted hash. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: The rescue steps teach only the observed path: blocked dialog, System Settings Privacy and Security Open Anyway, authentication, confirmation, launch; any Terminal alternative is included only if phase 007 observed Open Anyway absent, and is labelled as an alternative, not the path. | Rescue steps match the quoted phase 007 sequence; any Terminal text is absent or labelled alternative per its condition. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: Uninstall names the app removal and the library folder separately, warns that meetings live in the folder, and matches the paths phase 003 observed. | Uninstall text names both paths separately with the meetings warning before any deletion step. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: The first-release manual-reinstall sentence for today's empty-feed installs is present until a fed install base exists, worded plainly without blaming the reader. | The manual-reinstall sentence is present, addressed to existing installs, and does not blame the reader. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: The publish act is the owner's: the release turns public by the owner's hand after reading the final texts, and the committed appcast copy matches the served feed. | Publication is the owner's recorded act and the appcast copies match byte for byte. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: If phase 001 took the tap, the cask file and install command are documented and the cask's URL and checksum match the hosted DMG; if not, no Homebrew claim appears anywhere. | No Homebrew claim appears without a matching tap, cask URL and checksum record. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
