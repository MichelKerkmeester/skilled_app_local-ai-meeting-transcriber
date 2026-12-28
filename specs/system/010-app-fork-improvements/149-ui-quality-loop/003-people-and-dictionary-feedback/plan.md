---
title: "Implementation Plan: One click on Add and you type, the ring only on the input, and the search row uses the whole width"
description: "The plan for people-and-dictionary-feedback: what changes, in which order, and how it is proved."
trigger_phrases:
  - "people-and-dictionary-feedback plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: One click on Add and you type, the ring only on the input, and the search row uses the whole width

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later, AppKit where the present parts use it |
| **Framework** | The design system of the app |
| **Storage** | None changed; no user data touched |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` and the order filter |

### Overview
Setup finds the focus cause and audits rows and edges. Implementation repairs the field kinds, ring and width. Verification runs hosted tests, pictures and docs.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] The order and its files are read and the failing tests are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py people` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One shared field focus and edge rule

### Key Components
- **Focus cause in `PersonDetailsDraft`**: the order between asking focus and the field taking it; one repair at the cause.
- **Shared field look**: ring and fill on the input only; error edge and reason; closed row ring when reached by Tab.
- **Page width layout**: one container for search row, table and page bar; reading limit only on reading text, forms and charts.

### Data Flow
A click on Add sets the open row and the focus request in one state change; the field takes focus on appear. Layout measures the page width once and shares it among row, filter, table and page bar.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| | `person-details-view.swift` | Focus lost after first click; ring on whole row | fix focus cause; ring only on input | hosted window tests |
| | `people-view.swift` | Search row inset by max width while table left | share page edges | edge tests at four widths |
| | `dictionary-view.swift` and detail views | Same inline flows | same one-click and edge rules | dictionary tests |
| | `design-system/atoms/field-style.swift` | Ring and fill on control | own ring only on input | field and convention tests |
| | Settings, calendar, template rows | Ring around label and input | same shared rule | listed and tested |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup finds the focus cause and audits rows and edges. Implementation repairs the field kinds, ring and width. Verification runs hosted tests, pictures and docs.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| | Unit | One click and typing for each field kind, row switch, keyboard, ring, edges | Swift Testing in a hosted key window |
| | Visual | Open empty field at 100 and 150 percent, People at 1440, 1920 and 2560 | live pictures |
| | Migration | Old library opens and migrates | present migration test on a copy |
| | Docs | Component page, catalog, changelog | convention and catalog checkers |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| | Earlier People round | Internal | On join-1225 | Small edits in shared views |
| | Shared field part | Internal | Shared | Ring rule reaches settings, calendar, templates |
| | Shared build slot | External | One line at low priority | Builds wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a People or Dictionary suite fails, text is lost on row switch, or focus timing needs a fixed wait.
- **Procedure**: revert the commits of the field focus or width change; no stored data changes.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► focus cause and field rules ──► search row and table edges ──► Verification
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | join-1225 | Implementation |
| Focus and field rules | Setup | Edge and width work |
| Search row and table edges | Focus rules | Verification |
| Verification | Both | Close |
<!-- /ANCHOR:phase-deps -->

---
