---
title: "Feature Specification: The design panel: try a value, save it, see every part"
description: "A Debug panel in seven steps: a try file for token values, the live panel, Save into the Swift source, type and words, every part on the Components screen, and the design module trial under its stop rule."
trigger_phrases:
  - "design panel"
  - "phase 35 design panel"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: The design panel: try a value, save it, see every part

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, after phases 032, 033 and 034, before the one full test |
| **Status** | Planned |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 35 of 35 |
| **Predecessor** | 034-designer-quick-steps |
| **Successor** | None |
| **Handoff Criteria** | A designer finishes a shared value or word change by eye inside its range, and every part stands sampled on the Components screen with the panel beside it |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 35** of the Build the approved page layouts specification.

**On hold:** all Xcode, #Preview, sample and design panel work waits until the very end, after Calendar. The operator said on 28 December 2026: "delay all xcode stuff til lvery end so it uses less ramn / cpu". Where this phase stopped: worktree `layout-035` at `6cc1f9c1d`, four packet files uncommitted (`live/035/at-xcode-pause.patch`), conversation `ses_d44566b55ffeX7dLMjvU3XW4AA` of ds-2; left round 2c, final tests 2, perf 2 and the freeRem baseline fault of 35 raw sizes in component-samples and design-panel files.

**Scope Boundary**: A Debug-only design panel and the try mechanism under it, the samples of the parts and the trial of a design module. Release builds draw exactly as before and read no try file. No page changes its layout, behaviour or default picture.

**Dependencies**:
- Phase `032-token-system`: its `build` item must pass, so the step scale stands in `step.swift` and the catalog is the one list of tokens (this phase adds the plain label and range fields the panel reads, in V1)
- Phase `033-component-pages`: its `build` item must pass, so every part has its page and the manifest count is settled
- Phase `034-designer-quick-steps`: its `build` item must pass, so `app.sh look` stands to gain `--try` and every page has its copy file for the Words tab

**Deliverables**:
- V1: the try store and functions, palette and step values through them, `app.sh look --try` and `app.sh design`
- V2: the live panel window with Colour and Space and Reset
- V3: Save into the Swift source with the export and the diff, refusing every unnamed write
- V4: the Type tab for the sizes and weights of the text roles
- V5: the Words tab over the copy files of phase 034
- V6: one Debug sample per manifest component and every part searchable on the Components screen
- V7: the font tie cuts and the design module trial under its stop rule
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Asked on 2026-12-26 whether the app gets a panel to edit its design by eye, the operator answered "Everything at once": try file, live panel, Save, type, words, all parts and the trial of a design module, as one phase after 033 with the steps built and proven in order and the stop after V3 not applying. The trial of V7 keeps its stop rule. Asked who may finish such a change without a review, the operator answered "Designer alone, in range (Recommended)".

### Problem Statement
The build before a picture takes minutes under load, so a designer who changes one colour waits for the machine instead of judging the colour. The theme holds about two hundred fixed values that Swift reads once, so a slider alone would move and nothing would draw. The Components screen shows 21 sample rows for 113 manifest components, and no sample of a part stands beside the part. Whether Save writes the Swift source or the export, how far a value may go without a review and whether the Debug app may run beside the installed app are still open (Open Questions).

### Purpose
A designer tries a shared value on the real page with no new build, saves it into the one Swift line that owns it, and proves it with the export, the check and a before and after picture, alone inside the range the operator sets.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root at `892d967e6` (branch `layout-034`), the joined head this packet was written on. Phases 032, 033 and 034 are planned on this head and land before this phase, so counts that name their files are re-measured in step 0 on the build head.

