# Stored icon

A Phosphor glyph for an SF Symbol name that comes from stored data, an imported template, a chat skill or a shared string table. Tier 1, a single component. Follows the same references as Icon.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `symbol` | `String` | - | The stored glyph name to draw. | stored property |
| `size` | `CGFloat` | `TranscriberTheme.glyphMedium` | The glyph side in points. | stored property |
| `weight` | `TranscriberGlyphWeight?` | `nil` | The glyph weight the part draws. | stored property |
| `label` | `String?` | `nil` | Set only when the glyph carries meaning on its own; see `TranscriberIcon.label`. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the `glyph`, drawn by `TranscriberPhosphorIcon` at the given size and the translated weight and badge. A name with no Phosphor counterpart draws the system symbol at the same optical size without changing the stored value.

**Variants and sizes.** One axis-less component in the five theme glyph sizes: `glyphMicro` 10, `glyphSmall` 14, `glyphMedium` 16, `glyphLarge` 20 and `glyphDisplay` 32. An optional `weight` override lets an empty state draw its display glyph with the Regular display weight. The translation table holds 255 stored names, and 16 weak matches compose a badge.

**States.** No interaction states. The enclosing control supplies ink and state. The translation runs on read every time and is never written back to stored data.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `glyphWeightLine` | `metrics.glyphWeightLine` | The Bold Phosphor weight, for glyphs at rest. |
| `glyphWeightState` | `metrics.glyphWeightState` | The Fill Phosphor weight, for a glyph in an active or selected state. |
| `glyphWeightDisplay` | `metrics.glyphWeightDisplay` | The Regular Phosphor weight, for display glyphs at 24 points and up. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** None, decorative content, never focusable. The glyph is hidden from VoiceOver unless a `label` is passed, in which case it is read once as an image. Icon-only controls carry their own accessibility label. For the AppKit form, pass `accessibilityDescription` when the image alone names its button or view, and do not change the returned image in place because it is the shared cached copy.

**Usage.**

- Use it when a glyph name is stored in a template, config, skill or database row.
- Use `TranscriberIcon` for a static glyph named in code.
- Never call `Image(systemName:)` from a screen for a stored name.
- It draws the stored names behind meeting template icons, chat skill icons, the `menu_bar_icon` choice and `TranscriberAction.symbol` values.
- Use `TranscriberGlyphImage` for a glyph on an AppKit surface.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/about-view.swift`: About screen, 2 mentions.
- `app/native/sources/native-app/accessibility-permission-guide-controller.swift`: Accessibility permission guide controller file, 1 mention.
- `app/native/sources/native-app/agent-terminal-screen.swift`: Agent terminal screen, 1 mention.
- `app/native/sources/native-app/chat-skills-manager-view.swift`: Chat skills manager screen, 1 mention.
- `app/native/sources/native-app/dashboard-icloud-sync-button.swift`: Dashboard icloud sync button file, 1 mention.
- `app/native/sources/native-app/design-system/atoms/badge.swift`: Badge (design-system/atoms/badge.md), 1 mention.
- `app/native/sources/native-app/design-system/atoms/field-style.swift`: Field (design-system/atoms/field.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/capture-mode-switch.swift`: Capture mode switch (design-system/molecules/capture-mode-switch.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/empty-state.swift`: Empty state (design-system/molecules/empty-state.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/form-parts.swift`: Form section header, Callout, Tag group, Popover title, Text area (design-system/molecules/form-section-header.md, design-system/molecules/callout.md, design-system/molecules/tag-group.md, design-system/molecules/popover-title.md, design-system/molecules/text-area.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/list-row.swift`: Selection plate, List row (design-system/molecules/selection-plate.md, design-system/molecules/list-row.md), 6 mentions.
- `app/native/sources/native-app/design-system/molecules/model-use-list.swift`: Model uses (design-system/molecules/model-uses.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/notice.swift`: Notice (design-system/molecules/notice.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/page-actions.swift`: Page actions (design-system/molecules/page-actions.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/sample-notes-preview.swift`: Sample notes preview (design-system/molecules/sample-notes-preview.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/section-header.swift`: List section header (design-system/molecules/section-header.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/segmented-control.swift`: Segmented control (design-system/molecules/segmented-control.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/toolbar-tabs.swift`: Toolbar tabs (design-system/molecules/toolbar-tabs.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/action-panel.swift`: Action panel (design-system/organisms/action-panel.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/folder-tree-row.swift`: Folder tree row (design-system/organisms/folder-tree-row.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/item-context-menu.swift`: Pull-down button, Menu trigger, Context menu, Panel button (design-system/organisms/pull-down-button.md, design-system/organisms/menu-trigger.md, design-system/organisms/context-menu.md, design-system/organisms/panel-button.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/meeting-model-control.swift`: Meeting model control (design-system/organisms/meeting-model-control.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/meetings-folder-browser.swift`: Folder tile (design-system/organisms/folder-tile.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/notch-instruction.swift`: Notch instruction (design-system/organisms/notch-instruction.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/notes-toolbar.swift`: Notes toolbar (design-system/organisms/notes-toolbar.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/path-bar.swift`: Path bar (design-system/organisms/path-bar.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/recording-bar.swift`: Recording bar (design-system/organisms/recording-bar.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/recording-indicator-picker.swift`: Recording indicator style picker (design-system/organisms/recording-indicator-style-picker.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/selection-bubble.swift`: Selection bubble (design-system/organisms/selection-bubble.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/sidebar-view.swift`: Sidebar (design-system/organisms/sidebar.md), 6 mentions.
- `app/native/sources/native-app/feature-tour-view.swift`: Feature tour screen, 1 mention.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 1 mention.
- `app/native/sources/native-app/local-storage-usage-view.swift`: Local storage usage screen, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 2 mentions.
- `app/native/sources/native-app/meeting-list-item-view.swift`: Meeting list item screen, 1 mention.
- `app/native/sources/native-app/meeting-media-view.swift`: Meeting media screen, 2 mentions.
- `app/native/sources/native-app/meeting-templates-manager-view.swift`: Meeting templates manager screen, 4 mentions.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 1 mention.
- `app/native/sources/native-app/meetings-desk-view.swift`: Meetings desk screen, 1 mention.
- `app/native/sources/native-app/meetings-today-line.swift`: Meetings today line file, 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 2 mentions.
- `app/native/sources/native-app/notch-indicator-controller.swift`: Notch indicator controller file, 1 mention.
- `app/native/sources/native-app/notch-instruction-preview.swift`: Notch instruction preview file, 1 mention.
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 1 mention.
- `app/native/sources/native-app/overlay-artwork/compositions.swift`: Compositions file, 1 mention.
- `app/native/sources/native-app/recording-island.swift`: Recording island file, 1 mention.
- `app/native/sources/native-app/recording-pause-button.swift`: Recording pause button file, 1 mention.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 3 mentions.
- `app/native/sources/native-app/stats-header-view.swift`: Stats header screen, 1 mention.
- `app/native/sources/native-app/transcript-cleanup-prompts-manager-view.swift`: Transcript cleanup prompts manager screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Stored icon gallery](../../../../../assets/screenshots/components/dark/stored-icon.png)

Swift: `TranscriberStoredIcon(symbol:size:weight:label:)` in `icon.swift`.

## Source

- [`icon.swift`](icon.swift)
