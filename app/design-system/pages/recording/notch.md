# Notch instruction panel

The question this guide answers: what the expanded notch shows during a Quill or computer-use instruction.

## In short

- The notch bar keeps the camera gap aligned with the hardware.
- Expanded panels centre beneath the visible bar and clamp to the active display.
- The instruction panel follows the request text and the finished operations.
- Tool results are short display summaries, never raw response bodies.

## Placement

- The bar keeps its left and right wings around the camera cutout.
- The unequal 110 and 78 point wings place the bar's midpoint 16 points left of the camera centre.
- The expanded panel centres beneath the visible bar midpoint and keeps the camera gap aligned.
- `expandedOriginX` clamps the panel to the active display, also when a notice widens the bar.

## Working state

- The panel lists the latest three finished operations under the working row.
- Each row holds one summary of two lines at most in 12 point text.
- The panel height fits the instruction rows, the working row and the tool rows. It starts at the fitted height, not a fixed height.
- The request stands as it is while it fits. A longer request scrolls between whole lines up to 64 points.
- Display copy comes from the operation and outcome, such as `Open app` or `Read page text`.
- Full responses, observations, errors and tool arguments stay in Dictations, never in the notch.
- Clear summaries when a new command starts or the session ends.

## Review and outcome

- The review state leads with `Review needed` and gives `Review in app` as the one primary action.
- A reason under it is shown in at most two lines with its full text in the tooltip.
- Dismiss is a quiet word beside Review in app. On the handoff from Working, a held Space from Cancel cannot dismiss the result.
- A finished outcome without review shows its glyph, status and Dismiss.
- The instruction text is 13 point medium.

## Active sessions

- Active dictation, processing and computer-use sessions own the indicator until they finish.
- Background loading callbacks and cursor feedback never hide or replace their controls.
- Loading may use the shared floating surface while idle. Starting an activity retires that loading.
- Custom button focus uses a non-hit-testing 2 point accent outline. Sidebar navigation uses selected and hover fills.
- Composer focus has its own host-supplied colour. Native text editing and recording do not change.

## Related

- [Recording](../recording/README.md)
- [Limited glass button prototype](./glass.md)
