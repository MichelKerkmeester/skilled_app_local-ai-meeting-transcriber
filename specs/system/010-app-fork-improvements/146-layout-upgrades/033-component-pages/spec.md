---
title: "Feature Specification: A page beside every component"
description: "Every design-system component gets one md beside its Swift file, with its properties, tokens and where it is used; the folder READMEs list them and the old pages move with their history."
trigger_phrases:
  - "component pages"
  - "phase 33 component pages"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: A page beside every component

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, after 032 and before the full test and the designer phases |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 33 of 33 |
| **Predecessor** | 032-token-system |
| **Successor** | None |
| **Handoff Criteria** | One page per component beside its Swift file, no fact of the two old texts lost, and no reader pointing at the old place |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 33** of the Build the approved page layouts specification.

**Scope Boundary**: The documentation of the design system: one md per component beside its Swift file, one README per Swift folder, the manifest and every reader of the old component pages. No Swift component changes its drawing, its API or its behaviour, and no token changes: the names in the pages are the settled names of phase 032.

**Dependencies**:
- Phase `032-token-system`: its `build` item in `../loop.md` must pass, so the token names and values the pages quote stand settled and the catalog exists to read them from

**Deliverables**:
- One md per component in `components.json`, named by its slug beside its Swift file: what it is, properties, variants and states, tokens, keyboard and accessibility, when to use and when not, where it is used, its picture
- A README in `atoms`, `molecules`, `organisms`, `tokens` and the design-system root, listing its parts and its helpers without a page
- The 113 old pages moved with their history, both texts compared per component, the README copy then gone
- The generated blocks (properties, tokens, where used, folder lists, the manifest list) written by one script from the code, with a test that fails when a page is behind the code
- Every reader repointed: manifest, HTML, template, `DESIGN.md`, `ARCHITECTURE.md`, the screenshot index, the feature catalog, the native-app README and the code skill
- The components without a caller named to the operator, nothing deleted
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on 2026-12-26: "Add phase where we add md files to all design system subfolders and add a md per component descriving the component its properties, tokens / variables and its uses and where its used". Asked where the one text lives, the operator chose "Next to the Swift code (Recommended)", with each Swift folder getting a README and each component an md beside its Swift file, such as `page-bar.md` beside `page-bar.swift`.

### Problem Statement
Each component is described twice today, in a folder under `app/design-system/components/<slug>/` and again as an entry in `app/design-system/README.md`, and neither text carries a properties table, a token list or where the component is used. A designer who opens the Swift file finds no page beside it, and a builder who changes a property has no check that the page follows.

### Purpose
A designer opens the folder of the part she wants, finds its one page beside the code, and reads what it is, its properties, its tokens and where it is used in plain words first. A change to a part that does not change its page in the same commit fails the tests.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root at `1cdc578bc` (branch `layout-032`), the commit the draft of this phase was measured on and still the head here.

```text
$ ls app/native/sources/native-app/design-system/atoms/*.swift | wc -l   (molecules, organisms, tokens likewise)
atoms 21, molecules 49, organisms 39, tokens 14, design-system root 1 (components-screen.swift); md files under design-system/: 0

$ python3 -c "import json; d=json.load(open('app/design-system/components.json')); print(len(d['components']))"
113 components in 96 Swift files; by folder atoms 18, molecules 49, organisms 46
11 files hold more than one component: form-parts.swift (5), item-context-menu.swift (4), achievement-card.swift (3),
icon.swift, key-cap.swift, list-row.swift, search-bar.swift, icon-button.swift (2 each),
meetings-folder-browser.swift, person-card.swift, date-field.swift (2 each)

$ ls app/design-system/components/*/README.md | wc -l; find app/design-system/components -type l | wc -l
113 pages, 226 symlinks (the Swift file and the picture beside each README)
The pages hold purpose, anatomy, variants, states, keyboard, usage, gallery and source; no properties table, token list or where-used

$ wc -w app/design-system/README.md
65489 words in 4056 lines; the second text of each component stands there as an entry.
That no pair of the two texts is equal is the draft's finding, not confirmed here: the move compares each pair.

$ grep -n 'exclude' app/native/Package.swift | sed -n '3p'
93: exclude: ["README.md"] on the TranscriberApp target (path sources/native-app), so new md files beside the Swift code need the exclude rule extended or the build warns about unhandled files
```

