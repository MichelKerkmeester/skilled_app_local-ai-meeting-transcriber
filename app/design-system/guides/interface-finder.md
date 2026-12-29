---
title: "Interface finder"
description: "How to run the hidden-window interface finder and read its weighted findings."
trigger_phrases:
  - "interface finder"
  - "run the finder"
  - "read finder findings"
importance_tier: "important"
contextType: "reference"
version: 1.0.0.0
---

# Interface finder

The finder opens every reachable page and surface in a hidden window. It uses invented data and
measures the seven interface rules.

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
It records needed width, given width, text size, frame, pointer, reactive area, role, ink and row.

The finder alone opens `InterfaceFactCenter.shared`. Release compiles the record and store out,
and the modifier stands as the view itself.

The finder builds on `RenderedViewProbe`, `MeetingPageProbe` and `StateShotCatalog`. It also uses
the cut check in `SidebarNameTip.isCut`.

There is no second probe.

## Run it

The suite is `InterfaceFinderTests`. It stays outside `GATE_TEST_FILTERS` while pages are cleaned.

Set `TRANSCRIBER_FINDER=1` so the walk runs. Set `TRANSCRIBER_FINDER_PAGE` for one surface.

```bash
TRANSCRIBER_FINDER=1 TRANSCRIBER_FINDER_OUT=/tmp/finder swift test --package-path app/native --filter InterfaceFinderTests
```

A surface id looks like `people` or `menu:menu-lists`. A page run takes under a minute.

The full walk covers a greedy covering array over six data dimensions. Those are week fill,
privacy, feature switches, panel state, width and zoom.

Every pair of values meets at least once. The report names the row count and the full product.

## Read the output

`findings.json` and `findings.md` stand in the folder that `TRANSCRIBER_FINDER_OUT` names, or in
`transcriber-finder` in the temporary folder.

Each finding gives the page, element, rule, measured values, state, picture and weight.

- **P0** a function is out of reach.
- **P1** a rule is broken.
- **P2** taste.

The same cause in many places is one finding with a list.

Exceptions live in `app/native/tests/transcriber-tests/finder-exceptions.json`. Each exception
gives a reason, and an exception that matches no finding fails as stale.

Open the picture of every P1 finding before you report it. Mark each picture true or false in the
report.

A false P1 find costs more than a miss.

The reach list names every surface the finder opened. Any surface it cannot open stands in the
unreachable list with a reason.

No gap stays silent.
