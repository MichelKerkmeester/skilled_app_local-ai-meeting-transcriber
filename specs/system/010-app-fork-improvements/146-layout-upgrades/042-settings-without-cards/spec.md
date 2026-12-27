---
title: "Feature Specification: Settings without cards"
description: "Every settings page as a flat form with hairline rows, more room between groups and gray capital headings in the row name style."
trigger_phrases:
  - "settings without cards"
  - "phase 42 settings without cards"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Settings without cards

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, approved layout |
| **Status** | In Progress |
| **Created** | 2026-12-27 |
| **Branch** | `layout-set` |
| **Parent Spec** | ../spec.md |
| **Phase** | 42 of 42 |
| **Predecessor** | 036-design-system-library |
| **Successor** | None |
| **Handoff Criteria** | Every settings page is a flat form. Headings match row names. No card form style stands |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 42** of the Build the approved page layouts specification.

**Scope Boundary**: The layout of the settings groups, their headings and the rows that open something. No setting, row, default or key changes.

**Dependencies**:
- Phase `023-settings-grouped-cards`: the groups, the search index and the section list this phase lays flat
- Phase `026-shortcuts-in-row`: the flat rows and hairlines this phase takes as the model for every page

**Deliverables**:
- The flat `form` style on every settings page, About and the settings search results
- `SettingsSectionHeading` in gray capitals in the row name style, on Shortcuts too
- A hover plate on a disclosure row that opens something
- The card form style removed with its last user
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The order for this phase: every settings page gets the layout of Shortcuts. No cards. Thin lines between rows. More space between groups. A section heading is all capitals and gray in exactly the same text style as a row name. Shortcuts gets the same heading. The capitals come from the view. No setting, row, default or key is added, removed or renamed.

### Problem Statement
The settings panes draw each group in a raised card in the card form style. Shortcuts and Models already draw flat. Headings stand in three styles: the pane title over a card, a 12 point semibold in the flat form and the prominent list heading on Shortcuts. A found row in search sits in a card of its own. A disclosure row brightens under the pointer but has no plate.

### Purpose
One form for every settings page. A person reads the groups apart by space and hairlines, and a heading never looks heavier than the settings under it.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root on the code before this phase.

```text
$ grep -rn 'formCard' app/native/sources --include='*.swift'
settings-view.swift:500 .environment(\.settingsGroupStyle, .formCard)
about-view.swift:165 .environment(\.settingsGroupStyle, .formCard)
settings-section-list.swift:642 .environment(\.settingsGroupStyle, inCards ? .formCard : hostStyle)

$ grep -n 'captionSemibold\|paneTitle' app/native/sources/native-app/design-system/organisms/setting-row.swift
276: .font(TranscriberTheme.captionSemibold())
290: .font(TranscriberTheme.paneTitle())

$ grep -n 'showsDivider' app/native/sources/native-app/shortcuts-view.swift
TranscriberListSectionHeader(... style: .prominent ...)

$ grep -n 'func body()' app/native/sources/native-app/design-system/tokens/theme.swift
body() is font size 14 regular. captionSemibold() is font size 12 semibold.
```

The settings row name takes `TranscriberTheme.body()`. The shortcut row name takes the list title size of 13 points regular. The flat form heading took 12 points semibold, and the card form heading took the pane title. Dividers between rows already stand in the pane content, so the flat form only drops the card around them.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Draw every settings pane group in the flat `form` style: General, Meetings, Dictation, Notifications, Calendar, Privacy, Appearance and Experimental through `SettingsGroup`, and About through its own groups
- Draw the settings search results flat, with a hairline under each group, in the form column
- Draw the loading skeleton flat, with a hairline between its rows and after each group
- Give `SettingsSectionHeading` one text style: gray capitals in the row name style. The view uppercases the title. VoiceOver reads the title as it stands in copy
- Give Shortcuts the same heading in its row name size, with the same top and bottom space it has today and a hairline over later groups
- Lay a hover plate over a full width disclosure trigger on settings pages and dictation formatting
- Remove the card form style, its branches and its last users
- Check Models, the People speaker settings sheet and onboarding. They hold no settings group, so they keep their own rows

### Out of Scope
- Changing a setting, a row, a default, a key, a control or a word in copy
- Removing the card style. Pages outside settings keep the default card look
- Turning model cards into rows. Calendar blocks and the About version block draw flat in Settings
- Changing what the recording indicator previews draw. Their rows take the flat form of the Appearance drawing

### What changes for the person
- Groups no longer stand in raised cards. Rows stand apart by hairlines, with a hairline under each group
- More space stands over each group heading
- Every group heading reads in capitals and gray, at the size and weight of the row names under it
- A disclosure row shows a plate under the pointer over its full width
- A found row in settings search stands flat in the form column, with the same heading and hairlines

### The pages, as drawn

Meetings (settings-1): groups Recording, Before a meeting and During a meeting. Indented sub rows under Stop recording automatically and under Show a full-screen notice. A disclosure row, Advanced call-end timing, as one button over its full width. Appearance (settings-2): Menu bar and sounds, Recording indicator with its style rows and previews. Shortcuts (settings-3): Recording, Dictation, Quill and Computer Use, and Chat groups, each heading in capitals and gray at the row name size.

