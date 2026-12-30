# Divider

The one hairline rule between sections, rows and columns.

![Divider gallery](divider.png)

| Fact | Value |
|---|---|
| Layer | Atom |
| Kind | Single part |
| Swift type | `TranscriberDivider` |
| Code | [`divider.swift`](../../../../native/sources/native-app/design-system/atoms/divider.swift) |
| Based on | Raycast hairline, [Untitled UI's public content dividers page](https://www.untitledui.com/react/components/content-dividers) (public page, not in the open library) |
| Made for this app | One point hairline on three edge roles. |

## When to use it

### Use it for

- A hairline rule between Settings rows, card sections or columns.

### Use something else

- A rule inside a settings row: `SettingsDivider`, so the form style keeps its list hairline.

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| The rule | A horizontal or vertical hairline at `hairline`, 1 point | No |

- The tone chooses a semantic border role, never a raw colour.

## Variants

### Orientation

| Value | Looks like | Use it for |
|---|---|---|
| `horizontal` | A rule across the container width, the default | A rule between rows or sections |
| `vertical` | A rule down the full height | A rule between columns |

### Tone

| Value | Role | Use it for |
|---|---|---|
| `surface` | `surfaceBorder` | A rule inside a raised surface or between cards, the default |
| `list` | `listHairline` | A list search bar or between list columns |
| `trace` | `dictationDivider` | Between a dictation text and its computer use trace in an open row |

## States

- Rest only. It is not a control and has no interaction state.

## Keyboard and VoiceOver

### Keyboard

- None. A divider takes no focus.

### VoiceOver

- No widget pattern. It is static decorative content and hidden from assistive technology.
- A separation that carries meaning, such as a required boundary, is named by the surrounding text instead.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `orientation` | `TranscriberDivider.Orientation` | `.horizontal` | The direction the divider runs. |
| `tone` | `TranscriberDivider.Tone` | `.surface` | The tone the part takes. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `surfaceBorder` | `#FFFFFF at 0.19` | The hairline edge of a card or a divider. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `dictationDivider` | `#FFFFFF at 0.05` | The rule between a dictation text and its computer use trace in an open row: the system divider colour at the medium plain strength. |
| `hairline` | `1 px` | A one point rule at every zoom. |
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Activity feed screen: `activity-feed-view.swift`
- Agent terminal screen: `agent-terminal-screen.swift`
- Calendar screen panel screen: `calendar-screen-panel-view.swift`
- Calendar screen: `calendar-page-view.swift`
- Calendar screen: `calendar-screen.swift`
- Chat screen: `chat-page-view.swift`
- Chat skills manager screen: `chat-skills-manager-view.swift`
- Components screen: `design-system/components-screen.swift`
- Dashboard root screen: `dashboard-root-view.swift`
- Dictation row screen: `dictation-row-view.swift`
- Dictations screen: `dictations-view.swift`
- Dictionary review screen: `dictionary-review-view.swift`
- Dictionary screen: `dictionary-view.swift`
- Dictionary word detail screen: `dictionary-word-detail-view.swift`
- Folders screen: `folders-page.swift`
- Import meetings screen: `import-meetings-view.swift`
- Insights ranking screen: `insights-ranking-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting list item screen: `meeting-list-item-view.swift`
- Meeting media screen: `meeting-media-view.swift`
- Meeting notes screen: `meeting-notes-view.swift`
- Meeting participants screen: `meeting-participants-view.swift`
- Meeting templates blocks screen: `meeting-templates-blocks-view.swift`
- Meeting templates manager screen: `meeting-templates-manager-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Meeting transcript player screen: `meeting-transcript-player-view.swift`
- Meetings week screen: `meetings-week-view.swift`
- Models compare screen: `models-compare-view.swift`
- Models screen: `models-view.swift`
- Onboarding screen: `onboarding-view.swift`
- People screen: `people-view.swift`
- Person card screen: `person-card-view.swift`
- Person details screen: `person-details-view.swift`
- Person voice detail screen: `person-voice-detail-view.swift`
- Search results screen: `search-results-view.swift`
- Settings screen: `settings-page.swift`
- Terminal screen: `terminal-page-view.swift`

### Parts

- [Achievement badge](../../organisms/achievement-badge/README.md), [Achievement card](../../organisms/achievement-card/README.md), [Achievement gallery](../../organisms/achievement-gallery/README.md)
- [Action bar](../../organisms/action-bar/README.md)
- [Action item row](../../molecules/action-item-row/README.md)
- [Context rail](../../organisms/context-rail/README.md)
- [Date field](../../organisms/date-field/README.md), [Calendar](../../organisms/calendar/README.md)
- [Decision row](../../molecules/decision-row/README.md)
- [Detail pane](../../organisms/detail-pane/README.md)
- [Editable table](../../organisms/editable-table/README.md)
- [Folder tile](../../organisms/folder-tile/README.md)
- [Folder tree row](../../organisms/folder-tree-row/README.md)
- [Line-numbered editor](../../molecules/line-numbered-editor/README.md)
- [List section header](../../molecules/section-header/README.md)
- [Meeting now overlay](../../organisms/meeting-now-overlay/README.md)
- [Model uses](../../molecules/model-uses/README.md)
- [Notch instruction](../../organisms/notch-instruction/README.md)
- [Notice](../../molecules/notice/README.md)
- [Page bar](../../molecules/page-bar/README.md)
- [Pane header](../../molecules/pane-header/README.md)
- [Path bar](../../organisms/path-bar/README.md)
- [Recording bar](../../organisms/recording-bar/README.md)
- [Sample notes preview](../../molecules/sample-notes-preview/README.md)
- [Segmented control](../../molecules/segmented-control/README.md)
- [Settings form skeleton](../../organisms/settings-form-skeleton/README.md)
- [Setup steps](../../molecules/setup-steps/README.md)
- [Sheet footer](../../molecules/sheet-footer/README.md)
- [Side panel](../../organisms/side-panel/README.md)
- [Sidebar](../../organisms/sidebar/README.md)
- [Skeleton row](../../molecules/skeleton-row/README.md)
- [Starting bar](../../molecules/starting-bar/README.md)
- [Underline tabs](../../molecules/underline-tabs/README.md)

### Other files

- About acknowledgements file: `about-acknowledgements.swift`
- Calendar integration views file: `calendar-integration-views.swift`
- Calendar screen drag layer file: `calendar-screen-drag-layer.swift`
- Calendar screen event form file: `calendar-screen-event-form.swift`
- Calendar screen question card file: `calendar-screen-question-card.swift`
- Chat answer parts file: `chat-answer-parts.swift`
- Chat docked column file: `chat-docked-column.swift`
- Chat popover chrome file: `chat-popover-chrome.swift`
- Chat source pane file: `chat-source-pane.swift`
- Chat window controller file: `chat-window-controller.swift`
- Folders panel file: `folders-panel.swift`
- Global search panel file: `global-search-panel.swift`
- Insights card editing file: `insights-card-editing.swift`
- Iphone bridge card file: `iphone-bridge-card.swift`
- List components file: `list-components.swift`
- Meeting chat scope picker file: `meeting-chat-scope-picker.swift`
- Meeting model surfaces file: `meeting-model-surfaces.swift`
- Meeting notes outline file: `meeting-notes-outline.swift`
- Meeting screen source picker file: `meeting-screen-source-picker.swift`
- Meetings list layout file: `meetings-list-layout.swift`
- Notes block editor file: `notes-block-editor.swift`
- Notes drawn blocks file: `notes-drawn-blocks.swift`
- People table file: `people-table.swift`
- Recording confirmation file: `recording-confirmation.swift`
- Terminal meeting list file: `terminal-meeting-list.swift`
- Voice test card file: `voice-test-card.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- A one point rule in `listHairline` or `surfaceBorder` is this part.
- `scripts/checks/check_design_source.py` fails on a `Rectangle` drawn by hand in one of those two colours.
- A shorter rule takes its length from the caller: `.frame(height:)` when vertical, `.frame(width:)` when horizontal.
- A rule in another colour, such as a warning edge, uses a `Rectangle` with a named token.
