# Scope chip

The label and chrome of a scope menu or pull-down trigger in a search bar.

![Scope chip gallery](scope-chip.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Single part |
| Swift type | `TranscriberScopeChipLabel` |
| Code | [`scope-chip.swift`](../../../../native/sources/native-app/design-system/molecules/scope-chip.swift) |
| Based on | [Untitled UI dropdowns](https://www.untitledui.com/react/components/dropdowns), with Raycast dropdown chip |
| Made for this app | A filter trigger of 28 points that shows its value in white. |

## When to use it

### Use it for

- A scope or filter menu beside a search bar.
- A pull-down trigger in a toolbar.

### Use something else

- A pull-down with a fixed text title: [`TranscriberMenuButton`](../../organisms/pull-down-button/README.md).
- Any trigger with a custom label: [`TranscriberMenuTrigger`](../../organisms/menu-trigger/README.md).
- An inline menu trigger label: [Menu label](../menu-label/README.md), through `.transcriberMenuLabel`.
- A chip that opens an anchored panel: [`TranscriberPanelButton`](../../organisms/panel-button/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Label | One line of `captionMedium`, 12 points medium, in `textPrimary` | No |
| Chevron | A 12 point down caret in `textRow`, 6 points after the label | No |

- `TranscriberScopeChipLabel` is the plain one-line label.
- `.transcriberScopeChip(size:)` adds the insets, chevron and `chip` face of `transcriberTriggerChrome` to a trigger's label.
- `.transcriberPanelChip()` draws the same chip around a plain label for a panel button.
- The chip face has a `cornerSmall`, 6 point corner.
- The sides take `spacing10`. The trailing inset holds the 10 point edge inset and the chevron.
- The two modifiers give both labels one look.

## Sizes

- `regular`: 28 points high, the default.
- `compact`: 22 points high, in a dense panel or row.
- `.transcriberPanelChip()` takes the regular size.

## States

| State | What changes |
|---|---|
| Rest | `surfacePrimary` fill with a `surfaceBorder` edge |
| Hover | The chip face shows its hover fill |
| Open | The chip stays filled with a `borderStrong` edge, apart from a pressed chip |
| Focus | The keyboard ring shows on the chip face |
| Disabled | Label and chevron turn `textTertiary` and the edge turns `listBorder` |

- The trigger reports its open state through `transcriberTriggerIsOpen`.

## Keyboard and VoiceOver

### Keyboard

- Space, Return and Down open the Menu panel from the enclosing trigger.
- The chip never handles keys itself.
- Settings' Meetings Jump to section chip uses a plain Button toggling `TranscriberActionPanel`.
- It has no closed Down shortcut or "Opens a menu" hint.
- Its custom arrows, Return and Escape handler runs only while that panel is open, so the closed Button keeps normal activation.

### VoiceOver

- The enclosing trigger carries the accessibility label and the hint that it opens choices.
- The chevron is hidden.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Dictations screen: `dictations-view.swift`
- Folders screen: `folders-page.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting recording player screen: `meeting-recording-player-view.swift`
- Meeting transcript player screen: `meeting-transcript-player-view.swift`
- Meetings screen: `meetings-view.swift`
- Models screen: `models-view.swift`
- People screen: `people-view.swift`
- Target application icon screen: `target-application-icon-view.swift`

### Other files

- Global search panel file: `global-search-panel.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- The chip modifier is the private `TranscriberScopeChipModifier`.
