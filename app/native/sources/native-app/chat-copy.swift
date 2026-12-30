// ───────────────────────────────────────────────────────────────
// MODULE: Chat Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

/// The words the chat surfaces show, grouped by the part that speaks them.
enum ChatCopy {
    /// Words that name one thing across the chat page and its sheets.
    enum Common {
        static let cancel = "Cancel"
        static let delete = "Delete"
        static let ok = "OK"
        static let close = "Close"
        static let save = "Save"
        static let open = "Open"
        static let meetingContext = "Meeting context"
        static let openInMeeting = "Open in meeting"
        static let sourceChanged = "This source changed since the answer was written."
        static let sourceUnavailable = "This source is no longer available."

        static func meetingContextLabel(_ scope: String) -> String { "Meeting context, \(scope)" }
    }

    /// The steps, actions and follow-ups under one answer.
    enum AnswerParts {
        static let writingTitle = "Writing the answer"
        static let searchedMeetingsPlain = "Searched meetings"
        static let readMeetingsPlain = "Read meetings"
        static let copy = "Copy"
        static let copyAnswer = "Copy answer"
        static let tryAgainQuestion = "Replace this answer?"
        static let retryReplacementMessage = "The new answer replaces this one and your edits to its draft."
        static let followUpHint = "Puts this question in the field"
        static let stateDone = "done"
        static let stateRunning = "running"
        static let stateFailed = "failed"

        static func searchedMeetings(_ count: Int) -> String { "Searched \(count) meetings" }

        static func readMeetings(_ count: Int) -> String { "Read \(count) meetings" }

        static func meetingsUsed(evidence: Int, eligible: Int) -> String {
            "\(evidence) of \(eligible) meetings used"
        }
    }

    /// The chat column beside a meeting and the quoted passage under its answer.
    enum DockedColumn {
        static let followUpPrompt = "Write a follow-up"
        static let openQuestionsPrompt = "Open questions"
        static let emptyPrompts = [followUpPrompt, openQuestionsPrompt]
        static let ask = "Ask"
        static let openInChat = "Open in Chat"
        static let closeAsk = "Close Ask"
        static let pause = "Pause"
        static let play = "Play"
        static let playFromPassage = "Play from this passage"
        static let recordingUnreadable = "This recording could not be read."

        static func at(_ timeLabel: String) -> String { "at \(timeLabel)" }
    }

    /// The waiting line taken from an answer and the card that decides it.
    enum NoteSuggestion {
        static let pendingReview = "Pending review"
        static let intoANote = "Into a note"
        static let waitInANote = "Wait in a note for review"
        static let chooseMeetingHint = "Choose the meeting whose note waits with the line"
        static let keep = "Keep"
        static let discard = "Discard"
        static let addToMyNotesHelp = "Add this line to My notes"
        static let removeLineHelp = "Remove this line without changing the notes"
        static let fromChat = "From chat"
        static let suggestionsFromChat = "Suggestions from chat"
        static let spokenOrigin = "Suggestion from chat, pending review"

        static func waitInNoteForReview(_ title: String) -> String {
            "Wait in the note for review: \(title)"
        }

        static func intoANoteFor(_ title: String) -> String { "Into a note, \(title)" }

        static func keepLabel(_ preview: String) -> String { "Keep suggestion: \(preview)" }

        static func discardLabel(_ preview: String) -> String { "Discard suggestion: \(preview)" }

        static func spoken(kind: String?, text: String, timestamp: String?) -> String {
            var parts = [spokenOrigin]
            if let kind, !kind.isEmpty { parts.append("\(kind):") }
            parts.append(text)
            if let timestamp { parts.append("at \(timestamp)") }
            return parts.joined(separator: " ")
        }
    }

    /// The settings panel of one chat.
    enum Inspector {
        static let chooseScopeHint = "Opens the meeting chooser"
        static let modelHeader = "Model"
        static let thinkingHeader = "Thinking"
        static let thinkingHelp = "How long the model reasons before it answers."
        static let defaultLevel = "Default"
        static let custom = "Custom"
        static let creativityHeader = "Creativity"
        static let customCreativity = "Custom creativity"
        static let instructionsHeader = "Instructions"
        static let optionalNote = "Optional"
        static let instructionsLabel = "Instructions for this chat"
        static let followDefaultHelp = "Follow the chat default again"
        static let saveDefaultHelp = "New chats start with these settings"

