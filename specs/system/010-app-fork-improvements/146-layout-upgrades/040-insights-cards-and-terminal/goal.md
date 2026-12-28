---
title: "Goal: Phase 40: insights cards panel and Terminal row"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "insights cards panel goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/040-insights-cards-and-terminal"
    last_updated_at: "2026-12-27T00:00:00Z"
    last_updated_by: "main-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Build the panel and the Terminal row"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-upgrades"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** The person chooses Insights cards in a panel from the right and always finds Terminal in the side nav.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The drawings `insights-1` to `insights-3` and `terminal-1` and `terminal-2` are the model |
| D2 | The panel lists the real cards of the app. The drawing holds examples only |
| D3 | A token or a design system part wins where it differs from a drawing |
| D4 | Every function of `menuSections` stays |
| D5 | No shell starts while Privacy is on |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] Cards opens a right panel over the page with a shade behind it and the page keeps its width Proof: tests "the close cross closes the Cards panel", "Escape closes the Cards panel" and "a click beside the Cards panel closes it" passed in joined-insights-proof3, and app/design-system/pages/insights/screenshots/insights-cards-panel.png stands.
- [x] The panel holds the count and Undo and Redo and Reset and a close button and a search and groups of the real cards Proof: app/design-system/pages/insights/screenshots/insights-cards-panel.png stands, with the search picture insights-cards-search.png beside it.
- [x] A switch in the panel changes the page at once and Undo takes the switch back Proof: test "Cards stands in the page bar and opens its panel with toggles, undo, redo and reset" (app/native/tests/transcriber-tests/insights-card-layout-tests.swift:484) passed in joined-36.
- [x] The Terminal row always stands in the side nav Proof: test "The Terminal row stands in the sidebar while private mode is on" (app/native/tests/transcriber-tests/agent-terminal-guardrail-tests.swift:158) passed in joined-36.
- [x] With Privacy on the Terminal page says why it is off and turns Privacy off through the setting path Proof: test "The Terminal page names why it is off while private mode is on and turns the mode off through the setting" (app/native/tests/transcriber-tests/agent-terminal-guardrail-tests.swift:164) passed in joined-36, app/design-system/pages/terminal/screenshots/58e-terminal-private.png stands.
- [x] Tests fail on the old code for the row and the start rule and the search and Undo after a switch Proof: the Insights tests "panel search matches name and line without case and keeps every real card otherwise" and "Cards stands in the page bar and opens its panel with toggles, undo, redo and reset" passed in joined-insights-proof3; the Terminal tests "The Terminal row stands in the sidebar while private mode is on" and "The Terminal page names why it is off while private mode is on and turns the mode off through the setting" passed in joined-36. The old code fails them: at 41890666c^ Cards opened a menu and insights-card-editing.swift had no filteredPanelGroups or panel row identifiers; at 4a550d0ad^ sidebarItemVisible(privateMode:) returned !privateMode and terminal-page-view.swift drew AgentTerminalDisabledView with no privateFace or controller.setPrivateMode(false).
- [x] `bash check.sh` of the lane ends without FAIL and with violations 0 Proof: bash L/check.sh . 6 prints no FAIL and violations=0 (run 2026-12-28)
- [x] Pictures of every drawn state stand beside their drawings and were opened and repaired Proof: the eight Cards panel pictures stand in app/design-system/pages/insights/screenshots and were opened on 2026-12-28, and the drawn states stand in live/insights/round-2.
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Build | In progress | This folder |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
