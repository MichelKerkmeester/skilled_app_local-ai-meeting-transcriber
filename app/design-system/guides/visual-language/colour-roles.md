# Colour roles

The surfaces, text steps and semantic roles that give each colour one meaning.

## In short

- The surface ladder is Raycast's steps tinted warm.
- Text steps keep 4.5:1 or more on every surface.
- The accent is the neutral Mist for its marks, with Iron labels. A primary button rests on the dark selected surface with the strong edge.
- Coral marks live state and destructive actions.
- Colour marks meaning only, so a plain control carries no hue.

## Surfaces

| Role | Value | Where it stands |
|---|---|---|
| `backgroundDeep` | `#0B0908` | The window behind the columns and the recessed wells. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar beside the list hairline. |
| `backgroundRaised` | `#181513` | The action bar, panels, floating cards and input wells. |
| `backgroundHover` | `#1C1916` | A hovered row. |
| `surfacePrimary` | `#201C19` | The chip and badge fill and the secondary button fill. |
| `surfaceSelected` | `#26221F` | The selected row plate and the resting fill of a primary button. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |

- Sheets and the floating composer's body paint the page step.
- Popovers keep the system popover material.

### Text steps

| Role | Value | Use |
|---|---|---|
| `textPrimary` | `#FFFFFF` | The primary text on every surface. |
| `textRow` | `#E6E6E6` | What is read under or beside a name. |
| `textTertiary` | `#8C8D8D` | The tertiary text step and the field placeholder. |

Each step reads at 4.5:1 or more on every surface.

## Accent and status

- The accent is the neutral Mist `#E6E6E6` for selection marks, check boxes, progress and played bars, with Iron `#454647` labels on them. A primary button rests on `surfaceSelected` with the strong edge and `textPrimary` words.
- Every switch draws through `TranscriberSwitchStyle`.
- On, its track is Success Green `#59D499`. Off, it stays gray.
- Coral `#FF6363` marks live state and destructive actions.
- Amber, green and blue mark status. Green also fills the track of a switch that is on, and the `positive` button.
- [mapping.md](../../styles/mapping.md) holds every value and its contrast.
- `TranscriberModeStyleTests` and `TranscriberColorRolesTests` check the values.

## Semantic roles

| Role | Use |
|---|---|
| `onAccent` | Text and glyphs on `accent` marks: Iron, or white when white contrasts more. |
| `accentText` | Link, sort and selected-item labels and meaningful icons on neutral surfaces and accent tints, at 6:1 or more. Never a fill. |
| `success` | A finished, connected or installed state. Its labels take dark ink. |
| `recordingFill` | Coral with dark ink (`onRecordingFill`) for labelled Stop and Record. `recording` stays for dots, waveforms and badges. |
| `destructiveText` | Destructive labels, trash glyphs and error text, on neutral surfaces and red tints up to 16%. |
| `successText` and `warningText` | Status labels. |
| `hardwareBlack` | The camera housing black that the recording island continues. A surface, never an ink. |
| `surfaceSelected` | The resting fill of every primary button, including the join split buttons, with `textPrimary` labels. |

- Views never parse hex or compute contrast while rendering.
- `TranscriberAccentPalette` derives the accent roles once.

## Related

- [Visual language](../visual-language.md)
- [Raycast style mapping](../../styles/mapping.md)
- [Design token tables](../../DESIGN.md)
