---
title: "Skilled Transcriber App Design System"
description: "The app style reference: token tiers, type scale, spacing, radii, motion including the bklit chart motion, component tiers, the shared search highlight, the dark theme rules and the review contract every lane follows."
trigger_phrases:
  - "app design system"
  - "design system rules"
  - "bklit chart motion"
  - "shared search highlight"
  - "design system review"
importance_tier: "important"
contextType: "reference"
version: 1.0.0.0
---

# Skilled Transcriber App Design System

This is the canonical style reference for the app in `app/`. Every lane and every screen reads it before changing a shared component, a token or a surface. `app/DESIGN.md` is the discoverable pointer at the app root. The token export lives in `tokens/tokens.json`, the component manifest in `components.json`, the component index in `README.md` and the visual catalogue in `design-system.html`.

---

## Pick a token

Start here. Find the need first and then take the one token named beside it. The tables in section 2a carry the value and the meaning of each token. If two rows could fit a need, take the row whose Not for column does not rule yours out.

| Need | Pick | Not for |
| --- | --- | --- |
| The page behind the columns | `backgroundBase` | Raised cards |
| A well sunk into the page | `backgroundDeep` | The page |
| A raised card or panel | `backgroundRaised` | The page |
| A plain row under the pointer | `backgroundHover` | Filled faces |
| The plate of a selected row | `surfaceSelected` | Selected text |
| The edge of a card or button | `surfaceBorder` | Edges that must read at 3 to 1 |
| The edge of a field or check box | `borderStrong` | Card edges |
| A hairline between panes or rows | `listHairline` | Control edges |
| Names, tasks, values, rows and button words | `textPrimary` | What you may skip |
| Words a person reads or an icon that acts | `textRow` | Names and values |
| Quiet words such as times and hints | `textTertiary` | A second dimming |
| An unchosen choice or a tab at rest | `textLabel` | Chosen ones |
| The bar of a joined choice group | `backgroundRaised` | A button on its own |
| The fill of a main button | `surfaceMark` | Words |
| A selection mark, check box or progress fill | `accent` | Button faces |
| Words on an accent mark | `onAccent` | Neutral surfaces |
| A link, a sort or the focus ring | `accentText` | Fills |
| A live meeting or recording | `recording` | Plain controls and decoration |
| Work still running | `transcribing` | Done states |
| Done, connected or a switch on | `success` | Live states |
| Agent activity or an update in waiting | `info` | Countdown strips |
| A meeting still to come | `upcoming` | Buttons, links and drop targets |
| Danger words or errors | `destructiveText` | Live marks |
| Warning words | `warningText` | Agent activity |
| Space between two parts | `spacing12` | A panel width |
| The roundness of a button | `cornerButton` | Cards |
| The roundness of a card | `cornerCard` | Panels |
| The height of a regular button | `controlHeight` | Compact rows |
| An icon in a menu or row | `glyphSmall` | Headers |
| The shadow of a floating card (elevation) | `floating` | Menus and panels |
| How fast a control answers | `feedbackDuration` | Page changes |

---

## Colour ledger

Colour is rare on screen. Most of the interface is neutral. A hue appears only where it names a state, and a word, a shape or an icon says the same state beside it. This ledger gives every hue its one meaning outside charts. A hue with no row here has no place on a screen.

1. The interface is neutral. Hue marks a state and never a control or decoration.
2. One hue has one meaning outside charts.
3. Hue never works alone. A word, a shape or an icon says it too.
4. At most one status hue stands in a row. Live beats warning and warning beats upcoming.
5. Chart hues say another series. They stay inside charts, badges and the storage bar.
6. A new hue needs a lasting state, a row here and a distance check against the hues that stand. A colour from a person's own calendar appears only as a dot. In force on the Calendar page: on that page alone, the calendar's hue also tints an event block and its all day bar at the `eventTint` strengths, with a bar at the block's left.

| Hue | Meaning | Never for |
| --- | --- | --- |
| Coral `#FF6363` through `recording` | Live now and destructive marks. The word or icon beside it decides which one it is | Plain controls, links and decoration |
| Amber `#FFC531` | Transcribing, processing and warnings | Live and done states |
| Green `#59D499` through `success` | Done, connected, installed, a switch that is on and the one answer that keeps what was made | Live states and a solid button fill |
| Blue `#56C2FF` through `info` | Agent activity on screen and an available update. Inside charts it also marks one series among others | Countdown strips, plain controls and decoration |
| Sand `#E8C9A0` through `upcoming` | A meeting still to come | Buttons, links and drop targets |
| Progress blue `#3D8FFF` | No meaning stands. The dictionary suggestion strip takes the neutral `accent` instead | Any screen |
| Teal, violet, rose and lime | Another series inside a chart or a badge | Status outside charts and badges |
| Claude coral `#D97757` | The Claude sign in mark | Any other mark |

Blue earned its row by being loose. It marked agent activity, an available update, a storage group, a note ink and two countdown strips, so it meant nothing in particular. The countdown strips now carry a meaning of their own. The call strip takes `warningText` at every point. The dictionary suggestion strip takes the neutral `accent`. Blue keeps agent activity, an available update and one chart series. A blue that means five things means none of them.

Two uses stay inside their own places. In the storage bar the downloaded models group takes `info` as its series mark, beside its glyph and its label, and the database group takes the neutral `storageDatabase`. In the notes editor a colour name picks the ink for words a person writes. The blue ink draws `info` and the violet ink draws the neutral `accentText`. The name picks an ink there and no state rides on it.

Sand stays at `#E8C9A0` for a meeting still to come. It sits close to amber and close to the neutral text steps, so at reading size it looks like warm text. In a tiny dot or a thin line its hue alone is weak. Its edge, its word and its shape carry the message. For a reader who cannot see red, sand and the success green look the same, so a coming meeting and a done meeting never differ by hue alone. The wash over a chip face is faint at any size and the edge around the chip carries the meaning there.

---

## 1. DARK THEME RULES

Skilled Transcriber is Dark only. One appearance, one palette, one set of semantic roles. There is no Light, Follow System or Ultra Dark appearance and no cloud, account, sharing or sync flow in the design system. Everything stays on this Mac.

- A surface reads semantic `TranscriberTheme` roles, never a raw hex value or a `Color` literal.
- The background ladder is deep, base, raised, hover, then the interactive surfaces `surfacePrimary` and `surfaceSelected`. Hairline rules split panes and rows, list borders trace controls and cards.
- Plain controls carry no hue. Coral is reserved for live and destructive marks, amber for transcribing, processing and warnings, green for success, an on switch and the positive button, blue for on-screen agent activity and an available update, sand for a meeting that is still to come. A drop target is no meaning of its own, so it takes the neutral accent outline.
- Two inks carry a fixed task. White, `textPrimary`, is for names, tasks, values, rows and button labels. `textRow` is for text a person reads and for icons that act.
- Gray, `textTertiary`, is for what a person may skip and for a disabled or done thing. `textLabel` is an unchosen choice or a tab at rest. `textPlaceholder` reuses the tertiary step.
- `textSelection` is the plate behind selected text and never an ink. `chartTrack` is the empty length of a meter or a bar.
- Edges have three strengths, each with one job: `borderStrong` for a text field or check box at 3:1, `surfaceBorder` for a button, closed trigger, key cap or card, and `listHairline` for a table or pane rule. `listBorder` stays for a disabled control edge and non-control tracks. With the macOS Increase Contrast setting on, `surfaceBorder` and `listBorder` draw as `borderStrong`, `listHairline` draws as `surfaceBorder` and the selection plate gains a 1 point `textRow` outline. A render host forces the setting through `TranscriberTheme.contrast.forced`.
- Meaning never rests on hue alone. Icon, word or shape carries the same state beside the colour.
- Every local size is a `rem` length or a named metric. `rem` scales lengths with the window zoom and never scales hairlines, opacities, durations, counts or weights.
- The window zoom is the operator's step times the fluid scale of the main window: 0.90 at 1000 points wide and narrower, 1.00 from 1440 to 1920 and 1.12 at 5120 and wider, with straight lines between, in steps of 0.02. This replaces the earlier rule that controls and text never follow the width. The menu and the stored preference hold the step alone, window minimums take the step alone and the scale alone never takes text under 11 points. [Fluid scale](guides/sizes-and-zoom/fluid-lengths.md#fluid-scale) has the whole rule.
- A length is scaled once. A `static let` metric is in plain points and needs `rem`. A `static var` built on `rem` or a theme token is already scaled, so it never goes back into `rem`, and it never becomes the size of `TranscriberTheme.font(size:)`, which scales too. Text takes a type role. A size stays only where no role fits, unscaled, with its reason in a comment. The `doubleScale` rule of the convention tests counts both faults per file.

---

## 2. TOKEN TIERS

The design system has three tiers and the dependency runs one way only: palette to semantic theme to local metrics.

1. **Primitives** in `TranscriberPalette` hold the raw values, each named once. `tokens.json` publishes them as the Primitives collection.
2. **Roles** in `TranscriberTheme` name what each primitive means, such as `backgroundRaised`, `textRow`, `accentText`, `destructiveText`, `searchHighlight` and the chart roles. A role reads a palette primitive and never carries a number of its own. `tokens.json` publishes them as the Roles collection, aliasing the primitive where it is opaque and resolving the value where it is translucent or derived.
3. **Metrics** in `TranscriberMetrics`, `TranscriberListMetrics` and each component's own `Tokens` or `Metrics` enum hold the spacing, corner, control and layout sizes. `tokens.json` publishes theme lengths as the Metrics collection.

`TranscriberTokenCatalog` in `design-system/tokens/token-catalog.swift` is the one list of tokens, with the meaning of each token beside its value. `DesignTokenExportTests` builds `tokens.json`, the token tables in section 2a and the HTML swatches in `design-system.html` from that catalog and fails when a committed file differs. It prints the regenerate command, `TRANSCRIBER_WRITE_TOKENS=1 swift test --package-path app/native --filter DesignTokenExportTests`. Change the catalog first, run the writer and commit the publications in the same change. `TranscriberTokenTierTests` proves every semantic role resolves to a palette primitive. `TranscriberModeStyleTests` holds the role map in `styles/mapping.md` equal to the theme. A lane never hides a number in an unscanned helper or an exemption. A new value is a theme role or a component metric with its manifest entry and token export.

### Hover and pressed washes

Most rows and controls sit on opaque faces. Under the pointer they take `backgroundHover`. A filled or coloured face cannot take that wash without muddying its fill, so it takes a neutral overlay at `stateOverlayHover` and while pressed at `stateOverlayPressed`. One pair of steps serves every filled face, so feedback looks even across buttons and tints. The values stand in the opacity table in section 2a.

### Type scale

Inter is the app-wide family. Headings stay at medium weight and let size do the work.

Text comes in four sizes: 11, 13, 16 and 20 points. A role names its size and weight.

| Size | Roles |
| --- | --- |
| 20 | `title1` medium, `title2` medium, `title2Semibold` semibold |
| 16 | `title3` medium, `title3Semibold` semibold, `paneTitle` semibold, `reading` regular |
| 13 | `headline` semibold, `sectionHeading` semibold, `body` regular, `bodyMedium` medium, `callout` regular, `calloutMedium` medium, `calloutSemibold` semibold, `caption` regular, `captionMedium` medium, `captionSemibold` semibold, `inlineCode` monospaced |
| 11 | `metadata` medium, `metadataMonospaced` medium monospaced, `metadataRegular` regular |

### Spacing, radii and lengths

- Spacing scale: 2 for stacked lines inside a control, then 4, 6, 8, 12, 16, 20, 24, 32. The shared tier components also draw off-scale steps through `spacing3` 3, `spacing5` 5, `spacing9` 9, `spacing10` 10 and `spacing14` 14, so no component keeps a raw spacing literal.
- Markdown answer rhythm: `markdownBlockSpacing` 6, `markdownBlankHeight` 4 and `markdownHeadingTop1` through `markdownHeadingTop6` 16, 14, 12, 10, 8, 6, exported under the markdown metrics group and supplied to `TranscriberMarkdownResponse` through `TranscriberChatTheme`.
- Each part has a corner token of its own name. `cornerButton`, `cornerClose`, `cornerGroup`, `cornerTrigger`, `cornerMenu` and `cornerField` are 8. `cornerMenuRow`, `cornerTab`, `cornerNavRow`, `cornerTag`, `cornerBadge`, `cornerUtility`, `cornerSelectedRow` and `cornerEventBlock` are 6. `cornerCard`, `cornerTable` and `cornerBubble` are 12, a card inside a card takes `cornerCardNested` 8. `cornerDialog`, `cornerDatePanel` and `cornerFloatingPanel` are 16. `cornerLink` and `cornerKeyCap` are 4, `cornerTagCount` is 3. No view writes a raw corner. An inner corner is never rounder than the one around it.
- Lengths and the zoom: a `static let` length is in plain points and goes through `rem(_:)` once. A `static var` length is scaled already and is used as it is. `font(size:)` takes a plain size. Scaling a length twice squares the zoom, and `scripts/checks/check_design_source.py` fails on it. A surface that keeps actual size sets `transcriberZoomExempt` and reads `TranscriberTheme.fixed`.
- Control sizes: `TranscriberControlSize` is the one size name of buttons, icon buttons, segmented controls, menu labels, pop-ups and fields. `compact` is 22 high with a 14 point glyph and 8 point sides, `regular` is 28 with 16 and 12, `large` is 36 with 20 and 14. A button label is `calloutSemibold`, 13 semibold, at every size. A button has the `cornerButton` corner. Sheet footers and dialogs use the same button in a bar of 50, 52, 56 or 60, and only the setup window has 32 point buttons. Hairline 1. Glyphs: micro 10 inside a chip or metadata mark, small 14, medium 16, large 20, display 32.
- Switch: 36 by 20 in every form, through plain `.controlSize(.small)`. `TranscriberTheme.controlSize` on a switch would scale it twice. The Privacy switch in the stats line stays 26 by 15.
- Segmented control: one joined bar, 28 high or 22 in a dense panel, or as high as the control beside it. The capture switch is the same bar with one button per mode. A name is never cut while the row has room.
- Tabs: one kind, underline tabs. Neighbouring tabs touch and the room between words is padding inside them. The first and last word stand on the content edge.
- Check box: the square `ZoomedCheckboxStyle` with a `borderStrong` edge, everywhere.
- Primary button: at most one primary action on a surface. It is solid `surfaceMark` gray with a `surfaceBorder` edge and `textPrimary` words. Secondary is `backgroundRaised` with that edge, tertiary has no fill or edge, destructive has a red edge. Positive has green words on a soft green tint with a green edge, only for the one answer in a question that keeps what was made, such as Save & Process. A loading button keeps its width and a disabled one fades as a whole. No button is white. A button without fill at an edge hangs its padding over that edge, so its content stands on the line. Find on the Settings form pages is the primary button, and on Models and Shortcuts the section's own action comes first with Find quiet. The empty Templates page draws New template as the primary button twice, as its board does, and in one column only the button of the invitation is primary. The empty groups of People and Dictionary draw bordered buttons.
- Save: bordered and dim until a valid change waits, then primary, the same in Templates, Dictionary, the calendar form and the chat inspector.
- Words and keys: the calendar row reads `Microsoft Graph setup` again, and `Restart app…` always shows. The People tree line runs through without a gap. The page keys follow the sidebar rows: Dictations Command-5, Insights Command-6 and Chat Command-7.
- The onboarding setup surface lengths beyond those scales (content column, checkbox, radio, download glyph, live dot, chip row and waveform) are theme roles in the `setup` Metrics group of `tokens.json`.
- Focus ring: `transcriberFocusRing(_:isFocused:placement:)` draws a `focusRingWidth` 2 pt `accentText` stroke. `outside` is the default and clears the control by a `focusRingGap` 2 pt dark gap. `outside` also serves a chip, a switch and a boxed field, so the coral edge of a wrong value stays visible under the ring. `inside` is only for a full-width row, a table cell, a tab or a tag. `TranscriberFocusModality` shows the custom ring only after keyboard navigation moved focus, starts in pointer modality, ignores typing in text fields and text editors, arms keyboard focus when Tab leaves either, and clears the ring on a pointer press, so buttons, tabs, switches, sliders, popup triggers and sidebar rows never keep a ring after a click.

### Changing the look with one value

Change the value at its one place and build. A screen never carries the number, so it follows.

| To change | Edit | What follows |
| --- | --- | --- |
| Spacing | The space steps in `tokens/step.swift` | The spacing roles and every padding and gap named from a step |
| Corner roundness | The corner steps | The corner roles and every named corner |
| Type size | The text steps | Every text role, on the pages, in chat and in the meeting page |
| Control height | `TranscriberControlSize.height` in `tokens/control-size.swift` | Buttons, fields, pop-ups and the rows that read a control height |
| Accent | The default accent in `tokens/theme.swift` | Selection marks, progress, the focus ring and links |
| Rule color | The list hairline value in `tokens/theme.swift` | Table and pane rules |

The rows of the sidebar, menus and lists stand on the control heights. The sidebar, a date field, the due date column and the title bar of a finished meeting hold words, so they grow with the text step. A control corner stops at half of the compact height, where a larger one breaks its edge. A size one part alone owns, such as a column or a panel width, stands under a name in that part and does not follow. A size several parts share for one meaning is in `TranscriberSharedSize`.

To see a change before making it, draw with `TRANSCRIBER_TOKEN_TRIAL=spacing=1.5` set, or the same for corner, type, control, accent or hairline. Spacing, corner and type multiply their steps, control adds points and the colors take six hex digits. Only a Debug build reads it.

### Page grid

`TranscriberPageGrid` in `design-system/tokens/page-grid.swift` holds the lines every page of the main window stands on, in plain points. The edge of the content then stays in place from page to page.

