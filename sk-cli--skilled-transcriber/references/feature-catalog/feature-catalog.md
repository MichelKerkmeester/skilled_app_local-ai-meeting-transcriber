---
title: "sk-cli-skilled-transcriber: Feature Catalog"
description: "Unified reference combining the complete feature inventory and current-reality reference for the sk-cli-skilled-transcriber skill."
last_updated: "2026-12-25"
version: 1.1.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "sk-cli-skilled-transcriber feature catalog"
  - "Skilled Transcriber meetings features"
  - "what can the Skilled Transcriber skill do"
---

# sk-cli-skilled-transcriber: Feature Catalog

## Overview

The skill works with the operator's Skilled Transcriber meeting library: it checks the setup, builds recaps and action item lists, files meetings into folders, shapes the notes and templates Skilled Transcriber writes, guards privacy and the library and improves meetings, vocabulary and folders. A session uses it when the operator asks about the library or asks for a change to it.

| Category | Features | Details |
|---|---|---|
| [Operations](#operations) | 5 | [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md) |
| [Filing](#filing) | 5 | [features--filing-and-improvement.md](features--filing-and-improvement.md) |
| [Notes and templates](#notes-and-templates) | 4 | [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md) |
| [Safety](#safety) | 2 | [features--notes-operations-and-safety.md](features--notes-operations-and-safety.md) |
| [Improvement](#improvement) | 5 | [features--filing-and-improvement.md](features--filing-and-improvement.md) |

---

## Operations

| Feature | What it does |
|---|---|
| [Library status check](features--notes-operations-and-safety.md#library-status-check) | Check the app, library, recordings, folders, templates and privacy settings in one read-only pass that prints ok or FAIL per area |
| [Meeting recaps](features--notes-operations-and-safety.md#meeting-recaps) | Build a daily or weekly recap from the meetings of a date range, with their notes, written notes and action items |
| [Open action items](features--notes-operations-and-safety.md#open-action-items) | List the unticked action items of a period grouped by owner, each with the meeting and date it came from |
| [Setup to-do list](features--notes-operations-and-safety.md#setup-to-do-list) | Give the operator's open setup items and the settled decisions when the to-do list is asked for |
| [Slash commands](features--notes-operations-and-safety.md#slash-commands) | Start the skill's procedures with ten /transcriber commands and check the whole setup with a read-only doctor |

---

## Filing

| Feature | What it does |
|---|---|
| [Filing rules](features--filing-and-improvement.md#filing-rules) | Decides which folder a meeting belongs in by the operator's standing rules and asks when a rule is unclear. |
| [Guarded folder move](features--filing-and-improvement.md#guarded-folder-move) | Moves meetings between folders with the app closed, with a backup, one transaction and a read-back. |
| [CLI meeting folders](features--filing-and-improvement.md#cli-meeting-folders) | Manages folders and meeting placements from the CLI while the app runs, with dry runs and private backups. |
| [Post-meeting filing hook](features--filing-and-improvement.md#post-meeting-filing-hook) | Files each finished meeting with no folder by the standing rules, journals every decision and leaves it unfiled when the rules cannot decide. |
| [Notes export tree](features--filing-and-improvement.md#notes-export-tree) | Keeps the notes export of each meeting whose notes hold a section in a mirrored tree under meeting-notes/ and guards every write with a hash. |

---

## Notes and templates

| Feature | What it does |
|---|---|
| [Notes editing](features--notes-operations-and-safety.md#notes-editing) | Edit one line of a meeting summary through the CLI while the rest of the summary and the written notes stay as they were |
| [Templates and vocabulary](features--notes-operations-and-safety.md#templates-and-vocabulary) | Shape new summaries with the Meeting and Daily templates and correct misheard names with custom words |
| [Summary renderer](features--notes-operations-and-safety.md#summary-renderer) | Turn a meeting's formatted notes into the canonical Meeting markdown layout with a deterministic renderer that drops no text |
| [Batch resummarize](features--notes-operations-and-safety.md#batch-resummarize) | Bulk re-summarization after template changes, with target discovery, validation, per-meeting backups and guarded apply |

---

## Safety

| Feature | What it does |
|---|---|
| [Privacy and secrets](features--notes-operations-and-safety.md#privacy-and-secrets) | Keep API keys, meeting content and screen capture under the operator's control in every request |
| [Library protections](features--notes-operations-and-safety.md#library-protections) | Name what a session never does to the library and which writes wait for a closed app and a dated backup |

---

## Improvement

| Feature | What it does |
|---|---|
| [CLI capability reference](features--filing-and-improvement.md#cli-capability-reference) | Lists every transcriber-cli command, model and dictionary format with this setup's verdict for each. |
| [Repair a transcript](features--filing-and-improvement.md#repair-a-transcript) | Removes microphone bleed from a stored transcript through a guarded CLI repair after a dry run and a sidecar backup. |
| [Improving one meeting](features--filing-and-improvement.md#improving-one-meeting) | Checks a recorded meeting and improves it through guarded paths: reading copy, model comparison, speaker names and summary review. |
| [Vocabulary review](features--filing-and-improvement.md#vocabulary-review) | Counts where misheard names still appear across meetings and turns new ones into proposed custom words. |
| [Folder structure review](features--filing-and-improvement.md#folder-structure-review) | Checks whether the folder tree still fits the library and proposes folder, rule and move changes for the operator. |

---

## Notes

- This catalog covers the agent skill. See the [native app catalog](../../../app/feature-catalog/feature-catalog.md).