28 Swift files hold no manifest component and get a decision each (a page of their own, or a helper line in the folder README with the reason): the 14 token files (`chat-theme`, `control-size`, `elevation`, `fluid`, `focus-modality`, `forced-state`, `meeting-page-metrics`, `motion`, `notes-editor-metrics`, `page-grid`, `palette`, `size-ladder`, `status-tone`, `theme`), `components-screen.swift`, and `skeleton-row`, `browser-metrics`, `starting-bar`, `selectable-card`, `avatar-stack-reading`, `progress-bar`, `spinner`, `trigger-chrome`, `phosphor-icon-image`, `drag-hand-cursor`, `focus-ring`, `screen-control-styles`, `markdown-block`. The rule of `spec.md`: a file gets its own page when a public type in it is used outside its file as a part; the token files are covered by the tokens README and the catalog of phase 032 instead of a page each.

12 components have no mention of their Swift type outside their own file on this head, by a search on the type name over `app/native/sources/native-app`: Floating glass button (`TranscriberFloatingGlassButtonStyle`), Toolbar tabs (`TranscriberToolbarTabs`), Pull-down button (`TranscriberMenuButton`), Editable table (`TranscriberEditableTable`), Text area (`TranscriberTextAreaChrome`), Icon button (`TranscriberIconButtonStyle`), Icon label (`TranscriberIconLabelStyle`), Menu label (`TranscriberMenuLabel`), Setup steps (`TranscriberSetupSteps`), Achievement badge (`AchievementBadge`), Activity row (`TranscriberActivityRow`), Message (`TranscriberMessage`). Some are reached through a sibling or a modifier only, so their pages say which; they are reported, not deleted, because a lost function needs a yes.

Bound to the present place: `design-system-catalog-tests` (a folder with exactly a README, a Swift link and a picture link), `design-system-manifest-tests` (the `readme` and `page` fields and their anchors), the molecule, organism, atom, components and convention suites, `scripts/checks/exclusions.txt` and `test_convention_check.py`, `components.json` (the `readme` and `page` fields), `design-system.html`, `component-entry-template.md`, `DESIGN.md`, `ARCHITECTURE.md`, `assets/screenshots/components/index.md`, the two feature catalog pages `app-shell/theme.md` and `app-shell/sidebar-overlay.md`, `native-app/README.md` and `sk-code--skilled-transcriber/references/swiftui/components.md`.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A README in `atoms`, `molecules`, `organisms`, `tokens` and the design-system root: what belongs in the folder, its parts with one line and a link each, and the helpers without a page with the reason
- One md per component beside its Swift file, named by its slug (from the `page` field of `components.json`, so `button.md` for the Button beside `button-style.swift`): what it is, its properties, variants and states, its tokens, keyboard and accessibility, when to use and when not, where it is used, and its picture
- The properties, tokens and where-used blocks, the folder lists and the design-system README list, written from the code by one script between markers; a test fails when a page is behind the code
- The 113 pages moved with their history (`git mv`); both texts compared per component and a fact that only the README copy held moved into the page before the copy goes; the 113-row comparison table in the phase record
- `app/design-system/components/` gone after every reader points to the new place; `app/design-system/README.md` keeps a list written from the manifest
- The tokens README explains the tiers and links the catalog of phase 032; it lists no value by hand a second time
- Every component without a caller named in the record; nothing deleted
- The build without a new warning, and the code skill naming the new place and the rule: a changed part changes its page in the same commit, with a changelog entry