- Rows: the page bar 38 with its title inset 12, the path row under it, the actions row 36 and the search row 48.
- Edges: a 24 point `gutter` for cards and forms. The Settings panes, their results and their search head take the 20 point page bar inset instead, so the pane title and the cards share one edge. Templates and the meeting page take the fluid `pageGutter` instead, 16 up to a page of 400 points and 24 from 600. A list runs its plates to 6 points from the edge with its text on 16. The plates of a side list, as in Settings and Templates, stand 12 points in.
- Gaps: the first card 20 under the bar and 16 between two cards.
- Columns: a form 784 and the widest list, table or chart 1240, centred beyond that. A main list keeps at least 400. Only Meetings may go down to 320 between 760 and 903, On Meetings the preview keeps its place on a very wide page, and the rows stop at 1240, centred in the pane left beside it.
- Left lines: list plates at 6 and their text at 16, side list plates at 12. In the editable tables of People and Dictionary the heads and cells stand at 22 and the search glyph, figures and day heads at 16. Models and Shortcuts keep their text at 16.
- Row heights: list 36 and 44 with a second line, table 36, menu 32 and 46 with a description, settings 46 and 60, setup 64 (56 with four rows), notes 40 and sidebar 28 with a step of 29. Every row of the Folders tree is 32 points on one line.
- A row of two lines centres its badge, faces, time and control on the row. A settings row centres its control on label and description together. In the form it stands on the first line only from three text lines on. In a card it stands in the middle at every line count, with 8 points above and below its content and one 8 point padding at the top and bottom of the card. A notice centres its glyph and button on the first text line, and its one button stands at the right end of that line while the words keep 200 points.
- Times stand right aligned in a fixed column. The length of a finished recording reads 5s, 25m and 1h 05m, as folders add theirs up. A live clock, a player and a dictation read 00:05, 08:24 and 1:02:03.
- Headings: settings groups, list heads and day heads take `sectionHeading`. Models and Shortcuts use the prominent `TranscriberListSectionHeader` form with a hairline above every section but the first, and other lists keep their present heading look.
- Breakpoints: one column below 760 and Insights and Templates below 900. `isBelow(_:width:)` scales the breakpoint with the zoom, so a pane of 930 points at 150 percent counts as 620.

### Elevation

`transcriberElevation(_:)` is the one shadow of the chrome. `drag` is a card held by the pointer, `floating` a bubble, a sheet inside the window or a side panel, `overlay` a menu, a panel or a tour card, and `spotlight` the global search panel alone. Only the outline of a surface casts it: the modifier composes the surface before the shadow, so no button or word inside casts its own. Glows inside the overlay artwork are drawing and keep their own values. A window that hosts a floating panel keeps as much clear room around it as the `overlay` shadow reaches, blur and drop together, scaled as the shadow is (`TranscriberElevation.windowMargin`). Placement measures the panel, not its window. A tour card that no side of its spotlight holds widens, then caps its height and scrolls its words. It keeps 24 to the spotlight. The ring stands 4 outside its target and 4 inside the window.

### Status tones

`TranscriberStatusTone` names the state a badge, a notice or a status note reports: `accent`, `success`, `info`, `warning`, `destructive` and `neutral`. Every tone has one ink, fill and border strength, so an amber message never looks heavier than a red one. A label that only names something takes `neutral`.

### Triggers and button labels

- A control that opens a list wears one of the three faces of `transcriberTriggerChrome(_:)`. `field` is a value in a form at the regular height, `chip` a filter or view choice in a header or search row at the regular height of 28 (22 only inside a dense panel or row), with a 12 medium value in white, 10 point sides and a down caret 6 points after it, and `bare` a label in a table row whose border shows on hover, open and keyboard focus. An open trigger stays filled and, while enabled, draws a hairline edge in `borderStrong`, so it reads apart from a pressed one. A trigger drawn as a button reads as pressed with a `borderStrong` edge while its panel is open, and so does the chat model chip, which wears the bare face.
- The text of a button is `TranscriberButtonLabel`, which takes its side padding and type from the size of the button style. A font on or around the button does not reach it. A sheet button takes `TranscriberSheetActionLabel` and looks the same as a page button.
- A compact recovery action in the main window passes `extendsHitArea: true`, so its hit area is as high as a regular control while the drawn size stays. An icon button or a chip drawn lower than 24 takes clicks up to 24 high, with its drawn size unchanged. A compact button takes clicks 24 high, its drawn size unchanged.

---

### Menus, task chips, states and words

- A dropdown is as wide as its longest row with 16 points at each side, never a guess from letters. A submenu takes its own width. A name stops at 440 and a description wraps at 330. It starts 8 points under a filled or edged control and 0 under a clear one, above with the same distance, and a pop-up field opens under its field. Its caret turns up while open, its tick stands at the right and no row shows a Return key cap. A group caption and the back row read at the size of the rows, a filter field has a magnifying glass on the edge of the row icons, hairlines run from edge to edge, a chosen destructive row has a red plate and a key cap is gray with no fill.

Tags and set filters share one shape: 13 text in white, a `cornerTag` corner at the compact height, the cross inside the edge and "Add tag" beside the tags in the same shape. Tags wrap and none is hidden. A chip keeps its count in its own box and is gray while it is not chosen. The search window names its kinds once, as chips under the field once something is typed, and the button beside the field chooses the order only.
- The pointer is a hand over everything a click acts on, a text cursor over the whole of a field and the arrow elsewhere and on a disabled control. A cut text gives its whole words in the tooltip, before what the control explains.
- A list longer than its menu shows whole rows at rest, a 24 point fade and the line "More below", never half a row. The two columns of the slash inserter end their rows at different heights, so there the same fade and line lie over the end of the columns. A menu under a trigger stays inside its window: below if it fits, else above, else on the side with more room, its list cut to that room on whole rows with the 24 point fade and More below. A menu of a floating surface, or of a window too small for a list, takes the screen. The calendar of a date field keeps to its window where the window holds it beside the field. The caret of a pop-up field is 12.
- A menu drawn inside its page takes a side of its trigger when it fits there whole, below before above. Except the block menu and the slash menu, a panel that fits the window but neither side of its trigger moves along the window until whole, 12 from the edges and under the page bar, beside its trigger where the window holds it there and over it if it must. It is never wider than the window less 12 on both sides. It scrolls only where the page itself is too low for it.
- A context menu keeps 12 to the window edge. The block menu and the slash menu, whose trigger is a line of the note, never cover it: where they fit beside neither, they take the larger side and scroll.
- A table that does not fit narrows no column past its longest word, keeps each header whole where the room holds it and shares the rest by what each column's content still lacks, so a short column stops at its content. In a narrow pane's table a short column also gives the column of long text what it has above its longest word, its header wrapping if it must, before that column drops under 90 points. It scrolls sideways only when the words do not fit.
- A page list that the window cuts rests on whole rows, with a fade of 24 and More below, and keeps the system's scroll bar.
- A row of the Actions panel that states how its item stands, such as Interrupted, keeps that state's hue and is not dimmed.
- A list row draws nothing at its end where it has nothing to put there, so its words take that room. The last part of a path never shortens below its first three letters and the dots, and its glyph leaves before its name does. A tight row gives up its faces, then its folder word whole, and no word is cut to make room for them. A folder chip that left a row is still spoken by VoiceOver.
- A meeting row whose title would be cut beside its faces, while the preview names the people, first draws one face with the rest as a plus, then one circle, then no faces. Tight and crowded rows keep their own form.
- A failed recording stands folded until its caret is pressed, and the list keeps its day heading and one row.
- A disabled selectable card darkens its label, but the line that says why it is disabled keeps its red.
- A split button is one face with one hairline between its halves, which are square where they meet. Transcribe only wears the waveform of a meeting.
- Two date fields that share a width write their dates in one form. A crowded model chip cuts a long name between words, to its first word and its version.
- Task chips are one shared part. They take a line of their own when fewer than 200 points are left for the words, in notes, preview and Templates alike. A two line task centres its tick box and chips between the two lines, and three lines or more keep them on the first line.
- Empty, no results and error share one part and one placement, `transcriberEmptyPlacement()`: glyph, title, one sentence and button with the same gaps. The middle of the block stands at 45 percent of the free height, with at least 48 above it. Only a pane too low to show the whole block under those 48, such as under a banner at a large zoom, gives up room above, so the button stays in view. A page with an approved board keeps the place of that board and passes it as a value: Templates 29 percent, People 34, Insights in the middle under its heading. The Settings no-results block passes no centre value: it takes a 48 point top inset under the header through `SettingsWindowSearchMetrics.emptyStateTopInset` at `rem(48)` and aligns to the top.
- Loading: one 16 point spinner, one shimmer clock, skeleton rows of 36 and 44 and one 6 point progress bar that follows the zoom. A row with its own controls takes its padding and parts from that row, as the calendar account rows do.
- Recording: Stop is filled red only in the recording bar and elsewhere a coral glyph on the secondary plate. Paused is an amber word with standing grey dots and a standing clock. The recording row is low, with compact controls, and its wave draws what the meeting records: the louder of the microphone and the call audio. On two lines the recording bar's wave stands between Pause and Stop while it keeps its floor there, and else on the first line.
- Glyphs: the Meetings page is the speaking person, one meeting the waveform and one dictation the microphone. "Privacy mode", "Review access", "Try again", "Keep recording" and "Clear search" are the only forms of those words.

---

## 2a. TOKEN TABLES

The tables below come from the one catalog in `design-system/tokens/token-catalog.swift`. The writer in `DesignTokenExportTests` fills each table and compares the committed file byte for byte. Hand prose stands around the tables and no hand edits land between the markers. Change a value or a meaning in the catalog and run the regenerate command in section 2.

Values stand at actual size. Lengths carry px and times carry s. A row whose meaning names a replacement is deprecated, and its JSON carries the same note. The same name can stand in two tables. In the plain steps table it is an unscaled step and in its role table it is the scaled role that reads the step.

<!-- tokens:primitive:start -->
### Primitives

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `warmVoid` | #0B0908 | The window behind the columns, and the recessed wells set into a page. |  |
| `warmInk` | #0F0D0B | The page, and the sidebar column beside it behind the list hairline. |  |
| `warmObsidian` | #181513 | Raised surfaces: the action bar, panels, floating cards and input wells. |  |
| `warmHover` | #1C1916 | A hovered row. |  |
| `warmGraphite` | #201C19 | The chip, badge and secondary button fill. |  |
| `warmSelected` | #26221F | The selected row's plate. |  |
| `warmListHairline` | #24201E | The rule under a search bar, between columns and above a list's action bar. |  |
| `slate` | #2F3031 | Slate: a disabled control edge and non-control tracks. An enabled edge takes surfaceBorder, a field or check box borderStrong. |  |
| `iron` | #454647 | Iron: initials, a meeting's icon square and the label on a Mist fill. |  |
| `ash` | #9C9C9D | Ash: detail-pane labels and a compact switch's off knob. |  |
| `smoke` | #6A6B6C | Smoke: the storage usage bar's other-data category tag, kept at Raycast's value. |  |
| `liftedSmoke` | #8C8D8D | Smoke lifted to the lowest gray that keeps 4.5:1 on every surface. |  |
| `white` | #FFFFFF | Pure White: the primary text step. |  |
| `mist` | #E6E6E6 | Mist: a neutral action fill, link, focus and accent text. |  |
| `coral` | #FF6363 | Coral Pulse: live state, recording and destructive marks. |  |
| `amber` | #FFC531 | The Transcriber extension amber: transcribing, processing and warnings. |  |
| `successGreen` | #59D499 | Success Green: done, connected, installed and a switch that is on. |  |
| `infoBlue` | #56C2FF | Info Blue: agent activity on screen and an available update. |  |
| `sand` | #E8C9A0 | Warm Sand: a meeting that is still to come. |  |
| `claudeBrand` | #D97757 | The Claude brand coral of the Claude Code sign-in mark. |  |
| `voidBlack` | #000000 | Dark ink on a coral or green fill, and the camera housing black the notch surfaces continue. |  |
| `warmDarkInk` | #1A140D | Warm dark ink: the words and glyph on an amber or green notice fill. |  |
| `gripGray` | #696969 | Resting grip gray: the mic capsule of the shortcut pill at rest. |  |
| `deepTeal` | #1E5A55 | Deep Teal: the quiet first step of the chart heat ramp. |  |
| `midTeal` | #268A80 | Mid Teal: the middle step of the chart heat ramp. |  |
| `meadow` | #4CB987 | Meadow: the busy step of the chart heat ramp, under its Lime peak. |  |
| `teal` | #34B7A7 | Teal: the sixth categorical series. |  |
| `lime` | #C1E45A | Lime: the peak step of the chart heat ramp. |  |
| `violet` | #A48BFF | Violet: the fifth categorical series. |  |
| `rose` | #FF79C6 | Rose: the seventh categorical series, apart from the first six hues. |  |
| `paperGray` | #5F6163 | Paper gray: the gray text color of a note on a printed page. |  |
| `paperAmber` | #855600 | Paper amber: the amber text color of a note on a printed page. |  |
| `paperCoral` | #B42318 | Paper coral: the coral text color of a note on a printed page. |  |
| `paperGreen` | #1B6E3C | Paper green: the green text color of a note on a printed page. |  |
| `paperBlue` | #175CA8 | Paper blue: the blue text color of a note on a printed page. |  |
| `paperViolet` | #5B3FC4 | Paper violet: the violet text color of a note on a printed page. |  |
<!-- tokens:primitive:end -->

<!-- tokens:color:start -->
### Colour roles

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `backgroundDeep` | #0B0908 | The window behind the columns and the recessed wells set into a page. |  |
| `backgroundBase` | #0F0D0B | The page and the sidebar column beside it. |  |
| `backgroundRaised` | #181513 | Raised surfaces such as the action bar, panels, floating cards and input wells. |  |
| `backgroundHover` | #1C1916 | A row or control under the pointer. |  |
| `surfacePrimary` | #201C19 | The chip, badge and secondary button fill. |  |
| `surfaceSelected` | #26221F | The plate of a selected row and the fill of a primary button. |  |
| `surfaceBorder` | #FFFFFF at 0.19 | The hairline edge of a card or a divider. |  |
| `borderStrong` | #FFFFFF at 0.36 | The edge of a field or check box that must read at 3 to 1. |  |
| `listHairline` | #24201E | The rule under a search bar, between columns and above a list action bar. |  |
| `listBorder` | #2F3031 | The edge of a disabled control and the track of a part that is not a control. |  |
| `listIron` | #454647 | Initials, a meeting icon square and a label on a Mist fill. Deprecated. Use `surfaceMark` instead. |  |
| `textPrimary` | #FFFFFF | Primary text on every surface. |  |
| `textTertiary` | #8C8D8D | Tertiary text such as metadata and placeholder words. |  |
| `textPlaceholder` | #8C8D8D | The prompt inside an empty field. It is the tertiary step, so an empty field reads clearly dimmer than a typed value, and it keeps 4.5:1 on the field fill because a placeholder is often the only label a field shows. It adds no fourth text gray. |  |
| `textRow` | #E6E6E6 | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |  |
| `textSelection` | #454647 | The plate behind selected text. |  |
| `defaultAccent` | #E6E6E6 | The neutral Mist step. Selection marks, tints, links and search marks derive from it. |  |
| `accent` | #E6E6E6 | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |  |
| `toggleAccent` | #59D499 | The track of a switch that is on. Only `TranscriberSwitchStyle` draws it. |  |
| `onAccent` | #454647 | Text and glyphs drawn on an `accent` mark: Iron, or white when white contrasts more. |  |
| `accentText` | #E6E6E6 | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |  |
| `accentSubtle` | #E6E6E6 at 0.15 | An accent tint at rest behind controls and selection. |  |
| `searchHighlight` | #E6E6E6 at 0.21 | The tint behind a search match in result text. |  |
| `scrim` | #000000 at 0.3 | The dimming behind a sheet or panel that covers part of a page. |  |
| `topHighlight` | #FFFFFF at 0.07 | The light line along the top edge of a raised surface. |  |
| `recording` | #FF6363 | Live state, recording dots, waveforms and badges. | Plain controls and decoration. |
| `transcribing` | #FFC531 | Transcriber extension amber: transcribing and processing. |  |
| `success` | #59D499 | A finished, connected or installed state and a switch that is on. |  |
| `info` | #56C2FF | Agent activity on screen and an available update. | Countdown strips and plain controls. |
| `upcoming` | #E8C9A0 | A meeting that is still to come. | Buttons, links and drop targets. |
| `claudeBrand` | #D97757 | The Claude brand mark of the sign in button. |  |
| `storageDatabase` | #E6E6E6 | The database category of the storage usage bar. |  |
| `storageWaveformCache` | #9C9C9D | The waveform cache category of the storage usage bar. |  |
| `storageOther` | #6A6B6C | Every other category of the storage usage bar. |  |
| `hardwareBlack` | #000000 | The camera housing black the notch surfaces continue. |  |
| `recordingFill` | #FF6363 | Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads. |  |
| `onRecordingFill` | #000000 | Dark ink on a recording fill. |  |
| `destructiveText` | #FF6363 | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |  |
| `successText` | #59D499 | Success status labels, legible on cards and success tints. |  |
| `warningText` | #FFC531 | Warning labels and the call countdown strip. |  |
| `infoText` | #56C2FF | Blue words, such as a text color in a note. |  |
| `violetText` | #A48BFF | Violet words, such as a text color in a note. |  |
| `warningBorder` | #FFC531 at 0.3 | The edge of an amber status surface. |  |
| `chartGrid` | #24201E | Grid lines inside a chart frame. |  |
| `chartAxisLabel` | #9C9C9D | Axis labels of a chart. |  |
| `chartCrosshair` | #9C9C9D | The crosshair that follows the pointer in a chart. |  |
| `chartSeries` | #E6E6E6 | The neutral series colour of a chart. |  |
| `chartTrack` | #454647 | The empty length of a meter or a bar. Neutral, so it never reads as a heat step. |  |
| `chartSequential1` | #201C19 | The first step of the chart heat ramp, an empty graphite step. |  |
| `chartSequential2` | #1E5A55 | Step 2 of the chart heat ramp, low to high. |  |
| `chartSequential3` | #268A80 | Step 3 of the chart heat ramp, low to high. |  |
| `chartSequential4` | #4CB987 | Step 4 of the chart heat ramp, low to high. |  |
| `chartSequential5` | #C1E45A | Step 5 of the chart heat ramp, low to high. |  |
| `chartCategory1` | #56C2FF | The first categorical series of a chart breakdown, in blue. In the Meetings week strip and the older Calendar page it is the line of a meeting in the first top folder in side navigation order. |  |
| `chartCategory2` | #59D499 | Categorical series 2 of a chart breakdown, in green. In the Meetings week strip and the older Calendar page it is the line of a meeting in the second top folder in side navigation order. |  |
| `chartCategory3` | #FFC531 | Categorical series 3 of a chart breakdown, in amber. In the Meetings week strip and the older Calendar page it is the line of a meeting in the third top folder in side navigation order. |  |
| `chartCategory4` | #FF6363 | Categorical series 4 of a chart breakdown, in coral. Coral stands for the present moment only and never for a folder or a calendar. |  |
| `chartCategory5` | #A48BFF | Categorical series 5 of a chart breakdown, in violet. In the Meetings week strip and the older Calendar page it is the line of a meeting in the fourth top folder in side navigation order. |  |
| `chartCategory6` | #34B7A7 | Categorical series 6 of a chart breakdown, in teal. In the Meetings week strip and the older Calendar page it is the line of a meeting in the fifth top folder in side navigation order. |  |
| `chartCategory7` | #FF79C6 | Categorical series 7 of a chart breakdown, in rose. In the Meetings week strip and the older Calendar page it is the line of a meeting in the sixth top folder in side navigation order. The next top folder takes the first colour again. |  |
| `chartCategoryRest` | #6A6B6C | The folded rest of a categorical chart breakdown. In the Meetings week strip and the older Calendar page it is the line of a meeting with no folder. |  |
| `shadow` | #000000 | Full-strength black for shadow and scrim fills, drawn with the opacity roles. |  |
| `textLabel` | #9C9C9D | Labels in a detail pane and a keyboard list such as row times and section headers. | Long reading text. |
| `surfaceMark` | #454647 | Initials, an icon square and a label on a Mist fill. | Body text. |
| `printFooterInk` | #737373 | The grey ink of the exported-with label printed in the foot of a branded PDF page. |  |
| `dictationDivider` | #FFFFFF at 0.05 | The rule between a dictation text and its computer use trace in an open row: the system divider colour at the medium plain strength. |  |
<!-- tokens:color:end -->

