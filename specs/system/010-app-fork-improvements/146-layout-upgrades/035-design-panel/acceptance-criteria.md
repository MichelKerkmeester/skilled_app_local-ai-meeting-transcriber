---
title: "Acceptance Criteria: The design panel: try a value, save it, see every part"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "design panel acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/035-design-panel"
    last_updated_at: "2026-12-26T21:40:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-035-design-panel"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: The design panel: try a value, save it, see every part

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/035-design-panel`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the build head after phases 032, 033 and 034, When step 0 runs, Then the catalog, type role, copy page, sample gap and free file inventories stand with the gate of each open question and no code changed | The inventories stand beside the step table of `plan.md` and `--filter DesignTry` prints `issues 0` for the store tests written against them | Unmet | - | - |
| AC-002 | REQ-002 | Given a try file with a known name, an unknown name and a missing path, When the Debug process starts, Then the known value draws, the unknown name is ignored and every miss returns the written value | `--filter DesignTry` prints `issues 0` with the planted file, the missing file and the unknown name | Unmet | - | - |
| AC-003 | REQ-003 | Given a changed palette hex and step length in the try file, When a role derived from them draws, Then it follows with no second edit and no other value moves | `--filter DesignTokenExportTests` prints `issues 0` plain and refuses under the environment variable, and `--filter TokenCatalog` prints `issues 0` | Unmet | - | - |
| AC-004 | REQ-004 | Given the catalog, When a row is read for the panel and for the lane, Then its plain label and its range come from the catalog and a missing label fails | `--filter TokenCatalog` prints `issues 0` with each planted missing label caught | Unmet | - | - |
| AC-005 | REQ-005 | Given a try file and the design launch, When look and the Debug app run, Then the picture changes with no build between, the sheet is marked tried, the launch refuses the real home and the installed library stands unchanged | The tried sheet and the launch with its synthetic home path stand quoted in the record with the real library path unchanged in both | Unmet | - | - |
| AC-006 | REQ-006 | Given ten tokens on three pages, When sliders move in the panel, Then the page behind redraws with no relaunch and no build, focus and scroll stay, contrast warns and Reset clears all | `--filter DesignPanel` prints `issues 0`, and the ten-token record with its timings stands in `implementation-summary.md` | Unmet | - | - |
| AC-007 | REQ-007 | Given the panel information, When it is read and Save is sought without the named worktree, Then only invented sample content stands and Save stays disabled | `--filter DesignPanel` prints `issues 0` with the sample-only and no-worktree cases planted | Unmet | - | - |
| AC-008 | REQ-008 | Given a named entry, an unknown name and a shared primitive, When Save runs and then saves back, Then one Swift line changes with its roles shown and the diff displayed, the unknown name is refused and the file returns byte for byte | `--filter DesignPanel` prints `issues 0` with the unknown-name refusal and the byte-equal round trip | Unmet | - | - |
| AC-009 | REQ-009 | Given a saved value, When the export runs twice and check-design runs, Then the export stands unchanged, the lane follows the range and the before and after picture is kept with nothing committed | The export command twice leaves `git status --porcelain` empty for `tokens.json`, and the lane with its pictures stands in the record | Unmet | - | - |
| AC-010 | REQ-010 | Given a text role size and weight tried live and then saved, When the main pages draw at 150 percent, Then the new type stands uncut and the save changed its one theme line | `--filter DesignPanel` and `--filter SizeLadderTests` print `issues 0` and the 150 percent pairs stand in the record | Unmet | - | - |
| AC-011 | REQ-011 | Given a copy page and a searched word, When its row opens and saves, Then every use site stands listed, one Swift line changes, interpolated words stand as not editable and a relaunch shows the word | `--filter DesignPanel` prints `issues 0` with the use-site list and the one-line diff quoted in the record | Unmet | - | - |
| AC-012 | REQ-012 | Given every manifest component, When the sources are counted, Then one Debug sample stands beside each part, reusing its listed gallery content, and none stands in release code | `--filter ComponentSamples` prints `issues 0` with the count equal to the manifest count | Unmet | - | - |
| AC-013 | REQ-013 | Given a part chosen on the Components screen, When each forced state is picked, Then its sample draws in that state, the part was found by search and the panel opens beside the screen | `--filter DesignSystemComponentsTests` and `--filter ComponentSamples` print `issues 0` | Unmet | - | - |
| AC-014 | REQ-014 | Given the font files, When they are searched and drawn, Then no log line names the app identity type, no signature takes the runtime paths type and every font registers and draws as before | `grep -n 'AppIdentity\|RuntimePaths' app/native/sources/native-app/app-fonts.swift` prints no match and the font and token suites print `issues 0` | Unmet | - | - |
| AC-015 | REQ-015 | Given six timed runs on a quiet Mac, three each way, When the middle values are read against the stop rule, Then the verdict follows the numbers and the tree matches it with the branch gone on a fail or the module and gallery with green suites on a pass | The six timings and the verdict stand in `implementation-summary.md`, and `ls app/native/TranscriberDesign` matches the verdict | Unmet | - | - |
| AC-016 | REQ-016 | Given the start pictures, When the joined phase draws its components part, Then every picture is byte-equal apart from the listed new gallery pictures and no default page picture moved | The components part of `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` compares with the start set apart from the listed pictures | Unmet | - | - |
| AC-017 | REQ-017 | Given the measures taken at step 0 and the V2 timings, When the budget suite runs after the join, Then no number is over its budget beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` prints `issues 0`, with numbers before and after in the record | Unmet | - | - |
| AC-018 | REQ-018 | Given the panel and the Components screen with no pointer, When the listed keys are pressed and VoiceOver reads, Then each control is reached in order with its name, value and state | The accessibility expectations of the panel and screen suites print `issues 0`, then the operator tries the panel and the screen | Unmet | - | - |
| AC-019 | REQ-019 | Given the built phase with no drawing of its own, When a reviewer who did not build it judges each step in its pages and pictures, Then each criterion is met, the tries are quoted and the operator has answered | `python3 ../scripts/drawing-check.py check 035` | Unmet | - | - |
| AC-020 | REQ-020 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built and name the try file, Save, the lanes and the module verdict | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Nothing is built. All criteria are open.
<!-- /ANCHOR:closure -->
