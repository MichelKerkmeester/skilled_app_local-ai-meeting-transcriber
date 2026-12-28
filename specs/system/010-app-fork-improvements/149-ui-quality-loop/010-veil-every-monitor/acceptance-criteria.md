---
title: "Acceptance Criteria: The full screen meeting reminder covers every monitor"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "veil every monitor acceptance criteria"
  - "veil every monitor closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/010-veil-every-monitor"
    last_updated_at: "2026-12-28T13:55:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-010"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: The full screen meeting reminder covers every monitor

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/010-veil-every-monitor`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given displays in `NSScreen.screens`, Then one panel per display shows in the same turn, mirrored displays count once, every display has the same background and full working card fitted to its size, scale, portrait and small size | six display frame tests pass and `verify_item.py veil` prints PASS | Unmet | - | - |
| AC-002 | REQ-002 | Given the display set, Then a small owner type not more controller fields handles show, hide and covered frames, state stays one in AppState, capture mode shows on all, and action on any card or Escape closes all at once | shared state and close all tests pass | Unmet | - | - |
| AC-003 | REQ-003 | Given the set, Then exactly one panel holds the keyboard, the pointer one at start and the clicked one after, others never take it back, Tab, Escape and key gate work on it and Escape is handled once | key panel and Escape tests pass | Unmet | - | - |
| AC-004 | REQ-004 | Given covered windows and clicks, Then another display window keeps keyboard only without a veil, coverage uses ALL veil frames in named checks, and alert and password prompt keep keyboard | coverage and alert tests pass | Unmet | - | - |
| AC-005 | REQ-005 | Given display adds, removes, moves, resizes, key display gone, no screens for a moment and return while due, Then panels update cleanly, no veil stays behind and no crash occurs | display lifecycle tests pass | Unmet | - | - |
| AC-006 | REQ-006 | Given 1 and 6 panels, Then moving artwork runs only on the key panel, countdown on all, one sound, one VoiceOver announcement, one timer, and both CPU and drawing times stand in the report | cost tests pass and report shows 1 and 6 panel numbers | Unmet | - | - |
| AC-007 | REQ-007 | Given hide, Then views, monitors, observers and timers are freed, and six panels opened and closed 200 times leave nothing behind | leak count test passes | Unmet | - | - |
| AC-008 | REQ-008 | Given theme preview in Settings and connector theme tools, Then they do not change | present tests pass and diff shows no change there | Unmet | - | - |
| AC-009 | REQ-009 | Given tests, Then display frames are values and six invented displays need no real monitor, no test shows a window on the visible screen and all use the hidden route | test code read and suites pass | Unmet | - | - |
| AC-010 | REQ-010 | Given the present code, Then six frames, act on third closes all, one key panel, display added and removed, alert keyboard and dashboard coverage tests all fail first | failed-first run log | Unmet | - | - |
| AC-011 | REQ-011 | Given the sheet, Then six displays of different size and shape at the same moment at 100 and 150 percent stand in `live/veil/sheet.png` and are opened | sheet and report | Unmet | - | - |
| AC-012 | REQ-012 | Given docs, Then active display sentences in component page, layer page, feature catalog, playbook and Settings copy change to every display and changelog lines stand in the report | checkers print `violations=0` and report has Changelog | Unmet | - | - |
| AC-013 | REQ-013 | Given the order suites, Then they print `issues 0` | `MeetingNow|Veil|Overlay|MeetingNotification|SettingsWindow|DesignSystem|Convention` receipt run | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-013 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
