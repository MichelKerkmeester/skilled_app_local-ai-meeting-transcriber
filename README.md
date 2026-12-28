<div align="center">

# Skilled Transcriber - Private Meeting Notes and Dictation for macOS

[![License](https://img.shields.io/github/license/MichelKerkmeester/skilled_meeting-transcriber-app?style=for-the-badge&color=7bd88f&labelColor=222222)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-macOS%2014.2%2B-555555?style=for-the-badge&logo=apple)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-6.3-f05138?style=for-the-badge&logo=swift&logoColor=white)](https://www.swift.org)
[![On-device](https://img.shields.io/badge/on--device-by%20default-5ad4e6?style=for-the-badge&labelColor=222222)](#5-%EF%B8%8F-privacy-and-on-device-processing)

<a href="https://www.buymeacoffee.com/michelkerkmeester"><img src="https://raw.githubusercontent.com/MichelKerkmeester/skilled-agent-harness_spec-driven-loops/main/.github/buy-me-a-coffee.png" alt="Buy me a coffee" width="184" /></a>

**[Quick Start](#2--quick-start)** · [Features](#3--features) · [Skill and CLI](#4--skill-and-cli) · [Privacy](#5-%EF%B8%8F-privacy-and-on-device-processing) · [FAQ](#7--faq)

</div>

&nbsp;

## 1. 📝 OVERVIEW

You leave a meeting and the notes are waiting for you: what was decided, who does what and the exact words behind it.

Skilled Transcriber records your calls on your Mac, without a bot in the meeting. Speech recognition runs on the Mac by default, so your recordings and transcripts stay with you.

The same app types what you say in any text field, and it answers questions about every meeting you kept.

**What's inside**

- **Meetings** - all your meetings in folders, with your week on top
- **Calendar** - your day, week and month, with last time's decisions and open tasks beside each meeting
- **Notes and transcript** - a summary with decisions and action items, and a transcript that plays any line
- **Live recording** - your own notes beside the live transcript, and a recording that stops when the call ends
- **Chat** - ask across all your meetings and open the passage behind each answer
- **Templates** - decide what a note looks like, or let your AI agent make the template
- **People and Dictionary** - the app learns voices, names and the words it keeps mishearing
- **Dictation** - speak instead of typing, in any app
- **Agent skill and CLI** - recaps, action items and filing from Claude Code, OpenCode or Pi

&nbsp;

<p align="center">
  <img src="app/design-system/pages/meeting/screenshots/readme-overview.png" alt="A finished Quillet beta review with its summary, three decisions with play buttons and action items with their owners" width="900" />
</p>

&nbsp;

## 2. 🚀 QUICK START

### Install

You need an Apple Silicon Mac on macOS 14.2 or later. Some models need a newer macOS. To build the app you also need Xcode 26.6 with Swift 6.3 on macOS 26.

There is no ready-made download yet. You build the app yourself from this repository:

```bash
git clone https://github.com/MichelKerkmeester/skilled_meeting-transcriber-app.git
cd skilled_meeting-transcriber-app
bash scripts/app.sh build
bash scripts/app.sh install
```

Quit the app before you install. The old version is backed up first. When you open the app, a checklist takes you through the permissions and the model downloads.

&nbsp;

### Check the setup

From the repository root, check the build and then the live library:

```bash
bash scripts/app.sh status
bash sk-cli--skilled-transcriber/scripts/status.sh
```

The first command shows which version is installed. The second prints one line per area, and `FAIL` names the area that needs attention.

&nbsp;

### First task

Press **Start meeting**, talk and stop. The meeting opens with its transcript, and the model you choose writes the notes.

Then open this folder in your agent CLI and ask in plain words:

- `daily recap` - what was decided, with owners
- `what's open for me` - your open action items
- `file my new meetings` - your filing rules applied, after your yes

&nbsp;

## 3. ✨ FEATURES

Every screenshot uses invented data, so no real meeting or person appears in one. The [feature catalog](app/feature-catalog/feature-catalog.md) describes every feature in detail.

&nbsp;

### Meetings

Every meeting has one place: your folders, with this week above them. Click a meeting or a folder and a panel shows what is in it, while the list stays where it was.

<p align="center">
  <img src="app/design-system/pages/meetings/screenshots/readme-meetings.png" alt="The Meetings week of 7 to 13 December 2026 with its coloured meeting lines over the folder tree, and the Client projects folder panel with its total length, meetings per week and most often there" width="900" />
</p>

- **Your week at a glance** - seven days with each meeting in the colour of its folder. Join the next one from there
- **Search and filter** - find a meeting by its title, its words or the people in it
- **Folders inside folders** - open them in place, or choose one in the sidebar to see only that folder
- **Folder facts** - total time, meetings per week, who is there most often and what is still open

&nbsp;

### Calendar

See your day, week or month in one place. Choose a meeting to read what was agreed last time and which tasks are still open.

<p align="center">
  <img src="app/design-system/pages/calendar/screenshots/readme-calendar.png" alt="The week of 7 to 13 December 2026 with coloured meeting blocks and the Quillet weekly sync chosen, its last time and open tasks in the pane at the right" width="900" />
</p>

- **Fills your window** - a longer meeting takes more room and shows its people and folder
- **Coloured by folder** - you recognise a project before you read the title
- **Join from the block** - or open the notes when the meeting is over
- **Jump anywhere** - press the date to pick a month

&nbsp;

### A meeting: notes and transcript

The notes come first and the transcript is one tab away. Everything saves while you type.

<p align="center">
  <img src="app/design-system/pages/meeting/screenshots/readme-transcript.png" alt="A playing transcript line by Jordan Vale with its speaker name, the turns around it and the player at the foot" width="900" />
</p>

- **Notes you can act on** - a summary, decisions and action items you can tick
- **Hear the exact words** - press play on any line of the transcript
- **Name a voice once** - every line of that person follows, in later meetings too
- **A player that stays in sight** - change the speed, skip silence or listen to one speaker

&nbsp;

### Live recording and automatic stop

Record a call, or only your microphone when you sit in one room. Your notes stand beside the live transcript.

<p align="center">
  <img src="app/design-system/pages/meeting/screenshots/readme-recording.png" alt="A live meeting with own notes beside the live transcript, and a notice counting down the last 10 seconds before the recording stops" width="900" />
</p>

- **Write while you listen** - mark a moment or add a note without leaving the page
- **Stops when the call ends** - at once with Undo when the end is clear, or after a short countdown
- **Never guesses** - when the end is unclear, the recording goes on and the app asks
- **Throw it away** - stop and discard, and nothing is transcribed

&nbsp;

### Chat about your meetings

Ask what was decided, what is still open or what someone said last month.

<p align="center">
  <img src="app/design-system/pages/chat/screenshots/readme-chat.png" alt="A chat answer about the export path with its three numbered sources, the first source open with its passage and Play and Open buttons" width="900" />
</p>

- **You choose the scope** - all meetings, or only the folders, people and meetings you pick
- **Answers with sources** - each answer shows its passages. Play one or open it in the meeting
- **Beside your notes** - keep a meeting open while you ask about it
- **From answer to note** - send a useful answer to the meeting it belongs to

&nbsp;

### Templates, also made by AI

A template decides what your notes look like. It reads like a note itself, so you see what you get.

<p align="center">
  <img src="app/design-system/pages/templates/screenshots/readme-templates.png" alt="The Weekly client update template, made with AI, as Progress, Decisions, Open questions and Next steps blocks beside its Halvik launch example" width="900" />
</p>

- **Build with blocks** - add, move or copy a summary, decisions, tasks or a block of your own
- **See an example beside it** - filled in the way a real note would be
- **Let AI make one** - your agent checks and stores a template through the command line. It never overwrites one you have
- **Start from a ready-made one** - for a one to one, a stand-up, a hiring talk and more

&nbsp;

### People

Everyone you meet in one table, with how often you meet and how much they talk.

<p align="center">
  <img src="app/design-system/pages/people/screenshots/readme-people.png" alt="The People table with an unnamed voice first and Jordan Vale open on the Timeline tab, with a meeting search, month jumps and meetings grouped by week" width="900" />
</p>

- **Unknown voices first** - play a sample and give the voice a name
- **A panel per person** - recent meetings, open tasks, details and your own fields
- **A timeline you can search** - jump to last month, last year or any month

&nbsp;

### Dictionary

Teach the app the names and terms it gets wrong. It uses them in dictation and in every new transcript.

<p align="center">
  <img src="app/design-system/pages/dictionary/screenshots/readme-dictionary.png" alt="The Dictionary table with categories, heard forms and correction counts, and Brennix Labs open with a Client projects tag, two heard forms and a sentence from a meeting" width="900" />
</p>

- **One row per word** - with what the app heard and how often it corrected it
- **Suggestions from your own edits** - accept, decline or decide tomorrow
- **Import and export** - move your words to another Mac

&nbsp;

### Dictation with the notch

Hold a key, speak and the text appears where you type. It works in every app.

<p align="center">
  <img src="app/design-system/pages/dictations/screenshots/readme-dictation.png" alt="The Dictation listening bar around the camera notch at the top of the screen, with the dictated sentence standing in a message field" width="900" />
</p>

- **Your way to talk** - hold, double-tap for hands-free or press once to start and stop
- **A quiet indicator** - a small capsule, a thin bar or the area around the camera notch
- **Nothing gets lost** - every dictation stays in the list, ready to copy or paste again

&nbsp;

### Insights

How much of your week goes to meetings, and is it more or less than before?

<p align="center">
  <img src="app/design-system/pages/insights/screenshots/readme-insights.png" alt="Insights for 30 days with the meeting time story and its line chart, four period figures, daily activity and the people you meet with" width="900" />
</p>

- **One clear line first** - how your meeting time changed, with a chart under it
- **Your own set of cards** - choose which charts you see and drag them in your order
- **Safe to share** - a saved image holds figures only, never a name or a title

&nbsp;

### Models

Choose which model does which job: meetings, dictation, summaries and live captions.

<p align="center">
  <img src="app/design-system/pages/models/screenshots/readme-models.png" alt="The Meetings model job with Apple Speech in use, Parakeet on this Mac, and the hosted Voxtral row with Connect apart from the local models" width="900" />
</p>

- **Local by default** - models such as Parakeet and Whisper run on your Mac
- **Hosted only when you say so** - the app asks before any audio leaves your Mac
- **Compare first** - run two models on the same minute and see which words differ

&nbsp;

### Terminal

Run a shell or an AI agent next to your meetings, inside the app.

<p align="center">
  <img src="app/design-system/pages/terminal/screenshots/readme-terminal.png" alt="The Terminal shell with the meeting list beside it and the number 411 dropped into the transcriber-cli meetings get command" width="900" />
</p>

- **Drag a meeting in** - its number lands in the shell, ready for the next command
- **Agents know where to look** - your library and skills are linked for them
- **Off with Privacy** - while Privacy is on, no shell starts

&nbsp;

### And more

- **Search everything** - Command F finds meetings, dictations, chats, people and commands
- **Rewrite with your voice** - select text, say what should change and Quill does it
- **Next words while you type** - Cotypist suggests how your sentence goes on
- **Meeting alerts** - a full-screen notice before a meeting starts, with Join and Snooze
- **Bring your old meetings** - import audio files or your Granola notes
- **Screen clips** - record the screen with a meeting and keep it beside the notes
- **Siri and Shortcuts** - start app actions from the Shortcuts app

&nbsp;

## 4. 🔌 SKILL AND CLI

Your AI agent can work with your meetings too. Open this folder in Claude Code, OpenCode, Pi or any agent CLI that reads `AGENTS.md`, and the [skill](sk-cli--skilled-transcriber/SKILL.md) loads.

- **Daily and weekly recaps** - decisions first, with owners and sources
- **Open action items** - grouped by owner, yours first
- **Filing by your rules** - and a question when a meeting could go two ways
- **Folders and speakers** - create, rename and move, with a backup before each change
- **Safe edits** - a summary changes line by line, and your own notes stay as you wrote them

&nbsp;

### Slash commands

Ask in your own words or start with a command. They work in Claude Code when you open it in this folder. [Commands](commands/README.md) explains OpenCode and Pi.

| Command | What it does |
|---|---|
| [`/transcriber:doctor`](commands/transcriber/doctor.md) | Checks the whole setup and names each repair |
| [`/transcriber:local-skill`](commands/transcriber/local-skill.md) | Builds or checks your private local skill |
| [`/transcriber:recap`](commands/transcriber/recap.md) | Daily or weekly recap |
| [`/transcriber:actions`](commands/transcriber/actions.md) | Open action items per owner |
| [`/transcriber:file`](commands/transcriber/file.md) | Files new meetings by your rules |
| [`/transcriber:folders`](commands/transcriber/folders.md) | Reviews the folder structure and proposes changes |
| [`/transcriber:improve`](commands/transcriber/improve.md) | Checks and fixes one meeting |
| [`/transcriber:resummarize`](commands/transcriber/resummarize.md) | Regenerates many summaries |
| [`/transcriber:vocabulary`](commands/transcriber/vocabulary.md) | Finds misheard words |
| [`/transcriber:share`](commands/transcriber/share.md) | Puts a summary on the page you allowed |

&nbsp;

### The CLI

The binary sits inside the app bundle at `/Applications/Skilled Transcriber.app/Contents/MacOS/transcriber-cli`. It reads meetings, people and settings as JSON. It also changes folders, speaker names, templates and settings, each with a backup.

```bash
export PATH="/Applications/Skilled Transcriber.app/Contents/MacOS:$PATH"
transcriber-cli info
transcriber-cli meetings list --limit 10
transcriber-cli folders list
transcriber-cli templates list
transcriber-cli settings list --changed
transcriber-cli settings set call_end_countdown_seconds 15 --yes
```

Settings and templates are written only with `--yes`, and the folder commands show their plan with `--dry-run`. The [CLI capabilities](sk-cli--skilled-transcriber/references/cli-capabilities.md) list every command.

&nbsp;

## 5. 🔒 PRIVACY AND ON-DEVICE PROCESSING

- **On your Mac** - speech recognition runs on the device by default, and recordings and transcripts stay there
- **No bot** - nothing joins your call
- **No tracking** - the app sends no analytics, and Insights counts from the database on your Mac
- **Hosted models are optional** - if you choose one, the app sends only what that task needs, under the terms of that provider
- **Audio can clean itself up** - choose how long to keep it. This is off until you turn it on, and notes and transcripts always stay

&nbsp;

## 6. 🧭 HOW IT WORKS

1. **The app records** - it captures your microphone and the sound of the call, and writes the transcript and notes
2. **Your library keeps it** - meetings, folders and people live in `~/Library/Application Support/Skilled Transcriber/`
3. **The skill reads along** - your agent reads the library through the CLI and changes it only with your yes

Changes the CLI cannot make wait until the app is closed. They take a dated backup first. [Architecture](app/ARCHITECTURE.md) explains the parts in detail.

&nbsp;

## 7. ❓ FAQ

### Is my meeting content sent anywhere?

No, not by default. Transcription runs on your Mac and the library stays in the support folder above. A hosted provider you choose gets only the content its task needs.

### Does it join calls with a bot?

No. Skilled Transcriber records your microphone and system audio on your Mac. No meeting platform account is needed for a recording.

### Do I need an API key?

No API key is needed for on-device dictation or local transcription. The agent skill needs none either. Hosted providers are optional and need their own key or sign-in.

### What Mac does it need?

Skilled Transcriber runs on Apple Silicon with macOS 14.2 or later. Some models need macOS 15 or later. Apple Speech needs macOS 26.

### Can I use the skill without the app?

No. The skill reads the library the app keeps on disk. It also calls the CLI bundled inside the app. Install the app first and then open this folder in your agent CLI.

### Where do my settings and backups live?

The app, the CLI and the skill share one support folder on your Mac. A change the skill makes takes a dated backup first. Run `bash sk-cli--skilled-transcriber/scripts/status.sh` to check the library health.

### How do the README screenshots stay current?

Every screenshot is drawn from invented fixture data by the screenshot library. The files stand in `app/design-system/pages/` under the page they show. `scripts/checks/check_readme_images.py` fails when a README picture is missing or unlisted.

&nbsp;

## 8. 🙏 CREDITS

Skilled Transcriber is a fork of an open-source project by Pranav Hari under the MIT license. The app bundles third-party projects credited in full in the notices. They include FluidAudio, WhisperKit, MLX Swift, SwiftTerm and Inter.

Model families ship under their own licenses or terms. The Models page shows the terms for the model you pick. Full notices stand in [THIRD-PARTY-NOTICES](THIRD-PARTY-NOTICES).

&nbsp;

## 9. ⚖️ LICENSE

Our own code and documentation are licensed under the [Apache License 2.0](LICENSE). Copyright (c) 2026 Michel Kerkmeester. Upstream code stays under its MIT notice in [NOTICE](NOTICE).

Vendored Apache-2.0 components stay under Apache-2.0 with their notices intact. Downloaded models and model weights follow their own terms.

&nbsp;

## 10. 📚 RELATED DOCUMENTS

**Start here**

- [Feature Catalog](app/feature-catalog/feature-catalog.md) - what the app does with source anchors and tests
- [Design System](app/design-system/README.md) - every page and part with its picture and rules
- [User Guide](sk-cli--skilled-transcriber/references/user-guide.md) - your own steps in Skilled Transcriber and the skill
- [Skill](sk-cli--skilled-transcriber/SKILL.md) - workflow and rules for the agent skill
- [Commands](commands/README.md) - the ten slash commands and how each agent finds them
- [Roadmap](ROADMAP.md) - what is planned next and what stays out of scope

**App**

- [App README](app/README.md) - the developer and build front page
- [Architecture](app/ARCHITECTURE.md) - packages, targets, flows and the build
- [Manual Testing Playbook](app/manual-testing-playbook/manual-testing-playbook.md) - how each feature is checked by hand

&nbsp;
