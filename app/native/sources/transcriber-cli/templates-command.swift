// ───────────────────────────────────────────────────────────────
// MODULE: Templates Command
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import ArgumentParser
import Foundation
import TranscriberCore

// MARK: - 2. PAYLOADS
/// One fault of `check`, with the place in the input it stands.
struct TemplateFaultPayload: Encodable, Equatable {
    let place: String
    let message: String
}

struct TemplateCheckPayload: Encodable {
    let ok: Bool
    let name: String?
    let faults: [TemplateFaultPayload]
}

struct TemplateSectionPayload: Encodable {
    let heading: String
    let kind: String?
    let instruction: String
    let form: String
}

struct TemplateRowPayload: Encodable {
    let id: String
    let name: String
    let group: String
    let blocks: Int
    let isDefault: Bool
    let origin: String?
    let commandLineCreatedAt: String?
    let commandLineDate: String?
}

struct TemplateListPayload: Encodable {
    let templates: [TemplateRowPayload]
    let shown: Int
    let total: Int
}

struct TemplateDetailPayload: Encodable {
    let id: String
    let name: String
    let group: String
    let isDefault: Bool
    let origin: String?
    let commandLineCreatedAt: String?
    let commandLineDate: String?
    let prompt: String
    let skeleton: String?
    let sections: [TemplateSectionPayload]
}

/// The answer of `create` and `update`. Without `--yes` nothing is written and `confirmationCommand` names the confirming call.
struct TemplateWritePayload: Encodable {
    let action: String
    let template: String
    let templateID: String?
    let written: Bool
    let verified: Bool?
    let transcriberRunning: Bool?
    let appliedThrough: String?
    let configPath: String
    let backupPath: String?
    let setDefault: Bool
    let confirmationRequired: Bool
    let confirmationCommand: String?
}

// MARK: - 3. INPUT
/// One section of a template input, as the command line reads it.
struct TemplateInputSection: Equatable {
    var kind: TemplateBlockKind?
    var heading: String
    var instruction: String
    var form: String
    var length: String
}

/// A template input that passed the shape check.
struct TemplateInput: Equatable {
    var name: String
    var instructions: String
    var sections: [TemplateInputSection]
    var icon: String?
}

enum TemplateInputRules {
    static let forms = ["text", "bullets", "checklist"]
    static let lengths = ["one-line", "a-few-lines", "short", "long", "as-needed"]

    /// A kind word as the input may write it, matched without case, spaces or underscores.
    static func kind(for word: String) -> TemplateBlockKind?? {
        let folded = word.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            .replacingOccurrences(of: "_", with: "-")
            .replacingOccurrences(of: " ", with: "-")
        switch folded {
        case "summary": return .summary
        case "action-items", "actions", "next-steps", "actionitems": return .actionItems
        case "decisions": return .decisions
        case "questions": return .questions
        case "quotes": return .quotes
        case "numbers": return .numbers
        case "per-person", "perperson": return .perPerson
        case "timeline": return .timeline
        case "blank", "custom": return .some(nil)
        default: return nil
        }
    }

    static func kindName(_ kind: TemplateInputSection) -> String? {
        kind.kind?.rawValue
    }

    /// The word for a form field, with the spellings a writer may use told as one.
    static func formName(_ word: String) -> String? {
        let folded = word.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch folded {
        case "text", "plain": return "text"
        case "bullets", "bullet": return "bullets"
        case "checklist", "tasks", "task": return "checklist"
        default: return nil
        }
    }

    /// The word for a length field, with the phrases the editor shows told as one.
    static func lengthName(_ word: String) -> String? {
        let folded = word.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            .replacingOccurrences(of: "_", with: "-")
        switch folded {
        case "one-line", "one line", "one-line-per-task", "one line per task", "one-line-each", "one line each":
            return "one-line"
        case "a-few-lines", "a few lines", "few-lines": return "a-few-lines"
        case "short": return "short"
        case "long": return "long"
        case "as-needed", "as needed", "": return "as-needed"
        default: return nil
        }
    }

    /// The form a section takes when the input names none, by what its kind writes.
    static func defaultForm(for kind: TemplateBlockKind?) -> String {
        switch kind {
        case .actionItems: return "checklist"
        case .summary, nil: return "text"
        case .decisions, .questions, .quotes, .numbers, .perPerson, .timeline: return "bullets"
        }
    }

    /// The lines of an instruction in their form: a checklist line and a bullet line without
    /// their marker, so each written line carries the form marker once.
    static func bodyLines(instruction: String, form: String, length: String) -> [String] {
        var lines = instruction.components(separatedBy: "\n").map {
            $0.trimmingCharacters(in: CharacterSet(charactersIn: " \t\r"))
        }
        while lines.first == "" { lines.removeFirst() }
        while lines.last == "" { lines.removeLast() }
        // The closing sentence a length writes is the one the editor reads back, so the
        // command line and the page never tell a length in different words.
        if let chosen = TemplateBlockLength(rawValue: length), let last = lines.indices.last {
            let recognized = TemplateBlockLength.recognized(in: lines[last]) != nil
            let applied = chosen.applying(to: lines[last])
                .trimmingCharacters(in: CharacterSet(charactersIn: " \t\r"))
            lines[last] = recognized ? applied : applied + (chosen.closingSentence ?? "")
        }
        return lines.map { line in
            var text = line
            for marker in ["- [ ] ", "- [x] ", "- [X] ", "- "] where text.hasPrefix(marker) {
                text = String(text.dropFirst(marker.count))
                break
            }
            switch form {
            case "bullets": return "- " + text
            case "checklist": return "- [ ] " + text
            default: return text
            }
        }
    }
}

