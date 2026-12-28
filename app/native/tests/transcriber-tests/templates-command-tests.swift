// ───────────────────────────────────────────────────────────────
// MODULE: Templates Command Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp
@testable import TranscriberCLI

@Suite("Templates command", .serialized)
struct TemplatesCommandTests {
    /// A config folder of its own, so no test touches the real library or the real config.
    private struct Fixture {
        let root: URL
        let context: CLIContext
        let configURL: URL
        let meeting: CustomMeetingTemplate
        let daily: CustomMeetingTemplate
        let now: Date

        init() throws {
            root = FileManager.default.temporaryDirectory
                .appendingPathComponent("transcriber-templates-cli-\(UUID().uuidString)", isDirectory: true)
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
            context = CLIContext(dbPath: nil, supportDir: root.path)
            configURL = root.appendingPathComponent("config.json")
            meeting = CustomMeetingTemplate(
                id: "meeting-own", name: "Meeting",
                prompt: "Summarize the meeting using the sections below.\n\n## Summary\nWrite a short overview.",
                icon: "doc.text.fill")
            daily = CustomMeetingTemplate(
                id: "daily-own", name: "Daily",
                prompt: "Write the day in a few lines.",
                icon: "calendar")
            now = ISO8601DateFormatter().date(from: "2026-12-10T12:00:00Z") ?? Date()
            let weekly = CustomMeetingTemplate(
                id: "weekly-own", name: "Weekly review",
                prompt: "Close the week.\n\n## Wins\n- Name the win.",
                icon: "doc.text.fill")
            let templatesData = try JSONEncoder().encode([weekly, daily, meeting])
            let object: [String: Any] = [
                "custom_meeting_templates": try JSONSerialization.jsonObject(with: templatesData),
                "default_meeting_template_id": "meeting-own",
                "folder_order": [2, 1],
            ]
            let data = try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
            try data.write(to: configURL, options: .atomic)
        }

        func remove() { try? FileManager.default.removeItem(at: root) }

        func object() throws -> [String: Any] {
            let data = try Data(contentsOf: configURL)
            return try JSONSerialization.jsonObject(with: data) as? [String: Any] ?? [:]
        }

        func storedTemplates() throws -> [CustomMeetingTemplate] {
            try TemplatesCLI.customTemplates(in: object())
        }

        func environment(running: Bool = false) -> TemplatesWriteEnvironment {
            TemplatesWriteEnvironment(now: { now }, isTranscriberRunning: { running })
        }
    }

    private func inputData(_ object: [String: Any]) throws -> Data {
        try JSONSerialization.data(withJSONObject: object)
    }

    private var weeklyInput: [String: Any] {
        [
            "name": "Weekly client update",
            "instructions": "Write a short update for the client. Use plain language.",
            "sections": [
                [
                    "kind": "summary", "heading": "Progress",
                    "instruction": "Summarize what changed for the client this week.",
                    "form": "text", "length": "a-few-lines",
                ],
                [
                    "kind": "action-items", "heading": "Next steps",
                    "instruction": "List each task with its owner and due date.",
                    "form": "checklist", "length": "one-line",
                ],
                [
                    "kind": "decisions", "heading": "Decisions",
                    "instruction": "List what the team agreed on.",
                ],
                [
                    "kind": "blank", "heading": "Risks",
                    "instruction": "Name anything that could still slow the launch.",
                    "form": "bullets",
                ],
            ],
        ]
    }