```text
$ git rev-parse --short HEAD
892d967e6

$ grep -rn 'TRANSCRIBER_TRY_TOKENS\|TranscriberTokenTry\|DesignTry\|func designValue' app/native/sources scripts app/native/tests --include='*.swift' --include='*.sh'
No match. No try mechanism stands.

$ sed -n '19p' app/native/sources/native-app/design-system/tokens/palette.swift
    static let warmObsidianHex = 0x181513
$ sed -n '140p;329p' app/native/sources/native-app/design-system/tokens/theme.swift
    var spacing16: CGFloat { rem(16) }
    static let backgroundRaisedHex = TranscriberPalette.warmObsidianHex
$ grep -c 'static let' app/native/sources/native-app/design-system/tokens/theme.swift
201
$ ls app/native/sources/native-app/design-system/tokens/
14 files and no step.swift and no token-catalog.swift. Phase 032 creates both.

$ python3 -c "import json; print(len(json.load(open('app/design-system/components.json'))['components']))"
113
$ grep -c 'sampleRow("' app/native/sources/native-app/design-system/components-screen.swift
21
$ grep -rn '#Preview' app/native/sources/native-app --include='*.swift' -l | wc -l
7 files, all pages or the sidebar. No atom and no molecule has one.
$ sed -n '58p' app/xcode/project.yml
ENABLE_DEBUG_DYLIB: NO
$ sed -n '17,19p' app/native/Package.swift
products: .library(name: "TranscriberCore"...), .library(name: "TranscriberAppCore", targets: ["TranscriberApp"])

$ grep -n 'AppIdentity\|RuntimePaths' app/native/sources/native-app/app-fonts.swift
19 and 25: AppIdentity.displayName in two log lines.
31: registerIfNeeded(runtime: RuntimePaths) in one signature.
$ sed -n '180,185p;428p' app/native/sources/native-app/app-delegate.swift
showComponentsScreen under #if DEBUG builds the Components window.
The View menu gains its Design System Components item under #if DEBUG beside it.
$ sed -n '386,398p' app/native/sources/native-app/sample-library.swift
SampleLibrary.make(support:vault:) builds the invented library and its previews.
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Step 0 inventories on the build head: catalog entries lacking a label or range, type roles with file and line kind, copy pages of phase 034, manifest components without a sample, the font ties and the free files of V7, and the synthetic launch path of the Debug app
- V1: the Debug try store reading `TRANSCRIBER_TRY_TOKENS` once at process start, the palette and step call sites through it, the catalog label and range fields, `app.sh look <page> --try <file>` in phase 034's look and `app.sh design`
- V2: the live panel window with the Colour and Space tabs, Reset, the contrast warning and the redraw measurement, opened from the View menu beside the Components screen
- V3: Save for Colour and Space into the Swift source lines of `palette.swift` and `step.swift`, the diff display and the refusal of every other write
- V4: the Type tab over the size and weight lines of the text roles in `theme.swift`, tried live and saved the same way
- V5: the Words tab over the `<page>-copy.swift` files of phase 034, with search and the use sites of each constant
- V6: one Debug sample per manifest component beside its part file, reused gallery contents listed, and every part searchable on the Components screen with the panel beside it
- V7: the two font tie cuts in `app-fonts.swift`, then the module and gallery app trial on its own branch under the stop rule
- New suites `DesignTryTests`, `DesignPanelTests` and `ComponentSamplesTests`, the gate list and one shard, the design system and code skill records and the changelog entry

### Out of Scope
- Free layout editing, dragging a part to another place and choosing a token for one view by click: an agent does layout work with pictures as the judge
- Words with a number or a name inside, behaviour, data and new states
- A panel in release builds, a commit from the panel and any write outside the named entries
- The full design module beyond the trial set of V7, and in a V7 fail every module file
- Page folders, split large types and the feature catalog line numbers (phase 034 keeps the last open)

### What changes for the person
- Nothing in release builds and nothing on any page at its default values
- In the Debug app from `app.sh design` a slider, a type step or a word changes the drawn page at once, and Save turns it into one source line with its diff shown
- A saved value inside its range ends green in check-design, outside it amber with a review

### The try mechanism (V1)

`app/native/sources/native-app/design-system/tokens/design-try.swift` holds the store. In Debug it reads the JSON file named by `TRANSCRIBER_TRY_TOKENS` once when the process starts: an object from catalog name to a hex string for a colour or a number for a length in unscaled step points. Names not in the catalog are ignored. It exposes the pass-through functions the plan sketches, one for a hex value and one for a length, and a weight form for V4. The function bodies stand under `#if DEBUG` around the store reads, so a release build returns the written value and holds no environment read. `palette.swift` writes each hex through the hex function and `step.swift` writes each plain length through the length function, so every theme role derived from them follows without a second edit. The token export test refuses to run while `TRANSCRIBER_TRY_TOKENS` is set, so a tried value can never be baked into `tokens.json`. The catalog of phase 032 gains the fields this phase reads: a plain `label` on every entry for search and rows, and an optional `range` per entry from the answer to Open Question Q4. No second list of values stands anywhere.

