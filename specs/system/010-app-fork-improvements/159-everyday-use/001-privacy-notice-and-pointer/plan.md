---
title: "Implementation Plan: Privacy notice and hand pointer in the meetings list"
description: "How the list starts with the meetings, and every row that can be clicked shows the hand."
trigger_phrases:
  - "privacy notice and hand pointer in the meetings list plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Privacy notice and hand pointer in the meetings list

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|--------|-------|
| **Language/Stack** | Swift 6, SwiftUI and AppKit |
| **Framework** | TranscriptionApp and its design system |
| **Storage** | None beyond what the requirements name |
| **Testing** | Swift Testing, pictures drawn by the harness |

### Overview
Show the present behaviour with a failing test, repair it in the shared part, draw the page before and after.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable

### Definition of Done
- [ ] All requirements met with proof
- [ ] Named suites pass and the pictures were looked at
- [ ] The design-system and catalog pages agree with the app
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
The rule stands in one pure function or one shared part. The page only uses it.

### Key Components
- **folders-page.swift**: The two places of the notice and the older row
- **list-row.swift**: The shared pointer, when the cause lies there
- **meetings-area-design-tests.swift**: What the list shows with Privacy on
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup reads the code and draws the present page. Implementation follows the requirements in order. Verification runs the suites and compares the pictures.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | The rule and its edge cases | Swift Testing |
| Drawn page | The change at wide and narrow widths | The picture harness with invented meetings |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| Joined full test round | Internal | Green | No install |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: The change breaks a page or the operator does not want it.
- **Procedure**: Revert the commits of `layout-list` that belong to this phase.
<!-- /ANCHOR:rollback -->
