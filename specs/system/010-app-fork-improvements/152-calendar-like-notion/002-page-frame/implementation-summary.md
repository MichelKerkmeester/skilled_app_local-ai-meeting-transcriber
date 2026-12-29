---
title: "Implementation Summary"
description: "The frame of the new Calendar page stands behind a preference that is off."
trigger_phrases:
  - "calendar page frame implementation summary"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/152-calendar-like-notion/002-page-frame"
    last_updated_at: "2026-12-29T09:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Built the frame, ran the named suites and both design checks"
    next_safe_action: "Start phases 003, 004, 005 and 007 from the seams"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-002-page-frame"
      parent_session_id: null
    completion_pct: 100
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
| **Spec Folder** | 002-page-frame |
| **Completed** | 2026-12-29 |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

An empty new Calendar page behind the stored choice `calendar.screen.enabled`, which is off and shown nowhere. It has the side nav as its rail, the column, the head row, the panel, the strip, grid and month slots, the seam types and a gate that drops every proposal.

| File | Change |
|---|---|
| `calendar-screen.swift`, `-head`, `-seams`, `-copy` | Created. Shell, head row, contracts and words |
| `calendar-screen-grid-view`, `-strip-view`, `-month-view`, `-column-view`, `-panel-view`, `-commit` | Created. Empty stubs, one per later phase |
| `dashboard-sidebar-presentation.swift`, `dashboard-root-view.swift` | A page can take the rail without touching the stored choice |
| `app-state.swift` | One flag read at start. Not in the file list of the spec |
| `theme.swift`, `token-catalog.swift`, `DESIGN.md`, `tokens.json` | Five event tint tokens and one proposed exception to the dot rule |
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Code and tests first, then a build with pictures, then the named suites on the last commit.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| The idle panel shows only where a whole week still fits beside it | A day column is never under 88 points, and a narrow window then keeps its week |
| A chosen item or the panel button opens the panel at any width | One click shows it |
| The column folds below a page of 1132 points | That is a 1200 point window less the rail |
| Pulling the side nav open on this page lasts for the visit only | The stored collapse choice of other pages stays |
| Only one of the two design rules changed | DESIGN.md holds no written rule about Calendar blocks without a plate |
| The panel reuses the present pane's stored width | It is the same remembered panel |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Suites `CalendarScreen`, `Calendar`, `Sidebar`, `DesignTokenExport`, `Convention`, `DesignSystem` at `5865b86ac` | 38 suites, 643 tests passed, run `runs/joined/joined-calframe-suites3` |
| `component-pages.py --check` and `check-readme-shape.py` | `issues 0` |
| Present Calendar pictures against the filed ones | 17 equal pixel for pixel. `calendar-zoom-200` has no filed picture |
| New page pictures at 1440 and 1024 points, 100 and 150 percent | Looked at. Dark only, since the app has no light appearance |
| Convention, catalog and playbook checkers and their unit tests | 0 violations, OK. `shellcheck` still warns on the untouched `scripts/app.sh` |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The full test suite and `PerformanceBudgetTests` did not run.
2. The app was not installed or run. No pointer, keyboard or VoiceOver try was made.
3. The areas are empty, so the month picker behind the title shows nothing yet.
<!-- /ANCHOR:limitations -->