`app.sh look <page> --try <file>` passes the file through the environment of the picture run and marks the sheet "tried" with the file name. `app.sh design` syncs the build copy, builds the Debug app in the cache, and starts it with `CFFIXED_USER_HOME` set to a synthetic home in the cache, `TRANSCRIBER_TRY_TOKENS` set when a file is given, and the design launch flag of step 0. The Debug launch refuses to start the design mode while the home is the real home. Whether the two apps can share nothing is Open Question Q3 and gates this command.

### The live panel (V2) and Save (V3)

The panel is a Debug window of its own beside the page, opened from the View menu item next to Design System Components in `app-delegate.swift`, showing the invented sample library only. Its Colour and Space rows show the plain label, the present value, the range when it stands and how many places use the value. Moving a slider writes the live store of `design-try.swift`, which the drawn page reads again, and Reset clears every tried value. A colour change recomputes the contrast of the roles on their surfaces and warns in the panel before Save. Step 2 measures the redraw on three pages: if the lookup on each draw loses focus, scroll or smoothness, the store keeps a ready-made table per change instead, and the measurement stands in the record either way.

Save writes only through `app/design-system/scripts/design-save.py`, called by the panel with the worktree `app.sh design` named in `TRANSCRIBER_DESIGN_WORKTREE`. Without that variable the panel shows no enabled Save. The script holds the table from catalog name to its one Swift line in `palette.swift` or `step.swift`, refuses an unknown name and every other file, and writes the value in the file's own form. A primitive that serves several roles shows all of them by label in the panel before Save is pressed. After the write the panel shows the git diff of the file and the commands for the export and check-design, and the person or agent runs them and keeps the before and after picture. Saving the old value back restores the file byte for byte. The panel never commits and never edits a view file.

### Type (V4) and Words (V5)

The text roles stand as size and weight lines in `theme.swift` (the font helpers inventoried in step 0). V4 passes each size through the try length function and each weight through the try weight form, adds the Type tab, and extends the save table to those lines. Its proof adds the main pages drawn at 150 percent before and after, so a size that cuts text is seen.

V5 lists the pages of phase 034 from their `<page>-copy.swift` files in the worktree, with search over the constant names and values. Each row shows the value and every use site of the constant in the sources. Save writes the one static line of the constant in its copy file through the same script, extended by the Words step alone. Words built with a value inside are listed as not editable in the panel. A relaunch shows the saved word.

### Samples and the Components screen (V6)

One sample view per manifest component stands in Debug beside its part file, named `<Component>Samples`, drawing the component in its states with invented content. Where the picture gallery of `screenshot-reference-render-tests.swift` already draws the part, the sample reuses that content and the record lists the source per component. The preview, the Components screen and the gallery picture draw the same sample. Three builders own the three tier folders side by side. The Components screen then lists every manifest component with search, draws the chosen sample under the forced interaction states that stand today, and carries the button that opens the panel beside it. `ComponentSamplesTests` counts one sample per manifest entry and fails on a missing or extra one. Sample code stands under `#if DEBUG`, so release builds and, apart from the listed gallery reuse, the committed pictures are unchanged.

### The module trial (V7) and its stop rule

