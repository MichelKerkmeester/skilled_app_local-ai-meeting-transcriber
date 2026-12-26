---
title: "Feature Specification: Let a person keep typed details about the people they meet"
description: "Each person can hold typed details such as job title, location and birthday, stored only on this Mac and never guessed by a model."
trigger_phrases:
  - "people personal details"
  - "job title location age gender"
  - "person details tab"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Let a person keep typed details about the people they meet

<!-- SPECKIT_LEVEL: 2 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|---|---|
| **Level** | 2 |
| **Priority** | P1, operator wish of 2026-12-26 |
| **Status** | In Progress |
| **Created** | 2026-12-26 |
| **Branch** | `join-1225`, forwarded to `d129-rel` |
| **Parent Spec** | ../spec.md |
| **Phase** | 12 of 33 |
| **Predecessor** | 011-people-table-and-panel |
| **Successor** | 013-dictionary-words |
| **Handoff Criteria** | Every row of `acceptance-criteria.md` is closed and strict validation passes |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:phase-context -->
## Phase Context

This is **Phase 12** of the Build the approved page layouts specification.

**Scope Boundary**: Typed details and a note for one person, their storage and every path that moves or removes a person.

**Dependencies**:
- `011-people-table-and-panel`

**Deliverables**:
- Two new local tables with a backup
- Details tab, note and table subtitle
- Merge, removal and privacy tests
<!-- /ANCHOR:phase-context -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### User Request

The operator wrote on People on 2026-12-26: "We need ability to add personal detsils to people, like job title, location, age, gender, etc".

On the round 6 drawing of People the operator answered on 2026-12-26: "Approved". That drawing is the model of this phase.

### Problem Statement
A person in the app is a name, email addresses, source identifiers and voice samples. There is nowhere to keep what a colleague does, where they are or how they like to be addressed.

### Purpose
A person types what they know about someone, finds it again on that person and can trust that it stays on this Mac.
<!-- /ANCHOR:problem -->

<!-- ANCHOR:measured-behavior -->
### Measured Behavior

```text
$ git grep -n 'CREATE TABLE IF NOT EXISTS meeting_person\|CREATE TABLE IF NOT EXISTS meeting_people (' 52b693e8a -- app/native/sources/transcriber-core/dictation-store.swift
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:404:            CREATE TABLE IF NOT EXISTS meeting_people (id TEXT PRIMARY KEY, display_name TEXT NOT NULL);
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:406:            CREATE TABLE IF NOT EXISTS meeting_person_identifiers (
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:423:            CREATE TABLE IF NOT EXISTS meeting_person_emails (

$ git grep -n -i 'jobTitle\|job_title\|birthday\|pronoun' 52b693e8a -- app/native/sources || echo 'no match'
52b693e8a:app/native/sources/native-app/calendar-monitor.swift:422:        case .birthday: return "Birthday"

$ git grep -n 'static let tables' 52b693e8a -- app/native/sources/native-app/chat-history-sql.swift
52b693e8a:app/native/sources/native-app/chat-history-sql.swift:14:    static let tables = ["dictations", "commands", "meetings", "quill", "cotypist", "chats"]

$ git grep -n 'CNContact[A-Za-z]*Key as CNKeyDescriptor' 52b693e8a -- app/native/sources/native-app/meeting-contact-resolver.swift
52b693e8a:app/native/sources/native-app/meeting-contact-resolver.swift:33:        CNContactNicknameKey as CNKeyDescriptor,
52b693e8a:app/native/sources/native-app/meeting-contact-resolver.swift:34:        CNContactOrganizationNameKey as CNKeyDescriptor,
52b693e8a:app/native/sources/native-app/meeting-contact-resolver.swift:35:        CNContactEmailAddressesKey as CNKeyDescriptor,
52b693e8a:app/native/sources/native-app/meeting-contact-resolver.swift:36:        CNContactPhoneNumbersKey as CNKeyDescriptor,

$ git grep -n 'People, folders, computer-use traces' 52b693e8a -- app/database-schema.md
52b693e8a:app/database-schema.md:292:- People, folders, computer-use traces, live checkpoints, resume snapshots,

$ git grep -n 'func clearMeetings\|func personUses\|public func mergeMeetingPeople\|public func undoMeetingPeopleMerge' 52b693e8a -- app/native/sources/transcriber-core/dictation-store.swift
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:2514:    public func mergeMeetingPeople(targetID: String, sourceID: String) throws {
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:2558:    public func undoMeetingPeopleMerge(id: String) throws {
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:2790:    func personUses(personID: String, exemptingMeeting meetingID: Int64?, db: OpaquePointer?) throws -> [PersonUse] {
52b693e8a:app/native/sources/transcriber-core/dictation-store.swift:4737:    public func clearMeetings() throws {

$ git grep -n 'func peopleWithVoices' 52b693e8a -- app/native/sources/transcriber-core/speaker-identity-store.swift
52b693e8a:app/native/sources/transcriber-core/speaker-identity-store.swift:1178:    public func peopleWithVoices() throws -> [(
```

