---
title: "Acceptance Criteria: A page beside every component"
description: "The criteria this packet must satisfy before it may be closed, each one met, waived by a decision record, or superseded by one."
trigger_phrases:
  - "component pages acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/033-component-pages"
    last_updated_at: "2026-12-26T21:30:00Z"
    last_updated_by: "claude-session"
    recent_action: "Authored the acceptance criteria for this packet"
    next_safe_action: "Meet, waive or supersede the open criteria"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "scaffold-033-component-pages"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: A page beside every component

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/033-component-pages`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-26
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given each of the five folders, When its README is read against the manifest, Then every part of the folder stands listed with a link and every helper without a page stands with its reason | `--filter ComponentPages` reads every folder README against `components.json` and prints `issues 0` | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:31e5a98800d4 |
| AC-002 | REQ-002 | Given a component of the manifest, When its page beside the Swift file is opened, Then its properties, tokens and where-used stand generated in their sections and plain words stand before Swift | `--filter ComponentPages` and `--filter DesignSystemCatalogTests` print `issues 0` | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:8dfcfdf97175 |
| AC-003 | REQ-003 | Given a changed default, a new use and a new token, When the generator check runs, Then each stale page is named and the suite fails | `python3 app/design-system/scripts/component-pages.py --check` prints no stale page, and `--filter ComponentPages` prints `issues 0` | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:97349da534ab |
| AC-004 | REQ-004 | Given an old page and its README copy, When the pair is compared, Then the facts only the copy held stand in the page and the table row names where each went | `git log --follow` of three moved pages shows the old path, and the table in `implementation-summary.md` holds as many rows as `components.json` holds components | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:eb8af58fa0b7 |
| AC-005 | REQ-005 | Given the old folders deleted, When the tree is searched, Then no live path resolves into `app/design-system/components/` and no symlink of it stands | `grep -rn 'design-system/components/' app/design-system app/ARCHITECTURE.md app/native/sources/native-app/README.md app/assets/screenshots/components/index.md app/feature-catalog` prints no match in a live path, and `--filter DesignSystemCatalogTests` prints `issues 0` | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:426fdf240a8e |
| AC-006 | REQ-006 | Given every reader of the old place, When its links are followed, Then each resolves at the md beside the Swift file | `python3 scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app` prints `violations=0` and `--filter DesignSystemManifestTests` prints `issues 0` | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:cfa9d2db87af |
| AC-007 | REQ-007 | Given the tokens README, When it is read and grepped, Then the tiers stand explained, the catalog of phase 032 is linked and no token value stands by hand | `grep -nE '#[0-9A-Fa-f]{6}' app/native/sources/native-app/design-system/tokens/README.md` prints no match, and `--filter ComponentPages` prints `issues 0` | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:b4b4e33ae9fa |
| AC-008 | REQ-008 | Given the where-used lists, When the empty ones are named, Then the record list equals the script list and no component file was deleted | The named list in `implementation-summary.md` equals the empty-where-used list of `component-pages.py --check`, and `git log` of the phase shows no deleted Swift component file | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:8fce1b3b56c8 |
| AC-009 | REQ-009 | Given the new md files beside the Swift code, When the app builds and the component pictures are drawn, Then no unhandled-file warning stands and every component picture is byte-equal with the start set | `swift build --package-path app/native` prints no unhandled-file warning, and the components part of `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` compares byte-equal | Unmet | - | - |
| AC-010 | REQ-010 | Given the components screen and a page picture link, When they are followed, Then every part shows and every link resolves to a decoded gallery PNG | `--filter DesignSystemComponentsTests` and `--filter DesignSystemMoleculeTests` print `issues 0` | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:5aa95706fe98 |
| AC-011 | REQ-011 | Given the measures taken before the change, When the same measures run after it, Then no number is over its budget or above the earlier one beyond its noise | `swift test --package-path app/native --filter PerformanceBudgetTests` prints `issues 0`, with numbers before and after in the record | Unmet | - | - |
| AC-012 | REQ-012 | Given a folder README and the three parts the operator picks, When she opens their pages without reading Swift first, Then each page tells her what the part is, its properties, its tokens and where it is used | The operator tries three pages from the folder lists, then the answer is quoted in `implementation-summary.md` | Unmet | - | - |
| AC-013 | REQ-013 | Given the built change, When the document checkers run, Then every one passes and no document names the old folders as the place of a page | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:f2767af161ef |
| AC-014 | REQ-014 | Given the built phase with no drawing of its own, When a reviewer who did not build it judges every criterion in the code and the pages, Then each criterion is met and the gallery pictures stand unchanged | `python3 ../scripts/drawing-check.py check 033` | Unmet | - | - |
| AC-015 | REQ-015 | Given the finished phase, When the design system and the code skill are read, Then they describe the app as built and name the same-commit rule for a changed part and its page | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the phase record | Met | - | 14531cb5a17c538c7b4f46b983fb90421655c79f:98241d5975b1 |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No

Steps 1 to 4 are built and measured, and the closing step landed. AC-001 to AC-008, AC-010, AC-013 and AC-015 are met. AC-009, AC-011, AC-012 and AC-014 stand open for the reasons in implementation-summary.md: the full picture byte comparison has not run, the closing order told this lane not to run the speed suites, and the operator try and the independent reviewer have not run.
<!-- /ANCHOR:closure -->
