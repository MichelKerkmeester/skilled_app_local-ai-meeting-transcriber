---
title: "Feature Specification: Rebuild the shared parts on Untitled UI"
description: "The shared parts take the shape of Untitled UI's open library on our tokens, drawn in four groups and each built after the owner's answer."
trigger_phrases:
  - "parts on untitled ui"
  - "shared parts rebuild"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Rebuild the shared parts on Untitled UI

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator decision of 2026-12-28 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent** | `specs/system/010-app-fork-improvements` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator said the app feels slow and its sketchy parts should be based on Untitled UI. On 28 December the operator chose: "we base it on their but use our tokens etc, but try to keep it similar to untitled regarding, if they use a dark tone or light tone, etc. But ofcourse ours is dark mode". For group 1 the operator answered: primary button A, text sizes B (four: 11, 13, 16, 20), radii of Untitled UI, tabs without dead gap (padding inside, outer sides optional), pressed tab rounded, week bar must show the ordered head (mtg order-fix C), gray only for what you may skip (rule 7).

### Problem Statement
Our shared parts carry mixed shapes, corners, heights, inks and seven controls that do the same job. Pages built on them look unlike a coherent Mac interface, and the weak parts stay weak.

### Purpose
The parts are rebuilt in Swift in the present files and names on our tokens, following Untitled UI's dark theme order and shapes, so every page follows by itself.

### Built state

