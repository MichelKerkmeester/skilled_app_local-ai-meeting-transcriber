---
title: "Implementation Plan: Menus as wide as their content, the pointer everywhere, and full text on hover"
description: "The plan for menus-pointer-tooltip: what changes, in which order, and how it is proved."
trigger_phrases:
  - "menus-pointer-tooltip plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Menus as wide as their content, the pointer everywhere, and full text on hover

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
Setup audits callers and writes failing tests. Implementation adds the two atoms and the measured menu layout, applies them and moves the search empty state. Verification runs the order filter, pictures and docs.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] The order and its files are read and the failing tests are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py menus` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Shared modifiers plus a measured layout table

### Key Components
- **`TranscriberMenuPanelLayout`**: measured text width per row and page, one 16 point side padding token, key cap room for every row, no letter count.
- **Shared pointer atom**: one view modifier for hand, text cursor and arrow, with `pointerStyle` on macOS 15 and a hover route on 14.2.
- **Shared cut-text atom**: knows whether text is really cut and gives the full text with `.help`, after the explanation where one exists.
- **Global search empty state**: one top-aligned layout shared by its states and page searches.

### Data Flow
Menu width is measured from the rows of the page being shown. The pointer and tooltip atoms read the environment of the part and never ask a page body; calendar blocks use the shared parent part.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| | `design-system/organisms/menu-panel.swift` | Guesses width from letters with 220 floor | measured rows, padding, key cap, submenu width | menu suites and `verify_item.py menus` |
| | `design-system/atoms/` | No shared pointer or cut-text tooltip | add two modifiers and apply them | convention tests and pointer tests |
| | `path-bar.swift`, `person-card.swift` | Own pointer copies | replace with shared modifier | pointer tests |
| | `global-search-panel.swift` | Empty state centered | top-aligned layout for all states | pictures and search tests |
| | `app/native/sources/native-app/` lineLimit uses | May cut without tooltip | apply shared modifier | convention test and cut-text tests |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup audits callers and writes failing tests. Implementation adds the two atoms and the measured menu layout, applies them and moves the search empty state. Verification runs the order filter, pictures and docs.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| | Unit | Menu width, submenu width, key cap, minimum and maximum, pointer kinds, cut-text detection, calendar blocks | Swift Testing suites with the order filter |
| | Visual | Every dropdown kind and the search window at 100 and 150 percent, before beside after | pictures in `live/menu/round-1` |
| | Convention | Pointer and cut-text exceptions | convention checks |
| | Speed | Row and scroll budgets | present speed tests |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| | Shared pointer and tooltip atoms | Internal | First order | Later orders wait or reuse |
| | Lane worktree on `join-1225` | Internal | Ready | Small edits in shared files |
| | Shared heavy build slot | External | One line at low priority | Builds wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a page speed test fails, a pointer sticks, or an explanation tooltip is lost.
- **Procedure**: revert the commits of the shared atom or application; the old menu layout returns with its caller list.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Shared atoms and measured menu ──► Apply to pages ──► Verification
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | join-1225 | Implementation |
| Implementation | Setup | Application and tests |
| Application | Implementation | Verification |
| Verification | Application | Close and later orders |
<!-- /ANCHOR:phase-deps -->

---
