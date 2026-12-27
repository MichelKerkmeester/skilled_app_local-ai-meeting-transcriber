# Notice

One notice model for the four in-window notices and the action-bar toast. Tier 1, a single component. Follows Untitled UI's Alert and Toast primitives, translated into the Raycast surface roles.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `style` | `TranscriberNotice.Style` | `.info` | The style step the part takes. | stored property |
| `presentation` | `TranscriberNotice.Presentation` | `.panel` | The presentation form the notice takes. | stored property |
| `title` | `String?` | `nil` | The title shown. | stored property |
| `message` | `String` | - | The message words shown. | stored property |
| `detail` | `String?` | `nil` | The detail words under the main words. | stored property |
| `statusRows` | `[ProgressStatusRow]` | `[]` | The progress rows the notice lists. | stored property |
| `symbol` | `String?` | `nil` | The glyph the part draws. | stored property |
| `glyph` | `TranscriberPhosphorName?` | `nil` | A mark other than the style's own, for a panel or outcome card that keeps its style's inks and needs a warning's shape. | stored property |
| `actionTitle` | `String?` | `nil` | The title of the notice action button. | stored property |
| `actionIsEnabled` | `Bool` | `true` | Whether the notice action can run. | stored property |
| `action` | `(() -> Void)?` | `nil` | Called when the action runs. | stored property |
| `secondaryActionTitle` | `String?` | `nil` | A second way on, for a failure or warning panel. Both buttons then stand under the text. | stored property |
| `secondaryAction` | `(() -> Void)?` | `nil` | Called when the secondary action runs. | stored property |
| `dismissHelp` | `String?` | `nil` | The help words for the dismiss button. | stored property |
| `onDismiss` | `(() -> Void)?` | `nil` | Called when the part is dismissed. | stored property |
| `help` | `String?` | `nil` | The help words the part carries, when it stands. | stored property |
| `titleTakesInk` | `Bool` | `false` | True turns a panel's inks around: the title names the fault in the tone's ink and the message, which says what to do, reads in the primary ink. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** A style, an optional title, a message, an optional detail line and optional actions. The blocker style draws a raised 472 point card with a leading status glyph, a semibold title, a secondary message and an optional primary action. Every panel takes one layout: a 14 point glyph on the first text line, an inset of 12, the panel corner of 12, a `captionSemibold` title over a `caption` message and one action at the right end of the first line, on its first baseline, before any close button. The close mark stands on the middle of the first line, where the glyph stands, and does not add to the card's height. The words wrap before the button moves. It goes under them only where the words would have less than 200 points. The panel draws a `detail` line under the message, with or without an action. The banner stands its spinner and Cancel on the first line too, and so do the glyph and button of the blocker and the glyph, button and close mark of the outcome and the spinner and button of the progress banner. Only ink, tint and border differ by style, through `TranscriberStatusTone`: info with the info glyph, success with the check circle, warning and failure with the warning glyph. The progress panel is neutral and draws the small spinner. The `neutral` style takes no tone: its raised fill, `surfaceBorder` edge, primary title and secondary message ask a question without a hue. `symbol` replaces the glyph only in `panel` and `bar`. `glyph` swaps the mark only in `panel` and `outcome` while the style keeps its inks, such as the warning triangle of a read that failed without losing anything. The progress banner draws a small progress indicator, a semibold title, a detail line, an optional trailing action, a hairline divider and `ProgressStatusRow` status rows, all inside the raised card chrome at the panel corner of 12. The bar style draws one line with an optional leading glyph, an inline title in primary ink, an optional secondary action and an optional close button. The outcome style draws the raised result card a page shows over its list after a move or a reorder, at the panel corner of 12: a leading glyph, a semibold title in primary ink, a message, one trailing secondary button and a close button. Its glyph and message take the ink of the style's `TranscriberStatusTone`: failure the warning glyph in `destructiveText`, warning the warning glyph in `warningText` and success the check circle in `successText`. Info, neutral and progress draw the info glyph in `textPrimary` over a secondary message.

**Variants and sizes.** One axis, `style`, with `info`, `success`, `failure`, `warning`, `progress` and `neutral`. `presentation` picks `panel`, `bar`, `banner`, `outcome`, `toast`, `progressBanner`, `blocker` or `compact`. `detail` is drawn only by `panel` and `progressBanner`. The panel adds it below `message`. The progress banner draws `detail ?? message` in place of `message` rather than adding a secondary line. `statusRows` adds the `ProgressStatusRow` rows of the progress banner. `actionTitle` and `action` add one action, including a trailing Retry on failure, warning and progress panels, the outlined Remove line repair on a layout error, Back to meetings on the progress banner and the blocker's one primary recovery action, `secondaryActionTitle` and `secondaryAction` add a second way on to a failure or warning panel, and both buttons then stand in a row under the text. `onDismiss` adds the close button only in `panel`, `bar` and `outcome`, and `dismissHelp` names it. `symbol` overrides the leading glyph only in `panel` and `bar`. `glyph` overrides it only in `panel` and `outcome`. `info`, `success`, `failure` and `warning` take the fill and the edge of their `TranscriberStatusTone`, so no hue looks heavier than another. There is one text size per presentation from the type ramp.

