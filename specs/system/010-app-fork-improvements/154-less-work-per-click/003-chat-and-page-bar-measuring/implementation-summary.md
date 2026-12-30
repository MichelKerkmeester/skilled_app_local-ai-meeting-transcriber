---
title: "Implementation Summary"
description: "The question grid, two-column layout and page bar ask each child once per distinct proposal across sizing and placing, and a new message count redraws only its own history row."
trigger_phrases:
  - "chat and page bar measuring implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/154-less-work-per-click/003-chat-and-page-bar-measuring"
    last_updated_at: "2026-12-30T00:00:00Z"
    last_updated_by: "layout-click"
    recent_action: "BarMeasure counts pass; chat pair shows no difference on a bimodal step"
    next_safe_action: "Judge Chat timing only on a quiet Mac or a non-bimodal step"
    blockers: []
    key_files:
      - "app/native/sources/native-app/chat-popover-metrics.swift"
      - "app/native/sources/native-app/chat-popover-chrome.swift"
      - "app/native/sources/native-app/design-system/molecules/page-bar.swift"
      - "app/native/tests/transcriber-tests/bar-measure-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-click"
      parent_session_id: null
    completion_pct: 70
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
| **Spec Folder** | 003-chat-and-page-bar-measuring |
| **Status** | In Progress |
| **Completed** | 2026-12-30. AC-001 and AC-002 Met; AC-003 Unmet |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

- `chat-popover-metrics.swift`: `ChatQuestionGridLayout` caches the widest cell and `ChatTwoColumnLayout` caches cell heights keyed by cell width, both in a `Layout.Cache` reset by `updateCache`. The column choice and half-point rounding are recomputed from the cached sizes for the width each pass is given, so placement never reuses a plan made for another width.
- `design-system/molecules/page-bar.swift`: `TranscriberPageBarLayout` caches the intrinsic leading, controls and measure widths and the wrapped controls height per controls width, keeping intrinsic and wrapped measurements separate. The wrap plan is worked out again for every width from these cached intrinsics.
- `chat-popover-chrome.swift`: message counts moved from one dictionary owned by the sidebar to a per-host observable owned by each history row. The sidebar body never reads the counts; a row reads only its own chat's count, so one new count redraws one row. Equal counts publish nothing and cancelled reads publish nothing. Row equality for selection and the outer menu is unchanged.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `app/native/sources/native-app/chat-popover-metrics.swift` | Changed | Question grid and two-column layout caches |
| `app/native/sources/native-app/design-system/molecules/page-bar.swift` | Changed | Page bar intrinsic and wrapped-size cache |
| `app/native/sources/native-app/chat-popover-chrome.swift` | Changed | Per-row message counts |
| `app/native/tests/transcriber-tests/bar-measure-tests.swift` | Added | `BarMeasure` pair and counts counters |
| `app/feature-catalog/` (checked, `check_catalog_anchors.py` violations 0 after the tree's line moves) | Checked | No anchor in this step's three files moved; the checker passes on the final tree |

<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The BarMeasure tests failed on the pre-repair code (`runs/joined/joined-click-1/tests-0.log`, 4 issues: grid children asked 8 times, two-column children asked 8 times, page bar measured 16 widths, one new count redrew 0 rows instead of only its own). After the change they pass (`runs/joined/joined-click-3/tests-0.log`: each of four children asked once across sizing and placing in both grids, the page bar asks for its control and measure widths once each, and one new count gives 0 sidebar passes and exactly 1 row pass with the new words drawn), inside 42 named suites and 821 tests with 0 issues (`runs/joined/joined-click-3/pool.log`). The paired chat-page instruction reading against the pre-repair base (`live/click/pair-chat/pair.json`, loads 23–65, A/A control) shows no difference: median +1.54% with control gaps to 4.34%. That step is bimodal on this Mac (155 honest timings), so a change under about 13% cannot show there. The repairs stay on their counts; nothing was taken out.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Cache intrinsics, recompute the plan per width | A placing pass at a new width must never reuse a plan made for another |
| Key two-column heights by cell width | Heights are only reusable where the cell width is the same |
| Keep intrinsic and wrapped page-bar sizes apart | The wrapped controls height depends on the controls width |
| Own counts per row host | A count change must wake its row, not the sidebar body |

<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `BarMeasureTests` question grid | 4 children asked once each across sizing and placing (was 8 asks) |
| `BarMeasureTests` two-column | 4 children asked once each (was 8 asks) |
| `BarMeasureTests` page bar | Control and measure widths asked once each (was 16 measures) |
| `BarMeasureTests` counts | 0 sidebar passes and exactly 1 row pass for one new count, fresh words drawn |
| Named suites | 42 suites, 821 tests, 0 issues, `RESULT PASSED` in `runs/joined/joined-click-3/` |
| Chat p95 ≥10% (REQ-003) | Not measured; pair shows no difference. Stays Unmet |

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **No Chat p95 fall is claimed.** The chat-page step is bimodal here and the pair ran at loads 23–65; the counts are the gain evidence.
2. **Cache lifetime follows `updateCache`.** A subview change resets the cache; typography changes arrive as new subviews, and the passing ChatPageLayout suites cover zoom and narrow widths.
3. **No new pictures were drawn.** The three lane builds were used on the code; the passing layout suites in `joined-click-3` are the visual evidence.

<!-- /ANCHOR:limitations -->
