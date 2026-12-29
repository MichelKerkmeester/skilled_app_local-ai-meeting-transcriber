# Empty state

The one empty state of the main window, with a glyph, title, detail and optional action.

![Empty state gallery](empty-state.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberEmptyState` |
| Code | [`empty-state.swift`](../../../../native/sources/native-app/design-system/molecules/empty-state.swift) |
| Based on | [Untitled UI empty states](https://www.untitledui.com/react/components/empty-states), with Raycast list empty view |
| Made for this app | Placed at 45 percent of the free height, one part for empty, no results and error. No background pattern. |

## When to use it

### Use it for

- An empty list, search result, dictionary without words or failed model load.
- Empty meeting notes with `No notes for this meeting`, an Add notes button, no editor frame or toolbar until asked.
- The action slot with [Creation actions](../creation-actions/README.md) on the empty Meetings library.
- A shortcut-teaching empty state holds an inline gesture row such as a prompt key cap.

### Use something else

- A failure notice above content that still exists: [Notice](../notice/README.md).

## Anatomy

### Stacked

| Slot | Holds | Optional |
|---|---|---|
| Glyph | A display Phosphor glyph at `glyphDisplay`, 32 points, in `textTertiary` | Yes |
| Title | A primary title at `title3Semibold`, 16 points | No |
| Detail | A secondary line at `callout`, 13 points, capped at 340 points | Yes |
| Action | Any action view below the text | Yes |

### Inline

- The inline title takes one line and ends in an ellipsis.
- The inline glyph sits in a 16 point frame, with `spacing12` between parts.
- The type ramp sets one size.

## Variants

### Layout

| Value | Looks like | Use it for |
|---|---|---|
| `stacked` | Centred content that fills the width, with `spacing12` gaps | An empty screen |
| `note` | One sentence in the row size and its button, at the top and start edge | The search panel with nothing to list |
| `inline` | One quiet `callout` row in `textRow` beside the action | An empty part beside other content, such as meeting notes |

### Glyph

| Value | Looks like | Use it for |
|---|---|---|
| `showsGlyph: true` | The glyph above the title, or at the start of the row | The default empty state |
| `showsGlyph: false` | The title and detail without the glyph | A tight height beside the chat composer |

## States

- Rest only. An action inside draws its own state and the block is not interactive.

## Behaviour

### Actions

- Two actions stand side by side when they fit, else one over the other.

### Placement

- The block's middle sits at 45 percent of the free height, at least 48 points down.
- In a low pane, the room above gives way so the whole block stays in view. This happens under a banner at a large zoom.
- A pane lower than the block scrolls.
- A page with another board place passes `centre`.
- The note form draws its `detail` under the title and wraps it, also where the caller holds the title to one line.

## Keyboard and VoiceOver

### Keyboard

- No widget pattern. Actions inside keep their own keyboard behavior.

### VoiceOver

- VoiceOver reads the title, detail and action in order.
- The title of the stacked and leading layouts is a heading.
- The glyph is decorative and hidden.
- The title states what is empty. The detail names the way forward.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `symbol` | `String` | - | The glyph the part draws. |
| `title` | `String` | - | The title shown. |
| `detail` | `String?` | `nil` | The detail words under the main words. |
| `showsGlyph` | `Bool` | `true` | Whether the glyph stands drawn. |
| `layout` | `TranscriberEmptyState.Layout` | `.stacked` | The layout form the part takes. |
| `action` | `() -> Action` | - | The action its button runs. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `glyphDisplay` | `32 px` | A glyph in an empty state. |
| `title3Semibold` | `fontSize 16 px, fontWeight 600` | The title3Semibold type role at 16 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Activity feed screen: `activity-feed-view.swift`
- Agent terminal screen: `agent-terminal-screen.swift`
- Dictations screen: `dictations-view.swift`
- Dictionary review screen: `dictionary-review-view.swift`
- Dictionary screen: `dictionary-view.swift`
- Folders screen: `folders-page.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Insights screen: `insights-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting templates manager screen: `meeting-templates-manager-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Meetings screen: `meetings-view.swift`
- Models screen: `models-view.swift`
- People screen: `people-view.swift`
- Search results screen: `search-results-view.swift`
- Settings screen: `settings-page.swift`
- Shortcuts screen: `shortcuts-view.swift`
- Terminal screen: `terminal-page-view.swift`

### Other files

- Chat popover chrome file: `chat-popover-chrome.swift`
- Global search panel file: `global-search-panel.swift`
- Insights card editing file: `insights-card-editing.swift`
- Meeting screen source picker file: `meeting-screen-source-picker.swift`
- Meetings list layout file: `meetings-list-layout.swift`
- Settings section list file: `settings-section-list.swift`
- Terminal meeting list file: `terminal-meeting-list.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The action slot uses `EmptyView` when there is no action.
- `TranscriberEmptyPlacementLogic` holds `centre` 0.45, `minimumTop` 48 and `tightMargin` 16.
- Both layouts draw in `empty-state.swift`.
