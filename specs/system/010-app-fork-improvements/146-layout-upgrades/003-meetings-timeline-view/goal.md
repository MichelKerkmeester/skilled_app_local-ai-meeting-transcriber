---
title: "Goal: Phase 3: meetings-timeline-view"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "meetings timeline view goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/003-meetings-timeline-view"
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
# Goal: Phase 3: meetings-timeline-view

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** The person sees two weeks of meetings on one clock and reads any of them without leaving the page.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | The approved drawings `meetings-6`, `meetings-7` are the model. A difference stands only with a reason and its source |
| D2 | Timeline is the third view after Desk and Cards. No other view changes here |
| D3 | It holds the current and the previous week. Older meetings are found in Desk and Cards |
| D4 | No day strip stands above Timeline, since today has its own row |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [ ] Control-Command-6 and the third segment open Timeline, and `FolderBrowserTests` reports 0 issues
- [ ] The days of two weeks share one hour axis, overlapping meetings take further lanes, no meeting is hidden, and the layout tests report 0 issues
- [ ] A click chooses a meeting and fills the pane with summary, decisions and action items, and Return opens it, in behaviour tests with 0 issues
- [ ] Under 760 points the pane folds away and a click opens the meeting, in a width test from 520 to 1920 points at 100, 150 and 200 percent with 0 issues
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names each new shared part or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 003` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the page and the operator's answer
- [ ] `bash scripts/verify.sh 003` from the packet folder prints `RESULT: PASSED`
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
| Build | Pending | Starts when `verify.sh 030 build` pass |

### Deviations and findings

| Item | Note |
|------|------|
| None yet | Nothing to report |
<!-- /ANCHOR:log -->
