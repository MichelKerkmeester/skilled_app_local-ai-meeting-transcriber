---
title: "Implementation Plan: The floating recording window can be hidden during a meeting"
description: "The plan for hide-recording-window: what changes, in which order, and how it is proved."
trigger_phrases:
  - "hide-recording-window plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: The floating recording window can be hidden during a meeting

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
Setup reads the seven files and writes failing tests. Implementation adds the three forms, hide commands, setting, warnings and accessibility. Verification runs suites, draws the sheet and updates docs.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] The order and its files are read and the failing tests are written

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py hide` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Three-form recorder window with a shown state

### Key Components
- **Recorder forms**: enum dot, line, card in the floating indicator controller; one place anchor.
- **Hide command**: one action from card button, line button, context menu, menu bar and Command-K.
- **Setting**: `During a meeting` value Show window or Small dot, config key, settings catalog, Actions entry.
- **Warnings**: the same present notices and cards, returning to the dot after.
- **Hit region**: dot plate at least 24 points with transparent area passing clicks through.

### Data Flow
The shown form is per meeting, initialised from the setting and changed by the hide button or command. Hover and click drive dot to card; leaving card returns to the previous shown form. Warnings read the shown form and return to it after.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| | `floating-indicator-controller.swift` | Shows card for every meeting | three forms, hover, drag, click-through | floating tests and pictures |
| | `meeting-recorder-view.swift` | No hide button | Hide and Keep shown, heading row | recorder tests |
| | `notch-indicator-controller.swift` | Wings style | wings go with dot under notch | notch tests |
| | `floating-meeting-transcript-panel.swift` | Live transcript may show | Show transcript button only | transcript tests |
| | `settings-definitions.swift`, `settings-section-list.swift` | No hide setting | During a meeting choice and config key | settings tests and CLI |
| | `status-bar-controller.swift` | Menu bar | Hide and Show window command | menu tests |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup reads the seven files and writes failing tests. Implementation adds the three forms, hide commands, setting, warnings and accessibility. Verification runs suites, draws the sheet and updates docs.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| | Unit | Hiding per meeting, setting, hover, click-through, pause and stop from hidden, warnings, transcript | Swift Testing suites with `Float|Notch|Indicator|Recorder|LiveTranscript|Settings|StatusBar|Menu|DesignSystem|Convention` |
| | Visual | Dot paused and recording, line, card Hide and Keep shown, light and dark pages, anchors, Settings row, 100 and 150 percent | sheet `live/hide/sheet.png` |
| | Settings CLI | Config key lists, gets and saves | settings CLI tests |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| | `001-menus-pointer-tooltip` | Internal | Parent graph after menus | Hand pointer on dot and buttons |
| | Seven recorder, notch, settings and status files | Internal | Own files | Small edits; join one at a time |
| | Shared build slot | External | One line at low priority | Builds wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a hidden warning is lost, clicks pass wrongly, the dot takes focus, or the recorder breaks at rest.
- **Procedure**: revert the commits of the recorder form or setting; no recording or meeting is touched.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► three forms and dot ──► hide commands and setting ──► warnings and accessibility ──► Verification
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | join-1225 | Implementation |
| Forms and dot | Setup | Hide commands |
| Hide and setting | Forms | Warnings |
| Warnings and access | Hide and setting | Verification |
| Verification | All | Close |
<!-- /ANCHOR:phase-deps -->

---
