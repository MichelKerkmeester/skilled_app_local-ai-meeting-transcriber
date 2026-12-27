# Menu trigger

The anchored Menu panel trigger around any custom label, such as a scope chip, an icon or a settings row. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI's Dropdown trigger and React Aria's MenuTrigger.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `itemID` | `String` | - | The id of the item the part stands for. | stored property |
| `title` | `String` | - | What VoiceOver names the trigger. | stored property |
| `sections` | `[TranscriberActionSection]` | - | The panel sections the menu shows. | stored property |
| `keepsSectionTitles` | `Bool` | `false` | Whether section titles stay visible in the menu. | stored property |
| `placeholder` | `String` | `"Search actions…"` | The placeholder words shown in the empty field. | stored property |
| `footer` | `String?` | `nil` | The footer the caller supplies, when one stands. | stored property |
| `footerActions` | `AnyView?` | `nil` | A fixed footer of clickable actions. | stored property |
| `width` | `CGFloat?` | `nil` | A wider panel in unzoomed points. | stored property |
| `notice` | `TranscriberActionPanelNotice?` | `nil` | A first-run tip above the list. | stored property |
| `selectedID` | `String?` | `nil` | The row highlighted when the panel opens, such as the chat's current model. | stored property |
| `header` | `AnyView?` | `nil` | A header part above the list, such as the chat model picker's pinned current model. | stored property |
| `queryLabel` | `String` | `"Search for actions"` | The spoken name of the filter field. | stored property |
| `emptyMessage` | `-` | `TranscriberActionPanelEmpty.defaultMessage` | The words shown when there is nothing to show. | stored property |
| `help` | `String?` | `nil` | The help words the part carries, when it stands. | stored property |
| `variant` | `TranscriberMenuPanelVariant?` | `nil` | The panel variant. Nil picks the List variant when the trigger has no field, and the List with field variant when it carries a placeholder, footer or tip. | stored property |
| `onOpen` | `(() -> Void)?` | `nil` | Called when the reader opens the part. | stored property |
| `onClose` | `(() -> Void)?` | `nil` | Called when the reader closes the part. | stored property |
| `onPresent` | `((UUID) -> Void)?` | `nil` | Runs with the presented request's id once the panel is up, so a surface can tell the menu it opened itself from any other menu the app shows. | stored property |
| `kind` | `TranscriberButtonStyle.Kind?` | `nil` | A Transcriber button style around the trigger when the label draws no chrome of its own. | stored property |
| `face` | `TranscriberTriggerFace?` | `nil` | The face drawn behind a label that has none. It wins over `kind`. | stored property |
| `alignsTrailing` | `Bool` | `false` | True lines the panel up with the trigger's right edge, for a trigger at the end of its row. | stored property |
| `label` | `() -> Label` | - | The label the caller supplies. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots: the `label`, any view the caller supplies such as a value chip, an icon button, a field label or a scope chip, an optional `header` above the panel list such as the model picker's pinned current model, the optional `selected row` highlighted when the panel opens, and optional `footer actions` of clickable buttons fixed in the panel footer. The trigger registers a unique item id and opens the panel through `TranscriberMenuPanelHost` in its variant below itself, left edges aligned with a 4 point gap and the trigger width as the floor, flipping above when there is no room, or at the pointer.

**Variants and sizes.** No visual axis. `variant` picks the panel variant, `width` widens it, `notice` adds a first-run tip, `footer` adds a key hint, `footerActions` adds the fixed clickable footer, `selectedID` names the row highlighted on open, `header` draws the content above the list and `kind` wraps the label in a button style. `face` draws the shared trigger chrome (`field`, `chip` or `bare`) behind a label that has none, and nil keeps a label's own. `alignsTrailing` ends the panel on the trigger's right edge, for a trigger at the end of its row. `placeholder`, `queryLabel` and `emptyMessage` configure the filter.

**States.** Rest, hover, pressed, focused, open and disabled through the label chrome and the panel. The trigger tells its label while the panel is open. An open trigger reads as pressed. Trigger chrome keeps the `borderStrong` edge, while a button-kind trigger draws that edge only when it is not keyboard-focused, because the focus ring replaces it. A pressed bare face keeps the edge that hover shows. The trigger adds no dimming of its own: a label that is off draws its inks in `textTertiary`, once, so a page behind a panel keeps its look. `onOpen` and `onClose` let the host keep its surface drawn while open.

## Tokens

<!-- component-pages:tokens:start -->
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
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `defaultAccent` | `#E6E6E6` | The neutral Mist fill of primary actions and selection. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `TranscriberMenuChipMetrics.contentSpacing` | `TranscriberTheme.spacing3` | The spacing between menu chip content parts. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `TranscriberMenuChipMetrics.height` | `rem(16)` | The height of a menu chip label. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The trigger carries the title, the button role and the hint that it opens choices, mapping to the WAI-ARIA menu button. Click, Return or Space opens, Down opens a pull-down. The panel exposes the full menu keyboard and VoiceOver tree as a real accessibility menu through `TranscriberMenuPanelAccessibilityView`.

