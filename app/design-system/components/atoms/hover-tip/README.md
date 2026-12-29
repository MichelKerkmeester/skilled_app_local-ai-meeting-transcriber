# Hover tip

The tooltip of the app, shown while the pointer rests on a control.

| Fact | Value |
|---|---|
| Layer | Atom helper |
| Swift type | `TranscriberHoverTip` |
| Code | [`hover-tip.swift`](../../../../native/sources/native-app/design-system/atoms/hover-tip.swift) |

## When to use it

- A control takes `transcriberHelp(_:)`, which shows this tip and tells VoiceOver the same words.
- A button that is only an icon always has one that says what it does.
- A text that may be cut takes `transcriberCut(_:lines:)`, which shows the whole text here.

## What it holds

| Name | Use it for |
|---|---|
| `TranscriberHoverTipOwner` | Shows one tip at a time. The innermost control wins. |
| `TranscriberHoverTipLayout` | The wait, the most width and the place under the pointer. |
| `transcriberHoverTip` | A tip without a word for VoiceOver. |

## Rules

- A tip comes after half a second, and at once when the pointer moves on to the next control.
- A click, a key or a scroll ends it.
- It takes no click and no key.
- The drawn tooltip of the system is put off, so two never show.

## Change it safely

1. Change the wait, the place or the look in `hover-tip.swift`.
2. Run the suite `CursorSharedControlTests`.
