---
title: "Feature Specification: Close the holes in the token system and finish the raw values file by file"
description: "One plain step scale, four thin families, one Swift catalog and one checker scope; lanes replace the raw values with identical pictures, then the named visible corrections land on their own."
trigger_phrases:
  - "token system"
  - "phase 32 token system"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Close the holes in the token system and finish the raw values file by file

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, after every page phase and before the one full test |
| **Status** | Planned |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 32 of 33 |
| **Predecessor** | 031-audio-cleanup-and-automatic-summary |
| **Successor** | 033-component-pages |
| **Handoff Criteria** | No unexplained raw value draws, every picture is the start picture apart from the named visible corrections, and the token names stand settled for phase 033 |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 32** of the Build the approved page layouts specification.

**Scope Boundary**: The token system of the app (`design-system/tokens/`, the export, `app/design-system/DESIGN.md` and the convention suite) and every raw value outside it that draws. No page changes its layout, its words or what a click does. The two countdown strips and the odd sizes of the operator decisions are the only visible changes, and the odd sizes wait for a yes after their before and after pictures.

**Dependencies**:
- Every page phase `001` to `031`: their `build` items in `../loop.md` must pass, so step 0 measures and draws the joined app, not a branch
- Phase `033-component-pages` waits for this phase, because the token names settle here first

**Deliverables**:
- A plain step scale and the thin families (strokes, state opacities, AppKit motion, layers)
- One Swift catalog that writes `tokens.json`, the `DESIGN.md` tables and the HTML swatches
- One checker scope with the new rules, brought to zero unexplained raw values
- Lanes A to F, one owner per file, with pictures identical to the start pictures
- The visible corrections: two countdown strips with a meaning, then the odd sizes after a yes
- Closed renames and dead tokens removed, names settled for phase 033
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

Asked on 2026-12-26 how the app gets one token system, the operator answered "Yes, plan it (Recommended)": keep the system, close its holes, own phase after the page joins and before the full test. Asked whether the blue countdown bars become neutral, the operator answered "Give proper meaning or picknfitting color". Asked whether sizes just outside the scale move to the nearest step, the operator answered "Yes, show me first (Recommended)".

### Problem Statement
The three tiers, the Swift source, the JSON export and the ratchet are sound. The holes are that the checker skips the floating surfaces, whole kinds of raw values are checked nowhere, a named constant is an open exit, `DESIGN.md` does not name most tokens, and one new colour role touches ten files because four lists are kept by hand. On the joined head the ratchet is also out of step: page joins added plain buttons and other hits that no baseline row allows (Measured Behavior).

### Purpose
Every value that draws comes from one named token with one meaning, a designer or a builder finds that token in one catalog, and the checker proves no raw value draws without a reason. No picture changes except the corrections the operator already decided or approves from pictures.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

Run from the repository root at `1cdc578bc` (branch `layout-032`), the head this packet was written on. The token plan behind this phase was measured on older commits (`7b509d01d`, `e9cace36a`); where it differs, these numbers stand and step 0 measures again on the joined head.

```text
$ git rev-parse --short HEAD
1cdc578bc

$ awk -F'\t' 'NR>1{n++; s[$7]++} END{print n " pictures,", s["stable"] " stable,", s["moving"] " moving"}' app/assets/screenshots/manifest.tsv
408 pictures, 405 stable, 3 moving
```

The convention claim, measured with the checker itself: the scope (`exemptPrefixes`, `scannedDespitePrefix`, `designSystemTierPrefixes`), the patterns (`rules`) and the per-file counts of `DesignSystemConventionTests` in `app/native/tests/transcriber-tests/design-system-convention-tests.swift` against `app/native/tests/transcriber-tests/design-system-baseline.tsv`. The suite also carries the look-alike, allowlist, double-scale and focus tests, which step 0 runs whole.

