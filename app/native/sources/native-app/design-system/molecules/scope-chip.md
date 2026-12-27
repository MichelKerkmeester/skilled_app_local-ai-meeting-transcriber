# Scope chip

The label and chrome of a scope menu or pull-down trigger in a search bar. Tier 1, a single component. Follows Raycast's dropdown chip and Untitled UI's Dropdown trigger.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** `TranscriberScopeChipLabel` is the one-line 12 medium value in `textPrimary`. The `.transcriberScopeChip()` modifier adds the insets and the trailing down chevron inside the `chip` face of `transcriberTriggerChrome`: `surfacePrimary` fill, `surfaceBorder` edge at rest, 6 point radius and a 28 point height, with 10 point sides and a 12 point chevron 6 points clear of the label. It goes on the trigger's label. `.transcriberPanelChip()` is the same chip for a panel button label.

**Variants and sizes.** No variant axis. `size` takes a `TranscriberControlSize`, `regular` (28 points) by default and `compact` (22 points) in a dense panel or row. A plain label and a panel button label share one look through the two modifier entry points.

**States.** The chip face answers the pointer, stays filled while its panel is open, which the trigger reports through `transcriberTriggerIsOpen`, and draws the keyboard ring. While its panel is open and the trigger is enabled, the chip's edge turns `borderStrong`, so an open chip reads apart from a pressed one. A disabled trigger draws label and chevron in `textTertiary` and its edge in `listBorder`.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** The enclosing menu button or trigger carries the accessibility label and the hint that it opens choices. The chevron is hidden. Space, Return or Down opens the Menu panel. The chip never handles keys itself. Settings' Meetings Jump to section chip uses a plain Button that toggles an inline `TranscriberActionPanel`. It has no closed-state Down shortcut and no "Opens a menu" accessibility hint. Its custom arrows, Return and Escape handler runs only while that panel is open. The closed Button retains normal button activation.

**Usage.**

- Use it for a scope or filter menu beside a search bar and for a pull-down trigger in a toolbar.
- Use `TranscriberMenuButton` for a pull-down with a fixed text title and `TranscriberMenuTrigger` for any custom label.
- Apply `.transcriberMenuLabel` to a menu trigger label that needs the shared inline label treatment.
- Use `TranscriberPanelButton` to wrap it so the panel opens anchored beneath it.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/dictations-view.swift`: Dictations screen, 1 mention.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 1 mention.
- `app/native/sources/native-app/meeting-recording-player-view.swift`: Meeting recording player screen, 1 mention.
- `app/native/sources/native-app/meeting-transcript-player-view.swift`: Meeting transcript player screen, 1 mention.
- `app/native/sources/native-app/meetings-page-controls.swift`: Meetings page controls file, 2 mentions.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 3 mentions.
- `app/native/sources/native-app/models-view.swift`: Models screen, 1 mention.
- `app/native/sources/native-app/people-view.swift`: People screen, 1 mention.
- `app/native/sources/native-app/target-application-icon-view.swift`: Target application icon screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Scope chip gallery](../../../../../assets/screenshots/components/dark/scope-chip.png)

Swift: `TranscriberScopeChipLabel(title:)`, `.transcriberScopeChip()` and `.transcriberPanelChip()` in `design-system/molecules/scope-chip.swift`.

## Source

- [`scope-chip.swift`](scope-chip.swift)
