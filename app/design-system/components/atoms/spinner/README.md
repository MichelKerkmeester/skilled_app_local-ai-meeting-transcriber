# Spinner

A native indeterminate spinner that grows with the window zoom.

| Fact | Value |
|---|---|
| Layer | Atom helper |
| Swift type | `TranscriberSpinnerMetrics` |
| Code | [`spinner.swift`](../../../../native/sources/native-app/design-system/atoms/spinner.swift) |

## When to use it

- Apply `transcriberSpinner()` to an indeterminate `ProgressView` while work runs.
- The caller keeps the accessibility label or hides the spinner when the text beside it already says the work.

## What it holds

| Name | Use it for |
|---|---|
| `TranscriberSpinnerMetrics.side` | The side of the native small spinner in plain points. |
| `transcriberSpinner()` | Sizes and scales an indeterminate `ProgressView` as the app's small spinner. |

## Rules

- The modifier draws the native small size and scales the drawing by the zoom factor.
- A frame around a native spinner alone would not scale it. The `controlSize` value moves to the next native size, which doubles a small spinner at 150 percent.
- A zoom-exempt surface keeps actual size through the fixed metrics.

## Change it safely

1. Change the side or scaling in `spinner.swift`.
2. Run `bash scripts/app.sh look <page>` on a page that shows a spinner and read the sheet.
3. Run `bash scripts/app.sh check-design`.
