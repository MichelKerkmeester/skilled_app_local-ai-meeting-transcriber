---
title: "Skilled Transcriber Design Reference"
description: "Visual reference for Skilled Transcriber's one Dark appearance, design tokens, brand assets and current UI constraints."
trigger_phrases:
  - "Skilled Transcriber design reference"
  - "design system tokens"
  - "visual language"
  - "brand assets"
importance_tier: normal
contextType: general
version: 1.0.0.0
---

# Skilled Transcriber design reference

> Visual reference for the one Dark appearance, the design tokens, brand assets and current UI constraints.

---

## 1. OVERVIEW

Open `design-system.html` in a browser. It is a visual reference of the one Dark appearance. It loads the repository’s bundled Inter fonts locally; no remote font service is used. The **Dashboard & Notch Patterns** section records the UI work in PR #584, updated October 8, 2026.

For a local preview, run the server from the repository root:

```sh
cd app && python3 -m http.server 8767 --bind 127.0.0.1
```

Then open [the local preview](http://127.0.0.1:8767/design-system/design-system.html#typography).

Designers start at [`START.md`](./START.md). It names the token table, the copy file, the recipe and the component page for each kind of change. The six recipes stand in `sk-code--skilled-transcriber/recipes/`.

---

## 2. STYLE REFERENCE

Skilled Transcriber is Dark only, and Dark follows one measured Style Reference, Raycast. The reference, with its source page, sits in [`styles/raycast/`](./styles/raycast/), and [`styles/mapping.md`](./styles/mapping.md) maps every token to its `TranscriberTheme` role, with the text hierarchy, the accent decision, the contrast table and a ledger of every Raycast rule as applied, adapted or not applied. Read the mapping before choosing a color, radius or depth. `TranscriberModeStyleTests` reads its role map and fails when a theme value drifts from it, so a changed value changes the map in the same commit. The Light, Follow System and Ultra Dark modes and their Granola and Warp references were removed.

The Veil port maps its concepts onto these same tokens in the Veil rows of [`styles/mapping.md`](./styles/mapping.md). [`styles/veil-provenance.md`](./styles/veil-provenance.md) records the licence basis, the operator decisions that bound the port and the one-line provenance notice every ported file carries. The motion and artwork tokens in section 9 of `TranscriberTheme` serve the ported overlay artwork only. Chrome keeps the colour roles and `TranscriberMotion`.

---

## 3. TOKEN TIERS

The theme has three tiers. `TranscriberPalette` holds the raw values, `TranscriberTheme` names what each one means, and a component's own `Tokens` or `Metrics` enum holds its local sizes. A screen reads the semantic roles only. A raw hex value lives once, in the palette, and [`styles/mapping.md`](./styles/mapping.md) section 8 records the arrangement, the two rules that keep the tiers apart, and the pane-title, control-height, hairline and icon roles the audit found missing.

[`tokens/tokens.json`](./tokens/tokens.json) publishes the same tokens in the W3C design tokens format, laid out as four Figma variable collections: Primitives, Roles, Metrics and Motion, where Motion holds the `chrome` and `chart` groups. Roles alias their primitive, and a translucent or derived role carries its resolved value. Lengths export as dimension values in px at actual size because Figma has no zoom, and times export as durations in s. Opacities, shares and scales stay plain numbers. Every token carries its meaning as `$description` from the catalog, and a token with a replacement carries `$deprecated` naming it. The Metrics collection also carries the `motion`, `easing` and `artwork` groups the ported overlay artwork reads. Swift stays the source and `TranscriberTokenCatalog` in `design-system/tokens/token-catalog.swift` is the one list. `DesignTokenExportTests` builds the export, the token tables in [`DESIGN.md`](./DESIGN.md) section 2a and the swatches in [`design-system.html`](./design-system.html) from that catalog, and fails when a committed file differs, printing the command that regenerates all three. So a token change and its publications land in one commit, as the role map does. The hand-written role map in [`styles/mapping.md`](./styles/mapping.md) stays unchanged as the independent check on colour values. No Figma file exists yet, so nothing imports it today.

---

## 4. CURRENT VISUAL LANGUAGE

Inter is the app-wide text family, as the Raycast Style Reference sets it.
Use `TranscriberTheme.font` and semantic typography helpers in SwiftUI; use
`AppFonts` in AppKit. This includes onboarding, chat, settings and auxiliary
surfaces. Phosphor icons draw as SwiftUI vectors through `TranscriberIcon` and its stored-name
wrapper `TranscriberStoredIcon`. Code retains a system monospaced font, and rendered answers draw
inline code through the 14 point monospaced `inlineCode` role. The bundled regular,
medium, semibold, bold, italic and bold italic faces use shared registration and caching,
never per-render I/O.

| Role | Size / weight |
| --- | --- |
| Page title | 24 medium |
| Section title / smaller title | 20 / 18 medium |
| Pane title | 15 semibold |
| Headline | 14 semibold |
| Reading | 16 regular; maximum column 720pt |
| Body / settings label | 14 regular |
| Callout | 13 regular |
| Helper / warning | 12 regular / medium |
| Settings group heading | Pane title in cards and 12 semibold in the form |
| Metadata / keyboard hint | 11 medium |

Keep the feel quiet and tactile: layered surfaces, restrained borders, rounded
controls, readable hierarchy and clear pressed/selected states. Depth must
serve interaction, without expensive decorative blur, animation or shadows.
Keep native keyboard navigation, focus, IME, selection and undo intact. Honor
Reduce Motion. Font and palette changes must not rebuild view identity or
introduce background work.

### Zoom and rem tokens

The main window zooms like a browser through **View**, **Zoom In** (Command =
or Command Shift =), **Zoom Out** (Command -) and **Actual Size** (Command 0),
in the steps 67, 75, 80, 90, 100, 110, 125, 150, 175 and 200 percent. The
level is local presentation, kept in UserDefaults under `dashboard.zoom.v1`. The
menu shows and stores this step alone. The factor every length takes is the step
times the fluid scale of the main window, described under
[Fluid scale](#fluid-scale).

Every size in the tables above is a rem token: a base value in points at 100
percent, multiplied by the zoom factor. `TranscriberMetrics` holds the type,
spacing, corner and reading-width tokens once, and `TranscriberTheme` reads them
through `TranscriberMetrics.live`. At 100 percent the factor is exactly 1, so every
token keeps its listed value bit for bit.

- Use the theme tokens and `TranscriberTheme.font(size:)`; they already scale.
  Wrap any other point literal of a main window view in `rem(_:)`, and never
  wrap a token or a theme font size a second time.
- Do not scale hairlines (0.5 and 1 point), opacities, durations, counts or
  weights. `rem` is for lengths only.
- Use `TranscriberTheme.textStyle(_:)` for a system text style and
  `TranscriberTheme.controlSize(_:)` for a native control, which steps through the
  control sizes instead of scaling.
- Compare a layout breakpoint in unzoomed points: scale the threshold with
  `rem`, as a CSS media query in rem would.
- The menu bar menu, the notch, the floating indicators, the floating
  transcript panel and the permission guides stay at 100 percent. Their hosts
  set `transcriberZoomExempt`, and shared controls inside them read
  `TranscriberMetrics.fixed`. The Insights share card always renders with
  `TranscriberTheme.fixed`, so its exported image does not change with the zoom.
- A zoom change must not rebuild a view: drafts, scroll offsets, open sheets,
  focus, IME composition and undo survive it.
- The main window minimum is 520 by 600 points at 100 percent and grows with
  the zoom step up to 90 percent of the visible screen, never with the fluid
  scale. Check new layouts at 200 percent with the window at its minimum.

### The length rule

No length is a free number. Every width, height, inset, gap, offset and font size
is a theme token, a step of the size ladder, a fluid page length or a named
constant of its component. Only border widths, hairlines of one point or less and
corner radii may stay plain numbers. A surface that keeps actual size (the notch,
the floating notices, the menu bar, the share card) takes the same roles through
`TranscriberTheme.fixed`. A length macOS itself dictates, such as the measured
notch or a window's smallest size, stays in points in a named constant with the
reason beside it.

The convention ratchet counts the free numbers of each file in three rules:
`freeRem` inside `rem()` or a theme's `metric()`, `freeFont` at a font size call
and `barePoints` in `frame`, `padding`, `offset` and spacing. A count may fall
and never rises.

### Size ladder

One kind of element has one size. The steps are in points at actual size.

| Kind | Steps | Where they live |
| --- | --- | --- |
| Control height | compact 22 inside a dense panel or row, regular 28 in a header or search row, large 36 | `TranscriberControlSize`. Only the setup window has 32 |
| Row height | sidebar 28, menu 32, list and table 36, two lines 44 | `TranscriberRowHeight` |
| Face | in a chip 18, beside a name 22, ringed, header, rail and transcript 24, person card 36 | `TranscriberAvatarSize`. A 24 point ringed face shows 22 |
| Glyph | micro 10 in a chip or metadata mark, small 14, medium 16, large 20, display 32 | `glyphMicro` to `glyphDisplay` |
| Type | 11, 12, 13, 14, 15, 16, 18, 20, 24 | the text roles above |
| Gap | stacked lines 2, glyph to label 6, between controls 8, within a group 12, between cards 16, between sections 24, between page parts 32 | `spacing2` to `spacing32`. 3, 5, 9, 10 and 14 are inner insets of shared parts, not page gaps |
| Card padding | dense card 12, card 16, roomy card 20 | `spacing12`, `spacing16`, `spacing20` |
| Corner | key cap 4, button and chip 6, field and row 8, panel 12, card 16 | `cornerTiny` to `cornerLarge` |

The settings rows (46 and 60), the onboarding rows (56 and 64), the notes rows
(40) and the Folders tree rows (32) keep heights their surfaces name.

### Fluid page lengths

`TranscriberFluidLength` is the Swift form of CSS `clamp()`. It takes a share of
the width of the page container, never of the screen, between two limits, compares
in unzoomed points, scales once and steps to a whole point. Its result is already
scaled. Use it only for page lengths:

| Role | Limits | Share |
| --- | --- | --- |
| `pageGutter` | 16 to 24 | 4 percent |
| `cardGap` | 12 to 16 | 2.7 percent |
| `columnGap` | 16 to 24 | 3 percent |
| `sideColumn` | 200 to 268 | 25 percent |
| `sidePanel` | 284 to 344 | 30 percent |
| `blockColumn` | 160 to 180 | 20 percent |
| `exampleColumn` | 284 to 344 | 37.5 percent |
| `dayHours` | 320 to 440 | 43 percent |

`TranscriberFluidLength.columns(width:column:gap:limit:)` gives the number of
cards in a line. The Insights cards use the column count of their content width.
Under a page of 900 points the cards stand in one column. From there the count is
the fluid column rule for the content width with a column of 360 points and the
page grid card gap, at most three. Three columns start at a content of 1112
points. The content is the page less two page gutters and never wider than the
wide column of 1240 points, centred, and the page bar takes the same edges.
Daily activity takes two of three columns. A row that cannot be filled shares
its width among its cards. A page marks its outer container with
`transcriberPageContainer()` and its content reads `transcriberPageWidth`. Without
a container the width is zero and every role takes its maximum, the size of the
wide page. A page length never sizes text, controls, rows or glyphs, which keep
their ladder steps.

#### Fluid scale

The whole app follows the width of the main window, as a stylesheet with a fluid
root font size does. `TranscriberFluidScale` in `zoom.swift` reads the window's
content width in points on screen:

| Window width | Scale |
| --- | --- |
| 1000 and narrower | 0.90 |
| 1000 to 1440 | a straight line from 0.90 to 1.00 |
| 1440 to 1920 | 1.00 |
| 1920 to 5120 | a straight line from 1.00 to 1.12 |
| 5120 and wider | 1.12 |

This replaces the earlier rule that controls and text never follow the width.
They do now, gently, together with every other rem length.

- `TranscriberZoom.factor` is the operator's step times the scale. The scale
  multiplies the step and never replaces it. The View menu, its percent label,
  the zoom commands and `dashboard.zoom.v1` hold the step alone.
- The scale moves in steps of 0.02, and a width has to pass a border by 8 points
  before the scale follows, so a resize neither lays the app out at every point
  nor flickers.
- Only the main window drives it, with its whole content width. Hiding the
  sidebar changes nothing and full screen counts as its own width. Closing the
  window keeps the last scale, and it is set before the first frame is drawn.
- Surfaces at actual size do not follow: the notch, the floating notices, the
  menu bar and the share card. Sheets, panels, menus and the other zoomed windows
  do.
- A window minimum takes the step alone. A minimum that held the scale could
  resize the window that the scale is read from. Breakpoints and pane widths
  still divide by `factor`, which changes nothing about the window.
- The scale alone never takes text under 11 points. It then stays at 11, or at
  the size the step gives when that is smaller, so the operator's zoom under 100
  percent works as before. Theme type roles, `nativeFont` and `textStyle` do
  this already. A font built by hand takes `TranscriberTheme.textSize(_:)`.
- Native controls have fixed sizes, so they step with the operator's zoom alone.
- A page length from `TranscriberFluidLength` divides by `factor` and scales
  once, so nothing is scaled twice.
- Tests and picture runs stay at scale 1. A picture names a scale with a term
  such as `@scale90`.

### Icons

The app draws its glyphs as **Phosphor** artwork (Phosphor Icons 2.1.1, `@phosphor-icons/core`
subset) in the SwiftUI vector form generated in the design system atom `phosphor-icon.swift`. A Phosphor frame is
**1.2 times** the SF point size it replaces, so the four semantic roles carry the optical
size directly: `glyphSmall` 14 (menus, actions panel, list rows, badges), `glyphMedium` 16
(sidebar, toolbar buttons, fields), `glyphLarge` 20 (headers, chat header, sheet titles)
and `glyphDisplay` 32 (empty states). A fifth role, `glyphMicro` 10, sits inside a chip or a metadata mark. All five go through `rem` like every other length.

Three weights are fixed roles: `glyphWeightLine` **Bold** is the default, `glyphWeightState`
**Fill** marks an active or selected state glyph and `glyphWeightDisplay` **Regular** is for
display sizes of 24 points and up. Bold's 1.25 to 1.5 point stroke matches Inter Medium and
the old SF medium glyphs. Regular is kept for the 32 point display glyph so it never draws
heavier than the title below it. A glyph takes the colour of the text row it sits in. It
is decorative by default and an icon-only control carries its own accessibility label. A
glyph that carries meaning on its own, such as a warning mark beside a title, passes its
`label` to the icon, as Radix's Accessible Icon does, because a label chained after a hidden
glyph is never read. A glyph in the label of an AppKit-drawn menu goes through
`TranscriberTheme.menuLabelSymbol(_:ink:)`, which inks it in the label's colour role, because the
menu button ignores the label's foreground style: `onAccent` on an accent split button,
`accentText` beside accent text and secondary text otherwise.

The twelve glyphs Phosphor has no single equivalent for compose a small badge at the lower
trailing corner (a `plus`, `gear`, `warning`, question mark, arrow, microphone,
magnifier, check, record, waveform, text or chat glyph). A clear gap, about one Bold stroke
wide, is cut out of the main glyph around the badge's outline, as the SF Symbols badge
variants they replace are drawn, so the two marks never run together. The meaning stays: a microphone
with a plus for `mic.badge.plus`, a waveform with an exclamation mark for a failed
transcription, and so on. Names that are stored as SF symbols in user data or shared
string tables (meeting template icons, chat skill icons, the `menu_bar_icon` setting and
the menu-label helper) are translated on read through one table built from the icon
mapping. An unknown name falls back to the system symbol and stored data is never
rewritten. The menu bar choices stay template images at 18 points.

Custom marks stay custom: the Quill mark. System-owned
art stays system-owned: the app icon, the status bar mark and Cotypist template, App
Shortcuts symbols, `apple.logo`, other apps' icons, brand logos and native controls.

Reference: Phosphor Icons 2.1.1 for the artwork and its Bold, Fill and Regular weight
system, with Untitled UI's Button and Badge leading-icon slots for how a glyph composes
inside a control. The generator, the pinned subset manifest and the translation table are
described in `scripts/generate_icons.py` and the icon mapping.

### Settings and copy

Use `SettingsSectionHeading`, `SettingsRow` and `SettingsNote`. Bounded
controls that are not menus occupy a 275pt trailing column with 20pt separation. Compact switches
keep intrinsic width. Text fields keep the 275pt column. A menu row reserves the width of its
card menu. Its label uses the room up to the menu. The menus of one
settings card share one width between 160 and 240 points, fitted to the longest
name in the card through `SettingsLayout.menuWidth`; a name longer than the
width cuts in the middle and stands whole on hover. A row that counts only
while a switch or choice is on stands 24 points further in under that row
(`isIndented`), stays visible and disabled while it is off, and its name says
which switch it depends on (`dependsOn`). Below 540pt of content width,
standard controls stack below labels. The section selector falls back to a
menu when needed.
Avoid repeating headings in subtitles; retain short explanations of consequences,
privacy and prerequisites. Put optional setup instructions in disclosures.
Never reduce body/helper sizes to conceal overflow.

Settings is a regular page of the main window with its own section navigation,
not a separate window. Its sections are General, Meetings, Dictation, Models,
Shortcuts, Notifications, Calendar, Privacy, Appearance, Experimental and
About, in that order. iCloud Sync lives in General, permissions and history
clears in Privacy, calendars in Calendar, Computer Use, Quill and Cotypist in
Experimental. The meeting-chat destination is labeled Chat and opens the
Chat page in the main window. See "Settings page and section navigation" below.

### Settings page and section navigation

Settings, Models, Shortcuts and About open as one regular page in the main window
content area beside the sidebar, chosen from the sidebar Settings row like any
other page. The page draws the Settings header, its own section navigation and
a search over every setting and shortcut, and it keeps section back and forward
history through `SettingsSectionHistory`. The shared section list is
`SettingsSectionsList`; the search field stands at its top from a 1024 point
window, and below that width the sections are one pop-up menu over the page
with the same field above the page. The parts live in `settings-page.swift`
(`SettingsPageView`, `SettingsTab`, `SettingsSectionHistory`, `SettingsWindowSearch`, `SettingsSectionsList`), and the visual reference is the **Settings Page and Section
Navigation** entry in `design-system.html`. The catalogued tab row follows Untitled
UI's Tabs in its `button-gray` type, with React Aria's keys and Radix's part
split. No page draws it now. Nothing from the references' CSS crosses over: every value is a theme role
or a `rem` step.

- **References.** The section list is a row list. No page draws `TranscriberToolbarTabs` now.
  - [Untitled UI Tabs](https://www.untitledui.com/react/components/tabs) gives
    the anatomy and the states of the catalogued tab row. No page draws that row
    now. The Settings page draws `SettingsSectionsList` instead, one
    `TranscriberListRow` per section with no glyph before its name.
  - [React Aria Tabs](https://react-spectrum.adobe.com/react-aria/Tabs.html)
    gives the keys and the accessibility of the catalogued tab row. The section
    list carries the accessible name "Settings sections". A click opens the
    section at once. The open section takes the selected fill through its row
    selection.
  - [Radix Tabs](https://www.radix-ui.com/primitives/docs/components/tabs)
    gives the part split and Home and End for the catalogued tab row. Its Root,
    List, Trigger and Content map to the catalogued `TranscriberToolbarTabs`,
    `TranscriberToolbarTabButton` and the open page. The Settings page maps its
    section navigation to `SettingsSectionsList` and the open section.

- **Header.** `TranscriberActionBar` in its `headerWithRule` placement: the
  `gearSix` glyph and Settings on the left, Find with Command-F, Ask with
  Command-J and Actions with Command-K on the right. Actions opens the shared
  `TranscriberActionPanel` under the button with its filter field, Find in
  settings, Zoom In, Zoom Out and Actual Size with their keys, and the eight
  sections with the open one checked (`TranscriberActionMark.on`). It is the
  screen's one Actions button and the one owner of Command-K. Models and
  Shortcuts keep a bar for their direct actions with `showsActions: false` and
  without Ask, and list their own commands first in this panel through
  `settingsSectionActions`. The page answers Command-J on every section with the
  header's own Ask, except while a shortcut is recorded, when Ask stays
  in its place, dims and takes no press.
  Opening it closes Jump to section and ends a shortcut recording, as Find does.
  As it closes, the caret goes to the page's search after Find or over a running
  search, and otherwise back to the field that held it, in the page's search or in
  the open section. Shortcuts gives it to the page's search when no field held it,
  and a recording the panel started keeps the caret out of every field.
- **Search header.** A full-width row under the header on `backgroundBase`
  behind a `listHairline`. The search field wears the `search` chrome. It draws
  the bordered well at the regular control height in the body role. The field takes the width and the edges of
  the column under it: the form column on forms, results and Shortcuts, and the
  wide column less its text inset on Models. In the list its face starts on the
  plate edge of the section rows. Below the list width it starts on the page bar
  inset with the section menu and the page title.
- **Navigation.** `SettingsPageMetrics.usesList` picks the layout from the main
  window's width (`settingsWindowWidth`), compared in logical points so a zoom
  step can cross it. From 1024 points the sections are a 180 point side list of
  32 point `TranscriberListRow`s beside the open section, behind a hairline,
  with search counts and the update dot as row accessories. Below 1024 points
  they are one pop-up menu over the page above the search header. The menu and
  the search field start on the page bar inset. The open section, the query and
  the scroll position stay across the threshold.
- **Open and close.** Command-comma, the app menu, the menu bar menu, the
  sidebar's Settings row and every deep link open it through one route,
  `TranscriberController.openSettings(_:anchor:source:)`. It reopens on the last tab,
  kept under `settings.window.tab.v1`. It is a page of the main window, so any
  other sidebar row leaves it and Escape never does: Escape clears a query and
  then releases the field, the shortcut recorder cancels a recording and a list
  clears its own search. Command-W closes the main window, as on every page.
- **Section list.** `SettingsSectionsList`: one row per section in `TranscriberListRow`
  at the menu step with no glyph before the name,
  the open one on the selected fill and in `textPrimary`, the rest in
  `textSecondary`, a section with no search hit in `textTertiary` while a search
  runs. A click opens the section at once. Below the list width the same
  sections are one `TranscriberPopUpButton` menu over the page, showing the open
  section and each section's hit count while searching.
- **Badges.** A list row shows the hits a search found on its section as a small
  count, or a `.dot` accent dot for something waiting, the app update on
  About and a cleanup model update on Models, read by VoiceOver as its label.
- **Search.** The field at the top of the section list, or over the page below
  the list width, searches the settings index and
  the Shortcuts table at once. The results list matching settings with their live
  controls, each source group in one raised card (`SettingsResultGroup`), then
  matching shortcuts with the same `TranscriberKeyCap` the Shortcuts table
  draws. The header names the query in quotes at `paneTitle` with its record
  count in `caption`, then Go to setting with its Return cap and Clear with its
  Escape cap. Up and Down move the selected row, drawn on `surfaceSelected`
  inside its card, and Return opens it. With no hit the page reads "No
  settings found" over "Try another word or clear your search." with a primary
  Clear search button, and the header drops Go to setting. Command-F focuses
  this field while the Settings page is open in the main window, so the sidebar's
  Search row shows no key there. Escape clears a query, then releases the field.
- **Sections.** The panes are the views the main window drew before, so a setting
  reads and applies as it did. Each pane opens with its section name in one
  `TranscriberPageBar` over its hairline, above the scrolling cards.
  Meetings carries its Jump to section trigger in the bar. The pane draws its
  groups in the `formCard` style of `SettingsGroup`: the `paneTitle` heading in
  `textPrimary` on the card edge over one `TranscriberCard` of rows at least
  44 points high, inset 16 points at the sides and 8 above and under them, in a
  column that stops at 784 points (`SettingsPageMetrics.formWidth`). The title and
  the cards start on the page bar inset of 20 points at every width.
  Groups are named after the moment a setting
  applies: General holds "When the app starts" and "Sync and storage", Meetings
  holds "Recording", "Before a meeting", "During a meeting", "After a meeting"
  and "Summaries", Dictation holds "Speech recognition", "Mistral", "While you
  speak" and "When you stop", Notifications holds "When a meeting starts",
  Calendar holds "Upcoming meetings" and "Your calendars", and Privacy holds
  "Permissions" and "Your history". A group may carry one `menuWidth` for its
  menus. `SettingsPageLayout` draws only the form,
  under the page's own search when it has one, such as Models.
- **Loading.** Until the first model availability scan lands, a pane keeps its
  title and draws `SettingsFormSkeleton` in place of its groups: for each of the
  first two groups a 10 point `surfaceSelected` heading bar at `cornerSmall` over a
  `TranscriberCard` of 44 point rows, each holding one bar of a mixed length, on
  the form in cards' own insets so the rows land without a jump. The navigation
  and the search field stay as they are. VoiceOver hears one "Loading settings"
  label and never the bars.
- **Sidebar.** The App group holds Chat, which opens the Chat page, and Terminal, which opens the Terminal page.
  One Settings row sits at the foot of the column behind a hairline, selected
  while the Settings page is open, with Command-comma as its hover key. It carries
  the update badge of the section that holds one, the app update first, and opens
  the page on that section.

### Progressive Settings detail

Within App Formatting, use sentence-case callout text for “Most-used apps”,
body text for app names and caption text for usage. Each suggestion has a small
accessible dismiss action beside Customize. Dismissal persists locally; Add App
can still select any app. Omit repeated explanations from individual rows.

### Permission recovery

Permission setup offers Set up later and finishes onboarding without granting access, opening Meetings when the chosen use case includes meetings and Dictations otherwise. Completed onboarding
never makes dashboard navigation depend on recording permissions. Block only the
requested capture or paste action, with Open permissions and Not now actions.
Post-onboarding recovery defaults to Settings → General → Permissions. A restart
requested from setup returns to Settings → General → Permissions with its access
freshly checked. This one-shot return also handles macOS Quit &
Reopen; it never enables capture or skips the final setup step.
Feature controls show the missing prerequisite beside Review access, including when
a previously enabled feature loses permission. Guided setup retains a visible exit
and a Manage permissions action; returning refreshes permission state.

Accessibility, Input Monitoring and Screen Recording requests share the compact
System Settings arrow and draggable app-row guide across onboarding, feature
setup and General Permissions. Screen Recording first directs users to turn on
the existing app row, with dragging as a fallback when it is missing. Microphone
uses its native consent prompt rather than an unsupported drag instruction.
The Screen Recording guide ends when the user returns to Skilled Transcriber, handing off to
the shared restart notice even if the running process still reports old access.

Requests for Accessibility, Input Monitoring and Screen Recording offer a single
restart notice on returning from System Settings, with Restart Skilled Transcriber and Later.
Require an observed System Settings visit after the request; dismissing a native
prompt or switching to another app is not enough. Pending notices and saved setup
destinations expire after 15 minutes, so abandoned setup cannot reappear later.
Do not infer a grant from the request: use conditional copy when macOS still
reports access unavailable. Settings → General → Permissions keeps a Restart
action for already-enabled access that needs a fresh process. Restart uses normal
shutdown, restores the originating permission step or Permissions, and refuses to interrupt recordings,
transcription, imports, AI requests or an unsent chat draft. Never reset permissions
or restart automatically on a background permission poll.
Present restart notices and blocking errors above any open setup sheet, never
queued behind it. Keep the manual restart action only in Settings → General →
Permissions. Feature setup screens use their existing Manage permissions action
for recovery after choosing Later; do not add feature-specific restart controls.
Permission dialogs must allow AppKit termination so System Settings' Quit &
Reopen and the shared restart notice reach normal shutdown safeguards. If a quit
is rejected before shutdown starts, clear the pending restart and allow retry.

Empty states use the shared Inter hierarchy: an 18pt medium title3 title, 14pt body detail and semantic primary/secondary text colors. Glyphs draw
through the Phosphor Icon like everywhere else. Do not use the platform's default empty-state
text styling, which differs from the dashboard typography.

Main window empty states use `TranscriberEmptyState(symbol:title:detail:showsGlyph:action:)`: an
optional 32pt Phosphor Regular glyph (`glyphDisplay`, display weight) in `textTertiary`, the title in `title3` and `textPrimary`, one
`callout` line in `textSecondary` at most 340pt wide, and an optional action slot.
`ContentUnavailableView` is not used in the main window.

Page titles go through `PageTitle`, or `PageHeader(title:subtitle:trailing:)` when
a subtitle or header actions sit beside the title; trailing actions align to the
title's first baseline. Section eyebrows are 12pt semibold caps with 0.6pt tracking
in `textSecondary`.

### Recording interactions

A split button is one face with one hairline between its halves, which are
square where they meet. Transcribe only wears the waveform of a meeting.

While dictating during a meeting, the floating indicator is a 28pt-high single
row, sized to its content: “Dictating”, a red dot for meeting recording (or a
pause symbol for a paused meeting), a live waveform, and distinct Finish
dictation and Cancel dictation controls. The meeting status has an accessible
label and tooltip. Preparing and transcribing retain the meeting status; a
stopped live-insertion warning takes precedence over the dictation label. The
notch retains its two-wing layout, with meeting status on the left and waveform
and dictation controls on the right.

During a meeting the floating recorder is one line, 416 points wide and 48
high. It shows the recording dot, the recorded time without its pauses, the
sound, Pause and Stop. The time gains hours on a meeting longer than ten
hours. Pause reads Resume while paused, the bars rest and the state reads
Paused. A notice or warning takes the sound place at the same size and keeps
its full text in the tooltip. While the meeting starts the line reads
"Starting meeting", with no bars and no live controls.

Hovering the line opens the card at the same width. The card shows the dot,
the meeting title on one line cut with dots and held in full as a tooltip, the
state with the time, Open, the sound, Mark, Note, Pause and Stop. Pause and
Stop stand under the pointer at the same screen place in the line and in the
card, and the card opens upward or downward so that they never move. Note
opens one field in the card. Return adds its text with the time prefix of a
mark, Escape closes the field and an empty field adds nothing. A save that
fails keeps the typed text and says so where the sound stands. Mark and Note
write through the open notes editor when the meeting page shows the meeting.
Otherwise they join the stored notes, so typed text is never lost or repeated.

The recorder stays at actual size through `TranscriberTheme.fixed`, and its
host sets `transcriberZoomExempt`. It takes the keyboard only while the note
field is open. A press on the line outside its buttons opens the app and a
drag moves it, keeping its place among the ten places and at a dragged point,
also after a restart and on another screen. On a screen narrower than the
line the sound gives way first. The right-click menu carries Discard with its
confirmation and, while the live transcript is off, the capture modes. An
Option-click discards as well. That menu answers the pointer only, so the app
in front keeps the keyboard. With the Notch place the line stands under the
notch in the Line style, which is the standard. The Wings style in Settings
brings the two wings beside the camera back. The live transcript opens under
the card while its setting is on.

Stop retains a single-line label at its intrinsic size. The meeting page header
is slim: a `Meetings ›` crumb, the title, a gray meta line and at most two
controls at the trailing edge, the coral or amber status tag and Stop on a live
meeting. Notes and Transcript are tabs directly over the document, below the
player, each with its key cap. Every other meeting action sits in the
Command-K panel with its key cap.

The meeting Live tab shows in-progress speech and newest captions at the top.
While reading older captions, hold the displayed snapshot steady; show a small
“New messages” action and apply queued updates when returning to the top.
Copy includes the current full transcript. Shortcut activation-delay fields keep
an editable draft and validate on Return or focus loss, never per keystroke.

Manual recordings show a reminder after 45 seconds without new transcript text.
It stays for 30 seconds, pauses its countdown on hover, and never stops recording
automatically. Paused recordings do not prompt; resume starts a fresh quiet period.

### Stop and discard and the destructive group

Stopping a recording without processing it is one action with one name: "Stop
and discard…" in the app's panels and "Stop and Discard Recording…" in the
native menus, with Option-Command-period, the Stop key with Option. The names
live in `MeetingDiscardCopy`, the sheet in `MeetingDiscardSheet` and the panel
order in `MeetingsMeetingActionLayout` (`meeting-discard.swift`), and the visual
reference is the **Stop and Discard** entry in `design-system.html`. Both
warnings use the same component.

#### Anatomy

[Untitled UI modals](https://www.untitledui.com/react/components/modals) supply
the destructive modal, a warning, a title that names the object, supporting
text, optional body and footer. [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns)
supply the grouped rows, separators, leading glyph and trailing shortcut.

#### Variants and sizes

AppKit sizes the Stop, live discard and processing discard sheets to their content.
The trigger uses the standard action panel row and key cap sizes.

#### States

The unchecked box appears only for written notes. The message explains that
discard deletes them unless checked. Once saved, a meeting loses its processing
discard row. Disabled actions use tertiary ink and highlighted actions use the
selection plate.

#### Keyboard and accessibility

[Radix AlertDialog](https://www.radix-ui.com/primitives/docs/components/alert-dialog)
guides initial Cancel focus and Escape. [React Aria Dialog](https://react-aria.adobe.com/Dialog)
guides naming from the title and focus containment. AppKit handles the sheet
and focus return. [React Aria Menu](https://react-aria.adobe.com/Menu) guides
named groups, arrow navigation, Return activation and spoken item labels with
shortcuts. The destructive key is the Mac convention described below.

#### Part API

`TranscriberRecordingConfirmation` assembles a `Header`, optional notes accessory
and `Actions` footer on one `NSAlert`. Use `.stop` for the Stop warning or
`.discard(sheet)` for either discard state. The existing `TranscriberActionPanel`
renders the Delete group through `TranscriberActionSection` and `TranscriberActionRow`.

#### Usage rules

- **One order on every surface.** A meeting's actions go: the meeting itself
  (open, copy, ask), Recording with Stop first, then Pause, the capture mode,
  Mark this moment and Record screen, then Organize, then the destructive rows
  last. Stop and discard leads the Delete group, above Delete meeting… A section
  header and at least two rows sit between Stop and discard, so a slip from Stop
  lands on Pause or a header. A native menu never makes discard an Option
  alternate of Stop, which would draw it in Stop's own slot.
- **Destructive rows.** `destructiveText` ink on the panel's own row plate, the
  same key cap as every row, and the key drawn with `shortcutIsMenuOwned`, since
  the Meeting menu answers it from every window. The status bar menu carries no
  key equivalents. The menu bar menus use title case, the panels sentence case.
- **The sheet.** `NSAlert` with the warning style, titled "Stop and discard
  “<meeting>”?". Buttons in order: Cancel, which answers Return and Escape, "Stop
  and process instead", and "Stop and discard" last with Command-Delete and the
  destructive flag. With written notes, one checkbox, "Keep my written notes as a
  note-only meeting", starts unticked. A meeting still processing gets the same
  sheet with Cancel and "Discard and stop processing" only. AppKit fills the
  default button with the person's system accent and ignores a bezel colour on
  alert buttons, so Cancel keeps the safe key and the system fill.
- **The same slot after Stop.** While a stopped meeting has not saved its notes,
  the Delete group and the Meeting menu read "Discard and stop processing…" in
  the row and key Stop and discard held.
- **Stop warning.** The 068 warning keeps Cancel on Return and Stop recording on
  Command-Delete, and gains a plain third button, "Discard recording", which
  discards at once. A line under it says what is deleted and that typed notes stay.

### Color roles

The surfaces are Raycast's ladder tinted warm: window `#0B0908`, page and
sidebar `#0F0D0B` (the sidebar sits on the page step behind the list hairline),
raised `#181513` (action bar, panels, floating cards and input wells, the
composer's well among them), hover `#1C1916`, chip fill `#201C19`, selected
row `#26221F` and list hairline `#24201E`. Sheets and the floating
composer's body paint the page step; popovers keep the system popover material.
Text is white, `#B4B4B5` and `#8C8D8D`, each at 4.5:1 or more on every surface.
The accent is the neutral Mist `#E6E6E6` with Iron `#454647` labels. Every
switch draws through `TranscriberSwitchStyle` (`.toggleStyle(.transcriberSwitch)`): on, its
track is Success Green `#59D499`, and off, it stays gray. Coral `#FF6363` marks live state and
destructive actions; amber, green and blue mark status only.
[`styles/mapping.md`](./styles/mapping.md) holds every value and its contrast,
and `TranscriberModeStyleTests` and `TranscriberColorRolesTests` check them.

Fills keep the semantic hues; foregrounds use a role matched to the surface
beneath them:

| Role | Use |
| --- | --- |
| `onAccent` | Text and glyphs on `accent` fills: Iron, or white when white contrasts more. |
| `accentText` | Link, sort and selected-item labels and meaningful icons on neutral surfaces and accent tints, at 6:1 or more. Never a fill. |
| `accentStateShade` | Hover and pressed overlay on accent fills (8% and 16%), always moving away from `onAccent`. |
| `onSuccess` | Dark ink on `success` fills. Never `onAccent`. |
| `recordingFill` | Coral with dark ink (`onRecordingFill`) for labelled Stop and Record. `recording` stays for dots, waveforms and badges. |
| `destructiveText` | Destructive labels, trash glyphs and error text, on neutral surfaces and red tints up to 16%. |
| `successText`, `warningText` | Status labels. |
| `hardwareBlack` | The camera housing black that the recording island continues. A surface, never an ink. |
| `joinAction` | Join split buttons (dashboard and notification): a Mist face with Iron labels, like every primary action. |

Views never parse hex or compute contrast while rendering:
`TranscriberAccentPalette` derives the accent roles once.

### Control feedback

Custom buttons use `TranscriberButtonStyle` (`.transcriber(.primary | .secondary |
.raised | .tinted | .destructive | .destructiveTinted | .recording |
.quiet)`). The label keeps its existing padding, height, width and typography;
the style owns fill, border, foreground and a full-shape hit area, so visible
padding is clickable. Hover and keyboard focus raise one flat color step and
press a second. Quiet controls show hover and press as neutral fills, never
outlines; only keyboard navigation draws a ring, never a mouse click. The
shared focus modality tracks the last pointer press and keyboard navigation
key, so a click clears every ring and Tab, an arrow, Home, End, Space or
Return shows it again. A fresh launch starts in pointer modality, and typing
in a text field or editor leaves it there while Tab still moves focus out of
a field or a multi-line editor. `.raised` is the field-like
launcher surface (`backgroundRaised` with a border), also used as the solid
fallback for glass controls. Disabled controls render once, flat, as `surfacePrimary` with
`textTertiary`; do not add opacity on top.

No main window button uses a system style (`.borderedProminent`, `.bordered`):
AppKit draws a white label on the accent whatever its lightness, which fails
contrast on most accent choices. Sheets and dialogs take `.transcriber(.primary)` for
their one main action and `.transcriber(.secondary)` for the others. Selection never
changes a label's font weight; it changes color or fill, and a selected row or
chip adds an outline to its tint. Raw `accent` is a fill only: accent-hued glyphs
use `accentText`, and state text uses `successText`, `warningText` or
`destructiveText`. `UIPolishConventionTests` scans the main window views for these
rules.

Main window text is 11pt or larger, and it takes its tone from the theme ramp
(`textPrimary`, `textSecondary`, `textTertiary`), never the system `.secondary`.
Glyphs may be smaller than 11pt. `UIPolishConventionTests` checks both rules.

Pages sit in one column through `transcriberPage(wide:)`: the page inset, the page top
and a cap of `pageMaxWidth` (960pt), or `pageWideMaxWidth` (1240pt) for Insights,
centered in the window. Settings, Timeline, Dictations and the People table keep
the full width, and Chat keeps its 752pt column. A meeting's
header, notes and transcript share the `pageMaxWidth` column, so their left edges
line up. The notes and the transcript keep the 720pt reading measure from that
left edge rather than centering in the column. Day labels in a list are leading,
like the Timeline's.

Text fields use `transcriberField(_:value:isFocused:...)` over an untitled plain native
field: a `backgroundRaised` fill, the small radius, a 28pt height, a `borderStrong`
edge, a 2pt `accentText` ring while focused and a `destructiveText` edge when the
field is invalid. The style draws the placeholder in `textPlaceholder` and the
resting value in `textPrimary` at the field's one font, and shows the native text
only while the field edits. A plain native field draws its title in the value's
color, so an empty field read as filled, and AppKit draws a resting field's text
in a heavier face of the bundled font. `textPlaceholder` is the tertiary step: on
the field fill it reads 5.46:1, against 18.17 for the value. It meets 4.5:1
because a placeholder is often the only label a field shows. `borderStrong` is the border
role for field and checkbox edges and reaches 3:1 on page and card surfaces.
`surfaceBorder` stays for dividers and cards.

Text and meaningful glyphs never take a raw state hue or the raw accent, even in
one branch of a condition: they use `successText`, `warningText`,
`destructiveText` or `accentText`. The raw hues stay for fills, dots and waveforms.

Status and source labels use `TranscriberBadge(text:tone:)`: 11pt medium text in the
tone's text role on a 12 percent tint of the same hue, in a 6 point cornerSmall rounded tag. A filter chip
is a `.transcriber(.tinted, shape: .capsule)` button when on and `.quiet` when off. A
card takes `transcriberCard(inset:)`: a `backgroundRaised` fill, `cornerMedium` and a
`surfaceBorder` hairline.

Spacing sits on the scale 2, 4, 6, 8, 12, 16, 20, 24 and 32pt (`spacing2` to
`spacing32`). Opacities come from one set: `opacityFaint` 0.05,
`opacitySubtle` 0.10, `opacityLight` 0.20, `opacityMedium` 0.40, `opacityStrong`
0.60 and `opacityHeavy` 0.80. The accent and destructive tints keep their own
roles, and a data scale such as the Insights heatmap keeps its own ramp.

Resting depth is restrained and physical, built from solid 1pt shape edges
(`TranscriberControlDepth`), never gradients, blur, shadow filters or offscreen
compositing:

| Depth | Kinds | Treatment |
| --- | --- | --- |
| Lifted | `.primary`, `.recording` | Black lower lip (26%, 40% with Increase Contrast) plus a 1pt inset rim (10%, 20% with Increase Contrast) in the same shade the hover overlay uses, so it moves away from the label. |
| Edge | `.secondary`, `.raised` | A 1pt white highlight along the top edge (10%, 16% with Increase Contrast). No lip. |
| Rim | `.tinted` | Quieter accent rim (14%, 26% with Increase Contrast); no lip. |
| Flat | `.quiet`, `.destructive`, `.destructiveTinted`, `compresses: false`, pressed, disabled | Existing fills/borders; quiet controls reserve their ring for keyboard focus. |

The lip is the face's lower 1pt edge, exposed by drawing a second copy of the
opaque face 1pt shorter; the face under the label keeps its exact color, so
label/fill contrast is unchanged. Edges sit at the shape border inside the
label's own padding, never behind text, and do not hit-test. The layer
structure is fixed per button; only edge opacities change with state, color
scheme and Increase Contrast, with no per-render contrast math.

Press feedback is tactile but small. Mouse-down removes the lip and rim and
shows the pressed color on the same frame; release restores them with the
same 0.12s color fade. `TranscriberMotion` lives in
`design-system/tokens/motion.swift`. The drawn control
compresses to `TranscriberMotion.pressedScale` (0.98) in 0.06s and releases in
0.14s, via `TranscriberPressCompression`. The scale is visual only: it is applied
before `contentShape`, so layout and the full unscaled hit region do not move,
and the action never waits for the animation. Reduce Motion removes the scale
and the fades but keeps the instant color and depth change. No blur shadows,
springs or offsets.
Full-width list rows (`compresses: false`) and sidebar navigation stay flat and
acknowledge a press with an immediate fill. The 0.12s color fade, navigation
and row-hover animations go through `TranscriberMotion`; repeating motion (sync
spinner, onboarding preparation bar, title marquee) becomes static under
Reduce Motion. Native focus rings, keyboard shortcuts and button semantics are
unchanged.

Targets: icon and text actions use at least a 28pt hit region, 32pt where a row
or footer allows (chat footer, Insights refresh, meeting header controls). Put
the padding inside the Button label, so the label's actual bounds are the
drawn control and its hit region. Align a padded text action by those actual
bounds, adjusting the column's spacing or alignment; do not pull it outward
with negative outer padding, which makes targets overlap their neighbors.
`TranscriberTextButton` is the shared text-only action. Adjacent targets' actual
bounds must not overlap: a row's primary target and its trailing actions are separate
buttons, and margins inside a row belong to one of them rather than being dead.
Native switches keep system rendering. Every menu, pop-up button, pull-down,
chip, context menu, picker list, status panel and date field is a custom design
system component: the Menu panel family (`TranscriberActionPanel`, its floating host
`TranscriberMenuPanelHost`, `TranscriberMenuPanelWindow` and the custom panel surface),
`TranscriberPopUpButton`, `TranscriberMenuButton`, `TranscriberMenuTrigger` and
`TranscriberDateField`. The only native dropdowns left are the macOS menu bar menus,
the system text editing menu, the save and open panels, `NSAlert`, and the share
and contact pickers. `NativeDropdownGuardTests` scans the app target and fails a
new native dropdown outside that allowlist.

Rows that host drag and drop or context menus remain gestures and show hover
and selected fills, but no mouse-down fill: that would require a zero-distance
gesture that competes with drag sources and scrolling. Rows with neither (for
example Search) are buttons. A primary button that shares a row with
other actions reports its press so the row draws one shared fill.

Asynchronous actions show their state at click time and refuse repeats:
copy actions show a short visible confirmation; renames, deletes, model
updates, imports/exports and Insights refresh show local progress and disable
the conflicting controls; refreshing the same range keeps the previous content
visible. Failures stay next to the control that caused them.

Hover-revealed row actions also appear while one of them has keyboard focus,
and carry labels. Rows that host drag and drop, context menus or nested buttons
stay gestures and use `transcriberRowActivation` for button/selected traits and
Space/Return activation under full keyboard navigation. Send and Stop share
one 32pt slot in the chat composer; sign-in progress occupies the button's frame.

Use adaptive foreground attributes for native text inputs, including preset
insertion and restored drafts. A replacement into empty NSTextStorage must
carry font and foreground color explicitly; keep undo/redo behavior.

### Menus

The Menu panel is the app's one menu component, specified in
`specs/system/010-app-fork-improvements/094-stop-and-discard-recording/round-4/menu-panel-v2.md`
and the round-three file beside it. It follows Untitled UI's Dropdown and Select
parts (Trigger, Content, Item, Group, Label, Separator, Indicator) with Base UI's
menu anatomy, React Aria's Menu keyboard model and Radix Primitives' part
vocabulary, translated to SwiftUI with the app's tokens. Four variants share one
row model: `commandK` (in its window with a filter), `context` (the field opens
on the first typed character), `list` (fits content, 220 to 330 points) and
`listWithField` (260 points, the field also creates). A List or Context panel
draws in `TranscriberMenuPanelWindow`, a borderless non-activating panel at the
pop-up menu level, so it crosses window edges as a native menu does. Command-K
stays in its window. Every dropdown, picker, chip, pop-up button, pull-down,
context menu and the status item menu open one of these variants. Only the
macOS menu bar menus, the system text editing menu, save and open panels,
`NSAlert`, the share and contact pickers stay native. `NativeDropdownGuardTests`
holds that boundary and shrinks its allowlist as each conversion lands. See
[Menu panel](#menu-panel), [Pop-up button](#pop-up-button),
[Pull-down button](#pull-down-button), [Date field](#date-field) and
[Calendar](#calendar) for the component contracts.

### Editable tables

When every field of an item should show and change where it sits, a page draws an editable table instead of a list with a separate edit row, as Finder's list view and the Mac's Text Replacements table do. The Dictionary was the first and People the second. The shared parts live in `design-system/organisms/editable-table.swift` and their rules in `inline-table-layout.swift`, and the visual reference is the **Editable Table** entry in `design-system.html`.

- **Header.** 28pt on `backgroundBase` with the `listHairline` rule under it. Labels are 11 medium `textTertiary`, and the sorted column reads `textSecondary` with a small arrow. A click sorts, a second click reverses. Text columns start A to Z, numbers and dates start from the top.
- **Rows.** 36pt, an 8pt inset and 8pt gaps, on `TranscriberSelectionPlate` at a 7pt radius.
- **Cells.** Plain text at rest. On a hovered row each editable cell draws a 1pt `listBorder` hairline, and the cell holding the keyboard draws the field well: `backgroundRaised` with a 1pt `borderStrong` edge at `cornerMedium`. The 8pt inner inset is the same in all three states, so text never moves. Every cell is a native field, so dictation, paste, input methods and undo work in it.
- **Sort chip.** The search bar's scope chip look, reading "Sort: Heard as, A to Z", with the sortable columns and the two directions, for the keyboard and for anyone who does not see the arrow.
- **Meter.** A 36 by 4pt capsule, a `surfacePrimary` track and a `textSecondary` fill. It carries no hue.
- **Widths.** Columns are content-aware, as CSS automatic table layout and NSTableView content-fit sizing are: each column is measured from its header label and the widest visible cell at the current zoom, number and date columns keep their measured width, and the remaining room is shared among the text columns in proportion to their measured need. Truncation happens only when the total need exceeds the room, and then width is taken first from the column with the most excess over its fair share. A column keeps `minWidth` as a floor for readability, and a column with a `dropOrder` gives way first in a narrow window at the same unzoomed width at every zoom, so the editable cells always show. Reference: [MDN's CSS table layout](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_table/Table_layout) and Apple's [NSTableView](https://developer.apple.com/documentation/appkit/nstableview).
- **Keys.** Tab and Shift-Tab walk the editable cells, then the next row. Return or leaving a cell saves it, Escape reverts typed text and a second Escape leaves the cell. With no cell focused the arrows move rows and Return focuses the selected row's first cell. A table may also take Space and the side arrows while its search is empty, as People does to play a voice and to fold a row: `transcriberKeyMonitor(fieldTakesSpace:takesSideArrows:)` hands them over only then, so a query keeps its caret keys.
- **Pinned group.** `TranscriberTableGroupHeader`: a 28pt line with the title in 11 semibold capitals, the count and an optional note, on the `listHairline` rule. A group that waits on the reader stays above the sort and takes `warningText` with a 6pt dot, so the state never rests on the hue alone (People: "Needs a name"). Any other group reads `textTertiary`. Reference: React Aria `TreeSection` and `TreeHeader` (`react-aria-components/src/Tree.tsx`) and `ListBoxSection` (`ListBox.tsx`), a titled section inside one collection that keyboard and VoiceOver walk as a header.
- **Disclosure and child rows.** `TranscriberTableDisclosure`: a 9pt bold chevron in `textTertiary` in a 16pt slot, turned down while open. `TranscriberTableChildRow`: a 36pt row indented past the parent's triangle and leading mark, its title in `textSecondary`, a trailing value in the metadata ink, and the hover plate. `detailLeading` starts the value at a column's leading edge, and `detailStyle` `value` gives it the column's own value ink, so a folded date reads as part of that column. `guideOffset` draws a 1 point `listBorder` indent guide down the folded group. The `showMore` style turns the row into a visible button: an ember caret and a 13 point medium label in a bordered `surfacePrimary` capsule, with the button trait. People folds a person's meetings out this way, as Finder opens a folder in list view. Reference: React Aria Table's expandable rows (`expandedKeys` in `react-aria-components/src/Table.tsx`) for the parent and child rows, and React Aria `Disclosure` (`Disclosure.tsx`) with Radix `Collapsible` for the trigger's expanded state and label. Untitled UI Table has no nested rows, so its anatomy covers only the row and cell.
- **Read-only cells.** A value that shows and never edits, such as People's email, stays plain `textSecondary` text with the cell inset and draws no hover hairline. A value another app owns, such as a name from Contacts, adds a 9pt `lock.fill` in `textTertiary` and opens a note on where to change it instead of a field. A source or kind is a neutral `TranscriberBadge`.
- **Voice cell.** Keep the play or stop button and the sample count together. Drop the decorative bars first, then use a number with the full spoken count if the words no longer fit. The compact sort chip keeps the last column in view, and the header bar fits itself: in a tight window it keeps the label, the primary action and Actions. Play stays on the row and Ask stays in Actions. Reference for the bar: React Aria `Toolbar` (`react-aria-components/src/Toolbar.tsx`), one labelled group of actions, here with lower-priority actions that give way before the primary one.
- **Table accessibility.** Following [Untitled UI Table](https://github.com/untitleduico/react/tree/main/components/application/table) and [React Aria Table](https://react-aria.adobe.com/Table), keep column context on individual values and announce the active column and order after a sort. While a field has marked text, the input method handles candidate keys before the list.
- **Sort memory.** `TranscriberTableSortMemory(page:)` keeps a page's column and direction in the user defaults, as the zoom level is kept, and falls back when a stored column is gone. Reference: the controlled `sortDescriptor` of React Aria Table and the `sortDirection` state Untitled UI's `Table.Head` reads (`components/application/table/table.tsx`). Storing it per page is the app's own addition.

Use the [Untitled UI Table](https://github.com/untitleduico/react/blob/main/components/application/table/table.tsx) header and cell structure with the [React Aria Table](https://react-aria.adobe.com/Table) sort model. The entire header cell is the sort target. Announce the resulting column and direction. Keep the header and entry row pinned above scrolling results. While an input method has marked text, leave its keys with the editor.

Use `TranscriberPanelButton` for the sort and filter chips. It is the Menu panel's trigger part, after the [Untitled UI Dropdown](https://github.com/untitleduico/react/blob/main/components/base/dropdown/dropdown.tsx) trigger and the [React Aria MenuTrigger](https://react-aria.adobe.com/Menu), and opens the anchored `TranscriberActionPanel` by click or keyboard. VoiceOver hears that it opens a menu. A chip label takes `transcriberPanelChip()`, which matches the inset of the borderless Menu chips beside it. A bar action passes `kind: .quiet` and its plain bar label, so it reads and hovers like its neighbours. Share the sort chip's `sections` with Command-K and expose the current choices through `isChosen`. On narrow pages the filter can use its symbol and the sort chip keeps its column and arrow. Below the Match column minimum, omit the meter to protect the exact percent and band.

A new table builds on `TranscriberTableColumn`, `TranscriberInlineTableLayout.layout(_:tableWidth:scale:)`, `TranscriberTableHeader`, `TranscriberInlineTextCell`, `transcriberInlineCell(_:)`, `TranscriberTableGroupHeader`, `TranscriberTableDisclosure`, `TranscriberTableChildRow` and `TranscriberTableSortMemory`, and keeps each page's own save rules in its view.

### Guided forms

When a page edits one item through several blocks of text, such as a meeting template's instructions and output layout, it reads as a guided stack: one column, each block named for what it does, with one line of help, and the rules stated once where they apply. The Templates page was the first. The shared parts live in `form-parts.swift`, the menu trigger in `item-context-menu.swift`, and the visual reference is the **Guided Form** entry in `design-system.html`. Each part names the open-source component it follows under **References** below. Untitled UI comes first, and React Aria fills in where Untitled UI has no counterpart or leaves the keys to it. Anatomy, states and keys are translated into theme roles and `rem` steps, never copied web styling.

- **Section header.** `TranscriberFormSectionHeader`: the title in `headline` `textPrimary` and a VoiceOver heading, an optional neutral tag such as "Optional", a short caption in the metadata size and `textTertiary`, one help line in `caption` `textSecondary` under it and an optional trailing control. The help line may change with the state it explains, as the layout help does once a layout is set.
- **Callout.** `TranscriberCallout`: a 12pt glyph, a message in `caption` `textSecondary` whose lead words may be semibold `textPrimary` (`TranscriberCallout.lead`), and up to two actions under it, on `backgroundRaised` with a 1pt `surfaceBorder` edge at `cornerMedium`. Two tones, `info` and `suggestion`, change only the glyph: a callout explains or offers and never carries a state hue, as a card does not.
- **Insert tag group.** `TranscriberTagGroup` with `TranscriberInsertTag`: a group title in the metadata ink, then tags that put a token at the caret. A tag is the neutral badge's weight in fixed pitch on `surfacePrimary` with a 1pt `surfaceBorder` edge at `cornerSmall`, 22pt high, `backgroundHover` under the pointer, and an optional 9pt leading glyph that says who fills it. Tags are not removable or selectable. Each one is a button, so Tab reaches it, Space runs it and VoiceOver reads "Insert {{date}}". When the editor does not hold the caret the token goes on its own line at the end.
- **Popover title.** `TranscriberPopoverTitle`: the heading of a popover that holds a picker, in `captionMedium` with an optional detail, so VoiceOver says what opened. The Templates icon button opens the icon grid this way.
- **Menu button.** `TranscriberMenuButton`: a quiet button with a 9pt `chevron.down` that opens the Menu panel anchored under itself on a click, Return or Space. It is the app's own dropdown where a SwiftUI `Menu` would draw a native pop-up, and it shares the anchored presenter, filter, keys and VoiceOver of the item context menu.
- **Column.** A guided stack sits against the sidebar like the other library lists and caps its editing column at `editorColumnMaxWidth`, 760pt, rather than centring the page in the wide cap. Beside a list, the detail starts on the line of the list's first section heading (`TranscriberListSectionHeader.topInset` plus the list's own inset), so the two columns share a top edge.
- **Text area.** `TranscriberTextAreaChrome`, applied with `transcriberTextArea(isFocused:isInvalid:)`: the well of a multi-line editor, its preview and any read-only copy shown in its place, on `backgroundBase` at `cornerMedium` with the `TranscriberFieldStyle` edge, so it reads as the same kind of box as a one-line field. At rest it draws the resting edge, focused the focus ring, invalid the `destructiveText` edge. A read-only text keeps the editor's type and well, as a Templates starter does, so it reads as the template a duplicate opens.

#### References

- **Section header** follows Untitled UI's [input label and hint text](https://www.untitledui.com/react/components/inputs) for the label above, the persistent hint under it and a marker beside the label, here the "Optional" tag in place of the required asterisk. The trailing control and the title as a heading come from Untitled UI's [section headers](https://www.untitledui.com/react/components/section-headers). It has no keys of its own. VoiceOver reads the title as a heading, so the rotor walks a form block by block.
- **Callout** follows Untitled UI's [Alert](https://www.untitledui.com/react/components/alerts): a leading icon, a title, supporting text and an action row under the text. The title becomes semibold lead words inside the message. The colour variants become two glyph tones with no hue, and the dismiss button is left out because a callout explains a lasting rule. It is read in place as text and never posted as an announcement, as an inline alert is.
- **Insert tag group** follows Untitled UI's [Tags](https://www.untitledui.com/react/components/tags), which is React Aria's [TagGroup](https://react-spectrum.adobe.com/react-aria/TagGroup.html): a group label, the list and the tags, at the small size, with selection mode none and no remove button. From React Aria comes the group label as the group's accessible name. React Aria walks tags with the arrow keys inside one Tab stop. Here each tag is a button that Tab reaches and Space runs, the Mac's full keyboard access model, because a tag runs an insert rather than holding a selection.
- **Popover title** follows React Aria's [Popover](https://react-spectrum.adobe.com/react-aria/Popover.html) holding a [Dialog](https://react-spectrum.adobe.com/react-aria/Dialog.html) whose heading names it, since Untitled UI has no popover. VoiceOver hears the title as a heading first, so it says what opened.
- **Menu button** follows Untitled UI's [Dropdown](https://www.untitledui.com/react/components/dropdowns), whose root is React Aria's MenuTrigger ([Menu](https://react-spectrum.adobe.com/react-aria/Menu.html)): a pressable trigger with a trailing chevron, then the popover and the menu, here the Menu panel anchored under the trigger. From React Aria come Return or Space to open, the arrows to move, Return to run and Escape to close. Down Arrow on the trigger is not wired to open it. VoiceOver reads the title and "Opens a menu".
- **Text area** follows Untitled UI's [Textarea](https://www.untitledui.com/react/components/textareas): the label and hint parts are the section header above, and the well takes its states (resting edge, focus ring, invalid edge). The native text view keeps typing, undo, dictation and input methods, as the platform's behaviour comes first.

### Folder browser

The Meetings page shows its meetings in three views, Desk, Cards and Timeline, and the folders have a page of their own where a folder opens in place as a tree of [Folder tree row](#folder-tree-row)s. The rules behind them are the pure `FolderSummaryLogic` and `FolderBrowserLogic` in `meetings-list-layout.swift` and `FoldersTree` in `folders-tree.swift`. The shared views are `FolderTile`, `FolderSummaryDetail`, `TranscriberPathBar` under a folded Today band, with the people parts in `person-card.swift` and the shared `TranscriberSortChip`. The sort chip follows Untitled UI's Dropdown trigger over React Aria's MenuTrigger and the tile plate borrows the app's own card anatomy. Every value is a theme role or a `rem` step.

- **Three views.** Desk, Cards and Timeline, switched from the segmented control in the page bar or with Control-Command-4, 5 and 6 (Command-1, 2 and 3 already jump to sidebar rows). A place with no picked view opens in Desk, and a stored pick of a view the page no longer offers is read as no pick. The sort is remembered per place, and Timeline takes none.
- **Pane widths.** The Desk list edge pulls the list between 240 and 560 points at the side panel standard, and the reading area keeps 400 points. Timeline and Folders share one preview width between 240 and 560 points on the same standard, and the Folders list keeps 400 points and the room its shown columns need. A chosen width waits where the page has no room, so each pane folds at its present width, and a double click returns to the standard width. Pictures read no stored width.
- **Folders page.** A folder opens in place with its subfolders and its meetings in one list, so no column of places stands beside it. The chosen folder's `FolderSummaryDetail` fills the preview: the large tile above the folder name, Last meeting, Recorded and People facts and its newest three meetings.
- **Header.** A folder's page has one 40 point row, the [Path bar](#path-bar): back, forward and the full path with the count and recorded time. Type-to-select, arrows, Return or Command-Down to open, Command-Up for the enclosing place, Command-[ and Command-] for back and forward.
- **Today band.** At All meetings and at the Meetings root, with no search and no person filter, the Today band stands above the browser across the full width, and a folder or Unfiled with a meeting of today shows its own meetings there: a header with the day, the counts and the next meeting, today's meetings as cards, the Finished disclosure and the day line. A page lower than 620 points at actual size, as at 150 percent zoom, draws the compact form with one row of cards that scrolls sideways and the disclosure in the header. The caret at the end of the header folds the band, and the choice is remembered. Folded, its header alone takes its place, as in one row: Today, the date and the counts, then Next with the next event's title, its start and wait, the capture mode and model glyph menus with their present menus and their words in the tooltip and to VoiceOver, and its Join or Add to meetings action with Command-T in the tooltip. The two never show together. Without a readable calendar the band adds one bar notice with the button that mends it and a close button.
- **Person filter.** Meetings with a person filters the browser in place and shows a removable chip with the person's name beside the search field. Clearing the filters removes it.
- **No native dropdowns.** The view switch is the segmented control with a symbol and a title on each segment. The sort chip, the scope chip, every path-bar part and the person card open the Menu panel through the shared anchored presenter.

### Limited Liquid Glass prototype

`TranscriberFloatingGlassButtonStyle` applies native regular glass on macOS 26 and later.
No screen uses it today: the sidebar collapse button draws `SidebarRowButtonStyle`. The meeting chat composer opens with Command-J as a
raised floating panel over the action bar, with a solid input surface.
A navigation affordance that takes the style keeps its dimensions, label
bounds, actions and keyboard-focus ring. There is no glass on reading surfaces,
list rows or the expanded native chat editor. Do not layer the solid button
bevel or a custom blur behind native glass.

Reduce Transparency, Increase Contrast, disabled controls and macOS versions
before 26 use the solid raised style. Reduce Motion disables
interactive glass reactions while retaining an immediate pressed fill. A glass control does not morph into other surfaces, and glass controls near each other
must share a `GlassEffectContainer`. Keep this prototype limited until native
visual, accessibility and performance validation supports broader adoption.

### Brand and identity

Write the visible brand as **Skilled Transcriber**, with the short label
**Transcriber**. Display-name changes do not change bundle
IDs, executables, support folders, database paths, keychain identifiers or sync
identity. Older configurations continue to use their existing local data.

### Component manifest and entries

[`components.json`](./components.json) is the one list of shared components. Each entry names the component as a designer would, its tier, its Swift type and file, its variant axes, its slots and parts, its behaviour model and its README and HTML entries. A component is one of two tiers. Tier 1 is a single configurable component whose enums are its variants, such as Button and Badge. Tier 2 is a collection or an overlay: a tested behaviour model plus a data-driven Root with named slots, such as the Menu panel and the editable table. An axis's values are the Figma variant property values, its property name is the Swift parameter name, and a slot name is the Figma layer name. Read the manifest before building a view: reuse a listed component, and add a new shared one to the manifest with its entry.

`DesignSystemManifestTests` checks the manifest against the code and these docs. Parity checks that each Swift type, part and model exists, that each axis lists exactly its enum's cases, and that each README and HTML anchor resolves. The unlisted check finds a shared `Transcriber` view that the manifest does not name. Both are enforced: any finding fails the gate, so a new shared view, a missing entry or a drifted axis cannot ship unnoticed.

Each component page stands beside its Swift file and is listed below. A changed part
changes its page in the same commit, with a changelog entry.

<!-- component-pages:manifest-list:start -->
### atoms

- [Button](../app/native/sources/native-app/design-system/atoms/button.md) (`TranscriberButtonStyle`)
- [Floating glass button](../app/native/sources/native-app/design-system/atoms/floating-glass-button.md) (`TranscriberFloatingGlassButtonStyle`)
- [Text button](../app/native/sources/native-app/design-system/atoms/text-button.md) (`TranscriberTextButton`)
- [Badge](../app/native/sources/native-app/design-system/atoms/badge.md) (`TranscriberBadge`)
- [Icon](../app/native/sources/native-app/design-system/atoms/icon.md) (`TranscriberIcon`)
- [Stored icon](../app/native/sources/native-app/design-system/atoms/stored-icon.md) (`TranscriberStoredIcon`)
- [Key cap](../app/native/sources/native-app/design-system/atoms/key-cap.md) (`TranscriberKeyCap`)
- [Shortcut hint](../app/native/sources/native-app/design-system/atoms/shortcut-hint.md) (`TranscriberShortcutHint`)
- [Avatar](../app/native/sources/native-app/design-system/atoms/avatar.md) (`TranscriberAvatar`)
- [Switch](../app/native/sources/native-app/design-system/atoms/switch.md) (`TranscriberSwitchStyle`)
- [Zoomed checkbox](../app/native/sources/native-app/design-system/atoms/zoomed-checkbox.md) (`ZoomedCheckboxStyle`)
- [Icon button](../app/native/sources/native-app/design-system/atoms/icon-button.md) (`TranscriberIconButtonStyle`)
- [Icon label](../app/native/sources/native-app/design-system/atoms/icon-label.md) (`TranscriberIconLabelStyle`)
- [Field](../app/native/sources/native-app/design-system/atoms/field.md) (`TranscriberFieldStyle`)
- [Divider](../app/native/sources/native-app/design-system/atoms/divider.md) (`TranscriberDivider`)
- [Trigger chrome](../app/native/sources/native-app/design-system/atoms/trigger-chrome.md) (`TranscriberTriggerChrome`)
- [Time link](../app/native/sources/native-app/design-system/atoms/time-link.md) (`TranscriberTimeLink`)
- [Update badge](../app/native/sources/native-app/design-system/atoms/update-badge.md) (`TranscriberUpdateBadge`)
- [Phosphor icon](../app/native/sources/native-app/design-system/atoms/phosphor-icon.md) (`TranscriberPhosphorIcon`)
- [Shimmer](../app/native/sources/native-app/design-system/atoms/shimmer.md) (`TranscriberShimmer`)

### molecules

- [Selection plate](../app/native/sources/native-app/design-system/molecules/selection-plate.md) (`TranscriberSelectionPlate`)
- [List row](../app/native/sources/native-app/design-system/molecules/list-row.md) (`TranscriberListRow`)
- [List section header](../app/native/sources/native-app/design-system/molecules/section-header.md) (`TranscriberListSectionHeader`)
- [Choice chip](../app/native/sources/native-app/design-system/molecules/choice-chip.md) (`TranscriberChoiceChip`)
- [Scope chip](../app/native/sources/native-app/design-system/molecules/scope-chip.md) (`TranscriberScopeChipLabel`)
- [Form section header](../app/native/sources/native-app/design-system/molecules/form-section-header.md) (`TranscriberFormSectionHeader`)
- [Callout](../app/native/sources/native-app/design-system/molecules/callout.md) (`TranscriberCallout`)
- [Tag group](../app/native/sources/native-app/design-system/molecules/tag-group.md) (`TranscriberTagGroup`)
- [Popover title](../app/native/sources/native-app/design-system/molecules/popover-title.md) (`TranscriberPopoverTitle`)
- [Segmented control](../app/native/sources/native-app/design-system/molecules/segmented-control.md) (`TranscriberSegmentedControl`)
- [Underline tabs](../app/native/sources/native-app/design-system/molecules/underline-tabs.md) (`TranscriberUnderlineTabs`)
- [Toolbar tabs](../app/native/sources/native-app/design-system/molecules/toolbar-tabs.md) (`TranscriberToolbarTabs`)
- [Stepped slider](../app/native/sources/native-app/design-system/molecules/stepped-slider.md) (`TranscriberSteppedSlider`)
- [Search field](../app/native/sources/native-app/design-system/molecules/search-field.md) (`TranscriberSearchField`)
- [Search bar](../app/native/sources/native-app/design-system/molecules/search-bar.md) (`TranscriberSearchBar`)
- [Empty state](../app/native/sources/native-app/design-system/molecules/empty-state.md) (`TranscriberEmptyState`)
- [Slider](../app/native/sources/native-app/design-system/molecules/slider.md) (`TranscriberSlider`)
- [Drag plate](../app/native/sources/native-app/design-system/molecules/drag-plate.md) (`TranscriberDragPlate`)
- [Drop outline](../app/native/sources/native-app/design-system/molecules/drop-outline.md) (`TranscriberDropOutline`)
- [Overlay dismiss layer](../app/native/sources/native-app/design-system/molecules/overlay-dismiss-layer.md) (`TranscriberOverlayDismissLayer`)
- [Text area](../app/native/sources/native-app/design-system/molecules/text-area.md) (`TranscriberTextAreaChrome`)
- [Page bar](../app/native/sources/native-app/design-system/molecules/page-bar.md) (`TranscriberPageBar`)
- [Event card](../app/native/sources/native-app/design-system/molecules/event-card.md) (`TranscriberEventCard`)
- [Pane divider](../app/native/sources/native-app/design-system/molecules/pane-divider.md) (`TranscriberPaneDivider`)
- [Pane header](../app/native/sources/native-app/design-system/molecules/pane-header.md) (`TranscriberPaneHeader`)
- [Notice](../app/native/sources/native-app/design-system/molecules/notice.md) (`TranscriberNotice`)
- [Progress bar](../app/native/sources/native-app/design-system/molecules/progress-bar.md) (`TranscriberProgressBar`)
- [Skeleton row](../app/native/sources/native-app/design-system/molecules/skeleton-row.md) (`TranscriberSkeletonRows`)
- [Menu label](../app/native/sources/native-app/design-system/molecules/menu-label.md) (`TranscriberMenuLabel`)
- [Selectable card](../app/native/sources/native-app/design-system/molecules/selectable-card.md) (`TranscriberSelectableCardStyle`)
- [Search highlight](../app/native/sources/native-app/design-system/molecules/search-highlight.md) (`TranscriberSearchHighlight`)
- [Setup steps](../app/native/sources/native-app/design-system/molecules/setup-steps.md) (`TranscriberSetupSteps`)
- [Decision row](../app/native/sources/native-app/design-system/molecules/decision-row.md) (`TranscriberDecisionRow`)
- [Action item row](../app/native/sources/native-app/design-system/molecules/action-item-row.md) (`TranscriberActionItemRow`)
- [Transcript turn](../app/native/sources/native-app/design-system/molecules/transcript-turn.md) (`TranscriberTranscriptTurn`)
- [Starting bar](../app/native/sources/native-app/design-system/molecules/starting-bar.md) (`TranscriberStartingBar`)
- [Block handle](../app/native/sources/native-app/design-system/molecules/block-handle.md) (`TranscriberBlockHandle`)
- [Page actions](../app/native/sources/native-app/design-system/molecules/page-actions.md) (`TranscriberPageActions`)
- [Sparkline](../app/native/sources/native-app/design-system/molecules/sparkline.md) (`TranscriberSparkline`)
- [Stat strip](../app/native/sources/native-app/design-system/molecules/stat-strip.md) (`TranscriberStatStrip`)
- [Line-numbered editor](../app/native/sources/native-app/design-system/molecules/line-numbered-editor.md) (`TranscriberLineNumberedEditor`)
- [Sample notes preview](../app/native/sources/native-app/design-system/molecules/sample-notes-preview.md) (`TranscriberSampleNotesPreview`)
- [Sheet footer](../app/native/sources/native-app/design-system/molecules/sheet-footer.md) (`TranscriberSheetFooter`)
- [Capture mode switch](../app/native/sources/native-app/design-system/molecules/capture-mode-switch.md) (`MeetingCaptureModeSwitch`)
- [Creation actions](../app/native/sources/native-app/design-system/molecules/creation-actions.md) (`TranscriberCreationActions`)
- [Stats line](../app/native/sources/native-app/design-system/molecules/stats-line.md) (`TranscriberStatsLine`)
- [Model picker header](../app/native/sources/native-app/design-system/molecules/model-picker-header.md) (`TranscriberModelPickerHeader`)
- [Model uses](../app/native/sources/native-app/design-system/molecules/model-uses.md) (`TranscriberModelUseList`)
- [Disclosure](../app/native/sources/native-app/design-system/molecules/disclosure.md) (`TranscriberDisclosure`)
- [Activity row](../app/native/sources/native-app/design-system/molecules/activity-row.md) (`TranscriberActivityRow`)
- [Source passage](../app/native/sources/native-app/design-system/molecules/source-passage.md) (`TranscriberSourcePassage`)
- [Message](../app/native/sources/native-app/design-system/molecules/message.md) (`TranscriberMessage`)
- [Attachment](../app/native/sources/native-app/design-system/molecules/attachment.md) (`TranscriberAttachment`)
- [Attachment preview](../app/native/sources/native-app/design-system/molecules/attachment-preview.md) (`TranscriberAttachmentPreview`)
- [Tool](../app/native/sources/native-app/design-system/molecules/tool.md) (`TranscriberTool`)

### organisms

- [Action bar](../app/native/sources/native-app/design-system/organisms/action-bar.md) (`TranscriberActionBar`)
- [Setting control](../app/native/sources/native-app/design-system/organisms/setting-control.md) (`TranscriberSettingControl`)
- [Settings form skeleton](../app/native/sources/native-app/design-system/organisms/settings-form-skeleton.md) (`SettingsFormSkeleton`)
- [Action panel](../app/native/sources/native-app/design-system/organisms/action-panel.md) (`TranscriberActionPanel`)
- [Pull-down button](../app/native/sources/native-app/design-system/organisms/pull-down-button.md) (`TranscriberMenuButton`)
- [Meeting model control](../app/native/sources/native-app/design-system/organisms/meeting-model-control.md) (`MeetingModelControl`)
- [Menu trigger](../app/native/sources/native-app/design-system/organisms/menu-trigger.md) (`TranscriberMenuTrigger`)
- [Context menu](../app/native/sources/native-app/design-system/organisms/context-menu.md) (`TranscriberItemContextMenuPresenter`)
- [Editable table](../app/native/sources/native-app/design-system/organisms/editable-table.md) (`TranscriberEditableTable`)
- [Sort chip](../app/native/sources/native-app/design-system/organisms/sort-chip.md) (`TranscriberSortChip`)
- [Folder tile](../app/native/sources/native-app/design-system/organisms/folder-tile.md) (`FolderTile`)
- [Folder tree row](../app/native/sources/native-app/design-system/organisms/folder-tree-row.md) (`TranscriberFolderTreeRow`)
- [Path bar](../app/native/sources/native-app/design-system/organisms/path-bar.md) (`TranscriberPathBar`)
- [Avatar stack](../app/native/sources/native-app/design-system/organisms/avatar-stack.md) (`TranscriberAvatarStack`)
- [Person card](../app/native/sources/native-app/design-system/organisms/person-card.md) (`TranscriberPersonCard`)
- [Pop-up button](../app/native/sources/native-app/design-system/organisms/pop-up-button.md) (`TranscriberPopUpButton`)
- [Date field](../app/native/sources/native-app/design-system/organisms/date-field.md) (`TranscriberDateField`)
- [Calendar](../app/native/sources/native-app/design-system/organisms/calendar.md) (`TranscriberCalendarPanelView`)
- [Sidebar](../app/native/sources/native-app/design-system/organisms/sidebar.md) (`SidebarView`)
- [Sidebar overlay](../app/native/sources/native-app/design-system/organisms/sidebar-overlay.md) (`DashboardSidebarOverlay`)
- [Panel button](../app/native/sources/native-app/design-system/organisms/panel-button.md) (`TranscriberPanelButton`)
- [Detail pane](../app/native/sources/native-app/design-system/organisms/detail-pane.md) (`TranscriberDetailPane`)
- [Side panel](../app/native/sources/native-app/design-system/organisms/side-panel.md) (`TranscriberSidePanel`)
- [Card](../app/native/sources/native-app/design-system/organisms/card.md) (`TranscriberCard`)
- [Player controls](../app/native/sources/native-app/design-system/organisms/player-controls.md) (`TranscriberPlayerControls`)
- [List screen](../app/native/sources/native-app/design-system/organisms/list-screen.md) (`TranscriberListScreen`)
- [Recording bar](../app/native/sources/native-app/design-system/organisms/recording-bar.md) (`TranscriberRecordingBar`)
- [Context rail](../app/native/sources/native-app/design-system/organisms/context-rail.md) (`TranscriberContextRail`)
- [Notes toolbar](../app/native/sources/native-app/design-system/organisms/notes-toolbar.md) (`TranscriberNotesToolbar`)
- [Selection bubble](../app/native/sources/native-app/design-system/organisms/selection-bubble.md) (`TranscriberSelectionBubble`)
- [Bar chart](../app/native/sources/native-app/design-system/organisms/bar-chart.md) (`TranscriberBarChart`)
- [Line chart](../app/native/sources/native-app/design-system/organisms/line-chart.md) (`TranscriberLineChart`)
- [Calendar heatmap](../app/native/sources/native-app/design-system/organisms/calendar-heatmap.md) (`TranscriberCalendarHeatmap`)
- [Donut chart](../app/native/sources/native-app/design-system/organisms/donut-chart.md) (`TranscriberDonutChart`)
- [Achievement badge](../app/native/sources/native-app/design-system/organisms/achievement-badge.md) (`AchievementBadge`)
- [Achievement card](../app/native/sources/native-app/design-system/organisms/achievement-card.md) (`AchievementCard`)
- [Achievement gallery](../app/native/sources/native-app/design-system/organisms/achievement-gallery.md) (`AchievementGallery`)
- [Call notice](../app/native/sources/native-app/design-system/organisms/call-notice.md) (`TranscriberCallNotice`)
- [Meeting now overlay](../app/native/sources/native-app/design-system/organisms/meeting-now-overlay.md) (`MeetingNowOverlay`)
- [Notch instruction](../app/native/sources/native-app/design-system/organisms/notch-instruction.md) (`NotchLiveInstructionView`)
- [Quill answer panel](../app/native/sources/native-app/design-system/organisms/quill-answer-panel.md) (`QuillAssistantView`)
- [Recording indicator style picker](../app/native/sources/native-app/design-system/organisms/recording-indicator-style-picker.md) (`RecordingIndicatorStylePicker`)
- [Reasoning](../app/native/sources/native-app/design-system/organisms/reasoning.md) (`TranscriberReasoning`)
- [Markdown box](../app/native/sources/native-app/design-system/organisms/markdown-box.md) (`TranscriberMarkdownBox`)
- [Markdown response](../app/native/sources/native-app/design-system/organisms/markdown-response.md) (`TranscriberMarkdownResponse`)
<!-- component-pages:manifest-list:end -->

## 5. SOURCE OF TRUTH

The native implementation owns behavior and token values. Browser specimens illustrate the design and cannot substitute for AppKit/SwiftUI rendering checks. One CSS pixel represents one layout point in the examples, not one physical Retina pixel.

| Pattern | Native source under `native/sources/native-app/` |
| --- | --- |
| Adaptive colors, typography, spacing, reading width | `design-system/tokens/theme.swift`, `design-system/tokens/palette.swift` |
| Main window zoom steps, rem scale, exempt surfaces, zoomed window minimum | `zoom.swift`, `design-system/tokens/theme.swift` |
| Accent-derived foreground roles and contrast math | `accent-palette.swift` |
| Shared button feedback, resting depth, motion policy, gesture-row activation | `control-styles.swift` |
| Sidebar width, compact layout, global tint | `dashboard-root-view.swift`, `design-system/organisms/sidebar-view.swift` |
| Header statistics as one line of gray accessories that open Insights | `activity-list-layout.swift` |
| Prominent, labeled Insights Share action and adaptive range controls | `insights-view.swift` |
| History rows of one line, details under a row on Command-Y | `activity-list-components.swift`, `dictation-row-view.swift`, `dictations-view.swift` |
| Keyboard list rows, action bar, action panel and key caps | `list-components.swift`, `list-keyboard.swift`, `meetings-view.swift`, `meeting-detail-chrome.swift`, `activity-list-layout.swift` |
| Notes and transcript reading columns | `meeting-notes-view.swift`, `meeting-detail-view.swift` |
| Accent swatches, account and maintenance actions | `settings-options.swift`, `settings-view.swift` |
| Centered indicator choice captions | `design-system/organisms/recording-indicator-picker.swift` |
| Single-line notch, aligned expansion, and compact computer-use tool responses | `notch-indicator-controller.swift` |
| Image-only notification close button | `notification-dismiss-button.swift` |
| Provider marks, sharing, and sync invitation | `models-view.swift`, `about-view.swift`, `iphone-bridge-card.swift` |

When changing these patterns, update the corresponding specimen and token descriptions in the same PR. Reuse existing provider assets rather than exporting replacement logos. The default accent's legacy `1e1e2e` value means adaptive blue, not a literal dark color. Preserve that stored value for compatibility.

---

## 6. CURRENT CONSTRAINTS

- The Timeline header line keeps its figures, filters and Privacy switch on one row; a very narrow window clips the figures before the controls.
- The notch's 78pt right wing leaves 32pt more space than the previous usual 110pt wing. It does not discover the macOS microphone indicator's bounds. Validate other display scales and crowded menu bars before claiming universal clearance.
- The close mark is an image-only Phosphor `x` glyph at 14 points centered in a 22pt circular button. Its native rendering has already been verified at 1×/2×; browser text glyphs are not an equivalent implementation.
- Real UI verification must include narrow windows, Dark, keyboard focus and selected/hover states. The HTML theme toggle changes only this reference, never app preferences.

---

## 7. WHAT INSIGHTS MEANS BY A SESSION

The app/model rankings in `DictationStore.insightsUsage` count one saved, non-deleted dictation record as one session within the selected calendar-day range. A short utterance and a long dictation both count once; streaming partials are not separate saved sessions. Meetings, Quill (`quil`), and computer-use (`cua`) records are excluded from these rankings. Synced records can count, with unavailable model attribution remaining explicitly unrecorded.

App rankings group by destination bundle ID, falling back to the app name. Model rankings group by backend, model, and recorded endpoint. Rankings sort by session count, then word count. Counts describe saved records, not time spent in an application or model invocations/retries.

The overview's `dictationSessions` currently uses the broader daily cache and includes saved Quill/computer-use records. That inconsistency is documented here, not corrected as part of this visual reference update. The aggregation source is `native/sources/transcriber-core/dictation-store.swift`.

---

## 8. COMPUTER-USE EXPANDED NOTCH

Center the expanded instruction and question panels beneath the visible bar (its midpoint), while keeping the top bar’s camera gap aligned with the hardware. The unequal 110pt/78pt wings place this midpoint 16pt left of the camera center. Clamp panels to the active display.

Show the latest three tool summaries under the working status, using 10pt text and at most two lines per summary. Generate display copy from the operation and outcome (for example, “Read page text” or “Open app — failed”), never from raw response bodies. Full responses, observations, errors, and tool arguments remain in Timeline. Older trace events without a summary remain readable there and do not fall back to raw text in the notch. Use 13pt instruction text in a scrollable area. The normal panel starts at 100pt high and adds 30pt per result, capped at 190pt; review and question surfaces retain their dedicated layouts. Clear summaries when a new command starts or the session ends.

Active dictation, processing, and computer-use sessions own the indicator until they finish. Background loading callbacks and cursor feedback must not hide or replace their presentation or cancellation controls. Loading may use the shared floating surface while idle; starting an activity retires that loading presentation so its later completion cannot reset the session.

Custom button focus uses a non-hit-testing 2pt readable-accent outline; sidebar navigation uses subtle selected/hover fills without outlines; appearance choices retain their neutral selection outline. Sidebar rings are reserved for keyboard focus. Composer focus has its own host-supplied color through TranscriberChatTheme. Native text-editing and recording behavior remain unchanged.

### Pickers, steps and side panels

The shared Menu panel follows Untitled UI's select with a combobox. The first use is the chat model picker. See **Model Picker and Side Panel** in the HTML specimen.

- **Menu trigger.** `TranscriberMenuTrigger` in `item-context-menu.swift` anchors the panel to a `TranscriberMenuChipLabel`, `TranscriberMenuFieldLabel` or `TranscriberMenuIconLabel`. The chat uses the 16pt chip, a control-height field and a 24pt plus. The registration owns the open callback for pointer and keyboard activation.
- **Grouped list with a field.** `TranscriberActionPanel` in `action-panel.swift` takes a prompt, sections and an optional key footer inside the height limit. The picker uses `TranscriberListMetrics.pickerPanelWidth` at 420pt from `list-row.swift`. Each `TranscriberAction` in `action-panel.swift` can add search terms and two neutral `TranscriberBadge` labels. The model search includes provider and ID.
- **Second command and detail page.** Command-Return runs `alternate`. With an empty query, Right opens `detail` and Left returns to the highlighted model. While typing, these arrows move the caret. Escape backs out of a page before closing the menu.
- **Stepped slider.** `TranscriberSteppedSlider` takes named steps, selection, unset title and disabled reason. The 24pt target holds the shared `TranscriberSliderTrack`, a 4pt track with marks, a secondary fill and a 14pt thumb. Provider default is a real unset state with a hollow thumb, and the chat inspector shows the slider only under Custom. Endpoint labels use secondary ink.
- **Side panel.** `TranscriberSidePanel` in `side-panel.swift` takes a title, close label and action, an optional scope badge such as This chat, an optional Esc key cap, docking state, content and footer. It takes the width its host offers, 284 to 344pt for the chat inspector, with 44pt header and footer. Only the raised overlay background casts a shadow over the light chat scrim. `ChatSettingsInspector` supplies the form and actions. Its host docks from 988pt, where 268pt history, 420pt reading and a 300pt panel fit, and orders Escape after find.

**Menu trigger and labels**
[Untitled UI Select](https://www.untitledui.com/react/components/select) supplies the icon, value and chevron in the field and chip. [React Aria Menu](https://react-aria.adobe.com/Menu) supplies the named trigger, open and disabled states and keyboard activation. Space or Return opens the list. The icon variant gives the composer plus a full square target and a spoken name.

**Menu panel and picker**
[Untitled UI Dropdowns](https://www.untitledui.com/react/components/dropdowns) supplies the filter, groups, rows and selected indicator. [React Aria ComboBox](https://react-aria.adobe.com/ComboBox) keeps focus in the named field while Up and Down move the highlight. Return chooses and Escape dismisses. VoiceOver gets the current value and capability hints. Command-Return and the detail page are app extensions.

**Stepped slider**
[Untitled UI Sliders](https://www.untitledui.com/react/components/sliders) supplies the label, value, track, fill and thumb. [React Aria Slider](https://react-aria.adobe.com/Slider) supplies arrow steps, Home and End, focus and disabled states and a readable adjustable value. A hollow thumb means unset. A disabled control explains why.

**Side panel**
[Untitled UI Drawers](https://www.untitledui.com/react/components/drawers) supplies the heading, close control, scrollable content and action footer. [Radix Dialog](https://www.radix-ui.com/primitives/docs/components/dialog) supplies the accessible title, named close button and Escape. Both docked and overlay presentations stay non-modal.

**Composer and instructions**
[Untitled UI Textareas](https://www.untitledui.com/react/components/textareas) supplies the label, hint, empty prompt and focus border. [React Aria TextField](https://react-aria.adobe.com/TextField) keeps a spoken label when the prompt disappears. Native editing keys stay with the editor. Command-Return sends. Return chooses a visible suggestion or inserts a new line.

### Described lists and the skills menu

A list whose rows need a word about what each one does, such as Chat's skills, is the Menu panel's list variant with its filter field and four more parts: a description line per row, a note after each group title, a notice above the list and a preview footer. Search, the arrow keys, Return, Escape and VoiceOver come from the shared panel, so a surface that uses it writes no key or accessibility code of its own. The chat skills menu was the first. The parts live in `action-panel.swift` (`TranscriberActionRow`, `TranscriberActionSectionHeader`, `TranscriberActionPanelNoticeView`, `TranscriberActionPanelPreview`, `TranscriberActionPanelEmpty`) and `list-components.swift` (`TranscriberReorderableRow`). The trigger and the height estimate live in `item-context-menu.swift`, and the visual reference is the **Described List and Skills Menu** entry in `design-system.html`. Nothing from the references' CSS crosses over: every value is a theme role or a `rem` step.

Each part follows an open-source reference, Untitled UI first:

- **Described list and its row.** [Untitled UI command menus](https://www.untitledui.com/react/components/command-menus) set the anatomy: groups of items with a label and a `description`, the `stacked` two-line row with the larger leading icon, an `emptyState`, a pinned `Footer` and a `Preview` of the selected item. [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with Untitled UI's advanced dropdown search, set the field over sectioned rows. [React Aria Autocomplete](https://react-spectrum.adobe.com/react-aria/Autocomplete.html) sets the keys: the field keeps focus while Up and Down move a virtual highlight, Return runs it and Escape closes. [Base UI Menu](https://base-ui.com/react/components/menu) sets the part split of a menu with a filter Input, a List and an Empty part.
- **Group title and note.** Untitled UI's `Dropdown.SectionHeader` for the anatomy and [React Aria Menu](https://react-spectrum.adobe.com/react-aria/Menu.html) sections for the rule that a group is labelled by its header, read as one heading.
- **Notice.** [Untitled UI alerts](https://www.untitledui.com/react/components/alerts) for a dismissible callout with a bold title run into its sentence and a close button with its own label.
- **Preview footer.** Untitled UI's `CommandMenu.Preview`, which renders details for the selected item, so the rows stay one line each.
- **Empty.** Untitled UI's `emptyState` on the menu root and Base UI's `Menu.Empty` and `Combobox.Empty`: one line in place of the rows that names what was searched, such as "No matching skills".
- **Reorderable row.** Untitled UI has no sortable list, so [React Aria GridList](https://react-spectrum.adobe.com/react-aria/GridList.html) with [drag and drop](https://react-spectrum.adobe.com/react-aria/dnd.html) sets it: a drag handle slot apart from the checkbox, a drop indicator between rows, drops refused outside the list they belong to, and a keyboard and screen reader alternative for every drag. The checkbox stays native at actual size, as the platform's own control comes first. The system box does not scale, so at other zoom steps the row draws a box of the same size resized, with the native toggle standing in for VoiceOver. It follows the states of [Untitled UI checkboxes](https://www.untitledui.com/react/components/checkboxes).
- **Header icon trigger.** Untitled UI's icon dropdown trigger and [React Aria MenuTrigger](https://react-spectrum.adobe.com/react-aria/Menu.html): a labelled icon button that says it opens a menu and shows its open state.
- **Switch with its state.** [Untitled UI toggles](https://www.untitledui.com/react/components/toggles) pair a toggle with a text label. The app's switch draws no label of its own, so the sentence sits beside it.

- **Row with a description.** `TranscriberAction.subtitle`: one line in Inter 12 `textTertiary` under the title, tail truncated, and the row grows from 32pt to `actionPanelTwoLineRowHeight`, 46pt, with the icon at the title's line. The return key, shortcut or chevron sits at the end of the title line, so the description keeps the row's full width whichever row is highlighted. A focused row with a detail page keeps its chevron beside the Return hint. Capability badges on a plain model row align at the trailing edge independent of the title length. The filter matches the title and this line, marks matches with the shared highlight whenever a row asks for it, and the panel has fixed header and footer slots around its own scrolling list. The chat slash list uses the header Insert skill and the fixed footer rows Insert, Review before sending, New, Import and Manage. The Manage skills reorderable row labels its checkbox column In menu and keeps reorder, visibility and detail as separate keyboard targets. Lists outside the panel draw the same `TranscriberActionRow`, as Chat's "/" list does.
- **Group note.** `TranscriberActionSection.note`: a quieter word after the group title, Inter 11 `textTertiary` beside the title, which then reads in `metadata` `textSecondary`, such as "Built in". A title without a note keeps the panel's `textTertiary` header ink. The header reads as one element to VoiceOver.
- **Search-only row.** `TranscriberAction.isSearchOnly`: left out while the field is empty and listed for a match, such as a skill hidden from the menu. Give it a neutral badge with a glyph, such as Hidden with `eye.slash`, so the reason never rests on colour.
- **Notice.** `TranscriberActionPanelNotice`: a first-run tip above the list, a bold `textPrimary` title run into a `textSecondary` sentence in Inter 12 on a `surfacePrimary` plate at `cornerMedium`, with a close glyph. The field keeps focus, so the close button is for the pointer and VoiceOver. The surface stores the dismissal and stops passing the notice.
- **Preview footer.** `TranscriberAction.preview`: under the list on `backgroundHover` behind a hairline, up to three lines of Inter 12 `textSecondary` that say what the highlighted row reads and does. It shows while any listed row carries one, so every row of such a list should, the action rows included.
- **Empty.** `TranscriberActionPanelEmpty`: one line of `callout` in `textTertiary` in place of the rows. The panel takes an `emptyMessage` that names what is listed, and lists that draw Menu panel rows outside the panel, such as the "/" list and the Manage skills sheet, draw the same part.
- **Width and height.** `describedPanelWidth`, 440pt, so a description line fits beside its icon. The estimate counts described rows at 46pt and adds `actionPanelNoticeHeight` and `actionPanelPreviewHeight` to the height cap, so a tip never pushes rows out of the cap.
- **Header icon trigger.** `ChatSkillsButtonLabel`: the 24pt header square with the header button's hover fill. While its menu is open it wears `ChatHeaderOpenFace`, the pressed wash with a hairline `borderStrong` edge, as the settings button does while its panel is open.
- **Manage sheet.** A scoped task attached to a window is a `.sheet`: a header with the title, one line of help and its actions, a 260pt list of groups drawn with `TranscriberReorderableRow`, and a detail pane of label and value rows on `backgroundBase`. The row is a 20pt drag handle slot, a checkbox that follows the zoom and the title, on the selection plate with a hover step, with a 2pt `accentText` drop line above the row a drag would land in front of. An unchecked row's title steps down to `textSecondary`. A drop outside the dragged row's own group is refused, so the row springs back. Drag to reorder has a keyboard twin, Option-Command with an arrow, and each row has VoiceOver actions to show, hide and move it. The checkbox column is labelled In menu, the detail pane carries the visibility sentence instead of a second editable control, the instructions sit in a taller fixed box that scrolls with a visible scroll cue, and a skill that cannot be opened or imported says why in an alert.

### Persistent chat composer

Timeline, Dictations and Meetings share a real bottom-aligned input with the
empty placeholder “Ask about your meetings, @ a meeting, / for skills…”. When space is tight, shorten the prompt before it clips. Keep its native editor
mounted across those destinations; navigation must preserve draft text, selection,
undo and explicit meeting scope. Context remains visible and meeting-only. The sidebar Chat row opens the Chat page with the same composer. Command-J opens
the separate chat window on Meetings and Folders and the floating panel on
Dictations, People and a meeting page. The window sidebar carries
the history and New chat opens a fresh draft. Answers can expand above the persistent
input without replacing it.

The composer spans the available content width with 24pt side margins in the floating
panel and the chat window. At rest it is a single 44 point row around the native editor.
Focus, a nonempty draft, a running response, an open menu or the chat settings panel expands it to
six lines, then it scrolls inside the 144 point ceiling. The same editor stays mounted;
never replace it with a button.

### Chat panel and chat window

The chat panel and the separate non-modal chat window share one Raycast-style surface,
drawn by `ChatHeaderBar`, `ChatMessageView` and `ChatComposerBar` with every length from
`ChatPopoverMetrics` and `TranscriberTheme`.

- One frame: the outer panel card keeps its lift, hairline and 560 point width. The inner
  card, its 20 point clip, its ring and its 16 by 12 point padding are gone, and inside the
  panel the composer draws no field fill or edge of its own, since the card is the field.
  The panel narrows to the visible content column less a 16 point gutter on each side, so
  Send stays on screen at the 520 point window minimum.
- The header is a 44 point row: history or the sidebar toggle, New chat, the two-line title
  (chat title over separate model and scope buttons), find in chat, and one grouped Skills
  and Settings control. Icon controls are 32 point squares at `cornerMedium`, unfilled at
  rest like the app's other bar icons, with the hover fill under the pointer and the
  selected fill while pressed; only the Skills and Settings group sits on the soft chip
  plate. The model line keeps its width and the scope truncates first, with a dot between
  the two buttons. The default scope, all meetings or a new chat's empty choice, draws no
  scope text.
- The question is a gray pill at `cornerMedium`, trailing and at most 70 percent wide. The
  answer is plain 16 point reading text with no fill and no border. While it streams, the
  foot of the growing answer, about its newest line, fades out; the status and research rows
  never fade. The fade ends with the turn and Reduce Motion removes it.
- The composer is one 44 point row with a 24 point plus, the placeholder "Ask about your
  meetings, @ a meeting, / for skills…" and one 24 point square send or stop. The plus and
  Send sit `composerButtonBottomInset` above the editor's foot, which centres them on a
  one-line draft and keeps them level with the last line of a grown one. The placeholder
  takes the editor's own `composerTextInset` and line fragment padding, so it sits on the
  caret's line. A Send with nothing to send keeps its arrow on the soft chip fill. It grows
  to six lines and then scrolls inside the 144 point ceiling. It has no focus ring, and the
  caret marks focus. Docked, the composer has the page fill, so list rows never show under it.
- The plus opens the Menu panel with Attach files, Choose meetings, @ Attach a meeting, and
  Prepare a question and Skills as pages. The hint line is gone and the send tooltip names
  `⌘↵` and `↵`.
- The model sits on the title line as a chip: the provider glyph, the display name and the
  thinking level, with a chevron. It opens the model picker (Option-Command-M). The sliders
  button opens the chat settings panel (Option-Command-I) and reads as pressed while it is open.
- The separate chat window keeps its sidebar with search, day groups and the same item
  actions and keys. Its narrow action bar names the count and Actions only, and with no
  saved chat it shows one plain line while the pane draws the full empty state. The
  terminal face takes the whole window without the sidebar. Find in chat opens from the
  header, Shift-Command-F or Edit > Find (Command-F) while the window has the keyboard,
  tints its words in questions and answers, keeps turns that hold every word, and Escape
  closes find before it stops an answer or closes the window.

### Chat page

The Chat page is a destination of the main window again, drawn by `ChatPageView` over the
same coordinator, conversation and composer as the panel and the window. One chat shows on
every surface at once, and no surface asks the model twice.

- The action bar of the other pages is the first row, with its own rule: the chat glyph
  and "Chat", New chat with Shift-Command-O, then Actions with Command-K. The window stays reachable from Actions with
  Open in window, from a meeting's Ask and from the Ask button and key of Settings,
  Models and Shortcuts, which no spec line moves to this page. The page itself follows
  the window: below 904 unzoomed points of content the right pane folds into a Sources
  button and opens over the conversation, and below 620 the chat list folds into a
  Chats button. Both stand in the bar as item actions, which it never drops for room.
- The list column is the history sidebar in its page form: a framed Search chats field
  and a wide New chat button on the same edges, then the chats grouped by day, one line
  per chat with its title and clock time at the menu row height. The message count
  leaves the row and stands in its tooltip and VoiceOver label. The column takes the
  `sideColumn` fluid length.
- A new chat starts with the scope used last, stored in the settings as `chatLastScope`.
  Before any scope was used it is all meetings of the last 30 days, and that range moves
  with the day. The heading "What do you want to know?" stands over the composer, four
  prepared-question suggestions in two columns, and "In this scope" with up to four
  meeting cards in two columns and a rest line that names the month its hidden meetings
  come from. Both grids stack in one column where two no longer fit.
- The composer is one framed card through `ChatComposerCard`: its scope row over the
  field over a tool row under a hairline, all inside the one frame. The scope row holds
  one removable chip per limit through `ChatScopeChipsView`, drawn in words alone without
  a glyph, then the plus in its own framed plate that opens the scope picker, a rule and
  the count the scope matches, all on one line from the left wherever that line fits. The
  field keeps Send and Stop with no leading plus; Stop is one bright plate with its
  square and its word inside it. The tool row holds the model button naming the model in
  use, Attach and Shortcuts, each measured at its natural width and keeping its word
  while the row fits, then its glyph alone. The window and the panel host the same card
  with only their chips over the field, their model and scope staying in the header and
  the plus menu, and inside the floating panel the panel card is the frame. Typing @ and
  / do what they do on every surface.
- While an answer streams, `ChatStepListView` shows each step the app really ran in its
  framed box on this page, built from the tool activities by `ChatPageStepLogic`: counted
  titles when the coverage holds the counts, the meetings searched and the meetings read,
  a green check in a ring for each done step, the rings joined by a thin line, done steps
  in the secondary ink and only the running step white with its spinner. The steps are
  stored on the turn when it finishes and fold into a Research disclosure after it.
  Older answers show none.
- While an answer streams the Sources pane lists the meetings the tool results of this
  turn have really read, each with its date and place in the recording and a green check
  in place of its number, the count on its tab and the sentence that source numbers
  appear when the answer is ready under them. With none read yet the sentence stands
  alone.
- A finished answer carries numbered plate marks in citation order, bright only for the
  chosen source, the bare number in its plate without the brackets its stored text
  carries, and stands framed at the callout role on this page under its Transcriber
  name row, its day divider and the round assistant mark. The panel and the window keep
  their plain answer with no name rows, as their entry above names. Pressing a mark or a
  card chooses that source in `ChatSourcePane`, which lists one card per source meeting
  through `MeetingChatSourceGroup` with its numbers, its Sources tab carrying the count
  as a small plate, and under the cards the chosen passage in one framed card: the face,
  the name with its time at the right edge and the quote under them in the callout size,
  with Play from its place in the recording and Open in the meeting. A source from notes
  or a title, or a meeting with no recording, shows no time and no Play. The pane takes
  the `sidePanel` fluid length, stands on the page ground with one line at its leading
  edge, and its Settings tab hosts the chat settings inspector through
  `ChatSettingsTabContent`, opened with Option-Command-I. The scope and source cards
  draw every meeting with `ChatRecordingFileGlyph`, a thin document outline about 26 wide
  and 32 high in the secondary ink with five sound bars inside it.
- Under the newest finished answer stand Copy and Try again through
  `ChatAnswerActionsView`, and up to two follow-up questions through
  `ChatFollowUpsView` when the model returned them. Try again asks first when the turn
  holds an edited draft. Export moves to the answer's context menu and the page Actions.
- Command-F finds in the open chat on this page. The chats pane and the window draw the
  same turns, steps, sources and follow-ups because each turn stores them.

### Chat beside a meeting

A finished meeting carries the same conversation as a column at its right edge, drawn by
`ChatDockedColumnView` in `chat-docked-column.swift` over `MeetingChatView` with the surface
`.docked`. The page, the window, the panel and the column share one coordinator.

- The column takes the `sidePanel` upper bound of 344 unzoomed points wherever the note
  beside it keeps its least width, and shrinks toward the 284 point lower bound only below
  that room, with the shared vertical divider at its leading edge on the page ground. Its head reads Ask at the headline
  role, then Open in Chat as a secondary regular button and the close cross as a regular icon
  button, a regular control of 28 points in the row. Open in Chat opens the Chat page on the
  same conversation and draft through `showMeetingChatPageKeepingConversation()`.
- Ask and Command-J on a finished meeting open the column where the remaining room keeps the
  note column at its least width. The rail folds first while the column stands without room
  for both, and returns on close. Below that room Ask opens the floating panel and no column
  is drawn. The menu entry Ask about this meeting still opens the separate window. A live
  meeting keeps the window key and the panel button it has today.
- The column draws the page message parts at its width: the named messages with their times,
  the framed answer with its plate marks, the step list while an answer streams, Copy and Try
  again through `ChatAnswerActionsView`, and up to two follow-ups through `ChatFollowUpsView`.
  Under the newest answer stands the quoted source in `ChatDockedQuoteView`: the speaker face
  and name with the source time, Play from that place in the recording where a file stands,
  Pause on a second press and on from there on a third, and the passage words in the callout
  role on the raised card. Its playback keeps the audio clean up off the recording while it
  stands loaded, stops when a recording starts, and says so under the passage when the file
  cannot be read. The thread and the composer
  share twelve point edges, the composer chip for the one meeting reads This meeting with its
  count, and the placeholder reads Ask about this meeting. A meeting with no conversation
  shows the two prompts Write a follow-up and Open questions over the composer, and a press
  only fills the field.
- Under a finished answer on the page and in the column stands Into a note through
  `ChatIntoNoteButton` in `chat-note-suggestion.swift` when the answer cites a meeting. One
  cited meeting takes the press itself. Several open the shared menu panel with one row per
  meeting. An answer that cites none shows nothing. While its line waits the control reads
  Pending review as a quiet pill in the surface tone with the file glyph, with no blue
  anywhere on the page. In the column the pill and the actions share one row while the column
  holds them, and the pill takes its own row over Copy and Try again where it cannot.
- The waiting line stands below the notes editor in `ChatNoteSuggestionCard`, in
  `ChatNoteSuggestionStack`: at its bounded height inside its own scroll on a page that
  does not scroll as a whole, and at its natural height in the page where the page scrolls
  as a whole, so the editor keeps its height at small windows and zoom steps. On a narrow
  finished page, where the details pane stands below the notes, the page scrolls as a whole
  while a line waits, so the pane below never covers the cards. The card pads at the 16 point step with
  parts 12 apart inside the 8 point field corner. Its head carries the From chat chip in the
  surface tone with the sparkle glyph and the Pending review pill. The line reads at the
  callout role with its kind bold before it where the answer named one, and its source time
  as a metadata plate behind it. Keep is the primary regular button with the check glyph.
  Discard is the secondary regular button with the cross glyph. Nothing enters the notes
  before Keep, and the card stands outside the note text, so copy, export and search never
  include it.
- Keep writes to My notes, the person's own notes of the meeting, and leaves the summary
  alone. Through the open My notes editor the line appends below the words held there as one
  undo step. Without that editor it appends to the newest typed notes in the controller, so
  a draft that is not saved yet is never overwritten. The card leaves only once the store
  reads the same notes back, and a line already standing in the notes writes nothing a
  second time. A failed save keeps the card and says so under its line. Discard removes the
  card and changes no note. The suggestion stands on its turn as one optional field with its
  meeting, text, kind, source time and state, and a turn stored before it decodes with none.
  The answer kind rides the answer schema as one optional word, in the native response
  schema as a string or null, and never fails an answer.

---

## 9. OFFICIAL BRAND ASSETS

The cover and brand specimens use the Skilled Transcriber artwork made for this fork. Files live in `assets/brand/`; `assets/brand/assets.json` describes them. Keep this directory beside the HTML when sharing the offline reference.

Use the supplied icon, lockups and wordmarks directly. The animated recording-indicator specimens remain UI behavior examples.

The light-blue-on-site-ink lockup uses `#6AA0F4` over `#080E16`. The primary transparent lockup uses `#12365B`. These brand values do not replace the native app's adaptive UI accent. Copy updated official files and their metadata together when refreshing this reference.

---

## 10. ICONOGRAPHY AND INDICATOR AUDIT (OCTOBER 31, 2026)

> The icon system moved to Phosphor after this audit. The SF Symbol names below are the
> historical names, each translated one to one by the icon mapping (see **Icons** above).

Audited against `origin/main` at `e1b52117ffb1ab6980f7266b72d9cb9e706a5afb`. Sources: `sidebar-view.swift`, `m-waveform-icon.swift`, `floating-indicator-controller.swift`, `indicator-waveform-dynamics.swift`, `notch-indicator-controller.swift`, and `recording-indicator-style-picker.swift` under `native/sources/native-app/`.

Corrected the missing Chat destination, Meetings symbols (`person.wave.2` expanded, `person.2` collapsed), preparing size/timing, waveform count/geometry/smoothing, waiting animation, and explicit meeting controls. Section 05 now distinguishes Classic, Minimal and Notch behavior. Browser emoji remain illustrative placeholders, not actual SF Symbols. This source audit does not certify pixel fidelity or all other component specifications; native visual and interaction checks still apply.

### Sidebar density

The sidebar stays, in the Raycast list density: rows are 28pt, 1pt apart, with
13pt labels, under 11pt gray headers in sentence case. Library holds Meetings
(its folders indented under it), Calendar, Templates, People and Dictionary. Capture holds Dictations
and Insights. App holds Chat, which opens the Chat page, and Terminal, which opens its page, in the saved section order,
and one Settings row sits at the foot of the column behind a hairline. A Search row with its ⌘F key cap, except on Settings
where the key finds a setting, tops the column under the logo; there is no greeting. Counts are gray metadata accessories
on the right (Meetings, folders, Dictations, Dictionary, Calendar). The row under
the pointer swaps its count for the key cap of its View menu item, ⌘1 to ⌘7 counted
from the top row without Calendar, and Calendar shows ⌘8. A moved row takes the number of its
new place. Calendar keeps ⌘8 wherever it stands, and a moved section takes its rows with it. The View menu is rebuilt from the same list, so a hint always works. The collapsed rail keeps the section order with the keys in its tooltips.

### Responsive sidebar

Below 760 points at actual size (compared in unzoomed points through `rem(760)`) the dashboard window switches to its compact sidebar. It starts as the 68 point icon rail whatever the regular collapse choice is. Opening it from the rail shows the full 196 point sidebar as an overlay above the detail on a `backgroundRaised` surface with a `listBorder` trailing edge and the floating shadow, over a black scrim at `TranscriberTheme.opacityStrong` (0.60). The detail keeps its width and does not reflow. The overlay closes on a click or tap outside it, its close button, Escape, Control-Command-S, choosing a destination, and the window growing past the breakpoint. Focus moves to the selected row of the overlay on open, stays inside it, and returns to the rail button on close unless a destination was chosen. The regular inline column and rail are unchanged above the breakpoint, and the regular collapse choice is remembered across a compact round trip. The model is `DashboardSidebarPresentation`, the overlay is `DashboardSidebarOverlay` and the dismissal is the shared `TranscriberOverlayDismissLayer`. Control-Command-S toggles the sidebar in both modes, from the View menu's Show Sidebar or Hide Sidebar item, and the toggle tooltips and the Command-K panel row show the key. See the Sidebar, Sidebar overlay and Overlay dismiss layer component entries.

### Reorderable sidebar

Navigation destinations move within their own section in expanded and icon-only
layouts. A row drag shows no insertion line over a row of another section, and
Move up / Move down step within the section. Drag a row to the upper or lower
half of another row and an accent-colored insertion line marks the boundary.
Meetings moves as one destination, and the line stays outside that group.
Folder drags remain a separate interaction, the app's own drag of meetings and
folders. It runs instead of a system drag so the closed hand stays until the drag
ends. The held row is faint and a [Drag plate](#drag-plate) follows the pointer. A
folder that takes a meeting wears the [Drop outline](#drop-outline), a folder over
a sibling draws the list row's drop line and a refusal says why in words. A closed
folder under a resting meeting opens after `TranscriberBrowserMetrics.hoverDelay`
and closes again unless the drop went into it. A list scrolls while the pointer rests
at its top or foot. The action bar reads Drop to move and Cancel with its esc cap.
Escape, a release outside the window, a lost window and a page that goes away store
nothing. A drop of an audio file from the Finder stays a system drop. Only a
completed drop changes the locally saved order. Reordering does not select a destination or reset the
composer draft.

The Library, Capture and App headings also drag whole sections. The whole block
is the drop target, and the pointer's half places the same capsule mark above or
below it that a row uses. App carries Chat, the Terminal page row and the model preparation
card wherever it stands. Search, Start meeting and the header stay at the top,
and only Settings stays pinned at the foot. The first drawn heading carries the
top scroll mark, and row reveal and rail scrolling follow the shown order.
Number keys, the View menu, the Shortcuts page and rail tooltips count the shown
destinations from top to bottom without Calendar, so Chat is Command-1 when App is first.
Calendar follows the numbered items on the fixed key Command-8. A saved order from before Calendar existed gains it straight after Meetings.
Terminal takes no number and Settings keeps Command-comma.

Heading menus and the menus of movable rows offer Move section up, Move section
down and Reset sidebar order. Headings also take keyboard focus and offer
VoiceOver actions with a drag hint. Moves use the shared navigation motion and
respect Reduce Motion. Reset stores an empty value and restores both rows and
sections. Section tokens live beside row tokens in `dashboard.sidebar.order.v1`.
A value without them keeps Library, Capture, App, and unknown, repeated or
missing tokens never drop a section.

The custom sidebar drag types (`com.skilled.transcriber.sidebar-tab` and
`com.skilled.transcriber.sidebar-section`) must be declared in the packaged
app’s `UTExportedTypeDeclarations`, not just constructed in Swift. Folder and
meeting drags keep `app.transcriber.local-filing`. The distinct payloads keep
row, section, folder and meeting marks from appearing for one another, while
rows inside a section keep their own drops. Without the bundle declarations
macOS can start a drag but fail to recognize its drop targets. Verify
registration and actual pointer drops in the installed app, not only order logic.

### What's New tour

The 0.8.6 tour introduces Chat, live dictation, Quill, Cotypist,
app formatting, meeting screen recording, global search, new ASR models, and
cleanup model updates. Failure recovery stays out of the promotional tour.
Use Quill's bundled feather; other cards use
the corresponding feature's system symbol. Resolve custom artwork once rather
than loading it during geometry updates. Both sidebar layouts expose the same
Chat and Search spotlight targets.

Tour navigation changes destinations only; it does not enable recording,
download models, accept model terms, or alter settings. Missing controls retain
a centered, navigable card. Activate after the dashboard's first ordered layout,
retain subpixel geometry guards, and cancel Settings/Models scrolls when the
target or destination changes. Scrolling is nonanimated, including with Reduce
Motion. Verify cold presentation, rapid Next/Back, empty libraries, narrow
windows, and all themes in the installed app.

---

## 11. QUILL CONVERSATION ANSWERS

The Dashboard & Notch specimen includes Quill's content-sized answer state using
the existing feather asset. The panel width and origin match the visible notch
bar, with 16pt padding, a 10pt question/answer gap, and a 26pt footer separated by
12pt. Height is bounded to 96–420pt; longer answers scroll. Question text uses
12pt helper typography and answers use 14pt body with the shared Markdown renderer.
Copy confirms success; Follow up starts hands-free capture; the shortcut retains
hold/release semantics. Dismiss clears active context and New conversation starts
fresh. Background recognition does not display partial text while recording.

---

## 12. GLOBAL SEARCH

Sidebar Search and the app's ⌘F command open a single search panel above the
current dashboard, except on Settings, where ⌘F focuses the settings search and
⇧⌘F still opens the panel. Keep the underlying page and chat draft mounted. Use a native
text field for composition, paste, dictation and undo; Up/Down selects a result,
Return opens it and Escape closes the panel. The field is a bare 56pt search bar
with a 14pt query and a scope chip on its right ("All kinds ▾") that picks All, one
content class or People; it replaces the chip row, so nothing wraps or scrolls sideways.
Date range and app filters narrow the same shared search service; the date range is
an action panel page and the app filter row shows only after "Filter by app…" or
while it filters. Results group under a gray header per class with its count. The
panel is 680pt wide, 80pt under the window top, with the 12pt panel radius and the
fluid page gutter at its sides. It centres over the content beside the sidebar and
follows that column wide, narrow as a rail or hidden. Rows are two lines in the shared list row at the
two line row height: the class icon, the title over the excerpt with tinted
matches at the title's size in the regular face, then a match count column and a
day column that reads Today or the date. The app name leads the second line. A click selects and a double click opens. A
panel under 520pt drops the count column, under 420pt moves the day to the second
line and keeps only the keys in the foot. With an empty field the panel lists Last
searches (32pt rows, up to three) and Last opened meetings (up to four, with folder
and length) over the kind buttons, and scrolls them together. The stored counts
reserve the rows before any title arrives, so the panel takes its height once. The 38pt action bar
ends the panel with the count ("3 results") or "Type to search" at the left in
the quiet caption face on the edge of the headings, and the Return action, Actions
⌘K and Close esc at the right with a divider between each pair. Its magnifier and
clear cross take the small glyph size and the plain cross of the drawing. The action panel offers Open,
the person and paging actions, Remove from recent, Clear last searches, Clear last
opened, Filter by app and Search in / Date range pages.
A bounded result list explicitly labels its 100-result cap.
Opening re-resolves the source: meetings and chats use their existing destinations,
and short writing records have a
selectable text preview with a Copy action. The panel refreshes its bounded query
while visible and retains selection across incoming results. The recent lists stay
in the app's settings on this Mac, hold search words and meeting ids only and are
hidden in privacy mode. Turning privacy mode on while the panel is open reads
them again at once. A discarded meeting draft leaves Last opened through the one
draft delete.

### Search availability

Global search keeps verified matches usable when another source cannot be read.
A compact helper-text row names unavailable content types with a quiet Retry
button; it does not replace the results list. Empty partial responses say no
verified matches are available rather than claiming the history has no matches.
Opening an unavailable or deleted item reports that state in the same row while
preserving the other results. Use existing semantic text colors and 12pt helper
typography for this row.

### Meeting people

The Meetings page uses the header, views and people controls described under [Folder browser](#folder-browser). The header bar offers Move, Open meeting, Ask and Actions, and gives up Ask and then Move in a tight window. Command-K opens the action panel and Command-J opens the separate chat window on this page.

Meetings includes a People tab for browsing people and reviewing possible
duplicates. Duplicate review uses the adaptive warning color for a subtle amber
surface, border, and evidence label. Global search also offers People alongside
the other content categories. Selecting a person opens their associated meetings,
including with no text query. Meeting notes end with a compact list of other meetings with shared
people. Calendar associations indicate invitations rather than verified attendance.
The People popover allows a name to be entered directly and offers an explicit
Find participants action. Suggestions appear as compact person rows and require
the user to add or dismiss them. The app validates evidence before suggesting a
name. Helper text discloses provider sharing and partial meeting coverage.

---

## 13. ABOUT PRIVACY CONTROL

About has no analytics switch or Privacy card: the fork sends no network
analytics. Automatic issue-reporting prompts remain a separate setting in the
Support group; do not add an analytics control to About without an operator
decision.

---

## 14. TIMELINE PRIVACY MODE

Place a compact, labelled Privacy switch with an eye-slash symbol at the trailing
edge of the filter row below Timeline search. Use the canonical `private_mode`
setting and shared switch accent; narrow layouts move trailing controls below the
origin/app filters. When on, show a wrapping 12pt note: "Only meetings and their recordings are saved on this Mac. Cotypist is paused." The help text
adds that switching clears temporary chats, that history from other devices still syncs
and that cloud providers still receive the audio and text they are used for. Default off; local only.

### Chat meeting context

The composer uses “Choose meetings” when no meeting is selected. The scope picker
keeps All saved meetings, Folder and Specific meetings; general new drafts open
on Specific meetings with no checked rows. Individual selections can be cleared
without broadening to the archive. Optional date fields stay within saved history
through today. An unused draft in a meeting document/folder shows that local
context; explicit choices, typed drafts and existing chats remain stable.

Attachment originals stay in place. The selected provider receives images and
only the document pages requested through tools; on-device Gemma reads document
text locally. Keep this disclosure at the shared 12pt helper-text size.

### New-feature discovery badges

Use one compact, static `New` tag beside a major feature entry or setting,
not every new control. It is the neutral `TranscriberBadge`: 11pt medium primary text
on the Graphite surface fill, 6pt horizontal and 2pt vertical padding, in the
small rounded tag. It never takes the accent blue. It has no shadow,
animation or hit target; the parent control retains its normal click behavior.
Badges disappear independently after feature interaction and stay dismissed across
relaunches. Scrolling, rendering and the guided tour do not dismiss them. The
0.8.6 introductions are Chat, Granola import, Cotypist, live dictation
and App Formatting. Quill predates this release and does not receive a New badge.

### Timeline presentation

The Timeline and Dictations pages are keyboard lists with no page title: the
bare search bar tops the page, with the activity chip beside it on the Timeline
and the "All apps" chip on Dictations, and the first row sits right under the
gray figure line ("0 day streak  93 words dictated  73 avg WPM", figures in white).
Rows are one 36pt line with the time in a 56pt column of tabular figures on the
left and the app and kind as gray tags on the right; Dictations rows have no
icon. The action bar heads the page, above the search bar, with Paste into the
app that was in front (Paste to front app when none is known) ⌘↵, Return, Ask
and Actions.
The activity menu shows its selected value without a separate visible label;
retain its accessible name. The figures of that line open the Insights
sections, and Insights also stands as a Capture sidebar row, Command-6 in the
default order. Saved sidebar orders keep it while preserving the other
positions.

Timeline does not display the inline iCloud companion/setup/status card. The
app formatting invitation and, on Dictations, the iPhone sync invitation show as
one notice in the action bar, one at a time, and closing either is saved. Keep
the compact header sync control and Settings → General sync setup, status and
recovery actions available. Background sync behavior and saved preferences are
unchanged. Accent labels and tinted actions use the shared 6:1 `accentText` role;
never use the raw saved accent as a label color on a neutral surface.

#### Floating surface references

- Alerts and floating notices follow Untitled UI Alerts at https://www.untitledui.com/react/components/alerts and Radix Alert Dialog at https://www.radix-ui.com/primitives/docs/components/alert-dialog.
- Capture and indicator toggles follow Untitled UI Toggles at https://www.untitledui.com/react/components/toggles, React Aria ToggleButtonGroup at https://react-spectrum.adobe.com/react-aria/ToggleButtonGroup.html and Ark UI Segment Group at https://ark-ui.com/react/docs/components/segment-group.
- The meeting overlay follows Untitled UI Modals at https://www.untitledui.com/react/components/modals and React Aria Dialog at https://react-spectrum.adobe.com/react-aria/Dialog.html.
- Actions follow Untitled UI Buttons at https://www.untitledui.com/react/components/buttons, shadcn/ui Button at https://ui.shadcn.com/docs/components/button and Untitled UI Tabs at https://www.untitledui.com/react/components/tabs.

## 15. AUDIO CLEAN UP DIALOG AND REMOVED AUDIO LINE

The clean up confirmation (`MeetingAudioCleanupConfirmationView` in `meeting-audio-cleanup-dialog.swift`)
is a page-local sheet and not a shared component. It follows the split confirmation sheet: a title, one
callout text, a `TranscriberCard` of label and value rows, an optional row with the shared check box
(`ZoomedCheckboxStyle` with its border) and the shared sheet footer at 60 points through its named
height. The width is 430 points through `rem(_)` at the 100 percent step. Cancel carries the cancel
key and Return and rests as the default. The confirm button is destructive while recordings stand in the
count and primary with the words "Turn on" when none do. Escape and Return cancel. VoiceOver reads
the counts and that the deletion cannot be undone. With Reduce Motion on, the sheet changes state without
movement, as every sheet does. The dialog keeps both buttons in view at the smallest settings window.
When the library cannot be read, the sheet says so, shows no card and no box for older meetings, and
its footer holds Cancel alone, so nothing can be confirmed from an uncounted library.

The removed audio line (`MeetingAudioRemovedLine` in `meeting-detail-view.swift`) stands where the player
card stood. It is an inset `TranscriberCard` with the callout step in secondary ink and the shared player
card padding. It replaces the missing-audio drawing of the player while a removal record stands for the
meeting. The keep button (`MeetingKeepAudioButton` in `meeting-detail-view.swift`) stands on the header
date line beside the folder chip as a regular secondary button whose padded shared label says whether
the audio is kept. A keep press while the clean up has claimed the recording for removal
saves nothing and says the choice could not be saved, so the button never reads kept over
removed audio. Neither part takes a new token. Both use `TranscriberTheme` roles and
`MeetingPageMetrics` only.

