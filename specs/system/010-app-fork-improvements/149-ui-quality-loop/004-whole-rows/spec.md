---
title: "Feature Specification: A row with an arrow is one button, and no text is cut without need"
description: "A row with an arrow is one whole-row button, and buttons, tabs, chips and section heads never cut a label while room stands beside it."
trigger_phrases:
  - "whole rows"
  - "arrow row one button"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/004-whole-rows"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the approved plan and the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-004"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: A row with an arrow is one button, and no text is cut without need

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator feedback of 2026-12-28 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent Spec** | ../spec.md |
| **Phase** | 4 of 10 |
| **Predecessor** | 003-people-and-dictionary-feedback |
| **Successor** | 005-notes-bubble-and-colours |
| **Handoff Criteria** | Every arrow row is one shared whole-row button and no button, tab, chip or head cuts its label while room is free |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The shared disclosure row and label width rules, applied to every arrow row and shared label across the app.

**Dependencies**:
- after `001-menus-pointer-tooltip` for the shared pointer and tooltip parts; merge it first

**Deliverables**:
- Whole-row Show more fix and class-wide shared disclosure
- Reasoned exceptions with a 24 point arrow target
- Button, tab, chip and head labels never cut beside free room
- Tests, pictures and docs
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The owner, with a picture of the side panel of a meeting (the related meetings in `context-rail.swift`): "show more is truncated without reason. And in [a folder] you see that chevron button on far right? In these case you make that whole row a clickable button and not only the tiny chevron".

### Problem Statement
Show more in the meeting side panel is squeezed although the row is empty, and the arrow is a tiny button on the far right while the row itself is inert. The same pattern of an arrow as its own small button or a partly reactive row repeats across section heads, folders, settings groups, transcript and chat sections, people, dictionary, templates and onboarding.

### Purpose
Every row with an arrow is one whole-row button with the shared hover plate, focus ring and hand, with reasoned two-target exceptions, and no label is cut while the row has free room.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -n "Show more\|inline" app/native/sources/native-app/design-system/organisms/context-rail.swift | head -4
498:                    TranscriberButtonLabel("Show more", size: .compact)
501:                .help("Show more related meetings")
717:                    TranscriberButtonLabel("Show more", size: .compact)
720:                .help("Show more related meetings")
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- **A. The whole row:** repair "In <folder>" in the side panel: the whole row, full width and at least 28 points high, folds and unfolds with the shared hover plate, focus ring and hand. The arrow is only a sign and turns with the state. Return and Space work; VoiceOver reads one button with its state, not two.
- **Then the whole class:** find every arrow (chevron, caret) in `native-app` that is its own small button or whose row reacts only partly: section heads, folders in lists and side nav, settings groups, transcript and chat sections, people, dictionary, templates, onboarding. Give each the same shared part. `TranscriberDisclosureStyle` exists; use and extend it, no second one.
- **Exceptions:** two targets stay where the row does something else: a folder row that opens the folder while its arrow only unfolds, a split button, the previous and next arrows. For these the arrow gets a target of at least 24 by 24 points, its own hover plate and a tooltip. List each with the reason in the report.
- **B. Text cut although room:** find the real cause of "Show mo..." in the same panel (label font against measured width, zoom, padding, fixed width) and repair it there.
- Buttons never cut their own label while the row has room: put that in the shared button label and check every button in a wide container at 100, 110, 125, 150 and 200 percent. One test goes through all texts of buttons in the drawn pages and fails when a label is cut while free room of more than its missing width stands beside it. Same check for section heads, tabs and chips.
- **Proof and docs:** tests that fail on the present code for both points of the picture and one more place of each class; pictures before beside after at 100 and 150 percent into `live/rows/round-1` and looked at; component pages, the rule in the code skill's design-system reference (unpushed changelog v0.1.7.0), feature catalog, `app/changelog/v0.1.1.0.md` in short lines. `folders-*` and `meetings-week*` belong to lane mtg, `menu-panel` to lane menu: name what is found there and change it only after those are merged. Suites `Rail|Disclosure|Sidebar|Settings|People|Templates|Chat|Button|DesignSystem|Convention|SizeLadder`.

