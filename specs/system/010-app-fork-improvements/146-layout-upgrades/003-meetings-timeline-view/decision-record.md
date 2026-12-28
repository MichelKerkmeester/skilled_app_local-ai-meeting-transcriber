---
title: "Decision Record: Phase 3: meetings-timeline-view"
description: "The rows this phase left open were superseded by phase 037-meetings-one-view, which removed the Timeline view with Desk and Cards."
trigger_phrases:
  - "meetings timeline view decision record"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/003-meetings-timeline-view"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "paperwork-pass"
    recent_action: "Recorded the supersession by phase 037"
    next_safe_action: "No further action in this phase"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "paperwork-pass-003"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
# Decision Record: Phase 3: meetings-timeline-view

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->

---

<!-- ANCHOR:adr-001 -->
## ADR-001: The open rows are superseded by 037-meetings-one-view

### Metadata

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | 2026-12-27 |
| **Deciders** | The operator |

---

<!-- ANCHOR:adr-001-context -->
### Context

This phase built the Timeline view of the Meetings page. Phase 037-meetings-one-view removed Desk, Cards, Timeline and the list of all meetings by date. Its spec REQ-012 says the four views are gone with their switch and shortcuts. Its acceptance criteria AC-008 records that a search of the removed names finds nothing in the app sources. In the current tree meetings-timeline-view.swift and meetings-timeline-layout.swift no longer stand, and no Timeline test suite stands in the tests. The drawings meetings-6 and meetings-7 show a page that no longer stands.

### Constraints

- A superseded row is not ticked. It names the phase that replaced it.
<!-- /ANCHOR:adr-001-context -->

---

<!-- ANCHOR:adr-001-decision -->
### Decision

**We chose**: Supersede AC-001 to AC-010, AC-012, AC-015 and AC-016 in acceptance-criteria.md by 037-meetings-one-view, ADR-001 in the Waiver column. Tasks T003 to T008 and T012 to T014 in tasks.md carry the same mark and stay unticked. AC-011, AC-013 and AC-014 stay Met on their earlier evidence.

**How it works**: The new Meetings page stands in folders-page.swift under the week timeline of meetings-week-view.swift. Its criteria judge the functions the Timeline view carried.
<!-- /ANCHOR:adr-001-decision -->

---

<!-- ANCHOR:adr-001-alternatives -->
### Alternatives Considered

| Option | Pros | Cons | Score |
|--------|------|------|-------|
| **Superseded by 037-meetings-one-view** | Names the replacing phase and keeps the rows readable | The drawing pairs of meetings-6 and meetings-7 are never judged | 9/10 |
| Meet the rows on the new page | The suites of the new page pass | The rows judge a view switch, lanes and week rows that are gone | 3/10 |

**Why this one**: The view the rows judge no longer stands in the app.
<!-- /ANCHOR:adr-001-alternatives -->

---

<!-- ANCHOR:adr-001-consequences -->
### Consequences

**What improves**:
- The criteria table shows why the thirteen rows stay unticked

**What it costs**:
- The operator try of the Timeline view never happens. Mitigation: phase 037 asks for a try of the page that replaced it

**Risks**:

| Risk | Impact | Mitigation |
|------|--------|------------|
| A Timeline function was lost with the view | M | Phase 037 keeps a place for every function of the old page |
<!-- /ANCHOR:adr-001-consequences -->

---

<!-- ANCHOR:adr-001-five-checks -->
### Five Checks Evaluation

| # | Check | Result | Evidence |
|---|-------|--------|----------|
| 1 | **Necessary?** | PASS | The view files are gone from the tree |
| 2 | **Beyond Local Maxima?** | PASS | Phase 037 judged the whole Meetings page |
| 3 | **Sufficient?** | PASS | Thirteen rows name the replacing phase |
| 4 | **Fits Goal?** | PASS | The packet goal keeps every function with a place |
| 5 | **Open Horizons?** | PASS | A timeline view can return as a new phase |

**Checks Summary**: 5/5 PASS
<!-- /ANCHOR:adr-001-five-checks -->

---

<!-- ANCHOR:adr-001-impl -->
### Implementation

**What changes**:
- `acceptance-criteria.md`: AC-001 to AC-010, AC-012, AC-015 and AC-016 Superseded, Waiver ADR-001
- `tasks.md`: T003 to T008 and T012 to T014 marked superseded by 037-meetings-one-view and left unticked

**How to roll back**: Restore the Timeline view from this phase, then meet the rows as written.
<!-- /ANCHOR:adr-001-impl -->
<!-- /ANCHOR:adr-001 -->
