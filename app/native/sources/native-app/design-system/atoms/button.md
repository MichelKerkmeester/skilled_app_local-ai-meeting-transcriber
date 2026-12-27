# Button

The one filled, tinted, bordered or quiet action control. Tier 1, a single component. Follows Untitled UI's Button (`base/buttons`) for its variant and size ladder and React Aria's Button for the native button contract.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `kind` | `TranscriberButtonStyle.Kind` | - | The button kind the part takes. | stored property, also .transcriber(...) |
| `size` | `TranscriberButtonStyle.Size?` | `nil` | The size step the part takes. | stored property, also .transcriber(...) |
| `shape` | `TranscriberControlShape?` | `nil` | Nil takes the 6 point button corner, at actual size on a zoom exempt surface. | stored property, also .transcriber(...) |
| `bordered` | `Bool?` | - | Defaults to bordered for secondary, raised and destructive kinds. | stored property, also .transcriber(...) |
| `compresses` | `Bool` | `true` | Full-width list rows stay flat, without resting depth, and rely on the pressed fill alone. | stored property, also .transcriber(...) |
| `disabledPlate` | `Bool` | `true` | False draws a disabled control as its bare glyph in `textTertiary`, with no fill and no edge, for a history chevron or another icon beside its working twin. A text button keeps the plate, unless it sits inside a boxed control that is the plate. | stored property, also .transcriber(...) |
| `extendsHitArea` | `Bool` | `false` | True for a compact recovery action in the main window: the hit area becomes as high as a regular control while the drawn size stays. Without it a compact one still takes the hit floor. | stored property, also .transcriber(...) |
| `usesDefaultHeight` | `Bool` | `true` | False lets a caller own the height of a filled or bordered button, such as a segment framed inside its track, instead of keeping the regular 28 point minimum. | stored property, also .transcriber(...) |
| `verticalHitOutset` | `CGFloat` | `0` | Extra click room over and under the drawn control, in plain points, for a control whose neighbours stand too close to grow sideways. | stored property, also .transcriber(...) |
| `suppressesFocusRing` | `Bool` | `false` | True leaves the focus ring to a group that draws one ring for the whole control, so neighbouring segments never draw rings that cross at their divider. | stored property, also .transcriber(...) |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, `label`, with an optional leading icon inside it. The leading icon is a Phosphor glyph at `glyphSmall` inside the label. `TranscriberButtonLabel` is the one padded text label: the title, an optional trailing glyph, the type and side padding of its button style's size, at actual size on a zoom exempt surface. A font set around the button does not reach it, and `font` names another type. Any other label with no font of its own takes the system face of its control size, resized with the window zoom. A caller passes the plain control size, since a size already stepped with the zoom would scale that face twice. The style draws the fill, border, foreground, resting depth, hover overlay, pressed compression, keyboard focus ring and disabled treatment. The type is 12 medium at the compact and regular sizes and 13 medium at the large one. The shape is `rounded` at `cornerSmall`, 6 points, `capsule` or `circle` through `TranscriberControlShape`. The fill, the depth lines, the edge and the focus ring all follow that one outline.

**Variants and sizes.** Four axes: `kind`, `shape`, `state` and `size`. `kind` has eight values: `primary` (accent fill, `onAccent` content, lifted depth), `recording` (`recordingFill` with dark ink, the one live hue), `secondary` (`surfacePrimary` fill with edge depth), `raised` (`backgroundRaised` fill with edge depth), `tinted` (accent tint with `accentText`), `destructive` (neutral border and `destructiveText`, red tint on hover), `destructiveTinted` (red tint at rest), and `quiet` (no resting chrome, hover and press add a neutral fill). `shape` is `rounded`, `capsule` or `circle`. An optional `size` sets the minimum height from the scale: `compact` 22, `regular` 28 and `large` 36 points, the values of `TranscriberControlSize`. `TranscriberButtonLabel` takes the same size for its type and side padding, 10 points at the regular one and 8 at the compact one. Its own `size` wins when a caller names one. Every button that names the compact size takes clicks over 24 points (the hit floor) and draws at 22. `extendsHitArea` gives a compact recovery action a 28 point hit area without drawing it larger. `bordered` overrides the default border and `compresses` turns off resting depth for flat list rows. A `Button(role: .destructive)` maps to the destructive kind unless the caller already chose a destructive kind.

