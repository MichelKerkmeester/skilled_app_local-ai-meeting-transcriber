---
title: "Skilled Transcriber app: SUMMARIES AND TEMPLATES"
description: "Feature catalog for the SUMMARIES AND TEMPLATES category of the app skill."
version: 1.0.0.0
importance_tier: "normal"
contextType: "general"
trigger_phrases:
  - "meeting summary provider"
  - "summary provider"
  - "choose summary model"
  - "summary provider menu"
  - "sign in with chatgpt"
  - "chatgpt account"
  - "chatgpt sign out"
  - "chatgpt oauth"
  - "custom llm endpoint"
  - "custom llm"
  - "openai compatible endpoint"
  - "anthropic messages endpoint"
  - "ollama and lm studio servers"
  - "ollama url"
  - "lm studio url"
  - "local model server"
  - "claude code summaries"
  - "claude code"
  - "claude code meeting notes"
  - "claude cli summary"
  - "anthropic api summaries"
  - "anthropic"
  - "anthropic api key"
  - "claude api meeting notes"
  - "openai api summaries"
  - "openai"
  - "openai api key"
  - "openai meeting notes"
  - "on-device summary model"
  - "gemma 4 on-device"
  - "local meeting summary"
  - "downloaded gemma model"
---

# Skilled Transcriber app: SUMMARIES AND TEMPLATES

## Meeting summary provider

The Summary provider menu chooses which service writes meeting notes and supplies the model for meeting chat.

The row sits in the "Summaries" section of Settings. The menu bar offers the same list under "Meeting summary provider".

### How It Works

The "Summary provider" row uses the `summary_source` control. Its menu comes from `selectable`, which leaves out Claude Code when Skilled Transcriber cannot find the executable and Claude Code is not the selected backend.

The choice is stored in `meetingSummaryBackend`. The backend lookup in `MeetingSummaryBackendOption` returns ChatGPT when the value is empty or unknown. `summaryConfiguration` copies the config with another backend and model for one request without changing the saved default.

When Skilled Transcriber writes notes, `summarizeOnce` sends the request to the function for the chosen service. `MeetingTextGenerationClient` reads the same setting for meeting chat. Its `makeRequest` builds the URL and model for the HTTP services and applies the credential. `generate` routes the request through the native Gemma chat runtime, ChatGPT, Claude Code or an HTTP call.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/meeting-text-generation-client.swift` | Shared | line 82: MeetingTextGenerationClient builds and sends text requests for the selected backend |
| `native/sources/native-app/models.swift` | Shared | Declares `MeetingSummaryBackendOption` and `meetingSummaryBackend` |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | Routes note generation to a function for each service |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Summary provider" row in the "Summaries" section |
| `native/sources/native-app/status-bar-controller.swift` | Handler | Shows the "Meeting summary provider" submenu |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-chat-context-budget-tests.swift` | Automated test | Checks that `makeRequest` applies the output budget for the selected backend |

### Related

