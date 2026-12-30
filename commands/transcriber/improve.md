---
description: "Check one meeting on transcript, speaker names and summary, and fix what you approve."
argument-hint: "<meeting>"
allowed-tools: Read, Write, Edit, Bash
---

# /transcriber:improve

Make one meeting more reliable.

### MANDATORY INPUT GATE

**STATUS: BLOCKED** until `<meeting>` is bound.

1. Take `<meeting>` from the text typed after the command: `$ARGUMENTS`, ignoring any mode suffix.
2. Treat an absent or whitespace-only value as missing. Do not infer it from conversation history, open files, screenshots or the most recent meeting.
3. When it is missing, ask "Which meeting should I check?" and accept an id, part of a title or a date. Stop and wait. Use only the typed text or that reply.

---

## 1. PURPOSE

Finds what is wrong in one meeting and applies the fixes you choose.

---

## 2. CONTRACT

**Inputs:** A meeting id or part of a title.

**Outputs:** The findings for one meeting, then what was fixed after your yes. The reply ends with one `STATUS=` line.

**Limits:**

- Never edits a transcript.
- Never names a speaker on a voice match alone.
- Writes nothing before a yes.
- Check the Do not share mark first: a meeting whose JSON carries `"sharing": {"allowed": false}` is marked.
- Improving a marked meeting inside the app is allowed. Copy nothing of it into a file or another tool, and say why when asked to.

---

## 3. INSTRUCTIONS

### Step 1: Open The Library Folder

- Work from the folder that holds `sk-cli--skilled-transcriber/`. When the session started above it, find it with `find . -maxdepth 4 -type d -name sk-cli--skilled-transcriber -not -path '*/node_modules/*'` and go there.
- Read `AGENTS.md` and follow its boundaries and loading order, with the local skill when it exists.

### Step 2: Find The Meeting

- Resolve the id or title. When a title fits more than one meeting, show the matches and ask.

### Step 3: Check It

- Read `sk-cli--skilled-transcriber/references/improving-meetings.md` and run its check for this meeting.

### Step 4: Ask Before Writing

- Show the findings and the fix for each.
- Ask one question for the whole plan and wait. Without a yes, write nothing.

### Step 5: Apply And Read Back

- Apply the approved fixes by that reference, which backs up first.
- When the same summary weakness stands in several meetings, propose the template change by `sk-cli--skilled-transcriber/references/templates-and-vocabulary.md` section 3 instead of fixing summaries one by one. Check a new or changed template of your own with `transcriber-cli templates check --file PATH` first, and write it with `templates create` or `templates update` only on the operator's yes for that change. Meeting and Daily stay out of that command line path.
- Read the meeting back and compare.

### Step 6: Return Status

- Success: `STATUS=OK FIXED=<count> BACKUP=<path>`
- Nothing to fix: `STATUS=OK FIXED=0`
- Declined at the question: `STATUS=CANCELLED ACTION=cancelled`
- Failure: `STATUS=FAIL ERROR="<message>"`

---

## 4. FAILURE RECOVERY

| Failure | Recovery |
|---|---|
| The title fits more than one meeting | Show the matches and ask. Nothing was checked or written. |
| The read-back disagrees | Name the difference and the backup path. Restore from that backup before any new fix. |

---

## 5. EXAMPLES

| Invocation | Result |
|---|---|
| `/transcriber:improve 214` | Checks meeting 214 |
| `/transcriber:improve roadmap sync` | Shows the matches when several fit |
| `/transcriber:improve` | Asks which meeting |

---

## 6. RELATED COMMANDS

- [`/transcriber:resummarize`](./resummarize.md): does the summary step for many meetings
- [`/transcriber:vocabulary`](./vocabulary.md): stops the same word going wrong again
