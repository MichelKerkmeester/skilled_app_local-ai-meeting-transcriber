---
title: "Feature Specification: Everyday use: small things the operator met on 30 December"
description: "The app loses the small frictions the operator named while using it."
trigger_phrases:
  - "everyday use parent spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: phase-parent-spec | v2.3 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Everyday use: small things the operator met on 30 December

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-30 |
| **Branch** | `join-1225` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements |
| **Phase** | 159 |
| **Predecessor** | None |
| **Successor** | None |
| **Handoff Criteria** | Every phase is in the installed app, or the operator decided against it |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> pause for a minute, and capture all these requests and make new parent specs or phases

### Problem Statement
The operator used the app for a day and named what was in the way: a notice nobody needs, a missing hand pointer, a week that does not show what is done, counts in the wrong place, deletes that are final, dialogs that all differ.

### Purpose
The app loses the small frictions the operator named while using it.

### Measured Behavior

N/A: planning only. The phases name what was seen or read on 2026-12-30.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
The meetings page with its week strip, the sidebar, the delete of any item and every dialog.

### Out of Scope
The Calendar page (packet 152), the mark Do not share (packet 156), the download (packet 157) and the command line (packet 158).

### Files to Change
Each phase names its files.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:phase-map -->
## PHASE DOCUMENTATION MAP

| Phase | Folder | Focus | Status |
|---|---|---|---|
| 1 | 001-privacy-notice-and-pointer/ | The notice leaves the list, every row shows the hand | In Progress |
| 2 | 002-past-meetings-grey/ | Past recorded meetings are quiet in the week strip | In Progress |
| 3 | 003-hide-past-days/ | An option that starts the week at today | Planned |
| 4 | 004-sidebar-counts/ | Counts beside the names, arrows at the right edge | In Progress |
| 5 | 005-undo-after-delete/ | Eight seconds to take a delete back | In Progress |
| 6 | 006-one-dialog/ | One dialog, plain words | Complete in lane layout-modal; joined round clean |
| 7 | 007-balanced-and-pretty-text/ | Even headings, no lonely last word, not in notes or the editor | In Progress |

### Phase Transition Rules
1. 001, 002 and 003 share one lane and run in this order.
2. 004, 005 and 006 run beside them.
3. A new request of this kind becomes the next phase here, with the operator's words.
4. A phase that changes a look sends its pictures to the operator.

### Phase Handoff Criteria
A phase is done when its requirements are met with proof, it is joined, the joined round is clean and the installed app shows it.
<!-- /ANCHOR:phase-map -->

<!-- ANCHOR:questions -->
## 4. OPEN QUESTIONS

| Question | Recommendation | Settled by |
|---|---|---|
| Does the question before a delete stay for single small things now that Undo exists? | Drop it for small things, keep it for meetings and folders | Operator |
<!-- /ANCHOR:questions -->
