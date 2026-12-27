# Focus modality

Whether the pointer or the keyboard last moved focus.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberFocusModality` |
| Code | [`focus-modality.swift`](../../../../native/sources/native-app/design-system/tokens/focus-modality.swift) |

## When to use it

- The shared [focus ring](../../atoms/focus-ring/README.md) reads it to show a ring only after keyboard navigation.
- Never build a second ring in a part. Use the shared focus ring.

## What it holds

### Inputs

| Name | Use it for |
|---|---|
| `keyboard` | The keyboard moved focus. |
| `pointer` | The pointer moved focus. This is the starting input, so a new window shows no ring before navigation. |

### The rules

| Name | Use it for |
|---|---|
| `keyboardKeyCodes` | The keys that move or activate focus under full keyboard access and Tab navigation. |
| `tabKeyCode` | The Tab key that moves focus out of a field editor. |
| `Responder` | How a key target treats keys: control, field editor or text editor. |
| `showsFocusRing` | Whether a control draws the shared ring. Forced gallery focus draws it. |

### Tab focus

| Name | Use it for |
|---|---|
| `transcriberTabButtonsTakeFocus` | A render host only setting that lets a real tab take focus on any machine. |
| `transcriberTabButtonFocus` | Binds one tab button to its row's focus state so the row draws one ring. |

## Rules

- One local event monitor records whether the last focus movement came from the pointer or the keyboard.
- Typing in a text field or editor is not focus navigation and leaves the modality untouched. Tab leaving either editor still arms keyboard focus for the next control.
- A pointer press clears every stuck ring at once because only controls reading the value re-run.
- The app starts in pointer so opening a window never draws a keyboard ring before any navigation.

## Change it safely

1. Change the input rule or monitor in `focus-modality.swift`.
2. Run `bash scripts/app.sh look <page>` on a page with focusable controls and read the sheet.
3. Run `bash scripts/app.sh check-design`.
