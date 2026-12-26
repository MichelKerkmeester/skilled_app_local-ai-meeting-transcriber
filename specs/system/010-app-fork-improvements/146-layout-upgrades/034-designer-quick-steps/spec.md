---
title: "Feature Specification: A front door, six recipes and one check for designers"
description: "A start page with six recipe guides and plain router words, one look command with before and after pictures, one check in plain words with its lane, and the words of each page in one Swift file per page."
trigger_phrases:
  - "designer quick steps"
  - "phase 34 designer quick steps"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: A front door, six recipes and one check for designers

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, after the page joins and phase 033, before the design panel phase 035 |
| **Status** | Planned |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 34 of 35 |
| **Predecessor** | 033-component-pages |
| **Successor** | 035-design-panel |
| **Handoff Criteria** | A designer finds her recipe, her page pictures and her lane without knowing the test names, and the words of every page stand in one Swift file with unchanged pictures |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 34** of the Build the approved page layouts specification.

**Scope Boundary**: The front door of the design system (`app/design-system/START.md`), the design recipes and router words of the code skill, two commands in `scripts/app.sh` and the words of the pages. No page changes its layout, its behaviour or, apart from the ellipsis sites, its picture. The steps of the designer plan that the operator did not choose (page folders, split large types and feature catalog line numbers) are not built here.

**Dependencies**:
- Phase `033-component-pages`: its `build` item in `../loop.md` must pass, so the recipes name the component page beside the Swift file and the catalog of phase 032
- Every page phase build: the words move on the joined app, so the inventory of step 0 counts the joined files

**Deliverables**:
- The start page with its table and links from the code skill, `app/AGENTS.md` and the design-system README
- Six recipes under the five heads Find, Change, Look, Check and Hand over, and a design-change router route with plain words
- `app.sh look <page>` with before and after pictures in the cache and `--keep` to file them
- `app.sh check-design` with the lane of the change and plain sentences for each finding
- One `<page>-copy.swift` per page, `common-copy.swift` for shared words and the ellipsis rule
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Asked on 2026-12-26 about a front end for designers, the operator answered "Yes, after the joins (Recommended)" to a start page with recipes and plain words in the skill router, `app.sh look <page>` and `app.sh check-design`. Asked who may finish a design change without a review, the operator answered "Designer alone, in range (Recommended)". Asked whether the app stays English for the coming year, the operator answered "English only (Recommended)", with the words of a page in one Swift file.

### Problem Statement

The parts, tokens and pictures stand. The path to them does not. The design system holds more than 60,000 words in two texts per component, the router keywords do not know the words colour, spacing, copy, button, card, icon or preview, and seeing one changed colour takes a build of minutes because the picture suite stands in the test target. The words of a page stand loose in the view files, in copy enums of several files and again in tests, so one word change touches about twelve files to be sure.

### Purpose
A designer opens one start page, follows the recipe for her change, sees before and after with one command and reads the verdict of the checks in plain words. A word change touches one copy file.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root at `892d967e6` (branch `layout-034`), the joined head this packet was written on. Phase 032 and 033 are planned on this head and land before this phase, so counts that name their files are re-measured in step 0 on the build head.

