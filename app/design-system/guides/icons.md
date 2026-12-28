# Icons

The Phosphor glyph system, its sizes, weights and legacy SF names.

## In short

- All app glyphs are Phosphor 2.1.1 SwiftUI vectors.
- A glyph takes its colour from the text row it sits in.
- Five glyph sizes have named roles from 10 to 32 points.
- Bold is the line weight, Fill marks state and Regular serves display sizes.
- Stored SF names translate on read and are never rewritten.

## Phosphor artwork

- Phosphor Icons 2.1.1 supplies the artwork through a pinned `@phosphor-icons/core` subset.
- The glyphs draw as SwiftUI vectors generated in the [phosphor-icon.swift](../../native/sources/native-app/design-system/atoms/phosphor-icon.swift) atom.
- A Phosphor frame is 1.2 times the SF point size it replaces.
- The pinned subset and its file checks stand in the [Phosphor manifest](../assets/icons/phosphor/manifest.json).
- The generator is [generate_icons.py](../scripts/generate_icons.py).
- The stored-name translation table is [glyph-translation.swift](../../native/sources/native-app/glyph-translation.swift).
- Untitled UI's Button and Badge leading-icon slots set how a glyph composes inside a control.

### Sizes

| Role | Points | Where it stands |
|---|---|---|
| `glyphMicro` | 10 | Inside a chip or a metadata mark |
| `glyphSmall` | 14 | Menus, the action panel, list rows and badges |
| `glyphMedium` | 16 | The sidebar, toolbar buttons and fields |
| `glyphLarge` | 20 | Headers, the chat header and sheet titles |
| `glyphDisplay` | 32 | Empty states |

- All five roles go through `rem` like every other length.

### Weights

- `glyphWeightLine` is Bold and is the default line weight.
- `glyphWeightState` is Fill and marks an active or selected state glyph.
- `glyphWeightDisplay` is Regular, for display sizes of 24 points and up.
- Bold's 1.25 to 1.5 point stroke matches Inter Medium and keeps the glyph in step with its text.
- Regular is kept for the 32 point display glyph so it never draws heavier than the title below it.

## Using a glyph

- A glyph takes the colour of the text row it sits in.
- A glyph is decorative by default.
- An icon-only control carries its own accessibility label.
- A glyph that carries meaning on its own passes its `label` to the icon, as Radix's Accessible Icon does.
- A label chained after a hidden glyph is never read.
- An AppKit-drawn menu label calls `TranscriberTheme.menuLabelSymbol(_:ink:)`, which inks the glyph in the label's colour role.
- A menu button ignores its label's foreground style, so the ink is set explicitly.
- `textPrimary` inks a primary split button, `onAccent` an accent mark, `accentText` sits beside accent text and `textSecondary` is the default.

## Composed badges

- Twelve meanings have no single Phosphor glyph and compose a small badge at the lower trailing corner.
- The badge choices are plus, gear, warning, question mark, arrow, microphone, magnifier, check, record, waveform, text and chat.
- A clear gap about one Bold stroke wide is cut out of the main glyph around the badge outline.
- SF Symbols draws its badge variants the same way, so the two marks never run together.
- The meaning stays: a microphone with a plus for `mic.badge.plus` and a waveform with an exclamation mark for a failed transcription.

## Stored names

- Names stored as SF symbols in user data or shared string tables translate on read through one table.
- Those places are meeting template icons, chat skill icons, the `menu_bar_icon` setting and the menu-label helper.
- An unknown name falls back to the system symbol and stored data is never rewritten.
- The menu bar choices stay template images at 18 points.
- Custom marks stay custom, such as the Quill mark.
- System-owned art keeps its own drawing. It includes the app icon, the status bar mark and Cotypist template, App Shortcuts symbols, `apple.logo` and other apps' icons.
- Brand logos and native controls also stay system-owned.

## Legacy SF Symbol names

- The SF Symbol names in older notes are historical names.
- Each translates one to one through the icon mapping.
- Emoji in HTML specimens are illustrations, not SF Symbols.

## Related

- [Badge](../components/atoms/badge/README.md)
- [Visual language](visual-language.md)
- [Sizes and zoom](sizes-and-zoom.md)
