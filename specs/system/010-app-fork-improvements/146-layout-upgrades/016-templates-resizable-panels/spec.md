---
title: "Feature Specification: Drag the panels of the Templates page wider or narrower"
description: "The two edges of the Templates page can be pulled, show the widths while pulled and return to the standard on a double click."
trigger_phrases:
  - "templates resizable panels"
  - "phase 16 templates resizable panels"
  - "template panel widths"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Drag the panels of the Templates page wider or narrower

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 2 |
| **Priority** | P1, layout approved by the operator on 2026-12-26 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 16 of 33 |
| **Predecessor** | 015-templates-block-editor |
| **Successor** | 017-dictations-feed |
| **Handoff Criteria** | Both edges work through the shared divider of packet 144 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 16** of the Build the approved page layouts specification.

**Scope Boundary**: Only what the Templates page needs beyond the shared divider of packet `144-resizable-panels`. The divider, its cursor, store and keyboard are planned there and not here.

**Dependencies**:
- Phase `015-templates-block-editor`
- Packet `144-resizable-panels` for the divider and the width store

**Deliverables**:
- Two dividers on the Templates page with limits and a coupled fit
- Widths shown while pulling
- Tests and pictures
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-26: "Make all oanels resizeable". The drawing with the pulled edge was approved on 2026-12-26 without a note.

### Problem Statement
The panels of the Templates page have fixed or computed widths. A person with long block text or a long example cannot give either one more room.

### Purpose
A person pulls either edge, sees the two widths change and keeps them after a restart.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on 2026-12-26.

```text
$ grep -rn 'TranscriberPanelDivider\|resizeLeftRight' app/native/sources/native-app | wc -l
       0

$ grep -n 'Templates list' specs/system/010-app-fork-improvements/144-resizable-panels/plan.md
40:| Templates list and chat history | 180 | 200 to 268 | 400 |

$ grep -n 'static let compactPreview\|static let preview:' app/native/sources/native-app/design-system/molecules/browser-metrics.swift
25:    static let preview: CGFloat = 344
26:    static let compactPreview: CGFloat = 284

$ grep -n 'static let twoColumnBreakpoint' app/native/sources/native-app/design-system/tokens/page-grid.swift
50:    static let twoColumnBreakpoint: CGFloat = 900
```

No divider and no resize cursor exist in the app. Packet `144-resizable-panels` is planned and not built. Its limit table still names a Templates list, which phase 015 removes, so packet 144 must drop its Templates list panel. This phase does not edit that packet.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Use the shared divider on the edge between Blocks and the editor and on the edge between the editor and Example
- Set least, standard and most widths for three panels that depend on each other
- Show the two widths while an edge is pulled
- Keep a short grip mark on each edge at rest

### What changes for the person
- Nothing is removed. Two edges become draggable.
- The app sidebar is pulled through packet 144, not through this phase.