### Out of Scope
- Changing any component's drawing, API, behaviour or picture; the gallery pictures stay where they stand and the pages link to them
- Deleting a component without a caller: a lost function needs the operator's yes, which this phase does not ask for
- Token names or values: phase 032 settles them, and a page that disagrees with the catalog is fixed here, not there
- A page for each token file: the tokens README and the catalog cover them
- Moving Swift code, renaming components, or a light appearance
- The designer phases after this one (a design panel, a code-skill start page), which read these pages but are not built here

### What changes for the person
- No app change: no window, picture or control differs. The components screen draws the same parts
- A designer finds the page beside the Swift file she opened, and the folder README of the tier she is in
- A builder who changes a property, a token or a use of a part without its page fails the component pages test in the same run

### The page of a component

One md per component, hand-written prose around generated blocks, plain words for a designer first and Swift last (the rule the template already states). In this order:

1. Title and one sentence: what it is for, its tier, and the reference it follows where it has one (from the old page, kept)
2. **Properties.** A generated table: name, type, default, meaning, read from the Swift initialiser of the component. A property that is not in an initialiser (a style, a modifier) is named with the way it is set
3. **Variants and sizes.** Hand-written from the old page, in token roles, never raw numbers alone
4. **States.** Hand-written: each state it draws, and the states it never takes
5. **Tokens.** A generated list: each role the component draws with (its file and its `Metrics` read against the catalog of phase 032), with the value the catalog gives. No value is written by hand a second time
6. **Keyboard and accessibility.** Hand-written from the old page
7. **Usage.** When to use it and when not, one rule per line, from the old page and the README copy compared
8. **Where it is used.** A generated list: the pages and parts that use it, with the file each stands in, from a search on the Swift type over the app sources; a use through a sibling or a modifier says which, and an empty list says "no caller outside its own file" in words
9. **Picture.** A link to its gallery picture in `app/assets/screenshots/components/dark/` (the `gallery` field of the manifest)
10. The Swift line last: type and arguments in its file, as the template closes today

### The generated blocks and the script

One script, `app/design-system/scripts/component-pages.py`, writes between markers: the properties table, the token list, the where-used list, every folder README list and the manifest list in `app/design-system/README.md`. It reads `components.json`, the Swift initialisers and the token roles each component file draws with, the token values and meanings from `tokens.json` (the export of the catalog of phase 032), and the uses from a search on each Swift type. Its check mode writes nothing and exits non-zero, naming each page that is behind the code. `ComponentPagesTests` runs the check, so a changed part without its page fails the suite the gate already runs. People write only the prose around the blocks.

### The move, pair by pair

The 113 pages move with `git mv` from `app/design-system/components/<slug>/README.md` to the tier folder of their Swift file as `<slug>.md`, so the history follows. For each component the builder compares the page with its entry in `app/design-system/README.md` and writes one row of the comparison table in `implementation-summary.md`: the slug, the facts only the README copy held (or "none"), where each fact went into the page, and the verdict. Only when a pair is compared does its README copy go. The README keeps its introduction and gains the generated manifest list in place of the entries.

### Decisions of the planner

