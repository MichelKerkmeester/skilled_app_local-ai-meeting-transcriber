---
title: "Implementation Summary"
description: "Scrolling publishes the conversation fade only when it crosses the fold, and the transcript projection is built once per messages, filter or shown-name change. The folder table trial was not opened."
trigger_phrases:
  - "scrolling and long chats implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/154-less-work-per-click/006-scrolling-and-long-chats"
    last_updated_at: "2026-12-30T00:00:00Z"
    last_updated_by: "layout-click"
    recent_action: "ScrollCost counts pass; folder trial C not opened; no scroll p95 claimed"
    next_safe_action: "Measure continuous scrolling on a quiet Mac before claiming REQ-004"
    blockers: []
    key_files:
      - "app/native/sources/native-app/meeting-chat-view.swift"
      - "app/native/sources/native-app/meeting-transcript-view.swift"
      - "app/native/tests/transcriber-tests/scroll-cost-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-click"
      parent_session_id: null
    completion_pct: 65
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
| **Spec Folder** | 006-scrolling-and-long-chats |
| **Status** | In Progress |
| **Completed** | 2026-12-30. AC-001 and AC-002 Met; AC-003 and AC-004 Unmet |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

- `meeting-chat-view.swift`: `ChatMeasuredSizes` keeps the raw conversation end and viewport private. Only the fade boolean (`conversationFadeShows`) is observable, and it publishes only when `MeetingChatConversationFade.continues` changes value. Before, every distinct scroll or geometry value was an observable write, so every body reading the end or the viewport redrawn on each step. The fade drawing itself is unchanged.
- `meeting-transcript-view.swift`: the visible messages, the shared first names and the shown speaker names are one stored `Projection`, rebuilt when the messages, the speaker filter or the shown names change, and kept across redraws. Before, the body rebuilt all three on every redraw, and the width key rebuilt them a second time in the same pass.
- Trial C (folder list container) was not opened: no proven folder scroll bottleneck was measured in this lane, and `folders-page.swift` is a main-session file in this round.

### Files Changed

| File | Action | Purpose |
|---|---|---|
| `app/native/sources/native-app/meeting-chat-view.swift` | Changed | Fade publishes only on crossings |
| `app/native/sources/native-app/meeting-transcript-view.swift` | Changed | One stored transcript projection |
| `app/native/tests/transcriber-tests/scroll-cost-tests.swift` | Added | `ScrollCost` steady and projection counters |
| `app/feature-catalog/meeting-chat/*.md` | Changed | Line anchors follow the moved lines in the file above |

<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

The ScrollCost tests failed on the pre-repair code (`runs/joined/joined-click-1/tests-2.log`, 6 issues: 99 publications for 100 steady steps, 101 for two crossings, 2 projection builds on a redraw, 7 on one speaker edit). After the change they pass (`runs/joined/joined-click-3/tests-3.log`: 0 steady publications, exactly 2 for two crossings, 1 more for the viewport crossing; 0 builds on a redraw, exactly 1 on the edit with the new name drawn), inside 42 named suites and 821 tests with 0 issues (`runs/joined/joined-click-3/pool.log`). The instruction pairs in `live/click/` exercise opening and returning rather than steady scrolling, so this step is kept on its counts. Nothing was taken out.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Publish the fade boolean, not the raw end or viewport | A scroll moves the end on every step; readers only need the crossing |
| Keep raw geometry private in the measured-sizes object | Bodies that never read the fade then never redraw for geometry |
| Store one projection per messages/filter/names revision | A redraw with unchanged inputs must not rescan the whole transcript |
| Do not open trial C | The plan allows C only on a proven folder bottleneck, and none was measured |

<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| `ScrollCostTests` steady fade | 0 publications for 100 steady steps (was 99); exactly 2 for two crossings (was 101); viewport crossing publishes once |
| `ScrollCostTests` projection | 0 builds on a redraw (was 2); exactly 1 on one speaker edit (was 7), new name drawn |
| Named suites | 42 suites, 821 tests, 0 issues, `RESULT PASSED` in `runs/joined/joined-click-3/` |
| Folder trial C p95 ≥25% | Not opened; stays Unmet |
| Scroll p95 ≥15% (REQ-004) | Not measured; stays Unmet |

<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. **No continuous-scroll timing.** The hidden one-point-step walk of phase A was not run in this lane; surfaces were qualified by counters. Scrolling feel on a long chat remains for the owner to judge.
2. **Trial C stays closed.** Reopen only if an optimized folder list still misses a frame with row construction or layout dominating.
3. **No new pictures were drawn.** The three lane builds were used on the code; the passing Chat, Transcript and MeetingPage suites in `joined-click-3` are the behaviour evidence.

<!-- /ANCHOR:limitations -->
