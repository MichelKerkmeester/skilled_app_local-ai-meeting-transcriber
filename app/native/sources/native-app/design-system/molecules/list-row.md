# List row

The one-line keyboard list item, the taller setup row and the display-only row: leading text, icon, title, optional subtitle or title-first secondary line and trailing accessories or a custom trailing slot. Tier 1, a single component with two layouts. Follows Raycast's `List.Item` accessories model and Untitled UI's table row.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `icon` | `TranscriberListIcon?` | - | The glyph the part draws. | stored property |
| `title` | `String` | - | The title shown. | stored property |
| `subtitle` | `String?` | `nil` | The subtitle words under the title, when one stands. | stored property |
| `detail` | `TranscriberRowDetail?` | `nil` | The lines beside and under the title. The older line inputs below forward to the same places and lose to it. | stored property |
| `subtitleBelowTitle` | `Bool` | `false` | Draws the subtitle on its own line under the title, for a list whose rows carry secondary metadata such as a template's default status or layout kind. | stored property |
| `stacksSubtitle` | `Bool` | `false` | Draws the subtitle on a second line under the title, for a 44 point row with a meeting cue. | stored property |
| `excerpt` | `String?` | `nil` | Optional third line for a search result excerpt, hidden when nil. | stored property |
| `subtitleLine` | `String?` | `nil` | A secondary line under the title, for a title-first meeting row: the folder and match count. | stored property |
| `subtitleBadge` | `TranscriberRowBadge?` | `nil` | The state of the item before the secondary line, for a row too tight to carry it at its end. | stored property |
| `subtitleLineHighlights` | `[String]` | `[]` | Words of a search to highlight on the secondary line. | stored property |
| `metaLine` | `String?` | `nil` | A secondary meta line under the title, as chat history rows show the message count and time. | stored property |
| `metaLineHighlights` | `[String]` | `[]` | Words of a search to highlight on the meta line. | stored property |
| `titleColumnWidth` | `CGFloat?` | `nil` | A fixed title column width, as a ranking breakdown row aligns its names above the meters. | stored property |
| `titleHighlights` | `[String]` | `[]` | Words of a search to highlight in the title, so a reader sees why a row came back. | stored property |
| `titleMatchesWholeWords` | `Bool` | `false` | True marks a title's matches only where they are whole words, for a row whose match count was made word by word. A row listed for part of a word keeps marking that part. | stored property |
| `subtitleHighlights` | `[String]` | `[]` | Words of a search to highlight in the subtitle, so a reader sees why a row came back. | stored property |
| `excerptHighlights` | `[String]` | `[]` | Words of a search to highlight in the excerpt line. | stored property |
| `leadingText` | `String?` | `nil` | A gray accessory before the icon in tabular figures, such as the time of an activity feed row. | stored property |
| `accessories` | `[TranscriberListAccessory]` | `[]` | The trailing accessories the row draws. | stored property |
| `avatars` | `AnyView?` | `nil` | The trailing avatar slot, type-erased so the row stays a molecule and never names the browser's person views. | stored property |
| `titleInk` | `Color` | `TranscriberTheme.textPrimary` | The title ink. A row inside a detail pane takes the pane's softer text, as Raycast draws it. | stored property |
| `rowHeight` | `CGFloat?` | `nil` | The row's height in unzoomed points when a surface needs a taller row than the list default. | stored property |
| `titleWeight` | `Font.Weight` | `.medium` | The title weight. Rows keep the shared medium default unless a surface such as the chat history asks for the stronger semibold title. | stored property |
| `belowLineSize` | `CGFloat?` | `nil` | The point size of the line under the title in unzoomed points, for a two line row whose second line reads at the title's size. Nil keeps the metadata face that every other two line row draws its second line in. The ink stays each form's own. | stored property |
| `isSelected` | `Bool` | - | Whether the part stands selected. | stored property |
| `accessibilityHint` | `String` | `"Open"` | The extra words VoiceOver reads after the row. | stored property |
| `isInteractive` | `Bool` | `true` | A static row shows its content without click, double-tap, hover or button actions, for a display-only list such as the review sheet's eligible recordings. | stored property |
| `layout` | `TranscriberListRow.Layout` | `.list` | The layout form the part takes. | stored property |
| `horizontalInset` | `CGFloat` | `TranscriberListMetrics.rowInset` | The side inset of the row's content in unzoomed points. | stored property |
| `trailing` | `AnyView?` | `nil` | A custom trailing view for the setup layout, such as a hint beside a shortcut cap. | stored property |
| `onAccessoryAction` | `(() -> Void)?` | `nil` | Runs when the row's trailing action accessory is pressed. | stored property |
| `caret` | `TranscriberRowCaret?` | `nil` | A caret after the accessories that opens and closes what the row holds. | stored property |
| `reservesCaretSlot` | `Bool` | `false` | Keeps the room of a caret on a row without one, so the columns before it hold one x down a list that mixes rows with and without details. | stored property |
| `showsDropLine` | `Bool` | `false` | True while a dragged row would land in front of this one. | stored property |
| `onRaisedSurface` | `Bool` | `false` | True for a row of a raised panel or sheet. | stored property |
| `drawsPlate` | `Bool` | `true` | False for a row whose caller lights a taller plate, around the line and what it opens. | stored property |
| `onEndWidthChange` | `((CGFloat) -> Void)?` | `nil` | Reports the drawn width of the trailing accessories, for a caller that sets text beside them. | stored property |
| `onSelect` | `() -> Void` | - | Called when the reader chooses. | stored property |
| `onActivate` | `() -> Void` | - | Called when the part is activated. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: optional leading time text in a 56 point tabular column, optional leading icon (symbol, avatar, swatch or status glyph), title, optional subtitle with optional search highlights, an optional excerpt line, an optional secondary `metaLine` such as chat history's `2 messages · 09:34` with optional `metaLineHighlights`, a flexible spacer and a trailing accessory stack or custom `trailing` view. A row with nothing at its end draws neither the spacer nor the stack, so its words take that room. Accessories are a tag, folder badge, text, column, symbol, shortcut, dot, ring, meter, stat, percent, status, action, hint or chip key cap. In the title-first form the `subtitleLine` sits directly under the title in `metadata` `textSecondary` with optional `subtitleLineHighlights` from the shared search highlight, and the title takes higher layout priority than the trailing accessory stack, so the faces collapse to a count and the other accessories yield before the title truncates. A row with the title alone works the other way round for tags: a tag such as an app name keeps its whole word and the title is cut first. A `column` accessory draws a metadata value in a right-aligned trailing column in tabular figures. A `.date` column is as wide as a date such as `25.12.2026` or the word Yesterday, so dates line up across rows and none is cut. Numeric list dates use `TranscriberDateFormatting.listDate`, or `listDateTime` where date and clock share one value. Today and Yesterday stay as words where the list already uses those relative forms. A `.time` column uses the widest localized short-clock sample from `timeSamples(locale:)` as its minimum width and a `.length` column uses `10:59:00` as its minimum width. Longer values grow and an empty value keeps the column's place. A `.matchCount` column holds a search match count at the fixed width measured from `99 matches` (`longestMatchCount`), so the column does not use the growing minimum-width behavior of `.time` and `.length`. A meter stretches between the title and the trailing columns for a ranked breakdown row, and `titleColumnWidth` fixes the title column above the meters. The title uses `titleWeight`, medium by default while chat history rows pass semibold. The list layout sits on the selection plate with `horizontalInset` inside its two ends, `spacing10` by default, and a row set flush in a card under its title, as the Insights app rows are, passes zero. The setup layout is a 64 point row with 16 point side padding, a 20 point leading glyph, a 13 point semibold title and a 12 point regular subtitle, used by the onboarding permission and quick-reference cards. A setup row carrying an inline control, such as the meeting start choice, uses the 68 point `setupControlRowHeight` and its custom trailing slot.

