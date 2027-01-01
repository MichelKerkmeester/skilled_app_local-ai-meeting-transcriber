---
title: "Skilled Transcriber app: MEETINGS LIBRARY"
description: "Feature catalog for the MEETINGS LIBRARY category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "people page"
  - "stored voices"
  - "voice memory page"
  - "people sidebar destination"
---

# Skilled Transcriber app: MEETINGS LIBRARY

## People page

The People screen lists the voices this Mac remembers as a table with a contact bar over 30 days per person and opens one person in a panel with a card, typed details, a timeline and their voice. A name and an email edit in place on the row and Space plays the voice.

The People screen lists the voices this Mac remembers as a table with a contact bar per person and opens one person in a panel beside the table. The panel shows a card with the email address and its source, the talk time share and the time together in the last 30 days, the open tasks of that person, the newest meetings and a note about the person. A details tab holds the words typed about the person in the groups Work and Personal and Contact. A timeline lists every meeting of the person and a voice tab lists every stored sample. A name and an email still edit in place on the row and Space still plays the voice.

A user opens it from the "People" item in the sidebar. The default order puts that item directly after "Templates" and directly before "Dictionary" in the Library section. "Chat" sits in the App section.

### How It Works

#### The sidebar item

The sidebar row reads "People" and uses the `person.text.rectangle` symbol. `SidebarLayout` restores the saved layout, drops duplicates and puts a destination that the layout does not name at the end of Menu. Dragging the row or choosing "Move up", "Move down" and "Reset sidebar" writes the saved layout.

#### The search bar and the scope

The screen opens with the page bar: "Search people or emails…" on the left and the scope chip on the right. The chip reads "Everyone" and offers "Everyone", "Named voices" and "Unnamed voices". There is no sort chip. A click on a column heading sorts the table and a second click turns the order. Typing keeps the rows whose words hold every word of the search, a person by name or email address or typed job title or company and an unnamed voice by its speaker label or its meeting title, and tints the match in the name. No other detail matches here, and the global search matches no detail at all. A search or a scope with no rows keeps the header and shows "No matching people" under it. When the window is too narrow for the field and the chip on one line, the chip takes a second line under the field.

#### The table

The header reads "Name", "Email", "Source", "Contact · 30 days", "Meetings", "Last met" and "Voice". A name or an email sorts from A, a count or a date from the top, as Finder sorts names up and dates down. Names compare without case or accents, an empty email sorts last both ways, and a tie falls back to the name. The sort is kept for the next visit, as the zoom level is. A new install sorts by "Last met" with the newest first, and a sort a person chose before stays.

Two groups follow, each opened by a plain heading line with its title and count and a hairline under it. "Needs a name" comes first and, while the hint fits, carries the words "Play a sample to identify the speaker", because a voice nobody named is the one thing to do here, and the sort never moves it. Its rows show a dashed circle with a question mark, the speaker label over the meeting the voice was heard in, "1" under Meetings, the day it was heard under Last met and a play button for its own sample. Clicking the row or pressing Return opens that meeting, where the label is named. The group keeps the 20 most recent voices, and when more exist a line under them reads "Showing the 20 most recent unnamed voices." "People" follows, one two-line row per person with a confirmed voice, in the chosen sort.

A person's row shows the initials in a 24 point circle, the name in semibold with the typed job title and company under it when either stands and a lock beside a name that Contacts owns, the email address or "No email", where the address came from ("Contacts", "Calendar", "Manual" or "Local"), a contact bar, the number of meetings the person took part in right-aligned, the day last met ("Today" or a date such as "09.12.2026") and the voice: a play button and the count, such as "3 samples". A person with a typed detail or a hand-set address stays listed with no voice sample and reads "No voice yet". The contact bar is the share of the meetings of the last 30 days that included the person. Hover or keyboard focus on the bar reads "n of N meetings in the last 30 days", where N is every meeting of the last 30 days. While the contact column shows, a line under the table says the same with its total. While there was no meeting in the last 30 days there is no contact column and no line. When the column gives way the line goes with it. A meeting counts once for a person, whether the person was a participant, a named speaker or a confirmed voice in it, and a deleted meeting never counts. Last met reads the newest of those same meetings. The Meetings and Last met columns right-align and the Meetings and Voice columns keep fixed widths, so the counts line up down the table.