<!-- tokens:opacity:start -->
### Opacities

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `surfaceBorderAlpha` | 0.19 | White at this strength for the surface border. |  |
| `borderStrongAlpha` | 0.36 | The edge of a field or checkbox, which must read at 3:1 on page and card surfaces. `surfaceBorder` is for dividers and cards. |  |
| `accentTintRest` | 0.15 | An accent tint at rest behind a control. |  |
| `accentTintHover` | 0.21 | An accent tint under the pointer. |  |
| `accentTintPressed` | 0.27 | An accent tint while pressed. |  |
| `stateOverlayHover` | 0.06 | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |  |
| `stateOverlayPressed` | 0.11 | A neutral overlay over a filled face while pressed. |  |
| `disabledGraphic` | 0.45 | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |  |
| `liveBorderAlpha` | 0.45 | The strength of the edge of a meeting, day or week block that is live now. |  |
| `scrimOpacity` | 0.3 | The one dimming behind a sheet or panel that covers part of a page. Global search and the feature tour keep a stronger one of their own, because they hold the whole window. |  |
| `topHighlightOpacity` | 0.07 | The white line along the top edge of a raised surface. |  |
| `statusFill` | 0.12 | The tint and the edge of every status surface: a badge, a notice or a status note. One strength for all of them, so the hue alone says how much a message matters. `TranscriberStatusTone` pairs them with the hue and its ink. |  |
| `statusBorder` | 0.3 | The edge strength of every status surface. |  |
| `warningTintRest` | 0.12 | The tint strength of an amber status surface. |  |
| `destructiveTintRest` | 0.1 | Red-tint opacities for destructive control rest, hover and pressed states. |  |
| `destructiveTintHover` | 0.13 | A red tint under the pointer. |  |
| `destructiveTintPressed` | 0.16 | A red tint while pressed. |  |
| `opacityFaint` | 0.05 | The faintest plain opacity step. |  |
| `opacitySubtle` | 0.1 | A subtle plain opacity step. |  |
| `opacityLight` | 0.2 | A light plain opacity step. |  |
| `opacityMedium` | 0.4 | A medium plain opacity step. |  |
| `opacityStrong` | 0.6 | A strong plain opacity step. |  |
| `opacityHeavy` | 0.8 | The heaviest plain opacity step. |  |
| `eventTint` | 0.26 | A calendar event block and all day bar, as a share of the calendar's hue over the page. |  |
| `eventTintPast` | 0.13 | The tint of a past event block, half of the event tint. |  |
| `eventTintActive` | 0.42 | The tint of a block that is being made or dragged. |  |
| `eventTintPending` | 0.08 | The tint of an invitation that is not answered yet. |  |
| `eventBarPast` | 0.6 | The strength of the bar at the left of a past event block. |  |
| `floatingPausedMarkAlpha` | 0.72 | The strength of the marks of a paused floating indicator. |  |
| `floatingPillStrokeAlpha` | 0.16 | The strength of the edge of the floating indicator pill. |  |
| `floatingBarFillAlpha` | 0.85 | The strength of the fill of a floating indicator bar. |  |
| `floatingShortcutPillAlpha` | 0.97 | The black fill of the shortcut pill beside the idle indicator. |  |
| `floatingSolidPillFillAlpha` | 0.92 | The fill strength of a solid floating pill: the cursor pill and the notice pills. |  |
| `floatingCursorEdgeAlpha` | 0.7 | The edge of the cursor pill while the agent acts on screen. |  |
| `floatingNoticeEdgeAlpha` | 0.24 | The white edge of a solid notice pill. |  |
| `floatingNoticeInkAlpha` | 0.95 | The warm dark ink of the words and glyph on an amber or green notice fill. |  |
| `floatingGlassTintHoverAlpha` | 0.72 | The glass tint of the loading pill, and of the idle pill under the pointer. |  |
| `floatingGlassTintRestAlpha` | 0.44 | The glass tint of the idle pill at rest. |  |
| `floatingPillTextAlpha` | 0.82 | The words on the loading pill and on the transcribing pill. |  |
| `floatingGripAlpha` | 0.82 | The resting grip gray of the shortcut pill mic capsule. |  |
| `floatingIdleMarkAlpha` | 0.75 | The idle prompt icon and words at rest. |  |
| `agentWashAlpha` | 0.16 | The wash of agent activity over an info fill, for the computer use cursor. |  |
| `notchEdgeAlpha` | 0.5 | The accent edge of the notch instruction panel under the camera. |  |
| `raisedOverMaterialAlpha` | 0.94 | The raised backdrop over the material of the floating transcript panel. |  |
| `unplayedBarAlpha` | 0.36 | The bars of the player waveform that have not played yet. |  |
| `previewBarAlpha` | 0.5 | The bars between the playhead and the pointer in the player waveform. |  |
| `hoverLineAlpha` | 0.5 | The line at the pointer over the player waveform. |  |
| `inactiveBarAlpha` | 0.5 | The bars of a speaker who is not the active one. |  |
| `promptPreviewWellAlpha` | 0.7 | The fill behind a code sample in the settings prompt preview. |  |
| `mutedAccentEdgeAlpha` | 0.35 | The accent edge of a muted detection app button while it is muted. |  |
| `dismissGlyphAlpha` | 0.86 | The glyph tint of the dismiss button on a floating panel. |  |
| `dismissFillAlpha` | 0.7 | The dark fill behind the glyph of the dismiss button on a floating panel. |  |
| `dismissEdgeAlpha` | 0.55 | The white edge of the dismiss button on a floating panel. |  |
| `loadingShimmerBandAlpha` | 0.12 | The band of the loading skeleton sweep over the text it stands for. |  |
| `expiredCodeCoverAlpha` | 0.9 | The raised cover over an expired pairing code, so it cannot look scannable. |  |
| `searchHighlightOpacity` | 0.21 | The strength of the tint behind a search match. |  |
| `liveWash` | 0.08 | The wash a meeting in progress takes over its fill. |  |
| `upcomingWash` | 0.08 | The wash a meeting still to come takes over its fill. |  |
| `todayRowWash` | 0.03 | The wash a today row takes over the page under its day cell and lanes. |  |
<!-- tokens:opacity:end -->

<!-- tokens:spacing:start -->
### Spacing

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `spacing2` | 2 px | A gap or inset of 2 points on the shared spacing scale. |  |
| `spacing3` | 3 px | A gap or inset of 3 points on the shared spacing scale. |  |
| `spacing4` | 4 px | A gap or inset of 4 points on the shared spacing scale. |  |
| `spacing5` | 5 px | A gap or inset of 5 points on the shared spacing scale. |  |
| `spacing6` | 6 px | A gap or inset of 6 points on the shared spacing scale. |  |
| `spacing8` | 8 px | A gap or inset of 8 points on the shared spacing scale. |  |
| `spacing9` | 9 px | A gap or inset of 9 points on the shared spacing scale. |  |
| `spacing10` | 10 px | A gap or inset of 10 points on the shared spacing scale. |  |
| `spacing12` | 12 px | A gap or inset of 12 points on the shared spacing scale. |  |
| `spacing14` | 14 px | A gap or inset of 14 points on the shared spacing scale. |  |
| `spacing16` | 16 px | A gap or inset of 16 points on the shared spacing scale. |  |
| `spacing20` | 20 px | A gap or inset of 20 points on the shared spacing scale. |  |
| `spacing24` | 24 px | A gap or inset of 24 points on the shared spacing scale. |  |
| `spacing32` | 32 px | A gap or inset of 32 points on the shared spacing scale. |  |
<!-- tokens:spacing:end -->

<!-- tokens:radius:start -->
### Corner radii

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `cornerButton` | 8 px | The corner of a button and a button with an icon. |  |
| `cornerLink` | 4 px | The corner of a text button and a time link. |  |
| `cornerUtility` | 6 px | The corner of a tool icon that stands alone. |  |
| `cornerField` | 8 px | The corner of a field and a text area. |  |
| `cornerClose` | 8 px | The corner of a close button. |  |
| `cornerGroup` | 8 px | The corner of the outer corners of a button group. |  |
| `cornerTrigger` | 8 px | The corner of a closed pop-up, menu trigger or chip that opens a list. |  |
| `cornerMenu` | 8 px | The corner of a menu and the command panel. |  |
| `cornerMenuRow` | 6 px | The corner of a row of a menu. |  |
| `cornerDatePanel` | 16 px | The corner of the date field panel. |  |
| `cornerTag` | 6 px | The corner of a tag and a filter chip. |  |
| `cornerTagCount` | 3 px | The corner of the count inside a chip. |  |
| `cornerBadge` | 6 px | The corner of a badge and the count in a tab. |  |
| `cornerKeyCap` | 4 px | The corner of a key cap. |  |
| `cornerCard` | 12 px | The corner of a card and a group of settings. |  |
| `cornerCardNested` | 8 px | The corner of a card inside another card. |  |
| `cornerTable` | 12 px | The corner of a table or list container. |  |
| `cornerSelectedRow` | 6 px | The corner of the plate of a selected row. |  |
| `cornerDialog` | 16 px | The corner of an own dialog and the search window. |  |
| `cornerFloatingPanel` | 16 px | The corner of a floating panel. |  |
| `cornerEventBlock` | 6 px | The corner of a meeting block of a week or calendar. |  |
| `cornerBubble` | 12 px | The corner of a chat bubble. |  |
| `cornerTab` | 6 px | The corner of the fill and focus ring of a tab. |  |
| `cornerNavRow` | 6 px | The corner of a side navigation row. |  |
| `cornerMicro` | 1 px | The smallest corner for a dash or a key cap mark. |  |
| `cornerTiny` | 4 px | A tiny corner for a small mark. |  |
| `cornerSmall` | 6 px | The corner of a button, chip or badge. |  |
| `cornerSelection` | 8 px | The corner of a selection plate in a list row. |  |
| `cornerMedium` | 8 px | The corner of a field or a row. |  |
| `cornerPanel` | 12 px | The corner of a panel. |  |
| `cornerLarge` | 16 px | The corner of a card. |  |
| `cornerXL` | 20 px | The largest card corner. |  |
<!-- tokens:radius:end -->

<!-- tokens:size:start -->
### Control and glyph sizes

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `controlHeight` | 28 px | The height of a regular control. |  |
| `compactControlHeight` | 22 px | The height of a compact control. |  |
| `largeControlHeight` | 36 px | The height of a large control. |  |
| `hairline` | 1 px | A one point rule at every zoom. |  |
| `focusRingWidth` | 2 px | The width of the shared keyboard focus ring. |  |
| `focusRingGap` | 2 px | The gap between a control and its focus ring. |  |
| `glyphMicro` | 10 px | A glyph inside a chip or a metadata mark. |  |
| `glyphSmall` | 14 px | A glyph in menus and rows. |  |
| `glyphMedium` | 16 px | A glyph in the sidebar and fields. |  |
| `glyphLarge` | 20 px | A glyph in headers and sheet titles. |  |
| `glyphDisplay` | 32 px | A glyph in an empty state. |  |
| `glyphAppIcon` | 18 px | The application icon of a dictation in a search result row, between the medium and large glyph steps. |  |
<!-- tokens:size:end -->

<!-- tokens:layout:start -->
### Page layout lengths

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `pageTop` | 8 px | Top padding for page content and the sidebar header. |  |
| `pageInset` | 24 px | The one side margin of cards and forms. |  |
| `readingWidth` | 720 px | The width of comfortable long form text. |  |
| `editorColumnMaxWidth` | 760 px | The widest an editing column grows beside a list. |  |
| `pageMaxWidth` | 960 px | The widest a narrow page grows. |  |
| `pageWideMaxWidth` | 1240 px | The widest a wide page grows. |  |
| `draftEditorMinimumHeight` | 320 px | The least height of the editable answer draft editor. |  |
| `draftSheetWidth` | 650 px | The width of the answer draft sheet content. |  |
<!-- tokens:layout:end -->

<!-- tokens:setup:start -->
### Setup lengths

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `setupContentWidth` | 604 px | The content width of the setup surface. |  |
| `setupContentTopPadding` | 40 px | The content top padding of the setup surface. |  |
| `setupCardVerticalPadding` | 14 px | The card vertical padding of the setup surface. |  |
| `setupCheckboxSize` | 15 px | The checkbox size of the setup surface. |  |
| `setupCheckboxCheckSize` | 13 px | The checkbox check size of the setup surface. |  |
| `setupCheckboxCorner` | 5 px | The checkbox corner of the setup surface. |  |
| `setupRadioSize` | 16 px | The radio size of the setup surface. |  |
| `setupRadioDotSize` | 6 px | The radio dot size of the setup surface. |  |
| `setupDownloadGlyphSize` | 18 px | The download glyph size of the setup surface. |  |
| `setupLiveDotSize` | 7 px | The live dot size of the setup surface. |  |
| `setupChipRowGap` | 10 px | The chip row gap of the setup surface. |  |
| `setupWaveformHeight` | 64 px | The waveform height of the setup surface. |  |
| `setupWaveformBarWidth` | 3 px | The waveform bar width of the setup surface. |  |
| `setupWaveformPitch` | 5 px | The waveform pitch of the setup surface. |  |
| `setupWaveformCorner` | 1.5 px | The waveform corner of the setup surface. |  |
| `setupWaveformMinHeight` | 3 px | The waveform min height of the setup surface. |  |
<!-- tokens:setup:end -->

<!-- tokens:chat:start -->
### Chat lengths

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `chatSidebarWidth` | 268 px | The width of the chat sidebar column. |  |
| `chatConversationMinimumWidth` | 420 px | The least width of the chat conversation column. |  |
| `chatInspectorWidth` | 300 px | The width of the chat inspector column. |  |
| `chatDockMinimumWidth` | 988 px | The narrowest window that holds the chat columns together. |  |
| `chatHistorySearchHeight` | 42 px | The height of the chat history search field. |  |
| `chatHistoryFooterHeight` | 36 px | The height of the chat history footer. |  |
| `chatComposerMinimumHeight` | 44 px | The least height of the chat composer. |  |
| `chatHeaderHeight` | 44 px | The height of the chat header. |  |
<!-- tokens:chat:end -->

<!-- tokens:markdown:start -->
### Markdown lengths

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `markdownBlockSpacing` | 6 px | The space between rendered Markdown blocks. |  |
| `markdownBlankHeight` | 4 px | The height of a blank line in rendered Markdown. |  |
| `markdownHeadingTop1` | 16 px | The space above a Markdown heading of level 1. |  |
| `markdownHeadingTop2` | 14 px | The space above a Markdown heading of level 2. |  |
| `markdownHeadingTop3` | 12 px | The space above a Markdown heading of level 3. |  |
| `markdownHeadingTop4` | 10 px | The space above a Markdown heading of level 4. |  |
| `markdownHeadingTop5` | 8 px | The space above a Markdown heading of level 5. |  |
| `markdownHeadingTop6` | 6 px | The space above a Markdown heading of level 6. |  |
<!-- tokens:markdown:end -->

<!-- tokens:ladder:start -->
### Row and avatar ladder

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `rowHeightSidebar` | 28 px | The row height sidebar size ladder step. |  |
| `rowHeightMenu` | 32 px | The row height menu size ladder step. |  |
| `rowHeightList` | 36 px | The row height list size ladder step. |  |
| `rowHeightTwoLine` | 44 px | The row height two line size ladder step. |  |
| `avatarChip` | 18 px | The avatar chip size ladder step. |  |
| `avatarRow` | 22 px | The avatar row size ladder step. |  |
| `avatarFace` | 24 px | The avatar face size ladder step. |  |
| `avatarCard` | 36 px | The avatar card size ladder step. |  |
<!-- tokens:ladder:end -->

