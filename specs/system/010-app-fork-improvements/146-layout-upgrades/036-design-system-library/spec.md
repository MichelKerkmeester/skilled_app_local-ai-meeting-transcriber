---
title: "Feature Specification: A browsable design system with scannable READMEs"
description: "One folder per part, token file and app page with README, code and picture together through relative links, and every README short enough to scan by one template of the code skill."
trigger_phrases:
  - "design system library"
  - "phase 36 design system library"
importance_tier: "normal"
contextType: "implementation"
_memory:
  continuity:
    packet_pointer: "system/010-app-fork-improvements/146-layout-upgrades/036-design-system-library"
    last_updated_at: "2026-12-27T06:20:00Z"
    last_updated_by: "main-session"
    recent_action: "Specified the phase and built its foundation"
    next_safe_action: "Start the eleven writing lanes"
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
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: A browsable design system with scannable READMEs

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, before the one full test |
| **Status** | In Progress |
| **Created** | 2026-12-27 |
| **Branch** | `join-1225` |
| **Parent Spec** | ../spec.md |
| **Phase** | 36 of 36 |
| **Predecessor** | 035-design-panel |
| **Successor** | None |
| **Handoff Criteria** | Every part, token file and app page opens as one folder with README, code and picture, and the shape check finds no fault |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 36** of the Build the approved page layouts specification.

**Scope Boundary**: The documents of the design system, the scripts and tests that keep them, and the template in the code skill. The app does not change.

**Dependencies**:
- Phase `033-component-pages`: its 120 pages beside the Swift files are the text this phase rewrites. Its REQ-005 removed the browsable folder, and this phase brings the folder back as links by the word of the operator

**Deliverables**:
- `app/design-system/components/` with atoms, molecules, organisms and tokens
- `app/design-system/pages/` with 19 app pages
- `app/design-system/guides/` and a short front page
- One README template in the code skill, and a check that finds a page nobody can scan
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

On 2026-12-27 the operator wrote:

- "We moved out the components folder in design system in root folder i actually dont want that and want all atoms, molecules, tokens, components etc with screenshot , of code and readme per subfolder in root readme symlinked relatively like before"
- "That way there is an easy way to check all without literally mocing source files"
- "Also pages subfolder inside design system root folder with screenshots, readme, code symlink etc"
- "So that root readme can have more md's in its subfolders that source in app doesnt have"
- "Also the readme's should be better written, create and markdown template in our sk code, for components, atom, molecule descriptions and write it more like sk create changelog's asset or reference template. Currently its a shit ton of text and long paragraphs but it should be better structured in sections, subsections, shorter paragraphs, bulleted lists, etc to make more easily scannable and readable"
- "When specced / plannen run the phase implementation with deepseek 1214 flash 'high'"
- Later that morning: "Btw a lot of screenshots etc are broken when viewing from github remote in design systems folder in app root. Maybe we should have original screenshots live there and not be symlinked from sources." and "Maybe only code should be symlinked to app/design system. And the readme's screenshots etc get symlinked from app/ design system to related source locations"

### Problem Statement

The pages of the parts stand between Swift files, so nobody can look through the design system by eye. App pages, token files and helpers have no README. The texts that stand are walls of text: paragraphs of several hundred words that start with a bold label. The front README mixes system rules with the rules of single pages in 1,600 lines.

### Purpose
A designer opens one folder, sees the README, the picture and the code of a part or a page together, and finds one fact in a few seconds.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Measured from the repository root on `6301e3b53` with the foundation scripts of this phase, before any page was rewritten.

```text
$ python3 app/design-system/scripts/check-readme-shape.py | tail -1
documents 125 with faults 125 issues 2842
$ wc -w app/native/sources/native-app/design-system/*/*.md | tail -1
131907 total
$ wc -w app/native/sources/native-app/design-system/organisms/action-bar.md
4309 app/native/sources/native-app/design-system/organisms/action-bar.md
$ ls app/native/sources/native-app/design-system/tokens/*.swift | wc -l
17
$ python3 app/design-system/scripts/component-links.py
links 412 issues 0
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- The two link folders, `pages.json` and `component-links.py` with its tests
- The README template, `check-readme-shape.py` with its tests, and the Badge page as model
- The rewrite of every part page and layer README
- READMEs for 17 token files and the helpers without a page, with token pictures where a value can be seen
- 19 app page folders and seven guides, with a short front README
- The generated blocks: callers in groups, long tables folded
- The suites that ask for the new sections, the code skill and the changelogs

### Out of Scope
- Moving, splitting or renaming a Swift source
- `DESIGN.md`, `START.md` beyond its links, `styles/` and `tokens/tokens.json`
- A change of any part, page or word of the app
- New pictures of app pages: the picture run after the joins replaces them, and the links follow

### Folder layout

```text
app/design-system/
  README.md                       short front page
  components/<layer>/README.md    the layer README, linked from beside the code
  components/<layer>/<part>/      README.md and <picture>.png as real files, <code>.swift as a link
  components/tokens/<file>/       README.md and picture as real files, code as a link
  pages/pages.json                the files of each page as patterns
  pages/<page>/README.md          a document of its own, with more documents beside it
  pages/<page>/code/              links
  pages/<page>/screenshots/       real files, linked from the picture library
  guides/<topic>.md               rules for the whole system
