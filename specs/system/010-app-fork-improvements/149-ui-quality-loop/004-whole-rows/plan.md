---
title: "Implementation Plan: A row with an arrow is one button, and no text is cut without need"
description: "The plan for whole-rows: what changes, in which order, and how it is proved."
trigger_phrases:
  - "whole-rows plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: A row with an arrow is one button, and no text is cut without need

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
Setup audits the arrow rows and writes failing tests. Implementation repairs Show more, the class, exceptions and label widths. Verification runs suites, pictures and docs.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] The order and its files are read and the failing tests are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py rows` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One shared disclosure row and label width rule

### Key Components
- **`TranscriberDisclosureStyle`**: extended for whole-row disclosure with hover plate, focus ring, hand and arrow sign; no second style.
- **Exception arrows**: a 24 by 24 target with hover plate and tooltip.
- **Shared label measure**: button label and section head, tab and chip measure text before truncating, so free room prevents a cut.

### Data Flow
A row's whole area is the button; the arrow reads the expanded state. Label width comes from measured text at the current zoom and font; a cut happens only when the text truly exceeds the room.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| | `context-rail.swift` | Show more squeezed and arrow-only action | whole-row disclosure, label width cause | tests and pictures |
| | `TranscriberDisclosureStyle` | Existing style | extend for whole-row and exceptions | class-wide tests |
| | `button-style.swift` | Labels may cut early | measure text before cut | label sweep test |
| | `folders-*`, `meetings-week*`, `menu-panel` | Other lanes | name findings, change after merge | report notes |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup audits the arrow rows and writes failing tests. Implementation repairs Show more, the class, exceptions and label widths. Verification runs suites, pictures and docs.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| | Unit | Whole-row disclosure, state, keyboard, VoiceOver, exceptions | Swift Testing suites with `Rail|Disclosure|Sidebar|Settings|People|Templates|Chat|Button|DesignSystem|Convention|SizeLadder` |
| | Visual | Show more and one more place of each class at 100 and 150 percent | pictures in `live/rows/round-1` |
| | Width sweep | All button texts and heads, tabs, chips at five zoom steps | label sweep test |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| | `001-menus-pointer-tooltip` | Internal | Runs first | Shared pointer and tooltip needed |
| | mtg and menu lanes | Internal | Own shared files | Name findings, change after merge |
| | Shared build slot | External | One line at low priority | Builds wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: an arrow row loses its other action, a pointer or focus test fails, or a label sweep breaks a page.
- **Procedure**: revert the commits of the disclosure or label change; no stored data changes.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► whole-row shared part ──► class and exceptions ──► label width sweep ──► Verification
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | 001 merged | Implementation |
| Shared part | Setup | Class work |
| Class and exceptions | Shared part | Label work |
| Label sweep | Class work | Verification |
| Verification | All | Close |
<!-- /ANCHOR:phase-deps -->

---