**End of the row and dragging.** `caret` is a `TranscriberRowCaret`, a 24 point caret after the accessories with its own click, for a row that holds more than its line shows. `reservesCaretSlot` keeps that 24 point room on a row without a caret, so the columns before it hold one x down a mixed list. `showsDropLine` draws the 2 point `TranscriberDropLine` over the row a dragged one would land in front of. `onRaisedSurface` gives a row in a panel or sheet the overlay hover. `drawsPlate` is false where the caller lights a taller plate around the line and what it opens. `onEndWidthChange` reports the drawn width of the trailing accessories, for text set beside them. `titleMatchesWholeWords` marks only whole words in the title, for a row whose match count was made word by word. A marked title too long for its room is cut before it is marked (`TranscriberRowTitleCut`), so the ellipsis is never marked, the letters that still show keep their mark and VoiceOver reads the whole title. `TranscriberReorderableRow` in `list-components.swift` takes `checkboxTrails` to stand its square check box at the end.

**Lines.** `detail` is a `TranscriberRowDetail` with an `inline` text beside the title, a `below` line under it and a search `excerpt`, each with its own highlights. The older inputs, `subtitle`, `subtitleBelowTitle`, `stacksSubtitle`, `subtitleLine`, `metaLine` and `excerpt`, forward to the same places and lose to `detail`.

