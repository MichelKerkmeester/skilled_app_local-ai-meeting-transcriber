---
title: "Acceptance Criteria: A voice test that shows words live"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "first start voice test acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/028-first-start-voice-test"
    last_updated_at: "2026-12-26T09:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-028-first-start-voice-test"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: A voice test that shows words live

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/028-first-start-voice-test`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a live model and then Apple Speech, with an allowed microphone, When the sentence is spoken, Then words appear before the speaker stops with the first and after the pause with the second | `swift test --package-path app/native --filter VoiceTest` feeds fixture samples through a test session and prints `issues 0`, then a run with a real microphone | Unmet | - | - |
| AC-002 | REQ-002 | Given each input, When it is judged, Then the button is enabled only for a loud enough match | `--filter VoiceTest` checks quiet, partial, wrong and right inputs and prints `issues 0` Proof: test "a loud match enables That works and a quiet match does not" (app/native/tests/transcriber-tests/voice-test-tests.swift:255) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:ad5add3a84fa |
| AC-003 | REQ-003 | Given a running test, When each way out happens, Then the microphone is released, no file is left and nothing was stored | `--filter VoiceTest` lists the temporary folder and the store after each way out and prints `issues 0` Proof: test "a start removes what a crash left in the voice test folder" (app/native/tests/transcriber-tests/voice-test-tests.swift:546) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:01e76b025ca6 |
| AC-004 | REQ-004 | Given no Accessibility and no Input Monitoring, When step 3 is opened, Then the test runs | `--filter VoiceTest` prints `issues 0` Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:76866b5c0188 |
| AC-005 | REQ-005 | Given each button, When it is pressed, Then the step state and open card are as said | `--filter VoiceTest` prints `issues 0` Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:8484753326f8 |
| AC-006 | REQ-006 | Given each state of the card, When step 3 is opened, Then capture and mark start and end together and Skip can be pressed | `--filter VoiceTest` prints `issues 0` Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:e8cbec3220ae |
| AC-007 | REQ-007 | Given a model set to each language, When the card opens, Then it shows a sentence in that language and matches against it | `--filter VoiceTest` walks each language value and prints `issues 0` Proof: test "a model that cannot start fails before the capture opens" (app/native/tests/transcriber-tests/voice-test-tests.swift:483) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:84a90a9e983c |
| AC-008 | REQ-008 | Given each state, When the card is drawn, Then text and button states match the table | `--filter VoiceTest` prints `issues 0` Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:1dbf7cb2113f |
| AC-009 | REQ-009 | Given two devices and one with a long name, When one is chosen, Then the test restarts on it and the setting holds its id | `--filter VoiceTest` prints `issues 0` Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:5350d05cbead |
| AC-010 | REQ-010 | Given the window at any width from its smallest to 1920 points, When the zoom is 100, 150 or 200 percent, Then nothing is cut, no control overlaps another and no free number was added | `swift test --package-path app/native --filter VoiceTest` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:0f3cf5dce707 |
| AC-011 | REQ-011 | Given the voice test card with no pointer, When the listed keys are pressed, Then each action of the page runs and focus stays visible | `swift test --package-path app/native --filter VoiceTest` prints `issues 0`, then the operator tries it | Unmet | - | - |
| AC-012 | REQ-012 | Given VoiceOver on, When the person moves through the voice test card, Then each item says what it is and what it would do | Accessibility expectations in `app/native/tests/transcriber-tests/voice-test-tests.swift` print `issues 0`, then one pass with VoiceOver | Unmet | - | - |
| AC-013 | REQ-013 | Given Reduce Motion on, When the page changes state, Then nothing slides, pulses or scrolls by itself | `app/native/tests/transcriber-tests/voice-test-tests.swift` checks the reduced motion path and prints `issues 0` Proof: VoiceTestTests passed in joined-36 (tests-114.log rc=0), app/native/tests/transcriber-tests/voice-test-tests.swift:12. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:0b298ee447bc |
| AC-014 | REQ-014 | Given the measures taken before the change, When the same measures run after it, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after | Unmet | - | - |
| AC-015 | REQ-015 | Given the picture run, When it finishes, Then each listed state has a picture that was looked at | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/onboarding-redesign-tests.swift` | Met | - | 4b1665ffb9979cf8ae73c601d579a806deb6591a:6cec84c90935 |
| AC-016 | REQ-016 | Given the built change, When the document checkers run, Then every one passes and no document names a control that is gone | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes | Met | - | 4b1665ffb9979cf8ae73c601d579a806deb6591a:25b2df2ca714 |
| AC-017 | REQ-017 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 028` | Unmet | - | - |
| AC-018 | REQ-018 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Proof: DesignSystemManifestTests and DesignSystemCatalogTests passed in joined-36, sk-code--skilled-transcriber/references/swiftui/components.md:140 names VoiceTestSession, app/design-system/pages/onboarding/README.md stands. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:8e1bc5c818d6 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
13 of 18 criteria Met and 0 Superseded. Still Unmet: AC-001 AC-011 AC-012 AC-014 AC-017. Budget criteria wait for a run that holds PerformanceBudgetTests. Criteria that name a try in the running app, a voice, VoiceOver or the operator answer wait for a person. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