**States.** Rest, hover, pressed, focused and disabled. Hover and press shade the fill and owned overlays. Press compresses the drawn control to 98 percent, which Reduce Motion removes while colour feedback stays. A button that opens a menu or panel stays open while that shows: it is filled as a pressed one, flat, with a `borderStrong` edge, also for a kind with no resting edge, and it does not compress. Keyboard navigation draws the shared `transcriberFocusRing`, two points of `accentText` outside a dark gap, and a mouse click never leaves one behind. `suppressesFocusRing: true` leaves the focus ring to a surrounding group, so neighbouring segments never draw crossing rings. Disabled dims the foreground and drops depth. A disabled text button keeps the `surfacePrimary` plate and its edge, and the edge lies under the label, so an outline the label draws, such as the one of a chosen segment, stays whole. `disabledPlate: false` draws a disabled control as its bare label in `textTertiary`, for a history chevron beside its working twin. Depth shows at rest and hover only.

## Tokens

<!-- component-pages:tokens:start -->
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
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `onRecordingFill` | `#000000` | Dark ink on a recording fill. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `accentStateShade` | `#454647` | Hover and pressed shading over an accent fill. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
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
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Native `Button` semantics, so Space and Return activate, shortcuts keep working and VoiceOver reads the label. VoiceOver also announces the button trait and, while the button is disabled, that state. The icon is hidden and the label names the action. Focus is never drawn by the system, the style owns the two point ring, and the shared focus modality shows it only after keyboard navigation moved focus. A busy state is announced by the label that changes, not by a separate icon.

**Usage.**

