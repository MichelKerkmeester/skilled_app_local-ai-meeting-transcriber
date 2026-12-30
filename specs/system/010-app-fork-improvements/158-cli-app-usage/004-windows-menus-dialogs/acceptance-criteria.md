---
title: "Acceptance Criteria: Phase 4: windows-menus-dialogs"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "windows menus dialogs acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/158-cli-app-usage/004-windows-menus-dialogs"
    last_updated_at: "2026-12-30T10:31:17Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-004-windows-menus-dialogs"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---

<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Windows, menus and dialogs
<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/158-cli-app-usage/004-windows-menus-dialogs`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-30
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the phase entry condition, when the named check runs, then REQ-001 holds: bot windows lists every window, sheet and panel with name, frame and state. | the windows list matches the app's real windows on the invented library, including floating panels. | Pending | - | - |
| AC-002 | REQ-002 | Given the phase entry condition, when the named check runs, then REQ-002 holds: bot resize and bot zoom change width and zoom as the window and View menu do. | tree places and a snapshot follow the new width and zoom; the zoom step is the app's own. | Pending | - | - |
| AC-003 | REQ-003 | Given the phase entry condition, when the named check runs, then REQ-003 holds: bot menu opens the same panel a click opens through the trigger registry; bot choose picks a row. | a pull-down, a pop-up and the Command-K panel open through the registry and their rows are choosable. | Pending | - | - |
| AC-004 | REQ-004 | Given the phase entry condition, when the named check runs, then REQ-004 holds: sheets and floating panels are readable in the tree and windows. | each coverage row of sections 2 and 4 marked phase 004 opens, reads and closes. | Pending | - | - |
| AC-005 | REQ-005 | Given the phase entry condition, when the named check runs, then REQ-005 holds: a blocking alert is presented as a session dialog and answered by bot choose, never by a blocking modal. | a planted alert appears in the tree with its buttons; choosing one answers it and the session keeps answering. | Pending | - | - |
| AC-006 | REQ-006 | Given the phase entry condition, when the named check runs, then REQ-006 holds: bot navigate covers every sidebar destination and Settings section. | each destination of coverage section 1 opens and its page reads in the tree. | Pending | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No criterion has been checked. Nothing of this phase is built.
<!-- /ANCHOR:closure -->