V7 first lands the two tie cuts of `app-fonts.swift` on the main line: the log lines stop naming `AppIdentity` and the registration signature stops taking `RuntimePaths`, with the suites passing and no picture change. The trial then runs on its own branch in its own worktree. It moves only the font files, the token files, the atoms and the molecules that the step 0 study finds free of the app into a local package `TranscriberDesign`, and adds a small gallery app target that draws the samples of V6.

The measurement stands on a quiet Mac with no build lane running: change one line in a moved atom, then time until its sample picture stands, with the old way and the trial way, three runs each, the middle value counts. The phase goes on only if the trial wait is at most half the old wait and under 15 seconds. On a fail the trial branch is deleted, no module or gallery file stands in the tree, and the tie cuts of the first paragraph stay. On a pass the moved set and the gallery app land on the main line, the hard files stay in the app, and every suite passes as before. The two numbers are the designer's proposal the operator adopted with the stop rule, and no other number decides.

### Decisions of the planner

- Save writes Swift and `tokens.json` stays the export. Reason: the export is generated and the next export overwrites a hand edit there. This stands as Open Question Q1 with this advice and gates V3 until answered.
- The panel edits shared values only. Reason: a drawn view does not know which line made it, so free layout by click is out of reach. This stands as Open Question Q2 with this advice and gates any scope beyond the tabs.
- The Debug app from `app.sh design` runs beside the installed app on a synthetic home. Reason: a picture of the panel must be safe to share. This stands as Open Question Q3 with this advice and gates the design command in V1.
- Ranges stand in the catalog as the neighbouring ladder steps for spaces, corners and text sizes, with contrast instead of a range for colours. Reason: a range the designer can read is a step she already knows. This stands as Open Question Q4 with this advice and gates the sliders of V2 and every green save.
- Approval is decided and not open: designer alone in range, outside a review. Reason: the operator chose it on 2026-12-26. Only the widths of Q4 are open.
- There is no stop after V3. Reason: the operator chose everything at once with the steps in order. Real use after V3 is still tried and recorded, it only does not gate V4 to V6.
- The step file is `step.swift` from phase 032, not the `steps.swift` of the designer plan sketch. Reason: phase 032 names the file and this phase reads its catalog.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/design-system/tokens/design-try.swift` | Create | The Debug try store and the pass-through functions |
| `app/native/sources/native-app/design-system/tokens/palette.swift` | Modify | Hex values through the try function (V1), saved values land here (V3) |
| `app/native/sources/native-app/design-system/tokens/step.swift` | Modify | Plain lengths through the try function (V1), saved values land here (V3) |
| `app/native/sources/native-app/design-system/tokens/token-catalog.swift` | Modify | The plain label and range fields of every entry (V1) |
| `app/native/sources/native-app/design-system/tokens/theme.swift` | Modify | Type sizes and weights through the try forms (V4) |
| `app/native/sources/native-app/design-system/design-panel.swift` | Create | The panel window shell and the Colour and Space tabs (V2, Save in V3) |
| `app/native/sources/native-app/design-system/design-panel-type.swift` | Create | The Type tab (V4) |
| `app/native/sources/native-app/design-system/design-panel-words.swift` | Create | The Words tab (V5) |
| `app/native/sources/native-app/app-delegate.swift` | Modify | The View menu item and the panel window beside the Components screen (V2) |
| `app/native/sources/native-app/app-fonts.swift` | Modify | The two tie cuts (V7 first step) |
| `app/design-system/scripts/design-save.py` | Create | The named-entry save table and its refusals (V3, extended in V4 and V5) |
| `scripts/app.sh` | Modify | `look --try` and the `design` command |
| `app/native/sources/native-app/design-system/components-screen.swift` | Modify | Every part searchable and drawn, the panel button (V6) |
| `app/native/sources/native-app/design-system/atoms/*.swift` | Modify | One Debug sample beside each atom part (V6) |
| `app/native/sources/native-app/design-system/molecules/*.swift` | Modify | One Debug sample beside each molecule part (V6) |
| `app/native/sources/native-app/design-system/organisms/*.swift` | Modify | One Debug sample beside each organism part (V6) |
| `app/native/tests/transcriber-tests/design-try-tests.swift` | Create | The store, the refusals and the release pass-through |
| `app/native/tests/transcriber-tests/design-panel-tests.swift` | Create | Save, ranges, use sites and the sample-only panel |
| `app/native/tests/transcriber-tests/component-samples-tests.swift` | Create | One sample per manifest component |
| `app/native/tests/transcriber-tests/design-token-export-tests.swift` | Modify | The refusal while a try file is set |
| `app/native/tests/transcriber-tests/token-catalog-tests.swift` | Modify | Label and range completeness |
| `app/native/Package.swift` | Modify | Only in a V7 pass, the design package and gallery app target |
| `app/native/TranscriberDesign/` | Create on pass only | The V7 trial set, deleted with its branch on a fail |
| `scripts/gate-config.sh` | Modify | The three new suites in the gate list |
| `app/scripts/run_ci_test_shard.sh` | Modify | The three new suites in one shard |
| `app/design-system/START.md` | Modify | The panel row of the front door |
| `app/changelog/` | Modify | The pending entry |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/tokens/design-try.swift
app/native/sources/native-app/design-system/tokens/palette.swift
app/native/sources/native-app/design-system/tokens/step.swift
app/native/sources/native-app/design-system/design-panel.swift
app/design-system/scripts/design-save.py
app/native/sources/native-app/app-fonts.swift
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | Step 0 stands on the build head: catalog entries lacking a label or range, type roles with file and line kind, copy pages of phase 034, manifest components without a sample, the font ties and free files of V7, and the synthetic launch path are inventoried in `implementation-summary.md`, and each open question names the step it gates. No code changes in step 0. | The inventory stands beside the step table of `plan.md` and `--filter DesignTry` prints `issues 0` for the store tests written against it |
| REQ-002 | The try store reads the JSON file named by `TRANSCRIBER_TRY_TOKENS` once at process start in Debug, ignores names outside the catalog, and returns the written value for every miss. The store code stands under `#if DEBUG` and no environment read stands in release code. | `--filter DesignTry` prints `issues 0` with a planted file, a missing file and an unknown name |
| REQ-003 | Every palette hex and every step length of phase 032 passes through the try functions by its catalog name, so a theme role derived from them follows with no second edit. No other value changes. | `--filter DesignTokenExportTests` prints `issues 0` without the environment variable and refuses to run with it set, and `--filter TokenCatalog` prints `issues 0` |
| REQ-004 | The catalog carries a plain label on every entry and the range of Open Question Q4 where answered. The panel rows and the lane of phase 034 read label and range from the catalog and from no second list. | `--filter TokenCatalog` prints `issues 0` with each planted missing label caught |
| REQ-005 | `app.sh look <page> --try <file>` draws with the file and marks the sheet tried with its name. `app.sh design` starts the Debug app from the cache on a synthetic home under the design launch flag, refuses the real home, and stands beside the installed app without touching its library. | The record quotes a tried sheet and a design launch with its synthetic home path, and the real library path stands unchanged in both |
| REQ-006 | The panel opens from the View menu beside the Components screen in Debug only, lists Colour and Space rows with label, value, range and use count, moves the drawn page behind it with no relaunch and no build, warns on contrast, and resets every tried value. Ten tokens on three pages are tried in the record with focus and scroll kept, and the redraw measurement stands with the table fallback taken only if it numbers justify it. | `--filter DesignPanel` prints `issues 0`, and the ten-token record with its timings stands in `implementation-summary.md` |
| REQ-007 | The panel shows invented sample content only, and Save stays disabled unless `app.sh design` named the worktree. The panel holds no meeting name, note or recording word. | `--filter DesignPanel` prints `issues 0` with the sample-only and no-worktree cases planted |
| REQ-008 | Save writes only the named palette or step line of the catalog entry through `design-save.py`, refuses unknown names and other files, shows every role a primitive serves before the write, and shows the diff after it. Saving the old value back restores the file byte for byte. | `--filter DesignPanel` prints `issues 0` with the unknown-name refusal and the byte-equal round trip |
| REQ-009 | After a save the export runs twice with no difference and check-design prints the lane the range decides. The phase record keeps the before and after picture of each saved trial. The panel commits nothing and edits no view. | `TRANSCRIBER_WRITE_TOKENS=1 swift test --package-path app/native --filter DesignTokenExportTests` twice leaves `git status --porcelain` empty for `tokens.json`, and `bash scripts/app.sh check-design` prints the lane in the record |
| REQ-010 | The Type tab tries the size and weight of each inventoried text role live and saves each to its one `theme.swift` line through the same script and refusals. The main pages stand drawn at 150 percent before and after a saved size change. | `--filter DesignPanel` and `--filter SizeLadderTests` print `issues 0` and the 150 percent pairs stand in the record |
| REQ-011 | The Words tab lists each copy page of phase 034 with search, shows the use sites of the chosen constant, and saves a plain constant to its one copy line. Words with a value inside are listed as not editable. One saved word changes one Swift line and shows after a relaunch. | `--filter DesignPanel` prints `issues 0` with the use-site list and the one-line diff quoted in the record |
| REQ-012 | One `<Component>Samples` view stands in Debug beside each manifest component, reusing the gallery content of `screenshot-reference-render-tests.swift` where one stands, with the source listed per component. No sample stands in release code. | `--filter ComponentSamples` prints `issues 0` with the count equal to the manifest count |
| REQ-013 | The Components screen lists every manifest component searchable, draws the chosen sample in each forced state, and opens the panel beside it. The screen suites pass as before. | `--filter DesignSystemComponentsTests` and `--filter ComponentSamples` print `issues 0` |
| REQ-014 | The two font ties are cut in `app-fonts.swift`: no log line names `AppIdentity` and no signature takes `RuntimePaths`. Fonts register and draw as before. | `grep -n 'AppIdentity\|RuntimePaths' app/native/sources/native-app/app-fonts.swift` prints no match and the font and token suites print `issues 0` |
| REQ-015 | V7 runs under its stop rule: three timed runs each way on a quiet Mac stand in the record, the middle values decide, and the outcome follows the numbers with no third. On a fail the trial branch and its worktree are gone and no module or gallery file stands in the tree. On a pass the moved set and gallery app stand and every suite passes. | The six timings and the verdict stand in `implementation-summary.md`, and `ls app/native/TranscriberDesign` matches the verdict |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-016 | Default pictures stay the committed pictures. The panel and samples stand in Debug only, a gallery picture redrawn from a reused sample is byte-equal, and every other new gallery picture is listed. | The components part of `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` compares with the start set apart from the listed pictures |
| REQ-017 | No search, scroll, resize or panel redraw step is slower than its budget. The V2 redraw measurement stands beside the budget numbers. | `swift test --package-path app/native --filter PerformanceBudgetTests` prints `issues 0`, with numbers before and after in the record |
| REQ-018 | Keys and VoiceOver reach every panel control and every row of the Components screen in order with name, value and state. | The accessibility expectations of the panel and screen suites print `issues 0`, then the operator tries the panel and the screen |
| REQ-019 | Blocks the phase: this phase has no approved drawing of its own (`../mockups/drawings.json` carries an empty list with a reason, as phase 001). Each step is checked in the pages and pictures it names, judged by a reviewer who did not build it, with the operator's tries quoted. | `python3 ../scripts/drawing-check.py check 035` prints `RESULT: PASSED` |
| REQ-020 | Blocks the phase: the design system and the code skill describe the app as built. The start page names the panel, the code skill names the try file, Save and the lanes and gets its changelog entry, and each new shared part stands in `app/design-system/` with entry, page, picture and index or the record says why none had to change. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: A designer changes a colour on the real page in seconds with no build, and the saved change is one Swift line with its export regenerated.
- **SC-002**: Every part stands sampled on the Components screen, so a token change is judged on all parts and states at once.
- **SC-003**: The module question is answered by measured seconds under the stop rule, not by opinion.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A tried value is taken for the real one | High | Sheets are marked tried, the export refuses to run with a try file, and the panel shows present against tried |
| Risk | The live lookup on each draw is too slow | Medium | V2 measures ten tokens on three pages and may keep a ready-made table per change |
| Risk | Save writes the wrong line | High | Named entries only in two files first, unknown refused, the diff shown, save-back byte equal |
| Risk | The Debug app touches the installed app's library | High | Synthetic home, a refusal on the real home, and Open Question Q3 gates the launch |
| Risk | Samples go stale against their parts | Medium | `ComponentSamplesTests` counts them and the screen draws the sample beside the part file |
| Risk | The trial build shows ties the text study missed | Medium | The stop rule throws the branch away unless the measured wait halves and stays under 15 seconds |
| Dependency | Phases 032, 033 and 034 builds | High | V1 starts only after the third build item passes |
| Dependency | Open Questions Q1 to Q4 | Medium | Each gates its step with the answer quoted in the record, as the odd sizes of phase 032 |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The try functions add one table lookup per drawn value in Debug and a pass-through in release. The V2 measurement and the budget suite bound the cost.

### Security

- **NFR-S01**: The panel opens on invented samples only, Save writes only under the named worktree, and nothing leaves the Mac.

### Reliability

- **NFR-R01**: A save that touches a file outside its named line is reverted as one commit and the script gains a refusal test for it.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A try file with an unknown name, a malformed value or a missing path draws the written values and says so in the panel, never a crash.
- A colour tried outside its contrast bounds warns in the panel and stays amber in check-design.
- A primitive that serves several roles lists every role label before Save, so one slider cannot quietly move three meanings.
- A floating surface copies a colour when it is made: a live change reaches it on the next draw or after a relaunch, and the panel says which.
- A copy constant used on two pages stands in the common file of phase 034 and its row shows every use site of both pages.
- A sample for a part whose gallery picture has another name follows the manifest `gallery` field, as in phase 033.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 22/25 | Seven steps from a try file to a module trial |
| Risk | 18/25 | A wrong write or a shared library, both fenced by refusals |
| Research | 12/20 | The designer plan measured the walks and the free files in text |
| **Total** | **52/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

The operator decisions of 2026-12-26 answer two of the six choices of the designer plan: approval is designer alone in range with checks and a kept before and after picture, and there is no stop after V3. The other four were answered on 2026-12-28. Each gates the step named, in the manner of the odd sizes of phase 032.

- **Q1, gates V3.** Does Save write the Swift source, with `tokens.json` as the export? Advice: yes. The export is generated by phase 032 and the next export overwrites a hand edit in it, while the compiler finds a wrong Swift name at once.
- **Q2, gates any scope beyond the tabs.** Is the panel for the shared values only, with free layout left to an agent? Advice: yes. A drawn view does not know its source line, so per-view and layout editing by click is out of reach and the tabs of this packet already hold the reachable set.
- **Q3, gates the `app.sh design` command in V1.** May the Debug app run beside the installed app, on its own synthetic home and sample library? Advice: yes, with the refusal on the real home of REQ-005 and a check that the two apps share no data folder, proved before the command lands.
- **Q4, gates the sliders of V2 and every green save.** Which values have a range, and how wide? Advice: spaces, corners and text sizes get the neighbouring ladder steps as their range, read from the catalog, and colours get the contrast warning instead of a range. The exact steps stand in the catalog with the answer.

Answers of the operator on 2026-12-28, as chosen in the question dialog:

- **Q1 and Q2:** "Shared values, saved in the code (Recommended)". Save changes the one Swift line that owns the value. Moving parts around a page stays a request to an agent.
- **Q3:** "Yes, with invented meetings (Recommended)". The test app runs beside the installed app, shares no data folder with it and refuses the real library. The proof stands before the command lands.
- **Q4:** "To the neighbouring steps (Recommended)". Spacing, corners and text sizes move one step up or down on the scale. Colours are free, with a warning when text becomes hard to read.
<!-- /ANCHOR:questions -->

---