```text
$ swift test --package-path app/native --filter DesignSystemConventionTests
Test run with 24 tests in 1 suite failed after 135.031 seconds with 11 issues.
DESIGN-SYSTEM-CONVENTION plain: current=44 baseline=33
DESIGN-SYSTEM-CONVENTION duration: current=6 baseline=4
DESIGN-SYSTEM-CONVENTION spacing: current=1 baseline=0
DESIGN-SYSTEM-CONVENTION scaledTwice: current=1 baseline=0
DESIGN-SYSTEM-CONVENTION raw_totals=barePoints=1 controlHeight=7 cornerConstant=17 divider=4 duration=6 floatingLiveToken=8 focusRing=5 freeFont=16 freeRem=62 opacity=8 plain=44 prefixedRem=3 radiusArgument=3 scaledTwice=1 shadow=2 shorthandColor=3 spacing=1
31 baseline findings stand over their rows, among them freeRem in 13 files with no row
(agent-terminal-screen 4, chat-popover-chrome 5, chat-source-pane 7, dictation-feed-row 8 and nine more),
freeFont in models-view.swift (1) and barePoints in meeting-templates-blocks-view.swift (1).

plain     current=44 baseline=33   11 sites in 7 files have no baseline row:
          design-system/molecules/choice-chip.swift (1), design-system/molecules/setup-steps.swift (1),
          dictionary-review-view.swift (1), dictionary-word-detail-view.swift (1), models-view.swift (2),
          person-card-view.swift (3), person-details-view.swift (3)
duration  current=6 baseline=4     2 sites have no baseline row:
          meeting-recorder-view.swift:375 (.easeOut(duration: 0.16)),
          shortcuts-view.swift:1514 (.easeInOut(duration: 0.55).repeatForever)
prefixedRem current=3 baseline=2   meeting-templates-blocks-view.swift:640 (rem(-5)) has no row
focusRing   current=5 baseline=4 rows (the TSV header still says 5):
          meeting-templates-blocks-view.swift:1455 is the new site
controlHeight current=7 baseline=5 chat-popover-chrome.swift:897 (rem(28)),
          meeting-chat-view.swift:576 (minHeight: rem(36)) have no row
cornerConstant current=17 baseline=18 models-view.swift:4771 (scoreSegmentCorner = 2) has no row,
          and other files fell, so the total is below the baseline while the file still fails
opacity   current=8 baseline=11 (below the baseline, no failure from this rule)
```

So the claim stands and is worse than the plan's copy (38 plain buttons, one duration): the suite itself fails on this head with 44 plain buttons, two unlisted durations, one site each under `prefixedRem`, `focusRing`, `controlHeight` and `cornerConstant`, `spacing` and `scaledTwice` at 1 against 0 (both in `chat-source-pane.swift`), and `freeRem`, `freeFont` and `barePoints` findings in the extended rules, 31 findings in all. The ratchet fails per file, so a file with no row starts at zero. Step 0 corrects the rows to today's truth; it does not lower the bar, it records the joined pages.

```text
$ grep -rn 'cornerRadius:' app/native/sources/native-app --include='*.swift' (outside design-system/tokens/, phosphor data excluded)
corner steps in theme.swift:147-154 are 1, 4, 6, 8, 8, 12, 16, 20; glyph steps in theme.swift:171-175 are 10, 14, 16, 20, 32
named corner constants outside tokens/: popUpCorner = 7 (design-system/organisms/menu-panel.swift:1387) is the only 5/7/10 corner found; no cornerRadius literal 5, 7 or 10 stands outside tokens/
icon size 15 constants: list-row.swift iconBoxSide and setupStatusGlyphSize, toolbar-tabs.swift iconSize,
  action-panel.swift iconColumnWidth, meetings-today-overview.swift disclosureIconBox,
  activity-list-components.swift iconSide, floating-indicator-controller.swift:2541 (let iconW = 15)
times 0.16 / 0.18: floating-indicator-controller.swift:1493, 1625, 1734, 3335 and meeting-recorder-view.swift:375
```

```text
$ grep -rn 'progressBlueHex\|suggestionProgressBar\|suggestionProgressHex\|suggestionProgress\b' app/native/sources/native-app --include='*.swift'
design-system/tokens/palette.swift:61  static let progressBlueHex = 0x3D8FFF
design-system/tokens/theme.swift:492  static let suggestionProgressHex = TranscriberPalette.progressBlueHex
design-system/tokens/theme.swift:493  static let suggestionProgress = Color(hex: suggestionProgressHex)
design-system/tokens/theme.swift:799  static var suggestionProgressBar: NSColor (the 0.24/0.56/1.0 floats of the same blue)
dictionary-suggestion-prompt-controller.swift:318  progressLayer.backgroundColor = TranscriberTheme.suggestionProgressBar.cgColor

$ grep -rn 'progressColorHex' app/native/sources app/native/tests --include='*.swift'
meeting-notification-controller.swift:811  var progressColorHex: Int = TranscriberTheme.infoHex (MeetingNotificationCardPreview)
screenshot-reference-render-tests.swift:5538  the only writer; previewCard (meeting-notification-controller.swift:418) never reads the field: nothing draws it today

$ sed -n '338,344p' design-system/organisms/call-notice.swift
.fill(model.isFinal ? TranscriberTheme.warningText : TranscriberTheme.info)
```

