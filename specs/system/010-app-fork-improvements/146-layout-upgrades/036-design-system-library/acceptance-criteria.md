---
title: "Acceptance Criteria: A browsable design system with scannable READMEs"
description: "The criteria that decide whether the browsable design system may close."
trigger_phrases:
  - "design system library acceptance criteria"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/036-design-system-library"
    last_updated_at: "2026-12-27T06:20:00Z"
    last_updated_by: "main-session"
    recent_action: "Wrote the criteria"
    next_safe_action: "Start the lanes"
    blockers: []
    key_files: []
    session_dedup:
      fingerprint: "sha256:0000000000000000000000000000000000000000000000000000000000000000"
      session_id: "layout-upgrades"
      parent_session_id: null
    completion_pct: 0
    open_questions: []
    answered_questions: []
---
<!-- SPECKIT_TEMPLATE_SOURCE: acceptance-criteria | v2.4 -->
# Acceptance Criteria: A browsable design system with scannable READMEs

<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->

> This document decides whether the packet may close. A packet is closeable when
> every row below is `Met`, `Waived` or `Superseded`. A `Waived` or `Superseded`
> row MUST name an ADR that exists in `decision-record.md`.

---

<!-- ANCHOR:metadata -->
## 1. METADATA

**Packet:** `system/010-app-fork-improvements/146-layout-upgrades/036-design-system-library`
**Level:** 2
**Status:** Draft
**Date:** 2026-12-27
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:criteria -->
## 2. CRITERIA

| AC-ID | REQ | Given / When / Then | Verification | Status | Waiver | Verified-At |
|---|---|---|---|---|---|---|
| AC-001 | REQ-001 | Given the folder of any part, When it is opened, Then its README, code and picture stand together and each link resolves to the one source | `python3 app/design-system/scripts/component-links.py` prints `issues 0`, and `git log --diff-filter=RD --name-only` over the phase names no Swift file Proof: python3 app/design-system/scripts/component-links.py prints issues 0 (run 2026-12-28), DesignSystemCatalogTests passed in joined-36. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:e593593db9f0 |
| AC-002 | REQ-002 | Given the template and the Badge page, When both are read, Then the model has every required section in order and stays inside every limit | `python3 app/design-system/scripts/test_check_readme_shape.py` prints `OK`, and `python3 app/design-system/scripts/check-readme-shape.py app/native/sources/native-app/design-system/atoms/badge.md` prints `issues 0` Proof: python3 app/design-system/scripts/test_check_readme_shape.py prints OK and check-readme-shape.py on atoms/badge.md prints issues 0 (run 2026-12-28). | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:b60180ec1dd1 |
| AC-003 | REQ-003 | Given an old page and its new form, When the fact list is read against both, Then every fact has a place or a stated reason and every new sentence is true in the code | `python3 app/design-system/scripts/check-readme-shape.py` prints `issues 0`, and each lane report holds the fact list of its pages with a place or a reason for every row Proof: python3 app/design-system/scripts/check-readme-shape.py prints issues 0 (run 2026-12-28), the eleven lane fact folders under L/live hold a fact list per page. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:1a44b3510011 |
| AC-004 | REQ-004 | Given a token file, When its folder is opened, Then a README of its own says what the values decide and a picture shows them where they can be seen | `python3 app/design-system/scripts/check-readme-shape.py` prints `issues 0`, no README under `app/design-system/components/tokens/` is a link, and a search for a hex value in them prints no match Proof: check-readme-shape.py prints issues 0 (run 2026-12-28), no README under app/design-system/components/tokens/ is a link, and a hex search in them prints no match. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:7daa5985e330 |
| AC-005 | REQ-005 | Given an app page, When its folder is opened, Then the README says what a person does there, what it is built from and how it changes with the window, beside its code and pictures | `python3 app/design-system/scripts/component-links.py` prints `issues 0`, and `ls app/design-system/pages` prints the 19 folders and `pages.json` Proof: component-links.py prints issues 0 (run 2026-12-28), app/design-system/pages holds 19 page folders and pages.json stands. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:16687ec36553 |
| AC-006 | REQ-006 | Given an old README section, When its row is read, Then its facts stand in the guide or page the row names, and no text points at a heading that is gone | `wc -w app/design-system/README.md` prints less than 900 without its generated list, `python3 app/design-system/scripts/check-readme-shape.py` prints `issues 0`, and the lane reports hold one row per old section Proof: app/design-system/README.md holds 491 words before its generated lists (run 2026-12-28), check-readme-shape.py prints issues 0. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:41d000ad91a9 |
| AC-007 | REQ-007 | Given one planted long paragraph or one broken link, When the suite runs, Then it fails and names the file and the line | `--filter ComponentPages` and `--filter DesignSystemCatalogTests` print `issues 0`, and one planted long paragraph and one broken link each turn the suite red by name Proof: ComponentPagesTests passed in joined-36, python3 app/design-system/scripts/test_check_readme_shape.py and test_component_links.py print OK (run 2026-12-28). | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:84ff8c55a471 |
| AC-008 | REQ-008 | Given the pictures before the phase, When they are drawn after it, Then none differs | `git diff --stat` over `app/native/sources/` names only `.md` files and token gallery samples, and the picture compare prints 0 changed | Unmet | - | - |
| AC-009 | REQ-009 | Given three folders of own choice, When the operator reads them, Then the operator says that they are easy to scan | The answer of the operator is quoted in `implementation-summary.md` | Unmet | - | - |
| AC-010 | REQ-010 | Given the built phase, When a reviewer who did not build it reads two documents of each lane against the code, Then every sentence is true and the operator has answered | `python3 ../scripts/drawing-check.py check 036` prints `RESULT: PASSED` | Unmet | - | - |
| AC-011 | REQ-011 | Given the finished phase, When the code skill and the start page are read, Then they name the folders, the template and the commands as built | `--filter DesignSystemManifestTests` prints `issues 0`, and the convention, catalog and playbook checkers print `violations=0` Proof: DesignSystemManifestTests passed in joined-36, convention_check.py, check_catalog_anchors.py and check_playbook_scenarios.py each print violations=0 (run 2026-12-28), sk-code--skilled-transcriber/references/swiftui/design-system-folder.md:22 names the folders and checks. | Met | - | 63c78e13eafebbc89a595c192b58ecd5539912a8:666136bc5b2b |
<!-- /ANCHOR:criteria -->

---

<!-- ANCHOR:closure -->
## 3. CLOSURE STATEMENT

**Closeable:** No
8 of 11 criteria Met and 0 Superseded. Still Unmet: AC-008 AC-009 AC-010. Each Unmet row names its missing run or its person in its Verification cell. Strict validation ran in the paperwork pass of 2026-12-28.
<!-- /ANCHOR:closure -->