<!-- tokens:fluid:start -->
### Fluid lengths

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `pageGutter` | 16 px to 24 px, share 0.04 | The side margin of a page of cards or a form: 16 up to a page of 400, 24 from 600. |  |
| `fluidCardGap` | 12 px to 16 px, share 0.027 | The gap between two cards: 12 up to a page of 444, 16 from 593. |  |
| `columnGap` | 16 px to 24 px, share 0.03 | The gap between two columns of a page: 16 up to a page of 533, 24 from 800. |  |
| `sideColumn` | 200 px to 268 px, share 0.25 | A side column of places or names beside the main list. |  |
| `sidePanel` | 284 px to 344 px, share 0.3 | A preview, rail or inspector beside the page. |  |
| `blockColumn` | 160 px to 180 px, share 0.2 | The block list of the Templates page, beside its editor. |  |
| `exampleColumn` | 284 px to 344 px, share 0.375 | The live example beside the Templates editor. |  |
<!-- tokens:fluid:end -->

<!-- tokens:grid:start -->
### Page grid lines

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `barHeight` | 38 px | The page bar, always the first row, and the inset of its title. |  |
| `barTitleInset` | 12 px | The inset of the page bar title. |  |
| `pathRowHeight` | 40 px | The path row, always the second row of a page that has a path. |  |
| `actionsRowHeight` | 36 px | The height of the actions row of a page. |  |
| `searchRowHeight` | 48 px | The height of the search row of a page. |  |
| `pageBarInset` | 10 px | The room over and under a large control in the page bar, and the height that makes. |  |
| `pageBarHeight` | 56 px | The height of the page bar with its inset over and under a large control. |  |
| `gutter` | 24 px | The side margin of cards and forms, at every window width. |  |
| `listPlateInset` | 6 px | A list page runs its plates closer to the edge, with the text on a line of its own. |  |
| `listTextInset` | 16 px | The inset of the text of a list page. |  |
| `sideListInset` | 12 px | The plates of a side list column, as Settings and Templates draw it, on both sides. |  |
| `contentTop` | 20 px | The first content under the bar on a page of cards, and the gap between two cards. |  |
| `cardGap` | 16 px | The gap between two cards on the page grid. |  |
| `readingColumn` | 760 px | The width of the reading column of a meeting page. |  |
| `readingText` | 720 px | The widest reading text of a meeting page. |  |
| `formColumn` | 784 px | The width of a form column. |  |
| `wideColumn` | 1240 px | The widest list, table or chart page, centred beyond it. |  |
| `mainListMinimum` | 400 px | The least a main list keeps while other panes stand beside it. |  |
| `previewCompact` | 284 px | The preview pane: compact, regular, then a share of the pane above `previewGrowthStart`. |  |
| `preview` | 344 px | The width of the preview pane. |  |
| `previewMaximum` | 520 px | The widest the preview pane grows. |  |
| `previewGrowthStart` | 1243 px | The page width at which the preview pane starts to grow. |  |
| `previewGrowth` | 0.28 px | The share the preview pane takes beyond its growth start. |  |
| `narrowBreakpoint` | 760 px | One column below this page width. Insights and Templates change at `twoColumnBreakpoint`. |  |
| `twoColumnBreakpoint` | 900 px | The page width where Insights and Templates change to two columns. |  |
<!-- tokens:grid:end -->

<!-- tokens:elevation:start -->
### Elevation

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `drag` | opacity 0.35, radius 7 px, offset 3 px | A card or row held by the pointer. |  |
| `floating` | opacity 0.6, radius 18 px, offset 10 px | A bubble, a sheet inside the window or a side panel over its page. |  |
| `overlay` | opacity 0.8, radius 25 px, offset 18 px | A menu, panel or tour card in front of everything in the window. |  |
| `spotlight` | opacity 0.9, radius 40 px, offset 30 px | The global search panel alone. |  |
<!-- tokens:elevation:end -->

<!-- tokens:motion:start -->
### Overlay motion

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `popIn` | 0.2 | Pop-up entrance duration, and the scale step when a pop-up opens. |  |
| `popScale` | 0.965 | The scale step when a pop up opens. |  |
| `riseDuration` | 0.7 | How long an overlay surface takes to rise into place. |  |
| `bloomDuration` | 1.1 | How long an overlay surface takes to bloom into place. |  |
| `driftDuration` | 1.6 | How long an overlay surface takes to drift into place. |  |
| `dropDuration` | 0.8 | How long an overlay surface takes to drop into place. |  |
| `typewriterDuration` | 0.12 | How long a typewriter entrance takes. |  |
| `entranceDelay` | 0.05 | The delay before an overlay entrance starts. |  |
| `driftDelay` | 0.1 | The delay before a drifting overlay starts. |  |
| `riseBounce` | 0.25 | The spring bounce of a rising overlay entrance. |  |
| `bloomBounce` | 0.1 | The spring bounce of a blooming overlay entrance. |  |
| `dropBounce` | 0.45 | The spring bounce of a dropping overlay entrance. |  |
| `urgencyWindow` | 60 | The urgency window before a meeting, the go moment, the start sweep and the settle time after the start. |  |
| `goMoment` | 1.6 | The moment an urgency countdown reaches its meeting. |  |
| `urgencySweep` | 1.6 | The sweep that runs at the go moment. |  |
| `settleAfterStart` | 8 | The settle time after a meeting starts. |  |
<!-- tokens:motion:end -->

<!-- tokens:easing:start -->
### Easing curves

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `standard` | 0, 0, 0.58, 1 | The standard easing curve of the overlay artwork. |  |
| `soft` | 0.42, 0, 0.58, 1 | The soft easing curve of the overlay artwork. |  |
| `linear` | 0, 0, 1, 1 | The linear easing curve of the overlay artwork. |  |
<!-- tokens:easing:end -->

<!-- tokens:artwork:start -->
### Overlay artwork

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `glassTintOpacity` | 0.28 | Tint, fill and border opacities of the glass overlay surface. |  |
| `glassFillOpacity` | 0.05 | The fill opacity of the glass overlay surface. |  |
| `glassBorderOpacity` | 0.2 | The border opacity of the glass overlay surface. |  |
| `desktopDimFloor` | 0.55 | The least the veil darkens the blurred desktop behind it. |  |
| `desktopDimReducedTransparency` | 0.75 | The plain dark layer over the sharp desktop when macOS reduces transparency. |  |
| `glowRestOpacity` | 0.55 | Urgency glow at rest. |  |
| `glowBoost` | 0.5 | How far urgency builds the glow up. |  |
| `glowRadius` | 22 | The radius of the urgency glow. |  |
| `glowRadiusGrowth` | 0.4 | How far the urgency glow radius grows. |  |
| `sunGlowRadius` | 60 | Synthwave sun glow at rest and how far build-up and a flare widen it, and the softer glow on the horizon grid lines. |  |
| `sunGlowBuildUpGrowth` | 50 | How far build up widens the sun glow. |  |
| `sunGlowFlareGrowth` | 120 | How far a flare widens the sun glow. |  |
| `gridGlowRadius` | 6 | The grid glow radius of the overlay artwork. |  |
| `shaderScaleFloor` | 0.25 | Shader quality tiers and the GPU frame thresholds that move between them, in milliseconds. |  |
| `shaderScaleStandard` | 0.5 | The usual shader scale tier. |  |
| `shaderScaleFull` | 1 | The full shader scale tier. |  |
| `shaderSlowFrameMs` | 2.2 | The frame time that moves a shader to a slower tier. |  |
| `shaderCheapFrameMs` | 0.9 | The frame time that moves a shader to a cheaper tier. |  |
<!-- tokens:artwork:end -->

<!-- tokens:type:start -->
### Type roles

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `title1` | 20 px, medium | The title1 type role at 20 points with medium weight. |  |
| `title2` | 20 px, medium | The title2 type role at 20 points with medium weight. |  |
| `title2Semibold` | 20 px, semibold | The title2Semibold type role at 20 points with semibold weight. |  |
| `title3` | 16 px, medium | The title3 type role at 16 points with medium weight. |  |
| `headline` | 13 px, semibold | The headline type role at 13 points with semibold weight. |  |
| `reading` | 16 px, regular | The reading type role at 16 points with regular weight. |  |
| `body` | 13 px, regular | The body type role at 13 points with regular weight. |  |
| `bodyMedium` | 13 px, medium | The bodyMedium type role at 13 points with medium weight. |  |
| `callout` | 13 px, regular | The callout type role at 13 points with regular weight. |  |
| `calloutMedium` | 13 px, medium | The calloutMedium type role at 13 points with medium weight. |  |
| `calloutSemibold` | 13 px, semibold | The calloutSemibold type role at 13 points with semibold weight. |  |
| `caption` | 13 px, regular | The caption type role at 13 points with regular weight. |  |
| `captionMedium` | 13 px, medium | The captionMedium type role at 13 points with medium weight. |  |
| `captionSemibold` | 13 px, semibold | The captionSemibold type role at 13 points with semibold weight. |  |
| `sectionHeading` | 13 px, semibold | The sectionHeading type role at 13 points with semibold weight. |  |
| `metadata` | 11 px, medium | The metadata type role at 11 points with medium weight. |  |
| `metadataMonospaced` | 11 px, medium, monospaced | The metadataMonospaced type role at 11 points with medium weight in a monospaced design. |  |
| `paneTitle` | 16 px, semibold | The paneTitle type role at 16 points with semibold weight. |  |
| `inlineCode` | 13 px, regular, monospaced | The inlineCode type role at 13 points with regular weight in a monospaced design. |  |
| `title3Semibold` | 16 px, semibold | The title3Semibold type role at 16 points with semibold weight. |  |
| `metadataRegular` | 11 px, regular | The metadataRegular type role at 11 points with regular weight. |  |
| `fontFamily` | Inter | The font family every type role draws in. |  |
<!-- tokens:type:end -->

<!-- tokens:chromeMotion:start -->
### Chrome motion

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `feedbackDuration` | 0.12 s | The feedback duration chrome motion value. |  |
| `navigationDuration` | 0.15 s | The navigation duration chrome motion value. |  |
| `revealDuration` | 0.2 s | The reveal duration chrome motion value. |  |
| `pressInDuration` | 0.06 s | The press in duration chrome motion value. |  |
| `pressReleaseDuration` | 0.14 s | The press release duration chrome motion value. |  |
| `hoverDuration` | 0.15 s | How long a row or result takes to answer the pointer moving over it. |  |
| `completionSweepDuration` | 0.65 s | How long the sweep takes to draw the completion outline once around the notch. |  |
| `edgeGlowDuration` | 1.2 s | How long the notch edge glow takes to settle back after an edge event. |  |
| `pressedScale` | 0.98 | The visual scale of a pressed control. |  |
| `pulse` | repeating loop | A loop that goes and returns, for a mark that draws attention without leaving its place. |  |
| `spin` | repeating loop | A loop that turns without returning, for a mark that shows work still running. |  |
<!-- tokens:chromeMotion:end -->

<!-- tokens:chart:start -->
### Chart values

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `reveal` | 1.1 | How long a chart takes to appear. |  |
| `barStaggerWindow` | 1.2 | The window over which chart bars start one after another. |  |
| `heatmapSweep` | 1.1 | How long a sweep takes to cross heatmap columns. |  |
| `cellSettle` | 0.45 | How long a heatmap cell takes to settle. |  |
| `sparklineDraw` | 0.9 | How long a sparkline takes to draw. |  |
| `pieTick` | 1.4 | How long a pie tick takes. |  |
| `morph` | 0.5 | How long a chart takes to morph between data. |  |
| `tooltipFadeOutDelay` | 0.12 | The delay before a chart tooltip fades out. |  |
| `tooltipFadeIn` | 0.16 | How long a chart tooltip takes to fade in. |  |
| `tooltipFadeOut` | 0.12 | How long a chart tooltip takes to fade out. |  |
| `reducedMotionFade` | 0.12 | The short fade a chart keeps under Reduce Motion. |  |
| `shimmerSweep` | 1.4 | How long a shimmer sweep takes to cross. |  |
| `curveX1` | 0.85 | The first control point of the chart timing curve on the time axis. |  |
| `curveY1` | 0 | The first control point of the chart timing curve on the value axis. |  |
| `curveX2` | 0.15 | The second control point of the chart timing curve on the time axis. |  |
| `curveY2` | 1 | The second control point of the chart timing curve on the value axis. |  |
| `crosshairStiffness` | 300 | The stiffness of the chart crosshair spring. |  |
| `crosshairDamping` | 30 | The damping of the chart crosshair spring. |  |
| `tooltipStiffness` | 300 | The stiffness of the chart tooltip spring. |  |
| `tooltipDamping` | 20 | The damping of the chart tooltip spring. |  |
| `plotMargin` | 40 | The plot margin of a chart. |  |
| `preferredAspect` | 2 | The preferred aspect of a chart. |  |
| `gridDashOn` | 4 | The grid dash on of a chart. |  |
| `gridDashOff` | 4 | The grid dash off of a chart. |  |
| `gridRowCount` | 5 | The grid row count of a chart. |  |
| `barCornerRadius` | 4 | The bar corner radius of a chart. |  |
| `barSlotInset` | 0.16 | The bar slot inset of a chart. |  |
| `peakWash` | 0.6 | The peak wash of a chart. |  |
| `pastStreakOpacity` | 0.33 | The past streak opacity of a chart. |  |
| `zeroBarHeight` | 2 | The zero bar height of a chart. |  |
| `dimmedOpacity` | 0.3 | The dimmed opacity of a chart. |  |
| `plotHeight` | 156 | The plot height of a chart. |  |
| `plotHeightNarrow` | 132 | The plot height narrow of a chart. |  |
| `plotHeightStory` | 80 | The plot height story of a chart. |  |
| `plotLeadingMargin` | 36 | The plot leading margin of a chart. |  |
| `plotTrailingMargin` | 12 | The plot trailing margin of a chart. |  |
| `plotTopMargin` | 12 | The plot top margin of a chart. |  |
| `axisLabelGap` | 10 | The axis label gap of a chart. |  |
| `axisLabelSize` | 11 | The axis label size of a chart. |  |
| `chartCardHeight` | 316 | The chart card height of a chart. |  |
| `chartCardHeightNarrow` | 284 | The chart card height narrow of a chart. |  |
| `chartCardPadding` | 20 | The chart card padding of a chart. |  |
| `tooltipCornerRadius` | 8 | The tooltip corner radius of a chart. |  |
| `cellHeight` | 24 | The cell height of a chart. |  |
| `cellHeightNarrow` | 20 | The cell height narrow of a chart. |  |
| `cellGap` | 4 | The cell gap of a chart. |  |
| `cellCornerRadius` | 4 | The cell corner radius of a chart. |  |
| `cellEntranceScale` | 0.6 | The cell entrance scale of a chart. |  |
| `heatmapWidth` | 298 | The heatmap width of a chart. |  |
| `heatmapWidthNarrow` | 266 | The heatmap width narrow of a chart. |  |
| `heatmapCardWidth` | 340 | The heatmap card width of a chart. |  |
| `heatmapCardHeight` | 316 | The heatmap card height of a chart. |  |
| `heatmapCardHeightNarrow` | 176 | The heatmap card height narrow of a chart. |  |
| `legendSwatchSize` | 12 | The legend swatch size of a chart. |  |
| `legendSwatchRadius` | 3 | The legend swatch radius of a chart. |  |
| `legendGap` | 4 | The legend gap of a chart. |  |
| `barGradientFloor` | 0.45 | The bar gradient floor of a chart. |  |
| `sparklineWidth` | 92 | The sparkline width of a chart. |  |
| `sparklineWidthNarrow` | 56 | The sparkline width narrow of a chart. |  |
| `sparklineHeight` | 34 | The sparkline height of a chart. |  |
| `sparklineLineWidth` | 1.5 | The sparkline line width of a chart. |  |
| `sparklineFillOpacity` | 0.28 | The sparkline fill opacity of a chart. |  |
| `sparklineFloor` | 0.4 | The sparkline floor of a chart. |  |
| `sparklineDotSize` | 6 | The sparkline dot size of a chart. |  |
| `donutSize` | 168 | The donut size of a chart. |  |
| `donutSizeNarrow` | 132 | The donut size narrow of a chart. |  |
| `donutThickness` | 18 | The donut thickness of a chart. |  |
| `donutSliceGap` | 0.006 | The donut slice gap of a chart. |  |
| `donutHoverGrowth` | 4 | The donut hover growth of a chart. |  |
| `legendDotSize` | 8 | The legend dot size of a chart. |  |
| `badgeSize` | 44 | The badge size of a chart. |  |
| `badgeSizeLarge` | 72 | The badge size large of a chart. |  |
| `badgeRingWidth` | 3 | The badge ring width of a chart. |  |
| `achievementCardWidth` | 380 | The achievement card width of a chart. |  |
| `achievementTileMinWidth` | 220 | The achievement tile min width of a chart. |  |
| `tierPipSize` | 8 | The tier pip size of a chart. |  |
<!-- tokens:chart:end -->

<!-- tokens:stroke:start -->
### Stroke widths

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `strokeMedium` | 1.5 px | A stroke above the hairline for a rule over a fill. |  |
| `strokeStrong` | 2 px | A two point stroke for a rule apart from every fill. |  |
| `strokeCursorRing` | 3 px | The ring stroke of the computer use cursor. |  |
| `strokeHairlineHalf` | 0.5 px | Half a hairline for the edge of a drawn notes table box. It never follows the zoom, like the hairline. |  |
<!-- tokens:stroke:end -->

<!-- tokens:layer:start -->
### Layers

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `raised` | 1 | A part raised over the row or card beside it. |  |
| `cover` | 2 | A sheet or overlay covering the page under it. |  |
| `panel` | 100 | A panel in front of the page and its scaffolding. |  |
| `toast` | 101 | A tour invitation or notice in front of every panel. |  |
<!-- tokens:layer:end -->

<!-- tokens:windowLevel:start -->
### Window levels

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `floating` | 3 | A floating panel or popover over the main window. |  |
| `guide` | 4 | A guide one step above a floating panel. |  |
| `status` | 25 | A surface that stands with the menu bar surfaces. |  |
| `menu` | 101 | A menu panel over every other window. |  |
| `veil` | 25 | The veil over every display for a full-screen notice. |  |
| `notice` | 1000 | A notice that stands over system windows. |  |
<!-- tokens:windowLevel:end -->