Clicking anywhere on a person's row or pressing Return opens the panel for that person beside the table. Choosing another row while the panel is open shows that person and keeps the chosen tab. Return on the row the panel already shows, Escape, or the close button in the panel head closes it. Escape closes the panel before it clears a search. While the panel is open the table hides the Email column, since the panel shows the address. The Voice column stands beside the panel, and the other columns fold before it. When less than 400 points of the page would be left beside the panel, the panel covers the page and closing it brings the table back on the same row.

The search row runs from the table's left text edge to the same inset at the right, at every width and with the panel open or closed. The table fills the width below it, and past 1240 points the Name, Email and Source columns share the spare room by the width their words need.

In a narrow window the columns give way in turn: the contact bar first, then Source, Email, Last met and Meetings, so the name and the voice stay at every width, at 200 percent zoom as at the 520 point minimum window. The Meetings column also leaves whenever the Name column is narrower than an unnamed voice's meeting title, at any width. Where the address has no room, Source and Contact come back into the room it leaves. The column headings stay in place while the rows scroll under them, and a table the window cuts ends on a whole row over "More below". A search or scope that finds nothing, a failed read and the empty page show the shared empty state with its leading actions.

#### The panel

The panel head shows the face at 36 points, the name in the large title step the Dictionary word stands in and a close button. Under the name stands the typed job title and company when either was typed, beside the count of meetings. Under it stand the tabs Card, Details, Timeline and Voice, with Card chosen when the panel opens. At the foot stands one button, Edit, which starts a rename, or says where to change a name that Contacts owns. On the Details tab the foot belongs to that tab: at rest its Edit stands in the foot line of the content, and while it is edited the foot holds Cancel and Save. A read that fails keeps what the panel shows and offers "Try again".

Card shows the email address with "From" and its source, then two figures side by side. Talk time is the person's share of the measured speaking seconds in the meetings of the last 30 days, as a percent, and a dash while no voice was measured there. Together, 30 days is the recorded length of those meetings. Under them, "Open with <first name>" lists the unticked tasks of meeting notes whose owner is this person, each with its due date when it has one. The owner is the whole name, or the first name alone while no other person on the page has that first name. Ticking a task marks it done in those notes, with the same write the meeting page uses, and a line that changed in the meantime stays unticked. Then "Recent meetings" lists the newest three meetings with their date and time, and a click opens one.

Timeline lists every meeting of the person, newest first, each with its day and time in one value such as "13.11.2026 16:45", its title and one line. The line is the count of the person's open tasks in that meeting, such as "Two tasks still open", else its first decision, else nothing. No model writes that line. A click opens the meeting. The list is lazy and reads twenty meetings at a time as it scrolls.

Voice lists every stored sample of the person with its meeting title, its date and its length, a play button and a delete button, then "Forget voice…". Play and delete keep their write and their confirmation from the row and the Actions panel. A recording that is not kept cannot play and says so. A person with no sample reads "No voice yet". Forgetting the voice of the open person clears the selection, and a person with typed details stays listed and open without a voice.

#### Details and note

The Details tab shows three groups. Work holds Job title, Company, Department and Works with you since. Personal holds Location, Age, Gender, Pronouns and Languages. Contact holds Email, Phone and the own fields, with "Add field" at its head. An empty field reads "Add" and opens the form on that field. The age reads from a birthday as the worked out age with its date, such as "38 · 14.03.1988", or as a typed number with the year it was typed. An untouched typed age keeps that year when another field changes. The location reads with its local time only when a time zone was picked beside it in the form. Under the groups stands "Stored like your meetings, so a program that runs as you, such as an agent in the Terminal page, can read it." The foot reads "Only on this Mac. You fill this in, the app never guesses it." beside Edit and stays in sight while the groups scroll. When the details tables could not be created because their backup failed, the tab says the details are unavailable and the next launch tries again.