No field for any personal detail exists. The one match of the search is a kind of calendar event. People are local only and are not synced. The chat history tables do not include people. Contacts gives a name, nickname, company, emails and phones, of which the app keeps a name and emails. The People page lists people with a confirmed voice.
<!-- /ANCHOR:measured-behavior -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
- A Details tab with the groups Work, Personal and Contact and in place editing
- Fields: job title, company, department, since, location, time zone, birthday or age, gender, pronouns, languages, phone, email and own fields
- A note about a person on the Card tab
- Job title and company under the name in the table
- Additive storage with a backup, merge and undo, removal checks and clearing

### What changes for the person
- The panel gets a fourth tab named Details between Card and Timeline.
- A table row shows the job title and company under the name when they are typed.
- The Details tab says that the details are stored like your meetings and that a program running as you can read them.
- The panel head shows job title and company under the name. With neither typed it keeps the meeting count of phase 011.
- A person with a typed detail stays listed even with no voice sample.
- The search on the People page also matches job title and company.
- Merging two people also brings their details together. The confirmation says which values are kept.
- Clear all meetings also removes typed details because it removes people. Its confirmation says so.
- `speakers remove-person` refuses a person who has typed details and says so.

### What stays and where it lives
- Rename, email edit, Contacts names, voice samples and every action of phase `011-people-table-and-panel` stay as they are.

### Out of Scope
- Filling a field from Contacts, a calendar, a transcript or a model. Every field is typed by the person.
- Sync of details to iCloud or another device.
- Command line or connector commands that read or write details.
- A match on job title or company in the global search.
- A button that copies a job title or birthday from a contact.

### Files to Change

| File Path | Change Type | Description |
|---|---|---|
| `app/native/sources/transcriber-core/person-details-store.swift` | Create | Tables, reads, writes, merge and removal of details |
| `app/native/sources/transcriber-core/dictation-store.swift` | Modify | Migration, backup before the first creation, merge, undo, removal check and clearing |
| `app/native/sources/transcriber-core/speaker-identity-store.swift` | Modify | Listing of people with details and no voice |
| `app/native/sources/native-app/person-details-view.swift` | Create | Details tab and its edit state |
| `app/native/sources/native-app/person-card-view.swift` | Modify | Note, fourth tab, Edit |
| `app/native/sources/native-app/people-table.swift` | Modify | Job title and company under the name |
| `app/native/sources/native-app/people-view-model.swift` | Modify | Details in the person read |
| `app/native/sources/native-app/people-list-layout.swift` | Modify | Search over job title and company |
| `app/native/sources/native-app/people-view.swift` | Modify | Edit state, action bar Save and Cancel, merge and clear texts |
| `app/native/tests/transcriber-tests` | Modify | Store, migration, privacy and view tests and pictures |
| `app/database-schema.md` | Modify | New tables and their local only rule |
| `app/feature-catalog/meetings-library/people-page.md` | Modify | Details as built |
| `app/manual-testing-playbook` | Modify | Details scenario |
| `app/changelog` | Modify | Entry of the version that ships it |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:watch-set -->
### Watch Set

```text
app/native/sources/transcriber-core/dictation-store.swift
app/native/sources/transcriber-core/speaker-identity-store.swift
app/native/sources/native-app/people-view.swift
app/native/sources/native-app/people-table.swift
app/native/sources/native-app/chat-history-sql.swift
app/database-schema.md
```
<!-- /ANCHOR:watch-set -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

REQ ids run in one sequence across the P0 and P1 tables.

