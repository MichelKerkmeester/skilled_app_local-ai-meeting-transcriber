---
title: "MUE-187 -- Sidebar groups and order"
description: "This scenario checks MUE-187: groups, moves and folds keep their places after a quit and a relaunch, and row and group drags keep separate marks."
version: 1.0.0.0
---

# MUE-187 -- Sidebar groups and order

---

## 1. OVERVIEW

This scenario checks that a person can make, rename, fold, move and remove their own sidebar groups and that the layout survives a relaunch. It covers pointer drags, heading and row menus, the keyboard and VoiceOver.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Skilled Transcriber is open and the dashboard window is in front.
- The sidebar is expanded, not the narrow icon rail.
- **Open dashboard on launch** is on, so the window returns after a relaunch.

- Feature ID: MUE-187
- Feature Name: Sidebar groups and order
- Scenario Objective: A group "Writing" holding **Dictionary** and **Templates** stands after a quit and a relaunch, folded as it was left, and removing it loses no row.
- Exact Prompt: `I want my own groups in the side nav.`

### Exact Command Sequence

1. Right-click **Dictionary** and choose **New group with Dictionary**, type `Writing` and press Return.
2. Drag **Templates** onto the **Writing** heading.
3. Hover the **Writing** heading and click it, then click it again.
4. Click the heading to fold it, choose **Quit** from the menu bar icon and open the app again.
5. Hover the heading, click the three dots and choose **Remove group**, then press Command-Z.
6. Click into the free room below the list on **New group**, press Escape.
7. Drag the **Writing** heading above **Menu**'s rows and watch where the line stands.
8. Tab to the heading, press Space, Left, Right and Return, then Escape.
9. Focus a row and press Option-Command-Up, then open a meeting page, click in it and press Option-Command-Up.
10. Turn on VoiceOver, focus the **Writing** heading and listen, then turn VoiceOver off.
11. Collapse the sidebar to the rail and hover an icon of the group.

### Expected Signals

The group appears with its name as typed. A folded group stays folded after the relaunch. Removing it puts its rows at the end of **Menu** and Command-Z brings the group back. Escape on a new name leaves no group. A dragged group never stands above **Menu**. Option-Command-Up moves the focused row in the sidebar and steps to another meeting on the page. VoiceOver reads the name, "group", the row count and whether it is open. The rail tooltip names the row and its group. Chat and Terminal stay above Settings throughout.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the group survives the relaunch with its fold, removing it loses no row and Command-Z brings it back.
- FAIL when a row goes missing or shows twice, or a group, fold or name is lost.

### Failure Triage

1. Quit Skilled Transcriber, open it again and read the sidebar once more.
2. Choose **Reset sidebar** from a row menu and repeat the steps.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker, for example a sidebar left on the narrow icon rail.
- Undo: choose **Reset sidebar** from any heading or movable row menu.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Group and reorder sidebar rows](../../feature-catalog/features--app-shell-sidebar.md#group-and-reorder-sidebar-rows) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: App shell
- Playbook ID: MUE-187
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `app-shell/sidebar-order.md`
