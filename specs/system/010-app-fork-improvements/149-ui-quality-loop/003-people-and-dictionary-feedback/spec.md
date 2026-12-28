---
title: "Feature Specification: One click on Add and you type, the ring only on the input, and the search row uses the whole width"
description: "People and Dictionary: one click on Add opens the active field, the focus ring sits only on the input, the search row spans the whole width and every field kind follows one rule."
trigger_phrases:
  - "people dictionary feedback"
  - "one click on add"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/003-people-and-dictionary-feedback"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the approved plan and the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-003"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: One click on Add and you type, the ring only on the input, and the search row uses the whole width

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
| **Phase** | 3 of 10 |
| **Predecessor** | 002-meetings-week-and-ready-rows |
| **Successor** | 004-whole-rows |
| **Handoff Criteria** | People and Dictionary pass the one-click typing, focus-ring and full-width search row tests |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: People and Dictionary inline editing, their focus rings and the search row with its table and page bar edges. Other pages are audited and listed only.

**Dependencies**:
- People and Dictionary stand after the earlier rounds on `join-1225`

**Deliverables**:
- One click opens each field kind active with typing working
- Focus ring only on the input, red edge and reason below
- Search row, table and page bar share edges in People and Dictionary
- Tests in a hosted key window, pictures and docs
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The owner, with a picture of a person's Details where Job title shows Add with Cancel and Save under it: "in people when you click on add it should immediately open the active input state" and "now it needs 2 clicks which make no sense". On the focus ring: "The focus state should only just show for the input and not circle job title". On the search row, with a picture of People on a wide window with the side panel open: "also search + everyone, doesnt use full width of its container, which looks bad".

### Problem Statement
A click on Add opens an inline field but the focus is lost to `pendingFocusField` order, so a second click is needed. The focus ring and `surfaceSelected` fill wrap the whole row including the label, and the search row is inset by the page max width over the page with the panel while the table starts at the left edge.

### Purpose
One click anywhere in an Add row opens the field active and typing works at once; the ring sits only on the input; and the search row, filter, table and page bar share their left and right edges at every width with the panel open or closed.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -n "pendingFocusField" app/native/sources/native-app/person-details-view.swift | head -6
356:    var pendingFocusField: PersonDetailsField? = nil
403:        if let pendingFocusField { focusField = pendingFocusField }
552:            pendingFocusField: pendingFocusField,
689:            pendingFocusField: pendingFocusField,
773:    var pendingFocusField: PersonDetailsField? = nil
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- One click anywhere in the row "Job title ... Add" opens the field AND puts the cursor in it with the focus ring and open field drawn at once; typing works without a second click. Find why `PersonDetailsDraft` loses focus in a hosted window between `pendingFocusField` and the field's onAppear; repair the cause, no fixed waiting time.
- An open empty field does not look like the closed row: "Add" goes, a short hint such as "Job title" stands in the field as in other fields.
- All kinds: text, long text, date (opens picker or typed date at once), choice (opens menu at once), age or birthday, language, location, "Works with you since", every own field, and "Add field" (cursor in the name, Return goes on to the value). A click on a filled value opens it with cursor at its end.
- Another row clicked while one is open: an unchanged one closes and the new one opens active in the same click; changed text is never lost, keeping the present rule for it, still in one click where possible.
- Keyboard: Return or Space on a row does the same; Escape cancels and gives focus back to the row; Return saves a one-line field; Tab saves nothing silently.
- Same class elsewhere: name and email in People, tags, category and Heard in Dictionary, rename in Meetings and folders, New folder, template names, meeting title, chat titles, notes of a person. Test each for one click to typing; repair what is in People and Dictionary and list the rest with file and line.
- Focus ring: the ring and the fill of `surfaceSelected` leave the whole row and label; only the input takes the shared field look and ring, the label stays quiet in its own ink on the same line without moving. Own fields: name and value each have their own ring, never one around both; menus, dates and long text too, inline and in the whole form. A refused field shows its red edge on the input and the reason under it. A closed row reached by Tab keeps a ring because there the row is the button. Search the app for other rows with a ring around label and input together (settings rows, calendar event form, templates, dictionary edit) and give them the same rule through the shared part.
- Search row uses the whole width: the row with search field and filter runs from the left text edge of the page to its right edge at every width with the panel open or closed; the field takes all free room, the filter stands at the right edge in line with the page bar end; the table starts on the same left edge and without a panel ends on the same right edge. Lists and tables fill the width as Meetings does; the 1240 limit stays only for reading text, forms and charts. No column gets a senseless hole; free room follows the table rules. Check the same row on Meetings, Templates, Dictations, Models, Shortcuts, Settings and Insights at 1024, 1440, 1920 and 2560 points with the panel open and closed, and list with file and line where row, table and page bar do not share edges. A test holds the shared edges for People and Dictionary at these widths. Draw People at 1440, 1920 and 2560 for the width part.
- Tests that fail on the present code stand in a hosted key window: one click then typed letters in the field for each kind of point 3 and the switch of point 4. Pictures of the open empty field at 100 and 150 percent are looked at. Docs: component page, catalog, `app/changelog/v0.1.1.0.md` in short lines. Suites: the tests command of the People order (`People|Person|Dictionary|Contact|Speaker|DetailPane|PaneHeader|PanelWidth|DesignSystem|ComponentPages|Migration|Store`).

