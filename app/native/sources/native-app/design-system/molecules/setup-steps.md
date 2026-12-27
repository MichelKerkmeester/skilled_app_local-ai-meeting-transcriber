# Setup steps

`TranscriberSetupSteps` is the left Setup rail: the coral diamond waveform mark and Transcriber wordmark, the Setup header with the active step count, the ordered step rows and the persistent On this Mac privacy block. No page draws it now. The setup page draws the checklist rows from the same file instead. The same file holds the first-start checklist row that replaced the rail on the setup page, and the brand mark both read. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI React's vertical progress steps for the rail anatomy and Raycast's sidebar rhythm for the brand and footer.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning | Set by |
|---|---|---|---|---|
| `model` | `TranscriberSetupStepsModel` | - | The model that holds the part's state and rules. | stored property |
<!-- component-pages:properties:end -->

**Anatomy.** Slots in drawing order: `brand mark` is the 28 point coral diamond with the dark waveform bars, `brand title` is the 15 point semibold Transcriber wordmark, `section label` is Setup in 12 point semibold `textSecondary`, `count label` is the active position such as `1 of 8` or `4–5 of 8` in 12 point medium `listAsh`, `step row` is one 40 point row, 34 with eight steps, with 2 point vertical margin and 8 point side margin, `step indicator` is the 20 point numbered or checked circle, `step label` is the 13 point step name, and `privacy block` is the pinned lock glyph, On this Mac title and one-line promise. A 1 point `listHairline` separates the 195 point rail from the content column.

**Variants and sizes.** One size with no axis. The rail is 195 points wide plus the 1 point hairline, 196 points in total. Rows have one current plate, completed rows carry a light accent check disk with no plate, upcoming rows carry a `listBorder` ring, and the shared Permissions and Meetings view draws both rows as current while the count reads `4–5 of 8`. Active steps come from the chosen use case, so a meetings-only flow shows six rows with a matching count.

**Scrolling and privacy spacing.** When the rail is too short, the step list scrolls and reveals the current step on appear and whenever `currentStep` changes. `Spacer(minLength:)` keeps at least 14 points between the last step and the privacy block. The foot below that block has `minHeight` 8 and `maxHeight` 24 points and gives way before the steps.

**States.** Completed, current and upcoming. Completed rows use an `accent` disk with `onAccent` check and `textSecondary` medium label. The current row uses the `surfaceSelected` plate, an `accent` numbered disk with `onAccent` ink and a `textPrimary` semibold label. Upcoming rows use a clear plate, a `listBorder` ring, `listAsh` number and medium label. The privacy block never changes.

## Tokens

<!-- component-pages:tokens:start -->
| Role | Value | Meaning |
|---|---|---|
| `listHairline` | `#24201E` | The rule under a search bar, between columns and above a list action bar. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `textSecondary` | `#B4B4B5` | Secondary text beside primary text. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `surfaceSelected` | `#26221F` | The plate of a selected row. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `accent` | `#E6E6E6` | Fills for primary actions and selection. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` fill: Iron, or white when white contrasts more. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `recordingFill` | `#FF6363` | Labelled stop/record buttons: coral, the one live color, with dark ink so the label reads. |
| `headline` | `fontSize 14 px, fontWeight 600` | The headline type role at 14 points with semibold weight. |
| `bodyMedium` | `fontSize 14 px, fontWeight 500` | The bodyMedium type role at 14 points with medium weight. |
| `caption` | `fontSize 12 px, fontWeight 400` | The caption type role at 12 points with regular weight. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing32` | `32 px` | A gap or inset of 32 points on the shared spacing scale. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |
<!-- component-pages:tokens:end -->

**Keyboard and accessibility.** No widget pattern, static navigation text. Each row is one combined element read in order with its state in words: Completed, Current or Upcoming. The brand mark, indicators, hairline and lock glyph are hidden from VoiceOver. The header reads Step followed by the count, and the privacy block reads as one statement.

**Checklist row.** `TranscriberSetupChecklistRow` is one row of the first-start checklist: a 20 point mark, the step name and the line that says its result or what it waits for, over a hairline. The name stands in `bodyMedium` and takes `headline` while its card is open. The line stands in `caption` at the trailing edge with a 34 point inset from the column edge. A done row carries the success tone disk with its check in the success ink. An open or upcoming row carries the circled number, with the open number at full ink. A skipped row says Skipped in its line. The row is a button with a minimum height at the list row step, so below the column width the line stands under the name and nothing is cut. VoiceOver reads the step number, name, state and line as one element, with a hint that it opens or closes the step. The host draws the hairline under the open card and passes `showsSeparator: false` for the row above it. Under the pointer the row fills with `backgroundHover`, and keyboard focus draws the shared focus ring inside the row.

**Usage.**

- The rail is catalogued here for its anatomy. The onboarding window draws the checklist rows instead, under the count and progress bar of the setup page.
- Use `TranscriberSetupChecklistRow` for a step that opens again. The host owns the open card under the row.
- Beside it a switch alone in its row, such as Ask me and Manual, stands at the shared lone segment height of 30.
- Use `TranscriberListRow` for selectable rows inside content cards.
- The Try your voice step opens the page-local `VoiceTestCard` under its checklist row. The onboarding view owns its `VoiceTestSession` from `voice-test-session.swift`, which stops the capture and removes its file on every way out, so no sound or text of the test is kept.

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Gallery

![Setup steps gallery](../../../../../assets/screenshots/components/dark/setup-steps.png)

Swift: `TranscriberSetupSteps(model:)` with `TranscriberSetupStepsModel` and `TranscriberSetupStepsLogic`, and `TranscriberSetupChecklistRow` with `TranscriberSetupChecklistStep`, in `design-system/molecules/setup-steps.swift`.

## Source

- [`setup-steps.swift`](setup-steps.swift)
