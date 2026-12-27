# Reading avatar stack

The decorative reading form of the shared avatar stack.

| Fact | Value |
|---|---|
| Layer | Molecule helper |
| Swift type | `TranscriberDecorativeAvatarStack` |
| Code | [`avatar-stack-reading.swift`](../../../../native/sources/native-app/design-system/molecules/avatar-stack-reading.swift) |

## When to use it

- A static card that already names its people, such as a meeting card or reading summary.
- Use [Avatar stack](../../organisms/avatar-stack/README.md) when a face is clickable or when more than the browser limit of faces needs a count.

## What it holds

| Name | Use it for |
|---|---|
| `names` | The people whose initials are drawn, up to the browser avatar limit. |
| `TranscriberBrowserMetrics.avatar` | The face size. |
| `TranscriberBrowserMetrics.overlap` | The overlap between faces. |
| `TranscriberBrowserMetrics.avatarLimit` | The most faces drawn. |
| `backgroundRaised` | The ring colour around each face. |

## Rules

- It draws overlapping initials only, with no person triggers and no count.
- It stays hidden from accessibility because the same line names every attendee.
- The ring line width is the action panel hairline.

## Change it safely

1. Change the face, ring or overlap in `avatar-stack-reading.swift`.
2. Run `bash scripts/app.sh look <page>` on a page that shows the reading stack and read the sheet.
3. Run `bash scripts/app.sh check-design`.
