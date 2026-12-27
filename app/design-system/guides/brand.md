# Brand

How the visible brand is written and which brand artwork the app ships.

## In short

- Write the visible brand as **Skilled Transcriber**, with the short label **Transcriber**.
- Use the supplied icon, lockups and wordmarks directly.
- Brand values never replace the native UI accent.
- Keep the brand directory beside the HTML when sharing it.

## Visible name

- A display-name change does not change bundle IDs, executables, support folders, database paths, keychain identifiers or sync identity.
- Older configurations continue to use their existing local data.

## Official brand assets

- The cover and brand specimens use the Skilled Transcriber artwork.
- The files live in [assets/brand](../assets/brand/) and [assets.json](../assets/brand/assets.json) describes them.
### The mark

- Every file shows the same wave of four bars. The third bar is the tallest and stands in coral.
- On a square the wave stands a little left of the middle, so that it looks centred.
- [`generate_brand.py`](../scripts/generate_brand.py) draws every file from that one wave. Change the wave there and never in a file.
- The menu bar mark is cut from the app icon.
- Beside the app name the app draws the [Brand mark](../components/atoms/brand-mark/README.md).

### Colour and use

- The animated recording-indicator specimens remain UI behaviour examples.
- The light-blue-on-site-ink lockup uses `#6AA0F4` over `#080E16`.
- The primary transparent lockup uses `#12365B`.
- These brand values do not replace the native app's adaptive UI accent.
- Copy updated official files and their metadata together when refreshing this reference.

## Related

- [Visual language](visual-language.md)
- [Brand assets](../assets/brand/assets.json)
- [Design system front page](../README.md)
