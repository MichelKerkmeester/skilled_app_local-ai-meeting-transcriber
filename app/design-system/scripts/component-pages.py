#!/usr/bin/env python3
# ───────────────────────────────────────────────────────────────
# MODULE: Component Pages
# ───────────────────────────────────────────────────────────────
# SPDX-License-Identifier: Apache-2.0
"""Write and check the generated fact blocks on component pages.

The script reads components.json, the Swift type of each component in its
file, the token catalog export and every Swift source for callers. It writes
five block kinds between marker comments. Hand written prose stands outside
the markers and survives every rewrite.

Block kinds and their markers:

    properties     <!-- component-pages:properties:start -->
    tokens         <!-- component-pages:tokens:start -->
    where-used     <!-- component-pages:where-used:start -->
    folder-list    <!-- component-pages:folder-list:start -->
    manifest-list  <!-- component-pages:manifest-list:start -->

Each start marker has a matching end marker with the same name. A page file
holds its blocks under the headings Properties, Tokens and Where it is used.

Usage:
    python3 component-pages.py [--root DIR] [--check] [--pages-dir DIR]
    python3 component-pages.py [--root DIR] --apply
    python3 component-pages.py [--root DIR] --dry-run DIR

Options:
    --root       Repository root. The default is three folders above this file.
    --components Path to components.json.
    --tokens     Path to the token catalog export. A missing file is allowed.
                 Roles then stand with their name only and no value.
    --sources    Root of the app Swift sources that callers are searched in.
    --check      Write nothing. Print one line per stale or missing block and
                 a final issues line. Exit status 1 when any block is stale.
    --apply      Rewrite the blocks in page files that already stand. A page
                 file that is missing is named and not created.
    --dry-run    Write fresh skeleton pages and folder lists under DIR.
    --pages-dir  With --check, read pages from DIR in the dry run layout.
    --without-manifest-list
                 Leave the design system README out of the targets. The
                 manifest list belongs there once its entries are replaced
                 by that list, so until then pages and folder lists are
                 checked on their own. A plain run includes the README.

The default mode is --check, so a plain run writes nothing.

--check and --apply on the standard layout also run component-links.py, which
keeps the link folders app/design-system/components/ and pages/.

Properties come from the caller facing initialisers of the type, from its
style factory or view modifier when one stands in the file, and from its
stored properties when neither exists. A private initialiser is skipped
when a caller facing one stands. Rows from several initialisers merge by
property name and the first row wins.

Token roles come from the component file. A role is a TranscriberTheme,
TranscriberPageGrid or TranscriberFluidLength member, a member of a local
Metrics type, or a member of a variable typed TranscriberMetrics. Values
come from the token catalog export when the role stands in it, and meanings
come from the Swift token catalog beside the token files. A local Metrics
value stands with the value and comment its own file gives it, including
values an extension of the Metrics type adds. A token with no comment takes
hand words by its full role name, then by its leaf name, from the maps below.

Where used lists every other source file that names the type. A view
modifier function in the same file also counts when other files call it.
A caller file that holds no component is named in plain words: a screen
by its place, and any other file by what it is. Neither is called a
component page.

Property meanings come from the doc comment over the stored property or
the parameter. A property with no comment takes hand words by type and
property name, then by property name alone, from the maps below.
"""
from __future__ import annotations

import argparse
import importlib.util
import json
import os
import posixpath
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path, PurePosixPath

# ───────────────────────────────────────────────────────────────
# 1. CONSTANTS
# ───────────────────────────────────────────────────────────────

SWIFT_SOURCES = Path("app/native/sources/native-app")
DESIGN_SYSTEM = SWIFT_SOURCES / "design-system"
DOCS_DIR = Path("app/design-system")
# A table with more rows than this folds, since a reader looks one row up in it.
FOLD_ROWS = 12
BLOCK_KINDS = ("properties", "tokens", "where-used", "folder-list", "manifest-list")
NO_ARG_WRAPPERS = {
    "Environment",
    "State",
    "FocusState",
    "AppStorage",
    "SceneStorage",
    "Query",
    "ObservedObject",
    "StateObject",
    "FetchRequest",
    "TranscriberKeyboardFocus",
}
NOT_ROLES = {
    "zoom",
    "ArtworkTokens",
    "rem",
    "font",
    "textStyle",
    "controlSize",
    "menuLabelSymbol",
    "menuLabelGlyph",
    "symbolFont",
    "unscaledFont",
    "textSize",
    "nsWeight",
    "stepFactor",
    "factor",
    "increasesContrast",
    "fixed",
    "live",
    "nativeFont",
    "nativeCaptionMedium",
    "nativeCallout",
    "growsAcross",
    "guideOffset",
}
SECTION_PRIORITY = {"Roles": 0, "Metrics": 1, "Motion": 1, "Primitives": 2}

# Hand words for a property whose Swift declaration carries no doc comment.
# The key is the Swift type and property name. A key by property name alone
# stands after it, for a name whose words hold in every component.
HAND_MEANINGS: dict[str, str] = {
    "TranscriberUpdateBadge.symbol": "Taken for older callers and never drawn.",
    "MeetingModelControl.final": "The final model choice behind the chip.",
    "MeetingModelControl.live": "The live model choice behind the chip.",
    "RecordingIndicatorStylePicker.selection": "The recording indicator style in use.",
    "TranscriberAvatar.name": "The name the initials come from.",
    "TranscriberAvatar.size": "The avatar size step.",
    "TranscriberDragPlate.detail": "The drop words under the dragged name.",
    "TranscriberEditableTable.layout": "The column layout of the table.",
    "TranscriberEmptyState.action": "The action its button runs.",
    "TranscriberFolderTreeRow.content": "The row content the tree supplies.",
    "TranscriberFolderTreeRow.layout": "The column layout of the tree.",
    "TranscriberIcon.label": "The spoken label for the glyph, when it carries meaning alone.",
    "TranscriberIcon.name": "The glyph to draw.",
    "TranscriberIcon.size": "The glyph side in points.",
    "TranscriberPhosphorIcon.name": "The glyph to draw.",
    "TranscriberPhosphorIcon.size": "The glyph side in points.",
    "TranscriberSampleNotesPreview.content": "The sample note content to preview.",
    "TranscriberProgressBar.tint": "The fill colour of the progress bar.",
    "TranscriberSegmentedControl.symbol": "The glyph for a segment, by option.",
    "TranscriberSkeletonRows.controls": "The control parts of a row that carries its own controls, when one stands.",
    "TranscriberTriggerChrome.face": "The trigger face drawn behind the label.",
    "ZoomedCheckboxStyle.showsLabel": "Whether the toggle label stands beside the box and ticks on click.",
    "TranscriberSegmentedControl.title": "The title for a segment, by option.",
    "TranscriberSelectionBubble.onMark": "Called with the mark the reader chooses.",
    "TranscriberSelectionBubble.onTextColor": "Called when the reader opens the text colors.",
    "TranscriberStoredIcon.size": "The glyph side in points.",
    "TranscriberStoredIcon.symbol": "The stored glyph name to draw.",
    "TranscriberUnderlineTabs.title": "The title for a tab, by option.",
}
HAND_MEANINGS_BY_NAME: dict[str, str] = {
    "accent": "The accent colour the part draws with.",
    "accentSheen": "The sheen gradient over the card face, when drawn.",
    "accessibilityHint": "The extra words VoiceOver reads after the row.",
    "accessibilityIdentifier": "The identifier the part carries for checks and automation.",
    "accessibilityLabel": "The spoken name for the part.",
    "accessibilityValue": "The value VoiceOver reads for the badge.",
    "accessories": "The trailing accessories the row draws.",
    "accessory": "The trailing accessory the caller supplies.",
    "action": "Called when the action runs.",
    "actionIsEnabled": "Whether the notice action can run.",
    "actionTitle": "The title of the notice action button.",
    "actions": "The actions the part offers.",
    "activeChapterID": "The chapter that stands active in the rail.",
    "activeKey": "The column key of the active sort.",
    "allowedChoiceIDs": "The choice ids the setting control may offer, when limited.",
    "answer": "The answer words shown.",
    "appIcon": "The icon of the app the part names.",
    "appName": "The name of the app the part names.",
    "appState": "The app state the sidebar reads.",
    "ascending": "Whether the sort runs in ascending order.",
    "attributed": "The attributed words with their highlights.",
    "avatarName": "The name behind the avatar, when drawn.",
    "back": "The place the back button names.",
    "background": "The highlight colour behind the matched words.",
    "badge": "The badge the part draws.",
    "badges": "The badges the gallery lists.",
    "barTone": "The tone of the event card bar.",
    "blockName": "The name of the template block.",
    "border": "The edge colour, when the caller names one.",
    "calendar": "The calendar the heatmap reads.",
    "canGoBack": "Whether the pane can go back.",
    "canGoForward": "Whether the pane can go forward.",
    "candidate": "The next meeting the overlay offers.",
    "caption": "The caption words beside the title.",
    "captureMode": "The capture mode in use, when one stands.",
    "captureModeNotice": "The notice words for the capture mode, when one stands.",
    "captureSymbol": "The glyph that stands for recording.",
    "celebration": "Whether the card celebrates the achievement.",
    "choice": "The chosen sample note, when one stands.",
    "chrome": "The field chrome the search field draws.",
    "closeLabel": "The spoken name of the close button.",
    "color": "The colour the caller passes for the drawing.",
    "coloring": "How the heatmap colours its days.",
    "columns": "The table columns in order.",
    "content": "The content the caller supplies.",
    "contentHeight": "The height of the answer content.",
    "controller": "The app controller the part reads.",
    "controls": "The controls the caller supplies.",
    "cornerRadius": "The radius of the box corners.",
    "count": "The count shown beside the part, when one stands.",
    "crumbs": "The path crumbs from the library root to the folder.",
    "days": "The days the heatmap draws.",
    "defaultAction": "The default action for joining the meeting.",
    "destination": "Where the update badge takes the reader.",
    "detail": "The detail words under the main words.",
    "dismissHelp": "The help words for the dismiss button.",
    "display": "How the field shows its date.",
    "distributesWidth": "Whether every tab takes an equal share of the row.",
    "docks": "Whether the panel docks to its edge.",
    "dragsWindow": "Whether a drag on the bar moves the window.",
    "due": "The due words shown on the action item.",
    "edge": "The box edge colour.",
    "edgeWidth": "The box edge width in points.",
    "elapsed": "The elapsed time words shown while recording.",
    "elapsedSeconds": "The elapsed seconds behind the reasoning time, when one stands.",
    "emptyMessage": "The words shown when there is nothing to show.",
    "error": "The error words, when the tool failed.",
    "explicitRanges": "The ranges to highlight, when the caller names them.",
    "facts": "The facts line the part shows, when one stands.",
    "fadeWidth": "The width of the fade at the trailing edge.",
    "fill": "The surface fill, when the caller names one.",
    "fillsWidth": "Whether the box spans the full width.",
    "final": "The final model the chip offers.",
    "fontSize": "The size of the initials type.",
    "footer": "The footer the caller supplies, when one stands.",
    "glyph": "The glyph the part draws.",
    "header": "The header view above the list, when one stands.",
    "height": "The height in points the caller passes.",
    "help": "The help words the part carries, when it stands.",
    "highlightTerms": "The words to highlight in the text.",
    "hintShortcut": "The shortcut shown on the hint action.",
    "history": "The back and forward history the chevrons read, when no visits stand.",
    "horizontalPadding": "The side padding in points.",
    "icon": "The glyph the part draws.",
    "id": "The setting id the control edits.",
    "importAudioHint": "The hint words for importing audio.",
    "in": "The range the slider moves in.",
    "index": "The decision number at the line start.",
    "initiallyExpanded": "Whether the part starts expanded.",
    "inlineContent": "The inline content transform, when the caller sets one.",
    "input": "The tool input words, when one stands.",
    "inset": "The inset in points the caller passes.",
    "instruction": "The instruction words the part shows.",
    "intervals": "The axis intervals the chart draws.",
    "isActive": "Whether the part stands active.",
    "isChosen": "Whether the chip stands chosen.",
    "isCited": "Whether the turn stands cited.",
    "isCollapsed": "Whether the part stands collapsed.",
    "isDecorative": "Whether the glyph stays decorative and hidden from VoiceOver.",
    "isDone": "Whether the action item is done.",
    "isEnabled": "Whether the part can be used.",
    "isFocused": "Whether the field holds keyboard focus.",
    "isHovering": "Whether the pointer stands over the plate.",
    "isInvalid": "Whether the field stands invalid.",
    "isNewMeetingDisabled": "Whether the new meeting action stands disabled.",
    "isOpen": "Whether the sidebar overlay stands open.",
    "isPartial": "Whether the turn stands partial.",
    "isPaused": "Whether recording stands paused.",
    "isPlaying": "Whether playback is running.",
    "isPressed": "Whether the key cap stands pressed.",
    "isSelected": "Whether the part stands selected.",
    "isVisible": "Whether the block handle stands visible.",
    "itemID": "The id of the item the part stands for.",
    "items": "The figures the strip lays out.",
    "keepsSectionTitles": "Whether section titles stay visible in the menu.",
    "kind": "The button kind the part takes.",
    "label": "The label the caller supplies.",
    "large": "Whether the badge takes its large size.",
    "last": "The last meeting date, when one stands.",
    "layout": "The layout form the part takes.",
    "leading": "The leading content the caller supplies.",
    "leadingPeriod": "The leading period words, when one stands.",
    "least": "The least width of the part at the left, in points, when the caller names one.",
    "links": "The people links behind the faces.",
    "live": "The live model the chip offers.",
    "locale": "The locale the calendar reads.",
    "mark": "The drag mark that says whether the row takes the drop.",
    "markdown": "The Markdown words to draw.",
    "marks": "The marks along the track.",
    "maximumTitleWidth": "The most width the attachment title may take, in points.",
    "measureTitle": "The title width the controls count against.",
    "meetingID": "The meeting the faces belong to.",
    "menuSections": "The sections a crumb opens, by crumb.",
    "message": "The message words shown.",
    "meta": "The quiet figure beside the path.",
    "metadata": "The metadata words under the preview.",
    "microphoneBlocked": "Whether the microphone stands blocked.",
    "minHeight": "The least height in points.",
    "mode": "The capture mode in use.",
    "model": "The model that holds the part's state and rules.",
    "name": "The name shown.",
    "narrow": "Whether the part takes its narrow form.",
    "newMeetingHint": "The hint words for starting a new meeting.",
    "notice": "The notice words shown under the switch, when one stands.",
    "now": "The current date the part reads.",
    "number": "The passage number shown in the plate.",
    "onAction": "Called with the joining action the reader picks.",
    "onActions": "Called when the Actions menu runs.",
    "onActivate": "Called when the part is activated.",
    "onAdd": "Called when the reader adds a tag.",
    "onAsk": "Called when the reader asks.",
    "onBack": "Called when the reader goes back.",
    "onBlockType": "Called when a block type is chosen.",
    "onCancel": "Called when the reader cancels.",
    "onClose": "Called when the reader closes the part.",
    "onCollapse": "Called when the part collapses.",
    "onCommand": "Called with the toolbar command the reader runs.",
    "onDestinationChosen": "Called when a destination is chosen.",
    "onDismiss": "Called when the part is dismissed.",
    "onDue": "Called when the due date is tapped.",
    "onFollowUp": "Called when a follow up is chosen.",
    "onForward": "Called when the reader goes forward.",
    "onGripDragChanged": "Called while the grip drag moves, with the drag size.",
    "onGripDragEnded": "Called when the grip drag ends, with the drag size.",
    "onHint": "Called when the hint action runs.",
    "onImportAudio": "Called when the reader imports audio.",
    "onInsert": "Called when the reader inserts at the caret.",
    "onMark": "Called when the reader marks the moment.",
    "onMore": "Called when the reader asks for more.",
    "onNewMeeting": "Called when the reader starts a new meeting.",
    "onOpen": "Called when the reader opens the part.",
    "onOpenFolder": "Called when the reader opens a folder.",
    "onOpenRelated": "Called with the related item the reader opens.",
    "onOwner": "Called when the owner is tapped.",
    "onPageAction": "Called when the page action runs.",
    "onPrimary": "Called when the primary action runs.",
    "onRemove": "Called when the reader removes the item.",
    "onReview": "Called when the reader reviews the request.",
    "onRun": "Called with the action the reader runs.",
    "onSave": "Called when the reader saves.",
    "onSecondary": "Called when the secondary action runs.",
    "onSeek": "Called when the reader seeks to the decision.",
    "onSeekChapter": "Called with the chapter the reader opens.",
    "onSelect": "Called when the reader chooses.",
    "onSelectCaptureMode": "Called with the capture mode the reader picks.",
    "onSetupLeading": "Called when the setup leading action runs.",
    "onSetupPrimary": "Called when the setup primary action runs.",
    "onSetupQuiet": "Called when the setup quiet action runs.",
    "onShortcutCapture": "Called with the captured shortcut assignment.",
    "onSkill": "Called with the skill the reader picks.",
    "onSkipBack": "Called when the reader skips back.",
    "onSkipForward": "Called when the reader skips forward.",
    "onSnooze": "Called when the reader snoozes the meeting.",
    "onSort": "Called with the column key the reader sorts by.",
    "onStop": "Called when the reader stops recording.",
    "onSubmit": "Called when the reader submits the search.",
    "onSupport": "Called with the milestone action the reader picks.",
    "onTab": "Called when the reader tabs out of the field.",
    "onTimestamp": "Called when a timestamp is tapped.",
    "onToastAction": "Called when the toast action runs.",
    "onToggle": "Called when the reader toggles the part.",
    "onToggleCollapsed": "Called when the sidebar toggle runs.",
    "onTogglePause": "Called when the pause action runs.",
    "onTogglePlayback": "Called when play or pause runs.",
    "options": "The options to choose between.",
    "orientation": "The direction the divider runs.",
    "outcome": "The finished outcome behind the instruction, when one stands.",
    "output": "The tool output words, when one stands.",
    "owner": "The owner name shown on the item, when one stands.",
    "pageActionSymbol": "The glyph of the page action.",
    "pageTitle": "The title of the page the panel opens over.",
    "placeholder": "The placeholder words shown in the empty field.",
    "plotHeight": "The height of the plot area in points.",
    "points": "The points the chart draws.",
    "presentation": "The presentation form the notice takes.",
    "preview": "The preview the caller supplies, when one stands.",
    "previewOptions": "Whether the overlay previews its alternatives.",
    "primaryLabel": "The label of the primary action, when one stands.",
    "primaryProminence": "How strongly the primary action stands out.",
    "protectedFrame": "The frame that stays protected, by size.",
    "protectedWidth": "The width of the protected content at the leading edge.",
    "query": "The filter words, held by the caller.",
    "queryLabel": "The spoken name of the filter field.",
    "question": "The question the answer answers, when one stands.",
    "radius": "The corner radius in points.",
    "ramp": "The colour ramp the bars climb.",
    "range": "The date range on offer, when one stands.",
    "reduceMotion": "Whether the system asks for reduced motion.",
    "refusal": "Why recording refuses to start, when it does.",
    "requiresReview": "Whether the instruction needs a review.",
    "role": "Whether the message stands as the user or the assistant.",
    "row": "The content for a table row.",
    "rows": "The table rows in order.",
    "search": "The search field the caller supplies.",
    "secondaryAction": "Called when the secondary action runs.",
    "secondaryShortcut": "The shortcut on the secondary action, when one stands.",
    "sections": "The panel sections the menu shows.",
    "selectedID": "The id of the chosen row, when one stands.",
    "selection": "The chosen value, held by the caller.",
    "setupLeadingEnabled": "Whether the setup leading action can run.",
    "setupLeadingLabel": "The setup leading action label, when one stands.",
    "setupLeadingShowsArrow": "Whether the setup leading action shows its arrow.",
    "setupPrimaryEnabled": "Whether the setup primary action can run.",
    "setupPrimaryKind": "The button kind of the setup primary action.",
    "setupPrimaryLabel": "The setup primary action label, when one stands.",
    "setupPrimaryShowsArrow": "Whether the setup primary action shows its arrow.",
    "setupQuietEnabled": "Whether the setup quiet action can run.",
    "setupQuietLabel": "The setup quiet action label, when one stands.",
    "shape": "The shape form the button takes.",
    "shortcut": "The keyboard shortcut for the part.",
    "showsBorder": "Whether the card draws its border.",
    "showsCaptureModeSwitch": "Whether the overlay shows the capture mode switch.",
    "showsChevron": "Whether the menu label shows its chevron.",
    "showsGlyph": "Whether the glyph stands drawn.",
    "showsLegend": "Whether the heatmap shows its legend.",
    "showsPreview": "Whether the preview area stands drawn.",
    "showsSelection": "Whether the open tab takes its selection plate.",
    "showsTitle": "Whether the label words stand beside the glyph.",
    "size": "The size step the part takes.",
    "slices": "The slices the donut draws.",
    "spaced": "Whether the shortcut glyphs stand spaced apart.",
    "spacing": "The spacing beside the glyph, when the caller names one.",
    "speaker": "The speaker name shown for the turn.",
    "splitHelp": "The help words for the split action.",
    "splitMenuTitle": "The title of the split action menu.",
    "splitSymbol": "The glyph of the split action, when one stands.",
    "spokenTitle": "The spoken title, when it differs from the drawn label.",
    "state": "The state the part draws.",
    "stats": "The activity figures the line lays out.",
    "status": "The status words the part shows.",
    "statusRows": "The progress rows the notice lists.",
    "step": "The size of one step along the track.",
    "steps": "The steps the slider offers, with a title each.",
    "stops": "The named stops the divider edge snaps to.",
    "style": "The style step the part takes.",
    "subtitle": "The subtitle words under the title, when one stands.",
    "subtitleInk": "The ink of the subtitle.",
    "summary": "The summary the part draws.",
    "supportActions": "The milestone actions the card offers.",
    "surface": "The surface colour the part draws on.",
    "leadingSymbol": "The glyph before the title, when the value belongs to a kind.",
    "symbol": "The glyph the part draws.",
    "tabs": "The tabs the part lays out.",
    "tag": "The tag badge beside the title, when one stands.",
    "tags": "The tags in reading order.",
    "terms": "The words to find and highlight.",
    "text": "The words the part shows or edits.",
    "time": "The time words shown.",
    "timeAction": "Called when the time is tapped.",
    "timeLink": "The time link view, when the caller supplies one.",
    "timeVerb": "The verb beside the time link.",
    "timestampLabel": "The timestamp words shown on the item, when one stands.",
    "tintsImage": "Whether the glyph image takes a tint.",
    "title": "The title shown.",
    "titleInk": "The ink of the title.",
    "titleSize": "The title size in points, when the caller names one.",
    "titleSymbol": "The glyph beside the strip title, when one stands.",
    "titlebarHeight": "The title bar height the overlay clears.",
    "toast": "The toast words shown in the bar, when one stands.",
    "toastActionLabel": "The label of the toast action, when one stands.",
    "toggleFocus": "The focus binding of the sidebar toggle, when one stands.",
    "toggleFocusValue": "The focus value the toggle carries.",
    "tone": "The tone the part takes.",
    "toolResults": "The tool results the instruction lists.",
    "trailing": "The trailing control the caller supplies.",
    "triggers": "The dismiss triggers the layer answers.",
    "unitName": "The unit name the chart speaks for its values.",
    "uses": "The model uses the list lays out.",
    "value": "The slider value, held by the caller.",
    "valueLabel": "The spoken label for a slider value, by value.",
    "values": "The values along the track.",
    "variant": "The menu label form the part takes.",
    "verb": "The verb beside the time.",
    "visits": "The dashboard visits behind the chevrons, when the page passes them.",
    "weight": "The glyph weight the part draws.",
    "width": "The width in points, when the caller names one.",
}

