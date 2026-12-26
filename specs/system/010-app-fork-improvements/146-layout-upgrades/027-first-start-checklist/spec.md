---
title: "Feature Specification: First start as one checklist of seven steps"
description: "Setup is one page of seven steps that can be skipped, opened again and finished later, with every part of the present setup kept."
trigger_phrases:
  - "first start checklist"
  - "phase 27 first start checklist"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: First start as one checklist of seven steps

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved layout |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 27 of 33 |
| **Predecessor** | 026-shortcuts-in-row |
| **Successor** | 028-first-start-voice-test |
| **Handoff Criteria** | Every permission and choice of the present setup is reached from a step and a skipped step opens again |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 27** of the Build the approved page layouts specification.

**Scope Boundary**: The setup window and how it is left and reopened. The voice test inside step 3 belongs to phase 028.

**Dependencies**:
- Phase `001-shared-page-parts`
- Phase `028-first-start-voice-test` may land later. Step 3 holds the practice of today until then

**Deliverables**:
- One page with progress and seven steps
- Skip per step, reopen and finish later
- All present permission flows inside the step cards
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Round 1: "I want all 3 features somehow but based on A". Approved without a note in round 4.

### Problem Statement
Setup is a row of screens with a side rail. A step that is passed can only be reached with Back, the window cannot be closed, and after the last screen it cannot be opened again. Only the access screen offers "Set up later".

### Purpose
A person sees all of setup at once, skips what they do not want yet and comes back to any step.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root.

```text
$ grep -n 'case welcome = 0' -A7 app/native/sources/native-app/onboarding-flow.swift
36:        case welcome = 0
37-        case model = 1
38-        case hotkey = 2
39-        case permissions = 3
40-        case meetings = 4
41-        case dictationTest = 5
42-        case calendar = 6
43-        case finish = 7

$ grep -n 'baseContentSize = \|styleMask: \[' app/native/sources/native-app/onboarding-window-controller.swift
30:    nonisolated static let baseContentSize = CGSize(width: 800, height: 560)
140:            styleMask: [.titled],

$ grep -n 'onboardingModels: \[BackendOption\]' app/native/sources/native-app/onboarding-setup-state.swift
325:    static let onboardingModels: [BackendOption] = [.parakeetUnified, .parakeetMultilingual]

$ grep -n 'config.computerUseHotkey = \|config.enableComputerUseHotkey = false\|config.enableComputerUsePlanner = true' app/native/sources/native-app/controller.swift
6247:                config.computerUseHotkey = resolution.hotkey
6387:            config.computerUseHotkey = .computerUseDefault
6388:            config.enableComputerUseHotkey = false
6870:            config.computerUseHotkey = HotkeyConfig.computerUseDefault(avoiding: hotkey)
6871:            config.enableComputerUseHotkey = false
6872:            config.enableComputerUsePlanner = true

$ grep -rn 'showOnboarding(' app/native/sources/native-app/controller.swift
app/native/sources/native-app/controller.swift:1444:                showOnboarding(resumeFrom: progress)
app/native/sources/native-app/controller.swift:1446:                showOnboarding()
app/native/sources/native-app/controller.swift:6405:    func showOnboarding(resumeFrom progress: OnboardingProgress? = nil) {
app/native/sources/native-app/controller.swift:7303:            showOnboarding(resumeFrom: OnboardingProgress.load())
app/native/sources/native-app/controller.swift:7567:            showOnboarding(resumeFrom: OnboardingProgress.load())
```

The present setup has eight stored steps in a fixed 800 by 560 window with no close button. It is shown only when setup is not complete. Its final action writes several settings, such as the computer use key, so it must not run again when a person only changes one step later.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw one page with the title, the count "N of 7 done", the progress bar and seven rows
- Open one step at a time in a card under its row
- Skip any step and open any step again
- Offer "Finish setup later", and "Close" once all steps are done
- Keep the welcome choices, the model download, the shortcut recorder, every permission, the restart, the practice test, calendar access and the finish facts
- Add a way to open setup again

### Out of Scope
- The voice test itself, which phase 028 plans. Until it is built, step 3 holds the practice dictation of today
- A change of the default speech model
- New permissions

### What changes for the person
- The side rail with step names goes. Its privacy promise is the line "Everything stays on this Mac.".
- Back and Continue go. A row opens its step.
- The welcome screen is no longer a step. Name and use choice stand above the list.
- The practice dictation moves into step 3 and from phase 028 on into the step "Dictation key".
- The finish screen becomes the done state of the list.
- The window can be resized and closed.

### How each part of the present setup moves over

