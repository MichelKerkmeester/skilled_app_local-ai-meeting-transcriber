# Person-given focus

The shared gate that lets a part take the keyboard only when a person gives it.

| Fact | Value |
|---|---|
| Layer | Atom helper |
| Swift function | `transcriberPersonGivenFocus` |
| Code | [`person-given-focus.swift`](../../../../native/sources/native-app/design-system/atoms/person-given-focus.swift) |

## When to use it

- Put it on a focusable part that answers arrow keys, Delete or Return. A pane edge, a slider, a tab row and a chart use it.
- Leave it off a text field. A click in a field already places the caret.
- It draws nothing. The [Focus ring](../focus-ring/README.md) draws the ring of a focused part.

## What it holds

### What counts as given

| Name | Use it for |
|---|---|
| Tab | Tab or Shift-Tab brought the keyboard here. Typing and shortcuts do not count. |
| Press | A press on the part itself. |
| Assistive focus | VoiceOver landed on the part, read through `axFocused`. |
| `codeGaveFocus` | The code moves the focus on purpose, such as to the next tag. Set it right before the move. |

## Rules

- Any other arrival hands the keyboard back.
- A mark ends after a short wait, so it never covers a later arrival.
- `onFocusChange` tells the page when to leave its arrow keys to the part.

## Change it safely

1. Change the gate in `person-given-focus.swift`.
2. Run the suites `PersonGivenFocusTests` and `PanelDividerKeyboardTests`.
3. Run `bash scripts/app.sh check-design`.
