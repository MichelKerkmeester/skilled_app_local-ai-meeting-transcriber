# Underline tabs

The underlined tab row of a page header or pane.

![Underline tabs gallery](underline-tabs.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberUnderlineTabs` |
| Code | [`underline-tabs.swift`](../../../../native/sources/native-app/design-system/molecules/underline-tabs.swift) |
| Based on | [Untitled UI tabs](https://www.untitledui.com/react/components/tabs), with WAI-ARIA tabs |
| Made for this app | No dead gap between tabs and the outer words stand on the content edge (owner). Key caps name the number keys. |

## When to use it

### Use it for

- In-page tabs such as Notes and Transcript above a finished meeting document.
- Tabs that carry actions, through `TranscriberUnderlineTabsBlock`.

### Use something else

- The Settings page uses a section list, not a tab row.
- A whole-page mode switch: `TranscriberSegmentedControl`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Tab label | A 13 point medium title | No |
| Badge | A `metadata` plate after the title, or a plain dimmer count with `badgeStyle` plain | Yes |
| Key cap | A `TranscriberShortcutHint` for the shortcut | Yes |
| Indicator | A 2 point `accent` line at the selected tab's bottom | No |

### Spacing and plate

- The row is 36 points high. Neighbouring tabs touch, so no click falls between them.
- The room between two words is padding inside the tabs, 10 points at each side.
- The first and last word stand on the content edge, because their outer padding lies past it.
- Hover and press fill a 28 point plate inside the side room.

### Label, underline and count

- The label reads `textLabel` at rest and `textPrimary` when selected or hovered.
- The selected tab draws a 2 point `accent` underline, as wide as its word and count, over `listHairline`.
- The key cap is full strength on the selected tab and dimmer on the others. A narrow row leaves caps out.
- A badge is `metadata` on `surfacePrimary` at `cornerTiny`, with a `surfaceBorder` hairline and `spacing4` by `spacing2` padding.
- With `badgeStyle` plain, the count is a caption number in `textTertiary` with no plate. A chooser uses it so the count never competes with the row titles.
- A badge or key cap never changes the label weight.

## States

| State | What changes |
|---|---|
| Rest | The label reads `textLabel` |
| Hover | The label lifts to `textPrimary` over a `backgroundHover` plate |
| Pressed | The plate takes `surfacePrimary` |
| Selected | The label reads `textPrimary`, the `accent` underline shows and the key cap is full strength |
| Focused | The shared `transcriberFocusRing` draws inside the focused tab, or on the selected tab while the row holds focus |
| Disabled | The tab and underline take `disabledGraphic` and ignore the pointer |

- One label weight serves every state, so selecting never shifts neighbours.
- A row never shows two rings. Arrow keys take the ring along, and a click leaves none.

## Behaviour

### Scrolling

- `scrolls` lets a row wider than its place scroll in `TranscriberTabScroller`. It keeps the open tab in sight over a fixed rule.
- While it scrolls, each edge fades 24 points where more tabs follow and shows a caret glyph.
- Each edge holds the caret inset of `glyphSmall` and `spacing8`, so no tab rests under a caret.
- A row that fits takes no inset and draws no fade or caret.
- A caller that sizes whole tabs fills `TranscriberTabStripLogic.restingPlace` and passes `tabsFillRestingPlace`.

### In a page bar

- Inside a Page bar pass `barHeight` in unzoomed points. Labels sit on the middle line and the bar draws the rule.

### With actions

- `TranscriberUnderlineTabsBlock` draws one line, then one without key caps, then actions under the tabs.
- The rule lies at the foot of the tab line with the open tab's underline. In the last form the actions take the line below.

## Keyboard and VoiceOver

### Keyboard

- Tab semantics with the button trait. Return or Space activates the tab.
- Left and Right move between tabs and wrap at the ends. Home and End jump to the first and last.
- The screen maps number shortcuts.
- It takes the keyboard only from a person, by Tab or by pressing a tab. A window that opens or a view that leaves never gives it the keyboard.

### VoiceOver

- VoiceOver reads the tab name and shortcut. The tooltip names the shortcut in words.
- With `badge`, VoiceOver reads the title and badge together, such as `Sources, 3`.
- `accessibilityTitle` replaces that spoken name when it differs, such as whether a terminal tab's shell is running.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `options` | `[Option]` | - | The options to choose between. |
| `selection` | `Binding<Option>` | - | The chosen value, held by the caller. |
| `accessibilityLabel` | `String` | - | The spoken name for the part. |
| `title` | `(Option) -> String` | - | The title for a tab, by option. |
| `badge` | `(Option) -> String?` | `{ _ in nil }` | A small plate after the title, such as the count of the Sources tab. Nil draws none. |
| `badgeStyle` | `TranscriberUnderlineTabBadgeStyle` | `.plate` | The plain style counts a chooser's things without a plate competing with the row titles. |
| `accessibilityTitle` | `((Option) -> String)?` | `nil` | What VoiceOver reads for a tab when it differs from the drawn title, such as whether a terminal tab's shell is running. Nil reads the title. |
| `shortcut` | `(Option) -> TranscriberShortcut?` | `{ _ in nil }` | The keyboard shortcut for the part. |
| `showsKeyCaps` | `Bool` | `true` | A narrow row leaves the key caps out. The tooltip still names each key. |
| `scrolls` | `Bool` | `false` | Lets a row that is wider than its place scroll and keep the open tab in sight. Off where the caller asks the row for its own width. |
| `drawsRule` | `Bool` | `true` | Off where a block around the tabs draws the rule itself, across its whole width. |
| `barHeight` | `CGFloat?` | `nil` | The height in unzoomed points of a bar the tabs stand in. The labels then sit on its middle line, the underline lies at its foot and the bar draws the rule. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 30 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberUnderlineTabMetrics.sidePadding` | `TranscriberStep.space10` | The room beside a word inside its tab. Two neighbours make the gap between their words. |
| `TranscriberUnderlineTabMetrics.height` | `36` | The height of an underline tab row. |
| `TranscriberUnderlineTabMetrics.gapSides` | - | - |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `TranscriberUnderlineTabMetrics.underline` | `2` | The thickness of the underline tab indicator. |
| `TranscriberUnderlineTabMetrics.labelSize` | `TranscriberStep.text13` | The font size of an underline tab label. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `spacing5` | `5 px` | A gap or inset of 5 points on the shared spacing scale. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `cornerBadge` | `6 px` | The corner of a badge and the count in a tab. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `cornerTab` | `6 px` | The corner of the fill and focus ring of a tab. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `TranscriberUnderlineTabMetrics.fillHeight` | `TranscriberControlSize.regular.height` | - |
| `TranscriberUnderlineTabMetrics.gapPadding` | `TranscriberStep.space2` | The part of that room outside the fill, so two fills never touch. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Chat screen: `chat-page-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Person card screen: `person-card-view.swift`
- Terminal screen: `terminal-page-view.swift`

### Parts

- [Page bar](../page-bar/README.md)

### Other files

- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
<!-- component-pages:where-used:end -->