    @Test("List stands in page order with Meeting and Daily first, then the built-in templates")
    func listOrder() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let (payload, _) = try TemplatesCLI.list(context: fixture.context)
        let yours = payload.templates.filter { $0.group == "yours" }.map(\.name)
        #expect(Array(yours.prefix(2)) == ["Meeting", "Daily"])
        #expect(payload.templates.first { $0.group == "yours" }?.isDefault == true)
        #expect(payload.templates.contains { $0.group == "built-in" && $0.name == "One to one" })
        let ordered = TemplateApplyRelay.libraryOrder(customTemplates: [fixture.daily, fixture.meeting])
        #expect(ordered.map(\.name) == ["Meeting", "Daily"])
    }

    @Test("The page opens on the default and falls back to the first starter")
    func initialSelection() {
        #expect(MeetingTemplatesPageLogic.initialSelection(
            defaultID: "meeting-own", customIDs: ["meeting-own"], starterIDs: ["auto", "one-to-one"]) == "meeting-own")
        #expect(MeetingTemplatesPageLogic.initialSelection(
            defaultID: "gone", customIDs: ["meeting-own"], starterIDs: ["auto", "one-to-one"]) == "auto")
        #expect(MeetingTemplatesPageLogic.initialSelection(
            defaultID: "", customIDs: [], starterIDs: ["auto"]) == "auto")
    }

    @Test("Check accepts one good input and the built prompt stands as blocks")
    func checkGoodInput() throws {
        let payload = TemplatesCLI.check(try inputData(weeklyInput))
        #expect(payload.ok)
        #expect(payload.name == "Weekly client update")
        #expect(payload.faults.isEmpty)
        let (input, faults) = TemplatesCLI.parse(try inputData(weeklyInput))
        #expect(faults.isEmpty)
        let built = try #require(input)
        let prompt = TemplatesCLI.prompt(for: built)
        #expect(prompt.hasPrefix("Write a short update for the client."))
        #expect(prompt.contains("## Progress"))
        #expect(prompt.contains("## Next steps"))
        #expect(prompt.contains("- [ ] List each task with its owner and due date. Keep each point to one line."))
        #expect(prompt.contains("- List what the team agreed on."))
        let document = TemplateBlockDocument(source: prompt)
        #expect(document.parts.joined() == prompt)
        #expect(document.blocks.map(\.title) == ["Progress", "Next steps", "Decisions", "Risks"])
    }

    @Test("Check names every fault with its place and stores nothing")
    func checkFaults() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let before = try Data(contentsOf: fixture.configURL)
        let bad: [String: Any] = [
            "instructions": 4,
            "sections": [
                ["kind": "mood", "heading": "", "instruction": "", "form": "sparkle", "length": "huge"],
                ["heading": "# Codes", "instruction": "Say it."],
                "plain text",
            ],
            "icon": "not-a-symbol",
        ]
        let payload = TemplatesCLI.check(try inputData(bad))
        #expect(!payload.ok)
        let places = payload.faults.map(\.place)
        for place in ["name", "instructions", "sections[0].kind", "sections[0].heading",
                      "sections[0].instruction", "sections[0].form", "sections[0].length",
                      "sections[1].heading", "sections[2]", "icon"] {
            #expect(places.contains(place), "missing fault at \(place)")
        }
        #expect(try Data(contentsOf: fixture.configURL) == before)

        let notObject = TemplatesCLI.check(Data("[1, 2]".utf8))
        #expect(notObject.faults.first?.place == "root")
        let empty = TemplatesCLI.check(try inputData(["name": "Solo", "instructions": "", "sections": [Any]()]))
        #expect(empty.faults.contains { $0.place == "instructions" })
    }

    @Test("Create without yes writes nothing, with yes lands closed with its origin and date")
    func createClosed() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let data = try inputData(weeklyInput)
        let dryRun = try TemplatesCLI.create(
            context: fixture.context, data: data, yes: false, setDefault: false,
            inputFlag: "--file weekly.json", environment: fixture.environment())
        #expect(!dryRun.0.written)
        #expect(dryRun.0.confirmationCommand?.contains("--yes") == true)
        #expect(!(try fixture.storedTemplates().contains { $0.name == "Weekly client update" }))

        let written = try TemplatesCLI.create(
            context: fixture.context, data: data, yes: true, setDefault: false,
            inputFlag: "--file weekly.json", environment: fixture.environment())
        #expect(written.0.written)
        #expect(written.0.appliedThrough == "config")
        #expect(try fixture.object()["default_meeting_template_id"] as? String == "meeting-own")
        let stored = try #require(try fixture.storedTemplates().first { $0.name == "Weekly client update" })
        #expect(stored.origin == .commandLine)
        #expect(stored.commandLineCreatedAt?.hasPrefix("2026-12-10") == true)
        #expect(stored.commandLineDateLabel == "10.12.2026")
        #expect(stored.prompt.contains("## Progress"))
        #expect((try fixture.object()["folder_order"] as? [Int]) == [2, 1])

        let detail = try TemplatesCLI.get(context: fixture.context, nameOrID: "Weekly client update")
        #expect(detail.0.origin == "commandLine")
        #expect(detail.0.sections.map(\.heading) == ["Progress", "Next steps", "Decisions", "Risks"])
        #expect(detail.0.sections[1].form == "checklist")
    }

    @Test("Create refuses a name that stands and a built-in name, with set-default behind its flag")
    func createRefusals() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        func refusal(_ name: String) -> String? {
            do {
                _ = try TemplatesCLI.create(
                    context: fixture.context,
                    data: try inputData(["name": name, "instructions": "Write it."]),
                    yes: true, setDefault: false, inputFlag: "--stdin", environment: fixture.environment())
                return nil
            } catch let error as CLIError {
                return error.errorBody.message
            } catch {
                return "other"
            }
        }
        #expect(refusal("Meeting")?.contains("already exists") == true)
        #expect(refusal("One to one")?.contains("built-in") == true)
        #expect(!(try fixture.storedTemplates().contains { $0.name == "Solo" }))

        _ = try TemplatesCLI.create(
            context: fixture.context, data: try inputData(weeklyInput),
            yes: true, setDefault: true, inputFlag: "--stdin", environment: fixture.environment())
        let object = try fixture.object()
        let weeklyID = try #require(try fixture.storedTemplates().first { $0.name == "Weekly client update" }).id
        #expect(object["default_meeting_template_id"] as? String == weeklyID)
    }

    @Test("Update keeps a copy of the old version beside the config and says where")
    func updateWithCopy() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        _ = try TemplatesCLI.create(
            context: fixture.context, data: try inputData(weeklyInput),
            yes: true, setDefault: false, inputFlag: "--stdin", environment: fixture.environment())
        let before = try #require(try fixture.storedTemplates().first { $0.name == "Weekly client update" })
        var changed = weeklyInput
        changed["instructions"] = "Write a shorter update for the client."
        let updated = try TemplatesCLI.update(
            context: fixture.context, nameOrID: "Weekly client update", data: try inputData(changed),
            yes: true, setDefault: false, inputFlag: "--stdin", environment: fixture.environment())
        #expect(updated.0.written)
        let backupPath = try #require(updated.0.backupPath)
        #expect(backupPath.contains("templates-backups"))
        #expect(FileManager.default.fileExists(atPath: backupPath))
        let backupData = try Data(contentsOf: URL(fileURLWithPath: backupPath))
        let backup = try CustomMeetingTemplateCodec.decode(backupData)
        #expect(backup.first?.prompt == before.prompt)
        let after = try #require(try fixture.storedTemplates().first { $0.id == before.id })
        #expect(after.prompt.hasPrefix("Write a shorter update"))
        #expect(after.id == before.id)
        #expect(after.origin == .commandLine)
        #expect(try fixture.object()["default_meeting_template_id"] as? String == "meeting-own")

        do {
            _ = try TemplatesCLI.update(
                context: fixture.context, nameOrID: "One to one", data: try inputData(changed),
                yes: true, setDefault: false, inputFlag: "--stdin", environment: fixture.environment())
            Issue.record("A built-in template must refuse an update.")
        } catch let error as CLIError {
            #expect(error.errorBody.message.contains("built in") == true)
        }
    }

    @Test("A live write goes through the relay and its refusal stands")
    func liveRelay() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let configURL = fixture.configURL
        var environment = fixture.environment(running: true)
        var allocatedID: String?
        environment.sendRelay = { action, template, setDefault, _ in
            var object = (try? JSONSerialization.jsonObject(with: Data(contentsOf: configURL))) as? [String: Any] ?? [:]
            var templates = (try? TemplatesCLI.customTemplates(in: object)) ?? []
            let stored: CustomMeetingTemplate
            if action == "update", let index = templates.firstIndex(where: { $0.id == template.id }) {
                stored = template
                templates[index] = stored
            } else {
                let newID = UUID().uuidString
                stored = CustomMeetingTemplate(
                    id: newID, name: template.name, prompt: template.prompt, icon: template.icon,
                    skeleton: template.skeleton, summary: template.summary, origin: template.origin,
                    commandLineCreatedAt: template.commandLineCreatedAt)
                templates.append(stored)
                allocatedID = newID
            }
            object[TemplatesCLI.customKey] = try JSONSerialization.jsonObject(with: JSONEncoder().encode(templates))
            if setDefault { object[TemplatesCLI.defaultKey] = stored.id }
            try JSONSerialization.data(withJSONObject: object).write(to: configURL, options: .atomic)
            return TemplateApplyReply(id: "test", ok: true, templateID: stored.id)
        }
        let written = try TemplatesCLI.create(
            context: fixture.context, data: try inputData(weeklyInput),
            yes: true, setDefault: true, inputFlag: "--stdin", environment: environment)
        let newID = try #require(allocatedID)
        #expect(newID != "")
        #expect(written.0.written)
        #expect(written.0.appliedThrough == "relay")
        #expect(written.0.templateID == newID)
        #expect(try fixture.object()[TemplatesCLI.defaultKey] as? String == newID)
        #expect(try fixture.storedTemplates().contains { $0.id == newID && $0.name == "Weekly client update" })

        var refusing = fixture.environment(running: true)
        refusing.sendRelay = { _, _, _, _ in
            TemplateApplyReply(id: "test", ok: false,
                               message: "Weekly client update is being edited in Skilled Transcriber, so nothing changed.",
                               fix: "Save or cancel the edit in the Templates page, then run the command again.")
        }
        do {
            _ = try TemplatesCLI.update(
                context: fixture.context, nameOrID: "Weekly client update", data: try inputData(weeklyInput),
                yes: true, setDefault: false, inputFlag: "--stdin", environment: refusing)
            Issue.record("A refusal from the app must stand.")
        } catch let error as CLIError {
            #expect(error.errorBody.message.contains("being edited") == true)
        }
    }

    @Test("The codec carries the origin and date, and a config without them still loads")
    func codecOrigin() throws {
        let template = CustomMeetingTemplate(
            name: "Weekly client update", prompt: "Write it.",
            origin: .commandLine, commandLineCreatedAt: "2026-12-10T12:00:00Z")
        let decoded = try CustomMeetingTemplateCodec.decode(CustomMeetingTemplateCodec.encode([template]))
        #expect(decoded.first?.origin == .commandLine)
        #expect(decoded.first?.commandLineCreatedAt == "2026-12-10T12:00:00Z")
        #expect(decoded.first?.commandLineDateLabel == "10.12.2026")

        let plain = Data(#"{"custom_meeting_templates":[{"id":"a","name":"Old","prompt":"Write it.","icon":"doc.text.fill"}]}"#.utf8)
        let old = try CustomMeetingTemplateCodec.decode(plain)
        #expect(old.first?.name == "Old")
        #expect(old.first?.origin == nil)
        #expect(old.first?.commandLineDateLabel == nil)
    }

    @Test("A stored template read as a draft is clean, so a save back changes nothing")
    func roundTripClean() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let stored = try #require(try fixture.storedTemplates().first { $0.id == "meeting-own" })
        let draft = MeetingTemplatesPageLogic.Draft(template: stored)
        let original = MeetingTemplatesPageLogic.Draft(template: stored)
        #expect(!MeetingTemplatesPageLogic.isDirty(draft: draft, original: original))
        let document = TemplateBlockDocument(source: stored.prompt)
        #expect(document.parts.joined() == stored.prompt)
    }

    @Test("Block display words hide codes, samples stand by kind, and a form rewrites only markers")
    func blockDisplay() {
        let codeBody = "{{summary}}\n"
        #expect(TemplateBlocksLogic.displayText(body: codeBody, heading: "Summary")
            == "Write a short overview of the meeting.")
        #expect(TemplateBlocksLogic.displayText(body: codeBody, heading: "Progress")
            == "Write a short overview of the meeting.")
        #expect(TemplateBlocksLogic.displayText(body: "{{mood}}\n", heading: "Custom")
            == "{{mood}}")
        #expect(TemplateBlocksLogic.displayText(body: "{{mood}}\n", heading: "Summary")
            == "{{mood}}")
        #expect(TemplateBlocksLogic.sampleLines(forHeading: "Next steps")?.first?.hasPrefix("- [ ]") == true)
        #expect(TemplateBlocksLogic.sampleLines(forHeading: "Risks") == nil)
        let formed = TemplateBlocksLogic.bodyWithForm(
            displayed: "List each task.\nSecond line.", format: .tasks, lineBreak: "\n")
        #expect(formed == "- [ ] List each task.\n- [ ] Second line.")
        let unformed = TemplateBlocksLogic.bodyWithForm(
            displayed: "- [ ] List each task.", format: .plain, lineBreak: "\n")
        #expect(unformed == "List each task.")
        #expect(TemplateBlocksLogic.topChips(in: "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n")
            == [.title, .date, .attendees])
        #expect(TemplateBlocksLogic.topLiteralLines(in: "# {{title}}\n\nDate: {{date}}\nAttendees: {{attendees}}\n").isEmpty)
    }

    @Test("A chosen length replaces another closing sentence and ignores loose words")
    func commandLineLengthReplacesClosingSentence() throws {
        func prompt(instruction: String, length: String) throws -> String {
            let data = try JSONSerialization.data(withJSONObject: [
                "name": "Fixture",
                "instructions": "Write it.",
                "sections": [[
                    "kind": "summary", "heading": "Risks",
                    "instruction": instruction, "form": "text", "length": length,
                ]],
            ])
            let (input, faults) = TemplatesCLI.parse(data)
            #expect(faults.isEmpty)
            return TemplatesCLI.prompt(for: try #require(input))
        }
        let shortToLong = try prompt(instruction: "Keep it short.", length: "long")
        #expect(shortToLong.contains("Write the detail the meeting holds."))
        #expect(!shortToLong.contains("Keep it short."))
        let looseWords = try prompt(
            instruction: "Keep the note to one line. List the risks.", length: "long")
        #expect(looseWords.contains("Keep the note to one line. List the risks. Write the detail the meeting holds."))
        let plain = try prompt(instruction: "List the risks.", length: "short")
        #expect(plain.contains("List the risks. Keep it short."))
    }

    @Test("A name two custom templates share is refused with both ids")
    func ambiguousNameRefused() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let first = CustomMeetingTemplate(id: "same-one", name: "Same", prompt: "First words.", icon: "doc.text.fill")
        let second = CustomMeetingTemplate(id: "same-two", name: "Same", prompt: "Second words.", icon: "doc.text.fill")
        let templatesData = try JSONEncoder().encode([first, second])
        let object: [String: Any] = [
            "custom_meeting_templates": try JSONSerialization.jsonObject(with: templatesData),
            "default_meeting_template_id": "same-one",
        ]
        try JSONSerialization.data(withJSONObject: object, options: [.prettyPrinted, .sortedKeys])
            .write(to: fixture.configURL, options: .atomic)

        do {
            _ = try TemplatesCLI.get(context: fixture.context, nameOrID: "Same")
            Issue.record("An ambiguous template name must be refused.")
        } catch let error as CLIError {
            #expect(error.errorBody.message.contains("same-one"))
            #expect(error.errorBody.message.contains("same-two"))
            #expect(error.errorBody.fix?.contains("Pass the template id") == true)
        }
        do {
            _ = try TemplatesCLI.update(
                context: fixture.context, nameOrID: "Same", data: try inputData(weeklyInput),
                yes: false, setDefault: false, inputFlag: "--stdin", environment: fixture.environment())
            Issue.record("An update by an ambiguous name must be refused.")
        } catch let error as CLIError {
            #expect(error.errorBody.message.contains("same-one"))
            #expect(error.errorBody.message.contains("same-two"))
        }
        let byID = try TemplatesCLI.get(context: fixture.context, nameOrID: "same-two")
        #expect(byID.0.id == "same-two")
        #expect(byID.0.prompt == "Second words.")
    }

    @Test("The confirmation command quotes a template file path with spaces")
    func confirmationQuotesFilePath() throws {
        let fixture = try Fixture()
        defer { fixture.remove() }
        let result = try TemplatesCLI.create(
            context: fixture.context, data: try inputData(weeklyInput),
            yes: false, setDefault: false, inputFlag: "--file /tmp/weekly file.json",
            environment: fixture.environment())
        let command = try #require(result.0.confirmationCommand)
        #expect(command.contains("'/tmp/weekly file.json'"))
        #expect(!result.0.written)
    }
}

