# List row

The one-line keyboard list item, the taller setup row and the display-only row.

![List row gallery](list-row.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberListRow` |
| Code | [`list-row.swift`](../../../../native/sources/native-app/design-system/molecules/list-row.swift) |
| Based on | [Untitled UI tables](https://www.untitledui.com/react/components/tables), with Raycast List.Item |
| Made for this app | 36 and 44 point rows, one click selects, Return opens. A drawn list says each place, 3 of 40. |

## When to use it

### Use it for

- A keyboard or mouse list of meetings, dictations, people, folders and searchable items.
- Onboarding permission rows, quick-reference rows and other 64 point cards with a trailing status or action.
- A title-first meeting row with `subtitleLine` carrying the folder and match count, with faces and time trailing.
- A display-only list of recordings or references through `isInteractive: false`.
- `subtitleBelowTitle` for a template row's default status or layout kind.
- `stacksSubtitle` for a 44 point row with a meeting cue.
- A setup row with an inline control, such as the meeting start choice, through `rowHeight` and `trailing`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Leading time | `leadingText` at `caption` in `textLabel` with tabular digits, in a 56 point column | Yes |
| Leading icon | A symbol, avatar, swatch or status glyph in a 15 point box | Yes |
| Title | One line at 13 points in the weight of `titleWeight` | No |
| Lines | `detail` or the older inputs, described under Lines | Yes |
| Meter | A flexible meter between the title and trailing columns | Yes |
| Trailing stack | Accessories at `spacing8` apart and optional avatars | Yes |
| Trailing | A custom `trailing` view in the setup layout | Yes |
| Caret | A 24 point caret after the accessories | Yes |

### List layout

- The list row stands on a [Selection plate](../selection-plate/README.md) with `horizontalInset` inside its two ends.
- A row with nothing at its end draws neither the spacer nor the trailing stack, so its words take that room.
- The list plate and its focus ring use `cornerMedium`, 8 points.

### Setup layout

- Setup has 16 point side padding and a 20 point glyph at `glyphLarge`.
- Its title is 13 points semibold and its subtitle is 12 points regular.
- Setup parts sit `setupSpacing`, 12 points, apart and setup text lines sit `setupTextSpacing`, 4 points, apart.

## Variants

### Layout

| Value | Looks like | Use it for |
|---|---|---|
| `list` | A list row, growing with a face or a line under the title | Keyboard or mouse lists of meetings, dictations, people, folders and search items |
| `setup` | A card with a large glyph and two text lines | Onboarding permission rows and quick-reference cards |

### Icon

| Value | Looks like | Use it for |
|---|---|---|
| `symbol` | A Phosphor glyph at `glyphSmall` in `textTertiary` | An item named by its icon |
| `avatar` | The shared avatar face | A person row |
| `swatch` | A `surfaceMark` square with `cornerTiny` | An item named by its title |
| `status` | A glyph in its tone hue, with a label when needed | A recording, failed or other state |

### Accessories

| Value | Looks like | Use it for |
|---|---|---|
| `tag(text, tone)` | A badge in its tone, neutral when disabled | A status tag or app name |
| `folder(name)` | A neutral `Folder <name>` badge | A meeting's folder |
| `text(text)` | Metadata in `textLabel` with tabular digits, kept whole | A trailing value such as a time |
| `column(text, column)` | A right-aligned metadata column in tabular digits | A date, clock, length or match count |
| `symbol(name, label)` | A `glyphSmall` glyph in `textLabel` with a help tag | A small gray symbol |
| `shortcut(shortcut)` | A shortcut hint | A key that runs the row |
| `dot(tone, label)` | A filled `dotSide` dot in its tone, with help | A live state |
| `ring(tone, label)` | An open `ringSide` ring with a 1.5 point stroke | An ended state that must not read as live |
| `meter(fraction, label)` | A flexible track in `textTertiary`, 40 points wide minimum | A share of a ranked total |
| `tintedMeter(fraction, color, label)` | A meter in a caller chart colour | A chart series share |
| `stat(text)` | A `calloutMedium` column in `textPrimary` with tabular digits | A trailing count |
| `percent(text)` | A `captionMedium` column in `textTertiary` with tabular digits | A trailing percentage |
| `status(text, symbol?, tone)` | A status label with an optional glyph, in its tone hue | A permission or process state |
| `action(title)` | A secondary button that runs `onAccessoryAction` | An inline row action |
| `hint(text)` | A quiet `captionMedium` label in `textRow` | A word before a shortcut cap |
| `keyCap(text)` | A `TranscriberKeyCap` chip | A chosen shortcut cap |

### Lines

| Input | Draws | Use it for |
|---|---|---|
| `detail.inline` | Beside the title at `callout` in `textTertiary` | A subtitle on the title line |
| `detail.below` or `subtitleLine` | Under the title in the title-first form at `metadata` in `textTertiary` | Folder and match count on a meeting row |
| `detail.excerpt` | After the title at `caption` in `textTertiary`, one line | A search result excerpt |
| `metaLine` | Under the title in `textLabel`, with a small inset above and below | Chat history message count and time |
| `subtitleBelowTitle` | Under the title at `metadata` in `textTertiary`, tight | A template's default status or layout kind |
| `stacksSubtitle` | Under a 14 point title with `spacing2` between lines | A 44 point row with a meeting cue |

## Sizes

- List: 36 points from `TranscriberListMetrics.rowHeight`.
- List with avatars or any line under the title: 44 points from `avatarRowHeight`.
- Setup: 64 points from `setupRowHeight`.
- Setup in a card of four rows: 56 points from `setupCompactRowHeight` through `rowHeight`.
- Setup with an inline control: 68 points from `setupControlRowHeight` with the custom trailing slot.
- `rowHeight` overrides the height in unzoomed points, such as the 44 point speaker picker row.

## States

| State | What changes |
|---|---|
| Rest | The plate draws nothing and the text takes its resting ink |
| Hover | The plate fills `backgroundHover` |
| Selected | The plate fills `surfaceSelected` |
| Focused | The shared focus ring draws inside the `cornerMedium` plate after keyboard navigation |
| Disabled | Text takes `textTertiary` once and shapes take `disabledGraphic` |
| Static | An `isInteractive: false` row takes no click, double-tap or hover |

- The enclosing list owns selection.
- Under Increase Contrast a selected plate adds a hairline `textLabel` edge.
- `onRaisedSurface` replaces the hover fill with the shared white overlay at `stateOverlayHover`.
- The setup layout is static except its trailing action button, which takes the shared secondary button states.

## Behaviour

### Lines

- `detail` holds the inline, below and excerpt lines.
- Each line carries its own highlights through the shared search highlight.

### Older inputs

- Among the older inputs, `metaLine` comes first, then `subtitleLine`, then `subtitleBelowTitle` or `stacksSubtitle`, else the inline subtitle.
- A row with a line under its title from the older inputs draws no inline subtitle.

### Title priority

- In the title-first form the title takes higher layout priority than the trailing accessory stack.
- Faces collapse to a count and other accessories yield before the title truncates.
- A one-line row with tags lets the tag keep its whole word and cuts the title first, as with an app name.

### Folder badge

- A folder badge stays whole like a tag. Where it cannot stand beside a readable title it leaves the row.
- The row's help names the folder and VoiceOver still reads it.

### Caret and drop

- A `caret` is a 24 point `TranscriberRowCaret` after accessories with its own click.
- A caret stands on a row that holds more than its line shows.
- `showsDropLine` draws the 2 point drop line above the target row.

### Plate and measure

- `horizontalInset` defaults to `rowInset`, 10 points.
- `drawsPlate` leaves `horizontalInset` unchanged. A flush row passes `horizontalInset: 0`.

### Search marks

- A marked title too long is cut before marking. The ellipsis is never marked and visible letters keep their mark.
- VoiceOver reads the whole title.

### Date and time columns

- A `.date` column is as wide as `28.12.2026` or `Yesterday`, so dates line up and none is cut.
- A `.dateTime` column holds a day and its clock time in one value, such as `28.12.2026 16:45`.
- Its fixed width comes from the widest full date before every clock the region shows. Meeting rows fill it from `listDateTime`.
- Numeric list dates use `listDate`, or `listDateTime` where date and clock share a value.
- Today and Yesterday stay words where the list uses relative forms.
- A `.time` column takes the widest localized short clock as its minimum width.

### Other columns and meters

- A `.length` column takes `10:59:00` as its minimum width.
- Longer values grow and an empty value keeps the column's place.
- A `.matchCount` column has fixed width measured from `99 matches`.
- A meter stretches between title and trailing columns. `titleColumnWidth` fixes the title above meters.

## Keyboard and VoiceOver

### Keyboard

- A single click selects the row. A double click or Return activates it.
- `accessibilityHint` names the primary action, by default `Open`.

### VoiceOver

- A drawn list gives each row its place with `transcriberListPosition`, such as 3 of 40.
- A list row of words is one element with the button trait and selected trait when selected.
- A row with avatars or a caret keeps its children apart.
- A static row has no button trait and reads plain text.
- The setup layout reads as one element unless it has an inline action or custom trailing control.
- With an inline action or custom trailing control, the children stay their own focusable elements.
- A row with nested controls uses a custom view with the same plate and layout.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 42 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `icon` | `TranscriberListIcon?` | - | The glyph the part draws. |
| `title` | `String` | - | The title shown. |
| `subtitle` | `String?` | `nil` | The subtitle words under the title, when one stands. |
| `detail` | `TranscriberRowDetail?` | `nil` | The lines beside and under the title. The older line inputs below forward to the same places and lose to it. |
| `subtitleBelowTitle` | `Bool` | `false` | Draws the subtitle on its own line under the title, for a list whose rows carry secondary metadata such as a template's default status or layout kind. |
| `stacksSubtitle` | `Bool` | `false` | Draws the subtitle on a second line under the title, for a 44 point row with a meeting cue. |
| `excerpt` | `String?` | `nil` | Optional third line for a search result excerpt, hidden when nil. |
| `subtitleLine` | `String?` | `nil` | A secondary line under the title, for a title-first meeting row: the folder and match count. |
| `subtitleBadge` | `TranscriberRowBadge?` | `nil` | The state of the item before the secondary line, for a row too tight to carry it at its end. |
| `subtitleLineHighlights` | `[String]` | `[]` | Words of a search to highlight on the secondary line. |
| `metaLine` | `String?` | `nil` | A secondary meta line under the title, as chat history rows show the message count and time. |
| `metaLineHighlights` | `[String]` | `[]` | Words of a search to highlight on the meta line. |
| `titleColumnWidth` | `CGFloat?` | `nil` | A fixed title column width, as a ranking breakdown row aligns its names above the meters. |
| `titleHighlights` | `[String]` | `[]` | Words of a search to highlight in the title, so a reader sees why a row came back. |
| `titleMatchesWholeWords` | `Bool` | `false` | True marks a title's matches only where they are whole words, for a row whose match count was made word by word. A row listed for part of a word keeps marking that part. |
| `subtitleHighlights` | `[String]` | `[]` | Words of a search to highlight in the subtitle, so a reader sees why a row came back. |
| `excerptHighlights` | `[String]` | `[]` | Words of a search to highlight in the excerpt line. |
| `leadingText` | `String?` | `nil` | A gray accessory before the icon in tabular figures, such as the time of an activity feed row. |
| `accessories` | `[TranscriberListAccessory]` | `[]` | The trailing accessories the row draws. |
| `avatars` | `AnyView?` | `nil` | The trailing avatar slot, type-erased so the row stays a molecule and never names the browser's person views. |
| `titleInk` | `Color` | `TranscriberTheme.textPrimary` | The title ink. A row inside a detail pane takes the pane's softer text, as Raycast draws it. |
| `titleSemantic` | `String` | `"value"` | What the row's words stand for. A navigation or choice row is not a value, so its unchosen gray follows rule 7 and is not reported as gray value ink. |
| `rowHeight` | `CGFloat?` | `nil` | The row's height in unzoomed points when a surface needs a taller row than the list default. |
| `titleWeight` | `Font.Weight` | `.medium` | The title weight. Rows keep the shared medium default unless a surface such as the chat history asks for the stronger semibold title. |
| `titleLineLimit` | `-` | `1` | The lines a stacked row's title may take before it is cut. |
| `readsOneSize` | `Bool` | `false` | True sets the trailing values in the title's size, for a surface whose row reads at one size. |
| `belowLineSize` | `CGFloat?` | `nil` | The point size of the line under the title in unzoomed points, for a two line row whose second line reads at the title's size. Nil keeps the metadata face that every other two line row draws its second line in. The ink stays each form's own. |
| `isSelected` | `Bool` | - | Whether the part stands selected. |
| `accessibilityHint` | `String` | `"Open"` | The extra words VoiceOver reads after the row. |
| `isInteractive` | `Bool` | `true` | A static row shows its content without click, double-tap, hover or button actions, for a display-only list such as the review sheet's eligible recordings. |
| `layout` | `TranscriberListRow.Layout` | `.list` | The layout form the part takes. |
| `horizontalInset` | `CGFloat` | `TranscriberListMetrics.rowInset` | The side inset of the row's content in unzoomed points. |
| `trailing` | `AnyView?` | `nil` | A custom trailing view for the setup layout, such as a hint beside a shortcut cap. |
| `onAccessoryAction` | `(() -> Void)?` | `nil` | Runs when the row's trailing action accessory is pressed. |
| `caret` | `TranscriberRowCaret?` | `nil` | A caret after the accessories that opens and closes what the row holds. |
| `reservesCaretSlot` | `Bool` | `false` | Keeps the room of a caret on a row without one, so the columns before it hold one x down a list that mixes rows with and without details. |
| `showsDropLine` | `Bool` | `false` | True while a dragged row would land in front of this one. |
| `onRaisedSurface` | `Bool` | `false` | True for a row of a raised panel or sheet. |
| `drawsPlate` | `Bool` | `true` | False for a row whose caller lights a taller plate, around the line and what it opens. |
| `onEndWidthChange` | `((CGFloat) -> Void)?` | `nil` | Reports the drawn width of the trailing accessories, for a caller that sets text beside them. |
| `onSelect` | `() -> Void` | - | Called when the reader chooses. |
| `onActivate` | `() -> Void` | - | Called when the part is activated. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 63 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `topHighlightOpacity` | `0.07` | The white line along the top edge of a raised surface. |
| `TranscriberListMetrics.columnTextSize` | `TranscriberStep.text11` | The point size of a trailing column's text, the metadata face. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `TranscriberListMetrics.dropLineHeight` | `2` | The line that shows where a dragged row would land. |
| `cornerSelectedRow` | `6 px` | The corner of the plate of a selected row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `TranscriberListMetrics.rowInset` | `TranscriberStep.space10` | The side inset of a list row's content. A row drawn without a plate may pass zero. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberListMetrics.rowHeight` | `TranscriberRowHeight.list.height` | The height of a list row. |
| `TranscriberListMetrics.avatarRowHeight` | `TranscriberRowHeight.twoLine.height` | A row carrying an avatar stack grows to leave room for the faces and their hover ring. |
| `TranscriberListMetrics.titleSize` | `TranscriberStep.text13` | The font size of a list row title. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `TranscriberListMetrics.leadingTextWidth` | `56` | The width of the leading text column in a list row. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberListMetrics.stackedTitleSize` | `TranscriberStep.text13` | A stacked two-line row title, such as the speaker picker's person name. |
| `TranscriberListMetrics.leastTitleWidth` | `96` | What a one line row keeps of a long title before its folder chip has to leave. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberListMetrics.caretHitSize` | `24` | - |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberListMetrics.setupSpacing` | `TranscriberStep.space12` | The spacing between setup row parts. |
| `TranscriberListMetrics.setupTextSpacing` | `TranscriberStep.space4` | The spacing between setup row text lines. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `TranscriberListMetrics.setupSubtitleSize` | `TranscriberStep.text13` | The font size of a setup row subtitle. |
| `TranscriberListMetrics.setupAccessorySpacing` | `TranscriberStep.space8` | The spacing of setup row accessories. |
| `TranscriberListMetrics.setupHorizontalPadding` | `TranscriberStep.space16` | The horizontal padding of a setup row. |
| `TranscriberListMetrics.setupRowHeight` | `64` | The taller setup row used by the onboarding permission and quick-reference cards. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `TranscriberListMetrics.meterRadius` | `rem(TranscriberStep.corner4)` | The corner radius of a list row meter. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `TranscriberListMetrics.meterMinWidth` | `rem(40)` | The least width of a list row meter. |
| `TranscriberListMetrics.meterHeight` | `rem(6)` | A meter accessory's track and fill, and the trailing columns beside it. |
| `TranscriberListMetrics.setupStatusSpacing` | `TranscriberStep.space4` | The spacing of a setup row status. |
| `TranscriberListMetrics.setupStatusGlyphSize` | `15` | The size of a setup row status glyph. |
| `TranscriberListMetrics.setupStatusSize` | `TranscriberStep.text13` | The font size of setup row status text. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `TranscriberListMetrics.setupActionHeight` | `28` | The height of a setup row action. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `info` | `#56C2FF` | Agent activity on screen and an available update. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberListMetrics.iconBoxSide` | `15` | The box a row's leading glyph or swatch stands in. |
| `cornerTiny` | `4 px` | A tiny corner for a small mark. |
| `TranscriberListMetrics.dotSide` | `6` | The live status dot and the slightly wider open ring of an ended one. |
| `TranscriberListMetrics.ringStroke` | `rem(1.5)` | - |
| `TranscriberListMetrics.ringSide` | `7` | The side of a ring accessory in a list row. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `TranscriberListMetrics.statWidth` | `rem(32)` | The width of a stat accessory column in a list row. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `TranscriberListMetrics.percentWidth` | `rem(44)` | The width of a percent accessory column in a list row. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Components screen: `design-system/components-screen.swift`
- Insights screen: `insights-view.swift`
- Meeting participants screen: `meeting-participants-view.swift`
- Meeting speaker assignment screen: `meeting-speaker-assignment-view.swift`
- Onboarding screen: `onboarding-view.swift`
- Settings screen: `settings-page.swift`
- Speaker backfill review screen: `speaker-backfill-review-view.swift`

### Parts

- [Context rail](../../organisms/context-rail/README.md)

### Other files

- Activity list components file: `activity-list-components.swift`
- Chat popover chrome file: `chat-popover-chrome.swift`
- Global search panel file: `global-search-panel.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

### Custom rows

- `ActivityRowView` (`activity-list-components.swift`) wraps `TranscriberListRow` with its context menu and expandable details block, as a composite of the shared row.
- On the Dictations list every row carries the row caret. The open text takes the place of the cut line on the row's text edge.
- `ModelsListRow` (`models-list-layout.swift`) keeps a fixed status column, model glyph and adaptive chips under `ViewThatFits`, which the accessory enum cannot express.
- Onboarding permission rows, quick-reference rows and the meeting setup card use `TranscriberListRow` with `layout: .setup`, status and action accessories and the `trailing` slot.
- `SearchDictationRow` and `SearchMeetingRow` (`search-results-view.swift`) draw a highlighted excerpt and per-row copy actions through the shared search highlight.
- `ICloudLinkedDeviceRow` (`settings-view.swift`) is a status chip with a glyph, two text lines and a check mark.

### Dictionary suggestion row

- `DictionarySuggestionRow` (`dictionary-review-view.swift`) stands in the Dictionary review queue with heard and written words. It carries a New word or Add variant badge and names the meeting or app it came from.

### More custom rows

- `PermissionGuideAppRow` and `AccessibilityPermissionDragRowView` live in `accessibility-permission-guide-controller.swift` at fixed metrics, on the exempt permission-guide surface.
- `SidebarRowFeedback` is the sidebar navigation feedback modifier in the design system screen control styles.
- `DictationFeedRowView` in `dictation-feed-row.swift` draws one dictation whole: a grid of time, app with tags and wrapping text capped at 512 points.
- It shows word count, Play and Copy. Play and Copy sit at one x on every entry.
- Improve and Into a note sit under the chosen entry.
- The Models job card and `ModelsScoreBar` (`models-view.swift`) stay page-local on the shared inset `TranscriberCard` for one job's choice and measured scores.

### Row mechanics

- `TranscriberReorderableRow` in `list-components.swift` takes `checkboxTrails` to stand its square check box at the end.