**Variants and sizes.** Axes are `icon` (`symbol`, `avatar`, `swatch`, `status`), `accessory` (`tag`, `folder`, `text`, `column`, `symbol`, `shortcut`, `dot`, `ring`, `meter`, `tintedMeter`, `stat`, `percent`, `status`, `action`, `hint`, `keyCap`) and `layout` (`list`, `setup`). `tintedMeter` is the meter drawn in a caller chart colour with its label, as the Insights app rows use. `subtitleBelowTitle` draws the subtitle on its own line under the title, such as a template's Default for new meetings metadata or Custom layout line, `stacksSubtitle` draws the subtitle on a second line under the title for a 44 point row with a meeting cue, and `subtitleLine` is the title-first secondary line carrying the folder and match count. The row grows to the 44 point `TranscriberListMetrics.avatarRowHeight` when it holds avatars or any line under the title. `titleInk` softens the title inside a detail pane, `titleWeight` defaults to medium while chat history rows pass semibold. `belowLineSize` in unzoomed points draws the line under the title at that size in the regular face, and nil keeps the metadata face. `accessibilityHint` names the default action. The list layout is 36 points high from `TranscriberListMetrics.rowHeight`, with an optional `rowHeight` override for a taller density such as the 44 point speaker picker row, the setup layout is 64 points high from `TranscriberListMetrics.setupRowHeight`, or 56 through `rowHeight` with `setupCompactRowHeight` in a card of four rows, and a setup row with an inline control is 68 points high from `TranscriberListMetrics.setupControlRowHeight`. A caller may set `isInteractive` to false for a display-only row, which drops click, double-tap, hover and button actions and reads as static text.

A `status` icon draws its glyph in the hue of its state, coral for recording and failed and amber for processing and interrupted, with a label for VoiceOver when no text of the row names the state. `horizontalInset` defaults to `TranscriberListMetrics.rowInset` (10 points). `drawsPlate` does not change it. A caller must pass `horizontalInset: 0` explicitly for a flush row.

**States.** The list layout has rest, hover, selected and disabled states: hover fills the plate with `backgroundHover` and selected fills it with `surfaceSelected`. The enclosing list owns selection, and the row draws the shared inside focus ring when its real keyboard focus arrives: `.transcriberFocusRing(..., placement: .inside)` on `RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)`, shown while `isFocused` after keyboard navigation. The setup layout is static except for its trailing action button, which takes the shared secondary button states. Status accessories read success in `successText`, neutral status in `listAsh` and warning or destructive tones in their theme roles. A row under `.disabled` draws its title, lines and text accessories in `textTertiary` once and its shapes, such as dots, meters and faces, at `disabledGraphic`. A static `isInteractive: false` row has no hover or pressed state.

