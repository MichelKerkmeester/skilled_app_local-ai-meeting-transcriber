---
title: "Implementation Plan: Notion-like create and edit"
description: "How the felt gaps of making and changing events are closed against Notion Calendar, per the lane's measured gaps.md."
trigger_phrases:
  - "notion like create and edit plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Notion-like create and edit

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
Show each felt gap with a failing test, repair it in the shared part, not on one page, and draw the page before and after. The order of the work follows what the person feels most: the gesture that makes an event first, then the loss of typed work, then what the new block looks like, then the keys.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [x] Problem statement clear and scope documented
- [x] Success criteria measurable
- [x] The owner has answered the four questions of taste in `live/ncalgap/gaps.md` and decided saving in order-2.md

### Definition of Done
- [x] All requirements met with proof, or a recorded gap
- [x] Named suites pass and the pictures were looked at
- [x] The design-system and catalog pages agree with the app
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
The rule stands in one pure function or one shared part. The page only uses it. The draft block's hue comes from the same default-calendar rule the form's target uses, so the block and the form never disagree. `CalendarScreenModel.saveState(for:)` gathers every save trigger's state once, `CalendarScreenSaveRule.decide` decides alone, and `CalendarScreenCommit` remains the only write door.

### Key Components
- **calendar-screen-grid-view.swift**: the press on the draft block and the double-click on free time
- **calendar-screen-grid-model.swift**: the hue of the draft block
- **calendar-screen-event-form.swift**: the discard question and the typeable length
- **calendar-screen-form-model.swift**: reading a typed length, beside `CalendarTimeEntry.parse`
- **calendar-screen-save-rule.swift** and **calendar-screen-seams.swift**: the pure save decision and its one state gathering
- **calendar-commit-gate.swift** and **calendar-write-journal.swift**: the write door, held destinations and ETag chains
- **calendar-screen-guest-field.swift** and **calendar-screen-event-form.swift**: floating suggestions and the wrapping foot
- **calendar-screen-keys.swift** and **calendar-screen-actions.swift**: the keys N and B
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Setup reads the code and writes the failing tests. Implementation follows the requirements in the order of tasks.md. Verification runs the named suites once and compares the pictures. The owner's answers and order-2.md define the saving shape; no requirement waits for another decision.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|-----------|-------|-------|
| Unit | The key logic, length parsing, draft hue, discard rule, 2304 save states and both ETag chains | Swift Testing |
| Gesture | The draft gestures and eight hosted saving behaviours, at most one per visible behaviour | Swift Testing with the harness |
| Drawn page | The draft block, saving choices, suggestions and forms at wide, 240-point and 150 percent widths | The picture harness with invented meetings |

Invented data, fake transports and a fake event store only. Never a real account, calendar, library or network. No visible window, real pointer or keyboard in automated checks.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|------------|------|--------|-------------------|
| The owner's answers to the four questions of taste and order 2 | External | Answered | The requirements follow those answers; no decision blocks the work |
| Phase 013 and 014 code on the branch | Internal | Landed | The form, gate and head this phase touches are theirs |
| Joined full test round | Internal | Green | No install |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: The change breaks a page or the operator does not want it.
- **Procedure**: Revert the commits of `layout-ncalui` that belong to this phase. Each task is one commit, so a single task can be reverted alone.
<!-- /ANCHOR:rollback -->
