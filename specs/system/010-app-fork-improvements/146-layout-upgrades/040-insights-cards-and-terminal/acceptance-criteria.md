---
title: "Acceptance Criteria: Phase 40: insights cards panel and Terminal row"
description: "The criteria this packet must satisfy before it may close."
trigger_phrases:
  - "insights cards panel acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/040-insights-cards-and-terminal"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-040-insights-cards-and-terminal"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- SPECKIT_LEVEL: 2 -->

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/040-insights-cards-and-terminal`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-27
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given Insights and When Cards is pressed and Escape is pressed and a click lands beside the panel and The cross is pressed and Then the panel opens over the page and closes each time | Behaviour test and picture | Unmet | - | - |
| AC-002 | REQ-002 | Given the open panel and When it is read and Then header and count and history actions and search and group headings stand in order | Picture | Unmet | - | - |
| AC-003 | REQ-003 | Given the open panel and When a row is read and Then picture and name and one line and switch stand in one button | Picture | Unmet | - | - |
| AC-004 | REQ-004 | Given a switch in the panel and When it is pressed and Undo is pressed and Then the page follows at once and Undo restores | `InsightsCardLayoutTests` in the joined run | Unmet | - | - |
| AC-005 | REQ-005 | Given a search text and When the panel filters and Then matching cards stand in their groups and case does not matter | Pure logic test in the joined run | Unmet | - | - |
| AC-006 | REQ-006 | Given Privacy on and When the sidebar is read and Then the Terminal row stands | Policy test in the joined run | Unmet | - | - |
| AC-007 | REQ-007 | Given Privacy on and When the Terminal page is read and Then the reason and both buttons stand and no shell starts | Tests in the joined run and picture | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

No test ran on this branch. The joined version runs the tests once. Every criterion therefore stays open.

Second round evidence. The panel pictures in `live/insights/round-2/` show the common edges and the soft shade and the clear button inside the search box and the whole column in the smallest window and the panel in the whole window and at 1920 wide and with a hovered header button and without a match. The Terminal pictures show the quiet link at 100 percent and 150 percent and in the smallest window. The criteria stay Unmet until the joined test run.
<!-- /ANCHOR:closure -->
