# Icon

A Phosphor glyph drawn as a SwiftUI vector at one of five sizes.

![Icon gallery](icon.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberIcon` |
| Code | [`icon.swift`](../../../../native/sources/native-app/design-system/atoms/icon.swift) |
| Based on | [Untitled UI featured icons](https://www.untitledui.com/react/components/featured-icons), with Radix Accessible Icon |
| Made for this app | Phosphor line glyphs on named sizes that follow the zoom. |

## When to use it

### Use it for

- Every new glyph in the app.
- A glyph that carries meaning with no text beside it, with `label` set.

### Use something else

- A glyph at an arbitrary frame size: [Phosphor icon](../phosphor-icon/README.md).
- A symbol name from stored data or a shared string table: [Stored icon](../stored-icon/README.md).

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
- Calendar screen column screen: `calendar-screen-column-view.swift`
- Calendar screen panel screen: `calendar-screen-panel-view.swift`
- Calendar screen strip screen: `calendar-screen-strip-view.swift`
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
- Feature tour screen: `feature-tour-view.swift`
- Folders screen: `folders-page.swift`
- Import meetings screen: `import-meetings-view.swift`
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
- Meetings week screen: `meetings-week-view.swift`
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

- [Achievement badge](../../organisms/achievement-badge/README.md), [Achievement card](../../organisms/achievement-card/README.md), [Achievement gallery](../../organisms/achievement-gallery/README.md)
- [Action bar](../../organisms/action-bar/README.md)
- [Action item row](../../molecules/action-item-row/README.md)
- [Action panel](../../organisms/action-panel/README.md)
- [Avatar stack](../../organisms/avatar-stack/README.md), [Person card](../../organisms/person-card/README.md)
- [Block handle](../../molecules/block-handle/README.md)
- [Button](../button/README.md)
- [Calendar heatmap](../../organisms/calendar-heatmap/README.md)
- [Call notice](../../organisms/call-notice/README.md)
- [Choice chip](../../molecules/choice-chip/README.md)
- [Close button](../../molecules/close-button/README.md)
- [Context rail](../../organisms/context-rail/README.md)
- [Creation actions](../../molecules/creation-actions/README.md)
- [Date field](../../organisms/date-field/README.md), [Calendar](../../organisms/calendar/README.md)
- [Disclosure](../../molecules/disclosure/README.md)
- [Drag plate](../../molecules/drag-plate/README.md), [Drop outline](../../molecules/drop-outline/README.md)
- [Drop area](../../molecules/drop-area/README.md)
- [Editable table](../../organisms/editable-table/README.md)
- [Event card](../../molecules/event-card/README.md)
- [Field](../field/README.md)
- [Folder tile](../../organisms/folder-tile/README.md)
- [Folder tree row](../../organisms/folder-tree-row/README.md)
- [Form section header](../../molecules/form-section-header/README.md), [Callout](../../molecules/callout/README.md), [Tag group](../../molecules/tag-group/README.md), [Popover title](../../molecules/popover-title/README.md), [Text area](../../molecules/text-area/README.md)
- [Month grid](../../organisms/month-grid/README.md)
- [Notch instruction](../../organisms/notch-instruction/README.md)
- [Notes toolbar](../../organisms/notes-toolbar/README.md)
- [Notice](../../molecules/notice/README.md)
- [Page bar](../../molecules/page-bar/README.md)
- [Pane divider](../../molecules/pane-divider/README.md)
- [Pane header](../../molecules/pane-header/README.md)
- [Path bar](../../organisms/path-bar/README.md)
- [Player controls](../../organisms/player-controls/README.md)
- [Pop-up button](../../organisms/pop-up-button/README.md)
- [Pull-down button](../../organisms/pull-down-button/README.md), [Menu trigger](../../organisms/menu-trigger/README.md), [Context menu](../../organisms/context-menu/README.md), [Panel button](../../organisms/panel-button/README.md)
- [Recording bar](../../organisms/recording-bar/README.md)
- [Recording indicator style picker](../../organisms/recording-indicator-style-picker/README.md)
- [Search field](../../molecules/search-field/README.md), [Search bar](../../molecules/search-bar/README.md)
- [Selection bubble](../../organisms/selection-bubble/README.md)
- [Setup steps](../../molecules/setup-steps/README.md)
- [Sheet footer](../../molecules/sheet-footer/README.md)
- [Sidebar](../../organisms/sidebar/README.md)
- [Sort chip](../../organisms/sort-chip/README.md)
- [Stat strip](../../molecules/stat-strip/README.md)
- [Stats line](../../molecules/stats-line/README.md)
- [Time link](../time-link/README.md)
- [Transcript turn](../../molecules/transcript-turn/README.md)
- [Trigger chrome](../trigger-chrome/README.md)
- [Underline tabs](../../molecules/underline-tabs/README.md)
- [Zoomed checkbox](../zoomed-checkbox/README.md)

### Other files

- Accessibility permission guide controller file: `accessibility-permission-guide-controller.swift`
- Activity list layout file: `activity-list-layout.swift`
- Calendar detail pane file: `calendar-detail-pane.swift`
- Calendar event editing file: `calendar-event-editing.swift`
- Calendar integration views file: `calendar-integration-views.swift`
- Calendar screen commit file: `calendar-screen-commit.swift`
- Calendar screen event form file: `calendar-screen-event-form.swift`
- Calendar screen guest field file: `calendar-screen-guest-field.swift`
- Calendar screen head file: `calendar-screen-head.swift`
- Calendar screen question card file: `calendar-screen-question-card.swift`
- Chat answer parts file: `chat-answer-parts.swift`
- Chat docked column file: `chat-docked-column.swift`
- Chat note suggestion file: `chat-note-suggestion.swift`
- Chat popover chrome file: `chat-popover-chrome.swift`
- Chat source pane file: `chat-source-pane.swift`
- Computer use question file: `computer-use-question.swift`
- Dictionary browser views file: `dictionary-browser-views.swift`
- Dictionary suggestion prompt controller file: `dictionary-suggestion-prompt-controller.swift`
- Floating meeting transcript panel file: `floating-meeting-transcript-panel.swift`
- Folders panel file: `folders-panel.swift`
- Global search panel file: `global-search-panel.swift`
- Insights card editing file: `insights-card-editing.swift`
- Iphone bridge card file: `iphone-bridge-card.swift`
- List components file: `list-components.swift`
- Live recording transcript pane file: `live-recording-transcript-pane.swift`
- Meeting audio warning notice file: `meeting-audio-warning-notice.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
- Meeting model surfaces file: `meeting-model-surfaces.swift`
- Meeting screen source picker file: `meeting-screen-source-picker.swift`
- Meetings today line file: `meetings-today-line.swift`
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