### P0 - Blockers (MUST complete)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-001 | A table `meeting_person_details` holds one row per person with a nullable column per fixed field and the note. A table `meeting_person_custom_fields` holds label, value and position. Both are new and no existing table or column changes. Every field is optional and an empty value is stored as nothing. | Migration tests on a fresh, an old and a twice migrated database print `issues 0` |
| REQ-002 | Before the tables are created on a database that already has people, a dated copy of the database is made with the SQLite backup call into the folder `Skilled Transcriber Backups`. If the copy fails the tables are not created, the Details tab says it is not available and the next launch tries again. The app still starts. | Migration tests with a backup folder of their own print `issues 0` |
| REQ-003 | Only typed input writes a detail. No model, Contacts import, calendar sync or transcript step writes these tables. | A test that runs contact and calendar attach on a person with details prints `issues 0` and `git grep` shows writes only from the details store |
| REQ-004 | Details never go into a model request, chat tool, summary prompt, command line answer, connector, export, global search index, log line or CloudKit record. The chat history tables stay the six they are and summaries keep receiving names alone. A test with marker values in every field runs these paths and finds none. | A privacy test prints `issues 0` |
| REQ-005 | The Details tab shows three groups. Work: Job title, Company, Department, Since. Personal: Location, Age, Gender, Pronouns, Languages. Contact: Email, Phone and own fields with `Add field`. An empty field reads Add. The panel head shows `Job title · Company` under the name, or the count of meetings when both are empty. The foot says `Only on this Mac. You fill this in, the app never guesses it.` beside Edit and stays in sight. The storage line of the last requirement ends the scrolled groups above it. | Details view tests print `issues 0` |
| REQ-006 | Edit turns the three groups into boxes with the fields in the same places. Command-Return or Save writes all changes in one transaction, Escape or Cancel writes nothing. The action bar shows Save, Cancel and Actions while editing. Company, Job title, Location, Phone and own values are free text. Beside Location the edit state has an optional time zone picker. The local time shows only when a zone is picked. Department is free text with the departments already typed as choices. Since is a month and a year, and VoiceOver reads it as Works with you since. Gender is Woman, Man, Non-binary, Not set or typed words. Pronouns are she/her, he/him, they/them, Not set or typed words. Languages are chosen from the language names of the system, several allowed. | Details edit tests print `issues 0` |
| REQ-007 | Age holds either a birthday or a typed number. With a birthday the age is worked out from today and shows with the date. A typed number shows with the year it was typed. A birthday in the future or a number above 130 is refused with the reason under the field. The Email field is the same value as the table email and uses the same check. | Value tests with a fixed date print `issues 0` |
| REQ-008 | Merge keeps every value of the person that stays, fills its empty fields from the other person and adds own fields whose label it lacks. Two notes are both kept. The merge journal records what was filled and Undo removes a filled value only when it is still unchanged. The other person keeps its own row. The confirmation names each value that is not carried over. | Merge and undo tests print `issues 0` |
| REQ-009 | A person with any detail counts as used, so no undo of a typed name and no `speakers remove-person` deletes them. Clear all meetings deletes both new tables before people. A test with details clears without a foreign key error. | Removal and clear tests print `issues 0` |
| REQ-010 | A person with a typed detail is listed on People also without a voice sample and reads `No voice yet`. | People view model tests print `issues 0` |
| REQ-011 | The page follows the window width. Field rows use the menu row step `TranscriberRowHeight.menu` (32) for the 28 of the drawing, group gaps are `spacing16`, the label column is a named constant of the component, menus are the shared menu and the footer buttons use `TranscriberControlSize.regular`. It holds from the smallest window to 1920 points at 100, 150 and 200 percent. In a narrow panel a long value wraps and the label stays whole. Edit mode scrolls and Save stays visible. | Layout tests sweep widths and zoom steps and print `issues 0`, `scripts/checks/convention_check.py app` prints `violations=0` |
| REQ-012 | Reading the list, scrolling and searching are no slower than before. Details are read for the open person and one query gives job title and company for the table. | `PerformanceBudgetTests` prints `issues 0` with numbers before and after |

### P1 - Required (complete OR user-approved deferral)

