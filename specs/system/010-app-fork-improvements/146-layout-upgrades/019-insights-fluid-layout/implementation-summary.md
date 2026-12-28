---
title: "Implementation Summary"
description: "Built. Insights packs into one, two or three columns from the content width."
trigger_phrases:
  - "insights fluid layout implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/019-insights-fluid-layout"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "claude-session"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Named pictures, width sweep rerun, budget rerun and drawing review stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-019-insights-fluid-layout"
      parent_session_id: null
    completion_pct: 75
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 019-insights-fluid-layout |
| **Completed** | Built and drawn. Open: the named width and scale pictures (AC-003, AC-004, AC-005, AC-008, T001, T002, T007), the budget rerun (AC-011) and the drawing review with operator answer (AC-013, T011) |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The page packs into one, two or three columns from the content width. Under a page of 900 points there is one column. From there the count is the fluid column rule with a column of 360 points, at most three, and three start at a content of 1112 points. The content stays inside the centred wide column and the page bar stands on the same edges through its new inset. Daily activity takes two of three columns. The wide cards take the row. A row that cannot be filled shares its width among its cards through the same flow layout, so a column change moves cards without rebuilding them and starts no entrance again. The ranking details stop at the reading column. Calendar cells grow in from the named `cellEntranceScale` at sixty percent. The drop mark keeps the neutral accent. No card content changed.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built on the finished phase 018 branch in five commits: the named entrance scale and page bar inset, the fluid columns with spans and tests, the design system and catalogue records, a comment repair and this record. Run `r019-1` built the code commit with exit 0 and drew fifteen pictures with 0 issues. Runs `r019-2` and `r019-4` rebuilt the later commits with exit 0 and redrew the drawings pixel identical. Drawing round 3 names run `r019-4` and prints two faults, the reviewer and the operator. The suites did not run under code first, so no criterion that rests on a test is marked met except the document checker, which ran here.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The column stays at 1240 | It is the shared wide column and the approved 1920 drawing shows it |
| Three columns start where the column rule gives them | One rule serves every width without a second number |
| Three columns at most | Cards grow too thin or too many beyond that |
| One column under 900 | It is the rule of today |
| The column rule passes the page grid card gap of 16 points | Three columns then start at a content of 1112 points, as the goal states, while the cards stand 12 points apart |
| The ranking list keeps the side panel length | A side column cannot hold the drawing names whole beside the least meter at the ranking width, as phase 018 settled |
| The story chart keeps its story plot step | The card content stays as phase 018 built it. Daily activity keeps the narrow plot step |
| The page bar takes the content column inset | The title and controls share the card edges at every width, as the column rule asks |
| No card entrance animation was added | A column change keeps card identity in the one flow layout, so no entrance starts again. Calendar cells keep their sixty percent start under a named metric |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Build run `r019-1` | Exit 0 at the code commit. The compile log holds no error |
| Pictures at 520, 760, 1000, 1440, 1920, 2560 and 5120, at 150 and 200 percent, both drawings and the component galleries | Drawn with 0 issues and opened beside the approved drawings |
| Convention checker | `violations=0` |
| Catalogue anchors and playbook scenarios | 0 violations |
| Suites and budget | Not run under code first. Before numbers stand in `runs/002/base/PerformanceBudgetTests.log`: go to Meetings 1039.3, scroll 192.6 |
| Drawing check round 3 | Sheet drawn at the final commit, eight differences proposed. Two faults stay open, the reviewer and the operator |
<!-- /ANCHOR:verification -->

---

Paperwork pass, 2026-12-28: InsightsLayoutTests, InsightsCardLayoutTests and InsightsBklitChartTests passed in joined-36. WindowResizePageWidthsTests failed in joined-36-speed on the Insights card width test (window-resize-page-widths-tests.swift:87 in that run), so the width sweep T007 stays open. The named pictures for 520, 1000, 1920 and the two scales do not stand in app/design-system/pages/insights/screenshots/ under the names AC-003 to AC-008 ask for. `drawing-check.py check 019 build` fails: no live picture for insights-4 and insights-5 in the last round, no reviewer session for the last round, and the app changed after the run commit.

Strict validation, paperwork pass 2026-12-28: `validate.sh --strict --quiet` prints RESULT: PASSED after repair-derived.

<!-- ANCHOR:limitations -->
## Known Limitations

1. The suites, the budget and the operator tries in the running app stay open for the joined run and the review.
2. The filed Insights screens at 1225 points keep two columns. Their page bar stands 4 points in from the new inset, so those pictures want a retake when the main session files them again.
3. The drawing check cannot pass until a reviewer who did not build the page judges the pairs and the operator answers.
<!-- /ANCHOR:limitations -->

---
