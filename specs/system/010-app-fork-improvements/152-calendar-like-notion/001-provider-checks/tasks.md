---
title: "Tasks: Provider checks"
description: "Settle what Google, Microsoft and the Mac can do before code promises it"
trigger_phrases:
  - "calendar provider checks tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Provider checks

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry condition. Check each item against recorded evidence.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 List the calls and fields phases 008 to 010 need. [EVIDENCE: facts section 2 headings]
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Fill the facts table from the published documents. [EVIDENCE: facts section 2]
- [x] T003 Write the invented requests and answers. [EVIDENCE: facts section 4]
- [x] T004 Mark what only the owner can try with an own account. [EVIDENCE: facts section 5]
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Run the named checks and record proof and gaps. [EVIDENCE: reader check of every row; no tests, documents only]
- [x] T006 Write the implementation summary and validate this folder. [EVIDENCE: implementation-summary.md and strict validation]
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Every P0 requirement is Met or the gap is recorded and accepted by the owner.
<!-- /ANCHOR:completion -->

<!-- ANCHOR:cross-refs -->
## Cross-References

[Requirements](spec.md) · [Plan](plan.md) · [Acceptance](acceptance-criteria.md)

## Verification Checklist
<!-- /ANCHOR:cross-refs -->

<!-- ANCHOR:protocol -->
## Verification Protocol

Use the [shared gates](../spec.md#shared-gates).
<!-- /ANCHOR:protocol -->

<!-- ANCHOR:pre-impl -->
## Pre-Implementation

- [x] CHK-001 [P0] Record that the entry condition holds. [EVIDENCE: the phase waits for nothing]
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Only the named files changed, or the extra one is reported. [EVIDENCE: provider-facts.md added; later phases corrected as ordered]
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] Every requirement has its proof. [EVIDENCE: acceptance-criteria.md]
- [x] CHK-021 [P0] Name the tests that did not run. [EVIDENCE: no test suite ran, documents only]
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Invented data and fakes only; no real account, calendar or library. [EVIDENCE: only public documentation pages were read]
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Design records of changed parts are updated in the same commit. [EVIDENCE: no part a person can see changed]
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Keep evidence names in the implementation summary. [EVIDENCE: implementation-summary.md]
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

All items checked on 29 December 2026 by reading. No code or test ran.
<!-- /ANCHOR:summary -->
