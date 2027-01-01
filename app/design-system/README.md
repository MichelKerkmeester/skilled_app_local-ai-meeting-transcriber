---
title: "Skilled Transcriber Design Reference"
description: "Visual reference for Skilled Transcriber's one Dark appearance, design tokens, brand assets and current UI constraints."
trigger_phrases:
  - "Skilled Transcriber design reference"
  - "design system tokens"
  - "visual language"
  - "brand assets"
importance_tier: normal
contextType: general
version: 1.0.0.0
---

# Skilled Transcriber design reference

One folder per part, page and guide opens the design system beside its code and picture.

## I want to see

| I want to see | Open |
|---|---|
| The components by layer | [Atoms](components/atoms/README.md), [Molecules](components/molecules/README.md), [Organisms](components/organisms/README.md) and [Tokens](components/tokens/README.md) |
| The app pages | [Pages](#pages) |
| The rules for the whole system | [Guides](#guides) |
| The styles and Raycast mapping | [mapping.md](styles/mapping.md), [Raycast reference](styles/raycast/DESIGN.md) and [Veil provenance](styles/veil-provenance.md) |
| The token export | [tokens.json](tokens/tokens.json) |
| The brand artwork and icons | [Brand assets](assets/brand/assets.json) and [Phosphor icons](assets/icons/phosphor/manifest.json) |
| The canonical style rules | [DESIGN.md](DESIGN.md) and its token tables |
| The designer start page | [START.md](START.md) |
| The HTML catalogue | [design-system.html](design-system.html) |

## What a folder holds

- `components/<layer>/<part>/` holds the `README.md`, the picture and the Swift code of a part.
- The README and the picture stand here as real files, so GitHub shows them. The page beside the Swift file is a link to this README.
- A token file or helper with no page beside its code has its own `README.md` in its folder.
- `pages/<page>/` holds its `README.md`, its Swift files under `code/` and its pictures under `screenshots/`.
- Swift files here are links. The code itself stands in `app/native/`.
- The picture library in `app/assets/screenshots/` links to the pictures here.
- You may add your own Markdown file to any folder. The scripts keep it and only repair its links.

## Keep it current

- A change to the app is done when this folder shows it too, in the same commit.
- Every folder has a README. A page has at least one picture.
- [The folder rule](../../sk-code--skilled-transcriber/sk-code-app/references/swiftui/design-system-folder.md) says what each kind of change owes.

## How a text wraps

- `TranscriberTextWrap` in `components/atoms` holds the two wrap modes of the app's own texts.
- Balance evens the lines of a text that wraps: headings, dialog titles and texts, empty states and notices.
- Pretty joins a lonely short last word of a longer text: setting descriptions, help lines and tooltips.
- Both keep the words a real Text and the size the plain text reports, so the container never moves.
- One-line and cut texts need nothing, and notes, the transcript, the editor, chat, the terminal, input fields, tables and list rows never take the part.

## How to change a text

- Start at [START.md](START.md) and open the row for your change.
- The words recipe is [change-words.md](../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md).
- Edit the component page or the words file it names in the same commit as the code.
- Never edit text between `component-pages` markers. The script writes those blocks.

## The three commands

```bash
python3 app/design-system/scripts/component-pages.py --apply
python3 app/design-system/scripts/component-pages.py --check
python3 app/design-system/scripts/check-readme-shape.py
```

- The first command fills the generated blocks, files new pictures and repairs the links.
- The second prints `issues 0` twice, once for links and once for blocks.
- The third prints `issues 0` and names any file, line and shape rule that fails.
- Give the third a path to check one file.

## Preview the HTML catalogue

Open [design-system.html](design-system.html) in a browser. For a local preview, run `cd app && python3 -m http.server 8767 --bind 127.0.0.1`, then open [the local preview](http://127.0.0.1:8767/design-system/design-system.html#typography).

## Pages

| Page |
|---|
| [Meetings](pages/meetings/README.md) |
| [Meeting](pages/meeting/README.md) |
| [Calendar](pages/calendar/README.md) |
| [People](pages/people/README.md) |
| [Folders](pages/folders/README.md) |
| [Dictionary](pages/dictionary/README.md) |
| [Templates](pages/templates/README.md) |
| [Dictations](pages/dictations/README.md) |
| [Insights](pages/insights/README.md) |
| [Chat](pages/chat/README.md) |
| [Search](pages/search/README.md) |
| [Terminal](pages/terminal/README.md) |
| [Models](pages/models/README.md) |
| [Settings](pages/settings/README.md) |
| [Shortcuts](pages/shortcuts/README.md) |
| [About](pages/about/README.md) |
| [Onboarding](pages/onboarding/README.md) |
| [Recording](pages/recording/README.md) |
| [Sidebar](pages/sidebar/README.md) |

## Guides

| Guide | It answers |
|---|---|
| [Visual language](guides/visual-language.md) | Style reference, type, feel and colour roles |
| [Tokens](guides/tokens.md) | Token tiers, export and source |
| [Sizes and zoom](guides/sizes-and-zoom.md) | Window zoom, rem tokens, length rule and size ladder |
| [Icons](guides/icons.md) | Phosphor glyphs, sizes, weights and composed badges |
| [Controls](guides/controls.md) | Control feedback, menus, editable tables, guided forms and pickers |
| [Brand](guides/brand.md) | Visible name and brand artwork |
| [Constraints](guides/constraints.md) | Source of truth, component manifest and activity pages |
| [Interface finder](guides/interface-finder.md) | How to run the hidden-window finder and read its weighted findings |

## All parts

<!-- component-pages:manifest-list:start -->
### atoms

- [Button](components/atoms/button/README.md) (`TranscriberButtonStyle`)
- [Floating glass button](components/atoms/floating-glass-button/README.md) (`TranscriberFloatingGlassButtonStyle`)
- [Text button](components/atoms/text-button/README.md) (`TranscriberTextButton`)
- [Badge](components/atoms/badge/README.md) (`TranscriberBadge`)
- [Icon](components/atoms/icon/README.md) (`TranscriberIcon`)
- [Stored icon](components/atoms/stored-icon/README.md) (`TranscriberStoredIcon`)
- [Key cap](components/atoms/key-cap/README.md) (`TranscriberKeyCap`)
- [Shortcut hint](components/atoms/shortcut-hint/README.md) (`TranscriberShortcutHint`)
- [Avatar](components/atoms/avatar/README.md) (`TranscriberAvatar`)
- [Switch](components/atoms/switch/README.md) (`TranscriberSwitchStyle`)
- [Zoomed checkbox](components/atoms/zoomed-checkbox/README.md) (`ZoomedCheckboxStyle`)
- [Icon button](components/atoms/icon-button/README.md) (`TranscriberIconButtonStyle`)
- [Icon label](components/atoms/icon-label/README.md) (`TranscriberIconLabelStyle`)
- [Field](components/atoms/field/README.md) (`TranscriberFieldStyle`)
- [Brand mark](components/atoms/brand-mark/README.md) (`TranscriberBrandMark`)
- [Divider](components/atoms/divider/README.md) (`TranscriberDivider`)
- [Trigger chrome](components/atoms/trigger-chrome/README.md) (`TranscriberTriggerChrome`)
- [Time link](components/atoms/time-link/README.md) (`TranscriberTimeLink`)
- [Update badge](components/atoms/update-badge/README.md) (`TranscriberUpdateBadge`)
- [Phosphor icon](components/atoms/phosphor-icon/README.md) (`TranscriberPhosphorIcon`)
- [Shimmer](components/atoms/shimmer/README.md) (`TranscriberShimmer`)

### molecules

- [Drop area](components/molecules/drop-area/README.md) (`TranscriberDropArea`)
- [Selection plate](components/molecules/selection-plate/README.md) (`TranscriberSelectionPlate`)
- [List row](components/molecules/list-row/README.md) (`TranscriberListRow`)
- [List section header](components/molecules/section-header/README.md) (`TranscriberListSectionHeader`)
- [Choice chip](components/molecules/choice-chip/README.md) (`TranscriberChoiceChip`)
- [Close button](components/molecules/close-button/README.md) (`TranscriberCloseButton`)
- [Scope chip](components/molecules/scope-chip/README.md) (`TranscriberScopeChipLabel`)
- [Form section header](components/molecules/form-section-header/README.md) (`TranscriberFormSectionHeader`)
- [Callout](components/molecules/callout/README.md) (`TranscriberCallout`)
- [Tag group](components/molecules/tag-group/README.md) (`TranscriberTagGroup`)
- [Popover title](components/molecules/popover-title/README.md) (`TranscriberPopoverTitle`)
- [Segmented control](components/molecules/segmented-control/README.md) (`TranscriberSegmentedControl`)
- [Underline tabs](components/molecules/underline-tabs/README.md) (`TranscriberUnderlineTabs`)
- [Stepped slider](components/molecules/stepped-slider/README.md) (`TranscriberSteppedSlider`)
- [Search field](components/molecules/search-field/README.md) (`TranscriberSearchField`)
- [Search bar](components/molecules/search-bar/README.md) (`TranscriberSearchBar`)
- [Empty state](components/molecules/empty-state/README.md) (`TranscriberEmptyState`)
- [Slider](components/molecules/slider/README.md) (`TranscriberSlider`)
- [Drag plate](components/molecules/drag-plate/README.md) (`TranscriberDragPlate`)
- [Drop outline](components/molecules/drop-outline/README.md) (`TranscriberDropOutline`)
- [Overlay dismiss layer](components/molecules/overlay-dismiss-layer/README.md) (`TranscriberOverlayDismissLayer`)
- [Text area](components/molecules/text-area/README.md) (`TranscriberTextAreaChrome`)
- [Page bar](components/molecules/page-bar/README.md) (`TranscriberPageBar`)
- [Event card](components/molecules/event-card/README.md) (`TranscriberEventCard`)
- [Pane divider](components/molecules/pane-divider/README.md) (`TranscriberPaneDivider`)
- [Pane header](components/molecules/pane-header/README.md) (`TranscriberPaneHeader`)
- [Notice](components/molecules/notice/README.md) (`TranscriberNotice`)
- [Progress bar](components/molecules/progress-bar/README.md) (`TranscriberProgressBar`)
- [Skeleton row](components/molecules/skeleton-row/README.md) (`TranscriberSkeletonRows`)
- [Menu label](components/molecules/menu-label/README.md) (`TranscriberMenuLabel`)
- [Selectable card](components/molecules/selectable-card/README.md) (`TranscriberSelectableCardStyle`)
- [Search highlight](components/molecules/search-highlight/README.md) (`TranscriberSearchHighlight`)
- [Setup steps](components/molecules/setup-steps/README.md) (`TranscriberSetupSteps`)
- [Decision row](components/molecules/decision-row/README.md) (`TranscriberDecisionRow`)
- [Action item row](components/molecules/action-item-row/README.md) (`TranscriberActionItemRow`)
- [Transcript turn](components/molecules/transcript-turn/README.md) (`TranscriberTranscriptTurn`)
- [Starting bar](components/molecules/starting-bar/README.md) (`TranscriberStartingBar`)
- [Block handle](components/molecules/block-handle/README.md) (`TranscriberBlockHandle`)
- [Page actions](components/molecules/page-actions/README.md) (`TranscriberPageActions`)
- [Sparkline](components/molecules/sparkline/README.md) (`TranscriberSparkline`)
- [Stat strip](components/molecules/stat-strip/README.md) (`TranscriberStatStrip`)
- [Line-numbered editor](components/molecules/line-numbered-editor/README.md) (`TranscriberLineNumberedEditor`)
- [Sample notes preview](components/molecules/sample-notes-preview/README.md) (`TranscriberSampleNotesPreview`)
- [Sheet footer](components/molecules/sheet-footer/README.md) (`TranscriberSheetFooter`)
- [Capture mode switch](components/molecules/capture-mode-switch/README.md) (`MeetingCaptureModeSwitch`)
- [Creation actions](components/molecules/creation-actions/README.md) (`TranscriberCreationActions`)
- [Stats line](components/molecules/stats-line/README.md) (`TranscriberStatsLine`)
- [Model picker header](components/molecules/model-picker-header/README.md) (`TranscriberModelPickerHeader`)
- [Model uses](components/molecules/model-uses/README.md) (`TranscriberModelUseList`)
- [Disclosure](components/molecules/disclosure/README.md) (`TranscriberDisclosure`)
- [Activity row](components/molecules/activity-row/README.md) (`TranscriberActivityRow`)
- [Source passage](components/molecules/source-passage/README.md) (`TranscriberSourcePassage`)
- [Message](components/molecules/message/README.md) (`TranscriberMessage`)
- [Attachment](components/molecules/attachment/README.md) (`TranscriberAttachment`)
- [Attachment preview](components/molecules/attachment-preview/README.md) (`TranscriberAttachmentPreview`)
- [Tool](components/molecules/tool/README.md) (`TranscriberTool`)

### organisms

- [Action bar](components/organisms/action-bar/README.md) (`TranscriberActionBar`)
- [Setting control](components/organisms/setting-control/README.md) (`TranscriberSettingControl`)
- [Settings form skeleton](components/organisms/settings-form-skeleton/README.md) (`SettingsFormSkeleton`)
- [Action panel](components/organisms/action-panel/README.md) (`TranscriberActionPanel`)
- [Pull-down button](components/organisms/pull-down-button/README.md) (`TranscriberMenuButton`)
- [Meeting model control](components/organisms/meeting-model-control/README.md) (`MeetingModelControl`)
- [Menu trigger](components/organisms/menu-trigger/README.md) (`TranscriberMenuTrigger`)
- [Context menu](components/organisms/context-menu/README.md) (`TranscriberItemContextMenuPresenter`)
- [Editable table](components/organisms/editable-table/README.md) (`TranscriberEditableTable`)
- [Sort chip](components/organisms/sort-chip/README.md) (`TranscriberSortChip`)
- [Folder tile](components/organisms/folder-tile/README.md) (`FolderTile`)
- [Folder tree row](components/organisms/folder-tree-row/README.md) (`TranscriberFolderTreeRow`)
- [Path bar](components/organisms/path-bar/README.md) (`TranscriberPathBar`)
- [Avatar stack](components/organisms/avatar-stack/README.md) (`TranscriberAvatarStack`)
- [Person card](components/organisms/person-card/README.md) (`TranscriberPersonCard`)
- [Pop-up button](components/organisms/pop-up-button/README.md) (`TranscriberPopUpButton`)
- [Dialog](components/organisms/dialog/README.md) (`TranscriberConfirmationCard`)
- [Date field](components/organisms/date-field/README.md) (`TranscriberDateField`)
- [Calendar](components/organisms/calendar/README.md) (`TranscriberCalendarPanelView`)
- [Month grid](components/organisms/month-grid/README.md) (`TranscriberMonthGrid`)
- [Sidebar](components/organisms/sidebar/README.md) (`SidebarView`)
- [Sidebar overlay](components/organisms/sidebar-overlay/README.md) (`DashboardSidebarOverlay`)
- [Panel button](components/organisms/panel-button/README.md) (`TranscriberPanelButton`)
- [Detail pane](components/organisms/detail-pane/README.md) (`TranscriberDetailPane`)
- [Side panel](components/organisms/side-panel/README.md) (`TranscriberSidePanel`)
- [Card](components/organisms/card/README.md) (`TranscriberCard`)
- [Player controls](components/organisms/player-controls/README.md) (`TranscriberPlayerControls`)
- [List screen](components/organisms/list-screen/README.md) (`TranscriberListScreen`)
- [Recording bar](components/organisms/recording-bar/README.md) (`TranscriberRecordingBar`)
- [Context rail](components/organisms/context-rail/README.md) (`TranscriberContextRail`)
- [Notes toolbar](components/organisms/notes-toolbar/README.md) (`TranscriberNotesToolbar`)
- [Selection bubble](components/organisms/selection-bubble/README.md) (`TranscriberSelectionBubble`)
- [Bar chart](components/organisms/bar-chart/README.md) (`TranscriberBarChart`)
- [Line chart](components/organisms/line-chart/README.md) (`TranscriberLineChart`)
- [Calendar heatmap](components/organisms/calendar-heatmap/README.md) (`TranscriberCalendarHeatmap`)
- [Donut chart](components/organisms/donut-chart/README.md) (`TranscriberDonutChart`)
- [Achievement badge](components/organisms/achievement-badge/README.md) (`AchievementBadge`)
- [Achievement card](components/organisms/achievement-card/README.md) (`AchievementCard`)
- [Achievement gallery](components/organisms/achievement-gallery/README.md) (`AchievementGallery`)
- [Call notice](components/organisms/call-notice/README.md) (`TranscriberCallNotice`)
- [Meeting now overlay](components/organisms/meeting-now-overlay/README.md) (`MeetingNowOverlay`)
- [Notch instruction](components/organisms/notch-instruction/README.md) (`NotchLiveInstructionView`)
- [Recording indicator style picker](components/organisms/recording-indicator-style-picker/README.md) (`RecordingIndicatorStylePicker`)
- [Reasoning](components/organisms/reasoning/README.md) (`TranscriberReasoning`)
- [Markdown box](components/organisms/markdown-box/README.md) (`TranscriberMarkdownBox`)
- [Markdown response](components/organisms/markdown-response/README.md) (`TranscriberMarkdownResponse`)
<!-- component-pages:manifest-list:end -->
