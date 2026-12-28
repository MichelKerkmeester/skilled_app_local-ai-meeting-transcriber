---
title: "Acceptance Criteria: Make Chat a page with scope, steps and numbered sources"
description: "The criteria this packet must satisfy before it may be closed, each one met or else waived or superseded by a decision record."
trigger_phrases:
  - "chat page acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/020-chat-page"
    last_updated_at: "2026-12-26T08:00:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-020-chat-page"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Make Chat a page with scope, steps and numbered sources

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/020-chat-page`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the main window on any page, When the Chat row is chosen, Then the Chat page is drawn and no window opens | swift test --package-path app/native --filter ChatPageLayoutTests passes the column order cases Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:ca5116bd995f |
| AC-002 | REQ-002 | Given 200 stored chats over several days, When the list is searched and scrolled, Then groups, order, selection and empty states are right | swift test --package-path app/native --filter ChatPageLayoutTests passes the list cases Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:0132d21933e1 |
| AC-003 | REQ-003 | Given no used scope and then a used one, When New chat is pressed, Then the first starts with the last 30 days and the next with the scope used last | swift test --package-path app/native --filter ChatPageLayoutTests passes the starting scope cases | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:e1ec0bc3def5 |
| AC-004 | REQ-004 | Given a scope of six meetings, When a new chat opens, Then four cards, the rest line and Show all are drawn and Show all lists six | swift test --package-path app/native --filter ChatPageLayoutTests passes the new chat cases Proof: test "the rest line names its month when the hidden meetings share one" (app/native/tests/transcriber-tests/chat-page-layout-tests.swift:482) passed in joined-36. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:7222b1d8fb20 |
| AC-005 | REQ-005 | Given a new chat, When a suggestion is pressed, Then its text is in the field and no request is made | swift test --package-path app/native --filter ChatPageLayoutTests passes the suggestion cases Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:d1306f5f207d |
| AC-006 | REQ-006 | Given a folder and a date range, When a cross is pressed, Then the chip and the count change and the stored scope matches the chips | swift test --package-path app/native --filter ChatPageLayoutTests passes the scope cases Proof: test "removing a chip widens the scope and the count follows" (app/native/tests/transcriber-tests/chat-page-layout-tests.swift:115) passed in joined-36. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:a8b31912ab4f |
| AC-007 | REQ-007 | Given a running request, When steps and text arrive, Then only real steps are listed and Stop ends the request | swift test --package-path app/native --filter ChatPageLayoutTests passes the answering cases Proof: test "only real steps show, in order, with the writing step while an answer streams" (app/native/tests/transcriber-tests/chat-page-layout-tests.swift:179) passed in joined-36. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:be8070696861 |
| AC-008 | REQ-008 | Given an answer with three cited meetings, When it finishes, Then three numbered cards are drawn and the first quote is open | swift test --package-path app/native --filter ChatPageLayoutTests passes the source cases Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:f9678d756d32 |
| AC-009 | REQ-009 | Given clock stamps, zero based stamps, a notes source and a meeting without audio, When sources are drawn, Then times are right and Play appears only where audio exists | swift test --package-path app/native --filter ChatPageLayoutTests passes the time cases Proof: test "a source time is its place in the recording, for clock stamps and zero based alike" (app/native/tests/transcriber-tests/chat-page-layout-tests.swift:262) passed in joined-36. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:5ac17c0d1015 |
| AC-010 | REQ-010 | Given a chosen source, When each button is pressed, Then the named thing happens | swift test --package-path app/native --filter ChatPageLayoutTests passes the source action cases Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:bec2be298303 |
| AC-011 | REQ-011 | Given a turn with an edited draft, When Try again is pressed, Then nothing is replaced until the person agrees | swift test --package-path app/native --filter ChatPageLayoutTests passes the action cases | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:1ce608b64af6 |
| AC-012 | REQ-012 | Given any window width and zoom step, When the page is laid out, Then nothing is cut, Send stays visible and the named parts fold | swift test --package-path app/native --filter ChatPageLayoutTests sweeps the widths and zoom steps Proof: test "the fold thresholds hold at the zoom steps as drawing widths" (app/native/tests/transcriber-tests/chat-page-layout-tests.swift:54) passed in joined-36. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:6f255cf76d8b |
| AC-013 | REQ-013 | Given answers with two, one and no follow-up, When they finish, Then exactly those are drawn | swift test --package-path app/native --filter ChatPageLayoutTests passes the follow-up cases | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:e5aac5b33868 |
| AC-014 | REQ-014 | Given the table of functions, When each is used on the page, Then each behaves as today | swift test --package-path app/native --filter ChatPageLayoutTests and swift test --package-path app/native --filter ChatPopoverLayoutTests pass Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15; ChatPopoverLayoutTests passed in joined-36 (tests-65.log rc=0), app/native/tests/transcriber-tests/chat-popover-layout-tests.swift:38. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:62b43832b3d7 |
| AC-015 | REQ-015 | Given a chat of four messages on a chosen model, When the page draws, Then the button names the model and the row tooltip names four messages | swift test --package-path app/native --filter ChatPageLayoutTests passes the label cases Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:2f17148f44a7 |
| AC-016 | REQ-016 | Given very long names and 40 cited passages, When the page draws, Then no control leaves the window | swift test --package-path app/native --filter ChatPageLayoutTests passes the long content cases Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:15fa18b213e1 |
| AC-017 | REQ-017 | Given a running answer, When the window and the page are both open, Then both show it and one request runs | swift test --package-path app/native --filter ChatPageLayoutTests and swift test --package-path app/native --filter ChatPopoverLayoutTests pass Proof: ChatPageLayoutTests passed in joined-36 (tests-62.log rc=0), app/native/tests/transcriber-tests/chat-page-layout-tests.swift:15; ChatPopoverLayoutTests passed in joined-36 (tests-65.log rc=0), app/native/tests/transcriber-tests/chat-popover-layout-tests.swift:38. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:c267178d8295 |
| AC-018 | REQ-018 | Given the Chat page, When only the keyboard is used, Then every control is reached and does what a click does | swift test --package-path app/native --filter ChatPageLayoutTests passes the keyboard cases | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:3d3d47480fb6 |
| AC-019 | REQ-019 | Given VoiceOver, When the Chat page is read, Then each control and state has a spoken name | swift test --package-path app/native --filter ChatPageLayoutTests passes the accessibility cases | Unmet | - | - |
| AC-020 | REQ-020 | Given Reduce Motion, When a state changes, Then nothing moves on its own | swift test --package-path app/native --filter ChatPageLayoutTests passes the Reduce Motion case | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:f3c79a05e36f |
| AC-021 | REQ-021 | Given the numbers measured before the change, When they are measured after it, Then no budget fails | swift test --package-path app/native --filter PerformanceBudgetTests passes and prints the numbers | Unmet | - | - |
| AC-022 | REQ-022 | Given the picture run, When it finishes, Then every named state has a picture that was looked at | TRANSCRIBER_SCREENSHOT_RENDER=1 TRANSCRIBER_SCREENSHOT_ROOT=<folder outside the tree> swift test --package-path app/native --filter ScreenshotReferenceRenderTests writes one picture per state | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:d7c0891a1c7c |
| AC-023 | REQ-023 | Given the named documents, When they are read against the app, Then each is true and the convention check prints no violation | python3 scripts/checks/convention_check.py app prints `violations=0` and every named document is read against the app | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:df449d8422c8 |
| AC-024 | REQ-024 | Given the built page and its approved drawings, When a reviewer who did not build it judges each pair, Then every difference is repaired or accepted with a reason and the operator has answered | `python3 ../scripts/drawing-check.py check 020` | Unmet | - | - |
| AC-025 | REQ-025 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record Proof: DesignSystemManifestTests and DesignSystemCatalogTests passed in joined-36, sk-code--skilled-transcriber/references/swiftui/components.md:217 names the chat parts, app/design-system/pages/chat/README.md stands. | Met | - | d97027118be0c3aa98cc61f79ef509f87c016c90:2ded66a7afa8 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
22 of 25 criteria Met and 0 Superseded. Still Unmet: AC-019 AC-021 AC-024. Budget criteria wait for a run that holds PerformanceBudgetTests. Criteria that name a try in the running app, a voice, VoiceOver or the operator answer wait for a person. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
