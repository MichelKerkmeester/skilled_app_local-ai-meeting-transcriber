---
title: "Implementation Plan: A front door, six recipes and one check for designers"
description: "Inventory first, then the front door and router, the look and check commands, the copy files by page group and the join."
trigger_phrases:
  - "designer quick steps plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: A front door, six recipes and one check for designers

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Markdown in the design system and the code skill, bash in `scripts/app.sh`, Python in `scripts/checks/`, Swift copy files in the app |
| **Framework** | The picture suite of `screenshot-reference-render-tests.swift` and the token catalog and component pages of phases 032 and 033 |
| **Storage** | No data change. Words move into copy files and pictures stay committed |
| **Testing** | Swift Testing suites (`DesignSkillRouterTests` and `PageCopyTests` new), the checker tests in `scripts/checks/`, the reference render for picture identity |

### Overview
Step 0 inventories the words on the build head. Step 1 writes the front door, the six recipes, the router route and the contradiction fixes. Steps 2 and 3 build the look and check commands. Step 4 moves the words page group by page group. Step 5 joins, compares the pictures and updates the documents.

### Sizes from the drawing

There is no drawing of this phase, so no size is taken from one. The counts are the manifest's own on `892d967e6`: 408 pictures, 276 screens and 132 components, re-read in step 0.

### Reused parts

- The picture suite and its `TRANSCRIBER_SCREENSHOT_ONLY`, `TRANSCRIBER_SCREENSHOT_ROOT` and `CFFIXED_USER_HOME` contract
- The synced build copy and cache of `scripts/app.sh`
- The "Pick a token" table and catalog of phase 032 and the component pages of phase 033
- `check_readme_images.py` as the guard of the picture lists that `--keep` rebuilds
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phase `033-component-pages` has a passing `build` item in `../loop.md`
- [ ] The feature catalog line numbers are the only open question and no step waits for it

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `bash scripts/app.sh look dictionary` and `bash scripts/app.sh check-design` pass on the clean tree
- [ ] The picture compare shows 0 differing pixels outside the ellipsis sites
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Inventory, front door, look, check, copy files, join

### Key Components
- **Start page**: `app/design-system/START.md`, the table of `spec.md` and the three limits
- **Recipes and router**: six files in `sk-code--skilled-transcriber/recipes/`, the `DESIGN_CHANGE` intent checked first, the `recipes` base in the discovery
- **Look**: the `look` command in `scripts/app.sh`, the pixel compare and sheet in `scripts/checks/look-sheet.py`
- **Check**: the `check-design` command, the lane table and sentences in `scripts/checks/check-design.py`
- **Copy files**: one `<page>-copy.swift` per page group file of step 4 and `common-copy.swift`

### Data Flow
The manifest gives look its pictures and the committed paths. The picture suite draws on the synced copy with a synthetic home. The sheet helper compares pixels in the cache. Check-design reads the changed paths and the suite outputs. The copy constants give every call site its words.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Every page view | Loose words and copy enums in view files | Reads its `<page>-copy.swift` constants | Picture identity, page suites |
| `scripts/app.sh` | status, build, previews and install | Gains look and check-design | Usage line, clean runs of both |
| `ROUTER.md` keyword lists | No plain design words | `DESIGN_CHANGE` first, plain words, recipes base | `DesignSkillRouterTests`, the thirteen requests |
| Committed pictures | The before set of every look run | Filed again only by `--keep` | Index checkers, the one-word sheet |
| Phase 035 | Needs the copy files and the lane table | Reads both as built here | Its step 0 inventory |
| The six contradiction files | Old wordings against the code | Resolved in their files | REQ-005 greps |

Required inventories:
- Every in-scope file with its page key, every copy enum and every loose static visible literal (step 0).
- Every shared word site proposed for `common-copy.swift` with its meaning verdict.
- Every three-dot site that becomes `…`, by page group.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

Steps 2 and 3 may start as soon as step 1 stands. Step 4 runs by group side by side after step 0. Inside a step, the files named are the files nobody else touches in that step.

### Step 0: Inventory (one builder)

Re-measure Measured Behavior on the build head. Write the inventory in `implementation-summary.md`: every in-scope file with one page key, every copy enum with its target copy file, every loose static visible literal with its target or its exemption and reason, the shared words with their meaning verdict per site, the ellipsis sites per group and the re-measured Find lists of the six recipes. Nothing else changes.

- Exclusive files: `implementation-summary.md`
- Check: the groups of step 4 and the allowed constants of `common-copy.swift` stand fixed in the record before a group starts

### Step 1: Front door, recipes and router (one builder)

Write the start page and its three links. Write the six recipes with the five heads and the re-measured Find lists. Add `DESIGN_CHANGE` to the intent model, the signals, the map and the selection order of `ROUTER.md`, with the `recipes` base in the discovery. Resolve the six contradictions in their files. Write `DesignSkillRouterTests` with the thirteen requests of `spec.md`.

