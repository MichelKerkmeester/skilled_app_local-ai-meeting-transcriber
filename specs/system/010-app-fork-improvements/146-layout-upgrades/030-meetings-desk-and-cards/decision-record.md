---
title: "Decision Record: Phase 30: meetings-desk-and-cards"
description: "The decision that supersedes the Desk and Cards criteria of this phase."
trigger_phrases:
  - "030-meetings-desk-and-cards operator decisions"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/030-meetings-desk-and-cards"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "papb-paperwork"
    recent_action: "Recorded the superseding decision for the Desk and Cards criteria"
    next_safe_action: "Read the record with 037-meetings-one-view/goal.md"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-papb"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
# Decision Record: Phase 30: meetings-desk-and-cards

<!-- SPECKIT_TEMPLATE_SOURCE: decision-record | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

---

<!-- ANCHOR:adr-001 -->
## ADR-001: Meetings has one view, so Desk and Cards go

### Context

Phase 030 built Desk and Cards as views of the Meetings page. On 27 December 2026 the operator decision in 037-meetings-one-view replaced them. Its goal states that Desk, Cards, Timeline and the list of all meetings by date go, and that no function of theirs is lost. No Desk or Cards view stands in the sources today.

### Decision

The Desk and Cards criteria of this phase are Superseded by ADR-001. Phase 037-meetings-one-view carries their functions. Criteria that name a surviving function, such as tolerant decoding and ticking a task with a guarded save, stay Met on their own proof in the current tree and in the joined runs.

### Consequences

Each superseded row in acceptance-criteria.md names ADR-001 and 037-meetings-one-view in its Waiver cell. The Desk and Cards source files and their pictures have no reader, so no new proof can be gathered for them.
<!-- /ANCHOR:adr-001 -->
