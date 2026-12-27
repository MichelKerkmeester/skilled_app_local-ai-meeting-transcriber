# Avatar

A person's initials in a neutral Iron circle. Tier 1, a single component. Follows Untitled UI's Avatar fallback slot and the shadcn/ui and Base UI Avatar Root and Fallback split, with initials when no image is present, and keeps the app's single Iron fill.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `name` | `String` | - | The name the initials come from. | stored property |
| `size` | `-` | `TranscriberAvatarSize.row.side` | The avatar size step. | stored property |
| `fontSize` | `-` | `TranscriberAvatarSize.row.initialsSize` | The size of the initials type. | stored property |
| `isUnknown` | `Bool` | `false` | A voice nobody has named: an empty circle with a dashed edge in place of the filled face. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the initials text. There is no photo slot, so the initials are the only face the part draws. The circle is `listIron` and the ink is `textPrimary`. The default is 22 points with 9 point type in a list row. A detail header can pass a larger size and type size. The view is hidden from VoiceOver because the name is always read beside it.

**Variants and sizes.** No enum axis. The caller passes `size` and `fontSize` in unzoomed points, which the view scales through `rem`. The defaults are 22 and 9. The `TranscriberAvatarSize` steps are chip at 18 with 8 point type inside a chip, face at 24 with 9 point type in a ringed stack, a header, a rail or a transcript, and card at 36 with 12 point type on a person card. `isUnknown: true` draws no fill and a dashed `borderStrong` circle, for a voice nobody has named yet.

**States.** Rest only. An avatar is not a control and has no hover, pressed, focused or disabled state.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `surfaceMark` | `#454647` | Initials, an icon square and a label on a Mist fill. |
| `borderStrong` | `#FFFFFF at 0.36` | The edge of a field or check box that must read at 3 to 1. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern, decorative content. It is hidden from VoiceOver. The row or header that shows the avatar exposes the person's name as its label.

**Usage.**

- Use it for a person's initials in a list row or a detail header.
- Use `PeopleMonogram` for a larger People page monogram with its own size tokens.
- Never use it as the only label for a person.
- Use `TranscriberAvatarStack` where several people's faces stand in one row.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 2 mentions.
- `app/native/sources/native-app/chat-docked-column.swift`: Chat docked column file, 1 mention.
- `app/native/sources/native-app/chat-source-pane.swift`: Chat source pane file, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 2 mentions.
- `app/native/sources/native-app/design-system/molecules/action-item-row.swift`: Action item row (design-system/molecules/action-item-row.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/avatar-stack-reading.swift`: Avatar stack reading file, 1 mention.
- `app/native/sources/native-app/design-system/molecules/list-row.swift`: Selection plate, List row (design-system/molecules/selection-plate.md, design-system/molecules/list-row.md), 2 mentions.
- `app/native/sources/native-app/design-system/molecules/transcript-turn.swift`: Transcript turn (design-system/molecules/transcript-turn.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/action-panel.swift`: Action panel (design-system/organisms/action-panel.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/context-rail.swift`: Context rail (design-system/organisms/context-rail.md), 2 mentions.
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/meetings-folder-browser.swift`: Folder tile (design-system/organisms/folder-tile.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/person-card.swift`: Avatar stack, Person card (design-system/organisms/avatar-stack.md, design-system/organisms/person-card.md), 3 mentions.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 2 mentions.
- `app/native/sources/native-app/meeting-dropped-speaker-names-view.swift`: Meeting dropped speaker names screen, 1 mention.
- `app/native/sources/native-app/meeting-notes-outline.swift`: Meeting notes outline file, 1 mention.
- `app/native/sources/native-app/meeting-speaker-assignment-view.swift`: Meeting speaker assignment screen, 1 mention.
- `app/native/sources/native-app/meeting-speaker-lanes.swift`: Meeting speaker lanes file, 1 mention.
- `app/native/sources/native-app/meeting-templates-blocks-view.swift`: Meeting templates blocks screen, 1 mention.
- `app/native/sources/native-app/notes-block-editor.swift`: Notes block editor file, 1 mention.
- `app/native/sources/native-app/people-table.swift`: People table file, 2 mentions.
- `app/native/sources/native-app/person-card-view.swift`: Person card screen, 1 mention.
<!-- component-pages:where-used:end -->

## Gallery

![Avatar gallery](../../../../../assets/screenshots/components/dark/avatar.png)

Swift: `TranscriberAvatar(name:size:fontSize:isUnknown:)` in `design-system/atoms/avatar.swift`.

## Source

- [`avatar.swift`](avatar.swift)
