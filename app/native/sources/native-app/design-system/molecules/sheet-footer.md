# Sheet footer

The fixed footer bar at the bottom of a sheet, holding leading status and trailing actions on a raised surface. Tier 1, a single component with a content slot. Follows the app's action bar and dialog footer pattern in the design system.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `height` | `CGFloat` | - | The height in points the caller passes. | init |
| `horizontalPadding` | `CGFloat` | `TranscriberTheme.spacing24` | The side padding in points. | init |
| `content` | `() -> Content` | - | The content the caller supplies. | init |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: the `content` row, which may hold leading status text or an icon, a flexible spacer and trailing buttons, the `height` in unzoomed points and the `horizontal inset` as an already-scaled theme spacing token. The bar paints `backgroundRaised` and a one point `TranscriberDivider` in the `list` tone along its top edge. The bar scales the height with the window zoom through `rem` and uses the inset raw.

**Variants and sizes.** No enum axis. The caller passes the height in unzoomed points and the inset as a theme spacing token. The default inset is `spacing24`. An import sheet with status text is 60 points high with `spacing24`. The screen source picker, the new-meeting contact sheet, the cleanup prompts manager and the split confirmation are 60 points high with the same inset. The speaker assignment and backfill review sheets are 50 points high with `spacing16` or `spacing20`. Acknowledgements and the achievement card are 56 points high. The incident report and participants sheets pass a metric height. The bar otherwise fills the sheet's width.

**States.** Rest only. The bar itself is not a control and has no hover, focus or disabled state. The buttons it holds keep their own Skilled Transcriber button states.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `controlHeight` | `28 px` | The height of a regular control. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern of its own. The bar is a plain container, and its buttons keep their native button roles, key equivalents and Tab order. VoiceOver reads the leading status as static text and each action by its label.

**Usage.**

- Use it as the fixed bottom bar of a sheet that holds a row of status text or actions.
- Use `TranscriberActionBar` for the top bar of a library page and `TranscriberListRow` for a list row inside the sheet body.
- Pass the height in unzoomed points and the horizontal inset as an already-scaled theme spacing token, so each sheet keeps its density at every zoom.

A button in a sheet takes `TranscriberSheetActionLabel(_:symbol:)` as its label: `captionMedium` text, 10 point sides, 28 points high and an optional leading glyph, inside a `.transcriber(...)` button style.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/about-acknowledgements.swift`: About acknowledgements file, 1 mention.
- `app/native/sources/native-app/design-system/organisms/achievement-card.swift`: Achievement badge, Achievement card, Achievement gallery (design-system/organisms/achievement-badge.md, design-system/organisms/achievement-card.md, design-system/organisms/achievement-gallery.md), 1 mention.
- `app/native/sources/native-app/diagnostic-incident-report-view.swift`: Diagnostic incident report screen, 1 mention.
- `app/native/sources/native-app/granola-import-view.swift`: Granola import screen, 1 mention.
- `app/native/sources/native-app/meeting-audio-cleanup-dialog.swift`: Meeting audio cleanup dialog file, 1 mention.
- `app/native/sources/native-app/meeting-participants-view.swift`: Meeting participants screen, 1 mention.
- `app/native/sources/native-app/meeting-screen-source-picker.swift`: Meeting screen source picker file, 1 mention.
- `app/native/sources/native-app/meeting-speaker-assignment-view.swift`: Meeting speaker assignment screen, 1 mention.
- `app/native/sources/native-app/meeting-split-confirmation-view.swift`: Meeting split confirmation screen, 1 mention.
- `app/native/sources/native-app/new-meeting-contact-view.swift`: New meeting contact screen, 1 mention.
- `app/native/sources/native-app/speaker-backfill-review-view.swift`: Speaker backfill review screen, 1 mention.
- `app/native/sources/native-app/transcript-cleanup-prompts-manager-view.swift`: Transcript cleanup prompts manager screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Sheet footer gallery](../../../../../assets/screenshots/components/dark/sheet-footer.png)

Swift: `TranscriberSheetFooter(height:horizontalPadding:content:)` and `TranscriberSheetActionLabel` in `design-system/molecules/sheet-footer.swift`.

## Source

- [`sheet-footer.swift`](sheet-footer.swift)
