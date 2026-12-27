# Pop-up button

The closed value control that opens the Menu panel's List variant with the chosen row highlighted.

![Pop-up button gallery](pop-up-button.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberPopUpButton` |
| Code | [`menu-panel.swift`](../../../../native/sources/native-app/design-system/organisms/menu-panel.swift) |
| Follows | Untitled UI Select, React Aria Select and Base UI Select |

## When to use it

### Use it for

- Every value picker in Settings and forms, including the floating host when near a window edge.
- A long language list with the `.language` contract, so Settings and Models share one focus rule, whole rows and scroll indicator.
- It replaces every native pop-up button and menu-style picker.

### Use something else

- A command menu: [Pull-down button](../pull-down-button/README.md).
- A custom label: [Menu trigger](../menu-trigger/README.md).
- Never use a native `Picker` pop-up or `NSPopUpButton`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | The current choice in `callout` (13 points regular) `textPrimary` | No |
| Indicator | `caretUpDown` at 12 points in `textSecondary`, or `textTertiary` while disabled | No |
| Mark column | A check mark on the current row in the open panel | No |
| Row | A choice in the open list | No |
| Scroll indicator | A line under a long language list that names the rows on show | Yes |

- The label has 10 points of leading padding and 8 points of trailing padding. It cuts at the tail, or in the middle at a fixed card width.
- A closed face may stand in place of the label and indicator, such as a shortcut's key caps and caret. The open list, the chosen title and VoiceOver keep the chosen choice.
- The closed control is 28 points high at `cornerMedium` on `surfacePrimary`, with a 1 point edge.
- The edge is `surfaceBorder` at rest, `borderStrong` as a form field and `listBorder` while disabled.
- The opened standard list fits between 220 and 330 points wide and is never narrower than the trigger as drawn.

## States

| State | What changes |
|---|---|
| Rest | `surfacePrimary` fill and `surfaceBorder` hairline edge |
| Hover | `backgroundHover` fills the trigger |
| Pressed | `surfaceSelected` fills the trigger |
| Open | `surfaceSelected` fills the trigger and a `borderStrong` hairline edge marks it apart from pressed |
| Focused | The shared `transcriberFocusRing` shows. A mouse click leaves none |
| Disabled | The edge is `listBorder` and the title and indicator dim to `textTertiary`, with no hover |

- An ancestor disabling the row dims the title and indicator to `textTertiary` the same way, with no hover.
- The open panel shares every Menu panel state.
- An unavailable choice keeps its row disabled. A chosen value that cannot be picked again keeps its tertiary title.

## Behaviour

### Width and label

- `width` sets a fixed unzoomed width. Nil fills the width the row offers.
- `closedTitle` changes what the closed control reads. The menu rows and VoiceOver keep the chosen row's title.
- `isFormField` gives the control the stronger edge of a field, for a form in one column with fields.
- At a fixed card width a long name cuts in the middle and stands whole on hover. Other menus cut at the tail.

### Standard contract

- The list opens on the chosen row over the trigger and keeps its title and mark column aligned.
- A long list also adjusts for the `shownRowOffset` offset.
- `dividerBeforeIndex` starts a second radio section before that row when `0 < index < choices.count`.
- `opensBelow: true` anchors the list below the trigger instead.
- `dividerBeforeIndex` and `opensBelow` have no effect on the language contract.

### Language contract

- The language contract opens focused on the checked value and shows eight whole rows.
- It reports when more rows scroll and keeps focus inside until a choice or Escape.
- A long language list draws its scroll indicator line under the rows when it shows fewer than all choices.

### Selection

- The chosen row takes the on mark. Selection reports the row index, never the title.

## Keyboard and VoiceOver

### Keyboard

- Space, Return, Up or Down opens the panel. The arrows move, Return chooses and Escape closes.
- Up and Down open the closed control without changing its value.
- A language menu also traps Tab inside its open panel and returns focus to the trigger on Escape.

### VoiceOver

- The trigger reads its label and current value, with the hint that it opens choices.
- VoiceOver reads the open list as a menu role tree.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 13 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `itemID` | `String` | - | The id of the item the part stands for. |
| `label` | `String?` | `nil` | The VoiceOver name of the control, such as the setting row's label. |
| `choices` | `[TranscriberAction]` | - | Every row the list shows, including a disabled first row for a custom current value. |
| `selectedIndex` | `Int?` | - | The index of the chosen row in `choices`, which the closed control shows. |
| `closedTitle` | `String?` | `nil` | What the closed control reads instead of the chosen row's title. Menu rows and VoiceOver keep the title. |
| `closedFace` | `AnyView?` | `nil` | A custom face for the closed control in place of the title text and its up-down indicator, such as the key caps of a shortcut. Menu rows and VoiceOver keep the chosen choice, and the face fills the control's row. |
| `width` | `CGFloat?` | `nil` | A fixed width in unzoomed points. Nil fits the widest choice. |
| `isEnabled` | `Bool` | `true` | Whether the part can be used. |
| `dividerBeforeIndex` | `Int?` | `nil` | The index of the first row of a second section, so a separator sits after the neutral row. |
| `menuContract` | `TranscriberPopUpButton.MenuContract` | `.standard` | Whether the rows open in the floating Menu panel or in the shared language contract. |
| `opensBelow` | `Bool` | `false` | Opens the list under the control instead of over it, for one in a page header where the rows above the chosen one would cover the title and path. |
| `isFormField` | `Bool` | `false` | Wears the edge of a form field, for a pop-up in one column with fields. |
| `onSelect` | `(Int) -> Void` | - | Called when the reader chooses. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 23 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `TranscriberListMetrics.actionPanelWidth` | `330` | The action panel's own numbers, shared by the panel and the anchored menu placement so the measured panel and its placement cannot drift apart. |
| `TranscriberListMetrics.menuListMaxWidth` | `TranscriberMenuPanelLayout.listMaxWidth` | The widest width of a menu panel list. |
| `TranscriberListMetrics.menuListWithFieldWidth` | `TranscriberMenuPanelLayout.listWithFieldWidth` | The width of a menu panel list with a filter field. |
| `TranscriberListMetrics.describedPanelWidth` | `440` | The panel of a list whose rows carry a description line, such as Chat's skills menu. |
| `TranscriberListMetrics.actionPanelNoticeHeight` | `76` | The notice part above the list before it is measured: a two-line callout and its margins. |
| `TranscriberListMetrics.actionPanelSearchHeight` | `34` | The height of the action panel search field. |
| `TranscriberListMetrics.actionPanelHairline` | `1` | The hairline width in an action panel. |
| `TranscriberListMetrics.menuBackRowHeight` | `28` | The height of the menu panel back row. |
| `TranscriberListMetrics.actionPanelPreviewHeight` | `58` | The preview part under the list before it is measured: two lines of text and padding. |
| `TranscriberListMetrics.actionPanelBackRowHeight` | `28` | The back row of a panel child page, matching its 28 point minimum height. |
| `TranscriberListMetrics.actionPanelScrollCap` | `340` | The scroll list cap of an action panel before it grows into available room. |
| `TranscriberListMetrics.actionPanelPadding` | `TranscriberStep.space6` | The padding inside an action panel. |
| `TranscriberListMetrics.actionPanelRowHeight` | `TranscriberRowHeight.menu.height` | The height of an action panel row. |
| `TranscriberListMetrics.actionPanelTwoLineRowHeight` | `46` | A row with a description line under its title, as a skill or a template lists. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Meeting detail screen: `meeting-detail-view.swift`
- Meeting media screen: `meeting-media-view.swift`
- Models screen: `models-view.swift`
- Settings screen: `settings-page.swift`
- Settings screen: `settings-view.swift`

### Parts

- [Setting control](../setting-control/README.md)

### Other files

- Calendar event editing file: `calendar-event-editing.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
- Paste shortcut control file: `paste-shortcut-control.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberMenuTriggerLayout` and `TranscriberMenuTriggerLogic` hold the trigger and section rules.
- `TranscriberLanguageMenuLogic` holds the language viewport and focus rules.
- `TranscriberTriggerButtonStyle` draws the state fills and edges, so a picture built from the style shows the real face.
