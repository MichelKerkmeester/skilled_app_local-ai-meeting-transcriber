# Divider

The one hairline rule between sections, rows and columns. Tier 1, a single component. Follows the Raycast hairline rule, one point of a semantic border role rather than a shadow.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `orientation` | `TranscriberDivider.Orientation` | `.horizontal` | The direction the divider runs. | stored property |
| `tone` | `TranscriberDivider.Tone` | `.surface` | The tone the part takes. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** One slot, the rule itself. A horizontal divider fills its container at one point in `TranscriberTheme.hairline`. A vertical divider fills its height at one point. The rule is hidden from VoiceOver.

**Variants and sizes.** Two axes: `orientation` (`horizontal`, `vertical`) and `tone` (`surface`, `list`). `tone` chooses `surface` (`surfaceBorder`) for a rule inside a raised surface or between cards, or `list` (`listHairline`) for a list search bar or between list columns. There is one thickness, the hairline role, which does not scale with zoom.

**States.** Rest only. It is not a control and has no interaction state.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern, static decorative content. It is hidden from assistive technology. A separation that carries meaning, such as a required boundary, is named by the surrounding text instead.

**Usage.**

- Use it for a hairline rule between Settings rows, card sections or columns.
- Use `SettingsDivider` inside settings rows so the form style keeps its list hairline.
- Use a `Rectangle` only for a decorative rule that is not a section divider, with a named local token.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/about-acknowledgements.swift`: About acknowledgements file, 3 mentions.
- `app/native/sources/native-app/activity-list-components.swift`: Activity list components file, 1 mention.
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 3 mentions.
- `app/native/sources/native-app/chat-docked-column.swift`: Chat docked column file, 1 mention.
- `app/native/sources/native-app/chat-page-view.swift`: Chat screen, 1 mention.
- `app/native/sources/native-app/chat-source-pane.swift`: Chat source pane file, 1 mention.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 1 mention.
- `app/native/sources/native-app/design-system/molecules/page-bar.swift`: Page bar (design-system/molecules/page-bar.md), 1 mention.
- `app/native/sources/native-app/design-system/molecules/sheet-footer.swift`: Sheet footer (design-system/molecules/sheet-footer.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/achievement-card.swift`: Achievement badge, Achievement card, Achievement gallery (design-system/organisms/achievement-badge.md, design-system/organisms/achievement-card.md, design-system/organisms/achievement-gallery.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/context-rail.swift`: Context rail (design-system/organisms/context-rail.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/detail-pane.swift`: Detail pane (design-system/organisms/detail-pane.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/editable-table.swift`: Editable table (design-system/organisms/editable-table.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/meeting-now-overlay.swift`: Meeting now overlay (design-system/organisms/meeting-now-overlay.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/notch-instruction.swift`: Notch instruction (design-system/organisms/notch-instruction.md), 1 mention.
- `app/native/sources/native-app/design-system/organisms/setting-row.swift`: Settings form skeleton (design-system/organisms/settings-form-skeleton.md), 1 mention.
- `app/native/sources/native-app/dictionary-review-view.swift`: Dictionary review screen, 3 mentions.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 2 mentions.
- `app/native/sources/native-app/folders-page.swift`: Folders screen, 2 mentions.
- `app/native/sources/native-app/granola-import-view.swift`: Granola import screen, 2 mentions.
- `app/native/sources/native-app/insights-ranking-view.swift`: Insights ranking screen, 1 mention.
- `app/native/sources/native-app/iphone-bridge-card.swift`: Iphone bridge card file, 1 mention.
- `app/native/sources/native-app/meeting-media-view.swift`: Meeting media screen, 1 mention.
- `app/native/sources/native-app/meeting-notes-outline.swift`: Meeting notes outline file, 1 mention.
- `app/native/sources/native-app/meeting-participants-view.swift`: Meeting participants screen, 2 mentions.
- `app/native/sources/native-app/meeting-screen-source-picker.swift`: Meeting screen source picker file, 1 mention.
- `app/native/sources/native-app/meeting-templates-manager-view.swift`: Meeting templates manager screen, 1 mention.
- `app/native/sources/native-app/meetings-view.swift`: Meetings screen, 3 mentions.
- `app/native/sources/native-app/onboarding-view.swift`: Onboarding screen, 1 mention.
- `app/native/sources/native-app/people-table.swift`: People table file, 1 mention.
- `app/native/sources/native-app/people-view.swift`: People screen, 1 mention.
- `app/native/sources/native-app/recording-confirmation.swift`: Recording confirmation file, 1 mention.
- `app/native/sources/native-app/search-results-view.swift`: Search results screen, 1 mention.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 1 mention.
- `app/native/sources/native-app/terminal-meeting-list.swift`: Terminal meeting list file, 2 mentions.
- `app/native/sources/native-app/terminal-page-view.swift`: Terminal screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Divider gallery](../../../../../assets/screenshots/components/dark/divider.png)

Swift: `TranscriberDivider(orientation:tone:)` in `design-system/atoms/divider.swift`.

## Source

- [`divider.swift`](divider.swift)