// MARK: - 4. WRITE ENVIRONMENT
/// What a templates write needs from the world around it. The live values look for a running
/// app and post the relay request. A test passes its own, so no test touches a real app.
struct TemplatesWriteEnvironment {
    var now: () -> Date = { Date() }
    var isTranscriberRunning: () -> Bool = DictionaryCLI.transcriberIsRunning
    var relayTimeout: TimeInterval = 10
    /// Nil means the live relay to the running app.
    var sendRelay: ((_ action: String, _ template: CustomMeetingTemplate, _ setDefault: Bool, _ timeout: TimeInterval) throws -> TemplateApplyReply)? = nil
}

// MARK: - 5. TEMPLATES CLI
enum TemplatesCLI {
    static let customKey = "custom_meeting_templates"
    static let defaultKey = "default_meeting_template_id"
    static let backupFolderName = "templates-backups"

    static func configURL(_ context: CLIContext) -> URL {
        SettingsCLI.configURL(context)
    }

    static func readObject(_ context: CLIContext) throws -> (object: [String: Any], snapshot: JSONConfigSnapshot?, warnings: [String]) {
        try SettingsCLI.readObject(context)
    }

    /// The custom templates of the config object, read as the app reads them. A malformed
    /// list is refused, so a write never replaces a list it could not read.
    static func customTemplates(in object: [String: Any]) throws -> [CustomMeetingTemplate] {
        guard let stored = object[customKey], !(stored is NSNull) else { return [] }
        guard let data = try? JSONSerialization.data(withJSONObject: stored),
              let templates = try? JSONDecoder().decode([CustomMeetingTemplate].self, from: data) else {
            throw CLIError.databaseError(
                "The template list in config.json could not be read.",
                fix: "Open Skilled Transcriber once, then run the command again. Nothing was written.")
        }
        return templates
    }

    static func normalized(name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }

    static func blockCount(prompt: String, skeleton: String?) -> Int {
        let hasLayout = skeleton?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        let source = hasLayout ? (skeleton ?? "") : prompt
        return TemplateBlockDocument(source: source).blocks.count
    }

    static func row(id: String, name: String, group: String, prompt: String, skeleton: String?,
                    isDefault: Bool, origin: String?, createdAt: String?, dateLabel: String?) -> TemplateRowPayload {
        TemplateRowPayload(
            id: id, name: name, group: group,
            blocks: blockCount(prompt: prompt, skeleton: skeleton),
            isDefault: isDefault, origin: origin,
            commandLineCreatedAt: createdAt, commandLineDate: dateLabel)
    }

    static func list(context: CLIContext) throws -> (TemplateListPayload, [String]) {
        let (object, _, warnings) = try readObject(context)
        let custom = try customTemplates(in: object)
        let defaultID = object[defaultKey] as? String ?? ""
        var rows = TemplateApplyRelay.libraryOrder(customTemplates: custom).map { template in
            row(id: template.id, name: template.name, group: "yours", prompt: template.prompt,
                skeleton: template.skeleton, isDefault: template.id == defaultID,
                origin: template.origin?.rawValue, createdAt: template.commandLineCreatedAt,
                dateLabel: template.commandLineDateLabel)
        }
        let builtIns = [MeetingTemplates.auto] + MeetingTemplates.builtIns
        rows += builtIns.map { definition in
            row(id: definition.id, name: definition.title, group: "built-in", prompt: definition.promptBody,
                skeleton: definition.skeleton, isDefault: definition.id == defaultID,
                origin: "built-in", createdAt: nil, dateLabel: nil)
        }
        return (TemplateListPayload(templates: rows, shown: rows.count, total: rows.count), warnings)
    }

    /// The template a name or id stands for: a custom template first, then a built-in.
    static func resolve(_ needleRaw: String, custom: [CustomMeetingTemplate]) throws -> (id: String, name: String, custom: CustomMeetingTemplate?) {
        let needle = needleRaw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else {
            throw CLIError.invalidInput("No template name was given.", fix: "Run `transcriber-cli templates list` to see every template.")
        }
        if let template = custom.first(where: { $0.id == needle }) {
            return (template.id, template.name, template)
        }
        let matches = custom.filter { normalized(name: $0.name) == normalized(name: needle) }
        if matches.count > 1 {
            let ids = matches.map(\.id)
            throw CLIError.invalidInput(
                "The name \(needle) matches more than one template: \(ids.joined(separator: ", ")).",
                fix: "Pass the template id: \(ids.joined(separator: " or ")).")
        }
        if let template = matches.first {
            return (template.id, template.name, template)
        }
        let builtIns = [MeetingTemplates.auto] + MeetingTemplates.builtIns
        if let definition = builtIns.first(where: { $0.id == needle || normalized(name: $0.title) == normalized(name: needle) }) {
            return (definition.id, definition.title, nil)
        }
        let names = (custom.map(\.name) + builtIns.map(\.title)).joined(separator: ", ")
        throw CLIError.notFound(
            "No template has the name \(needle).",
            fix: "Run `transcriber-cli templates list` to see every template. Known names: \(names).")
    }