```text
$ git rev-parse --short HEAD
892d967e6

$ ls app/design-system/START.md scripts/checks/look-sheet.py 2>&1
No such file. The front door and the look sheet do not stand.
$ grep -n 'look\|check-design' scripts/app.sh
No match. The usage line of scripts/app.sh names status, build, previews and install only,
and cmd_previews (line 276) builds TranscriberAppCore for Debug previews.

$ wc -l -w sk-code--skilled-transcriber/SKILL.md sk-code--skilled-transcriber/ROUTER.md app/design-system/DESIGN.md app/design-system/README.md
115 lines, 828 words (SKILL.md), 183 lines, 1009 words (ROUTER.md)
497 lines, 16089 words (DESIGN.md), 4081 lines, 65978 words (README.md)

$ sed -n '71,83p' sk-code--skilled-transcriber/ROUTER.md | grep -ci 'colour\|color\|spacing\|copy\|button\|card\|icon\|preview\|badge\|loading'
0 for every word. token stands once, inside the phrase rem token.
The keyword lists of INTENT_SIGNALS hold none of the plain design words.

$ awk -F'\t' 'NR>1{n++; s[$7]++} END{print n " pictures,", s["stable"] " stable,", s["moving"] " moving"}' app/assets/screenshots/manifest.tsv
408 pictures, 405 stable, 3 moving
$ awk -F'\t' 'NR>1{print $1}' app/assets/screenshots/manifest.tsv | sort | uniq -c
276 screens, 132 components

$ grep -rn 'Text("' app/native/sources/native-app --include='*.swift' | wc -l
451 lines. Button(" 197 lines, .help(" 153 lines, accessibilityLabel(" 294 lines.
$ grep -rn 'enum [A-Za-z]*Copy' app/native/sources/native-app --include='*.swift' | wc -l
31 lines with a copy enum, among them DictionaryEmptyCopy (dictionary-view.swift:36)
and DictionaryPageCopy (dictionary-list-layout.swift:880) for one page in two files.
$ grep -rn '"Add word"' app/native/sources/native-app --include='*.swift'
dictionary-view.swift:39 (DictionaryEmptyCopy.addTitle), dictionary-view.swift:1359 (a loose
literal in the action panel), dictionary-review-view.swift:46 (DictionaryReviewCopy.addWord)
$ grep -rn '\.\.\.' app/native/sources/native-app --include='*.swift' | wc -l
381 lines hold three dots. Lines holding the ellipsis character: 328.
For the shared words: "Cancel" on 95 lines, "Done" on 33 lines, "Try again" on 31 lines.
```

The picture suite stands in `app/native/tests/transcriber-tests/screenshot-reference-render-tests.swift`. It is disabled unless `TRANSCRIBER_SCREENSHOT_RENDER=1`, requires `TRANSCRIBER_SCREENSHOT_ROOT` and a synthetic `CFFIXED_USER_HOME`, and redraws named shots through `TRANSCRIBER_SCREENSHOT_ONLY`. Committed pictures stand under `app/assets/screenshots/<kind>/<theme>/` by the `file` column of the manifest. The build cache of `scripts/app.sh` is `~/Library/Caches/transcriber/<tree>`, and its tests run from a synced copy of the tree in that cache.

