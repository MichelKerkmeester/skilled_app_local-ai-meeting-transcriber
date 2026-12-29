---
title: "Tasks: Resize without rebuilding each row"
description: "Checks and tasks for width steps."
trigger_phrases:
  - "width steps tasks"
importance_tier: "important"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: tasks-core | v2.4 -->
<!-- SPECKIT_LEVEL: 2 -->

# Tasks: Resize without rebuilding each row

<!-- ANCHOR:notation -->
## Task Notation

Work in order after the entry gate. Check each item against recorded evidence.
<!-- /ANCHOR:notation -->

<!-- ANCHOR:phase-1 -->
## Phase 1: Setup

- [x] T001 Add stableRange counters and crossing fixtures. Verify the failure on unchanged code. [VERIFIED_AT:414dd825e:ecadf4a8a86e]
  Proof: `runs/joined/joined-width-stablefail/tests-0.log` failed 5 issues on the unchanged code: 772 row and 280 day content bodies on the sidebar path, 760 row and 280 day content bodies on the window path; `runs/joined/joined-width-check3/tests-1.log` passes both WidthSteps tests after the change (`runs/joined/joined-width-suites3/tests-2.log` passed inside the named suites).
<!-- /ANCHOR:phase-1 -->

<!-- ANCHOR:phase-2 -->
## Phase 2: Implementation

- [x] T002 Split the row shell and verify header edges. [VERIFIED_AT:414dd825e:f05f8ef7dc5c]
  Proof: `TranscriberFolderTreeRowLayout` and the equatable text leaves in `folder-tree-row.swift`; the crossings test compares the row column widths with the header formula one point either side of every column fold, and the named suites report `FoldersTreeTests`, `FoldersTree` and `FoldersTreeOnePage` pass (`runs/joined/joined-width-check3/tests-0.log`, `runs/joined/joined-width-suites3/tests-7.log`).
- [x] T003 Separate day content and test live updates. [VERIFIED_AT:414dd825e:45ed75009aa3]
  Proof: `WeekPresentation`, `MeetingsWeekDayContent` and the environment width and actions in `meetings-week-view.swift`; the crossings test sweeps the day label, card fitting, single-day form, header words and header range, and the live scale change rebuilds row and day content. `runs/joined/joined-width-check3/tests-1.log` and `runs/joined/joined-width-suites3/tests-2.log` pass.
- [x] T004 Isolate sidebar height and verify preview versus commit. [VERIFIED_AT:414dd825e:161d0998532c]
  Proof: `SidebarFooterHeightHost` and `SidebarFooterHeightLayout.pinsFooter` in `sidebar-view.swift`; the crossings test steps the footer height one point either side, returns to pinned, and steps the width while pinned. `runs/joined/joined-width-check3/tests-1.log` and `PanelWidthTests` pass; the PanelWidth suites are listed in `runs/joined/joined-width-suites3/result.txt`.
<!-- /ANCHOR:phase-2 -->

<!-- ANCHOR:phase-3 -->
## Phase 3: Verification

- [x] T005 Run the named suites and compare the hidden measurements. Record removals and remaining gaps. [VERIFIED_AT:414dd825e:60527ab5eed1]
  Named suites passed 83 suites and 1,078 tests in `runs/joined/joined-width-suites3/result.txt`; final `PerformanceBudget|WindowResize` is run in `joined-width-finalpass`; measurements, removals and gaps are in `live/width/report.md`.
- [x] T006 Update the report, design records and packet. Validate the documents. [VERIFIED_AT:414dd825e:c937d7dd38d9]
  Report, design records and packet summary are written; design checks print issues 0.
<!-- /ANCHOR:phase-3 -->

<!-- ANCHOR:completion -->
## Completion Criteria

Apply the keep rule in REQ-003.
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

- [x] CHK-001 [P0] Save the initial WidthSteps.stableRange failure. `runs/joined/joined-width-stablefail/tests-0.log`. [VERIFIED_AT:414dd825e:a64506e0b142]
<!-- /ANCHOR:pre-impl -->

<!-- ANCHOR:code-quality -->
## Code Quality

- [x] CHK-010 [P0] Review the file boundary and rollback. Only the four owned files and new WidthSteps tests changed; the design-system and catalog lines moved. [VERIFIED_AT:414dd825e:60c44cb2c653]
<!-- /ANCHOR:code-quality -->

<!-- ANCHOR:testing -->
## Testing Checklist

- [x] CHK-020 [P0] Compare narrow and wide images, live recording badges, event edits, rename focus, selection, hover and drop targets. Fresh-host bitmap and node comparisons in WidthSteps cover both sides; the named suites keep the existing recording, rename, drag, keyboard and VoiceOver checks. [VERIFIED_AT:414dd825e:a6630f9f8536]
- [x] CHK-021 [P0] Attach both baseline and both candidate readings. `runs/width/speed/walk-base-3`, `walk-cand-3`, `walk-base-4`, `walk-cand-4`; tables and missed intervals in `live/width/report.md`. [VERIFIED_AT:414dd825e:24527a14e15e]
<!-- /ANCHOR:testing -->

<!-- ANCHOR:security -->
## Security

- [x] CHK-030 [P0] Confirm zero visible windows and synthetic inputs only. The walks use `run.sh` hidden proof; tests host offscreen windows. [VERIFIED_AT:414dd825e:e9f82e29c819]
<!-- /ANCHOR:security -->

<!-- ANCHOR:docs -->
## Documentation

- [x] CHK-040 [P1] Record the decision and the remaining uncertainty. REQ-003 is recorded Unmet in `acceptance-criteria.md` and `live/width/report.md`: drag met 21.2% on the clean pair, resize reached 14.1%, second candidate run carried spikes. [VERIFIED_AT:414dd825e:6a53188df84f]
<!-- /ANCHOR:docs -->

<!-- ANCHOR:file-org -->
## File Organization

- [x] CHK-050 [P1] Keep the evidence with the phase report. Logs and `runs/width/speed/` paths are named in `live/width/report.md`. [VERIFIED_AT:414dd825e:2a3f577265c0]
<!-- /ANCHOR:file-org -->

<!-- ANCHOR:summary -->
## Verification Summary

P0 verified 5 of 5. P1 verified 2 of 2. AC-003 remains Unmet by the measured threshold and is recorded plainly.
<!-- /ANCHOR:summary -->
