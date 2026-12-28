---
title: "Implementation Plan: The full screen meeting reminder covers every monitor"
description: "The plan for veil-every-monitor: what changes, in which order, and how it is proved."
trigger_phrases:
  - "veil every monitor plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: The full screen meeting reminder covers every monitor

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI and AppKit on macOS 14.2 or later |
| **Framework** | The design system and the Meeting now overlay |
| **Storage** | None changed; no user data touched |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` and the order filter |

### Overview
Setup reads the veil files and tests, then writes failing tests for the display set and keyboard rules. Implementation builds the set owner, one panel per display, shared state, all-frame coverage, display lifecycle, cost sharing and full release. Verification runs suites, draws the six display sheet, measures 1 and 6 panels and updates docs.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225` and the earlier orders it needs are merged
- [ ] `meeting-now-overlay.swift`, `controller.swift`, `veil-keyboard.swift` and `meeting-now-overlay-tests.swift` are read whole
- [ ] The failing tests are written first

### Definition of Done
- [ ] All acceptance criteria met
- [ ] The order suites print `issues 0` and `verify_item.py veil` prints PASS
- [ ] Pictures at 100 and 150 percent are drawn and looked at
- [ ] `validate.sh --strict --quiet` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One owner for a display set, one shared overlay state and one key panel

### Key Components
- **Set owner:** a small type such as `VeilDisplays` tracks one panel per display, show and hide, frames covered and display lifecycle changes.
- **Panels:** each display gets the same background and the same full working card fitted to its own display size, scale, portrait and small layout.
- **Keyboard:** exactly one key panel, chosen from the pointer at the start and then the clicked panel; `VeilKeyboardRule` and outside click read all veil frames.
- **Shared state:** AppState holds capture mode and actions; an action on any card or Escape closes the whole set.
- **Cost:** moving artwork only on key panel, still artwork on others, countdown on all, one sound, one VoiceOver announcement, one timer.
- **Release:** hiding frees views, monitors, observers and timers; display changes add, remove, move or resize panels cleanly; empty screen list recovers.

### Data Flow
The controller asks the set owner to show over the current screens, hide all, or report covered frames. The set owner builds or reuses one panel per display, keeps one shared AppState, and moves the key panel across display changes. Hide tears down the whole set.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| `meeting-now-overlay.swift` | One `MeetingDisplayPanel` over `activeDisplay` | one panel per display, fit per display, key and artwork state | six display tests and pictures |
| `controller.swift` | Single `meetingNowPanel` and one frame checks | set owner show, hide and covered frames | controller and overlay tests |
| `veil-keyboard.swift` | One veil frame | judge covered windows and outside clicks against all frames | keyboard tests |
| `dashboard-root-view.swift` | Dashboard coverage from one frame | any covered display counts as covered | dashboard coverage test |
| `veil-displays.swift` | Does not stand | one small owner for the set and display changes | display lifecycle tests |
| `meeting-now-overlay-tests.swift` | One panel assumptions | value display frames, six invented displays, leak count, key panel | suite prints `issues 0` |
| Component, layer, catalog, playbook and Settings copy | Says active display | say every display | doc checkers print `violations=0` |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Setup reads the veil and test files and writes failing tests. Implementation builds the set owner, panels, keyboard, coverage, lifecycle, cost and release. Verification runs suites, draws the sheet, measures 1 and 6 panels and updates docs.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | One panel per display, shared state, actions close all, one key panel, display changes, no screen, release, cost sharing | Swift Testing suites with `MeetingNow|Veil|Overlay|MeetingNotification|SettingsWindow|DesignSystem|Convention` |
| Visual | Six displays of different size and shape at the same moment at 100 and 150 percent | sheet `live/veil/sheet.png` |
| Performance | CPU and drawing time with 1 and 6 panels | report numbers |
| Docs | Component, layer, catalog, playbook, Settings copy and changelog | checkers and report |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Four veil files | Internal | Own files read first | Small edits, one owner type |
| Parent graph | Internal | `veil` waits for nothing and stands before `version-2` | Veil joins version 2 |
| Shared build slot | External | One line at low priority | Builds wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a panel leaks after hide, the key panel fights, a gone display keeps a veil, display changes crash or cost grows too far.
- **Procedure**: revert the commit of the veil set; the single panel route returns and no stored data changes.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► one owner and panels ──► keyboard and coverage ──► lifecycle and cost ──► tests, sheet and docs
```
| Phase | Depends On | Blocks |
|---|---|---|
| Setup | join-1225 | Implementation |
| Set and panels | Setup | Keyboard and coverage |
| Keyboard and coverage | Set and panels | Lifecycle and cost |
| Lifecycle and cost | Keyboard and coverage | Verification |
| Verification | All | Close |
<!-- /ANCHOR:phase-deps -->

---