        static func thinkingLevel(_ level: String) -> String { "Thinking level, " + level }
    }

    /// The sources pane at the trailing edge of an answer.
    enum SourcePane {
        static let noSources = "No sources yet."
        static let pause = "Pause"
        static let play = "Play"
        static let pauseRecording = "Pause the recording"
        static let playRecording = "Play the recording from this passage"
        static let thisPassage = "this passage"
        static let selected = "selected"
        static let read = "read"

        static func minutes(_ count: Int) -> String { "\(count) min" }

        static func hours(_ count: Int) -> String { "\(count) h" }

        static func hoursMinutes(_ hours: Int, _ minutes: Int) -> String { "\(hours) h \(minutes) min" }

        static func source(_ number: Int) -> String { "Source \(number)" }

        static func sourceNumbers(_ numbers: String) -> String { "Source \(numbers)" }

        static func playHint(_ time: String?) -> String {
            "Plays the recording from \(time ?? thisPassage)"
        }
    }

    /// The popover over one cited passage and the disclosure of all sources.
    enum Citation {
        static func meetingsAndPassages(meetings: Int, passages: Int) -> String {
            let meetingsWord = meetings == 1 ? "meeting" : "meetings"
            let passagesWord = passages == 1 ? "passage" : "passages"
            return "\(meetings) \(meetingsWord) · \(passages) \(passagesWord)"
        }

        static func readPassage(number: Int, title: String) -> String {
            "Read passage \(number) from \(title)"
        }

        static func passageLabel(number: Int, kind: String, timestamp: String?, preview: String) -> String {
            "Passage \(number), \(kind)\(timestamp.map { ", \($0)" } ?? ""): \(preview)"
        }
    }

    /// The sheet that edits one answer draft.
    enum Draft {
        static let editDraft = "Edit draft"
        static let originalPreserved = "The original answer and its source references are preserved."
        static let editableAnswerDraft = "Editable answer draft"
        static let saveDraft = "Save draft"
    }

    /// The sheet that chooses the meetings one conversation can search.
    enum ScopePicker {
        static let intro = "Choose the meetings this conversation can search. Earlier answers keep their original sources."
        static let search = "Search"
        static let allSavedMeetings = "All saved meetings"
        static let folder = "Folder"
        static let specificMeetings = "Specific meetings"
        static let chooseAFolder = "Choose a folder"
        static let thisFolderOnly = "This folder only"
        static let folderOnlyDetail = "This folder only. Folders inside it are left out."
        static let findMeetingsPlaceholder = "Find meetings by title"
        static let noMeetingsSelected = "No meetings selected"
        static let clearSelection = "Clear selection"
        static let dateRange = "Date range"
        static let from = "From"
        static let through = "Through"
        static let invalidDate = "Enter a date like 2026-12-18."
        static let apply = "Apply"
        static let savedHistory = "Saved history"
        static let chooseMeetings = "Choose meetings"

        static func selected(_ count: Int) -> String { "\(count) selected" }

        static func selectedMeetings(_ count: Int) -> String {
            "\(count) selected meeting\(count == 1 ? "" : "s")"
        }

        static func folderOnly(_ name: String) -> String { "\(name) · \(thisFolderOnly)" }

        static let startTitle = "What would you like to know?"
        static let recordFirst = "Record a meeting first"
        static let inScope = "In scope"
        static let allMeetings = "All meetings"
        static let searchMeetings = "Search meetings…"
        static let searchFolders = "Search folders…"
        static let searchPeople = "Search people…"
        static let meetingsTab = "Meetings"
        static let foldersTab = "Folders"
        static let peopleTab = "People"
        static let clear = "Clear"
        static let noResults = "No results"
        static let suggestions = "Suggestions"
        static let recentChats = "Recent chats"
        static let scopeChooser = "Choose what this chat can search"

