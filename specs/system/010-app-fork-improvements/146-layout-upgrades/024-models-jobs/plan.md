---
title: "Implementation Plan: Models arranged by the four jobs they do"
description: "A job page reads the present model entries and calls the present actions."
trigger_phrases:
  - "models jobs plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Models arranged by the four jobs they do

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app |
| **Storage** | A small local file of run times per model. Accuracy figures are part of the app |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The transcription runtime reports audio and processing seconds of each real run to a local store. Published accuracy figures are records in the app. A plain value type answers for each job which model is in use, which choices it has and what Use would change. The page draws it. The present list stays as All models.

### Sizes from the drawing

The drawing is a 1120 point frame. Each size maps to a step or a named length.

| Drawn | Used in the app |
|---|---|
| Gap between job cards 12 | `spacing12` |
| Card inset 16 | `spacing16`, corner `cornerLarge` |
| Card title row 36 | `TranscriberRowHeight.list`, taller when the help wraps |
| Table row 44 | `TranscriberRowHeight.twoLine` |
| Buttons 28 | `TranscriberControlSize.regular` |
| Score columns 76 and action column 80 | Named constants in the table, the action column measured from its longest word |
| Details pane about 299 | `TranscriberFluidLength.sidePanel` |

### Reused parts

- `ModelsListEntry`, `ModelsListLogic` and `ModelsPageLayout`
- The present details pane, its buttons and dialogs
- `MeetingFinalModel`, `MeetingLiveModel` and `setDefaultFinalModel`, `setDefaultLiveModel`
- `ModelsHostedLogic` for Connect and Use
- The model downloader and its states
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
- [ ] `swift test --package-path app/native --filter Models` prints `issues 0`
- [ ] All checkers print `violations=0`
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One view over present entries

### Key Components
- **Jobs**: plain values for model in use, choices, buttons and the effect line
- **Job cards and table**: the drawn page
- **Details pane**: the present pane
- **All models**: the present list
- **Speed store**: last 50 runs per model, local only
- **Accuracy records**: one full record per figure

### Data Flow
A finished run writes its two durations to the speed store. Config, the model library, the store and the records make the entries. The jobs value picks them per job. A button calls the controller action of the present page, which changes config and the page draws again.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Models page | Lists by category | New first view | Jobs tests |
| Settings Dictation and Meetings panes | Choose the same keys | Unchanged, both read one config | Settings suites |
| Links that ask Models to show a model | Select a row | Open the job card or All models | Models tests |
| Meeting page model menus | Choose per meeting | Not a consumer | Read in `meeting-model-surfaces.swift` |
| Feature tour | Points at model rows and fields | Point at the new place | Feature tour suite |

Required inventories:
- Every transcription path of the runtime, so each real run is timed once and once only.
- Every command of the present Command-K panel on Models.
- Every caller of `showModels(category:)` and `ModelsRevealRequest`.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Write the speed store and the accuracy records with their tests.
2. Time the real runs in the runtime.
3. Collect each accuracy figure from its public source and record it.
4. Write the jobs value and its tests.
5. Draw the cards and table over the present entries.
6. Move the pane beside them and wire All models.
7. Point links, search and the tour at the new places.
8. Pictures, documents and checks.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Run limits, record fields, bar rules | `model-scores-tests.swift` |
| Unit | Model in use, choices, order, effect line, disabled Use | `models-jobs-tests.swift` |
| Regression | List, downloads, removal | `models-list-layout-tests.swift`, `models-tests.swift`, `model-download-coordinator-tests.swift`, `meeting-model-controller-tests.swift` |
| Performance | Resize of the Models page | `window-resize-models-page-tests.swift`, `performance-budget-tests.swift` |
| Visual | Each card open, each button state | `models-state-shots.swift` |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Published accuracy figures | External | Not collected yet | Those models show no bar |
| `001-shared-page-parts` | Internal | Planned | No shared card parts |
| `023-settings-grouped-cards` | Internal | Planned | Old section list around the page |

### Order against the other phases

After 001 and 023. Phase 025 adds its button to this page and comes next.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a job changes the model of another job or a download action breaks.
- **Procedure**: Revert the commits of this phase. The stored keys are the present ones.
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