<!-- tokens:step:start -->
### Plain steps

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `space2` | 2 px | A plain gap step of 2 points. |  |
| `space3` | 3 px | A plain gap step of 3 points. |  |
| `space4` | 4 px | A plain gap step of 4 points. |  |
| `space5` | 5 px | A plain gap step of 5 points. |  |
| `space6` | 6 px | A plain gap step of 6 points. |  |
| `space8` | 8 px | A plain gap step of 8 points. |  |
| `space9` | 9 px | A plain gap step of 9 points. |  |
| `space10` | 10 px | A plain gap step of 10 points. |  |
| `space12` | 12 px | A plain gap step of 12 points. |  |
| `space14` | 14 px | A plain gap step of 14 points. |  |
| `space16` | 16 px | A plain gap step of 16 points. |  |
| `space20` | 20 px | A plain gap step of 20 points. |  |
| `space24` | 24 px | A plain gap step of 24 points. |  |
| `space32` | 32 px | A plain gap step of 32 points. |  |
| `corner1` | 1 px | A plain corner step of 1 points. |  |
| `corner2` | 2 px | A plain corner step of 2 points. |  |
| `corner3` | 3 px | A plain corner step of 3 points. |  |
| `corner4` | 4 px | A plain corner step of 4 points. |  |
| `corner6` | 6 px | A plain corner step of 6 points. |  |
| `corner8` | 8 px | A plain corner step of 8 points. |  |
| `corner12` | 12 px | A plain corner step of 12 points. |  |
| `corner14` | 14 px | A plain corner step of 14 points. |  |
| `corner16` | 16 px | A plain corner step of 16 points. |  |
| `corner20` | 20 px | A plain corner step of 20 points. |  |
| `text11` | 11 px | A plain text size step of 11 points. |  |
| `text13` | 13 px | A plain text size step of 13 points. |  |
| `text16` | 16 px | A plain text size step of 16 points. |  |
| `text20` | 20 px | A plain text size step of 20 points. |  |
| `glyph10` | 10 px | A plain glyph size step of 10 points. |  |
| `glyph12` | 12 px | A plain glyph size step of 12 points. |  |
| `glyph14` | 14 px | A plain glyph size step of 14 points. |  |
| `glyph16` | 16 px | A plain glyph size step of 16 points. |  |
| `glyph18` | 18 px | A plain glyph size step of 18 points. |  |
| `glyph20` | 20 px | A plain glyph size step of 20 points. |  |
| `glyph32` | 32 px | A plain glyph size step of 32 points. |  |
| `strokeHalf` | 0.5 px | A plain stroke step of half a point. |  |
| `strokeHairline` | 1 px | A plain stroke step. |  |
| `strokeMedium` | 1.5 px | A plain stroke step. |  |
| `strokeStrong` | 2 px | A plain stroke step. |  |
| `stroke3` | 3 px | A plain stroke step of 3 points. |  |
| `opacityFaint` | 0.05 | The faintest plain opacity step. |  |
| `opacitySubtle` | 0.1 | A subtle plain opacity step. |  |
| `opacityLight` | 0.2 | A light plain opacity step. |  |
| `opacityMedium` | 0.4 | A medium plain opacity step. |  |
| `opacityStrong` | 0.6 | A strong plain opacity step. |  |
| `opacityHeavy` | 0.8 | The heaviest plain opacity step. |  |
<!-- tokens:step:end -->

<!-- tokens:print:start -->
### Printed page

| Token | Value | Means | Never for |
| --- | --- | --- | --- |
| `pageWidth` | 612 px | The width of a printed US Letter page. |  |
| `pageHeight` | 792 px | The height of a printed US Letter page. |  |
| `margin` | 72 px | The margin on every side of the printed page. |  |
| `ruleGapSize` | 4 px | The type size of the empty line that stands for a horizontal rule. |  |
| `bodySize` | 13 px | The type size of the body words of a printed meeting. |  |
| `heading1Size` | 22 px | The type size of the first heading level of a printed meeting. |  |
| `heading2Size` | 17 px | The type size of the second heading level of a printed meeting. |  |
| `heading3Size` | 14 px | The type size of the third heading level of a printed meeting. |  |
<!-- tokens:print:end -->

---

## 3. MOTION

Shared motion lives in `TranscriberMotion` in `design-system/tokens/motion.swift`. Color feedback uses `TranscriberMotion.feedback` (120 ms ease out), navigation uses `TranscriberMotion.navigation` (150 ms ease in out), a part of a page or a panel that appears or leaves uses `TranscriberMotion.reveal` (200 ms ease out) and press compression uses `TranscriberMotion.pressIn` and `TranscriberMotion.pressRelease`. Reduce Motion is read from the SwiftUI environment as `accessibilityReduceMotion` and maps every reveal, spring and compression to its reduced form. The shimmer and the skeletons read `TranscriberMotion.setting`, which follows macOS and which a render host can force.

### Chart motion

The bklit chart reference sets the motion every chart in the app follows. `TranscriberChartMotion` in `design-system/tokens/theme.swift` carries these values as named roles and every chart reads them instead of numeric literals. Child 002 implements them in `TranscriberBarChart` and `TranscriberCalendarHeatmap` and every later chart follows the same roles.

- Load reveal: line and area clip reveal left to right over 1100 ms with cubic-bezier(0.85, 0, 0.15, 1).
- Bar stagger: bars grow from zero with a stagger that ends the whole set in about 1.2 s using the same easing.
- Heatmap sweep: columns sweep in left to right over 1100 ms, each cell fading and settling over 450 ms.
- Sparkline draw: draws over 900 ms with the same easing.
- Pie ticks: light up around the ring over 1.4 s ease-out.
- Hover crosshair and dot: spring with stiffness 300 and damping 30. The tooltip panel follows with damping 20, fades in over the `tooltipFadeIn` role and fades out over `tooltipFadeOut` after the 120 ms delay.
- Data and range change: values morph in place over 500 ms with the y domain tweening and rolling digits, no replay of the reveal.
- Loading: a skeleton with a diagonal shimmer before the reveal.
- Hovering a legend entry dims the other series, and the tooltip of a sparkline shows the value.
- Reduced motion: reveals go to zero or a short fade, bars snap, springs are skipped. Every chart reads `accessibilityReduceMotion` and never animates when it is on.

Chart roles are in `TranscriberTheme` and `tokens.json`: `chartGrid`, `chartAxisLabel`, `chartCrosshair`, `chartSeries`, the five-step sequential scale `chartSequential1` to `chartSequential5` running warm graphite, deep teal, teal, green and lime, and the categorical set `chartCategory1` to `chartCategory7` (blue, green, amber, coral, violet, teal and rose) with `chartCategoryRest` for the remainder. Dictated words use one scale everywhere: a calendar cell takes its step from fixed bands of words a day, and a Daily activity bar takes the step of its words a day, so one colour means one pace in both and in the legend. Meeting bars climb from blue to violet by their share of the peak. In the Meetings week strip and the older Calendar page a meeting line takes the colour of its folder from the same set, in the order of the top folders in the side navigation. The Calendar page a person sees tints a block by the hue nearest its own calendar's colour, and coral stands for the present moment only. Every calendar line stands in `TranscriberEventCard`: its card form on a timeline strip, its grid form at the height of its time in a calendar grid, and its row form on one line. The fitting rules there never cut a time or a title in its middle, and people stand whole or not at all. Sparklines, donut slices and app rows take a categorical colour. They use the app palette and never bklit's indigo series colour. `TranscriberChartMetrics` carries the chart geometry: the 40 point plot margin, 2 to 1 aspect, dashed grid at (4, 4) with five rows, 4 point bar and cell corners, the 2 point zero baseline, the 0.3 dimmed opacity, the 24 and 20 point heatmap cells, the 4 point gaps, the 12 point legend swatches, the chart card sizes, the bar gradient floor, the sparkline, donut and legend dot sizes and the achievement badge and card sizes. `DesignTokenExportTests` exports both the motion roles and the chart metrics in the Motion collection of `tokens.json`.

### Chart components

- `TranscriberBarChart` is a tier 2 organism in `design-system/organisms/bar-chart.swift` with the tested `TranscriberBarChartLogic`: bar layout, week and month aggregation, the nice y domain, seven x ticks, hover index, dimming, crosshair, tooltip, the reveal stagger, the 500 ms domain morph and the Reduce Motion snap. It follows Untitled UI's bar chart and bklit's chrome.
- Calendar heatmap: `TranscriberCalendarHeatmap` is a tier 2 organism in `design-system/organisms/calendar-heatmap.swift` with `TranscriberCalendarHeatmapLogic`: Monday to Sunday columns, padded week rows, numbered cells, the five-step sequential level, month paging for long ranges, focus tooltip, dimmed neighbours, streaks and the sweep. Its legend part `TranscriberCalendarHeatmapLegend` carries the Fewer words to More key. `accessibilityLabel`, `unitName` and `singularUnitName` let another count reuse the calendar. `TranscriberDateFormatting` in `date-formatting.swift` holds the shared month names, Monday-first column mapping and duration and day text.
- `TranscriberStatStrip` is a tier 1 molecule in `design-system/molecules/stat-strip.swift` for the period totals in four equal cells with equally wide trend lines, two rows of two when compact, and the lifetime All time row in the inline layout. A stat strip too narrow for a line beside its label stands the narrow sparkline beside the figure before it gives up any trend.
- `TranscriberListRow` carries the meter, stat and percent accessories and a fixed title column for ranked breakdown rows. `TranscriberActionBar` carries an optional leading detail glyph before its detail line. `TranscriberPaneHeader` carries the breadcrumb form with history buttons and trailing accessories. `TranscriberNotice` carries the titled info card with a trailing quiet action.

---

## 4. COMPONENT TIERS AND OWNERSHIP

- **Atom.** A single control primitive with no dependency on a molecule: Button, Icon button, Text button, Badge, Update badge (`TranscriberUpdateBadge`), Field, Key cap, Switch, Divider, Avatar and their siblings in `design-system/atoms/`.
- **Molecule.** A small composition of atoms with one purpose: List row, Search bar, Notice (including the warning data-destination panel), Model uses (`TranscriberModelUseList`), Scope chip, Section header, Segmented control, Pane header, Model picker header, Search highlight and their siblings in `design-system/molecules/`. A molecule may use atoms and never an organism.
- **Organism.** A composed surface an app page places: Action bar, Action panel, Card, Player controls, List screen and their siblings in `design-system/organisms/`. An organism may use molecules and atoms. Dependencies never run upward.
- **Shared non-component helpers.** A layout container or formatting helper that draws no control of its own stays outside the tier folders and off the manifest: `TranscriberWordFlowLayout` in `flow-layout.swift` wraps word and filter chips for the Models page and the Insights word chip rows, and `TranscriberDateFormatting` in `date-formatting.swift` owns the shared month names, Monday-first column mapping, duration and day text, and the one date form of every list, `25.12.2026`, in `listDate` and `listDateTime`.

The manifest `components.json` lists every shared component with its tier, Swift type, source file, variant axes, slots, parts, behaviour model, README anchor, HTML anchor, component folder page and dedicated gallery. Tier 1 means one configurable component whose enums are its variants. Tier 2 means a tested behaviour model plus a data-driven Root with named slots. The numeric tier never replaces the actual atom, molecule or organism folder. The extended catalog classifies each component by its real folder and dependencies.

Rules every lane follows:

- There is one owner per pattern. One shared component per pattern, never a page-local copy or a private style outside the design system.
- Slots and variants over copies. Add a named slot, a variant or a modifier input to the owner instead of cloning the view in a screen.
- Every new shared view uses the `Transcriber` prefix and is listed in `components.json`. The pre-prefix views named in the manifest keep their names.
- Every menu, dropdown and picker goes through `TranscriberActionPanel` or the shared menu panel. Never a native `NSMenu`, `NSPopUpButton`, SwiftUI `Menu`, menu-style `Picker`, `.contextMenu` or `.popover` where a panel belongs. A menu that opens from a row or chip inside its page is a `TranscriberPageMenu`, which knows the room of the page and gives the caret back. A menu fits its rows between 220 and 330 and grows to 440 at most, for a long name.
- Common actions stay always visible and clickable. Command-K stays the power path and no common action is reachable only through a shortcut menu. Return stays reserved for typing.
- Dark only. Accessibility, keyboard, focus, input method, undo and Reduce Motion behaviour stay intact.
- No em dashes and no semicolons in prose, docs, notes and copy. Fixtures are invented and carry no colleague name, real meeting title, email address or third-party image.
- Code follows the repository `sk-code` conventions: a module header, `MARK` sections, consistent naming, no dead code, and short inline reasons at non-obvious decisions that explain the durable why and never name a packet, task, requirement or acceptance id.

### Bounded action panels and picker fields

A host that bounds a whole `TranscriberActionPanel` passes `maximumHeight` in unzoomed points. `TranscriberActionPanelLogic.listHeight` keeps the filter field, back row, preview and footer visible while only the command list scrolls, never below `TranscriberListMetrics.minimumActionPanelListHeight`, and the list scrolls the highlighted action into view. This keeps the lower edge, filter row and footer inside a short floating surface such as global search.

`TranscriberSearchField` supports a `chrome` choice of `bare` or `boxed` and optional picker `keys` through the shared AppKit-backed field and `TranscriberSearchFieldPickerCoordinator`. The plain field takes submit, tab and empty-Escape callbacks, while the picker form takes only `keys`, so a callback cannot be passed where the picker branch would drop it. The picker delegate hands Up, Down, Return and Escape to its list only while no input method is composing marked text, so a picker inherits the shared field instead of keeping a private copy.

### Dialog

Every question and message is one card, `TranscriberConfirmationCard`, as a sheet of the window it was asked from. A SwiftUI view asks through `TranscriberDialogModifier`, a controller with a `TranscriberConfirmationAlert`. No page builds an `NSAlert`, `.alert` or `.confirmationDialog`. The system draws file panels, permission prompts and the questions asked before the app's window exists, at first start and on install.

The title says what happens or asks one plain question, the text says the consequence in one or two short sentences and the button names the action. Buttons stand together at the right with Cancel left of the main action. A destructive action takes the destructive style and Command-Delete, and Return stays on Cancel. The Stop warning stacks Save & Process, Cancel and, under a line, Discard recording. Every dialog stands centred in its window, a little above the middle. An error offers Try again where the caller can run the action once more, and Return stays on Close.

The card is 420 wide for a short question, 520 for three choices and the recording dialogs and 600 for a long text.

### Sheet footer

Sheets end in one fixed footer bar, `TranscriberSheetFooter`, with a raised `backgroundRaised` surface, a `list` tone hairline along its top edge, a caller height in unzoomed points and a horizontal inset in unzoomed points. The content row holds leading status text or a spacer and trailing buttons. A sheet uses the shared footer instead of rebuilding the bar around its actions. A sheet that only asks before an action takes the dialog's title and text parts above the footer.

### Component pages and galleries

Every manifest component has one README in `app/design-system/components/<tier>/<slug>/`.
Its gallery PNG stands beside it as a real file, and the Swift file beside it is a link. The
page `<slug>.md` beside the Swift file and the PNG in `app/assets/screenshots/components/dark/`
link back to that folder. The README carries the sections of the README template and the
generated Properties, Tokens and Where it is used blocks. It names each file by the path
where the file really stands, so GitHub opens it. The Swift files stay in the SwiftPM target, and
the package target excludes Markdown files so the pages never warn as unhandled sources.

Untitled UI React is the foundation of the shared parts and not their limit. A part may differ
where the app needs more, and it may not be weaker. Each README says both in two rows of its
fact table, **Based on** and **Made for this app**. The words stand in `references.json`, the page
script writes them and its check names a part that has none.
### Pane widths and the stats line

`MeetingsPaneWidths.resolve(pane:)` splits the Meetings page: the list gets its room first, a small page takes the narrow preview and only a page with room to spare lets the preview grow. A narrow page drops the preview before it would squeeze a title. The Meetings preview wraps code, while the meeting page and the chat keep code as written with their sideways scroll.

No row of the folder browser, Dictations, the activity feeds or People wears the plate before a person moves to it, and the first arrow chooses the first row. In the folder browser, Return at rest runs the next Today card, else opens the first item, which the preview shows. A search marks its first result.

The stats line family in `design-system/molecules/stats-line.swift` owns the quiet figures line and the Privacy switch. `TranscriberStatsLine`, `TranscriberPrivacyControl` and `TranscriberPrivacyNote` are the one copy on the activity feed and Dictations. The Meetings list has no figures line, so its Privacy switch stands in the search row alone, without the note; the note stays on the activity feed. The 12 point explanation hangs below the Privacy control from its trailing edge, shows on hover and focus before toggling even while Privacy is off, announces each change to VoiceOver and stays persistent as the note while Privacy is on.

### Meetings area shared component changes

The List row in `design-system/molecules/list-row.swift` adds the optional `subtitleLine` slot, a title-first stacked cell that puts the folder and match count under the title in `metadata` `textRow` at the 44 point `avatarRowHeight`, with `subtitleLineHighlights` fed by the shared search highlight. The title takes higher layout priority than the trailing accessory stack, so the avatar stack collapses to its count and the remaining accessories yield before the title truncates.

The Sort chip draws the short words of the boards, such as `Last meeting ↓`, `Name ↑` and `Added ↓`, and keeps the long sentence for help and VoiceOver. The table sort chip is the same component. The Sort chip in `design-system/organisms/sort-chip.swift` composes `TranscriberSortChip.announcement(title:ascending:)` as `Sort: <field>, ascending` or `Sort: <field>, descending` for its label with the field's case kept. `TranscriberSortChip.help(title:ascending:)` composes `Sort by <field lowercased>, ascending` or `Sort by <field lowercased>, descending` for its tooltip with the field lowercased. Both read the same field and order parts, so the compact chip that hides the key words still announces the field and order together.

The Person card and Avatar stack triggers in `design-system/organisms/person-card.swift` draw a 1 point `borderStrong` ring under the pointer and a 2 point `accentText` focus ring while the card is open, focus returns to the source face when the card closes, and `TranscriberAvatarStack` collapses through `ViewThatFits` to one count carrying the meeting's total people under width pressure. Where only the count is left it is a button: it asks which person and shows that person's card, or the card at once for one person.

