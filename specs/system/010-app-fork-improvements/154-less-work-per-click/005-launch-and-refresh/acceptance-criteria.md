---
title: "Acceptance Criteria: Refresh only changed library sections"
description: "Evidence for launch and refresh."
trigger_phrases:
  - "launch and refresh acceptance criteria"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Acceptance Criteria: Refresh only changed library sections

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/154-less-work-per-click/005-launch-and-refresh`
**Level:** 2
**Status:** Planned
**Date:** 2026-12-28
<!-- /ANCHOR:metadata -->

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the hidden fixture, when LibraryRefresh.unchanged runs, then apply REQ-001. Prime a version then call syncAppState ten times. Expect zero name maps and zero unchanged section assignments. Count setter attempts separately from observer calls. | LibraryRefresh.unchanged counters | Unmet | - | - |
| AC-002 | REQ-002 | Given the hidden fixture, when LibraryRefresh.filters runs, then apply REQ-002. Change folder only. Require zero participant remaps and one fresh meeting section. Remove the version and verify real reads and fresh changed data. | LibraryRefresh.filters counters | Unmet | - | - |
| AC-003 | REQ-003 | Given the hidden fixture, when the paired runs finish, then apply REQ-003. At least 10% lower affected navigation or first-page p95. Use fresh hidden processes with preseeded identical fixtures. Time process start through first usable rows and controls. Split fixture setup and LaunchProfiling library time. | run.sh comparison and readiness log | Unmet | - | - |
<!-- /ANCHOR:criteria -->

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

All checks await implementation and evidence.
<!-- /ANCHOR:closure -->