    static func get(context: CLIContext, nameOrID: String) throws -> (TemplateDetailPayload, [String]) {
        let (object, _, warnings) = try readObject(context)
        let custom = try customTemplates(in: object)
        let defaultID = object[defaultKey] as? String ?? ""
        let resolved = try resolve(nameOrID, custom: custom)
        if let template = resolved.custom {
            return (detail(id: template.id, name: template.name, group: "yours",
                           isDefault: template.id == defaultID, origin: template.origin?.rawValue,
                           createdAt: template.commandLineCreatedAt, dateLabel: template.commandLineDateLabel,
                           prompt: template.prompt, skeleton: template.skeleton), warnings)
        }
        guard let definition = ([MeetingTemplates.auto] + MeetingTemplates.builtIns).first(where: { $0.id == resolved.id }) else {
            throw CLIError.notFound("No template has the name \(nameOrID).", fix: "Run `transcriber-cli templates list` to see every template.")
        }
        return (detail(id: definition.id, name: definition.title, group: "built-in",
                       isDefault: definition.id == defaultID, origin: "built-in",
                       createdAt: nil, dateLabel: nil,
                       prompt: definition.promptBody, skeleton: definition.skeleton), warnings)
    }

    static func detail(id: String, name: String, group: String, isDefault: Bool, origin: String?,
                       createdAt: String?, dateLabel: String?, prompt: String, skeleton: String?) -> TemplateDetailPayload {
        let hasLayout = skeleton?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        let document = TemplateBlockDocument(source: hasLayout ? (skeleton ?? "") : prompt)
        let sections = document.blocks.map { block in
            let body = block.body(in: document.source)
            let format = TemplateBlockDocument.format(ofBody: body)
            return TemplateSectionPayload(
                heading: block.title,
                kind: TemplateBlockKind.kind(forHeading: block.title)?.rawValue,
                instruction: TemplateBlockDocument.displayBody(body),
                form: format == .tasks ? "checklist" : format == .bullets ? "bullets" : "text")
        }
        return TemplateDetailPayload(
            id: id, name: name, group: group, isDefault: isDefault, origin: origin,
            commandLineCreatedAt: createdAt, commandLineDate: dateLabel,
            prompt: prompt, skeleton: skeleton, sections: sections)
    }
}

