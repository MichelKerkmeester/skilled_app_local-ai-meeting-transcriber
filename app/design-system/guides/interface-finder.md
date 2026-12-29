---
title: "Interface finder"
description: "How to run the hidden-window interface finder and read its weighted findings."
trigger_phrases:
  - "interface finder"
  - "run the finder"
  - "read finder findings"
importance_tier: "important"
contextType: "reference"
version: 1.1.0.0
---

# Interface finder

The finder opens every page and surface in a hidden window with invented data. It measures the
seven interface rules.

1. Content sets the size. No label is cut while free room stands beside it.
2. One edge, one height. Peers share edges, heights and centre lines.
3. One click, and you see it. Clickables show the hand and type after one click, and the ring
   stands on the input alone.
4. Nothing without a meaning. Icons and cut text carry a word or a tooltip, and stored Markdown
   marks never show outside code.
5. Show what is used. No fixed height sits over a list.
6. One row, one text size.
7. Gray is for what you may skip. Names, tasks, values and working labels use white ink.

## Facts in Debug only

Shared parts wear `interfaceFact` from `app/native/sources/native-app/interface-fact.swift`.
A fact adds only what the rendered view cannot tell by itself:

- its role and its group
- its semantic kind
- its named `TranscriberStep` text step

The rest is measured. `transcriberPointer` reports the cursor it sets. `transcriberCut` reports its
words and their room.

The hosted accessibility tree gives the frame and the reactive area of a control.

The finder alone opens `InterfaceFactCenter.shared`. Release compiles the records and their store
out, so every shared part compiles to itself.

The finder builds on `RenderedViewProbe`, `MeetingPageProbe` and `StateShotCatalog`. It also uses
the cut check in `SidebarNameTip.isCut`.

## Drawn text

Every visible text is measured from the drawn picture inside its text node. The colour a part
promised is never trusted.

- The background is the most common colour in the node frame.
- The ink is the colour of its furthest pixels.
- The size comes from the glyph box against the named Inter steps.
- Cut text is checked from the visible words, the node width and the tooltip.

The same rule reads dark, raised, selected, light and disabled plates. Each text carries its ink
role, the nearest theme role and a confidence.

The unit tests host each kind of plate and check the ink role and its confidence.

## Menus and fields

Every menu trigger, item context menu and picker is opened, measured and closed again. The menu
window stays hidden.

A menu may be 24 points and 1.5 times wider than its fitted width. When only the row titles are
known, it may be 160 points and 2.5 times wider.

Every control that opens a field is pressed in a fresh view of the same page. When a text field
appears, the window must hold the keyboard at once.

## The gap above content

The finder measures the empty height between the page head and the first content. A gap larger
than the normal gap of the page is a fault.

## Run it

The suite is `InterfaceFinderTests`. Its page walk runs only with `TRANSCRIBER_FINDER=1` while pages are cleaned.

Set `TRANSCRIBER_FINDER=1` so the walk runs. Set `TRANSCRIBER_FINDER_PAGE` for one surface.

```bash
TRANSCRIBER_FINDER=1 TRANSCRIBER_FINDER_OUT=live/finder python3 pool.py run finder/tests -- \
  python3 batch.py <build-cache> <run-output> 'InterfaceFinderTests' -
TRANSCRIBER_FINDER=1 TRANSCRIBER_FINDER_OUT=/tmp/finder swift test --package-path app/native --filter InterfaceFinderTests
```

A surface id looks like `people` or `menu:menu-lists`. A page run takes under a minute.

The full walk covers a greedy covering array over six data dimensions. Those are week fill,
privacy, all feature switches, panel state, width and zoom.

It also walks every page scrolled to its end with the action panel closed. It opens every menu and
switches on every feature a setting can add.

Every pair of values meets at least once. The report names the row count and the full product.

A surface that cannot be opened fails the suite. There is no silent unreachable list.

## Read the output

`findings.json` and `findings.md` stand in the folder that `TRANSCRIBER_FINDER_OUT` names, or in
`transcriber-finder` in the temporary folder.

Each finding gives the page, element, rule, measured values, state, picture and weight.

- **P0** a function is out of reach.
- **P1** a rule is broken.
- **P2** taste.

A finding groups by the shared part and the page, with every element listed. A new fault on one page
is a new line even when another page shares the same cause.

Exceptions live in `app/native/tests/transcriber-tests/finder-exceptions.json`. Each exception
gives a reason, and an exception that matches no finding fails as stale.

Open the picture of every P1 finding before you report it. Mark each picture true or false in the
report.

A false P1 find costs more than a miss.