# Hand words for a token role with no catalog meaning and no local comment.
# The key is the full role name as pages draw it. A key by leaf name alone
# stands after it, for a plain catalog role.
HAND_TOKEN_MEANINGS: dict[str, str] = {
    "SetupMetrics.controlHeight": "The height of a control in the setup window.",
    "SetupMetrics.barHeight": "The height of the bar in the setup window.",
    "TranscriberInlineTableMetrics.cellHeight": "The height of an editable cell.",
    "DashboardSidebarOverlayMetrics.edgeWidth": "The width of the panel's trailing edge hairline.",
    "DashboardSidebarOverlayMetrics.transition": "The panel's slide and fade transition from the leading edge.",
    "FolderBrowserViewMetrics.factLabelSpacing": "The gap after a fact label in the folder summary pane.",
    "FolderBrowserViewMetrics.factLabelWidth": "The width of a fact label in the folder summary pane.",
    "FolderBrowserViewMetrics.factRowVerticalInset": "The vertical inset of a fact row in the folder summary pane.",
    "FolderBrowserViewMetrics.monthNameDrop": "How far a month name stands below the tile axis.",
    "FolderBrowserViewMetrics.paneHorizontalInset": "The horizontal inset of the folder preview pane.",
    "FolderBrowserViewMetrics.sectionSpacing": "The spacing between sections of the folder summary pane.",
    "FolderBrowserViewMetrics.subtitleTopInset": "The inset above the folder summary subtitle.",
    "FolderBrowserViewMetrics.tileBarLarge": "The bar width of a large folder tile timeline bar.",
    "FolderBrowserViewMetrics.tileBarMedium": "The bar width of a medium folder tile timeline bar.",
    "FolderBrowserViewMetrics.tileBarSmall": "The bar width of a small folder tile timeline bar.",
    "FolderBrowserViewMetrics.tileDash": "The dash length of an empty or Unfiled tile's dashed edge.",
    "FolderBrowserViewMetrics.tileDashGap": "The gap in an empty or Unfiled tile's dashed edge.",
    "FolderBrowserViewMetrics.tilePadLarge": "The padding inside a large folder tile.",
    "FolderBrowserViewMetrics.tilePadMedium": "The padding inside a medium folder tile.",
    "FolderBrowserViewMetrics.tilePadSmall": "The padding inside a small folder tile.",
    "FolderBrowserViewMetrics.tileShortestBar": "The shortest bar a folder tile timeline draws.",
    "InsightsPageMetrics.cardPadding": "The padding inside an Insights card.",
    "InsightsPageMetrics.tileTitleMinimumScale": "The smallest scale an Insights tile title shrinks to.",
    "MeetingCaptureModeSwitchMetrics.iconCompactSegment": "The segment size of the compact icon capture mode switch.",
    "MeetingCaptureModeSwitchMetrics.inset": "The track inset of the capture mode switch.",
    "MeetingCaptureModeSwitchMetrics.namedSpacing": "The gap between the named capture mode segments.",
    "MeetingModelControlMetrics.horizontalInset": "The horizontal inset inside the meeting model chip.",
    "MeetingModelControlMetrics.maximumNameWidth": "The most width a model name takes in the meeting model chip.",
    "MeetingNowMetrics.avatarFontSize": "The font size of the attendee avatars on the Meeting now card.",
    "MeetingNowMetrics.avatarOverlap": "How far attendee avatars overlap on the Meeting now card.",
    "MeetingNowMetrics.avatarSize": "The size of the attendee avatars on the Meeting now card.",
    "MeetingNowMetrics.badgeHeight": "The height of the no-link badge on the Meeting now card.",
    "MeetingNowMetrics.cardWidth": "The width of the Meeting now card.",
    "MeetingNowMetrics.cornerRadius": "The corner radius of the Meeting now card.",
    "MeetingNowMetrics.dividerBlockSpacing": "The spacing around the divider block on the Meeting now card.",
    "MeetingNowMetrics.gap12": "A 12 point gap on the Meeting now card.",
    "MeetingNowMetrics.gap20": "A 20 point gap on the Meeting now card.",
    "MeetingNowMetrics.gap8": "An 8 point gap on the Meeting now card.",
    "MeetingNowMetrics.inset": "The inset of the Meeting now card.",
    "MeetingNowMetrics.keyboardHintHeight": "The height of the keyboard hint capsule under the Meeting now card.",
    "MeetingNowMetrics.optionsHang": "How far the alternatives panel hangs back over the Meeting now card.",
    "MeetingNowMetrics.optionsWidth": "The width of the alternatives panel on the Meeting now card.",
    "MeetingNowMetrics.outerClearance": "The clearance the Meeting now card keeps from the display edge.",
    "MeetingNowMetrics.peopleRowHeight": "The height of the people row on the Meeting now card.",
    "MeetingNowMetrics.statusRowHeight": "The height of the status row on the Meeting now card.",
    "ModelUseListMetrics.statusDot": "The side of the status dot beside a model use.",
    "NotchInstructionMetrics.accentBorderOpacity": "The opacity of the accent border on the notch instruction panel.",
    "NotchInstructionMetrics.accentBorderWidth": "The width of the accent border on the notch instruction panel.",
    "NotchInstructionMetrics.appIconSize": "The size of the app icon on the notch instruction panel.",
    "NotchInstructionMetrics.horizontalPadding": "The horizontal padding inside the notch instruction panel.",
    "NotchInstructionMetrics.instructionSize": "The font size of the instruction text on the notch instruction panel.",
    "NotchInstructionMetrics.panelRadius": "The corner radius of the notch instruction panel.",
    "NotchInstructionMetrics.reviewLeadSize": "The font size of the review lead line on the notch instruction panel.",
    "NotchInstructionMetrics.reviewReasonLines": "How many lines the review reason may take on the notch instruction panel.",
    "NotchInstructionMetrics.toolResultMinHeight": "The least height of a tool result row on the notch instruction panel.",
    "NotchInstructionMetrics.toolResultSize": "The font size of tool result text on the notch instruction panel.",
    "NotchInstructionMetrics.verticalPadding": "The vertical padding inside the notch instruction panel.",
    "NoticeBlockerMetrics.verticalPadding": "The vertical padding inside the blocker notice card.",
    "NoticeBlockerMetrics.width": "The width of the blocker notice card.",
    "SidebarMetrics.rowHeight": "The height of a sidebar row.",
    "TranscriberDonutLegendMetrics.maxWidth": "The most width a donut legend takes.",
    "TranscriberFolderTreeRowMetrics.height": "The height of a folder tree row.",
    "TranscriberFormPartsMetrics.insertTagFontSize": "The font size of an insert tag label.",
    "TranscriberFormPartsMetrics.tagContentSpacing": "The spacing inside a tag between its glyph and label.",
    "TranscriberMenuChipMetrics.contentSpacing": "The spacing between menu chip content parts.",
    "TranscriberMenuChipMetrics.height": "The height of a menu chip label.",
    "TranscriberPathBarMetrics.crumbHorizontalInset": "The horizontal inset inside a path bar crumb.",
    "TranscriberPathBarMetrics.crumbSpacing": "The spacing between path bar crumbs.",
    "MeetingPageMetrics.actionItemRowMinHeight": "The least height of an action item row.",
    "MeetingPageMetrics.actionTextSize": "The font size of action item text.",
    "MeetingPageMetrics.checkboxTapSize": "The tap target of a task check box.",
    "MeetingPageMetrics.decisionIndexSize": "The font size of a decision row index.",
    "MeetingPageMetrics.decisionIndexWidth": "The width of a decision row index column.",
    "MeetingPageMetrics.decisionRowMinHeight": "The least height of a decision row.",
    "MeetingPageMetrics.decisionTextSize": "The font size of decision text.",
    "MeetingPageMetrics.liveAvatarFontSize": "The font size of the initials in a live transcript avatar.",
    "MeetingPageMetrics.liveAvatarSize": "The size of a live transcript avatar.",
    "MeetingPageMetrics.liveMessageIndent": "The indent of a live transcript message under its head.",
    "MeetingPageMetrics.liveMessageLineSpacing": "The line spacing of a live transcript message.",
    "MeetingPageMetrics.liveMessageSize": "The font size of a live transcript message.",
    "MeetingPageMetrics.liveNameSize": "The font size of a live transcript speaker name.",
    "MeetingPageMetrics.liveRowGap": "The gap between live transcript head rows.",
    "MeetingPageMetrics.liveTimeSize": "The font size of a live transcript time.",
    "MeetingPageMetrics.personCardWidth": "The width of the person card on the meeting page.",
    "MeetingPageMetrics.processingActionHeight": "The height of the processing banner action.",
    "MeetingPageMetrics.processingBannerPaddingX": "The horizontal padding of the processing banner.",
    "MeetingPageMetrics.processingBannerPaddingY": "The vertical padding of the processing banner.",
    "MeetingPageMetrics.processingDetailSize": "The font size of the processing banner detail line.",
    "MeetingPageMetrics.processingLabelColumnWidth": "The width of the processing status label column.",
    "MeetingPageMetrics.processingSpinnerSize": "The size of the processing banner spinner.",
    "MeetingPageMetrics.processingStatusLabelSize": "The font size of a processing status label.",
    "MeetingPageMetrics.processingStatusRowHeight": "The height of a processing status row.",
    "MeetingPageMetrics.processingStatusSize": "The font size of processing status row text.",
    "MeetingPageMetrics.processingTitleSize": "The font size of the processing banner title.",
    "MeetingPageMetrics.railChapterGlyphSize": "The size of a chapter glyph in the context rail.",
    "MeetingPageMetrics.railChapterNameSize": "The font size of a chapter name in the context rail.",
    "MeetingPageMetrics.railChapterRowHeight": "The height of a chapter row in the context rail.",
    "MeetingPageMetrics.railHeadingGap": "The gap after a context rail heading.",
    "MeetingPageMetrics.railHeadingHeight": "The height of a context rail heading line.",
    "MeetingPageMetrics.railHeadingSize": "The font size of a context rail heading.",
    "MeetingPageMetrics.railLabelSize": "The font size of a context rail section label.",
    "MeetingPageMetrics.railPaddingHorizontal": "The horizontal padding of the context rail.",
    "MeetingPageMetrics.railPaddingVertical": "The vertical padding of the context rail.",
    "MeetingPageMetrics.railPersonAvatarFontSize": "The font size of the initials in a rail person avatar.",
    "MeetingPageMetrics.railPersonAvatarSize": "The size of a rail person avatar.",
    "MeetingPageMetrics.railPersonNameSize": "The font size of a rail person name.",
    "MeetingPageMetrics.railPersonRowHeight": "The height of a rail person row.",
    "MeetingPageMetrics.railRelatedRowHeight": "The height of a rail related meeting row.",
    "MeetingPageMetrics.railSectionSpacing": "The spacing between context rail sections.",
    "MeetingPageMetrics.railTalkMeterHeight": "The height of the talk meter in a rail person row.",
    "MeetingPageMetrics.railTalkMeterWidth": "The width of the talk meter in a rail person row.",
    "MeetingPageMetrics.railTalkTimeSize": "The font size of the talk time in a rail person row.",
    "MeetingPageMetrics.recordingBarGap": "The gap between recording bar parts.",
    "MeetingPageMetrics.recordingBarHeight": "The height of the recording bar.",
    "MeetingPageMetrics.recordingBarShortHeight": "The height of the recording bar on a short page.",
    "MeetingPageMetrics.recordingDividerHeight": "The height of the vertical divider in the recording bar.",
    "MeetingPageMetrics.recordingDotSize": "The size of the recording dot.",
    "MeetingPageMetrics.recordingLabelSize": "The font size of the recording bar title label.",
    "MeetingPageMetrics.recordingModeSize": "The font size of the recording bar mode line.",
    "MeetingPageMetrics.recordingTimerSize": "The font size of the recording timer.",
    "MeetingPageMetrics.recordingWaveformBarGap": "The gap between recording waveform bars.",
    "MeetingPageMetrics.recordingWaveformBarWidth": "The width of a recording waveform bar.",
    "MeetingPageMetrics.recordingWaveformHeight": "The height of the recording waveform.",
    "MeetingPageMetrics.recordingWaveformWidth": "The width of the recording waveform.",
    "MeetingPageMetrics.timeLinkFontSize": "The font size of a time link.",
    "MeetingPageMetrics.timeLinkGlyphSize": "The size of a time link glyph.",
    "MeetingPageMetrics.timeLinkPaddingX": "The horizontal padding of a time link.",
    "MeetingPageMetrics.timeLinkPaddingY": "The vertical padding of a time link.",
    "MeetingPageMetrics.transcriptCompactSpeakerColumnWidth": "The speaker column width of a compact transcript gutter.",
    "MeetingPageMetrics.transcriptMessageLineSpacing": "The line spacing of transcript message text.",
    "MeetingPageMetrics.transcriptMessageSize": "The font size of transcript message text.",
    "MeetingPageMetrics.transcriptRowTrailingPadding": "The trailing padding of a transcript row.",
    "MeetingPageMetrics.transcriptRowVerticalPadding": "The vertical padding of a transcript row.",
    "MeetingPageMetrics.transcriptSpeakerAvatarFontSize": "The font size of the initials in a transcript speaker avatar.",
    "MeetingPageMetrics.transcriptSpeakerAvatarSize": "The size of a transcript speaker avatar.",
    "MeetingPageMetrics.transcriptSpeakerColumnWidth": "The width of the transcript speaker column.",
    "MeetingPageMetrics.transcriptSpeakerNameSize": "The font size of a transcript speaker name.",
    "MeetingPageMetrics.transcriptTimeGutterWidth": "The width of the transcript time gutter.",
    "MeetingPageMetrics.transcriptTimeSize": "The font size of transcript time text.",
    "NotesEditorMetrics.blockMenuWidth": "The width of the block menu panel.",
    "NotesEditorMetrics.bubbleButtonCorner": "The corner radius of a selection bubble button.",
    "NotesEditorMetrics.bubbleColorBarHeight": "The height of the bar under the letter of the color button.",
    "NotesEditorMetrics.bubbleColorBarWidth": "The width of the bar under the letter of the color button.",
    "NotesEditorMetrics.bubbleButtonHeight": "The height of a selection bubble button.",
    "NotesEditorMetrics.bubbleButtonPaddingX": "The horizontal padding of a labelled selection bubble button.",
    "NotesEditorMetrics.bubbleGlyphButtonWidth": "The width of a glyph-only selection bubble button.",
    "NotesEditorMetrics.bubbleGlyphGap": "The gap between controls in the selection bubble row.",
    "NotesEditorMetrics.chipHeight": "The height of a task owner or due chip in the notes editor.",
    "NotesEditorMetrics.dueChipCorner": "The corner radius of a due chip.",
    "NotesEditorMetrics.dueChipFontSize": "The font size of a due chip label.",
    "NotesEditorMetrics.dueChipGlyphSize": "The size of a due chip glyph.",
    "NotesEditorMetrics.handleControlSize": "The height of a block handle control.",
    "NotesEditorMetrics.handleCorner": "The corner radius of the active block handle grip plate.",
    "NotesEditorMetrics.handleGripDotSize": "The size of a grip dot in the block handle.",
    "NotesEditorMetrics.handleGripWidth": "The width of the grip alone in a narrow margin.",
    "NotesEditorMetrics.handleIconSize": "The size of the insert glyph in the block handle.",
    "NotesEditorMetrics.handlePaddingY": "The vertical padding of the block handle strip.",
    "NotesEditorMetrics.handleStripWidth": "The width of the full block handle strip.",
    "NotesEditorMetrics.headingSize": "The font size of a notes heading.",
    "NotesEditorMetrics.ownerAvatarFontSize": "The font size of the initials in a task owner avatar.",
    "NotesEditorMetrics.ownerAvatarSize": "The size of a task owner avatar.",
    "NotesEditorMetrics.ownerChipCorner": "The corner radius of a task owner chip.",
    "NotesEditorMetrics.ownerChipPaddingRight": "The right padding of a task owner chip.",
    "NotesEditorMetrics.ownerChipPaddingX": "The horizontal padding of a task owner chip.",
    "NotesEditorMetrics.ownerNameSize": "The font size of a task owner name.",
    "NotesEditorMetrics.pageActionCorner": "The corner radius of a page action button.",
    "NotesEditorMetrics.pageActionFontSize": "The font size of a page action label.",
    "NotesEditorMetrics.pageActionGap": "The gap between a page action glyph and its label.",
    "NotesEditorMetrics.pageActionGlyphSize": "The size of a page action glyph.",
    "NotesEditorMetrics.pageActionHeight": "The height of a page action button.",
    "NotesEditorMetrics.pageActionPaddingX": "The horizontal padding inside a page action button.",
    "NotesEditorMetrics.pageActionsGap": "The gap between page actions in the row.",
    "NotesEditorMetrics.pageActionsPaddingX": "The row padding of the page actions row.",
    "NotesEditorMetrics.pageActionsRowHeight": "The height of the page actions row with a title.",
    "NotesEditorMetrics.savedStatusGlyphSize": "The size of the saved status glyph.",
    "NotesEditorMetrics.savedStatusSize": "The font size of the saved status words.",
    "NotesEditorMetrics.selectionBubbleCorner": "The corner radius of the selection bubble.",
    "NotesEditorMetrics.selectionBubblePaddingX": "The horizontal padding inside the selection bubble rows.",
    "NotesEditorMetrics.selectionBubblePaddingY": "The vertical padding inside the selection bubble.",
    "NotesEditorMetrics.selectionBubbleRowHeight": "The height of the selection bubble row.",
    "NotesEditorMetrics.slashPanelWidth": "The width of the slash inserter panel.",
    "NotesEditorMetrics.suggestionTitleSize": "The font size of a suggestion title in the notes editor.",
    "NotesEditorMetrics.taskCheckboxSize": "The size of a task check box.",
    "NotesEditorMetrics.taskDueChipWidth": "The width of a task due chip column.",
    "NotesEditorMetrics.taskOwnerChipWidth": "The width of a task owner chip column.",
    "NotesEditorMetrics.taskRowGap": "The gap between task row parts.",
    "NotesEditorMetrics.taskRowHeight": "The height of a task row in the notes editor.",
    "NotesEditorMetrics.taskTextSize": "The font size of task text.",
    "NotesEditorMetrics.timestampChipCorner": "The corner radius of a timestamp chip.",
    "NotesEditorMetrics.timestampChipFontSize": "The font size of a timestamp chip label.",
    "NotesEditorMetrics.timestampChipGlyphSize": "The size of a timestamp chip glyph.",
    "NotesEditorMetrics.timestampChipPaddingX": "The horizontal padding of a timestamp chip.",
    "NotesEditorMetrics.toolbarButtonCorner": "The corner radius of a notes toolbar button.",
    "NotesEditorMetrics.toolbarButtonHeight": "The height of a notes toolbar button.",
    "NotesEditorMetrics.toolbarButtonPaddingX": "The horizontal padding of a labelled notes toolbar button.",
    "NotesEditorMetrics.toolbarCorner": "The corner radius of the notes toolbar bar.",
    "NotesEditorMetrics.toolbarFontSize": "The font size of notes toolbar labels.",
    "NotesEditorMetrics.toolbarHeight": "The height of the notes toolbar bar.",
    "NotesEditorMetrics.toolbarIconSize": "The size of a notes toolbar glyph.",
    "NotesEditorMetrics.toolbarPaddingX": "The horizontal padding inside the notes toolbar bar.",
    "NotesEditorMetrics.toolbarSeparatorGap": "The gap around a notes toolbar group separator.",
    "NotesEditorMetrics.toolbarSeparatorHeight": "The height of a notes toolbar group separator.",
    "NotesEditorMetrics.turnIntoPanelWidth": "The width of the Turn into panel.",
    "RecordingIndicatorStyleMetrics.barHeights": "The heights of the waveform bars in the recording preview.",
    "RecordingIndicatorStyleMetrics.barSpacing": "The spacing between waveform bars in the recording preview.",
    "RecordingIndicatorStyleMetrics.barWidth": "The width of a waveform bar in the recording preview.",
    "RecordingIndicatorStyleMetrics.capsuleHeight": "The height of the at-rest preview capsule.",
    "RecordingIndicatorStyleMetrics.capsuleWidth": "The width of the at-rest preview capsule.",
    "RecordingIndicatorStyleMetrics.housingSize": "The size of the camera housing in the preview field.",
    "RecordingIndicatorStyleMetrics.listeningFontSize": "The font size of the listening words in the preview.",
    "RecordingIndicatorStyleMetrics.notchRadius": "The corner radius of the notch bar in the preview.",
    "RecordingIndicatorStyleMetrics.previewFieldSize": "The size of a style preview field.",
    "RecordingIndicatorStyleMetrics.previewSpacing": "The spacing in a style preview field.",
    "RecordingIndicatorStyleMetrics.quietBarHeight": "The height of the quiet bar in the recording preview.",
    "RecordingIndicatorStyleMetrics.quietBarWidth": "The width of the quiet bar in the recording preview.",
    "RecordingIndicatorStyleMetrics.recordingCapsuleHeight": "The height of the recording preview capsule.",
    "RecordingIndicatorStyleMetrics.recordingCapsuleWidth": "The width of the recording preview capsule.",
    "RecordingIndicatorStyleMetrics.rowDetailFontSize": "The font size of a style row detail line.",
    "RecordingIndicatorStyleMetrics.rowTitleFontSize": "The font size of a style row title.",
    "SettingsFormMetrics.cardHeadingBottomSpacing": "The spacing below a settings card heading.",
    "SettingsFormMetrics.cardHeadingInset": "How far a settings form heading stands inside its hairline.",
    "SettingsFormMetrics.formLineInset": "How far a settings form hairline stands in from the column edge.",
    "SettingsFormMetrics.formRowInset": "How far settings form row text stands in from its hairline.",
    "SettingsFormMetrics.formTextInset": "How far settings form text and controls stand in from the column edge.",
    "SettingsFormMetrics.cardRowInset": "The inset of a settings card row.",
    "SettingsFormMetrics.headingTopSpacing": "The spacing above a settings form heading.",
    "SettingsFormMetrics.skeletonBarHeight": "The height of a settings skeleton bar.",
    "SettingsFormMetrics.skeletonHeadingLineHeight": "The line height of a settings skeleton heading.",
    "SetupMetrics.arrowSpacing": "The spacing between setup footer arrows.",
    "SetupMetrics.backArrowSize": "The size of the setup back arrow.",
    "SetupMetrics.buttonTextSize": "The font size of setup footer button text.",
    "SetupMetrics.forwardArrowSize": "The size of the setup forward arrow.",
    "SetupMetrics.horizontalPadding": "The horizontal padding in a setup form.",
    "SetupMetrics.quietSpacing": "The spacing of quiet setup footer actions.",
    "SetupMetrics.quietTextSize": "The font size of quiet setup footer text.",
    "SetupMetrics.spacing": "The spacing of setup footer actions.",
    "SidebarViewMetrics.brandMarkCorner": "The corner radius of the sidebar brand mark diamond.",
    "SidebarViewMetrics.dragChipMaxWidth": "The most width a dragged sidebar chip takes.",
    "SidebarViewMetrics.folderDepthIndent": "How far each folder tree level indents.",
    "SidebarViewMetrics.folderDisclosureHeight": "The height of the folder disclosure slot.",
    "SidebarViewMetrics.folderDisclosureWidth": "The width of the folder disclosure slot.",
    "SidebarViewMetrics.meetingsHeaderActionWidth": "The width of the meetings header action in the sidebar.",
    "SidebarViewMetrics.preparationStatusLineSpacing": "The line spacing of the preparation status text.",
    "SidebarViewMetrics.railDotSide": "The side of a rail status dot.",
    "SidebarViewMetrics.railRuleWidth": "The width of the rule under a rail group.",
    "SidebarViewMetrics.scrollFadeHeight": "The height of the sidebar scroll fade band.",
    "SidebarViewMetrics.sectionHeaderBottomInset": "The bottom inset of a sidebar section header.",
    "SidebarViewMetrics.sectionHeaderTopInset": "The top inset of a sidebar section header.",
    "TranscriberActionPanelMetrics.dismissBoxSide": "The side of the dismiss box in a panel.",
    "TranscriberActionPanelMetrics.iconColumnWidth": "The width of the icon column in panel rows.",
    "TranscriberActionPanelMetrics.markColumnWidth": "The width of the mark column in panel rows.",
    "TranscriberActionPanelMetrics.mixedMarkHeight": "The height of the mixed mark dash in panel rows.",
    "TranscriberActionPanelMetrics.mixedMarkWidth": "The width of the mixed mark dash in panel rows.",
    "TranscriberBarChartMetrics.axisLabelOffset": "How far axis labels stand from the plot.",
    "TranscriberBarChartMetrics.axisLabelWidth": "The width of an axis label column.",
    "TranscriberBarChartMetrics.cornerRadius": "The corner radius of a bar.",
    "TranscriberBarChartMetrics.crosshairWidth": "The width of the bar chart crosshair.",
    "TranscriberBarChartMetrics.dashOff": "The off length of a dashed grid line.",
    "TranscriberBarChartMetrics.dashOn": "The on length of a dashed grid line.",
    "TranscriberBarChartMetrics.datePillPaddingVertical": "The vertical padding of the bar chart date pill.",
    "TranscriberBarChartMetrics.dotSize": "The size of the busiest-bar dot.",
    "TranscriberBarChartMetrics.emptyLineWidth": "The width of the empty line in an empty bar chart.",
    "TranscriberBarChartMetrics.plotLeading": "The leading margin of the bar chart plot.",
    "TranscriberBarChartMetrics.plotTop": "The top margin of the bar chart plot.",
    "TranscriberBarChartMetrics.plotTrailing": "The trailing margin of the bar chart plot.",
    "TranscriberBarChartMetrics.tooltipOffset": "How far the bar chart tooltip stands from its bar.",
    "TranscriberBarChartMetrics.tooltipPaddingHorizontal": "The horizontal padding of the bar chart tooltip.",
    "TranscriberBarChartMetrics.tooltipPaddingVertical": "The vertical padding of the bar chart tooltip.",
    "TranscriberBarChartMetrics.tooltipVerticalInset": "The vertical inset of the bar chart tooltip.",
    "TranscriberBarChartMetrics.xLabelArea": "The height of the bar chart x-axis label area.",
    "TranscriberBarChartMetrics.zeroHeight": "The height of a zero bar in the bar chart.",
    "TranscriberBrowserMetrics.avatar": "The size of a browser avatar face.",
    "TranscriberBrowserMetrics.card": "The width of the browser person card.",
    "TranscriberBrowserMetrics.chip": "The height of a browser chip.",
    "TranscriberBrowserMetrics.overlap": "How far browser avatars overlap.",
    "TranscriberBrowserMetrics.place": "The height of a browser place row.",
    "TranscriberCalendarHeatmapMetrics.compactCellHeight": "The cell height at compact heatmap size.",
    "TranscriberCalendarHeatmapMetrics.compactWidth": "The grid width at compact heatmap size.",
    "TranscriberCalendarHeatmapMetrics.gap": "The gap between heatmap cells.",
    "TranscriberCalendarHeatmapMetrics.pagerIconSize": "The size of a month pager glyph.",
    "TranscriberCalendarHeatmapMetrics.radius": "The corner radius of a heatmap cell.",
    "TranscriberCalendarHeatmapMetrics.regularCellHeight": "The cell height at regular heatmap size.",
    "TranscriberCalendarHeatmapMetrics.regularWidth": "The grid width at regular heatmap size.",
    "TranscriberCalendarHeatmapMetrics.swatchRadius": "The radius of a legend swatch corner.",
    "TranscriberCalendarHeatmapMetrics.swatchSize": "The size of a legend swatch.",
    "TranscriberCalendarHeatmapMetrics.todayOutlineInset": "How far the today outline stands outside its heatmap cell.",
    "TranscriberCalendarHeatmapMetrics.todayOutlineWidth": "The width of the today outline on a heatmap cell.",
    "TranscriberCalendarHeatmapMetrics.tooltipPaddingHorizontal": "The horizontal padding of the heatmap tooltip.",
    "TranscriberCalendarHeatmapMetrics.tooltipPaddingVertical": "The vertical padding of the heatmap tooltip.",
    "TranscriberCallNoticeMetrics.cardWidth": "The width of a call notice card.",
    "TranscriberCallNoticeMetrics.closeSize": "The size of the call notice close button.",
    "TranscriberCallNoticeMetrics.cornerRadius": "The corner radius of a call notice card.",
    "TranscriberCallNoticeMetrics.messageSize": "The font size of a call notice message.",
    "TranscriberCallNoticeMetrics.promptMenuWidth": "The width of the call notice prompt menu.",
    "TranscriberCallNoticeMetrics.sideInset": "The side inset of a call notice.",
    "TranscriberCallNoticeMetrics.stripHeight": "The height of the call notice countdown strip.",
    "TranscriberCallNoticeMetrics.titleSize": "The font size of a call notice title.",
    "TranscriberCallNoticeMetrics.verticalInset": "The vertical inset of a call notice.",
    "TranscriberDateFieldMetrics.dayColumnWidth": "The width of a calendar day column.",
    "TranscriberDateFieldMetrics.dayGridSpacing": "The gap between calendar day cells.",
    "TranscriberDateFieldMetrics.dotSide": "The side of a month picker day dot.",
    "TranscriberDateFieldMetrics.fieldLeadingInset": "The leading inset of the date field text.",
    "TranscriberDateFieldMetrics.highlightInset": "The inset of the panel top highlight line.",
    "TranscriberDateFieldMetrics.monthPickerDayWidth": "The width of a month picker day column.",
    "TranscriberDateFieldMetrics.monthPickerRowHeight": "The height of a month picker week row.",
    "TranscriberDateFieldMetrics.monthColumnRowHeight": "The height of a week row of a month that sits in a column.",
    "TranscriberDateFieldMetrics.monthColumnMarkSide": "The side of the today or chosen day square of a month in a column.",
    "TranscriberDateFieldMetrics.monthPickerWeekWidth": "The width of the month picker week number column.",
    "TranscriberDateFieldMetrics.panelCorner": "The corner radius of the calendar panel.",
    "TranscriberDateFieldMetrics.panelWidth": "The width of the calendar panel.",
    "TranscriberDateFieldMetrics.ringWidth": "The width of the month picker upcoming-day ring.",
    "TranscriberDateFieldMetrics.weekdayRowHeight": "The height of the calendar weekday row.",
    "TranscriberInlineTableMetrics.cellInset": "The inset inside an editable table cell.",
    "TranscriberInlineTableMetrics.headerHeight": "The height of the editable table header.",
    "TranscriberInlineTableMetrics.headerLabelSize": "The font size of an editable table header label.",
    "TranscriberInlineTableMetrics.rowHeight": "The height of an editable table row.",
    "TranscriberInlineTableMetrics.rowRadius": "The corner radius of an editable table row plate.",
    "TranscriberLineChartMetrics.activeDotSize": "The size of the active line chart dot.",
    "TranscriberLineChartMetrics.dotRing": "The ring width of a line chart dot.",
    "TranscriberLineChartMetrics.dotSize": "The size of a line chart dot.",
    "TranscriberLineChartMetrics.lineWidth": "The width of the line chart line.",
    "TranscriberLineChartMetrics.valueLift": "How far a value label rises above its line chart dot.",
    "TranscriberLineChartMetrics.valueSize": "The size of a line chart value label box.",
    "TranscriberListMetrics.actionPanelAvatarFontSize": "The font size of a person avatar in an action panel row.",
    "TranscriberListMetrics.actionPanelFadeHeight": "The height of the fade at a cut edge of a scrolling action panel list.",
    "TranscriberListMetrics.actionPanelHairline": "The hairline width in an action panel.",
    "TranscriberListMetrics.actionPanelMaxHeight": "The most height of an action panel.",
    "TranscriberListMetrics.actionPanelPadding": "The padding inside an action panel.",
    "TranscriberListMetrics.actionPanelRoomCap": "The most a panel list grows to where its panel has the room.",
    "TranscriberListMetrics.actionPanelRowHeight": "The height of an action panel row.",
    "TranscriberListMetrics.actionPanelScrollCap": "The scroll list cap of an action panel before it grows into available room.",
    "TranscriberListMetrics.actionPanelSearchHeight": "The height of the action panel search field.",
    "TranscriberListMetrics.leadingTextWidth": "The width of the leading text column in a list row.",
    "TranscriberListMetrics.menuBackRowHeight": "The height of the menu panel back row.",
    "TranscriberListMetrics.menuListMaxWidth": "The widest width of a menu panel list.",
    "TranscriberListMetrics.menuListWithFieldWidth": "The width of a menu panel list with a filter field.",
    "TranscriberListMetrics.meterMinWidth": "The least width of a list row meter.",
    "TranscriberListMetrics.meterRadius": "The corner radius of a list row meter.",
    "TranscriberListMetrics.percentWidth": "The width of a percent accessory column in a list row.",
    "TranscriberListMetrics.ringSide": "The side of a ring accessory in a list row.",
    "TranscriberListMetrics.rowHeight": "The height of a list row.",
    "TranscriberListMetrics.setupAccessorySpacing": "The spacing of setup row accessories.",
    "TranscriberListMetrics.setupActionHeight": "The height of a setup row action.",
    "TranscriberListMetrics.setupHorizontalPadding": "The horizontal padding of a setup row.",
    "TranscriberListMetrics.setupSpacing": "The spacing between setup row parts.",
    "TranscriberListMetrics.setupStatusGlyphSize": "The size of a setup row status glyph.",
    "TranscriberListMetrics.setupStatusSize": "The font size of setup row status text.",
    "TranscriberListMetrics.setupStatusSpacing": "The spacing of a setup row status.",
    "TranscriberListMetrics.setupSubtitleSize": "The font size of a setup row subtitle.",
    "TranscriberListMetrics.setupTextSpacing": "The spacing between setup row text lines.",
    "TranscriberListMetrics.statWidth": "The width of a stat accessory column in a list row.",
    "TranscriberListMetrics.titleSize": "The font size of a list row title.",
    "TranscriberNoticeMetrics.actionHeight": "The height of a notice action button.",
    "TranscriberNoticeMetrics.glyphSize": "The size of a notice status glyph.",
    "TranscriberNoticeMetrics.rowGap": "The gap between notice rows.",
    "TranscriberPaneDividerMetrics.gripBottomInset": "The bottom inset of the pane divider grip.",
    "TranscriberPaneDividerMetrics.gripHeight": "The height of the horizontal pane divider grip.",
    "TranscriberPaneDividerMetrics.verticalGripHeight": "The height of the vertical pane divider grip.",
    "TranscriberPaneHeaderMetrics.crumbGap": "The gap between pane header crumbs.",
    "TranscriberPaneHeaderMetrics.crumbSize": "The font size of a pane header crumb.",
    "TranscriberPaneHeaderMetrics.currentCrumbSize": "The font size of the current pane header crumb.",
    "TranscriberPaneHeaderMetrics.gap": "The gap between pane header parts.",
    "TranscriberPaneHeaderMetrics.historyButtonSize": "The size of a pane header history button.",
    "TranscriberPaneHeaderMetrics.historyIconSize": "The size of a pane header history glyph.",
    "TranscriberPaneHeaderMetrics.horizontalPadding": "The horizontal padding of a pane header.",
    "TranscriberPaneHeaderMetrics.separatorSize": "The size of a pane header separator glyph.",
    "TranscriberPaneHeaderSetupMetrics.subtitleLineHeight": "The line height of a setup pane header subtitle.",
    "TranscriberPaneHeaderSetupMetrics.subtitleSize": "The font size of a setup pane header subtitle.",
    "TranscriberPaneHeaderSetupMetrics.subtitleSpacing": "The spacing above a setup pane header subtitle.",
    "TranscriberPaneHeaderSetupMetrics.titleLineHeight": "The line height of a setup pane header title.",
    "TranscriberPaneHeaderSetupMetrics.titleSize": "The font size of a setup pane header title.",
    "TranscriberPaneHeaderSetupMetrics.titleTracking": "The tracking of a setup pane header title.",
    "TranscriberPlayerMetrics.playSize": "The size of the player play circle.",
    "TranscriberPlayerMetrics.skipGlyph": "The size of a player skip glyph.",
    "TranscriberPlayerMetrics.skipLabelSize": "The font size of the player skip seconds label.",
    "TranscriberPlayerMetrics.skipTarget": "The target size of a player skip button.",
    "TranscriberSliderMetrics.highDotSide": "The side of the large end dot of a slider track.",
    "TranscriberSliderMetrics.thumbSide": "The side of a slider thumb.",
    "TranscriberSortChipMetrics.labelHorizontalInset": "The horizontal inset of the sort chip label.",
    "TranscriberStatStripMetrics.compactCellsHeight": "The height of the compact stat strip cell rows.",
    "TranscriberStatStripMetrics.compactGap": "The gap between compact stat strip cells.",
    "TranscriberStatStripMetrics.denseGap": "The gap between dense stat strip cells.",
    "TranscriberStatStripMetrics.dividerWidth": "The width of a stat strip cell divider.",
    "TranscriberStatStripMetrics.inlineItemGap": "The gap between inline stat strip items.",
    "TranscriberStatStripMetrics.radius": "The corner radius of the stat strip card.",
    "TranscriberStatStripMetrics.regularGap": "The gap between regular stat strip cells.",
    "TranscriberStatStripMetrics.valueTracking": "The tracking of a stat strip value.",
    "TranscriberSteppedSliderMetrics.markHeight": "The height of a stepped slider tick mark.",
    "TranscriberSteppedSliderMetrics.thumbSide": "The side of a stepped slider thumb.",
    "TranscriberTableMarkMetrics.dotSide": "The side of a table group needs-action dot.",
    "TranscriberTableMarkMetrics.meterHeight": "The height of a table value meter.",
    "TranscriberTableMarkMetrics.meterWidth": "The width of a table value meter.",
    "TranscriberUnderlineTabMetrics.height": "The height of an underline tab row.",
    "TranscriberUnderlineTabMetrics.labelSize": "The font size of an underline tab label.",
    "TranscriberUnderlineTabMetrics.spacing": "The gap between underline tabs.",
    "TranscriberUnderlineTabMetrics.underline": "The thickness of the underline tab indicator.",
    "TranscriberUnderlineTabViewMetrics.labelBottomInset": "The bottom inset of an underline tab label.",
    "ZoomedCheckboxMetrics.checkBoxSide": "The side of the drawn check box.",
    "ZoomedCheckboxMetrics.checkGlyph": "The size of the check glyph inside the box.",
}

