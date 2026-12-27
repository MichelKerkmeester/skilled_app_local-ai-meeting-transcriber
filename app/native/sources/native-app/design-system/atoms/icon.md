# Icon

A Phosphor glyph drawn as a SwiftUI vector at one of the five design-system sizes. Tier 1, a single component. Follows Untitled UI's Button leading-icon slot for placement and Radix's Accessible Icon for the accessibility split.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `name` | `TranscriberPhosphorName` | - | The glyph to draw. | init |
| `size` | `CGFloat` | `TranscriberTheme.glyphMedium` | The glyph side in points. | init |
| `weight` | `TranscriberGlyphWeight` | `.line` | The glyph weight the part draws. | init |
| `badge` | `TranscriberIconBadge` | `.none` | The badge the part draws. | init |
| `label` | `String?` | `nil` | The spoken label for the glyph, when it carries meaning alone. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Two slots in drawing order: the `glyph`, a filled Phosphor path on a 256 unit grid scaled into the square frame, and the optional `badge`, a small second Phosphor glyph at the lower trailing corner. With a badge the main glyph takes 84 percent of the frame and the badge 54 percent, with an 8 percent gap cut out of the main glyph around the badge. The glyphs come from Phosphor Icons 2.1.1 (`@phosphor-icons/core`), in the three weights named below.

**Variants and sizes.** Two axes. `weight` has `line` (Bold, the default), `state` (Fill, for play, pause, stop, record and check) and `display` (Regular, for 24 points and up). `badge` has `none` plus twelve composed badges: `plus`, `gear`, `warning`, `questionMark`, `arrowRight`, `microphone`, `magnifyingGlass`, `check`, `record`, `waveform`, `text` and `chat`. Five sizes: `glyphMicro` 10, `glyphSmall` 14, `glyphMedium` 16, `glyphLarge` 20 and `glyphDisplay` 32, all `rem` roles.

**States.** No interaction states. The glyph takes the surrounding element's foreground role. A state glyph takes the state weight and a display glyph the display weight. The app never draws hover, pressed, focused or disabled variants of a glyph.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `glyphWeightLine` | `metrics.glyphWeightLine` | The Bold Phosphor weight, for glyphs at rest. |
| `glyphWeightState` | `metrics.glyphWeightState` | The Fill Phosphor weight, for a glyph in an active or selected state. |
| `glyphWeightDisplay` | `metrics.glyphWeightDisplay` | The Regular Phosphor weight, for display glyphs at 24 points and up. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** None, decorative content, never focusable. The glyph is hidden from VoiceOver by default. An icon-only button carries its own accessibility label. A glyph that carries meaning with no text beside it passes `label`, and VoiceOver reads it once as an image with that label. A trailing accessibility label does not work and is rejected by a convention test. Meaning is never carried by the glyph alone without a label.

**Usage.**