        static func selectedCount(_ count: Int) -> String { "\(count) selected" }
    }

    /// The names and reasons the model picker shows for a chat model.
    enum ModelCatalog {
        static let creativityNone = "None"
        static let creativityLow = "Low"
        static let creativityMedium = "Medium"
        static let creativityHigh = "High"
        static let creativityMaximum = "Maximum"
        static let claudeCodeSampling = "Claude Code sets its own sampling."
        static let chatGPTSampling = "ChatGPT reasoning models set their own sampling."
        static let gemmaSampling = "Gemma on this Mac answers with fixed, repeatable sampling."
        static let reasoningSampling = "Reasoning models set their own sampling."
        static let badgeThinking = "Thinking"
        static let badgeTools = "Tools"
        static let badgeVision = "Vision"
        static let badgeOnThisMac = "On this Mac"
        static let badgeDefault = "Default"
    }

    /// The Manage skills sheet: its header, the grouped list and the detail pane.
    enum SkillsManager {
        static let importSkill = "Import SKILL.md…"
        static let newSkill = "New skill"
        static let done = "Done"
        static let inMenu = "In menu"
        static let handleHelp = "Drag to reorder. Option-Command-Up and Down move the selected skill."
        static let shownInMenu = "Shown in menu"
        static let hiddenFromMenu = "Hidden from menu"
        static let hideFromMenu = "Hide from menu"
        static let showInMenu = "Show in menu"
        static let moveUp = "Move up"
        static let moveDown = "Move down"
        static let reads = "Reads"
        static let alsoUsedFor = "Also used for"
        static let tag = "Tag"
        static let instructions = "Instructions"
        static let readOnly = "Read only"
        static let instructionsUnreadable = "These instructions could not be read."
        static let noSkillSelected = "No skill selected"
        static let edit = "Edit…"
        static let duplicate = "Duplicate…"
        static let duplicateToEdit = "Duplicate to edit…"
        static let openInTemplates = "Open in Templates"
        static let deleteAction = "Delete…"
        static let reviewSkill = "Review skill"
        static let deleteTemplateMessage = "It is also a meeting template, so you lose it in the template picker too. Summarized meetings keep their notes."

        static func inMenuLabel(_ title: String) -> String { "\(inMenu), \(title)" }
        static let deleteTemplateButton = "Delete template"
        static func deleteTitle(_ title: String) -> String { "Delete “\(title)”?" }
    }

