<div align="center">

# Skilled Transcriber - Local Meeting Transcription for macOS

[![License](https://img.shields.io/github/license/MichelKerkmeester/skilled_meeting-transcriber-app?style=for-the-badge&color=7bd88f&labelColor=222222)](LICENSE)
[![Platform](https://img.shields.io/badge/platform-macOS%2014.2%2B-555555?style=for-the-badge&logo=apple)](https://www.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-6.3-f05138?style=for-the-badge&logo=swift&logoColor=white)](https://www.swift.org)
[![On-device](https://img.shields.io/badge/on--device-by%20default-5ad4e6?style=for-the-badge&labelColor=222222)](#5-%EF%B8%8F-privacy-and-on-device-processing)

<a href="https://www.buymeacoffee.com/michelkerkmeester"><img src="https://raw.githubusercontent.com/MichelKerkmeester/skilled-agent-harness_spec-driven-loops/main/.github/buy-me-a-coffee.png" alt="Buy me a coffee" width="184" /></a>

**[Quick Start](#2--quick-start)** · [Features](#3--features) · [Skill and CLI](#4--skill-and-cli) · [Privacy](#5-%EF%B8%8F-privacy-and-on-device-processing) · [FAQ](#7--faq)

</div>

&nbsp;

## 1. 📝 OVERVIEW

Skilled Transcriber records and transcribes your meetings on your own Mac. No bot joins the call. The sound is turned into text on the computer, and you choose which AI writes the notes: one on your Mac, or a service such as ChatGPT or Claude.

When the meeting ends, the notes are waiting for you: what was decided, who does what and the exact words behind it.

Every meeting then gets its place. Folders, your calendar, the people you meet and your own word list keep hundreds of meetings easy to find. The command line and the agent skill do the filing, recaps and task lists for you.

### It follows the whole meeting, on your Mac

Many meeting tools send a bot into your call or your sound to their servers. This one listens on your Mac.

- 🎙️ **Live text** - read along while people talk, with a speech model on your own Mac
- 👥 **Knows who speaks** - it keeps you and the others apart, recognises voices you named before and can show their names during the call
- 🔤 **Gets your words right** - names and terms from your dictionary are corrected in the live text too
- 🔎 **Finds it again** - search every meeting you recorded, or ask a question and play the exact words behind the answer

**Coming next:** a silent alert when someone says your name or another word you chose, and text from shared slides that you can search. See the [roadmap](ROADMAP.md).

**What's inside**

- **Live recording** - your own notes beside the live transcript, and a recording that stops when the call ends
- **Notes and transcript** - a summary with decisions and action items, and a transcript that plays any line
- **Meetings** - all your meetings in folders, with your week on top
- **Calendar** - your day, week and month, with last time's decisions and open tasks beside each meeting
- **People** - a card for everyone you meet, with details and your own fields
- **Dictionary** - teach the app the names and words it keeps mishearing
- **CLI and agent skill** - recaps, action items and filing from Claude Code, OpenCode or Pi
- **Templates** - decide what a note looks like, or let your AI agent make the template
- **Models** - on your Mac by default, hosted only when you say so
- **Insights** - see where your meeting time goes
- **Dictation and voice** - speak instead of typing, rewrite a text or control your Mac
- **Chat and Terminal** - ask across your meetings, or run a shell beside them

&nbsp;

<p align="center">
  <img src="app/design-system/pages/meetings/screenshots/readme-meetings.png" alt="The Transcriber window with its side navigation, the Meetings week of 7 to 13 December 2026 with its coloured meeting lines over the folder tree, and the Client projects folder panel with its total length, meetings per week and most often there" width="900" />
</p>

&nbsp;

## 2. 🚀 QUICK START

### Install

You need an Apple Silicon Mac on macOS 14.2 or later. Some models need a newer macOS. To build the app you also need macOS 26 or later with Xcode 26.6 or later.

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

### Live recording and automatic stop

Record a call, or only your microphone when you sit in one room. Your notes stand beside the live transcript.

<p align="center">
  <img src="app/design-system/pages/meeting/screenshots/readme-recording.png" alt="A live meeting with own notes beside the live transcript, and a notice counting down the last 10 seconds before the recording stops" width="900" />
</p>

- **Write while you listen** - mark a moment or add a note without leaving the page
- **Starts when the call starts** - the app notices a call and offers to record. Meetings from your calendar can start by themselves
- **Stops when the call ends** - at once with Undo when the end is clear, or after a short countdown
- **Never guesses** - when the end is unclear, the recording goes on and the app asks
- **Pause and continue** - also after the meeting ended, in the same transcript
- **Record the screen too** - pick a window or a display and play it back beside the notes
- **Clean sound** - removes the echo of your speakers and keeps you and the others apart
- **Throw it away** - stop and discard, and nothing is transcribed

&nbsp;

### A meeting: notes and transcript

The notes come first and the transcript is one tab away. Everything saves while you type.

<p align="center">
  <img src="app/design-system/pages/meeting/screenshots/readme-overview.png" alt="A finished Quillet beta review with its summary, three decisions with play buttons and action items with their owners" width="900" />
</p>

<p align="center">
  <img src="app/design-system/pages/meeting/screenshots/readme-transcript.png" alt="A playing transcript line by Jordan Vale with its speaker name, the turns around it and the player at the foot" width="900" />
</p>

- **Notes you can act on** - a summary, decisions and action items with an owner and a due date
- **Write as in a document** - headings, lists, tables, checkboxes and code, saved while you type
- **Hear the exact words** - press play on any line of the transcript
- **Name a voice once** - the app recognises that person in later meetings and suggests a name when it isn't sure
- **A player that stays in sight** - change the speed, skip silence or listen to one speaker
- **Do it again** - transcribe with another model or write the notes with another template
- **Related meetings** - see what else you discussed with the same people
- **Export** - save notes, the transcript or both as Markdown or PDF

&nbsp;

### Meetings

Every meeting has one place: your folders, with this week above them. Click a meeting or a folder and a panel shows what is in it, while the list stays where it was.

<p align="center">
  <img src="app/design-system/pages/meetings/screenshots/meetings-2.png" alt="The Meetings page with the Zorvane quarterly planning chosen in its folder, and a panel with its summary, two decisions and two open action items" width="900" />
</p>

- **Your week at a glance** - each meeting in the colour of its folder. Empty days stay out of the way, past days can hide too, and you join the next one from there
- **Folders inside folders** - drag meetings and folders where they belong, or choose one in the sidebar to see only that folder
- **Folder facts** - total time, meetings per week, who is there most often and what is still open
- **Search and filter** - find a meeting by its title, its words or the people in it
- **Follow-up meetings** - start one from an earlier meeting and its notes come along into the new summary
- **Split a long recording** - cut one recording into separate meetings, by time or by silence
- **One activity list** - meetings, dictations and rewrites of a day together

&nbsp;

### Calendar

See your day, week or month in one place. Choose a meeting to read what was agreed last time and which tasks are still open.

<p align="center">
  <img src="app/design-system/pages/calendar/screenshots/readme-calendar.png" alt="The week of 7 to 13 December 2026 on the Calendar page, with the calendar column listing its calendars, blocks coloured by their own calendar and the Quillet weekly sync chosen, its folder, last time and open tasks in the panel at the right" width="900" />
</p>

- **Room to scroll** - a longer meeting takes more room, the hours scroll, and a tall block shows its people and folder
- **Coloured by calendar** - you recognise the calendar before you read the title
- **Join from the block** - or open the notes when the meeting is over
- **Jump anywhere** - the small month in the calendar column picks a day, and the date title opens it while the column is folded
- **Your calendars** - the column lists every calendar on your Mac and in your accounts, and you choose which ones show on the page
- **Events without a meeting** - a switch in the column also shows timed events without a meeting link, quieter than meetings
- **Make and move events** - add an event, edit it, copy it or drag it to a new time. The app asks before it writes, and a written change can be taken back
- **Alerts you can't miss** - a full-screen notice before a meeting, with Join, Snooze and a sound you choose

&nbsp;

### People

Everyone you meet in one table, with how often you meet. Open a person to see what you know about them, and add what you want to remember.

<p align="center">
  <img src="app/design-system/pages/people/screenshots/readme-people.png" alt="The People table with an unnamed voice first and Jordan Vale open on the Timeline tab, with a meeting search, month jumps and meetings grouped by week" width="900" />
</p>

- **Unknown voices first** - play a sample and give the voice a name
- **A card per person** - talk time, time together, open tasks, recent meetings and your own note
- **Details** - job title, company, department, location with local time, birthday, pronouns, languages, email and phone
- **Your own fields** - add any field to a person, such as a Slack name or a team, and remove it when you no longer need it
- **A timeline you can search** - jump to last month, last year or any month
- **Voices under your control** - play or delete each stored voice sample, or let the app forget a voice
- **Tidy up** - merge two entries of one person, and get name suggestions for voices in older meetings

&nbsp;

### Dictionary

Teach the app the names and terms it gets wrong. It uses them in dictation and in every new transcript.

<p align="center">
  <img src="app/design-system/pages/dictionary/screenshots/readme-dictionary.png" alt="The Dictionary table with categories, heard forms and correction counts, and Brennix Labs open with a Client projects tag, two heard forms and a sentence from a meeting" width="900" />
</p>

- **One row per word** - with its category, what the app heard and how often it corrected it
- **Tags** - group words by project or client, and change many words at once
- **Several heard forms** - one word can catch every way the app mishears it
- **Your own strictness** - set per word how close a match has to be
- **Suggestions from your own edits** - accept, decline or decide later
- **See it in your meetings** - each word shows the sentences where it was used
- **Import and export** - move your words to another Mac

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
- **Choose your default** - one template for every new meeting, and another when you need it
- **Import and export** - share your templates or move them to another Mac

&nbsp;

### Models

Choose which model does which job: meetings, dictation, summaries and live captions.

<p align="center">
  <img src="app/design-system/pages/models/screenshots/readme-models.png" alt="The Meetings model job with Apple Speech in use, Parakeet on this Mac, and the hosted Voxtral row with Connect apart from the local models" width="900" />
</p>

- **Local by default** - models such as Parakeet, Whisper and Voxtral Mini run on your Mac
- **Many languages** - choose a model for your language, or let it detect the language
- **Notes from the model you like** - Gemma on your Mac, Ollama, LM Studio, ChatGPT, OpenAI, Claude or your own server
- **Hosted only when you say so** - audio leaves your Mac only for a hosted model you choose
- **Compare first** - run two models on the same minute and see which words differ

&nbsp;

### Insights

How much of your week goes to meetings, and is it more or less than before?

<p align="center">
  <img src="app/design-system/pages/insights/screenshots/readme-insights.png" alt="Insights for 30 days with the meeting time story and its line chart, four period figures, daily activity and the people you meet with" width="900" />
</p>

- **One clear line first** - how your meeting time changed, with a chart under it
- **Who you meet with** - a ranking of the people who take most of your meeting time
- **Your words** - how much you dictate, in which apps and which words you use most
- **Achievements** - badges for meetings, hours, words and streaks
- **Your own set of cards** - choose which charts you see and drag them in your order
- **Safe to share** - a saved image holds figures only, never a name or a title

&nbsp;

### Dictation with the notch

Hold a key, speak and the text appears where you type. It works in every app.

<p align="center">
  <img src="app/design-system/pages/dictations/screenshots/readme-dictation.png" alt="The Dictation listening bar around the camera notch at the top of the screen, with the dictated sentence standing in a message field" width="900" />
</p>

- **Your way to talk** - hold, double-tap for hands-free or press once to start and stop
- **Text while you speak** - with a live model, words appear before you finish
- **Clean text** - drops "uh" and "um", and AI can tidy the rest with your own instructions
- **Fits the app** - set capitals and the final period per app
- **A quiet indicator** - a small capsule, a thin bar or the area around the camera notch
- **No noise** - pauses your music or mutes the sound while you talk
- **Voice notes** - record a thought without pasting it anywhere
- **Nothing gets lost** - every dictation stays in the list, and a failed one can be tried again

&nbsp;

### Chat about your meetings

Ask what was decided, what is still open or what someone said last month.

<p align="center">
  <img src="app/design-system/pages/chat/screenshots/readme-chat.png" alt="A chat answer about the export path with its three numbered sources, the first source open with its passage and Play and Open buttons" width="900" />
</p>

- **You choose the scope** - all meetings, or only the folders, people and meetings you pick
- **Answers with sources** - each answer shows its passages. Play one or open it in the meeting
- **Beside your notes** - keep a meeting open while you ask about it
- **Add files** - ask about a PDF, an image or a text file together with your meetings
- **Skills and ready-made questions** - for next steps, a follow-up email or a weekly recap, and you can write your own
- **From answer to note** - send an answer to its meeting, or save it as Markdown or PDF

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

### Work by voice in any app

- **Control your Mac** - say a task and the app clicks, types and scrolls for you, one step at a time. This is experimental

&nbsp;

### And the rest

- **Search everything** - Command F finds meetings, dictations, chats, people and commands
- **Everything from the keyboard** - Command K shows every action on the page
- **Privacy mode** - one switch keeps new activity temporary. Only meetings and their recordings are saved
- **Do not share** - mark a meeting and the app will not export it, and tells every AI that reads it not to pass it on
- **Undo a delete** - for eight seconds a notice offers Undo, and the meeting, folder or word comes back
- **Bring your old meetings** - import audio files, Granola exports, notes and transcripts
- **Automatic export** - each finished meeting lands in a folder you choose, as Markdown, PDF or both
- **Run your own script** - start one after every meeting
- **Menu bar** - see your next meetings, record and switch models without opening the app
- **Siri and Shortcuts** - start and stop a recording or dictation, or hear your last notes
- **Make it yours** - order the sidebar, zoom from 67 to 200 percent and choose the theme of the meeting alert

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

- **On your Mac** - speech recognition runs on the device by default, and recordings and the library are stored there
- **Summaries** - ChatGPT writes meeting notes by default. Once you sign in it receives the transcript, your written notes and the names of the people. Choose Gemma to keep that on your Mac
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

Transcription runs on your Mac by default and the library is stored in the support folder above. Meeting notes are written by ChatGPT by default, so once you sign in, the transcript goes to ChatGPT for the title and the summary, with your written notes and the names of the people. Choose Gemma on your Mac as the summary model to keep that on your Mac. Chat sends what it reads to the model you choose for it. A hosted model, iCloud sync and a calendar account get only the content their task needs.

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

Every screenshot is drawn from invented fixture data by the screenshot library. The files stand in `app/design-system/pages/` under the page they show. `scripts/checks/check_readme_images.py` fails when a README picture is missing, unlisted, moving or out of date.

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
- [Changelogs](changelog/README.md) - what changed in the app and in each skill
- [Roadmap](ROADMAP.md) - what is planned next and what stays out of scope

**App**

- [App README](app/README.md) - the developer and build front page
- [Architecture](app/ARCHITECTURE.md) - packages, targets, flows and the build
- [Manual Testing Playbook](app/manual-testing-playbook/manual-testing-playbook.md) - how each feature is checked by hand

&nbsp;
