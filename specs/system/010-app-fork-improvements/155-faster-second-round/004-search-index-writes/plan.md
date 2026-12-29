---
title: "Implementation Plan: Index a changed meeting once"
description: "Replace the broad trigger in the existing installation transaction."
trigger_phrases:
  - "search index writes plan"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Implementation Plan: Index a changed meeting once

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context
System SQLite with FTS5 via Swift on macOS 14.2. Use existing trigger SQL and transaction helpers.

### Overview
Replace the broad trigger in the existing installation transaction.
<!-- /ANCHOR:summary -->

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
Compare indexed and uninstalled controls. Trace the same move IDs. Log statement counts on kept connections too.

### Definition of Done
Meet all gates, including the independent rebuild oracle and clean second open.
<!-- /ANCHOR:quality-gates -->

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
In sourceTrigger specialize only meeting / meetings / UPDATE. Fire for id, start_time, title, raw_transcript, manual_notes, formatted_notes and deleted_at. Remove both possible identities with a single statement. Reuse source.select with the NEW id predicate once. A deleted row contributes no result. Leave insert, delete and participant reparenting untouched.

In installAvailableSources (219–288) inspect the stored SQL for the existing named trigger. Compare canonical clauses with generated SQL, accounting for SQLite removing IF NOT EXISTS. Replace obsolete SQL transactionally on a complete source. If incomplete, keep full source repair and ensure a surviving old UPDATE trigger is replaced too. Preserve schema-version tracking.

### Key Components

```sql
AFTER UPDATE OF id, start_time, title, raw_transcript,
    manual_notes, formatted_notes, deleted_at ON meetings
-- In the trigger body, before the existing projection
DELETE FROM global_search_documents
 WHERE identity IN ('meeting:' || OLD.id, 'meeting:' || NEW.id);
```

### Data Flow
The first writable index install upgrades the trigger. Read-only clients keep their existing behaviour. A trigger failure aborts the same statement.
<!-- /ANCHOR:architecture -->

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

Search results, exports, imported rows, local edits and restored records.
<!-- /ANCHOR:affected-surfaces -->

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Count document mutations.
2. Narrow generation and upgrade together.
3. Prove fresh and upgraded parity.
<!-- /ANCHOR:phases -->

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

Use GlobalSearch, IndexWrites and filing undo tests. Compare IDs, rank, counts and excerpts. Exercise stepSourceWrite recovery (172–207), rollback and concurrent changes. Inspect plans and WAL outside timed intervals. Never force a checkpoint on the action path.
<!-- /ANCHOR:testing -->

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

Keep existing integrity repair and failure rules. Verify the source schema exposes all seven columns.
<!-- /ANCHOR:dependencies -->

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

Below 15%, on any mismatch or added lock timeout, atomically reinstall the original SQL. A binary rollback alone leaves the trigger installed. Restore the fixture snapshot if parity fails.
<!-- /ANCHOR:rollback -->

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

May overlap 003 and 005–010. Sequence with 002 in the shared index file. Remeasure writes separately.
<!-- /ANCHOR:phase-deps -->
