<!-- Written by component-links.py. Edit the source in its place: ../../../../native/sources/native-app/design-system/atoms/stored-icon.md -->
# Stored icon

A Phosphor glyph for an SF Symbol name that comes from stored data.

![Stored icon gallery](stored-icon.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberStoredIcon` |
| Code | [`icon.swift`](icon.swift) |
| Follows | The same references as [Icon](../icon/README.md) |

## When to use it

### Use it for

- A glyph name stored in a template, config, skill or database row.
- The stored names behind meeting template icons, chat skill icons, the `menu_bar_icon` choice and `TranscriberAction.symbol` values.

### Use something else

- A static glyph named in code: [Icon](../icon/README.md).
- A glyph on an AppKit surface: `TranscriberGlyphImage`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph | A `TranscriberPhosphorIcon` at the given size and the translated weight and badge | No |

- A name with no Phosphor counterpart draws the system symbol at `size / 1.2`. The stored value stays unchanged.
- The translation table holds 255 stored names. Of those 16 weak matches compose a badge.

## Sizes

| Role | Side |
|---|---|
| `glyphMicro` | 10 points |
| `glyphSmall` | 14 points |
| `glyphMedium` | 16 points, the default |
| `glyphLarge` | 20 points |
| `glyphDisplay` | 32 points |

- An optional `weight` override lets an empty state draw its display glyph with the Regular display weight.

## States

- No interaction states. The enclosing control supplies ink and state.
- The translation runs on read every time and is never written back to stored data.

## Keyboard and VoiceOver

### Keyboard

- None. The glyph is decorative content and never focusable.

### VoiceOver

- The glyph is hidden from VoiceOver unless a `label` is passed, in which case it is read once as an image.
- Icon-only controls carry their own accessibility label.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `symbol` | `String` | - | The stored glyph name to draw. |
| `size` | `CGFloat` | `TranscriberTheme.glyphMedium` | The glyph side in points. |
| `weight` | `TranscriberGlyphWeight?` | `nil` | The glyph weight the part draws. |
| `label` | `String?` | `nil` | Set only when the glyph carries meaning on its own; see `TranscriberIcon.label`. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `glyphWeightLine` | `metrics.glyphWeightLine` | The Bold Phosphor weight, for glyphs at rest. |
| `glyphWeightState` | `metrics.glyphWeightState` | The Fill Phosphor weight, for a glyph in an active or selected state. |
| `glyphWeightDisplay` | `metrics.glyphWeightDisplay` | The Regular Phosphor weight, for display glyphs at 24 points and up. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- About screen: `about-view.swift`
- Agent terminal screen: `agent-terminal-screen.swift`
- Chat skills manager screen: `chat-skills-manager-view.swift`
- Feature tour screen: `feature-tour-view.swift`
- Local storage usage screen: `local-storage-usage-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting list item screen: `meeting-list-item-view.swift`
- Meeting media screen: `meeting-media-view.swift`
- Meeting templates manager screen: `meeting-templates-manager-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Meetings desk screen: `meetings-desk-view.swift`
- Settings screen: `settings-view.swift`
- Stats header screen: `stats-header-view.swift`
- Transcript cleanup prompts manager screen: `transcript-cleanup-prompts-manager-view.swift`

### Parts

- [Action panel](../../organisms/action-panel/README.md)
- [Badge](../badge/README.md)
- [Capture mode switch](../../molecules/capture-mode-switch/README.md)
- [Empty state](../../molecules/empty-state/README.md)
- [Field](../field/README.md)
- [Folder tile](../../organisms/folder-tile/README.md)
- [Folder tree row](../../organisms/folder-tree-row/README.md)
- [Form section header](../../molecules/form-section-header/README.md), [Callout](../../molecules/callout/README.md), [Tag group](../../molecules/tag-group/README.md), [Popover title](../../molecules/popover-title/README.md), [Text area](../../molecules/text-area/README.md)
- [List section header](../../molecules/section-header/README.md)
- [Meeting model control](../../organisms/meeting-model-control/README.md)
- [Meeting now overlay](../../organisms/meeting-now-overlay/README.md)
- [Model uses](../../molecules/model-uses/README.md)
- [Notch instruction](../../organisms/notch-instruction/README.md)
- [Notes toolbar](../../organisms/notes-toolbar/README.md)
- [Notice](../../molecules/notice/README.md)
- [Page actions](../../molecules/page-actions/README.md)
- [Path bar](../../organisms/path-bar/README.md)
- [Pull-down button](../../organisms/pull-down-button/README.md), [Menu trigger](../../organisms/menu-trigger/README.md), [Context menu](../../organisms/context-menu/README.md), [Panel button](../../organisms/panel-button/README.md)
- [Recording bar](../../organisms/recording-bar/README.md)
- [Recording indicator style picker](../../organisms/recording-indicator-style-picker/README.md)
- [Sample notes preview](../../molecules/sample-notes-preview/README.md)
- [Segmented control](../../molecules/segmented-control/README.md)
- [Selection bubble](../../organisms/selection-bubble/README.md)
- [Selection plate](../../molecules/selection-plate/README.md), [List row](../../molecules/list-row/README.md)
- [Sidebar](../../organisms/sidebar/README.md)
- [Toolbar tabs](../../molecules/toolbar-tabs/README.md)

### Other files

- Accessibility permission guide controller file: `accessibility-permission-guide-controller.swift`
- Compositions file: `overlay-artwork/compositions.swift`
- Dashboard icloud sync button file: `dashboard-icloud-sync-button.swift`
- Global search panel file: `global-search-panel.swift`
- Meetings today line file: `meetings-today-line.swift`
- Meetings today overview file: `meetings-today-overview.swift`
- Notch indicator controller file: `notch-indicator-controller.swift`
- Notch instruction preview file: `notch-instruction-preview.swift`
- Notes block editor file: `notes-block-editor.swift`
- Recording island file: `recording-island.swift`
- Recording pause button file: `recording-pause-button.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberGlyphImage` returns a shared cached `NSImage` that must not be changed in place. Pass `accessibilityDescription` when the image alone names its button or view.
- The AppKit glyph image uses the same read-time translation as `TranscriberStoredIcon`.
- Never use `Image(systemName:)` from a screen for a stored name.