HAND_TOKEN_MEANINGS_BY_LEAF: dict[str, str] = {
    "glyphWeightDisplay": "The Regular Phosphor weight, for display glyphs at 24 points and up.",
    "glyphWeightLine": "The Bold Phosphor weight, for glyphs at rest.",
    "glyphWeightState": "The Fill Phosphor weight, for a glyph in an active or selected state.",
    "textPrimaryHex": "The hex form of the primary white ink.",
}


def marker(kind: str, side: str) -> str:
    """Return one marker line for a block kind and side."""
    return f"<!-- component-pages:{kind}:{side} -->"


# ───────────────────────────────────────────────────────────────
# 2. SWIFTSOURCE SANITIZING
# ───────────────────────────────────────────────────────────────


def sanitize(text: str) -> str:
    """Blank comments and string literal parts while keeping the length.

    String interpolations keep their code. Newlines stay so offsets and line
    numbers still match the source text.
    """
    out = list(text)
    size = len(text)

    def blank(start: int, stop: int) -> None:
        for index in range(start, min(stop, size)):
            if out[index] != "\n":
                out[index] = " "

    # Frames are (kind, depth). The base frame is plain code. An
    # interpolation frame is code with a parenthesis depth that returns to
    # the string frame when the depth reaches zero.
    stack: list[tuple[str, int]] = [("code", 0)]
    index = 0
    while index < size:
        kind, depth = stack[-1]
        char = text[index]
        nxt = text[index + 1] if index + 1 < size else ""
        if kind == "line":
            if char == "\n":
                stack.pop()
            else:
                out[index] = " "
            index += 1
            continue
        if kind == "block":
            if char == "/" and nxt == "*":
                blank(index, index + 2)
                stack[-1] = ("block", depth + 1)
                index += 2
            elif char == "*" and nxt == "/":
                blank(index, index + 2)
                if depth <= 1:
                    stack.pop()
                else:
                    stack[-1] = ("block", depth - 1)
                index += 2
            else:
                if char != "\n":
                    out[index] = " "
                index += 1
            continue
        if kind in ("string", "multiline"):
            quote_end = '"""' if kind == "multiline" else '"'
            if kind == "string" and char == '"':
                out[index] = " "
                stack.pop()
                index += 1
            elif kind == "multiline" and text.startswith(quote_end, index):
                blank(index, index + 3)
                stack.pop()
                index += 3
            elif char == "\\" and nxt == "(":
                blank(index, index + 2)
                stack.append(("code", 1))
                index += 2
            elif char == "\\" and nxt:
                blank(index, index + 2)
                index += 2
            else:
                if char != "\n":
                    out[index] = " "
                index += 1
            continue
        # Code frame.
        if char == "/" and nxt == "/":
            blank(index, index + 2)
            stack.append(("line", 0))
            index += 2
        elif char == "/" and nxt == "*":
            blank(index, index + 2)
            stack.append(("block", 1))
            index += 2
        elif text.startswith('"""', index):
            blank(index, index + 3)
            stack.append(("multiline", 0))
            index += 3
        elif char == '"':
            out[index] = " "
            stack.append(("string", 0))
            index += 1
        elif depth > 0 and char == "(":
            stack[-1] = ("code", depth + 1)
            index += 1
        elif depth > 0 and char == ")":
            if depth == 1:
                out[index] = " "
                stack.pop()
            else:
                stack[-1] = ("code", depth - 1)
            index += 1
        else:
            index += 1
    return "".join(out)