- Use it for every new glyph in the app.
- Pass `label` only when the glyph is the only carrier of its meaning.
- Use `TranscriberStoredIcon` for a symbol name that comes from stored data or a shared string table.
- Use a custom mark (`QuillIcon`) for brand shapes that stay custom.
- Never add `Image(systemName:)` or a native symbol image outside the allowlist.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/about-view.swift`: About screen, 2 mentions.
- `app/native/sources/native-app/accessibility-permission-guide-controller.swift`: Accessibility permission guide controller file, 1 mention.
- `app/native/sources/native-app/activity-list-components.swift`: Activity list components file, 1 mention.
- `app/native/sources/native-app/activity-list-layout.swift`: Activity list layout file, 1 mention.
- `app/native/sources/native-app/agent-terminal-screen.swift`: Agent terminal screen, 8 mentions.
- `app/native/sources/native-app/calendar-event-editing.swift`: Calendar event editing file, 5 mentions.
- `app/native/sources/native-app/calendar-integration-views.swift`: Calendar integration views file, 3 mentions.
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 4 mentions.
- `app/native/sources/native-app/chat-answer-parts.swift`: Chat answer parts file, 3 mentions.
- `app/native/sources/native-app/chat-docked-column.swift`: Chat docked column file, 2 mentions.
- `app/native/sources/native-app/chat-note-suggestion.swift`: Chat note suggestion file, 2 mentions.
- `app/native/sources/native-app/chat-page-view.swift`: Chat screen, 1 mention.
- `app/native/sources/native-app/chat-popover-chrome.swift`: Chat popover chrome file, 9 mentions.
- `app/native/sources/native-app/chat-skills-manager-view.swift`: Chat skills manager screen, 1 mention.
- `app/native/sources/native-app/chat-source-pane.swift`: Chat source pane file, 3 mentions.
- `app/native/sources/native-app/computer-use-question.swift`: Computer use question file, 2 mentions.
- `app/native/sources/native-app/cotypist-setup-guide-controller.swift`: Cotypist setup guide controller file, 1 mention.
- `app/native/sources/native-app/design-system/atoms/button-style.swift`: Button (design-system/atoms/button.md), 2 mentions.
- `app/native/sources/native-app/design-system/atoms/screen-control-styles.swift`: Zoomed checkbox (design-system/atoms/zoomed-checkbox.md), 1 mention.
- `app/native/sources/native-app/design-system/atoms/time-link.swift`: Time link (design-system/atoms/time-link.md), 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 4 mentions.
- `app/native/sources/native-app/design-system/molecules/action-item-row.swift`: Action item row (design-system/molecules/action-item-row.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/block-handle.swift`: Block handle (design-system/molecules/block-handle.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/choice-chip.swift`: Choice chip (design-system/molecules/choice-chip.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/creation-actions.swift`: Creation actions (design-system/molecules/creation-actions.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/drag-feedback.swift`: Drag plate, Drop outline (design-system/molecules/drag-plate.md, design-system/molecules/drop-outline.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/form-parts.swift`: Form section header, Callout, Tag group, Popover title, Text area (design-system/molecules/form-section-header.md, design-system/molecules/callout.md, design-system/molecules/tag-group.md, design-system/molecules/popover-title.md, design-system/molecules/text-area.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/list-row.swift`: Selection plate, List row (design-system/molecules/selection-plate.md, design-system/molecules/list-row.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/menu-label.swift`: Menu label (design-system/molecules/menu-label.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/notice.swift`: Notice (design-system/molecules/notice.md), 8 mentions.
- `app/native/sources/native-app/design-system/molecules/page-actions.swift`: Page actions (design-system/molecules/page-actions.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/page-bar.swift`: Page bar (design-system/molecules/page-bar.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/pane-divider.swift`: Pane divider (design-system/molecules/pane-divider.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/pane-header.swift`: Pane header (design-system/molecules/pane-header.md), 3 mentions.
- `app/native/sources/native-app/design-system/molecules/scope-chip.swift`: Scope chip (design-system/molecules/scope-chip.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/search-bar.swift`: Search field, Search bar (design-system/molecules/search-field.md, design-system/molecules/search-bar.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/setup-steps.swift`: Setup steps (design-system/molecules/setup-steps.md), 3 mentions.
- `app/native/sources/native-app/design-system/molecules/sheet-footer.swift`: Sheet footer (design-system/molecules/sheet-footer.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/stat-strip.swift`: Stat strip (design-system/molecules/stat-strip.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/stats-line.swift`: Stats line (design-system/molecules/stats-line.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/transcript-turn.swift`: Transcript turn (design-system/molecules/transcript-turn.md), 3 mentions.
- `app/native/sources/native-app/design-system/molecules/underline-tabs.swift`: Underline tabs (design-system/molecules/underline-tabs.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/achievement-card.swift`: Achievement badge, Achievement card, Achievement gallery (design-system/organisms/achievement-badge.md, design-system/organisms/achievement-card.md, design-system/organisms/achievement-gallery.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/action-bar.swift`: Action bar (design-system/organisms/action-bar.md), 9 mentions.
- `app/native/sources/native-app/design-system/organisms/action-panel.swift`: Action panel (design-system/organisms/action-panel.md), 5 mentions.
- `app/native/sources/native-app/design-system/organisms/calendar-heatmap.swift`: Calendar heatmap (design-system/organisms/calendar-heatmap.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/call-notice.swift`: Call notice (design-system/organisms/call-notice.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/context-rail.swift`: Context rail (design-system/organisms/context-rail.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/date-field.swift`: Date field, Calendar (design-system/organisms/date-field.md, design-system/organisms/calendar.md), 4 mentions.
- `app/native/sources/native-app/design-system/organisms/detail-pane.swift`: Detail pane (design-system/organisms/detail-pane.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/editable-table.swift`: Editable table (design-system/organisms/editable-table.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/folder-tree-row.swift`: Folder tree row (design-system/organisms/folder-tree-row.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/item-context-menu.swift`: Pull-down button, Menu trigger, Context menu, Panel button (design-system/organisms/pull-down-button.md, design-system/organisms/menu-trigger.md, design-system/organisms/context-menu.md, design-system/organisms/panel-button.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/meeting-model-control.swift`: Meeting model control (design-system/organisms/meeting-model-control.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/meetings-folder-browser.swift`: Folder tile (design-system/organisms/folder-tile.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/menu-panel.swift`: Pop-up button (design-system/organisms/pop-up-button.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/notch-instruction.swift`: Notch instruction (design-system/organisms/notch-instruction.md), 4 mentions.
- `app/native/sources/native-app/design-system/organisms/notes-toolbar.swift`: Notes toolbar (design-system/organisms/notes-toolbar.md), 11 mentions.
- `app/native/sources/native-app/design-system/organisms/path-bar.swift`: Path bar (design-system/organisms/path-bar.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/person-card.swift`: Avatar stack, Person card (design-system/organisms/avatar-stack.md, design-system/organisms/person-card.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/player-controls.swift`: Player controls (design-system/organisms/player-controls.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/quill-answer-panel.swift`: Quill answer panel (design-system/organisms/quill-answer-panel.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/recording-bar.swift`: Recording bar (design-system/organisms/recording-bar.md), 5 mentions.
- `app/native/sources/native-app/design-system/organisms/recording-indicator-picker.swift`: Recording indicator style picker (design-system/organisms/recording-indicator-style-picker.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/selection-bubble.swift`: Selection bubble (design-system/organisms/selection-bubble.md), 5 mentions.
- `app/native/sources/native-app/design-system/organisms/sidebar-view.swift`: Sidebar (design-system/organisms/sidebar.md), 11 mentions.
- `app/native/sources/native-app/design-system/organisms/sort-chip.swift`: Sort chip (design-system/organisms/sort-chip.md), 3 mentions.
- `app/native/sources/native-app/diagnostic-incident-report-view.swift`: Diagnostic incident report screen, 1 mention.
- `app/native/sources/native-app/dictation-formatting-settings-view.swift`: Dictation formatting settings screen, 1 mention.
- `app/native/sources/native-app/dictations-view.swift`: Dictations screen, 2 mentions.
- `app/native/sources/native-app/dictionary-browser-views.swift`: Dictionary browser views file, 1 mention.
- `app/native/sources/native-app/dictionary-review-view.swift`: Dictionary review screen, 5 mentions.
- `app/native/sources/native-app/dictionary-suggestion-prompt-controller.swift`: Dictionary suggestion prompt controller file, 2 mentions.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 5 mentions.
- `app/native/sources/native-app/dictionary-word-detail-view.swift`: Dictionary word detail screen, 1 mention.
- `app/native/sources/native-app/failed-dictations-view.swift`: Failed dictations screen, 1 mention.
- `app/native/sources/native-app/feature-tour-view.swift`: Feature tour screen, 3 mentions.
- `app/native/sources/native-app/floating-meeting-transcript-panel.swift`: Floating meeting transcript panel file, 4 mentions.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 1 mention.
- `app/native/sources/native-app/granola-import-view.swift`: Granola import screen, 2 mentions.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 2 mentions.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 5 mentions.
- `app/native/sources/native-app/iphone-bridge-card.swift`: Iphone bridge card file, 6 mentions.
- `app/native/sources/native-app/list-components.swift`: List components file, 1 mention.
- `app/native/sources/native-app/live-recording-transcript-pane.swift`: Live recording transcript pane file, 2 mentions.
- `app/native/sources/native-app/live-transcript-view.swift`: Live transcript screen, 3 mentions.
- `app/native/sources/native-app/local-storage-usage-view.swift`: Local storage usage screen, 3 mentions.
- `app/native/sources/native-app/meeting-audio-warning-notice.swift`: Meeting audio warning notice file, 1 mention.
- `app/native/sources/native-app/meeting-chat-citation-view.swift`: Meeting chat citation screen, 3 mentions.
- `app/native/sources/native-app/meeting-chat-draft-view.swift`: Meeting chat draft screen, 1 mention.
- `app/native/sources/native-app/meeting-chat-scope-picker.swift`: Meeting chat scope picker file, 1 mention.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 14 mentions.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 6 mentions.
- `app/native/sources/native-app/meeting-dropped-speaker-names-view.swift`: Meeting dropped speaker names screen, 2 mentions.
- `app/native/sources/native-app/meeting-links-line.swift`: Meeting links line file, 1 mention.
- `app/native/sources/native-app/meeting-list-item-view.swift`: Meeting list item screen, 3 mentions.
- `app/native/sources/native-app/meeting-media-view.swift`: Meeting media screen, 2 mentions.
- `app/native/sources/native-app/meeting-model-surfaces.swift`: Meeting model surfaces file, 1 mention.
- `app/native/sources/native-app/meeting-participants-view.swift`: Meeting participants screen, 3 mentions.
- `app/native/sources/native-app/meeting-recorder-view.swift`: Meeting recorder screen, 1 mention.
- `app/native/sources/native-app/meeting-screen-source-picker.swift`: Meeting screen source picker file, 1 mention.
- `app/native/sources/native-app/meeting-speaker-assignment-view.swift`: Meeting speaker assignment screen, 4 mentions.
- `app/native/sources/native-app/meeting-templates-blocks-view.swift`: Meeting templates blocks screen, 6 mentions.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 7 mentions.
- `app/native/sources/native-app/meeting-transcript-player-view.swift`: Meeting transcript player screen, 2 mentions.
- `app/native/sources/native-app/meeting-transcript-view.swift`: Meeting transcript screen, 4 mentions.
- `app/native/sources/native-app/meetings-page-controls.swift`: Meetings page controls file, 1 mention.
- `app/native/sources/native-app/meetings-reading-view.swift`: Meetings reading screen, 1 mention.
- `app/native/sources/native-app/meetings-today-line.swift`: Meetings today line file, 2 mentions.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 6 mentions.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 5 mentions.
- `app/native/sources/native-app/mistral-connection-settings.swift`: Mistral connection settings file, 2 mentions.
- `app/native/sources/native-app/models-compare-view.swift`: Models compare screen, 6 mentions.
- `app/native/sources/native-app/models-list-layout.swift`: Models list layout file, 2 mentions.
- `app/native/sources/native-app/models-view.swift`: Models screen, 9 mentions.
- `app/native/sources/native-app/notch-indicator-controller.swift`: Notch indicator controller file, 8 mentions.
- `app/native/sources/native-app/notch-instruction-preview.swift`: Notch instruction preview file, 3 mentions.
- `app/native/sources/native-app/notes-ai-suggestions.swift`: Notes ai suggestions file, 2 mentions.
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 4 mentions.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 12 mentions.
- `app/native/sources/native-app/people-table.swift`: People table file, 3 mentions.
- `app/native/sources/native-app/people-view.swift`: People screen, 1 mention.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, 3 mentions.
- `app/native/sources/native-app/person-details-view.swift`: Person details screen, 6 mentions.
- `app/native/sources/native-app/recording-confirmation.swift`: Recording confirmation file, 1 mention.
- `app/native/sources/native-app/recording-island.swift`: Recording island file, 2 mentions.
- `app/native/sources/native-app/search-results-view.swift`: Search results screen, 2 mentions.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/settings-section-list.swift`: Settings section list file, 1 mention.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 23 mentions.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, 4 mentions.
- `app/native/sources/native-app/target-application-icon-view.swift`: Target application icon screen, 1 mention.
- `app/native/sources/native-app/terminal-meeting-list.swift`: Terminal meeting list file, 1 mention.
- `app/native/sources/native-app/terminal-page-view.swift`: Terminal screen, 1 mention.
- `app/native/sources/native-app/transcript-bubble.swift`: Transcript bubble file, 1 mention.
- `app/native/sources/native-app/voice-test-card.swift`: Voice test card file, 4 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Icon gallery](../../../../../assets/screenshots/components/dark/icon.png)

Swift: `TranscriberIcon(_:size:weight:badge:label:)` in `icon.swift`.

## Source

- [`icon.swift`](icon.swift)
