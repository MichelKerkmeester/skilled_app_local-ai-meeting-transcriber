---
title: "Goal: Settings in cards grouped by when they apply"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "settings grouped cards goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/023-settings-grouped-cards"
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
# Goal: Settings in cards grouped by when they apply

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A person finds a setting by the moment it works and sees at once which switch it depends on.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `settings-1` are the model. A difference stands only with a reason and its source |
| D2 | No stored key, value or setting id changes |
| D3 | A setting that depends on a switch stays visible and is disabled when it is off |
| D4 | Audio clean up and the summary switch belong to phase 031 |
| D5 | The inside of Models and Shortcuts belongs to phases 024 to 026 |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] Every setting of today is drawn in its new place with the same id, value and action, and the `SettingsGroupedCards` suite reports 0 issues Proof: SettingsGroupedCardsTests passed in joined-36 (tests-66.log rc=0), app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift:23.
- [x] The search and every link from another page land on the right row, and the `SettingsSectionList` suite reports 0 issues Proof: SettingsSectionListTests passed in joined-36 (tests-71.log rc=0), app/native/tests/transcriber-tests/settings-section-list-tests.swift:15.
- [ ] The Meetings pane has the cards Recording, Before a meeting and After a meeting, and a dependent row says so to VoiceOver, in tests with 0 issues Superseded by 042-settings-without-cards.
- [x] Under a window of 1024 points the section list becomes one menu, in a width test with 0 issues Proof: SettingsSectionListTests passed in joined-36, app/native/tests/transcriber-tests/settings-section-list-tests.swift:1.
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 023` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 023` from the packet folder prints `RESULT: PASSED`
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
| Build | In Progress | Muse Ember max builds in branch `layout-023` since 2026-12-26 |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
