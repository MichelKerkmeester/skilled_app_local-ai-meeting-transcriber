---
title: "Implementation Plan: The design panel: try a value, save it, see every part"
description: "V1 to V7 in order with one owner per file group: try file, live panel, Save, type, words, samples and screen, then the module trial under its stop rule."
trigger_phrases:
  - "design panel plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: The design panel: try a value, save it, see every part

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI and AppKit in Debug builds, one Python save script, bash commands in `scripts/app.sh` |
| **Framework** | The token catalog and step scale of phase 032, the component pages of phase 033, the look command and copy files of phase 034 |
| **Storage** | No data change. A try file in the cache, saved values in the Swift sources, samples in Debug code |
| **Testing** | Swift Testing suites (`DesignTryTests`, `DesignPanelTests` and `ComponentSamplesTests` new), the token suites of phase 032, the reference render |

### Overview
Step 0 inventories the build head and names the gate of each open question. V1 puts palette and step values through the try store and adds the catalog label and range fields. V2 opens the live panel. V3 saves to the Swift lines. V4 and V5 add the Type and Words tabs side by side. V6 samples every part and fills the Components screen. V7 cuts the font ties, then trials the module on its own branch under the stop rule.

### Sizes from the drawing

There is no drawing of this phase, so no size is taken from one. The counts are the manifest's own on `892d967e6`: 113 components, 21 sample rows and 7 preview files, re-read in step 0.

### Reused parts

- `SampleLibrary.make(support:vault:)` for the invented library of the design launch
- The forced interaction states and window pattern of the Components screen
- The gallery contents of `screenshot-reference-render-tests.swift` as the sample sources of V6
- The token export writer of phase 032 and the lane table of phase 034
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Phases `032-token-system`, `033-component-pages` and `034-designer-quick-steps` have passing `build` items in `../loop.md`
- [ ] Open Questions Q1 to Q4 name their gate step, and Q3 is answered before the design command is built

### Definition of Done
- [ ] All acceptance criteria met
- [ ] A tried value changes a look picture with no build between, and Save round-trips byte for byte
- [ ] The V7 verdict follows its six timings under the stop rule
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Try, look live, save, widen the tabs, sample every part, trial the module

### Key Components
- **Try store**: `design-try.swift`, Debug only, read once from `TRANSCRIBER_TRY_TOKENS`, live writable for the panel
- **Panel**: `design-panel.swift` with per-tab files, opened from the View menu in `app-delegate.swift`
- **Save**: `app/design-system/scripts/design-save.py`, named entries only, called with the named worktree
- **Samples**: `<Component>Samples` views beside the parts in Debug, drawn by previews, the screen and the gallery
- **Trial**: the tie cuts in `app-fonts.swift`, then the `TranscriberDesign` package on its own branch

### Data Flow
The catalog gives names, labels, ranges and use counts. The try file or the panel sliders give values. The palette, step and theme lines read the store on each draw. Save writes the one Swift line and the export writer regenerates `tokens.json`. The samples draw the same parts on the screen.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Every page at default values | Draws with the written tokens | Same drawing, values read through the try store | Picture identity, REQ-016 |
| `palette.swift` and `step.swift` | Fixed values read once | Through the try functions, then the save targets | `DesignTryTests`, save-back byte equal |
| The View menu | Components screen item in Debug | The panel item beside it | Menu suites, operator try |
| The Components screen | 21 sample rows | Every part searchable, panel beside it | `ComponentSamplesTests`, screen suites |
| `app-fonts.swift` | Two app ties | Tied to nothing, fonts unchanged | REQ-014 grep and suites |
| `TranscriberDesign` | Does not stand | Trial branch only, stands on the main line only on a pass | The six timings and the verdict |
| Phase 034 lane table | Reads a catalog range when it stands | Reads the label and range fields of V1 | `test_check_design.py` cases in the record |

Required inventories:
- Catalog entries lacking a label or range, with the Q4 answer applied per family.
- Text roles with file and line kind for V4.
- Manifest components without a sample, with their gallery source or none.
- Files free of the app for the V7 trial set, by the type study rerun on the build head.
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

The V steps stand in order. Inside a step, the files named are the files nobody else touches in that step. Builders work side by side only where this section says so: the V4 and V5 tab files after V3, the three sample tiers of V6, and the V7 trial branch after its tie cuts land.

### Step 0: Inventory and gates (one builder)

Re-measure Measured Behavior on the build head after phases 032, 033 and 034. Write the inventories of the affected surfaces in `implementation-summary.md`. Quote the answer of each open question before the step it gates starts, and build nothing.

- Exclusive files: `implementation-summary.md`
- Check: Q3 stands answered before step 1 builds the design command, Q1 before step 3, Q4 before step 2 sliders, and Q2 before any scope beyond the tabs

### Step 1 (V1): Try file (one builder)

Create the try store and functions. Route every palette hex and step length through them by catalog name. Add the label and range fields to the catalog and their tests. Teach the export test to refuse a run under `TRANSCRIBER_TRY_TOKENS`. Add `look --try` marking its sheet tried, and `app.sh design` with the synthetic home and the real-home refusal.

- Exclusive files: `app/native/sources/native-app/design-system/tokens/design-try.swift`, `palette.swift`, `step.swift`, `token-catalog.swift`, `app/native/tests/transcriber-tests/design-try-tests.swift`, `app/native/tests/transcriber-tests/design-token-export-tests.swift`, `app/native/tests/transcriber-tests/token-catalog-tests.swift`, the try and design parts of `scripts/app.sh`
- Check: a new value changes a look picture with no build between, and without the file all pictures are equal

