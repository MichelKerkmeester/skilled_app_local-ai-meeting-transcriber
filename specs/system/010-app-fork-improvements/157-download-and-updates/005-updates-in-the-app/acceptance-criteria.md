---
title: "Acceptance Criteria: Updates in the app"
description: "Evidence for updates in the app."
trigger_phrases:
  - "download and updates updates in the app acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Updates in the app

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/157-download-and-updates/005-updates-in-the-app`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: Automatic checking follows the person's switch, persisted through Sparkle's own preference keys recorded from the 2.9.5 headers; turning it off stops background checks and says so in the About card, and turning on resumes them. | Toggling the switch read-backs through Sparkle's pinned keys and background checks stop and resume as recorded. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: While a meeting is recording or processing, no update installs, relaunches or quits the app; a downloaded update waits as Ready and the person is offered install-on-quit in plain words, specially when a manual check ran mid-meeting. | During a live recording no install, relaunch or quit occurs; the Ready and install-on-quit sentences are quoted. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: Every `SparkleUpdateStatus` state renders a plain sentence on the About card, including disabled (empty feed builds), failed with its fallback, and available with its version, matching what Sparkle's own dialog will say. | Each rendered state is quoted beside Sparkle's own dialog wording from the preprod rehearsal. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: The first launch after an update backs up the library database with a dated name before migration, migrates, and logs the applied version; the older-build compatibility verdict is recorded from a test, not assumed. | The dated backup precedes migration in the log and the library read-back counts match afterwards. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: A copy running outside Applications, from a DMG mount, a translocated path or Downloads, is told once, plainly, that updates need the app in Applications, is offered the copy-and-relaunch move, and is never force-moved; detection covers `/AppTranslocation/` and read-only volumes, not only `/Volumes/`. | Each launch path offers the move once with quoted words; declining force-moves nothing. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: Manual Check for Updates stays available in the menus and About card even mid-meeting (check only), and the mid-meeting result sentence names the meeting as the reason nothing installs yet. | A mid-meeting manual check downloads or reports without installing, with the meeting named in the sentence. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: The update path runs no meeting hook and writes no meeting content; after an update, `transcriber-cli` reads the same library unchanged. | `transcriber-cli` reads meeting counts unchanged after an update and no hook ran. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
