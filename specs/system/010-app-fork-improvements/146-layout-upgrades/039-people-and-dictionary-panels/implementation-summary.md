---
title: "Implementation Summary"
description: "People and Dictionary panels pull, close by cross and Esc, and read by row. The Dictionary table shows tags and check boxes."
trigger_phrases:
  - "people and dictionary panels implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/039-people-and-dictionary-panels"
    last_updated_at: "2026-12-28T07:00:00Z"
    last_updated_by: "ppl-builder"
    recent_action: "Paperwork pass against joined-36 and the current tree"
    next_safe_action: "Operator tries stay open"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-ppl"
      parent_session_id: null
    completion_pct: 90
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: impl-summary-core | v2.4 -->
# Implementation Summary

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:metadata -->
## Metadata

| Field | Value |
|---|---|
| **Spec Folder** | 039-people-and-dictionary-panels |
| **Completed** | Built and joined. The operator tries stay open |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

- Both side panels pull to a remembered width and close by cross and Esc (`people-view.swift`, `dictionary-view.swift`, `pane-divider.swift`).
- Edit, Save and Cancel stand at the head of both panels. Nothing stands at the foot (`person-card-view.swift`, `dictionary-word-detail-view.swift`).
- Details and word rows are buttons over the panel width with one-line labels (`person-details-view.swift`, `dictionary-word-detail-view.swift`).
- Own fields end each group with Add field, ask before a filled removal and offer undo. A press on a Details row opens that row alone in place, and an own field keeps its group in the store (`person-details-view.swift`, `person-details-store.swift`).
- The Timeline stands in weeks with jumps, search and marked hits. A chosen jump keeps its span only and a cleared jump shows all (`person-card-view.swift`, `speaker-identity-store.swift`).
- The panel read and the form menus are measured, repaired and guarded (`people-panel-tests.swift`).
- Third round: a pane head wraps its controls under a title that does not fit beside them, the new own field pair stands clear of the row above on the rows edge with one focus ring, and the People search row shares the table width in every panel state (`pane-header.swift`, `people-view.swift`, `person-details-view.swift`).
- Fourth round: the pane head stands whole with or without a badge and trailing controls, the People search row spans the whole page and Voice stands beside the panel, the new field pair ends on the rows edge, Timeline dates share the panel edge at the drawn step with a chip-shaped month trigger, the Dictionary pane takes group hairlines, tag chips and the short count line, and the People name stands in the Dictionary title step with the meeting count (`pane-header.swift`, `people-view.swift`, `people-table-layout.swift`, `person-details-view.swift`, `person-card-view.swift`, `choice-chip.swift`, `dictionary-word-detail-view.swift`, `dictionary-copy.swift`).
- Fifth round: the Dictionary table takes a Tags column with whole chips and an overflow count, a check box in every row and one in the header over the shown words, columns that leave in the order Tags, Heard as and Category, and a sort by Tags (`dictionary-view.swift`, `dictionary-list-layout.swift`, `dictionary-page-model.swift`, `dictionary-groups.swift`, `screen-control-styles.swift`).
- Sixth round: the table fits the approved drawing. The spare width is shared 1.2 to 1 to 1.2 to 1 with Corrections fixed and least widths first, Tags leaves only when one chip and its count no longer fit, the table chips draw as the flat neutral badge, a word without a category reads No category, the box column stands 32 points wide, the list gutter follows the page so boxes, header and search row share one left edge, the overflow count takes a hover face, and a marked bar that does not fit folds into Actions (`dictionary-view.swift`, `dictionary-list-layout.swift`, `dictionary-page-model.swift`, `dictionary-browser-views.swift`).
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

Built in the `layout-ppl` worktree. The function inventory stands in spec.md section 4 before any change.

Proof round on 2026-12-28: the People Details and Word details pictures at 150 percent and at the smallest window stand in app/design-system/pages/people/screenshots and app/design-system/pages/dictionary/screenshots, drawn by run insights/proof1.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:verification -->
## Verification

