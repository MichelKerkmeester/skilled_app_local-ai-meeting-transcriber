// ───────────────────────────────────────────────────────────────
// MODULE: Templates Copy
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// The visible words of the Templates page and its manager sheet, grouped by the part that speaks them.
enum TemplatesCopy {
    static let templates = "Templates"
    static let ok = "OK"
    static let close = "Close"
    static let deleteTemplate = "Delete template"
    static let cancel = "Cancel"
    static let done = "Done"
    static let save = "Save"
    static let delete = "Delete"
    static let deleteEllipsis = "Delete…"
    static let edit = "Edit"
    static let editTemplate = "Edit template"
    static let duplicate = "Duplicate"
    static let newTemplate = "New template"
    static let templateName = "Template name"
    static let nameRequired = "Enter a template name."
    static let importAction = "Import"
    static let importEllipsis = "Import…"
    static let importing = "Importing…"
    static let exportAction = "Export"
    static let icon = "Icon"
    static let custom = "Custom"
    static let chooseJSONTemplateFile = "Choose a JSON template file"
    static let deleteMessage =
        "Meetings that used this template keep their own copy of it."

    static func deleteTitle(_ name: String) -> String { "Delete \"\(name)\"?" }

    static func importTemplatesTitle(_ appName: String) -> String { "Import \(appName) Templates" }

    static func exportTemplatesTitle(_ appName: String) -> String { "Export \(appName) Templates" }

    /// The manager sheet that creates, edits and deletes templates.
    enum Manager {
        static let title = "Meeting templates"
        static let emptyTitle = "Create your first template"
        static let emptyDetail = "Reuse instructions in Chat and meeting summaries, like “List decisions and next steps.”"
        static let closeEditingHelp = "Finish or cancel template editing before closing."
        static let closeManagerHelp = "Close template manager"
        static let newSkill = "New skill"
        static let editSkill = "Edit skill"
        static let availableInChat = "Available in Chat and meeting summaries."
        static let name = "Name"
        static let description = "Description"
        static let prompt = "Prompt"
        static let namePlaceholder = "Customer follow-up"
        static let skillDescriptionPlaceholder = "One line that says what it does"
        static let skillDescriptionLabel = "Skill description"
        static let promptRequired = "Enter the prompt instructions for this template."
        static let createTemplate = "Create template"
        static let saveChanges = "Save changes"
        static let chooseMarkdownFile = "Choose a UTF-8 Markdown file under 64 KB."

        static func importNote(_ appName: String) -> String {
            "Imports the instructions only. Scripts, supporting files and external tools aren’t available in \(appName)."
        }
    }

