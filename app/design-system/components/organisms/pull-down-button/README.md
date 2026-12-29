# Pull-down button

A button with a trailing chevron that opens the Menu panel's List variant below itself.

![Pull-down button gallery](pull-down-button.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberMenuButton` |
| Code | [`item-context-menu.swift`](../../../../native/sources/native-app/design-system/organisms/item-context-menu.swift) |
| Based on | [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with React Aria MenuTrigger |
| Made for this app | A button that opens the app's own menu panel. |

## When to use it

### Use it for

- A pull-down with a fixed title such as Start from a starter.

### Use something else

- A label with a current value: [Menu trigger](../menu-trigger/README.md). Use `variant: .listWithField` there for a long list with a filter field.
- A settings value picker: [Pop-up button](../pop-up-button/README.md).
- Never use a native SwiftUI `Menu`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | The fixed title in the shared chip menu label, 12 point medium | No |
| Indicator | `caretDown` at 12 points in `textRow`, or `textTertiary` while disabled | No |

- The chip has 10 points of side padding and `spacing6` (6 points) between title and caret.
- The button opens the anchored Menu panel below its frame, left aligned, with the trigger width as the floor.
- The gap is `spacing4` (4 points). It flips above when there is no room below.

## Variants

### Kind

| Value | Looks like | Use it for |
|---|---|---|
| `quiet` (default) | The chip face alone, filled while the panel is open | Any pull-down |
| The other seven kinds | The matching [Button](../../atoms/button/README.md) face | A pull-down that needs that button weight |

## States

| State | What changes |
|---|---|
| Rest | The quiet kind shows its chip face. The other kinds show their button style |
| Hover | The chip face or button style answers the pointer |
| Pressed | The chip face or button style presses |
| Focused | The shared focus ring shows |
| Open | The quiet chip face stays filled while the panel is open |
| Disabled | The label and caret dim to `textTertiary` |

## Keyboard and VoiceOver

### Keyboard

- Space, Return or Down opens the panel, also while focused. Escape closes it.
- It maps to the WAI-ARIA menu button.

### VoiceOver

- VoiceOver reads the title and the hint that it opens a menu.
- The menu panel exposes the menu role tree through `TranscriberMenuPanelAccessibilityView`.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `itemID` | `String` | - | The registry id the panel opens by. Unique in the window. |
| `title` | `String` | - | The title shown. |
| `sections` | `[TranscriberActionSection]` | - | The panel sections the menu shows. |
| `kind` | `TranscriberButtonStyle.Kind` | `.quiet` | The button kind the part takes. |
| `keepsSectionTitles` | `Bool` | `true` | Whether section titles stay visible in the menu. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 24 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `TranscriberListMetrics.actionPanelWidth` | `330` | The action panel's own numbers, shared by the panel and the anchored menu placement so the measured panel and its placement cannot drift apart. |
| `TranscriberListMetrics.actionPanelMaxHeight` | `actionPanelSearchHeight + actionPanelHairline + actionPanelScrollCap` | The most height of an action panel. |
| `TranscriberListMetrics.minimumActionPanelListHeight` | `96` | The shortest a bounded command list may become while its filter and footer stay visible. |
| `TranscriberListMetrics.actionPanelSearchHeight` | `34` | The height of the action panel search field. |
| `TranscriberListMetrics.actionPanelHairline` | `1` | The hairline width in an action panel. |
| `TranscriberListMetrics.actionPanelNoticeHeight` | `76` | The notice part above the list before it is measured: a two-line callout and its margins. |
| `TranscriberListMetrics.actionPanelPreviewHeight` | `58` | The preview part under the list before it is measured: two lines of text and padding. |
| `TranscriberListMetrics.actionPanelPadding` | `TranscriberStep.space6` | The padding inside an action panel. |
| `cornerMenuRow` | `6 px` | The corner of a row of a menu. |
| `defaultAccent` | `#E6E6E6` | The neutral Mist step. Selection marks, tints, links and search marks derive from it. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberMenuChipMetrics.contentSpacing` | `TranscriberTheme.spacing3` | The spacing between menu chip content parts. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberMenuChipMetrics.height` | `rem(16)` | The height of a menu chip label. |
| `cornerMenu` | `8 px` | The corner of a menu and the command panel. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Notes for engineers

- `.transcriberMenuButton` wraps any custom label. `TranscriberMenuTrigger` is the generic form.
- It is the plain text label in a button kind.