### Step 2 (V2): Live panel (one builder)

Add the panel window shell with the Colour and Space tabs, the View menu item, Reset and the contrast warning. Make the store live for the panel. Measure ten tokens on three pages with focus and scroll kept, and take the ready-made table fallback only if the timings in the record justify it.

- Exclusive files: `app/native/sources/native-app/design-system/design-panel.swift`, `design-try.swift` (live store), `app-delegate.swift`, `app/native/tests/transcriber-tests/design-panel-tests.swift`
- Gate: Q4 answered for the slider ranges before the tabs are built

### Step 3 (V3): Save (one builder)

Add `design-save.py` with the named-entry table for palette and step lines and its refusals. Wire Save in the panel shell with the role list of a shared primitive, the diff display, the export and check commands printed, and Save disabled without the named worktree.

- Exclusive files: `app/design-system/scripts/design-save.py`, the Save parts of `design-panel.swift`, `design-panel-tests.swift` (save cases)
- Gate: Q1 answered before the script is built

### Step 4 (V4): Type (one builder, side by side with step 5)

Route the inventoried text role sizes and weights through the try forms. Add the Type tab file and extend the save table to the `theme.swift` lines. Draw the main pages at 150 percent before and after a saved size.

- Exclusive files: `theme.swift` (the inventoried lines), `design-panel-type.swift`, the type rows of `design-save.py`, the type cases of `design-panel-tests.swift`
- The panel shell registration of the new tab is the only line this step shares with step 5. It lands in step 5 after both tab files stand

### Step 5 (V5): Words (one builder, side by side with step 4)

List the copy pages of phase 034 in the worktree with search and use sites. Add the Words tab file and extend the save table to the copy lines. List interpolated words as not editable. Register both new tabs in the shell when they stand.

- Exclusive files: `design-panel-words.swift`, the word rows of `design-save.py`, the word cases of `design-panel-tests.swift`, the tab registration lines of `design-panel.swift`
- Check: one saved word changes one Swift line and shows after a relaunch

### Step 6 (V6): Samples and screen (three tier builders, then one)

Each tier builder adds its `<Component>Samples` views in Debug beside the part files of its folder, reusing the gallery contents listed in step 0, and a preview per sample. The screen builder then rewrites the Components screen list and search over the manifest, draws the chosen sample in its forced states, and adds the panel button. `ComponentSamplesTests` counts one sample per manifest entry.

- Exclusive files per tier: `app/native/sources/native-app/design-system/atoms/` resp. `molecules/` resp. `organisms/` (sample code only), plus the tier rows of the record
- Exclusive files of the screen builder, after the tiers: `components-screen.swift`, `app/native/tests/transcriber-tests/component-samples-tests.swift`

### Step 7 (V7): Tie cuts, then the trial (one builder, own branch for the trial)

Land the two `app-fonts.swift` tie cuts on the main line with their suites green. On the trial branch, move the fonts, tokens, atoms and free molecules of step 0 into `TranscriberDesign` and add the gallery app target. Run the six timings of `spec.md` on a quiet Mac.

- Exclusive files on the main line: `app-fonts.swift`
- Exclusive files on the trial branch: `app/native/TranscriberDesign/`, the moved files, `app/native/Package.swift`
- The verdict follows the stop rule of `spec.md` with no third outcome. Steps 8 runs after the verdict either way

### Step 8: Close (one builder)

Run the export twice, check-design, the full named suites and the picture compare. Update the start page panel row, the design system, the code skill and the changelog, and add the three new suites to `scripts/gate-config.sh` and one shard in `app/scripts/run_ci_test_shard.sh`.

- Exclusive files: merge commits, `app/design-system/START.md`, `scripts/gate-config.sh`, `app/scripts/run_ci_test_shard.sh`, `app/changelog/`, the code skill changelog

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Try store, planted unknown names, export refusal, release pass-through | `design-try-tests.swift`, `design-token-export-tests.swift` |
| Unit | Panel rows, ranges, Save refusals, byte-equal round trip, use sites | `design-panel-tests.swift` |
| Unit | One sample per manifest component, screen list complete | `component-samples-tests.swift`, `design-system-components-tests.swift` |
| Regression | Token, catalog, manifest and size suites of phase 032 | Their suites on the joined head |
| Visual | Tried pictures, saved type at 150 percent, gallery identity | `app.sh look --try`, the reference render components part |
| Manual | Ten tokens live on three pages, keys and VoiceOver in the panel | The operator, last |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| `032-token-system` | Internal | Planned | No step scale or catalog to read |
| `033-component-pages` | Internal | Planned | The sample count and parts pages would move under V6 |
| `034-designer-quick-steps` | Internal | Planned | No look command and no copy files for V1 and V5 |
| Open Questions Q1 to Q4 | Operator | Open | Each gates its step only, as inventoried in step 0 |

### Order against the other phases

After 034, as the last phase of the packet, before the one full test on the final head.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a wrong line saved, a tried value in the export, a release change, or the design launch touching the real library.
- **Procedure**: revert the one step commit. A save reverts by writing the old value back. The try store reverts whole in V1. The V7 trial branch is deleted on a fail, and the tie cuts revert on their own commit if the suites say so.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | `034-designer-quick-steps` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close (packet complete, then the full test) |
<!-- /ANCHOR:phase-deps -->

---
