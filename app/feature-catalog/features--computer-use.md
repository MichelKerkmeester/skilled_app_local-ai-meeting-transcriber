---
title: "Skilled Transcriber app: COMPUTER USE"
description: "Feature catalog for the COMPUTER USE category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "computer use agent"
  - "computer use command"
  - "let Skilled Transcriber use my mac"
  - "Skilled Transcriber controls another app"
  - "computer use actions"
  - "computer use tools"
  - "click and type on my mac"
  - "browser actions for computer use"
  - "cursor overlay"
  - "computer use cursor"
  - "where is Skilled Transcriber clicking"
  - "Skilled Transcriber pointer marker"
  - "questions during a run"
  - "computer use question"
  - "Skilled Transcriber asks which option"
  - "answer a computer use question"
  - "computer use settings"
  - "planner model settings"
  - "computer use timeout"
  - "on-device planner setting"
  - "on-device planner"
  - "local computer use planner"
  - "computer use planner backend"
  - "computer use planner model"
  - "browser automation"
  - "chrome tabs in computer use"
  - "page text from chrome"
  - "navigate browser tab"
---

# Skilled Transcriber app: COMPUTER USE

## Computer use agent

The computer use agent observes the active screen and runs one tool action at a time until a spoken task is done or stopped.

A person holds the "Hold for a computer use command" shortcut and speaks a command. Skilled Transcriber records the command, transcribes it and plans the steps in the current app.

### How It Works

Skilled Transcriber records the command from the "Hold for a computer use command" shortcut and transcribes the audio. It first checks whether the command is a Skilled Transcriber settings request. If not, it checks Screen Recording access and calls `run` on a `ComputerUsePlannerRuntime` when access is granted.

The runtime observes the active window, sends the command, the step number, the window state and the earlier tool results to the planner and receives one tool call. `ComputerUsePlannerClient` builds that request in `planNextTool` and sends it to the planner model. `ComputerUseToolExecutor` performs the call. After a change the runtime observes again and compares the window state. A repeated action with no visible change stops the run.

The loop ends when the planner returns `finish` or `fail`, when it reaches the step limit, when the execution timeout expires, when the runtime reports a failure or when the user stops the run. The result is one of `done`, `timedOut`, `needsConfirmation`, `failed` or `cancelled`. A tool call that needs confirmation returns `needsConfirmation` before the action runs. The floating indicator shows short states such as "Reading screen", "Clicking" and "Typing", then a final state such as "Done", "Failed" or "Cancelled".

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/computer-use-planner-runtime.swift` | Handler | line 32: ComputerUsePlannerRuntime runs the observe, plan and act loop. |
| `native/sources/native-app/computer-use-planner-client.swift` | Shared | Sends each plan request to the selected model and decodes one native tool call. |
| `native/sources/native-app/computer-use-executor.swift` | Shared | Performs the selected tool call against the screen or an accessibility element. |
| `native/sources/native-app/computer-use-observation.swift` | Shared | Captures the window, screenshot, accessibility elements, selection and cursor. |
| `native/sources/native-app/controller.swift` | Handler | Starts the command recording, runs the runtime and presents the result. |
| `native/sources/native-app/shortcuts-view.swift` | Handler | Shows the "Hold for a computer use command" row with its key cap and switch. |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/computer-use-planner-tests.swift` | Automated test | Exercises `ComputerUsePlannerRuntime` result statuses and tool call handling. |

### Related

