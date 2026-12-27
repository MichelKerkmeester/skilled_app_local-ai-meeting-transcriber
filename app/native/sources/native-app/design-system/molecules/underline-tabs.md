# Underline tabs

The underlined tab row of a page header or pane. Tier 1, a single component. Follows Untitled UI's Underline tabs and the WAI-ARIA tabs pattern.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `options` | `[Option]` | - | The options to choose between. | stored property |
| `selection` | `Binding<Option>` | - | The chosen value, held by the caller. | stored property |
| `accessibilityLabel` | `String` | - | The spoken name for the part. | stored property |
| `title` | `(Option) -> String` | - | The title for a tab, by option. | stored property |
| `badge` | `(Option) -> String?` | `{ _ in nil }` | A small plate after the title, such as the count of the Sources tab. Nil draws none. | stored property |
| `accessibilityTitle` | `((Option) -> String)?` | `nil` | What VoiceOver reads for a tab when it differs from the drawn title, such as whether a terminal tab's shell is running. Nil reads the title. | stored property |
| `shortcut` | `(Option) -> TranscriberShortcut?` | `{ _ in nil }` | The keyboard shortcut for the part. | stored property |
| `showsKeyCaps` | `Bool` | `true` | A narrow row leaves the key caps out. The tooltip still names each key. | stored property |
| `scrolls` | `Bool` | `false` | Lets a row that is wider than its place scroll and keep the open tab in sight. Off where the caller asks the row for its own width. | stored property |
| `drawsRule` | `Bool` | `true` | Off where a block around the tabs draws the rule itself, across its whole width. | stored property |
| `barHeight` | `CGFloat?` | `nil` | The height in unzoomed points of a bar the tabs stand in. The labels then sit on its middle line, the underline lies at its foot and the bar draws the rule. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Tabs laid out horizontally. Each tab holds a label in 14 point medium, an optional key cap, which a narrow row leaves out, and a 2 point bottom indicator line in the accent role while selected, over the row's `listHairline` rule.

**Variants and sizes.** No variant axis. Tabs carry a name, optional shortcut and selected flag. The row is 36 points high with a 20 point gap between tabs. The selected label reads `textPrimary` while the rest read `listAsh`. One height and one underline weight from the underline tab metrics.

**States.** Rest, hover, selected, focused and disabled. Hover lifts the label to primary ink. A disabled tab uses `disabledGraphic` and does not answer the pointer. The selected tab keeps one font weight and moves the underline. Its key cap stays at full strength while the other caps sit at reduced opacity. Keyboard navigation draws the shared `transcriberFocusRing` inside the focused tab, or on the selected tab while the row alone holds focus, so a row never shows two rings. The arrow keys leave from the focused tab and take the ring along, and a mouse click never leaves one behind.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `TranscriberUnderlineTabMetrics.height` | `36` | The height of an underline tab row. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `TranscriberUnderlineTabMetrics.spacing` | `spacing2 2 px, spacing3 3 px, spacing4 4 px, spacing5 5 px, spacing6 6 px, spacing8 8 px, spacing9 9 px, spacing10 10 px, spacing12 12 px, spacing14 14 px, spacing16 16 px, spacing20 20 px, spacing24 24 px, spacing32 32 px` | The gap between underline tabs. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `TranscriberUnderlineTabMetrics.labelSize` | `TranscriberStep.text14` | The font size of an underline tab label. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `cornerTiny` | `4 px` | A tiny corner for a small mark. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `TranscriberUnderlineTabViewMetrics.labelBottomInset` | `TranscriberTheme.spacing9` | The bottom inset of an underline tab label. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `TranscriberUnderlineTabMetrics.underline` | `2` | The thickness of the underline tab indicator. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `spacing9` | `9 px` | A gap or inset of 9 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Tab semantics with the button trait and the selected trait. Return or Space activates. The screen maps number shortcuts. VoiceOver reads the tab name and its shortcut, and the tooltip names the shortcut in words.

**Usage.**

- Use it for in-page tabs such as the Notes and Transcript tabs above a finished meeting document.
- The Settings page uses a section list for its sections, not a tab row.

- Pass `scrolls` where the row can be wider than its place. The tabs then scroll in a `TranscriberTabScroller`, which keeps the open tab in sight, over a rule that stays put. While the row scrolls, each edge of the scroller holds an inset of the caret glyph and `spacing8`, outside the scrolling place, so no tab rests under a caret. A row that fits takes no inset. A caller that sizes whole tabs itself fills `TranscriberTabStripLogic.restingPlace` and passes `tabsFillRestingPlace`.
- Pass `barHeight` inside a Page bar. The labels then sit on its middle line and the bar draws the rule.
- Use `TranscriberUnderlineTabsBlock` where the tabs carry actions. It draws one line, then one line without the tab key caps, then the actions under the tabs. The rule always lies at the foot of the tab line with the underline of the open tab, and in that last form the actions take the line below it.
- Use `TranscriberSegmentedControl` for a mode switch that changes the whole page.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/chat-page-view.swift`: Chat screen, 1 mention.
- `app/native/sources/native-app/design-system/molecules/page-bar.swift`: Page bar (design-system/molecules/page-bar.md), 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, 1 mention.
- `app/native/sources/native-app/terminal-page-view.swift`: Terminal screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Underline tabs gallery](../../../../../assets/screenshots/components/dark/underline-tabs.png)

Swift: `TranscriberUnderlineTabs(options:selection:accessibilityLabel:title:badge:accessibilityTitle:shortcut:showsKeyCaps:scrolls:drawsRule:barHeight:)`, `TranscriberUnderlineTabsBlock(options:selection:accessibilityLabel:title:shortcut:isTabsDisabled:actions:)`, its parts `TranscriberUnderlineTab` and `TranscriberTabScroller` and the model `TranscriberUnderlineTabsLogic` in `underline-tabs.swift`. Pass `accessibilityTitle` where VoiceOver must read more than the drawn label, such as whether a terminal tab's shell is running. Pass `badge` for a small bordered plate after the title, such as the count of the Sources tab; VoiceOver reads the title and the badge together.

## Source

- [`underline-tabs.swift`](underline-tabs.swift)
