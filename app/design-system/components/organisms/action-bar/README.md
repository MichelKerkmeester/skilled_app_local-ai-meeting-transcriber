# Action bar

The header row of a page, the foot of a panel or the onboarding footer.

![Action bar gallery](action-bar.png)

| Fact | Value |
|---|---|
| Layer | Organism |
| Kind | Single part |
| Swift type | `TranscriberActionBar` |
| Code | [`action-bar.swift`](../../../../native/sources/native-app/design-system/organisms/action-bar.swift) |
| Based on | [Untitled UI button groups](https://www.untitledui.com/react/components/button-groups), with Raycast ActionBar |
| Made for this app | One footer with the actions of the page and their keys. |

## When to use it

### Use it for

- The `list` style as header of every list page: Meetings, Dictations, People, Dictionary, Templates, Models, Shortcuts and Insights.
- The dashboard's list screens, drawn once along the top of the detail column.
- The meeting page header, directly under its path bar on every meeting state. Never put its bar along the bottom edge.
- The foot of a floating surface or a side column, such as global search and the chat history column.
- An edit in place, with an `editSession` from `TranscriberEditSession.draft`.
- The `setup` style for the onboarding footer on every view.

### Use something else

- A toast or invitation inside the list bar: [Notice](../../molecules/notice/README.md).
- The full Command-K commands: [Action panel](../action-panel/README.md).

## Anatomy

| Slot | Holds | Optional |
|---|---|---|
| Back | `backLabel` with `onBack`, a quiet button before the glyph and the title | Yes |
| Title glyph | `titleSymbol`, or `detailSymbol` when no title symbol stands | Yes |
| Title | The page name in `calloutSemibold` | Yes |
| Context or detail | A divider and the `context` or `detail` in `textRow` | Yes |
| Saved status | A status word and its check glyph | Yes |
| History | Bare Undo and Redo buttons | Yes |
| Notice | A standing view such as a formatting invitation | Yes |
| Toast | `toast` with `toastActionLabel` through a Notice. `toastWarns` adds the warning mark | Yes |
| Primary | The primary action, quiet or filled | Yes |
| Secondary | A second quiet action | Yes |
| Hint | A standing key hint | Yes |
| Page action | The page's own filled action | Yes |
| Ask | Ask with its key cap | Yes |
| Actions | Actions with its key cap, in the pressed face while its panel stands open | Yes |
| Close | Close with Escape | Yes |
| Draft status | Editing, Unsaved or Saving… and the error count | Yes |
| Edit buttons | Cancel and Save | Yes |
| Item actions | Actions on marked items in place of the page actions | Yes |
| Setup leading | A secondary button with an optional back arrow | Yes |
| Setup quiet | A text-only skip action | Yes |
| Setup primary | A button of `setupPrimaryKind` with an optional forward arrow | Yes |

- The label uses `calloutSemibold` and scales once with window zoom.
- The left slot reads in one order. It holds the back button where one stands, then the title glyph and title.
- Context or detail, the saved status, Undo and Redo, and a standing notice follow in that order.
- The glyph uses `glyphMedium` in `textTertiary`. The title follows it.
- The saved status takes a check glyph and a status word in `textTertiary`.
- Undo and Redo draw as two bare compact icon buttons with arrow glyphs.
- The glyph and the title stay in every form.
- While `shimmersTitle` is set, the title shimmers in `textTertiary` where it always stands. The glyph and first letter do not move.

## Variants

### Style

| Value | Looks like | Use it for |
|---|---|---|
| `list` | A 38 point bar with the label on the left and actions on the right | Page headers and panel feet |
| `setup` | A 71 point raised bar with leading, quiet and primary slots | The onboarding footer |

### Placement

| Value | Looks like | Use it for |
|---|---|---|
| `header` | `backgroundBase` with no rule, joined to the header beneath it | The first row of a page with its own header row |
| `headerWithRule` | `backgroundBase` with a bottom `listHairline` | A page with no header row, such as Templates, Models and Insights |
| `footer` | `backgroundRaised` with a top hairline, and `detail` in place of the title | The foot of a floating panel or side column |

### Primary prominence

| Value | Looks like | Use it for |
|---|---|---|
| `quiet` | A quiet label with its key cap | Every list page |
| `filled` | A filled primary button | A page whose one job it is, such as the empty Templates page |

### Actions

| Value | Looks like | Use it for |
|---|---|---|
| `showsActions` true | The Actions button joins Ask | Every screen today |
| `showsActions` false | No Actions button | A section under a page header that already carries Actions |

## Sizes

- `list`: 38 points high by default from `TranscriberActionBar.height`. A caller may pass `barHeight` 36 for the compact chat history footer.
- `setup`: 71 points high from `SetupMetrics.barHeight`.
- A two-line bar adds a 38 point line for each extra line.

## States

| State | What changes |
|---|---|
| Rest, hover, pressed, focused | The shared button styles draw each control. |
| Disabled quiet action | No plate or border. The word takes `textTertiary` and the key cap takes `disabledGraphic` opacity. |
| Disabled setup action | The shared button style disabled look. |
| Edit session | The status moves through editing, unsaved and saving. |
| No history step | Undo or Redo is disabled and draws its glyph in `textTertiary`. |

- Save is a bordered disabled button until an unsaved valid change has no errors.
- Cancel is disabled while saving and when `hasSomethingToCancel` is false.
- The key cap of a disabled Save is muted with `disabledGraphic`.
- The bar itself has no interaction state.

## Behaviour

### List label

- The toast from `TranscriberNotice` takes the label's place while it shows.
- In a `footer`, the `detail` stands in place of the title.
- `detailSymbol` gives a bar without `titleSymbol` its leading glyph before the title.

### Actions

- The right side holds primary, secondary, hint, page action, Ask, Actions and optional Close. Dividers stand between the groups.
- Ask takes Command-J, Actions takes Command-K and Close takes Escape.
- Each action is a quiet button in `captionMedium` with a `TranscriberShortcutHint`. Every action takes `textRow`, also the main one, and disabled control text takes `textTertiary`.
- Actions stand 8 points apart. One divider parts the page's own actions from the shared actions.
- While a page panel stands open under Actions, the trigger takes the pressed wash and the strong edge of an open panel. A page passes its panel state in `actionsOpen`.
- `primaryShortcut` chooses the primary key cap, or none.
- A secondary action shows with its label alone when it has no shortcut, as Edit word does on Dictionary.
- `askLabel` changes the words on Ask for a page that asks about one chosen thing. The screen answers the press itself.

### Room

- A header bar fits the page width through `ViewThatFits`. It gives up, in order: the notice, the key hint, the key caps, the second action, then the context or detail.
- The page name, the primary action and Actions always stay.
- VoiceOver still reads the context after the title when the text drops.
- When one line cannot hold Ask, the name takes a line of its own above the actions. Ask leaves only where that second line cannot hold it either.
- A key cap that left does not come back on the second line. The second action does come back without its cap and leaves only where the line cannot hold it.
### Marked items

- `itemActions` replaces the page actions while items are marked, such as Clear, Delete…, Add tag and Set match. None leaves for room, and the bar takes the second line instead.
- An item action that opens choices draws a caret. It draws its key cap instead where the page answers that key, as Return does for Set match on Dictionary.
- An item action may carry a glyph before its words with `symbol`. The Chat page bar uses it for Chat history, Skills and Settings.
- A bar with no `onAsk` draws without Ask. `askEnabled: false` keeps Ask in place, dims it and takes no press. A hint with no `hintShortcut` keeps its word and draws no cap.

### Footer

- A `footer` bar takes the shorter forms and never drops Ask or Close.
- It adds no least gap beyond the two 8 point spacings.
- A narrow history column therefore keeps its key cap.

### Open draft

- While an `editSession` is open the left slot reads title, context and draft status. The status is a `warningText` dot and Unsaved, or plain Editing or Saving… in `textTertiary`.
- An error count stands in `destructiveText` and jumps to the first problem when pressed.
- The right side swaps its hint, secondary and primary actions for Cancel with Escape and Save with Command-S. Save stays bordered while unsaved, with Unsaved and its dot beside it.
- A session may name another save key and lead with Save through `saveFirst`, as the People details form does with Command-Return.
- When the content does not fit, the key caps leave first. Then the label takes a 38 point line above the actions, and each line picks its own form.
- The label line drops the item name whole and keeps the field. Only a line still too narrow cuts the page name at its end.
- The action line gives up Ask only where it cannot hold Ask beside Cancel, Save and Actions. Every page that passes `onAsk` still lists an Ask row in its panel.
- A bar with `itemActions` takes the same two lines.

### Page action

- A page may pass `pageActionLabel` and `onPageAction` for its one main way in, such as Save image on Insights. The `pageActionSymbol` defaults to plus.
- The bar draws a regular primary button with its glyph before Ask and Actions, with a divider after it.
- `pageActionKind` draws it bordered on a page whose empty state already holds the filled button.
- Use it for the page's own action that should always show. Never use it for a selection's action, which stays the quiet primary with its key cap.

### Setup

- `setupLeadingLabel`, `setupQuietLabel` and `setupPrimaryLabel` each show their slot when set and can be enabled or hidden.
- `setupLeadingShowsArrow` adds the back arrow and `setupPrimaryShowsArrow` the forward arrow.
- `setupPrimaryKind` chooses the kind of the primary button.
- `setupPrimaryIsDefault` lets Return run the setup button with no key cap beside it.
- `trailingInset` ends the bar on the edge of a page's rows. The Meetings page takes 16, so its last key cap ends 20 from the edge.
- `hintIsNote` draws the hint as gray words with no button, for what nothing can press, such as Drop to move.

## Keyboard and VoiceOver

### Keyboard

- Each action is a native button whose accessibility label carries its shortcut in the list style.
- Return runs the primary action. Ask opens Chat and Actions opens the panel.
- Escape closes the panel when the screen names Close.
- The setup style keeps every action a visible native button, so no onboarding action is reachable only through a shortcut menu.

### VoiceOver

- The bar names the screen through its label.
- The title carries the header trait.
- A toast announces updates frequently.

## Properties

<!-- component-pages:properties:start -->
<details>
<summary><b>All 72 properties</b></summary>

| Property | Type | Default | Meaning |
|---|---|---|---|
| `title` | `String` | - | The title shown. |
| `detail` | `String?` | `nil` | The detail words under the main words. |
| `context` | `String?` | `nil` | The selected item after the title and a divider, such as the starter a page shows. The title stays visible, so the page keeps its name while an item is open. |
| `detailSymbol` | `TranscriberPhosphorName?` | `nil` | The leading glyph of a bar without a `titleSymbol`. |
| `titleSymbol` | `TranscriberPhosphorName?` | `nil` | The page's own glyph before the title. It stays in every form of the bar, also while a count, a context or an open draft stands beside the title. |
| `backLabel` | `String?` | `nil` | The place this page was opened from, drawn as a quiet back button before the glyph and the title, such as Meetings before a folder name. Nil draws no back button. |
| `onBack` | `() -> Void` | `{}` | Called when the reader goes back. |
| `shimmersTitle` | `Bool` | `false` | True while the name says that something is still running. It shimmers where the name always stands, so the glyph and the first letter do not move when the work starts or ends. |
| `toast` | `String?` | `nil` | The toast words shown in the bar, when one stands. |
| `toastActionLabel` | `String?` | `nil` | The label of the toast action, when one stands. |
| `onToastAction` | `() -> Void` | `{}` | Called when the toast action runs. |
| `toastWarns` | `Bool` | `false` | True for a toast that says something went wrong, which takes the warning mark. |
| `notice` | `AnyView?` | `nil` | A standing invitation with its own buttons, shown after the page label while no toast shows. It is the first thing a narrow header gives up. |
| `hintLabel` | `String?` | `nil` | A standing key hint the screen offers before its item actions, such as a label and its key. Without a key it keeps its word and draws no cap, as while a recorder would swallow it. |
| `hintIsNote` | `Bool` | `false` | True draws the hint as quiet words, for one that nothing can press. |
| `hintShortcut` | `TranscriberShortcut?` | `nil` | The shortcut shown on the hint action. |
| `onHint` | `() -> Void` | `{}` | Called when the hint action runs. |
| `secondaryLabel` | `String?` | `nil` | The second action. It shows whenever it has a label, with a key cap only when it has a key. |
| `secondaryShortcut` | `TranscriberShortcut?` | `nil` | The shortcut on the secondary action, when one stands. |
| `secondaryEnabled` | `Bool` | `true` | False while the second action has nothing to act on, such as Move without a selected meeting. The words stay in their place and dim, so the bar never shifts under the pointer. |
| `onSecondary` | `() -> Void` | `{}` | Called when the secondary action runs. |
| `itemActions` | `[TranscriberActionBarItem]` | `[]` | Actions on marked items, in place of the hint, secondary, primary and page actions. The `context` says how many are marked and stays with them. |
| `savedStatus` | `String?` | `nil` | A local saved status after the title, such as "Saved on this Mac" with its check glyph. |
| `savedStatusShowsCheck` | `Bool` | `true` | False while the saved status still says saving, so the check glyph follows the readback. |
| `history` | `TranscriberActionBarHistory?` | `nil` | Undo and Redo after the saved status, on a page whose text records its steps. |
| `hintInk` | `Color` | `TranscriberTheme.textRow` | The ink of the standing key hint, primary when the hint is the bar's main copying action. |
| `pageActionLabel` | `String?` | `nil` | The page's own creation action, drawn filled before Ask, such as New meeting. It is the one filled control in the bar, so a page passes it only for its main way in. |
| `pageActionSymbol` | `TranscriberPhosphorName` | `.plus` | The glyph of the page action. |
| `pageActionKind` | `TranscriberButtonStyle.Kind` | `.primary` | Bordered for a page whose empty state already holds the filled button. |
| `pageActionEnabled` | `Bool` | `true` | False while the page has nothing for the action to act on, so the button stays visible but inert. |
| `pageActionHelp` | `String` | `""` | What the action does, for a page whose button needs more words than its label. |
| `onPageAction` | `() -> Void` | `{}` | Called when the page action runs. |
| `primaryLabel` | `String?` | `nil` | The label of the primary action, when one stands. |
| `onPrimary` | `() -> Void` | `{}` | Called when the primary action runs. |
| `primaryEnabled` | `Bool` | `true` | False while the primary action has nothing to act on, so the button stays visible but inert. |
| `primaryShortcut` | `TranscriberShortcut?` | `.returnKey` | The key cap beside the primary action: Return for editing lists, Command-S in Preview, or nil for a button that names no key. |
| `primaryProminence` | `TranscriberActionBar.PrimaryProminence` | `.quiet` | How strongly the primary action stands out. |
| `primaryEscapeHint` | `Bool` | `false` | Kept for a caller that orients an edit. The bar never draws a bare Escape key cap: an open draft draws Cancel with its Escape word in `editButtons`. |
| `onAsk` | `(() -> Void)?` | `nil` | Called when the reader asks. |
| `askLabel` | `String` | `"Ask"` | The words on Ask, for a page that asks about one chosen thing. |
| `askEnabled` | `Bool` | `true` | False while the screen cannot open Chat, such as while it records a key. Ask stays in its place and dims, so the bar never shifts under the pointer. |
| `onActions` | `() -> Void` | `{}` | Called when the Actions menu runs. |
| `actionsOpen` | `Bool` | `false` | True while the page's Actions panel stands open, so the trigger wears the pressed face of an open panel instead of its resting quiet face. |
| `showsActions` | `Bool` | `true` | False for the bar of a section inside a page whose own header carries the one Actions button. The section's direct actions stay on its bar and join the page's panel. |
| `onClose` | `(() -> Void)?` | `nil` | A panel of its own names Escape last, "Close esc", as Raycast's window does. |
| `closeLabel` | `String` | `"Close"` | The word before the Escape key cap, "Close" unless a screen names it otherwise. |
| `actionsShortcut` | `TranscriberShortcut?` | `TranscriberShortcut("k", .command)` | The key cap beside Actions. A screen that is capturing keys passes nil, since pressing the named key would be captured instead of opening the panel. |
| `style` | `TranscriberActionBar.Style` | `.list` | The style step the part takes. |
| `placement` | `TranscriberActionBarPlacement` | `.header` | A page header by default, on list and document pages alike. Only floating panels and history columns pass `.footer`. |
| `setupLeadingLabel` | `String?` | `nil` | The setup leading action label, when one stands. |
| `setupLeadingShowsArrow` | `Bool` | `true` | Whether the setup leading action shows its arrow. |
| `setupLeadingEnabled` | `Bool` | `true` | Whether the setup leading action can run. |
| `onSetupLeading` | `() -> Void` | `{}` | Called when the setup leading action runs. |
| `setupQuietLabel` | `String?` | `nil` | The setup quiet action label, when one stands. |
| `setupQuietEnabled` | `Bool` | `true` | Whether the setup quiet action can run. |
| `onSetupQuiet` | `() -> Void` | `{}` | Called when the setup quiet action runs. |
| `setupPrimaryLabel` | `String?` | `nil` | The setup primary action label, when one stands. |
| `setupPrimaryShowsArrow` | `Bool` | `true` | Whether the setup primary action shows its arrow. |
| `setupPrimaryEnabled` | `Bool` | `true` | Whether the setup primary action can run. |
| `onSetupPrimary` | `() -> Void` | `{}` | Called when the setup primary action runs. |
| `setupPrimaryKind` | `TranscriberButtonStyle.Kind` | `.primary` | The button kind of the setup primary action. |
| `setupPrimaryIsDefault` | `Bool` | `false` | Lets Return run the setup button, with no key cap drawn beside it. |
| `editSession` | `TranscriberEditSession?` | `nil` | An open draft. While set, the bar shows the draft status after the title and Cancel and Save in place of the hint, secondary and primary actions. |
| `onSave` | `() -> Void` | `{}` | Called when the reader saves. |
| `onCancel` | `() -> Void` | `{}` | Called when the reader cancels. |
| `onShowError` | `() -> Void` | `{}` | Reveals and focuses the first problem when the error count is pressed. |
| `pictureFocusedSlot` | `TranscriberActionBarFocusedSlot?` | `nil` | Picks the one action a picture's forced focus rings. Nil rings the main action. |
| `barHeight` | `CGFloat` | `TranscriberActionBar.height` | The bar height in unzoomed points. The chat history footer keeps its compact 36 point bar. |
| `leadingInset` | `CGFloat?` | `nil` | The leading inset in unzoomed points, for a surface whose other lines start at another edge. Nil keeps the page bar inset of every page header. |
| `trailingInset` | `CGFloat?` | `nil` | The trailing inset in unzoomed points, for a page whose rows end at another edge. Nil keeps the page bar inset of every page header. |
| `showsQuietLeadingLabel` | `Bool` | `false` | True draws a footer label that stands in place of the name in the quiet caption face, for a panel whose foot only names a count. A header name keeps the standing semibold face either way. |
| `separatesSharedActions` | `Bool` | `false` | True puts a divider between the shared actions too, as a panel foot does between its Open, Actions and Close. The one divider after the page's own actions stays. |

</details>
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 33 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `SetupMetrics.spacing` | `spacing2 2 px, spacing3 3 px, spacing4 4 px, spacing5 5 px, spacing6 6 px, spacing8 8 px, spacing9 9 px, spacing10 10 px, spacing12 12 px, spacing14 14 px, spacing16 16 px, spacing20 20 px, spacing24 24 px, spacing32 32 px` | The spacing of setup footer actions. |
| `SetupMetrics.arrowSpacing` | `TranscriberStep.space8` | The spacing between setup footer arrows. |
| `SetupMetrics.backArrowSize` | `15` | The size of the setup back arrow. |
| `SetupMetrics.buttonTextSize` | `TranscriberStep.text13` | The font size of setup footer button text. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `SetupMetrics.controlHeight` | `32` | The height of a control in the setup window. |
| `SetupMetrics.quietSpacing` | `TranscriberStep.space8` | The spacing of quiet setup footer actions. |
| `SetupMetrics.quietTextSize` | `TranscriberStep.text13` | The font size of quiet setup footer text. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `SetupMetrics.forwardArrowSize` | `TranscriberStep.glyph16` | The size of the setup forward arrow. |
| `SetupMetrics.horizontalPadding` | `TranscriberStep.space32` | The horizontal padding in a setup form. |
| `SetupMetrics.barHeight` | `71` | The height of the bar in the setup window. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `barTitleInset` | `12 px` | The inset of the page bar title. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `NotesEditorMetrics.savedStatusGlyphSize` | `10` | The size of the saved status glyph. |
| `NotesEditorMetrics.savedStatusSize` | `TranscriberStep.text11` | The font size of the saved status words. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `captionMedium` | `fontSize 13 px, fontWeight 500` | The captionMedium type role at 13 points with medium weight. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
### Screens

- Calendar screen: `calendar-page-view.swift`
- Chat screen: `chat-page-view.swift`
- Components screen: `design-system/components-screen.swift`
- Dashboard root screen: `dashboard-root-view.swift`
- Dictionary screen: `dictionary-view.swift`
- Insights screen: `insights-view.swift`
- Meeting chat screen: `meeting-chat-view.swift`
- Meeting detail screen: `meeting-detail-view.swift`
- Meeting templates screen: `meeting-templates-view.swift`
- Settings screen: `settings-page.swift`
- Terminal screen: `terminal-page-view.swift`

### Other files

- Chat popover chrome file: `chat-popover-chrome.swift`
- Folder drag views file: `folder-drag-views.swift`
- Global search panel file: `global-search-panel.swift`
<!-- component-pages:where-used:end -->

## Notes for engineers

- Pass the bar's `placement` to `TranscriberActionPanelOverlay`, so the Command-K panel drops from a header bar or rises over a footer bar.
- Keep one Actions button on a screen. No screen passes `showsActions: false` today.
- Pass `editSession` from `TranscriberEditSession.draft` on every page that edits in place, Templates, People and Dictionary today. A form that saves as a whole passes its own save key and `saveFirst: true`.
- `primaryEscapeHint` is kept for a caller that orients an edit and draws nothing.
- `leadingInset` is in unzoomed points. Nil keeps the page bar inset.
- `showsQuietLeadingLabel` draws a footer label in place of the name in the caption face. A header name keeps the semibold face.
- `separatesSharedActions` puts a divider between the shared actions too, as a panel foot does between Open, Actions and Close.