- Exclusive files: `app/design-system/START.md`, `app/AGENTS.md`, `app/design-system/README.md`, `sk-code--skilled-transcriber/SKILL.md`, `sk-code--skilled-transcriber/ROUTER.md`, `sk-code--skilled-transcriber/recipes/`, `sk-code--skilled-transcriber/references/swiftui/design-system.md`, `sk-code--skilled-transcriber/references/swiftui/components.md`, `sk-code--skilled-transcriber/references/testing/screenshots.md`, `sk-code--skilled-transcriber/references/swift/skilled-transcriber-swift.md`, `.github/PULL_REQUEST_TEMPLATE.md`, `app/design-system/component-entry-template.md`, `app/native/tests/transcriber-tests/design-skill-router-tests.swift`
- Nobody else edits the router or a recipe in this phase

### Step 2: Look (one builder)

Add the `look` command to `scripts/app.sh` and the sheet helper to `scripts/checks/look-sheet.py` with its planted-difference test. The command syncs the build copy, refuses an unknown key with the known keys, sets the synthetic home and the cache root, draws the matched shots and prints the changed count and the sheet path. `--keep` files the pictures and rebuilds the two indexes and contact sheets.

- Exclusive files: the look parts of `scripts/app.sh`, `scripts/checks/look-sheet.py`, `scripts/checks/test_look_sheet.py`
- Check: step 2 of the proof in REQ-006 and REQ-007, the clean run and the one-word run quoted in the record

### Step 3: Check-design (one builder)

Add the `check-design` command to `scripts/app.sh` and the lane and sentence helper to `scripts/checks/check-design.py` with its lane tests. The command syncs the build copy, prints tree and commit, runs the named suites and prints the lane first. The helper reads the lane table of `spec.md`, including the token range rule through the catalog of phase 032.

- Exclusive files: the check-design parts of `scripts/app.sh`, `scripts/checks/check-design.py`, `scripts/checks/test_check_design.py`
- Check: the five planted faults of REQ-009 in a throwaway copy, quoted in the record

### Step 4: Copy files by page group (builders side by side)

Each group creates its `<page>-copy.swift` files, moves its copy enums and loose literals into them, reads the constants at every call site, converts its ellipsis sites and points its word-asserting tests at the constants. Two commits per group: the new copy files with the enums moved, then the loose literals. Pictures stay equal apart from the group's ellipsis sites.

| Group | Files by the inventory patterns |
|---|---|
| G1 | `meetings-*`, `meeting-*`, `calendar-*`, the today and day pages |
| G2 | `dictionary-*`, `people-*`, `person-*`, `folder*` |
| G3 | `chat-*`, `notes-*`, `templates-*`, `meeting-chat-*`, `meeting-notes-*` where step 0 assigns them here instead of G1 |
| G4 | `settings-*`, `models-*`, `shortcuts-*`, `onboarding-*`, `about-*`, `dashboard-*`, sidebar pages |
| G5 | `insights-*`, `dictation*`, `search-*`, `terminal-*`, `activity-*` |
| G6 | The floating and notification surfaces, `meeting-recorder-*`, `recording-*`, and `common-copy.swift` alone |

- Exclusive files per group: its inventory list and its new copy files, and nothing else. Only G6 creates `common-copy.swift`. The other groups read only the shared constants the inventory of step 0 fixed by name
- A file that step 0 assigned to two groups is settled in the inventory before a group starts. Precedence: a named file wins over a folder pattern, then the floating surfaces win over the page patterns

### Step 5: Join and documents (one builder)

Write `PageCopyTests` against the inventory. Run the full picture compare against the build head start set and list the ellipsis sites. Update the design system, the code skill and the changelog, and add the two new suites to `scripts/gate-config.sh` and one shard in `app/scripts/run_ci_test_shard.sh`.

- Exclusive files: merge commits, `app/native/tests/transcriber-tests/page-copy-tests.swift`, `scripts/gate-config.sh`, `app/scripts/run_ci_test_shard.sh`, `app/changelog/`, the code skill changelog

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Router words, the thirteen requests, recipe heads and links | `design-skill-router-tests.swift`, the router pseudocode run in the record |
| Unit | Lane table, sentences, sheet counts | `scripts/checks/test_check_design.py`, `scripts/checks/test_look_sheet.py` |
| Unit | Copy inventory, exemptions, ellipsis | `page-copy-tests.swift` |
| Regression | Every touched page suite and the width sweeps | The suites of the groups, `size-ladder-tests.swift` |
| Visual | Picture identity apart from the ellipsis sites | `screenshot-reference-render-tests.swift` with `TRANSCRIBER_SCREENSHOT_RENDER=1`, compared with the start set |
| Manual | The longest words at 150 percent, a fresh agent word change from the recipe alone | The operator, last |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `033-component-pages` | Internal | Planned | The recipes would name the old component folders |
| `032-token-system` catalog | Internal | Planned | The token lane and recipe would read a hand list |
| `035-design-panel` | Internal | Planned | None on this phase, and it reads the copy files and lane table |

### Order against the other phases

After 033 and the page joins, before 035 and before the one full test on the final head.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a picture moves outside the ellipsis sites, a shared word joins two meanings, or look writes into the repository without `--keep`.
- **Procedure**: revert the one group or step commit. The copy files revert with their group, the commands revert in `scripts/app.sh`, and the committed pictures come back from the start set of step 0.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `033-component-pages` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close (phase 035, then the full test) |
<!-- /ANCHOR:phase-deps -->

---
