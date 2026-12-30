---
title: "Implementation Plan: Balanced headings and pretty longer text"
description: "How headings and short texts have lines of about the same length, and longer texts never end with one lonely word."
trigger_phrases:
  - "balanced headings and pretty longer text plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Balanced headings and pretty longer text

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
- **text-wrap.swift**: The two modes and their measuring
- **dialog.swift**: Balance on the title and the text
- **README.md**: The part and when to use which mode
- **text-wrap-tests.swift**: The rule, the widths and the places without it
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
- **Procedure**: Revert the commits of `layout-wrap` that belong to this phase.
<!-- /ANCHOR:rollback -->
