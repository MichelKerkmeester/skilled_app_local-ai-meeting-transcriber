---
title: "Acceptance Criteria: Edit a coloured line in one pass"
description: "Evidence for coloured text."
trigger_phrases:
  - "coloured text acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Edit a coloured line in one pass

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/007-coloured-text`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given alternating colours, when InlineCost.linear runs, then doubling runs costs at most twice the visits plus two. | Span counters and reference output | Unmet | - | - |
| AC-002 | REQ-002 | Given mixed links and gaps, when InlineCost.gaps runs, then both paths exactly match reference runs and UTF-16 offsets. | Differential tests | Unmet | - | - |
| AC-003 | REQ-003 | Given synthetic edits through the text view, when inline-edit runs, then both the visual and saved representation agree. | run.sh paired editor series | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