    /// The Templates page, its list, editor, validation and actions.
    enum Page {
        static let contentError = "Write instructions or an output layout for this template."
        static let keptDraftConflict =
            "The stored template changed or was removed. The kept text is open as a new unsaved template."
        static let previewSampleNotice = "This preview uses a sample on this Mac. It runs without a model."
        static let validationDefaultMessage = "Remove the line or use Insert placeholder."
        static let removeLineTitle = "Remove line"
        static let goToErrorTitle = "Go to error"
        static let malformedPlaceholder = "Malformed placeholder"
        static let unclosedPlaceholder = "Unclosed placeholder"
        static let outputLayoutTooLong = "Output layout is too long"
        static let brokenLayoutNote = "Fix the layout to see its preview."
        static let defaultForNewMeetings = "Default for new meetings"
        static let customLayout = "Custom layout"
        static let instructionsOnly = "Instructions only"
        static let duplicateToEdit = "Duplicate to edit"
        static let startersHeading = "Starters · Read only"
        static let autoLead = "Auto is the general fallback."
        static let autoRest =
            "It is used when a meeting has no template and no default is set, and when the default template is deleted. It does not choose a template for you."
        static let starterLead = "Starters are read-only."
        static let starterRest =
            "Duplicate one to change it. Your copy appears under Custom and will not pick up later changes to the starter."
        static let layoutRule =
            "When a layout is set the model must follow it, and your instructions guide the content. Leave it empty and your instructions decide the layout."
        static let instructionsHelpWithLayout =
            "Sent with every summary, before the layout. Describe focus and tone. The layout below decides the headings."
        static let instructionsHelpNoLayout =
            "Sent with every summary. Write the sections you want, what goes in each and the tone. Placeholders such as {{title}} are not filled here."
        static let layoutHelpWithLayout =
            "The model keeps these headings in this order and replaces each placeholder. Any other line is kept as you wrote it."
        static let layoutHelpNoLayoutPrefix = "The exact headings and order of the notes. "
        static let emptyLayoutHint =
            "Empty. This template uses the layout written in its instructions. Type / to add a block."
        static let textOnlyNote = "This layout is edited as plain text, so nothing in it changes by itself."
        static let showAsTextTitle = "Show as text"
        static let showAsDocumentTitle = "Show as document"
        static let sampleResultTitle = "Sample result"
        static let layoutFootnote = "Leave the layout blank to use only your instructions."
        static let noPlaceholdersNote = "This layout has no placeholders."
        static let defaultSwitchTitle = "Use for new meetings"
        static let defaultSwitchHelp = "Existing meeting notes stay as they are."
        static let customTemplate = "Custom template"
        static let starterNoticeTitle = "Read-only starter"
        static let starterNoticeMessage =
            "Duplicate to customize a copy. Set as default uses this version for future meetings."
        static let firstTemplateTitle = "Create your first template"
        static let firstTemplateDetail = "Start with a blank template or copy a starter."
        static let discardChangesContinue = "Discard your changes to continue."
        static let outlineIntroNoSections =
            "With instructions only, the exact output depends on the meeting. Your instructions name no sections, so the model decides the layout."
        static let outlineIntroSections =
            "With instructions only, the exact output depends on the meeting. These are the sections the model is asked for:"
        static let destinationNewTemplate = "a new template"
        static let destinationTemplateList = "the template list"
        static let yourTemplates = "Your templates"
        static let starters = "Starters"
        static let yours = "Yours"
        static let builtIn = "Built in"
        static let unsavedDraft = "Unsaved draft"
        static let continueDraft = "Continue"
        static let discardDraft = "Discard"
        static let discardDraftQuestion = "Discard the unsaved draft?"
        static let discardDraftDetail = "The unsaved draft is removed. Stored templates stay as they are."
        static let madeWithAI = "Made with AI"
        static let readOnly = "Read-only"
        static let libraryPanelWidth = "Templates list panel width"

        static func madeWithAI(date: String) -> String {
            "\(madeWithAI) · \(date)"
        }

        static func blockCount(_ count: Int) -> String {
            count == 1 ? "1 block" : "\(count) blocks"
        }
        static let defaultBadge = "Default"
        static let changeIcon = "Change icon"
        static let moveUp = "Move up"
        static let moveDown = "Move down"
        static let startFromStarter = "Start from a starter"
        static let setAsDefault = "Set as default"
        static let importTemplatesAction = "Import templates…"
        static let exportTemplatesAction = "Export templates…"
        static let instructions = "Instructions"
        static let outputLayout = "Output layout"
        static let optional = "Optional"
        static let insertPlaceholder = "Insert placeholder"
        static let example = "Example"
        static let showEditorHelp = "Show the editor"
        static let showExampleHelp = "Show the example"
        static let shown = "Shown"
        static let hidden = "Hidden"
        static let templateEditor = "Template editor"
        static let editNameHint = "Click to edit the name"
        static let chooseTemplate = "Choose a template"
        static let selectTemplate = "Select a template"
        static let noSelectionTitle = "Select a template or create one"
        static let noSelectionDetail =
            "Choose a starter or custom template in the list, or create a new template."
        static let iconPicker = "Icon picker"
        static let noInstructions = "No instructions. The output layout is sent alone."
        static let createLayoutFromHeadings = "Create layout from headings"
        static let keepInstructionsOnly = "Keep instructions only"
        static let whatIsSent = "What is sent to the model"
        static let autoKind = "Auto"
        static let builtInKind = "Built-in"
        static let rowBlockRemoved = "Block removed."
        static let undo = "Undo"
        static let dismissMessage = "Dismiss message"
        static let dismissKeptDraft = "Dismiss kept draft message"
        static let keepEditing = "Keep editing"
        static let discardChanges = "Discard changes"
        static let leaveDraftTitle = "Leave this draft?"
        static let cannotSaveYet = "Cannot save the template yet."
        static let saveFailed = "Could not save the template to config.json."
        static let templateSaved = "Template saved."
        static let importAlreadyRunning = "An import is already running."
        static let examplePanelWidth = "Example panel width"
        static let backToTemplates = "Back to templates"
        static let keepInstructionsNoteEnding = "Keep instructions only if you want the model to write every section."