// MARK: - 6. CHECK AND BUILD
extension TemplatesCLI {
    /// Reads one input datum and names every fault with its place. Stores nothing.
    static func parse(_ data: Data) -> (input: TemplateInput?, faults: [TemplateFaultPayload]) {
        var faults: [TemplateFaultPayload] = []
        func fault(_ place: String, _ message: String) {
            faults.append(TemplateFaultPayload(place: place, message: message))
        }
        guard let object = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
            return (nil, [TemplateFaultPayload(place: "root", message: "The input is not a JSON object with name, instructions and sections.")])
        }
        let name: String
        if let raw = object["name"] as? String {
            name = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if name.isEmpty { fault("name", "Give the template a name.") }
            if name.contains("\n") || name.contains("\r") { fault("name", "The name stands on one line.") }
        } else {
            name = ""
            fault("name", object["name"] == nil ? "Give the template a name." : "The name is a line of text.")
        }
        let instructions: String
        if let raw = object["instructions"] as? String {
            instructions = raw
        } else {
            instructions = ""
            fault("instructions", object["instructions"] == nil
                ? "Give the instructions for the whole note."
                : "The instructions are text.")
        }
        var sections: [TemplateInputSection] = []
        if let rawSections = object["sections"] as? [Any] {
            for (index, rawSection) in rawSections.enumerated() {
                let place = "sections[\(index)]"
                guard let section = rawSection as? [String: Any] else {
                    fault(place, "Each section is an object with kind, heading, instruction, form and length.")
                    continue
                }
                var kind: TemplateBlockKind? = nil
                var kindKnown = true
                if let word = section["kind"] as? String {
                    if let found = TemplatesCLI.kind(forWord: word) {
                        kind = found
                    } else {
                        kindKnown = false
                        fault("\(place).kind", "The kind \(word) is not one of summary, action-items, decisions, questions, quotes, numbers, per-person, timeline or blank.")
                    }
                } else if section["kind"] != nil {
                    kindKnown = false
                    fault("\(place).kind", "The kind is a word such as summary or decisions.")
                }
                _ = kindKnown
                let heading: String
                if let raw = section["heading"] as? String {
                    heading = raw.trimmingCharacters(in: .whitespacesAndNewlines)
                    if heading.isEmpty { fault("\(place).heading", "Give the section a heading.") }
                    if heading.contains("\n") || heading.contains("\r") { fault("\(place).heading", "The heading stands on one line.") }
                    if heading.hasPrefix("#") { fault("\(place).heading", "The command line writes the heading marks, so write the heading words only.") }
                    if heading.contains("{{") { fault("\(place).heading", "A heading holds words, not a code. Codes stand in the page under Text.") }
                } else {
                    heading = ""
                    fault("\(place).heading", section["heading"] == nil ? "Give the section a heading." : "The heading is a line of text.")
                }
                let instruction: String
                if let raw = section["instruction"] as? String {
                    instruction = raw
                    if raw.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        fault("\(place).instruction", "Say in plain words what the section writes.")
                    }
                } else {
                    instruction = ""
                    fault("\(place).instruction", section["instruction"] == nil ? "Say in plain words what the section writes." : "The instruction is text.")
                }
                var form = TemplateInputRules.defaultForm(for: kind)
                if let word = section["form"] {
                    if let raw = word as? String, let found = TemplateInputRules.formName(raw) {
                        form = found
                    } else if word is NSNull {
                        form = TemplateInputRules.defaultForm(for: kind)
                    } else {
                        fault("\(place).form", "The form is text, bullets or checklist.")
                    }
                }
                var length = "as-needed"
                if let word = section["length"] {
                    if let raw = word as? String, let found = TemplateInputRules.lengthName(raw) {
                        length = found
                    } else if word is NSNull {
                        length = "as-needed"
                    } else {
                        fault("\(place).length", "The length is one-line, a-few-lines, short, long or as-needed.")
                    }
                }
                sections.append(TemplateInputSection(
                    kind: kind, heading: heading, instruction: instruction, form: form, length: length))
            }
        } else if object["sections"] != nil {
            fault("sections", "The sections are a list of section objects.")
        }
        if instructions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && sections.isEmpty {
            fault("instructions", "Give instructions, a section, or both, so the template holds words.")
        }
        var icon: String? = nil
        if let raw = object["icon"] {
            if let word = raw as? String,
               MeetingTemplates.customIconOptions.contains(where: { $0.symbolName == word }) {
                icon = word
            } else {
                fault("icon", "The icon is one of the symbols the Templates page offers.")
            }
        }
        guard faults.isEmpty else { return (nil, faults) }
        return (TemplateInput(name: name, instructions: instructions, sections: sections, icon: icon), [])
    }

    /// The kind a word stands for, where nil inside means a blank section of the person's own.
    static func kind(forWord word: String) -> TemplateBlockKind?? {
        TemplateInputRules.kind(for: word)
    }

    static func check(_ data: Data) -> TemplateCheckPayload {
        let (input, faults) = parse(data)
        return TemplateCheckPayload(ok: faults.isEmpty, name: input?.name, faults: faults)
    }

    /// The prompt the app stores for one checked input: the instructions first, then one
    /// heading block per section with its instruction in its form.
    static func prompt(for input: TemplateInput) -> String {
        var prompt = input.instructions.trimmingCharacters(in: .whitespacesAndNewlines)
        for section in input.sections {
            let body = TemplateInputRules.bodyLines(
                instruction: section.instruction, form: section.form, length: section.length)
                .joined(separator: "\n")
            let block = "## \(section.heading)\n\(body)"
            prompt = prompt.isEmpty ? block : prompt + "\n\n" + block
        }
        return prompt
    }

    static func isoDate(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        return formatter.string(from: date)
    }

    /// A template made from one checked input, marked as the command line made it and when.
    static func makeTemplate(from input: TemplateInput, now: Date) -> CustomMeetingTemplate {
        CustomMeetingTemplate(
            name: input.name,
            prompt: prompt(for: input),
            icon: input.icon ?? MeetingTemplates.customIconFallback,
            skeleton: nil,
            summary: nil,
            origin: .commandLine,
            commandLineCreatedAt: isoDate(now))
    }

    static func faultSummary(_ faults: [TemplateFaultPayload]) -> String {
        faults.map { "\($0.place): \($0.message)" }.joined(separator: " ")
    }
}

// MARK: - 7. CREATE AND UPDATE
extension TemplatesCLI {
    static func existingNameFault(_ name: String, custom: [CustomMeetingTemplate]) -> String? {
        if custom.contains(where: { normalized(name: $0.name) == normalized(name: name) }) {
            return "A template named \(name) already exists."
        }
        let builtIns = [MeetingTemplates.auto] + MeetingTemplates.builtIns
        if builtIns.contains(where: { normalized(name: $0.title) == normalized(name: name) }) {
            return "A built-in template is already named \(name). Pick another name."
        }
        return nil
    }

    static func create(
        context: CLIContext, data: Data, yes: Bool, setDefault: Bool,
        inputFlag: String, environment: TemplatesWriteEnvironment
    ) throws -> (TemplateWritePayload, [String]) {
        let flag = TemplateInputSource.shellFlag(inputFlag)
        let (input, faults) = parse(data)
        guard let input else {
            throw CLIError.invalidInput(faultSummary(faults), fix: "Run `transcriber-cli templates check \(flag)` to see every fault with its place.")
        }
        let (object, snapshot, warnings) = try readObject(context)
        let custom = try customTemplates(in: object)
        if let refusal = existingNameFault(input.name, custom: custom) {
            throw CLIError.invalidInput(refusal, fix: "Pick another name, or run `transcriber-cli templates update \(input.name) \(flag) --yes` to change the one that stands.")
        }
        let template = makeTemplate(from: input, now: environment.now())
        return try apply(action: "create", template: template, setDefault: setDefault, yes: yes,
                         inputFlag: flag, targetName: nil, context: context, object: object, snapshot: snapshot,
                         custom: custom, environment: environment, warnings: warnings)
    }

