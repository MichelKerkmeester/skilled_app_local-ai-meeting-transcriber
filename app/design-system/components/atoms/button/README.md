# Button

The one primary, secondary, tertiary or destructive action control of the app.

![Button gallery](buttons.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberButtonStyle` |
| Code | [`button-style.swift`](../../../../native/sources/native-app/design-system/atoms/button-style.swift) |
| Based on | [Untitled UI buttons](https://www.untitledui.com/react/components/buttons), with React Aria Button |
| Made for this app | Solid gray main button (owner). 22, 28 and 36 points for dense rows. Recording and positive kinds for a running meeting. |

## When to use it

### Use it for

- The one main action of a surface, with `primary`.
- The next actions, with `secondary`.
- A tertiary action without fill or edge, with `quiet`.
- A live stop or record action, only with `recording`.
- The one answer that keeps what was made, such as Save & Process, with `positive`.
- A destructive action, with `destructive` or `role: .destructive`.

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
| `primary` | Solid `surfaceMark` gray, `textPrimary` content, a `surfaceBorder` edge and a light top line | The one main action of a place |
| `recording` | `recordingFill` with `onRecordingFill`, lifted depth | A live stop or record action |
| `positive` | `successText` words on a `success` tint at `statusFill`, with a `success` edge at `statusBorder` | The one answer in a question that keeps what was made |
| `secondary` | `backgroundRaised` fill with a `surfaceBorder` edge, one tone up under the pointer | The next action |
| `destructive` | `destructiveText` with a red edge and a red tint on hover and press | A destructive action |
| `quiet` | The tertiary button: no resting fill or edge, a neutral hover and press fill | A low-weight action |

- A `Button(role: .destructive)` maps to `destructive`.
- No button is white.

### Shape

| Value | Looks like | Use it for |
|---|---|---|
| `rounded` | `cornerButton`, 8 points, the default | The default when no shape is passed |
| `capsule` | A pill with half-circle ends | A caller-named capsule |
| `circle` | A circle | A caller-named circle |
| `joined` | Only the outer corners of its group are round | A button inside a joined bar |

## Sizes

| Size | Height | Type | Side padding |
|---|---|---|---|
| `compact` | 22 points | 13 points semibold | 8 points |
| `regular` | 28 points | 13 points semibold | 12 points |
| `large` | 36 points | 13 points semibold | 14 points |

- The label takes the same size for its type and side padding.
- The label's own `size` wins when a caller names one.
- A primary or bordered button with no size keeps the regular 28 point minimum.
- Every button with the compact size takes clicks over 24 points and draws at 22.
- `extendsHitArea` gives a compact recovery action a 28 point hit area without drawing it larger.
- `clickOutset` adds click room on every side, half the gap to a neighbour choice.

## States

| State | What changes |
|---|---|
| Rest | Fill, edge and depth of the kind |
| Hover | The fill takes `stateOverlayHover` or the tone or tint step of its kind |
| Pressed | The control compresses to 98 percent, the fill takes `stateOverlayPressed` and depth goes flat |
| Focused | `transcriberFocusRing` draws 2 points of `accentText` outside a dark gap after keyboard navigation |
| Open | A trigger stays filled as pressed, flat and uncompressed, with a `borderStrong` edge also for a kind with no resting edge |
| Loading | A spinner stands in place of the label, the width stays and the button takes no click |
| Disabled | The whole button fades to `disabledGraphic` and keeps the face of its kind |

- Reduce Motion removes the press compression while colour feedback stays.

## Behaviour

### Depth and press

- `compresses: false` turns off resting depth and compression for flat list rows.

### Hanging over an edge

- `hangs` names the sides where a button without fill or edge stands on a line with its content.
- On those sides its padding, hover fill and click area lie past the layout edge by the side padding of its size.
- It is one property of the button, so no page nudges a button by hand.

### Disabled

- `disabledPlate: false` draws no fill and no edge, for an icon beside its working twin.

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
<details>
<summary><b>All 13 properties</b></summary>

| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `kind` | `TranscriberButtonStyle.Kind` | - | The button kind the part takes. | stored property, also .transcriber(...) |
| `size` | `TranscriberButtonStyle.Size?` | `nil` | The size step the part takes. | stored property, also .transcriber(...) |
| `shape` | `TranscriberControlShape?` | `nil` | Nil takes the 6 point button corner, at actual size on a zoom exempt surface. | stored property, also .transcriber(...) |
| `bordered` | `Bool?` | - | Defaults to bordered for primary, positive, secondary, raised and destructive kinds. | stored property, also .transcriber(...) |
| `compresses` | `Bool` | `true` | Full-width list rows stay flat, without resting depth, and rely on the pressed fill alone. | stored property, also .transcriber(...) |
| `disabledPlate` | `Bool` | `true` | False draws a disabled control with no fill and no edge, faded, for a history chevron or another icon beside its working twin. A text button keeps its face, unless it sits inside a boxed control that is the face. | stored property, also .transcriber(...) |
| `extendsHitArea` | `Bool` | `false` | True for a compact recovery action in the main window: the hit area becomes as high as a regular control while the drawn size stays. Without it a compact one still takes the hit floor. | stored property, also .transcriber(...) |
| `usesDefaultHeight` | `Bool` | `true` | False lets a caller own the height of a filled or bordered button, such as a segment framed inside its track, instead of keeping the regular 28 point minimum. | stored property, also .transcriber(...) |
| `verticalHitOutset` | `CGFloat` | `0` | Extra click room over and under the drawn control, in plain points, for a control whose neighbours stand too close to grow sideways. | stored property, also .transcriber(...) |
| `suppressesFocusRing` | `Bool` | `false` | True leaves the focus ring to a group that draws one ring for the whole control, so neighbouring segments never draw rings that cross at their divider. | stored property, also .transcriber(...) |
| `hangs` | `Edge.Set` | `[]` | The sides where a button without fill or edge stands on a line with its content. Its padding, hover fill and click area hang over that edge by the side padding of its size. | stored property, also .transcriber(...) |
| `isLoading` | `Bool` | `false` | True draws a spinner in place of the label and keeps the width, so nothing moves while the action runs. The button takes no click meanwhile. | stored property, also .transcriber(...) |
| `clickOutset` | `CGFloat` | `0` | Extra click room on every side in plain points, half the gap to a neighbour choice. | stored property, also .transcriber(...) |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 25 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `cornerButton` | `8 px` | The corner of a button and a button with an icon. |
| `shadow` | `#000000` | Full-strength black for shadow and scrim fills, drawn with the opacity roles. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
| `onRecordingFill` | `#000000` | Dark ink on a recording fill. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `recording` | `#FF6363` | Live state, recording dots, waveforms and badges. |
| `statusBorder` | `0.3` | The edge strength of every status surface. |
| `success` | `#59D499` | A finished, connected or installed state and a switch that is on. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `recordingFill` | `#FF6363` | Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads. |
| `statusFill` | `0.12` | The tint and the edge of every status surface: a badge, a notice or a status note. One strength for all of them, so the hue alone says how much a message matters. `TranscriberStatusTone` pairs them with the hue and its ink. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `destructiveTintPressed` | `0.16` | A red tint while pressed. |
| `destructiveTintHover` | `0.13` | A red tint under the pointer. |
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
- Calendar screen column screen: `calendar-screen-column-view.swift`, through .transcriber(...)
- Calendar screen grid screen: `calendar-screen-grid-view.swift`, through .transcriber(...)
- Calendar screen panel screen: `calendar-screen-panel-view.swift`, through .transcriber(...)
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
- Import meetings screen: `import-meetings-view.swift`, through .transcriber(...)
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
- [Context rail](../../organisms/context-rail/README.md), through .transcriber(...)
- [Creation actions](../../molecules/creation-actions/README.md), through .transcriber(...)
- [Date field](../../organisms/date-field/README.md), [Calendar](../../organisms/calendar/README.md), through .transcriber(...)
- [Detail pane](../../organisms/detail-pane/README.md)
- [Drop area](../../molecules/drop-area/README.md), through .transcriber(...)
- [Event card](../../molecules/event-card/README.md)
- [Floating glass button](../floating-glass-button/README.md)
- [Form section header](../../molecules/form-section-header/README.md), [Callout](../../molecules/callout/README.md), [Tag group](../../molecules/tag-group/README.md), [Popover title](../../molecules/popover-title/README.md), [Text area](../../molecules/text-area/README.md), through .transcriber(...)
- [Icon button](../icon-button/README.md), [Icon label](../icon-label/README.md)
- [Meeting now overlay](../../organisms/meeting-now-overlay/README.md), through .transcriber(...)
- [Model uses](../../molecules/model-uses/README.md), through .transcriber(...)
- [Month grid](../../organisms/month-grid/README.md), through .transcriber(...)
- [Notch instruction](../../organisms/notch-instruction/README.md), through .transcriber(...)
- [Notes toolbar](../../organisms/notes-toolbar/README.md), through .transcriber(...)
- [Notice](../../molecules/notice/README.md)
- [Page actions](../../molecules/page-actions/README.md), through .transcriber(...)
- [Page bar](../../molecules/page-bar/README.md), through .transcriber(...)
- [Pane header](../../molecules/pane-header/README.md), through .transcriber(...)
- [Path bar](../../organisms/path-bar/README.md), through .transcriber(...)
- [Player controls](../../organisms/player-controls/README.md), through .transcriber(...)
- [Pull-down button](../../organisms/pull-down-button/README.md), [Menu trigger](../../organisms/menu-trigger/README.md), [Context menu](../../organisms/context-menu/README.md), [Panel button](../../organisms/panel-button/README.md)
- [Recording bar](../../organisms/recording-bar/README.md)
- [Sample notes preview](../../molecules/sample-notes-preview/README.md), through .transcriber(...)
- [Segmented control](../../molecules/segmented-control/README.md), through .transcriber(...)
- [Selection bubble](../../organisms/selection-bubble/README.md), through .transcriber(...)
- [Selection plate](../../molecules/selection-plate/README.md), [List row](../../molecules/list-row/README.md), through .transcriber(...)
- [Setting control](../../organisms/setting-control/README.md), through .transcriber(...)
- [Source passage](../../molecules/source-passage/README.md), through .transcriber(...)
- [Starting bar](../../molecules/starting-bar/README.md), through .transcriber(...)
- [Stats line](../../molecules/stats-line/README.md), through .transcriber(...)
- [Text button](../text-button/README.md), through .transcriber(...)
- [Time link](../time-link/README.md), through .transcriber(...)
- [Transcript turn](../../molecules/transcript-turn/README.md), through .transcriber(...)
- [Update badge](../update-badge/README.md), through .transcriber(...)

### Other files

- About acknowledgements file: `about-acknowledgements.swift`, through .transcriber(...)
- Calendar detail pane file: `calendar-detail-pane.swift`, through .transcriber(...)
- Calendar event editing file: `calendar-event-editing.swift`, through .transcriber(...)
- Calendar integration views file: `calendar-integration-views.swift`, through .transcriber(...)
- Calendar screen event form file: `calendar-screen-event-form.swift`, through .transcriber(...)
- Calendar screen guest field file: `calendar-screen-guest-field.swift`, through .transcriber(...)
- Calendar screen head file: `calendar-screen-head.swift`, through .transcriber(...)
- Calendar screen question card file: `calendar-screen-question-card.swift`
- Chat answer parts file: `chat-answer-parts.swift`, through .transcriber(...)
- Chat docked column file: `chat-docked-column.swift`, through .transcriber(...)
- Chat note suggestion file: `chat-note-suggestion.swift`, through .transcriber(...)
- Chat popover chrome file: `chat-popover-chrome.swift`, through .transcriber(...)
- Chat settings inspector file: `chat-settings-inspector.swift`, through .transcriber(...)
- Chat source pane file: `chat-source-pane.swift`, through .transcriber(...)
- Compositions file: `overlay-artwork/compositions.swift`, through .transcriber(...)
- Computer use question file: `computer-use-question.swift`, through .transcriber(...)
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
