---
description: "Write a daily or weekly recap from your meetings, with decisions, owners and sources."
argument-hint: "[daily|weekly|YYYY-MM-DD|YYYY-MM-DD..YYYY-MM-DD]"
allowed-tools: Read, Bash
---

# /transcriber:recap

Write one decision-first recap of a day, a week or a range.

---

## 1. PURPOSE

Turns the meetings of a period into a short recap you can act on.

---

## 2. CONTRACT

**Inputs:** A period. Empty or `daily` means the last working day, and `weekly` means the last seven days. Typed after the command: `$ARGUMENTS`

**Outputs:** One recap in the chat, with decisions, owners and sources. The reply ends with one `STATUS=` line.

**Limits:**

- Read only. Saving a recap anywhere needs its own yes.
- Every point names its meeting.
- Check the Do not share mark first: a meeting whose JSON carries `"sharing": {"allowed": false}` is marked.
- A recap leaves out marked meetings and says how many, because they are marked Do not share. `collect_meetings.py` leaves them out and prints the count.

---

## 3. ARGUMENT ROUTING

| Typed text | Period |
|---|---|
| Empty or `daily` | The last working day |
| `weekly` | The last seven days |
| One date | That day |
| One range | That range |

---

## 4. INSTRUCTIONS

### Step 1: Open The Library Folder

- Work from the folder that holds `sk-cli--skilled-transcriber/`. When the session started above it, find it with `find . -maxdepth 4 -type d -name sk-cli--skilled-transcriber -not -path '*/node_modules/*'` and go there.
- Read `AGENTS.md` and follow its boundaries and loading order, with the local skill when it exists.

### Step 2: Load The Procedure

- Read `sk-cli--skilled-transcriber/references/recaps-and-actions.md`.

### Step 3: Collect The Meetings

- Run `python3 -I sk-cli--skilled-transcriber/scripts/collect_meetings.py --from DATE --to DATE`, with the period from section 3.
- When nothing matches, say so and do not recap another period.

### Step 4: Write The Recap

- Follow the order in that reference. Never invent an owner or a decision.

### Step 5: Return Status

- Success: `STATUS=OK MEETINGS=<count>`
- Failure: `STATUS=FAIL ERROR="<message>"`

---

## 5. FAILURE RECOVERY

| Failure | Recovery |
|---|---|
| The collector fails | Name its error line. Nothing was written, because the command only reads. |
| No meeting matches the period | Say so and stop. Do not recap another period instead. |

---

## 6. EXAMPLES

| Invocation | Result |
|---|---|
| `/transcriber:recap` | The last working day |
| `/transcriber:recap weekly` | The last seven days |
| `/transcriber:recap 2026-12-01..2026-12-05` | That range |

---

## 7. RELATED COMMANDS

- [`/transcriber:actions`](./actions.md): lists only what is still open
- [`/transcriber:improve`](./improve.md): fixes a meeting the recap shows to be thin
