---
title: "Skilled Transcriber app: App shell, about"
description: "Feature catalog for the app shell category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "app updates"
  - "check for updates"
  - "sparkle updater"
  - "update Skilled Transcriber"
  - "what's new in skilled transcriber"
  - "whats new"
  - "feature walkthrough"
  - "new features tour"
  - "diagnostic incident reports"
  - "diagnostic report"
  - "report a problem"
  - "github issue report"
  - "about screen"
  - "about page"
  - "app version"
  - "app data directory"
  - "credits and acknowledgements"
  - "feature tour"
  - "take the tour"
  - "what's new walkthrough"
  - "replay the feature tour"
  - "walkthrough callout"
---

# Skilled Transcriber app: App shell, about

[All features](feature-catalog.md) · [App updates](#app-updates) · [What's New in Skilled Transcriber](#whats-new-in-skilled-transcriber) · [Diagnostic incident reports](#diagnostic-incident-reports) · [About screen](#about-screen) · [Feature tour](#feature-tour)

---

## App updates

Use this to keep the app current: Sparkle checks for application updates and installs the update you choose. You meet the updater in the application menu, in the menu bar icon menu and on the "About" screen. The sidebar's Settings row carries the "Update" or "Ready" badge when an update is available or ready and opens the Settings page on "About", whose tab shows a dot.

### How it works

- At launch `AppDelegate` reads `SUFeedURL` from its Info.plist.
- When the key is present and not empty, the app creates `SPUStandardUpdaterController` with `SparkleUpdateDelegate` as the updater and user-driver delegate.
- The application menu and the menu bar icon menu offer "Check for Updates…".
- The item is enabled only when `updaterController` exists.
- Choosing it calls `checkForUpdates`, which waits for menu tracking to end through `afterMenuTracking` and then calls `updaterController.checkForUpdates(nil)`.
- `SparkleUpdateDelegate` writes `SparkleUpdateStatus` changes into `sparkleUpdateStatus`.
- The "About" screen shows a banner for the checking, busy, available, downloaded, installing, up to date, failed and disabled states.
- After an install-stage failure the delegate can show the "Update did not finish" alert with "Open Download Page" and "OK".

### Limits

- When no feed is configured, the app leaves the updater unset.
- In this fork the build writes an empty `SUFeedURL`, so the app creates no updater and "Check for Updates…" stays disabled.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/app-delegate.swift` | Code | line 575: SparkleUpdateDelegate reports update states and recovery guidance |
| `native/sources/native-app/controller.swift` | Code | line 8188: checkForUpdates starts the standard Sparkle check after menu tracking |
| `native/sources/native-app/status-bar-controller.swift` | Code | line 195: checkForUpdates adds the status panel update command when an updater exists |
| `native/sources/native-app/about-view.swift` | Code | line 190: versionCard renders the version card and update status |
| `native/sources/native-app/sparkle-update-presentation.swift` | Code | line 9: SparkleUpdatePresentation defers checks and finds updater windows |
| `native/sources/native-app/app-state.swift` | Code | line 144: SparkleUpdateStatus declares the update states |
| `native/tests/transcriber-tests/update-failure-guidance-tests.swift` | Test | Covers failure classification, action routing and delegate status recovery |
| `manual-testing-playbook/app-shell/updates.md` | Playbook | Checks that the update command stays disabled in both menus and the version card shows no update action |

Origin: fork-changed (local-build-settings)

### Related

- [About screen](#about-screen) - Shows the update status banner
- [Application menus](features--app-shell-menu-bar.md#application-menus) - Lists the Check for Updates command

---

## What's New in Skilled Transcriber

Replay the newest feature tour from a menu. The "What's New in Skilled Transcriber" item sits in the application menu and in the menu bar icon menu, which spells it "What's new in Skilled Transcriber" because that panel uses sentence case. It starts the latest feature tour.

### How it works

- `showWhatsNew` takes `FeatureTourCatalog.latest`, calls `beginFeatureTour` with the source set to manual and then calls `markOffered` on the tour store.
- `beginFeatureTour` clears a pending invitation, opens the dashboard, sets `activeFeatureTour` and resets `featureTourStepIndex`.
- The first step is shown right away.
- The tour shows a step at a time and lets the user move through it or skip it.
- Because `showWhatsNew` marks the tour offered, the automatic invitation does not offer the same tour again.

### Limits

- `beginFeatureTour` runs only when the tour has steps and onboarding is finished.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/controller.swift` | Code | line 1820: showWhatsNew starts the latest tour from the menu command |
| `native/sources/native-app/feature-tour.swift` | Code | line 159: FeatureTourCatalog declares the latest tour steps |
| `native/sources/native-app/app-delegate.swift` | Code | line 207: showWhatsNew forwards the application menu command |
| `native/sources/native-app/status-bar-controller.swift` | Code | Adds the menu bar menu item that calls the controller |
| `native/sources/native-app/feature-tour-view.swift` | Code | Renders the tour steps and their controls |
| `native/sources/native-app/app-state.swift` | Code | line 597: activeFeatureTour stores the active tour, and `featureTourStepIndex` on the next line stores its step |
| `native/tests/transcriber-tests/feature-tour-tests.swift` | Test | Covers the tour catalog, presentation policy and store |
| `manual-testing-playbook/app-shell/whats-new.md` | Playbook | Opens the tour from the application menu and moves through it with Next, Back and Skip |

Origin: upstream

### Related

- [Feature tour](#feature-tour) - Walks through the tour steps
- [Application menus](features--app-shell-menu-bar.md#application-menus) - Holds the What's New command

---

## Diagnostic incident reports

Review a failure report before it goes out. The sheet can appear after a diagnostic incident. The "Open report" button on the "Report a problem" row of the "About" screen opens it directly.

### How it works

#### The report sheet

- The sheet shows an anonymized diagnostic summary and can open a prefilled GitHub issue for review.
- The sheet shows "Diagnostic failure detected" for an automatic incident and "Report a problem" for a manual one.
- For an automatic incident it lists "Failure", "Stage", "Model", "Error" and "Meaning" rows.
- The issue body follows in a scroll view.
- The buttons are "Not now" and "Open GitHub issue".

#### How an incident reaches the sheet

- `DiagnosticIncidentReporter` creates a `DiagnosticIncident` in `record`, sends its telemetry and sets `pendingDiagnosticIncident` when automatic prompts are enabled and the incident kind was not prompted that day.
- The dashboard presents `DiagnosticIncidentReportView` as a sheet for that value.
- "Open GitHub issue" calls `openDiagnosticIncidentIssue`, which opens `githubIssueURL` or the fallback URL.
- The "About" screen also has a "Report a problem" action and an "Automatic issue reporting prompts" toggle.

### Limits

- The privacy note says only allowlisted categories and a random incident ID are included.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/diagnostic-incident-report-view.swift` | Code | line 8: DiagnosticIncidentReportView renders the report sheet |
| `native/sources/native-app/diagnostic-incident-reporter.swift` | Code | line 8: DiagnosticIncidentReporter records incidents and queues prompts |
| `native/sources/native-app/diagnostic-incident.swift` | Code | line 129: DiagnosticIncident builds the issue body and URL |
| `native/sources/native-app/dashboard-root-view.swift` | Code | Presents the report view as a sheet |
| `native/sources/native-app/app-state.swift` | Code | line 481: pendingDiagnosticIncident holds the incident shown in the sheet |
| `native/sources/native-app/controller.swift` | Code | line 12607: openDiagnosticIncidentIssue opens the prefilled issue |
| `native/sources/native-app/about-view.swift` | Code | Offers the manual report action and the automatic prompt toggle |
| `native/tests/transcriber-tests/diagnostic-incident-tests.swift` | Test | Covers incident fingerprints, issue body redaction and reporter throttling |
| `manual-testing-playbook/app-shell/diagnostics.md` | Playbook | Opens the manual report sheet from the About screen and tries both buttons |

Origin: upstream

### Related

- [About screen](#about-screen) - Starts a manual report

---

## About screen

One page holds the app name, tagline, version, update guidance, support links, app data folder, app and upstream licenses, a full notices sheet and the credited libraries. It is the "About" tab of the Settings page. Open it from that tab or from the sidebar's Settings row while it carries the "Update" badge, to read the version, to report a problem, to read the licenses and notices or to open the app data folder in Finder.

### How it works

#### App info and updates

- The page opens under the heading "About Skilled Transcriber", in the role of every Settings section, with the tagline under it and one version block.
- The version block names the available and installed versions together, "Version 9.9.9 is available" over "Installed on this Mac · 0.2.0".
- Its Open updater action invokes the existing updater directly.
- With no update news the block reads "Version 0.2.0" over "Installed on this Mac" beside a check, one version and installation line instead of the installed state twice.
- `AboutVersionLogic.block` names each updater state in the block: checking, busy with its message, disabled with its message, failed with "Update check failed" and the updater's error, and up to date, each keeping the installed version line.
- The busy and disabled states keep the Open updater action. The failed state offers the same action as Try again.
- The sidebar Settings row stays on one line beside the compact update badge.
- The badge's accessible name names the action and destination, one of "View available update", "View ready update", "View available model update" or "View ready model update".
- Its action opens About for an app update or Models for a cleanup model update.
- Each group has a gray heading in sentence case at the 11 point semibold of the Settings group headings, held 8 points above its card. The row labels read in sentence case.

#### Support and privacy

- The "Support" group holds the "Support development" row with the "Coffee" and "Source code" buttons beside each other, drawn in the same secondary style as the other row buttons. The group also holds the "Open report" button on the "Report a problem" row.
- "Coffee" opens the maintainer's coffee page.
- "Source code" opens the fork repository.
- "Open report" calls `openManualDiagnosticReport`, which runs `recordManualReport` and sets `pendingDiagnosticIncident` for a manual incident report.
- The same group has the row "Automatic issue reporting prompts" with a toggle bound to `enableAutomaticDiagnosticIssuePrompts` and the help text "Suggest opening a GitHub issue after an app error".
- Switching the toggle calls `setAutomaticDiagnosticIssuePrompts`, which writes the config value.
- Turning it off dismisses a pending prompt that is not a manual report.
- The "Spread the word" group appears only when `completedWordMilestone` returns a milestone for the words already dictated.
- Its "Post on X" and "LinkedIn" buttons call `openContributionSidebarShare`.

#### Data, licenses and acknowledgements

- One group, "Local data and licenses", holds these rows.
- Its "App data" row carries the "Open data folder" button, which reveals the folder from `AppIdentity.supportDirectoryURL` in Finder.
- The same group holds three link rows. Each row is itself the button, with its name, a supporting line and a chevron.
- "App licenses" carries the line "Apache License 2.0 · Based on work by Pranav Hari, MIT", "Third-party notices" carries "Libraries and fonts" and "Model terms" carries "Licenses and usage policies".
- App licenses, Third-party notices and Model terms show their supporting line under the name with a chevron, so a long license line wraps under the name instead of squeezing it.
- "App licenses" sets `noticesFocus` to `.top`, "Third-party notices" to `.thirdParty` and "Model terms" to `.modelTerms`. Each presents the `AboutNoticesView` sheet.
- The sheet opens at the top from "App licenses", at the third-party section from "Third-party notices" and at the model terms from "Model terms".
- `AboutNoticesView` is titled "All notices" and opens with the `noticeIntro` sentence.
- It shows the app's Apache License 2.0 notice and the upstream MIT license text.
- Then the "Third-party notices" section shows one row for every `AboutAcknowledgements.acknowledgements` entry with its name, license, copyright and summary, read by VoiceOver as one stop.
- An entry with a notice carries its text in `bundledNotices` and has a "Show license" button, which opens the text in the sheet under its `noticePath`.
- The sheet reads those texts from `Bundle.module` once when it appears, not while it draws.
- Escape or "Done" closes it.
- Its "Model terms" section lists `AboutAcknowledgements.modelTerms` with an "Open" button for each terms URL.
- The sheet states that downloaded models keep their own terms and names MedASR, Phonon-2.5, Parakeet Redux and LocalVQE.
- The same group ends with the "Acknowledgements" row, which shows the count of credited libraries and models beside a caret.
- The row is a disclosure button and the "Acknowledgements" group is drawn only in the expanded state, so scrolling alone never reveals it: the user clicks the row to expand the group.
- The expanded group lists `AboutAcknowledgements.aboutPageSections()` under the headings "Vendored and adapted source", "Swift packages", "Models" and "Fonts and assets".
- The app and upstream entries are filtered out through `ownSectionIDs`, so the list does not repeat them.
- Swift packages draw as one-line rows with the license on the right. The other entries show a name, a summary and their license and copyright line.
- `AboutAcknowledgements` is the single acknowledgements source and keeps one `packageIdentity` per `Package.resolved` pin.

### Limits

- The page holds no install control of its own.
- The page prints no folder path.
- The app sends no network analytics and the Privacy group is gone.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/about-view.swift` | Code | line 8: AboutView builds the groups, rows and buttons of the "About" page |
| `native/sources/native-app/about-acknowledgements.swift` | Code | line 131: AboutAcknowledgements holds the app and upstream licenses, acknowledgements, model terms and notice text loader |
| `native/sources/native-app/about-acknowledgements.swift` | Code | line 1012: AboutNoticesView builds the full notices and model terms sheet |
| `native/sources/native-app/dashboard-root-view.swift` | Code | Shows the page for the sidebar item and passes the callbacks |
| `native/sources/native-app/controller.swift` | Code | `openManualDiagnosticReport` and `setAutomaticDiagnosticIssuePrompts` change the report state and the config |
| `native/sources/native-app/diagnostic-incident-reporter.swift` | Code | `recordManualReport` builds the manual incident and stores it on the app state |
| `native/sources/native-app/contribution-milestone-prompt.swift` | Code | `completedWordMilestone` decides whether the share group appears |
| `native/sources/native-app/app-identity.swift` | Code | `supportDirectoryURL` supplies the folder the "Open data folder" button reveals |
| `native/tests/transcriber-tests/update-failure-guidance-tests.swift` | Test | Reads the About view source and expects the menu bar guidance text and no in-app install controls |
| `native/tests/transcriber-tests/branding-tests.swift` | Test | Checks the visible Skilled Transcriber copy and the upstream credit |
| `native/tests/transcriber-tests/about-tagline-tests.swift` | Test | Pins the About tagline to the picked public tagline and the page header subtitle |
| `native/tests/transcriber-tests/about-acknowledgements-tests.swift` | Test | Checks the acknowledgements model against `Package.resolved` and bundled license files, the model terms entry points and the About notices sheet wiring |
| `manual-testing-playbook/app-shell/about-screen.md` | Playbook | Reads the version card, opens the report and notices sheets and reveals the app data folder in Finder |

Origin: upstream

### Related

- [Diagnostic incident reports](#diagnostic-incident-reports) - Sends a diagnostic incident report

---

## Feature tour

Take a guided walk through the newest screens: the tour dims the dashboard, points a callout at one control per step and walks you through the steps of the latest tour. You meet it as an invitation after an app launch, or start it again from the menu bar item "What's new in Skilled Transcriber". Each step moves the dashboard to the screen that holds the described control.

### How it works

#### The invitation

- At launch the controller asks `FeatureTourStore.automaticTour` for a tour.
- The store compares `AppIdentity.marketingVersion` with `FeatureTourCatalog.latest` through `FeatureTourPresentationPolicy.shouldPresentAutomatically`.
- It keeps its version markers under the keys `featureTour.lastLaunchedVersion` and `featureTour.lastPresentedVersion`.
- When the offer stands, the controller sets `pendingFeatureTourInvitation` and the dashboard shows `FeatureTourInvitationView` with the buttons "Take the tour" and "Skip".

#### The steps

- `acceptFeatureTourInvitation` starts the tour at the first step and calls `navigateToFeatureTourStep`, which switches the dashboard to the route of the step target: a settings pane, a tab or a Models category.
- Each `FeatureTourStep` carries an eyebrow text, a title, a message, an icon and an optional target.
- `FeatureTourOverlay` dims the page, cuts a hole around the target frame reported by `FeatureTourTargetPreferenceKey` and places the callout with `FeatureTourCalloutLayout.position`.

#### Moving through the tour

- The callout shows the step position, a "Skip" button, a "Back" button from the second step onward and a "Next" button that becomes "Done" on the last step.
- "Back" and "Next" run `showPreviousFeatureTourStep` and `showNextFeatureTourStep`.
- "Done" runs `completeFeatureTour`, which returns the user to Meetings.
- The close button, whose help text reads "End walkthrough", runs `dismissFeatureTour`.
- The menu bar item "What's new in Skilled Transcriber" calls `showWhatsNew`, starts the same tour and marks it as offered with `markOffered`.
- The overlay leaves the highlighted control clickable, so native popup menus inside the spotlight still open.

### Limits

- The offer is skipped until onboarding is complete and while `canRunMainApp` is false.
- A target that has no frame yet gets the centered callout.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/feature-tour-view.swift` | Code | line 349: FeatureTourOverlay dims the page and places the step callout |
| `native/sources/native-app/feature-tour.swift` | Code | Declares `FeatureTour`, `FeatureTourStep`, `FeatureTourTarget`, the catalog and the presentation policy |
| `native/sources/native-app/dashboard-root-view.swift` | Code | Hosts the invitation and the overlay above the dashboard content |
| `native/sources/native-app/controller.swift` | Code | Offers, starts, advances and ends the tour |
| `native/sources/native-app/app-state.swift` | Code | Declares the tour state on `AppState` |
| `native/sources/native-app/status-bar-controller.swift` | Code | Adds the menu bar item that replays the tour |
| `native/tests/transcriber-tests/feature-tour-tests.swift` | Test | Exercises `FeatureTourCatalog`, `FeatureTourCalloutLayout`, `FeatureTourHitRegions` and `FeatureTourPresentationPolicy` |
| `manual-testing-playbook/app-shell/feature-tour.md` | Playbook | Starts the tour from the menu bar, counts the steps and ends it with Skip and the close button |

Origin: upstream

### Related

- [What's New in Skilled Transcriber](#whats-new-in-skilled-transcriber) - Starts the same tour from the menu
- [Sidebar navigation](features--app-shell-sidebar.md#sidebar-navigation) - The dashboard sidebar
