# Empty state

The one empty state of the main window: an optional glyph, a title, a secondary line and an optional action. Tier 1, a single component. Follows Untitled UI's empty state slots and Raycast's list empty view.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `symbol` | `String` | - | The glyph the part draws. | init |
| `title` | `String` | - | The title shown. | init |
| `detail` | `String?` | `nil` | The detail words under the main words. | init |
| `showsGlyph` | `Bool` | `true` | Whether the glyph stands drawn. | init |
| `layout` | `TranscriberEmptyState.Layout` | `.stacked` | The layout form the part takes. | init |
| `action` | `() -> Action` | - | The action its button runs. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: an optional display Phosphor glyph at `glyphDisplay` in the display weight and `textTertiary`, a `title3` primary title, an optional `callout` secondary detail capped at 340 points, and the action view below. Content is centred and fills the width.

**Variants and sizes.** Two axes. `layout` is `stacked` (the default, centred and filling an empty screen) or `inline`, one quiet `callout` row in `textSecondary` with the action beside it, for an empty part of a page that keeps content around it, such as a meeting with no notes. `showsGlyph` is with `true` (the default, showing the glyph) and `false` (dropping it, as the chat window does at short heights before shrinking the composer). The generic `action` slot draws any button or stays empty through the `EmptyView` initializer. One size from the type ramp.

Two actions stand side by side when they fit, else one over the other. `transcriberEmptyPlacement()` stands the block with its middle at 45 percent of the free height, at least 48 points from the top. In a pane too low for that, such as under a banner at a large zoom, the room above gives way so the whole block with its button stays in view, and a pane lower than the block scrolls. A page whose board draws another place passes it as `centre`.

**States.** Rest only. An action inside draws its own state. The empty state is not interactive itself.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `glyphDisplay` | `32 px` | A glyph in an empty state. |
| `title3` | `fontSize 18 px, fontWeight 500` | The title3 type role at 18 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern. It contains its children so VoiceOver reads the title, detail and action in order. The glyph is decorative and hidden. The title states what is empty and the detail names the way forward.

**Usage.**

- Use it for an empty list, an empty search result, a dictionary with no words and a failed model load.
- Use the inline layout for empty meeting notes: "No notes for this meeting" with an Add notes button, and no editor frame or toolbar until the person asks to write.
- Pair its action slot with `TranscriberCreationActions` when the empty Meetings library offers Start meeting with Command-N and Import audio.
- Put an inline gesture row, such as a prompt key cap between Hold and speak, in the action slot when the empty state teaches a shortcut.
- Use `TranscriberNotice` for a failure notice above content that still exists.
- Never draw a one-off empty view or `ContentUnavailableView`.
- Use `TranscriberActionPanelEmpty` inside a menu panel when a filter matches nothing.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-feed-view.swift`: Activity feed screen, 2 mentions.
- `app/native/sources/native-app/agent-terminal-screen.swift`: Agent terminal screen, 1 mention.
- `app/native/sources/native-app/chat-popover-chrome.swift`: Chat popover chrome file, 1 mention.
- `app/native/sources/native-app/dictations-view.swift`: Dictations screen, 1 mention.
- `app/native/sources/native-app/dictionary-review-view.swift`: Dictionary review screen, 1 mention.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 2 mentions.
- `app/native/sources/native-app/folders-page.swift`: Folders screen, 1 mention.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 1 mention.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 1 mention.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 2 mentions.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 2 mentions.
- `app/native/sources/native-app/meeting-screen-source-picker.swift`: Meeting screen source picker file, 1 mention.
- `app/native/sources/native-app/meeting-templates-manager-view.swift`: Meeting templates manager screen, 1 mention.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 2 mentions.
- `app/native/sources/native-app/meetings-list-layout.swift`: Meetings list layout file, 1 mention.
- `app/native/sources/native-app/meetings-timeline-view.swift`: Meetings timeline screen, 1 mention.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 1 mention.
- `app/native/sources/native-app/models-view.swift`: Models screen, 1 mention.
- `app/native/sources/native-app/people-view.swift`: People screen, 3 mentions.
- `app/native/sources/native-app/search-results-view.swift`: Search results screen, 1 mention.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/settings-section-list.swift`: Settings section list file, 1 mention.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, 2 mentions.
- `app/native/sources/native-app/terminal-meeting-list.swift`: Terminal meeting list file, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Empty state gallery](../../../../../assets/screenshots/components/dark/empty-state.png)

Swift: `TranscriberEmptyState(symbol:title:detail:showsGlyph:layout:action:)` and `TranscriberEmptyState(symbol:title:detail:showsGlyph:layout:)` in `design-system/molecules/empty-state.swift`.

## Source

- [`empty-state.swift`](empty-state.swift)
