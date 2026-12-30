---
title: "Coverage list: every surface and the phase that makes it testable"
description: "Every page, dialog, menu, panel and floating window of the app with the actions a person can do there, and the phase of packet 158 that makes it testable by a bot."
trigger_phrases:
  - "cli app usage coverage list"
  - "coverage list every page dialog menu panel"
  - "packet 158 coverage"
importance_tier: "normal"
contextType: "implementation"
---

# Coverage list — packet 158-cli-app-usage

Every page, dialog, menu, panel and floating window of the app, with the actions a person can do
there, drawn from the feature catalog (`app/feature-catalog/`, 268 entries in 16 categories) and
the design-system page list (`app/design-system/pages/`), and the phase of this packet that makes
it testable by a bot. Phase numbers refer to this packet's phase map. "Stand-in" marks a surface
whose real action is refused in bot mode (phase 007) and replaced by an invented answer.

## 1. Pages (main window and its destinations)

| Surface | Kind | Actions a person can do (catalog entries) | Phase |
|---|---|---|---|
| Meetings list and folder browser | page | open folders, filter, sort, search the list, select rows, keyboard actions, drag meetings and folders, context menus (`meetings-screen`, `folder-browser`, `meeting-filters`, `meetings-list-keyboard`, `meeting-folders`) | 002 read/click, 003 drag, 004 menus |
| Today overview | page | expand sections, open a meeting, quiet-day states (`today-overview`) | 002, 003 |
| Meetings activity feed | page | scroll the feed, open an entry (`meetings-activity`) | 002, 003 scroll |
| Meeting detail | page | rename the title, edit notes, switch transcript/notes/AI summary, play the recording, label speakers, add people, related meetings, split, re-transcribe, Do not share (`meeting-detail`, `meeting-title-edit`, `meeting-notes`, `transcript-view`, `recording-player`, `name-a-speaker`, `meeting-participants`, `related-meetings`, `split-recording`, `re-transcription`, `do-not-share`) | 002-005; recording playback with stand-in audio 007 |
| Rich text notes editor | part of page | type, format, undo (`rich-text-editor`, `meeting-notes`) | 003 type/keys |
| Calendar | page | switch day/week, drag events, open the day panel, guests, repeat (`calendar-day`, `calendar-screen-*` tests) | 003 drag, 004 panels; calendar write stand-in 007 |
| Chat | page | open sessions, ask, quick actions, citations, attachments, model picker, export (`meeting-chat`, `chat-sessions`, `chat-quick-actions`, `chat-citations`, `chat-attachments`, `chat-model-picker`, `chat-export`) | 002-004; model answers stand-in 007 (no network) |
| Dictations history | page | list, replay, delete, re-dictate (`dictations-history`, `failed-dictations`) | 002, 003; mic stand-in 007 |
| Dictionary | page | search, sort, filter, tags, add/edit/remove words, import/export, bulk actions (`dictionary-screen`, `dictionary-search-sort`, `dictionary-tags`, `dictionary-bulk-actions`, `dictionary-import-export`) | 002-005 |
| People | page | list people, open a person, voice samples, forget voices, calibration (`people-page`, `people-directory`, `voice-samples`, `forget-voices`, `voice-match-calibration`) | 002-004 |
| Insights | page | word analytics, cards, share (`insights`, `insights-word-analysis`, `word-analytics`, `insights-share`, `contribution-milestone`) | 002-004; share stand-in 007 |
| Templates | page | manage templates, export/import (`meeting-templates`, `templates-manager`, `template-export-import`) | 002-004 |
| Models | page (Settings section) | choose backends, download models, language (`models-page`, `model-downloads`, `whisper-language`, `bodhan-language`) | 002-004; downloads stand-in 007 (no network) |
| Shortcuts | page (Settings section) | read and change shortcuts (`shortcuts-screen`, `dictation-hotkey`, `custom-paste-shortcut`) | 002-004 |
| Settings | page (Settings section) | every settings row, sections, search (`settings-window`, `permissions`, `privacy-mode`, `theme`, `sound-effects`, `storage-usage`, `launch-at-login`) | 002-005; permission asks stand-in 007 |
| About | page (Settings section) | read version, acknowledgements, What's New (`about-screen`, `whats-new`, `updates`) | 002-004; update check stand-in 007 |
| Search (Command-K) | sheet on main window | type a query, arrow through results, open a result (`global-search`, `search-results`) | 003 type/keys, 004 sheets |
| Sidebar | part of every page | navigate destinations, drag groups, overlay at narrow widths, context menus (`sidebar`, `sidebar-order`, `sidebar-overlay`) | 002 navigate, 003 drag, 004 menus |
| Onboarding | page (first launch) | permission gate, tour (`onboarding`, `onboarding-permissions`, `feature-tour`, `accessibility-guide`) | 004; permission prompts stand-in 007 |
| Recording (live meeting) | floating window | start/stop, pause/resume, live transcript, hide window, quick note (`start-stop-meeting`, `pause-resume-recording`, `live-transcript`, `hide-recording-window`, `quick-note`, `capture-mode`) | 003-004 with stand-ins; capture itself refused 007 |
| Agent terminal | floating window | open, type, run (`agent-terminal`) | 003 type; command execution stand-in 007 |

