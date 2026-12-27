---
title: "Implementation Plan: Settings without cards"
description: "Plan for settings as a flat form with gray capital headings in the row name style."
trigger_phrases:
  - "settings without cards plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Settings without cards

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

The settings panes keep their groups, rows, dividers and search index. The chrome around them changes. `SettingsGroup` draws the flat form on the settings pages. `SettingsSectionHeading` draws gray capitals in the row name style. Search results and the skeleton draw flat. A disclosure trigger can lay a hover plate over its full width. The card form style and its branches leave.

### Surfaces checked

| Surface | Uses | Outcome |
|---|---|---|
| General pane | Settings groups | Flat form |
| Meetings pane | Settings groups, disclosure, blocks | Flat form. Indent and disabled state stay |
| Dictation pane | Settings groups, Mistral group, formatting rows | Flat form |
| Models section | Settings page layout in the form style, list section headers | Checked. Its model rows keep their own list form |
| Shortcuts section | List section headers | The shared settings heading in its row name size |
| Notifications pane | Settings groups | Flat form |
| Calendar pane | Settings groups, calendar cards under a heading | Flat form for the groups and for the calendar blocks under the heading |
| Privacy pane | Settings groups | Flat form |
| Appearance pane | Settings groups, recording indicator picker, themes block | Flat form. Picker rows draw flat with hairlines and trailing previews |
| Experimental pane | Settings groups | Flat form |
| About section | Settings groups, version block | Flat form for the groups and for the version block |
| Settings search | Result groups and shortcut groups | Flat in the form column, hairline under each group |
| Loading skeleton | Heading and row bars | Flat, hairline between rows and after each group |
| People speaker settings sheet | Settings headings over cards | Checked. The heading takes the new style. Its cards stay |
| Onboarding | No settings group part | Checked. Nothing to change |
| Calendar setup disclosure | Disclosure trigger in a card | Hover plate on the trigger |
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

- The tests that pin the card form are rewritten to the flat form. The new heading and style tests fail on the code before this phase
- One lane run builds the app, compiles the tests and draws the pictures. Tests do not run in a phase run
- `bash L/check.sh . 6` prints no FAIL and violations=0
- The design system checks print `issues 0`
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

`SettingsGroup` reads the group style from the environment. The settings panes and About set the flat form. The group draws its heading, its rows and a closing hairline. `SettingsRow` keeps its form heights and placement in that style. `SettingsSectionHeading` owns the capital drawing and the VoiceOver label. `SettingsSearchResults` sets the flat form on the settings page and draws each group flat. `TranscriberDisclosureStyle` gains a hover plate for trigger rows that open something. No definition, control or copy file changes.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Change |
|---|---|
| Settings panes | Groups flat, headings gray capitals, more space over headings |
| Shortcuts | Area and Options headings take the shared heading at the row name size |
| Search results and skeleton | Flat with hairlines |
| Disclosure rows in settings | Full width hover plate |
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. The shared parts: the flat group, the heading, the block spacing, the skeleton and the disclosure plate
2. The pages: the panes, About, search results and Shortcuts headings
3. The tests and the pictures, then this record and the design system
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Source pins in `SettingsFormStyleTests` fail before the change and pass after it: the heading font equals the row name font, the capitals come from the view, VoiceOver reads the copy words and no card form style stands. Height tests pin the flat row and group. The grouped cards suite pins the setting inventory, the headings in the search index and the dependent rows. Pictures are drawn by the screenshot reference through the lane.
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

- Phase 023 for the groups and the search index
- Phase 026 for the flat Shortcuts rows this phase takes as the model
- The design system folder rules for the changed parts
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Revert the phase commits on the branch. No stored value, schema or copy changes, so no data rollback stands beside the code rollback.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

| Phase | Need |
|---|---|
| 023-settings-grouped-cards | Groups, dividers and the search index |
| 026-shortcuts-in-row | The flat form and its hairlines |
<!-- /ANCHOR:phase-deps -->
