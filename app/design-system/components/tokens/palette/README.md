# Primitive colours

The raw primitive colours of the first tier, with no meaning attached.

![Palette swatches](./tokens-palette.png)

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberPalette` |
| Code | [`palette.swift`](../../../../native/sources/native-app/design-system/tokens/palette.swift) |

## When to use it

- To find the raw value behind a semantic role.
- To add a colour that more than one role shares.
- Never from a screen. Read the [colours of the theme](../theme/README.md) instead.

## What it holds

### The warm surface ladder

| Name | Use it for |
|---|---|
| `warmVoid` | The window behind the columns and the recessed wells set into a page. |
| `warmInk` | The page and the sidebar column beside it behind the list hairline. |
| `warmObsidian` | Raised surfaces: the action bar, panels, floating cards and input wells. |
| `warmHover` | A hovered row. |
| `warmGraphite` | The chip, badge and secondary button fill. |
| `warmSelected` | The selected row's plate. |
| `warmListHairline` | The rule under a search bar, between columns and above a list action bar. |

### Neutrals

| Name | Use it for |
|---|---|
| `slate` | A disabled control edge and the track of a part that is not a control. |
| `iron` | Initials, a meeting's icon square and the label on a Mist fill. |
| `ash` | Detail-pane labels and a compact switch's off knob. |
| `smoke` | The storage usage bar's other-data category tag. |
| `liftedSmoke` | Smoke lifted to the lowest gray that keeps contrast on every surface. |
| `white` | The primary text step. |
| `textSecondary` | The secondary text step, above the lifted Smoke. |
| `mist` | A neutral action fill, link, focus and accent text. |
| `joinSecondary` | The darker half of the join call's split button. |

### Rationed hues

| Name | Use it for |
|---|---|
| `coral` | Live state, recording and destructive marks. |
| `amber` | Transcribing, processing and warnings. |
| `successGreen` | Done, connected, installed and a switch that is on. |
| `infoBlue` | Agent activity on screen and an available update. |
| `sand` | A meeting that is still to come. |
| `claudeBrand` | The Claude brand coral of the Claude Code sign-in mark. |
| `voidBlack` | Dark ink on a coral or green fill and the camera housing black. |
| `warmDarkInk` | The words and glyph on an amber or green notice fill. |
| `gripGray` | The resting grip gray of the shortcut pill mic capsule. |

### Chart hues

| Name | Use it for |
|---|---|
| `deepTeal` | The quiet first step of the chart heat ramp. |
| `midTeal` | The middle step of the chart heat ramp. |
| `meadow` | The busy step of the chart heat ramp, under its Lime peak. |
| `teal` | The sixth categorical series. |
| `lime` | The peak step of the chart heat ramp. |
| `violet` | The fifth categorical series. |
| `rose` | The seventh categorical series, apart from the first six hues. |

## Rules

- Raw values only. A primitive carries no meaning.
- A value lives here once, even when one primitive serves more than one role.
- A screen reads a role of the [theme](../theme/README.md), never a primitive.
- AppKit and CoreGraphics take the same primitive through the colour helpers in the file.

## Change it safely

1. Change the primitive here, in one place. Do not edit a role instead.
2. Run the token export writer named in [DESIGN.md](../../../DESIGN.md) to rebuild `tokens.json` and the token tables.
3. Run `bash scripts/app.sh look <page>` on a page that shows the colour and read the sheet.