```text
$ sed -n '58p' sk-code--skilled-transcriber/references/swiftui/design-system.md
Only border widths, hairlines of one point or less and corner radii stay plain numbers.
$ sed -n '16p' sk-code--skilled-transcriber/references/swiftui/components.md
...read the canonical style reference app/design-system/DESIGN.md first...
$ sed -n '13p' .github/PULL_REQUEST_TEMPLATE.md
...follows sk-cli--skilled-transcriber/references/code-conventions.md...
$ sed -n '140,145p' sk-code--skilled-transcriber/references/swift/skilled-transcriber-swift.md
No code token changes. No declaration moves... No formatter runs... no file is split for length.
$ sed -n '3,5p' app/design-system/component-entry-template.md
Every shared component gets one entry in README.md under Component manifest and entries.
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Step 0 inventory: every in-scope Swift file with its page key, every copy enum with its target copy file, every loose static visible literal with its target, and the shared words that mean the same everywhere
- The start page `app/design-system/START.md` with the table of the scope, linked from `sk-code--skilled-transcriber/SKILL.md`, `app/AGENTS.md` and `app/design-system/README.md`
- Six recipes in `sk-code--skilled-transcriber/recipes/` with the heads Find, Change, Look, Check and Hand over, and the design-change route in `ROUTER.md` in plain words, checked before the implementation route
- The six contradictions of Measured Behavior, each resolved in its file
- `app.sh look <page>` and `app.sh look <page> --keep` in `scripts/app.sh`, with the sheet helper in `scripts/checks/`
- `app.sh check-design` in `scripts/app.sh`, with the lane and sentence helper in `scripts/checks/`
- One `<page>-copy.swift` per page of the inventory, `common-copy.swift` for shared words, the moved copy enums, the ellipsis rule and the tests that assert visible words reading the constants
- New suites `DesignSkillRouterTests` and `PageCopyTests` in the gate list and one shard, the changelog entry and the code skill update

### Out of Scope
- The design panel of phase 035, among it `look --try` and token ranges beyond reading the catalog range when it stands
- Page folders under `src/pages/`, splitting the five large types and dropping the line numbers of the feature catalog: the designer plan lists them and the operator has not been asked (Open Questions)
- Cutting `DESIGN.md` to rules only and moving page history out of `components.md`: phase 032 writes its token tables and phase 033 the component pages, and neither decision asks for the cut here
- A string catalog, a second language and a localization build
- Any layout, behaviour or wording change beyond the ellipsis glyph

### What changes for the person
- Nothing on any page at 100 percent, apart from three dots becoming `…` at the listed sites
- A designer finds the start page, the recipe, the look command and the lane without learning a test name
- A word change edits one copy file and shows one differing picture in look

### The front door

One screen at `app/design-system/START.md`. Its table stands in this order:

| I want to change | Open | Look with |
| --- | --- | --- |
| A colour or a space | The "Pick a token" table in `DESIGN.md` and the token catalog of phase 032 | `app.sh look <page>` |
| Words | The `<page>-copy.swift` of the page | `app.sh look <page>` |
| A card on a page | The agent recipe "change a card" | `app.sh look <page>` |
| How a part behaves | Its component page beside the Swift file (phase 033) | `app.sh look <part>` |

Below the table stand the three limits in plain words: shared values only in the panel phase, a card layout change goes through an agent with pictures as the judge, and a red lane change stops the designer's agent.

### The six recipes

Each recipe carries the five heads Find, Change, Look, Check and Hand over. A designer's agent loads `SKILL.md`, one recipe and the one component page or token table it names. The Find list of each recipe is re-measured in step 0 on the build head, because phases 032 and 033 move the files and the names it lists. The starting lists from the measured walks stand here so no builder invents them:

| Recipe | For | Find starts with |
| --- | --- | --- |
| `change-a-token.md` | A colour, a space, a corner or a time for the whole app | The catalog entry and its plain label, the palette or step line of the token, the role map of `styles/mapping.md` as the hand check, the tests that hold the number, then look and the export of phase 032 |
| `change-words.md` | A button, a title, an empty state, a hint or an error | The exact words in the sources, the `<page>-copy.swift` list, or the loose site to move into it. The full twelve steps stand in the designer plan and the recipe carries them without shortening |
| `change-a-picture.md` | An icon or a brand mark | The glyph role and size of the mark, the generated icon file that is never edited by hand, and the system-owned marks that stay system-owned |
| `change-a-card.md` | The layout of one card or part on one page | The part file that takes values and closures and names no controller, its picture names in the reference render, and its component page of phase 033 |
| `add-a-state.md` | A state on a shared part | The part file, its state list, the forced-state helper, the manifest entry and values, its component page, the gallery sample, its picture, the manifest row, the index and the contact sheet |
| `add-a-part.md` | A new small part used on a page | The tier folder of the part, the manifest entry, its component page, a gallery sample, its picture, the two picture lists, a components screen sample, its suites in the gate list and one shard, the feature catalog and the changelog |

### The router route and its thirteen requests

`ROUTER.md` gains the intent `DESIGN_CHANGE` with the plain words colour, color, spacing, copy, words, button, card, icon, preview, badge, token, corner, state and loading. The selection checks `DESIGN_CHANGE` before `IMPLEMENTATION`, so a design word in a build request still routes to the recipe. The routable bases of the router pseudocode gain the `recipes` folder, so a recipe file loads through the guard. `UI_DESIGN_SYSTEM` keeps its place for requests that name the theme or a component type.

| # | Request | Recipe |
| --- | --- | --- |
| 1 | Change the spacing between cards to 20 points. | change-a-token |
| 2 | Change a color token. | change-a-token |
| 3 | Make the raised background a little lighter. | change-a-token |
| 4 | Change the words on the Add word button. | change-words |
| 5 | Change the words of a button and an empty state on Dictionary. | change-words |
| 6 | Show me the Dictionary page before and after a word change. | change-words |
| 7 | Change the layout of the Today card on the Meetings page. | change-a-card |
| 8 | Add a loading state to the button. | add-a-state |
| 9 | Add a state to a shared part. | add-a-state |
| 10 | Build a small badge part and use it on a page. | add-a-part |
| 11 | Make a new small part and use it on a page. | add-a-part |
| 12 | Change an icon on a part. | change-a-picture |
| 13 | Preview one part in all its states. | change-a-card |

### One command to look

`bash scripts/app.sh look <page>` wraps the picture suite of Measured Behavior. The page argument is a key whose manifest names contain the key, such as `dictionary`, `meetings`, `chat` or a component slug for `look <part>`. An unknown key is refused and the known keys stand in the refusal. The command syncs the build copy as the other commands do, sets `TRANSCRIBER_SCREENSHOT_RENDER=1`, `TRANSCRIBER_SCREENSHOT_ROOT` to a fresh folder in the cache and `CFFIXED_USER_HOME` to a synthetic home in the cache, and passes the matched shot names through `TRANSCRIBER_SCREENSHOT_ONLY`. The sheet helper compares each drawn picture with the committed picture at its manifest `file` path by pixel, writes before, after and difference pictures and an `index.html` with the counts and the changed names, and prints the changed count with the path. The three moving pictures of the manifest are named on the sheet when they differ. Nothing in the repository changes. `--keep` copies the drawn pictures over the committed paths and rebuilds the two lists that count them, `app/assets/screenshots/screens/index.md` and `app/assets/screenshots/components/index.md`, with their contact sheets, and prints the updated paths.

### One check in plain words

`bash scripts/app.sh check-design` syncs the build copy, prints the tree and commit it checked, runs the suites the design rules own (the convention, catalog, manifest, token export and role suites of phases 032 and 033, the router and page copy suites of this phase and the performance budget suite) and prints the lane of the change before the results. The lane comes from the changed paths against the tree and from added lines, by this table:

| Lane | Changed paths and lines | Who may finish |
| --- | --- | --- |
| Green | `*-copy.swift` and `common-copy.swift`, component pages and folder READMEs of phase 033, the start page, and a token value line whose catalog range stands and holds the new value | The designer alone, after look and check pass and the before and after picture is kept |
| Amber | A shared part file, a new token or type role, a `DESIGN.md` rule, an icon file, a token value line without a range or outside it | A design engineer or the operator reviews with the sheet |
| Red | A controller, store, schema or recording file, an added `Task`, a build script or package file, a privacy word in an added line, a test that proves behaviour | An engineer. The designer's agent stops |

Each finding of a named suite becomes one sentence with the file and line the suite prints and the plain remedy of its rule. A finding with no known remedy prints its suite text under "Not right yet". A clean run prints "Fine: contrast, words, component pages" with the checks that ran. The exit code is non-zero while any suite fails or the lane is red. The command adds no rule of its own.

### The words of a page

One `<page>-copy.swift` per page of the inventory stands beside the page's main view file and holds every user-visible static word of that page: titles, button labels, hints, VoiceOver labels, placeholders and empty-state words. The type keeps the name `<Page>Copy` with nested groups where the page has them, as the Dictionary example of the designer plan shows. Call sites read the constant, so the same words in the view, its hint and its action panel row cannot drift apart. Shared words stand in `common-copy.swift` as `TranscriberCommonCopy` only where every joined site means the same, starting with the words the inventory proves shared. Interpolated words keep their interpolation at the call site and their static fragments stand in the copy file where the inventory can split them without changing the sentence.

In scope stands every Swift file under `app/native/sources/native-app/` outside `design-system/` and outside the generated icon file that the inventory marks with a page key. Out of scope stand log lines, identifiers, file paths, sample content in tests and the design-system parts themselves, each with the reason in the inventory list. The ellipsis in every visible copy string is `…`. Words that speak about privacy, deleting, recording, cost or a permission keep the review of the recipe Hand over step.

### Decisions of the planner

- The look key is a substring of the manifest names. Reason: a page table in the script would drift from the manifest, and the manifest is the one list the picture suite reads.
- The sheet helper is a Python script in `scripts/checks/`. Reason: `app.sh` is bash, the pixel compare needs an image library the checks already use, and a test stands beside the other checker tests.
- The lane of a token value without a catalog range is amber. Reason: the operator's approval is for values in a range, and the range width is an open question of phase 035 that this phase reads but does not settle.
- Copy files stand beside the page files, not in page folders. Reason: page folders are a later undecided step and moving files here would fight the joins.
- The design-system parts keep their own words. Reason: the decision speaks of the words of a page, and a part's internal words belong to its component page of phase 033.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/design-system/START.md` | Create | The front door table and the three limits |
| `app/AGENTS.md` | Modify | One link to the start page |
| `app/design-system/README.md` | Modify | One link to the start page and the recipes |
| `sk-code--skilled-transcriber/SKILL.md` | Modify | The six recipes, the three limits and the links |
| `sk-code--skilled-transcriber/ROUTER.md` | Modify | The `DESIGN_CHANGE` route, its words and the recipes base |
| `sk-code--skilled-transcriber/recipes/change-a-token.md` | Create | Recipe with the five heads |
| `sk-code--skilled-transcriber/recipes/change-words.md` | Create | Recipe with the five heads and the twelve steps |
| `sk-code--skilled-transcriber/recipes/change-a-picture.md` | Create | Recipe with the five heads |
| `sk-code--skilled-transcriber/recipes/change-a-card.md` | Create | Recipe with the five heads |
| `sk-code--skilled-transcriber/recipes/add-a-state.md` | Create | Recipe with the five heads |
| `sk-code--skilled-transcriber/recipes/add-a-part.md` | Create | Recipe with the five heads |
| `sk-code--skilled-transcriber/references/swiftui/design-system.md` | Modify | The corner radius sentence follows the checker of phase 032 |
| `sk-code--skilled-transcriber/references/swiftui/components.md` | Modify | The read-first pointer routes to the recipe and the component page |
| `sk-code--skilled-transcriber/references/testing/screenshots.md` | Modify | The index and contact sheet are rebuilt by look with `--keep` |
| `sk-code--skilled-transcriber/references/swift/skilled-transcriber-swift.md` | Modify | The no-move rule states its comment-pass scope |
| `.github/PULL_REQUEST_TEMPLATE.md` | Modify | The style rule pointer names the code skill references |
| `app/design-system/component-entry-template.md` | Modify | The template describes the page beside the Swift file of phase 033 |
| `scripts/app.sh` | Modify | The `look` and `check-design` commands and their usage lines |
| `scripts/checks/look-sheet.py` | Create | The pixel compare and the cache sheet |
| `scripts/checks/check-design.py` | Create | The lane table and the plain sentences |
| `scripts/checks/test_look_sheet.py` | Create | Planted picture differences prove the counts |
| `scripts/checks/test_check_design.py` | Create | Planted paths and lines prove each lane and sentence |
| `app/native/sources/native-app/*-copy.swift` | Create | One copy file per page of the inventory, beside its page |
| `app/native/sources/native-app/common-copy.swift` | Create | Shared words that mean the same everywhere |
| Every page file of the inventory | Modify | Loose literals and copy enums read the copy constants |
| `app/native/tests/transcriber-tests/design-skill-router-tests.swift` | Create | The thirteen requests and the recipe files |
| `app/native/tests/transcriber-tests/page-copy-tests.swift` | Create | The inventory proof and the ellipsis rule |
| `scripts/gate-config.sh` | Modify | The two new suites in the gate list |
| `app/scripts/run_ci_test_shard.sh` | Modify | The two new suites in one shard |
| `app/assets/screenshots/screens/index.md` | Modify | Only by `look --keep` runs of this phase |
| `app/assets/screenshots/components/index.md` | Modify | Only by `look --keep` runs of this phase |
| `app/changelog/` | Modify | The pending entry |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
scripts/app.sh
sk-code--skilled-transcriber/ROUTER.md
sk-code--skilled-transcriber/SKILL.md
app/design-system/START.md
app/native/sources/native-app/dictionary-view.swift
app/native/tests/transcriber-tests/page-copy-tests.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | Step 0 stands: the inventory assigns every in-scope file to one page key, every copy enum to its target copy file and every loose static visible literal to its copy constant or to a listed exemption with its reason, and the shared words that mean the same everywhere are listed. The Find lists of the six recipes are re-measured on the build head. | The inventory stands in `implementation-summary.md` and `--filter DesignSkillRouter` plus `--filter PageCopy` print `issues 0` against it |
| REQ-002 | The start page stands at `app/design-system/START.md` one screen long with the table of the scope, and `sk-code--skilled-transcriber/SKILL.md`, `app/AGENTS.md` and `app/design-system/README.md` each link to it. Every link resolves to a real file. | `--filter DesignSkillRouter` prints `issues 0` and `python3 scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app` prints `violations=0` |
| REQ-003 | The six recipes stand in `sk-code--skilled-transcriber/recipes/` with the heads Find, Change, Look, Check and Hand over, the Find list of the scope for its kind, and the Hand over step that asks for a review on privacy, deleting, recording, cost or permission words. A designer's agent loads the skill, one recipe and one named page or table. | `--filter DesignSkillRouter` prints `issues 0` with each recipe file and head found |
| REQ-004 | The router gains `DESIGN_CHANGE` in plain words, checked before `IMPLEMENTATION`, with the `recipes` base routable through the guard. Each of the thirteen requests of the scope returns its recipe and no other intent wins over it. | `--filter DesignSkillRouter` prints `issues 0` and the router pseudocode run on the thirteen requests in the record returns the recipe of the table for each |
| REQ-005 | The six contradictions of Measured Behavior are resolved in their files: the corner radius sentence follows the checker, the components pointer routes to the recipe, the screenshots reference names the rebuild by look, the pull request template points at the code skill, the no-move rule states its comment-pass scope and the entry template describes the page beside the Swift file. | `grep -rn 'corner radii stay plain numbers' sk-code--skilled-transcriber/references/swiftui/design-system.md` and the five other old wordings print no match, and `--filter DesignSkillRouter` prints `issues 0` |
| REQ-006 | `app.sh look <page>` draws the pictures whose manifest names contain the key, with a synthetic home and a fresh cache root, compares each by pixel with the committed picture, writes the sheet with counts and changed names to the cache and prints the path. An unknown key is refused with the known keys. No repository file changes. | `bash scripts/app.sh look dictionary` on the clean tree prints 0 changed apart from the moving pictures named on the sheet, and `git status --porcelain` for `app/assets` is empty |
| REQ-007 | `app.sh look <page> --keep` files the drawn pictures at their committed paths and rebuilds the screenshot indexes and contact sheets that count them. A one-word copy change before the run gives one differing picture on the sheet. | The record quotes the sheet of the one-word change and `python3 -I scripts/checks/check_readme_images.py --root .` prints no violation after `--keep` |
| REQ-008 | `app.sh check-design` syncs the build copy, prints the tree and commit checked, runs the named suites and prints the lane of the change from the table of the scope before the results. A token value line is green only with a catalog range that holds the new value. | `bash scripts/app.sh check-design` on the clean tree prints the lane green with no changed paths and `issues 0` in each named suite |
| REQ-009 | Each suite finding becomes one plain sentence with file, line and remedy, an unknown finding prints its suite text, and the exit code is non-zero on a failure or a red lane. Five planted faults, one per lane kind of the scope, give five sentences in a throwaway copy. | The five planted runs stand quoted in `implementation-summary.md`, each naming its lane and remedy, and `python3 -I scripts/checks/test_check_design.py` prints `issues 0` |
| REQ-010 | One `<page>-copy.swift` stands per page of the inventory beside its page main view file, holding its visible static words under one `<Page>Copy` type. Every copy enum of the inventory stands in its copy file and in no other file in scope. | `--filter PageCopy` prints `issues 0` and `grep -rn 'enum [A-Za-z]*Copy' app/native/sources/native-app --include='*.swift'` prints only lines in `*-copy.swift` files |
| REQ-011 | No loose static visible literal stands in an in-scope file outside a copy file, apart from the exemptions of the inventory with their reasons. Shared words stand in `common-copy.swift` only where the inventory proves one meaning. A test that asserts visible words reads the constant. | `--filter PageCopy` prints `issues 0` and the suites of the touched pages print `issues 0` |
| REQ-012 | Every visible copy string uses `…` and no copy string holds three dots. The only differing pixels of the picture compare are the listed ellipsis sites, each with its before and after picture in the record. | `grep -rn '\.\.\.' app/native/sources/native-app/*-copy.swift app/native/sources/native-app/common-copy.swift` prints no match and the compare report lists the sites |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-013 | Pictures stay identical apart from the ellipsis sites of REQ-012, at 100 and 150 percent and with Increase Contrast, against the committed set of the build head. | `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` twice, start and after, and the compare in `implementation-summary.md` shows 0 differing pixels outside the listed sites |
| REQ-014 | The longest word of each touched page fits at 150 percent in the smallest window, and no control overlaps another from the move. | `--filter SizeLadderTests` and the width sweeps of the touched suites print `issues 0`, then the operator tries the longest words |
| REQ-015 | No search, scroll or resize step is slower than before this phase. | `swift test --package-path app/native --filter PerformanceBudgetTests` prints `issues 0`, with numbers before and after in the record |
| REQ-016 | Blocks the phase: this phase has no approved drawing of its own (`../mockups/drawings.json` carries an empty list with a reason, as phase 001). Each command and recipe is checked in the pages it names: the look sheets, the five planted faults and a fresh agent run of the change-words recipe judged by a reviewer who did not build them. | `python3 ../scripts/drawing-check.py check 034` prints `RESULT: PASSED` |
| REQ-017 | Blocks the phase: the design system and the code skill describe the app as built. The start page stands in `app/design-system/` with its index link, `sk-code--skilled-transcriber/` names the recipes, the look and check commands and the copy rule and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A designer opens the start page and reaches her token table, her copy file, her recipe or her component page in one click each.
- **SC-002**: One word change edits one copy file and one picture, seen with `app.sh look <page>` and no test name learned.
- **SC-003**: Phase 035 finds the words of every page in one file per page and the lane logic to build its panel on.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A loose literal is sample content, a log line or an identifier and moves by mistake | Medium | The inventory lists every exemption with its reason before a group starts, and the picture compare catches a visible move |
| Risk | Joining shared words joins two meanings of one word | Medium | Only inventory-proven same-meaning sites join `common-copy.swift`, each site listed |
| Risk | The ellipsis change moves pixels on many pages | Low | The sites are listed per group with before and after pictures, the only allowed difference |
| Risk | A test asserts the old words and goes red for the right reason | Medium | The test reads the constant, which proves the same words, and the change is listed per group |
| Risk | The recipes name files that phases 032 and 033 move | Medium | Step 0 re-measures the Find lists on the build head after both land |
| Dependency | Phase 033 build | High | The build starts only after its build item passes |
| Dependency | Phase 035 | Medium | It reads the copy files and the lane table of this phase |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: Look and check-design reuse the synced build copy and the suites the gate already runs. No command adds a second rule set or a second build.

