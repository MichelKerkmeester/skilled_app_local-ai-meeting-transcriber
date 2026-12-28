---
title: "Feature Specification: Menus as wide as their content, the pointer everywhere, and full text on hover"
description: "Dropdown width from content with 16 point side padding, one shared pointer modifier, a tooltip for cut text, and the search window state at the top."
trigger_phrases:
  - "menus pointer tooltip"
  - "dropdown width and pointer"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/149-ui-quality-loop/001-menus-pointer-tooltip"
    last_updated_at: "2026-12-28T12:30:00Z"
    last_updated_by: "layout-specs"
    recent_action: "Authored the child packet from the approved plan and the lane order of 28 December"
    next_safe_action: "The main session records the order in the parent loop"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-specs-149-001"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Menus as wide as their content, the pointer everywhere, and full text on hover

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator feedback of 2026-12-28 |
| **Status** | In Progress |
| **Created** | 2026-12-28 |
| **Branch** | `join-1225` |
| **Parent Spec** | ../spec.md |
| **Phase** | 1 of 10 |
| **Predecessor** | None |
| **Successor** | 002-meetings-week-and-ready-rows |
| **Handoff Criteria** | The shared pointer, cut-text tooltip and measured menu width stand and pass their tests |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

**Scope Boundary**: The shared menu width and padding, the shared pointing-hand and cut-text tooltip modifiers, and the search window empty state. The pages only wire the shared parts.

**Dependencies**:
- none. The owner put this order first on 28 December because others use its parts

**Deliverables**:
- Measured menu width, padding and caller audit
- Shared pointer modifier in `design-system/atoms`
- Cut-text tooltip modifier in `design-system/atoms`
- Search window state at the top
- Tests, pictures, component pages and docs
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The owner wrote: "each dropdown item should have a defined padding, like 1 rem on sides. Than the width of the dropdown would be based on max width of content so the longest dropdown item defines width." The owner also wrote that "most buttons, inputs etc dont show a proper OS cursor" and expects the click hand; that "any element that truncates like start meeting button should show tooltip with full text when hovered"; and with a picture of the search window: "That search everything stuff should not be centered in container but aligned to top with proper padding".

### Problem Statement
Every dropdown guesses its width from a letter count and a 220 point floor, so the Filter menu on Meetings is about twice as wide as its longest row. Many buttons and fields show the wrong or no pointer, cut text gives no full text on hover, and the global search empty state floats in the middle of the body.

