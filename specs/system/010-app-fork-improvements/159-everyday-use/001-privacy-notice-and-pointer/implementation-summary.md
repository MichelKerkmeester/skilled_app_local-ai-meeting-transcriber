---
title: "Implementation Summary"
description: "The privacy note leaves the meetings list and every row of the list claims the hand pointer without repeating its own words. Built in the list lane, proven by a before run that failed on the old code, a joined run that passed, and before and after pictures."
trigger_phrases:
  - "privacy notice and pointer implementation summary"
importance_tier: "normal"
contextType: "general"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/159-everyday-use/001-privacy-notice-and-pointer"
    last_updated_at: "2026-12-30T18:00:00Z"
    last_updated_by: "layout-list"
    recent_action: "Built and proven in the list lane; tasks ticked with proof"
    next_safe_action: "The operator tries the hand pointer in the app"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-list-round-1"
      parent_session_id: null
    completion_pct: 100
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 1 -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|-------|-------|
| **Spec Folder** | 001-privacy-notice-and-pointer |
| **Completed** | Built 2026-12-30 in the `layout-list` lane, commits `40273b0d2` and `26ec95fc7` |
| **Level** | 1 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

Two changes on the Meetings page. The notice "Only meetings and their recordings are saved on this Mac." left the meetings list, filled and empty, with its padding (`TranscriberPrivacyNote` out of `folders-page.swift`'s list); the Privacy switch in the search row keeps its explanation, and the activity page and Settings keep their note. Every row kind of the list now claims the hand pointer through the shared list row's chain in `design-system/molecules/list-row.swift`, and no tooltip repeats words that stand uncut: a cut name keeps its own tooltip, a whole name gets none.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built in the `layout-list` worktree over the shared build line: parse check, lane build with before and after pictures, a before test run on the old code, and a joined run of the named suites on the new code. Committed in two steps, `40273b0d2` for the note and `26ec95fc7` for the pointer and tooltip.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Rationale |
|----------|-----------|
| Repair the row in the shared list row, not on one page | Every row kind missed the hand through the same row-level help |
| No tooltip on a whole name | The owner's rule: a tooltip stands on a control without words, or when the words are cut |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Status | Notes |
|-------|--------|-------|
| Before run on the old code | Fail as required | `joined-list-1` FAILED; the kind-walk test and the no-note test fail there |
| Joined run | Pass | `joined-list-3` (pool run `list/3-tests`): 59 named suites, 928 tests, RESULT PASSED, 0 issues |
| Pictures | Looked at | `L/live/list/shots/before--*` and `after--*`; the list starts at the same height with and without Privacy (search row y=212..239, first row y=326..331 in both) |
| House checks | Pass | `check.sh`: violations 0, issues 0 |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The real hover feel of the hand is not proven; the operator should try it in the app.
2. The manual playbook scenario MUE-201 still expects the note in the list, and the committed reference picture 14c was not re-taken; both sit outside this phase's scope.
<!-- /ANCHOR:limitations -->
