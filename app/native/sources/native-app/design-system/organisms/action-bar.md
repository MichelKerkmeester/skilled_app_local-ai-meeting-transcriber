# Action bar

The header row of a list page, joined to the page header under it, the header of a document page, the foot of a floating panel or history column, or the onboarding footer: a count, toast or notice with the item actions in the list style, or a leading secondary, quiet skip and trailing primary action in the setup style. Tier 1, a single component with two styles. Follows Raycast's ActionBar with the app's one action panel and Untitled UI's button group for the setup footer.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `title` | `String` | - | The title shown. | stored property |
| `detail` | `String?` | `nil` | The detail words under the main words. | stored property |
| `context` | `String?` | `nil` | The selected item after the title and a divider, such as the starter a page shows. The title stays visible, so the page keeps its name while an item is open. | stored property |
| `detailSymbol` | `TranscriberPhosphorName?` | `nil` | The leading glyph of a bar without a `titleSymbol`. | stored property |
| `titleSymbol` | `TranscriberPhosphorName?` | `nil` | The page's own glyph before the title. It stays in every form of the bar, also while a count, a context or an open draft stands beside the title. | stored property |
| `shimmersTitle` | `Bool` | `false` | True while the name says that something is still running. It shimmers where the name always stands, so the glyph and the first letter do not move when the work starts or ends. | stored property |
| `toast` | `String?` | `nil` | The toast words shown in the bar, when one stands. | stored property |
| `toastActionLabel` | `String?` | `nil` | The label of the toast action, when one stands. | stored property |
| `onToastAction` | `() -> Void` | `{}` | Called when the toast action runs. | stored property |
| `notice` | `AnyView?` | `nil` | A standing invitation with its own buttons, shown after the page label while no toast shows. It is the first thing a narrow header gives up. | stored property |
| `hintLabel` | `String?` | `nil` | A standing key hint the screen offers before its item actions, such as a label and its key. Without a key it keeps its word and draws no cap, as while a recorder would swallow it. | stored property |
| `hintShortcut` | `TranscriberShortcut?` | `nil` | The shortcut shown on the hint action. | stored property |
| `onHint` | `() -> Void` | `{}` | Called when the hint action runs. | stored property |
| `secondaryLabel` | `String?` | `nil` | The second action. It shows whenever it has a label, with a key cap only when it has a key. | stored property |
| `secondaryShortcut` | `TranscriberShortcut?` | `nil` | The shortcut on the secondary action, when one stands. | stored property |
| `secondaryEnabled` | `Bool` | `true` | False while the second action has nothing to act on, such as Move without a selected meeting. The words stay in their place and dim, so the bar never shifts under the pointer. | stored property |
| `onSecondary` | `() -> Void` | `{}` | Called when the secondary action runs. | stored property |
| `itemActions` | `[TranscriberActionBarItem]` | `[]` | Actions on marked items, in place of the hint, secondary, primary and page actions. The `context` says how many are marked and stays with them. | stored property |
| `savedStatus` | `String?` | `nil` | A local saved status after the title, such as "Saved on this Mac" with its check glyph. | stored property |
| `savedStatusShowsCheck` | `Bool` | `true` | False while the saved status still says saving, so the check glyph follows the readback. | stored property |
| `history` | `TranscriberActionBarHistory?` | `nil` | Undo and Redo after the saved status, on a page whose text records its steps. | stored property |
| `hintInk` | `Color` | `TranscriberTheme.textSecondary` | The ink of the standing key hint, primary when the hint is the bar's main copying action. | stored property |
| `pageActionLabel` | `String?` | `nil` | The page's own creation action, drawn filled before Ask, such as New meeting. It is the one filled control in the bar, so a page passes it only for its main way in. | stored property |
| `pageActionSymbol` | `TranscriberPhosphorName` | `.plus` | The glyph of the page action. | stored property |
| `pageActionKind` | `TranscriberButtonStyle.Kind` | `.primary` | Bordered for a page whose empty state already holds the filled button. | stored property |
| `pageActionEnabled` | `Bool` | `true` | False while the page has nothing for the action to act on, so the button stays visible but inert. | stored property |
| `pageActionHelp` | `String` | `""` | What the action does, for a page whose button needs more words than its label. | stored property |
| `onPageAction` | `() -> Void` | `{}` | Called when the page action runs. | stored property |
| `primaryLabel` | `String?` | `nil` | The label of the primary action, when one stands. | stored property |
| `onPrimary` | `() -> Void` | `{}` | Called when the primary action runs. | stored property |
| `primaryEnabled` | `Bool` | `true` | False while the primary action has nothing to act on, so the button stays visible but inert. | stored property |
| `primaryShortcut` | `TranscriberShortcut?` | `.returnKey` | The key cap beside the primary action: Return for editing lists, Command-S in Preview, or nil for a button that names no key. | stored property |
| `primaryProminence` | `TranscriberActionBar.PrimaryProminence` | `.quiet` | How strongly the primary action stands out. | stored property |
| `primaryEscapeHint` | `Bool` | `false` | Kept for a caller that orients an edit. The bar never draws a bare Escape key cap: an open draft draws Cancel with its Escape word in `editButtons`. | stored property |
| `onAsk` | `(() -> Void)?` | `nil` | Called when the reader asks. | stored property |
| `askLabel` | `String` | `"Ask"` | The words on Ask, for a page that asks about one chosen thing. | stored property |
| `askEnabled` | `Bool` | `true` | False while the screen cannot open Chat, such as while it records a key. Ask stays in its place and dims, so the bar never shifts under the pointer. | stored property |
| `onActions` | `() -> Void` | `{}` | Called when the Actions menu runs. | stored property |
| `showsActions` | `Bool` | `true` | False for the bar of a section inside a page whose own header carries the one Actions button. The section's direct actions stay on its bar and join the page's panel. | stored property |
| `onClose` | `(() -> Void)?` | `nil` | A panel of its own names Escape last, "Close esc", as Raycast's window does. | stored property |
| `closeLabel` | `String` | `"Close"` | The word before the Escape key cap, "Close" unless a screen names it otherwise. | stored property |
| `actionsShortcut` | `TranscriberShortcut?` | `TranscriberShortcut("k", .command)` | The key cap beside Actions. A screen that is capturing keys passes nil, since pressing the named key would be captured instead of opening the panel. | stored property |
| `style` | `TranscriberActionBar.Style` | `.list` | The style step the part takes. | stored property |
| `placement` | `TranscriberActionBarPlacement` | `.header` | A page header by default, on list and document pages alike. Only floating panels and history columns pass `.footer`. | stored property |
| `setupLeadingLabel` | `String?` | `nil` | The setup leading action label, when one stands. | stored property |
| `setupLeadingShowsArrow` | `Bool` | `true` | Whether the setup leading action shows its arrow. | stored property |
| `setupLeadingEnabled` | `Bool` | `true` | Whether the setup leading action can run. | stored property |
| `onSetupLeading` | `() -> Void` | `{}` | Called when the setup leading action runs. | stored property |
| `setupQuietLabel` | `String?` | `nil` | The setup quiet action label, when one stands. | stored property |
| `setupQuietEnabled` | `Bool` | `true` | Whether the setup quiet action can run. | stored property |
| `onSetupQuiet` | `() -> Void` | `{}` | Called when the setup quiet action runs. | stored property |
| `setupPrimaryLabel` | `String?` | `nil` | The setup primary action label, when one stands. | stored property |
| `setupPrimaryShowsArrow` | `Bool` | `true` | Whether the setup primary action shows its arrow. | stored property |
| `setupPrimaryEnabled` | `Bool` | `true` | Whether the setup primary action can run. | stored property |
| `onSetupPrimary` | `() -> Void` | `{}` | Called when the setup primary action runs. | stored property |
| `setupPrimaryKind` | `TranscriberButtonStyle.Kind` | `.primary` | The button kind of the setup primary action. | stored property |
| `setupPrimaryIsDefault` | `Bool` | `false` | Lets Return run the setup button, with no key cap drawn beside it. | stored property |
| `editSession` | `TranscriberEditSession?` | `nil` | An open draft. While set, the bar shows the draft status after the title and Cancel and Save in place of the hint, secondary and primary actions. | stored property |
| `onSave` | `() -> Void` | `{}` | Called when the reader saves. | stored property |
| `onCancel` | `() -> Void` | `{}` | Called when the reader cancels. | stored property |
| `onShowError` | `() -> Void` | `{}` | Reveals and focuses the first problem when the error count is pressed. | stored property |
| `pictureFocusedSlot` | `TranscriberActionBarFocusedSlot?` | `nil` | Picks the one action a picture's forced focus rings. Nil rings the main action. | stored property |
| `barHeight` | `CGFloat` | `TranscriberActionBar.height` | The bar height in unzoomed points. The chat history footer keeps its compact 36 point bar. | stored property |
| `leadingInset` | `CGFloat?` | `nil` | The leading inset in unzoomed points, for a surface whose other lines start at another edge. Nil keeps the page bar inset of every page header. | stored property |
| `showsQuietLeadingLabel` | `Bool` | `false` | True draws a footer label that stands in place of the name in the quiet caption face, for a panel whose foot only names a count. A header name keeps the standing semibold face either way. | stored property |
| `separatesSharedActions` | `Bool` | `false` | True puts a divider between the shared actions too, as a panel foot does between its Open, Actions and Close. The one divider after the page's own actions stays. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** The `list` style is a 38 point bar whose `placement` sets its surface. As a page header (`header`, the default) it fills `backgroundBase` and draws no rule, so it and the page's search row or pane header beneath read as one header block, never two stacked bars. `headerWithRule` adds a bottom `listHairline` on a page with no header row of its own, such as Templates, Models and Insights. `footer` keeps the raised `backgroundRaised` fill with the hairline along the top for global search and the chat history column. The label uses `calloutSemibold`, 13 semibold, the secondary heading role, and scales once with the window zoom. Its left slot reads in one order on every page: `titleSymbol`, a 16 point glyph in `textSecondary` 12 points from the edge, the title 8 points after it, a thin divider and the `context` or `detail` in `textSecondary`, the saved status with Undo and Redo as two bare 14 point glyphs on 22 point buttons, then a standing notice. The glyph and the title stay in every form. While `shimmersTitle` is set, for work that is still running such as a slow search, the title shimmers in `textSecondary` where it always stands, so the glyph and the first letter do not move. A toast from `TranscriberNotice` takes their place while it shows. In a `footer`, which hangs on a surface that names itself, the `detail` stands in place of the title. The title carries the header trait. While an `editSession` is open the left slot reads title, context and the draft status, the same on every page: a `warningText` dot with the word Unsaved in `warningText`, or a plain Editing or Saving… in `textTertiary`, then an error count in `destructiveText` that jumps to the first problem, and the right side swaps its hint, secondary and primary actions for Cancel with Escape and Save with Command-S, a filled primary button only while the draft is savable. A session may name another save key and lead with Save, as the People details form does with Command-Return. The right side holds, in this order, the primary action with Return, a secondary action, a hint action such as Find, a page's one filled action such as Save image without a key cap, Ask with Command-J, Actions with Command-K, optional Close with Escape and their dividers. Each action is a quiet button in `captionMedium` with a `TranscriberShortcutHint`, in `textSecondary`, the primary one in `textPrimary` and a disabled one in `textTertiary`. The actions stand 8 points apart, and one divider parts the page's own actions from Ask and Actions. The `setup` style is a 71 point bar with `backgroundRaised` fill, a 1 point `listHairline` top edge, 32 point horizontal padding and 12 point gaps. Its slots are `setup leading` (a 32 point secondary Back button with a 15 point arrow), `setup quiet` (a 13 point medium `textSecondary` skip link 8 points before the primary) and `setup primary` (a 32 point primary button with a 13 point semibold label and an optional 16 point arrow, with `setupPrimaryKind` changing its kind and `setupPrimaryIsDefault` letting Return run it with no key cap).