def find_matching(text: str, open_index: int) -> int:
    """Return the index of the close for the open at open_index, or -1."""
    pairs = {"(": ")", "{": "}", "[": "]"}
    opening = text[open_index]
    closing = pairs[opening]
    depth = 0
    for index in range(open_index, len(text)):
        if text[index] == opening:
            depth += 1
        elif text[index] == closing:
            depth -= 1
            if depth == 0:
                return index
    return -1


def split_top_level(text: str) -> list[tuple[int, int]]:
    """Split offsets at commas that sit outside every bracket pair."""
    parts: list[tuple[int, int]] = []
    start = 0
    paren = bracket = brace = angle = 0
    index = 0
    while index < len(text):
        char = text[index]
        if char == "-" and index + 1 < len(text) and text[index + 1] == ">":
            index += 2
            continue
        if char == "(":
            paren += 1
        elif char == ")":
            paren -= 1
        elif char == "[":
            bracket += 1
        elif char == "]":
            bracket -= 1
        elif char == "{":
            brace += 1
        elif char == "}":
            brace -= 1
        elif char == "<" and angle == 0 and paren == bracket == brace == 0:
            before = text[:index].rstrip()
            after = text[index + 1] if index + 1 < len(text) else ""
            if before and (before[-1].isalnum() or before[-1] in "_>)]"):
                if after.isalpha() or after in "_[":
                    angle += 1
        elif char == ">" and angle > 0 and (index == 0 or text[index - 1] != "-"):
            angle -= 1
        elif char == "," and paren == bracket == brace == angle == 0:
            parts.append((start, index))
            start = index + 1
        index += 1
    parts.append((start, len(text)))
    return [(a, b) for a, b in parts if text[a:b].strip()]


