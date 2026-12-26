---
title: "Implementation Plan: Close the holes in the token system and finish the raw values file by file"
description: "Steps 0 to 7 with one owner per file, lanes A to F side by side, pictures identical until the named visible corrections."
trigger_phrases:
  - "token system plan"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: plan-core | v2.4 -->
# Implementation Plan: Close the holes in the token system and finish the raw values file by file

<!-- SPECKIT_LEVEL: 2 -->

---

<!-- ANCHOR:summary -->
## 1. SUMMARY

### Technical Context

| Aspect | Value |
|---|---|
| **Language/Stack** | Swift with SwiftUI and AppKit on macOS 14.2 or later |
| **Framework** | The design system of the app: `TranscriberPalette`, `TranscriberTheme`, component `Metrics` |
| **Storage** | No data change. Tokens, the export and the documents change |
| **Testing** | Swift Testing suites in `app/native/tests/transcriber-tests`; the screenshot reference render for picture identity |

### Overview
Keep the system. Step 0 freezes the joined head, step 1 adds the scale, families and catalog, step 2 widens the checker, step 3 makes the documents read the catalog, steps 4 and 5 finish the raw values in lanes and join them, step 6 lands the visible corrections, and step 7 removes the aliases, dead tokens and the baseline file.

### Sizes from the drawing

There is no drawing of this phase; no size is taken from one. The values that stand are the steps of `theme.swift` today (corners 1, 4, 6, 8, 8, 12, 16, 20; glyphs 10, 14, 16, 20, 32) and the families of `spec.md`. A value that cannot be read from the code today is not invented here: the lanes use a marker or the step 1 request list.

### Reused parts

- `TranscriberPalette`, `TranscriberTheme` and the size enums as the three tiers
- `rem(...)` and the double-scale rules of the convention suite
- `TranscriberMotion.perform` (`motion.swift:57`) for the `models-view` replacement
- `DesignTokenExportTests` and its `TRANSCRIBER_WRITE_TOKENS=1` writer as the one regeneration command
- The screenshot reference render (`ScreenshotReferenceRenderTests`, `TRANSCRIBER_SCREENSHOT_PART`) as the identity proof
<!-- /ANCHOR:summary -->

---

<!-- ANCHOR:quality-gates -->
## 2. QUALITY GATES

### Definition of Ready
- [ ] Problem statement clear and scope documented
- [ ] Success criteria measurable
- [ ] Every page phase `001` to `031` has a passing `build` item in `../loop.md`
- [ ] The odd-size question is the only open one, and its gate is REQ-010

### Definition of Done
- [ ] All acceptance criteria met
- [ ] `swift test --package-path app/native --filter DesignSystemConventionTests` prints `issues 0` with every rule at zero
- [ ] The picture compare of REQ-007 shows 0 differing pixels outside step 6
- [ ] This packet passes strict validation
<!-- /ANCHOR:quality-gates -->

---

<!-- ANCHOR:architecture -->
## 3. ARCHITECTURE

### Pattern
Freeze, found, check, write down, lanes, join, correct, close

### Key Components
- **Step scale**: `TranscriberStep` in `design-system/tokens/step.swift`, plain points, read by the theme and by component metrics, never by feature code beyond a role
- **Catalog**: `TranscriberTokenEntry` rows in `token-catalog.swift`; the export test writes `tokens.json`, the `DESIGN.md` tables and the HTML swatches from it
- **Checker**: `DesignSystemConventionTests` over one scope, the rules of `spec.md`, markers beside the line, the baseline TSV until zero
- **Lanes**: files grouped A to F, one owner each, raw values to roles then local values to steps
- **Visible corrections**: the countdown strips, the contrast refresh, the motion replacement and the gated odd sizes, each a commit of its own

### Data Flow
Tokens folder and catalog give the values. The checker counts what draws without a role. The lanes replace raw values file by file. The writer publishes the catalog into the export and the documents. The picture runs prove nothing moved until step 6.
<!-- /ANCHOR:architecture -->

---

<!-- ANCHOR:affected-surfaces -->
## FIX ADDENDUM: AFFECTED SURFACES

| Surface | Current Role | Action | Verification |
|---|---|---|---|
| Every page and panel | Draws with roles and raw values | Same drawing, roles instead of raw values | Picture identity (REQ-007) |
| Floating surfaces | Keep actual size, copied `cgColor`, loose hex and alphas | Roles through the AppKit forms; contrast refresh in step 6 | Lane A and B counts, Increase Contrast pair |
| The call countdown strip | Blue `info`, amber in the final second | Amber `warningText` throughout (step 6) | Before and after pair, notification suites |
| The dictionary suggestion strip | Blue floats of `#3D8FFF` | Neutral accent (step 6) | Before and after pair, suggestion suites |
| `DESIGN.md` and the export | Hand tables, `number` units | Generated from the catalog, units and meanings | Writer twice, no difference |
| The ratchet | Main-window scope, out of step | One scope, rows corrected, counts to zero, file deleted | Convention suite |
| Phase 033 | Needs token names today, scattered | Reads the catalog of this phase | `verify.sh 032 build` |

