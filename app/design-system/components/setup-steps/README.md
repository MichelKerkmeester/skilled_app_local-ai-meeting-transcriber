#### Setup steps

The left Setup rail of the onboarding window: the coral diamond waveform mark and Transcriber wordmark, the Setup header with the active step count, the ordered step rows and the persistent On this Mac privacy block. The same file holds the first-start checklist row that replaced the rail on the setup page, and the brand mark both read. Tier 2, a behaviour model and a Root with named slots. Follows Untitled UI React's vertical progress steps for the rail anatomy and Raycast's sidebar rhythm for the brand and footer.

**Anatomy.** Slots in drawing order: `brand mark` is the 28 point coral diamond with the dark waveform bars, `brand title` is the 15 point semibold Transcriber wordmark, `section label` is Setup in 12 point semibold `textSecondary`, `count label` is the active position such as `1 of 8` or `4–5 of 8` in 12 point medium `listAsh`, `step row` is one 40 point row, 34 with eight steps, with 2 point vertical margin and 8 point side margin, `step indicator` is the 20 point numbered or checked circle, `step label` is the 13 point step name, and `privacy block` is the pinned lock glyph, On this Mac title and one-line promise. A 1 point `listHairline` separates the 195 point rail from the content column.

**Variants and sizes.** One size with no axis. The rail is 195 points wide plus the 1 point hairline, 196 points in total. Rows have one current plate, completed rows carry a light accent check disk with no plate, upcoming rows carry a `listBorder` ring, and the shared Permissions and Meetings view draws both rows as current while the count reads `4–5 of 8`. Active steps come from the chosen use case, so a meetings-only flow shows six rows with a matching count.

**Scrolling and privacy spacing.** When the rail is too short, the step list scrolls and reveals the current step on appear and whenever `currentStep` changes. `Spacer(minLength:)` keeps at least 14 points between the last step and the privacy block. The foot below that block has `minHeight` 8 and `maxHeight` 24 points and gives way before the steps.

**States.** Completed, current and upcoming. Completed rows use an `accent` disk with `onAccent` check and `textSecondary` medium label. The current row uses the `surfaceSelected` plate, an `accent` numbered disk with `onAccent` ink and a `textPrimary` semibold label. Upcoming rows use a clear plate, a `listBorder` ring, `listAsh` number and medium label. The privacy block never changes.

**Keyboard and accessibility.** No widget pattern, static navigation text. Each row is one combined element read in order with its state in words: Completed, Current or Upcoming. The brand mark, indicators, hairline and lock glyph are hidden from VoiceOver. The header reads Step followed by the count, and the privacy block reads as one statement.

**Checklist row.** `TranscriberSetupChecklistRow` is one row of the first-start checklist: a 20 point mark, the step name and the line that says its result or what it waits for, over a hairline. The name stands in `bodyMedium` and takes `headline` while its card is open. The line stands in `caption` at the trailing edge with a 34 point inset from the column edge. A done row carries the success tone disk with its check in the success ink. An open or upcoming row carries the circled number, with the open number at full ink. A skipped row says Skipped in its line. The row is a button with a minimum height at the list row step, so below the column width the line stands under the name and nothing is cut. VoiceOver reads the step number, name, state and line as one element, with a hint that it opens or closes the step. The host draws the hairline under the open card and passes `showsSeparator: false` for the row above it.

**Usage.**

- The rail is catalogued here for its anatomy. The onboarding window draws the checklist rows instead, under the count and progress bar of the setup page.
- Use `TranscriberSetupChecklistRow` for a step that opens again. The host owns the open card under the row.
- Beside it a switch alone in its row, such as Ask me and Manual, stands at the shared lone segment height of 30.
- Run the footer's ground from the rail to the window's trailing edge, and keep its buttons on the 604 point content column.
- Use `TranscriberListRow` for selectable rows inside content cards.
- Use `TranscriberPaneHeader` with the setup style for the heading above the content column.

Swift: `TranscriberSetupSteps(model:)` with `TranscriberSetupStepsModel` and `TranscriberSetupStepsLogic`, and `TranscriberSetupChecklistRow` with `TranscriberSetupChecklistStep`, in `design-system/molecules/setup-steps.swift`.

---

## Gallery

![Setup steps gallery](../../../assets/screenshots/components/dark/setup-steps.png)

## Source

- [`setup-steps.swift`](../../../native/sources/native-app/design-system/molecules/setup-steps.swift)
