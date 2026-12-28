---
title: "Acceptance Criteria: The menu over selected text, and text colours"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "notes-bubble-and-colours acceptance criteria"
  - "notes-bubble-and-colours closure gate"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/005-notes-bubble-and-colours"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the acceptance criteria for the child packet"
    next_safe_action: "Meet each criterion during the order"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-005"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: The menu over selected text, and text colours

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/149-ui-quality-loop/005-notes-bubble-and-colours`
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|-------|-----|---------------------|--------------|--------|--------|-------------|
| AC-001 | REQ-001 | Given selected text, Then the bubble is one row as wide as its content, Ask stays, and every item of bubble, Text and Dots menus has the hand and a named tooltip with shortcut | bubble tests pass and `verify_item.py notes` prints PASS | Unmet | - | - |
| AC-002 | REQ-002 | Given the four actions, Then they leave the bubble and its menus, their other places are checked and kept, and an unreachable action is named in the report before its dead code is removed | the report opens with actions nobody can reach and tests cover the rest | Unmet | - | - |
| AC-003 | REQ-003 | Given the new bubble height, Then it sits over the text correctly also at the page edge and pictures at 100 and 150 percent are drawn | pictures in `live/notes/round-1` | Unmet | - | - |
| AC-004 | REQ-004 | Given a text selection, Then the colour button opens Default, Gray and present colours with names, samples and check mark; colour applies to exact selection over blocks, keeps bold and links, Default removes and Undo is one step | colour, undo and round-trip tests pass | Unmet | - | - |
| AC-005 | REQ-005 | Given the block handle, slash menu and Actions panel, Then they use one shared colour list; Gray is one new `NotesTextColor` case on the secondary token and an older app version does not lose text | menu tests and older-version test pass | Unmet | - | - |
| AC-006 | REQ-006 | Given a block whose kind sets gray, Then Default names the reason such as gray in a quote, a chosen colour wins, and normal paragraph inks are named in the report without change | default reason test passes and report names ink values | Unmet | - | - |
| AC-007 | REQ-007 | Given every reader, Then rich text, PDF and HTML show the colour, plain outputs show plain words with no tag, search, chat, summaries, CLI and previews keep text whole, and a new AI summary does not lose colours without the present question | one test per reader passes and save round trip is byte for byte | Unmet | - | - |
| AC-008 | REQ-008 | Given every colour, Then contrast on the note background is at least 4.5 to 1 and VoiceOver reads a name | contrast test passes | Unmet | - | - |
| AC-009 | REQ-009 | Given the already-done outline work, Then it stays, and a whole-app scan repairs every stored Markdown mark in a title, list, menu, tooltip, notification, search row, export name or VoiceOver label with one test per place, and the finder flags `**`, `__`, backticks or leading `#` outside a code block or source editor | scan report, one test per place and finder check pass | Unmet | - | - |
| AC-010 | REQ-010 | Given the present code, Then the colour and reader tests fail first and pass after | the recorded run and tests | Unmet | - | - |
| AC-011 | REQ-011 | Given the pictures, Then bubble, colour menu, note with all colours and block menu at 100 and 150 percent are drawn and looked at | pictures and report | Unmet | - | - |
| AC-012 | REQ-012 | Given docs, Then component pages, catalog, playbook and changelog name the change and the report opens with unreachable actions | checkers print `violations=0` and report section stands | Unmet | - | - |
| AC-013 | REQ-013 | Given the order suites, Then they print `issues 0` | the recorded receipt run | Unmet | - | - |
| AC-014 | REQ-014 | Given a finished meeting in a narrow window or 150 percent at 1225 points, Then the page scrolls as one whole page with the whole note first and Details after it, covering opening, heading scroll, typing at end, suggestion card and proof pane, with the three named pictures | narrow note tests and `04-notes-narrow`, `04w-notes-narrow-740`, `05a-notes-150` | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

AC-001 to AC-014 are unmet until the order lands and its proofs stand.
<!-- /ANCHOR:closure -->
