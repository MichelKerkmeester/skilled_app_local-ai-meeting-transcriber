---
description: "Review whether your folder tree and filing rules still fit the library, and propose changes."
allowed-tools: Read, Bash
---

# /transcriber:folders

Take a second look at the folder structure.

---

## 1. PURPOSE

Finds empty, overfull and overlapping folders, and rules that name a folder that is gone.

---

## 2. CONTRACT

**Inputs:** none. Any argument is refused.

**Outputs:** One proposed structure with the reason for each change. The reply ends with one `STATUS=` line.

**Limits:**

- Changes nothing. A folder change is a separate request, and a delete needs its own yes.
- Check the Do not share mark first: a meeting whose JSON carries `"sharing": {"allowed": false}` is marked. A review names it by id only.

---

## 3. ARGUMENT ROUTING

| Typed text | Result |
|---|---|
| Empty | Review the tree |
| Anything else | Refused. List no targets and stop. Return `STATUS=FAIL ERROR="unknown argument: <word>"` |

---

## 4. INSTRUCTIONS

### Step 1: Open The Library Folder

- Work from the folder that holds `sk-cli--skilled-transcriber/`. When the session started above it, find it with `find . -maxdepth 4 -type d -name sk-cli--skilled-transcriber -not -path '*/node_modules/*'` and go there.
- Read `AGENTS.md` and follow its boundaries and loading order, with the local skill when it exists.

### Step 2: Review The Tree

- Follow section 4 of `sk-cli--skilled-transcriber/references/filing.md`.
- When a local skill exists, run `python3 -I sk-setup--skilled-transcriber/scripts/check_local_skill.py` too.

### Step 3: Propose

- Recommend one structure and give the reason per change.
- List the folder changes to ask for, and which filing rules change afterwards.

### Step 4: Return Status

- Success: `STATUS=OK CHANGES=<count>`
- Failure: `STATUS=FAIL ERROR="<message>"`

---

## 5. FAILURE RECOVERY

| Failure | Recovery |
|---|---|
| Typed text is not empty | Refuse it per section 3. Nothing was reviewed or changed. |
| The local skill check fails | Name its first finding with the proposal. The review itself changed nothing. |

---

## 6. EXAMPLES

| Invocation | Result |
|---|---|
| `/transcriber:folders` | Reviews the tree and proposes changes |
| `/transcriber:folders clients` | Refused, because the command takes no argument |

---

## 7. RELATED COMMANDS

- [`/transcriber:file`](./file.md): moves meetings into the folders that exist
- [`/transcriber:local-skill`](./local-skill.md): records the new structure