    static func update(
        context: CLIContext, nameOrID: String, data: Data, yes: Bool, setDefault: Bool,
        inputFlag: String, environment: TemplatesWriteEnvironment
    ) throws -> (TemplateWritePayload, [String]) {
        let flag = TemplateInputSource.shellFlag(inputFlag)
        let (input, faults) = parse(data)
        guard let input else {
            throw CLIError.invalidInput(faultSummary(faults), fix: "Run `transcriber-cli templates check \(flag)` to see every fault with its place.")
        }
        let (object, snapshot, warnings) = try readObject(context)
        let custom = try customTemplates(in: object)
        let resolved = try resolve(nameOrID, custom: custom)
        guard let old = resolved.custom else {
            throw CLIError.invalidInput("\(resolved.name) is built in and reads only here.",
                                        fix: "Create a template of your own with `transcriber-cli templates create \(flag) --yes`, or duplicate it in the Templates page.")
        }
        if normalized(name: input.name) != normalized(name: old.name),
           let refusal = existingNameFault(input.name, custom: custom) {
            throw CLIError.invalidInput(refusal, fix: "Pick another name for the updated template.")
        }
        var template = makeTemplate(from: input, now: environment.now())
        template = CustomMeetingTemplate(
            id: old.id, name: input.name, prompt: template.prompt,
            icon: input.icon ?? old.icon, skeleton: nil, summary: old.summary,
            origin: .commandLine, commandLineCreatedAt: template.commandLineCreatedAt)
        return try apply(action: "update", template: template, setDefault: setDefault, yes: yes,
                         inputFlag: flag, targetName: nameOrID, context: context, object: object, snapshot: snapshot,
                         custom: custom, old: old, environment: environment, warnings: warnings)
    }

    private static func apply(
        action: String, template: CustomMeetingTemplate, setDefault: Bool, yes: Bool,
        inputFlag: String, targetName: String?, context: CLIContext, object: [String: Any], snapshot: JSONConfigSnapshot?,
        custom: [CustomMeetingTemplate], old: CustomMeetingTemplate? = nil,
        environment: TemplatesWriteEnvironment, warnings: [String]
    ) throws -> (TemplateWritePayload, [String]) {
        let configPath = configURL(context).path
        func payload(written: Bool, verified: Bool?, running: Bool?, through: String?,
                     backup: String?, templateID: String?) -> TemplateWritePayload {
            TemplateWritePayload(
                action: action, template: template.name, templateID: templateID,
                written: written, verified: verified, transcriberRunning: running,
                appliedThrough: through, configPath: configPath, backupPath: backup,
                setDefault: setDefault, confirmationRequired: !written,
                confirmationCommand: written ? nil
                    : "transcriber-cli templates \(action)\(targetName.map { " " + SpeakerCLI.shellQuoted($0) } ?? "") \(inputFlag) --yes\(setDefault ? " --set-default" : "")\(context.storeArguments)")
        }
        guard yes else {
            return (payload(written: false, verified: nil, running: nil, through: nil, backup: nil, templateID: template.id), warnings)
        }
        if environment.isTranscriberRunning() {
            let reply: TemplateApplyReply
            if let sendRelay = environment.sendRelay {
                reply = try sendRelay(action, template, setDefault, environment.relayTimeout)
            } else {
                reply = try liveRelay(context: context, action: action, template: template,
                                      setDefault: setDefault, timeout: environment.relayTimeout)
            }
            guard reply.ok else {
                throw CLIError.invalidInput(reply.message ?? "The template could not be changed by Skilled Transcriber.", fix: reply.fix)
            }
            let (afterObject, _, _) = try readObject(context)
            let after = try customTemplates(in: afterObject)
            let appliedID = reply.templateID ?? template.id
            guard after.contains(where: { $0.id == appliedID && $0.prompt == template.prompt }) else {
                throw CLIError.databaseError("The template was applied but could not be verified by reading the settings file back.", fix: "Run `transcriber-cli templates get \(template.name)` to see its words.")
            }
            if setDefault {
                guard afterObject[defaultKey] as? String == appliedID else {
                    throw CLIError.databaseError("The template was applied but the default could not be verified.", fix: "Run `transcriber-cli templates list` to see the default.")
                }
            }
            return (payload(written: true, verified: true, running: true, through: "relay",
                            backup: reply.backupPath, templateID: appliedID), warnings)
        }
        return try writeClosed(
            action: action, template: template, setDefault: setDefault, context: context,
            object: object, snapshot: snapshot, custom: custom, old: old,
            payload: payload, environment: environment, warnings: warnings)
    }

