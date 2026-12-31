# Menu trigger

The anchored Menu panel trigger around any custom label, such as a scope chip or an icon.

![Menu trigger gallery](menu-trigger.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberMenuTrigger` |
| Code | [`item-context-menu.swift`](../../../../native/sources/native-app/design-system/organisms/item-context-menu.swift) |
| Based on | [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with React Aria MenuTrigger |
| Made for this app | One trigger with three faces for form, filter and table row. |

## When to use it

### Use it for

- A scope chip, a toolbar icon menu, a settings value trigger or the chat skills popover trigger.
- The Insights Cards button in the Overview row.
- Its checkbox section, which marks every shown and hidden card and stays open for several changes.
- History with Undo and Redo. Reset layout stands last.

### Use something else

- A fixed button label: `TranscriberMenuButton`.
- A closed control that must show a current choice and open its list over the trigger: [Pop-up button](../pop-up-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| `label` | Any view the caller supplies: a value chip, an icon button, a field label or a scope chip | No |
| `header` | A part above the panel list, such as the model picker's pinned current model | Yes |
| `selected row` | The row highlighted when the panel opens | Yes |
| `footer actions` | Clickable buttons fixed in the panel footer | Yes |

- The trigger registers a unique item id.
- It opens the panel through `TranscriberMenuPanelHost` in its resolved variant.
- The panel sits below the trigger with its left edge aligned, a 4 point gap and the trigger width as the floor.
- It flips above when there is no room.

## States

- Rest, hover, pressed, focused, open and disabled come through the label chrome and the panel.
- While the panel is open, the trigger tells its label. An open trigger reads as pressed.
- Trigger chrome keeps the `borderStrong` edge while open.
- A button-kind trigger draws that edge only when it is not keyboard-focused, because the focus ring replaces it.
- A pressed bare face keeps the edge that hover shows.
- The trigger adds no dimming of its own. A label that is off draws its inks in `textTertiary` once, so a page behind a panel keeps its look.

## Keyboard and VoiceOver

### Keyboard

- The trigger maps to the WAI-ARIA menu button.
- Click, Return or Space opens the panel. Down opens a pull-down.
- The panel exposes the full menu keyboard through `TranscriberMenuPanelAccessibilityView`.

### VoiceOver

- The trigger carries the title, the button role and the hint that it opens choices.
- The panel exposes its full VoiceOver tree as a real accessibility menu through `TranscriberMenuPanelAccessibilityView`.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 25 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `itemID` | `String` | - | The id of the item the part stands for. |
| `title` | `String` | - | What VoiceOver names the trigger. |
| `sections` | `[TranscriberActionSection]` | - | The panel sections the menu shows. |
| `sectionsProvider` | `(() -> [TranscriberActionSection])?` | `nil` | Builds the menu when it opens, instead of the caller building it on every redraw. A trigger a fitting row measures redraws on every width step, and a menu nobody opened would cost the same instructions as one that opened. |
| `keepsSectionTitles` | `Bool` | `false` | Whether section titles stay visible in the menu. |
| `placeholder` | `String` | `"Search actions…"` | The placeholder words shown in the empty field. |
| `footer` | `String?` | `nil` | The footer the caller supplies, when one stands. |
| `footerActions` | `AnyView?` | `nil` | A fixed footer of clickable actions. |
| `width` | `CGFloat?` | `nil` | A wider panel in unzoomed points. |
| `maxWidth` | `CGFloat?` | `nil` | The most a list that fits its content may take, in unzoomed points. |
| `notice` | `TranscriberActionPanelNotice?` | `nil` | A first-run tip above the list. |
| `selectedID` | `String?` | `nil` | The row highlighted when the panel opens, such as the chat's current model. |
| `header` | `AnyView?` | `nil` | A header part above the list, such as the chat model picker's pinned current model. |
| `queryLabel` | `String` | `"Search for actions"` | The spoken name of the filter field. |
| `emptyMessage` | `-` | `TranscriberActionPanelEmpty.defaultMessage` | The words shown when there is nothing to show. |
| `help` | `String?` | `nil` | The help words the part carries, when it stands. |
| `variant` | `TranscriberMenuPanelVariant?` | `nil` | The panel variant. Nil picks the List variant when the trigger has no field, and the List with field variant when it carries a placeholder, footer or tip. |
| `onOpen` | `(() -> Void)?` | `nil` | Called when the reader opens the part. |
| `onClose` | `(() -> Void)?` | `nil` | Called when the reader closes the part. |
| `onPresent` | `((UUID) -> Void)?` | `nil` | Runs with the presented request's id once the panel is up, so a surface can tell the menu it opened itself from any other menu the app shows. |
| `kind` | `TranscriberButtonStyle.Kind?` | `nil` | A Transcriber button style around the trigger when the label draws no chrome of its own. |
| `face` | `TranscriberTriggerFace?` | `nil` | The face drawn behind a label that has none. It wins over `kind`. |
| `alignsTrailing` | `Bool` | `false` | True lines the panel up with the trigger's right edge, for a trigger at the end of its row. |
| `centersPanel` | `Bool` | `false` | True centres the panel on the trigger, for a trigger in the middle of its row. |
| `label` | `() -> Label` | - | The label the caller supplies. |

</details>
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
### Screens

- Dictations screen: `dictations-view.swift`
- Dictionary word detail screen: `dictionary-word-detail-view.swift`
- Folders screen: `folders-page.swift`
- Insights screen: `insights-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting dropped speaker names screen: `meeting-dropped-speaker-names-view.swift`
- Meeting list item screen: `meeting-list-item-view.swift`
- Meeting participants screen: `meeting-participants-view.swift`
- Meeting recording player screen: `meeting-recording-player-view.swift`
- Meeting templates blocks screen: `meeting-templates-blocks-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Meeting transcript player screen: `meeting-transcript-player-view.swift`
- Meeting transcript screen: `meeting-transcript-view.swift`
- Meetings screen: `meetings-view.swift`
- Models compare screen: `models-compare-view.swift`
- Models screen: `models-view.swift`
- People screen: `people-view.swift`
- Person details screen: `person-details-view.swift`
- Target application icon screen: `target-application-icon-view.swift`

### Parts

- [Action bar](../action-bar/README.md)
- [Context rail](../context-rail/README.md)
- [Meeting model control](../meeting-model-control/README.md)
- [Meeting now overlay](../meeting-now-overlay/README.md)
- [Path bar](../path-bar/README.md)
- [Recording bar](../recording-bar/README.md)
- [Sort chip](../sort-chip/README.md)

### Other files

- Activity list components file: `activity-list-components.swift`
- Calendar screen event form file: `calendar-screen-event-form.swift`
- Chat note suggestion file: `chat-note-suggestion.swift`
- Chat settings inspector file: `chat-settings-inspector.swift`
- Compositions file: `overlay-artwork/compositions.swift`
- Global search panel file: `global-search-panel.swift`
- Meeting links line file: `meeting-links-line.swift`
- Meeting model surfaces file: `meeting-model-surfaces.swift`
- Meetings today line file: `meetings-today-line.swift`
- Mistral connection settings file: `mistral-connection-settings.swift`
- Models list layout file: `models-list-layout.swift`
- Notch instruction preview file: `notch-instruction-preview.swift`
- Transcript speaker picker file: `transcript-speaker-picker.swift`
- Voice test card file: `voice-test-card.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Apply `.transcriberMenuLabel` to its label where the shared label treatment fits.
- Never use a native SwiftUI `Menu`, `Picker`, `NSPopUpButton` or `.popover` for a choice list.
- `onOpen` runs before the panel opens and `onClose` when it closes. A host can keep its surface drawn while the panel is open.
- On the Insights Cards button, `onOpen` and `onClose` let the page leave Command Z to the open panel.
