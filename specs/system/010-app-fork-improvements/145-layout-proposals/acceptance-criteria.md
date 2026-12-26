---
title: "Acceptance Criteria: Propose new layouts for every page of the app"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "layout proposals acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/145-layout-proposals"
    last_updated_at: "2026-12-25T22:00:00Z"
    last_updated_by: "scaffold"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-145-layout-proposals"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Propose new layouts for every page of the app

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/145-layout-proposals`
**Level:** 2
**Status:** Accepted
**Date:** 2026-12-25
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given one of the 18 pages, When the operator opens it on the live page, Then three different layouts stand there | `research/research.md` and the live page | Met | - | 2026-12-26 |
| AC-002 | REQ-002 | Given a proposal, When it is shown, Then its mock-up, its change and its reference with a link, or the words "own idea", stand together | Look at every mock-up on the live page | Met | - | 2026-12-26 |
| AC-003 | REQ-003 | Given three proposals, When the operator compares them, Then one is marked as recommended and says why | Live page | Met | - | 2026-12-26 |
| AC-004 | REQ-004 | Given the page and the packet, When their text and pictures are read, Then every name is invented and every picture is drawn | Read the source of the page and this packet | Met | - | 2026-12-26 |
| AC-005 | REQ-005 | Given a page on the live page, When the operator picks a layout, Then the pick is still there after a reload | A pick is saved and is there after a reload | Met | - | 2026-12-26 |
| AC-006 | REQ-006 | Given the picks, When the operator wants one built, Then a packet names its scope before any code changes | The packets stand in the parent map | Met | - | 2026-12-26 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes

The operator settled all 18 pages. Packet `146-layout-upgrades` holds the scope for building them.
<!-- /ANCHOR:closure -->
