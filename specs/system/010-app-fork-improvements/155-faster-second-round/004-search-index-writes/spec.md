---
title: "Feature Specification: Index a changed meeting once"
description: "Moving a long meeting, saving its typed notes or changing its status makes the app index every word of it twice. Notes saves do this on the main thread."
trigger_phrases:
  - "search index writes spec"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Feature Specification: Index a changed meeting once

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1 |
| **Status** | In Progress |
| **Created** | 2026-12-29 |
| **Branch** | `layout-speed2` |
| **Parent Spec** | `../spec.md` |
| **Parent Packet** | system/010-app-fork-improvements/155-faster-second-round |
| **Phase** | 4 of 10 |
| **Predecessor** | 003-meetings-shell |
| **Successor** | 005-waveform-read |
| **Handoff Criteria** | Keep only with equivalent search, upgrade, failure and undo results. |
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:phase-context -->
## Phase Context

After 001, reproduce the writes with the search index installed. Cancel if counters do not show redundant maintenance or if it falls outside the slow interval. See the [common rules and sources](../spec.md#shared-gates).
<!-- /ANCHOR:phase-context -->

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### Problem Statement
Moving a long meeting, saving its typed notes or changing its status makes the app index every word of it twice. Notes saves do this on the main thread.

### Purpose
Keep full-text search current while avoiding document rewrites for unrelated changes.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

**Proven.** K:12–15 gives 244.9 M opening a folder and zero new main connections. That measures no move. controller.swift:9711–9743 synchronously reads the row and folders, moves, syncs and registers undo. core/dictation-store.swift:6620–6637 sets only folder_id. The meetings trigger has no column list, so the same double rewrite follows every meetings update: notes (4983, saved on main through controller.swift:9277–9290 after each typing pause), status (5681–5682), length (5170), saved recording path (5373, 6385), pauses (6454), keep audio (5485) and the unfiling of a deleted folder's meetings (6586). Checked at `5c8ea36bc`.

```text
$ sed -n '467p' app/native/sources/transcriber-core/global-search-index.swift
        let rows = event == "INSERT" ? ["NEW"] : event == "DELETE" ? ["OLD"] : ["OLD", "NEW"]
```

**Proven by inspection.** core/global-search-index.swift:466–495 expands both OLD and NEW for UPDATE. Unchanged ID, live row and installed trigger imply two delete/insert cycles, even though folder is absent from the projection. Lines 234–243 maintain FTS5 on each cycle. The column guard at 259–273 covers participants only. **Needs measurement** for actual write time, waiting and log volume.

**Estimate.** 10–35 ms per long indexed move or status write, and about half of today's index cost per notes save, where one rewrite is still needed. Short rows gain little. A library where global search was never opened has no triggers and gains nothing.
<!-- /ANCHOR:measured-behavior -->

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
Only the meetings table UPDATE trigger and its in-place upgrade.

### Out of Scope
No participant, Chat, calendar, filing, sync, checkpoint or transaction-policy changes. Leave 154/005 refresh and 154/007 transcript persistence alone.

### Files to Change
core/global-search-index.swift trigger generation and installation, global-search-tests.swift, new IndexWrites tests and SpeedMeetingMove.
<!-- /ANCHOR:scope -->

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/transcriber-core/global-search-index.swift
app/native/sources/transcriber-core/dictation-store.swift
app/native/sources/native-app/controller.swift
app/native/tests/transcriber-tests/global-search-tests.swift
```
<!-- /ANCHOR:watch-set -->

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

### P0 - Blockers (MUST complete)

| ID | Requirement |
|---|---|
| REQ-001 | IndexWrites.metadata: After installing FTS, move a live 140,000-character row, undo it, update status, length, saved path, pauses and keep audio, and unfile a folder of 20 rows. Require zero derived document inserts and deletes per operation. |
| REQ-002 | IndexWrites.text: For each indexed column and same-ID update, typed notes included, require exactly one replacement when still live. Upgrade an original trigger twice. Require no backfill on a complete source. |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement |
|---|---|
| REQ-003 | meeting-move: Require ≥15% lower p95 from move to correct folder, notice and usable undo on long rows. Time undo and one typed notes save on main separately, each with the same threshold. |
<!-- /ANCHOR:requirements -->

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

SC-001. A fresh index and an upgraded one answer identically after each committed mutation.
<!-- /ANCHOR:success-criteria -->

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

An omitted column or an upgrade that never replaces the existing trigger leaves stale searchable text. See [rollback](plan.md#7-rollback-plan).
<!-- /ANCHOR:risks -->

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance
Count rows, SQL time by thread, busy returns, WAL bytes and checkpoint cost.

### Security
Compare numeric synthetic results. Audit only derived row operations.

### Reliability
Preserve source transactions, sync dirtiness, dependency invalidation, undo and error handling.
<!-- /ANCHOR:nfr -->

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

NULLs, rekey, soft delete and restore, interrupted install, missing source and a concurrent reader.
<!-- /ANCHOR:edge-cases -->

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

Estimate 1½ days, medium risk.
<!-- /ANCHOR:complexity -->

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

Choose the narrow trigger because the indexed fields are explicit. Do not trade durability for speed.
<!-- /ANCHOR:questions -->