def top_level_offset(text: str, needle: str) -> int:
    """Return the offset of the first top level needle, or -1."""
    paren = bracket = brace = angle = 0
    index = 0
    while index < len(text):
        char = text[index]
        if char == "-" and index + 1 < len(text) and text[index + 1] == ">":
            index += 2
            continue
        if char == "(":
            paren += 1
        elif char == ")":
            paren -= 1
        elif char == "[":
            bracket += 1
        elif char == "]":
            bracket -= 1
        elif char == "{":
            brace += 1
        elif char == "}":
            brace -= 1
        elif char == "<" and angle == 0 and paren == bracket == brace == 0:
            before = text[:index].rstrip()
            after = text[index + 1] if index + 1 < len(text) else ""
            if before and (before[-1].isalnum() or before[-1] in "_>)]"):
                if after.isalpha() or after in "_[":
                    angle += 1
        elif char == ">" and angle > 0 and (index == 0 or text[index - 1] != "-"):
            angle -= 1
        elif char == needle and paren == bracket == brace == angle == 0:
            if needle == "=" and (
                (index + 1 < len(text) and text[index + 1] == "=")
                or (index > 0 and text[index - 1] in "=<>!")
            ):
                index += 1
                continue
            return index
        index += 1
    return -1


def brace_depth_at(text: str, offset: int) -> int:
    """Count unclosed braces before an offset in sanitized text."""
    depth = 0
    for char in text[:offset]:
        if char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
    return depth


def collapse(text: str) -> str:
    """Collapse every whitespace run to one space."""
    return re.sub(r"\s+", " ", text).strip()


def doc_meaning_before(original: str, offset: int) -> str:
    """Return the doc comment block that stands directly over an offset."""
    start = original.rfind("\n", 0, offset)
    lines = original[: start if start >= 0 else offset].splitlines()
    collected: list[str] = []
    for line in reversed(lines):
        stripped = line.strip()
        if stripped.startswith("///"):
            collected.append(stripped[3:].strip())
        elif stripped == "":
            break
        elif collected:
            break
        else:
            # Skip attribute lines that stand between the doc and the decl.
            if stripped.startswith("@"):
                continue
            break
    collected.reverse()
    return collapse(" ".join(collected))


# ───────────────────────────────────────────────────────────────
# 3. TOKEN CATALOG
# ───────────────────────────────────────────────────────────────


@dataclass
class CatalogEntry:
    """One catalog value and meaning for a role leaf name."""

    dotted: str
    value: str
    meaning: str
    priority: int


def format_scalar(value: object) -> str:
    """Format one catalog scalar for a table cell."""
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, float) and value.is_integer():
        return str(int(value))
    return str(value)


def format_catalog_value(node: object, by_dotted: dict[str, object], depth: int = 0) -> str:
    """Format a catalog node value, following one value reference."""
    if not isinstance(node, dict):
        return format_scalar(node)
    raw = node.get("$value")
    if raw is None and "value" in node:
        raw = node.get("value")
    if raw is not None:
        if isinstance(raw, str) and raw.startswith("{") and raw.endswith("}") and depth < 3:
            target = by_dotted.get(raw[1:-1])
            if target is not None:
                return format_catalog_value(target, by_dotted, depth + 1)
            return raw[1:-1]
        if isinstance(raw, dict):
            if "hex" in raw:
                text = str(raw["hex"])
                alpha = raw.get("alpha", 1)
                if isinstance(alpha, (int, float)) and alpha != 1:
                    text += f" at {format_scalar(alpha)}"
                return text
            if "value" in raw and "unit" in raw:
                return f"{format_scalar(raw['value'])} {raw['unit']}"
            return ", ".join(f"{key} {format_scalar(val)}" for key, val in raw.items())
        if isinstance(raw, list):
            kind = str(node.get("$type", "value"))
            return f"{kind}({', '.join(format_scalar(item) for item in raw)})"
        return format_scalar(raw)
    parts: list[str] = []
    for key, child in node.items():
        if key.startswith("$") or key in ("value", "meaning", "description", "name"):
            continue
        parts.append(f"{key} {format_catalog_value(child, by_dotted, depth + 1)}")
    return ", ".join(parts)


def catalog_meaning(node: object) -> str:
    """Return the meaning text of a catalog node, or an empty string."""
    if not isinstance(node, dict):
        return ""
    for key in ("$description", "meaning", "description"):
        value = node.get(key)
        if isinstance(value, str) and value.strip():
            return collapse(value)
    return ""


def load_catalog(path: Path | None) -> dict[str, list[CatalogEntry]]:
    """Index a token catalog by role leaf name.

    The nested export shape, a flat dotted shape and a token list shape all
    load. A missing file or an unreadable file gives an empty index.
    """
    index: dict[str, list[CatalogEntry]] = {}
    if path is None or not path.is_file():
        return index
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError):
        return index

    def add(dotted: str, node: object, priority: int, by_dotted: dict[str, object]) -> None:
        leaf = dotted.rsplit(".", 1)[-1]
        if not leaf or leaf.startswith("$"):
            return
        value = format_catalog_value(node, by_dotted)
        if value:
            index.setdefault(leaf, []).append(
                CatalogEntry(dotted, value, catalog_meaning(node), priority)
            )

    if isinstance(data, dict) and any(
        isinstance(value, dict) and "value" in value for value in data.values()
    ) and not any(key in data for key in SECTION_PRIORITY):
        by_dotted: dict[str, object] = dict(data)
        for dotted, node in data.items():
            if isinstance(node, dict):
                add(dotted, node, 1, by_dotted)
        return index

    entries: list = []
    if isinstance(data, list):
        entries = data
    elif isinstance(data, dict):
        for key in ("tokens", "entries", "catalog"):
            if isinstance(data.get(key), list):
                entries = data[key]
                break
    if entries:
        by_dotted = {}
        for entry in entries:
            if isinstance(entry, dict) and isinstance(entry.get("name"), str):
                by_dotted[entry["name"]] = entry
        for dotted, node in by_dotted.items():
            add(dotted, node, 1, by_dotted)
        return index

    if not isinstance(data, dict):
        return index
    by_dotted_nested: dict[str, object] = {}

    def collect(node: object, dotted: str) -> None:
        if isinstance(node, dict):
            if dotted:
                by_dotted_nested[dotted] = node
            for key, child in node.items():
                if key.startswith("$"):
                    continue
                collect(child, f"{dotted}.{key}" if dotted else key)

    collect(data, "")

    def walk(node: object, dotted: str, priority: int) -> None:
        if not isinstance(node, dict):
            return
        if dotted and ("$value" in node or "value" in node):
            add(dotted, node, priority, by_dotted_nested)
            return
        if dotted:
            # Group nodes such as a type style carry sub values. Index the
            # group under its leaf name as well as each sub value.
            children = [key for key in node if not key.startswith("$")]
            if children and all(
                isinstance(node[key], dict) for key in children
            ):
                add(dotted, node, priority, by_dotted_nested)
        for key, child in node.items():
            if key.startswith("$"):
                continue
            child_priority = SECTION_PRIORITY.get(key, priority) if "." not in dotted else priority
            walk(child, f"{dotted}.{key}" if dotted else key, child_priority)

    for top, node in data.items():
        if top.startswith("$"):
            continue
        walk(node, top, SECTION_PRIORITY.get(top, 1))
    return index


def catalog_lookup(index: dict[str, list[CatalogEntry]], leaf: str) -> CatalogEntry | None:
    """Return the best catalog entry for a leaf, or None when unclear."""
    entries = index.get(leaf)
    if not entries:
        return None
    best_priority = min(entry.priority for entry in entries)
    best = [entry for entry in entries if entry.priority == best_priority]
    values = {(entry.value, entry.meaning) for entry in best}
    if len(values) > 1:
        return None
    return best[0]


SWIFT_CATALOG_ENTRY_RE = re.compile(
    r'\.init\(\s*name:\s*"([^"]+)",\s*family:\s*\.(\w+),\s*value:\s*(.+?),\s*meaning:\s*"((?:[^"\\]|\\.)*)"',
    re.S,
)


def simplify_swift_value(expr: str) -> str:
    """Read a plain catalog value expression as its plain value."""
    text = collapse(expr).rstrip(",")
    for wrapper in ("number", "length", "duration"):
        prefix = f".{wrapper}("
        if text.startswith(prefix) and text.endswith(")"):
            return format_scalar(float(text[len(prefix):-1])) if re.fullmatch(r"-?\d+(?:\.\d+)?", text[len(prefix):-1].strip()) else text[len(prefix):-1].strip()
    return text


def load_swift_catalog(path: Path | None) -> dict[str, list[dict]]:
    """Read token names, families, values and meanings from the Swift catalog."""
    entries: dict[str, list[dict]] = {}
    if path is None or not path.is_file():
        return entries
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except OSError:
        return entries
    for match in SWIFT_CATALOG_ENTRY_RE.finditer(text):
        name, family, value, meaning = match.groups()
        entries.setdefault(name, []).append(
            {
                "family": family,
                "value": simplify_swift_value(value),
                "meaning": collapse(meaning.replace('\\"', '"')),
            }
        )
    return entries


def swift_family_preferences(dotted: str) -> list[str]:
    """List the Swift catalog families a dotted export name prefers, in order."""
    parts = dotted.split(".")
    if not parts:
        return []
    if parts[0] == "Primitives":
        return ["primitive"]
    if len(parts) > 1:
        return [parts[1], "color", "primitive"]
    return ["color", "primitive"]


def merge_swift_meanings(
    index: dict[str, list[CatalogEntry]], swift_entries: dict[str, list[dict]]
) -> None:
    """Fill empty meanings in a catalog index from the Swift catalog."""
    for leaf, entries in index.items():
        candidates = swift_entries.get(leaf, [])
        if not candidates:
            continue
        for entry in entries:
            if entry.meaning:
                continue
            for family in swift_family_preferences(entry.dotted):
                match = next((c for c in candidates if c["family"] == family), None)
                if match:
                    entry.meaning = match["meaning"]
                    break


def swift_catalog_index(swift_entries: dict[str, list[dict]]) -> dict[str, list[CatalogEntry]]:
    """Build a catalog index from Swift entries alone, for a missing export."""
    index: dict[str, list[CatalogEntry]] = {}
    for name, candidates in swift_entries.items():
        for candidate in candidates:
            if candidate["value"]:
                index.setdefault(name, []).append(
                    CatalogEntry(name, candidate["value"], candidate["meaning"], 1)
                )
    return index


def add_swift_fallback_entries(
    index: dict[str, list[CatalogEntry]], swift_entries: dict[str, list[dict]]
) -> None:
    """Add catalog roles the export lacks, at a priority the export beats."""
    for name, candidates in swift_entries.items():
        if name in index:
            continue
        for candidate in candidates:
            if candidate["value"]:
                index.setdefault(name, []).append(
                    CatalogEntry(name, candidate["value"], candidate["meaning"], 2)
                )


# ───────────────────────────────────────────────────────────────
# 4. COMPONENT MODEL
# ───────────────────────────────────────────────────────────────


@dataclass
class Component:
    """One manifest component with its page slug."""

    name: str
    tier: int
    swift_type: str
    file: str
    slug: str
    gallery: str = ""
    note: str = ""

    @property
    def file_dir(self) -> str:
        """Return the manifest relative folder of the Swift file."""
        return str(PurePosixPath(self.file).parent)

    @property
    def file_name(self) -> str:
        """Return the Swift file base name."""
        return PurePosixPath(self.file).name

    def page_rel(self) -> str:
        """Return the new page path beside the Swift file, sources relative."""
        return f"{self.file_dir}/{self.slug}.md"


def component_slug(entry: dict) -> str:
    """Return the slug from the manifest page field, or from the name."""
    page = entry.get("page", "")
    if page:
        path = PurePosixPath(page)
        # A page beside its Swift file is named by the slug itself. The old
        # folder page was a README inside the slug folder.
        if path.stem and path.stem != "README":
            return path.stem
        parent = path.parent.name
        if parent and parent != ".":
            return parent
    name = str(entry.get("name", "component")).lower()
    return re.sub(r"[^a-z0-9]+", "-", name).strip("-")


def load_components(path: Path) -> list[Component]:
    """Load the component list from components.json."""
    data = json.loads(path.read_text(encoding="utf-8"))
    components: list[Component] = []
    for entry in data.get("components", []):
        components.append(
            Component(
                name=str(entry.get("name", "")),
                tier=int(entry.get("tier", 1)),
                swift_type=str(entry.get("swiftType", "")),
                file=str(entry.get("file", "")),
                slug=component_slug(entry),
                gallery=str(entry.get("gallery", "")),
                note=str(entry.get("note", "")),
            )
        )
    return components


# ───────────────────────────────────────────────────────────────
# 5. SWIFT TYPE READING
# ───────────────────────────────────────────────────────────────


@dataclass
class PropertyRow:
    """One property row for the generated table."""

    name: str
    prop_type: str
    default: str
    meaning: str
    set_by: str


@dataclass
class Facade:
    """One factory or modifier function that sets a type."""

    func_name: str
    kind: str
    rows: list[PropertyRow] = field(default_factory=list)


@dataclass
class TypeInfo:
    """What the script reads from one Swift type in one file."""

    kind: str = ""
    rows: list[PropertyRow] = field(default_factory=list)
    modifier_facades: list[Facade] = field(default_factory=list)
    style_facades: list[Facade] = field(default_factory=list)

    def accessor_names(self) -> list[tuple[str, bool]]:
        """List names that reach this type without naming it.

        Each item is a name and a flag for a following parenthesis.
        """
        names: list[tuple[str, bool]] = []
        for facade in self.modifier_facades:
            names.append((facade.func_name, True))
        for facade in self.style_facades:
            names.append((facade.func_name, facade.kind != "accessor"))
        return names


def strip_param_attributes(left: str) -> str:
    """Remove leading parameter attributes from a sanitized label part."""
    text = left.strip()
    while text.startswith("@"):
        match = re.match(r"@\w+(?:\([^()]*\))?\s+", text)
        if not match:
            break
        text = text[match.end():]
    return text.strip()


