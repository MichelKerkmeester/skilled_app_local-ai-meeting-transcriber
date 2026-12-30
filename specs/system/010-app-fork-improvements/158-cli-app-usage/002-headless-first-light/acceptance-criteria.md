---
title: "Acceptance Criteria: Phase 2: headless-first-light"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "headless first light acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/158-cli-app-usage/002-headless-first-light"
    last_updated_at: "2026-12-30T10:31:15Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-002-headless-first-light"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Headless first light
<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/158-cli-app-usage/002-headless-first-light`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: bot start launches the Debug dev build as a child process with the bot env vars; the app entry checks the mode first. | the start reply prints session id, home, invented library summary and the hiddenness proof. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: the app verifies home, support folder and database live inside the throwaway home and refuses otherwise with exit 13. | real home, real support folder and a com.skilled.transcriber.* copy are refused with exit 13 before any read. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: activation policy .prohibited; hiddenness proven at start via CGWindowList, pointer unmoved, frontmost unchanged. | no own window on screen, pointer unmoved, frontmost unchanged after start and after a click; a planted visible window fails. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: invented library by default with in-memory vault, stub calendars and hook/export/iCloud off. | only invented meetings exist; no Keychain, calendar or real config read occurs. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: the session channel requires the session token on a per-session notice name; replies in a 0700 folder; no port. | a request without the session token gets no reply; no listening socket exists. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: bot tree reads one page as a compact text tree with stable ids; bot find locates ids by text. | the meetings page tree lists rows with ids and places; find returns the row id for an invented title. | Pending | - | - |
| AC-007 | REQ-007 | Given the phase entry condition, when the named check runs, then REQ-007 holds: bot click acts on one control in-process, no bringForward, and replies with the what-changed diff. | clicking an invented row selects it, the reply diff shows the change, the app never becomes active. | Pending | - | - |
| AC-008 | REQ-008 | Given the phase entry condition, when the named check runs, then REQ-008 holds: bot snapshot draws the window via cacheDisplay into a mode-0600 PNG, refusing an existing file without --force. | the snapshot PNG exists mode 0600; a second call without --force exits 4. | Pending | - | - |
| AC-009 | REQ-009 | Given the phase entry condition, when the named check runs, then REQ-009 holds: bot stop ends the session and removes the throwaway home unless --keep. | after stop the home is gone (or kept with --keep) and later calls exit 9. | Pending | - | - |
| AC-010 | REQ-010 | Given the phase entry condition, when the named check runs, then REQ-010 holds: bot navigate opens a sidebar destination with the ui navigate names. | navigate meetings and settings changes the tree's page. | Pending | - | - |
| AC-011 | REQ-011 | Given the phase entry condition, when the named check runs, then REQ-011 holds: every failure prints the envelope with code, message and fix and its exit status. | each refusal path prints code, message, fix and its exit status. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
