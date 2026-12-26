---
title: "Acceptance Criteria: A front door, six recipes and one check for designers"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "designer quick steps acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/034-designer-quick-steps"
    last_updated_at: "2026-12-26T21:40:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-034-designer-quick-steps"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: A front door, six recipes and one check for designers

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/034-designer-quick-steps`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the build head and the in-scope files, When step 0 runs, Then every file stands once with its page key, every copy enum and loose literal has its target or its reasoned exemption, and the recipe Find lists are re-measured | The inventory stands in `implementation-summary.md` and `--filter DesignSkillRouter` plus `--filter PageCopy` print `issues 0` against it | Unmet | - | - |
| AC-002 | REQ-002 | Given the start page, When its three links are followed, Then each resolves in one screen to the token table, the copy file rule, the recipe or the component page it names | `--filter DesignSkillRouter` prints `issues 0` and `python3 scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app` prints `violations=0` | Unmet | - | - |
| AC-003 | REQ-003 | Given a design request of one of the six kinds, When its recipe is opened, Then the five heads stand in order with the files of that kind and the review step for sensitive words | `--filter DesignSkillRouter` prints `issues 0` with each recipe file and head found | Unmet | - | - |
| AC-004 | REQ-004 | Given each of the thirteen requests of the spec, When the router selects, Then the design-change route wins and returns the recipe of the table | `--filter DesignSkillRouter` prints `issues 0` and the pseudocode run quoted in the record returns each recipe | Unmet | - | - |
| AC-005 | REQ-005 | Given the six old wordings against the code, When they are searched after the fixes, Then none stands and each file says what the code and the checks do | `grep -rn 'corner radii stay plain numbers' sk-code--skilled-transcriber/references/swiftui/design-system.md` and the five other old wordings print no match, and `--filter DesignSkillRouter` prints `issues 0` | Unmet | - | - |
| AC-006 | REQ-006 | Given the clean tree and the dictionary key, When look runs, Then the dictionary pictures are drawn against the committed ones, the sheet stands in the cache and no repository file changed | `bash scripts/app.sh look dictionary` prints 0 changed apart from the named moving pictures, and `git status --porcelain` for `app/assets` is empty | Unmet | - | - |
| AC-007 | REQ-007 | Given one changed word in a copy file, When look runs and then runs with `--keep`, Then one picture differs on the sheet and after keeping the indexes count the filed pictures without a violation | The one-word sheet stands in the record and `python3 -I scripts/checks/check_readme_images.py --root .` prints no violation after `--keep` | Unmet | - | - |
| AC-008 | REQ-008 | Given the clean tree, When check-design runs, Then it prints the synced tree and commit, the lane green and `issues 0` in each named suite | `bash scripts/app.sh check-design` prints lane green with no changed paths and `issues 0` in each named suite | Unmet | - | - |
| AC-009 | REQ-009 | Given five planted faults in a throwaway copy, When check-design runs, Then five plain sentences name lane, file and remedy and the exit code is non-zero | The five quoted runs stand in `implementation-summary.md` and `python3 -I scripts/checks/test_check_design.py` prints `issues 0` | Unmet | - | - |
| AC-010 | REQ-010 | Given the joined copy files, When the sources are searched, Then one copy file stands per page, every copy enum stands in a copy file and none stands elsewhere in scope | `--filter PageCopy` prints `issues 0` and the copy enum grep prints only `*-copy.swift` lines | Unmet | - | - |
| AC-011 | REQ-011 | Given an in-scope page file and its tests, When they are read against the inventory, Then no loose static visible literal stands outside the reasoned exemptions, shared words mean one thing and word tests read the constants | `--filter PageCopy` prints `issues 0` and the suites of the touched pages print `issues 0` | Unmet | - | - |
| AC-012 | REQ-012 | Given every copy string, When it is searched for three dots, Then none stands, the ellipsis character stands, and differing pixels stand only at the listed sites | The three-dot grep on the copy files prints no match and the compare report lists the sites with before and after pictures | Unmet | - | - |
| AC-013 | REQ-013 | Given the start pictures, When the joined phase is drawn at 100 and 150 percent and with Increase Contrast, Then no pixel differs outside the listed ellipsis sites | `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` twice, start and after, with the compare in `implementation-summary.md` | Unmet | - | - |
| AC-014 | REQ-014 | Given the longest word of each touched page at 150 percent in the smallest window, When the page draws, Then nothing is cut and no control overlaps another | `--filter SizeLadderTests` and the width sweeps print `issues 0`, then the operator tries the longest words | Unmet | - | - |
| AC-015 | REQ-015 | Given the measures taken at step 0, When the same measures run after the join, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` prints `issues 0`, with numbers before and after in the record | Unmet | - | - |
| AC-016 | REQ-016 | Given the built phase with no drawing of its own, When a reviewer who did not build it judges the look sheets, the planted faults and the fresh recipe run, Then each criterion is met and the operator has answered | `python3 ../scripts/drawing-check.py check 034` | Unmet | - | - |
| AC-017 | REQ-017 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built and name the recipes, the two commands and the copy rule | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Unmet | - | - |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Nothing is built. All criteria are open.
<!-- /ANCHOR:closure -->
