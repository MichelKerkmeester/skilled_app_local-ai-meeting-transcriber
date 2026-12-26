---
title: "Feature Specification: Phase 1: shared-page-parts"
description: "One set of page parts for the approved layouts: page bar, detail pane, group heading, tabs and a plain selected row."
trigger_phrases:
  - "shared page parts"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Phase 1: shared-page-parts

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, the other page phases build on it |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 1 of 33 |
| **Predecessor** | None |
| **Successor** | 002-meetings-day-timeline |
| **Handoff Criteria** | The parts stand in the design system with tests and pictures, and no page works differently |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 1** of the Build the approved page layouts specification.

**Scope Boundary**: Shared parts and the plain selected plate. No page changes its order, its controls or what a click does.

**Dependencies**:
- Packet `144-resizable-panels`, which builds the resize edge between panes
- The drawings of the layout proposals, rounds 5 and 6

**Deliverables**:
- A page bar, a detail pane with room for a resize edge, a group heading with facts and tabs inside the page bar in the design system
- A selected row that is a plain plate
- Component entries, pictures and tests
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on the layout proposals: "Improve design make more consistent and balanced, details etc Check sk code frontend and apply good design principles". For round 5 the drawings therefore use one part set on every page.

### Problem Statement
Each page of the app builds its own top rows and its own side pane. The bars stand 38, 40, 44, 48 and 55 points high. A selected row carries a white line along its top edge. No pane can be pulled. The drawings show one page bar, one detail pane and a plain plate on every page, so each later phase would otherwise build its own copy.

### Purpose
Every later page phase places finished parts and adds none of its own for the same job.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git rev-parse --short HEAD
52b693e8a

$ git grep -n 'static let barHeight\|static let pathRowHeight\|static let searchRowHeight' -- app/native/sources/native-app/design-system/tokens/page-grid.swift
app/native/sources/native-app/design-system/tokens/page-grid.swift:13:    static let barHeight: CGFloat = 38
app/native/sources/native-app/design-system/tokens/page-grid.swift:16:    static let pathRowHeight: CGFloat = TranscriberBrowserMetrics.header
app/native/sources/native-app/design-system/tokens/page-grid.swift:18:    static let searchRowHeight: CGFloat = 48

$ git grep -n 'static var barHeight\|barHeightPoints: CGFloat' -- app/native/sources/native-app/design-system/molecules/pane-header.swift app/native/sources/native-app/design-system/organisms/side-panel.swift
app/native/sources/native-app/design-system/molecules/pane-header.swift:10:    static var barHeight: CGFloat { rem(55) }
app/native/sources/native-app/design-system/organisms/side-panel.swift:12:    static var barHeightPoints: CGFloat { 44 }

$ git grep -n 'transcriberTopHighlight(radius: radius)' -- app/native/sources/native-app/design-system/molecules/list-row.swift
app/native/sources/native-app/design-system/molecules/list-row.swift:260:                    .transcriberTopHighlight(radius: radius)