- The md takes the component's slug, not the file's name. Reason: eleven files hold more than one component (five in `form-parts.swift` alone), and one text stands per component.
- A file without a manifest component gets a page only when a public type in it is used outside its file as a part; otherwise it is a helper line in the folder README with the reason. Reason: pages exist for parts a designer picks; helpers are named where they belong.
- The token files get no page each. Reason: the tokens README explains the tiers and links the catalog of phase 032, which is the one list of values; a second hand list would drift.
- Properties, tokens and where used are generated, the rest is hand-written. Reason: the three facts change with the code and must be checkable; the judgement prose does not.
- Nothing without a caller is deleted. Reason: losing a function needs the operator's yes, and this phase was not given it.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/design-system/atoms/*.md` | Create (by move) | 18 component pages beside their Swift files, moved from `app/design-system/components/<slug>/README.md` |
| `app/native/sources/native-app/design-system/molecules/*.md` | Create (by move) | 49 component pages beside their Swift files |
| `app/native/sources/native-app/design-system/organisms/*.md` | Create (by move) | 46 component pages beside their Swift files |
| `app/native/sources/native-app/design-system/atoms/README.md` | Create | Folder list (generated), helpers without a page |
| `app/native/sources/native-app/design-system/molecules/README.md` | Create | Folder list (generated), helpers without a page |
| `app/native/sources/native-app/design-system/organisms/README.md` | Create | Folder list (generated), helpers without a page |
| `app/native/sources/native-app/design-system/tokens/README.md` | Create | The tiers and the catalog of phase 032, no hand values |
| `app/native/sources/native-app/design-system/README.md` | Create | What belongs in the root, `components-screen` and its page or helper line |
| `app/design-system/components/` | Delete | 113 folders with their symlinks, after every reader points to the new place |
| `app/design-system/README.md` | Modify | The 113 entries go after the comparison; the generated manifest list stands in their place |
| `app/design-system/components.json` | Modify | `page` and `readme` fields point at the md beside the Swift file |
| `app/design-system/design-system.html` | Modify | Component links point at the new pages |
| `app/design-system/component-entry-template.md` | Modify | The template of the new page |
| `app/design-system/DESIGN.md` | Modify | Its pointers to the component pages |
| `app/ARCHITECTURE.md` | Modify | Its design-system contract paragraph |
| `app/assets/screenshots/components/index.md` | Modify | Its page column points at the new md files |
| `app/feature-catalog/app-shell/theme.md` | Modify | Its contract paragraph |
| `app/feature-catalog/app-shell/sidebar-overlay.md` | Modify | Its pointer to the pages |
| `app/native/sources/native-app/README.md` | Modify | Its design-system paragraph |
| `app/native/Package.swift` | Modify | The exclude rule of the `TranscriberApp` target covers the new md files |
| `app/design-system/scripts/component-pages.py` | Create | The generator and its check mode |
| `app/native/tests/transcriber-tests/design-system-catalog-tests.swift` | Modify | The new catalog contract: md beside Swift, resolving picture, generated blocks current |
| `app/native/tests/transcriber-tests/design-system-manifest-tests.swift` | Modify | The `page` and `readme` fields against the new place |
| `app/native/tests/transcriber-tests/design-system-molecule-tests.swift` | Modify | Page expectations of the new place |
| `app/native/tests/transcriber-tests/design-system-organism-tests.swift` | Modify | Page expectations of the new place |
| `app/native/tests/transcriber-tests/design-system-atom-tests.swift` | Modify | Page expectations of the new place |
| `app/native/tests/transcriber-tests/design-system-components-tests.swift` | Modify | Page expectations of the new place |
| `app/native/tests/transcriber-tests/design-system-convention-tests.swift` | Modify | No rule counts a documentation page as a drawing file |
| `app/native/tests/transcriber-tests/component-pages-tests.swift` | Create | The generator check: a page behind the code fails, naming the page |
| `scripts/checks/exclusions.txt` | Modify | The exclusion stands for the new place as it did for the old |
| `scripts/checks/test_convention_check.py` | Modify | The fixtures of the new place |
| `app/changelog/` | Modify | The pending entry |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/design-system/components.json
app/design-system/scripts/component-pages.py
app/native/Package.swift
app/native/tests/transcriber-tests/design-system-catalog-tests.swift
app/native/tests/transcriber-tests/component-pages-tests.swift
app/design-system/component-entry-template.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | Each of the five folders (`atoms`, `molecules`, `organisms`, `tokens`, the design-system root beside the Swift code) holds a README that says what belongs there, lists its parts with one line and a link each, and names its helpers without a page with the reason. No part of the manifest is missing from its folder list. | `--filter ComponentPages` reads every folder README against `components.json` and prints `issues 0` |
| REQ-002 | Every component of `components.json` has one md beside its Swift file, named by its slug, with the sections of the scope in order: what it is, the generated properties table from the Swift initialiser, variants and sizes, states, the generated token list through the catalog of phase 032, keyboard and accessibility, when to use and when not, the generated where-used list with its files, its picture, and the Swift line last. Plain words stand before Swift on every page. | `--filter ComponentPages` and `--filter DesignSystemCatalogTests` print `issues 0` |
| REQ-003 | The generated blocks are current or the test fails naming the page: `component-pages.py` writes the properties, tokens and where-used blocks, the folder lists and the README manifest list from `components.json`, the Swift sources and `tokens.json`; its check mode runs in `ComponentPagesTests`, and a planted drift (a changed default, a new use, a new token) is caught by name. | `python3 app/design-system/scripts/component-pages.py --check` prints no stale page, and `--filter ComponentPages` prints `issues 0` |
| REQ-004 | The 113 pages move with their history and no fact is lost: each old page is `git mv`ed to its slug md, each pair is compared before its README copy goes, and the comparison table holds one row per component with the facts only the README copy held and where each went, or "none". | `git log --follow` of three moved pages shows the old path, and the table in `implementation-summary.md` holds as many rows as `components.json` holds components |
| REQ-005 | The old place is gone only after its readers moved: `app/design-system/components/` no longer stands, no link in the tree resolves into it, and every symlink of the old folders is gone with it. | `grep -rn 'design-system/components/' app/design-system app/ARCHITECTURE.md app/native/sources/native-app/README.md app/assets/screenshots/components/index.md app/feature-catalog` prints no match in a live path, and `--filter DesignSystemCatalogTests` prints `issues 0` |
| REQ-006 | Every reader points at the new place and resolves: `components.json` (`page`, `readme`), `design-system.html`, `component-entry-template.md`, `DESIGN.md`, `ARCHITECTURE.md`, `assets/screenshots/components/index.md`, `app-shell/theme.md`, `app-shell/sidebar-overlay.md`, `native-app/README.md` and `sk-code--skilled-transcriber/references/swiftui/components.md`. | `python3 scripts/checks/check_catalog_anchors.py --catalog app/feature-catalog --root app` prints `violations=0` and `--filter DesignSystemManifestTests` prints `issues 0` |
| REQ-007 | The tokens README explains the three tiers and links the catalog and the `DESIGN.md` token tables of phase 032, and lists no token value by hand: no hex value and no value table stands in it. | `grep -nE '#[0-9A-Fa-f]{6}' app/native/sources/native-app/design-system/tokens/README.md` prints no match, and `--filter ComponentPages` prints `issues 0` |
| REQ-008 | The components without a caller are named and kept: the generated where-used list is empty outside its own file for exactly the components the record names (12 on `1cdc578bc`, re-counted at the build head), each page says when it is reached through a sibling or a modifier, and no component file is deleted. | The named list in `implementation-summary.md` equals the empty-where-used list of `component-pages.py --check`, and `git log` of the phase shows no deleted Swift component file |
| REQ-009 | The build knows the pages are not sources: the `TranscriberApp` target exclude in `app/native/Package.swift` covers the new md files, and a build log holds no unhandled-file warning for them. No app picture changes: the component pictures of the reference run are byte-equal with the start set. | `swift build --package-path app/native` prints no unhandled-file warning, and the components part of `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` compares byte-equal |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-010 | The components screen and the galleries still show every part: each page's picture link resolves to a real gallery PNG decoded by the catalog test, and the screen suites pass as before. | `--filter DesignSystemComponentsTests` and `--filter DesignSystemMoleculeTests` print `issues 0` |
| REQ-011 | No study or scroll is slower than before this phase, since no code of a part changes; only the package exclude and the tests change beside the documents. | `swift test --package-path app/native --filter PerformanceBudgetTests` prints `issues 0`, with numbers before and after in the record |
| REQ-012 | A designer finds her way without Swift: from a folder README she opens three parts of her choice and finds, on each page and before any Swift, what the part is, its properties in a table, its tokens and where it is used. | The operator tries three pages from the folder lists, then the answer is quoted in `implementation-summary.md` |
| REQ-013 | Documents and the changelog say what was built and nothing more: the template, `DESIGN.md`, `ARCHITECTURE.md`, the feature catalog, the playbook references and `app/changelog/`. | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and the changelog shape check passes |
| REQ-014 | Blocks the phase: this phase has no approved drawing of its own (`../mockups/drawings.json` carries an empty list with a reason, as phase 001). Each component is checked in the picture run that draws it: its gallery picture stands unchanged (REQ-009) and a reviewer who did not build the phase judges every criterion of this phase in the code and the pages. | `python3 ../scripts/drawing-check.py check 033` prints `RESULT: PASSED` |
| REQ-015 | Blocks the phase: the design system and the code skill describe the app as built. The pages stand in the design system with entry, page, picture and index; `sk-code--skilled-transcriber/` names the new place, the rule that a changed part changes its page in the same commit and its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A designer opens any folder of the design system, finds the page of every part beside its Swift file, and reads its properties, tokens and uses without opening a second place.
- **SC-002**: A changed property, token or use fails `ComponentPagesTests` until its page changes in the same commit.
- **SC-003**: No fact of the 113 old pages or their 113 README copies is lost in the move, and no reader points at the old folders.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A fact that stands only in a README copy is deleted with the copy | High | The pair comparison comes first, one row per component, and the copy goes only after its row is written |
| Risk | The generator cannot read an initialiser or a use and writes a wrong block | Medium | The check mode, the planted drift cases and the reviewer judging criteria in the code; a block the script cannot read is named in the record, not guessed |
| Risk | A reader of the old place is missed and dangles | Medium | The bound list of Measured Behavior is worked through reader by reader; the catalog anchors checker stands guard |
| Risk | The SwiftPM exclude for md files does not cover a subfolder and the build warns | Low | REQ-009 proves the build log itself, not the spelling of the rule |
| Risk | Token names move again after 032 and the pages quote old ones | Low | 033 waits for `verify.sh 032 build`; the token lists read `tokens.json`, which 032 writes |
| Dependency | Phase 032 | High | Build starts only after its build item passes |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The generator runs in the test suite only; the app gains no work from its pages.

### Security

- **NFR-S01**: The pages describe types, tokens and file paths only; no meeting content stands in them.

### Reliability

- **NFR-R01**: A page behind the code fails the suite by name, so the drift is found in the run that caused it, not by a reader months later.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A Swift file with five components gets five slug pages beside it, and its folder list names all five.
- A component used only through a sibling type or a modifier: its where-used list says which, in words, instead of claiming no caller.
- A property set by a style or modifier rather than an initialiser: the table names the way it is set.
- A component whose gallery picture has another name than its slug (the manifest `gallery` field): the picture link follows the field, not the slug.
- The components screen itself: it is no manifest component, so it gets its page or its helper line by the rule of the scope, decided in the record.
- A name in backticks in a page that is code but no token: the pages are not the `DESIGN.md` prose check of phase 032, and the generator's token list reads the catalog only.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 18/25 | 113 pages moved and compared, one script, twelve readers |
| Risk | 12/25 | A lost fact or a dangling reader, no app change |
| Research | 8/20 | The draft measured the tree at this head |
| **Total** | **38/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The operator chose the place ("Next to the Swift code (Recommended)") and the content on 2026-12-26; the per-file page-or-helper decisions follow the rule of the scope and stand in the record.
<!-- /ANCHOR:questions -->

---
