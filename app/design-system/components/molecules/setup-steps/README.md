# Setup steps

The left Setup rail of the onboarding window and the first-start checklist row.

![Setup steps gallery](setup-steps.png)

| Fact | Value |
|---|---|
| Layer | Molecule |
| Kind | Behaviour model with slots |
| Swift type | `TranscriberSetupSteps` |
| Code | [`setup-steps.swift`](../../../../native/sources/native-app/design-system/molecules/setup-steps.swift) |
| Based on | [Untitled UI's public progress steps page](https://www.untitledui.com/react/components/progress-steps) (public page, not in the open library) and Raycast sidebar |
| Made for this app | A rail with the privacy note and a checklist that opens in place. |

## When to use it

### Use it for

- The setup rail is catalogued here for its anatomy. The onboarding window draws checklist rows instead, under the count and progress bar of the setup page.
- `TranscriberSetupChecklistRow` for a checklist step that opens again. The host owns the open card under the row.

### Use something else

- Selectable rows inside content cards: `TranscriberListRow`.

## Anatomy

### Rail

| Slot | Holds | Optional |
|---|---|---|
| Brand mark | The [Brand mark](../../atoms/brand-mark/README.md), 28 points high | No |
| Brand title | The 15 point semibold Transcriber wordmark | No |
| Section label | Setup in 12 point semibold `textTertiary` | No |
| Count label | The active position such as `1 of 8` or `4–5 of 8`, in 12 point medium `textLabel` | No |
| Step row | One 40 point row, 34 points with eight steps | No |
| Step indicator | A 20 point numbered or checked circle | No |
| Step label | The 13 point step name | No |
| Privacy block | The lock glyph, On this Mac title and one-line promise | No |

- The rail has one size and no axis.
- Rows have 2 points vertical margin and 8 points side margin, with `spacing12` horizontal padding.
- The rail is 195 points wide plus a 1 point `listHairline`, 196 points in total. That hairline separates the rail from the content column.
- The privacy block stays pinned at the foot.
- Active steps come from the chosen use case, so a meetings-only flow shows six rows with a matching count.

### Checklist row

| Slot | Holds | Optional |
|---|---|---|
| Mark | A 20 point circle with a number or a check | No |
| Title | The step name in `bodyMedium`, or `headline` while open | No |
| Detail | The result or what the step waits for, in `caption` | Yes |
| Separator | A `listHairline` under the row | Yes |

- The detail stands at the trailing edge with a 34 point inset from the column edge.
- Below the column width the detail wraps under the name, so nothing is cut.
- The row is a button with a minimum height at the list row step.
- The host draws the hairline under the open card and passes `showsSeparator: false` for the row above it.

## States

### Rail rows

| State | What changes |
|---|---|
| Completed | `accent` disk with `onAccent` check and a `textLabel` medium label |
| Current | `surfaceSelected` plate, `accent` numbered disk with `onAccent` ink and a `textPrimary` semibold label |
| Upcoming | Clear plate, `listBorder` ring, `textLabel` number and a medium label |

### Checklist row

| State | What changes |
|---|---|
| Done | The mark is a success tone disk with a check in the success ink |
| Open | The title takes `headline`, the number reads `textPrimary`, the circle edge `textLabel` |
| Upcoming | The number reads `textLabel`, the circle edge `listBorder` |
| Skipped | The detail line says Skipped |
| Hover | The row fills `backgroundHover` |
| Focused | The shared focus ring draws inside the row |

- The rail privacy block never changes.

## Behaviour

### Shared current pair

- The shared Permissions and Meetings view draws both rows as current while the count reads `4–5 of 8`.

### Scrolling

- When the rail is too short, the step list scrolls and reveals the current step on appear and whenever `currentStep` changes.
- A `Spacer(minLength:)` keeps at least 14 points between the last step and the privacy block.
- The foot below the privacy block has `minHeight` 8 and `maxHeight` 24 points and gives way before the steps.

### Voice test

- The Try your voice step opens the page-local `VoiceTestCard` under its checklist row.
- The onboarding view owns the `VoiceTestSession` from `voice-test-session.swift`.
- `VoiceTestSession` stops the capture and removes its file on every way out, so no sound or text of the test is kept.

## Keyboard and VoiceOver

### Keyboard

- The rail has no keys. Its rows are static navigation text.
- A checklist row is a button that runs its toggle action.

### VoiceOver

- Each rail row reads as one element: the step title, then Completed, Current or Upcoming.
- The brand mark, indicators, hairline and lock glyph are hidden from VoiceOver.
- The header combines Setup with the count, which starts with Step.
- The privacy block reads as one statement.
- A checklist row reads step number, name, state and detail as one element. Its hint opens or closes the step.

## Properties

<!-- component-pages:properties:start -->
| Property | Type | Default | Meaning |
|---|---|---|---|
| `model` | `TranscriberSetupStepsModel` | - | The model that holds the part's state and rules. |
<!-- component-pages:properties:end -->

## Tokens

<!-- component-pages:tokens:start -->
<details>
<summary><b>All 21 tokens</b></summary>

| Role | Value | Meaning |
|---|---|---|
| `backgroundBase` | `#0F0D0B` | The page and the sidebar column beside it. |
| `textPrimary` | `#FFFFFF` | Primary text on every surface. |
| `spacing24` | `24 px` | A gap or inset of 24 points on the shared spacing scale. |
| `spacing8` | `8 px` | A gap or inset of 8 points on the shared spacing scale. |
| `textTertiary` | `#8C8D8D` | Tertiary text such as metadata and placeholder words. |
| `textLabel` | `#9C9C9D` | Labels in a detail pane and a keyboard list such as row times and section headers. |
| `spacing12` | `12 px` | A gap or inset of 12 points on the shared spacing scale. |
| `surfaceSelected` | `#26221F` | The plate of a selected row and the fill of a primary button. |
| `cornerSmall` | `6 px` | The corner of a button, chip or badge. |
| `accent` | `#E6E6E6` | Fills for selection marks, check boxes, progress and played bars. Never the resting face of a button. |
| `onAccent` | `#454647` | Text and glyphs drawn on an `accent` mark: Iron, or white when white contrasts more. |
| `listBorder` | `#2F3031` | The edge of a disabled control and the track of a part that is not a control. |
| `hairline` | `1 px` | A one point rule at every zoom. |
| `textRow` | `#E6E6E6` | The words of a dense row under its title, and the resting labels of the sidebar and the action bar. |
| `headline` | `fontSize 13 px, fontWeight 600` | The headline type role at 13 points with semibold weight. |
| `bodyMedium` | `fontSize 13 px, fontWeight 500` | The bodyMedium type role at 13 points with medium weight. |
| `caption` | `fontSize 13 px, fontWeight 400` | The caption type role at 13 points with regular weight. |
| `spacing2` | `2 px` | A gap or inset of 2 points on the shared spacing scale. |
| `spacing6` | `6 px` | A gap or inset of 6 points on the shared spacing scale. |
| `spacing32` | `32 px` | A gap or inset of 32 points on the shared spacing scale. |
| `backgroundHover` | `#1C1916` | A row or control under the pointer. |

</details>
<!-- component-pages:tokens:end -->

## Where it is used

<!-- component-pages:where-used:start -->
- No caller outside its own file.
<!-- component-pages:where-used:end -->

## Notes for engineers

- Beside a checklist row, a lone switch such as Ask me and Manual stands at the shared 30 point segment height.