    private static func writeClosed(
        action: String, template: CustomMeetingTemplate, setDefault: Bool, context: CLIContext,
        object: [String: Any], snapshot: JSONConfigSnapshot?, custom: [CustomMeetingTemplate],
        old: CustomMeetingTemplate?,
        payload: (_ written: Bool, _ verified: Bool?, _ running: Bool?, _ through: String?,
                  _ backup: String?, _ templateID: String?) -> TemplateWritePayload,
        environment: TemplatesWriteEnvironment, warnings: [String]
    ) throws -> (TemplateWritePayload, [String]) {
        let url = configURL(context)
        let baseSnapshot: JSONConfigSnapshot
        if let snapshot {
            baseSnapshot = snapshot
        } else {
            try FileManager.default.createDirectory(at: context.supportDirectory, withIntermediateDirectories: true)
            let empty = Data("{}".utf8)
            do {
                try empty.write(to: url, options: .withoutOverwriting)
            } catch {
                throw CLIError.databaseError("config.json could not be created.", fix: "Open Skilled Transcriber once, then run the command again.")
            }
            try? FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
            baseSnapshot = JSONConfigSnapshot(url: url, bytes: empty)
        }
        var backupPath: String? = nil
        if let old {
            backupPath = try writeBackup(old, beside: context.supportDirectory, now: environment.now())
        }
        var updated = custom
        if action == "update", let old, let index = updated.firstIndex(where: { $0.id == old.id }) {
            updated[index] = template
        } else {
            updated.append(template)
        }
        let modeBefore = (try? FileManager.default.attributesOfItem(atPath: url.path))?[.posixPermissions] as? NSNumber
        func writeKey(_ value: Data, key: String, over base: JSONConfigSnapshot) throws -> JSONConfigWrite {
            do {
                return try DictionaryConfigFile.writeValue(value, key: key, over: base, now: environment.now())
            } catch let error as DictionaryConfigFileError {
                throw DictionaryCLI.cliError(error)
            }
        }
        let listData: Data
        do {
            listData = try JSONEncoder().encode(updated)
        } catch {
            throw CLIError.databaseError("The template list could not be written as JSON.")
        }
        let write = try writeKey(listData, key: customKey, over: baseSnapshot)
        var base = write.readBack.map { JSONConfigSnapshot(url: url, bytes: $0) } ?? baseSnapshot
        if setDefault {
            let valueData = try JSONEncoder().encode(template.id)
            let defaultWrite = try writeKey(valueData, key: defaultKey, over: base)
            if let readBack = defaultWrite.readBack { base = JSONConfigSnapshot(url: url, bytes: readBack) }
        }
        if let modeBefore {
            try? FileManager.default.setAttributes([.posixPermissions: modeBefore.intValue], ofItemAtPath: url.path)
        }
        let readBackObject = (try? JSONSerialization.jsonObject(with: base.bytes)) as? [String: Any] ?? object
        let after = (try? customTemplates(in: readBackObject)) ?? []
        guard after.contains(where: { $0.id == template.id && $0.prompt == template.prompt }) else {
            throw CLIError.databaseError("The template was written but could not be verified by reading the settings file back.", fix: "Run `transcriber-cli templates get \(template.name)` to see its words.")
        }
        if setDefault {
            guard (readBackObject[defaultKey] as? String) == template.id else {
                throw CLIError.databaseError("The template was written but the default could not be verified.", fix: "Run `transcriber-cli templates list` to see the default.")
            }
        }
        return (payload(true, true, false, "config", backupPath, template.id), warnings)
    }

    /// Keeps one copy of the old version beside the config and says where it stands.
    static func writeBackup(_ old: CustomMeetingTemplate, beside supportDirectory: URL, now: Date) throws -> String {
        do {
            return try TemplateApplyRelay.writeBackup(old, beside: supportDirectory, now: now)
        } catch {
            throw CLIError.databaseError("The copy of the old template could not be written.", fix: "Nothing was written. Check the support folder is writable, then run the command again.")
        }
    }

    static func backupSlug(_ name: String) -> String {
        let folded = name.lowercased().components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty }.joined(separator: "-")
        return folded.isEmpty ? "template" : String(folded.prefix(40))
    }

    static func backupStamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter.string(from: date)
    }

    // MARK: - 8. LIVE RELAY
    /// Posts one request to the running app and waits for its reply file in a private folder.
    static func liveRelay(
        context: CLIContext, action: String, template: CustomMeetingTemplate,
        setDefault: Bool, timeout: TimeInterval
    ) throws -> TemplateApplyReply {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(SettingsApplyRelay.replyFolderPrefix + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: folder) }
        let replyURL = folder.appendingPathComponent(SettingsApplyRelay.replyFileName)
        let request = TemplateApplyRequest(
            action: action, template: template, setDefault: setDefault,
            replyPath: replyURL.path, supportPath: context.supportDirectory.path)
        do {
            DistributedNotificationCenter.default().postNotificationName(
                TemplateApplyRelay.requestNotification, object: nil, userInfo: try request.userInfo(), deliverImmediately: true)
        } catch {
            throw CLIError.databaseError("The template request could not be posted.", fix: "Close Skilled Transcriber, then run the command again.")
        }
        let deadline = Date().addingTimeInterval(timeout)
        repeat {
            if let data = try? Data(contentsOf: replyURL) {
                guard let reply = try? JSONDecoder().decode(TemplateApplyReply.self, from: data), reply.id == request.id else {
                    throw CLIError.databaseError("Skilled Transcriber wrote a reply this command cannot read.", fix: "Update transcriber-cli and Skilled Transcriber to the same build.")
                }
                return reply
            }
            Thread.sleep(forTimeInterval: 0.05)
        } while Date() < deadline
        throw CLIError.databaseUnavailable(
            "Skilled Transcriber did not answer within \(Int(timeout)) seconds.",
            fix: "Close Skilled Transcriber, then run the command again. The command never writes the settings file beside a running app.")
    }
}

