---
title: "Acceptance Criteria: Models arranged by the four jobs they do"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "models jobs acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/024-models-jobs"
    last_updated_at: "2026-12-26T09:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-024-models-jobs"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Models arranged by the four jobs they do

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/024-models-jobs`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a config with a different model per job, When Models opens, Then each card names its own stored model and only Meetings is open | `swift test --package-path app/native --filter ModelsJobs` prints `issues 0` | Unmet | - | - |
| AC-002 | REQ-002 | Given each job and each choice, When Use is pressed, Then only the keys of that job differ and the line was true | `--filter ModelsJobs` compares every other stored key before and after and prints `issues 0` | Unmet | - | - |
| AC-003 | REQ-003 | Given Apple Speech or Nemotron as live captions that writes the final transcript, When the Meetings card is open, Then no Use button can change a model that would not be used | `--filter ModelsJobs` prints `issues 0` | Unmet | - | - |
| AC-004 | REQ-004 | Given a model in each state, When its button is pressed, Then the same controller action runs as today and the same question is asked | `--filter Models` prints `issues 0` | Unmet | - | - |
| AC-005 | REQ-005 | Given 0, 4 and 5 runs, short runs and 60 runs, When the speed is asked for, Then nothing shows below the limit, short runs do not count and only the last 50 are used | `swift test --package-path app/native --filter ModelScores` feeds run lists to the store and prints `issues 0` | Unmet | - | - |
| AC-006 | REQ-006 | Given every record and every catalog model, When rows and panes are drawn, Then each accuracy on screen comes from one full record | `--filter ModelScores` walks every record, checks each field and that the model exists in the catalog and prints `issues 0` | Unmet | - | - |
| AC-007 | REQ-007 | Given models with records from two test sets and variants without a record, When the card is drawn, Then only the reference set draws bars and a variant never borrows a figure | `--filter ModelScores` asserts that each drawn value follows from a run list or a record and prints `issues 0` | Unmet | - | - |
| AC-008 | REQ-008 | Given the full catalog, When All models is opened, Then every entry of the present page is there | `--filter ModelsJobs` compares the reachable entries with the present list and prints `issues 0` | Unmet | - | - |
| AC-009 | REQ-009 | Given an 80 character name and a job with no model, When the card opens, Then nothing is cut off and the empty card has its button | `--filter ModelsJobs` prints `issues 0` | Unmet | - | - |
| AC-010 | REQ-010 | Given the window at any width from its smallest to 1920 points, When the zoom is 100, 150 or 200 percent, Then nothing is cut, no control overlaps another and no free number was added | `swift test --package-path app/native --filter Models` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` | Unmet | - | - |
| AC-011 | REQ-011 | Given the Models section with no pointer, When the listed keys are pressed, Then each action of the page runs and focus stays visible | `swift test --package-path app/native --filter Models` prints `issues 0`, then the operator tries it | Unmet | - | - |
| AC-012 | REQ-012 | Given VoiceOver on, When the person moves through the Models section, Then each item says what it is and what it would do | Accessibility expectations in `app/native/tests/transcriber-tests/models-jobs-tests.swift` print `issues 0`, then one pass with VoiceOver | Unmet | - | - |
| AC-013 | REQ-013 | Given Reduce Motion on, When the page changes state, Then nothing slides, pulses or scrolls by itself | `app/native/tests/transcriber-tests/models-jobs-tests.swift` checks the reduced motion path and prints `issues 0` | Unmet | - | - |
| AC-014 | REQ-014 | Given the measures taken before the change, When the same measures run after it, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after | Unmet | - | - |
| AC-015 | REQ-015 | Given the picture run, When it finishes, Then each listed state has a picture that was looked at | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/models-state-shots.swift` | Met | - | 7cf15feb0f5dac71f1742722ca1ced1a2ad67b15 |
| AC-016 | REQ-016 | Given the built change, When the document checkers run, Then every one passes and no document names a control that is gone | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes | Unmet | - | - |
| AC-017 | REQ-017 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 024` | Unmet | - | - |
| AC-018 | REQ-018 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

The page is built and drawn in code. Repair round 1 redrew every listed state at 1120 points and looked at each picture beside its drawing, so AC-015 is Met at the commit its Verified-At names. Every other criterion that rests on a test run stays Unmet until the main session runs the suites on the joined version, because the tests did not run in this phase. The independent reviewer judgment, the operator answer and the operator tries stand open as well.
<!-- /ANCHOR:closure -->
