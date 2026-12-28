---
title: "Acceptance Criteria: The floating recording window can be hidden during a meeting"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "hide-recording-window acceptance criteria"
  - "hide-recording-window closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/009-hide-recording-window"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-009"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: The floating recording window can be hidden during a meeting

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/009-hide-recording-window`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given the dot form, Then it is a small round dark plate with red or amber mark, at least 24 points to hit, no text, wave or extra motion | dot tests and pictures pass | Unmet | - | - |
| AC-002 | REQ-002 | Given the card and line, Then a quiet Hide recording window icon button with tooltip sits on the card heading beside Open and on the line under pointer, Pause and Stop stay, and right-click offers Hide or Show on all forms | recorder tests pass and `verify_item.py hide` prints PASS | Unmet | - | - |
| AC-003 | REQ-003 | Given hiding, Then the dot stands on the same screen and anchor under the notch or the dragged place and can be dragged | anchor tests pass | Unmet | - | - |
| AC-004 | REQ-004 | Given a pointer over the dot, Then the card opens with the same delay and leaving returns to the dot; Keep shown brings the line back for the meeting; a click opens at once; a passing pointer does not | hover and click tests pass | Unmet | - | - |
| AC-005 | REQ-005 | Given the live transcript while hidden, Then it does not open from the dot and only the Show transcript button opens it | transcript tests pass | Unmet | - | - |
| AC-006 | REQ-006 | Given a warning, stop question or automatic countdown while hidden, Then the card or notice shows as today and returns to the dot, and the report names what was found and tested | warning tests pass and the report lists them | Unmet | - | - |
| AC-007 | REQ-007 | Given the Appearance Recording indicator group, Then During a meeting offers Show window (default) and Small dot, sets new meetings, acts at once during a meeting, and follows config key, CLI, search and Actions; menu bar and Command-K offer Hide or Show while recording | settings, CLI and menu tests pass | Unmet | - | - |
| AC-008 | REQ-008 | Given the wings style with hide on, Then the wings go and the dot stands under the notch, and no other indicator changes | notch tests pass | Unmet | - | - |
| AC-009 | REQ-009 | Given VoiceOver, keyboard, Reduce motion and pointer, Then the dot is a button Recording window, hidden with time value, keyboard reaches everything, no shrinking animation, hand on dot and buttons, arrow elsewhere, no focus steal and clicks pass outside the dot | accessibility, focus and hit tests pass | Unmet | - | - |
| AC-010 | REQ-010 | Given the present code, Then the six tests fail first and pass after | the recorded run and tests | Unmet | - | - |
| AC-011 | REQ-011 | Given the pictures sheet, Then all listed states at 100 and 150 percent are side by side in `live/hide/sheet.png` and opened | the sheet and report | Unmet | - | - |
| AC-012 | REQ-012 | Given docs, Then feature catalog, playbook, settings CLI, component pages and changelog lines follow | checkers print `violations=0` and the report has Changelog lines | Unmet | - | - |
| AC-013 | REQ-013 | Given the order suites, Then they print `issues 0` | the recorded receipt run | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-013 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