def parse_params(
    clean: str,
    original: str,
    base_offset: int,
    set_by: str,
) -> list[PropertyRow]:
    """Parse one parameter list span into property rows.

    Offsets in clean and original match because sanitizing keeps length.
    """
    rows: list[PropertyRow] = []
    for start, stop in split_top_level(clean):
        chunk_clean = clean[start:stop]
        chunk_original = original[start:stop]
        colon = top_level_offset(chunk_clean, ":")
        if colon < 0:
            continue
        left = strip_param_attributes(chunk_clean[:colon])
        words = left.split()
        if not words:
            continue
        if len(words) >= 2:
            external, internal = words[-2], words[-1]
        else:
            external = internal = words[-1]
        name = external if external != "_" else internal
        rest_clean = chunk_clean[colon + 1:]
        rest_original = chunk_original[colon + 1:]
        equals = top_level_offset(rest_clean, "=")
        if equals >= 0:
            type_text = collapse(rest_original[:equals])
            default = collapse(rest_original[equals + 1:]) or "-"
        else:
            type_text = collapse(rest_original)
            default = "-"
        type_text = re.sub(r"^(@\w+(?:\([^()]*\))?\s+)+", "", type_text)
        meaning = doc_meaning_before(original, base_offset + start)
        rows.append(PropertyRow(name, type_text or "-", default, meaning, set_by))
    return rows


def find_type_bodies(clean: str, type_name: str) -> list[tuple[int, int, int, str]]:
    """Find declaration bodies of a type. Returns open, close, start, kind."""
    bodies: list[tuple[int, int, int, str]] = []
    decl_re = re.compile(
        r"\b(struct|class|enum|actor)\s+" + re.escape(type_name) + r"\b"
    )
    for match in decl_re.finditer(clean):
        brace = clean.find("{", match.end())
        if brace < 0:
            continue
        close = find_matching(clean, brace)
        if close > brace:
            bodies.append((brace, close, match.start(), match.group(1)))
    return bodies


def find_extension_bodies(
    clean: str, type_name: str
) -> list[tuple[int, int, int, str]]:
    """Find extension bodies for a type, direct and facade forms."""
    bodies: list[tuple[int, int, int, str]] = []
    direct_re = re.compile(r"\bextension\s+" + re.escape(type_name) + r"\b[^{]*\{")
    for match in direct_re.finditer(clean):
        brace = match.end() - 1
        close = find_matching(clean, brace)
        if close > brace:
            bodies.append((brace, close, match.start(), "type"))
    facade_re = re.compile(
        r"\bextension\s+(\w+)\s+where\s+Self\s*==\s*"
        + re.escape(type_name)
        + r"\b[^{]*\{"
    )
    for match in facade_re.finditer(clean):
        brace = match.end() - 1
        close = find_matching(clean, brace)
        if close > brace:
            bodies.append((brace, close, match.start(), f"facade:{match.group(1)}"))
    return bodies


def find_view_modifier_facades(
    clean: str, original: str, type_name: str
) -> list[Facade]:
    """Find view extension functions that apply this type as a modifier."""
    facades: list[Facade] = []
    for match in re.finditer(r"\bextension\s+View\b[^{]*\{", clean):
        brace = match.end() - 1
        close = find_matching(clean, brace)
        if close < 0:
            continue
        body_clean = clean[brace + 1:close]
        body_original = original[brace + 1:close]
        for func in re.finditer(r"\bfunc\s+(\w+)\s*\(", body_clean):
            open_paren = brace + 1 + func.end() - 1
            close_paren = find_matching(clean, open_paren)
            if close_paren < 0:
                continue
            func_brace = clean.find("{", close_paren)
            if func_brace < 0 or func_brace > close:
                continue
            func_close = find_matching(clean, func_brace)
            if func_close < 0:
                continue
            func_body = clean[func_brace:func_close]
            if re.search(r"\b(?:modifier|buttonStyle)\s*\(\s*" + re.escape(type_name) + r"\b", func_body):
                rows = parse_params(
                    clean[open_paren + 1:close_paren],
                    original[open_paren + 1:close_paren],
                    open_paren + 1,
                    f"modifier .{func.group(1)}(...)",
                )
                facades.append(Facade(func.group(1), "modifier", rows))
    return facades


def find_style_facades(
    clean: str,
    original: str,
    type_name: str,
    extension_bodies: list[tuple[int, int, int, str]],
) -> list[Facade]:
    """Find static factory functions and vars that return this type."""
    facades: list[Facade] = []
    for open_brace, close_brace, _start, kind in extension_bodies:
        if not kind.startswith("facade:"):
            continue
        body_clean = clean[open_brace + 1:close_brace]
        var_re = (
            r"\bstatic\s+var\s+(\w+)\s*:\s*"
            + re.escape(type_name)
            + r"\b"
        )
        for var_match in re.finditer(var_re, body_clean):
            facades.append(Facade(var_match.group(1), "accessor", []))
        for func in re.finditer(r"\b(?:static\s+)?func\s+(\w+)\s*\(", body_clean):
            open_paren = open_brace + 1 + func.end() - 1
            close_paren = find_matching(clean, open_paren)
            if close_paren < 0 or close_paren > close_brace:
                continue
            tail = clean[close_paren + 1:close_brace]
            arrow = tail.find("->")
            brace = tail.find("{")
            segment = tail[: brace if brace >= 0 else len(tail)]
            if arrow < 0 or type_name not in segment:
                continue
            rows = parse_params(
                clean[open_paren + 1:close_paren],
                original[open_paren + 1:close_paren],
                open_paren + 1,
                f"factory .{func.group(1)}(...)",
            )
            facades.append(Facade(func.group(1), "factory", rows))
    return facades


def find_inits(
    clean: str,
    original: str,
    open_brace: int,
    close_brace: int,
    set_by: str,
) -> list[tuple[list[PropertyRow], bool]]:
    """Find direct initialisers in one body. Each returns rows and privacy."""
    found: list[tuple[list[PropertyRow], bool]] = []
    body_clean = clean[open_brace + 1:close_brace]
    for match in re.finditer(r"\binit\s*(?:<[^>]*>)?\s*(?:\?\s*)?\(", body_clean):
        absolute = open_brace + 1 + match.start()
        if brace_depth_at(body_clean, match.start()) != 0:
            continue
        open_paren = open_brace + 1 + match.end() - 1
        close_paren = find_matching(clean, open_paren)
        if close_paren < 0 or close_paren > close_brace:
            continue
        line_start = clean.rfind("\n", 0, absolute)
        prefix = clean[line_start + 1:absolute]
        is_private = bool(re.search(r"\b(private|fileprivate)\b", prefix))
        rows = parse_params(
            clean[open_paren + 1:close_paren],
            original[open_paren + 1:close_paren],
            open_paren + 1,
            set_by + " (private)" if is_private else set_by,
        )
        found.append((rows, is_private))
    return found


STORED_RE = re.compile(
    r"(?m)^[ \t]*"
    r"(?P<attrs>(?:@\w+(?:\([^()]*\))?[ \t]*)+)?"
    r"(?P<mods>(?:(?:private|fileprivate|internal|public|open|final|static|class|lazy|weak|unowned)\s+)*)"
    r"(?P<kind>let|var)\s+(?P<name>[A-Za-z_]\w*)\s*"
    r"(?::\s*(?P<type>[^=\n\{]+?))?\s*(?P<tail>=|\{|$)"
)


def infer_type(name: str, default: str) -> str:
    """Infer a plain type from a literal default when the decl omits it."""
    if default in ("true", "false"):
        return "Bool"
    if default.startswith('"'):
        return "String"
    if default.startswith("{") and name.startswith("on"):
        return "() -> Void"
    return "-"


def find_stored(
    clean: str, original: str, open_brace: int, close_brace: int
) -> list[tuple[PropertyRow, bool]]:
    """Find stored properties at the top level of a type body."""
    body_clean = clean[open_brace + 1:close_brace]
    body_original = original[open_brace + 1:close_brace]
    found: list[tuple[PropertyRow, bool]] = []
    for match in STORED_RE.finditer(body_clean):
        if brace_depth_at(body_clean, match.start()) != 0:
            continue
        mods = match.group("mods") or ""
        if "static" in mods.split() or "class" in mods.split():
            continue
        if match.group("tail") == "{":
            continue
        tail_index = match.end("tail")
        if match.group("tail") != "=":
            following = body_clean[tail_index:tail_index + 40]
            if following.lstrip().startswith("{"):
                continue
        attrs = match.group("attrs") or ""
        wrapper_names = re.findall(r"@(\w+)", attrs)
        if any(name in NO_ARG_WRAPPERS for name in wrapper_names):
            continue
        name = match.group("name")
        type_text = collapse(match.group("type") or "")
        default = "-"
        if match.group("tail") == "=":
            line_end = body_clean.find("\n", match.end("tail"))
            stop = line_end if line_end >= 0 else len(body_clean)
            default = collapse(body_original[match.end("tail"):stop]) or "-"
        if "Binding" in wrapper_names and type_text and not type_text.startswith("Binding"):
            type_text = f"Binding<{type_text}>"
        if not type_text:
            type_text = infer_type(name, default)
        meaning = doc_meaning_before(original, open_brace + 1 + match.start())
        is_private = "private" in mods.split() or "fileprivate" in mods.split()
        found.append(
            (PropertyRow(name, type_text, default, meaning, "stored property"), is_private)
        )
    return found


def enum_fallback_rows(
    clean: str, original: str, open_brace: int, close_brace: int, type_name: str, kind: str
) -> list[PropertyRow]:
    """Build rows for an enum type from its nested enums or its name."""
    body_clean = clean[open_brace + 1:close_brace]
    rows: list[PropertyRow] = []
    for match in re.finditer(r"\benum\s+(\w+)\b[^{]*\{", body_clean):
        if brace_depth_at(body_clean, match.start()) != 0:
            continue
        brace = open_brace + 1 + match.end() - 1
        close = find_matching(clean, brace)
        if close < 0:
            continue
        inner = clean[brace + 1:close]
        cases: list[str] = []
        for case_match in re.finditer(r"(?m)^[ \t]*case\s+([^\n{(]+)", inner):
            if brace_depth_at(inner, case_match.start()) != 0:
                continue
            for piece in case_match.group(1).split(","):
                case_name = piece.strip().strip("`")
                if re.fullmatch(r"[A-Za-z_]\w*", case_name):
                    cases.append(case_name)
        if not cases:
            # A namespace enum carries constants in place of cases.
            cases = [
                name
                for name in re.findall(r"\bstatic\s+(?:let|var)\s+(\w+)", inner)
            ]
        meaning = doc_meaning_before(original, open_brace + 1 + match.start())
        rows.append(
            PropertyRow(
                match.group(1),
                "enum",
                ", ".join(cases) if cases else "-",
                meaning,
                "nested enum",
            )
        )
    if rows:
        return rows
    base = re.sub(r"<.*>", "", type_name)
    return [PropertyRow(base, kind or "enum", "-", "", "type name")]


def dedupe_rows(groups: list[list[PropertyRow]]) -> list[PropertyRow]:
    """Merge row groups by property name. The first row for a name wins."""
    merged: dict[str, PropertyRow] = {}
    order: list[str] = []
    for group in groups:
        for row in group:
            if row.name not in merged:
                merged[row.name] = row
                order.append(row.name)
    return [merged[name] for name in order]


def read_type(clean: str, original: str, type_name: str) -> TypeInfo:
    """Read the properties of one type from its file text."""
    info = TypeInfo()
    bodies = find_type_bodies(clean, type_name)
    if not bodies:
        return info
    open_brace, close_brace, _start, kind = bodies[0]
    info.kind = kind
    extensions = find_extension_bodies(clean, type_name)

    type_inits = find_inits(clean, original, open_brace, close_brace, "init")
    ext_inits: list[tuple[list[PropertyRow], bool]] = []
    for ext_open, ext_close, _s, ext_kind in extensions:
        if ext_kind == "type":
            ext_inits.extend(
                find_inits(clean, original, ext_open, ext_close, "extension init")
            )

    all_inits = type_inits + ext_inits
    usable = [rows for rows, is_private in all_inits if not is_private]
    private_groups = [rows for rows, is_private in all_inits if is_private]

    stored_all = find_stored(clean, original, open_brace, close_brace)
    stored = [row for row, is_private in stored_all if not is_private]

    modifier_facades = find_view_modifier_facades(clean, original, type_name)
    style_facades = find_style_facades(clean, original, type_name, extensions)
    info.modifier_facades = modifier_facades
    info.style_facades = style_facades
    all_facades = modifier_facades + style_facades

    if usable:
        info.rows = dedupe_rows(usable)
        # Stored slots that no initialiser names still belong to the page.
        # An initialiser row wins when both name the same property.
        present = {row.name for row in info.rows}
        info.rows.extend(row for row in stored if row.name not in present)
    elif stored:
        info.rows = stored
    elif all_facades:
        info.rows = dedupe_rows([facade.rows for facade in all_facades])
    elif private_groups:
        info.rows = dedupe_rows(private_groups)
    elif stored_all:
        info.rows = [row for row, _p in stored_all]
    else:
        # An enum type and a struct with only nested enums both read from
        # their nested enums. A type with neither names itself.
        info.rows = enum_fallback_rows(clean, original, open_brace, close_brace, type_name, kind)

    # A row read from an initialiser takes its words from the stored
    # property, a facade or another initialiser when its own parameter
    # carries no doc comment. Hand words stand last.
    meaning_lookup: dict[str, str] = {}
    for source_rows in (
        [row for row, _private in stored_all],
        [row for facade in all_facades for row in facade.rows],
        [row for rows, _private in all_inits for row in rows],
    ):
        for source_row in source_rows:
            if source_row.meaning and source_row.name not in meaning_lookup:
                meaning_lookup[source_row.name] = source_row.meaning
    for row in info.rows:
        if not row.meaning and row.name in meaning_lookup:
            row.meaning = meaning_lookup[row.name]
        if not row.meaning:
            row.meaning = HAND_MEANINGS.get(
                f"{type_name}.{row.name}", HAND_MEANINGS_BY_NAME.get(row.name, "")
            )

    # Name a facade beside each row it also sets, so a style or modifier
    # property carries the way callers name it.
    by_name: dict[str, list[str]] = {}
    for facade in all_facades:
        for row in facade.rows:
            by_name.setdefault(row.name, []).append(facade.func_name)
    for row in info.rows:
        names = by_name.get(row.name)
        if names and not any(name in row.set_by for name in names):
            row.set_by += ", also ." + names[0] + "(...)"

    # A bare nested type name reads clearer with its owner in front of it.
    body_clean = clean[open_brace + 1:close_brace]
    nested = set(
        re.findall(
            r"\b(?:enum|struct|class|typealias)\s+([A-Za-z_]\w*)", body_clean
        )
    )
    base_name = re.sub(r"<.*>", "", type_name)
    for row in info.rows:
        match = re.fullmatch(r"([A-Za-z_]\w*)(\??)", row.prop_type)
        if match and match.group(1) in nested and match.group(1) != base_name:
            row.prop_type = f"{base_name}.{match.group(1)}{match.group(2)}"

    return info


# ───────────────────────────────────────────────────────────────
# 6. ROLES AND CALLERS
# ───────────────────────────────────────────────────────────────


def find_roles(clean: str) -> list[tuple[str, str]]:
    """Find token roles in sanitized file text, in first use order."""
    metric_vars = set(
        re.findall(r"([A-Za-z_]\w*)\s*:\s*TranscriberMetrics\b", clean)
    )
    patterns: list[tuple[re.Pattern, int, int]] = [
        (re.compile(r"\bTranscriberTheme\.([A-Za-z_]\w*)"), 1, 1),
        (re.compile(r"\bTranscriberPageGrid\.([A-Za-z_]\w*)"), 2, 1),
        (re.compile(r"\bTranscriberFluidLength\.([A-Za-z_]\w*)"), 3, 1),
        (re.compile(r"\b([A-Za-z_]\w*Metrics)\.([A-Za-z_]\w*)"), 4, 2),
    ]
    if metric_vars:
        var_pattern = r"\b(" + "|".join(re.escape(v) for v in sorted(metric_vars)) + r")\.([A-Za-z_]\w*)"
        patterns.append((re.compile(var_pattern), 1, 2))
    found: list[tuple[int, str, str]] = []
    seen: set[str] = set()
    for pattern, _order, leaf_group in patterns:
        for match in pattern.finditer(clean):
            leaf = match.group(leaf_group)
            if leaf in NOT_ROLES:
                continue
            if leaf_group == 2 and _order == 4:
                owner = match.group(1)
                if owner == "TranscriberMetrics":
                    continue
                display = f"{owner}.{leaf}"
            else:
                display = leaf
            if display in seen:
                continue
            seen.add(display)
            found.append((match.start(), display, leaf))
    found.sort(key=lambda item: item[0])
    return [(display, leaf) for _pos, display, leaf in found]