$ git grep -n 'resizeLeftRight\|resizeUpDown\|NSSplitView\|HSplitView\|VSplitView' -- app/native/sources/native-app || echo 'no match'
no match
```

The action bar is 38 points, the path row follows the browser header of 40, the search row is 48, the breadcrumb header is 55 and the side panel bar is 44. The selection plate draws the top highlight. There is no split view and no resize cursor.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A page bar 56 points high with a title and its facts or a search field at the left and controls at the right.
- A detail pane at the right with a title and facts, titled sections and actions pinned at the bottom.
- A group heading with its facts at the right.
- Underline tabs placed inside the page bar.
- A selected row drawn as a plain plate.
- Room on the leading edge of the detail pane for the resize edge of packet `144-resizable-panels`.

### Out of Scope
- Moving any page onto the page bar or the detail pane. Each page moves in its own phase.
- New row heights, control heights or type sizes. The ladder of the app already holds them.
- Building or wiring the resize edge between panes. Packet `144-resizable-panels` builds it.
- A light appearance. The app has a dark one only.

### Parts of the drawing against the app of today

| Drawn part | What the app has | Gap planned here | Pages that move over, by phase |
|---|---|---|---|
| Page bar, 56, one per page | `TranscriberActionBar` 38, `TranscriberPathBar`, `TranscriberSearchBar` 48, `TranscriberPaneHeader` 55 | One `TranscriberPageBar` | 030, 004, 005, 006 and 007, 008 and 009, 010, 011 and 012, 013 and 014, 015 and 016, 017, 018 and 019, 022, 023, 024 and 025, 026 |
| Detail pane, 300 at 1120 | `TranscriberSidePanel`, `TranscriberContextRail`, `MeetingsDetailPane`, the Models pane | One `TranscriberDetailPane` shell | 004, 006 and 007, 008 and 009, 011 and 012, 013 and 014, 024 and 025 |
| Rows 32 and 44 | `TranscriberRowHeight` 28, 32, 36, 44 | None. A drawn 32 takes the list step 36, which the fluid scale 0.92 draws as 33 at 1120. A drawn 44 takes the two line step | None |
| Selected row, plain plate | `TranscriberSelectionPlate` with a top highlight | Drop the highlight on the plate | All lists at once, in this phase |
| Controls of one height, 28 | `TranscriberControlSize.regular` is 28. The segmented control alone is 30 | None. A control in the page bar takes the regular size | With the page bar |
| Tabs | `TranscriberUnderlineTabs`, 36 high, 20 apart | A form without its own rule inside the page bar | 004, 005, 011, 020, 022 |
| Table head | `TranscriberTableHeader`, 28 high. Shortcuts has its own | None | 026 decides about the Shortcuts head |
| Group headings with facts | `TranscriberListSectionHeader` with a count beside the title, `TranscriberTableGroupHeader` | A slot for facts at the trailing end | 030 and 003, 006 and 007, 018 |
| Resize edge | Nothing | None. Packet `144-resizable-panels` builds it and this phase leaves room | Packet 144 and phase 016 |

The Meetings page moves onto the page bar in phase 030.

### What changes for the person
- The white line along the top of a selected row is gone. The fill stays, and under Increase Contrast the edge stays.
- Nothing else moves. No page shows a new part until its own phase.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/design-system/molecules/page-bar.swift` | Create | The page bar |
| `app/native/sources/native-app/design-system/organisms/detail-pane.swift` | Create | The detail pane shell |
| `app/native/sources/native-app/design-system/molecules/section-header.swift` | Modify | Facts at the trailing end |
| `app/native/sources/native-app/design-system/molecules/underline-tabs.swift` | Modify | Tabs inside the page bar |
| `app/native/sources/native-app/design-system/molecules/list-row.swift` | Modify | Plain selection plate |
| `app/native/sources/native-app/design-system/tokens/page-grid.swift` | Modify | Named page bar height |
| `app/native/sources/native-app/design-system/components-screen.swift` | Modify | The new parts are shown |
| `app/design-system/components.json` | Modify | Entries of the new parts |
| `app/design-system/design-system.html` | Modify | Catalogue entries |
| `app/design-system/README.md` | Modify | Parts and the plate |
| `app/design-system/components/selection-plate/README.md` | Modify | Plain plate |
| `app/native/tests/transcriber-tests/design-system-molecule-tests.swift` | Modify | Tests of the parts |
| `app/changelog/` | Modify | The pending entry |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/molecules/list-row.swift
app/native/sources/native-app/design-system/molecules/section-header.swift
app/native/sources/native-app/design-system/molecules/underline-tabs.swift
app/native/sources/native-app/design-system/molecules/segmented-control.swift
app/native/sources/native-app/design-system/tokens/page-grid.swift
app/native/sources/native-app/design-system/tokens/size-ladder.swift
app/design-system/components.json
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | The page bar draws a title with one line of facts, or a search field, at the left and the given controls at the right, in that order, on one middle line, with a hairline below. Its height is the named constant `TranscriberPageGrid.pageBarHeight`, the large control step plus the gap 10 above and below, which is 56. Its side inset is `spacing20`. | `F DesignSystemMoleculeTests` prints `issues 0`, pictures of both forms |
| REQ-002 | The detail pane draws, in this order, a title with its facts, sections that each carry a title, and actions of equal width pinned at the bottom. Its width is `TranscriberFluidLength.sidePanel`, 284 to 344, which is about 300 at a 1120 point window. It stands on the raised surface with one leading hairline. Long content scrolls between the title and the actions. With nothing chosen it shows the empty state its host gives it. | `F DesignSystemOrganismTests` prints `issues 0`, pictures of the three states |
| REQ-003 | The selected plate is a fill with no highlight line, outline or weight change. The Increase Contrast edge stays. Floating panels keep their own top highlight. | `F DesignSystemMoleculeTests` prints `issues 0`, pictures of a list and a table before and after |
| REQ-004 | No page works differently. The same keys, clicks, menus, order and lengths hold as before. | `F TranscriberListSelectionTests`, `F MeetingsShortPageTests` and `F FolderBrowserTests` print `issues 0` |
| REQ-005 | Fluid scale: every part follows the window width through rem tokens, the size ladder and `TranscriberFluidLength`, and holds from the smallest window to 1920 points at 100, 150 and 200 percent. No free number is added. In a narrow bar the facts leave first, then the controls take a second line. The title and the search field never leave. The detail pane is folded away by its host under `TranscriberPageGrid.narrowBreakpoint` 760, and what it showed stays reachable as today. | Width tests in `F DesignSystemMoleculeTests` and `F SizeLadderTests` print `issues 0`, pictures with `@scale90` and at 150 and 200 percent |
| REQ-006 | No search and no scroll is slower than before. | `PerformanceBudgetTests` prints `issues 0`, with the numbers before and after |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-007 | A group heading carries its title at the left and optional facts, such as a count and a length, at the trailing end. A long title cuts before the facts do. | `F DesignSystemMoleculeTests` prints `issues 0` |
| REQ-008 | Underline tabs stand inside the page bar without a second hairline. The arrow keys, Home and End work as before. | `F DesignSystemMoleculeTests` prints `issues 0` |
| REQ-009 | The detail pane leaves its leading edge free for the resize edge of packet `144-resizable-panels`. Its width comes from one value a host can replace with a stored width. | `F DesignSystemOrganismTests` prints `issues 0` |
| REQ-010 | Keyboard and VoiceOver: bar controls are reached in reading order, pane sections and group headings read as headings. No part adds an animation. A part that moves follows Reduce Motion. | Accessibility tests in `F DesignSystemMoleculeTests` print `issues 0`, tried by the operator |
| REQ-011 | The components screen and the picture run show each part in its states: rest, selected, narrow, long names, many entries and empty. | `ScreenshotReferenceRenderTests` with `TRANSCRIBER_SCREENSHOT_RENDER=1` prints `issues 0` |
| REQ-012 | Catalogue, design system documents and changelog are true. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers of `scripts/checks/` pass |
| REQ-013 | Blocks the phase: each part is compared with the approved drawings in the first page phase that uses it, since no drawing shows a part alone. | `python3 ../scripts/drawing-check.py check 001` exits 0 |
| REQ-014 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Each drawn part that the app lacks or draws otherwise exists once in the design system.
- **SC-002**: All page suites pass unchanged.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A part is built that a page phase then finds too narrow | Medium | Each part takes slots and not page data. The first page to move may widen it |
| Risk | The plain plate is too quiet on a dark row | Low | Pictures are looked at, and the Increase Contrast edge stays |
| Dependency | Packet `144-resizable-panels` | Low | Only room is left for its divider, so neither packet waits for the other |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: A part measures nothing again when its page width stays the same.

### Security

- **NFR-S01**: The parts store and log nothing.

### Reliability

- **NFR-R01**: A missing slot leaves no gap and no empty line.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A title longer than the bar ends in one ellipsis and shows in full on hover.
- A bar with no facts keeps its title on the middle line.
- A detail pane with many sections scrolls and keeps its actions.
- A group with no entries draws no heading.
- The window stands at 520 points and 200 percent.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 12/25 | Two new parts and three small changes |
| Risk | 9/25 | One visible change on every list |
| Research | 5/20 | The app parts were read |
| **Total** | **26/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The planner settled the row height, the chip size, the owner of the resize edge and the state of the Today drawing, see `implementation-summary.md`.
<!-- /ANCHOR:questions -->

