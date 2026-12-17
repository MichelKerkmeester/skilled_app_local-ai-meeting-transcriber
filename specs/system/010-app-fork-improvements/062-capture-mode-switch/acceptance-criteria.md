---
title: "Acceptance Criteria: Phase 62: capture-mode-switch"
description: "The criteria the capture mode engine satisfies before it closes, each with evidence observed in the clone at branch capture-mode."
trigger_phrases:
  - "capture mode switch acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Phase 62: capture-mode-switch

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** system/010-app-fork-improvements/062-capture-mode-switch
**Level:** 2
**Status:** In Progress
**Date:** 2026-12-14
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver |
|-------|-----|---------------------|--------------|--------|--------|
| AC-001 | FR1, FR2 | Given a calendar event, When nobody chose a mode, Then a meeting link records the call and no link records the room | `transcriber-app/native/transcriber-native/sources/transcriber-core/meeting-capture-mode.swift:34` and the default-rule tests in `transcriber-app/native/transcriber-native/tests/transcriber-tests/meeting-capture-mode-tests.swift:13` | Met | - |
| AC-002 | FR3 | Given the setting, When it reads Automatic, Live meeting or In person, Then it resolves the same way the resolution path does | `transcriber-app/native/transcriber-native/sources/transcriber-native-app/transcriber-settings-definitions.swift:663` defines the menu; `transcriber-app/native/transcriber-native/sources/transcriber-native-app/models.swift:2331` holds the value | Met | - |
| AC-003 | FR4 | Given a mode chosen on an upcoming event, When the recording starts, Then that mode is used and the choice is dropped | `transcriber-app/native/transcriber-native/sources/transcriber-native-app/meeting-capture-mode-choices.swift:30`; consumed at `transcriber-app/native/transcriber-native/sources/transcriber-native-app/transcriber-controller.swift:8559` | Met | - |
| AC-004 | FR5 | Given an in-person start, When the meeting runs, Then no system tap is opened and the transcript is the mic channel alone | `transcriber-app/native/transcriber-native/sources/transcriber-native-app/meeting-capture-lifecycle.swift:165` skips the tap start; `transcriber-app/native/transcriber-native/sources/transcriber-native-app/meeting-session.swift:371` passes the mode | Met | - |
| AC-005 | FR6 | Given a live call, When the mode switches and switches back, Then both parts stay and the boundary is recorded | `transcriber-app/native/transcriber-native/sources/transcriber-native-app/meeting-session.swift:526` is the switch; the three-segment ledger is pinned in `transcriber-app/native/transcriber-native/tests/transcriber-tests/meeting-capture-mode-tests.swift:81` | Met | - |
| AC-006 | FR7 | Given a stored meeting, When `transcriber-cli meetings` reads it, Then the mode and the ledger are in the JSON | `transcriber-app/native/transcriber-native/sources/transcriber-cli/transcriber-cli.swift:271` and `:320` read `MeetingRecord.captureMode` | Met | - |
| AC-007 | FR8 | Given the design step, When it reads the hook, Then it can read and set both the event choice and the live mode | `plan.md` section 5; `transcriber-app/native/transcriber-native/sources/transcriber-native-app/transcriber-controller.swift:9542` to `:9585` | Met | - |
| AC-008 | NFR1, NFR2 | Given a refused switch, When the control re-reads, Then the mode is unchanged and nothing was written | `transcriber-app/native/transcriber-native/sources/transcriber-native-app/meeting-session.swift:526` returns false before any ledger write; `transcriber-app/native/transcriber-native/sources/transcriber-core/meeting-capture-mode.swift:176` writes nothing for one segment | Met | - |
| AC-009 | SC5 | Given the final tree, When the build, the gate and the release build run, Then all three pass | `implementation-summary.md:62` records `exit=0`, `gate exit=0` twice and the release ok line | Met | - |

### Status values

| Value | Meaning |
|-------|---------|
| `Met` | Verified. The Verification cell names evidence that was actually observed. |
| `Unmet` | Not yet satisfied. Blocks closure. |
| `Waived` | Deliberately not pursued. Requires an ADR in the Waiver cell. |
| `Superseded` | Replaced by a different criterion or decision. Requires an ADR in the Waiver cell. |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** Yes for the engine half. The UI control is the next step in the same clone and is
not in this packet's scope.
<!-- /ANCHOR:closure -->