## 2. Dialogs, sheets and confirms

| Surface | Kind | Actions a person can do | Phase |
|---|---|---|---|
| Search sheet (Command-K) | sheet | see 1 | 004 |
| Settings window | window | see 1 | 004 |
| Meeting people sheet | sheet | add/remove people, find participants (`meeting-participants`) | 004 |
| Person card / details | popover | open from faces, edit person (`meeting-contacts`, `person-details-view`) | 004 |
| Import files sheet | sheet | pick files, preview, confirm (`import-files`, `audio-file-import`, `granola-import`) | 004; import writes only into the throwaway library |
| Permission guides | panel | read, open System Settings (`permissions`, `onboarding-permissions`, `accessibility-guide`) | 004; opening System Settings refused 007 |
| Clear history confirm | dialog | confirm or cancel (`clear-history`) | 004 |
| Discard recording confirm | dialog | confirm or cancel (`discard-recording`) | 004 |
| Forget voices confirm | dialog | confirm or cancel (`forget-voices`) | 004 |
| Re-transcription confirm | dialog | choose model, confirm (`re-transcription`) | 004; model run stand-in 007 |
| Split recording dialog | dialog | pick the split point (`split-recording`) | 004 |
| Export meeting / chat / insights | sheet | choose format, export (`meeting-export`, `chat-export`, `insights-share`, `auto-export`) | 004; export outside the home refused 007 |
| MedASR terms | dialog | read, accept (`med-asr-terms`, `model-terms`) | 004 |
| Model download confirms | dialog | confirm a download (`model-downloads`) | 004; download refused 007 |
| Update available dialog | dialog | read, later or install (`updates`) | 004; install refused 007 |
| Diagnostic incident report | sheet | read, send (`diagnostics`) | 004; send refused 007 (no network) |
| Dictionary suggestion prompt | floating panel | accept or dismiss a suggested word (`dictionary-suggestions`) | 004 |

## 3. Menus

| Surface | Kind | Actions a person can do | Phase |
|---|---|---|---|
| Application menus (menu bar) | native menus | every menu item, shortcuts (`app-menus`) | 004 (read via tree; native menu tracking stand-in 007) |
| Menu bar icon menu | menu | open the app, quit, recording state (`menu-bar-icon`, `menu-bar-menu`) | 004 |
| Custom Menu panel (pull-downs, pop-ups) | floating panel | open a trigger, filter rows, choose, footer actions (`custom-menu-panel`) | 004 via `TranscriberMenuTriggerRegistry` |
| Command-K panel | floating panel | type, choose an action (`global-search`) | 003 type, 004 |
| Item context menu (right click) | floating panel | right click a row, choose (`item-context-menu`) | 003 right click, 004 via `TranscriberSecondaryClickRegistry` |
| Chat model picker, quick actions | menus | choose a model, run a quick action (`chat-model-picker`, `chat-quick-actions`) | 004 |
| Related meetings menu | menu | open a related meeting or folder (`related-meetings`) | 004 |
| Sidebar and row context menus | menus | rename, file, delete (`meeting-folders`, `meetings-screen`) | 003 right click, 004 |