### Purpose
Menus are as wide as their measured content with one side padding, every clickable part shows the right pointer, cut text shows its whole text on hover, and the search window starts at the top on the same edge.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ grep -n "listWidth\|220" app/native/sources/native-app/design-system/organisms/menu-panel.swift | head -3
119:    static let listMinWidth: CGFloat = 220
132:    /// The fitted width of a list: content estimate clamped to 220 and 330, never narrower than
135:    static func listWidth(sections: [TranscriberActionSection], width: CGFloat?, triggerWidth: CGFloat) -> CGFloat {
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- **A. Dropdown width:** one 16 point side padding token (1 rem at 100 percent) for every menu row, section title and the "More below" foot share that left edge. Measure the real text in the real font and zoom including mark, icon, title, value, key cap, chevron and gaps; no letter count, also not in `popUpWidth` or `SettingsLayout.menuWidth`. The widest row on this page of the menu sets the width; the selected row shows a Return key cap whose room counts for every row so width never jumps while selection moves; the scroll bar never lies over a row. A submenu page takes its own width, stays inside its window and keeps its anchored edge. Least width only what content needs; a pop-up over its field stays at least as wide as the field; a filter field keeps room. Most width keeps present upper limits, a description wraps, a name is cut with full name on hover. Leave Command-K and custom panels with a calendar at their own width; name every fixed-width caller, remove it unless it has a reason and give the reason. Right-click menus follow the same rules.
- **B. The pointer:** one shared modifier in `design-system/atoms` gives the pointing hand over everything a click acts on, the text cursor over the whole field (padding and icon included) and the arrow over everything else and over a disabled control. macOS 15 gets `pointerStyle`; macOS 14.2 gets the hand through the hover route. Put it into the shared styles and parts: every `ButtonStyle`, menu triggers and pop-ups, dropdown rows, tabs, switches, check boxes, radio choices, sliders, chips, links, list and table rows that open something, side nav, cards, calendar blocks, sort heads, fields and search fields. Drag grips keep the open and closed hand and panel edges the resize pointer: `DragHandCursorOwner` stays the owner and wins. `path-bar.swift` and `person-card.swift` own copies are replaced. The pointer returns to the arrow when a view disappears, a menu closes or a window loses focus; a floating panel that never takes focus shows it too. No page body runs again because the pointer moves, proved by present row and scroll speed tests. A convention check fails a clickable part outside the shared styles without the modifier, with a short list of reasoned exceptions.
- **C. Cut text:** one shared modifier in `design-system/atoms` knows whether the text is really cut at this width and zoom and only then gives the full text as the system tooltip (`.help`) over the whole element: button, row, tab, chip, table cell, dropdown row, page head, breadcrumb, field value, card, calendar block. An element with an existing explanation or shortcut keeps it; when cut, the full text comes first, then the explanation. Put it in the shared parts first (button label, icon label, list row, side nav rows, menu rows and triggers, tabs, chips, badges, table cells, page bar, pane head), then every remaining `lineLimit` and `truncationMode` in `native-app`; text over several lines ending in dots counts. A hidden name in Private mode never shows in a tooltip. Every meeting block in the week on Meetings and in Calendar day, week and month gives its full title with its time on hover, also over the part beside Join; a short block whose second line does not fit counts as cut. The Join button keeps its own tooltip and hand. These blocks share one parent part; tests cover a block of the week and each Calendar view. VoiceOver reads the full text, never the dots, not twice. No measuring in every pass of a long list: measure once per text and width, or on hover; scroll speed tests stay inside limits. Tests fail on present code: Start meeting at narrow side nav gives full text, the same button at full width gives no doubled text, a cut meeting name in a list row, a chip, a table cell and a dropdown row; a convention check names one-line text in a shared part without the modifier, with reasoned exceptions.
- **D. Search window state:** the empty line and its buttons stand at the top, on the same side edge as the search field icon, 20 points above the line and the same step under the last row of buttons, with the gap of the present parts. The window is as high as that content needs before a search and grows for results without a jump under the pointer. The same top and edge for "no results", "loading" and an error. Check the page searches that share this empty state. The Quill and Cotypist buttons leave through packet 148.
- **Docs and proof:** component pages and pictures of the menus, DESIGN.md, feature catalog, the rule in the code skill (unpushed changelog v0.1.7.0), `app/changelog/v0.1.1.0.md` in short lines. Pictures at 100 and 150 percent into `live/menu/round-1` for every dropdown kind, before beside after, each looked at. Pictures cannot show the pointer: say so and list five places a person should try.

### Out of Scope
- The Quill and Cotypist buttons in the search window; packet 148 removes them.
- The command-K panel and custom panels with a calendar keep their own width.
- Drag grips and panel edges keep `DragHandCursorOwner` and the resize pointer.
- Changing page behaviour beyond wiring the shared parts; the menu panel behaviour stays as it is.
- Speed test limits stay unchanged.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| | `app/native/sources/native-app/design-system/organisms/menu-panel.swift` | Modify | Row padding, measured width, submenu width, key cap room |
| | `app/native/sources/native-app/design-system/atoms/` (new pointer and tooltip parts) | Create | Shared pointer and cut-text tooltip modifiers |
| | `app/native/sources/native-app/design-system/` shared styles and parts | Modify | Apply both modifiers to buttons, fields, rows, tabs, chips, badges, tables, side nav |
| | `app/native/sources/native-app/path-bar.swift`, `person-card.swift` | Modify | Replace own pointer copies |
| | `app/native/sources/native-app/global-search-panel.swift` | Modify | Empty, no-results, loading and error states at the top |
| | `app/native/tests/transcriber-tests/` | Modify | Failing-first tests, convention checks, calendar block tests |
| | `app/design-system/`, `app/feature-catalog/`, `app/changelog/v0.1.1.0.md`, `sk-code--skilled-transcriber/` | Modify | Component pages, pictures, catalog, changelog, skill rule |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/organisms/menu-panel.swift
app/native/sources/native-app/global-search-panel.swift
app/native/sources/native-app/design-system/atoms/button-style.swift
app/native/sources/native-app/design-system/DESIGN.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | Every dropdown row has one 16 point side padding token and section titles and the More below foot share the left edge, in every dropdown including right-click menus. |
| REQ-002 | The width of each menu page comes from the measured real text in the real font and zoom; no letter count remains, also not in popUpWidth or SettingsLayout.menuWidth. The widest row on this page sets the width; the selected row key cap room counts for every row, so width never jumps when selection moves; no scroll bar lies over a row. |
| REQ-003 | A submenu takes its own width, stays inside its window and keeps its anchored edge. Least width is what content needs, a pop-up over its field is at least as wide as the field, a filter keeps room for its field, a long description wraps and a long name is cut with its full name on hover. |
| REQ-004 | Every caller with a fixed menu width is named, removed unless it has a reason, and the reason is given; Command-K and custom panels with a calendar keep their width. |
| REQ-005 | One shared pointer modifier gives the hand over clickable parts, the text cursor over the whole field and the arrow elsewhere and on disabled controls, with macOS 15 pointerStyle and the hover route on macOS 14.2. It is used by every ButtonStyle, trigger, row, tab, switch, check, radio, slider, chip, link, side nav, card, calendar block, sort head, field and search field; drag grips keep their own owner; path-bar and person-card copies are replaced. |
| REQ-006 | The pointer returns to the arrow on disappear, menu close or window focus loss; a non-focus floating panel shows it; no page body reruns because the pointer moves; a convention check fails a clickable part without the modifier, with reasoned exceptions. |
| REQ-007 | One shared cut-text modifier knows whether the text is really cut at this width and zoom and only then gives the full text over the whole element with `.help`; existing explanations stay after the full text; it is in the listed shared parts and every remaining lineLimit and truncationMode; calendar week and day, week and month blocks show full title and time, including beside Join; Private mode hides a name; VoiceOver reads the full text once; measuring is cheap. |
| REQ-008 | The search window empty line and its buttons stand at the top on the side edge of the search field icon, 20 points above the line and the same step under the last row of buttons; the window is as high as content needs before a search and grows without a jump; no-results, loading and error use the same top and edge on every page search that shares the empty state. |
| REQ-009 | Tests that fail on the present code cover: the width of the Filter menu equals its longest row plus padding, a submenu does not widen the first list, no width change when selection moves, the pointer kind for each shared control enabled and disabled, Start meeting full text at narrow width and no doubled text at full width, a cut meeting name in a list row, a chip, a table cell and a dropdown row, and calendar blocks for the week and each Calendar view. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-010 | Pictures of every dropdown kind at 100 and 150 percent stand before beside after in `live/menu/round-1` and each was looked at; the report says pictures cannot show the pointer and lists five places to try. |
| REQ-011 | The convention checks for pointer and cut text print no unexpected failure and print their reasoned exception lists. |
| REQ-012 | Component pages and pictures of the menus, DESIGN.md, feature catalog, the code skill rule in v0.1.7.0 and `app/changelog/v0.1.1.0.md` follow in the same change. |
| REQ-013 | Row and scroll speed tests stay inside their limits, and the suites run with the order's filter. |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: The tests that fail on the present code pass, and the Filter menu width equals its longest row plus 16 points and a Return key cap.
- **SC-002**: No menu has a letter-count width, no row is ever wider than its content, and a selected row never changes the menu width.
- **SC-003**: The pointer and cut-text convention checks pass with short reasoned exception lists; the calendar block tests pass.
- **SC-004**: `Menu|PopUp|Sidebar|Tooltip|Dropdown|ContextMenu|Cursor|Button|Settings|Dictionary|Meetings|DesignSystem|Convention|SizeLadder|ComponentPages` suites print `issues 0`, pictures at 100 and 150 percent are filed and read, and the docs check.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Dependency | Other orders rest on the pointer and tooltip parts | Later orders wait or redo work | Land this order first; share the two modifiers |
| Dependency | The lane worktree is based on `join-1225` | A clash in shared parts | Small edits in shared files and join first |
| Risk | A long menu list re-measures every pass | Slow scrolling | Measure once per text and width or on hover; keep speed tests inside limits |
| Risk | A shortcut or explanation tooltip is overwritten | Lost keyboard help | Full text comes first, then the explanation |
| Risk | A macOS 14.2 fallback differs from pointerStyle | Wrong pointer on older systems | Test both paths through the shared modifier |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
- **NFR-P01**: The pointer and cut-text modifiers add no body run of a page on pointer move; row and scroll speed tests stay inside their limits.
- **NFR-P02**: Measuring text for width and tooltip is done once per text and width, or on hover, not in every pass of a long list.

### Security
- **NFR-S01**: A hidden name in Private mode never stands in a tooltip.
- **NFR-S02**: No menu or tooltip shows text from the real library in tests; invented content is used.

### Reliability
- **NFR-R01**: The pointer returns to the arrow when a view disappears, a menu closes or a window loses focus.
- **NFR-R02**: Existing explanations and shortcuts on a tooltip stay.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Empty input: a menu with no rows keeps least width from its field or 0 content, and a search with no query shows the top empty state.
- Maximum input: a long name stops at the upper limit with wrap for a description and cut plus full hover text for a name; the scroll bar never lies over a row.
- Failure path: a submenu wider than the window clamps inside and keeps its anchored edge; a floating panel that never takes focus still shows the pointer.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 18/25 | Shared parts, menus, pointer, tooltip and search window |
| Risk | 13/25 | Touches every shared part and page cursor |
| Research | 6/20 | The owner remarks and menu code are read; layout measured in code |
| **Total** | **37/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- **Not decided:** the short list of reasoned exceptions for the two convention checks; it is written in the report as the work finds them, each with its reason.
- **Not decided:** which fixed-width callers keep their width and on what reason; the audit names each caller and the reason in the report.
- **Not decided:** the five places a person should try for the pointer; the lane report lists them.
- **Not decided:** nothing about the Quill and Cotypist buttons here; packet 148 removes them.
<!-- /ANCHOR:questions -->

---