```text
$ grep -rn 'cardGap' app/native/sources/native-app/design-system/tokens/*.swift
tokens/fluid.swift:48     static let cardGap = TranscriberFluidLength(minimum: 12, share: 0.027, maximum: 16)
tokens/page-grid.swift:33 static let cardGap: CGFloat = 16
(+ InsightsPageMetrics.cardGap = spacing12 in insights-view.swift:56; one caller of the fluid one: insights-ranking-view.swift:333)

$ python3 -c "import json; d=json.load(open('app/design-system/tokens/tokens.json')); print(d['Metrics']['spacing']['spacing12'])"
{'$type': 'number', '$value': 12}

$ grep -rln 'import SwiftUI\|import AppKit\|QuartzCore\|cgColor' app/native/sources/native-app (count of files)
360 drawing files; 644 Swift files in all; the main-window scan leaves out 27 paths, 11 of them in the floating scope
(dead roles with no caller outside tokens/ today: joinAction, onSuccess, chatScrim, cornerXL, chartCardHeight;
 listAsh has 32 uses, listIron 6 theme uses; models-view.swift holds 8 `withAnimation {` with no motion role)
```
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- Step 0 start line: re-measure on the joined head, correct the ratchet rows, write the lane list (one owner per file), draw the start pictures twice
- Step 1 foundation in the tokens folder: `TranscriberStep`, the stroke, opacity, AppKit motion, layer and window level families, the elevation layer form, `NSColor.role(...)`, `ExportPageMetrics`, and the one Swift catalog with the old names as deprecated aliases
- Step 2 checker: one scope for every drawing file, the new rules, reasons beside the line (`token-exempt`), the raised baseline written once
- Step 3 documents: the writer makes `tokens.json` (with `dimension` and `duration` units, `$description`, `$deprecated`), the `DESIGN.md` tables and the HTML swatches from the catalog; the colour ledger prose and the short "Pick a token" table in `DESIGN.md`
- Step 4 lanes A to F: raw values to roles, then local values to steps, two commits per lane, pictures identical
- Step 5 join: merge the lanes, write the baseline again, full gate and full picture run
- Step 6 visible corrections: the decided countdown meanings, the floating-surface contrast refresh and the `models-view` motion replacement, each with before and after pictures; the odd sizes as their own gated task
- Step 7 close: aliases, dead tokens and the baseline file removed; only markers with a reason remain

### Out of Scope
- A JSON source, Style Dictionary or any other generator tool: Swift stays the source and `tokens.json` stays an export
- A light appearance, a theme layer, an environment object for the theme, SwiftLint or a SwiftSyntax parser
- A global component tier: the third tier stays the `Metrics` enum beside its component
- New type roles, tokens for service times, and a mass rename: only `listAsh` to `textLabel`, `listIron` to `surfaceMark` and the fluid `cardGap` to `fluidCardGap` are renamed
- The ring in place of a filled dot for a meeting still to come: not asked yet (it is asked with a picture of Calendar, outside this phase); the dark ink on the chosen day already stands
- A visual change hidden in a lane, and any odd-size change before the operator's yes
- The hand-written role table in `app/design-system/styles/mapping.md`, which stays as the independent check on colour values
- Phase 033's component pages, which name the tokens this phase settles

### What changes for the person
- Nothing in steps 0 to 5: every picture is the start picture, at 100 and 150 percent and with Increase Contrast on
- The call countdown strip turns amber (`warningText`) instead of blue; in the final second the title still turns amber, as now. Blue stays for agent activity and an available update
- The dictionary suggestion strip closes in the neutral accent instead of blue
- Floating surfaces follow a contrast change while they stand (step 6), and motion from `TranscriberMotion.run` honours Reduce Motion
- Odd sizes move only where the operator says yes to their before and after pictures: corners 5, 7 and 10 to the nearest corner step, icon 15 to a glyph step, times 0.16 and 0.18 to a motion value. A snap without a yes is reverted
- Warm Sand stays `#E8C9A0`; a coming meeting never differs from a done one by hue alone, which the ledger records and no value change here makes true or false

### The step scale and the tiers

Three tiers stay. Tier 1 is plain: `TranscriberPalette` and the new `TranscriberStep` in `design-system/tokens/step.swift`, plain points that are never scaled. Tier 2 is role: `TranscriberTheme`, `TranscriberMotion`, `TranscriberElevation` and the size enums. Tier 3 is the component's own `Metrics` beside the component. A component metric may read `TranscriberStep`, never the palette; the theme scales a step exactly once (`rem(TranscriberStep.space12)`), so no length is scaled twice. The opacity steps `opacityFaint` to `opacityHeavy` become plain tier in the step file.

Naming: family, then use, then state (`textSecondary`, `accentTintHover`, `strokeStrong`). A role says what it is for, never how it looks; a step may carry its number. One name has one meaning in the whole app. The Swift name and the last part of the JSON name are the same.

A local length points to a step only when the value is equal and the kind is the same (a panel 32 wide is not `space32`). A shared role is made only when two or more components must change together. A length that belongs to one part stays local, with one sentence on what it fits.

### The families

| Family | Stands after this phase |
|---|---|
| Strokes | `hairline` stays 1 at every zoom; `strokeMedium` 1.5 and `strokeStrong` 2 join it |
| Opacity | Paired roles stay the way feature code speaks; the steps become plain tier; roles join for the live wash and the upcoming wash (today `liveTintAlpha` = `upcomingTintAlpha` = 0.08 in `event-card.swift:80-84` and `calendar-page-view.swift:1101-1103`) and for the floating plate alphas that stand today (`floatingBarFillAlpha`, `floatingPillStrokeAlpha` in `theme.swift`) |
| State layers | `stateOverlayHover` 0.06 and `stateOverlayPressed` 0.11 stay; `DESIGN.md` writes the choice: opaque rows use `backgroundHover`, filled or coloured faces use the overlay |
| Motion | The five chrome values stay; an AppKit form joins (`TranscriberMotion.run(_:_:)`, plus `pulse` and `spin` for loops); `withAnimation { }` without a curve in `models-view.swift` (8 sites) goes through `TranscriberMotion.perform`, which honours Reduce Motion (step 6) |
| Elevation and layers | The elevation forms stay and gain a layer form for the loose `shadowRadius` uses; `TranscriberLayer` joins (`raised` 1, `cover` 2, `panel` 100, `toast` 101, every other z literal the lanes meet goes on the step 1 request list, not in a lane) and `TranscriberWindowLevel` joins (`floating`, `guide`, `status`, `menu`, `veil`, `notice`, values read from the window levels the code sets today) |
| Type and icons | No new type role and no new icon step in steps 1 to 5; the matching `font(size:)` calls move to their role, and icon 15 is decided only in the odd-size task |
| Print | A local `ExportPageMetrics` owns the exporter lengths; paper is not the screen |

`NSColor.role(_:opacity:)` is the AppKit form of a role. A `cgColor` is a copy and does not follow Increase Contrast by itself; the refresh when `TranscriberTheme.contrast` changes is step 6 work, with its own before and after pictures under Increase Contrast.

### One catalog and the documents

One Swift catalog (`design-system/tokens/token-catalog.swift`) is the only list: `TranscriberTokenEntry` with name, family, value, meaning, and optional never-for and replaced-by, over every token `tokens.json` exports today plus the new families. The existing writer (`TRANSCRIBER_WRITE_TOKENS=1`, `DesignTokenExportTests`) writes `tokens.json`, the `DESIGN.md` tables between markers and the HTML swatches in one run. Four checks close the loop: every token declared in the tokens folder is in the catalog; the generated blocks are byte-equal; every token name in backticks in the `DESIGN.md` prose exists (a list of other code names in the test prevents false alarms); every entry has a meaning and at least one caller. `app/design-system/DESIGN.md` (the canonical file; `app/DESIGN.md` only points to it) gains a short "Pick a token" table at the top and the colour ledger below; people write the prose, the test writes the tables. Lengths export as `dimension` with `px`, times as `duration` with `s`; opacities, shares and scales stay `number`; shadow and type stay separate values.

### The checker

The Swift suite grows; no SwiftLint joins. The scope is every file under `app/native/sources/native-app/` that imports SwiftUI, AppKit or QuartzCore or uses `cgColor`, with no exemption by file name prefix. Three places keep their own rules: `design-system/tokens/` owns the values, `overlay-artwork/` and the presets in `overlay-theme.swift` are pictures and theme data, and a colour from a user's calendar is data. Comments are stripped before counting; the floating scope keeps its extra rule against live zoom tokens; one planted mistake per rule stands in the suite.

| Rule | Catches |
|---|---|
| `hex` | `0x` colour or `"#RRGGBB"` outside the palette and theme data |
| `systemColor` | `NSColor.white`, `Color.primary`, `.fill(.white)` in every scope |
| `strokeWidth` | A number in `lineWidth:`, `.lineWidth =`, `.borderWidth =` (zero allowed) |
| `alpha` | A number in `.opacity(`, `withAlphaComponent(`, `alpha:`, `alphaValue`, `shadowOpacity` |
| `localOpacity` | A constant named opacity, alpha, tint or wash that holds a number |
| `motion` | A number in a curve, `context.duration`, `animation.duration`, and `withAnimation {` without a motion role |
| `fontCall` | `NSFont.systemFont`, and `font(size:)` whose size and weight equal a role |
| `layer` | A number in `zIndex`, or `level =` without a layer role |
| `layerShadow` | `shadowRadius` and its family outside the elevation helper |
| `stepValue` | A local gap, corner or text size that equals a step but writes the number |
| `deadToken` | A role without a caller |
| `deprecated` | A use of an old name |

An exception stands beside the line: `// token-exempt(alpha): <reason of at least five words>`. The test fails on an unknown rule name, a short reason, or a marker that covers no hit, and prints the full list each run. A whole file is exempt only in the test itself, with a reason.

Baseline to zero, in this order: correct the present rows (step 0); turn the new rules on and write their counts once (step 2, one named commit); the lanes lower the counts and never edit the TSV; the joiner writes the TSV again (step 5); at zero the TSV and its loader go (step 7) and only markers remain. The 33 allowed plain buttons become one shared `.transcriberBare` style that draws the same and carries one focus rule, so that allowlist can go too. "Zero" means no unexplained raw value; an exception list with reasons may remain.

### Colour meaning

The interface is neutral; hue marks a state, never a control or decoration. One hue has one meaning outside charts. Hue never works alone: a word, a shape or an icon says it too. At most one status hue stands in a row; live beats warning, warning beats upcoming. Chart hues say "another series" and stay in charts, badges and the storage bar. A new hue needs a new state that lasts, a line in the ledger and a distance check; a user's calendar colour appears only as a dot.

| Hue | Verdict |
|---|---|
| Coral | Good. Live and destructive share it, so the word or icon decides |
| Amber | Good. Work in progress and warnings share it |
| Green | Good. Done, and a switch that is on |
| Blue `#56C2FF` (`infoBlueHex`) | Agent activity and an available update, and inside charts. The storage group (`local-storage-usage-view.swift:18`) and the note text colour are judged in this phase and written in the ledger |
| Blue `#3D8FFF` (`progressBlueHex`) | Goes. It serves the dictionary suggestion strip only |
| Teal, violet, rose, lime | Inside charts and badges only. The note colour named `violet` draws the neutral accent today (`notes-block-editor.swift:1257`); the ledger says so |
| Claude coral | Inside that logo only |
| Sand `#E8C9A0` (`sandHex`) | Kept at its value. Its edge, word or shape carries the message, never its hue alone |

### The countdown strips, decided

| Strip | From | To |
|---|---|---|
| Call countdown (`design-system/organisms/call-notice.swift:340`) | `info` blue, `warningText` in the final second | `warningText` amber at every point, the title still amber in the final second as now |
| Dictionary suggestion (`dictionary-suggestion-prompt-controller.swift:318`) | `suggestionProgressBar` (the `#3D8FFF` floats) | The neutral accent, `TranscriberTheme.accent` through `NSColor.role` |
| `MeetingNotificationCardPreview.progressColorHex` | Set by the screenshot preview, read by nothing | Removed if step 6 still finds no reader (grep proof in the record); `previewCard` keeps drawing from the model |
| Roles of the blue | `progressBlueHex`, `suggestionProgressHex`, `suggestionProgress`, `suggestionProgressBar` | All four go in step 6 once no reader stands; the export drops `progressBlue` with them |

### The odd sizes, gated

Corners 5, 7 and 10, icon 15, times 0.16 and 0.18 seconds. Step 0 lists every site of these values outside `design-system/tokens/` and `overlay-artwork/` on the joined head (on `1cdc578bc`: corner 7 in `menu-panel.swift:1387`, the icon 15 constants of Measured Behavior, the 0.16 and 0.18 sites in `floating-indicator-controller.swift` and `meeting-recorder-view.swift:375`; corners 5 and 10 have no site today and may appear by the join). The odd-size task draws before and after pictures for each site found, the operator answers, and only the approved snaps stay. A corner snaps to the nearest corner step (5 to 4 or 6 as the picture shows, 7 to 6 or 8, 10 to 8 or 12), icon 15 to `glyphSmall` 14 or `glyphMedium` 16, a time to the nearest motion value the catalog names. Other off-scale values step 0 finds stay local with their reason; they are not in the operator's list.

### Steps and lanes

The steps are in `plan.md`, one owner per file. Step 0 writes the final lane list in `implementation-summary.md`: every drawing file the new checker counts, exactly one lane each, starting from the patterns in `plan.md`. A large shared file (`meetings-view.swift` and its kind) is never split between lanes. Lanes never touch the tokens folder, the baseline TSV, `tokens.json` or `DESIGN.md`; a lane that misses a role writes it on a request list and the step 1 builder adds it for all lanes. Two commits per lane: raw values to roles first, then local values to steps. Equal value is not enough: the role must have the right meaning, or the lane uses a marker or asks.

### Decisions of the planner

- Swift stays the source and `tokens.json` stays an export. Reason: the tokens hold behaviour (zoom, contrast, fluid lengths, derived accents), there is one platform, and the compiler finds a wrong name at once.
- No global component tier. Reason: component tokens play a smaller role than semantic ones in every system compared, and 113 components would add hundreds of names nobody shares. The third tier is the component's `Metrics`.
- No removal of all local lengths. Reason: "used everywhere" means shared decisions are shared; a panel width that belongs to one part stays local with its sentence.
- The hand-written table in `styles/mapping.md` stays. Reason: it is the one independent check on colour values; if everything were generated, a typing mistake would travel everywhere unseen.
- The ring for a coming meeting is not built here. Reason: the operator has not been asked yet; sand keeps its value and its present shapes.
- The storage group blue and the note text colour are judged, not silently kept or changed. Reason: the decision keeps blue for agent activity and an update, and names these two for judgement in this phase; the verdict stands in the ledger with its reason, and a change beyond the countdown strips needs its own before and after picture.
- Pictures that move between the two start runs are not proof. Reason: a picture that differs from itself cannot prove another picture identical; the three moving pictures of the manifest are looked at by eye and listed.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/native-app/design-system/tokens/step.swift` | Create | `TranscriberStep`, plain points and the plain opacity steps |
| `app/native/sources/native-app/design-system/tokens/token-catalog.swift` | Create | The one catalog every export reads |
| `app/native/sources/native-app/design-system/tokens/layer.swift` | Create | `TranscriberLayer` and `TranscriberWindowLevel` |
| `app/native/sources/native-app/design-system/tokens/theme.swift` | Modify | New families and roles, `NSColor.role(...)`, deprecated aliases, then their removal |
| `app/native/sources/native-app/design-system/tokens/palette.swift` | Modify | `progressBlueHex` goes with the countdown fix (step 6) |
| `app/native/sources/native-app/design-system/tokens/motion.swift` | Modify | AppKit `run`, `pulse`, `spin` forms |
| `app/native/sources/native-app/design-system/tokens/elevation.swift` | Modify | The layer form |
| `app/native/sources/native-app/design-system/tokens/fluid.swift` | Modify | `cardGap` renamed `fluidCardGap` |
| `app/native/sources/native-app/design-system/tokens/page-grid.swift` | Modify | Read by the step and catalog work; `cardGap` here keeps its name and meaning |
| `app/native/sources/native-app/design-system/tokens/size-ladder.swift` | Modify | Reads `TranscriberStep` where a step stands today as a number |
| `app/native/sources/native-app/floating-indicator-controller.swift` | Modify | Lane A only, then the step 6 contrast refresh |
| `app/native/sources/native-app/design-system/organisms/call-notice.swift` | Modify | The strip turns `warningText` (step 6) |
| `app/native/sources/native-app/dictionary-suggestion-prompt-controller.swift` | Modify | The strip takes the neutral accent (step 6) |
| `app/native/sources/native-app/meeting-notification-controller.swift` | Modify | `progressColorHex` goes if still unread (step 6) |
| `app/native/tests/transcriber-tests/design-system-convention-tests.swift` | Modify | One scope, the new rules, markers, planted mistakes, the bare style allowlist |
| `app/native/tests/transcriber-tests/design-system-baseline.tsv` | Modify then Delete | Corrected in step 0, raised in step 2, rewritten in step 5, deleted at zero |
| `app/native/tests/transcriber-tests/design-token-export-tests.swift` | Modify | The writer: units, descriptions, `DESIGN.md` tables, HTML swatches |
| `app/native/tests/transcriber-tests/design-token-role-tests.swift` | Modify | Catalog checks: declared, meaning, caller, deprecated |
| `app/native/tests/transcriber-tests/token-tier-tests.swift` | Modify | Tier rules for `TranscriberStep` |
| `app/native/tests/transcriber-tests/token-catalog-tests.swift` | Create | Catalog, generated-block and marker checks |
| `app/design-system/DESIGN.md` | Modify | Generated token tables between markers, the colour ledger, "Pick a token" |
| `app/design-system/tokens/tokens.json` | Modify | Generated export with units and descriptions |
| `app/design-system/design-system.html` | Modify | Generated swatches |
| `app/design-system/README.md` | Modify | Its token section follows `DESIGN.md` and the catalog |
| Every drawing file in a lane | Modify | Lanes A to F, listed in `plan.md` and fixed by step 0 |
| `app/changelog/` | Modify | The pending entry |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/native-app/design-system/tokens/theme.swift
app/native/sources/native-app/design-system/tokens/palette.swift
app/native/sources/native-app/design-system/tokens/motion.swift
app/native/sources/native-app/design-system/tokens/token-catalog.swift
app/native/sources/native-app/floating-indicator-controller.swift
app/native/sources/native-app/design-system/organisms/call-notice.swift
app/native/sources/native-app/dictionary-suggestion-prompt-controller.swift
app/native/tests/transcriber-tests/design-system-baseline.tsv
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-001 | Step 0 stands on the joined head: every count of Measured Behavior is re-measured, the ratchet rows and the plain allowlist reasons are corrected to today's truth so the suite passes without lowering a rule, the lane list assigns every counted drawing file to exactly one lane, and the start pictures are drawn twice with the differing pictures listed and looked at. | `swift test --package-path app/native --filter DesignSystemConventionTests` prints `issues 0` after the row repair, and the lane list and the two equal picture sets stand in `implementation-summary.md` |
| REQ-002 | `TranscriberStep` holds plain, never scaled, points and the plain opacity steps. The theme scales a step once; a component metric reads `TranscriberStep`, never the palette; no length is scaled twice. | `swift test --package-path app/native --filter TranscriberTokenTierTests` and `--filter DesignSystemConventionTests` (doubleScale and scaledTwice at zero) print `issues 0` |
| REQ-003 | The thin families stand with the values of the scope table: `strokeMedium` and `strokeStrong` beside an unscaled `hairline` 1; the opacity plain steps and the live wash, upcoming wash and floating plate roles; `TranscriberMotion.run` with `pulse` and `spin`; the elevation layer form; `TranscriberLayer` and `TranscriberWindowLevel`; `NSColor.role(...)`; `ExportPageMetrics`. No new type role and no new icon step. | `--filter TokenCatalog` and `--filter DesignTokenRoleTests` print `issues 0`, values read from the catalog |
| REQ-004 | One Swift catalog lists every token: each entry has a name, family, value and meaning, and a caller. The writer regenerates `tokens.json` (dimension and duration units, `$description`, `$deprecated`), the `DESIGN.md` tables between markers and the HTML swatches from it, twice with no difference. A planted fake name in the prose fails, a declared token missing from the catalog fails, and `styles/mapping.md` is unchanged. | `TRANSCRIBER_WRITE_TOKENS=1 swift test --package-path app/native --filter DesignTokenExportTests` run twice leaves `git status --porcelain` empty for the three outputs, and `--filter DesignTokenExportTests` prints `issues 0` |
| REQ-005 | The checker reads every drawing file in one scope with no file-name exemption, its own rules for the tokens folder, the overlay artwork and calendar colours, comments stripped, one planted mistake per rule of the scope table caught, and `token-exempt` markers valid (known rule, reason of five words or more, covering a hit). | `--filter DesignSystemConventionTests` prints `issues 0` and prints the marker list |
| REQ-006 | The baseline goes to zero: the lanes lower every count without editing the TSV, the joiner writes it again, and at zero the TSV and its loader are deleted. The plain buttons draw through one shared `.transcriberBare` style with one focus rule and the allowlist is gone. Only markers with a reason excuse a raw value. | `--filter DesignSystemConventionTests` prints `issues 0` with every rule count at 0 and no `design-system-baseline.tsv` in the tree |
| REQ-007 | Pictures stay identical. After every step the full set is compared with the start set: 0 differing pixels outside the step 6 list, at 100 and 150 percent and with Increase Contrast. `TRANSCRIBER_SCREENSHOT_PART` splits the run and the gate never runs beside a render. Timing, hover, layer and window order states that pictures miss carry a table of old and new values per line. | `TRANSCRIBER_SCREENSHOT_RENDER=1 swift test --package-path app/native --filter ScreenshotReferenceRenderTests` twice, start and after, and the compare report in `implementation-summary.md` shows 0 differing pixels outside step 6 |
| REQ-008 | The lanes keep their borders: one owner per file from the step 0 list, two commits per lane (raw values to roles, then local values to steps), no lane touches the tokens folder, the TSV, `tokens.json` or `DESIGN.md`, a large shared file is never split, and a missing role goes to the step 1 builder through the request list. | The join check in `implementation-summary.md`: every lane commit's files stand inside its lane, and `git log` shows the two commits per lane |
| REQ-009 | The countdown blues end as decided: the call strip fills with `warningText` at every point and its title still turns amber in the final second; the dictionary strip fills with the neutral accent; `progressBlueHex`, `suggestionProgressHex`, `suggestionProgress` and `suggestionProgressBar` no longer stand; `MeetingNotificationCardPreview.progressColorHex` is removed when step 6 finds no reader, with the grep proof in the record. Blue `info` still means agent activity, an update and charts. | `grep -rn '3D8FFF\|progressBlueHex\|suggestionProgress' app/native/sources/native-app` prints no match outside the record of the removal, and the notification and suggestion suites print `issues 0` |
| REQ-010 | The odd sizes wait: before and after pictures stand for every site step 0 lists of corners 5, 7 and 10, icon 15 and times 0.16 and 0.18; the operator's answer is quoted in the record before any snap stays; a snap without a yes is reverted, and no other off-scale value moves in this task. | The before and after pictures and the quoted answer stand in `implementation-summary.md`; `grep -rn 'duration: 0.16\|duration: 0.18' app/native/sources/native-app/meeting-recorder-view.swift app/native/sources/native-app/floating-indicator-controller.swift` matches only sites the answer kept or reverted |
| REQ-011 | The names close: `textLabel` and `surfaceMark` are the only names for what `listAsh` and `listIron` meant, `fluidCardGap` is the only name of the fluid card gap, the deprecated aliases are gone, and every role without a caller is removed with its grep proof or kept with a caller found (the `cornerXL` card either reads it at the same 20 or the role goes). | `--filter DesignSystemConventionTests` (deadToken and deprecated at zero) prints `issues 0` and `grep -rn 'listAsh\|listIron' app/native/sources/native-app` prints no match outside `tokens/` history in the record |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Check that can be run |
|---|---|---|
| REQ-012 | The colour ledger stands in the `DESIGN.md` prose with the six rules and the verdict per hue of the scope table. Every remaining `info` blue use outside charts, agent activity and updates (the storage group, the note text colour) is inventoried with its verdict and reason; a change there carries before and after pictures in step 6. Sand keeps `#E8C9A0` and no shape of a coming meeting changes. | `grep -rn 'TranscriberTheme.info\b' app/native/sources/native-app/local-storage-usage-view.swift app/native/sources/native-app/notes-block-editor.swift` and the ledger rows in `app/design-system/DESIGN.md` agree, and `grep -n 'E8C9A0' app/native/sources/native-app/design-system/tokens/palette.swift` still matches |
| REQ-013 | Step 6 behaviour: floating surfaces refresh a `cgColor` when the contrast setting changes, and the eight `withAnimation {` in `models-view.swift` go through `TranscriberMotion.perform` so Reduce Motion is honoured. Default pictures stay the start pictures; the difference shows only under Increase Contrast or Reduce Motion, with before and after pictures for each. | `--filter MeetingNotificationController` (or the floating surface suites the step names) and a Reduce Motion test in the motion suite print `issues 0`, with the pairs in the record |
| REQ-014 | Zoom and width hold: every new role follows `rem` once, floating surfaces keep actual size through `TranscriberTheme.fixed`, and nothing is cut or overlaps from the smallest window to 1920 points at 100, 150 and 200 percent. | `--filter SizeLadderTests` and the width sweeps of the touched suites print `issues 0`; `floatingLiveToken` stands at 0 |
| REQ-015 | No control changes its keys, name, value or state in steps 0 to 5; step 6 changes only the two strips' colours and the contrast and motion following of REQ-013. | The accessibility expectations of the touched suites print `issues 0`, then the operator tries keys and VoiceOver on the floating surfaces and the two strips |
| REQ-016 | No search, scroll or resize step is slower than before this phase. | `swift test --package-path app/native --filter PerformanceBudgetTests` prints `issues 0`, with numbers before and after in the record |
| REQ-017 | The step 6 pairs are drawn at one size with the same invented content, laid beside each other and judged by a reviewer who did not build them: both strips, every odd-size site, one floating surface under Increase Contrast before and after. | The pairs stand in the run folder the record names, and the review of `../scripts/drawing-check.py check 032` covers them |
| REQ-018 | Documents say what was built and nothing more: `app/design-system/DESIGN.md`, `app/design-system/README.md`, the token pages of the catalog and `app/changelog/`. The hand-written `styles/mapping.md` is unchanged. | `python3 scripts/checks/convention_check.py app`, `check_catalog_anchors.py` and `check_playbook_scenarios.py` print no violation and `git diff --stat` shows no `styles/mapping.md` |
| REQ-019 | Blocks the phase: this phase has no approved drawing of its own (`../mockups/drawings.json` carries an empty list with a reason, as phase 001). Each token is checked in the pages and pictures that draw with it: the start pictures of REQ-007 and the step 6 pairs of REQ-017, judged by a reviewer who did not build them, and the operator sees the odd-size pairs and answers. | `python3 ../scripts/drawing-check.py check 032` prints `RESULT: PASSED` |
| REQ-020 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |

> Acceptance criteria for these requirements live in `acceptance-criteria.md`,
> which is the document that decides whether this packet may close.
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Every picture after the lanes is its start picture, apart from the two strips, the contrast refresh and the answered odd sizes.
- **SC-002**: The checker counts zero unexplained raw values in every drawing file, floating surfaces included.
- **SC-003**: Phase 033 can name every token from the catalog of this phase without a second list.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | A lane picks a role with the right number and the wrong meaning | High | Meaning before value in the lane rules, a marker or a question instead of a guess, picture identity per lane |
| Risk | A step is scaled twice through a theme role | High | `TranscriberStep` is plain and only the theme scales it; the double-scale rules stand from step 1 |
| Risk | The widened checker floods the lanes with false alarms | Medium | One planted mistake per rule in step 2 before any lane starts; fix the rule, never the count |
| Risk | Two lanes need the same new role | Medium | Lanes add no role; the step 1 builder adds it once from the request list |
| Risk | A `cgColor` copy stops following Increase Contrast | Medium | Step 6 refresh with before and after pictures under Increase Contrast; default pictures unchanged |
| Risk | A late branch uses a removed alias or dead token | Low | Removal is the last step; the compiler names every late use |
| Dependency | Every page phase build | High | Step 0 starts only after the last page build passes; its counts are the joined head's |
| Dependency | Phase 033 | Medium | Its token tables read this catalog; it starts after `verify.sh 032 build` passes |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: The checker runs in the suite the gate already runs; no build step gains a generator beyond the token writer the tests already ran.

### Security

- **NFR-S01**: The export holds values and meanings only, no meeting content; nothing leaves the Mac.

### Reliability

- **NFR-R01**: A step that changes a picture outside its list is reverted as one commit; the start pictures of step 0 are the way back for every lane.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- A picture that moves between the two start runs (three in the manifest) is listed, looked at by eye, and never used as proof.
- A hover, layer or window order state that no picture shows: the lane writes the old and new value per line in the record.
- A user's calendar colour is data and passes as a dot; it is never replaced by a role.
- The exporter prints on paper: its lengths stay local in `ExportPageMetrics` and never read screen steps.
- A role whose only caller is a test or a screenshot preview: the caller is found in step 0 or the role is dead for `deadToken`.
- Corners 5 and 10 have no site on `1cdc578bc`; if the joins add none, the odd-size task records that and carries the sites that stand.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 24/25 | The whole drawing surface, in lanes |
| Risk | 20/25 | A wrong role changes meaning with the right number |
| Research | 10/20 | The plan and its re-measurement stand above |
| **Total** | **54/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

- None for steps 0 to 5 and the countdown strips: the operator decided them on 2026-12-26. The odd sizes are the open question by design: before and after pictures are shown and the answer decides which snaps stay (REQ-010). The ring for a coming meeting is not asked in this phase.
<!-- /ANCHOR:questions -->

---
