---
title: "Acceptance Criteria: Index a changed meeting once"
description: "Evidence for search index writes."
trigger_phrases:
  - "search index writes acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Index a changed meeting once

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/004-search-index-writes`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given an indexed row, when IndexWrites.metadata runs, then the source changes and the text stays searchable. | Test-only audit triggers | Unmet | - | - |
| AC-002 | REQ-002 | Given a changed title or notes, when IndexWrites.text runs, then the old term vanishes and fresh counts match a clean rebuild. | Mutation audit and search oracle | Unmet | - | - |
| AC-003 | REQ-003 | Given a warm index and two folders, when meeting-move runs, then undo and current search destinations remain immediate. | run.sh paired moves | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