def find_local_metrics(clean: str, original: str) -> dict[tuple[str, str], tuple[str, str]]:
    """Read local Metrics values and comments from one file.

    Keys are owner and leaf. A leaf key with no owner stands only when one
    local Metrics type in the file names it, so a plain role can find it.
    """
    by_leaf: dict[str, tuple[str, str]] = {}
    repeated: set[str] = set()
    found: dict[tuple[str, str], tuple[str, str]] = {}
    decl_re = re.compile(r"\b(?:struct|enum|class)\s+([A-Za-z_]\w*)[^{]*\{")
    extension_re = re.compile(r"\bextension\s+([A-Za-z_]\w*)[^{]*\{")
    static_re = re.compile(
        r"\bstatic\s+(?:let|var)\s+([A-Za-z_]\w*)\s*(?::[^=\n{]+?)?\s*(=|\{)"
    )
    matches = list(decl_re.finditer(clean))
    matches += [
        match
        for match in extension_re.finditer(clean)
        if match.group(1) == "TranscriberTheme"
        or (match.group(1).endswith("Metrics") and match.group(1) != "TranscriberMetrics")
    ]
    for match in matches:
        owner = match.group(1)
        if not owner.endswith("Metrics") and owner != "TranscriberTheme":
            continue
        brace = match.end() - 1
        close = find_matching(clean, brace)
        if close < 0:
            continue
        body_clean = clean[brace + 1:close]
        body_original = original[brace + 1:close]
        for static_match in static_re.finditer(body_clean):
            if brace_depth_at(body_clean, static_match.start()) != 0:
                continue
            name = static_match.group(1)
            value_start = static_match.end()
            if static_match.group(2) == "=":
                line_end = body_original.find("\n", value_start)
                stop = line_end if line_end >= 0 else len(body_original)
                value = collapse(body_original[value_start:stop]).rstrip(",")
            else:
                # A computed value reads to its closing brace. A body that
                # branches is no plain value, so it stands aside.
                close_brace = find_matching(body_clean, value_start - 1)
                if close_brace < 0:
                    continue
                value = collapse(body_original[value_start:close_brace])
                if len(value) > 140 or any(
                    word in value for word in (" switch ", "return", "guard", " if ")
                ):
                    continue
            if not value:
                continue
            meaning = doc_meaning_before(original, brace + 1 + static_match.start())
            found[(owner, name)] = (value, meaning)
            if name in by_leaf:
                repeated.add(name)
            else:
                by_leaf[name] = (value, meaning)
    for leaf, pair in by_leaf.items():
        if leaf not in repeated:
            found[("", leaf)] = pair
    return found


@dataclass
class SourceFile:
    """One Swift source file with its sanitized text."""

    rel: str
    clean: str


def is_type_use(clean: str, type_name: str) -> int:
    """Count word uses of a type name in sanitized text."""
    if type_name not in clean:
        return 0
    return len(re.findall(r"\b" + re.escape(type_name) + r"\b", clean))


def accessor_label(name: str, needs_paren: bool) -> str:
    """Return the display form of one accessor name."""
    return f".{name}(...)" if needs_paren else f".{name}"


def plain_caller_detail(rel: str) -> str:
    """Name a caller file that holds no component, in plain words.

    A screen is named as the screen it is. Any other file is named by
    what it is, with no claim that a component page stands for it.
    """
    path = PurePosixPath(rel)
    tokens = path.stem.split("-")
    core = tokens[:]
    is_screen_word = False
    while core and core[-1] in ("view", "page", "screen"):
        core.pop()
        is_screen_word = True
    if "screens" in path.parts[:-1]:
        is_screen_word = True
    if is_screen_word and core:
        human = " ".join(core)
        return f"{human[:1].upper()}{human[1:]} screen"
    human = " ".join(tokens)
    return f"{human[:1].upper()}{human[1:]} file"


def folded(lines: list[str], rows: int, what: str) -> str:
    """Fold a long table, so the hand-written sections stay near each other."""
    table = "\n".join(lines)
    if rows <= FOLD_ROWS:
        return table
    return f"<details>\n<summary><b>All {rows} {what}</b></summary>\n\n{table}\n\n</details>"


def caller_entries(
    component: Component,
    sources: list[SourceFile],
    file_components: dict[str, list[Component]],
    source_prefix: str,
    accessors: list[tuple[str, bool]],
) -> list[str]:
    """Build where used lines for one component, grouped by what the caller is."""
    lines: list[str] = []
    groups: dict[str, list[str]] = {"Screens": [], "Parts": [], "Other files": []}
    own_rel = component.file
    for source in sources:
        if source.rel == own_rel:
            continue
        direct = is_type_use(source.clean, component.swift_type)
        via = 0
        via_label = ""
        for func_name, needs_paren in accessors:
            # Most files never hold the name, and a plain search is far faster than a pattern.
            if func_name not in source.clean:
                continue
            suffix = r"\s*\(" if needs_paren else r"\b"
            count = len(
                re.findall(r"\b" + re.escape(func_name) + suffix, source.clean)
            )
            if count:
                via += count
                via_label = accessor_label(func_name, needs_paren)
        if not direct and not via:
            continue
        hosts = file_components.get(source.rel, [])
        through = f", through {via_label}" if via and not direct else ""
        if hosts:
            here = posixpath.dirname(str(component.page_rel()))
            names = ", ".join(
                f"[{host.name}]({posixpath.relpath(str(host.page_rel()), here)})"
                for host in hosts
            )
            groups["Parts"].append(f"- {names}{through}")
        else:
            detail = plain_caller_detail(source.rel)
            group = "Screens" if detail.endswith(" screen") else "Other files"
            groups[group].append(f"- {detail}: `{source.rel}`{through}")
    for heading, entries in groups.items():
        if entries:
            lines += ([""] if lines else []) + [f"### {heading}", "", *sorted(entries)]
    if not lines:
        lines.append("- No caller outside its own file.")
        if accessors:
            labels = ", ".join(
                f"`{accessor_label(name, needs_paren)}`"
                for name, needs_paren in accessors
            )
            lines.append(f"- Set through {labels} in its own file.")
    if component.note:
        if any(groups.values()):
            lines += ["", "### Note", ""]
        lines.append(f"- Manifest note: {component.note}")
    return lines


# ───────────────────────────────────────────────────────────────
# 7. BLOCK RENDERING
# ───────────────────────────────────────────────────────────────


def escape_cell(text: str) -> str:
    """Escape table cell text and collapse whitespace."""
    return collapse(text).replace("|", "\\|")


def code_cell(text: str) -> str:
    """Wrap cell text in backticks, with inner backticks as quotes.

    A backticked case after a dot stands plain, as it is written in code
    without the escape, so a switch style reads with a plain dot.
    """
    cell = escape_cell(text)
    cell = re.sub(r"\.`([A-Za-z_]\w*)`", r".\1", cell)
    if re.fullmatch(r"`[A-Za-z_]\w*`", cell):
        cell = cell[1:-1]
    return "`" + cell.replace("`", "'") + "`"


def render_properties(rows: list[PropertyRow]) -> str:
    """Render the properties table. The Set by column stands only when it tells something."""
    origins = {row.set_by for row in rows}
    shows_origin = len(origins) > 1 or not origins <= {"init", "stored property"}
    lines = [
        "| Property | Type | Default | Meaning |" + (" Set by |" if shows_origin else ""),
        "|---|---|---|---|" + ("---|" if shows_origin else ""),
    ]
    for row in rows:
        meaning = escape_cell(row.meaning) if row.meaning else "-"
        default_cell = code_cell(row.default) if row.default and row.default != "-" else "-"
        lines.append(
            f"| {code_cell(row.name)} | {code_cell(row.prop_type)} | "
            f"{default_cell} | {meaning} |"
            + (f" {escape_cell(row.set_by)} |" if shows_origin else "")
        )
    return folded(lines, len(rows), "properties")


def contradicts(own: tuple[str, str] | None, exported: str) -> bool:
    """Say whether a number the named type holds differs from the export of a namesake."""
    if own is None or not re.fullmatch(r"-?\d+(?:\.\d+)?", own[0].strip()):
        return False
    number = re.match(r"-?\d+(?:\.\d+)?", exported.strip())
    return number is None or float(number[0]) != float(own[0])


def render_tokens(
    roles: list[tuple[str, str]],
    catalog: dict,
    local_metrics: dict[tuple[str, str], tuple[str, str]] | None = None,
) -> str:
    """Render the token role table through the catalog and local Metrics."""
    if not roles:
        return "No token roles were found in the component file."
    local_metrics = local_metrics or {}
    lines = [
        "| Role | Value | Meaning |",
        "|---|---|---|",
    ]
    for display, leaf in roles:
        owner = display.split(".", 1)[0] if "." in display else ""
        local = local_metrics.get((owner, leaf)) or local_metrics.get(("", leaf))
        entry = catalog_lookup(catalog, leaf)
        hand = HAND_TOKEN_MEANINGS.get(display, HAND_TOKEN_MEANINGS_BY_LEAF.get(leaf, ""))
        if owner and entry is not None and contradicts(local_metrics.get((owner, leaf)), entry.value):
            # An export that only names the same constant still explains it.
            hand = hand or (entry.meaning if f"{owner}.{leaf}" in entry.value else "")
            entry = None
        if entry is None and local is None:
            meaning = escape_cell(hand) if hand else "-"
            lines.append(f"| {code_cell(display)} | - | {meaning} |")
        elif entry is None:
            assert local is not None
            meaning_text = local[1] or hand
            meaning = escape_cell(meaning_text) if meaning_text else "-"
            lines.append(
                f"| {code_cell(display)} | {code_cell(local[0])} | {meaning} |"
            )
        else:
            meaning_text = entry.meaning or (local[1] if local else "") or hand
            meaning = escape_cell(meaning_text) if meaning_text else "-"
            lines.append(
                f"| {code_cell(display)} | {code_cell(entry.value)} | {meaning} |"
            )
    return folded(lines, len(roles), "tokens")


def render_folder_list(folder: str, components: list[Component]) -> str:
    """Render one folder list for a tier folder."""
    members = [c for c in components if c.file_dir == folder]
    if not members:
        return "No manifest components stand in this folder."
    lines = []
    for comp in members:
        lines.append(
            f"- [`{comp.slug}.md`]({comp.slug}.md): {comp.name} "
            f"(`{comp.swift_type}`) in `{comp.file_name}`."
        )
    return "\n".join(lines)


def render_manifest_list(components: list[Component], docs_prefix: str) -> str:
    """Render the manifest list for the design system README."""
    groups: list[str] = []
    folders: list[str] = []
    for comp in components:
        if comp.file_dir not in folders:
            folders.append(comp.file_dir)
    for folder in folders:
        members = [c for c in components if c.file_dir == folder]
        tier = PurePosixPath(folder).name
        lines = [f"### {tier}", ""]
        for comp in members:
            page = PurePosixPath(comp.page_rel())
            # The front page opens the folder that shows the text beside its code and picture.
            target = PurePosixPath(docs_prefix) / page.parent.name / page.stem / "README.md"
            lines.append(
                f"- [{comp.name}]({target}) (`{comp.swift_type}`)"
            )
        groups.append("\n".join(lines))
    return "\n\n".join(groups)


def component_blocks(
    component: Component,
    swift_texts: dict[str, tuple[str, str]],
    sources: list[SourceFile],
    file_components: dict[str, list[Component]],
    catalog: dict,
    source_prefix: str,
    global_metrics: dict[tuple[str, str], tuple[str, str]] | None = None,
) -> dict[str, str]:
    """Build the three page blocks for one component."""
    clean, original = swift_texts.get(component.file, ("", ""))
    info = read_type(clean, original, component.swift_type) if clean else TypeInfo()
    roles = find_roles(clean) if clean else []
    local_metrics = dict(global_metrics or {})
    if clean:
        # A Metrics value in the component file itself wins over the same
        # owner and leaf read from another file.
        local_metrics.update(find_local_metrics(clean, original))
    accessors = info.accessor_names()
    return {
        "properties": render_properties(info.rows),
        "tokens": render_tokens(roles, catalog, local_metrics),
        "where-used": "\n".join(
            caller_entries(
                component, sources, file_components, source_prefix, accessors
            )
        ),
    }


# ───────────────────────────────────────────────────────────────
# 8. MARKER SPLICING
# ───────────────────────────────────────────────────────────────


def extract_block(text: str, kind: str) -> str | None:
    """Return the block body between markers, or None when absent."""
    lines = text.splitlines()
    start = end = None
    for index, line in enumerate(lines):
        if line.strip() == marker(kind, "start"):
            start = index
        elif line.strip() == marker(kind, "end") and start is not None:
            end = index
            break
    if start is None or end is None:
        return None
    return "\n".join(lines[start + 1:end]).strip("\n")


def splice_blocks(text: str, blocks: dict[str, str]) -> tuple[str, list[str]]:
    """Replace block bodies in text. Missing blocks append at the end.

    Returns the new text and the kinds that were appended.
    """
    appended: list[str] = []
    result = text
    for kind in BLOCK_KINDS:
        if kind not in blocks:
            continue
        body = blocks[kind].strip("\n")
        lines = result.splitlines()
        start = end = None
        for index, line in enumerate(lines):
            if line.strip() == marker(kind, "start"):
                start = index
            elif line.strip() == marker(kind, "end") and start is not None:
                end = index
                break
        if start is not None and end is not None:
            new_lines = lines[:start + 1] + body.splitlines() + lines[end:]
            result = "\n".join(new_lines) + ("\n" if result.endswith("\n") else "")
        elif start is not None or end is not None:
            raise ValueError(f"Unclosed marker for block {kind}")
        else:
            appended.append(kind)
            addition = f"\n{marker(kind, 'start')}\n{body}\n{marker(kind, 'end')}\n"
            result = result.rstrip("\n") + "\n" + addition
    return result, appended


def block_section(kind: str, body: str) -> str:
    """Wrap one block body in its markers."""
    return f"{marker(kind, 'start')}\n{body}\n{marker(kind, 'end')}"


# ───────────────────────────────────────────────────────────────
# 9. TARGETS AND MODES
# ───────────────────────────────────────────────────────────────


@dataclass
class Target:
    """One file that holds generated blocks."""

    display: str
    path: Path
    blocks: dict[str, str]


def swift_texts(sources_root: Path) -> dict[str, tuple[str, str]]:
    """Read every Swift source once. Keys are sources relative paths."""
    texts: dict[str, tuple[str, str]] = {}
    for path in sorted(sources_root.rglob("*.swift")):
        rel = path.relative_to(sources_root).as_posix()
        try:
            original = path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            continue
        texts[rel] = (sanitize(original), original)
    return texts


