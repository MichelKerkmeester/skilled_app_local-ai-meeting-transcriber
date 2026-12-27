# Audio clean-up dialog and removed audio line

The question this guide answers: what asks before deleted audio goes and what shows after it is gone.

## In short

- The clean-up confirmation is a page-local sheet. Cancel answers Return and Escape.
- The removed audio line stands where the player card stood.
- The keep button sits on the meeting header date line.

## The confirmation sheet

### Layout

- The sheet is 430 points wide through `rem`, with a 60 point footer.
- It holds a title, one callout, a card of fact rows and an optional checkbox.
- The card lists Meetings, Recordings and Space freed, plus Oldest meeting when one stands.
- The checkbox uses the shared zoomed checkbox and starts unticked.
- It appears only when older meetings cannot be checked for transcript gaps.
- The text says the audio can no longer be played, re-transcribed, split, repaired or used as a voice sample.

### Buttons and states

- Cancel rests as the default and carries the cancel key.
- With recordings counted, confirm is destructive and reads `Turn on and delete`.
- With none it is primary and reads `Turn on`.
- When the library cannot be read, the sheet says so and offers Cancel alone.
- Confirm stays disabled when the library could not be counted.
- With Reduce Motion the sheet changes state without movement.
- VoiceOver reads the counts and that deletion cannot be undone.
- Both buttons stay in view at the smallest settings window.

## The removed audio line

- After clean-up deletes audio, the meeting page draws one line where the player card stood.
- It reads `The audio was deleted on <date> by the clean up in Settings. The transcript and notes are kept.`
- The line uses the callout role in secondary ink and the player card padding.
- It is an inset card, or plain text in the details pane.

## The keep button

- The keep button stands on the header date line beside the folder chip.
- It is a regular secondary button with a padded shared label.
- It reads `Keep this meeting's audio` or `Keeping this meeting's audio`.
- Its glyph is a pin at rest and a check circle while kept.
- A keep press while clean-up claimed the recording saves nothing and says so.
- The button never reads kept over removed audio. Both parts add no new token.

## Related

- [Settings](../settings/README.md)
- [Section panes and groups](./sections.md)
