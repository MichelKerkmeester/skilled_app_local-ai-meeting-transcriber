---
title: "Implementation Plan: Phase 39: People and Dictionary panels"
description: "Shared close button and panel widths first, then the head actions, the rows, the own fields, the week Timeline and the speed repair."
trigger_phrases:
  - "people and dictionary panels plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Phase 39: People and Dictionary panels

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI on macOS 14.2 or later |
| **Framework** | The design system of the app, rem tokens only |
| **Storage** | The panel width store keys and the person details store, both of which exist |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests` |

### Overview
The shared close button lands with the detail pane head. Pure width rules for both pages stand beside their views, on the Models pattern, and the divider overlays each panel edge. The panel heads take Edit, Save and Cancel through the detail pane head accessory, and the foots go. Details and word rows become full-width buttons on the same label column. Own fields gain a group in the draft for the open form, a question before a filled removal and an undo line. The Timeline gains pure week and jump rules, one range read in the store, and its search. The panel read fetches the notes once and the form builds its menu sections once. Tests and the eight pictures close the phase.
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:steps -->
## 2. STEPS

1. Write the packet with the function inventory
2. Add the shared close button, the panel width ids and the design system entry
3. Add both panel widths with their dividers and remembered widths
4. Move Edit, Save and Cancel to both panel heads and remove the foots
5. Make the Details rows and the word rows full-width buttons, labels on one line
6. Add own fields per group with the question and the undo line
7. Build the week Timeline with jumps, search and the month picker
8. Measure the Add press and the change of person, repair the cause, add the guard
9. Draw the eight states and repair what differs. Update the design system, the catalog and the playbook. Run the checkers
<!-- /ANCHOR:steps -->

---

<!-- ANCHOR:risks -->
## 3. RISKS

| Risk | Mitigation |
|---|---|
| A stored width strands a panel outside its limits | The width logic resolves a missing or outside value to the standard, as every other panel |
| A row button breaks the same place between read and edit | Both modes read the one label column, and a test stands on the places |
| A jump loads page by page through the view | The range read stands in the store, bounded by the period dates |
| The speed lane edits the same file | Its sheet sizing stands here in the same form and its later commits merge over |
<!-- /ANCHOR:risks -->
