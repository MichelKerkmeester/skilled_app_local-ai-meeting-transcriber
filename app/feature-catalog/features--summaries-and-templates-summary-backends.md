---
title: "Skilled Transcriber app: Summaries and templates, summary backends"
description: "Feature catalog for the summaries and templates category of the app skill."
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

# Skilled Transcriber app: Summaries and templates, summary backends

[All features](feature-catalog.md) · [Meeting summary provider](#meeting-summary-provider) · [Sign in with ChatGPT](#sign-in-with-chatgpt) · [Custom LLM endpoint](#custom-llm-endpoint) · [Ollama and LM Studio servers](#ollama-and-lm-studio-servers) · [Claude Code summaries](#claude-code-summaries) · [Anthropic API summaries](#anthropic-api-summaries) · [OpenAI API summaries](#openai-api-summaries) · [On-device summary model](#on-device-summary-model)

---

## Meeting summary provider

Use the "Summary provider" row in the "Summaries" section of Settings to choose the service that writes meeting notes and supplies the model for meeting chat. The menu bar offers the same list under "Meeting summary provider".

### How it works

- The "Summary provider" row uses the `summary_source` control.
- The choice is stored in `meetingSummaryBackend`.
- The backend lookup in `MeetingSummaryBackendOption` returns ChatGPT when the value is empty or unknown.
- `summaryConfiguration` copies the config with another backend and model for one request without changing the saved default.
- When Skilled Transcriber writes notes, `summarizeOnce` sends the request to the function for the chosen service.
- `MeetingTextGenerationClient` reads the same setting for meeting chat.
- Its `makeRequest` builds the URL and model for the HTTP services and applies the credential.
- `generate` routes the request through the native Gemma chat runtime, ChatGPT, Claude Code or an HTTP call.

### Limits

- The menu comes from `selectable` and leaves out Claude Code when Skilled Transcriber cannot find the executable and Claude Code is not the selected backend.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/meeting-text-generation-client.swift` | Code | line 82: MeetingTextGenerationClient builds and sends text requests for the selected backend |
| `native/sources/native-app/models.swift` | Code | Declares `MeetingSummaryBackendOption` and `meetingSummaryBackend` |
| `native/sources/native-app/meeting-summary-client.swift` | Code | Routes note generation to a function for each service |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "Summary provider" row in the "Summaries" section |
| `native/sources/native-app/status-bar-controller.swift` | Code | Shows the "Meeting summary provider" submenu |
| `native/tests/transcriber-tests/meeting-chat-context-budget-tests.swift` | Test | Checks that `makeRequest` applies the output budget for the selected backend |

Origin: upstream

### Related

- [Meeting notes by a model](features--summaries-and-templates-summaries.md#meeting-notes-by-a-model) - Writes the notes with the chosen service
- [Custom LLM endpoint](#custom-llm-endpoint) - Sends the notes to a server the user runs

---

## Sign in with ChatGPT

The "Account" row in the "Summaries" section of Settings signs you in to a ChatGPT account and makes ChatGPT the summary backend. You see the row when ChatGPT is the summary backend.

### How it works

#### Sign-in

1. The "Sign in with ChatGPT" button calls `signIn`.
2. The manager creates a PKCE verifier and challenge with `generatePKCE` and opens the authorization page in the browser with `buildAuthorizationURL`.
3. Skilled Transcriber starts a local callback listener for the browser and stops waiting after `callbackTimeoutSeconds`.
4. The authorization URL names `redirectURI` as the return address.
5. Skilled Transcriber checks the returned state and sends the code through `exchangeCodeForTokens`.
6. `CredentialFileMigration` stores the tokens in the Keychain, and the browser shows "Signed in to Skilled Transcriber".

#### Tokens and sign-out

- `validAccessToken` refreshes a token that has expired or is about to expire.
- Requests that need it at the same moment share one refresh.
- "Sign out" calls `signOutChatGPT` and deletes the stored tokens.
- The Settings account control selects ChatGPT as the summary backend after a successful sign-in.
- Signing out moves summaries to OpenAI.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/chatgpt-auth-manager.swift` | Code | line 35: ChatGPTAuthManager runs the sign-in, token refresh and sign-out |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "Sign in with ChatGPT" and "Sign out" controls in the "Account" row |
| `native/sources/native-app/controller.swift` | Code | Starts the sign-in, selects ChatGPT as the backend and handles sign-out |
| `native/tests/transcriber-tests/chatgpt-auth-tests.swift` | Test | Checks PKCE, state, the authorization URL, account ID parsing and the shared token refresh |

Origin: upstream

### Related

- [Meeting summary provider](#meeting-summary-provider) - Chooses ChatGPT as the summary service

---

## Custom LLM endpoint

Use the Custom LLM backend to send meeting notes to an OpenAI-compatible or Anthropic Messages endpoint that you run. Its rows appear in the "Summaries" section after you choose Custom LLM as the summary backend.

### How it works

#### The settings rows

- `customLLMSettingsRows` adds the "API format", "Endpoint", "API key", "API key command", "Headers" and "Model" rows.
- "API format" chooses OpenAI-compatible or Anthropic Messages.
- The endpoint may be a base URL or a full request URL.

#### The request URL

- `resolveCustomLLMURL` adds `v1/chat/completions` for OpenAI-compatible and `v1/messages` for Anthropic Messages.
- An empty endpoint falls back to `http://localhost:8080/v1/chat/completions` or `https://api.anthropic.com/v1/messages`.
- The "HTTPS setup" note describes HTTPS and reverse proxy options for the endpoint.

#### The key and headers

- "API key command" runs a command with the user's permissions before each request, and non-empty output replaces the saved key.
- "Headers" adds authentication or routing headers.
- The headers are kept with the credentials in the Keychain and are stripped from the config file.

### Limits

- A model is required.
- Anthropic Messages also needs a key.
- An OpenAI-compatible server may run without one.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/settings-view.swift` | Code | line 1870: customLLMSettingsRows adds the endpoint rows to the "Summaries" section |
| `native/sources/native-app/meeting-summary-client.swift` | Code | Resolves the endpoint URL and sends notes through it |
| `native/sources/native-app/models.swift` | Code | Declares `customLLMURL`, `customLLMModel` and `CustomLLMFormat` |
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Test | Checks how base URLs gain a chat completions or messages path |

Origin: upstream

### Related

- [Ollama and LM Studio servers](#ollama-and-lm-studio-servers) - Uses an Ollama or LM Studio server instead
- [Meeting summary provider](#meeting-summary-provider) - Chooses the backend that reads the endpoint

---

## Ollama and LM Studio servers

Use these backends to send meeting notes to an Ollama or LM Studio server that you run. The "Ollama URL" and "LM Studio URL" rows sit in the "Summaries" section once you choose one of them as the summary backend.

### How it works

#### The server addresses

- `ollamaURL` defaults to `http://localhost:11434` and `lmStudioURL` defaults to `http://localhost:1234`.
- The "Ollama URL" and "LM Studio URL" rows save edits into those fields.

#### The requests

- Ollama notes go to `api/chat` on the base URL with `ollamaModel`, which defaults to `qwen3.5`.
- LM Studio notes go to `v1/chat/completions`, which `resolveLMStudioURL` builds from the base URL.
- The Ollama summary request uses `ollamaSummaryTimeout` and the title request uses `ollamaTitleTimeout`.
- LM Studio uses `lmStudioSummaryTimeout` and `lmStudioTitleTimeout`.

#### The context size

- An Ollama server drops the start of a prompt that is longer than its own context.
- `OllamaContextPolicy` asks `api/show` for the size of the model, estimates the prompt and sends a `num_ctx` that holds the prompt and the reply.
- When even the largest size is too small, `summarize` shortens the transcript and the notes end with the line about a capped transcript.
- The `transcribe` command refuses instead.
- A dictation cleanup and a text edit ask for a generous reply.
- A model too small for that gets its whole context and a reply limit that ends there.
- A dictation keeps its raw words, and an edit is refused with that reason, only when the text itself leaves no room for a useful reply.

### Limits

- An LM Studio call needs `lmStudioModel`.
- An empty value stops the request with a message that asks for a model.
- The app cannot change the context of LM Studio, which is set where the model is loaded.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 2354: ollamaURL declares the server address with its default |
| `native/sources/native-app/meeting-summary-client.swift` | Code | Sends notes to Ollama and LM Studio and builds the LM Studio endpoint |
| `native/sources/transcriber-core/ollama-context-policy.swift` | Code | line 11: OllamaContextPolicy reads the limits of a model and sizes the context for a request |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "Ollama URL" and "LM Studio URL" rows in the "Summaries" section |
| `native/tests/transcriber-tests/models-tests.swift` | Test | Checks the default `ollamaURL` and `lmStudioURL` values and rejects invalid URLs |
| `native/tests/transcriber-tests/ollama-context-policy-tests.swift` | Test | Checks the size sent for short and long texts and the limit for a transcript that does not fit |
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Test | Checks how `resolveLMStudioURL` builds a chat completions path |

Origin: upstream

### Related

- [Custom LLM endpoint](#custom-llm-endpoint) - Points the backend at another compatible server
- [Meeting summary provider](#meeting-summary-provider) - Chooses Ollama or LM Studio as the summary service

---

## Claude Code summaries

This backend writes meeting notes by running the Claude Code command line installed on this Mac. You choose "Claude Code" as the "Summary provider" in Settings and sign in with the Claude Code account on this Mac.

### How it works

#### Sign-in

- The "Account" row shows "Connected to Claude Code" when `ClaudeCodeSummarizer.authenticationStatus` reports `.signedIn`.
- When the CLI is signed out, the row offers a sign-in button and "Check again".
- The sign-in button opens Terminal and runs the Claude Code executable with `auth login`.

#### The run

- `ClaudeCodeSummarizer.run` finds the `claude` executable from the configured path or from `PATH` and common install folders.
- It sends the template instructions as the prompt and the transcript on standard input.
- The arguments ask for JSON output, disable slash commands and MCP configuration and allow no tools.
- The app reads only a final `result` message.

#### The model

- The "Model" row follows the Claude Code model preference by default.
- The "Advanced" disclosure in "Summaries" holds "Custom executable path" and "Custom model ID".

### Limits

- When the CLI is missing, the backend is not configured.
- When the CLI fails during a run, the completion receives a `ClaudeCodeSummaryError` with a `CLAUDE_CODE_` diagnostic code and the saved notes stay.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/claude-code-summarizer.swift` | Code | line 79: ClaudeCodeSummarizer locates and runs the CLI and parses its result |
| `native/sources/native-app/meeting-summary-client.swift` | Code | Routes the `claude_code` backend to `ClaudeCodeSummarizer.run` |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "Account" status, the sign-in action and the executable path picker |
| `native/sources/native-app/claude-code-sign-in-launcher.swift` | Code | Opens Terminal with the CLI `auth login` command for the sign-in |
| `native/sources/native-app/models.swift` | Code | Declares the `claudeCode` option with the label "Claude Code" |
| `native/tests/transcriber-tests/claude-code-summarizer-tests.swift` | Test | Checks the CLI run, sign-in status, error parsing and instruction limits |
| `native/tests/transcriber-tests/meetings-navigation-tests.swift` | Test | Checks that a Claude Code failure leaves the saved notes unchanged |

Origin: upstream

### Related

- [Meeting summary provider](#meeting-summary-provider)
- [Anthropic API summaries](#anthropic-api-summaries)

---

## Anthropic API summaries

Use this backend to send the meeting transcript to the Anthropic Messages API and save the notes it returns. You select "Anthropic" as the "Summary provider" in Settings.

### How it works

#### The settings rows

- The "API key" row takes a key from the Claude Console.
- The "Model" row lists Anthropic models.
- "Custom model ID" accepts a model ID that is not in the list.
- "Workspace ID" adds an optional workspace.

#### The key resolution

- `AnthropicAPISettings.resolvedValue` trims an environment value and the saved value.
- A nonblank `ANTHROPIC_API_KEY` overrides the saved `anthropicAPIKey` and a nonblank `ANTHROPIC_WORKSPACE_ID` overrides `anthropicWorkspaceID`.
- `MeetingSummaryClient.resolvedAnthropicAPIKey` and `resolvedAnthropicWorkspaceID` call it.

#### The request

- `MeetingSummaryClient` calls `summarizeWithAnthropicMessages` with the template instructions and the transcript.
- That function sends the request to `https://api.anthropic.com/v1/messages`.
- `AnthropicAPIRequest.make` sets the `anthropic-version` header, sends `x-api-key` and adds `anthropic-workspace-id` when a workspace is set.
- The `transcribe` command resolves the same key and workspace through `AnthropicAPISettings`.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/anthropic-api-settings.swift` | Code | line 7: AnthropicAPISettings resolves the API key and workspace from an environment value or the saved value |
| `native/sources/native-app/meeting-summary-client.swift` | Code | Resolves the Anthropic credentials and routes the request to the Messages API |
| `native/sources/transcriber-core/anthropic-api-request.swift` | Code | Builds the POST request with the Anthropic headers |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "API key", "Model", "Custom model ID" and "Workspace ID" rows |
| `native/sources/transcriber-cli/transcribe-command.swift` | Code | Resolves the same key and workspace in the `transcribe` command |
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Test | Checks the saved key fallback and the Anthropic request headers |

Origin: upstream

### Related

- [Meeting summary provider](#meeting-summary-provider)
- [OpenAI API summaries](#openai-api-summaries)

---

## OpenAI API summaries

Use this backend to send the meeting transcript to the OpenAI Responses API and save the notes it returns. You select "OpenAI" as the "Summary provider" in Settings and enter an OpenAI API key in the "API key" row.

### How it works

#### The settings rows

- The "Model" row lists OpenAI models.
- When the selected model supports reasoning effort, a "Thinking" row appears.

#### The key resolution

- `OpenAIAPISettings.resolvedAPIKey` trims an environment value and the saved value.
- A nonblank `OPENAI_API_KEY` overrides the saved `openAIAPIKey` and a blank environment value keeps it.
- `MeetingSummaryClient` reads the environment in `resolvedOpenAIAPIKey`.

#### The request

- `MeetingSummaryClient` calls `summarizeWithOpenAI` with the template instructions and the transcript.
- That function sends the request to `https://api.openai.com/v1/responses`.
- The request uses `openAIModel`, or `gpt-6.1-sol` when the field is empty, and asks for low verbosity text.
- The `transcribe` command resolves the same key through `OpenAIAPISettings`.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/transcriber-core/openai-api-settings.swift` | Code | line 7: OpenAIAPISettings resolves the API key from an environment value or the saved value |
| `native/sources/native-app/meeting-summary-client.swift` | Code | Resolves the OpenAI key and routes the request to the Responses API |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "API key" and "Model" rows |
| `native/sources/transcriber-cli/transcribe-command.swift` | Code | Resolves the same key in the `transcribe` command |
| `native/tests/transcriber-tests/meeting-summary-client-tests.swift` | Test | Checks the environment key precedence for OpenAI |

Origin: upstream

### Related

- [Meeting summary provider](#meeting-summary-provider)
- [Anthropic API summaries](#anthropic-api-summaries)

---

## On-device summary model

This backend writes meeting notes on this Mac with a Gemma 4 model that you download. You select "Gemma 4 (on-device)" as the "Summary provider" in Settings and pick a downloaded model in the "Model" row.

### How it works

- The row description says "Runs entirely on this Mac. Uses downloaded Gemma 4 models and supports meeting and document text."
- The choice is stored in `gemmaChatModel`.
- The `gemmaMLX` backend reads it as its model setting through `modelKeyPath`.
- The model list comes from `Gemma4LiteRTModel.generalPurpose`.
- Each model uses its `nativeChatModelID`.
- `MeetingTextGenerationClient` prepares `GemmaChatCapabilities` for the selected model.
- The native chat runtime calls `GemmaNativeAudioTranscriber` and runs `generateChat` with the template instructions and transcript.

### Limits

- The backend counts as usable on macOS 15 or later when one of the general-purpose Gemma models is downloaded.

### Source

| File | Type | Role |
|---|---|---|
| `native/sources/native-app/models.swift` | Code | line 2338: gemmaChatModel stores the selected on-device Gemma model |
| `native/sources/native-app/gemma4-litert-backend.swift` | Code | Defines `Gemma4LiteRTModel` and the general-purpose model list |
| `native/sources/native-app/gemma-meeting-chat.swift` | Code | Defines `nativeChatModelID` and `GemmaChatCapabilities` |
| `native/sources/native-app/meeting-text-generation-client.swift` | Code | Routes the local backend to the native Gemma chat runtime |
| `native/sources/native-app/gemma-native-audio-transcriber.swift` | Code | Runs the prompt with `generateChat` on the local model |
| `native/sources/native-app/settings-view.swift` | Code | Shows the "Model" row and its description in "Summaries" |
| `native/tests/transcriber-tests/gemma-meeting-chat-tests.swift` | Test | Checks the selected model binding, capability detection and model round trip |

Origin: upstream

### Related

- [Meeting summary provider](#meeting-summary-provider)
- [Meeting notes by a model](features--summaries-and-templates-summaries.md#meeting-notes-by-a-model)