All four groups are built and joined in `4b155fec1`. Group 1 head is `d5c8842a1`.
Group 2 head is `b0f141952`. Group 3 head is `33ccacdf7`. Group 4 head is
`08307c7ea`. The groups 1 to 3 join is `3d199238d`. The group 4 join is
`4b155fec1`. Round 56 on `84606f426` ran 10,215 tests with 7 failed tests and
a passed speed test. Commit `ae6ef5e65` on `layout-parts` carries the repairs
for the style, switch, label and manifest failures. The join of group 4 in
`4b155fec1` had no conflicts, checks 0 and looked-at pictures. The full test
after `4b155fec1` has not ended in the sources used here.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git grep -l "struct TranscriberSegmentedControl\|struct TranscriberUnderlineTabs\|struct TranscriberToolbarTabs" -- app/native/sources/native-app/design-system
app/native/sources/native-app/design-system/molecules/segmented-control.swift
app/native/sources/native-app/design-system/molecules/toolbar-tabs.swift
app/native/sources/native-app/design-system/molecules/underline-tabs.swift
$ git grep -l "TranscriberSegmentedControl" -- app/native/sources/native-app | wc -l
18
$ git grep -l "TranscriberUnderlineTabs" -- app/native/sources/native-app | wc -l
7
```
Four kinds of tabs do the work of two, and the segmented control stands in eighteen places.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Four groups drawn first with the real Untitled UI part in dark, ours now and ours new, in all states and on the named pages, each built after the answer of the owner.
- Group 1: tabs, buttons, button groups, corners, text sizes and inks. Group 2: dropdowns with rows, sections, submenus and key caps, right-click menus, selects and pop-ups, a select with a filter field, search fields, the search window, the Command-K panel, tags, filter chips and removable chips. Group 3: badges, tags, avatars, progress, empty states, loading, switches, checks and sliders. Group 4: tables, panels, dialogs, sheet footers, sidebar, cards and empty pages.
- A fixed translation of tones: their dark theme order page, raised, hover, border, strong border, and text in three steps maps to our tokens in the same place. No new colours, no white buttons, selected tab lighter than its track.
- From their source one-to-one: padding, gaps, corners, heights, icon sizes, states and behaviour. Exceptions only where one of the seven rules or a Mac habit asks for it, each with its reason.
- The measured list of text sizes and its proposal come with group 1; the owner chose B, four sizes 11, 13, 16 and 20. Old roles point to the new ones and the unused go.
- Parts that do the same job are merged: one Button with kinds, one Icon button, one Button group in place of the segmented control and capture mode switch, one Tabs in place of underline tabs, the toolbar tabs gone, one Input, one notice, one Key cap.
- Nothing from their paid part is copied. `THIRD-PARTY-NOTICES` names Untitled UI's MIT licence and the pinned commit `1d8cefc`.
- The 71 parts that name no Untitled UI example today are checked; where an open example exists it is added, where none exists the part follows the same steps.
- Documents and tests follow in the same change: component pages with pictures, DESIGN.md, code skill, feature catalog, changelog and README pictures.

### Out of Scope
- React in the app. The parts are rebuilt in Swift in the present files and names.
- Any new colour, white button, raw corner or raw text size outside the four chosen.
- Copying any paid Untitled UI part or any code under another licence than the open MIT library.
- Look changes that contradict the seven interface rules in `app/design-system/DESIGN.md` and the lane notes.
- Installing or pushing without a new yes.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/design-system/` (tokens and shared parts under `app/native/sources/native-app/design-system/`) | Modify | Token roles, tones, corners, button, button group, tabs, fields, menus, marks, surfaces |
| `app/native/sources/native-app/design-system/atoms/button-style.swift`, `field-style.swift`, `trigger-chrome.swift`, `key-cap.swift` | Modify | Button kinds, Input, triggers, key cap |
| `app/native/sources/native-app/design-system/molecules/segmented-control.swift`, `underline-tabs.swift`, `toolbar-tabs.swift`, `capture-mode-switch.swift` | Modify/Delete | One Button group and one Tabs; dead gaps removed |
| `app/native/sources/native-app/design-system/organisms/action-panel.swift`, `menu-panel.swift`, `editable-table.swift`, `card.swift`, `detail-pane.swift`, `sidebar-view.swift` | Modify | Menu rows, tables, cards, panes and side nav follow the new parts |
| `app/native/tests/transcriber-tests/` | Modify | Design system, token, component page and speed tests; pictures at 100 and 150 percent |
| `app/design-system/`, `app/feature-catalog/`, `app/changelog/`, `THIRD-PARTY-NOTICES`, `sk-code--skilled-transcriber/`, `README.md` | Modify | Component pages, pictures, catalog, changelog, licence and skill |
| `specs/system/010-app-fork-improvements/150-parts-on-untitled-ui/drawings/` | Create | Four drawn groups and the owner's answers as they come |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/atoms/button-style.swift
app/native/sources/native-app/design-system/molecules/segmented-control.swift
app/native/sources/native-app/design-system/molecules/underline-tabs.swift
app/native/sources/native-app/design-system/organisms/action-panel.swift
app/design-system/DESIGN.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | Four groups are drawn first with the real Untitled UI part in dark, ours now and ours new, in all states and on the named pages; each group is built only after the owner's answer. |
| REQ-002 | One fixed translation of tones maps their dark theme order to our one token per place, with no new colour, no white button and a selected tab lighter than its track. |
| REQ-003 | Padding, gaps, corners, heights, icon sizes, states and behaviour come from their source one-to-one. An exception stands only for one of the seven rules or a Mac habit, with its reason in the component page. |
| REQ-004 | Text sizes are the measured proposal A/B judged once in group 1; the owner chose four sizes 11, 13, 16 and 20, old roles point to the new ones and the unused go. No text size outside the four stands. |
| REQ-005 | Parts that do the same job are merged: one Button with kinds, one Icon button, one Button group for the segmented control and capture mode switch, one Tabs for underline tabs, toolbar tabs gone, one Input, one notice, one Key cap. Atoms are built first. |
| REQ-006 | Nothing from a paid part is copied, `THIRD-PARTY-NOTICES` names the MIT licence and commit `1d8cefc`, and the 71 parts with no example today are each checked: add an open example where it exists, otherwise follow the same steps. |
| REQ-007 | Every new part uses our tokens only; no raw colour, raw corner or raw size comes in, and a check fails when one does. |
| REQ-008 | Speed tests stay inside their limits after the rebuild. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-009 | Component pages with pictures, DESIGN.md, code skill, feature catalog, changelog and README pictures change in the same commits. |
| REQ-010 | A check proves the page pictures at 100 and 150 percent and the states of the new parts, and every exception list is short and reasoned. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py parts-drawing` prints PASS for the four drawn groups.
- **SC-002**: `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py parts-build` prints PASS after each group is built on the owner's answer.
- **SC-003**: `DesignTokenExportTests`, `DesignTokenRoleTests`, `DesignSystemConventionTests`, `DesignSystemManifestTests`, `DesignSystemCatalogTests`, `ComponentPagesTests` and `PerformanceBudgetTests` print `issues 0`.
- **SC-004**: The convention, catalog and playbook checkers print `violations=0`, and `app/design-system/` checks print `issues 0`.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | Packet 151 measures speed and packet 148 removes the two features | A shared file joins by hand | Build per group after the earlier joins; keep edits in the shared parts |
| Dependency | The owner's answers to groups 2, 3 and 4 | No group starts building before its answer | Each group stays a drawing until the answer is recorded in the packet |
| Risk | Their heights (32 to 40) would grow every row | Medium | Keep our heights 22, 28 and 36 by the seven rules; only shapes and corners follow |
| Risk | A new raw colour or corner slips in | Medium | Token and convention tests fail on any raw value; one token per tone place |
| Risk | Paid part code enters by accident | High | Only the open MIT library at `1d8cefc` is read; `THIRD-PARTY-NOTICES` names it and nothing paid is opened |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: Drag, resize and scroll stay within one frame and the other speed budgets stay inside their limits after each group.
- **NFR-P02**: The new parts add no second view tree per row.

### Security
- **NFR-S01**: No private picture or meeting content goes to a drawing worker; drawings use the invented library only.
- **NFR-S02**: No paid Untitled UI material is opened, stored or copied.

### Reliability
- **NFR-R01**: Every page that shares a rebuilt part keeps all its functions and states, proved by the present suites and pictures at 100 and 150 percent.
- **NFR-R02**: A part with no open Untitled UI example keeps a documented reason and follows the same steps.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: a group with no open Untitled UI example for a part follows the same token, corner and state steps and says so in its component page.
- Maximum input: a long name in a tab, button, chip or menu row still follows the cut or wrap rule with a tooltip where it is cut.
- Failure path: an answer to a group that asks for a paid part or a new colour stops that group and is reported to the owner; no part is built on it.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 22/25 | Four groups, shared tokens, parts and every page through them |
| Risk | 15/25 | Many pages share the parts; visual regressions |
| Research | 10/20 | The map, tones, corners, tabs and gray lists already stand in the lane |
| **Total** | **47/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Answered:** the owner's answers to groups 1 to 4 exist in `decision-record.md`. All four groups are built and joined in `4b155fec1`.
- **Open:** the full test on `4b155fec1` has not ended in the sources used here. Round 56 on `84606f426` had 7 failed tests. Commit `ae6ef5e65` repaired them. That run is not a full passing run on the joined head.
- **Open:** the new tests were not run against the old code in any group report.
- **Open:** the group reports record partial suite reruns. Group 2 did not rerun all 86 suites after its last fixes. Group 4 ran all suites once before its fixes and then 139 suites. Group reports record the speed test passing before later small fixes.
- **Open:** some pictures are not drawn or not looked at. Group 1 says six pictures show the old look and its picture look was a sample. Group 3 has no picture of the Pick dates panel and did not redraw filed page screenshots. Round 56 drew 1,311 pictures that were not looked at and not filed.
- **Open:** the reports record differences from the drawings and items not built. Group 2 keeps chips with a sorting button. Group 3 point 3 is not built there. Group 4 has no loading or failed delete states and no full tooltip sweep. The reports list the remaining differences.
- **Open:** the `verify_item.py parts-drawing` and `parts-build` checks are not recorded in the sources used here.
<!-- /ANCHOR:questions -->

---
