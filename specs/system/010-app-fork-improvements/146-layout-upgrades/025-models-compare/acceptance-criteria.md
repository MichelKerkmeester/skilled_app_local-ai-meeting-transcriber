---
title: "Acceptance Criteria: Compare two models on one minute of your own recording"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "models compare acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/025-models-compare"
    last_updated_at: "2026-12-26T09:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-025-models-compare"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Compare two models on one minute of your own recording

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/025-models-compare`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a meeting with a recording and notes, When two models run, one fails and one run is cancelled, Then the store, the config and the recording are unchanged and no temporary file is left | `swift test --package-path app/native --filter ModelsCompare` hashes a fixture store and config before and after and lists the temporary folder, and prints `issues 0` Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:4481a584bd06 |
| AC-002 | REQ-002 | Given two different backends, When Compare runs, Then the two inference spans do not overlap | `--filter ModelsCompare` records load and inference times with a test transcriber and prints `issues 0` Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:3d6b1eb61eb3 |
| AC-003 | REQ-003 | Given each of these activities, When a comparison is asked for or running, Then it does not start or it stops and dictation then works with the stored model | `--filter ModelsCompare` drives each case and prints `issues 0` Proof: test "a meeting start stops a running comparison through the controller" (app/native/tests/transcriber-tests/models-compare-tests.swift:204) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:a51892f35446 |
| AC-004 | REQ-004 | Given a connected Mistral key, When the two menus open, Then only downloaded models on this Mac that can transcribe meetings are listed | `--filter ModelsCompare` asserts the offered list holds no hosted model and prints `issues 0` Proof: test "the offered list holds downloaded local models and no hosted model" (app/native/tests/transcriber-tests/models-compare-tests.swift:121) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:d578f4a70277 |
| AC-005 | REQ-005 | Given both columns finished, When each button is pressed, Then only the Meetings model changes on Use and none on Keep | `--filter ModelsCompare` compares stored keys and prints `issues 0` Proof: test "Use for meetings sets the final model only and Keep changes nothing" (app/native/tests/transcriber-tests/models-compare-tests.swift:773) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:c8c86226f9fd |
| AC-006 | REQ-006 | Given two texts with a changed, an added and a missing word, When they are aligned, Then exactly those words are marked | `--filter ModelsCompare` checks the alignment on fixed texts and prints `issues 0` Proof: test "a changed, an added and a missing word are marked in both columns" (app/native/tests/transcriber-tests/models-compare-tests.swift:27) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:b8ba6a7fa5b3 |
| AC-007 | REQ-007 | Given recordings of 40 seconds, one with three silent minutes first and one of 1 hour, When the view opens and "Other minute" is pressed, Then the clip holds speech and the label names its real start and length | `--filter ModelsCompare` prints `issues 0` Proof: test "the first minute with speech starts after three silent minutes" (app/native/tests/transcriber-tests/models-compare-tests.swift:95) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:84436e6e8909 |
| AC-008 | REQ-008 | Given two texts where one lacks a dictionary name, When they are aligned, Then the count is right, the name is marked in the text that has it and no text says wrong or right | `--filter ModelsCompare` checks count and name marks on fixed texts and a fixed dictionary and prints `issues 0` Proof: test "a dictionary name one text has is marked as such and never judged" (app/native/tests/transcriber-tests/models-compare-tests.swift:59) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:5fff939003b8 |
| AC-009 | REQ-009 | Given each missing case, When the view opens, Then it names the case and no button starts a run | `--filter ModelsCompare` prints `issues 0` Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:fad8e74b8232 |
| AC-010 | REQ-010 | Given a slow and a failing test model, When the run goes on, Then each column says its state and a time only when it finished | `--filter ModelsCompare` prints `issues 0` Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:31caa3762176 |
| AC-011 | REQ-011 | Given the window at any width from its smallest to 1920 points, When the zoom is 100, 150 or 200 percent, Then nothing is cut, no control overlaps another and no free number was added | `swift test --package-path app/native --filter ModelsCompare` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:c2da455564c7 |
| AC-012 | REQ-012 | Given the comparison page with no pointer, When the listed keys are pressed, Then each action of the page runs and focus stays visible | `swift test --package-path app/native --filter ModelsCompare` prints `issues 0`, then the operator tries it | Unmet | - | - |
| AC-013 | REQ-013 | Given VoiceOver on, When the person moves through the comparison page, Then each item says what it is and what it would do | Accessibility expectations in `app/native/tests/transcriber-tests/models-compare-tests.swift` print `issues 0`, then one pass with VoiceOver | Unmet | - | - |
| AC-014 | REQ-014 | Given Reduce Motion on, When the page changes state, Then nothing slides, pulses or scrolls by itself | `app/native/tests/transcriber-tests/models-compare-tests.swift` checks the reduced motion path and prints `issues 0` Proof: ModelsCompareTests passed in joined-36 (tests-80.log rc=0), app/native/tests/transcriber-tests/models-compare-tests.swift:16. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:0687b21a3bfd |
| AC-015 | REQ-015 | Given the measures taken before the change, When the same measures run after it, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after | Unmet | - | - |
| AC-016 | REQ-016 | Given the picture run, When it finishes, Then each listed state has a picture that was looked at | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/models-state-shots.swift` | Met | - | c65883b5764e8807f0fa3af105619f804c68afc2:44cfc898eddb |
| AC-017 | REQ-017 | Given the built change, When the document checkers run, Then every one passes and no document names a control that is gone | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:2ac25409348e |
| AC-018 | REQ-018 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 025` | Unmet | - | - |
| AC-019 | REQ-019 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Proof: DesignSystemManifestTests and DesignSystemCatalogTests passed in joined-36, sk-code--skilled-transcriber/references/swiftui/components.md:239 names ModelsCompareView, app/design-system/pages/models/README.md stands. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:d27570580530 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
15 of 19 criteria Met and 0 Superseded. Still Unmet: AC-012 AC-013 AC-015 AC-018. Budget criteria wait for a run that holds PerformanceBudgetTests. Criteria that name a try in the running app, a voice, VoiceOver or the operator answer wait for a person. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