**Folder badge.** A folder badge stays whole like a tag. Where it cannot stand beside a readable title it leaves the row, the row's help names the folder and VoiceOver still reads it.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `topHighlightOpacity` | `0.07` | The white line along the top edge of a raised surface. |
| `TranscriberListMetrics.columnTextSize` | `TranscriberStep.text11` | The point size of a trailing column's text, the metadata face. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `TranscriberListMetrics.dropLineHeight` | `2` | The line that shows where a dragged row would land. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `TranscriberListMetrics.rowInset` | `TranscriberStep.space10` | The side inset of a list row's content. A row drawn without a plate may pass zero. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberListMetrics.rowHeight` | `TranscriberRowHeight.list.height` | The height of a list row. |
| `TranscriberListMetrics.avatarRowHeight` | `TranscriberRowHeight.twoLine.height` | A row carrying an avatar stack grows to leave room for the faces and their hover ring. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `TranscriberListMetrics.leadingTextWidth` | `56` | The width of the leading text column in a list row. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `TranscriberListMetrics.stackedTitleSize` | `TranscriberStep.text14` | A stacked two-line row title, such as the speaker picker's person name. |
| `TranscriberListMetrics.titleSize` | `TranscriberStep.text13` | The font size of a list row title. |
| `TranscriberListMetrics.leastTitleWidth` | `96` | What a one line row keeps of a long title before its folder chip has to leave. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `TranscriberListMetrics.caretHitSize` | `24` | - |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `TranscriberListMetrics.setupSpacing` | `TranscriberStep.space12` | The spacing between setup row parts. |
| `TranscriberListMetrics.setupTextSpacing` | `4` | The spacing between setup row text lines. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `TranscriberListMetrics.setupSubtitleSize` | `TranscriberStep.text12` | The font size of a setup row subtitle. |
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
| `TranscriberListMetrics.setupStatusSize` | `TranscriberStep.text12` | The font size of setup row status text. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `TranscriberListMetrics.setupActionHeight` | `28` | The height of a setup row action. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `info` | `#56C2FF` | Agent activity on screen and an available update. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `TranscriberListMetrics.iconBoxSide` | `15` | The box a row's leading glyph or swatch stands in. |
| `cornerTiny` | `4 px` | A tiny corner for a small mark. |
| `TranscriberListMetrics.dotSide` | `6` | The live status dot and the slightly wider open ring of an ended one. |
| `TranscriberListMetrics.ringSide` | `7` | The side of a ring accessory in a list row. |
| `calloutMedium` | `fontSize 13 px, fontWeight 500` | The calloutMedium type role at 13 points with medium weight. |
| `TranscriberListMetrics.statWidth` | `rem(32)` | The width of a stat accessory column in a list row. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `TranscriberListMetrics.percentWidth` | `rem(44)` | The width of a percent accessory column in a list row. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The list layout is one combined accessibility element with the button trait and the selected trait while selected. A double click or Return activates, a single click selects, and the hint names the primary action. A static `isInteractive: false` row carries no button trait, hint or activation and reads its title and subtitle as plain text. A row with nested controls uses a custom view with the same selection plate and layout. The setup layout combines its text and trailing hints into one reading unless it carries an inline action button or a custom trailing control, in which case the children stay their own focusable elements.

**Custom rows.** The rows the audit named stay custom or are superseded, and the reason is recorded here so a look-alike is not added by accident:

- `ActivityRowView` (`activity-list-components.swift`) wraps `TranscriberListRow` with the context menu and the expandable details block. On the Dictations list every row carries the row caret, the open text takes the place of the cut line and starts on the row's text edge. It is a composite of the shared row, not a second row recipe.
- `ModelsListRow` (`models-list-layout.swift`) keeps a fixed status column, a model glyph and adaptive chips that step down under `ViewThatFits`, which the accessory enum does not express.
- Onboarding permission rows, quick-reference rows and the meeting setup card use `TranscriberListRow` with `layout: .setup`, the status and action accessories and the `trailing` slot instead of a local row recipe.
- `SettingsSectionRow` and `DictionaryWordRow` and `DictionaryEditRow` are superseded by the inline table and settings rows at this head.
- `SearchDictationRow` and `SearchMeetingRow` (`search-results-view.swift`) render a highlighted excerpt and per-row copy actions through the shared `TranscriberSearchHighlightLogic`, so they keep their search-specific layout without a private tint helper.
- `DictionarySuggestionRow` (`dictionary-review-view.swift`) stands in the Dictionary review queue with the heard and written words, a New word or Add variant badge, and the meeting or app it came from.
- `ICloudLinkedDeviceRow` (`settings-view.swift`) is a status chip with a glyph, two text lines and a check mark.
- `PermissionGuideAppRow` and `AccessibilityPermissionDragRowView` (`accessibility-permission-guide-controller.swift`) belong to the exempt permission-guide surface at fixed metrics.
- `SidebarRowFeedback` is the sidebar navigation feedback modifier and lives in the design-system screen control styles.
- `DictationFeedRowView` (`dictation-feed-row.swift`) draws one dictation whole in a grid of time, app with its tags under it, wrapping text capped at 512 points, word count, Play and Copy at one x on every entry, with Improve and Into a note under the chosen entry.
- The Models job card and `ModelsScoreBar` (`models-view.swift`) stay page-local, drawn on the shared inset `TranscriberCard`, because they show one job's choice and measured scores.

**Usage.**

- Use the list layout for a keyboard or mouse list of meetings, dictations, people, folders and searchable items.
- Use the setup layout for onboarding permission rows, quick-reference rows and other 64 point cards with a trailing status or action.
- Use `subtitleLine` for a title-first meeting row, with the folder and match count on the secondary line and the faces and time trailing.
- Use a static `isInteractive: false` row for a display-only list of recordings or references.
- Use `TranscriberActionRow` inside a Menu panel and `SettingsRow` inside Settings.
- Add a new accessory to the enum when the shared row needs it instead of a new row struct.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-list-components.swift`: Activity list components file, 1 mention.
- `app/native/sources/native-app/chat-popover-chrome.swift`: Chat popover chrome file, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/design-system/organisms/context-rail.swift`: Context rail (design-system/organisms/context-rail.md), 2 mentions.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 5 mentions.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 2 mentions.
- `app/native/sources/native-app/meeting-participants-view.swift`: Meeting participants screen, 2 mentions.
- `app/native/sources/native-app/meeting-speaker-assignment-view.swift`: Meeting speaker assignment screen, 2 mentions.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 1 mention.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 5 mentions.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/speaker-backfill-review-view.swift`: Speaker backfill review screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![List row gallery](../../../../../assets/screenshots/components/dark/list-row.png)

Swift: `TranscriberListRow(icon:title:subtitle:detail:subtitleBelowTitle:stacksSubtitle:excerpt:subtitleLine:subtitleBadge:subtitleLineHighlights:metaLine:metaLineHighlights:titleColumnWidth:titleHighlights:titleMatchesWholeWords:subtitleHighlights:excerptHighlights:leadingText:accessories:avatars:titleInk:rowHeight:titleWeight:belowLineSize:isSelected:accessibilityHint:isInteractive:layout:horizontalInset:trailing:onAccessoryAction:caret:reservesCaretSlot:showsDropLine:onRaisedSurface:drawsPlate:onEndWidthChange:onSelect:onActivate:)` in `design-system/molecules/list-row.swift`.

## Source

- [`list-row.swift`](list-row.swift)
