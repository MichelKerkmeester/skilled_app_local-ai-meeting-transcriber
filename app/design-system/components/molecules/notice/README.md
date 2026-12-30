# Notice

One notice model for inline updates, errors, success and progress states, for an action-bar invitation and for a toast.

![Notice gallery](notice.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberNotice` |
| Code | [`notice.swift`](../../../../native/sources/native-app/design-system/molecules/notice.swift) |
| Based on | [Untitled UI's public alerts and notifications pages](https://www.untitledui.com/react/components/alerts) (public page, not in the open library) |
| Made for this app | One part for panel, bar, banner, toast and blocker notes. A failure that appears is spoken once. |

## When to use it

### Use it for

- An inline update, error, success or progress notice.
- An action-bar toast or invitation.
- The meeting page processing banner.
- A blocker card that states why a surface cannot act and its one remedy.
- The `outcome` for Undo after a move or Try again after a failure.
- The `outcome` with Undo after a delete, floating at the foot of the window as wide as its words.
- The `compact` form in a narrow column, such as under the sidebar recording row.
- An action such as Retry, Remove line repair, Back to meetings or the blocker's button.

### Use something else

- Floating call notices, the countdown, Undo and the signal-lost notice: [`TranscriberCallNotice`](../../organisms/call-notice/README.md).
- A static state label: [Badge](../../atoms/badge/README.md). A guided-form callout: [Callout](../callout/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Style | The tone and glyph | No |
| Presentation | The layout form | No |
| Title | The leading label in `captionSemibold` or `calloutSemibold` | Yes |
| Message | The words of the notice | No |
| Detail | A secondary line under the message | Yes |
| Leading glyph | A status glyph, `symbol` or `glyph` | Yes |
| Action | One action from `actionTitle` and `action` | Yes |
| Second action | From `secondaryActionTitle` and `secondaryAction` | Yes |
| Dismiss | A close button named by `dismissHelp` | Yes |
| Status rows | `ProgressStatusRow` rows in the progress banner | Yes |

- `symbol` replaces the glyph only in `panel` and `bar`. The `glyph` swaps it only in `panel` and `outcome`.
- `detail` is drawn only by `panel` and `progressBanner`.
- `onDismiss` adds the close button only in `panel`, `bar` and `outcome`.
- A second action adds a second way on a failure or warning panel, with both buttons under the text.
- `secondaryIsDestructive` draws that second button as destructive, for a choice that loses typed words.
- `titleTakesInk` applies only to `panel`: the title takes the tone ink and the message `textPrimary`.
- There is one text size per presentation.

## Variants

### Style

| Value | Tone and glyph | Use it for |
|---|---|---|
| `info` | Info glyph and info tone | A plain update |
| `success` | Check circle glyph and success tone | A finished job |
| `failure` | Warning glyph and destructive tone | A failed job |
| `warning` | Warning glyph and warning tone | A caution |
| `progress` | No tone, a small spinner | Work in progress |
| `neutral` | No tone, raised fill and `surfaceBorder` edge | A question with no hue |

- Only ink, tint and border differ by style, through `TranscriberStatusTone`.
- Info, success, failure and warning panels take their tone fill and edge. Progress and neutral take `backgroundRaised` and `surfaceBorder`.

### Presentation

| Value | Layout | Use it for |
|---|---|---|
| `panel` | Tinted card with glyph, title, message and detail | An inline notice in a pane or form |
| `bar` | One line with optional glyph, inline title, action and close | A notice in the action bar |
| `banner` | Raised preparation card with spinner, title, message and action | The card over a page |
| `outcome` | Raised result card with glyph, title, message, action and close | A result over a list |
| `toast` | One plain line with a text link action | A toast in the action bar |
| `progressBanner` | Raised processing card with detail, action and status rows | The processing banner |
| `blocker` | Raised 472 point reason card with glyph, title, message and action | A blocked page and its one remedy |
| `compact` | Tinted row with glyph and wrapped message only | A column too narrow for the panel |

## States

- Rest only for the card. It has no hover, pressed, focused or disabled state.
- A progress notice moves and is announced as a status.

## Behaviour

### Panel

- The panel is a `cornerPanel` card with a `glyphSmall` glyph on the first text line.
- One action sits at the right end of the first line on its first baseline, before any close button.
- The close mark stands on the middle of that line where the glyph stands. It adds no height.
- The close button is a regular icon button, 28 points square. It shares the height and centre line of the action.
- The words wrap before the button moves. It goes under them only with less than 200 points.

### Bar and banner

- The bar draws one line, with a `textPrimary` title.
- A `failure` or `warning` bar glyph uses `warningText`. Other bar glyphs use `textTertiary`.
- The banner stands a spinner, its text and an optional action on the first line. The message takes at most two lines.

### Outcome and blocker

- The outcome is a `cornerPanel` card with a semibold `textPrimary` title.
- Failure draws the warning glyph in `destructiveText`, warning the warning glyph in `warningText` and success the check circle in `successText`.
- The glyph and message take the style's tone ink. Info, neutral and progress draw the info glyph in `textPrimary` over a secondary message.
- The blocker is a `cornerPanel` card. One primary action stands on the first line.
- The blocker keeps its recovery action visible until the person leaves the surface.

### Toast

- The toast draws one `caption` `textRow` line. Its action is a `captionMedium` `accentText` text link.

### Progress banner

- Its first line holds a small spinner, a semibold title and an optional trailing action.
- It reads `detail ?? message` in place of a second line.
- A `listHairline` divider stands above the `statusRows`. A progress row draws the shared 6 point progress bar in `warningText`.

### Actions

- Every action uses one size, 28 points high with 13 point medium text.
- A panel of the info kind is one neutral box, 40 points high for one line.
- A warning or failure panel has no box. Its title takes the hue and the sentence under it is 11 points.
- Actions use the shared secondary button style. The banner is quiet and the blocker is primary.
- A disabled action follows its button style.

### Zoom

- On a zoom exempt surface the whole panel, its action and its Dismiss keep actual size.
- In a titled panel the message is 13 regular under the 13 semibold title. No sentence a person has to read is 11.

## Keyboard and VoiceOver

### Keyboard

- None. The notice uses no widget pattern and an action is a native button.

### VoiceOver

- The message reads as text and the action as a button. The close button carries the `dismissHelp` label.
- The banner spinner reads `title ?? "In progress"`. The spinners in `panel` and `progressBanner` are hidden.
- A notice never carries meaning in hue alone, because the message says the state in words.
- The toast line is marked as frequently updating.
- A failure that appears is spoken once, its title and its message.
- The bar combines into one element when it has a symbol with no close button and no action.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 19 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `style` | `TranscriberNotice.Style` | `.info` | The style step the part takes. |
| `presentation` | `TranscriberNotice.Presentation` | `.panel` | The presentation form the notice takes. |
| `title` | `String?` | `nil` | The title shown. |
| `message` | `String` | - | The message words shown. |
| `detail` | `String?` | `nil` | The detail words under the main words. |
| `disclosure` | `String?` | `nil` | Words for the few who want them, such as the raw error of a service, folded behind a Details line of a panel. |
| `statusRows` | `[ProgressStatusRow]` | `[]` | The progress rows the notice lists. |
| `symbol` | `String?` | `nil` | The glyph the part draws. |
| `glyph` | `TranscriberPhosphorName?` | `nil` | A mark other than the style's own, for a panel or outcome card that keeps its style's inks and needs a warning's shape. |
| `actionTitle` | `String?` | `nil` | The title of the notice action button. |
| `actionIsEnabled` | `Bool` | `true` | Whether the notice action can run. |
| `action` | `(() -> Void)?` | `nil` | Called when the action runs. |
| `secondaryActionTitle` | `String?` | `nil` | A second way on, for a failure or warning panel. Both buttons then stand under the text. |
| `secondaryAction` | `(() -> Void)?` | `nil` | Called when the secondary action runs. |
| `secondaryIsDestructive` | `Bool` | `false` | True draws the second button as one that loses something. |
| `dismissHelp` | `String?` | `nil` | The help words for the dismiss button. |
| `onDismiss` | `(() -> Void)?` | `nil` | Called when the part is dismissed. |
| `help` | `String?` | `nil` | The help words the part carries, when it stands. |
| `titleTakesInk` | `Bool` | `false` | True turns a panel's inks around: the title names the fault in the tone's ink and the message, which says what to do, reads in the primary ink. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 48 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
| `glyphLarge` | `20 px` | A glyph in headers and sheet titles. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing3` | `3 px` | A gap or inset of 3 points on the shared spacing scale. |
| `TranscriberNoticeMetrics.panelWordsMinimum` | `200` | The narrowest the words of a panel may stand beside its button, in points at 100 percent. |
| `captionSemibold` | `fontSize 13 px, fontWeight 600` | The captionSemibold type role at 13 points with semibold weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `TranscriberNoticeMetrics.panelMinimumHeight` | `40` | - |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `metadata` | `fontSize 11 px, fontWeight 500` | The metadata type role at 11 points with medium weight. |
| `surfacePrimary` | `#201C19` | The chip, badge and secondary button fill. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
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
| `TranscriberNoticeMetrics.rowGap` | `TranscriberTheme.spacing12` | The gap between notice rows. |
| `TranscriberNoticeMetrics.glyphSize` | `TranscriberTheme.glyphLarge` | The size of a notice status glyph. |
| `TranscriberNoticeMetrics.actionHeight` | `TranscriberTheme.controlHeight` | The height of a notice action button. |
| `MeetingPageMetrics.processingSpinnerSize` | `20` | The size of the processing banner spinner. |
| `MeetingPageMetrics.processingTitleSize` | `TranscriberStep.text16` | The font size of the processing banner title. |
| `MeetingPageMetrics.processingDetailSize` | `TranscriberStep.text13` | The font size of the processing banner detail line. |
| `MeetingPageMetrics.processingActionHeight` | `28` | The height of the processing banner action. |
| `MeetingPageMetrics.processingBannerPaddingX` | `TranscriberStep.space24` | The horizontal padding of the processing banner. |
| `MeetingPageMetrics.processingBannerPaddingY` | `TranscriberStep.space16` | The vertical padding of the processing banner. |
| `MeetingPageMetrics.processingStatusSize` | `TranscriberStep.text13` | The font size of processing status row text. |
| `MeetingPageMetrics.processingLabelColumnWidth` | `140` | The width of the processing status label column. |
| `MeetingPageMetrics.processingStatusRowHeight` | `32` | The height of a processing status row. |
| `MeetingPageMetrics.processingStatusLabelSize` | `TranscriberStep.text13` | The font size of a processing status label. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Activity feed screen: `activity-feed-view.swift`
- Calendar screen panel screen: `calendar-screen-panel-view.swift`
- Calendar screen: `calendar-page-view.swift`
- Components screen: `design-system/components-screen.swift`
- Dictations screen: `dictations-view.swift`
- Failed dictations screen: `failed-dictations-view.swift`
- Folders screen: `folders-page.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Insights screen: `insights-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting media screen: `meeting-media-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Meetings screen: `meetings-view.swift`
- Models screen: `models-view.swift`
- Onboarding screen: `onboarding-view.swift`
- People screen: `people-view.swift`
- Person card screen: `person-card-view.swift`
- Person details screen: `person-details-view.swift`
- Settings screen: `settings-page.swift`
- Settings screen: `settings-view.swift`

### Parts

- [Action bar](../../organisms/action-bar/README.md)
- [Meeting now overlay](../../organisms/meeting-now-overlay/README.md)
- [Sidebar](../../organisms/sidebar/README.md)

### Other files

- Activity list layout file: `activity-list-layout.swift`
- Calendar event editing file: `calendar-event-editing.swift`
- Calendar integration views file: `calendar-integration-views.swift`
- Calendar screen commit file: `calendar-screen-commit.swift`
- Calendar screen event form file: `calendar-screen-event-form.swift`
- Floating meeting transcript panel file: `floating-meeting-transcript-panel.swift`
- Meeting audio warning notice file: `meeting-audio-warning-notice.swift`
- Meeting page models file: `meeting-page-models.swift`
- Meeting sharing actions file: `meeting-sharing-actions.swift`
- Meeting start notices file: `meeting-start-notices.swift`
- Pending delete file: `pending-delete.swift`
- Voice test card file: `voice-test-card.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- `ProgressStatusRow` builds one status line of the progress banner, with `kind` of `complete`, `progress`, `indeterminate`, `waiting` or `active`.
- Build no new notice view per screen.
