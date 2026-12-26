---
title: "Goal: Phase 1: shared-page-parts"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "shared page parts goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/001-shared-page-parts"
    last_updated_at: "2026-12-26T08:00:00Z"
    last_updated_by: "main-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Finish the keyboard and VoiceOver try"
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
# Goal: Phase 1: shared-page-parts

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** Every later page phase places finished parts and adds none of its own for the same job.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The parts take slots and no page data, so each page phase can place them |
| D2 | No page works differently after this phase: the same keys, clicks, menus, order and lengths |
| D3 | The app gets no light appearance and no new height or type size |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The page bar is 56 points high with title and facts or a search field at the left and controls at the right, and `DesignSystemMoleculeTests` reports 0 issues
- [ ] The detail pane is 284 to 344 points wide with its title, titled sections and pinned actions, and `DesignSystemOrganismTests` reports 0 issues
- [ ] A selected row is a plain fill, and `TranscriberListSelectionTests`, `MeetingsShortPageTests` and `FolderBrowserTests` report 0 issues, so no page changed
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `bash scripts/verify.sh 001` from the packet folder prints `RESULT: PASSED`
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

Everything below is VOLATILE. It is not part of the directive, it is not copied
into the objective, and it is expected to grow. Progress, evidence, deviations
and findings belong here.

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Build and tests | Done | Commit 6b4e02ffc, see `implementation-summary.md` |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