Required inventories:
- Every drawing file the widened checker counts, with its lane (step 0).
- Every `info` blue use outside charts, agent activity and updates (REQ-012).
- Every site of corners 5, 7 and 10, icon 15 and times 0.16 and 0.18 (REQ-010).
- Every role without a caller outside the tokens folder and its tests (REQ-011).
<!-- /ANCHOR:affected-surfaces -->

---

<!-- ANCHOR:phases -->
## 4. IMPLEMENTATION PHASES

One builder per step; steps 2 and 3 may start as soon as step 1 stands, step 3 beside the lanes, the lanes after step 2. Inside a step, the files named are the files nobody else touches in that step.

### Step 0: Start line (one builder)

Measure again on the joined head (the counts of `spec.md` re-run), correct every ratchet row and plain allowlist reason to today's truth, write the lane list, draw the start pictures twice, and list and look at the pictures that differ between the two runs. Nothing else changes.

- Exclusive files: `app/native/tests/transcriber-tests/design-system-baseline.tsv`, the allowlist inside `app/native/tests/transcriber-tests/design-system-convention-tests.swift`, the lane list in `implementation-summary.md`
- Check: `--filter DesignSystemConventionTests` prints `issues 0`; the two picture sets are byte-equal apart from the listed moving pictures

### Step 1: Foundation (one builder, alone in the tokens folder)

Add `TranscriberStep`, the families of `spec.md` (strokes, opacity plain steps and roles, AppKit motion, layer form, `TranscriberLayer`, `TranscriberWindowLevel`, `NSColor.role(...)`, `ExportPageMetrics`), the catalog with meanings, and the deprecated aliases for `listAsh`, `listIron` and the fluid `cardGap`. Every value is read from the code that stands today, so no picture moves.

- Exclusive files: everything under `app/native/sources/native-app/design-system/tokens/` (new `step.swift`, `token-catalog.swift`, `layer.swift`; modify `theme.swift`, `palette.swift`, `motion.swift`, `elevation.swift`, `fluid.swift`, `page-grid.swift`, `size-ladder.swift`), plus `app/native/tests/transcriber-tests/token-tier-tests.swift` and the new `app/native/tests/transcriber-tests/token-catalog-tests.swift`
- Nobody else adds a role after step 1; requests go to this builder

### Step 2: Checker (one builder, test files only)

Widen the scope to every drawing file, add the rules of `spec.md` with one planted mistake each, add the `token-exempt` marker handling, and write the raised baseline counts once.

- Exclusive files: `app/native/tests/transcriber-tests/design-system-convention-tests.swift`, `app/native/tests/transcriber-tests/design-system-baseline.tsv`
- Check: every planted mistake is caught by its rule

### Step 3: Documents (one builder, beside step 4)

Teach the writer to emit the units, `$description` and `$deprecated`, the `DESIGN.md` tables between markers and the HTML swatches from the catalog, twice with no difference. Write the colour ledger prose, the state-layer choice and the "Pick a token" table by hand around the generated blocks. `styles/mapping.md` does not change.

- Exclusive files: `app/native/tests/transcriber-tests/design-token-export-tests.swift`, `app/native/tests/transcriber-tests/design-token-role-tests.swift`, `app/design-system/DESIGN.md`, `app/design-system/tokens/tokens.json`, `app/design-system/design-system.html`, `app/design-system/README.md`

### Step 4: Lanes A to F (six builders at most, side by side)

Each lane replaces its raw values with roles, then points its local values at steps, in two commits. The lane list of step 0 is the border: a file stands in exactly one lane. Precedence when the patterns below overlap: a named file wins over a folder; `floating-*`, `notch-*`, `recording-island*` and `computer-use-*` win over the design-system folders; step 0 resolves the rest once, in writing, before any lane starts.

| Lane | Files (starting patterns; step 0 fixes the list) |
|---|---|
| A | `floating-indicator-controller.swift` only: the largest single file (38 hex hits of its own kinds on `1cdc578bc`) |
| B | `notch-*`, `floating-meeting-*`, `recording-island*`, `computer-use-*`, `dictation-indicator*`, `recording-indicator*` outside the design-system tier folders, the accessibility permission guide, `meeting-notification-controller.swift`, `dictionary-suggestion-prompt-controller.swift` |
| C | `design-system/atoms/`, `design-system/molecules/`, `design-system/organisms/`, `control-styles.swift`, except the files lane B owns by pattern (`notch-instruction.swift` and its kind) |
| D | `meetings-*`, `meeting-*` except lane B, `calendar-*`, the day and today pages; `meetings-view.swift` whole, never split |
| E | `settings-*`, `models-*`, `shortcuts-*`, `onboarding-*`, `about-*`, `dashboard-*`, sidebar pages |
| F | `chat-*`, `notes-*`, `templates-*`, `insights-*`, `people-*`, `dictionary-*`, `search-*`, `terminal-*`, the export and print files, and the rest |

