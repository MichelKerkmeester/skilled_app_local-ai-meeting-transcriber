---
title: "Acceptance Criteria: Meeting notes with an outline and the words behind a sentence"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived or superseded by a decision record."
trigger_phrases:
  - "meeting notes outline acceptance criteria"
importance_tier: "important"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/004-meeting-notes-outline"
    last_updated_at: "2026-12-26T06:55:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-004-meeting-notes-outline"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Meeting notes with an outline and the words behind a sentence

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/004-meeting-notes-outline`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the invented meeting at 1120 points, When the Notes tab opens, Then the three columns stand in this order | A layout test at 1120 points prints `issues 0` and the first picture is compared with the drawing | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-002 | REQ-002 | Given a note with six headings, When the reader scrolls or presses an entry, Then the chosen entry is the section at the top | Outline tests print `issues 0` | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-003 | REQ-003 | Given a note with a time, When it is pressed twice, Then the pane opens and closes and the mark goes | Proof tests and editor tests print `issues 0` | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-004 | REQ-004 | Given a time of 00:31, When the pane opens, Then the line at that time is chosen with its real speaker | Proof tests print `issues 0` | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-005 | REQ-005 | Given a measured meeting, When the pane draws, Then talk times equal the stored speech times | Page tests print `issues 0` | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-006 | REQ-006 | Given the new page, When each line of the loss list is tried, Then the feature is where the spec says | The page, editor and action suites print `issues 0` and the loss list in this spec is walked by hand | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-007 | REQ-007 | Given a stamped transcript and a model answer, When the summary is saved, Then only times where a line starts become links | `meeting-summary-client-tests.swift` prints `issues 0`, with a time where no line starts dropped | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-008 | REQ-008 | Given any window from 520 to 1920 points at 100, 150 or 200 percent, When the page draws, Then nothing is cut, overlaps or leaves the window | A layout sweep test over window widths 520 to 1920 at the three zoom steps prints `issues 0` and `convention_check.py app` prints `violations=0` | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-009 | REQ-009 | Given each case of the edge list, When the page draws, Then it shows the stated form | Tests of each case print `issues 0` | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-010 | REQ-010 | Given the keyboard or VoiceOver alone, When a person uses the page, Then every control is reached, named and worked | Accessibility and key routing tests print `issues 0`, then one pass with VoiceOver by hand | Unmet | - | - |
| AC-011 | REQ-011 | Given Reduce Motion is on, When the page changes, Then nothing slides or animates | A test of the motion choice prints `issues 0` | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-012 | REQ-012 | Given the numbers measured before the change, When the same steps run after it, Then none costs more | `performance-budget-tests.swift` and the window resize suite of the meeting page print `issues 0`, with the numbers before and after in the summary | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-013 | REQ-013 | Given the invented fixtures, When the picture run finishes, Then every listed state has a picture that was looked at | The picture run with `TRANSCRIBER_SCREENSHOT_RENDER` writes one picture per state from `meeting-page-state-shots.swift` | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-014 | REQ-014 | Given the built page, When the checkers run, Then they print zero violations | `check_catalog_anchors.py` and `check_playbook_scenarios.py` print `violations=0` and `check_changelog_shape.py` passes | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
| AC-015 | REQ-015 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 004` | Unmet | - | - |
| AC-016 | REQ-016 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | d3ab30d3ed31b0e4157475f4e8f0599d8bd19585 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Built and drawn. Repair 2 restored playing a chapter from the outline, quieted the times in the text, marked the whole sentence of an open time, took the lowest bar steps and repaired the shot fixture. Repair 3 put the outline heading, entries and page title on one left line with the drawn hairline beside the text, gave the note column its inset on both sides, set the faces, names, talk bars and times of the details pane and the turns of the proof pane on the lines of their headings, and stood Play at the trailing end of the proof title. Its tests are compiled and did not run. AC-010 waits for one pass with VoiceOver by hand, and AC-015 waits for a reviewer who did not build the page and for the answer of the operator on the live comparison.
<!-- /ANCHOR:closure -->