    /// The copy and keys the chat chrome shares.
    enum ChatPopoverCopy {
        static let placeholder = "Ask a question…"
        /// Shorter prompts for a narrow composer, longest first, so the prompt shortens before it clips.
        static let placeholderShort = "Ask a question…"
        static let placeholderMinimal = "Ask a question…"
        static let newChat = "New chat"
        static let findPlaceholder = "Find in chat…"
        static let sendLabel = "Send question, Command Return"
        static let sendKeyDescription = "⌘↵ sends, ↵ starts a new line"
        static let sendHelp = "Send question. ⌘↵ sends, ↵ starts a new line."
        static let composerHint = "⌘↵ sends, ↵ starts a new line"
        static let stopLabel = "Stop answer, Escape"
        static let stopHelp = "Stop answer (esc)"
        static let stopTitle = "Stop"
        static let plusMenuLabel = "More chat options"
        static let chooseMeetings = "Choose meetings…"
        static let plusMenuTitles = ["Attach files…", chooseMeetings, "@ Attach a meeting…", "Prepare a question…", "Skills…"]
        static let historyLabel = "Recent chats"
        static let sidebarLabel = "Show or hide chat history"
        static let searchLabel = "Find in chat"
        static let closeFindLabel = "Close find"
        /// Tooltip names the slash key beside the Skills label.
        static let skillsLabel = "Skills (/)"
        static let settingsLabel = "Chat settings"
        static let settingsHelp = "Chat settings (⌥⌘I)"
        static let modelHelp = "Choose the model for this chat (⌥⌘M)"
        static let inspectorTitle = "Chat settings"
        static let inspectorCloseLabel = "Close chat settings"
        static let inspectorThisChatBadge = "This chat"
        static let searchSavedMeetings = "Search saved meetings"
        static let searchSavedMeetingsHelp = "This chat can search your entire meeting library, including unattached meetings."
        static let canSearchAllMeetings = "Can search all meetings"
        static let inspectorSummaryNote = "Meeting summaries use the model chosen in Settings."
        static let inspectorInstructionsHelp = "Set the tone, length or format for this chat. The app's source rules still apply."
        static let inspectorInstructionsPlaceholder = "e.g. Keep replies brief"
        static let inspectorNoWebSearch = "Files are read when attached. Meeting content goes only to the selected model. Web search is off."
        static let resetLabel = "Reset"
        static let saveDefaultLabel = "Use for new chats"
        static let openWindowLabel = "Open Chat in a window"
        static let hideLabel = "Hide conversation"
        static let showLabel = "Show conversation"
        static let connectProvider = "Connect your meeting AI provider in Settings. Your question is saved here."
        static let openSettings = "Open Settings"
        static let tryAgain = "Try again"
        static let dismissNotice = "Dismiss"
        static let emptyChatsTitle = "What would you like to know?"
        static let emptyChatsDetail = "Use @ to add a meeting or / to choose a skill."
        /// The sidebar's one plain line while no chat is saved; the full empty state is the pane's.
        static let sidebarEmptyLine = "No chats yet"
        static let noMatchTitle = "No matching chats"
        static let noMatchDetail = "Try another search"
        static let searchChatsPlaceholder = "Search chats…"
        static let startConversationHelp = "Start a new conversation"
        static let findHelp = "Find in chat (⇧⌘F)"
        static let settingsOpenState = "Open"
        static let settingsClosedState = "Closed"
        static let searchChatsLabel = "Search chats"
        static let newChatHelp = "New chat (⇧⌘O)"
        static func deleteChatTitle(_ name: String) -> String { "Delete \"\(name)\"?" }
        static let deleteChatMessage = "Deletes the chat and its messages. Your meetings and notes stay."
        static func chatDeleted(_ name: String) -> String { "Deleted \"\(name)\"" }
        static func chatNotDeleted(_ name: String) -> String {
            "\"\(name)\" could not be deleted and is still in your chats."
        }
        static let renameChatTitle = "Rename chat"
        static let renameChatButton = "Rename chat"
        static let deleteChatButton = "Delete chat"
        static let chatTitleField = "Chat title"
        static let openChat = "Open chat"
        static let renameChatAction = "Rename…"
        static let deleteChatAction = "Delete chat…"
        static let chat = "Chat"
        static let askAboutMeetings = "Ask about meetings"
        static let widenScopeHint = "Widens the scope"
        static let unavailableWhileStreaming = "Unavailable while an answer streams"
        static let findingMeetingContext = "Finding meeting context"
        static let writingAnswer = "Writing answer"

        static func modelForThisChat(_ modelText: String) -> String { "Model for this chat, " + modelText }
    }

    /// The Settings row that names the chat default, under the meeting summary provider.
    enum ChatDefaultSettingsCopy {
        static let description = "New chats start with this model. Change it from a chat: Command-Return in the model picker, or Use for new chats. Meeting summaries keep the provider above."
        static let resetLabel = "Use summary model"
        static let sameAsSummaries = "Same as meeting summaries"

        static func label(config: AppConfig) -> String {
            guard let chatDefault = config.chatDefault, chatDefault.backend != nil || chatDefault.model != nil else { return sameAsSummaries }
            let resolved = ChatRequestOverlay.config(base: config, session: nil)
            let provider = MeetingSummaryBackendOption.resolved(resolved.meetingSummaryBackend)
            let name = ChatModelCatalog.displayName(provider: provider, model: MeetingTextGenerationClient.model(resolved),
                                                    config: resolved)
            return name + " · " + provider.label
        }
    }
}

/// Keeps callers in files shared with other pages on the short type name.
typealias ChatPopoverCopy = ChatCopy.ChatPopoverCopy
/// Keeps callers in files shared with other pages on the short type name.
typealias ChatDefaultSettingsCopy = ChatCopy.ChatDefaultSettingsCopy