The third round ran the suites of this phase on the joined batch (145 suites, 1814 tests in the run named joined-ppl-round-37). Every suite of this phase passes. The two failing suites are the catalog and convention suites, with the same issues the joined-23 baseline already carried and none of them on these pages. The migration test on a copy of a library from before the group column ran and passed. The pictures of the third round stand in live/ppl/round-3 and were opened beside the round-2 drawings. The design system checks print issues 0 and the maintenance checkers print violations 0.

The fourth round rebuilt and redrew on `bash $L start ppl round-39 - <shots>` at 100 percent and `bash $L start ppl round-40 - <shots> 150` at 150 percent. Both runs print RESULT PASSED with issues 0. The pictures stand in live/ppl/round-4 and were opened beside the drawings. The suites ran on the final code with `mkdir -p $L/runs/joined/joined-ppl-round-43` and `python3 $L/pool.py run ppl/round-43-tests -- python3 $L/batch.py ~/Library/Caches/transcriber/layout-ppl $L/runs/joined/joined-ppl-round-43 'People|Person|Dictionary|Contact|Speaker|DetailPane|PaneHeader|PanelWidth|DesignSystem|ComponentPages|Migration|Store' -`. The batch prints RESULT PASSED over 145 suites and 1827 tests. The migration test on a copy of a library from before the group column ran and passed in that batch. The design system checks print issues 0 and the maintenance checkers print violations 0. The packet validator still reports the template anchor gaps it reported for the sibling packets.
The fifth round rebuilt and redrew on `bash $L start ppl round-44 - <shots>` at 100 percent, `bash $L start ppl round-45 - <shots> 150` at 150 percent and `bash $L start ppl round-46 - <shots>` for the overflow states and the older page pictures. All three runs print RESULT PASSED with issues 0. The pictures stand in live/ppl/round-5 and were opened beside the approved table drawing. The suites ran on the final code with `mkdir -p $L/runs/joined/joined-ppl-round-50` and `python3 $L/pool.py run ppl/round-50-tests -- python3 $L/batch.py ~/Library/Caches/transcriber/layout-ppl $L/runs/joined/joined-ppl-round-50 'People|Person|Dictionary|Contact|Speaker|DetailPane|PaneHeader|PanelWidth|DesignSystem|ComponentPages|Migration|Store' -`. The batch prints RESULT PASSED over 145 suites and 1824 tests. The migration test on a copy of a library from before the group column ran and passed in that batch. The design system checks print issues 0, the convention checker prints violations 0, and the catalog and playbook checkers print violations 0.

The sixth round drew the table states in round-54, round-55, round-56, round-57 and round-58, and all print RESULT PASSED with issues 0. The states stand in live/ppl/round-6, and the refreshed page reference pictures stand in the design system page. The final build round-59 compiled commit ff84e884c. The suites ran on that final code with `mkdir -p $L/runs/joined/joined-ppl-round-60` and `python3 $L/pool.py run ppl/round-60-tests -- python3 $L/batch.py ~/Library/Caches/transcriber/layout-ppl $L/runs/joined/joined-ppl-round-60 'People|Person|Dictionary|Contact|Speaker|DetailPane|PaneHeader|PanelWidth|DesignSystem|ComponentPages|Migration|Store' -`. The batch prints RESULT PASSED over 145 suites and 1829 tests. The migration test on a copy of a library from before the group column ran and passed in that batch. The design system checks print issues 0, the convention checker prints violations 0, and the catalog and playbook checkers print violations 0. No new speed run was taken, so the speed numbers of the first round stand and their guard suite passed in the batch.
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Both side panels pull to a remembered width | The operator approved the widths and the divider |
| Details rows and word rows open in place | The person reaches the field in one click |
| A check box stands in every Dictionary row | The operator asked for the Tags column and check boxes |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The operator tries stay open.
2. The packet validator still reported template anchor gaps before this paper pass.
<!-- /ANCHOR:limitations -->