| Present part | New place |
|---|---|
| Name and the choice of voice notes, dictation, meetings or everything | A line above the list, "What you use it for", with "Change" that opens both |
| Speech model cards, download, pause, resume, retry, failure | Step 1 "Speech model" |
| Microphone permission | Step 2 "Microphone", card "Record your voice" with "Allow microphone" and "Skip microphone" |
| Practice dictation until phase 028, then the voice test | Step 3 "Try your voice" |
| System Audio, or Screen Recording where the app uses it, and "When a call starts" | Step 4 "Sound of the call" |
| Input Monitoring and shortcut recorder with keyboard preview. The practice dictation from phase 028 on | Step 5 "Dictation key" |
| Accessibility, with its drag guide | Step 6 "Write in other apps" |
| Restart after permissions | Offered before the practice test, as today |
| Calendar access and "Google or Exchange" with "Open accounts" | Step 7 "Your calendar" |
| Quick reference keys, model status, summary service with "Choose" | Under the list once all steps are done |
| "Open Meetings" or "Open Dictations" | "Open Transcriber", which opens the same page as today |

The done state has "Start meeting" and "Open Transcriber", the title "You’re ready" and "Select a step to change it.". "Start meeting" shows only when meetings are chosen. The first speech model stays the one the app picks today and the row of step 1 names it. The closed hints are "Parakeet Unified is ready. Other models are optional." (with the real model and state), "Record your side of the meeting", "See your words as you speak", "Record the other speakers", "Hold right Option to dictate" with the chosen key, "Insert text at the cursor" and "Add meeting titles and participants". Until phase 028 the hint of step 3 reads "Try a dictation". A step card shows the waiting state, "Open Settings" and the line about the macOS question as today.

### Decisions of the planner

