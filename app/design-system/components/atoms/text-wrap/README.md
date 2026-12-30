# Text wrap

The two wrap modes of the app's own texts that wrap to more than one line.

| Fact | Value |
|---|---|
| Layer | Atom helper |
| Swift type | `TranscriberTextWrap` |
| Code | [`text-wrap.swift`](../../../../native/sources/native-app/design-system/atoms/text-wrap.swift) |

## When to use it

- A heading, a dialog title or text, an empty state or a notice that can wrap takes balance.
- A longer explaining text takes pretty: a setting description, a help line, a tooltip.
- A text on one line, a cut text, or a text a person writes takes nothing.

## What it holds

| Name | Use it for |
|---|---|
| `TranscriberTextWrap` | The view a part places around its text, with the mode. |
| `TranscriberTextWrap.Mode` | `balance` evens the lines, `pretty` joins a lonely last word. |
| `TranscriberTextWrapLogic` | The width search over measurements of the real text. |

## Rules

- The words stay a real Text, so VoiceOver, copying, bold parts and links work as before.
- The view reports the size and the alignment guides the plain text reports, so no container moves.
- Left-aligned words stay on the left edge, and centred words stay centred.
- A text is measured once per text, width and zoom, and a measured width costs nothing again.
- Notes, the transcript, the editor, chat, the terminal, input fields, tables and list rows never take it.
