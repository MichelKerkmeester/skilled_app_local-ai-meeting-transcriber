---
title: "Goal: A page beside every component"
description: "The durable directive this packet executes against and the criteria that decide when it is done."
trigger_phrases:
  - "component pages goal"
importance_tier: "important"
contextType: "planning"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/033-component-pages"
    last_updated_at: "2026-12-26T21:30:00Z"
    last_updated_by: "main-session"
    recent_action: "Authored the durable directive"
    next_safe_action: "Build after the items the loop names"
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
# Goal: A page beside every component

<!-- SPECKIT_TEMPLATE_SOURCE: goal | v2.2 -->
<!-- HVR_REFERENCE: .skilled/skills/sk-doc/sk-create-with-human-voice/references/hvr-rules.md -->
<!-- GOAL_AUTHORING: .skilled/skills/sk-doc/sk-create-goal/SKILL.md -->

---

<!-- ANCHOR:directive -->
## 1. DURABLE DIRECTIVE

**Objective:** A designer opens the folder of the part she wants and finds its one page beside the code, with its properties, tokens and uses in plain words first.

### Decisions

Frozen choices. Changing one is an amendment.

| ID | Decision |
|----|----------|
| D1 | One text per component lives next to the Swift code, named by its slug; the folder README of its tier lists it |
| D2 | The token names settle in phase 032 first; this phase reads them through its catalog and changes none |
| D3 | Properties, tokens and where used are generated from the code between markers; people write the rest, plain words first and Swift last |
| D4 | The 113 pages move with their history; both old texts are compared per component and no fact is lost before a copy goes |
| D5 | A changed part changes its page in the same commit, with a changelog entry; `ComponentPagesTests` fails until it does |
| D6 | A component without a caller is named to the operator and kept; losing a function needs a yes this phase does not ask for |
| D7 | The token files get no page each: the tokens README explains the tiers and links the catalog, and lists no value by hand |
<!-- /ANCHOR:directive -->

---

<!-- ANCHOR:completion -->
## 3. COMPLETION CRITERIA

- [x] Every component of `components.json` has its slug md beside its Swift file, with properties, tokens and where-used generated and current, and `ComponentPagesTests` reports 0 issues
- [x] The five folder READMEs list every part and every helper without a page, with its reason
- [x] The comparison table holds one row per component, the old folders are gone and no reader resolves into them
- [ ] The build log holds no unhandled-file warning for the md pages and the component pictures are byte-equal with the start set
- [x] The components without a caller are named in the record and none was deleted
- [ ] `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `PerformanceBudgetTests` report 0 issues, and `sk-code--skilled-transcriber/` names the new place and the same-commit rule or the phase record says why none changed
- [ ] `python3 scripts/drawing-check.py check 033` from the packet folder prints `RESULT: PASSED`, with a reviewer who did not build the phase and the operator's try of three pages
- [ ] `bash scripts/verify.sh 033` from the packet folder prints `RESULT: PASSED`
<!-- /ANCHOR:completion -->

---

<!-- ANCHOR:log -->
## 4. LOG

Everything below is VOLATILE. It is not part of the directive, it is not copied
into the objective, and it is expected to grow. Progress, evidence, deviations
and findings belong here.

### Progress

| Item | State | Evidence |
|------|-------|----------|
| Build | Steps 1 to 4 built, then the closing step landed the docs files, dissolved the carried over blocks, gave every token row a value and meaning, and gave six candidate parts their own pages | Lane build `close1` and suites on the compiled copy. See implementation-summary.md |

### Deviations and findings

| Item | Note |
|------|------|
| Counted on `1cdc578bc` | 113 components in 96 Swift files, 113 old pages with 226 symlinks, 65,489 words in `app/design-system/README.md`, 28 Swift files without a manifest component and 12 components without a caller outside their own file (see `spec.md` Measured Behavior) |
| Recounted at build head `002607c4b` | 114 components in 97 Swift files, 114 pages moved, 31 Swift files without a manifest component (the token folder grew to 17 files), and 12 components without a caller outside their own file, a partly different set. Folder tree row, Drag plate and Drop outline joined the manifest since the earlier count, and Tile grid and Columns browser left it |
<!-- /ANCHOR:log -->