Pressing a row opens that row alone in place, with the rest of the tab as it reads. Edit at the head turns the three groups into the plain form, with the fields in the same places and the words standing directly in their rows. Each input wears the shared field look, so the focus ring and the red edge of a refused value stand on the input alone, with the reason under it, and the label beside it stays quiet. One press on a row puts the cursor in its field at the end of the words, and an empty open field names itself as its hint. Works with you since and Languages open their menus at once. Return saves an opened row, or closes it when nothing changed. Escape and Cancel give the keyboard back to the row, and Return or Space on a row opens it. Add field puts the cursor in the name, and Return goes on to the value. Text fields take free words. Department also offers the departments already typed. Since is chosen as a month and a year. Gender offers Woman, Man, Non-binary and Not set, and typed words stand too. Pronouns offer she/her, he/him, they/them and Not set, and typed words stand too. Languages are chosen from the language names of the system with several allowed. Beside Location an optional time zone can be picked. The age field takes a typed number or a birthday, with a calendar beside it. A birthday in the future and a number above 130 are refused under the field. Words typed while Save runs stay open over the saved words, and a second Save while it runs is ignored. A refused save keeps its typed words and its reason, also after another page is visited. Command-Return or Save writes every field in one transaction, and Escape or Cancel writes nothing. Save and Cancel stand once, at the head while the whole form is open or under the one opened row, and the action bar holds none beside the panel. Focus returns to Edit after Save or Cancel. Own fields carry labels the person chose, and a field without a label is not saved.

The note stands on Card under Recent meetings. A click on it, or its Edit action, opens several lines for editing, and Save keeps the words. The field closes once the store has them. A refused save keeps the typed words and shows the reason under the field, and a look at another tab keeps them too.

A changed Details form or note is never lost in silence. Choosing another person, with a click or the arrow keys, or closing the panel shows "Leave this draft?" above the panel tabs with "Keep editing" and "Discard changes". Escape and Return answer it with Keep editing. Leaving the page keeps the changed words with their person, and the next visit opens that person with them. Nothing is stored without Save. An empty note reads "Add a note". Only typed input writes a detail or a note. No model, contact import or calendar sync fills a field.

Details are stored like your meetings, so a program that runs as you, such as an agent in the Terminal page, can read it. They never go into a model request, a chat tool, a summary prompt, a command line answer, a connector answer, an export, the global search index, a log line or a CloudKit record. Summaries keep receiving names alone. Details save while private mode is on, because a person types them on purpose. Before the tables are first created on a library that already holds people, a dated copy of the database is made in "Skilled Transcriber Backups".

#### Editing an email

A double click on the email puts the caret in it, as "Edit email" in the Actions panel or a right click does, with "name@example.org" as the placeholder when there is none. Return saves the address, Tab and Shift-Tab move between the name and email fields, and Escape puts the stored address back. An empty field clears the hand-set address. A malformed address keeps the field open and shows "Enter a full address like name@example.org." under the row, and moving to another field brings the caret back to it. A refused address comes back with its text and reason after another page is visited. Only Escape or Cancel puts the stored address back. A hand-set address is kept as the person's own identifier, wins over the calendar address and shows first on the row with the "Manual" source, and calendar sync never replaces it or renames the person through it. While an address is typed its field stands in the Email column or on a line under the name when that column has no room. It is the same field in both places, so the caret stays when a zoom, the window or a longer address moves it.

#### Editing a name

A double click on the name puts the caret in it, as Command R and the panel's Edit button do. Return no longer renames. It opens the panel. The name at rest is plain text. While it is edited it stands in the shared field well with the caret. Return saves and gives the keyboard back to the row, and so does leaving the name by a click elsewhere, unless the name is refused. A refused name keeps its text, the caret and the reason under the field, and comes back with them after another page is visited. Escape puts the stored name back first and leaves the field on a second press. Tab and Shift-Tab move to the next or the previous name or email the table can edit, skipping names Contacts owns. The bar reads "Save" while a name is being edited. Speaker names in every meeting follow the new name, and the bar says "Renamed to" with the name. A name that is empty is refused with "A name can't be empty", and a name another person already has with "Someone else already has that name. Choose another name." A name that Contacts owns shows a lock and no field. A double click, Rename or Edit says that the name comes from Contacts and is changed there.

#### Keys and playing

The first row is selected when the screen opens. Up and down move the selection. Space plays the selected row's voice and stops it on a second press, as Quick Look previews a file, while the search field is empty, so a name with a space can still be typed into a search. A person plays the newest stored sample, an unnamed voice its own. A refusal leaves a note in the bar, such as "No kept recording is known to hold this sample, so it cannot play." Return opens or closes the panel of a person and opens the meeting of an unnamed voice. Command R renames. Command J asks. Command K opens Actions. Tab reaches the tabs of the panel, the task ticks and the sample buttons from the keyboard. The Timeline tab and "Open a meeting" hold every meeting of the person.

#### Until the first read, empty and failed states

