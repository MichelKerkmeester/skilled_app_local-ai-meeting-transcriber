# Recorder card and live transcript

The question this guide answers: what the hover card, the live transcript panel and the meeting Live tab show.

## In short

- The recorder line shows the dot, recorded time, sound, Pause and Stop.
- A hidden recorder is a small dot in the same place. The pointer on it opens the card.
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

### Hidden window

- Hide stands on the card beside Open and on the line under the pointer, with the tooltip `Hide recording window`.
- The dot is 28 points with an 8 point mark, red while recording and amber while paused. It has no text and no wave.
- The dot stands on the window's screen and anchor, under the camera housing for the Notch place, or on the dragged place.
- A short stay or a click opens the card. Leaving it goes back to the dot.
- The card of a hidden window shows `Keep shown` in the place of Hide and `Show transcript` at the end of the sound.
- A warning or notice opens the card until it clears or the pointer has seen it and left.
- Settings, Appearance, `During a meeting` takes `Show window` or `Small dot` for each new meeting.

### Lost sound

- Lost sound reads as one short amber line, such as `Call audio is lost`. It leaves when the sound is heard again.
- A passing notice goes first and the warning returns after it. The notch panel shows the same line.

### Note and menus

- A note left open over a dictation keeps its text. It takes typing again at a click and never takes the keyboard by itself.
- Note opens one field inside the card. Return adds its text with the mark's time prefix.
- Escape closes the field. An empty field adds nothing.
- A failed save keeps the typed text and says so where the sound stands.
- Mark and Note write through the open notes editor when the meeting page shows the meeting. Otherwise they join the stored notes.
- The right-click menu carries Discard with its confirmation and, while live transcript is off, the capture modes. An Option-click discards too.
- While the meeting starts, the line reads `Starting meeting` with no waveform and no live controls.

## The floating transcript

- The panel is 360 by 320 points and sits under the card, above it where there is no room, or beside it.
- Its header shows `Live transcript` to open the meeting, Pause or Resume, a chevron to hide the panel and Copy.
- With a capture mode known, the header shows no dot and no `Live` word. Paused reads `Paused` in amber.
- The dot takes the recording colour while the meeting records and amber while it is paused. During a mode switch it is grey.
- The capture mode row shows the dot with its mode label and detail. The model row sits under it.
- The body lists captions in order and opens at the bottom. The panel stays open while the model menu is open.
- The `Live transcript` title starts on the capture dot line. The body fades at its top edge, so a bubble rests whole under the model row.

### Placement and setting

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
