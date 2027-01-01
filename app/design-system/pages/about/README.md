# About

The About page shows the app version, support links, licenses and acknowledgements.

![About](./screenshots/23-about.png)

| Fact | Value |
|---|---|
| Opens from | Settings, About section |
| Main code | [`about-view.swift`](../../../native/sources/native-app/about-view.swift) |
| Words | [`about-copy.swift`](../../../native/sources/native-app/about-copy.swift) |

## What you can do

- Read the installed version and the update status.
- Open the coffee page, source repository or a manual report.
- Turn automatic issue reporting prompts on or off.
- Open the app data folder in Finder.
- Read the app license, third-party notices and model terms.
- Expand Acknowledgements to see credited libraries and models.
- Share the app after a word milestone.

## Layout

| Area | Holds |
|---|---|
| Header | Page title and tagline |
| Version card | Update state, version and one action |
| Support group | Links, report row and automatic report switch |
| Local data and licenses | Data folder, notice rows and Acknowledgements |
| Notices sheet | Section title, Jump to section, text and Done |

- The form column stops at 784 points.
- Acknowledgements opens on click and lists four groups.

## States

| State | What shows |
|---|---|
| Idle | `Version <number>` over `Installed on this Mac` |
| Update available | `Version <number> is available` and `Open updater` |
| Ready | `Version <number> is ready to install` and `Open updater` |
| Installing | `Installing version <number>` and its relaunch line |
| Up to date | `Skilled Transcriber is up to date` and a green check |
| Checking | `Checking for updates` |
| Busy or disabled | Title and message with `Open updater` |
| Failed | `Update check failed`, message and `Try again` |
| Acknowledgements | Collapsed row or expanded groups |

## Rules

### Privacy

- About has no analytics switch and no Privacy card. The app sends no network analytics.
- Automatic issue reporting prompts stay in the Support group.
- Do not add an analytics control to About without an operator decision.

### Notices sheet

- All notices opens as one sheet with a pinned section title and Jump to section.
- It lists the app license, upstream license, third-party notices and model terms.
- License text is selectable. Model terms open in the browser.
- Escape closes Jump to section, then the sheet. Done closes it.

## Keyboard and VoiceOver

- `Escape`: closes Jump to section, then the notices sheet.
- VoiceOver reads each notice entry as one stop.
- The Acknowledgements row reads `Expanded` or `Collapsed`.

## Change this page

- Words: [`change-words.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-words.md)
- Picture: [`change-a-picture.md`](../../../../sk-code--skilled-transcriber/sk-code-app/assets/recipes/change-a-picture.md)