### Out of Scope
- Editing `folders-*`, `meetings-week*` or `menu-panel` before their lanes are merged; only name findings there.
- A second disclosure style; extend `TranscriberDisclosureStyle`.
- Changing the meaning of the exceptions' other action (folder open, split menu, previous/next).
- Look changes beyond the row and label width fixes.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `app/native/sources/native-app/design-system/organisms/context-rail.swift` | Modify | Show more whole-row button and label width |
| | `app/native/sources/native-app/design-system/molecules/` disclosure style | Modify | Extend `TranscriberDisclosureStyle` for whole-row disclosure and exceptions |
| | `app/native/sources/native-app/design-system/atoms/button-style.swift` | Modify | Label never cut while room stands beside it |
| | `app/native/sources/native-app/` pages with arrow rows | Modify | Section heads, folders, side nav, settings groups, transcript and chat, people, dictionary, templates, onboarding |
| | `app/native/tests/transcriber-tests/` | Modify | Failing-first tests for both points and one more place of each class; label width sweep |
| | `app/design-system/`, `app/feature-catalog/`, `app/changelog/v0.1.1.0.md`, `sk-code--skilled-transcriber/` | Modify | Component pages, catalog, changelog, skill rule |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/organisms/context-rail.swift
app/native/sources/native-app/design-system/atoms/button-style.swift
app/native/sources/native-app/design-system/molecules/
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | In the meeting side panel, the whole In <folder> row (full width, at least 28 points high) folds and unfolds with the shared hover plate, focus ring and hand; the arrow is only a sign that turns with the state; Return and Space work; VoiceOver reads one button with its state, not two. |
| REQ-002 | The whole class of arrow rows is found across native-app: section heads, folders in lists and side nav, settings groups, transcript and chat sections, people, dictionary, templates, onboarding. Each gets the same shared disclosure part, extending `TranscriberDisclosureStyle`, with no second style. |
| REQ-003 | Exceptions keep two targets only where the row does something else (folder row opens folder while arrow unfolds, split button, previous and next arrows). Each exception arrow has a target of at least 24 by 24 points, its own hover plate and a tooltip, and is listed with its reason. |
| REQ-004 | The real cause of Show mo... being squeezed in an empty row is found and repaired at the cause. |
| REQ-005 | Shared button labels never cut while free room of more than the missing width stands beside them, checked at 100, 110, 125, 150 and 200 percent across all button texts of the drawn pages by one test. |
| REQ-006 | Section heads, tabs and chips pass the same no-cut-with-free-room check. |
| REQ-007 | Tests fail on the present code for both points of the picture and one more place of each class, and pass after. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-008 | Pictures before beside after at 100 and 150 percent are drawn into `live/rows/round-1` and looked at. |
| REQ-009 | Where folders, meetings-week or menu-panel share the fault, the finding is named in the report and changed only after those lanes are merged. |
| REQ-010 | Component pages, the code skill design-system rule (v0.1.7.0), feature catalog and `app/changelog/v0.1.1.0.md` in short lines follow; checkers print `violations=0`. |
| REQ-011 | The order suites `Rail|Disclosure|Sidebar|Settings|People|Templates|Chat|Button|DesignSystem|Convention|SizeLadder` print `issues 0`. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Show more in the meeting side panel is one whole-row button, the label is not cut, and the arrow turns with the state.
- **SC-002**: Every arrow row uses the shared disclosure part; each two-target exception has a 24 by 24 target, hover plate and tooltip with a reason.
- **SC-003**: The label sweep passes at 100, 110, 125, 150 and 200 percent for buttons, section heads, tabs and chips.
- **SC-004**: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py rows` prints PASS, pictures are drawn and read, and docs check.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | Menus pointer and tooltip parts | No pointer before 001 | Wait for or merge `001-menus-pointer-tooltip` |
| Dependency | `folders-*`, `meetings-week*` belong to mtg; `menu-panel` to menu | A clash | Name findings there and change only after those merges |
| Risk | A whole-row change breaks a row's other action | Medium | Exceptions keep two targets with reason; test each action |
| Risk | Label width sweep finds many old cuts | Medium | Fix through the shared button label, not page by page |
| Risk | Hover plate draws too wide on a row | Low | Test at 100 and 150 percent and look at pictures |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: A whole-row disclosure redraws only the row and its state; row and scroll speed tests stay inside limits.
- **NFR-P02**: The label width check runs once per text and width, not per frame.

### Security
- **NFR-S01**: VoiceOver reads one button with its state, not two.
- **NFR-S02**: Private mode content stays hidden; tests use invented names.

### Reliability
- **NFR-R01**: Return and Space work on a disclosure row; focus ring stays on the row.
- **NFR-R02**: Exceptions keep both actions working with a clear tooltip.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: a row with no other action is one whole-row button with no extra target.
- Maximum input: a 60-letter label is checked at 125 and 150 percent; if cut with free room larger than the missing width it fails.
- Failure path: an exception arrow below 24 by 24 or without a reason fails the check.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 16/25 | Shared disclosure and label width rules across rows |
| Risk | 11/25 | Many rows change interaction area |
| Research | 6/20 | Cause in the shared label and disclosure style |
| **Total** | **33/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** the short list of two-target exceptions and their reasons; the report lists each with its reason.
- **Not decided:** what the other lanes' files need; findings there are named and changed only after their merge.
- **Not decided:** whether a section head counts as a row with another action; the shared part and focus ring show the verdict in tests.
<!-- /ANCHOR:questions -->

---
