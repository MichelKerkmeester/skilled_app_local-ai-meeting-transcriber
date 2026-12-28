---
title: "Acceptance Criteria: Settings without cards"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "settings without cards acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/042-settings-without-cards"
    last_updated_at: "2026-12-27T16:30:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-042-settings-without-cards"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Settings without cards

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/042-settings-without-cards`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-27
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given any settings pane, When the page is drawn, Then its groups stand flat with hairlines between rows and under each group, with more space over each heading than under it | The picture run draws every pane. `SettingsFormStyleTests` height tests print `issues 0` on the joined run Proof: SettingsFormStyleTests passed in joined-36 (tests-65.log rc=0), app/native/tests/transcriber-tests/settings-section-list-tests.swift:416. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:d4ab588e1552 |
| AC-002 | REQ-002 | Given a section heading over settings rows, When it is drawn, Then it is gray capitals in the same size, weight and line height as a row name. Shortcuts areas take the same heading in their row name size | `SettingsFormStyleTests.headingStyleEqualsItemStyle` prints `issues 0` on the joined run. The pins fail on the code before this phase Proof: test "The section heading wears the row name style and draws its capitals" (app/native/tests/transcriber-tests/settings-section-list-tests.swift:522) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:6cc9b38930c4 |
| AC-003 | REQ-003 | Given a heading title, When a person searches for it or hears it in VoiceOver, Then the normal words of copy are found and read | `SettingsFormStyleTests` and `SettingsGroupedCardsTests` print `issues 0` on the joined run | Unmet | - | - |
| AC-004 | REQ-004 | Given the settings before this phase, When the panes are drawn, Then every setting, row, default and key stands unchanged, and dependent rows stay indented and disabled | `SettingsGroupedCardsTests` definition inventory prints `issues 0` on the joined run Proof: test "Dependent rows stay visible, indented and disabled under their switch" (app/native/tests/transcriber-tests/settings-grouped-cards-tests.swift:176) passed in joined-36. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:0b077a9bca72 |
| AC-005 | REQ-005 | Given a disclosure row that opens something, When the pointer rests on it, Then one button over its full width shows a hover plate | The picture run draws a disclosure row. The disclosure style pins stand in `SettingsFormStyleTests` Proof: SettingsFormStyleTests passed in joined-36 (tests-65.log rc=0), app/native/tests/transcriber-tests/settings-section-list-tests.swift:416. | Met | - | f9b64c453eab5a60eb7ef2453b790f0e92fab4d0:78dbd043d5bf |
| AC-006 | REQ-006 | Given the settings sources, When they are searched for the removed style, Then no match stands | A search for the removed style name in the settings sources prints no match | Met | - | 38d413276db4fd4594188932f8fefa7f4499ee8e:0a03138febb4 |
| AC-007 | REQ-007 | Given a settings search and the loading state, When they are drawn, Then they stand flat in the form column with the form heading and hairlines | The picture run draws a search and the loading state | Met | - | 38d413276db4fd4594188932f8fefa7f4499ee8e:2e373b51a6eb |
| AC-008 | REQ-008 | Given Models, the People sheet, onboarding, calendar setup, dictation formatting and the Mistral group, When each is checked, Then each settings surface follows the flat form or keeps its own rows with a reason in the record | The surfaces table in `plan.md` and the record in `implementation-summary.md` | Met | - | 38d413276db4fd4594188932f8fefa7f4499ee8e:8e1e52735da8 |
| AC-009 | REQ-009 | Given the smallest window and 150 percent, When the drawn states are drawn, Then nothing is cut and no control overlaps another | The picture run at the smallest window and at 150 percent, each picture opened | Met | - | 38d413276db4fd4594188932f8fefa7f4499ee8e:4fb97e678264 |
| AC-010 | REQ-010 | Given the built change, When the checkers run, Then every one passes | `bash L/check.sh . 6` prints no FAIL and violations=0. The design system checks print `issues 0` | Met | - | 38d413276db4fd4594188932f8fefa7f4499ee8e:05255b20878f |
| AC-011 | REQ-011 | Given the built pages and their drawings settings-1 to settings-3, When each picture is opened beside its drawing, Then every difference is repaired or accepted with a reason and its source | The pictures in the live folder round 1 and the differences in `implementation-summary.md` | Met | - | 38d413276db4fd4594188932f8fefa7f4499ee8e:7c2468c3ac83 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
10 of 11 criteria Met and 0 Superseded. Still Unmet: AC-003. Each Unmet row names its missing run or its person in its Verification cell. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
