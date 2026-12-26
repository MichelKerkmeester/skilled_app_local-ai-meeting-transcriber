---
title: "Goal: Let a person keep typed details about the people they meet"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "people personal details goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/012-people-personal-details"
    last_updated_at: "2026-12-26T08:00:00Z"
    last_updated_by: "main-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Build after the items the loop names"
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
# Goal: Let a person keep typed details about the people they meet

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person types what they know about someone, finds it again on that person and can trust that it stays on this Mac.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `people-3`, `people-4` are the model. A difference stands only with a reason and its source |
| D2 | Only the person fills a field. No model, contact or calendar does |
| D3 | Details never leave this Mac and never enter a model request, export, log, sync or global search |
| D4 | The page says that a program such as an agent in the Terminal can read them |
| D5 | No existing table or column changes |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] The Details tab holds work, personal, contact and own fields, and Save writes all and Escape writes nothing, and `PersonDetailsViewTests` reports 0 issues
- [ ] `PersonDetailsPrivacyTests` puts a marker in every field, finds none in a model request, export, log, sync record or global search and reports 0 issues
- [ ] A copy of the database is made before the new tables, and a failed copy leaves the database as it was, and `PersonDetailsStoreTests` reports 0 issues
- [ ] Merge, undo of a merge, removal of a person and Clear all meetings handle the details, in `PersonDetailsStoreTests` with 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 012` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 012` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 011 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