- Origin: upstream
- [Meeting notes by a model](features--summaries-and-templates-summaries.md#meeting-notes-by-a-model) - Writes the notes with the chosen service
- [Custom LLM endpoint](#custom-llm-endpoint) - Sends the notes to a server the user runs

## Sign in with ChatGPT

The account row in Settings signs in to a ChatGPT account and makes it the summary backend.

A user meets it in the "Account" row of the "Summaries" section when ChatGPT is the summary backend.

### How It Works

The "Sign in with ChatGPT" button calls `signIn`. The manager creates a PKCE verifier and challenge with `generatePKCE` and opens the authorization page in the browser with `buildAuthorizationURL`.

Skilled Transcriber starts a local callback listener for the browser and stops waiting after `callbackTimeoutSeconds`. The authorization URL names `redirectURI` as the return address. Skilled Transcriber checks the returned state and sends the code through `exchangeCodeForTokens`. `CredentialFileMigration` stores the tokens in the Keychain. The browser shows "Signed in to Skilled Transcriber".

`validAccessToken` refreshes a token that has expired or is about to expire. Requests that need it at the same moment share one refresh. "Sign out" calls `signOutChatGPT` and deletes the stored tokens. The Settings account control selects ChatGPT as the summary backend after a successful sign-in. Signing out moves summaries to OpenAI.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/chatgpt-auth-manager.swift` | Shared | line 35: ChatGPTAuthManager runs the sign-in, token refresh and sign-out |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Sign in with ChatGPT" and "Sign out" controls in the "Account" row |
| `native/sources/native-app/controller.swift` | Handler | Starts the sign-in, selects ChatGPT as the backend and handles sign-out |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/chatgpt-auth-tests.swift` | Automated test | Checks PKCE, state, the authorization URL, account ID parsing and the shared token refresh |

### Related

- Origin: upstream
- [Meeting summary provider](#meeting-summary-provider) - Chooses ChatGPT as the summary service

## Custom LLM endpoint

The Custom LLM backend sends meeting notes to an OpenAI-compatible or Anthropic Messages endpoint that the user runs.

A user meets it in the "Summaries" section after choosing Custom LLM as the summary backend.

### How It Works

`customLLMSettingsRows` adds the "API format", "Endpoint", "API key", "API key command", "Headers" and "Model" rows. "API format" chooses OpenAI-compatible or Anthropic Messages. The endpoint may be a base URL or a full request URL.

`resolveCustomLLMURL` adds `v1/chat/completions` for OpenAI-compatible and `v1/messages` for Anthropic Messages. An empty endpoint falls back to `http://localhost:8080/v1/chat/completions` or `https://api.anthropic.com/v1/messages`. The "HTTPS setup" note describes HTTPS and reverse proxy options for the endpoint.

"API key command" runs a command with the user's permissions before each request. Non-empty output replaces the saved key. "Headers" adds authentication or routing headers. They are kept with the credentials in the Keychain and are stripped from the config file. A model is required. Anthropic Messages also needs a key. An OpenAI-compatible server may run without one.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/settings-view.swift` | Handler | line 1870: customLLMSettingsRows adds the endpoint rows to the "Summaries" section |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | Resolves the endpoint URL and sends notes through it |
| `native/sources/native-app/models.swift` | Shared | Declares `customLLMURL`, `customLLMModel` and `CustomLLMFormat` |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks how base URLs gain a chat completions or messages path |

### Related

- Origin: upstream
- [Ollama and LM Studio servers](#ollama-and-lm-studio-servers) - Uses an Ollama or LM Studio server instead
- [Meeting summary provider](#meeting-summary-provider) - Chooses the backend that reads the endpoint

## Ollama and LM Studio servers

The Ollama and LM Studio backends send meeting notes to a model server that the user runs.

A user meets the URL rows in the "Summaries" section after choosing Ollama or LM Studio as the summary backend.

### How It Works

`ollamaURL` defaults to `http://localhost:11434` and `lmStudioURL` defaults to `http://localhost:1234`. The "Ollama URL" and "LM Studio URL" rows save edits into those fields.

Ollama notes go to `api/chat` on the base URL with `ollamaModel`, which defaults to `qwen3.5`. LM Studio notes go to `v1/chat/completions`, which `resolveLMStudioURL` builds from the base URL. An LM Studio call needs `lmStudioModel`. An empty value stops the request with a message that asks for a model.

An Ollama server drops the start of a prompt that is longer than its own context. `OllamaContextPolicy` therefore asks `api/show` for the size of the model, estimates the prompt and sends a `num_ctx` that holds the prompt and the reply. When even the largest size is too small, `summarize` shortens the transcript and the notes end with the line about a capped transcript. The `transcribe` command refuses instead. A dictation cleanup and a text edit ask for a generous reply. A model too small for that gets its whole context and a reply limit that ends there. A dictation keeps its raw words, and an edit is refused with that reason, only when the text itself leaves no room for a useful reply. The app cannot change the context of LM Studio, which is set where the model is loaded.

The Ollama summary request uses `ollamaSummaryTimeout` and the title request uses `ollamaTitleTimeout`. LM Studio uses `lmStudioSummaryTimeout` and `lmStudioTitleTimeout`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2354: ollamaURL declares the server address with its default |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | Sends notes to Ollama and LM Studio and builds the LM Studio endpoint |
| `native/sources/transcriber-core/ollama-context-policy.swift` | Shared | line 11: OllamaContextPolicy reads the limits of a model and sizes the context for a request |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Ollama URL" and "LM Studio URL" rows in the "Summaries" section |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/models-tests.swift` | Automated test | Checks the default `ollamaURL` and `lmStudioURL` values and rejects invalid URLs |
| `native/tests/transcriber-tests/ollama-context-policy-tests.swift` | Automated test | Checks the size sent for short and long texts and the limit for a transcript that does not fit |
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks how `resolveLMStudioURL` builds a chat completions path |

### Related

- Origin: upstream
- [Custom LLM endpoint](#custom-llm-endpoint) - Points the backend at another compatible server
- [Meeting summary provider](#meeting-summary-provider) - Chooses Ollama or LM Studio as the summary service

## Claude Code summaries

Claude Code summaries run the installed Claude Code command line on this Mac to write meeting notes from the transcript.

A user selects "Claude Code" as the "Summary provider" in Settings and signs in with the Claude Code account on this Mac.

### How It Works

A user selects "Claude Code" as the "Summary provider". The "Account" row shows "Connected to Claude Code" when `ClaudeCodeSummarizer.authenticationStatus` reports `.signedIn`. When the CLI is signed out, the row offers a sign-in button and "Check again". The sign-in button opens Terminal and runs the Claude Code executable with `auth login`.

`ClaudeCodeSummarizer.run` finds the `claude` executable from the configured path or from `PATH` and common install folders. It sends the template instructions as the prompt and the transcript on standard input. The arguments ask for JSON output. They disable slash commands and MCP configuration and allow no tools. The app reads only a final `result` message.

The "Model" row follows the Claude Code model preference by default. The "Advanced" disclosure in "Summaries" holds "Custom executable path" and "Custom model ID". When the CLI is missing, the backend is not configured. When the CLI fails during a run, the completion receives a `ClaudeCodeSummaryError` with a `CLAUDE_CODE_` diagnostic code and the saved notes stay.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/claude-code-summarizer.swift` | Shared | line 79: ClaudeCodeSummarizer locates and runs the CLI and parses its result |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | Routes the `claude_code` backend to `ClaudeCodeSummarizer.run` |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Account" status, the sign-in action and the executable path picker |
| `native/sources/native-app/claude-code-sign-in-launcher.swift` | Shared | Opens Terminal with the CLI `auth login` command for the sign-in |
| `native/sources/native-app/models.swift` | Shared | Declares the `claudeCode` option with the label "Claude Code" |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/claude-code-summarizer-tests.swift` | Automated test | Checks the CLI run, sign-in status, error parsing and instruction limits |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Automated test | Checks that a Claude Code failure leaves the saved notes unchanged |

### Related

- Origin: upstream
- [Meeting summary provider](#meeting-summary-provider)
- [Anthropic API summaries](#anthropic-api-summaries)

## Anthropic API summaries

Anthropic API summaries send the meeting transcript to the Anthropic Messages API and save the returned notes.

A user selects "Anthropic" as the "Summary provider" in Settings and enters an API key from the Claude Console.

### How It Works

A user selects "Anthropic" as the "Summary provider" and enters a key from the Claude Console in the "API key" row. The "Model" row lists Anthropic models. "Custom model ID" accepts a model ID that is not in the list. "Workspace ID" adds an optional workspace.

`AnthropicAPISettings.resolvedValue` trims an environment value and the saved value. A nonblank `ANTHROPIC_API_KEY` overrides the saved `anthropicAPIKey` and a nonblank `ANTHROPIC_WORKSPACE_ID` overrides `anthropicWorkspaceID`. `MeetingSummaryClient.resolvedAnthropicAPIKey` and `resolvedAnthropicWorkspaceID` call it.

`MeetingSummaryClient` calls `summarizeWithAnthropicMessages` with the template instructions and the transcript. That function sends the request to `https://api.anthropic.com/v1/messages`. `AnthropicAPIRequest.make` sets the `anthropic-version` header, sends `x-api-key` and adds `anthropic-workspace-id` when a workspace is set. The `transcribe` command resolves the same key and workspace through `AnthropicAPISettings`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/anthropic-api-settings.swift` | Shared | line 7: AnthropicAPISettings resolves the API key and workspace from an environment value or the saved value |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | Resolves the Anthropic credentials and routes the request to the Messages API |
| `native/sources/transcriber-core/anthropic-api-request.swift` | Shared | Builds the POST request with the Anthropic headers |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "API key", "Model", "Custom model ID" and "Workspace ID" rows |
| `native/sources/transcriber-cli/transcribe-command.swift` | Handler | Resolves the same key and workspace in the `transcribe` command |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks the saved key fallback and the Anthropic request headers |

### Related

- Origin: upstream
- [Meeting summary provider](#meeting-summary-provider)
- [OpenAI API summaries](#openai-api-summaries)

## OpenAI API summaries

OpenAI API summaries send the meeting transcript to the OpenAI Responses API and save the returned notes.

A user selects "OpenAI" as the "Summary provider" in Settings and enters an OpenAI API key.

### How It Works

A user selects "OpenAI" as the "Summary provider" and enters an API key in the "API key" row. The "Model" row lists OpenAI models. When the selected model supports reasoning effort, a "Thinking" row appears.

`OpenAIAPISettings.resolvedAPIKey` trims an environment value and the saved value. A nonblank `OPENAI_API_KEY` overrides the saved `openAIAPIKey` and a blank environment value keeps it. `MeetingSummaryClient` reads the environment in `resolvedOpenAIAPIKey`.

`MeetingSummaryClient` calls `summarizeWithOpenAI` with the template instructions and the transcript. That function sends the request to `https://api.openai.com/v1/responses`. The request uses `openAIModel`, or `gpt-6.1-sol` when the field is empty, and asks for low verbosity text. The `transcribe` command resolves the same key through `OpenAIAPISettings`.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/transcriber-core/openai-api-settings.swift` | Shared | line 7: OpenAIAPISettings resolves the API key from an environment value or the saved value |
| `native/sources/native-app/meeting-summary-client.swift` | Shared | Resolves the OpenAI key and routes the request to the Responses API |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "API key" and "Model" rows |
| `native/sources/transcriber-cli/transcribe-command.swift` | Handler | Resolves the same key in the `transcribe` command |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Automated test | Checks the environment key precedence for OpenAI |

### Related

- Origin: upstream
- [Meeting summary provider](#meeting-summary-provider)
- [Anthropic API summaries](#anthropic-api-summaries)

## On-device summary model

The on-device summary model writes meeting notes with a downloaded Gemma 4 model that runs on this Mac.

A user selects "Gemma 4 (on-device)" as the "Summary provider" in Settings and picks a downloaded model in the "Model" row.

### How It Works

A user selects "Gemma 4 (on-device)" as the "Summary provider" and picks a downloaded model in the "Model" row. The row description says "Runs entirely on this Mac. Uses downloaded Gemma 4 models and supports meeting and document text."

The choice is stored in `gemmaChatModel`. The `gemmaMLX` backend reads it as its model setting through `modelKeyPath`. The model list comes from `Gemma4LiteRTModel.generalPurpose`. Each model uses its `nativeChatModelID`.

`MeetingTextGenerationClient` prepares `GemmaChatCapabilities` for the selected model. The native chat runtime calls `GemmaNativeAudioTranscriber` and runs `generateChat` with the template instructions and transcript. The backend counts as usable on macOS 15 or later when one of the general-purpose Gemma models is downloaded.

### Implementation

| File | Layer | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Shared | line 2338: gemmaChatModel stores the selected on-device Gemma model |
| `native/sources/native-app/gemma4-litert-backend.swift` | Shared | Defines `Gemma4LiteRTModel` and the general-purpose model list |
| `native/sources/native-app/gemma-meeting-chat.swift` | Shared | Defines `nativeChatModelID` and `GemmaChatCapabilities` |
| `native/sources/native-app/meeting-text-generation-client.swift` | Shared | Routes the local backend to the native Gemma chat runtime |
| `native/sources/native-app/gemma-native-audio-transcriber.swift` | Shared | Runs the prompt with `generateChat` on the local model |
| `native/sources/native-app/settings-view.swift` | Handler | Shows the "Model" row and its description in "Summaries" |

### Validation And Tests

| File | Type | Role |
|---|---|---|
| `native/tests/transcriber-tests/gemma-meeting-chat-tests.swift` | Automated test | Checks the selected model binding, capability detection and model round trip |

### Related

- Origin: upstream
- [Meeting summary provider](#meeting-summary-provider)
- [Meeting notes by a model](features--summaries-and-templates-summaries.md#meeting-notes-by-a-model)