        static func headingHelperNote(headingCount: Int, withoutPlaceholder: Int) -> (lead: String, rest: String) {
            let lead = "Your instructions contain \(headingCount) \(headingCount == 1 ? "heading" : "headings")."
            let copies = "Create layout from headings copies \(headingCount == 1 ? "it" : "them") here."
            let limit: String
            if withoutPlaceholder == 0 {
                limit = "Each one gets a placeholder the model fills."
            } else {
                let sections: String
                if withoutPlaceholder == headingCount {
                    sections = withoutPlaceholder == 1 ? "1 section" : "\(withoutPlaceholder) sections"
                } else {
                    sections = withoutPlaceholder == 1 ? "the other section" : "the other \(withoutPlaceholder) sections"
                }
                limit = "Only a heading that names a summary, actions or decisions gets a placeholder the model fills, so \(sections) would keep the text you write under \(withoutPlaceholder == 1 ? "it" : "them"). " + keepInstructionsNoteEnding
            }
            return (lead, "\(copies) \(limit)")
        }

        static func validationSummary(errorCount: Int) -> String {
            errorCount == 1
                ? "1 placeholder error blocks saving."
                : "\(errorCount) placeholder errors block saving."
        }

        static func unknownPlaceholder(_ token: String) -> String { "Unknown placeholder \(token)" }

        static func lineNumber(_ line: Int) -> String { "Line \(line)" }

        static func errorPosition(_ count: Int) -> String { "1 of \(count)" }

        static func listMetadata(isDefault: Bool, hasLayout: Bool, isStarter: Bool) -> String? {
            if isDefault { return defaultForNewMeetings }
            guard !isStarter else { return nil }
            return hasLayout ? customLayout : instructionsOnly
        }

        static func importTitle(isImporting: Bool) -> String {
            isImporting ? TemplatesCopy.importing : TemplatesCopy.importEllipsis
        }

        static func instructionsHelp(hasLayout: Bool) -> String {
            hasLayout ? instructionsHelpWithLayout : instructionsHelpNoLayout
        }

        static func layoutHelp(hasLayout: Bool) -> String {
            hasLayout ? layoutHelpWithLayout : layoutHelpNoLayoutPrefix + layoutRule
        }

        static func editorKindLabel(isNew: Bool) -> String {
            isNew ? TemplatesCopy.newTemplate : customTemplate
        }

        static func leavePrompt(destination: String?) -> String {
            guard let destination, !destination.isEmpty else { return discardChangesContinue }
            return "Discard your changes to open \(destination)."
        }

        static func destinationCopy(_ name: String) -> String { "a copy of \(name)" }

        static func outlineIntro(sectionCount: Int) -> String {
            sectionCount == 0 ? outlineIntroNoSections : outlineIntroSections
        }

        static func templateNameLabel(_ displayName: String) -> String {
            "Template name, \(displayName)"
        }

        static func noLayoutHelp(_ title: String) -> String {
            "None. \(title) uses the layout written in its instructions."
        }
    }

    /// The notices of the kept unsaved draft beside the library.
    enum DraftKeeper {
        static let blockedCurrentSuffix =
            " The current draft could not be written and stays in memory only. The app will try again with the next change."
        static let removalFailed =
            "The kept template draft could not be removed. The app will try again with the next change."
        static let writeFailed =
            "The unsaved template draft could not be written. It stays in memory and the app will try again with the next change."

        static func movedOne(_ path: String) -> String {
            "The kept template draft could not be read. It was moved to \(path)."
        }

        static func movedMany(earlier: String, last: String) -> String {
            "Kept template drafts could not be read. They were moved to \(earlier) and \(last)."
        }

        static func blocked(_ path: String) -> String {
            "The kept template draft could not be read or moved aside. It remains at \(path)."
        }
    }
}