The Action panel in `design-system/organisms/action-panel.swift` exposes `TranscriberActionPanelLogic.checkedID(in:)` so an anchored choice menu starts keyboard focus on the row that holds the current pick, which is a chosen row or the marked row of a radio section, before the first enabled row, and Return keeps the current choice. Check marks in any other section are switches, so such a list starts at its first enabled row and Return never turns off a mark that was only looked at.

The Folder tile in `design-system/organisms/meetings-folder-browser.swift` leaves the empty plate unlabelled at every tier and the page's info line reads `0 meetings` through `FolderBrowserLogic.tileInfoLabel(_:)`, while VoiceOver still says Empty folder.

The week timeline, `MeetingsWeekTimeline` in `meetings-week-view.swift`, heads the Meetings page in every scope. Seven day columns run Monday to Sunday and stand also on an empty day or week. `MeetingsWeekLogic` in `meetings-week.swift` holds the Monday week, the opening week choice and the day blocks. While the rest of this week holds a block, the strip opens this week. Past that it opens on the next week that holds one and rings that week's first busy day in sand. Today is its number in a filled circle and nothing else. With no meeting or event still to come, the header says "No meetings coming" in quiet words. A day column compares on its `WeekPresentation`, the displayed label, card form, content, current day, colour, hover, selection, join state and zoom. A width step inside one presentation keeps the day content standing while each card refits its own geometry through the column width in the environment.

Each day shows its first three blocks in time order and a "+N" row for the rest, which opens that day in Calendar. A future block is sand at its edge and time. A live block is coral with a dot before its time. A block that is over and recorded stands grey: its time and title in the tertiary ink while its edge line keeps the folder colour at the past strength, so a meeting that was never recorded keeps its folder colour and the gap stays visible. A recording without a running capture has no Stop. The next meeting carries Join on the line under the week header, with its capture mode menu and transcription models, and the live meeting carries Stop and its clock there. Join follows the Settings join default from `TodayEventPrimary.resolve`, narrowed while another meeting records. Every block, day and "+N" has a visible hover plate. The fold caret folds the strip to its header and line. The month picker stands under the week label as a plate: the chosen week wears one plate across its row, today keeps its filled circle, and the first busy day of a later week is sand.

The folder menu is one. `FolderMenu` in `design-system/organisms/sidebar-view.swift` builds its rows for the sidebar and the Meetings page alike, with Move folder opening a searchable page of destinations, where a folder inside another finds Top level first.

---

### Update badge, prompt key cap and blocker notice

The sidebar, Dictations empty state and blocked surfaces share three component variants, each owned in the design system and linked from its component folder page.

- **Update badge.** `TranscriberUpdateBadge` in `design-system/atoms/update-badge.swift` is the one update tag: a compact bordered word with no glyph, a single word in `textPrimary` at `metadata()` medium on a `surfacePrimary` fill with a `surfaceBorder` edge, drawn by the secondary button style where it takes an action. Axes: `state` (`available` reads Update, `ready` reads Ready), `destination` (`about` for an app update, `models` for a cleanup model update) and `size` (`label` or `indicator`, where the indicator trims the horizontal padding from `spacing8` to `spacing6` so the Settings row can give the badge less room before its label truncates). `TranscriberUpdateBadge.Status` derives the state, destination, copy, route, accessible name and help once for the sidebar badge, its tooltip, the collapsed dot and the Settings page. The badge is its own button beside the Settings label and opens About for an app update or Models for a cleanup model update. See [Update badge](components/atoms/update-badge/README.md).
- **Prompt key cap.** `TranscriberKeyCap` in `design-system/atoms/key-cap.swift` keeps `inline` as the default for every existing shortcut hint and adds `prompt`: the raised cap with a two point lip, `cornerSmall` radius, `surfacePrimary` fill and `surfaceBorder` edge. A disabled key cap takes `listBorder` and `textTertiary` once with its disabled button. The empty Dictations page sets the configured dictation binding in a prompt cap inside the hold-and-speak sentence and announces the binding and the hold or press behaviour together. See [Key cap](components/atoms/key-cap/README.md).
- **Blocker notice.** `TranscriberNotice` in `design-system/molecules/notice.swift` adds `Presentation.blocker`: a raised 472 point card on `backgroundRaised` with a `surfaceBorder` hairline, `cornerPanel` radius, leading status glyph, semibold title, secondary message and optional primary action. See [Notice](components/molecules/notice/README.md).

### Empty states and the compact rail

- `TranscriberEmptyState` stays the one borderless empty component. Empty People, Dictations, Meetings and Dictionary share it with exact copy, offer the main route with its key cap and a second route beside it where two exist, keep Start meeting secondary because the sidebar holds the same action on every page, and defer stats, filters and tips until data exists. Where the page header already leads with the page's one action, the group does not repeat it with a key: the empty Dictionary leads with Add word and Shift-Command-N in the header and its group holds only Import dictionary, and the empty Templates page draws New template as the primary button in the header and in the detail pane, without a key cap.
- `TranscriberCreationActions` in `design-system/molecules/creation-actions.swift` owns the shared Start meeting with its Command-N key cap and Import audio pair, both secondary because the sidebar holds Start meeting on every page, including their titles and shortcut, for the empty Meetings library, which draws it in the `TranscriberEmptyState` action slot. Every other surface, the People bar included, takes the titles from it, so no page-local copy lives in page logic. See [Creation actions](components/molecules/creation-actions/README.md).
- The Models page header is one full-width `TranscriberPaneHeader`: a leading icon, the `paneTitle` role, `TranscriberPaneHeaderMetrics.pageHeight` at 55 points, `TranscriberPageGrid.gutter` at 24 points, a bottom hairline and a trailing chip or control slot. No library page hand-rolls a header stack. Insights has no pane header: its one header row is `TranscriberActionBar` in the `headerWithRule` placement, with the chart glyph before the title, the primary Save image button, then Ask and Actions. In the tightest window the key caps and the title glyph give way, so the name, Save image, Ask and Actions stay whole.
- The pristine Meetings library presents its Command-K panel through the shared `TranscriberActionPanelState.overlay(root:panel:)` builder, which resolves the open page, filter and selection from the root sections and routes the chosen row back through the state. No page keeps a private overlay or `TranscriberActionPanel` assembly.
- The compact Meetings rail uses `MeetingsCompactRailLogic` in `meetings-list-layout.swift`: `MeetingsPaneWidths.resolve(pane:)` marks a page narrow below 760 points at actual size (`compactDetailWidthThreshold`), and the logic still carries the 243 point preview width, the 667 point preview threshold and the footer detail wording at 620 and 480 points. The one Meetings page draws its tree at every width, so no Icons pick, Columns pick or List pick changes the compact form and no horizontal Columns navigation stands. `MeetingsPaneMetrics` in `meetings-pane-metrics.swift` holds the pane width rules: below 760 points a pane beside the list folds away, and a click that opens the panel stands it over the fitted width beside the list. The thresholds scale through `TranscriberMetrics` with the live zoom factor like `DashboardWindowLayout.usesCompactSidebar`, and expose an explicit factor overload for tests.
- The pristine Meetings library uses `MeetingsEmptyLibraryLogic`: one merged empty pane beside the 252 point folder column, the folder column and the path marking the place the page stands on, All meetings at the start, folder creation kept with each top-level folder drawn in that column and named there, unavailable history, sort and scope tools hidden and the saved view preference untouched until the first meeting exists.
- Board ledger: the six audit-experimental boards are recorded as child `007-sidebar-empty-and-experimental` rows in `specs/system/010-app-fork-improvements/115-design-review-wave/board-ledger.json`.

### Folded chat components

The chat answer surface keeps twelve shared components folded out of the former ai-elements-swift package, each registered in the manifest with its component folder and gallery. They read the shared chat theme through the `chatTheme` environment key, so the host zoom and ink reach them like every other component.

- **Phosphor icon.** `TranscriberPhosphorIcon` in `design-system/atoms/phosphor-icon.swift`. See [Phosphor icon](components/atoms/phosphor-icon/README.md).
- **Shimmer.** `TranscriberShimmer` in `design-system/atoms/shimmer.swift`. See [Shimmer](components/atoms/shimmer/README.md).
- **Disclosure.** `TranscriberDisclosure` in `design-system/molecules/disclosure.swift`. See [Disclosure](components/molecules/disclosure/README.md). Settings folds use `TranscriberDisclosureStyle` with the caret at the right edge.
- **Activity row.** `TranscriberActivityRow` in `design-system/molecules/activity-row.swift`. See [Activity row](components/molecules/activity-row/README.md).
- **Reasoning.** `TranscriberReasoning` in `design-system/organisms/reasoning.swift`. See [Reasoning](components/organisms/reasoning/README.md).
- **Source passage.** `TranscriberSourcePassage` in `design-system/molecules/source-passage.swift`. See [Source passage](components/molecules/source-passage/README.md).
- **Message.** `TranscriberMessage` in `design-system/molecules/message.swift`. See [Message](components/molecules/message/README.md).
- **Attachment.** `TranscriberAttachment` in `design-system/molecules/attachment.swift`. See [Attachment](components/molecules/attachment/README.md).
- **Attachment preview.** `TranscriberAttachmentPreview` in `design-system/molecules/attachment-preview.swift`. See [Attachment preview](components/molecules/attachment-preview/README.md).
- **Tool.** `TranscriberTool` in `design-system/molecules/tool.swift`. See [Tool](components/molecules/tool/README.md).
- **Markdown box.** `TranscriberMarkdownBox` in `design-system/organisms/markdown-layout.swift`. See [Markdown box](components/organisms/markdown-box/README.md).
- **Markdown response.** `TranscriberMarkdownResponse` in `design-system/organisms/markdown-response.swift`. See [Markdown response](components/organisms/markdown-response/README.md).

---

## 5. THE SHARED SEARCH HIGHLIGHT

`TranscriberSearchHighlight` and `TranscriberSearchHighlightLogic` in `design-system/molecules/search-highlight.swift` are the one search highlight treatment of the app. Every search surface routes its matches through this component. Children 001 to 010 replace the remaining screen-private helpers on the surfaces they own as they land, so no screen, table cell, layout or chat view keeps its own matching or tint implementation.

- One background role `searchHighlight`, Mist at the hover tint over the palette. It replaces the earlier private pair and is exported to `tokens.json`.
- One foreground `textPrimary` at medium weight. Title, subtitle, excerpt, note, answer and block text draw the same treatment.
- Term extraction keeps words of 2 or more letters or digits, lowercases them, deduplicates them, sorts longest first and adds whole joined tokens alongside their parts.
- Matching is case-insensitive and diacritic-insensitive. Ranges that overlap, touch or sit across one joining mark (hyphen or apostrophe variants) merge into one run.
- The logic accepts plain queries, explicit match ranges and existing attributed content. It preserves links, inline markdown styles, grapheme boundaries and selection while applying the one treatment.
- Core FTS5 marker parsing and match counts stay in `transcriber-core` free of SwiftUI dependencies.
- `TranscriberMatchCount` in `design-system/molecules/search-bar.swift` owns the one count formatter and wording: `1 match` and `N matches`, a bar total and a row accessory, in a fixed trailing column where a board shows one. Counts distinguish occurrences from records, count each visible item once and never count a title twice. A searched row with a match count marks whole words only, so the marks add up. A row listed for part of a word marks that part.
- Selection plates, citation highlights and playback line tints are separate states and never imitate a search match. Ordinary syntax styles and text selection stay outside the highlight contract.

Search highlight has a component folder, a README entry, an HTML anchor and a dedicated gallery. The chat answer, Find in chat, slash search and skills manager route every match through it and count matches with `TranscriberMatchCount`.

---

## 5a. CHAT WINDOW LAYOUT

The separate chat window has one layout rule measured against the full window width through `TranscriberChatLayout` and `ChatPopoverMetrics`.

- History column: the `sideColumn` length, 200 to 268 points at a quarter of the window, with a 42 point search row, day headings from `TranscriberListSectionHeader`, two-line rows whose 13 point semibold title, opted into through the row's `titleWeight` slot, sits above an 11 point secondary meta line such as `2 messages · 09:34`, and a fixed 36 point footer action bar with the count, Actions and the Command-K key cap. Other `TranscriberListRow` consumers keep the default medium title weight.
- Reading column: at least 420 points wide. The composer is at most 728 points wide, and the prepared questions of a new chat stand in columns of one width. The four first questions stand in one row only where each column has 160 points, else in two rows of two. The empty pane invites a question with the chat glyph, `What would you like to know?` and `Use @ to add a meeting or / to choose a skill.` At short heights the glyph is dropped before the 44 point composer gives up any room.
- Inspector: the `sidePanel` length, 284 to 344 points at 30 percent of the surface, drawn by `TranscriberSidePanel`, with the `This chat` live scope badge in the header, an esc key cap before close, the Meeting context picker with the Search saved meetings switch directly beneath it, Model, Thinking when the model supports it, Creativity with Provider default as a distinct unset state and its slider only under Custom, Instructions at 86 points, the privacy notice and the Reset and `Use for new chats` footer actions.
- Docking: the inspector docks only when 268 points of history, 420 points of reading and a 300 point panel fit together, at 988 points and wider. Below that width and in the floating panel it overlays while history hides temporarily so the reading column keeps 420 points. With no inspector the history column stays while the reading column keeps 420 points beside it, down to a window of 620 points, and under that the recent chats menu takes its place. The overlay draws the `scrim` role over the reading area with outside-click and Escape dismissal, keeps Tab inside the overlay, and restores the sidebar, scroll position and Settings trigger focus.
- Model picker: the pinned current model line above the results is `TranscriberModelPickerHeader` in `design-system/molecules/model-picker-header.swift`, shared by the composer model chip and the settings inspector.
- Menus and lists: the slash list is a `TranscriberActionPanel` with the Insert skill header, the live `Keep /<query>` label such as `Keep /sum` for `/sum`, and the esc key cap, ranked rows marked with the shared highlight, whole rows at rest and a fixed footer. The @ list is the same panel with the header Attach a meeting and the live `Keep @<query>` label. Both lists are as wide as the composer and no higher than the room under the window header. While a list has a row to choose, Send stays in its place, disabled, and Return inserts or attaches that row. Every menu stays on `TranscriberActionPanel` or its shared trigger.
- Search panels: a search section that the panel's height cuts counts with a plus. The empty, no match, no people and error panels of search are 265 high, and their title keeps to one line.
- Terminal setup: a page that does not fit closes its gaps first, then rests on whole parts over More below.
- Floating panel: the conversation and the lists give way to the height of its window. The panel takes the panel corner of 12 and stands 16 over the foot of the page.

---

## 6. STATE AND ACCESSIBILITY

Every interactive component names its rest, hover, pressed, focused, focused plus invalid or selected, disabled and selected states. Focus is the shared two point `accentText` ring outside a two point gap and never relies on the system ring. The ring shows only for keyboard navigation and a pointer press clears it. Disabled ink is `textTertiary` applied once. A disabled field or editor draws `surfacePrimary`, the `listBorder` edge and its words in `textTertiary`. Toggles are the only controls that keep a selection. An error is shown beside the control with a persistent label, a correction message linked to the input for assistive technology and a state that never relies on colour alone.

Each control keeps its native keyboard, focus, input method, selection and undo behaviour. Menus follow the WAI-ARIA menu pattern, lists the listbox pattern, tabs the tab pattern. VoiceOver reads the control's name, value and state in order and never reads decorative glyphs or spinners that accompany spoken status. Reduce Motion is honoured by every animation.

---

## 7. RENDERING AND REVIEW

- The screenshot harness renders the reference from invented fixtures only, in Dark, at 100 percent zoom unless a picture or the run names another, through `TRANSCRIBER_SCREENSHOT_RENDER=1` and a synthetic `CFFIXED_USER_HOME`. It writes dedicated galleries under `app/assets/screenshots/components/dark/` and screens under `app/assets/screenshots/screens/dark/`.
- Re-run the token export after any theme change and compare the generated `tokens.json` and role map, never by hand-editing the generated file.
- `DesignSystemConventionTests` reports zero violations, and `python3 -I scripts/checks/check_design_source.py app` prints `issues 0`: no upward tier dependency and no length scaled twice.
- `DesignSystemManifestTests`, `DesignSystemCatalogTests` and `DesignTokenExportTests` stay at zero findings.

Lane obligations, in the same change:

1. Identify the patterns a surface reuses and point at their owners before adding views.
2. Update the affected component docs, README entry, HTML specimen, manifest, gallery and tests together with the code.
3. Justify every new component, new token or new variant in the component entry and changelog.

Review checks before a lane closes:

- No duplicated private views, styles or tint helpers, especially a second search highlight or a private menu.
- No inverted imports or upward dependencies between atoms, molecules and organisms.
- No bypass of `TranscriberActionPanel` for a menu or dropdown.
- No unexported theme role or unexplained literal exception, and no number moved into an unscanned helper.
- The regenerated token export and generated docs match their sources.
- A Mistral review of component architecture, code style following `sk-code`, and code comments is recorded with its findings closed.

---

## 8. Meeting page

The approved Meeting page is one page for reading, listening, recording and processing. Its shared sizes live in `MeetingPageMetrics` in `design-system/tokens/meeting-page-metrics.swift`: 80 point header, 720 point reading width, 760 point content column, a narrow column that is the page less one page gutter on each side, a context rail that is a fluid side panel of 284 to 344 points (`sidePanel`), 44 point recording bar (36 on a short page), 960 point processing banner, 760 point processing notes, 760 point narrow breakpoint, 84 point transcript speaker column, a 32 point transcript row and 58 point player card. The same metrics hold the notes reading scale and vertical rhythm, from the heading sizes and the heading, list and box gaps to the paragraph and blank-line metrics the reading surface `MeetingNotesView` reads. The Time link atom, `TranscriberTimeLink`, is the one source-time control. The times of the transcript gutter start on one line as plain text, apart from the notes time links that keep their pill, where the pill of the turn that sounds draws the wave in place of the play glyph, as the chapter at the playhead does. The page composes `TranscriberPathBar`, `TranscriberAvatarStack` with `TranscriberPersonCard`, `TranscriberCard` with `TranscriberPlayerControls`, `TranscriberUnderlineTabs`, `TranscriberContextRail`, `TranscriberTranscriptTurn`, `TranscriberDecisionRow`, `TranscriberActionItemRow`, `TranscriberTimeLink`, `TranscriberRecordingBar`, `TranscriberPaneHeader`, `TranscriberSegmentedControl`, `TranscriberNotice` and `TranscriberActionBar`.

