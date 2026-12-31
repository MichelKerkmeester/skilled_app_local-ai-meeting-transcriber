# Google Calendar review

A review of the whole path from sign-in to undo, made on 30 December 2026 by reading the code against Google's documents. The repairs are built, and the calendar suites passed with invented accounts. Nothing here has touched a real Google account yet.

The app also needs a Google sign-in key of the person's own in `~/.config/transcriber/google-oauth.json`. Without it no direct connection is possible, and events reach Google only through the calendar of the Mac, without guests, meeting links or answers.

## Findings

Seven P0, six P1 and three P2. Lines refer to the revised files under `app/native/sources/native-app`. REPAIRED means changed in source with a regression check added.

### P0. Data or mail

1. **Wrong Google account. REPAIRED.** `controller.swift:19512`, `google-calendar-auth-manager.swift:87`, `calendar-mac-writer.swift:300`. One token slot served every Google row. A browser choice replaced it before discovery. A calendar nickname could even supply the account address. The candidate must now return the expected primary calendar ID before storage. Reads check the list owner. The page checks the bound token and local consent again for undo. See `googleGrant` and `firstPageRefresh`. This preserves one Google session. Separate Google vault entries would be a feature.
2. **Concurrent change or undo. REPAIRED.** `calendar-writer.swift:244,603`, `calendar-write-google.swift:163,221,243,263`, `calendar-write-http.swift:48`. There was a gap between GET and mutation. Undo of create compared only title and time. Someone could add guests and lose the event. The page carries the event tag, checks the read version and sends If-Match with available tags. A 412 stops the write. See `conditionalWrites`. [Google version checks](https://developers.google.com/workspace/calendar/api/guides/version-resources)
3. **Lost rooms and unapproved recipients. REPAIRED.** `google-calendar-client.swift:787`, `calendar-client.swift:221`, `calendar-write-google.swift:115`, `calendar-writer.swift:244`. The reader hid rooms. Replacing the attendees array dropped them. A series master could also have guests absent from the chosen exception. Rooms now count for confirmation and survive list edits. Organizer edits refuse incomplete or differing guest lists. See `keepRoom` and `seriesGuests`. [Google PATCH rules](https://developers.google.com/workspace/calendar/api/v3/reference/events/patch)
4. **Private copy on the wrong calendar. REPAIRED.** `calendar-commit-gate.swift:178,583`, `calendar-write-types.swift:75`. Duplicate could send notes straight to the default calendar when the source was unavailable. The existing form now asks for a destination then. Copies omit guests and retain explicit privacy on connected calendars. See `copyDestination` and `copyProposal`.
5. **Two inserts from one gesture. REPAIRED.** `calendar-commit-gate.swift:125`. Each press generated a new UUID. Both went into the queue. Equivalent pending proposals now coalesce. A later drag cannot displace an active write. See `duplicatePress` and the existing queue tests.
6. **Undo could delete another event. REPAIRED.** `calendar-write-google.swift:175,190`, `calendar-writer.swift:264`. A 409 or a retry lookup accepted any event found under the proposed ID. The writer now compares the requested fields and guest list before recording a recovered insert. See `collision` and `createOnce`. [Google insert](https://developers.google.com/workspace/calendar/api/v3/reference/events/insert)
7. **Restore could mail twice. REPAIRED.** `calendar-write-google.swift:227`. Undo always sent confirmed, including after a lost restore response or another person's restore. It now requires a cancelled entry, checks its current tag and sends the prior status. A live entry stops another send. See `restoredElsewhere`. Google describes retained details but gives no guarantee for that restore call. [Event status](https://developers.google.com/workspace/calendar/api/v3/reference/events)

### P1. Blocks or misleads the owner

1. **Calendar discovery. REPAIRED, approved by the owner.** `google-calendar-auth-manager.swift:40-48`, `google-calendar-client.swift:505`, `controller.swift:19607,19752`. Both reads start at CalendarList.list. Neither calendar.events.readonly nor calendar.events authorizes it. A clean grant would answer 403. Both sign-ins now also ask for `https://www.googleapis.com/auth/calendar.calendarlist.readonly`, which only shows the list. See `writeScopesStayOffWithoutConsent`. [Allowed list scopes](https://developers.google.com/workspace/calendar/api/v3/reference/calendarList/list)
2. **Editing was local only. REPAIRED.** `calendar-screen-panel-view.swift:704`, `settings-view.swift:4463`, `controller.swift:19483`, `google-calendar-auth-manager.swift:74-107,144`. Both buttons set a Boolean after read sign-in. Installed apps cannot rely on incremental authorization. The editing action now runs a new consent flow with both event scopes. Denial, a missing grant or only read access cannot enable editing. The redirect matches the IPv4 listener. PKCE and state use checked randomness. The exchange uses form encoding. See `googleGrant`. [Desktop OAuth](https://developers.google.com/identity/protocols/oauth2/native-app)
3. **401 and quota handling. REPAIRED.** `google-calendar-auth-manager.swift:114,341`, `google-calendar-client.swift:149,359,453,532`, `calendar-write-http.swift:17-49`. A first-page 401 could leave the old loop at its nil page token. Writes ignored forced refresh. Both now retry once with refresh. Explicit scope loss blocks editing. Revocation needs reconnection. Rate-limit 403 and 429 get two bounded waits with jitter. Other 403s stay refusals. See `firstPageRefresh` and `quota`. [Google errors](https://developers.google.com/workspace/calendar/api/guides/errors)
4. **Wrong series time. REPAIRED.** `calendar-writer.swift:312`, `calendar-write-google.swift:360`. A spring move by one day could shift the winter master by 23 hours. Series moves now use calendar components in the series zone. All-day cuts use the instant just before midnight. See `seriesClock`.
5. **Stale or incomplete page. REPAIRED.** `google-calendar-client.swift:290,302,432`, `calendar-monitor.swift:396`, `calendar-range-query.swift:47,73`, `calendar-screen.swift:153`, `calendar-screen-commit.swift:101`. Later pages lost the original query. Delta pages lost expansion settings. Mac-first merging could mask the Google writer or show an old time beside the new one. Queries retain their parameters. Matching external IDs prefer Google and distinguish original starts. Account changes reload the page. All-day changes reach the gate. See `googleRangeQuery` and `delayedCopy`. [Google sync](https://developers.google.com/workspace/calendar/api/guides/sync)
6. **False retry success. REPAIRED.** `calendar-writer.swift:362,666-712`. The comparison ignored conference data and optional flags. A failed link-only PATCH appeared complete. Optional guest undo could do nothing. Retry checks the conference request ID and compares optional flags. See `retryLink`, `optionalRetry` and `optionalGuest`.

### P2. Smaller issues and limits

1. **Series folder. REPAIRED.** `calendar-commit-gate.swift:769`. A master reply lacks recurringEventId. Choosing a folder while editing all events could store it under a single event. The unchanged series now keeps the master ID. See `seriesFolder`.
2. **Split stays off. ADVICE.** `calendar-writer.swift:77,413`, `calendar-write-google.swift:280,294`. This and following is disabled on Google. The experimental path trims first, then inserts. It can stop halfway. The continuation selects fields and does not preserve exceptions, room metadata, attachments, colour or extended properties in full. Keep the existing guard. A reliable migration needs separate work. [Recurring events](https://developers.google.com/workspace/calendar/api/guides/recurringevents)
3. **Project and browser setup. NEEDS THE OWNER.** `google-calendar-auth-manager.swift:40,160,341`, `google-calendar-credentials.swift:17`. The bundled flag cannot prove verification or test-user eligibility. Check the Desktop client, enabled Calendar API, browser account, port 1456 and project audience. An external Testing project with Calendar scopes issues seven-day refresh tokens. Reconnect after expiry or revocation. A blocked or unverified client needs project review. [Google token lifetime](https://developers.google.com/identity/protocols/oauth2#expiration)

## What held up in the source

- Calendar accessRole writer and owner qualify. Reader and freeBusyReader do not. Organizer edits and invitation answers follow separate paths. The gate asks before deletes, guest changes and replies. Cancel drops the proposal. A mailed undo asks again. Mail already delivered cannot be recalled.
- The page uses PATCH for changes. Title, notes, location, times, reminders and visibility are sent only when changed. Omitted attachments, colour, extended properties and conference fields stay on the event. Retained guest entries carry their answers. RSVP patches only self with attendeesOmitted. The older popover client is separate.
- Inserts use a lowercase UUID without hyphens. The same attempt reuses it and the Meet request ID. Insert and link edits use conferenceDataVersion 1. Link creation is asynchronous. All page mutations name sendUpdates explicitly. Google warns that none can impair delivery to external calendars. It cannot prove silence outside the app. [Google insert options](https://developers.google.com/workspace/calendar/api/v3/reference/events/insert)
- Timed edits carry instants and retain the event zone. The form accepts a next-day end. All-day ends are exclusive. A move in the hour grid preserves elapsed duration. A single occurrence uses its own ID. The folder key retains originalStartTime. All uses the master ID. Folder follow retains the old choice for a move back.
- The gate reloads after writes and undo. A 410 invalidates the affected sync token and permits one full read. A new page range reads independently. The controller creates fresh Google clients, so successive controller reads generally start without a token.
- Undo removes a creation or copy, reverses fields for edit, drag and resize, moves back after a calendar transfer, restores a cancellation or deletion, and returns an RSVP to its earlier answer. The journal lives in memory. An ETag change can conservatively block an earlier undo, including after another undo. A timeout followed by a changed draft or restart is a new operation. Check Google first.

## First real try

Run it with the owner beside it, once the key is in place. Use an empty personal test calendar with no sharing, guests, rooms, Meet link or repeat. Show all events in the app. Use the same time zone in both windows. After each action wait for the app reload and refresh Google Calendar in the browser.

**Stop at the first discrepancy.** Check the account and calendar in Google. Search for the test title before retrying. Do not press Save again after a timeout. Record the step and error without credentials. If cleanup is needed, remove only the known guest-free test entries in Google. If guests appear, leave the event alone.

| Step | App | Google Calendar |
|---|---|---|
| 1 | Connect for reading. Check the account and view-only state. | The same calendar is listed and empty. |
| 2 | Choose Allow editing. Grant access. Check the intended calendar is writable. | Still empty under the same account. |
| 3 | Save Cedar Trial tomorrow at 10:00 to 10:30. Choose a test folder. One block appears. | Exactly one Cedar Trial at those times, with no guests. |
| 4 | Rename to Cedar Trial Two. Check the folder. | One renamed event with unchanged times. |
| 5 | Drag it to 11:00. Wait for reload. | One event from 11:00 to 11:30. No event at 10:00. |
| 6 | Extend it to noon. | One event from 11:00 to noon. |
| 7 | Undo once. | The end returns to 11:30, as in the app. |
| 8 | Duplicate and check two blocks. Undo the copy. One remains. | Two entries before undo. Only the original remains after undo. |
| 9 | Delete event and confirm. Check it disappears. Undo once. Check time and folder. | Absent after deletion. Restored once at 11:00 to 11:30 after undo. |
| 10 | Delete the restored test event. Leave the day and return. It stays empty. | No active Cedar Trial remains. |

Only a real grant proves the browser return, project policy, scopes and refresh. Only the live service can confirm restore fidelity, server version behavior, Meet completion and Mac identifier matching or sync lag. This trial proves no guest delivery, invitation behavior or series split. Those need separate controlled trials with the owner's approval.
