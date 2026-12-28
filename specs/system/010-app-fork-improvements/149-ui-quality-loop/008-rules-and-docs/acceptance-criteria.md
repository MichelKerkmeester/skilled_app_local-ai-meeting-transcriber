---
title: "Acceptance Criteria: Move the seven rules into the design system and the code skill"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "rules-and-docs acceptance criteria"
  - "rules-and-docs closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/008-rules-and-docs"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-008"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Move the seven rules into the design system and the code skill

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/008-rules-and-docs`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given DESIGN.md, Then all seven rules stand with their names, rule 7 inks per kind and a guarding check each | `verify_item.py rules-and-docs` prints PASS and `grep` finds each rule including "Gray is for what you may skip" | Unmet | - | - |
| AC-002 | REQ-002 | Given the code skill, Then all seven rules stand with pointers to shared parts and checks, including rule 7 gray and stored Markdown marks | `verify_item.py rules-and-docs` prints PASS | Unmet | - | - |
| AC-003 | REQ-003 | Given the design system pages, Then every new or changed shared part of version 3 has a component page with picture, properties, tokens and uses | component page and design system checks print `issues 0` | Unmet | - | - |
| AC-004 | REQ-004 | Given catalog, playbook, code skill, README and pictures, Then they describe the final head and a changed promise names its behaviour | catalog and playbook checkers print `violations=0` and pictures are read | Unmet | - | - |
| AC-005 | REQ-005 | Given `THIRD-PARTY-NOTICES`, Then it names the open Untitled UI library MIT at `1d8cefc` and no paid part | `grep "Untitled UI" THIRD-PARTY-NOTICES` prints the line | Unmet | - | - |
| AC-006 | REQ-006 | Given all document and picture checkers, Then each prints `violations=0` or `issues 0` and strict validation passes | checker outputs and `validate.sh --recursive --strict` | Unmet | - | - |
| AC-007 | REQ-007 | Given the code skill changelog and app changelog, Then v0.1.7.0 has its entry and v0.1.1.0 has short player-facing lines | skill router test passes and `app/changelog/v0.1.1.0.md` names the lines | Unmet | - | - |
| AC-008 | REQ-008 | Given the lane notes, Then they point to DESIGN.md and hold no second rule text | the lane notes point to DESIGN.md | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-008 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