### Out of Scope
- Building a divider, cursor, store or keyboard steps, which packet `144-resizable-panels` owns
- Heights and the order of panels
- Folded panels, which have no edge

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `app/native/sources/native-app/meeting-templates-blocks-view.swift` | Modify | The two edges use the shared divider. File comes from phase 015 |
| `app/native/sources/native-app/meeting-templates-layout.swift` | Create | Pure fit of chosen widths into a page width |
| `app/native/sources/native-app/design-system/` | Modify | The divider of packet 144 gets a rest mark and a label while pulled, if it has none |
| `app/native/tests/transcriber-tests/template-panel-width-tests.swift` | Create | Limits, fit, reset and readout |
| `app/native/tests/transcriber-tests/templates-state-shots.swift` | Modify | Picture of a pulled edge |
| `app/design-system/README.md` | Modify | Limits of the three panels |
| `app/feature-catalog/summaries-and-templates/meeting-templates.md` | Modify | Behavior as built |
| `app/manual-testing-playbook/summaries-and-templates/meeting-templates.md` | Modify | Steps as built |
| `app/changelog/` | Modify | Entry of the pending version |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/meeting-templates-view.swift
app/native/sources/native-app/design-system/tokens/fluid.swift
app/native/sources/native-app/design-system/tokens/page-grid.swift
specs/system/010-app-fork-improvements/144-resizable-panels/plan.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables. `T <Suite>` in a check means `swift test --package-path app/native --filter <Suite>` prints `issues 0`.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | **Two edges, one shared divider.** Both edges use the divider of packet 144 with its drag, resize cursor, stored number per panel and keyboard. This phase adds no second divider. Stored keys exist for the block column and the example only and all templates share them. The editor takes the rest. | T TemplatePanelWidthTests |
| REQ-002 | **Limits.** Blocks: least 160, standard `blockColumn` (160 to 180), most 280. Editor: least 360, no most. Example: least 240, standard `exampleColumn` (284 to 344), most 560. All in unzoomed points. | T TemplatePanelWidthTests |
| REQ-003 | **Coupled fit.** A pull changes the panel beside that edge and the editor. It stops where the editor has 360. It never moves the third panel. When the window narrows, the editor gives way first down to 360, then the example down to 240, then Blocks down to 160. Stored values stay and return when there is room. | T TemplatePanelWidthTests with a sweep of page widths |
| REQ-004 | **Double click.** A double click on an edge forgets the stored width of the panel beside it, so it follows the window again. | T TemplatePanelWidthTests |
| REQ-005 | **Fluid scale.** Stored widths are unzoomed, so they grow with the operator step and the fluid scale of the window. The folded states of phase 015 win over stored widths: under 900 the example edge is gone and under 520 both. At 100, 150 and 200 percent from the smallest window to 1920 no panel is cut. | T TemplatePanelWidthTests with zoom steps and window widths |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-006 | **Widths while pulling.** The shared divider takes an option for a small label beside the pointer, which only Templates uses at first. It reads the two panels of the edge in unzoomed points, such as "Editor 448 · Example 296" or "Blocks 200 · Editor 380". It shows from the press to the release, stays inside the window and the pulled edge turns bright. | T TemplatePanelWidthTests and the picture `templates-panels-pulling` |
| REQ-007 | **Grip mark at rest.** Each edge shows a short mark at its middle so a person sees it can be pulled. The pointer is the resize cursor on the edge and the hand cursor on block grips, never both. | T TemplatePanelWidthTests, tried by the operator |
| REQ-008 | **Keyboard, VoiceOver and Reduce Motion.** Each edge is reachable with the keyboard, arrow keys change the width by the step of packet 144 and VoiceOver names the panel and its width. A double click has a matching Reset width action. The reset does not animate with Reduce Motion. | T TemplatePanelWidthTests |
| REQ-009 | **Speed.** A step of a pull lays out the two panels of that edge only and writes nothing. Search and scroll are as fast as before. | T PerformanceBudgetTests |
| REQ-010 | **Pictures, documents and changelog.** A picture shows the pulled edge and the label. Documents and changelog are true. | the picture run writes `templates-panels-pulling` and `python3 scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-011 | Blocks the phase: the built page matches its approved drawings `templates-4` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 016` prints `RESULT: PASSED` |
| REQ-012 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Both edges keep their width after a restart
- **SC-002**: A double click brings back the standard
- **SC-003**: The editor is never under 360 while three panels show
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Dependency | Packet `144-resizable-panels` is not built | High | Build its divider and store first. This phase waits |
| Risk | Block and example cards are laid out on each step and the pull feels slow | Medium | Lay out the two panels of the edge and measure text once per width |
| Risk | Two cursors meet at the edge | Low | The one cursor owner of the app decides |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: No step of a pull reads or writes the store

### Security
- **NFR-S01**: Only two numbers are stored

### Reliability
- **NFR-R01**: A missing or broken stored number counts as the standard
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- The window is narrower than the stored widths together
- The zoom changes during a pull
- The pointer leaves the window during a pull: release ends it
- Text mode: the Blocks panel stays and both edges work
- A starter is open: edges work, nothing in the template changes
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|-----------|-------|-------|
| Scope | 8/25 | Two edges and a fit rule |
| Risk | 9/25 | Coupled widths and drag speed |
| Research | 3/20 | Limits are checked in pictures |
| **Total** | **20/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The planner settled each question and the decisions stand with their reasons in `implementation-summary.md`.
<!-- /ANCHOR:questions -->

---
