---
title: "Implementation Plan: A page beside every component"
description: "Move the 113 pages beside the Swift code with their history, compare both texts, generate the checkable blocks and repoint every reader."
trigger_phrases:
  - "component pages plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: A page beside every component

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Markdown beside Swift in `app/native/sources/native-app/design-system/`; one Python generator in `app/design-system/scripts/` |
| **Framework** | The design-system catalog contract (`components.json`, the catalog and manifest suites) |
| **Storage** | No data change. Documents move; gallery pictures stay in `app/assets/screenshots/components/dark/` |
| **Testing** | Swift Testing suites (`ComponentPagesTests` new, catalog and manifest updated) and the three checkers of `scripts/checks/` |

### Overview
The pages move first with `git mv`, so the history follows. Each pair of old texts is compared and its README-only facts move into the page. The generator then writes the blocks only code can state (properties, tokens, where used, lists) into every page and folder README, and its check mode guards them. Every reader repoints, the old folders go last, and the package exclude learns the md files.

### Sizes from the drawing

There is no drawing of this phase; no size is taken from one. The counts are the manifest's own: 113 components in 96 Swift files on `1cdc578bc`, re-read from `components.json` at the build head.

### Reused parts

- The 113 existing pages as the hand-written prose, moved not rewritten
- `component-entry-template.md` as the shape of a page, updated to the new sections
- The gallery pictures and their `gallery` names in `components.json`
- `tokens.json`, the export of the catalog of phase 032, as the value source for the token lists
- The three checkers of `scripts/checks/` as the reader guard
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phase `032-token-system` has a passing `build` item in `../loop.md`
- [ ] The bound readers of `spec.md` Measured Behavior are listed for the repointing

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `swift test --package-path app/native --filter ComponentPages` prints `issues 0`
- [ ] All checkers print `violations=0` and the build log holds no unhandled-file warning
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Move, compare, generate, repoint, remove

### Key Components
- **Script**: `component-pages.py` reads the manifest, the Swift initialisers, the token roles per file, `tokens.json` and the uses per type; writes the marked blocks and lists; `--check` only reports
- **Pages**: slug md beside each Swift file, hand prose around marked blocks, picture link by the `gallery` field
- **Folder READMEs**: what belongs, the generated list, the helpers without a page with their reason
- **Catalog contract**: the updated catalog and manifest suites read the new place and fail on a stale block, a dangling link or a missing page

### Data Flow
Manifest and Swift give the script its facts. The script writes the blocks. The suites run the script's check and the link checks. The readers (HTML, catalog docs, feature catalog, code skill) resolve the same paths.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| `app/design-system/components/<slug>/` | The one page per component, with symlinks | Moved beside the Swift file, then deleted | `git log --follow`, catalog suite |
| `app/design-system/README.md` entries | The second text per component | Compared pair by pair, then replaced by the generated list | The 113-row table |
| `components.json` | `page` and `readme` into the old folders | Point at the md beside the Swift file | Manifest suite |
| `design-system.html`, template, `DESIGN.md`, `ARCHITECTURE.md`, screenshot index, feature catalog, native-app README | Describe and link the old place | Repointed and reworded | Catalog anchors checker |
| `Package.swift` | Excludes `README.md` only | Covers the new md files | Build log without the warning |
| The component suites | Assert folders, symlinks, five headings | Assert pages beside Swift, blocks current, picture resolves | Their own runs |
| Phase 032 catalog | Settled token names and values | Read through `tokens.json`; no token changes here | `verify.sh 032 build` stood before this phase started |

Required inventories:
- Every reader of `app/design-system/components/` and of the two manifest fields (Measured Behavior).
- The 28 Swift files without a manifest component, each with its page-or-helper decision.
- The components whose where-used list is empty outside their own file.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

1. Move the 113 pages beside their Swift files with `git mv`, slug-named; write the folder READMEs with their generated lists and helper lines, every one of the 28 files decided by the rule of `spec.md`.
2. Compare each pair of texts, move the README-only facts into the pages, and write the 113-row table; only then remove the entries from `app/design-system/README.md` and stand the generated manifest list there.
3. Write the generator and the marked blocks in every page (properties from the initialisers, tokens through the catalog of phase 032, where used from the type search), and `ComponentPagesTests` with its planted drifts.
4. Repoint every reader, teach the catalog and manifest suites the new contract, extend the package exclude, and prove the build log clean.
5. Delete `app/design-system/components/` with its symlinks, run all suites and checkers, and update the documents, the code skill and the changelog.

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Generator check, planted drift per block kind, folder lists complete | `component-pages-tests.swift`, `component-pages.py --check` |
| Unit | Catalog contract at the new place, manifest fields | `design-system-catalog-tests.swift`, `design-system-manifest-tests.swift` |
| Regression | Atom, molecule, organism and component suites; performance | Their suites, `performance-budget-tests.swift` |
| Visual | Gallery pictures unchanged, components screen | Reference render, components part, byte compare |
| Manual | Three pages found from a folder README without Swift first | The operator |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `032-token-system` | Internal | Planned | Token lists would quote unsettled names; the phase waits for its build item |
| Packet `144-resizable-panels` | Internal | Planned | None |

### Order against the other phases

After 032, before the one full test and before the two designer phases, which read these pages.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a fact is lost in the move, a reader dangles, or the generator writes a wrong block.
- **Procedure**: revert the step's commits. The move is `git mv`, so a revert puts every page back with its history; the old folders are deleted only in the last step, after the readers stand repointed and checked.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `032-token-system` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close (then the full test, then the designer phases) |
<!-- /ANCHOR:phase-deps -->

---