- Exclusive files per lane: its list of step 0, and nothing else. Lanes never touch `design-system/tokens/`, the baseline TSV, `tokens.json`, `DESIGN.md` or the checker tests
- A script may replace `lineWidth: 1` with the hairline role; on floating surfaces it is `TranscriberTheme.fixed.hairline`
- Check per lane: counts fall, no pixel changes against the start set, the old-to-new value table stands in the record for timing, hover, layer and window states

### Step 5: Join (one builder)

Merge the lanes in lane order, settle the one-file collisions the merges show, write the baseline TSV again, and run the full gate and the full picture run.

- Exclusive files: `app/native/tests/transcriber-tests/design-system-baseline.tsv` (again), merge commits

### Step 6: Visible corrections (one builder, one commit per correction)

- The call strip to `warningText` (`design-system/organisms/call-notice.swift`), the dictionary strip to the neutral accent (`dictionary-suggestion-prompt-controller.swift`), the four blue roles and `progressColorHex` removed as REQ-009 says; files: those two controllers, `meeting-notification-controller.swift`, `palette.swift`, `theme.swift`, the export test expectations
- The floating-surface contrast refresh and the `models-view.swift` motion replacement (REQ-013); files: the floating surfaces of lanes A and B that hold a copied `cgColor`, `models-view.swift`
- The odd sizes as their own task: before and after pictures first, no code until the operator's yes, then one commit per answered site; files: the sites step 0 listed (`menu-panel.swift`, the icon 15 files, `floating-indicator-controller.swift`, `meeting-recorder-view.swift`, and any corner 5 or 10 site the joins added)
- Check per correction: before and after pictures judged by a reviewer who did not build them

### Step 7: Close (one builder)

Remove the deprecated aliases and every dead role with its grep proof, delete the baseline TSV and its loader at zero, and delete the plain allowlist once `.transcriberBare` carries the sites.

- Exclusive files: `design-system/tokens/` again, `design-system-convention-tests.swift`, `design-system-baseline.tsv` (delete), every late caller the compiler names

The ordered tasks and their state stand in `tasks.md`.
<!-- /ANCHOR:phases -->

---

<!-- ANCHOR:testing -->
## 5. TESTING STRATEGY

| Test Type | Scope | Tools |
|---|---|---|
| Unit | Step families, catalog, generated blocks, markers, planted mistakes | `token-catalog-tests.swift`, `design-token-role-tests.swift`, `design-token-export-tests.swift`, `design-system-convention-tests.swift`, `token-tier-tests.swift` |
| Unit | Zoom, widths, performance | `size-ladder-tests.swift`, the width sweeps of touched suites, `performance-budget-tests.swift` |
| Regression | Every page suite of the joined pages | The full gate on the joined head |
| Visual | Picture identity | `screenshot-reference-render-tests.swift` with `TRANSCRIBER_SCREENSHOT_RENDER=1`, split by `TRANSCRIBER_SCREENSHOT_PART`; the manifest of `1cdc578bc` holds 408 pictures, 405 stable and 3 moving |
| Visual | The corrections | Before and after pairs in the run the record names |
| Manual | The two strips, a floating surface under Increase Contrast, keys and VoiceOver | The operator, last |
<!-- /ANCHOR:testing -->

---

<!-- ANCHOR:dependencies -->
## 6. DEPENDENCIES

| Dependency | Type | Status | Impact if Blocked |
|---|---|---|---|
| Page phases `001` to `031` (build items) | Internal | In Progress | Step 0 would measure a branch, and the lanes would fight the joins |
| `033-component-pages` | Internal | Planned | None on this phase; it waits for `032` |
| Packet `144-resizable-panels` | Internal | Planned | None; the divider is not a token |

### Order against the other phases

After every page build, before the one full test, before 033. The designer phases after 033 read the same catalog and are not part of this packet's loop.
<!-- /ANCHOR:dependencies -->

---

<!-- ANCHOR:rollback -->
## 7. ROLLBACK PLAN

- **Trigger**: a picture moves outside step 6, a role carries the wrong meaning, or a step is scaled twice.
- **Procedure**: revert the one step or lane commit. Step 1 only adds, so it reverts whole. A lane reverts as its lane. Step 6 reverts per correction. Removed audio-style losses do not exist here: step 7 removals are put back by reverting their commit, and the compiler names any caller that breaks.
<!-- /ANCHOR:rollback -->

---

<!-- ANCHOR:phase-deps -->
## L2: PHASE DEPENDENCIES

```
Setup ──► Implementation ──► Verification
```

| Phase | Depends On | Blocks |
|---|---|---|
| Setup | Page phase builds `001` to `031` | Implementation |
| Implementation | Setup | Verification |
| Verification | Implementation | Close (phase 033, then the full test) |
<!-- /ANCHOR:phase-deps -->

---
