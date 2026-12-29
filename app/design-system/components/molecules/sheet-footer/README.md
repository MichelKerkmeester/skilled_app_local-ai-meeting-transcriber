# Sheet footer

The fixed footer bar at the bottom of a sheet, holding leading status and trailing actions.

![Sheet footer gallery](sheet-footer.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberSheetFooter` |
| Code | [`sheet-footer.swift`](../../../../native/sources/native-app/design-system/molecules/sheet-footer.swift) |
| Based on | [Untitled UI modals](https://www.untitledui.com/react/components/modals), with the app's dialog footer |
| Made for this app | Cancel left of the main button, as on a Mac. |

## When to use it

### Use it for

- The fixed bottom bar of a sheet that holds a row of status text or actions.
- Leading status text or an icon, a flexible spacer and trailing buttons.

### Use something else

- The top bar of a library page: `TranscriberActionBar`.
- A list row inside the sheet body: `TranscriberListRow`.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Content | Leading status, a flexible spacer and trailing buttons | No |
| Height | The bar height in unzoomed points, scaled by `rem` | No |
| Horizontal inset | Side padding as an already-scaled theme spacing token | Yes |

- The bar paints `backgroundRaised` and a 1 point `TranscriberDivider` in the `list` tone along its top edge.
- The height scales with the window zoom through `rem`. The inset is used raw.
- The bar fills the sheet's width.

## Sizes

- 60 points: import, screen source picker, new-meeting contact, cleanup prompts manager and split confirmation.
- 50 points: speaker assignment at `spacing16` and backfill review at `spacing20`.
- 56 points: acknowledgements and achievement card.
- The incident report and participants sheets pass their own metric heights.

## States

- Rest only. The bar itself is not a control and has no hover, focus or disabled state.
- The buttons it holds keep their own button states.

## Keyboard and VoiceOver

### Keyboard

- No widget pattern of its own. The bar is a plain container, and its buttons keep their native roles, key equivalents and Tab order.

### VoiceOver

- VoiceOver reads the leading status as static text and each action by its label.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `height` | `CGFloat` | - | The height in points the caller passes. |
| `horizontalPadding` | `CGFloat` | `TranscriberTheme.spacing24` | The side padding in points. |
| `content` | `() -> Content` | - | The content the caller supplies. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Diagnostic incident report screen: `diagnostic-incident-report-view.swift`
- Dictation formatting settings screen: `dictation-formatting-settings-view.swift`
- Import meetings screen: `import-meetings-view.swift`
- Meeting participants screen: `meeting-participants-view.swift`
- Meeting speaker assignment screen: `meeting-speaker-assignment-view.swift`
- Meeting split confirmation screen: `meeting-split-confirmation-view.swift`
- New meeting contact screen: `new-meeting-contact-view.swift`
- Speaker backfill review screen: `speaker-backfill-review-view.swift`
- Transcript cleanup prompts manager screen: `transcript-cleanup-prompts-manager-view.swift`

### Parts

- [Achievement badge](../../organisms/achievement-badge/README.md), [Achievement card](../../organisms/achievement-card/README.md), [Achievement gallery](../../organisms/achievement-gallery/README.md)

### Other files

- About acknowledgements file: `about-acknowledgements.swift`
- Meeting audio cleanup dialog file: `meeting-audio-cleanup-dialog.swift`
- Meeting screen source picker file: `meeting-screen-source-picker.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Pass the height in unzoomed points. The inset is an already-scaled theme spacing token, so each sheet keeps its density at every zoom.
- A sheet button takes `TranscriberSheetActionLabel` as its label inside a `.transcriber(...)` button style.
- The label uses `captionMedium` text, 10 point sides, `controlHeight` 28 points and an optional leading `glyphSmall` glyph.