The drawings set row names and headings at semibold. Both take the headline token, and Shortcuts the semibold at its 13 point row size, the heading gray and the name off white. The drawing frame is wider than the picture run frame. The worktree tokens and size ladder win over drawing numbers.

### Decisions of the planner

- The heading default is the settings row name style. Shortcuts passes its row name size. Reason: a heading matches the rows under it on its own page, as the drawings set it
- Copy keeps sentence case. Reason: search, VoiceOver and the search index read the copy words
- The metric names that hold spacing values stay. Reason: search results, the skeleton and a footnote read them, and renaming values that did not change would move many files for no gain
- The About version block and the calendar blocks draw flat in Settings. Reason: they stand on settings pages. Models rows and the People sheet keep their cards, because they are not settings groups
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/organisms/setting-row.swift
app/native/sources/native-app/settings-view.swift
app/native/sources/native-app/settings-page.swift
app/native/sources/native-app/shortcuts-view.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | Every settings pane group and About draws in the flat form. No raised card stands around a group. Rows keep a hairline between them and a hairline under each group. More space stands over each heading than under it. | The picture run draws every pane. `--filter SettingsFormStyle` prints `issues 0` for the row and group heights |
| REQ-002 | `SettingsSectionHeading` is gray capitals in exactly the row name style: same size, same weight, same line height. Shortcuts heads its areas and Options with the same heading in its row name size. | `--filter SettingsFormStyle` prints `issues 0`. The source pins fail on the code before this phase |
| REQ-003 | The capitals come from the view. Copy, search and VoiceOver keep the normal words. | `--filter SettingsFormStyle` and `--filter SettingsGroupedCards` print `issues 0` |
| REQ-004 | No setting, row, default or key is added, removed or renamed. Dependent rows stay indented and disabled under their switch. | `--filter SettingsGroupedCards` prints `issues 0`, with its definition inventory |
| REQ-005 | A row that opens something is a button over its full width with a hover plate. | The picture run draws a disclosure row. The disclosure style source pin stands in the phase tests |
| REQ-006 | No card form style stands in the settings sources, their sources of pictures or their tests. | A search for the removed style name in the settings sources prints no match |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-007 | The settings search results and the loading skeleton are flat in the form column, with the form heading and hairlines. | The picture run draws a search and the loading state |
| REQ-008 | Models, the People speaker settings sheet, onboarding, calendar setup disclosures, dictation formatting and the Mistral group were checked. Each settings surface among them follows the flat form or keeps its own rows with a reason in the record. | The phase record names each surface and its outcome |
| REQ-009 | The page holds from the smallest window to a wide window, at 100 and 150 percent. Nothing is cut and no control overlaps another. | The picture run draws the smallest window and 150 percent |
| REQ-010 | Documents and the design system say what was built. The changed parts stand in `app/design-system/` with entry, page, picture and lists. | `bash L/check.sh . 6` prints no FAIL and violations=0. The design system checks print `issues 0` |
| REQ-011 | Blocks the phase: the built pages match their approved drawings settings-1 to settings-3. Each picture was opened beside its drawing and repaired or accepted with a reason and its source. The operator answer and the try in the running app stay open. | The pictures stand in the live folder round 1 with the sheet beside settings-1 |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A person cannot tell which settings page they are on by its chrome. Every page is the flat form.
- **SC-002**: A heading and the first row under it look like one text style in two voices, gray capitals over sentence case.
- **SC-003**: Every setting of today is still there, with the same value, key and action.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A block that relied on card padding sits against its neighbours in the flat form | High | The block part keeps its space above and below in every style. The pictures cover notices, pickers and disclosures |
| Risk | A tall row control moves onto the first line where the card centred it | Medium | The form placement is the Shortcuts placement. The height tests pin both steps |
| Risk | Search results lose the column their rows stood in | Medium | The column flag keeps its width and inset work. Only the card chrome and its padding rule leave |
| Dependency | Phase 023 and phase 026 | Medium | Their groups, dividers and search index stay. This phase changes only the chrome around them |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: No row, search or scroll step builds more than today. The change removes views instead of adding them.

### Security

- **NFR-S01**: No document names a real person, meeting or company. Pictures use the invented fixture data of the render suite.

### Reliability

- **NFR-R01**: Search, anchors and VoiceOver keep meeting headings by their copy words.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A group with no heading keeps its anchor and its closing hairline
- A heading with a new feature badge keeps the badge beside the capitals
- A heading title with an acronym keeps its letters in capitals and reads whole to VoiceOver
- A narrow form stacks its bounded controls under their labels, as today
- A disclosure already expanded keeps its content and shows the plate only under the pointer
- A pane with one group keeps the heading space over its first heading
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 14/25 | Every settings surface, one shared part |
| Risk | 10/25 | Layout only. No stored value moves |
| Research | 8/20 | Three drawings and every pane checked |
| **Total** | **32/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None. Each question is settled under Decisions of the planner.
<!-- /ANCHOR:questions -->
