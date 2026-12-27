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

- [ ] Cards opens a right panel over the page with a shade behind it and the page keeps its width
- [ ] The panel holds the count and Undo and Redo and Reset and a close button and a search and groups of the real cards
- [ ] A switch in the panel changes the page at once and Undo takes the switch back
- [ ] The Terminal row always stands in the side nav
- [ ] With Privacy on the Terminal page says why it is off and turns Privacy off through the setting path
- [ ] Tests fail on the old code for the row and the start rule and the search and Undo after a switch
- [ ] `bash check.sh` of the lane ends without FAIL and with violations 0
- [ ] Pictures of every drawn state stand beside their drawings and were opened and repaired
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