Search highlight consumption on the meeting page uses only `TranscriberSearchHighlightLogic` and the shared `searchHighlight` role for transcript find and the notes search target. The playing transcript row uses `backgroundRaised`, a citation keeps its own surface and a selection plate stays the list selection role. None of those states imitates a search match.

The Context rail derives its People talk time from stored speaker durations, its Chapters from notes source-time markers and its related meetings from folder siblings or shared people, all read-only. Its meter hides when no durations exist. Its rows rest whole over the fade and More below. The processing banner uses `ProgressStatusRow` so the transcription row shows a determinate bar and count only from reported processed audio seconds and otherwise stays indeterminate with no made-up fraction. Below 760 points the context rail hides, the sidebar becomes the 68 point rail and the page draws one pane, whose header is 40 points high and says Live or Paused only.

Everything under the path row is one centred block of at most 1240 points. The people control centres on the title and the date line, and the date line takes its second line under 480 points, and wherever its one line does not fit beside the people, before the folder or the model is cut. Only two lines that still do not fit take the whole width. Where the date line wraps, the people control stands at the end of the date and the length, and the title takes the whole width. The people control shows its faces, else one face with the rest as a plus, else the count alone. A recording that is gone or cannot be read offers no play mark on decisions, on chapters or in the chapters menu, and chapter times stay as text, and the time chips of action items draw none, while decision times and those chips still lead to their place in the transcript. A processing page too low for its empty notes block scrolls as a whole.

A finished page that leaves its document less than `documentFloorHeight`, 180 points, under the player, the screen video and the tabs scrolls as a whole under the action bar, and the document stands at its own height or at that floor, with no second scroll view taking the wheel. Above the floor the header, the player and the tabs stay where they are and the document scrolls inside. A finished notes page whose details pane stands below the notes scrolls as a whole while a line from chat waits in the note, at any height. The pane below then never covers the waiting cards.

A page under 600 points of height takes the short form: the header is lower, the player is 48 points and the notes start 12 points under the tabs. The context rail stands behind a hairline, with one between its sections.

On a short meeting page a closed screen recording stands as one line in the head, with its Show video button. Opened, it takes its card under the player.

The margin of the page is the fluid `pageGutter`, 16 to 24 points from the width of the page. The title, the document column, the recording bar and the notices under it stand on it. A live meeting names its models in the date line under the title at every width, never in the recording bar.

At twice the zoom a short page tightens once more, so the first heading stays in view: the header closes its foot, the player is 40 points high with smaller margins and the related meetings join the date line when no thread needs a line of its own. A short page whose date line wraps does the same at every zoom.

Use Design system tokens only. The meeting page adds no chart, no native menu, no light mode and no cloud flow.


---

## 9. NOTES BLOCK EDITOR

The meeting notes surface is one always-editable block editor with no edit mode. It is built after the meeting page on the 011 foundation commit and replaces the mode-based rich text editor. The approved design is the nine notes-editor boards in `proposals/astra-2026-12-19/notes-editor/` and operator amendment A7.

### Engine decision

The engine is one TextKit 2 text view for the whole notes document: `NSTextView` built from `NSTextContentStorage` and `NSTextLayoutManager` inside an `NSScrollView`. One text view gives continuous selection across blocks, native marked-text input composition and one undo manager for cross-block edits without coordinating multiple first responders. The rejected alternative is a vertical stack of per-block text views, which simplifies dragging each block but forces selection, focus, input method and undo to be coordinated across editors. The riskiest part is preserving Markdown, source links and selection through cross-block edits and undo. The pure `NotesBlockDocument` keeps every block's exact source slice outside the view, unmodeled constructs serialize unchanged, modeled edits touch only their slice, and the editor registers each compound block edit as one undo group. The spike and its result are recorded in the packet scratch engine-spike record before the real editor was built.

### Markdown round trip

Stored notes remain the only persistence: paragraphs are plain text, headings `#` to `###`, lists `-` and `1.`, quotes `>`, callouts `> [!NOTE]`, dividers `---`, code fences triple backticks, toggles HTML `<details>` with `<summary>`, bold `**bold**`, italic `*italic*`, underline `<u>`, strikethrough `~~strike~~`, inline code single backticks and links `[label](url)`. The proposed extensions are `<span data-color="amber">` for color and `<a id="b7"></a>` for stable local block links. Tasks store `- [ ] Draft release note @owner(avery-quinn) @due(2025-10-09) [08:41](#t=521)` with `[x]` checked, deriving owner groups, order and progress without changing stored Markdown. Transcript inserts use a quote and the same seek link. Fixtures, template outputs, raw transcript fallbacks, CRLF line endings, setext headings, tables, nested and loose lists, raw HTML, images, escaped pipes, hard breaks and mixed markers round-trip byte for byte in the corpus tests. Unmodeled constructs keep their exact source slice.

### Components and patterns

- **Notes toolbar.** `TranscriberNotesToolbar` with `NotesToolbarModel` is a tier 2 organism: the one row formatting bar that floats over a text selection, just above it or below it near the top edge, and stands nowhere without a selection. It holds the block type through the action panel, the inline marks, the bulleted and numbered list, `More formatting` and Ask with its word. No fixed or pinned bar is drawn, Command-K remains the power path and Return stays reserved for typing.
- **Selection bubble.** `TranscriberSelectionBubble` with `SelectionBubbleModel` is a tier 2 organism: a floating bubble of one row, as wide as its content, holding the block type, marks, text color, lists and Ask. The writing skills Improve writing, Proofread and Shorten stand in the block menu.
- **Block handle.** `TranscriberBlockHandle` is a tier 1 molecule with the `+` Insert block and grip controls revealed on hover or focus, a drag source and keyboard Move to alternative. The grip shows an open hand on hover and a closed hand throughout its own drag through `TranscriberDragHandCursorModifier` and `DragHandCursorOwner` in `design-system/atoms/drag-hand-cursor.swift`. The plus keeps the arrow. The plus and the grip both show where the margin left of the text holds the whole handle, and the pages that hold the editor leave at least that margin at every zoom. Under 44 points of margin only the grip shows, as the last resort, and the block menu starts with Insert below. The lifted card of a dragged block starts one step in and runs to the right edge of the column. The lifted card stands under the drop line, so the whole line shows.
- **Page actions.** `TranscriberPageActions` is a tier 1 molecule for the always-visible 48 point action row beside the meeting tabs, on the transcript tab and in the All meetings list.
- **Action item row and time link.** `TranscriberActionItemRow` gains the editable block variant with fixed 136 point owner and 90 point due chips plus a timestamp chip. Where fewer than 200 points would be left for the heading of the action items, the switch, count and meter stand on a line under it. `TranscriberTimeLink` gains the compact chip variant used by timestamp links and chips that seek the saved recording player.
- **Action bar.** `TranscriberActionBar` keeps the shared 38 point height and adds the saved status treatment (`Saving` then `Saved on this Mac` after readback) and the board 9 key caps.
- **Action panel.** `TranscriberActionPanel` gains the block action menu rows (Turn into, Color, Duplicate, Move to, Copy link to block, Delete, Ask about this block, Improve), the Turn into and More types pages, and the two-column slash inserter with Meeting, Text, Lists and Other blocks groups. Every dropdown, submenu and picker still opens through the shared action panel.
- **Suggestion card.** `NotesSuggestionCard` shows the skill title, provider label such as `Ask · On this Mac`, proposed text and the quiet Discard and primary Accept actions, with pending and error notices and Retry.

### Search highlight separation

The notes search target renders matched ranges through 011's shared `TranscriberSearchHighlight` logic and `searchHighlight` role with `TranscriberMatchCount` wording. Selection plate, citation highlight and playback row tint keep their own roles and never imitate a search match. No private tint helper exists in the notes editor files.

### Motion and Reduce Motion

Motion values live in `NotesBlockMotion` and `NotesEditorMetrics`: handle and bubble reveals, panel fades, the 1 degree drag preview tilt, drop indicator movement, block reorder, suggestion card transitions and auto-scroll. With Reduce Motion on every duration collapses to zero, the preview does not tilt, the drop indicator stays a plain 1 point line and scrolls snap, while every function stays the same. `NotesEditorMetrics` holds all board geometry in unzoomed points.

### Dark theme rules

The notes editor uses the one Dark appearance: raised surfaces, list borders, semantic text roles and the shared focus ring. The Ask suggestion and writing skills use the app's own Ask model configuration through an injectable generator, with no network client of their own and everything local to this Mac.

---

## 10. ONBOARDING SURFACES

The first-run onboarding window is 800 by 560 at 100 percent with one Dark appearance. It shows one checklist page titled Set up in three minutes. `SetupChecklistLogic` lists seven steps for a full setup in this order: Speech model, Microphone, Try your voice, Sound of the call, Dictation key, Write in other apps and Your calendar. A use case lists fewer steps where a step does not apply. Each step opens in a card under its row. No page draws `TranscriberSetupSteps` now.

- **Layout.** No rail stands beside the content. A top bar holds the brand mark and Transcriber at the left and Finish setup later at the right, or Close once every step is done. Below it, a centred column of at most 604 points with 20 point horizontal padding, 24 points at the top and 32 points at the foot holds the title, the count with Everything stays on this Mac or Select a step to change it, the progress bar, the What you use it for line with Change, and the checklist rows. A step opens in a card under its row, indented 40 points from the column edge, with 8 points above it and 16 points below it. The page scrolls as one page in its resizable window.
- **Tokens in use.** Page `backgroundBase`, raised cards `backgroundRaised`, selected cards `surfaceSelected`, controls `surfacePrimary`, hairlines `listHairline`, card and control borders `surfaceBorder` and `borderStrong`, primary fill `surfaceSelected`, selection marks `accent` with `onAccent` ink, text roles `textPrimary`, `textRow`, `textTertiary` and `textLabel`, live dot and waveform `recording`, granted state `success` and `successText`, and errors `destructiveText`. Unselected check boxes use `backgroundBase` fill with a `borderStrong` edge. No raw hex value or literal colour sits in onboarding or its components. The onboarding-specific type weights (`bodyMedium`, `calloutMedium`, `calloutSemibold`, `captionSemibold`, `title2Semibold`) and the `setup` length roles are exported in `tokens.json`, and shared spacing, radii and glyphs come from `TranscriberTheme`.
- **Type.** Inter throughout: 24 semibold at 30 point line height with -0.6 point tracking for the setup title, 14 regular at 20 point line height for the setup subtitle, 14 semibold for card and section titles, 13 semibold for row titles and primary labels, 13 medium for secondary copy, 12 regular, medium and semibold for labels, helper text, chips and metadata, 20 medium at 26 point line height for the practice transcript, and 18 over 11 medium for the enlarged key cap. No weight above semibold.
- **Motion.** A card opens and closes with `TranscriberMotion.navigation` through `TranscriberMotion.animation(_:reduceMotion:)`, permission status changes use the same motion, and the practice timer and live waveform update only while listening. `accessibilityReduceMotion` freezes the waveform to its static envelope and removes transitions and press feedback.
- **Components.** `TranscriberSetupSteps` (Setup steps, tier 2, `TranscriberSetupStepsModel` and `TranscriberSetupStepsLogic`) owns the catalogued rail and its 195 point metrics. No page draws it now. `TranscriberSetupChecklistRow` draws one row of the checklist the setup page shows. `TranscriberKeyCap` adds the chip and preview styles and the pressed state, and `TranscriberShortcutHint` forwards its style and spaced glyphs. `TranscriberListRow` adds the `setup` layout with 64 point rows, trailing status and action accessories and the `trailing` slot, and the 68 point `setupControlRowHeight` for a row carrying an inline control such as the meeting start choice. `TranscriberPaneHeader` adds the `setup` heading style. `TranscriberFieldStyle` adds `SetupMetrics` for the 36 point name field with an 18 point leading glyph and keeps the shared boxed focus ring while focused. `TranscriberSegmentedControl` uses its existing `regular` size for onboarding, with a 30 point track, 26 point segment and 2 point inset. `TranscriberCard`, `TranscriberNotice`, `TranscriberButtonStyle` and `TranscriberIcon` are used unchanged.
- **Onboarding views.** Each checklist step opens its card under its row. The name and use choice stand above the list behind Change: the Your name field and four selectable use-case cards in a two-column grid with multi-select semantics and an Everything toggle that restores the prior selection. The Speech model card compares two speech models with size, language and speed and shows the real download snapshot as percentage, 6 point track, byte line, time left, pause and the continue-while-downloading line, with ready, paused and failed retry states. The Microphone card holds its reason, Allow microphone and Skip microphone. The Try your voice card pairs the live microphone level with the provisional transcript, timer, device name and a `TranscriberNotice` discard line, and never saves the practice. The Sound of the call card holds the System Audio row, or Screen Recording where the app uses it, and the When a call starts choice with Ask me and Manual that persists to the meeting prompt preference and never starts a recording. The Dictation key card holds the Input Monitoring row, the shortcut recorder with its enlarged key caps that fill as keys are pressed, release to set, Escape to cancel and the supported key chips, and the practice dictation below the recorder. Write in other apps holds the Accessibility row. Your calendar holds calendar access. With every step done the title reads You’re ready, and Start meeting where meetings are chosen and Open Transcriber stand under the list with the quick reference of workflow shortcuts, where the shortcut row reads Record a thought without dictation. Without a microphone the practice card names No microphone.
- **Mobbin patterns and original gaps.** The flow adopts the approved Mobbin patterns per step: selectable cards, calm waiting copy, key caps as the teaching object, permission priming with the Everything stays on this Mac line in the count row, live practice feedback and a ready state with next actions. It avoids accounts, upsell, trials, team invites, pre-ticked data-sharing toggles and anonymous dot rows. The three original gaps are built as approved: the model download card, the shortcut recording field with filling caps, and the macOS Accessibility and Screen Recording permission rows with waiting states and recovery.

---

## 11. LIBRARY PAGE COMPONENTS

The library pages add two shared components and extend five existing ones. `Line-numbered editor` (`TranscriberLineNumberedEditor` and `TranscriberLineNumberedEditorLogic`) draws the Templates Output layout when it is shown as text, with a line-number gutter, a monospaced native editor and an optional error line band. `Sample notes preview` (`TranscriberSampleNotesPreview`) draws the reading-type sample notes card with title, date, the shared Avatar stack's decorative reading part `TranscriberDecorativeAvatarStack` on `TranscriberBrowserMetrics`, and attendee names, Summary, numbered Decisions and checkbox Action items with owners and dates, with the choice of sample beside its caption.

The updated components keep their own contracts: `List row` gains the below-title subtitle slot for template metadata, `Tag group` renders the count trigger (`3 tags`) as a shared `countTrigger` style that opens the full-name keyboard panel, `Editable table` gives every row and the header the same room for the check box while words are marked, so the box stands inside the row, and aligns a folded meeting date under its column, `Action bar` carries the primary Escape cancel hint and drops its secondary action first when tight, and `Notice` carries the error repair action as an outlined button. The shared search highlight on People names, Dictionary word and replacement cells and Dictations row text, and the one `TranscriberMatchCount` style in the fixed trailing column, follow section 5. Dark only, local only, and every menu remains the shared Action panel or Menu panel.

---

## 12. FLOATING SURFACES

The floating surfaces (call notices, the Meeting now veil, the notch instruction and its preview, the recording island, and the recording indicator style picker) share one token role map, one type ramp and one set of component metrics. Every board maps to an existing `TranscriberTheme` colour role. The Meeting now ground adds the artwork opacity token `desktopDimReducedTransparency` at 0.75 for Reduce transparency.

### Token role map

- Backgrounds: the notice and overlay cards use `backgroundRaised` with a 1 point `surfaceBorder` edge over `backgroundDeep` or `backgroundBase`. Every panel under the camera, the notch instruction among them, is `hardwareBlack`. The style picker rows use `surfacePrimary` with `surfaceBorder`, and the preview fields use a `listIron` to `surfaceSelected` gradient with a `listBorder` edge.
- Meeting now ground: a blur theme over the live desktop keeps the blurred ground and the 0.55 dim floor with Reduce transparency off. With it on, a plain `backgroundDeep` layer at `desktopDimReducedTransparency` 0.75 dims the sharp desktop without a blur view. A preview with `coversDesktop` false keeps the opaque ground. Other theme backgrounds and the opaque card do not change.
- Text: titles and primary labels use `textPrimary`, messages and explanations use `textRow`, metadata and placeholder marks use `textTertiary`.
- Actions: primary actions use `surfaceSelected` with a `borderStrong` edge and `textPrimary` words. A floating notice fills only the safe default of the countdown. Its join or start button is the neutral `TranscriberSplitButton`: `surfacePrimary` with a `surfaceBorder` edge, the platform's icon in its own colours and, with other ways to answer, a fine divider and a chevron. Secondary bordered actions use `surfacePrimary` with `surfaceBorder`. Quiet actions use no resting fill.
- Status: the timed countdown strip uses `info` and turns to `warningText` in the final three seconds. The Meeting now clock and status line turn `warningText` in the final three seconds and keep their words. The review lead line uses `warningText`. Recording dots, waveforms and the classic recording capsule use `recording` with `textPrimary` controls. The state word that opens a notice's second line is `recording` for a meeting or recording that is on or starts, `textRow` for a meeting not started yet and `warningText` for a call that ended. The recording island keeps the camera housing black through `hardwareBlack`, draws its bars and stop in the recording accent, its pause in `textPrimary` and its trash in `textRow`.
- Focus: the shared focus ring is 2 points of `accentText` outside a 2 point gap, shown only after keyboard navigation moved focus and cleared by a pointer press. The selected style row uses a 2 point `defaultAccent` inset border so selection and focus never look the same.

### Type, spacing and radii