- Origin: upstream
- [Computer use actions](#computer-use-actions) - The actions the agent can choose.
- [Computer use settings](#computer-use-settings) - The planner, model and timeout controls.

## Computer use actions

The computer use actions are the screen reads, clicks, typing, key presses, scrolling, dragging and browser calls that Skilled Transcriber can run on the Mac.

The planner chooses one action per step from this catalog. A person sees the action happen in the target app.

### How It Works

#### The catalog and the executor

`ComputerUseToolRegistry` holds the `definitions` array. Each entry names a tool, describes it, gives its argument schema and records a risk policy and a flag that marks a change. `nativeToolDefinitions` turns the entries into the function definitions that the planner model receives. The catalog covers app and window reads, `launch_app`, `move_cursor`, `click_element`, `click_point`, `perform_secondary_action`, `edit_text`, `set_value`, `type_text`, `paste_text`, `press_key`, `hotkey`, `scroll` and `drag`. It also carries the browser tab, navigation and page calls. The catalog ends with `finish` and `fail`.

`ComputerUseToolExecutor` runs each call. The `execute` method checks `validationFailure` and `requiresConfirmation` before it dispatches. Element calls resolve an `element_id` or `element_index` from the latest observation. A single left click presses the element through Accessibility. Two clicks or the right button use the mouse in the middle of the element. Coordinate calls use the `screenshot_id` of the current screenshot. Text entry activates the named app and can focus the observed element first. Paste writes the text to the clipboard and restores the earlier contents.

#### Confirmation

`edit_text` is prepared by `ComputerUseTextEditing` before the runtime applies the edit. A coordinate click with no label, a risky target label, Command with Q, W, Return, Enter, Delete or Backspace, the actions `AXConfirm` and `AXDelete` and an unsafe URL each need confirmation. The executor returns `needsConfirmation` for those calls before it acts, except that an unsafe URL fails `validationFailure` first and comes back as `unsupported`. The executor does not run `edit_text` itself.

`ComputerUseActionRisk` holds the words, in English and Dutch. The label comes from the model, so the executor also reads the control on the screen before a click, a secondary action or a text entry that clicks its field first. It tests the title, the description and the help of the nearest button, link or menu item at that place. For a text entry it reads the field itself first and what lies over the middle of the field after the named app is in front, so a window of another app does not decide. The value is not read, so a click in a text that holds the word "send" goes on. Confirmation ends the run with **Confirm**. There is no button to go on, so the person does that last step by hand.

#### What the stop does not catch

The stop has limits. A plain Return is never stopped, also not one that comes from a line break in `type_text`, and in some apps that sends a message. A button without any text of its own, a control the app does not describe to Accessibility, a drag without a risky label and a send shortcut of one app, such as Command-Shift-D in Mail, are not recognized either.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/computer-use-tool-registry.swift` | Shared | line 82: ComputerUseToolRegistry declares each tool, its schema and its risk policy. |
| `native/sources/native-app/computer-use-executor.swift` | Handler | Performs each tool call against the screen or an accessibility element. |
| `native/sources/native-app/computer-use-action-risk.swift` | Shared | Holds the risky words and keys and judges the control on the screen. |
| `native/sources/native-app/computer-use-planner-types.swift` | Shared | Defines the tool names, arguments, validation and confirmation rules. |
| `native/sources/native-app/computer-use-browser-automation.swift` | Shared | Runs the browser tab, navigation and page read calls. |
| `native/sources/native-app/writing-service.swift` | Shared | Prepares an `edit_text` call from an observed editable field. |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/computer-use-planner-tests.swift` | Automated test | Checks the tool schemas, the native definitions and the decoded tool calls. |
| `native/tests/transcriber-tests/computer-use-action-risk-tests.swift` | Automated test | Checks which controls, keys and actions stop a run, with and without a label. |
| `native/tests/transcriber-tests/computer-use-executor-tests.swift` | Automated test | Checks paste, scroll, stale element and browser URL behavior. |

### Related

- Origin: upstream
- [Computer use agent](#computer-use-agent) - The loop that chooses one action per step.
- [Browser automation](#browser-automation) - The browser tab, navigation and page calls.

## Cursor overlay

The cursor overlay holds the shared marker for a computer use action and lets the floating indicator decide when to show it.

The spoken words appear before the actions. Concrete action statuses such as Typing can then replace them. Cursor feedback cannot replace the indicator or its ✕ while the run is stoppable.

### How It Works

`ComputerUseCursorOverlay` holds the shared marker. `ComputerUseToolExecutor` calls its `show` method with an element frame or a screenshot coordinate for an element click, a point click, a drag, an element scroll, a pointer move, a text field focus and a secondary action. The marker appears before the action for the element click, the point click and the secondary action. For the text field focus it appears before the click into the field. The element scroll and the pointer move show the marker after their action. A drag shows it at the start and at the end.

When the floating indicator is attached, `show` passes the point and label to `showComputerUseCursor`. The spoken words appear before the actions. Concrete action statuses such as Typing can then replace them. Cursor feedback cannot replace the indicator or its ✕ while the run is stoppable. That method returns without a marker unless the indicator is idle and no cancellation control is active. With a notch indicator and no cancellation control, it shows the label as the notch status, or "Computer use" when no label came.

When no indicator is attached, the overlay uses a fallback borderless panel at the point. The panel ignores mouse events. The view draws a blue ring around a white center. The panel hides itself after a delay. The controller calls `hideComputerUseCursor` on the indicator when a run ends.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/computer-use-cursor-overlay.swift` | Handler | line 8: ComputerUseCursorOverlay places the marker at a point and hides the fallback panel after a delay. |
| `native/sources/native-app/computer-use-executor.swift` | Handler | Calls the overlay for the pointer and element actions. |
| `native/sources/native-app/floating-indicator-controller.swift` | Handler | Shows the marker in the floating pill or the label as the notch status, with "Computer use" as the fallback, and keeps the Stop control in place. |
| `native/sources/native-app/controller.swift` | Handler | Attaches the indicator and hides its marker when a run ends. |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/computer-use-planner-tests.swift` | Automated test | Checks that the cursor marker does not replace the stationary Stop control during a run. |

### Related

- Origin: upstream
- [Computer use agent](#computer-use-agent) - The run that drives the marker.
- [Computer use actions](#computer-use-actions) - The actions that show the marker.

## Questions during a run

Questions during a run ask the user to pick or type a missing choice before the spoken command continues.

A person meets the question in the floating indicator or under the notch while a spoken Skilled Transcriber settings request waits for an answer.

### How It Works

The settings planner can choose `ask_user_question` when it needs a missing choice. `ComputerUseSettings` handles that call in its `run` method, validates the question and calls the `ask` handler. The controller sets the status "Waiting for your answer", records a trace event and passes the question to `ComputerUseQuestionPresenter`.

`ComputerUseQuestion` holds the question text and a list of options. Its `validate` method requires 2 to 4 distinct options and rejects an empty question, an empty option, fewer than 2 options, more than 4 options and duplicate options. The view shows "Your answer", one button per option, "Or type your answer", "Cancel" and "Submit". Submit stays disabled while the typed answer is empty. Cancel throws `CancellationError`.

The presenter's `ask` method suspends the tool call with a continuation. It dismisses the question before it resumes the call. A second answer is ignored. Cancellation dismisses the question once. The floating indicator reuses its window for the question and restores the earlier position when the question closes. The notch shows the same view with a collapse control.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/computer-use-question.swift` | Handler | line 53: ComputerUseQuestionPresenter suspends a tool call until the user answers or cancels. |
| `native/sources/native-app/computer-use-settings.swift` | Handler | Handles the ask_user_question call and waits for the answer. |
| `native/sources/native-app/controller.swift` | Handler | Sets the waiting status and presents the question through the indicator. |
| `native/sources/native-app/floating-indicator-controller.swift` | Handler | Renders the question in the floating pill and restores its earlier position. |
| `native/sources/native-app/notch-indicator-controller.swift` | Handler | Renders the question under the notch with a collapse control. |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Automated test | Checks that a question answers once, dismisses once and cancels when the run stops. |

### Related

- Origin: upstream
- [Computer use settings](#computer-use-settings) - The settings requests that can ask a question.
- [Computer use agent](#computer-use-agent) - The run that waits for the answer.

## Computer use settings

The Computer Use settings choose the planner, the Planner provider row and model, the thinking effort and the execution timeout.

A person meets them in the "Computer Use" section of the "Experimental" settings pane. A spoken command can change a Skilled Transcriber setting through `ComputerUseSettings`.

### How It Works

The section shows "Enable planner" with the `cua_planner` setting, "Planner provider" with `cua_backend` and "Planner model" with `cua_model`. A ChatGPT planner model that lists selectable efforts also shows "Thinking" with `cua_thinking`. It also shows "Execution timeout" with `computerUseTimeoutSeconds`. The Planner provider menu offers "ChatGPT" and "On-device".

New choices are limited to `SummaryModelPreset.computerUsePlannerModels` for ChatGPT and available local planner models for On-device. The stored model is always kept in the menu, including an unavailable local or custom model. An unavailable stored local model shows "Download this on-device planner in Models first." The Planner provider choice stores a model ID on `computerUsePlannerModel`. "ChatGPT" clears the value, so the `plannerModel` method on `ComputerUsePlannerClient` returns `defaultModel`. "On-device" stores the first available model from `ComputerUseLocalPlanner`. The choice reports "Download Gemma in Models to use an on-device planner." when no local model is available.

The planner settings live in the Skilled Transcriber settings catalog. A spoken command can change a catalog setting through `ComputerUseSettings`. Its `run` method gives the planner a public index, lets it inspect a setting, ask a question and apply a setting. A command about another app returns no settings result, so the desktop planner handles it. The default `planningTimeout` is 180 seconds. Time spent answering questions does not consume that budget.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/computer-use-settings.swift` | Handler | line 14: ComputerUseSettings interprets a spoken command as a settings request or hands it to the desktop planner. |
| `native/sources/native-app/settings-view.swift` | Handler | Builds the "Computer Use" section with the planner, Planner provider, model, thinking and timeout controls. |
| `native/sources/native-app/settings-definitions.swift` | Shared | Defines the `cua_planner`, `cua_backend`, `cua_model` and `cua_thinking` settings. |
| `native/sources/native-app/models.swift` | Shared | Declares `computerUsePlannerModel` and `computerUseTimeoutSeconds`. |
| `native/sources/native-app/computer-use-planner-client.swift` | Shared | Selects the planner model and the default model. |
| `native/sources/native-app/computer-use-local-planner.swift` | Shared | Supplies the on-device planner models and the `isLocal` check. |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/computer-use-settings-tests.swift` | Automated test | Checks setting changes, questions and prompt refusals in `ComputerUseSettings`. |

### Related

- Origin: upstream
- [Computer use agent](#computer-use-agent) - The desktop run that starts when the command is not a settings request.
- [On-device planner](#on-device-planner) - The on-device planner behind the "On-device" choice.

## On-device planner

The on-device planner chooses each computer use step with a local Gemma model instead of a hosted model. On-device planning requires macOS 15 or later and a downloaded general-purpose Gemma 4 model (`Gemma4LiteRTModel.generalPurpose`, currently e2b or e4b). Cleanup-only `transcriberCleanupV2` is not a planner.

The user meets it in Settings, where "Planner provider" switches the planner between "ChatGPT" and "On-device". During a computer use run the planner picks one action for the next step.

### How It Works

#### Core behavior

`ComputerUsePlannerClient` builds the step request in `planNextTool` and sends it through `callTool`. When `isLocal` matches the configured planner model, the step goes to `ComputerUseLocalPlanner` instead of the hosted request.

The local call offers only the tools in `desktopTools`, filtered by `supportedTools`, as callable tools. The request text it receives still carries the documentation of the full tool catalog. The coordinate click tools, `perform_secondary_action`, `drag` and the browser tools fall outside that set, so the local model is not offered them. `move_cursor` is in the set. The call passes no screenshot to the local model and adds its own planner instructions to the system prompt.

The answer must be one native tool call for a supplied tool, with arguments that match that tool's schema. `decode` and `decodeNativeResponse` enforce the shape and raise `ComputerUsePlannerError` otherwise, except that `decodeNativeResponse` passes on the JSON parser's own error for an answer that is not JSON. A malformed answer gets one repair attempt that repeats the validation error and the allowed tool names. A rejected call is never executed. Cancellation is checked before and after generation, so a late answer cannot act.

#### Settings

On-device planning requires macOS 15 or later and a downloaded general-purpose Gemma 4 model (`Gemma4LiteRTModel.generalPurpose`, currently e2b or e4b). Cleanup-only `transcriberCleanupV2` is not a planner.

- "Computer use planner provider" (`cua_backend`) stores the first available local model in `computerUsePlannerModel`. With no local model it shows "Download Gemma in Models to use an on-device planner." and refuses the choice.
- "Computer use planner model" (`cua_model`) lists the hosted presets and the local planners. It shows "Download this on-device planner in Models first." when the stored local model is unavailable.
- `localPlannerIDs` on `SettingsModelAvailability` holds the available local planner identifiers.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/computer-use-local-planner.swift` | Shared | line 10: ComputerUseLocalPlanner holds the model list, the tool filter and the local call path |
| `native/sources/native-app/computer-use-planner-client.swift` | Shared | `planNextTool` and `callTool` route a step to the local planner when the model is local |
| `native/sources/native-app/settings-definitions.swift` | Shared | Declares `cua_backend` and `cua_model` and writes `computerUsePlannerModel` |
| `native/sources/native-app/settings-model-availability.swift` | Shared | Publishes `localPlannerIDs` from the available local planners |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/computer-use-local-planner-tests.swift` | Automated test | Exercises `decode`, `decodeNativeResponse`, `callTool` and `supportedTools` |
| `native/tests/transcriber-tests/computer-use-local-planner-benchmark-tests.swift` | Automated test | Runs `callTool` against an available local model when the benchmark flag is set |

### Related

- Origin: upstream
- [Computer use agent](#computer-use-agent) - The computer use run that the planner drives
- [Computer use settings](#computer-use-settings)

## Browser automation

Browser automation lists and drives Google Chrome tabs for a computer use run through AppleScript.

A computer use run reaches these tools when the planner chooses a browser action. The app sends AppleScript to Google Chrome and reads page text with read-only JavaScript.

### How It Works

#### Core behavior

`ComputerUseBrowserAutomation` supports Google Chrome only. Every function that runs a script calls `supportsBrowser` first and returns an unsupported result with "Browser tools currently support Google Chrome only" for any other browser identifier.

`listTabs` reads the title, the URL and the active flag of every tab and returns one line per tab. With no open tab it returns "No browser tabs". `activateTab` selects a tab and brings its window to the front. `openNewTab` activates Chrome and, when a window exists, opens and activates a tab in the front window. When Chrome has no windows, it executes `make new window`. `navigate` writes the address into the requested tab. `navigateScript` falls back to the active tab when the index is out of range and reports "used active tab fallback".

`pageText` uses `slice(0, 12000)`. `queryDOM` uses `Array(attributes.prefix(12))`, `querySelectorAll(selector).slice(0, 80)` and node text `slice(0, 500)`. `runReadOnlyJavaScript` truncates the script output with `String(output.prefix(12000))` before interpolating `successPrefix`. Long page text and DOM results are truncated rather than returned in full. The JavaScript slices count UTF-16 units, while Swift's 12,000-Character prefix counts Character values. Both run read-only JavaScript through Apple Events. A navigation to an address that is not http or https fails validation before it runs: the executor returns `unsupported` with "navigate_url requires a safe http or https url" ("navigate_active_browser_tab requires a safe http or https url" for the active-tab call) and the run ends failed with that message.

#### Process and failures

The script runs as an `/usr/bin/osascript` process. Cancelling the task terminates that process and returns a cancelled result. Both of its pipes are read while it runs, so a long answer cannot stall the run. When Chrome blocks JavaScript from Apple Events, the failure reads "Chrome Apple Events JavaScript permission is required for browser page tools". Any other error keeps its own words. A page script that gives no answer is a failure as well.

A failed tab list, page read or DOM query does not end the run. The planner gets the reason and goes on with the screenshot and the visible elements, so it then sees the visible part of the page only. A failed tab switch or navigation goes on the same way only when Chrome or macOS refused the control.

`ComputerUseToolExecutor` maps `listBrowserTabs`, `activateBrowserTab`, `openNewBrowserTab`, `navigateURL`, `navigateActiveBrowserTab`, `pageGetText` and `pageQueryDOM` to these calls. The tool registry declares each one with its required arguments.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/computer-use-browser-automation.swift` | Handler | line 10: ComputerUseBrowserAutomation runs the Chrome scripts for tabs, navigation and page reads |
| `native/sources/native-app/computer-use-executor.swift` | Handler | `execute` routes the browser tool names to the automation calls |
| `native/sources/native-app/computer-use-tool-registry.swift` | Shared | Declares the browser tool definitions and their required arguments |
| `native/sources/native-app/computer-use-planner-types.swift` | Shared | Declares the browser tool names and the confirmation rule for unsafe addresses |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/computer-use-executor-tests.swift` | Automated test | Drives `listTabs`, `activateTab`, `openNewTab`, `navigate`, `navigateScript`, `pageText` and `queryDOM` through `runAppleScriptForTests` |

### Related

- Origin: upstream
- [Computer use actions](#computer-use-actions)
- [On-device planner](#on-device-planner)