// MARK: - 9. COMMANDS
struct TemplatesCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "templates",
        abstract: "List, read, check, create and update meeting templates. There is no delete.",
        subcommands: [
            TemplatesListCommand.self,
            TemplatesGetCommand.self,
            TemplatesCheckCommand.self,
            TemplatesCreateCommand.self,
            TemplatesUpdateCommand.self,
        ]
    )

    static let usageFix = "Run `transcriber-cli spec` for valid usage."

    static func failureContext(arguments: [String]) -> (command: String, context: CLIContext)? {
        guard arguments.first == "templates" else { return nil }
        let known = Set(configuration.subcommands.compactMap { $0.configuration.commandName })
        var command = "transcriber-cli templates"
        if arguments.count > 1, known.contains(arguments[1]) { command += " " + arguments[1] }
        func option(_ name: String) -> String? {
            var value: String?
            for (index, argument) in arguments.enumerated() {
                if argument == name, index + 1 < arguments.count, !arguments[index + 1].hasPrefix("-") {
                    value = arguments[index + 1]
                }
                if argument.hasPrefix(name + "=") { value = String(argument.dropFirst(name.count + 1)) }
            }
            return value
        }
        return (command, CLIContext(dbPath: option("--db-path"), supportDir: option("--support-dir")))
    }

    static func failureError(_ error: Error) -> CLIError {
        if let error = error as? CLIError { return error }
        if TranscriberCLI.exitCode(for: error).rawValue == ExitCode.validationFailure.rawValue {
            return .invalidInput(TranscriberCLI.message(for: error), fix: usageFix)
        }
        return .databaseError(error.localizedDescription)
    }

    static let specEntries: [CommandSpecPayload.SpecCommand] = [
        .init(
            name: "templates list",
            usage: "transcriber-cli templates list [--json] [--support-dir <dir>]",
            summary: "List the templates in page order: your own first with Meeting and Daily first, then the built-in ones. Shows blocks, the default mark, the origin and the date a command line template was made. Read-only.",
            examples: ["transcriber-cli templates list", "transcriber-cli templates list --json"]),
        .init(
            name: "templates get",
            usage: "transcriber-cli templates get <name-or-id> [--json] [--support-dir <dir>]",
            summary: "Show one template with its stored words and its sections as heading, instruction and form. Read-only.",
            examples: ["transcriber-cli templates get \"Weekly client update\"", "transcriber-cli templates get one-to-one"]),
        .init(
            name: "templates check",
            usage: "transcriber-cli templates check (--file <path> | --stdin) [--json] [--support-dir <dir>]",
            summary: "Check a template input of name, instructions and sections and name every fault with its place. Stores nothing. A section holds kind, heading, instruction, form and length.",
            examples: ["transcriber-cli templates check --file weekly.json", "cat weekly.json | transcriber-cli templates check --stdin --json"]),
        .init(
            name: "templates create",
            usage: "transcriber-cli templates create (--file <path> | --stdin) [--set-default] [--yes] [--json] [--support-dir <dir>]",
            summary: "Create a template from a checked input file or standard input. Refuses a name that already stands. Without --yes nothing is written. With --yes the running app applies it through the relay, or the command writes config.json with a backup when the app is closed. --set-default also makes it the default. There is no delete.",
            examples: ["transcriber-cli templates create --file weekly.json", "transcriber-cli templates create --file weekly.json --yes", "cat weekly.json | transcriber-cli templates create --stdin --yes --set-default"]),
        .init(
            name: "templates update",
            usage: "transcriber-cli templates update <name-or-id> (--file <path> | --stdin) [--set-default] [--yes] [--json] [--support-dir <dir>]",
            summary: "Replace one of your own templates from a checked input, keeping a copy of the old version beside config.json and saying where. Refuses while the template is being edited in the running app. Without --yes nothing is written. --set-default also makes it the default.",
            examples: ["transcriber-cli templates update \"Weekly client update\" --file weekly.json --yes"]),
    ]
}

/// Reads the input datum of check, create and update from a file or standard input.
enum TemplateInputSource {
    static func read(file: String?, stdin: Bool) throws -> (data: Data, flag: String) {
        if let file {
            guard let data = try? Data(contentsOf: URL(fileURLWithPath: file)) else {
                throw CLIError.invalidInput("The input file \(file) could not be read.", fix: "Give a path to a JSON file with name, instructions and sections.")
            }
            return (data, shellFlag("--file \(file)"))
        }
        if stdin {
            return (FileHandle.standardInput.readDataToEndOfFile(), "--stdin")
        }
        throw CLIError.invalidInput("No input file was given.", fix: "Pass --file <path> or --stdin with name, instructions and sections as JSON.")
    }

    /// The input flag with a file path quoted for the shell, so a path with spaces stays one
    /// argument in a printed confirmation command.
    static func shellFlag(_ flag: String) -> String {
        guard flag.hasPrefix("--file ") else { return flag }
        let path = String(flag.dropFirst("--file ".count))
        if path.count >= 2, path.hasPrefix("'"), path.hasSuffix("'") { return flag }
        return "--file " + SpeakerCLI.shellQuoted(path)
    }
}

