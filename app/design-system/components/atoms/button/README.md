# Button

The one primary, tinted, bordered or quiet action control of the app.

![Button gallery](buttons.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberButtonStyle` |
| Code | [`button-style.swift`](../../../../native/sources/native-app/design-system/atoms/button-style.swift) |
| Follows | Untitled UI Button for its variant and size ladder plus React Aria Button for the native contract |

## When to use it

### Use it for

- The one main action of a surface, with `primary`.
- The next actions, with `secondary` or `raised`.
- A live stop or record action, only with `recording`.
- A destructive action, with `destructive` or `destructiveTinted`, or `role: .destructive`.

### Use something else

- An icon-only action: [Icon button](../icon-button/README.md).
- A text link action: [Text button](../text-button/README.md).
- A control that opens a menu: [Menu trigger](../../organisms/menu-trigger/README.md), [Pull-down button](../../organisms/pull-down-button/README.md) or [Pop-up button](../../organisms/pop-up-button/README.md). Never use a native dropdown.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | The title, optional glyphs, type and side padding of the button size | No |
| Leading glyph | A Phosphor glyph at `glyphSmall`, 14 points, before the title | Yes |
| Trailing glyph | A Phosphor glyph at `glyphSmall`, 14 points, after the title | Yes |

- The label spacing is `spacing6` between a glyph and the title.
- `TranscriberButtonLabel` stays at actual size on a zoom exempt surface.
- A font set around the button does not reach it. Its `font` parameter names another type.
- A label with no font of its own takes the system face of its control size, resized with the window zoom.
- A caller passes the plain control size. A stepped size would scale that face twice.
- The style draws fill, border, foreground, depth and focus on one outline.

## Variants

### Kind

| Value | Looks like | Use it for |
|---|---|---|
| `primary` | `surfaceSelected` fill, `textPrimary` content, edge depth and the strong edge | The one main action |
| `recording` | `recordingFill` with `onRecordingFill`, lifted depth | A live stop or record action |
| `secondary` | `surfacePrimary` fill, edge depth and border | The next action |
| `raised` | `backgroundRaised` fill, edge depth and border | A raised next action |
| `tinted` | Accent tint with `accentText`, rim depth | A quiet accent action |
| `destructive` | Neutral border and `destructiveText`, red tint on hover and press | A destructive action |
| `destructiveTinted` | Red tint at rest and `destructiveText` | A destructive action with a visible tint |
| `quiet` | No resting chrome, neutral hover and press fill | A low-weight action |

- A `Button(role: .destructive)` maps to `destructive`. It keeps `destructiveTinted` when the caller chose it.

### Shape

| Value | Looks like | Use it for |
|---|---|---|
| `rounded` | `cornerSmall`, 6 points, the default | The default when no shape is passed |
| `capsule` | A pill with half-circle ends | A caller-named capsule |
| `circle` | A circle | A caller-named circle |

## Sizes

| Size | Height | Type | Side padding |
|---|---|---|---|
| `compact` | 22 points | 12 points medium | 8 points |
| `regular` | 28 points | 12 points medium | 10 points |
| `large` | 36 points | 13 points medium | 12 points |

- The label takes the same size for its type and side padding.
- The label's own `size` wins when a caller names one.
- A primary or bordered button with no size keeps the regular 28 point minimum.
- Every button with the compact size takes clicks over 24 points and draws at 22.
- `extendsHitArea` gives a compact recovery action a 28 point hit area without drawing it larger.

## States

| State | What changes |
|---|---|
| Rest | Fill, border or rim and depth of the kind |
| Hover | The fill takes `stateOverlayHover` or the tint step |
| Pressed | The control compresses to 98 percent, the fill takes `stateOverlayPressed` and depth goes flat |
| Focused | `transcriberFocusRing` draws 2 points of `accentText` outside a dark gap after keyboard navigation |
| Open | A trigger stays filled as pressed, flat and uncompressed, with a `borderStrong` edge also for a kind with no resting edge |
| Disabled | The fill takes `surfacePrimary`, the edge a `listBorder` hairline, the label `textTertiary` and depth drops |

- Reduce Motion removes the press compression while colour feedback stays.

## Behaviour

### Depth and press

- `compresses: false` turns off resting depth and compression for flat list rows.

### Hanging over an edge

- `hangs` names the sides where a button without fill or edge stands on a line with its content.
- On those sides its padding, hover fill and click area lie past the layout edge by the side padding of its size.

### Disabled

- The edge lies under the label, so an outline the label draws, such as a chosen segment, stays whole.

## Keyboard and VoiceOver

### Keyboard

- Native `Button` semantics: Space and Return activate and shortcuts keep working.
- The system draws no focus. The style owns the 2 point ring after keyboard navigation, and a mouse click leaves none.
- With `suppressesFocusRing`, no ring draws in any state, including a gallery's forced focus. A surrounding group draws the one ring.

### VoiceOver

- VoiceOver reads the label, announces the button trait and announces the disabled state.
- The glyphs are hidden and the label names the action.
- A busy state is announced by the label that changes, not by a separate icon.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `kind` | `TranscriberButtonStyle.Kind` | - | The button kind the part takes. | stored property, also .transcriber(...) |
| `size` | `TranscriberButtonStyle.Size?` | `nil` | The size step the part takes. | stored property, also .transcriber(...) |
| `shape` | `TranscriberControlShape?` | `nil` | Nil takes the 6 point button corner, at actual size on a zoom exempt surface. | stored property, also .transcriber(...) |
| `bordered` | `Bool?` | - | Defaults to bordered for primary, secondary, raised and destructive kinds. | stored property, also .transcriber(...) |
| `compresses` | `Bool` | `true` | Full-width list rows stay flat, without resting depth, and rely on the pressed fill alone. | stored property, also .transcriber(...) |
| `disabledPlate` | `Bool` | `true` | False draws a disabled control as its bare glyph in `textTertiary`, with no fill and no edge, for a history chevron or another icon beside its working twin. A text button keeps the plate, unless it sits inside a boxed control that is the plate. | stored property, also .transcriber(...) |
| `extendsHitArea` | `Bool` | `false` | True for a compact recovery action in the main window: the hit area becomes as high as a regular control while the drawn size stays. Without it a compact one still takes the hit floor. | stored property, also .transcriber(...) |
| `usesDefaultHeight` | `Bool` | `true` | False lets a caller own the height of a filled or bordered button, such as a segment framed inside its track, instead of keeping the regular 28 point minimum. | stored property, also .transcriber(...) |
| `verticalHitOutset` | `CGFloat` | `0` | Extra click room over and under the drawn control, in plain points, for a control whose neighbours stand too close to grow sideways. | stored property, also .transcriber(...) |
| `suppressesFocusRing` | `Bool` | `false` | True leaves the focus ring to a group that draws one ring for the whole control, so neighbouring segments never draw rings that cross at their divider. | stored property, also .transcriber(...) |
| `hangs` | `Edge.Set` | `[]` | The sides where a button without fill or edge stands on a line with its content. Its padding, hover fill and click area hang over that edge by the side padding of its size. | stored property, also .transcriber(...) |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 28 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `shadow` | `#000000` | Full-strength black for shadow and scrim fills, drawn with the opacity roles. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `opacityLight` | `0.2` | A light plain opacity step. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `onRecordingFill` | `#000000` | Dark ink on a recording fill. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `recordingFill` | `#FF6363` | Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `accentTintPressed` | `0.27` | An accent tint while pressed. |
| `accentTintHover` | `0.21` | An accent tint under the pointer. |
| `accentTintRest` | `0.15` | An accent tint at rest behind a control. |
| `destructiveTintPressed` | `0.16` | A red tint while pressed. |
| `destructiveTintHover` | `0.13` | A red tint under the pointer. |
| `destructiveTintRest` | `0.1` | Red-tint opacities for destructive control rest, hover and pressed states. |
| `stateOverlayPressed` | `0.11` | A neutral overlay over a filled face while pressed. |
| `stateOverlayHover` | `0.06` | Shared neutral hover and pressed feedback steps for button fills, so every kind moves by the same two amounts. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- About screen: `about-view.swift`, through .transcriber(...)
- Activity feed screen: `activity-feed-view.swift`, through .transcriber(...)
- Agent terminal screen: `agent-terminal-screen.swift`, through .transcriber(...)
- Appearance screen: `appearance-view.swift`, through .transcriber(...)
- Calendar screen: `calendar-page-view.swift`, through .transcriber(...)
- Calendar week screen: `calendar-week-view.swift`, through .transcriber(...)
- Chat skills manager screen: `chat-skills-manager-view.swift`
- Components screen: `design-system/components-screen.swift`, through .transcriber(...)
- Diagnostic incident report screen: `diagnostic-incident-report-view.swift`, through .transcriber(...)
- Dictation formatting settings screen: `dictation-formatting-settings-view.swift`
- Dictation row screen: `dictation-row-view.swift`, through .transcriber(...)
- Dictation sound settings screen: `dictation-sound-settings-view.swift`, through .transcriber(...)
- Dictations screen: `dictations-view.swift`, through .transcriber(...)
- Dictionary review screen: `dictionary-review-view.swift`, through .transcriber(...)
- Dictionary screen: `dictionary-view.swift`, through .transcriber(...)
- Dictionary word detail screen: `dictionary-word-detail-view.swift`, through .transcriber(...)
- Failed dictations screen: `failed-dictations-view.swift`, through .transcriber(...)
- Feature tour screen: `feature-tour-view.swift`, through .transcriber(...)
- Folders screen: `folders-page.swift`, through .transcriber(...)
- Granola import screen: `granola-import-view.swift`, through .transcriber(...)
- Insights ranking screen: `insights-ranking-view.swift`, through .transcriber(...)
- Insights screen: `insights-view.swift`, through .transcriber(...)
- Live transcript screen: `live-transcript-view.swift`, through .transcriber(...)
- Local storage usage screen: `local-storage-usage-view.swift`, through .transcriber(...)
- Meeting chat citation screen: `meeting-chat-citation-view.swift`, through .transcriber(...)
- Meeting chat draft screen: `meeting-chat-draft-view.swift`, through .transcriber(...)
- Meeting chat screen: `meeting-chat-view.swift`, through .transcriber(...)
- Meeting detail screen: `meeting-detail-view.swift`, through .transcriber(...)
- Meeting list item screen: `meeting-list-item-view.swift`, through .transcriber(...)
- Meeting media screen: `meeting-media-view.swift`, through .transcriber(...)
- Meeting participants screen: `meeting-participants-view.swift`, through .transcriber(...)
- Meeting recorder screen: `meeting-recorder-view.swift`
- Meeting speaker assignment screen: `meeting-speaker-assignment-view.swift`, through .transcriber(...)
- Meeting split confirmation screen: `meeting-split-confirmation-view.swift`, through .transcriber(...)
- Meeting templates manager screen: `meeting-templates-manager-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`, through .transcriber(...)
- Meeting transcript player screen: `meeting-transcript-player-view.swift`, through .transcriber(...)
- Meeting transcript screen: `meeting-transcript-view.swift`, through .transcriber(...)
- Meetings reading screen: `meetings-reading-view.swift`, through .transcriber(...)
- Meetings screen: `meetings-view.swift`, through .transcriber(...)
- Meetings week screen: `meetings-week-view.swift`, through .transcriber(...)
- Models compare screen: `models-compare-view.swift`, through .transcriber(...)
- Models screen: `models-view.swift`, through .transcriber(...)
- New meeting contact screen: `new-meeting-contact-view.swift`, through .transcriber(...)
- Onboarding screen: `onboarding-view.swift`, through .transcriber(...)
- People screen: `people-view.swift`, through .transcriber(...)
- Person card screen: `person-card-view.swift`, through .transcriber(...)
- Person details screen: `person-details-view.swift`, through .transcriber(...)
- Person voice detail screen: `person-voice-detail-view.swift`, through .transcriber(...)
- Search results screen: `search-results-view.swift`, through .transcriber(...)
- Settings screen: `settings-page.swift`, through .transcriber(...)
- Settings screen: `settings-view.swift`, through .transcriber(...)
- Shortcuts screen: `shortcuts-view.swift`, through .transcriber(...)
- Speaker backfill review screen: `speaker-backfill-review-view.swift`, through .transcriber(...)
- Terminal screen: `terminal-page-view.swift`, through .transcriber(...)
- Transcript cleanup prompts manager screen: `transcript-cleanup-prompts-manager-view.swift`

### Parts

- [Achievement badge](../../organisms/achievement-badge/README.md), [Achievement card](../../organisms/achievement-card/README.md), [Achievement gallery](../../organisms/achievement-gallery/README.md), through .transcriber(...)
- [Action bar](../../organisms/action-bar/README.md)
- [Action item row](../../molecules/action-item-row/README.md), through .transcriber(...)
- [Attachment preview](../../molecules/attachment-preview/README.md), through .transcriber(...)
- [Attachment](../../molecules/attachment/README.md), through .transcriber(...)
- [Block handle](../../molecules/block-handle/README.md), through .transcriber(...)
- [Calendar heatmap](../../organisms/calendar-heatmap/README.md), through .transcriber(...)
- [Call notice](../../organisms/call-notice/README.md)
- [Capture mode switch](../../molecules/capture-mode-switch/README.md), through .transcriber(...)
- [Context rail](../../organisms/context-rail/README.md), through .transcriber(...)
- [Creation actions](../../molecules/creation-actions/README.md), through .transcriber(...)
- [Date field](../../organisms/date-field/README.md), [Calendar](../../organisms/calendar/README.md), through .transcriber(...)
- [Detail pane](../../organisms/detail-pane/README.md)
- [Event card](../../molecules/event-card/README.md)
- [Floating glass button](../floating-glass-button/README.md)
- [Form section header](../../molecules/form-section-header/README.md), [Callout](../../molecules/callout/README.md), [Tag group](../../molecules/tag-group/README.md), [Popover title](../../molecules/popover-title/README.md), [Text area](../../molecules/text-area/README.md), through .transcriber(...)
- [Icon button](../icon-button/README.md), [Icon label](../icon-label/README.md)
- [Meeting now overlay](../../organisms/meeting-now-overlay/README.md), through .transcriber(...)
- [Model uses](../../molecules/model-uses/README.md), through .transcriber(...)
- [Notch instruction](../../organisms/notch-instruction/README.md), through .transcriber(...)
- [Notes toolbar](../../organisms/notes-toolbar/README.md), through .transcriber(...)
- [Notice](../../molecules/notice/README.md)
- [Page actions](../../molecules/page-actions/README.md), through .transcriber(...)
- [Page bar](../../molecules/page-bar/README.md), through .transcriber(...)
- [Pane header](../../molecules/pane-header/README.md), through .transcriber(...)
- [Path bar](../../organisms/path-bar/README.md), through .transcriber(...)
- [Player controls](../../organisms/player-controls/README.md), through .transcriber(...)
- [Pull-down button](../../organisms/pull-down-button/README.md), [Menu trigger](../../organisms/menu-trigger/README.md), [Context menu](../../organisms/context-menu/README.md), [Panel button](../../organisms/panel-button/README.md)
- [Quill answer panel](../../organisms/quill-answer-panel/README.md), through .transcriber(...)
- [Recording bar](../../organisms/recording-bar/README.md)
- [Sample notes preview](../../molecules/sample-notes-preview/README.md), through .transcriber(...)
- [Segmented control](../../molecules/segmented-control/README.md)
- [Selection bubble](../../organisms/selection-bubble/README.md), through .transcriber(...)
- [Selection plate](../../molecules/selection-plate/README.md), [List row](../../molecules/list-row/README.md), through .transcriber(...)
- [Setting control](../../organisms/setting-control/README.md), through .transcriber(...)
- [Sidebar](../../organisms/sidebar/README.md), through .transcriber(...)
- [Source passage](../../molecules/source-passage/README.md), through .transcriber(...)
- [Starting bar](../../molecules/starting-bar/README.md), through .transcriber(...)
- [Stats line](../../molecules/stats-line/README.md), through .transcriber(...)
- [Text button](../text-button/README.md), through .transcriber(...)
- [Time link](../time-link/README.md), through .transcriber(...)
- [Transcript turn](../../molecules/transcript-turn/README.md), through .transcriber(...)
- [Update badge](../update-badge/README.md), through .transcriber(...)

### Other files

- About acknowledgements file: `about-acknowledgements.swift`, through .transcriber(...)
- Activity list components file: `activity-list-components.swift`, through .transcriber(...)
- Activity list layout file: `activity-list-layout.swift`, through .transcriber(...)
- Calendar detail pane file: `calendar-detail-pane.swift`, through .transcriber(...)
- Calendar event editing file: `calendar-event-editing.swift`, through .transcriber(...)
- Calendar integration views file: `calendar-integration-views.swift`, through .transcriber(...)
- Chat answer parts file: `chat-answer-parts.swift`, through .transcriber(...)
- Chat docked column file: `chat-docked-column.swift`, through .transcriber(...)
- Chat note suggestion file: `chat-note-suggestion.swift`, through .transcriber(...)
- Chat popover chrome file: `chat-popover-chrome.swift`, through .transcriber(...)
- Chat settings inspector file: `chat-settings-inspector.swift`, through .transcriber(...)
- Chat source pane file: `chat-source-pane.swift`, through .transcriber(...)
- Compositions file: `overlay-artwork/compositions.swift`, through .transcriber(...)
- Computer use question file: `computer-use-question.swift`, through .transcriber(...)
- Cotypist setup guide controller file: `cotypist-setup-guide-controller.swift`, through .transcriber(...)
- Dictation feed row file: `dictation-feed-row.swift`, through .transcriber(...)
- Dictionary suggestion prompt controller file: `dictionary-suggestion-prompt-controller.swift`
- Floating meeting transcript panel file: `floating-meeting-transcript-panel.swift`, through .transcriber(...)
- Folders panel file: `folders-panel.swift`, through .transcriber(...)
- Global search panel file: `global-search-panel.swift`, through .transcriber(...)
- Identity launch file: `identity-launch.swift`, through .transcriber(...)
- Insights card editing file: `insights-card-editing.swift`, through .transcriber(...)
- Iphone bridge card file: `iphone-bridge-card.swift`, through .transcriber(...)
- Live recording transcript pane file: `live-recording-transcript-pane.swift`, through .transcriber(...)
- Meeting audio cleanup dialog file: `meeting-audio-cleanup-dialog.swift`, through .transcriber(...)
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`, through .transcriber(...)
- Meeting links line file: `meeting-links-line.swift`, through .transcriber(...)
- Meeting notes outline file: `meeting-notes-outline.swift`, through .transcriber(...)
- Meeting screen source picker file: `meeting-screen-source-picker.swift`, through .transcriber(...)
- Meetings list layout file: `meetings-list-layout.swift`, through .transcriber(...)
- Meetings today line file: `meetings-today-line.swift`, through .transcriber(...)
- Mistral connection settings file: `mistral-connection-settings.swift`
- Notch indicator controller file: `notch-indicator-controller.swift`, through .transcriber(...)
- Notch instruction preview file: `notch-instruction-preview.swift`, through .transcriber(...)
- Notes ai suggestions file: `notes-ai-suggestions.swift`, through .transcriber(...)
- Notes block decorations file: `notes-block-decorations.swift`, through .transcriber(...)
- Notes block editor file: `notes-block-editor.swift`, through .transcriber(...)
- Onboarding setup state file: `onboarding-setup-state.swift`
- Paste shortcut control file: `paste-shortcut-control.swift`, through .transcriber(...)
- Recording confirmation file: `recording-confirmation.swift`
- Recording island file: `recording-island.swift`, through .transcriber(...)
- Recording pause button file: `recording-pause-button.swift`, through .transcriber(...)
- Settings section list file: `settings-section-list.swift`, through .transcriber(...)
- Voice test card file: `voice-test-card.swift`, through .transcriber(...)
<!-- component-pages:where-used:end -->

## Notes for engineers

- `TranscriberRevealedButtonStyle(base:isVisible:)` shows a button on hover or keyboard focus only. It hides the drawing at rest and keeps the button for VoiceOver and the keyboard.
- Never rest a revealed button at a nearly clear opacity. It is then still drawn and stays visible to nobody.
- `TranscriberButtonLabel` is the only padded text label for primary and bordered buttons. A bare string label would touch the edge.
- Never add a private `ButtonStyle` in a screen.
