---
title: "Acceptance Criteria: Dock chat beside a meeting with a suggestion that waits in the note"
description: "The criteria this packet must satisfy before it may be closed, each one met or else waived or superseded by a decision record."
trigger_phrases:
  - "chat beside a meeting acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/021-chat-beside-a-meeting"
    last_updated_at: "2026-12-26T08:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-021-chat-beside-a-meeting"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Dock chat beside a meeting with a suggestion that waits in the note

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/021-chat-beside-a-meeting`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a stored meeting, When each entry is used, Then Ask and Command-J open the column and the menu entry opens the window | swift test --package-path app/native --filter ChatBesideMeetingTests passes the route cases Proof: test "Ask and Command-J open the column on a finished meeting with room" (app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:68) passed in joined-36. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:e23a1410f654 |
| AC-002 | REQ-002 | Given an answer with one source, When the column draws, Then the parts stand in that order | swift test --package-path app/native --filter ChatBesideMeetingTests passes the order cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:900eebcb03d5 |
| AC-003 | REQ-003 | Given a meeting never asked about, When the column opens, Then no old chat of another meeting is shown | swift test --package-path app/native --filter ChatBesideMeetingTests passes the empty cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:60c7a3290cd0 |
| AC-004 | REQ-004 | Given a finished answer, When Into a note is pressed twice, Then one suggestion exists and the note text is the same as before | swift test --package-path app/native --filter ChatBesideMeetingTests passes the create cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:0914f2dee708 |
| AC-005 | REQ-005 | Given a pending suggestion, When notes are copied or exported, Then the line is absent | swift test --package-path app/native --filter ChatBesideMeetingTests passes the card cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:196f892eed1a |
| AC-006 | REQ-006 | Given a pending suggestion, When Keep or Discard is pressed, Then the note and the card are as described | swift test --package-path app/native --filter ChatBesideMeetingTests passes the keep and discard cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:f5d2f5f78693 |
| AC-007 | REQ-007 | Given a pending suggestion, When the app restarts, Then the card is back | swift test --package-path app/native --filter ChatBesideMeetingTests passes the storage cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:3582bb268104 |
| AC-008 | REQ-008 | Given any window width and zoom step, When the column is open, Then the note keeps its least width and Send stays visible | swift test --package-path app/native --filter ChatBesideMeetingTests sweeps the widths and zoom steps Proof: test "The column takes the side panel upper bound while the note keeps its least width" (app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:93) passed in joined-36. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:9da48db4c6a2 |
| AC-009 | REQ-009 | Given a draft in the column, When Open in Chat is pressed, Then the page shows the chat and the draft | swift test --package-path app/native --filter ChatBesideMeetingTests passes the handover cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:b70e36c22138 |
| AC-010 | REQ-010 | Given answers with zero, one and three meetings, When the actions draw, Then the button behaves as described | swift test --package-path app/native --filter ChatBesideMeetingTests passes the meeting choice cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:f1ce2fecc427 |
| AC-011 | REQ-011 | Given five suggestions, When the note draws, Then all five can be reached by scrolling | swift test --package-path app/native --filter ChatBesideMeetingTests passes the many cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:0b678ac8c322 |
| AC-012 | REQ-012 | Given a running recording, When Command-J is pressed, Then the floating panel opens | swift test --package-path app/native --filter ChatBesideMeetingTests passes the live case Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:45cef663a289 |
| AC-013 | REQ-013 | Given the chat beside a meeting, When only the keyboard is used, Then every control is reached and does what a click does | swift test --package-path app/native --filter ChatBesideMeetingTests passes the keyboard cases Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:085b0fab82fb |
| AC-014 | REQ-014 | Given VoiceOver, When the chat beside a meeting is read, Then each control and state has a spoken name | swift test --package-path app/native --filter ChatBesideMeetingTests passes the accessibility cases | Unmet | - | - |
| AC-015 | REQ-015 | Given Reduce Motion, When a state changes, Then nothing moves on its own | swift test --package-path app/native --filter ChatBesideMeetingTests passes the Reduce Motion case Proof: ChatBesideMeetingTests passed in joined-36 (tests-54.log rc=0), app/native/tests/transcriber-tests/chat-beside-meeting-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:7877ad8ba9f9 |
| AC-016 | REQ-016 | Given the numbers measured before the change, When they are measured after it, Then no budget fails | swift test --package-path app/native --filter PerformanceBudgetTests passes and prints the numbers | Unmet | - | - |
| AC-017 | REQ-017 | Given the picture run, When it finishes, Then every named state has a picture that was looked at | TRANSCRIBER_SCREENSHOT_RENDER=1 TRANSCRIBER_SCREENSHOT_ROOT=<folder outside the tree> swift test --package-path app/native --filter ScreenshotReferenceRenderTests writes one picture per state Proof: app/design-system/pages/meetings/screenshots/01c-meetings-chat-panel.png stands, with 01c-meetings-chat-panel-expanded.png beside it. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:8a571f110fb6 |
| AC-018 | REQ-018 | Given the named documents, When they are read against the app, Then each is true and the convention check prints no violation | python3 scripts/checks/convention_check.py app prints `violations=0` and every named document is read against the app Proof: convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28). | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:5b20bc418479 |
| AC-019 | REQ-019 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 021` | Unmet | - | - |
| AC-020 | REQ-020 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Proof: DesignSystemManifestTests and DesignSystemCatalogTests passed in joined-36, sk-code--skilled-transcriber/references/swiftui/components.md:225 names ChatBesideMeetingLayout, app/design-system/pages/chat/README.md stands. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:1e9ce2119a0c |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
17 of 20 criteria Met and 0 Superseded. Still Unmet: AC-014 AC-016 AC-019. Budget criteria wait for a run that holds PerformanceBudgetTests. Criteria that name a try in the running app, a voice, VoiceOver or the operator answer wait for a person. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