**Usage.**

- Use it for a scope chip, a toolbar icon menu, a settings value trigger or the chat skills popover trigger.
- Use it for the Insights Cards button in the Overview row. A checkbox section marks every shown and hidden card and stays open for several changes, History offers Undo and Redo, and Reset layout stands last. `onOpen` and `onClose` let the page leave Command Z to the open panel.
- Use `TranscriberMenuButton` when the fixed button label is enough.
- Apply `.transcriberMenuLabel` to its label where the shared label treatment fits.
- Use `TranscriberPopUpButton` when the closed control must show a current choice and open its list over the trigger.
- Never use a native SwiftUI `Menu`, `Picker`, `NSPopUpButton` or `.popover` for a choice list.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-list-components.swift`: Activity list components file, 1 mention.
- `app/native/sources/native-app/chat-note-suggestion.swift`: Chat note suggestion file, 1 mention.
- `app/native/sources/native-app/chat-settings-inspector.swift`: Chat settings inspector file, 2 mentions.
- `app/native/sources/native-app/design-system/organisms/action-bar.swift`: Action bar (design-system/organisms/action-bar.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/context-rail.swift`: Context rail (design-system/organisms/context-rail.md), 4 mentions.
- `app/native/sources/native-app/design-system/organisms/meeting-model-control.swift`: Meeting model control (design-system/organisms/meeting-model-control.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/path-bar.swift`: Path bar (design-system/organisms/path-bar.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/recording-bar.swift`: Recording bar (design-system/organisms/recording-bar.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/sort-chip.swift`: Sort chip (design-system/organisms/sort-chip.md), 1 mention.
- `app/native/sources/native-app/dictations-view.swift`: Dictations screen, 1 mention.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 1 mention.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 2 mentions.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 6 mentions.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 4 mentions.
- `app/native/sources/native-app/meeting-dropped-speaker-names-view.swift`: Meeting dropped speaker names screen, 1 mention.
- `app/native/sources/native-app/meeting-links-line.swift`: Meeting links line file, 1 mention.
- `app/native/sources/native-app/meeting-list-item-view.swift`: Meeting list item screen, 1 mention.
- `app/native/sources/native-app/meeting-model-surfaces.swift`: Meeting model surfaces file, 1 mention.
- `app/native/sources/native-app/meeting-participants-view.swift`: Meeting participants screen, 2 mentions.
- `app/native/sources/native-app/meeting-recording-player-view.swift`: Meeting recording player screen, 1 mention.
- `app/native/sources/native-app/meeting-templates-blocks-view.swift`: Meeting templates blocks screen, 3 mentions.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 2 mentions.
- `app/native/sources/native-app/meeting-transcript-player-view.swift`: Meeting transcript player screen, 1 mention.
- `app/native/sources/native-app/meeting-transcript-view.swift`: Meeting transcript screen, 1 mention.
- `app/native/sources/native-app/meetings-page-controls.swift`: Meetings page controls file, 1 mention.
- `app/native/sources/native-app/meetings-today-line.swift`: Meetings today line file, 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 3 mentions.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 1 mention.
- `app/native/sources/native-app/mistral-connection-settings.swift`: Mistral connection settings file, 1 mention.
- `app/native/sources/native-app/models-compare-view.swift`: Models compare screen, 2 mentions.
- `app/native/sources/native-app/models-list-layout.swift`: Models list layout file, 1 mention.
- `app/native/sources/native-app/models-view.swift`: Models screen, 2 mentions.
- `app/native/sources/native-app/notch-instruction-preview.swift`: Notch instruction preview file, 1 mention.
- `app/native/sources/native-app/overlay-artwork/compositions.swift`: Compositions file, 1 mention.
- `app/native/sources/native-app/people-view.swift`: People screen, 1 mention.
- `app/native/sources/native-app/person-details-view.swift`: Person details screen, 3 mentions.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/target-application-icon-view.swift`: Target application icon screen, 2 mentions.
- `app/native/sources/native-app/transcript-speaker-picker.swift`: Transcript speaker picker file, 1 mention.
- `app/native/sources/native-app/voice-test-card.swift`: Voice test card file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Menu trigger gallery](../../../../../assets/screenshots/components/dark/menu-trigger.png)

Swift: `TranscriberMenuTrigger(itemID:title:sections:keepsSectionTitles:placeholder:footer:footerActions:width:notice:selectedID:header:queryLabel:emptyMessage:help:variant:onOpen:onClose:onPresent:kind:face:alignsTrailing:label:)` in `item-context-menu.swift`.

## Source

- [`item-context-menu.swift`](item-context-menu.swift)
