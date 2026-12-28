---
title: "Decision Record: Phase 2: meetings-day-timeline"
description: "The rows this phase left open were superseded by phase 037-meetings-one-view, which replaced the Desk page and its day strip with one Meetings page."
trigger_phrases:
  - "meetings day timeline decision record"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/002-meetings-day-timeline"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "paperwork-pass"
    recent_action: "Recorded the supersession by phase 037"
    next_safe_action: "No further action in this phase"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "paperwork-pass-002"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
# Decision Record: Phase 2: meetings-day-timeline

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->

---

<!-- ANCHOR:adr-001 -->
## ADR-001: AC-005, AC-007 and AC-015 are superseded by 037-meetings-one-view

### Metadata

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | 2026-12-27 |
| **Deciders** | The operator |

---

<!-- ANCHOR:adr-001-context -->
### Context

This phase built the draggable day strip on the Desk page. Phase 037-meetings-one-view replaced that page with one Meetings page. Its goal says the Folders page is the Meetings page and the week timeline always stands. Its acceptance criteria AC-008 records that Desk, Cards and Timeline find nothing in the app sources. The pull edge with two rows, one row and folded, the stored row count and the Desk drawings meetings-1, meetings-2, meetings-3 and meetings-5 have no place on the new page. In the current tree meetings_today_rows no longer stands in models.swift and TodayBandPageTests no longer stands in the tests.

### Constraints

- A superseded row is not ticked. It names the phase that replaced it.
<!-- /ANCHOR:adr-001-context -->

---

<!-- ANCHOR:adr-001-decision -->
### Decision

**We chose**: Supersede AC-005, AC-007 and AC-015 in acceptance-criteria.md by 037-meetings-one-view, ADR-001 in the Waiver column. Tasks T013 and T014 in tasks.md carry the same mark and stay unticked.

**How it works**: The week strip of the new page folds by its button and stands in meetings-week-view.swift. The functions the strip carried stand on the new page and are judged by the criteria of phase 037.
<!-- /ANCHOR:adr-001-decision -->

---

<!-- ANCHOR:adr-001-alternatives -->
### Alternatives Considered

| Option | Pros | Cons | Score |
|--------|------|------|-------|
| **Superseded by 037-meetings-one-view** | Names the replacing phase and keeps the row readable | The pull edge try by the operator never happens | 9/10 |
| Meet the rows on the new page | The suites of the new page pass | The rows judge two rows, one row and the Desk drawings, which are gone | 3/10 |

**Why this one**: The thing the rows judge no longer stands in the app.
<!-- /ANCHOR:adr-001-alternatives -->

---

<!-- ANCHOR:adr-001-consequences -->
### Consequences

**What improves**:
- The criteria table shows why the three rows stay unticked

**What it costs**:
- The operator pull of the old edge is never tried. Mitigation: the fold of the week has its own criteria in phase 037

**Risks**:

| Risk | Impact | Mitigation |
|------|--------|------------|
| A row function was lost with the strip | M | Phase 037 keeps a place for every function of the old page |
<!-- /ANCHOR:adr-001-consequences -->

---

<!-- ANCHOR:adr-001-five-checks -->
### Five Checks Evaluation

| # | Check | Result | Evidence |
|---|-------|--------|----------|
| 1 | **Necessary?** | PASS | The strip and the Desk page are gone from the tree |
| 2 | **Beyond Local Maxima?** | PASS | Phase 037 judged the whole Meetings page |
| 3 | **Sufficient?** | PASS | Three rows name the replacing phase |
| 4 | **Fits Goal?** | PASS | The packet goal keeps every function with a place |
| 5 | **Open Horizons?** | PASS | The week fold can gain stops in a later phase |

**Checks Summary**: 5/5 PASS
<!-- /ANCHOR:adr-001-five-checks -->

---

<!-- ANCHOR:adr-001-impl -->
### Implementation

**What changes**:
- `acceptance-criteria.md`: AC-005, AC-007 and AC-015 Superseded, Waiver ADR-001
- `tasks.md`: T013 and T014 marked superseded by 037-meetings-one-view and left unticked

**How to roll back**: Restore the Desk page and the day strip from phase 030, then meet the three rows as written.
<!-- /ANCHOR:adr-001-impl -->
<!-- /ANCHOR:adr-001 -->