@Suite("Templates relay in the app", .serialized)
@MainActor
struct TemplatesRelayTests {
    private func makeController() throws -> (TranscriberController, URL) {
        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-templates-relay-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: directory.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: directory)
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: configStore)
        return (controller, directory)
    }

    @Test("The relay creates a template at once and refuses one being edited")
    func relayCreateAndRefusal() throws {
        let (controller, directory) = try makeController()
        defer { try? FileManager.default.removeItem(at: directory) }
        let relay = SettingsApplyRelayServer(controller: controller, supportDirectory: directory)
        defer { relay.stop() }
        let databaseURL = directory.appendingPathComponent("transcriber.db")
        defer { TemplatesDraftKeeper.shared.clearWithoutWaiting(beside: databaseURL) }

        let template = CustomMeetingTemplate(
            name: "Weekly client update",
            prompt: "Write a short update.\n\n## Progress\nSummarize what changed.",
            icon: "doc.text.fill", origin: .commandLine,
            commandLineCreatedAt: "2026-12-10T12:00:00Z")
        let created = relay.applyTemplate(
            TemplateApplyRequest(action: "create", template: template, setDefault: false,
                                 replyPath: "/tmp/reply.json", supportPath: directory.path),
            controller: controller)
        #expect(created.ok)
        let storedID = try #require(created.templateID)
        #expect(storedID != template.id)
        #expect(controller.config.customMeetingTemplates.contains { $0.id == storedID && $0.origin == .commandLine })

        var edited = template
        edited = CustomMeetingTemplate(
            id: storedID, name: template.name, prompt: "Write a different update.",
            icon: template.icon, origin: .commandLine,
            commandLineCreatedAt: "2026-12-10T12:00:00Z")
        TemplatesDraftKeeper.shared.keep(
            TemplatesDraftKeeper.KeptDraft(
                selection: storedID, id: storedID, name: template.name,
                prompt: "An unsaved edit.", icon: template.icon, skeleton: "",
                draftDefault: nil, showsRawLayout: false, narrowShowsDetail: true,
                stored: controller.config.customMeetingTemplates.first { $0.id == storedID }),
            beside: databaseURL)
        let refused = relay.applyTemplate(
            TemplateApplyRequest(action: "update", template: edited, setDefault: false,
                                 replyPath: "/tmp/reply.json", supportPath: directory.path),
            controller: controller)
        #expect(!refused.ok)
        #expect(refused.message?.contains("being edited") == true)
        #expect(controller.config.customMeetingTemplates.first { $0.id == storedID }?.prompt == template.prompt)

        TemplatesDraftKeeper.shared.clearWithoutWaiting(beside: databaseURL)
        let applied = relay.applyTemplate(
            TemplateApplyRequest(action: "update", template: edited, setDefault: true,
                                 replyPath: "/tmp/reply.json", supportPath: directory.path),
            controller: controller)
        #expect(applied.ok)
        #expect(applied.backupPath?.contains("templates-backups") == true)
        #expect(controller.config.customMeetingTemplates.first { $0.id == storedID }?.prompt == "Write a different update.")
        #expect(controller.config.defaultMeetingTemplateID == storedID)
    }
}