**Variants and sizes.** Axes `style` has `list` and `setup`, `placement` has `header`, `headerWithRule` and `footer`, `primaryProminence` has `quiet` and `filled`, and `barHeight` is in unzoomed points, 38 by default from `TranscriberActionBar.height` and 36 for the chat history footer. `leadingInset` is in unzoomed points and nil keeps the page bar inset. `showsQuietLeadingLabel` draws a footer label that stands in place of the name in the caption face. `separatesSharedActions` puts a divider between the shared actions as well. `showsActions`, on by default, drops Actions from the bar of a section inside a page whose own header carries it. No screen passes it today. In the list style `detailSymbol` gives a bar without `titleSymbol` its leading glyph before the title, `toast` and `toastActionLabel` feed the toast through `TranscriberNotice`, `notice` takes a standing view such as the formatting invitation, `primaryEscapeHint` is kept for callers that orient an edit and draws nothing and `primaryShortcut` chooses its key cap, or none, and `primaryProminence` draws the action `quiet` or as the `filled` button on a page whose one job it is, such as the empty Templates page. A secondary action shows with its label alone when it has no shortcut, as Edit word does on Dictionary. `askLabel` changes the words on Ask, for a page that asks about one chosen thing, such as Ask about Jordan on People, and the screen answers the press itself. A header bar fits the page's width by itself through `ViewThatFits`, giving up one thing at a time: the notice, the key hint, the key caps, the second action, then the context or detail, which VoiceOver still reads after the title. The page name, the primary action and Actions always stay. When one line cannot hold them with Ask, the name takes a line of its own and the actions stand under it, and Ask leaves only where that second line cannot hold it either. A key cap that has left does not come back on the second line. The second action does: that line has room of its own, so it stands there without its cap and leaves only where the line cannot hold it. `itemActions` replaces the page's actions while items are marked, such as Clear, Delete…, Add tag and Set match. One that opens choices draws a caret, or its key cap where the page answers that key by opening them, as Return does for Set match on Dictionary. None of them leaves for room: the bar takes the second line of an open draft instead. A bar given no `onAsk` draws without Ask. A screen that cannot open Chat for the moment, such as Settings while it records a key, keeps `onAsk` and passes `askEnabled: false`, so Ask stays in its place, dims and takes no press. A hint given a label and no `hintShortcut` keeps its word and draws no key cap, which is how Find stands while that recording listens. A header with an open `editSession` keeps Cancel, Save and the status in sight. When the title, the item, the status and the error count do not fit beside Cancel, Save, Ask and Actions, the key caps leave first, then the label takes a 38 point line of its own above them. From there each line decides for itself. The label line drops the item name whole and keeps the field, and only a line still too narrow cuts the page name at its end. The action line gives up Ask only where it cannot hold it beside Cancel, Save and Actions, so every page that passes `onAsk` still lists an Ask row in its panel. A bar with `itemActions` takes the same two lines. A `footer` bar takes the same shorter forms and never drops Ask or Close. It asks no least gap between its label and its actions beyond the two 8 point spacings, so a narrow history column keeps its key cap. The bar keeps one height from `TranscriberActionBar.height` at 38 points. In the setup style the height is 71 points from `TranscriberActionBar.SetupMetrics`, and leading, quiet and primary actions can each be enabled or hidden.
**States.** Rest, hover, pressed, focused and disabled through the shared button styles. The toast announces updates frequently. The setup primary and quiet actions take their disabled look from the shared button style. The bar itself has no interaction state. An edit session moves through editing, unsaved and saving: Save stays a disabled bordered button until there is an unsaved valid change with no errors. Cancel is disabled while saving and when `hasSomethingToCancel` is false. A disabled quiet action draws no plate and no border, its word in `textTertiary` and its key cap at `disabledGraphic` opacity (0.45). Undo and Redo are disabled while there is no step and draw the same way, and the key cap of a disabled Save is muted the same way.