Until the first read finishes, the screen shows a small progress indicator. A finished read with no voices shows "No people yet" above "Name a speaker in a meeting to keep a voice sample on this Mac." and the line "An agent can name speakers too, with transcriber-cli speakers assign.". When "Remember voices" is off it shows "Voice memory is off" above "Turn on Remember voices in Settings, under Meetings, to keep voice samples." A first read that fails shows "Voices could not be loaded." in the place of the table. A later read that fails keeps the table on screen and pins that note at the bottom of the screen. While the screen is shown, a name or a voice changed elsewhere, at a meeting's stop, in a meeting view or in a review, reloads the table and, while a person is open, the panel.

#### The action bar and the panel

The action bar heads the page, above the search bar, and reads "People" with the totals beside it, such as "6 people · 1 unnamed". On the right it shows the primary action with Return, "Open card" for a person and "Name voice" for an unnamed voice, then "Ask" with Command J and "Actions" with Command K. With a person open in the panel, the primary action leaves, since the panel is open, and Ask reads "Ask about <first name>". Ask then opens a new chat that may read only the meetings of that person. No other data goes with the request, and words already typed into an unsent chat stay in the composer. While a name or an email holds the caret the bar carries the shared edit session, as before, with one "Cancel" with Escape and one "Save" with Command S, and a malformed email adds "1 error" to the bar. While the Details form is open the bar holds no Save or Cancel, since the panel carries them once. Command-S and Command-Return still save the form, and Escape still cancels it.

Command K opens the action panel. For a person it lists "Open card" or "Close card" with Return, "Ask about <first name>", "Rename" (Command R), "Edit email", "Play sample" (Space) and, with more than one sample, "Play a sample…" with every sample, "Merge with" (Command Shift M), "Open a meeting", "Delete a sample" and "Forget voice…" (Control X), the last two in coral. For an unnamed voice it lists "Name voice" with Return and "Play sample". Under them, for the screen, come "Ask about meetings" (Command J), "Review older meetings…", "Voice settings and calibration…" and "Forget all voices…". A right click on a row offers the same row actions. The keys are checked against the app menu, so none takes a key a menu item owns.

"Merge with" lists the people who share a contact or an email address with the selected person and merges the two after the same "Merge these people?" confirmation as the people directory, keeping the name chosen there. The confirmation names each typed detail that the chosen person would not carry over, including a place and its time zone when both conflict. A place and its time zone move as one pair. When the kept person has neither, the merge fills both present values from the other person. When the kept person already has either half, the merge copies neither half from the other person. A merge keeps every value of the person that stays, fills its empty fields from the other person, adds own fields whose label it lacks and keeps both notes. The other person keeps its own row and details, and undo takes back a filled value only while it still stands unchanged, both halves of the place pair included. The kept person is then selected. It is dimmed when nobody shares one.

#### Voice settings and calibration

"Voice settings and calibration…" opens a sheet with what the screen drew below its lists before it became a list. "Speaker names" names the switches "Remember voices", "Name speakers automatically" and "Show live speaker names", which live in Settings only, and its "Open Settings" button closes the sheet and opens Settings at Meetings. Then follow "Older meetings" with "Review older meetings" and, after a finished review, "Undo last review"; "Calibration" with the threshold table; and "Voice data" with "Forget all voices". "Done" closes it. "Review…" closes this sheet first and opens the review sheet once it has gone, so two sheets never swap in place. A failed "Forget all voices" leaves the selected person, the sample list and the calibration table as they were and adds "Voices could not be forgotten.".

#### Library page review

The table holds the editing, sorting and playing with the contact bar of the last 30 days. The panel shows one person with card, timeline and voice, so how often, when and about what a person was met is answered without opening meeting after meeting.

An empty People page shows the shared borderless `TranscriberEmptyState` with "No people yet" and "Name a speaker in a meeting to keep a voice sample on this Mac.". Its action group holds an "Import audio" button from `TranscriberCreationActions` and, when a transcript still holds a generic speaker label with no applied name, a "Review unnamed speakers" button that opens that meeting. The scope chip, the search field and the outlined icon tile stay hidden while the collection is truly empty, command syntax stays in help, the local voice sample note is explained where a speaker is named and the action bar reads "People" with the Start meeting primary action and its Command-N key cap beside Ask and Actions.

