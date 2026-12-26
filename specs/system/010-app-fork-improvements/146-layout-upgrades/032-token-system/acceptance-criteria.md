---
title: "Acceptance Criteria: Close the holes in the token system and finish the raw values file by file"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "token system acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/032-token-system"
    last_updated_at: "2026-12-26T21:30:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-032-token-system"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: Close the holes in the token system and finish the raw values file by file

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/032-token-system`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the joined head and the counts of the spec, When step 0 runs, Then the rows are corrected, the suite passes without a lowered rule, the lane list stands and the two start picture sets differ only in the listed moving pictures | `swift test --package-path app/native --filter DesignSystemConventionTests` prints `issues 0` after the row repair, and the lane list and the two equal picture sets stand in `implementation-summary.md` | Unmet | - | - |
| AC-002 | REQ-002 | Given a component metric and a theme role that read one step, When each is drawn at every zoom step, Then the value is scaled exactly once and never through the palette | `--filter TranscriberTokenTierTests` and `--filter DesignSystemConventionTests` (doubleScale and scaledTwice at zero) print `issues 0` | Unmet | - | - |
| AC-003 | REQ-003 | Given the families of the spec, When the catalog is read, Then every family stands with its today value and no new type role or icon step stands | `--filter TokenCatalog` and `--filter DesignTokenRoleTests` print `issues 0`, values read from the catalog | Unmet | - | - |
| AC-004 | REQ-004 | Given the catalog, When the writer runs twice, Then the export, the DESIGN.md tables and the HTML swatches are byte-equal, a planted fake name fails and a missing catalog entry fails | `TRANSCRIBER_WRITE_TOKENS=1 swift test --package-path app/native --filter DesignTokenExportTests` run twice leaves `git status --porcelain` empty for the three outputs, and `--filter DesignTokenExportTests` prints `issues 0` | Unmet | - | - |
| AC-005 | REQ-005 | Given one planted mistake per rule in a floating file, a token file, the overlay artwork and a calendar colour, When the checker runs, Then each mistake stands in its rule and the three own-rule places pass | `--filter DesignSystemConventionTests` prints `issues 0` and prints the marker list | Unmet | - | - |
| AC-006 | REQ-006 | Given the lanes joined, When the checker runs, Then every rule count is zero, no baseline file stands and only reasoned markers excuse a raw value | `--filter DesignSystemConventionTests` prints `issues 0` with every rule count at 0 and no `design-system-baseline.tsv` in the tree | Unmet | - | - |
| AC-007 | REQ-007 | Given the start pictures, When every step after step 0 is drawn at 100 and 150 percent and with Increase Contrast, Then no pixel differs outside the step 6 list and the unpictured states carry their value table | `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` twice, start and after, and the compare report in `implementation-summary.md` shows 0 differing pixels outside step 6 | Unmet | - | - |
| AC-008 | REQ-008 | Given the lane list, When the lane commits are read, Then each file stands in one lane only, each lane has its two commits and no lane touched a foundation file | The join check in `implementation-summary.md`: every lane commit's files stand inside its lane, and `git log` shows the two commits per lane | Unmet | - | - |
| AC-009 | REQ-009 | Given the two strips, When they are drawn and the code is grepped, Then the call strip is amber throughout, the dictionary strip is the neutral accent and no blue of `#3D8FFF` stands | `grep -rn '3D8FFF\|progressBlueHex\|suggestionProgress' app/native/sources/native-app` prints no match outside the record of the removal, and the notification and suggestion suites print `issues 0` | Unmet | - | - |
| AC-010 | REQ-010 | Given the before and after pictures of every odd-size site, When the operator answers, Then every snap that stays has that answer and snaps without one are reverted | The before and after pictures and the quoted answer stand in `implementation-summary.md`; `grep -rn 'duration: 0.16\|duration: 0.18' app/native/sources/native-app/meeting-recorder-view.swift app/native/sources/native-app/floating-indicator-controller.swift` matches only sites the answer kept or reverted | Unmet | - | - |
| AC-011 | REQ-011 | Given the old names and the dead roles, When the close step ends, Then `textLabel`, `surfaceMark` and `fluidCardGap` are the only names, the aliases are gone and every removed role has its grep proof | `--filter DesignSystemConventionTests` (deadToken and deprecated at zero) prints `issues 0` and `grep -rn 'listAsh\|listIron' app/native/sources/native-app` prints no match outside `tokens/` history in the record | Unmet | - | - |
| AC-012 | REQ-012 | Given every `info` blue use outside charts, agent activity and updates, When the ledger is read against the code, Then each use has its verdict and reason and sand still stands at `#E8C9A0` | `grep -rn 'TranscriberTheme.info\b' app/native/sources/native-app/local-storage-usage-view.swift app/native/sources/native-app/notes-block-editor.swift` and the ledger rows in `app/design-system/DESIGN.md` agree, and `grep -n 'E8C9A0' app/native/sources/native-app/design-system/tokens/palette.swift` still matches | Unmet | - | - |
| AC-013 | REQ-013 | Given a floating surface and `models-view` under Increase Contrast and Reduce Motion, When the settings change, Then the surface follows and the motion does not run, and at the default settings the pictures are the start pictures | `--filter MeetingNotificationController` (or the floating surface suites the step names) and a Reduce Motion test in the motion suite print `issues 0`, with the pairs in the record | Unmet | - | - |
| AC-014 | REQ-014 | Given the window from its smallest to 1920 points at 100, 150 and 200 percent, When the new roles draw, Then nothing is cut, no control overlaps another and no floating surface reads a live zoom token | `--filter SizeLadderTests` and the width sweeps of the touched suites print `issues 0`; `floatingLiveToken` stands at 0 | Unmet | - | - |
| AC-015 | REQ-015 | Given the strips and a floating surface with no pointer, When the listed keys are pressed and VoiceOver reads, Then each control is reached in order with its name, value and state | The accessibility expectations of the touched suites print `issues 0`, then the operator tries keys and VoiceOver on the floating surfaces and the two strips | Unmet | - | - |
| AC-016 | REQ-016 | Given the measures taken at step 0, When the same measures run after the join, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` prints `issues 0`, with numbers before and after in the record | Unmet | - | - |
| AC-017 | REQ-017 | Given the step 6 pairs, When a reviewer who did not build them opens each pair, Then every pair is judged and every kept difference has its reason and source | The pairs stand in the run folder the record names, and the review of `../scripts/drawing-check.py check 032` covers them | Unmet | - | - |
| AC-018 | REQ-018 | Given the built change, When the document checkers run, Then every one passes, `styles/mapping.md` is unchanged and no document names a name that is gone | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and `git diff --stat` shows no `styles/mapping.md` | Unmet | - | - |
| AC-019 | REQ-019 | Given the built phase with no drawing of its own, When a reviewer who did not build it judges the start pictures and the step 6 pairs, Then the pictures are identical apart from the named corrections and the operator has answered the odd sizes | `python3 ../scripts/drawing-check.py check 032` | Unmet | - | - |
| AC-020 | REQ-020 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Nothing is built. All criteria are open.
<!-- /ANCHOR:closure -->