| ID | Requirement | Acceptance Criteria |
|---|---|---|
| REQ-013 | The search field of the People page matches name, email, job title and company. The global search matches no detail. | People list and global search tests print `issues 0` |
| REQ-014 | Details save while private mode is on. | Store tests with private mode on print `issues 0` |
| REQ-015 | Tab moves through the fields in reading order, arrows and Return work in menus, the date picker takes typing and Escape closes a menu before it cancels the edit. Focus returns to Edit after Save or Cancel. | Key and focus tests print `issues 0` |
| REQ-016 | VoiceOver reads each field as label and value, an empty one as not set, groups as headings and the privacy line. | Accessibility tests print `issues 0` |
| REQ-017 | Menus and the switch to edit mode do not animate with Reduce Motion. | A render test with Reduce Motion prints `issues 0` |
| REQ-018 | The note shows on Card under Recent meetings. A click or Edit on it changes it, several lines allowed. An empty note shows Add a note. | Card tests print `issues 0` |
| REQ-019 | The picture run holds Card with a note, Details filled, Details empty, edit mode with the gender menu, long values, twenty own fields, a narrow window and a table row with a long job title. | `screenshot-reference-render-tests.swift` writes the pictures and prints `issues 0` |
| REQ-020 | Schema guide, catalog, playbook and changelog describe the fields, the backup and the privacy rule. | All checkers print `violations=0` |
| REQ-021 | Under its groups the Details tab says in plain words `Stored like your meetings, so a program that runs as you, such as an agent in the Terminal page, can read it.` The schema guide, the catalog page and the changelog say the same. The line shows whole at every width and zoom step and VoiceOver reads it with the line above it. | Details view tests find the line at every width and zoom step and print `issues 0`, `git grep -c 'agent in the Terminal page' -- app/database-schema.md app/feature-catalog app/changelog` names all three |
| REQ-022 | Blocks the phase: the built page matches its approved drawings `people-3`, `people-4` in `../mockups/approved/`. Each state is drawn from the app at the size of the drawing with the same invented content, laid beside the drawing and judged by a reviewer who did not build it. A difference is repaired and drawn again, or accepted with a reason and its source. The operator sees the pairs and answers. | `python3 ../scripts/drawing-check.py check 012` prints `RESULT: PASSED` |
| REQ-023 | Blocks the phase: the design system and the code skill describe the app as built. New or changed parts stand in `app/design-system/` with entry, page, picture and index. `sk-code--skilled-transcriber/` names a new shared part, rule or test and gets its changelog entry. No page keeps a copy of a shared part. | `F DesignSystemManifestTests`, `F DesignSystemCatalogTests` and the checkers print no fault, and the phase record names the changed files or says why none changed |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:success-criteria -->
## 5. SUCCESS CRITERIA

- **SC-001**: Every field the operator named can be typed, found again and emptied.
- **SC-002**: No path out of the Mac carries a detail.
- **SC-003**: A library from before opens unchanged and has a backup.
<!-- /ANCHOR:success-criteria -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|---|---|---|---|
| Risk | Personal data such as age and gender leaks through a later change to chat or export | High | The privacy test with marker values runs in the suite and the schema guide states the rule |
| Risk | A program the person runs on this Mac, such as an agent in the Terminal page, can open the database file | Medium | The operator accepted this. The Details tab and the documents say it plainly |
| Risk | A removal or merge path forgets the new tables | Medium | One removal check and tests for undo, merge, remove-person and clear |
| Dependency | Phase `011-people-table-and-panel` | High | The panel must exist first |
<!-- /ANCHOR:risks -->

---

<!-- ANCHOR:nfr -->
## L2: NON-FUNCTIONAL REQUIREMENTS

### Performance

- **NFR-P01**: One read for the open person and one batch read for the table.

### Security

- **NFR-S01**: Details stay in the local database and its backups. Nothing is sent by the app.

### Reliability

- **NFR-R01**: A failed save keeps the typed text and says why under the field.
<!-- /ANCHOR:nfr -->

---

<!-- ANCHOR:edge-cases -->
## L2: EDGE CASES

- All fields empty: the groups show Add and the table shows the name alone.
- A value of 10000 characters: fields are held at 500 characters and the note at 5000 with a line that says so.
- Own field without a label: it is not saved.
- Two own fields with one label: allowed and kept in order.
- A zone that the system no longer knows: the location shows without a time.
- Private mode: typed details save, because a person types them on purpose.
- The person is merged away while edit mode is open: Save is refused with the reason.
<!-- /ANCHOR:edge-cases -->

---

<!-- ANCHOR:complexity -->
## L2: COMPLEXITY ASSESSMENT

| Dimension | Score | Notes |
|---|---|---|
| Scope | 20/25 | Two tables, a tab, edit state, merge and removal |
| Risk | 18/25 | Personal data, migration and merge |
| Research | 7/20 | Contacts, backup and removal paths read |
| **Total** | **45/70** | **Level 2** |
<!-- /ANCHOR:complexity -->

---

<!-- ANCHOR:questions -->
## 10. OPEN QUESTIONS

None.

### Decided by the planner
- The details are stored like meetings are today and the Details tab and the documents say so. Reason: the operator chose this on 2026-12-26 with the answer Yes, and say so.
- Chat, summaries, command line, export and sync never see details. Reason: each can send them off this Mac or out of the app.
- The People search matches job title and company and the global search does not. Reason: a detail then shows only on the People page.
- The time zone is an optional picker beside Location in the edit state and without one no local time shows. Reason: a zone worked out from a typed place would be a guess.
- A birthday gives the age and a typed age stays as typed with its year. Reason: the app cannot know when a typed age changes.
- Gender offers Woman, Man, Non-binary, Not set and typed words. Reason: the operator drew the four and a person may need another word.
- Details save in private mode. Reason: a person types them on purpose.
- Copy from contact is out of scope. Reason: every field is typed by the person.
<!-- /ANCHOR:questions -->

---

