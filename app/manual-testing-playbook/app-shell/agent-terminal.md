---
title: "MUE-261 -- Agent terminal"
description: "This scenario checks the Terminal page for MUE-261: the recorded meeting list beside the shell, a drag that inserts a number without running it, the permanent notice on the shell faces, a shell that starts only on an explicit click, and private mode ending a running shell while the Terminal row stands in the sidebar."
version: 1.0.0.0
---

# MUE-261 -- Agent terminal

---

## 1. OVERVIEW

This scenario checks the Terminal page of the main window. The page must show the recorded meetings beside the shell, a permanent notice that names the provider, transcriber-cli, the agent folder and what the agent probably and cannot do, on its start face and its running face. No shell may start before the operator clicks Start. Dragging a meeting into a running shell must insert only its number, with no newline, so nothing runs until the operator presses Return. While private mode is on, a running shell must end and the page must show why no shell runs with Turn Privacy off and Open Mistral settings. The Terminal row must stay in the sidebar. Switching private mode off must bring the start face back.

---

## 2. SCENARIO CONTRACT

Needs: none

Preconditions:
- Skilled Transcriber is built from this branch and open.
- The window is wide enough that the sidebar shows its labels, so the Terminal row reads **Terminal** next to **Chat**.
- Private mode is off. The Privacy switch in the gray line of the Meetings activity page is not lit.
- A temporary folder exists to use as the agent folder. Create it with `mktemp -d` as the global rules allow.

- Feature ID: MUE-261
- Feature Name: Agent terminal
- Scenario Title: Agent terminal
- Scenario Objective: Confirm that the meeting list stands beside the shell, a drag inserts only a number and runs nothing, the notice stays visible on the shell faces, no shell starts before Start, and private mode ends a running shell and shows why no shell runs while the Terminal row stands until private mode is switched off.
- Exact Prompt: `I want a terminal page that tells me plainly what the agent can read, starts only when I ask, lets me drag a meeting number into the shell without running it, and stops when I turn private mode on.`

### Exact Command Sequence

1. In the sidebar, click **Terminal** in the App group, next to **Chat**. The Terminal page opens in the main window.
2. Read the page. Note the recorded meetings at the left, the Shell and Agent tabs at the right and the notice above the shell. On the Shell tab, note the **Start shell** button. Do not click Start yet.
3. Drag one meeting row into the shell area. Confirm nothing is inserted, because no shell is running.
4. Click **Start shell** on the Shell tab and wait for the shell prompt. Read the notice again above the running shell.
5. Drag the same meeting row into the shell. Read the inserted number at the prompt. Confirm nothing ran: no output follows the number.
6. Press **Return** once yourself and confirm the shell answers with an error for that number alone, or with the meeting when the command was `meetings get`. Then clear the line.
7. Hold Option and drag the row again. Confirm the quoted title stands at the prompt as typed words, still without a newline. Press Control-C to clear it.
8. Click the **Agent** tab. Click **Choose** next to **Agent folder** and pick the temporary folder. Then click **Prepare folder**.
9. Read the page again and wait a few seconds. Confirm no shell has opened on the Agent tab either.
10. Switch back to the **Shell** tab and confirm the plain shell and its output are still there.
11. Open **Meetings**, choose **All activity**, and switch **Privacy** on in the gray line.
12. Return to the Terminal page and read the page and the sidebar.
13. Open **Meetings** again and switch **Privacy** off.
14. Return to the Terminal page and read the page and the sidebar.

### Expected Signals

- Step 1: the Terminal page opens in the main window. Recorded meetings stand at the left under their month heading, the Shell tab is chosen at the right, and the Terminal row is selected in the sidebar.
- Step 2: the notice stands above the shell and leads with **Agents send files and transcriber-cli output to their own model provider.** The second sentence names the summary model setting, inherited microphone, contacts, calendar and automation permissions and that the notice cannot restrict shell commands. The Shell start face reads **Shell** and **Opens a plain login shell in your home folder. No agent folder is needed.** with its **Start shell** button, and no shell is running.
- Step 3: nothing is inserted, because the drop works only while a process runs in the shown tab.
- Step 4: the plain shell opens in the home folder and answers input. The same notice is still visible above it.
- Step 5: exactly the digits of the meeting number stand at the prompt, with no hash, no title and no newline after them. No command has run.
- Step 6: only now does the shell act on the line, because the operator pressed Return.
- Step 7: the title stands between single quotes as typed words, still without a newline, and Control-C clears it without running it.
- Step 8: the Agent tab shows the folder setup. The chosen folder path appears on the page and the separate **Prepare folder** action prepares it. The card row still reads **Link your entire meeting library** with its consequence and its own button.
- Step 9: the Agent tab still shows its start face with **Start shell** and **Opens a shell in the agent folder. You choose which agent to run.** Preparing the folder alone never starts a shell.
- Step 10: the Shell tab shows the same plain shell with its earlier output, because switching tabs keeps each process.
- Step 11: the Privacy switch is lit.
- Step 12: every tab's shell has ended. The whole page shows **Privacy mode is on** with **Terminal is unavailable. A shell can read files and send them outside the app.** and the buttons **Turn Privacy mode off** and **Open Privacy mode setting** instead of the list and the shells. No setup or Start control remains in the tab order and no New tab button stands in the page bar. The **Terminal** row still stands selected in the sidebar.
- Step 13: the Privacy switch is no longer lit.
- Step 14: the page shows the list and the start faces again with the notice and the **Terminal** row still stands in the sidebar.

### Evidence

The verdict and one line of reason. Copy no transcript, note text, name or key.

### Pass/Fail Criteria

- PASS when the list stands beside the shell, a drag inserts only the number or the quoted title and runs nothing, the notice is visible on the start face and the running face, no shell starts before Start is clicked, each tab keeps its process, private mode ends every running shell while the Terminal row stands, and switching private mode off brings the start faces back.
- FAIL when a drag inserts a hash, a newline or more than the number or title, when the notice is missing on the start face or the running face, a shell starts before Start is clicked, private mode leaves a shell running or the Terminal row missing, or the start faces do not return after private mode is switched off.

### Failure Triage

1. Check private mode was really off before step 1, by the Privacy switch in the gray line of the Meetings activity page.
2. Check the window is wide enough for the sidebar labels. In the narrow rail the Terminal row shows as an icon only.
3. Check the running app was built from this branch, because the Terminal row, the notice and the private mode behaviour come from the fork.

---

## 3. TEST EXECUTION

- Run: do the numbered steps of the Exact Command Sequence once in order. Then judge them by the Pass/Fail Criteria.
- Skip: record `SKIP` when a precondition is missing and name that blocker.
- Undo: switch private mode off and end any running shell by typing `exit` in the shell (or quitting the app), then remove the temporary folder.

---

## 4. SOURCE FILES

| File | Role |
|---|---|
| [`manual-testing-playbook.md`](../manual-testing-playbook.md) | Root playbook with the fixtures and the run rules |
| [Agent terminal](../../feature-catalog/features--app-shell-integrations.md#agent-terminal) | Feature catalog entry with the behavior, the source files and the tests |

---

## 5. SOURCE METADATA

- Group: App shell
- Playbook ID: MUE-261
- Canonical root source: `manual-testing-playbook.md`
- Feature file path: `app-shell/agent-terminal.md`
