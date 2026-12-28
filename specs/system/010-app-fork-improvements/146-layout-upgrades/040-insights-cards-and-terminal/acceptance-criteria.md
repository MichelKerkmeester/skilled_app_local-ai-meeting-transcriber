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
| AC-001 | REQ-001 | Given Insights and When Cards is pressed and Escape is pressed and a click lands beside the panel and The cross is pressed and Then the panel opens over the page and closes each time | Behaviour test and picture Proof: tests "the close cross closes the Cards panel", "Escape closes the Cards panel" and "a click beside the Cards panel closes it" (app/native/tests/transcriber-tests/insights-card-layout-tests.swift:522) passed in joined-insights-proof3, and app/design-system/pages/insights/screenshots/insights-cards-panel.png stands. | Met | - | - |
| AC-002 | REQ-002 | Given the open panel and When it is read and Then header and count and history actions and search and group headings stand in order | Picture Proof: app/design-system/pages/insights/screenshots/insights-cards-panel.png stands with the Cards title, the count, Undo, Redo, Reset and the close cross, the search under them and the card group headings below. | Met | - | - |
| AC-003 | REQ-003 | Given the open panel and When a row is read and Then picture and name and one line and switch stand in one button | Picture Proof: app/design-system/pages/insights/screenshots/insights-cards-panel.png stands, each row drawn as one button with its chart picture, name, one line and switch. | Met | - | - |
| AC-004 | REQ-004 | Given a switch in the panel and When it is pressed and Undo is pressed and Then the page follows at once and Undo restores | `InsightsCardLayoutTests` in the joined run Proof: test "Cards stands in the page bar and opens its panel with toggles, undo, redo and reset" (app/native/tests/transcriber-tests/insights-card-layout-tests.swift:484) passed in joined-36. | Met | - | - |
| AC-005 | REQ-005 | Given a search text and When the panel filters and Then matching cards stand in their groups and case does not matter | Pure logic test in the joined run Proof: test "panel search matches name and line without case and keeps every real card otherwise" (app/native/tests/transcriber-tests/insights-card-layout-tests.swift:191) passed in joined-36. | Met | - | - |
| AC-006 | REQ-006 | Given Privacy on and When the sidebar is read and Then the Terminal row stands | Policy test in the joined run Proof: test "The Terminal row stands in the sidebar while private mode is on" (app/native/tests/transcriber-tests/agent-terminal-guardrail-tests.swift:158) passed in joined-36. | Met | - | - |
| AC-007 | REQ-007 | Given Privacy on and When the Terminal page is read and Then the reason and both buttons stand and no shell starts | Tests in the joined run and picture Proof: test "The Terminal page names why it is off while private mode is on and turns the mode off through the setting" (app/native/tests/transcriber-tests/agent-terminal-guardrail-tests.swift:164) passed in joined-36, app/design-system/pages/terminal/screenshots/58e-terminal-private.png stands. | Met | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
7 of 7 criteria Met and 0 Superseded. Still Unmet: none. The operator try and the independent drawing review stay open. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
