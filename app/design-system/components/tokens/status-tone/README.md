# Status tones

The tones that a badge, notice or status note takes for a state.

![Status tones](./tokens-status-tone.png)

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberStatusTone` |
| Code | [`status-tone.swift`](../../../../native/sources/native-app/design-system/tokens/status-tone.swift) |

## When to use it

- Pick a tone by the state that a badge, a notice or a status note reports.
- Use `neutral` when a surface only names something. A hue there would read as a state.
- Destructive buttons keep their own steps, not a status tone.

## What it holds

| Tone | Ink | Fill | Use it for |
|---|---|---|---|
| `accent` | `accentText` | `accent` | The accent state. |
| `success` | `successText` | `success` | Done, connected or installed. |
| `info` | `info` | `info` | Agent activity. |
| `warning` | `warningText` | `transcribing` | Work in progress or a warning. |
| `destructive` | `destructiveText` | `recording` | An error or a destructive state. |
| `neutral` | `textPrimary` | `surfacePrimary` | Plain naming with no state. |

## Rules

- Every hue takes `statusFill` behind its label and `statusBorder` around it. Every tone has the same strength, so an amber message never looks heavier than a red one.
- `neutral` takes `surfacePrimary` at full strength and `surfaceBorder` for its edge.
- A badge and a notice about one state read the same tone.

## Change it safely

1. Change the ink, fill or border mapping in `status-tone.swift`.
2. Run `bash scripts/app.sh look <part>` on a badge or notice and read the sheet.
3. Run `bash scripts/app.sh check-design`.
