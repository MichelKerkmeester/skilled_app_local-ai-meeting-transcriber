---
title: "Decision Record: Phase 8: folders-in-one-list"
description: "Five rows this phase left open were superseded by phase 037-meetings-one-view, which made the Folders page the Meetings page and removed Desk, Cards and Timeline."
trigger_phrases:
  - "folders in one list decision record"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/008-folders-in-one-list"
    last_updated_at: "2026-12-28T05:53:00Z"
    last_updated_by: "paperwork-pass"
    recent_action: "Recorded the supersession by phase 037"
    next_safe_action: "No further action for the superseded rows"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "paperwork-pass-008"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
# Decision Record: Phase 8: folders-in-one-list

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->

---

<!-- ANCHOR:adr-001 -->
## ADR-001: AC-001, AC-006, AC-007, AC-010 and AC-022 are superseded by 037-meetings-one-view

### Metadata

| Field | Value |
|-------|-------|
| **Status** | Accepted |
| **Date** | 2026-12-27 |
| **Deciders** | The operator |

---

<!-- ANCHOR:adr-001-context -->
### Context

This phase built the Folders page as a page of its own, reached from the Meetings page and from the sidebar, with a Back way and an All folders entry. Phase 037-meetings-one-view made the Folders page the Meetings page. Its goal D1 says the back button and the All folders button go. Its spec REQ-012 removes Desk, Cards, Timeline and the by-date list. Its acceptance criteria AC-009 records that a stored Desk pick now decodes to the sort and the new page. The drawing folders-1 shows the old page with its own way in and out. In the current tree there is no Back button of this page and no Desk view to open a stored place in.

### Constraints

- A superseded row is not ticked. It names the phase that replaced it.
<!-- /ANCHOR:adr-001-context -->

---

<!-- ANCHOR:adr-001-decision -->
### Decision

**We chose**: Supersede AC-001, AC-006, AC-007, AC-010 and AC-022 in acceptance-criteria.md by 037-meetings-one-view, ADR-001 in the Waiver column. Tasks T007, T019 and T020 in tasks.md carry the same mark and stay unticked.

**How it works**: The tree, the preview and the guarded tick of this phase stand on the Meetings page in folders-page.swift. Phase 037 judges them with its own criteria, including the stored Desk pick in its AC-009.
<!-- /ANCHOR:adr-001-decision -->

---

<!-- ANCHOR:adr-001-alternatives -->
### Alternatives Considered

| Option | Pros | Cons | Score |
|--------|------|------|-------|
| **Superseded by 037-meetings-one-view** | Names the replacing phase for all five rows | The folders-1 drawing pair is never judged | 9/10 |
| Meet the rows on the new page | The tree suites pass | Back, All folders, Desk counts and the folders-1 drawing are gone | 3/10 |

**Why this one**: The page shape and the views the rows judge no longer stand in the app.
<!-- /ANCHOR:adr-001-alternatives -->

---

<!-- ANCHOR:adr-001-consequences -->
### Consequences

**What improves**:
- The criteria table shows why the five rows stay unticked

**What it costs**:
- The operator try of the old Folders page never happens. Mitigation: phase 037 asks for a try of the Meetings page

**Risks**:

| Risk | Impact | Mitigation |
|------|--------|------------|
| A way in was lost with the old page | M | Phase 037 keeps the side nav, the folder scope and a way back |
<!-- /ANCHOR:adr-001-consequences -->

---

<!-- ANCHOR:adr-001-five-checks -->
### Five Checks Evaluation

| # | Check | Result | Evidence |
|---|-------|--------|----------|
| 1 | **Necessary?** | PASS | Back, All folders and Desk are gone from the tree |
| 2 | **Beyond Local Maxima?** | PASS | Phase 037 judged the whole Meetings page |
| 3 | **Sufficient?** | PASS | Five rows name the replacing phase |
| 4 | **Fits Goal?** | PASS | The packet goal keeps every function with a place |
| 5 | **Open Horizons?** | PASS | A separate Folders page can return as a new phase |

**Checks Summary**: 5/5 PASS
<!-- /ANCHOR:adr-001-five-checks -->

---

<!-- ANCHOR:adr-001-impl -->
### Implementation

**What changes**:
- `acceptance-criteria.md`: AC-001, AC-006, AC-007, AC-010 and AC-022 Superseded, Waiver ADR-001
- `tasks.md`: T007, T019 and T020 marked superseded by 037-meetings-one-view and left unticked

**How to roll back**: Restore the separate Folders page with Back and All folders, then meet the five rows as written.
<!-- /ANCHOR:adr-001-impl -->
<!-- /ANCHOR:adr-001 -->