def build_targets(
    root: Path,
    components: list[Component],
    catalog: dict,
    pages_dir: Path | None,
    sources_root: Path,
    include_manifest_list: bool = True,
) -> list[Target]:
    """Build every target file and its blocks for one layout."""
    texts = swift_texts(sources_root)
    sources = [
        SourceFile(rel, clean) for rel, (clean, _orig) in sorted(texts.items())
    ]
    file_components: dict[str, list[Component]] = {}
    for comp in components:
        file_components.setdefault(comp.file, []).append(comp)
    try:
        source_prefix = sources_root.relative_to(root).as_posix() + "/"
    except ValueError:
        source_prefix = ""

    global_metrics: dict[tuple[str, str], tuple[str, str]] = {}
    for rel, (clean_text, original_text) in sorted(texts.items()):
        for key, pair in find_local_metrics(clean_text, original_text).items():
            global_metrics.setdefault(key, pair)

    targets: list[Target] = []
    for comp in components:
        blocks = component_blocks(
            comp, texts, sources, file_components, catalog, source_prefix, global_metrics
        )
        if pages_dir is not None:
            path = pages_dir / comp.page_rel()
            display = path.relative_to(pages_dir).as_posix() if path.is_relative_to(pages_dir) else str(path)
        else:
            path = root / SWIFT_SOURCES / comp.page_rel()
            display = f"{SWIFT_SOURCES.as_posix()}/{comp.page_rel()}"
        targets.append(Target(display, path, blocks))

    folders: list[str] = []
    for comp in components:
        if comp.file_dir not in folders:
            folders.append(comp.file_dir)
    for folder in folders:
        blocks = {"folder-list": render_folder_list(folder, components)}
        if pages_dir is not None:
            path = pages_dir / folder / "README.md"
            display = path.relative_to(pages_dir).as_posix()
        else:
            path = root / SWIFT_SOURCES / folder / "README.md"
            display = f"{SWIFT_SOURCES.as_posix()}/{folder}/README.md"
        targets.append(Target(display, path, blocks))

    if include_manifest_list:
        if pages_dir is not None:
            manifest_path = pages_dir / "manifest-list.md"
            manifest_display = "manifest-list.md"
            docs_prefix = (DOCS_DIR / "components").as_posix()
        else:
            manifest_path = root / DOCS_DIR / "README.md"
            manifest_display = f"{DOCS_DIR.as_posix()}/README.md"
            docs_prefix = "components"
        targets.append(
            Target(
                manifest_display,
                manifest_path,
                {"manifest-list": render_manifest_list(components, docs_prefix)},
            )
        )
    return targets


def skeleton_page(component: Component, blocks: dict[str, str]) -> str:
    """Build a fresh page with hand prose slots around the blocks."""
    parts = [
        f"# {component.name}",
        "",
        f"`{component.swift_type}` in `{component.file}`. Tier {component.tier}.",
        "",
        "## Properties",
        "",
        block_section("properties", blocks["properties"]),
        "",
        "## Tokens",
        "",
        block_section("tokens", blocks["tokens"]),
        "",
        "## Where it is used",
        "",
        block_section("where-used", blocks["where-used"]),
        "",
        f"Swift: `{component.swift_type}` in `{component.file}`.",
        "",
    ]
    return "\n".join(parts)


def run_check(targets: list[Target]) -> int:
    """Report stale or missing blocks. Returns the exit status."""
    issues = 0
    for target in targets:
        if not target.path.is_file():
            print(f"missing {target.display}")
            issues += 1
            continue
        text = target.path.read_text(encoding="utf-8", errors="replace")
        for kind, body in target.blocks.items():
            existing = extract_block(text, kind)
            if existing is None:
                print(f"missing markers {target.display} {kind}")
                issues += 1
            elif existing.strip() != body.strip():
                print(f"stale {target.display} {kind}")
                issues += 1
    print(f"issues {issues}")
    return 1 if issues else 0


def run_apply(targets: list[Target]) -> int:
    """Rewrite blocks in existing files. Names missing files."""
    issues = 0
    updated = 0
    for target in targets:
        if not target.path.is_file():
            print(f"missing {target.display}")
            issues += 1
            continue
        text = target.path.read_text(encoding="utf-8", errors="replace")
        try:
            new_text, _appended = splice_blocks(text, target.blocks)
        except ValueError as error:
            print(f"stale {target.display} {error}")
            issues += 1
            continue
        if new_text != text:
            target.path.write_text(new_text, encoding="utf-8")
            updated += 1
    print(f"updated {updated} files")
    if issues:
        print(f"issues {issues}")
    return 1 if issues else 0


def run_dry_run(
    targets: list[Target], components: list[Component], out_dir: Path
) -> int:
    """Write skeleton pages, folder lists and the manifest fragment."""
    count = 0
    target_by_path = {str(t.path): t for t in targets}
    for comp in components:
        page_path = out_dir / comp.page_rel()
        target = target_by_path.get(str(page_path))
        if target is None:
            continue
        page_path.parent.mkdir(parents=True, exist_ok=True)
        page_path.write_text(skeleton_page(comp, target.blocks), encoding="utf-8")
        count += 1
    folders: list[str] = []
    for comp in components:
        if comp.file_dir not in folders:
            folders.append(comp.file_dir)
    for folder in folders:
        path = out_dir / folder / "README.md"
        target = target_by_path.get(str(path))
        if target is None:
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        tier = PurePosixPath(folder).name
        text = (
            f"# {tier} components\n\n"
            + block_section("folder-list", target.blocks["folder-list"])
            + "\n"
        )
        path.write_text(text, encoding="utf-8")
        count += 1
    manifest = target_by_path.get(str(out_dir / "manifest-list.md"))
    if manifest is not None:
        text = block_section("manifest-list", manifest.blocks["manifest-list"]) + "\n"
        (out_dir / "manifest-list.md").write_text(text, encoding="utf-8")
        count += 1
    print(f"wrote {count} files to {out_dir}")
    return 0


# ───────────────────────────────────────────────────────────────
# 10. TOKEN FILE COMMENTS
# ───────────────────────────────────────────────────────────────

TOKEN_STYLE_RULE = "// " + "─" * 63
TOKEN_STYLE_EXEMPT = {"fluid.swift"}
TOKEN_STYLE_RELATED = ("zoom.swift", "app-fonts.swift", "chat-popover-metrics.swift", "recording-indicator-palette.swift")
TOKEN_SECTION = re.compile(r"^(\s*)// MARK: - (\d+(?:\.\d+)?)\. ([A-Z][A-Z0-9 ]*?) - \S")
TOKEN_INDEX_ENTRY = re.compile(r"(\d+)\.\s+([A-Z][A-Z0-9 ]*?)(?=\s+\d+\.\s|\s*$)")


def token_style_files(sources_root: Path) -> list[Path]:
    """Name the Swift files that define shared values and carry the token comment style."""
    folder = sources_root / "design-system" / "tokens"
    files = [path for path in sorted(folder.glob("*.swift")) if path.name not in TOKEN_STYLE_EXEMPT]
    files += [sources_root / name for name in TOKEN_STYLE_RELATED if (sources_root / name).is_file()]
    return files


def token_style_problems(sources_root: Path) -> list[str]:
    """Name each token file without a head box, a Section Index or boxed numbered sections.

    A token file keeps its MODULE line between two rules and its SPDX line after
    them. The Section Index closes the head box and names the numbered sections
    in file order. Each numbered section, subsections included, stands in a
    heavy box whose MARK line names the section and what it holds.
    """
    problems = []
    for path in token_style_files(sources_root):
        display = path.name
        lines = path.read_text(encoding="utf-8", errors="replace").splitlines()
        head_ok = (len(lines) > 3 and lines[0] == TOKEN_STYLE_RULE
                   and lines[1].startswith("// MODULE: ") and lines[2] == TOKEN_STYLE_RULE
                   and lines[3].startswith("// SPDX-License-Identifier:"))
        if not head_ok:
            problems.append(f"token style {display}: head box with MODULE and SPDX lines is missing")
            continue
        indexed: list[tuple[str, str]] = []
        index_at = next((i for i, line in enumerate(lines[:14]) if line.strip() == "// Section Index:"), None)
        if index_at is None:
            problems.append(f"token style {display}: Section Index is missing")
        else:
            for line in lines[index_at + 1:]:
                if line == TOKEN_STYLE_RULE:
                    break
                if line.startswith("//"):
                    indexed += TOKEN_INDEX_ENTRY.findall(line[2:].strip())
        sections: list[tuple[str, str]] = []
        for number, line in enumerate(lines):
            match = TOKEN_SECTION.match(line)
            if not match:
                continue
            indent, section, name = match.group(1), match.group(2), match.group(3).strip()
            sections.append((section, name))
            heavy = f"{indent}// " + "═" * max(1, 63 - len(indent))
            if number == 0 or lines[number - 1] != heavy or number + 1 >= len(lines) or lines[number + 1] != heavy:
                problems.append(f"token style {display}: section {section}. {name} has no heavy box")
        top = [(section, name) for section, name in sections if "." not in section]
        if not top:
            problems.append(f"token style {display}: no numbered sections")
        elif index_at is not None and indexed != top:
            problems.append(f"token style {display}: Section Index does not name the numbered sections in order")
    return problems


# ───────────────────────────────────────────────────────────────
# 11. ENTRY POINT
# ───────────────────────────────────────────────────────────────


COMPONENT_SHOTS = "app/assets/screenshots/components"


def overview_gaps(root: Path, components: list[Component], apply: bool) -> list[str]:
    """Component pictures missing from the index or the contact sheet.

    The catalog tests ask for both, and a new component is easily filed without them.
    With `apply` the missing row and tile are written, so a check finds nothing after it.
    """
    index_path = root / COMPONENT_SHOTS / "index.md"
    sheet_path = root / COMPONENT_SHOTS / "contact-sheet.html"
    if not (index_path.is_file() and sheet_path.is_file()):
        return []
    index, sheet = index_path.read_text(), sheet_path.read_text()
    problems: list[str] = []
    for component in components:
        gallery = component.gallery
        picture = root / COMPONENT_SHOTS / "dark" / f"{gallery}.png"
        if not gallery or not picture.exists():
            continue
        if f"| {gallery} |" not in index:
            numbers = [int(n) for n in re.findall(r"^\| (\d+) \|", index, re.M)]
            folder = os.path.relpath(picture.resolve(), root.resolve() / COMPONENT_SHOTS)
            row = (
                f"| {max(numbers, default=0) + 1} | {gallery} | {component.name} "
                f"| `{SWIFT_SOURCES}/{component.file_dir}/{component.slug}.md` | `{SWIFT_SOURCES}/{component.file}` | [dark]({folder}) |"
            )
            lines = index.split("\n")
            head = f"## Tier {component.tier}"
            start = lines.index(head) if head in lines else 0
            end = next((n for n in range(start + 1, len(lines)) if lines[n].startswith("## ")), len(lines))
            last = max(n for n in range(start, end) if re.match(r"\| \d+ \|", lines[n]))
            lines.insert(last + 1, row)
            if apply:
                index = "\n".join(lines)
            problems.append(f"{gallery}: no row in {COMPONENT_SHOTS}/index.md")
        if f'src="dark/{gallery}.png"' not in sheet:
            tile = (
                f'<div class="tile"><div class="name">{component.name} · {gallery}</div>'
                f'<img src="dark/{gallery}.png" alt="{gallery}"></div>\n'
            )
            if apply:
                at = sheet.rindex("</div>\n</body>")
                sheet = sheet[:at] + tile + sheet[at:]
            problems.append(f"{gallery}: no tile in {COMPONENT_SHOTS}/contact-sheet.html")
    if apply and problems:
        index_path.write_text(index)
        sheet_path.write_text(sheet)
        print(f"filed {len(problems)} overview entries")
        return []
    return problems


REFERENCE_ROW = re.compile(r"^\| (?:Follows|Based on|Made for this app) \|.*\n", re.M)


def reference_gaps(root: Path, components: list[Component], apply: bool) -> list[str]:
    """Each shared part says what it is based on and what was made for this app.

    The two rows of the fact table come from references.json. A part without an entry, or a page
    whose rows differ from it, is named. With `apply` the rows are rewritten.
    """
    path = root / DOCS_DIR / "references.json"
    if not path.is_file():
        return []
    references = json.loads(path.read_text(encoding="utf-8"))
    problems: list[str] = []
    for component in components:
        entry = references.get(component.name, {})
        based, made = entry.get("basedOn", "").strip(), entry.get("madeForApp", "").strip()
        if not (based and made):
            problems.append(f"missing reference {component.name} in {DOCS_DIR.as_posix()}/references.json")
            continue
        page = root / SWIFT_SOURCES / component.file_dir / f"{component.slug}.md"
        if not page.is_file():
            continue
        text = page.read_text(encoding="utf-8")
        rows = f"| Based on | {escape_cell(based)} |\n| Made for this app | {escape_cell(made)} |\n"
        found = list(REFERENCE_ROW.finditer(text))
        if "".join(match.group(0) for match in found) == rows:
            continue
        at = found[0].start() if found else None
        if at is None:
            code = re.search(r"^\| Code \|.*\n", text, re.M)
            at = code.end() if code else None
        if apply and at is not None:
            page.write_text(text[:at] + rows + REFERENCE_ROW.sub("", text[at:]), encoding="utf-8")
        else:
            problems.append(f"stale reference {page.relative_to(root).as_posix()}")
    return problems


def resolve(value: str | None, default: Path) -> Path:
    """Resolve an option path against the current directory."""
    return Path(value).resolve() if value else default


def load_links():
    """Load component-links.py, which knows where each README and picture stands."""
    script = Path(__file__).resolve().with_name("component-links.py")
    spec = importlib.util.spec_from_file_location("component_links", script)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def fit_blocks(root: Path, targets: list[Target]) -> None:
    """Point the links of each block from the folder where its README really stands."""
    links = load_links()
    for target in targets:
        if target.path.is_symlink():
            page = target.path.relative_to(root)
            target.blocks = {
                kind: links.block_for_folder(root, body, page)
                for kind, body in target.blocks.items()
            }


def main(argv: list[str] | None = None) -> int:
    """Run the generator in check, apply or dry run mode."""
    parser = argparse.ArgumentParser(
        description="Write and check component page fact blocks."
    )
    parser.add_argument("--root", default=None, help="Repository root")
    parser.add_argument("--components", default=None, help="Path to components.json")
    parser.add_argument("--tokens", default=None, help="Path to the token catalog export")
    parser.add_argument("--sources", default=None, help="Root of the app Swift sources")
    parser.add_argument(
        "--without-manifest-list",
        action="store_true",
        help="Leave the design system README manifest list out of the targets",
    )
    parser.add_argument("--check", action="store_true", help="Report stale blocks only")
    parser.add_argument("--apply", action="store_true", help="Rewrite blocks in place")
    parser.add_argument("--dry-run", default=None, metavar="DIR", help="Write skeleton pages under DIR")
    parser.add_argument("--pages-dir", default=None, metavar="DIR", help="Read pages from DIR with --check")
    args = parser.parse_args(argv)

    modes = sum(1 for flag in (args.check, args.apply, args.dry_run) if flag)
    if modes > 1:
        parser.error("Choose one mode: --check, --apply or --dry-run")
    if args.pages_dir and not args.check:
        parser.error("--pages-dir needs --check")

    # The script stands in app/design-system/scripts, three folders below
    # the repository root.
    default_root = Path(__file__).resolve().parents[3]
    root = Path(args.root).resolve() if args.root else default_root
    components_path = resolve(args.components, root / DOCS_DIR / "components.json")
    tokens_path = resolve(args.tokens, root / DOCS_DIR / "tokens" / "tokens.json")
    sources_root = resolve(args.sources, root / SWIFT_SOURCES)

    if not components_path.is_file():
        print(f"missing {components_path}")
        return 1
    if not sources_root.is_dir():
        print(f"missing {sources_root}")
        return 1

    components = load_components(components_path)
    catalog = load_catalog(tokens_path)
    swift_catalog = load_swift_catalog(
        sources_root / "design-system" / "tokens" / "token-catalog.swift"
    )
    if catalog:
        merge_swift_meanings(catalog, swift_catalog)
        add_swift_fallback_entries(catalog, swift_catalog)
    elif swift_catalog:
        catalog = swift_catalog_index(swift_catalog)
    pages_dir = Path(args.pages_dir).resolve() if args.pages_dir else None

    if args.dry_run:
        out_dir = Path(args.dry_run).resolve()
        targets = build_targets(root, components, catalog, out_dir, sources_root)
        return run_dry_run(targets, components, out_dir)

    targets = build_targets(
        root,
        components,
        catalog,
        pages_dir,
        sources_root,
        include_manifest_list=not args.without_manifest_list,
    )
    # The links folder belongs to the standard layout, so a run on other paths leaves it out.
    standard = not (args.pages_dir or args.components or args.sources or args.without_manifest_list)
    mode = "--apply" if args.apply else "--check"
    if standard:
        # A README that is not filed yet moves first, so its blocks are written for its folder.
        folders = load_links()
        if args.apply:
            folders.apply_links(root)
        fit_blocks(root, targets)
    pages = run_apply(targets) if args.apply else run_check(targets)
    links = folders.main(["--root", str(root), mode]) if standard else 0
    style = token_style_problems(sources_root) if standard else []
    style += overview_gaps(root, components, args.apply) if standard else []
    style += reference_gaps(root, components, args.apply) if standard else []
    for problem in style:
        print(problem)
    return max(links, pages, 1 if style else 0)


if __name__ == "__main__":
    sys.exit(main())
