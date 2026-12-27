# Privacy mode

The question this guide answers: what Privacy mode stops and what still leaves this Mac.

## In short

- Privacy mode keeps new activity temporary and saves only meetings and their recordings.
- It is off by default and stays local.
- The control offers `On` and `Off` for the `private_mode` setting.
- Turning it on clears temporary chat state and tells Cotypist the mode changed.

## Where it stands

- On Meetings, the Privacy switch stands at the end of the search row of the list.
- On the activity feed it sits in the gray line under the search row, with the Privacy label.
- The switch uses the shared switch accent. Its label carries an eye-slash symbol.
- In a narrow layout trailing controls move below the origin and app filters.

## What changes

### Saved and paused

- New captured writes are refused as ephemeral content, so temporary activity is not stored.
- Log descriptions drop content while the mode is on.
- Cotypist is paused and its captured text and suggestion work are cancelled.
- No audio goes to Mistral while the mode is on, from the app or the command line.
- A meeting using Mistral continues with a model on this Mac.
- The notice says only meetings and their recordings are saved on this Mac and Cotypist is paused.

### What does not stop

- Switching clears temporary chats.
- History from other devices still syncs.
- Cloud providers still receive the audio and text they are used for, such as OpenAI dictation.
- The tooltip says this on hover and keyboard focus.

## On other pages

- The Sidebar hides the Terminal row and ends a running shell.
- Terminal reads `Privacy mode is on` and offers `Show Privacy switch`.
- Global search keeps nothing new and hides both recent lists.
- Turning privacy mode on while the search panel is open reads the recent lists again at once.
- Skilled Transcriber sends no usage analytics, so there is no separate analytics preference.

## Related

- [Settings](../settings/README.md)
- [Section navigation and search](./navigation.md)