**States.** Rest only. An enabled or disabled action follows the shared secondary button style. A progress notice is moving by nature and is announced as a status. A blocker or failure card keeps its recovery action visible until the person leaves the surface. The whole family draws its action at one size, 28 high with 12 medium: the panel, bar, banner, outcome, blocker and progress banner alike. The toast's action is a text link. The compact notice takes its tint and edge from the shared tones, and the progress banner draws the shared 6 point progress bar. On a zoom exempt surface the whole panel, its action and its Dismiss keep actual size. `titleTakesInk` applies only to `panel`. It gives the title the tone ink and the message `textPrimary`, for an error that names a fault and then the way out.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `TranscriberNoticeMetrics.panelWordsMinimum` | `200` | The narrowest the words of a panel may stand beside its button, in points at 100 percent. |
| `captionSemibold` | `fontSize 12 px, fontWeight 600` | The captionSemibold type role at 12 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `accentText` | `#E6E6E6` | Link, sort and selected-item text and meaningful icons on neutral surfaces and on accent tints up to `accentTintPressed`, lightened only as far as needed for 6:1. Never a fill. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `callout` | `fontSize 13 px, fontWeight 400` | The callout type role at 13 points with regular weight. |
| `NoticeBlockerMetrics.verticalPadding` | `TranscriberStep.space14` | The vertical padding inside the blocker notice card. |
| `spacing16` | `16 px` | A gap or inset of 16 points on the shared spacing scale. |
| `NoticeBlockerMetrics.width` | `472` | The width of the blocker notice card. |
| `cornerPanel` | `12 px` | The corner of a panel. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `successText` | `#59D499` | Success status labels, legible on cards and success tints. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `TranscriberNoticeMetrics.bannerSpinnerBox` | `18` | The box the preparation banner's spinner turns in. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `TranscriberNoticeMetrics.rowGap` | `TranscriberTheme.spacing12` | The gap between notice rows. |
| `TranscriberNoticeMetrics.glyphSize` | `TranscriberTheme.glyphLarge` | The size of a notice status glyph. |
| `TranscriberNoticeMetrics.actionHeight` | `TranscriberTheme.controlHeight` | The height of a notice action button. |
| `MeetingPageMetrics.processingSpinnerSize` | `20` | The size of the processing banner spinner. |
| `MeetingPageMetrics.processingTitleSize` | `15` | The font size of the processing banner title. |
| `MeetingPageMetrics.processingDetailSize` | `12` | The font size of the processing banner detail line. |
| `MeetingPageMetrics.processingActionHeight` | `28` | The height of the processing banner action. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `MeetingPageMetrics.processingBannerPaddingX` | `24` | The horizontal padding of the processing banner. |
| `MeetingPageMetrics.processingBannerPaddingY` | `16` | The vertical padding of the processing banner. |
| `MeetingPageMetrics.processingStatusSize` | `13` | The font size of processing status row text. |
| `MeetingPageMetrics.processingLabelColumnWidth` | `140` | The width of the processing status label column. |
| `MeetingPageMetrics.processingStatusRowHeight` | `32` | The height of a processing status row. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `MeetingPageMetrics.processingStatusLabelSize` | `12` | The font size of a processing status label. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern. The message is read as text, the action is a native button, and the close button carries the dismiss label. `banner` labels its spinner with `title ?? "In progress"`. The spinners in `panel` and `progressBanner` are hidden from VoiceOver. A notice never carries meaning in its hue alone, the message says the state in words.

**Usage.**

- Use `TranscriberNotice` for an inline update, error, success or progress notice, for an action-bar toast or invitation, for the meeting page processing banner and for a blocker card that states why a surface cannot act beside its one remedy.
- Use `TranscriberCallNotice` for floating call notices, the call-end countdown, Undo and the advisory signal-lost notice.
- Use `TranscriberBadge` for a small static state label and `TranscriberCallout` for a guided-form callout with rich content.
- Use the `outcome` presentation with Undo after a finished move and Try again after a failed one.
- Use the `compact` presentation in a column too narrow for the panel, such as under the sidebar's recording row. It wraps the glyph and the whole message in the style's tint and edge, with no title, action or close button.
- Do not build a new notice view per screen.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/activity-feed-view.swift`: Activity feed screen, 1 mention.
- `app/native/sources/native-app/activity-list-layout.swift`: Activity list layout file, 2 mentions.
- `app/native/sources/native-app/calendar-event-editing.swift`: Calendar event editing file, 5 mentions.
- `app/native/sources/native-app/calendar-integration-views.swift`: Calendar integration views file, 1 mention.
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/design-system/organisms/action-bar.swift`: Action bar (design-system/organisms/action-bar.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/sidebar-view.swift`: Sidebar (design-system/organisms/sidebar.md), 1 mention.
- `app/native/sources/native-app/dictations-view.swift`: Dictations screen, 1 mention.
- `app/native/sources/native-app/failed-dictations-view.swift`: Failed dictations screen, 1 mention.
- `app/native/sources/native-app/floating-meeting-transcript-panel.swift`: Floating meeting transcript panel file, 2 mentions.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 1 mention.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 4 mentions.
- `app/native/sources/native-app/meeting-audio-warning-notice.swift`: Meeting audio warning notice file, 3 mentions.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 8 mentions.
- `app/native/sources/native-app/meeting-media-view.swift`: Meeting media screen, 1 mention.
- `app/native/sources/native-app/meeting-page-models.swift`: Meeting page models file, 1 mention.
- `app/native/sources/native-app/meeting-start-notices.swift`: Meeting start notices file, 2 mentions.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 6 mentions.
- `app/native/sources/native-app/meetings-timeline-view.swift`: Meetings timeline screen, 1 mention.
- `app/native/sources/native-app/meetings-today-overview.swift`: Meetings today overview file, 1 mention.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 2 mentions.
- `app/native/sources/native-app/models-view.swift`: Models screen, 3 mentions.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 6 mentions.
- `app/native/sources/native-app/people-view.swift`: People screen, 1 mention.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, 1 mention.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/settings-view.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/voice-test-card.swift`: Voice test card file, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Notice gallery](../../../../../assets/screenshots/components/dark/notice.png)

Swift: `TranscriberNotice(style:title:message:...)` in `design-system/molecules/notice.swift`.

## Source

- [`notice.swift`](notice.swift)