**Page action.** A page may pass `pageActionLabel`, with `pageActionSymbol` (a plus by default) and `onPageAction`, for its one main way in, such as Save image on the Insights page. The bar draws it as a regular primary button with its glyph, before Ask and Actions, with the same divider after it. `pageActionKind` draws it bordered on a page whose empty state already holds the filled button. Use it for the page's own action that should always be visible, never for a selection's action, which stays the quiet primary with its key cap.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `backgroundRaised` | `#181513` | Raised surfaces such as the action bar, panels, floating cards and input wells. |
| `warningText` | `#FFC531` | Warning labels and the call countdown strip. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `SetupMetrics.spacing` | `spacing2 2 px, spacing3 3 px, spacing4 4 px, spacing5 5 px, spacing6 6 px, spacing8 8 px, spacing9 9 px, spacing10 10 px, spacing12 12 px, spacing14 14 px, spacing16 16 px, spacing20 20 px, spacing24 24 px, spacing32 32 px` | The spacing of setup footer actions. |
| `SetupMetrics.arrowSpacing` | `TranscriberStep.space8` | The spacing between setup footer arrows. |
| `SetupMetrics.backArrowSize` | `15` | The size of the setup back arrow. |
| `SetupMetrics.buttonTextSize` | `TranscriberStep.text13` | The font size of setup footer button text. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `SetupMetrics.controlHeight` | `28 px` | The height of a regular control. |
| `cornerMedium` | `8 px` | The corner of a field or a row. |
| `SetupMetrics.quietSpacing` | `TranscriberStep.space8` | The spacing of quiet setup footer actions. |
| `SetupMetrics.quietTextSize` | `TranscriberStep.text13` | The font size of quiet setup footer text. |
| `SetupMetrics.forwardArrowSize` | `TranscriberStep.glyph16` | The size of the setup forward arrow. |
| `SetupMetrics.horizontalPadding` | `TranscriberStep.space32` | The horizontal padding in a setup form. |
| `SetupMetrics.barHeight` | `38 px` | The page bar, always the first row, and the inset of its title. |
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `barTitleInset` | `12 px` | The inset of the page bar title. |
| `spacing10` | `10 px` | A gap or inset of 10 points on the shared spacing scale. |
| `glyphMedium` | `16 px` | A glyph in the sidebar and fields. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `calloutSemibold` | `fontSize 13 px, fontWeight 600` | The calloutSemibold type role at 13 points with semibold weight. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `spacing4` | `4 px` | A gap or inset of 4 points on the shared spacing scale. |
| `NotesEditorMetrics.savedStatusGlyphSize` | `10` | The size of the saved status glyph. |
| `NotesEditorMetrics.savedStatusSize` | `11` | The font size of the saved status words. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `glyphSmall` | `14 px` | A glyph in menus and rows. |
| `captionMedium` | `fontSize 12 px, fontWeight 500` | The captionMedium type role at 12 points with medium weight. |
| `destructiveText` | `#FF6363` | Destructive labels, trash glyphs and error text on neutral surfaces and red tints. |
| `disabledGraphic` | `0.45` | The strength of a disabled shape that has no gray of its own, such as a switch track or a drawn mark. Disabled text takes `textTertiary` once and never this dimming as well. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** Each action is a native button with the shortcut label appended to its accessibility label in the list style. Return runs the primary action, Ask opens Chat, Actions opens the panel, Escape closes it when the screen names Close. The setup style keeps every action a visible native button, so no onboarding action is reachable only through a shortcut menu. The bar names the screen through its count label in the list style.

