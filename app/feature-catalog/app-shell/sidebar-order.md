---
title: "Sidebar groups and order"
description: "A person makes their own groups in the sidebar, moves rows and groups, folds them and finds them that way after a restart."
trigger_phrases:
  - "sidebar groups"
  - "new group in the sidebar"
  - "reorder sidebar items"
  - "fold sidebar group"
  - "reset sidebar"
version: 1.0.0.0
---

# Sidebar groups and order

## 1. OVERVIEW

A person makes their own groups in the sidebar, moves rows and groups, folds them and finds them that way after a restart.

The start is one list under the label "Menu": Insights, Calendar, Meetings with its folders, People, Dictionary, Templates and Dictations. Chat and Terminal stand fixed above Settings between two hairlines. They do not scroll, move or join a group.

---

## 2. HOW IT WORKS

`SidebarLayout` holds the rows without a group, the groups and their folds. Every change is a pure step from one layout to the next, so no step loses a row or draws one twice. It is stored as JSON under `dashboard.sidebar.layout.v2` through the store passed to `DashboardSidebarPresentation`. The older `dashboard.sidebar.order.v1` value is left where it is and never read, so everybody starts once with the start order. A damaged or unknown value gives the start, and a row a later version adds goes to the end of "Menu".

"Menu" holds every row without a group and always stands first. It is no group: it cannot be renamed, removed, dragged or folded. With every row in a group the label hides and comes back as a drop place while a row is dragged.

A group is made from a row's menu with **New group with <row>**, from the **New group** row that shows under the pointer in free room below the list, by dragging a row onto the **New group** slot that shows only while dragging, from **View > New Sidebar Group** or from Command-K. The new group stands last with the cursor in its name field. Return saves, Escape undoes everything and an empty name undoes too. A name that is in use, "Menu" included, says "Name already in use" under the field and editing goes on. On the icon rail the full sidebar opens first.

Names are drawn as typed. A cut name gives the whole name under the pointer and a whole name has no tooltip. A click on a heading folds or opens its group. The arrow shows on hover and stays while folded, and three dots on hover open **Rename**, **Fold group**, **Move up**, **Move down**, **Remove group** and **Reset sidebar**. A folded group that holds the open page takes the selected fill, and one that holds a recording shows the dot. A meeting held over a folded group that holds Meetings opens it.

A movable row's menu offers **Move up**, **Move down**, **Move to group** with the groups and "Menu", **New group with <row>** and **Reset sidebar**. Dragging a row in, out and between groups and dragging a heading show the line where it lands. **Remove group** works at once: its rows go to the end of "Menu" and a notice offers **Undo**, which Command-Z runs too. **Reset sidebar** brings the start back, removes the groups and offers the same Undo. An empty group stays and says "Drag a row here".

The rail draws a short rule over the rows without a group and over each group, shows every icon also of a folded group and names the row and its group in the tooltip. Chat and Terminal stand above Settings between two rules.

With the keyboard in the sidebar, Up and Down walk rows and headings. On a heading Space folds or opens, Left folds, Right opens and Return renames. Option-Command-Up and Option-Command-Down move the focused row or group only while the sidebar holds the keyboard. On a meeting page without it they step between meetings.

Each destination keeps its View menu key wherever it stands: Command-1 Meetings, Command-2 Templates, Command-3 People, Command-4 Dictionary, Command-5 Dictations, Command-6 Insights, Command-7 Chat and Command-8 Calendar. Terminal has none and Settings keeps Command-comma.

---

## 3. SOURCE FILES

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/sidebar-layout.swift` | Shared | line 20: SidebarLayout holds the groups, every move and the stored value |
| `native/sources/native-app/sidebar-order.swift` | Shared | line 78: SidebarShortcuts keeps the number keys beside the words, fixed rows, drags and row menu |
| `native/sources/native-app/design-system/organisms/sidebar-view.swift` | Handler | Draws Menu, the groups, their headings and menus, the name field, the notice and the fixed rows |
| `native/sources/native-app/dashboard-sidebar-presentation.swift` | Shared | Keeps the layout, the name being typed and the one Undo |
| `native/sources/native-app/app-delegate.swift` | Handler | Lists the View menu destinations in the sidebar's order and offers New Sidebar Group |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/sidebar-groups-tests.swift` | Automated test | Checks the start, fixed rows, naming, moves, undo, stored values, random steps, keys, menus and the drawn sidebar |
| `native/tests/transcriber-tests/sidebar-state-shots.swift` | Rendered fixture | Declares the pictures of the group states without using the operator's preference domain |

---

## 4. SOURCE METADATA

- Group: App shell
- Canonical catalog source: `feature-catalog.md`
- Feature file path: `app-shell/sidebar-order.md`
- Origin: fork-changed (raycast-layout-search-sidebar)

Related references:
- [sidebar.md](sidebar.md) - The sidebar that shows the groups
- [settings-window.md](settings-window.md) - The settings screen reached from the sidebar
