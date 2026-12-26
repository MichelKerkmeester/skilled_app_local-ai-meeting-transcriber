---
title: "Implementation Plan: First start as one checklist of seven steps"
description: "The present setup state and permission code are redrawn as one checklist, with finish later and reopen added."
trigger_phrases:
  - "first start checklist plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: First start as one checklist of seven steps

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | The present progress file, raised to version 6 with done and skipped steps |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The flow becomes a list of steps with a state each. The cards are the present screen contents. A finished user reopens the same page, which reads settings and writes per step.

### Sizes from the drawing

The drawing is a 1120 point frame. Each size maps to a step or a named length.

| Drawn | Used in the app |
|---|---|
| Column 640 wide | `TranscriberTheme.setupContentWidth` |
| Title 24 | The 24 type step |
| Row 38 | `TranscriberRowHeight.list` |
| Mark 20 | Present step indicator constant |
| Card indent 40 and inset 16 | `spacing32` plus `spacing8`, `spacing16` |
| Buttons 28 | `TranscriberControlSize.regular`, the header button too |
| Progress bar | `TranscriberProgressBar` |

### Reused parts

- `OnboardingFlow`, `OnboardingPermissionGate` and `OnboardingSetupState`
- The model download code of the present view
- `SystemPermissionGuide` calls through the controller
- `HotkeyShortcutRecorder` and the keyboard preview
- `CalendarPermissionState`
- `continueModelPreparationAfterOnboarding`
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phase `001-shared-page-parts` is built
- [ ] The open questions that block a step have an answer

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `swift test --package-path app/native --filter SetupChecklist` prints `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One page, step states

### Key Components
- **Step list**: pure state of each step
- **Step cards**: the present contents
- **Window**: resize, close, reopen
- **Finish**: first run write once, later nothing but per step writes

### Data Flow
Permissions, model state and settings are read into step states. A card calls the present action. Progress keeps done and skipped. The first finish writes the settings once.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Launch gate | Shows setup until complete | Finish later also completes | Setup tests |
| `completeOnboarding` | Writes all first run settings | Runs only the first time | Config compare test |
| Permission restart recovery | Returns to a stored step | Returns to the step card | Permission restart suite |
| Analytics of setup steps | One event per passed screen | One event per done step | Analytics suite |
| Feature tour | Starts after setup | Unchanged, checked after finish later | Feature tour suite |

Required inventories:
- Every write of `completeOnboarding` and which step owns it.
- Every state of `OnboardingRenderFixture`, so each keeps a picture.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the step states and their tests.
2. Version 6 of the progress file.
3. Draw the list and move each screen into its card.
4. Finish later, close, reopen and the Settings entry.
5. Pictures, documents and checks.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Steps per use, skip, done, progress file | `setup-checklist-tests.swift`, `onboarding-progress-tests.swift` |
| Regression | Flow, permissions, restart | `onboarding-flow-tests.swift`, `onboarding-redesign-tests.swift`, `permission-restart-recovery-tests.swift`, `accessibility-permission-guide-tests.swift` |
| Manual | Fresh Mac account or reset permissions | `app/scripts/dev-reset-permissions.sh` on a development copy |
| Visual | Each step open, done state, narrow, 200 percent | `onboarding-redesign-tests.swift`, `setup-sheet-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `001-shared-page-parts` | Internal | Planned | No shared row parts |
| `028-first-start-voice-test` | Internal | Planned | Step 3 keeps the practice of today |

### Order against the other phases

After 001. This phase comes before 028, which fills step 3. Phase 026 comes first if the key row is shared.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a permission cannot be granted or a setting is overwritten.
- **Procedure**: Revert the commits of this phase. The old view reads progress version 5 only, so a version 6 file is cleared and setup starts again for an unfinished user. Finished users are not affected.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `001-shared-page-parts` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close |
<!-- /ANCHOR:phase-deps -->

---