struct TemplatesListCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "list", abstract: "List every template in page order. Read-only.")
    @OptionGroup var global: GlobalOptions
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func output() throws -> (TemplateListPayload, [String]) {
        try TemplatesCLI.list(context: CLIContext(options: global))
    }

    func run() throws {
        let (payload, warnings) = try output()
        if json {
            emitSuccess(command: "transcriber-cli templates list", data: payload, dbPath: CLIContext(options: global).databaseURL, warnings: warnings)
            return
        }
        var currentGroup = ""
        for row in payload.templates {
            if row.group != currentGroup {
                currentGroup = row.group
                print(row.group == "yours" ? "Yours" : "Built in")
            }
            var line = "  \(row.name)  \(row.blocks) blocks"
            if row.isDefault { line += "  Default" }
            if row.origin == "commandLine", let date = row.commandLineDate { line += "  Made with AI · \(date)" }
            print(line)
        }
        for warning in warnings { print(warning) }
    }
}

struct TemplatesGetCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "get", abstract: "Show one template. Read-only.")
    @OptionGroup var global: GlobalOptions
    @Argument(help: "Template name or id.") var name: String
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func output() throws -> (TemplateDetailPayload, [String]) {
        try TemplatesCLI.get(context: CLIContext(options: global), nameOrID: name)
    }

    func run() throws {
        let (payload, warnings) = try output()
        if json {
            emitSuccess(command: "transcriber-cli templates get", data: payload, dbPath: CLIContext(options: global).databaseURL, warnings: warnings)
            return
        }
        print("\(payload.name)  \(payload.blocksText)")
        if payload.origin == "commandLine", let date = payload.commandLineDate {
            print("Made with AI · \(date)")
        }
        for section in payload.sections {
            print("  \(section.heading)  \(section.form)  \(section.instruction)")
        }
        for warning in warnings { print(warning) }
    }
}

private extension TemplateDetailPayload {
    var blocksText: String {
        sections.count == 1 ? "1 block" : "\(sections.count) blocks"
    }
}

struct TemplatesCheckCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "check", abstract: "Check a template input and name every fault. Stores nothing.")
    @OptionGroup var global: GlobalOptions
    @Option(name: .long, help: "Read the template input JSON from this file.") var file: String?
    @Flag(name: .long, help: "Read the template input JSON from standard input.") var stdin = false
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func output() throws -> TemplateCheckPayload {
        let (data, _) = try TemplateInputSource.read(file: file, stdin: stdin)
        return TemplatesCLI.check(data)
    }

    func run() throws {
        let payload = try output()
        if json {
            emitSuccess(command: "transcriber-cli templates check", data: payload, dbPath: CLIContext(options: global).databaseURL)
            return
        }
        if payload.ok {
            print("OK. \(payload.name ?? "The template") can be created.")
        } else {
            for fault in payload.faults {
                print("\(fault.place): \(fault.message)")
            }
        }
    }
}

struct TemplatesCreateCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "create", abstract: "Create a template from a checked input. Needs --yes to write.")
    @OptionGroup var global: GlobalOptions
    @Option(name: .long, help: "Read the template input JSON from this file.") var file: String?
    @Flag(name: .long, help: "Read the template input JSON from standard input.") var stdin = false
    @Flag(name: .long, help: "Also make the template the default for new meetings.") var setDefault = false
    @Flag(name: .long, help: "Write the template. Without it, nothing is written.") var yes = false
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func output(environment: TemplatesWriteEnvironment = TemplatesWriteEnvironment()) throws -> (TemplateWritePayload, [String]) {
        let (data, flag) = try TemplateInputSource.read(file: file, stdin: stdin)
        return try TemplatesCLI.create(
            context: CLIContext(options: global), data: data, yes: yes,
            setDefault: setDefault, inputFlag: flag, environment: environment)
    }

    func run() throws {
        let (payload, warnings) = try output()
        if json {
            emitSuccess(command: "transcriber-cli templates create", data: payload, dbPath: CLIContext(options: global).databaseURL, warnings: warnings)
            return
        }
        print(payload.written ? "Created \(payload.template)." : "Not written. Run: \(payload.confirmationCommand ?? "")")
    }
}

struct TemplatesUpdateCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "update", abstract: "Update one of your own templates, keeping a copy of the old version. Needs --yes to write.")
    @OptionGroup var global: GlobalOptions
    @Argument(help: "Template name or id to update.") var name: String
    @Option(name: .long, help: "Read the template input JSON from this file.") var file: String?
    @Flag(name: .long, help: "Read the template input JSON from standard input.") var stdin = false
    @Flag(name: .long, help: "Also make the template the default for new meetings.") var setDefault = false
    @Flag(name: .long, help: "Write the change. Without it, nothing is written.") var yes = false
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func output(environment: TemplatesWriteEnvironment = TemplatesWriteEnvironment()) throws -> (TemplateWritePayload, [String]) {
        let (data, flag) = try TemplateInputSource.read(file: file, stdin: stdin)
        return try TemplatesCLI.update(
            context: CLIContext(options: global), nameOrID: name, data: data, yes: yes,
            setDefault: setDefault, inputFlag: flag, environment: environment)
    }

    func run() throws {
        let (payload, warnings) = try output()
        if json {
            emitSuccess(command: "transcriber-cli templates update", data: payload, dbPath: CLIContext(options: global).databaseURL, warnings: warnings)
            return
        }
        if payload.written {
            print("Updated \(payload.template).")
            if let backup = payload.backupPath { print("The old version stands in \(backup).") }
        } else {
            print("Not written. Run: \(payload.confirmationCommand ?? "")")
        }
    }
}
