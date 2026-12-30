---
title: "Implementation Summary"
description: "Cancel now stops the reading of an export, and the two library reads of a preview run off the main thread."
trigger_phrases:
  - "import preview implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/155-faster-second-round/009-import-preview"
    last_updated_at: "2026-12-30T07:30:00Z"
    last_updated_by: "layout-spd2"
    recent_action: "Cancel passed to the worker, checks in the reader, reads off main; ImportCost and pair"
    next_safe_action: "Join layout-spd2; take a calm main thread reading if wanted"
    blockers: []
    key_files:
      - "app/native/sources/transcriber-core/granola-import.swift"
      - "app/native/sources/native-app/import-meetings-view.swift"
      - "app/native/sources/native-app/controller.swift"
      - "app/native/tests/transcriber-tests/import-cost-tests.swift"
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-spd2"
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
| **Spec Folder** | 009-import-preview |
| **Status** | In Progress |
| **Completed** | 2026-12-30 |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

1. The sheet passes Cancel to the detached export reader. The reader checks before each file, each
   64 KiB ZIP block, every 4,096 characters of CSV and each row. A cancellation is no longer
   reported as a damaged ZIP.
2. The earlier import lookup and the file library snapshot open their own connection off the main
   thread. Nothing about storing changed.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

**Failing first** (`runs/joined/joined-spd2-155base`): a cancelled read returned its records, Cancel
did not reach the worker, and a preview opened a library connection on the main thread.

**Pair** (`L/live/spd2/pair-009`), budget step `cancel a large import preview`: a ZIP of 4,000
invented meetings, cancelled after 30 ms. Load 5.5 to 17.7.

| Metric | Base | Candidate | Verdict |
|---|---|---|---|
| Instructions | 11,324 to 11,373 M | 681 to 756 M | -94%, all rounds |
| Milliseconds | 513 to 631 | 32 to 34, of which 30 before Cancel | -94%, all rounds |
| Main thread connections | 1 | 0 | |

**Main thread.** `ImportCost.lookupCost` timed the moved ID read over 10,000 earlier imports at 18
ms and the snapshot at 2 ms in the debug build (`joined-spd2-155b`, load about 6 to 40).
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Same writable store type off main | It reads as before; a read only open can fail on a fresh WAL file |
| No checks inside the VTT and SRT parsers | It needs throwing copies of them, for a rare single huge file |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| ImportCost | Zero main connections, same skip marks, cancellation reaches the worker |
| Import and Granola suites | `joined-spd2-155b`, 205 suites, passed |
| Pair | -94% after Cancel |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. A system file read or one long cue file in progress still finishes before Cancel is seen.
2. The preview that is not cancelled was not timed; it gained only the added checks.
<!-- /ANCHOR:limitations -->
