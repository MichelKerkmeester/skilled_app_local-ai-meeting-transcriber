---
title: "Acceptance Criteria: Give each import preview one cancellable reader"
description: "Evidence for import preview."
trigger_phrases:
  - "import preview acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Give each import preview one cancellable reader

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/155-faster-second-round/009-import-preview`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-29
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given a mixed selection and a superseding read, when ImportCost.cancel runs, then only the new result appears. | Worker and generation trace | Unmet | - | - |
| AC-002 | REQ-002 | Given a complete mixed read, when ImportCost.snapshot runs, then all names, warnings and identities agree. | Isolated store trace | Unmet | - | - |
| AC-003 | REQ-003 | Given a 40 MiB export and a separate long subtitle file, when import-preview runs, then full preview and first edit stay on time. | run.sh CPU and stage log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