```

A real Markdown file may stand anywhere in these folders. The scripts never change or remove it. Any other real file is named as a fault.

### The app pages

| Folder | Holds | Takes from the old README |
|---|---|---|
| `meetings` | Meetings: Desk, Cards, Timeline and Today | Folder browser |
| `meeting` | One meeting: notes, transcript, player, tasks | Meeting people |
| `calendar` | Calendar: day, week and month | Nothing |
| `people` | People: table, panel, person details | Nothing |
| `folders` | Folders | Nothing |
| `dictionary` | Dictionary: words and review | Nothing |
| `templates` | Templates editor and manager | Nothing |
| `dictations` | Dictations and failed dictations | Nothing |
| `insights` | Insights, ranking and the share card | What insights means by a session |
| `chat` | Chat page, chat window, chat beside a meeting, skills | Described lists and the skills menu, Persistent chat composer, Chat panel and chat window, Chat page, Chat beside a meeting, Quill conversation answers, Chat meeting context |
| `search` | Search panel and results | Global search and Search availability |
| `terminal` | Terminal | Nothing |
| `models` | Models and compare | Nothing |
| `settings` | Settings: every section | Settings and copy, Settings page and section navigation, Progressive settings detail, Audio clean up dialog and removed audio line, Timeline privacy mode |
| `shortcuts` | Shortcuts | Nothing |
| `about` | About | About privacy control |
| `onboarding` | First start, permissions and the tour | Permission recovery, What is new tour, New-feature discovery badges |
| `recording` | Floating recorder, notch, live transcript | Recording interactions, Stop and discard and the destructive group, Computer-use expanded notch, Limited Liquid Glass prototype |
| `sidebar` | Main window and sidebar | Sidebar density, Responsive sidebar, Reorderable sidebar |

### The guides

| File | Takes from the old README |
|---|---|
| `visual-language.md` | Style reference, Current visual language, Color roles |
| `tokens.md` | Token tiers |
| `sizes-and-zoom.md` | Zoom and rem tokens, The length rule, Size ladder, Fluid page lengths |
| `icons.md` | Icons, Iconography and indicator audit |
| `controls.md` | Control feedback, Menus, Editable tables, Guided forms, Pickers steps and side panels |
| `brand.md` | Brand and identity, Official brand assets |
| `constraints.md` | Source of truth, Current constraints, Timeline presentation |

### Decisions of the planner

- The four layers stand under `components/`, since that is the folder the operator missed.
- The README and the picture of a part stand in its folder as real files. The page beside the Swift file and the picture library link to them, so each stands once.
- A token file has no page beside its code, so its README stands only in the folder.
- GitHub shows no picture that is reached through a link: 144 pictures and 238 links of these READMEs did not open there. So the operator turned the direction round on 2026-12-27, and only code is a link here. It replaces the answer "README as real file (Recommended)" of the same morning, where a script wrote a copy.
- A README names the real file in each link and picture. The check fails when one leads through a link.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/design-system/components/` | Create | Links and token READMEs |
| `app/design-system/pages/` | Create | 19 page folders |
| `app/design-system/guides/` | Create | Seven guides |
| `app/design-system/README.md` | Modify | Short front page |
| `app/design-system/component-entry-template.md` | Delete | The code skill template replaces it |
| `app/design-system/scripts/` | Modify | Links, shape check, generated blocks and tests |
| `app/native/sources/native-app/design-system/` | Modify | Only the `.md` files |
| `app/native/tests/transcriber-tests/component-pages-tests.swift` | Modify | Runs both checks |
| `app/native/tests/transcriber-tests/design-system-catalog-tests.swift` | Modify | The new sections |
| `sk-code--skilled-transcriber/` | Modify | Template, reference, recipe and changelog |
| `scripts/checks/convention_check.py` | Modify | A link is not read a second time |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/design-system/scripts/component-links.py
app/design-system/scripts/check-readme-shape.py
app/design-system/scripts/component-pages.py
sk-code--skilled-transcriber/assets/templates/design-system-readme-template.md
app/native/tests/transcriber-tests/component-pages-tests.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | `app/design-system/components/` holds `atoms/`, `molecules/`, `organisms/` and `tokens/` with one folder per part, token file and helper. Each folder shows its README, its Swift code and its picture. README and picture are real files, the code is a relative link, the source places link back, and no Swift source moves. | `python3 app/design-system/scripts/component-links.py` prints `issues 0`, and `git log --diff-filter=RD --name-only` over the phase names no Swift file |
| REQ-002 | The code skill holds one README template with five forms (part, token or helper, app page, layer and guide), the section guide, the writing limits, what to keep and leave out, and the check. The Badge page is the filled model. | `python3 app/design-system/scripts/test_check_readme_shape.py` prints `OK`, and `python3 app/design-system/scripts/check-readme-shape.py app/native/sources/native-app/design-system/atoms/badge.md` prints `issues 0` |
| REQ-003 | Each of the 120 part pages follows the part form. Every rule, size, token role, key and spoken word of the old page that the code still has stands in the new one. A dropped fact is listed with its reason: wrong today, shown by a generated table on the same page, or history. | `python3 app/design-system/scripts/check-readme-shape.py` prints `issues 0`, and each lane report holds the fact list of its pages with a place or a reason for every row |
| REQ-004 | Each token file and each helper without a page has its own README in the links folder, in the token form. A token file whose values can be seen has a picture. No README copies a token value. | `python3 app/design-system/scripts/check-readme-shape.py` prints `issues 0`, no README under `app/design-system/components/tokens/` is a link, and a search for a hex value in them prints no match |
| REQ-005 | `app/design-system/pages/` holds one folder for each of the 19 app pages of this spec, with a README of its own, its Swift files under `code/` as links and its pictures under `screenshots/` as real files. A picture of two pages stands once. `pages.json` names the files as patterns. | `python3 app/design-system/scripts/component-links.py` prints `issues 0`, and `ls app/design-system/pages` prints the 19 folders and `pages.json` |
| REQ-006 | `app/design-system/README.md` becomes one short front page that links the layers, the pages, the guides, `DESIGN.md` and `START.md`. Its rules move to `app/design-system/guides/` and to the page folders by the list of this spec, and no rule that holds today is lost. | `wc -w app/design-system/README.md` prints less than 900 without its generated list, `python3 app/design-system/scripts/check-readme-shape.py` prints `issues 0`, and the lane reports hold one row per old section |
| REQ-007 | The check is part of the build: a Swift suite runs `check-readme-shape.py` and `component-links.py` on the tree and fails with their lines. The catalog suite asks for the new sections and no longer for the old bold labels. | `--filter ComponentPages` and `--filter DesignSystemCatalogTests` print `issues 0`, and one planted long paragraph and one broken link each turn the suite red by name |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-008 | The app itself does not change. Only documents, scripts, tests and gallery samples of tokens differ, and every picture that stood before the phase is the same. | `git diff --stat` over `app/native/sources/` names only `.md` files and token gallery samples, and the picture compare prints 0 changed |
| REQ-009 | A reader finds a fact quickly: the operator opens three folders of own choice and says if the text is easy to scan. | The answer of the operator is quoted in `implementation-summary.md` |
| REQ-010 | Blocks the phase: this phase has no approved drawing of its own (`../mockups/drawings.json` carries an empty list with a reason). A reviewer who did not build it reads two documents of each lane against the code, and the operator answers. | `python3 ../scripts/drawing-check.py check 036` prints `RESULT: PASSED` |
| REQ-011 | Blocks the phase: the design system and the code skill describe the folders as built. `SKILL.md`, the component reference, the add-a-part recipe, `START.md`, `ARCHITECTURE.md` and the changelogs name the folders, the template and the three commands. | `--filter DesignSystemManifestTests` prints `issues 0`, and the convention, catalog and playbook checkers print `violations=0` |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Any part, token file or app page opens as one folder with its text, code and picture.
- **SC-002**: `check-readme-shape.py` goes from 2,842 faults to 0.
- **SC-003**: No Swift file moved and no rule was lost on the way.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A rule gets lost while a page becomes shorter | High | Each lane writes the fact list of the old page first and gives every row a place or a reason. The main session reads samples |
| Risk | A writer invents a value or a behaviour | High | Every size, role and key is read in the Swift file. The reviewer checks two documents of each lane |
| Risk | A running lane edits a page this phase rewrites | Medium | The new page wins, and the changed fact is carried over by hand at the join. The join helper keeps both sides of a Markdown file, so its result is compared |
| Risk | Links break when pictures get new names | Medium | `pages.json` holds patterns, and the check names a pattern that finds nothing |
| Risk | The page beside a Swift file is a link, so an editor that opens it there reads its links from the wrong folder | Low | The folder in the design system is the place to read, and the front page and the template say so |
| Risk | A picture run replaces a link in the library by a file | Low | The check names it, and `--apply` files the newer picture |
| Dependency | The code lanes of 032 and 034 | Medium | They change Swift files, so the generated blocks are written again after each join |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: `component-pages.py --check` with its links takes less than 30 seconds while other builds run. It took 75 seconds before the faster caller search.

### Security

- **NFR-S01**: No document names a real person, meeting or company. Examples use the invented names of the picture fixtures.

### Reliability

- **NFR-R01**: The scripts never overwrite or delete a real file.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- Two parts share one Swift file: each folder links the same file.
- A part without an axis has no Variants section. A part that never changes says so in one bullet.
- Two different READMEs of one part stand after a merge: both are named and none is overwritten.
- A page picture is renamed or removed: `--apply` puts the picture back in the library, and a pattern without a file is a fault.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | About 170 documents, three scripts and two suites |
| Risk | 10/25 | No app code changes, facts can get lost |
| Research | 8/20 | Every statement is read in the code |
| **Total** | **38/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None. The operator named the folders, the template, the style and the model that writes.
<!-- /ANCHOR:questions -->
