---
description: "Regenerate many summaries after a template change, with a trial, backups and validation."
argument-hint: "[meeting-id ...|YYYY-MM-DD..YYYY-MM-DD]"
allowed-tools: Read, Write, Edit, Bash
---

# /transcriber:resummarize

Refresh summaries in bulk.

---

## 1. PURPOSE

Brings older summaries up to the current templates without losing the old ones.

---

## 2. CONTRACT

**Inputs:** Meeting ids or a range. Empty means propose a scope and wait. Typed after the command: `$ARGUMENTS`

**Outputs:** The scope, one trial summary, then what was applied after your yes. The reply ends with one `STATUS=` line.

**Limits:**

- Every summary is backed up before it changes.
- Each meeting is one call to the summary backend set in the app. State the number first.
- Leaves out summaries the operator edited, unless they are named.
- Check the Do not share mark first: a meeting whose JSON carries `"sharing": {"allowed": false}` is marked.
- The scripts write summaries to files, so they leave marked meetings out. Say which, and that the person can resummarize one in the app.

---

## 3. ARGUMENT ROUTING

| Typed text | Scope |
|---|---|
| Empty | Propose a scope from the current templates and wait for a yes |
| One or more meeting ids | Only those meetings |
| One range | The meetings in that range |

---

## 4. INSTRUCTIONS

### Step 1: Open The Library Folder

- Work from the folder that holds `sk-cli--skilled-transcriber/`. When the session started above it, find it with `find . -maxdepth 4 -type d -name sk-cli--skilled-transcriber -not -path '*/node_modules/*'` and go there.
- Read `AGENTS.md` and follow its boundaries and loading order, with the local skill when it exists.

### Step 2: List The Targets

- Read `sk-cli--skilled-transcriber/references/batch-resummarize.md`.
- Confirm the templates in scope by name with `transcriber-cli templates list`. It only reads.
- List the targets with `python3 -I sk-cli--skilled-transcriber/scripts/resummarize_meetings.py --list` and count them.

### Step 3: Ask Before Generating

- Show the scope and the number of calls. Ask one question and wait. Without a yes, generate nothing.

### Step 4: Try One

- Generate and validate one meeting and show it beside the old summary.
- Ask whether to go on with the rest.

### Step 5: Run And Apply

- Generate the rest, validate each one and apply only what passes, by that reference.
- To undo one meeting, write its backup back with `transcriber-cli meetings update-notes ID --file <backup path from the run>`.

### Step 6: Return Status

- Success: `STATUS=OK APPLIED=<count> SKIPPED=<count>`
- Declined at a question: `STATUS=CANCELLED ACTION=cancelled`
- Failure: `STATUS=FAIL ERROR="<message>"`

---

## 5. FAILURE RECOVERY

| Failure | Recovery |
|---|---|
| A generated summary fails validation | Skip that meeting and count it. Apply only what passes. |
| The scope is declined | Generate nothing more. Summaries already applied keep the backup the run named. |

---

## 6. EXAMPLES

| Invocation | Result |
|---|---|
| `/transcriber:resummarize` | Proposes a scope and waits |
| `/transcriber:resummarize 2026-12-01..2026-12-05` | That range |
| `/transcriber:resummarize 201 204` | Only these two |

---

## 7. RELATED COMMANDS

- [`/transcriber:improve`](./improve.md): handles one meeting in depth
