---
title: "Feature Specification: Calendar additions"
description: "Five additions to the Calendar page the owner said yes to on 31 December 2026: Add to meetings at the panel foot, trash in the form foot, the all day row always standing, a time zone menu and the Google event type."
trigger_phrases:
  - "calendar additions spec"
importance_tier: "normal"
contextType: "implementation"
---
<!-- SPECKIT_TEMPLATE_SOURCE: spec-core | v2.4 -->
# Feature Specification: Calendar additions

<!-- SPECKIT_LEVEL: 1 -->
---

<!-- ANCHOR:metadata -->
## 1. METADATA

| Field | Value |
|-------|-------|
| **Level** | 1 |
| **Priority** | P1, operator request of 31 December 2026 |
| **Status** | In progress |
| **Created** | 2026-12-31 |
| **Branch** | `layout-ncalui` |
| **Parent** | `152-calendar-like-notion` |
<!-- /ANCHOR:metadata -->

---

<!-- ANCHOR:problem -->
## 2. PROBLEM & PURPOSE

### The operator's words
> five additions to the Calendar page … the feel of Notion Calendar almost one to one

### Problem Statement
Five felt gaps remain between our Calendar page and Notion Calendar's create and edit flows: an event without a meeting offers no quiet way to make one from its panel, a stored event's form has no delete of its own, the all day row vanishes when it is empty, the time zone beside All day is a word that cannot be changed, and Google's event types (Focus time, Out of office) have no place in a new draft.

### Purpose
Close the five gaps with the smallest change each takes, using only the tokens and parts of our design system, copying no artwork, icon, name or text of Notion. The save rule, the mail questions and the version checks stay exactly as they are.
<!-- /ANCHOR:problem -->

---

<!-- ANCHOR:scope -->
## 3. SCOPE

### In Scope
1. **Add to meetings at the panel foot.** A quiet button at the foot of the panel of an event without a meeting, next to the existing foot icons. The right-click menu row and the Actions entry stay. Once a meeting stands behind the event, the button is gone.
2. **Trash in the form foot.** A quiet trash at the foot of the open form of a stored event that can be deleted, never for a new draft. It submits the same delete proposal the panel foot and the Delete key submit, so the gate asks its questions about guests and series and the Undo stands.
3. **The all day row always stands.** In day and week the strip takes one line height even without bars. A click on its free space makes an all day draft on that day; a plus shows on hover.
4. **The time zone menu.** The zone word beside All day becomes a dropdown that opens from it, with a search field, this Mac's zone first, then recent ones, then all. Changing it keeps the clock time in the form and moves the moment. The grid stays in this Mac's zone. Written to Google, Outlook and the Mac, read back, and undone. A provider that refuses it shows no menu.
5. **The event type, Google only.** Event, Focus time, Out of office as Google knows them (`eventType`: `focusTime`, `outOfOffice`), only in a new draft on the primary calendar of an account that allows them, with no guests or Meet for those types. A stored event only shows its type. A refusal keeps its reason in the form and loses nothing.

### Out of Scope
- Everything the owner decided earlier and that stays: our colours, fonts, icons and parts, the quiet mark of today, the Folder field, the idle panel, Meet with left out, no wider permission
- The save rule, the mail questions, the version checks: untouched
- The older `CalendarPageView` files: another lane removes them
- Any write to a real account or calendar in a test

### Files to Change

| File Path | Change Type | Description |
|-----------|-------------|-------------|
| `calendar-screen-panel-view.swift` | Modify | The quiet Add to meetings at the foot |
| `calendar-screen-panel-model.swift` | Modify | The flag that says when it shows |
| `calendar-screen-event-form.swift` | Modify | The trash in the foot, the zone menu, the type row |
| `calendar-screen-form-model.swift` | Modify | The zone and type rules, the new words |
| `calendar-screen-strip-view.swift` | Modify | The row that always stands and its click |
| `calendar-screen-seams.swift` | Modify | The draft's zone and type |
| `calendar-client.swift` | Modify | The draft's zone and type fields |
| `calendar-write-google.swift` | Modify | The zone and eventType in the encode, read back |
| `calendar-write-microsoft.swift` | Modify | The zone in the encode |
| `calendar-mac-writer.swift` | Modify | The zone in the encode |
| `calendar-write-capabilities.swift` | Modify | Whether a calendar takes a zone or a type |
| `calendar-write-types.swift` | Modify | The write field for the zone |
| `calendar-writer.swift` | Modify | The changed-fields rule for the zone |
| `calendar-screen-copy.swift`, `calendar-screen-form-model.swift` (words) | Modify | The new words |
| `app/native/tests/transcriber-tests/calendar-screen-additions-tests.swift` | New | One test per rule |
| `app/design-system/` | Modify | The pages of the changed parts |
<!-- /ANCHOR:scope -->

---

<!-- ANCHOR:requirements -->
## 4. REQUIREMENTS

| ID | Requirement | Acceptance Criteria |
|----|-------------|---------------------|
| REQ-001 | Add to meetings quiet at the panel foot of an event without a meeting | A pure test over the flag; the menu row and Actions keep theirs |
| REQ-002 | Trash in the form foot of a stored deletable event, never for a new draft | A pure test over the rule; the gate's delete path unchanged |
| REQ-003 | The all day row always stands, one line high when empty, click makes an all day draft | A pure test over the height and the click rule |
| REQ-004 | The zone word becomes a menu with search, Mac zone first, recent, all; changing keeps clock time and moves the moment | A pure test over the zone list order and the moment shift; written and read back on the stand-in writer |
| REQ-005 | The event type stands only in a new Google draft on a primary calendar; no guests or Meet for focusTime/outOfOffice; a stored event shows its type | A pure test over the type rule and the Google encode |
| REQ-006 | The save rule, mail questions and version checks are untouched | The existing suites pass unmodified |
<!-- /ANCHOR:requirements -->

---

<!-- ANCHOR:risks -->
## 6. RISKS & DEPENDENCIES

| Type | Item | Impact | Mitigation |
|------|------|--------|------------|
| Risk | The zone menu is the largest addition | A new interaction pattern in the form | Use the shared `TranscriberMenuTrigger` with its search field; no new part |
| Risk | Google refuses eventType on some accounts | The write fails | The refusal stands in the form through the existing failure path; nothing is lost |
| Dependency | Another lane removes `CalendarPageView` | File conflicts | Do not touch those files |
<!-- /ANCHOR:risks -->
