# Icon

A Phosphor glyph drawn as a SwiftUI vector at one of five sizes.

![Icon gallery](../../../../../assets/screenshots/components/dark/icon.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberIcon` |
| Code | [`icon.swift`](icon.swift) |
| Follows | Untitled UI Button leading-icon slot plus Radix Accessible Icon for the accessibility split |

## When to use it

### Use it for

- Every new glyph in the app.
- A glyph that carries meaning with no text beside it, with `label` set.

### Use something else

- A glyph at an arbitrary frame size: [Phosphor icon](phosphor-icon.md).
- A symbol name from stored data or a shared string table: [Stored icon](stored-icon.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Glyph | A filled Phosphor path on a 256 unit grid, scaled into the square frame | No |
| Badge | A second Phosphor glyph at the lower trailing corner | Yes |

- With a badge the main glyph takes 84 percent and the badge 54 percent of the frame.
- An 8 percent gap around the badge is cut from the main glyph.
- The glyphs come from Phosphor Icons 2.1.1 (`@phosphor-icons/core`).

## Variants

### Weight

| Value | Weight | Use it for |
|---|---|---|
| `line` | Bold, default | Glyphs at rest |
| `state` | Fill | Play, pause, stop, record and check |
| `display` | Regular | 24 points and up |

### Badge

| Value | Mark |
|---|---|
| `none` | No second glyph, the default |
| `plus` | Plus |
| `gear` | Gear |
| `warning` | Warning mark |
| `questionMark` | Question mark |
| `arrowRight` | Right arrow |
| `microphone` | Microphone |
| `magnifyingGlass` | Magnifying glass |
| `check` | Check |
| `record` | Record mark |
| `waveform` | Waveform |
| `text` | Text mark |
| `chat` | Chat mark |

## Sizes

| Role | Side |
|---|---|
| `glyphMicro` | 10 points |
| `glyphSmall` | 14 points |
| `glyphMedium` | 16 points, the default |
| `glyphLarge` | 20 points |
| `glyphDisplay` | 32 points |

- All five are `rem` roles and scale with zoom.

## States

- No interaction states. The glyph takes the foreground role around it.
- The app never draws hover, pressed, focused or disabled variants of a glyph.

## Keyboard and VoiceOver

### Keyboard

- None. A glyph is decorative content and never focusable.

### VoiceOver

- The glyph is hidden from VoiceOver by default, and meaning never rests on a glyph alone.
- An icon-only button carries its own label.
- With `label`, VoiceOver reads it once as an image with that label.
- A trailing accessibility label does not work and a test rejects it.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `name` | `TranscriberPhosphorName` | - | The glyph to draw. |
| `size` | `CGFloat` | `TranscriberTheme.glyphMedium` | The glyph side in points. |
| `weight` | `TranscriberGlyphWeight` | `.line` | The glyph weight the part draws. |
| `badge` | `TranscriberIconBadge` | `.none` | The badge the part draws. |
| `label` | `String?` | `nil` | The spoken label for the glyph, when it carries meaning alone. |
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
- Calendar screen: `calendar-page-view.swift`
- Chat screen: `chat-page-view.swift`
- Chat skills manager screen: `chat-skills-manager-view.swift`
- Components screen: `design-system/components-screen.swift`
- Diagnostic incident report screen: `diagnostic-incident-report-view.swift`
- Dictation formatting settings screen: `dictation-formatting-settings-view.swift`
- Dictations screen: `dictations-view.swift`
- Dictionary review screen: `dictionary-review-view.swift`
- Dictionary screen: `dictionary-view.swift`
- Dictionary word detail screen: `dictionary-word-detail-view.swift`
- Failed dictations screen: `failed-dictations-view.swift`
- Feature tour screen: `feature-tour-view.swift`
- Granola import screen: `granola-import-view.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Insights screen: `insights-view.swift`
- Live transcript screen: `live-transcript-view.swift`
- Local storage usage screen: `local-storage-usage-view.swift`
- Meeting chat citation screen: `meeting-chat-citation-view.swift`
- Meeting chat draft screen: `meeting-chat-draft-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting dropped speaker names screen: `meeting-dropped-speaker-names-view.swift`
- Meeting list item screen: `meeting-list-item-view.swift`
- Meeting media screen: `meeting-media-view.swift`
- Meeting participants screen: `meeting-participants-view.swift`
- Meeting recorder screen: `meeting-recorder-view.swift`
- Meeting speaker assignment screen: `meeting-speaker-assignment-view.swift`
- Meeting templates blocks screen: `meeting-templates-blocks-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Meeting transcript player screen: `meeting-transcript-player-view.swift`
- Meeting transcript screen: `meeting-transcript-view.swift`
- Meetings reading screen: `meetings-reading-view.swift`
- Meetings screen: `meetings-view.swift`
- Models compare screen: `models-compare-view.swift`
- Models screen: `models-view.swift`
- Onboarding screen: `onboarding-view.swift`
- People screen: `people-view.swift`
- Person card screen: `person-card-view.swift`
- Person details screen: `person-details-view.swift`
- Search results screen: `search-results-view.swift`
- Settings screen: `settings-page.swift`
- Settings screen: `settings-view.swift`
- Shortcuts screen: `shortcuts-view.swift`
- Target application icon screen: `target-application-icon-view.swift`
- Terminal screen: `terminal-page-view.swift`

### Parts

- [Achievement badge](../organisms/achievement-badge.md), [Achievement card](../organisms/achievement-card.md), [Achievement gallery](../organisms/achievement-gallery.md)
- [Action bar](../organisms/action-bar.md)
- [Action item row](../molecules/action-item-row.md)
- [Action panel](../organisms/action-panel.md)
- [Avatar stack](../organisms/avatar-stack.md), [Person card](../organisms/person-card.md)
- [Block handle](../molecules/block-handle.md)
- [Button](button.md)
- [Calendar heatmap](../organisms/calendar-heatmap.md)
- [Call notice](../organisms/call-notice.md)
- [Choice chip](../molecules/choice-chip.md)
- [Context rail](../organisms/context-rail.md)
- [Creation actions](../molecules/creation-actions.md)
- [Date field](../organisms/date-field.md), [Calendar](../organisms/calendar.md)
- [Detail pane](../organisms/detail-pane.md)
- [Drag plate](../molecules/drag-plate.md), [Drop outline](../molecules/drop-outline.md)
- [Editable table](../organisms/editable-table.md)
- [Folder tile](../organisms/folder-tile.md)
- [Folder tree row](../organisms/folder-tree-row.md)
- [Form section header](../molecules/form-section-header.md), [Callout](../molecules/callout.md), [Tag group](../molecules/tag-group.md), [Popover title](../molecules/popover-title.md), [Text area](../molecules/text-area.md)
- [Meeting model control](../organisms/meeting-model-control.md)
- [Menu label](../molecules/menu-label.md)
- [Notch instruction](../organisms/notch-instruction.md)
- [Notes toolbar](../organisms/notes-toolbar.md)
- [Notice](../molecules/notice.md)
- [Page actions](../molecules/page-actions.md)
- [Page bar](../molecules/page-bar.md)
- [Pane divider](../molecules/pane-divider.md)
- [Pane header](../molecules/pane-header.md)
- [Path bar](../organisms/path-bar.md)
- [Player controls](../organisms/player-controls.md)
- [Pop-up button](../organisms/pop-up-button.md)
- [Pull-down button](../organisms/pull-down-button.md), [Menu trigger](../organisms/menu-trigger.md), [Context menu](../organisms/context-menu.md), [Panel button](../organisms/panel-button.md)
- [Quill answer panel](../organisms/quill-answer-panel.md)
- [Recording bar](../organisms/recording-bar.md)
- [Recording indicator style picker](../organisms/recording-indicator-style-picker.md)
- [Scope chip](../molecules/scope-chip.md)
- [Search field](../molecules/search-field.md), [Search bar](../molecules/search-bar.md)
- [Selection bubble](../organisms/selection-bubble.md)
- [Selection plate](../molecules/selection-plate.md), [List row](../molecules/list-row.md)
- [Setup steps](../molecules/setup-steps.md)
- [Sheet footer](../molecules/sheet-footer.md)
- [Sidebar](../organisms/sidebar.md)
- [Sort chip](../organisms/sort-chip.md)
- [Stat strip](../molecules/stat-strip.md)
- [Stats line](../molecules/stats-line.md)
- [Time link](time-link.md)
- [Transcript turn](../molecules/transcript-turn.md)
- [Underline tabs](../molecules/underline-tabs.md)
- [Zoomed checkbox](zoomed-checkbox.md)

### Other files

- Accessibility permission guide controller file: `accessibility-permission-guide-controller.swift`
- Activity list components file: `activity-list-components.swift`
- Activity list layout file: `activity-list-layout.swift`
- Calendar event editing file: `calendar-event-editing.swift`
- Calendar integration views file: `calendar-integration-views.swift`
- Chat answer parts file: `chat-answer-parts.swift`
- Chat docked column file: `chat-docked-column.swift`
- Chat note suggestion file: `chat-note-suggestion.swift`
- Chat popover chrome file: `chat-popover-chrome.swift`
- Chat source pane file: `chat-source-pane.swift`
- Computer use question file: `computer-use-question.swift`
- Cotypist setup guide controller file: `cotypist-setup-guide-controller.swift`
- Dictionary browser views file: `dictionary-browser-views.swift`
- Dictionary suggestion prompt controller file: `dictionary-suggestion-prompt-controller.swift`
- Floating meeting transcript panel file: `floating-meeting-transcript-panel.swift`
- Global search panel file: `global-search-panel.swift`
- Iphone bridge card file: `iphone-bridge-card.swift`
- List components file: `list-components.swift`
- Live recording transcript pane file: `live-recording-transcript-pane.swift`
- Meeting audio warning notice file: `meeting-audio-warning-notice.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
- Meeting links line file: `meeting-links-line.swift`
- Meeting model surfaces file: `meeting-model-surfaces.swift`
- Meeting screen source picker file: `meeting-screen-source-picker.swift`
- Meetings page controls file: `meetings-page-controls.swift`
- Meetings today line file: `meetings-today-line.swift`
- Meetings today overview file: `meetings-today-overview.swift`
- Mistral connection settings file: `mistral-connection-settings.swift`
- Models list layout file: `models-list-layout.swift`
- Notch indicator controller file: `notch-indicator-controller.swift`
- Notch instruction preview file: `notch-instruction-preview.swift`
- Notes ai suggestions file: `notes-ai-suggestions.swift`
- Notes block editor file: `notes-block-editor.swift`
- People table file: `people-table.swift`
- Recording confirmation file: `recording-confirmation.swift`
- Recording island file: `recording-island.swift`
- Settings section list file: `settings-section-list.swift`
- Terminal meeting list file: `terminal-meeting-list.swift`
- Transcript bubble file: `transcript-bubble.swift`
- Voice test card file: `voice-test-card.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberIcon` sets `isDecorative` when `label` is nil.
- `QuillIcon` draws a custom brand shape. `Image(systemName:)` is allowed only inside the allowlist.
