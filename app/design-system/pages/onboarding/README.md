# Onboarding

Setup opens on first start as one checklist of the steps your chosen use needs.

![Onboarding](./screenshots/36-onboarding-welcome.png)

| Fact | Value |
|---|---|
| Opens from | First start, Settings General `Set up again` |
| Main code | [`onboarding-view.swift`](../../../native/sources/native-app/onboarding-view.swift) |
| Layout | [`onboarding-flow.swift`](../../../native/sources/native-app/onboarding-flow.swift) |
| Words | [`onboarding-copy.swift`](../../../native/sources/native-app/onboarding-copy.swift) |

## What you can do

- Enter your name and choose what you use the app for.
- Open any step in a card under its row and open it again later.
- Compare and download a speech model.
- Test your voice and the dictation key.
- Allow microphone, screen recording, input monitoring or accessibility.
- Set when a call starts and connect your calendar.
- Leave with Finish setup later, or Close when all steps are done.
- Start a meeting or open the app from the finished checklist.

## Layout

| Area | Holds |
|---|---|
| Top bar | Brand mark, Transcriber and Finish setup later or Close |
| Summary | Title, done count, progress bar and the use line |
| Checklist | Numbered rows with a check and result or a pending number |
| Open card | The open step's controls, help and its own Skip action |

- The window opens at 800 by 560 and resizes down to 520 points wide.
- A full setup lists seven steps from Speech model to Your calendar.
- Dictation alone lists five steps. Meetings or voice notes alone list four.
- Any row opens in a card under the row. Finishing or skipping opens the next waiting step.
- A skipped row reads Skipped and is not counted as done.
- Once every step is done the title reads `You're ready` and Start meeting and Open Transcriber stand under the list.

## States

| State | What shows |
|---|---|
| Pending step | A number, its title and one line saying what it does |
| Done step | A green check and its result line |
| Skipped step | `Skipped`, not counted as done |
| Downloading | Percent, progress bar, bytes, time left and Pause |
| Model ready | `ready` and its check |
| Voice test | Recording, live words, checking and the verdict |
| All done | `You're ready`, Start meeting and Open Transcriber |

## Rules

- Progress is stored in `OnboardingProgress` version 6 with done and skipped steps.
- `Finish setup later` keeps the progress file and opens the app.
- Setup opens again from Settings General `Set up again` and Command-K.
- A reopened setup reads live settings and writes only what changes in a step.
- Opening a step starts no download for the model already chosen.
- With Reduce Motion, cards open without movement and the voice waveform stands still.

## Keyboard and VoiceOver

- Tab moves through rows and buttons. Space opens a row.
- Return runs the open card's main button. Escape closes the card or skips the voice test.
- `Command-W`: Finish setup later.
- VoiceOver reads the done count on the progress bar and each row's number and result.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)

## More about this page

- [Permissions and recovery](./permissions.md)
- [What's New tour and discovery badges](./tour.md)
