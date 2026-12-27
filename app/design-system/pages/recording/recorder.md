# Recorder card and live transcript

The question this guide answers: what the hover card, the live transcript panel and the meeting Live tab show.

## In short

- The recorder line shows the dot, recorded time, sound, Pause and Stop.
- Hovering opens the card at the same width with Open, Mark, Note, Pause and Stop.
- Pause and Stop stay in the same screen place in the line and the card.
- The transcript panel under the card shows committed captions and partial tails.

## The recorder line and card

### Line and card

- The line is one row, 416 points wide and 48 points high.
- The recorded time leaves out pauses. The time gains hours after ten hours.
- A notice or warning takes the sound place at the same size and keeps its full text in its tooltip.
- The card shows the dot, title, state with time, Open, sound, Mark, Note, Pause and Stop.
- The title stays on one line, cut with dots and held in full as a tooltip.
- The card opens upward or downward so Pause and Stop never move from their line place.

### Note and menus

- Note opens one field inside the card. Return adds its text with the mark's time prefix.
- Escape closes the field. An empty field adds nothing.
- A failed save keeps the typed text and says so where the sound stands.
- Mark and Note write through the open notes editor when the meeting page shows the meeting. Otherwise they join the stored notes.
- The right-click menu carries Discard with its confirmation and, while live transcript is off, the capture modes. An Option-click discards too.
- While the meeting starts, the line reads `Starting meeting` with no waveform and no live controls.

## The floating transcript

- The panel is 360 by 320 points and sits under the card, above it where there is no room, or beside it.
- Its header shows `Live transcript` to open the meeting, Pause or Resume, a chevron to hide the panel and Copy.
- With a capture mode known, the header shows no dot and no `Live` word. Paused reads `Paused`.
- The capture mode row shows the dot with its mode label and detail. The model row sits under it.
- The body lists captions in order and opens at the bottom. The panel stays open while the model menu is open.
- With the Wings notch style the notch hosts its own panel beside the island.
- The `Show transcript on hover` setting hides the panel when off.

## The meeting Live tab

- While reading older captions, hold the shown snapshot steady. A `Resume following` action returns to the newest line.
- Copy includes the committed transcript and both partial tails.
- The header reads `Following live` at the newest line and `Paused` while paused.
- A paused meeting keeps its row and its live transcript.

## Related

- [Recording](../recording/README.md)
- [Stop and discard](./discard.md)
