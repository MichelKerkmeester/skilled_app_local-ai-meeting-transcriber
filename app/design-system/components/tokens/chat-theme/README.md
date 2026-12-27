# Chat theme

The colours, type and spacing that chat and Markdown parts read.

| Fact | Value |
|---|---|
| Layer | Tokens |
| Swift type | `TranscriberChatTheme` |
| Code | [`chat-theme.swift`](../../../../native/sources/native-app/design-system/tokens/chat-theme.swift) |

## When to use it

- Chat and Markdown parts read it from the environment, such as [Message](../../molecules/message/README.md) and [Markdown response](../../organisms/markdown-response/README.md).
- A subtree takes its own colours, type and spacing through `chatTheme(_:)` without app dependencies.
- The host keeps control of typography and the surrounding page layout.

## What it holds

### Theme values

| Name | Use it for |
|---|---|
| `surface` | The surface behind a block. |
| `border` | The edge of a block. |
| `accent` | The accent colour. |
| `focus` | The focus colour. It defaults to `accent`. |
| `muted` | The muted ink. |
| `heading` | The first heading font when no font by level is set. |
| `subheading` | The heading font for later levels when no font by level is set. |
| `headingFont` | The font of a Markdown heading by level, one to six. |
| `headingIsSecondary` | Whether a heading level takes the secondary ink. |
| `textFont` | The text font by size and weight. |
| `codeFont` | The monospaced font of code at a design size. |
| `metric` | Maps a design size to the host's zoomed length. |
| `headingSpacing` | The top padding of a Markdown heading by level. |
| `blockSpacing` | The space between rendered Markdown blocks. |
| `blankHeight` | The height of a blank line. |
| `font(size:weight:)` | The text font shortcut. |

### Named lengths and type

| Name | Use it for |
|---|---|
| `spacing2`, `spacing4`, `spacing6`, `spacing8`, `spacing10`, `spacing12` | The chat spacing steps on the host zoom. |
| `glyphSmall`, `glyphMedium`, `glyphDisplay` | Glyph sizes for the chat parts. |
| `compactControlHeight` | The height of a compact chat control. |
| `cornerTask`, `cornerTiny`, `cornerSmall`, `cornerMedium` | Chat corners from the task mark to a medium corner. |
| `metadata`, `caption`, `callout` | Type shortcuts for those three roles. |

## Rules

- The default colours are SwiftUI dynamic colours and resolve in the current appearance.
- The app passes a theme built from its own roles to chat parts, so chat follows the app zoom and colours.
- The parts read these roles, so a step is written once and follows the host.

## Change it safely

1. Change a default or role in `chat-theme.swift`.
2. Update the app's chat theme where it builds `chatElements` when that theme changes.
3. Run `bash scripts/app.sh look <page>` on the Chat page or meeting notes and read the sheet.
4. Run `bash scripts/app.sh check-design`.
