---
title: "Acceptance Criteria: First start as one checklist of seven steps"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "first start checklist acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/027-first-start-checklist"
    last_updated_at: "2026-12-26T09:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-027-first-start-checklist"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: First start as one checklist of seven steps

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/027-first-start-checklist`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given each mix of done, skipped and open steps, When the page is drawn, Then rows, marks, count and bar match the state | `swift test --package-path app/native --filter SetupChecklist` prints `issues 0` Proof: test "a passed stored walk marks its checklist steps done" (app/native/tests/transcriber-tests/setup-checklist-tests.swift:132) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:836689855c65 |
| AC-002 | REQ-002 | Given each permission as not granted, When its button is pressed, Then the same request and guide run and the step turns done once granted | `--filter Onboarding` and `--filter AccessibilityPermissionGuide` print `issues 0`, then one run on a Mac with permissions reset | Unmet | - | - |
| AC-003 | REQ-003 | Given any step, When it is skipped and later opened, Then its card is the same as before and the count was right | `--filter SetupChecklist` prints `issues 0` Proof: SetupChecklistTests passed in joined-36 (tests-75.log rc=0), app/native/tests/transcriber-tests/setup-checklist-tests.swift:11. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:6504fb78a572 |
| AC-004 | REQ-004 | Given two done steps and a download, When Finish setup later is pressed, Then the app opens, the download continues and reopening shows the same two steps done | `--filter SetupChecklist` prints `issues 0` Proof: test "a finished setup hands the view the live settings and takes only done and skipped steps from progress" (app/native/tests/transcriber-tests/setup-checklist-tests.swift:362) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:a355d9ce58ab |
| AC-005 | REQ-005 | Given an existing user with own keys and models, When setup is opened and closed, Then the config is byte for byte the same | `--filter SetupChecklist` compares the full config before and after opening, browsing and closing and prints `issues 0` Proof: SetupChecklistTests passed in joined-36 (tests-75.log rc=0), app/native/tests/transcriber-tests/setup-checklist-tests.swift:11. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:04ea3dcf4b13 |
| AC-006 | REQ-006 | Given a version 5 progress file, When setup opens, Then name, use, model, key and passed steps are kept | `--filter OnboardingProgress` prints `issues 0` Proof: test "a version five walk resumes with its passed steps done on the checklist" (app/native/tests/transcriber-tests/onboarding-progress-tests.swift:108) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:db6639d3b021 |
| AC-007 | REQ-007 | Given each of the four use choices, When the list is drawn, Then it lists the steps of that use | `--filter SetupChecklist` prints `issues 0` Proof: test "everything lists the seven drawn steps in order" (app/native/tests/transcriber-tests/setup-checklist-tests.swift:38) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:664c48af9f17 |
| AC-008 | REQ-008 | Given a finished setup, When either entry is used, Then the page opens in its present state | `--filter SettingsSectionList` and `--filter SetupChecklist` print `issues 0` Proof: SettingsSectionListTests passed in joined-36 (tests-71.log rc=0), app/native/tests/transcriber-tests/settings-section-list-tests.swift:15; SetupChecklistTests passed in joined-36 (tests-75.log rc=0), app/native/tests/transcriber-tests/setup-checklist-tests.swift:11. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:4517d5ae751d |
| AC-009 | REQ-009 | Given a build without the voice test, When step 3 is opened with and without the key permissions, Then the practice runs or the step names what is missing and opens it | `--filter SetupChecklist` prints `issues 0` Proof: test "the practice step names the step that grants what it needs" (app/native/tests/transcriber-tests/setup-checklist-tests.swift:148) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:c8c79a17bf6b |
| AC-010 | REQ-010 | Given each failure, When the step is open, Then it says what failed and what to do | `--filter SetupChecklist` prints `issues 0` Proof: SetupChecklistTests passed in joined-36 (tests-75.log rc=0), app/native/tests/transcriber-tests/setup-checklist-tests.swift:11. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:431cb3e8d363 |
| AC-011 | REQ-011 | Given the window at any width from its smallest to 1920 points, When the zoom is 100, 150 or 200 percent, Then nothing is cut, no control overlaps another and no free number was added | `swift test --package-path app/native --filter SetupChecklist` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` Proof: SetupChecklistTests passed in joined-36 (tests-75.log rc=0), app/native/tests/transcriber-tests/setup-checklist-tests.swift:11. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:fed6bfe9579a |
| AC-012 | REQ-012 | Given the setup page with no pointer, When the listed keys are pressed, Then each action of the page runs and focus stays visible | `swift test --package-path app/native --filter SetupChecklist` prints `issues 0`, then the operator tries it | Unmet | - | - |
| AC-013 | REQ-013 | Given VoiceOver on, When the person moves through the setup page, Then each item says what it is and what it would do | Accessibility expectations in `app/native/tests/transcriber-tests/setup-checklist-tests.swift` print `issues 0`, then one pass with VoiceOver | Unmet | - | - |
| AC-014 | REQ-014 | Given Reduce Motion on, When the page changes state, Then nothing slides, pulses or scrolls by itself | `app/native/tests/transcriber-tests/setup-checklist-tests.swift` checks the reduced motion path and prints `issues 0` Proof: test "a card opens without movement when Reduce Motion is on" (app/native/tests/transcriber-tests/setup-checklist-tests.swift:317) passed in joined-36. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:90dcd6675ef6 |
| AC-015 | REQ-015 | Given the measures taken before the change, When the same measures run after it, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after | Unmet | - | - |
| AC-016 | REQ-016 | Given the picture run, When it finishes, Then each listed state has a picture that was looked at | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/onboarding-redesign-tests.swift` | Met | - | 766d207111197fd0c3d3b7281ad30659f623ea48:e731d0cff8fa |
| AC-017 | REQ-017 | Given the built change, When the document checkers run, Then every one passes and no document names a control that is gone | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes | Met | - | 766d207111197fd0c3d3b7281ad30659f623ea48:275bb739b553 |
| AC-018 | REQ-018 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 027` | Unmet | - | - |
| AC-019 | REQ-019 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Proof: DesignSystemManifestTests and DesignSystemCatalogTests passed in joined-36, sk-code--skilled-transcriber/references/swiftui/components.md:135 names SetupChecklistLogic, app/design-system/pages/onboarding/README.md stands. | Met | - | 8660112a9f835e7cfaaa2c39102b5dc5990c6f8b:5e7f35d7593b |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
14 of 19 criteria Met and 0 Superseded. Still Unmet: AC-002 AC-012 AC-013 AC-015 AC-018. Budget criteria wait for a run that holds PerformanceBudgetTests. Criteria that name a try in the running app, a voice, VoiceOver or the operator answer wait for a person. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