## 4. Floating windows and panels

| Surface | Kind | Actions a person can do | Phase |
|---|---|---|---|
| Menu panel window (`TranscriberMenuPanelWindow`) | NSPanel | see 3 | 004 |
| Hover tip window (`TranscriberHoverTipWindow`) | NSPanel | hover a cut name, read the whole text (`sidebar-full-names` packet 142) | 003 hover |
| Notch indicator (`NotchIndicatorPanel`) | NSPanel | read recording state (`notch-indicator`) | 004; recording stand-in 007 |
| Floating indicator (`InteractiveFloatingPanel`) | NSPanel | read state, stop (`floating-indicator`, `indicator-style`) | 004; stand-in 007 |
| Floating transcript | panel | read live text (`floating-transcript`) | 004; stand-in 007 |
| Meeting display panel ("Meeting now", `MeetingDisplayPanel`) | NSPanel | read the live meeting, open it (`meeting-detection` category) | 004; detection stand-in 007 |
| Detected meeting prompt | notification panel | record or dismiss (`detection-notification`) | 004; stand-in 007 |
| Marauder's Map countdown | floating window | read the countdown (`marauders-map`) | 004 |
| Cursor overlay | overlay | see computer-use (excluded below) | excluded |

## 5. Surfaces refused or stand-in in bot mode (phase 007 proves each)

| Surface | Why | Stand-in |
|---|---|---|
| Microphone capture, dictation hotkey recording (`meeting-microphone`, `dictation-hotkey`, `push-to-talk`, `streaming-dictation`, `buffered-live-preview`) | no microphone in bot mode | invented audio buffer; the recorder refuses with exit 13 |
| System audio capture, screen recording, screen source picker (`system-audio-capture`, `screen-recording`, `screen-source-picker`, `core-audio-tap`) | no capture grants in bot mode | refused with exit 13 |
| Calendar write, guests, repeat (`calendar-write-tests`, `calendar-day`) | no calendar write | `CalendarWriter` stand-in refuses; reads return invented events |
| Calendar account sign-in (Google) (`google-calendar-account`, `calendar-access`) | no network, no keys | refused with exit 13 |
| Summary backends that call out (Anthropic, OpenAI, Mistral, custom endpoint, Ollama/LM Studio) (`summary-backend` category) | no network, no keys | on-device stand-in answer; sends refused with exit 13 |
| Transcription model downloads (`model-downloads`) | no network | refused with exit 13; catalog stand-in |
| Meeting hook, auto-export, iCloud sync, iPhone bridge (`meeting-hook`, `auto-export`, `icloud-sync`, `iphone-bridge`, `sync-origin`) | no outside writes, no network | refused with exit 13 |
| Mail, ClickUp, Notion placement | outside tools | no command exists; any export path refused with exit 13 |
| Keychain reads (`credential-vault`) | no keys in bot mode | in-memory vault (the `SpeedCredentialVault` pattern) |
| Computer-use agent and browser automation (`computer-use-*`) | drives other apps, needs network and screen capture | excluded from bot mode entirely; the mode has no screen capture |
| Launch at login, Sparkle updates (`launch-at-login`, `updates`) | machine-global writes | refused with exit 13 |

## 6. Command-line surfaces (already testable today, kept working)

The existing `transcriber-cli` commands (catalog category `command-line`, 45 entries) keep their
own tests; this packet adds the `bot` group beside them and phase 008 adds catalog and playbook
entries for it. The existing `ui` group (`ui-inspection`) keeps its rules unchanged: it drives the
running app only, and this packet adds no new door into it.
