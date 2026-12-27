# What's New tour and discovery badges

The question this guide answers: what the feature tour shows and what marks a new feature entry.

## In short

- The feature tour dims the dashboard and points a callout at one control per step.
- The menu item "What's new in Skilled Transcriber" starts the latest tour again.
- A neutral `New` badge marks a major feature once until the feature is used.

## The invitation

- The tour is offered after a launch when the marketing version is newer than the last tour.
- It waits until onboarding is complete and the main app can run.
- The invitation offers `Take the tour` and `Skip`.
- Skipping records the offer for that version and shows nothing again.

## Tour steps

- Each step has an eyebrow, a title, a message, an icon and one target control.
- Moving to a step switches the dashboard to the screen that holds its target.
- The overlay dims the page and cuts a hole around the target frame.
- A target with no frame yet gets a centred callout.
- The callout shows the step position, `Skip`, `Back`, `Next` and `Done` on the last step.
- The highlighted control stays clickable, so its own menus still open.
- `Done` returns to Meetings. The close button reads `End walkthrough` in help.
- The tour changes destinations only. It enables no feature and changes no setting.

## Discovery badges

- `NewFeatureBadge` draws one neutral `TranscriberBadge` with the text `New`.
- It uses 11 point medium primary ink on the neutral surface fill at `cornerSmall`.
- It takes no accent, shadow, animation or hit target. The parent control keeps its click.
- It marks Chat, Granola import, Cotypist, live dictation and App Formatting.
- Quill predates the release and takes no New badge.
- The badge leaves after the feature is used and stays dismissed across relaunches.
- Scrolling, rendering and the guided tour do not dismiss it.
- VoiceOver reads the badge as `New feature`.

## Related

- [Onboarding](../onboarding/README.md)
- [Permissions and recovery](./permissions.md)