- Type: call notice titles are 14 medium over a 13 regular second line, with the large control's 13 medium actions. The Meeting now title is 24 medium (`title1`) with a 14 body status line and a 14 semibold Capture label. The notch review request is 13 medium with a 13 semibold Review needed lead line. The picker title is 18 medium (`title3`) with 14 semibold row names and 12 regular descriptions.
- Spacing: a call notice is one low row, 544 points wide, with 20 at the sides, 16 above and below, 4 between its two lines and 16 between the words and the 36 point actions. Only a row without room puts the actions 12 under the words. The close control is 18 points at the top right corner and takes no room. The Meeting now card inset is 28 with 24 points of outer clearance and 12 between blocks, and the Capture label sits 8 above its switch. The recording island keeps one 12 point gap between what is drawn, from the discard bin glyph to the 70 point label, the nine-bar waveform, the pause glyph and Stop's plate, and the same 12 points at each end. Its label is one 12 point line, and a notice widens the label to the left, up to 400 points, so the sentence reads in full while the waveform, pause and stop stay in place. Beside a housing the notice gets a second line that names the meeting. The floating island keeps 3 points of clearance from the screen edge. The picker row is 166 points high with a 12 point gap between preview fields.
- Radii: call notice cards 16, the Meeting now card 20, the floating recording island a full capsule and the housed island 12 bottom corners, the picker rows 12, preview fields 8.

### Zoom

Notices, the meeting prompt, the island, the notch, the question panel and the live transcript are the same size at every window zoom and every window width, and so are the menus that open from them. Meeting now is the one exception: the whole card grows by one factor, 708 wide at 150 percent.

### Motion

The floating surfaces add no new motion. The notch preview collapse keeps its 0.2 second ease-in-out that Reduce Motion skips, and the style picker previews are static. Countdown and Undo remaining times update once per second with tabular digits.

### Components

- Call notice: `TranscriberCallNotice` with `TranscriberCallNoticeLogic` in `design-system/organisms/call-notice.swift`.
- Split button: `TranscriberSplitButton` in `design-system/organisms/meeting-now-overlay.swift`, with the primary face on Meeting now and the neutral face on a notice.
- Capture mode switch: `MeetingCaptureModeSwitch` with `MeetingCaptureModeControl` in `design-system/molecules/capture-mode-switch.swift`.
- Meeting now overlay: `MeetingNowOverlay` with `MeetingNowLogic` and `MeetingNowMetrics` in `design-system/organisms/meeting-now-overlay.swift`.
- Recording island: `RecordingIslandView` with `RecordingIslandLayout` in `recording-island.swift`.
- Notch instruction: `NotchLiveInstructionView` with `NotchInstructionLogic` in `design-system/organisms/notch-instruction.swift`.
- Recording indicator style picker: `RecordingIndicatorStylePicker` with `RecordingIndicatorStyleLogic` and `RecordingIndicatorStyleMetrics` in `design-system/organisms/recording-indicator-picker.swift`.

---

## 13. SETTINGS, SHORTCUTS, MODELS, ABOUT AND SIDEBAR PATTERNS

- **Settings page.** The Settings header carries Find, Ask and the screen's one Actions button, whose panel lists the open section's own commands before the page's, the search field stands at the top of the section list, or over the page where the list gives way to the menu, and the sections are a 180 point side list from a 1024 point main window and one pop-up menu over the page below it. While a search runs, no row of the side list keeps a selected plate. Each pane opens with its section name in one page bar over its hairline, About with `SettingsPaneTitle`, and draws its groups as a flat form of `SettingsGroup`: a gray heading in capitals over rows with a hairline between them and a hairline under each group, in a column that starts under the section name and stops at 784 points. A row that opens something is one button over its full width with a hover plate. A status line under a Settings menu ends on the control's right edge: the word, then its button. A Settings warning stands in the page's fixed head with its own height, and nothing scrolls under it. Past a 1920 window the section list and its page stand centred as one group.
- **Settings search field.** The page has one search field, at the top of the section list, or over the page below the list width. It reads `Search settings and models…` on Models, `Search settings and shortcuts…` on Shortcuts and `Search settings…` on every other section. Models and Shortcuts draw no field of their own and filter their rows from that field's query both ways. Models keeps its category menu on the line under the field, or on the line of All models while a model is open in one column. Shortcuts keeps its conflict chip on that line, and takes no line without a conflict. With words in the field, the matching rows stay the section's own and the other matching settings and shortcuts follow them in the same list, which the arrow keys walk on into from the last row. When none of the section's rows match and something else does, the settings results take its place. A model hit from any section selects that model, not only its category. Over the page the field takes the width and the edges of the column under it: the 784 point form column on every form and over search results, and the 1240 point column less its 16 point text inset on Models and Shortcuts. The side margin is the 20 point page bar inset, and 16 on Models and Shortcuts.
- **Settings search.** One named header shows the query in quotes with its count, one source group heading per tab carries its tab path and count, and the Go to setting and Clear hints sit beside the `TranscriberKeyCap` glyphs. The first hit renders the same `TranscriberSetting` and `TranscriberSettingControl` as its tab, reporting the actual missing grant with one Review access action and the readable model value with its destination such as View local models. The setting control's label reason and inline Review access recovery come from `TranscriberSettingAvailability` slots shared with the settings rows and shortcut rows. Shortcut results carry scope, On or Off availability, key cap and parent group. Matching text draws the shared `TranscriberSearchHighlight`. The header total and source group headings count result records (`7 results`, `path · N`), and the action bar of Shortcuts counts the listed rows, `N shortcuts` or `N of M shortcuts` while the field filters them. A found history row carries its Clear… button and the same question as the form.
- **Settings tabs.** General permission rows explain which actions need the microphone beside their labels, destructive history clears name their scope and what survives, and the sync label leads with the data type. Dictation locked values stay legible and state their unlock reason and model route. App formatting stands as form rows in one card, with its explanation under the card. Meetings places the summary provider, the amber `TranscriberNotice` destination disclosure naming transcripts, notes and participant names and the Meeting context state above the provider credentials, adds one Jump to section `TranscriberActionPanel` trigger, reads the mic bleed threshold as a percent and groups muted apps under a Muted apps disclosure with its count. The Jump to section panel ends 12 clear of the edge and cuts a longer list on whole rows. Appearance wraps its icon grid with visible focus and accessible names, shares one hover-shortcut availability rule between the form and search, and trims preview margins. Experimental groups Computer Use with its planner enablement, separates backend readiness from alternative setup
- **Shortcuts.** Area headings and Options use the prominent shared heading form. Global rows carry their own enablement switch, availability word, reason and Review access recovery action. Binding edit stays separate from activation. The amber conflict count starts Replace shortcut when one conflict exists and visits each conflicted row in table order when several exist, wrapping after the last. The selected row names the competing fixed action and offers Replace shortcut. Fixed availability reads quietly in its own column. Search results draw the shared highlight, the action bar counts the listed rows and reads `N of M shortcuts` while filtered, and Escape cancels capture before clearing search. A recording keeps every key, also over a query in the page's field.
- **Models.** Category headings use the prominent shared heading form, and each heading and its hairline leave with the first row in a short list. The name stands whole on its line with its state as plain text: in a wide row the chips leave the name line first and stand under the name, in a narrow row they leave the row, then the end of the name gives way, never the size, and a narrow list takes a narrower state column. Every model row names the company that made the model, quiet and never cut: in a column of its own before the size from a list width of 560, under the name in a narrower list, and on the second line of a model row in any menu. A hosted model has no size, says under its name that it sends audio, and reads Not connected, Connected, Active or Off in Privacy mode, with Connect or Use as its one main button. The inspector lists every feature sharing one download through `TranscriberModelUseList` and keeps the per-category status column independent. Changing the active use stays separate from guarded removal, which confirms the shared file, affected features and disk space. The list and its details pane rest on whole rows with the 24 fade and More below, and a status word or a letter mark is never cut. While a model downloads the row carries the percent and the pane says the bytes and one line of facts, with the precision unlock reason. The update notice names the installed build as the alternative. Model variant, language and precision share one field column, destructive actions sit in their own group, and each chip chevron has a distinct target. The shared `TranscriberPopUpButton` language contract opens the panel on its checked value, fits whole rows, indicates scrolling and traps focus, and Settings and Models render it through `TranscriberSettingControl`. System Language reads System in the row with the full resolved language on a second pane line.
- **About, notices and sidebar.** Start meeting is a quiet row like Search and takes its plate only under the pointer. Resting names and glyphs in the sidebar, and every action in the action bar, use `textRow`. A selected row keeps its white name, and headings stay dimmer. Every count stands directly to the right of its word in the one shared count part, at the metadata size in the quiet `textTertiary` ink, which keeps at least 4.5:1 on the column, the hover plate and the selected plate. The mark at the right of a row takes the room it draws and keeps none while it draws nothing, so a count gives way only when word, gap and count do not fit beside what the row really draws there. The full sidebar list says `More above` over its top while rows hide there, as it says `More below` at its foot. A sidebar section heading leaves with its first row. A row that holds folders draws its arrow at the right end of the row, and folder rows draw no count, so the Meetings icon and name stand on the line of the other pages. The arrow of a folded row that holds the selected folder turns to `accentText`. A cut folder name or live-meeting title is measured by `SidebarNameProbe` and appears whole in `SidebarNameTipOverlay` after `TranscriberBrowserMetrics.hoverDelay`, which is 500 ms or zero in render state. The wrapping overlay sits 4 points right of the row. It uses a `callout` `textPrimary` title and an optional `caption` `textRow` detail on `backgroundRaised`, with a `borderStrong` hairline and a `cornerMedium` radius. `SidebarViewMetrics.dragChipMaxWidth` caps it at 320 unzoomed points and the available width caps it too. A name that fits keeps its `.help` system tooltip and a cut name suppresses that tooltip. Leaving either row clears the overlay. For folders, a press or menu sets `quietName` and a drag suppresses the overlay. The delayed probe also declines to show when `TranscriberMenuPanelHost.shared.isOpen` is true at completion. Folder rows alone use press and menu dismissal. The live-meeting row does not inherit it. The sidebar Settings row opens the Settings page like any other destination and is selected while it is open. It stays on one line beside the compact `TranscriberUpdateBadge`, whose right edge stands on the row's trailing edge and which is its own button that opens About for an app update or Models for a cleanup model update through the shared `TranscriberUpdateBadge.Status` rule, and is named View available update for an app update. About draws `SettingsPaneTitle` with the tagline under it, one version block naming the available and installed versions with an Open updater action calling the existing updater, a compact Support card and a Local data and licenses card, with full credits behind Acknowledgements. Sidebar section headings drag Library, Capture and App as whole blocks in the saved order. The folder grip and these headings show an open hand on hover and request a closed hand from their existing system drag sessions. macOS owns the pointer during those system drags, so the closed hand remains only as far as the system allows. Release, cancellation, a hidden handle and a window without the keyboard restore the arrow. Whole rows keep the arrow because a click opens them. App carries Chat, Terminal and the model preparation card, Search and Start meeting stay at the top and Settings stays at the foot. Number keys, the View menu and the rail follow the shown destinations. Heading and movable-row menus offer Move section up, Move section down and Reset sidebar order, with VoiceOver actions and Reduce Motion support. The notices sheet pins Done with a comfortable target, names the current section in its header, adds a `TranscriberActionPanel` jump menu and distinguishes external Open links from inline disclosures.
- **Person details form.** Each label stands beside its input in one column. In a form too narrow to hold an ordinary value beside that column, every label stands over its input, which then takes the whole width.


## 14. PAGE HEADER ACTION BAR AND PEOPLE TABLE

- **Action bar as page header.** A list page's `TranscriberActionBar` is its first row, never a bar along the bottom edge. `TranscriberActionBarPlacement` sets the surface: `header` paints `backgroundBase` with no rule so the bar and the search row or pane header beneath read as one header block, `headerWithRule` adds a bottom hairline on a page with no header row of its own, and `footer` keeps the raised fill and top hairline for global search and the chat history column. The meeting page keeps `header`, directly under its path bar on every meeting state, and its Command-K panel drops from the Actions button there. The dashboard draws the bar once along the top of the detail column. The primary action is a quiet label beside its key cap. It takes the filled style through `primaryProminence` only when it is the one thing an empty page asks for, as New template is on an empty Templates page. A page whose rows end further in passes `trailingInset`, so the last key cap ends on their edge, and a hint nothing can press is gray words. The bar is 38 high with its glyph and the title in 13 semibold at 12 on every page, and the glyph stays when a count stands beside it. Quiet actions are 12 medium in `textRow`, the first one in white and a disabled one in `textTertiary`. A tight bar gives up its parts in one order: notice or tip, the Find hint, key caps, the second action, then count or context. A bar on two lines has room of its own and keeps the second action there, without its key cap. Ask leaves last, only when neither the one-line nor the two-line action form can hold it. Those three never leave, four actions go to a second line, and Undo and Redo of the notes stand after the saved status. A header with an open draft puts the label on a line of its own above Cancel, Save, Ask and Actions when they do not fit on one, so the page, the item, Unsaved and the error count are never cut for a button. Escape runs the bar's Cancel wherever the caret is, a multi-line editor included. Every page with a draft shows the same status, `Unsaved` with an amber dot once something changed and `Saving…` while it saves, with the error count beside it. Cancel rests while there is nothing to cancel. The label uses `calloutSemibold`, the 13 point secondary heading role, and scales once with the zoom. Find on the Settings form pages is the filled action, as the General board draws it. `TranscriberActionPanelOverlay` takes the same placement so the Command-K panel drops from a header bar's Actions button and rises over a footer bar.
- **People columns.** The meetings count right-aligns in a column measured from four digits, and the voice column is measured from its widest label so the play button and waveform line up on every row. The table width leaves room for an always-visible scroller, so the selection plate stays inside the list edges. Last met reads the newest meeting the person is linked to by any route, the same set the count and the folded list read. The People tree line runs through without a gap. Meetings also leaves whenever the Name column is narrower than an unnamed voice's meeting title, at any width. Email stays while it holds 180 points. An address it cannot hold whole draws an empty cell, and help and VoiceOver keep it. A typed address is never cut and moves under the name.
- **Folded meetings.** A person's meetings fold out under a 1 point indent guide, their dates start in the Last met column in its value type, and a `showMore` child row names how many remain and folds out the next twenty.
- **Hand-set email.** The email cell edits in place like the name. Edit email sits in the header beside Rename while a person is selected, with no key cap, and in the Actions panel. In a window too narrow for both the header keeps Rename. A malformed address keeps the field open with an inline error under the row. A hand-set address is stored as the person's own identifier, calendar sync never replaces it, and its source chip reads Manual. Clearing the field removes it.
- **One field in every form.** A row of an editable table draws all its forms in one container, `TranscriberTableRowLayout`, so a zoom or a narrower window moves a field and never builds it anew. The caret and the typed text stay, and nothing is saved by the change. This holds for the Dictionary's columns and stacked rows, its insertion row, and a People email that moves between its column and its own line. The own line starts at the row's edge.
- **Templates layout.** The template list takes about a quarter of the page between 200 and 268 points, and the document is centred in the space beside it, with 24 point page margins and a 16 point top inset. A template is one document: its fields keep the editor measure, and the sample result stands beside the Output layout where the document holds 440 points of layout and 360 of sample, else under it. The layout is the notes block editor in a boxed `backgroundRaised` surface as high as its text, with room for the plus and grip inside its left edge and a `destructiveText` edge while it has an error. A placeholder is a chip in `surfacePrimary` with a `surfaceBorder` edge that carries its readable name over the stored characters, and a broken one stays in `destructiveText` on a tinted line. The plates of the list stand 12 points from the sidebar and the scroll bar lies in the page margin. The drawn layout numbers its source lines left of the plus and the grip, and rings its well while the keyboard is in it. A bar with no room for the draft's name leaves it to the document title. In one column an empty library keeps the invitation under the starters, and only that button is filled. The list rests on whole rows with the 24 fade and More below. The read-only notice of a starter is a neutral card with a `borderStrong` edge, corner 12 and a warning triangle.

- **Insights chart.** The chart footer names its peak by what a bar holds: Busiest day, Busiest week with its range, or Busiest month. Stacked, the Typing suggestions figures stand on the columns of the All time strip. Show all types stands under the meeting type donut, on the line of the legend's last row.

### Editable Insights cards

Insights keeps its eleven existing cards and their standard rows. Period totals stands alone, Daily activity shares with Dictation streaks, Dictations by app shares with Meetings by type, Dictations by model shares with Typing suggestions, and Achievements, Most-used words, All time totals and Curiosities follow. Two neighbouring half-width cards share a row, a lone half-width card takes the whole row and a narrow page takes one column. A card keeps its content and its width rule when the person moves it.

There is no editing mode and no second page. A grip and a Hide button appear over the card under the pointer or keyboard focus. The grip and the heading start a drag, while the chart, buttons, fields and disclosure keep their own actions. They show an open hand on hover and a closed hand throughout the drag from the region that started it. Release, cancellation, a hidden grip, a vanished card and a window without the keyboard restore the arrow. The Curiosities disclosure keeps the arrow because a click expands it. Other cards close the gap at a crossing and a drop mark names the insertion. Escape cancels the drag and restores its origin. Arrow keys on a focused card move it earlier or later, and Move earlier, Move later and Hide are VoiceOver actions and right-click actions too.

The Cards button in the Overview row stays visible in every form, including the tightest two-line row. Its `TranscriberMenuTrigger` lists every card with a mark for shown and hidden, says when a shown card has no figures in this period, and ends with Reset layout. The Actions panel offers the same rows. Hidden cards leave the page and return to the same stored place. All hidden cards produce one message with another Cards action. The order and hidden names persist under `insightsCardLayout.v1`, which stores names only. A damaged or older value falls back without being rewritten until the person makes a change, and a card a later version adds appears at its standard place.

Command Z and Shift Command Z undo and redo each move, hide, show and reset. Hiding also offers Undo in the message. These keys leave fields, charts and every open panel to their own meaning. Layout, keyboard focus and the drag target join `InsightsCardsInputs`. Drag offset and pointer hover stay outside it, so continuous movement does not describe the cards again. The direct-child `InsightsCardFlowLayout` keeps card identity through a reorder. Controls use `TranscriberGripDots`, the shared button styles, `TranscriberMenuTrigger`, `.transcriberItemContextMenu`, semantic theme roles and component metrics, not a private menu or raw sizes.

- **Calendar forms.** Calendar forms share the raised card and keep destination and validation feedback visible.