**Usage.**

- Use the `list` style as the header of every list page: Meetings, Dictations, People, Dictionary, Templates, Models, Shortcuts and Insights. The dashboard draws it once for its list screens, along the top of the detail column.
- Use `footer` placement only where the bar belongs to a floating surface or a side column: global search and the chat history column.
- Use `header` placement on the meeting page, directly under its path bar on every meeting state. Never put its bar along the bottom edge.
- Pass the bar's placement to `TranscriberActionPanelOverlay` so the Command-K panel drops from the header bar's Actions button, or rises over a footer bar.
- Keep one Actions button on a screen. No screen passes `showsActions: false` today.
- Pass an `editSession` from `TranscriberEditSession.draft` on every page that edits a draft in place, Templates, People and Dictionary today, so each editing page shows one Cancel and one Save in the same header spot. A form that saves as a whole passes its own save key and `saveFirst: true`, so Save leads with that key.
- Use the `setup` style for the onboarding footer on every view.
- Use `TranscriberNotice` for a toast or invitation inside the list bar.
- Use `TranscriberActionPanel` for the full Command-K commands.

## Where it is used

<!-- component-pages:where-used:start -->
- `app/native/sources/native-app/calendar-page-view.swift`: Calendar screen, 1 mention.
- `app/native/sources/native-app/chat-page-view.swift`: Chat screen, 2 mentions.
- `app/native/sources/native-app/chat-popover-chrome.swift`: Chat popover chrome file, 1 mention.
- `app/native/sources/native-app/dashboard-root-view.swift`: Dashboard root screen, 2 mentions.
- `app/native/sources/native-app/design-system/components-screen.swift`: Components screen, 2 mentions.
- `app/native/sources/native-app/dictionary-view.swift`: Dictionary screen, 3 mentions.
- `app/native/sources/native-app/folder-drag-views.swift`: Folder drag views file, 1 mention.
- `app/native/sources/native-app/global-search-panel.swift`: Global search panel file, 2 mentions.
- `app/native/sources/native-app/insights-view.swift`: Insights screen, 3 mentions.
- `app/native/sources/native-app/meeting-chat-view.swift`: Meeting chat screen, 1 mention.
- `app/native/sources/native-app/meeting-detail-view.swift`: Meeting detail screen, 2 mentions.
- `app/native/sources/native-app/meeting-templates-view.swift`: Meeting templates screen, 1 mention.
- `app/native/sources/native-app/settings-page.swift`: Settings screen, 2 mentions.
- `app/native/sources/native-app/terminal-page-view.swift`: Terminal screen, 2 mentions.
<!-- component-pages:where-used:end -->

