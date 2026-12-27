# Pages

Every page of the app with its rules, its code and its pictures.

| Page | What it is for |
|---|---|
| [Meetings](meetings/README.md) | The Meetings page browses the meeting library and opens one meeting. |
| [Meeting](meeting/README.md) | One meeting shows its notes, transcript, player and people. |
| [Calendar](calendar/README.md) | Calendar shows recorded meetings and events by day, week and month. |
| [People](people/README.md) | People lists every stored voice and person and edits their details. |
| [Folders](folders/README.md) | Folders shows folders and meetings in one tree and files them by drag. |
| [Dictionary](dictionary/README.md) | Dictionary lists custom words, heard forms and corrections and reviews suggestions. |
| [Templates](templates/README.md) | Templates manages summary templates and edits their instructions and output layout. |
| [Dictations](dictations/README.md) | Dictations lists every dictation as a feed and recovers failed recordings. |
| [Insights](insights/README.md) | Insights tells the story of your meeting and dictation activity for a period. |
| [Chat](chat/README.md) | The Chat page answers questions about saved meetings and shares one conversation across its surfaces. |
| [Search](search/README.md) | Global search finds meetings, dictations, people and history from one panel. |
| [Terminal](terminal/README.md) | The Terminal page runs shells and agents beside a searchable list of recorded meetings. |
| [Models](models/README.md) | The Models page sets the model for each job and lists every model the app can use. |
| [Settings](settings/README.md) | Settings is a page of the main window that holds every preference and links to Models, Shortcuts and About. |
| [Shortcuts](shortcuts/README.md) | The Shortcuts page lists every app shortcut and lets you change the global ones. |
| [About](about/README.md) | The About page shows the app version, support links, licenses and acknowledgements. |
| [Onboarding](onboarding/README.md) | Setup opens on first start as one checklist of the steps your chosen use needs. |
| [Recording](recording/README.md) | The recording surfaces show the floating indicator, the meeting recorder card, live captions and the notch. |
| [Sidebar](sidebar/README.md) | The sidebar lists the app screens and meeting folders and changes the screen when you choose a row. |

## How a page folder works

- `README.md` is written by hand.
- `code/` links to the Swift files of the page.
- `screenshots/` holds the pictures as real files, and its README shows them all.
- `pages.json` names the code and the pictures of each page. Add a new file there, then run the script.
