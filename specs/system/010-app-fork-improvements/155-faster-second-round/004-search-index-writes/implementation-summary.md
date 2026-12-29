---
title: "Implementation Summary"
description: "The meetings UPDATE trigger of the search index fires only for the seven columns the document reads, and rewrites the document once. A folder move costs 69% fewer instructions."
trigger_phrases:
  - "search index writes implementation summary"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/155-faster-second-round/004-search-index-writes"
    last_updated_at: "2026-12-29T21:20:00Z"
    last_updated_by: "layout-spd2"
    recent_action: "Trigger narrowed and upgraded in place; IndexWrites tests and pair"
    next_safe_action: "Join layout-spd2 after the joined test round"
    blockers: []
    key_files:
      - "app/native/sources/transcriber-core/global-search-index.swift"
      - "app/native/tests/transcriber-tests/index-writes-tests.swift"
      - "app/native/tests/transcriber-tests/global-search-tests.swift"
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
| **Spec Folder** | 004-search-index-writes |
| **Status** | In Progress |
| **Completed** | 2026-12-29 |
| **Level** | 2 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:what-built -->
## What Was Built

The search index keeps each meeting's document current through a trigger on the meetings table.
It fired on every UPDATE and rewrote the document twice, once for OLD and once for NEW, so a folder
move, a status, a saved path or a pause rewrote a long transcript in the full-text index twice.

The trigger now fires `AFTER UPDATE OF id, start_time, title, raw_transcript, manual_notes,
formatted_notes, deleted_at`, the seven columns the document reads. Its body deletes both
identities in one statement and inserts the projection of the new row once. A deleted or vanished
row inserts nothing. Insert, delete, participant, dictation and Chat triggers are unchanged.

An existing index upgrades in place: the first writable open of the index (global search, People
or Chat tools, never a plain library open) reads the stored trigger SQL inside the install
transaction that already exists, and replaces it only when it lacks the column list. Documents are
not rebuilt. An incomplete source is repaired as before and gets the new trigger.
<!-- /ANCHOR:what-built -->

---

<!-- ANCHOR:how-delivered -->
## How It Was Delivered

**Failing first** on the old code (`runs/joined/joined-spd2-4base`): a folder move of every
meeting rewrote documents, and the trigger did not upgrade. The first version of the test counted
rewrites by the highest rowid, which SQLite reuses after a delete, so it miscounted single column
changes. The test now counts inserts with a temporary trigger on its own connection, and shows the
older trigger's two rewrites for one folder move inside the same run.

**After** (`runs/joined/joined-spd2-4b`): 27 suites, 634 tests, 0 issues, among them the four
IndexWrites tests:

| Test | Proves |
|---|---|
| `metadata` | Every meetings column outside the seven, folder, status, keep audio and saved path among them, and a folder change of every meeting, inserts 0 documents. The index equals the projection and FTS passes its integrity check |
| `text` | Each of the five text and date columns inserts exactly 1 document. Delete, restore and an id change keep search right |
| `olderLibrary` | An older library upgrades with the same documents and rowids and the same results for two searches. A second writable open and a read-only open leave `data_version` and `total_changes` unchanged: nothing is written |
| `killed` | A `sqlite3` process killed with SIGKILL holding a meeting write and a half done upgrade in one transaction leaves meetings, documents and the older trigger as they were, the index right, and the next open upgrades |

**Pair** (`L/live/spd2/pair-004-*`, base `runs/spd2/base004`, candidate `runs/spd2/c004c`), on the
budget library with the index installed:

| Step | Base | Candidate | Verdict |
|---|---|---|---|
| move the longest meeting to a folder | 44.9 to 49.7 M, 3.9 to 4.7 ms | 14.0 to 14.1 M, 1.6 to 1.9 ms | Costs less in all rounds: -69% instructions, -58% ms |
| save notes of the longest meeting | 202.7 to 205.1 M | 186.0 to 187.3 M | Costs less: -8% instructions. Milliseconds: no difference shown |

Work counts are equal on both steps.

`global-search-tests.swift` changed in one place: its FTS repair test damaged the index and then
relied on a meetings metadata write to meet the damage. That write no longer touches the index by
design, so the test now also sets the dictation's cloud record name, and the dictation row carries
the write that meets the damage inside the same exec-path transaction.
<!-- /ANCHOR:how-delivered -->

---

<!-- ANCHOR:decisions -->
## Key Decisions

| Decision | Why |
|---|---|
| Upgrade inside the existing install transaction | A stop in the middle rolls back to the older trigger, as the kill test shows |
| Compare the stored SQL for the column list | The participants trigger already upgrades this way |
| Keep a meetings metadata write away from the index | The document does not read those columns, so its text cannot change |
<!-- /ANCHOR:decisions -->

---

<!-- ANCHOR:verification -->
## Verification

| Check | Result |
|---|---|
| Failing first | `joined-spd2-4base`: rewrites on a move, no upgrade |
| Suites | `joined-spd2-4b`: 27 suites, 634 tests, 0 issues |
| Pair | -69% instructions and -58% ms per move, -8% instructions per notes save |
| Full budget | `joined-spd2-4c`: PerformanceBudget passed, 0 instruction failures, move 13.9 M |
| Real library | Never opened. Every library is invented under the temporary folder |
<!-- /ANCHOR:verification -->

---

<!-- ANCHOR:limitations -->
## Known Limitations

1. The older library in the test carries an older trigger written to behave as the original one,
   firing on every column and rewriting twice through the source view. It is not the byte-exact
   SQL of a library indexed by an old app version.
2. A damaged full-text table is no longer repaired by a meetings metadata write. It is repaired by
   the next write that touches the index, as before for every other kind.
3. The first writable index open of an older library writes once, to replace the trigger. That
   open already holds a write transaction today.
4. The move gain on this library is 2.3 ms per move. Longer transcripts gain more, short ones less.
<!-- /ANCHOR:limitations -->
