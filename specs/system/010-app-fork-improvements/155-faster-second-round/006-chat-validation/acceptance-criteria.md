---
title: "Acceptance Criteria: Validate Chat without decoding the conversation twice"
description: "Evidence for chat validation."
trigger_phrases:
  - "chat validation acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Validate Chat without decoding the conversation twice

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/006-chat-validation`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a current and a superseded read, when ChatRead.history runs, then only the current selection publishes. | Worker read and generation trace | Unmet | - | - |
| AC-002 | REQ-002 | Given a file-free stream, when ChatRead.progress runs, then a separate deletion or attempt change blocks the very next update. | Worker and publication counters | Unmet | - | - |
| AC-003 | REQ-003 | Given 40 and 400 turns, when chat-read runs, then the surviving path meets its own gate. | run.sh selection and progress series | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