### Out of Scope
- Fixing inline editing in lanes other than People and Dictionary; list them with file and line in the report.
- Changing the 1240 reading limit for reading text, forms and charts.
- Changing table column rules beyond sharing the edges.
- Removing any row or function from People or Dictionary.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `app/native/sources/native-app/person-details-view.swift` | Modify | One-click focus cause, open field look, focus ring on input only |
| | `app/native/sources/native-app/people-view.swift` | Modify | Search row and table edges at full width |
| | `app/native/sources/native-app/dictionary-view.swift`, `dictionary-review-view.swift`, `dictionary-word-detail-view.swift` | Modify | Same one-click, ring and edge rules |
| | `app/native/sources/native-app/design-system/atoms/field-style.swift` | Modify | Ring and fill only on the input, error edge and reason |
| | `app/native/sources/native-app/design-system/` settings, calendar and template rows | Modify | Ring only on the input through the shared part |
| | `app/native/tests/transcriber-tests/` | Modify | Hosted key window tests for one click, ring and edges |
| | `app/design-system/`, `app/feature-catalog/`, `app/changelog/v0.1.1.0.md` | Modify | Component page, catalog, changelog |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/person-details-view.swift
app/native/sources/native-app/people-view.swift
app/native/sources/native-app/design-system/atoms/field-style.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | One click anywhere in an Add row opens the field and puts the cursor in it with ring and open field at once; typing works without a second click. The cause in `PersonDetailsDraft` is repaired with no fixed waiting time. |
| REQ-002 | An open empty field drops Add and shows a short hint such as its field name; a click on a filled value opens with the cursor at its end. All kinds work: text, long text, date, choice, age or birthday, language, location, Works with you since, every own field and Add field (cursor in name, Return to value). |
| REQ-003 | Another row clicked while one is open: an unchanged one closes and the new one opens active in the same click; changed text is never lost. Keyboard: Return or Space on a row does the same, Escape cancels and returns focus to the row, Return saves a one-line field, Tab saves nothing silently. |
| REQ-004 | The same class is tested for name and email in People, tags, category and Heard in Dictionary, rename in Meetings and folders, New folder, template names, meeting title, chat titles and notes of a person; what is in People and Dictionary is repaired and the rest is listed with file and line. |
| REQ-005 | The focus ring and the fill of `surfaceSelected` leave the whole row; only the input takes the shared field look and ring while the label stays quiet in its own ink on the same line. Own fields, menus, dates and long text each have their own ring, never one around label and input together; a refused field shows a red edge on the input with the reason under it; a closed row reached by Tab keeps its ring. Other rows with a ring around label and input together get the same rule through the shared part. |
| REQ-006 | The search row with field and filter runs from the left text edge of the page to its right edge at every width with the panel open or closed; the field takes all free room, the filter ends on the page bar right edge, and the table shares the left edge and (without a panel) the right edge. Lists and tables fill the width as Meetings does; the 1240 limit stays for reading text, forms and charts. |
| REQ-007 | Every other page row (Meetings, Templates, Dictations, Models, Shortcuts, Settings, Insights) is checked at 1024, 1440, 1920 and 2560 points with panel open and closed, and every place where row, table and page bar do not share edges is listed with file and line in the report. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-008 | Tests that fail on the present code stand in a hosted key window: one click then typed letters in the field for each kind of point 3 and the switch of point 4. |
| REQ-009 | A test holds the shared edges for People and Dictionary at the four widths with the panel open and closed. |
| REQ-010 | Pictures of the open empty field at 100 and 150 percent and People at 1440, 1920 and 2560 are drawn and looked at. |
| REQ-011 | Component page, feature catalog and `app/changelog/v0.1.1.0.md` in short lines follow; convention, catalog and playbook checkers print `violations=0`. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: In a hosted key window, one click on each Add row kind then typing letters puts them in the field, for every kind of point 3 and the row switch of point 4.
- **SC-002**: The ring and fill never wrap a label; the open empty field has its hint; the red edge and reason stand on the input.
- **SC-003**: A test holds shared edges for People and Dictionary at 1024, 1440, 1920 and 2560 points with the panel open and closed.
- **SC-004**: `People|Person|Dictionary|Contact|Speaker|DetailPane|PaneHeader|PanelWidth|DesignSystem|ComponentPages|Migration|Store` suites print `issues 0`, pictures are drawn and read, and docs check.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | People and Dictionary share fields with settings, calendar and templates | A ring change reaches many rows | Change the shared field part once and test other rows |
| Dependency | Lane worktree on `join-1225` | A clash in `person-details-view.swift` | Small edits and join after the earlier People round |
| Risk | Focus is lost between `pendingFocusField` and onAppear | High | Repair the cause in a hosted window with no fixed wait |
| Risk | Full width pushes table columns into odd holes | Medium | Follow table rules and hold edges in a test at four widths |
| Risk | Changed text lost on row switch | High | Keep the present rule for changed text and test it |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: One-click entry adds no wait and no second redraw of the page; typing begins in the same click.
- **NFR-P02**: The ring change draws only the input, not the whole row.

### Security
- **NFR-S01**: Private mode content stays hidden in fields and rows; tests use invented names.
- **NFR-S02**: A migration test on an old library copy passes and never touches the real library.

### Reliability
- **NFR-R01**: Changed text is never lost when another row opens; Escape returns focus to the row.
- **NFR-R02**: Tab saves nothing silently and the closed row keeps its ring when reached by Tab.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: an open empty field shows its hint, not the Add row look.
- Maximum input: long values at 2560 wide still share the page edges and no column gets a senseless hole.
- Failure path: a refused field shows a red edge on the input and the reason under it; a click on another row closes an unchanged one and opens the new one active.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 18/25 | People and Dictionary rows, fields, rings and search row |
| Risk | 13/25 | Shared field part reaches many pages; focus timing |
| Research | 7/20 | Owner pictures and code lines known; hosted window cause to find |
| **Total** | **38/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** the cause of the lost focus in a hosted window; the repair is found and proved with a test, not a fixed wait.
- **Not decided:** which other lanes' inline fields fail the same test; they are listed with file and line in the report and only People and Dictionary are repaired here.
- **Not decided:** the full list of pages whose search row edges differ; the audit at four widths and panel states decides and lists them.
<!-- /ANCHOR:questions -->

---
