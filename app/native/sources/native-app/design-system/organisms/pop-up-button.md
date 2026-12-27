# Pop-up button

The closed value control that opens the Menu panel List variant with the chosen row highlighted. Tier 1, a single component. Follows Untitled UI's Select and replaces every native pop-up button and menu-style picker, with React Aria's Select for the button trigger contract and Base UI's Select for placing the chosen row over the trigger.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `itemID` | `String` | - | The id of the item the part stands for. | stored property |
| `label` | `String?` | `nil` | The VoiceOver name of the control, such as the setting row's label. | stored property |
| `choices` | `[TranscriberAction]` | - | Every row the list shows, including a disabled first row for a custom current value. | stored property |
| `selectedIndex` | `Int?` | - | The index of the chosen row in `choices`, which the closed control shows. | stored property |
| `closedTitle` | `String?` | `nil` | What the closed control reads instead of the chosen row's title. Menu rows and VoiceOver keep the title. | stored property |
| `width` | `CGFloat?` | `nil` | A fixed width in unzoomed points. Nil fits the widest choice. | stored property |
| `isEnabled` | `Bool` | `true` | Whether the part can be used. | stored property |
| `dividerBeforeIndex` | `Int?` | `nil` | The index of the first row of a second section, so a separator sits after the neutral row. | stored property |
| `menuContract` | `TranscriberPopUpButton.MenuContract` | `.standard` | Whether the rows open in the floating Menu panel or in the shared language contract. | stored property |
| `opensBelow` | `Bool` | `false` | Opens the list under the control instead of over it, for one in a page header where the rows above the chosen one would cover the title and path. | stored property |
| `isFormField` | `Bool` | `false` | Wears the edge of a form field, for a pop-up in one column with fields. | stored property |
| `onSelect` | `(Int) -> Void` | - | Called when the reader chooses. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: label, up-down indicator, mark column, row and scroll indicator. The label is the current choice in 13 point regular `textPrimary` with 10 points of leading padding, cut at the tail, or in the middle at a fixed card width. The indicator is `caretUpDown` at 12 points in `textSecondary` while enabled, with 8 points of trailing padding. The closed control stands 28 points high at `cornerMedium` on `surfacePrimary`, with a 1 point `surfaceBorder` edge, `borderStrong` as a form field and `listBorder` while disabled. The open panel lists choices with a check mark on the current row. A long language list draws its scroll indicator line under the rows when it shows fewer than all choices.

**Variants and sizes.** No variant axis. `choices` supplies the rows, `selectedIndex` picks the current one, `label` names the control, `width` sets a fixed unzoomed width and `isEnabled` disables it. A nil `width` fills the width offered by the row. `closedTitle` sets what the closed control reads instead of the chosen row's title, while the menu rows and VoiceOver keep the title. `isFormField` gives it the stronger edge of a field, for a form where it stands in one column with fields. `menuContract` chooses `.standard` for the floating Menu panel or `.language` for the shared language menu contract. In the standard contract, `dividerBeforeIndex` starts a second radio section before that row when `0 < index < choices.count`. Standard presentation opens on the chosen row over the trigger and keeps its title and mark column aligned, including the long-list `shownRowOffset` adjustment. The opened standard list fits between 220 and 330 points wide and is never narrower than the trigger as drawn. `opensBelow: true` uses the list anchor below the trigger instead. `dividerBeforeIndex` and `opensBelow` have no effect on the language contract. The language contract opens focused on the checked value, shows eight whole rows, reports when more rows scroll and keeps focus inside until a choice or Escape. `TranscriberMenuTriggerLayout` and `TranscriberMenuTriggerLogic` hold the trigger and section rules, and `TranscriberLanguageMenuLogic` holds the language viewport and focus rules.

**States.** Rest, hover, pressed, focused, open and disabled, at the shared control height and radius. Hover and open take the raised fill, pressed takes the `surfaceSelected` plate, and open also draws a hairline edge in `borderStrong` so it reads apart from pressed. A closed pop-up wears a hairline edge in `surfaceBorder`, `borderStrong` as a form field and the faint `listBorder` of every disabled control while disabled. An ancestor disabling the row dims the title and indicator to `textTertiary` the same way, with no hover. `TranscriberTriggerButtonStyle` draws these edges, so a picture built from the style shows the real face. Keyboard focus draws the shared `transcriberFocusRing` and a mouse click leaves none, and the panel shares every Menu panel state. An unavailable choice keeps its row disabled and a chosen value that cannot be picked again keeps its tertiary title.

## Tokens

<!-- component-pages:tokens:start -->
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
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The trigger carries the label and the button role with the hint that it opens choices. Space, Return, Up or Down opens the panel, arrows move, Return chooses, Escape closes. Up and Down open the closed control without changing its value. A language menu also traps Tab inside its open panel and returns focus to the trigger on Escape. VoiceOver reads the current value and the menu role tree.

**Usage.**

- Use it for every value picker in Settings and forms, including the floating host when near a window edge.
- Use the `.language` contract for a long language list so Settings and Models share the same focus, whole-row and scroll indicator behaviour.
- Use `TranscriberMenuButton` for a command menu and `TranscriberMenuTrigger` for a custom label.
- Never use a native `Picker` pop-up or `NSPopUpButton`.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/calendar-event-editing.swift`: Calendar event editing file, 1 mention.
- `app/native/sources/native-app/design-system/organisms/setting-control.swift`: Setting control (design-system/organisms/setting-control.md), 1 mention.
- `app/native/sources/native-app/meeting-chat-scope-picker.swift`: Meeting chat scope picker file, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
- `app/native/sources/native-app/meeting-media-view.swift`: Meeting media screen, 1 mention.
- `app/native/sources/native-app/models-view.swift`: Models screen, 2 mentions.
- `app/native/sources/native-app/paste-shortcut-control.swift`: Paste shortcut control file, 1 mention.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Pop-up button gallery](../../../../../assets/screenshots/components/dark/pop-up-button.png)

Swift: `TranscriberPopUpButton(itemID:label:choices:selectedIndex:closedTitle:width:isEnabled:dividerBeforeIndex:menuContract:opensBelow:isFormField:onSelect:)` in `menu-panel.swift`.

## Source

- [`menu-panel.swift`](menu-panel.swift)