The Meetings column also leaves whenever the Name column is narrower than an unnamed voice's meeting title, at any width.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/people-view.swift` | Handler | line 82: PeopleView draws the page bar with its scope, the table, the panel beside or over it and the dialogs, and publishes the action bar |
| `native/sources/native-app/people-view.swift` | Handler | line 839: tableColumn draws the header, the pinned and the named groups, the rows and the footnote under them |
| `native/sources/native-app/people-view.swift` | Handler | line 1158: submitEdit saves an edited name through the store or says why it cannot |
| `native/sources/native-app/people-view.swift` | Handler | line 1470: play plays or stops the selected row's voice on Space or its play button |
| `native/sources/native-app/people-view.swift` | Handler | line 312: content lays the table and the panel side by side, or the panel over the page |
| `native/sources/native-app/people-view.swift` | Handler | line 1606: itemActions lists the panel actions of a person or an unnamed voice, which a right click offers too |
| `native/sources/native-app/people-view.swift` | Handler | line 1860: settingsSheet holds the row that opens the switches in Settings, the review, the calibration and the voice data |
| `native/sources/native-app/people-view.swift` | Handler | line 1970: lastReviewRow draws "Undo last review" once a review finished and shows the caption of an undo that failed |
| `native/tests/transcriber-tests/design-review-experimental-tests.swift` | Automated test | line 16: DesignReviewExperimentalTests covers the empty People starting points, unnamed meeting route, hidden chips and keyboard focus contract |
| `native/sources/native-app/people-table-layout.swift` | Shared | line 60: PeopleTable holds the columns and the order they give way in, the sort, the cell words and the keys |
| `native/sources/native-app/people-table-layout.swift` | Shared | line 688: PeopleTableWidthMemory keeps the measured cells of the table between the steps of a window resize, keyed by the rows, the open edit, the day, the zoom and the font, so a step that changes none of them only shares the new width out |
| `native/sources/native-app/people-table-layout.swift` | Shared | line 30: PeopleSort is the column and direction, kept per page in the user defaults |
| `native/sources/native-app/people-table.swift` | Handler | line 121: PeopleTableRow draws a person's row with its face, the name at rest or in its field, and every field |
| `native/sources/native-app/people-table.swift` | Handler | line 397: PeopleVoiceCell draws the play button and the sample count, with no bars |
| `native/sources/native-app/people-table.swift` | Handler | line 430: PeopleVoiceTableRow draws an unnamed voice pinned above the people |
| `native/sources/native-app/person-card-view.swift` | Handler | line 100: PersonPanelLogic reads the card facts, the open tasks, the timeline in pages and the tick write of one person |
| `native/sources/native-app/person-card-view.swift` | Handler | line 454: PersonPanelView draws the panel head, the tabs and the Card, Timeline and Voice content |
| `native/sources/native-app/person-details-view.swift` | Handler | line 352: PersonDetailsView draws the Details tab at rest and in its plain edit form, with the shared menus and calendar |
| `native/sources/native-app/person-details-view.swift` | Handler | line 92: PersonDetailsDraft holds the words of the open form and the reasons a save was refused |
| `native/sources/transcriber-core/person-details-store.swift` | Shared | line 698: savePersonDetails writes every typed field of one person in one transaction |
| `native/sources/transcriber-core/person-details-store.swift` | Shared | line 483: migratePersonDetails makes the dated backup and then the two details tables |
| `native/sources/native-app/people-list-layout.swift` | Shared | line 69: PeopleListLogic builds the sections and filters them by search and scope |
| `native/sources/native-app/people-list-layout.swift` | Shared | line 13: PeopleShortcuts names the keys the table answers itself |
| `native/sources/native-app/people-drafts.swift` | Shared | line 33: PeopleDrafts keeps the unsaved Details form, note and inline edit outside the page and decides when a move has to ask |
| `native/sources/native-app/people-view-model.swift` | Shared | line 290: PeopleViewModel reads the people with their email, source, meeting and contact counts and the unnamed voices, reads the panel of one person off the main thread, finds the sample a row plays, and renames and merges |
| `native/sources/native-app/design-system/organisms/editable-table.swift` | Shared | The shared header, sort chip, text cell, meter, plain and pinned group lines, disclosure triangle and folded-out row the table is built from |
| `native/sources/native-app/design-system/organisms/detail-pane.swift` | Shared | The pane beside the table for the chosen person, with its head, sections and foot actions |
| `native/sources/native-app/person-voice-detail-view.swift` | Handler | line 60: ForgetAllVoicesButton holds the "Forget all voices" control and its confirmation |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1273: meetingCountsByPerson counts the meetings of each person |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1489: meetingPersonFacts reads the first email address and the strongest source of every person, read only |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 335: MeetingPersonEmail checks a typed address and names the hand-set identifier |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1293: lastMeetingStartByPerson reads the newest meeting of each person by every route |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1342: personMeetingNotes reads one page of a person's meetings with their notes |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1416: recentContact counts the meetings of the last 30 days and how many of them included each person |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1447: personTime reads the recorded length and the speaking seconds of one person in 30 days |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1524: setManualEmail stores, replaces or clears the hand-set email of a person |
| `native/sources/native-app/people-view.swift` | Handler | line 1169: store saves a typed email or keeps the field open with the format error |
| `native/sources/transcriber-core/speaker-identity-store.swift` | Shared | line 1562: renamePerson stores a new name and refuses an empty, taken or Contacts name |
| `native/sources/native-app/sidebar-order.swift` | Shared | SidebarShortcuts gives "People" its fixed number key |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Handler | line 1949: sidebarItem draws the navigation row that opens a destination, with its drag source and its reorder menu |
| `native/sources/native-app/dashboard-root-view.swift` | Handler | Routes the "People" destination to `PeopleView` and draws its action bar |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/people-table-tests.swift` | Automated test | Checks every column's sort both ways, the empty email last, the unnamed voices pinned above the sort, the header clicks, the kept sort, the name commit and revert, Return opening the card, Space playing and Escape closing the panel first, Tab over the names, the columns a narrow window drops in their new order, the email search, the contact words and the footnote, the email and source read of each person, and that the width memory measures the cells once over 96 widths that change no row |
| `native/tests/transcriber-tests/person-card-tests.swift` | Automated test | Checks the 30 day border, talk time and together, the open tasks with their owner rule, the timeline in pages of 20 and its line, the tick write, the panel state and cover rule, the columns a panel hides, the row words, that no action of the old page is missing and that Ask keeps typed words in a chat limited to one person |
| `native/tests/transcriber-tests/people-list-layout-tests.swift` | Automated test | Checks the two sections, unnamed first, the scope, the search, the bar words, Return and the first selection, the keys against the app menu, the bottom edge, the meeting counts, the rename rules and the model's rename and merge |
| `native/tests/transcriber-tests/action-bar-header-tests.swift` | Automated test | Checks that the action bar heads the page with the smaller title and that the panel drops from it |
| `native/tests/transcriber-tests/people-drafts-tests.swift` | Automated test | Checks when leaving a person asks, what a page that goes away keeps and that a refused note save keeps the field and its words |
| `native/tests/transcriber-tests/people-view-model-tests.swift` | Automated test | Checks the people list with its sample counts, an unnamed voice row, a forgotten voice, the calibration summary and that each switch writes the same config field as Settings |
| `native/tests/transcriber-tests/people-sidebar-order-tests.swift` | Automated test | Checks where People sits in the start layout, that a saved layout without it gains it at the end of Menu and that it moves like any other destination. |
| `native/tests/transcriber-tests/speaker-people-page-tests.swift` | Automated test | Checks the failed first read, the sample read error that clears on a new selection, the 20 row limit on unnamed voices, a failed forget that keeps the selection, and a failed forget that keeps the calibration summary |
| `native/tests/transcriber-tests/person-details-store-tests.swift` | Automated test | Checks the migration on fresh and old libraries with one dated backup, a failed backup that leaves no tables and succeeds on the next launch, the round trip of every field, the refused values, the length limits, merge and undo of details, the removal refusal and clear meetings |
| `native/tests/transcriber-tests/person-details-privacy-tests.swift` | Automated test | Puts a marker value in every typed field and walks the chat history, the summary prompt, an export, the command line, the global search and the sync records, and finds no marker on any of them |
| `native/tests/transcriber-tests/person-details-view-tests.swift` | Automated test | Checks the age from a fixed today including 29 February, the draft outcomes, the read and edit views through the accessibility tree at narrow widths, the panel head fallback and the words of the merge confirmation |

### Related

- Origin: fork-added (people-page)
- [Voice samples of a person](features--meetings-library-people.md#voice-samples-of-a-person) - The samples a person's row plays
- [Review older meetings for speaker names](features--meetings-library-speaker-names.md#review-older-meetings-for-speaker-names) - The review "Review older meetings…" opens
- [Voice match calibration](features--meetings-library-people.md#voice-match-calibration) - The threshold table the calibration section shows