- Name and use choice stand above the list. Reason: they are not one of the seven steps and must stay.
- The first speech model stays the one the app picks today and its row names it. Reason: a layout phase does not change a default and Apple Speech needs macOS 26.
- A use that needs fewer steps lists fewer. Reason: a step that does not apply only adds noise.
- "Set up again" stands in Settings, General. Reason: General holds how the app starts.
- Phases 027 and 028 can land apart. Without 028 the practice of today stays in step 3. Reason: neither has to wait for the other.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/onboarding-view.swift` | Modify | One page with step cards |
| `app/native/sources/native-app/onboarding-flow.swift` | Modify | Step list per use, open, skip and done |
| `app/native/sources/native-app/onboarding-progress.swift` | Modify | Version 6 keeps done and skipped steps and reads version 5 |
| `app/native/sources/native-app/onboarding-setup-state.swift` | Modify | Row text and results |
| `app/native/sources/native-app/onboarding-window-controller.swift` | Modify | Resize, close and reopen |
| `app/native/sources/native-app/controller.swift` | Modify | Finish later, reopen without overwriting settings |
| `app/native/sources/native-app/design-system/molecules/setup-steps.swift` | Modify | Step rows replace the rail |
| `app/native/sources/native-app/settings-view.swift` | Modify | Row that opens setup again |
| `app/native/sources/native-app/settings-section-list.swift` | Modify | Its search entry |
| `app/native/tests/transcriber-tests/setup-checklist-tests.swift` | Create | Steps, skip, reopen, settings untouched |
| `app/native/tests/transcriber-tests/onboarding-flow-tests.swift` | Modify | Follows the step list |
| `app/native/tests/transcriber-tests/onboarding-progress-tests.swift` | Modify | Version 5 is read |
| `app/native/tests/transcriber-tests/onboarding-redesign-tests.swift` | Modify | Pictures and layout |
| `app/design-system/README.md` | Modify | Setup checklist |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/onboarding-view.swift
app/native/sources/native-app/onboarding-flow.swift
app/native/sources/native-app/onboarding-progress.swift
app/native/sources/native-app/onboarding-window-controller.swift
app/native/sources/native-app/controller.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | The page shows the seven rows in the drawn order: Speech model, Microphone, Try your voice, Sound of the call, Dictation key, Write in other apps and Your calendar. A done row has a check and its result. An open row has its card. The count and bar follow the done rows. | `swift test --package-path app/native --filter SetupChecklist` prints `issues 0` |
| REQ-002 | Every permission is asked as today: the same macOS calls, polling, "Waiting" and "Open Settings", the drag guides, the window that steps behind System Settings and returns, and the restart before the practice test. | `--filter Onboarding` and `--filter AccessibilityPermissionGuide` print `issues 0`, then one run on a Mac with permissions reset |
| REQ-003 | Each step can be skipped and opened again. A skipped step is not counted as done. | `--filter SetupChecklist` prints `issues 0` |
| REQ-004 | "Finish setup later" and "Close" leave setup, open the app and keep the done and skipped steps. A running model download goes on. | `--filter SetupChecklist` prints `issues 0` |
| REQ-005 | Opening setup again changes only what the person changes in a step. It never runs the first time write of all settings. | `--filter SetupChecklist` compares the full config before and after opening, browsing and closing and prints `issues 0` |
| REQ-006 | An interrupted setup from the present version resumes with its choices and its passed steps marked done. | `--filter OnboardingProgress` prints `issues 0` |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-007 | The use choice decides which steps count, as it decides the screens today. A step that does not apply is not listed and the count says how many apply. With everything chosen there are seven. | `--filter SetupChecklist` prints `issues 0` |
| REQ-008 | Setup can be opened again from Settings, General, "Set up again" and from Command-K. | `--filter SettingsSectionList` and `--filter SetupChecklist` print `issues 0` |
| REQ-009 | Without phase 028, step 3 holds the practice dictation of today. When the key or a permission it needs is missing, the step says so and opens the step that grants it. | `--filter SetupChecklist` prints `issues 0` |
| REQ-010 | A long model, device or calendar name wraps and nothing is cut. A failed download, a refused permission and a missing microphone say so in their step and leave the other steps usable. | `--filter SetupChecklist` prints `issues 0` |
| REQ-011 | The page follows the window width. Lengths are rem tokens, size ladder steps or named constants of their component. Page lengths use `TranscriberFluidLength`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. The window can be resized down to 520 points wide. Below the column width the column takes the window less its insets, row hints move under the row name and the two done buttons stack. | `swift test --package-path app/native --filter SetupChecklist` sweeps window widths and prints `issues 0`. `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-012 | Every control can be reached and used from the keyboard. Tab moves through rows and card buttons, Return runs the main button of the open card, Space opens a row, Escape closes the open card and Command-W is Finish setup later. | `swift test --package-path app/native --filter SetupChecklist` prints `issues 0`, then the operator tries it |
| REQ-013 | VoiceOver reads every control with its name, value and state. A row says its number, name, state and result. The count is read when it changes. | Accessibility expectations in `app/native/tests/transcriber-tests/setup-checklist-tests.swift` print `issues 0`, then one pass with VoiceOver |
| REQ-014 | With Reduce Motion on, a card opens without movement and the bar jumps to its value. | `app/native/tests/transcriber-tests/setup-checklist-tests.swift` checks the reduced motion path and prints `issues 0` |
| REQ-015 | No search, scroll or resize step is slower than before this phase. | `swift test --package-path app/native --filter PerformanceBudgetTests` and `--filter WindowResize` print `issues 0`, with numbers before and after |
| REQ-016 | The picture run holds these states: step 1 downloading, the microphone card, a waiting permission, the key card, a skipped step, the done state, a refused permission, the narrow window and 200 percent. | The screenshot reference run writes one picture per state from `app/native/tests/transcriber-tests/onboarding-redesign-tests.swift` |
| REQ-017 | Documents and the changelog say what was built and nothing more: `app/design-system/README.md`, `app/feature-catalog/app-shell/onboarding.md`, `onboarding-permissions.md`, their playbook files and `app/changelog/`. | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes |
| REQ-018 | Blocks the phase: the built page matches its approved drawings `onboarding-1`, `onboarding-3` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 027` prints `RESULT: PASSED` |
| REQ-019 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Each present permission and choice has a place on the page.
- **SC-002**: A person can leave at any step and come back.
- **SC-003**: Opening setup again changes nothing by itself.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Reopening setup overwrites keys and models | High | Each step writes only its own setting and a test compares the whole config |
| Risk | A permission flow breaks when screens become cards | High | Keep the request code and move it unchanged |
| Risk | Finishing without permissions leaves shortcuts silent | Medium | The Permissions rows and the step say what is missing |
| Risk | Practice in step 3 needs the key and permissions of later steps | Medium | The step names what is missing and opens that step |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Opening setup adds no work at app launch for a user who finished it.

### Security

- **NFR-S01**: Setup sends nothing off the Mac except the model download the person starts.

### Reliability

- **NFR-R01**: A broken progress file starts setup fresh without touching settings.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A Mac older than macOS 15, where some models are not offered.
- Apple Speech not available on this macOS.
- The person revokes a permission after a step was done.
- The app restarts for a permission in the middle of a step.
- Zoom 200 percent on a small screen.
- A use choice changed after steps were done.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 21/25 | The whole setup view and its flow |
| Risk | 18/25 | Permissions, restart and stored progress |
| Research | 9/20 | Every present part has to be found a place |
| **Total** | **48/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. Each question is settled under Decisions of the planner.
<!-- /ANCHOR:questions -->

---