- Use `primary` for the one main action of a surface and `secondary` or `raised` for the next actions.
- Use `recording` only for a live stop or record action.
- Use `destructive` or `destructiveTinted` for a destructive action, or pass `role: .destructive`.
- Use `TranscriberIconButtonStyle` for an icon-only action and `TranscriberTextButton` for a text link action.
- Use `TranscriberRevealedButtonStyle(base:isVisible:)` for a button that shows on hover or keyboard focus only. It hides the drawing at rest and keeps the button for VoiceOver and the keyboard. Never rest such a button at a nearly clear opacity, because it is then still drawn.
- Never pass a bare string label to a filled or bordered button, because its text would touch the edge. Use `TranscriberButtonLabel`.
- Never add a private `ButtonStyle` in a screen.
- Use `TranscriberMenuButton` or `TranscriberPopUpButton` for a control that opens a menu, never a native dropdown.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/about-acknowledgements.swift`: About acknowledgements file, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/about-view.swift`: About screen, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/activity-feed-view.swift`: Activity feed screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/activity-list-components.swift`: Activity list components file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/activity-list-layout.swift`: Activity list layout file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/agent-terminal-screen.swift`: Agent terminal screen, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/appearance-view.swift`: Appearance screen, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/calendar-detail-pane.swift`: Calendar detail pane file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/calendar-event-editing.swift`: Calendar event editing file, through .transcriber(...), 12 mentions.
- `app/native/sources/native-app/calendar-integration-views.swift`: Calendar integration views file, through .transcriber(...), 12 mentions.
- `app/native/sources/native-app/calendar-month-view.swift`: Calendar month screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, through .transcriber(...), 8 mentions.
- `app/native/sources/native-app/calendar-week-view.swift`: Calendar week screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/chat-answer-parts.swift`: Chat answer parts file, through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/chat-docked-column.swift`: Chat docked column file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/chat-note-suggestion.swift`: Chat note suggestion file, through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/chat-popover-chrome.swift`: Chat popover chrome file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/chat-settings-inspector.swift`: Chat settings inspector file, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/chat-skills-manager-view.swift`: Chat skills manager screen, 2 mentions.
- `app/native/sources/native-app/chat-source-pane.swift`: Chat source pane file, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/computer-use-question.swift`: Computer use question file, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/cotypist-setup-guide-controller.swift`: Cotypist setup guide controller file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/atoms/floating-glass-button-style.swift`: Floating glass button (design-system/atoms/floating-glass-button.md), 1 mention.
- `app/native/sources/native-app/design-system/atoms/icon-button.swift`: Icon button, Icon label (design-system/atoms/icon-button.md, design-system/atoms/icon-label.md), 2 mentions.
- `app/native/sources/native-app/design-system/atoms/text-button.swift`: Text button (design-system/atoms/text-button.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/atoms/time-link.swift`: Time link (design-system/atoms/time-link.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/atoms/update-badge.swift`: Update badge (design-system/atoms/update-badge.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/design-system/molecules/action-item-row.swift`: Action item row (design-system/molecules/action-item-row.md), through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/design-system/molecules/attachment-preview.swift`: Attachment preview (design-system/molecules/attachment-preview.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/attachment.swift`: Attachment (design-system/molecules/attachment.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/block-handle.swift`: Block handle (design-system/molecules/block-handle.md), through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/capture-mode-switch.swift`: Capture mode switch (design-system/molecules/capture-mode-switch.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/creation-actions.swift`: Creation actions (design-system/molecules/creation-actions.md), through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/event-card.swift`: Event card (design-system/molecules/event-card.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/form-parts.swift`: Form section header, Callout, Tag group, Popover title, Text area (design-system/molecules/form-section-header.md, design-system/molecules/callout.md, design-system/molecules/tag-group.md, design-system/molecules/popover-title.md, design-system/molecules/text-area.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/list-row.swift`: Selection plate, List row (design-system/molecules/selection-plate.md, design-system/molecules/list-row.md), through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/model-use-list.swift`: Model uses (design-system/molecules/model-uses.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/notice.swift`: Notice (design-system/molecules/notice.md), through .transcriber(...), 5 mentions.
- `app/native/sources/native-app/design-system/molecules/page-actions.swift`: Page actions (design-system/molecules/page-actions.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/page-bar.swift`: Page bar (design-system/molecules/page-bar.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/pane-header.swift`: Pane header (design-system/molecules/pane-header.md), through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/sample-notes-preview.swift`: Sample notes preview (design-system/molecules/sample-notes-preview.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/segmented-control.swift`: Segmented control (design-system/molecules/segmented-control.md), 9 mentions.
- `app/native/sources/native-app/design-system/molecules/source-passage.swift`: Source passage (design-system/molecules/source-passage.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/starting-bar.swift`: Starting bar (design-system/molecules/starting-bar.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/stats-line.swift`: Stats line (design-system/molecules/stats-line.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/molecules/transcript-turn.swift`: Transcript turn (design-system/molecules/transcript-turn.md), through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/achievement-card.swift`: Achievement badge, Achievement card, Achievement gallery (design-system/organisms/achievement-badge.md, design-system/organisms/achievement-card.md, design-system/organisms/achievement-gallery.md), through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/design-system/organisms/action-bar.swift`: Action bar (design-system/organisms/action-bar.md), 11 mentions.
- `app/native/sources/native-app/design-system/organisms/calendar-heatmap.swift`: Calendar heatmap (design-system/organisms/calendar-heatmap.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/organisms/call-notice.swift`: Call notice (design-system/organisms/call-notice.md), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/context-rail.swift`: Context rail (design-system/organisms/context-rail.md), through .transcriber(...), 5 mentions.
- `app/native/sources/native-app/design-system/organisms/date-field.swift`: Date field, Calendar (design-system/organisms/date-field.md, design-system/organisms/calendar.md), through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/detail-pane.swift`: Detail pane (design-system/organisms/detail-pane.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/item-context-menu.swift`: Pull-down button, Menu trigger, Context menu, Panel button (design-system/organisms/pull-down-button.md, design-system/organisms/menu-trigger.md, design-system/organisms/context-menu.md, design-system/organisms/panel-button.md), 5 mentions.
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/notch-instruction.swift`: Notch instruction (design-system/organisms/notch-instruction.md), through .transcriber(...), 5 mentions.
- `app/native/sources/native-app/design-system/organisms/notes-toolbar.swift`: Notes toolbar (design-system/organisms/notes-toolbar.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/organisms/path-bar.swift`: Path bar (design-system/organisms/path-bar.md), through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/player-controls.swift`: Player controls (design-system/organisms/player-controls.md), through .transcriber(...), 1 mention.
- `app/native/sources/native-app/design-system/organisms/quill-answer-panel.swift`: Quill answer panel (design-system/organisms/quill-answer-panel.md), through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/design-system/organisms/recording-bar.swift`: Recording bar (design-system/organisms/recording-bar.md), 5 mentions.
- `app/native/sources/native-app/design-system/organisms/selection-bubble.swift`: Selection bubble (design-system/organisms/selection-bubble.md), through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/design-system/organisms/setting-control.swift`: Setting control (design-system/organisms/setting-control.md), through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/sidebar-view.swift`: Sidebar (design-system/organisms/sidebar.md), through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/diagnostic-incident-report-view.swift`: Diagnostic incident report screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/dictation-feed-row.swift`: Dictation feed row file, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/dictation-formatting-settings-view.swift`: Dictation formatting settings screen, 6 mentions.
- `app/native/sources/native-app/dictation-row-view.swift`: Dictation row screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/dictation-sound-settings-view.swift`: Dictation sound settings screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/dictations-view.swift`: Dictations screen, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/dictionary-review-view.swift`: Dictionary review screen, through .transcriber(...), 9 mentions.
- `app/native/sources/native-app/dictionary-suggestion-prompt-controller.swift`: Dictionary suggestion prompt controller file, 2 mentions.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, through .transcriber(...), 7 mentions.
- `app/native/sources/native-app/dictionary-word-detail-view.swift`: Dictionary word detail screen, through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/failed-dictations-view.swift`: Failed dictations screen, through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/feature-tour-view.swift`: Feature tour screen, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/floating-meeting-transcript-panel.swift`: Floating meeting transcript panel file, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/folders-page.swift`: Folders screen, through .transcriber(...), 5 mentions.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/granola-import-view.swift`: Granola import screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/identity-launch.swift`: Identity launch file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/insights-card-editing.swift`: Insights card editing file, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, through .transcriber(...), 8 mentions.
- `app/native/sources/native-app/iphone-bridge-card.swift`: Iphone bridge card file, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/live-recording-transcript-pane.swift`: Live recording transcript pane file, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/live-transcript-view.swift`: Live transcript screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/local-storage-usage-view.swift`: Local storage usage screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/meeting-audio-cleanup-dialog.swift`: Meeting audio cleanup dialog file, through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/meeting-chat-citation-view.swift`: Meeting chat citation screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/meeting-chat-draft-view.swift`: Meeting chat draft screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/meeting-chat-scope-picker.swift`: Meeting chat scope picker file, through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/meeting-links-line.swift`: Meeting links line file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/meeting-list-item-view.swift`: Meeting list item screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/meeting-media-view.swift`: Meeting media screen, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/meeting-notes-outline.swift`: Meeting notes outline file, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/meeting-participants-view.swift`: Meeting participants screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/meeting-recorder-view.swift`: Meeting recorder screen, 2 mentions.
- `app/native/sources/native-app/meeting-screen-source-picker.swift`: Meeting screen source picker file, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/meeting-speaker-assignment-view.swift`: Meeting speaker assignment screen, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/meeting-split-confirmation-view.swift`: Meeting split confirmation screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/meeting-templates-blocks-view.swift`: Meeting templates blocks screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/meeting-templates-manager-view.swift`: Meeting templates manager screen, 6 mentions.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, through .transcriber(...), 10 mentions.
- `app/native/sources/native-app/meeting-transcript-player-view.swift`: Meeting transcript player screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/meeting-transcript-view.swift`: Meeting transcript screen, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/meetings-list-layout.swift`: Meetings list layout file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/meetings-reading-view.swift`: Meetings reading screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/meetings-today-line.swift`: Meetings today line file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, through .transcriber(...), 7 mentions.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, through .transcriber(...), 7 mentions.
- `app/native/sources/native-app/mistral-connection-settings.swift`: Mistral connection settings file, 3 mentions.
- `app/native/sources/native-app/models-compare-view.swift`: Models compare screen, through .transcriber(...), 8 mentions.
- `app/native/sources/native-app/models-view.swift`: Models screen, through .transcriber(...), 14 mentions.
- `app/native/sources/native-app/new-meeting-contact-view.swift`: New meeting contact screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/notch-indicator-controller.swift`: Notch indicator controller file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/notch-instruction-preview.swift`: Notch instruction preview file, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/notes-ai-suggestions.swift`: Notes ai suggestions file, through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/notes-block-decorations.swift`: Notes block decorations file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, through .transcriber(...), 5 mentions.
- `app/native/sources/native-app/onboarding-setup-state.swift`: Onboarding setup state file, 1 mention.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, through .transcriber(...), 12 mentions.
- `app/native/sources/native-app/overlay-artwork/compositions.swift`: Compositions file, through .transcriber(...), 3 mentions.
- `app/native/sources/native-app/paste-shortcut-control.swift`: Paste shortcut control file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/people-view.swift`: People screen, through .transcriber(...), 8 mentions.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/person-details-view.swift`: Person details screen, through .transcriber(...), 4 mentions.
- `app/native/sources/native-app/person-voice-detail-view.swift`: Person voice detail screen, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/recording-confirmation.swift`: Recording confirmation file, 2 mentions.
- `app/native/sources/native-app/recording-island.swift`: Recording island file, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/recording-pause-button.swift`: Recording pause button file, through .transcriber(...), 1 mention.
- `app/native/sources/native-app/search-results-view.swift`: Search results screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, through .transcriber(...), 5 mentions.
- `app/native/sources/native-app/settings-section-list.swift`: Settings section list file, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, through .transcriber(...), 14 mentions.
- `app/native/sources/native-app/shortcuts-view.swift`: Shortcuts screen, through .transcriber(...), 6 mentions.
- `app/native/sources/native-app/speaker-backfill-review-view.swift`: Speaker backfill review screen, through .transcriber(...), 8 mentions.
- `app/native/sources/native-app/terminal-page-view.swift`: Terminal screen, through .transcriber(...), 2 mentions.
- `app/native/sources/native-app/transcript-cleanup-prompts-manager-view.swift`: Transcript cleanup prompts manager screen, 7 mentions.
- `app/native/sources/native-app/voice-test-card.swift`: Voice test card file, through .transcriber(...), 4 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Button gallery](../../../../../assets/screenshots/components/dark/buttons.png)

Swift: `TranscriberButtonStyle(kind:size:shape:bordered:compresses:disabledPlate:extendsHitArea:usesDefaultHeight:verticalHitOutset:suppressesFocusRing:)`, `.transcriber(_:size:shape:bordered:compresses:disabledPlate:extendsHitArea:usesDefaultHeight:verticalHitOutset:suppressesFocusRing:)` and `TranscriberButtonLabel(_:size:leading:trailing:font:)` in `design-system/atoms/button-style.swift`.

## Source

- [`button-style.swift`](button-style.swift)