## Gallery

![Action bar gallery](../../../../../assets/screenshots/components/dark/action-bar.png)

Swift: `TranscriberActionBar(title:detail:context:detailSymbol:titleSymbol:shimmersTitle:toast:toastActionLabel:onToastAction:notice:hintLabel:hintShortcut:onHint:secondaryLabel:secondaryShortcut:secondaryEnabled:onSecondary:itemActions:savedStatus:savedStatusShowsCheck:history:hintInk:pageActionLabel:pageActionSymbol:pageActionKind:pageActionEnabled:pageActionHelp:onPageAction:primaryLabel:onPrimary:primaryEnabled:primaryShortcut:primaryProminence:primaryEscapeHint:onAsk:askLabel:askEnabled:onActions:showsActions:onClose:closeLabel:actionsShortcut:style:placement:setupLeadingLabel:setupLeadingShowsArrow:setupLeadingEnabled:onSetupLeading:setupQuietLabel:setupQuietEnabled:onSetupQuiet:setupPrimaryLabel:setupPrimaryShowsArrow:setupPrimaryEnabled:onSetupPrimary:setupPrimaryKind:setupPrimaryIsDefault:editSession:onSave:onCancel:onShowError:pictureFocusedSlot:barHeight:leadingInset:showsQuietLeadingLabel:separatesSharedActions:)` with `TranscriberEditSession`, `TranscriberActionBarItem` and `TranscriberActionBarHistory` in `design-system/organisms/action-bar.swift`.

## Source

- [`action-bar.swift`](action-bar.swift)
