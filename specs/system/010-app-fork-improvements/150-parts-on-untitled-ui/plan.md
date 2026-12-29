---
title: "Implementation Plan: Rebuild the shared parts on Untitled UI"
description: "One token translation, the shared parts rebuilt in Swift in four groups, each drawn and answered before it is built, atoms first."
trigger_phrases:
  - "parts on untitled ui plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Rebuild the shared parts on Untitled UI

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app, AppKit where the present parts use it |
| **Storage** | None changed; no user data touched |
| **Testing** | Swift Testing design system, token, component page and speed suites; pictures at 100 and 150 percent |

### Overview
The Untitled UI open library is pinned at commit `1d8cefc` and read as a shape reference only. Its dark tone ladder translates to our tokens once in `tones.md`; corners, gaps, heights and states follow `radii.md`, `tabs.md`, `map.md` and `gray.md`. Four groups are drawn first, each built in the present Swift files and names only after the owner answers.

All four groups are built and joined in `4b155fec1`. Group heads are `d5c8842a1`, `b0f141952`, `33ccacdf7` and `08307c7ea`. The verification of the joined head stays open.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] The lane worktree is based on `join-1225`
- [ ] The drawing of the group stands and the owner has answered it
- [ ] `tones.md`, `map.md`, `radii.md`, `tabs.md`, `gray.md` and `type-findings.md` are read with the seven rules

### Definition of Done
- [ ] `python3 specs/system/010-app-fork-improvements/149-ui-quality-loop/scripts/verify_item.py parts-drawing` and `parts-build` print PASS
- [ ] Design token, convention, manifest, catalog, component page and speed suites print `issues 0`
- [ ] Convention, catalog and playbook checkers print `violations=0`
- [ ] `validate.sh --recursive --strict` prints `RESULT: PASSED`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
One token translation, then shared parts rebuilt in place

### Key Components
- **Tones and tokens**: their dark page, raised, hover, border, strong border and three text steps each map to one token of `tokens/theme.swift`. `tones.md` is the table; no new colour is added.
- **Corner tokens**: the corner of each part is a named token from `radii.md`, with the nesting rule (for example 7 inside 8).
- **Button and button group**: one Button with kinds primary, secondary, tertiary, link, destructive, destructive tertiary and recording, plus an icon-only form; one Button group replaces the segmented control and the capture mode switch. A button without fill at an edge keeps its content on the line and lets padding and fill hang over.
- **Tabs**: one Tabs part, underline form, with `gapSides`, the whole bar height as its area, and the first and last word on the content edge. Toolbar tabs go.
- **Input, menus, marks and surfaces**: one Input with search placements; menu and pop-up rows with 16 point side padding, measured width, key caps and built-in tooltip; badges, tags, avatars, progress, empty state, loading; tables, panes, dialogs and sidebars get their corners and inks.
- **Text roles**: four sizes 11, 13, 16 and 20, with the old roles pointing to them and the unused role removed.

### Data Flow
The drawing workers write three columns per part (their dark part, ours now, ours new) and the places it appears. The owner answers in the lane artifact. The build takes that answer, changes the shared part, and every page follows through the shared Swift code. The main session joins one group at a time and runs the design system, convention and speed checks.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| `tones.md`, `tokens/theme.swift`, `tokens/palette.swift` | Colours and roles | map one token per place, no new colour | `DesignTokenExportTests`, `TranscriberColorRolesTests` |
| `atoms/button-style.swift` | Button kinds and shapes | rebuild kinds, heights kept 22/28/36, loading, disabled fade | `DesignSystemConventionTests`, pictures |
| `molecules/segmented-control.swift`, `capture-mode-switch.swift` | Segmented control and capture switch | one joined Button group, key cap slot, ring on item | design system suites and pictures |
| `molecules/underline-tabs.swift`, `toolbar-tabs.swift` | Underline and toolbar tabs | one Tabs; toolbar tabs removed | component page and `DesignSystemManifestTests` |
| `organisms/action-panel.swift`, `menu-panel.swift` | Menus, dropdowns, Command-K | measured width by content, 16 point padding, one key cap | menu suites and `verify_item.py` checks |
| `organisms/editable-table.swift`, `card.swift`, `detail-pane.swift`, `sidebar-view.swift` | Tables, cards, panes and side nav | new corners, inks and button faces | component pages and pictures |
| `atoms/field-style.swift` | Fields and search | one Input with icon 14 and control text | field suites and pictures |
| `gray.md` lines in `app/native/sources/native-app` | Gray inks | white names and actions, off white read text, gray only for what may be skipped | `TranscriberColorRolesTests` and pictures |

Required inventories:
- Every use of the four old tab looks: `git grep -n "TranscriberSegmentedControl\|TranscriberUnderlineTabs\|TranscriberToolbarTabs" -- app/native/sources/native-app`.
- Every raw corner, colour and text size: `python3 -I scripts/checks/convention_check.py app`.
- The 71 parts with no Untitled UI example: the list in `map.md`, checked part by part in group order.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Follow the ordered tasks in `tasks.md`. It owns the Setup, Implementation and Verification phase checkboxes and task state. Each group is drawn, answered, then built, atoms first; group 1 is approved and builds in the order of `order-build-1.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Tokens, roles, corner tokens, text sizes, part parity | `DesignTokenExportTests`, `DesignTokenRoleTests`, `DesignSystemManifestTests` |
| Unit | Button, button group, tabs, fields, menus, badges, tables, panes | `DesignSystemConventionTests`, `ComponentPagesTests`, present page suites |
| Visual | Every group's parts in all states and pages at 100 and 150 percent, 1024 to 2560 wide | pictures filed under `drawings/group-N/` |
| Performance | Drag, scroll and resize inside their limits | `PerformanceBudgetTests` |
| Documents | Component pages, DESIGN.md, code skill, catalog, README | convention, catalog and playbook checkers |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Owner's answer to group 1 | Internal | Given: primary A, text sizes B, radii, tabs gap | Group 1 built and joined in `4b155fec1` |
| Owner's answers to groups 2, 3 and 4 | Internal | Given in `decision-record.md` | Groups 2 to 4 built and joined in `4b155fec1` |
| Packets 148, 151 and 146 joins | Internal | Run beside it | One group joins after its earlier join; shared edits by hand |
| Shared heavy build slot | External | One line at low priority | Builds and pictures wait |
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a page suite, speed test or picture check fails for a reason of the group just built.
- **Procedure**: revert the commits of that group. Tokens and roles revert with the parts that used them; no stored data changes.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Group 1 draw ──► answer ──► build (atoms, parts)
Group 2 draw ──► answer ──► build
Group 3 draw ──► answer ──► build
Group 4 draw ──► answer ──► build ──► blanket checks and docs
```

| Phase | Depends On | Blocks |
|---|---|---|
| Group 1 | Owner answer of 28 December | Group 2 and later groups on shared tokens |
| Group 2 | Group 1 join and owner answer | Group 3 and 4 on menu and field parts |
| Group 3 | Group 1 and owner answer | Group 4 on badge and mark parts |
| Group 4 | Group 1 and owner answer | Blanket checks, pictures and README |
| Verification | Every group built | Close |
<!-- /ANCHOR:phase-deps -->

---