### Security

- **NFR-S01**: Look sets a synthetic home and writes pictures to the cache. No meeting content stands in the start page, the recipes or the copy files beyond the words the app shows.

### Reliability

- **NFR-R01**: A look run that changes a repository file without `--keep` is a fault of the command and the run is discarded.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A page key that matches no manifest name is refused with the known keys, never drawn empty as a success.
- A moving picture that differs between two look runs on the clean tree is named on the sheet and never counted as a change of the user.
- A copy value with an interpolated name or count keeps the interpolation at its call site. The static fragments stand in the copy file only where the sentence is unchanged.
- A word used by a view, its hint and its action panel row stands once as a constant, so the three places cannot drift.
- A token value line whose range stands in the catalog of phase 032 is green only inside it. Without a range the lane is amber until phase 035 settles the widths.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | The words of every page, two commands, six recipes |
| Risk | 12/25 | A wrong join or a moved sample word, caught by pictures |
| Research | 10/20 | The designer plan measured the walks on an older head |
| **Total** | **42/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- Shall the feature catalog drop its 1,280 line numbers and anchor by file and symbol? The designer plan advises yes (its step 4), because a line added above a type breaks unrelated pages. The operator has not been asked yet (designer decisions, 26 December 2026, recount confirmed the count). No task of this phase builds it. Advice: yes, after the joins, in its own small step.
<!-- /ANCHOR:questions -->

---
