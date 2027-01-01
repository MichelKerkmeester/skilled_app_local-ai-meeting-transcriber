# Research: names from the call app

Three rounds with DeepSeek V4.1 Flash on 2027-01-01. The three sources the plan rests on were opened again afterwards: the Granola help page, the Teams notes of `meeting-focus` and the source of `meeting-capture`.

## What our app does today

- It finds a call by its address, its app and its sound. It reads no names and no speaking signs from a call window.
- All remote people come in as one sound. After Stop that sound is split into `Speaker 1`, `Speaker 2` and so on, with a time for every stretch.
- A split voice is compared with voices the app knows. The result is a suggestion or an automatic name. A name that a person gave is locked and always wins.
- Names and voices can be joined after Stop, in `speaker-stop-naming.swift`, because both then stand on the same clock.

## What the call apps show

- **Granola** reads names and who speaks through Accessibility: Google Meet in Chrome, and the Zoom and Teams apps. For Zoom and Teams in a browser it looks at the lit tile on the screen. It does not publish how it does this. [Granola help](https://docs.granola.ai/help-center/taking-notes/speaker-attribution.md)
- **Chromium** builds the structure of a page only after another program asks for it with `AXEnhancedUserInterface`. In the Teams app that took the window from 42 to 193 elements, although the request returned an error. [Chromium](https://www.chromium.org/developers/design-documents/accessibility/), [meeting-focus, AGPL](https://raw.githubusercontent.com/Radiergummi/meeting-focus/main/docs/teams-accessibility.md)
- **Google Meet** shows captions as a name in small type followed by sentences in larger type. Old captions leave at the front, so counting name, sentence, name, sentence swaps people. Labels are translated and class names change. This was seen in Meet as a Safari web app, not in a Chrome tab. [meeting-capture, MIT](https://raw.githubusercontent.com/ericboehs/meeting-capture/main/bin/meeting-capture)
- **Teams app** has fixed names for its parts, such as `hangup-button` and `calling-roster-item-*`, and captions as a speaker with a text. A window that is covered or minimized stops changing.
- **Zoom app** shows captions as rows of a speaker and a text. Its parts have fixed names. It must never get `AXEnhancedUserInterface`, because that disturbs the size of its windows.

## Not known

- Whether Meet in a Chrome tab shows who speaks without captions.
- Meet in a Safari tab, Zoom and Teams in a browser, small floating call windows and a Dutch Meet.
- Whether Chrome drops the structure again when the request is taken back.

## What follows from it

1. Save the structure of one real call first, without names and sentences. Everything else depends on it.
2. Use only parts with a fixed role or name. Anything unexpected gives no names.
3. Never count how long a caption stands as speaking time. Only a caption that is new or grew counts.
4. Estimate one delay for the whole meeting and leave out moments with two voices at once.
5. The call alone only suggests. Together with the same suggestion from the voice it may name. It never teaches a voice.

## Not taken over

A separate card on the page, a list of everyone in the call, live names during the call, a browser extension, a bot in the call and faces.
