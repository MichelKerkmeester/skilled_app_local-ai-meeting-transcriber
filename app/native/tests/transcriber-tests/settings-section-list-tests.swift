// ───────────────────────────────────────────────────────────────
// MODULE: Settings Section List Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import TranscriberCore
import Testing
@testable import TranscriberApp

// MARK: - 1. SECTION LIST AND SEARCH
@Suite("Settings section list")
@MainActor
struct SettingsSectionListTests {
    /// Fails when a part without a bar clears the one the open section set, when a changed label or
    /// key does not reach the page, or when a press does not come back to the section.
    @Test("the open section's bar reaches the page and its presses come back")
    func sectionBar() {
        var commands: [SettingsSectionBar.Command] = []
        var bar = SettingsSectionBar(
            title: "Models", count: "12 models",
            primary: .init(label: "Download", shortcut: .returnKey), secondary: .init(label: "Set active")
        ) { commands.append($0) }
        var value: SettingsSectionBar?
        SettingsSectionBarKey.reduce(value: &value) { bar }
        SettingsSectionBarKey.reduce(value: &value) { nil }
        #expect(value == bar)

        let first = bar
        // A new closure alone is no change, so the page is not drawn again for it.
        bar.perform = { _ in }
        #expect(bar == first)
        bar.primary?.isEnabled = false
        #expect(bar != first)
        bar = first
        bar.isRecordingKeys = true
        #expect(bar != first)

        value?.perform(.primary)
        value?.perform(.toastAction)
        #expect(commands == [.primary, .toastAction])
    }

    @Test("Each destination names the Settings section that holds it")
    func destinationTitles() {
        #expect(SettingsDestination.pane(.dictation).title == "Dictation")
        #expect(SettingsDestination.models(.postProcessing).title == "Models")
        #expect(SettingsDestination.shortcuts.title == "Shortcuts")
    }

    @Test("A search finds a model by its name under its Models category, and lists none unasked")
    func findsModelsByName() throws {
        let model = try #require(BackendOption.all.first)
        let named = SettingsSearchIndex.sections(model.label,
                                                 in: SettingsSearchIndex.entriesNamingModels(for: model.label))
        #expect(named.contains { $0.entry.destination == .models(.dictation) && $0.rows.map(\.title).contains(model.label) })
        #expect(SettingsSearchIndex.entriesNamingModels(for: "dictation") == SettingsSearchIndex.entries)
        let search = SettingsWindowSearch(sections: named.filter {
            if case .models = $0.entry.destination { true } else { false }
        }, shortcuts: [])
        #expect(search.holdsOnlyModels)
    }

    // Fails when a model hit opens its category alone, or Models hides its rows behind the settings.
    @Test("A model hit names its model, and Models keeps its matching rows in place")
    func modelHitsSelectTheModel() throws {
        let model = try #require(BackendOption.all.first)
        #expect(SettingsSearchIndex.modelID(named: model.label, in: .dictation, active: model) == model.model)
        #expect(SettingsSearchIndex.modelID(named: "Whisper", in: .dictation, active: .whisperSmallEnglish)
            == BackendOption.whisperSmallEnglish.model)
        #expect(SettingsSearchIndex.modelID(named: "Open Live meetings", in: .streaming, active: model) == nil)
        let live = try #require(BackendOption.streaming.first)
        #expect(SettingsSearchIndex.modelID(named: live.label, in: .streaming, active: model) == live.model)
        let named = SettingsSearchIndex.sections(live.label, in: SettingsSearchIndex.entriesNamingModels(for: live.label))
        #expect(named.map(\.entry.destination) == [.models(.streaming)])

        let search = SettingsWindowSearch(sections: SettingsSearchIndex.sections("microphone")
            + SettingsSearchIndex.sections("parakeet"), shortcuts: [])
        #expect(!search.holdsOnlyModels)
        #expect(!search.coversSection(.models, sectionMatchesNothing: false))
        #expect(search.coversSection(.models, sectionMatchesNothing: true))
        #expect(search.coversSection(.general, sectionMatchesNothing: false))
        #expect(!search.withoutModels.sections.isEmpty)
        #expect(search.withoutModels.holdsOnlyModels == false)
        #expect(search.withoutModels.sections.count < search.sections.count)
    }

    // Fails when Shortcuts hides its matching rows behind the settings, or lists a shortcut twice.
    @Test("Shortcuts keeps its matching rows in place and lists the other matches after them")
    func shortcutsKeepTheirRows() {
        let config = AppConfig()
        let search = SettingsWindowSearch(sections: SettingsSearchIndex.sections("microphone"),
                                          shortcuts: ShortcutsTableLogic.screenEntries)
        #expect(!search.coversSection(.shortcuts, sectionMatchesNothing: false))
        #expect(search.coversSection(.shortcuts, sectionMatchesNothing: true))
        #expect(search.withoutShortcuts.shortcuts.isEmpty)
        #expect(search.withoutShortcuts.sections.count == search.sections.count)
        // With nothing but shortcut hits the table keeps its own no results state.
        let none = SettingsWindowSearch(query: "zzqqxx", shortcutEntries: [], config: config)
        #expect(!none.coversSection(.shortcuts, sectionMatchesNothing: true))
    }

    // Fails when the arrow keys stop at the last row although settings follow it.
    @Test("The arrows step from a section's last row into the settings under it and back")
    func arrowsReachTheSettingsUnderModels() {
        func step(_ command: TranscriberListCommand, _ cursor: Int?, count: Int = 2, onLastRow: Bool = true) -> SettingsSectionMatches.Step? {
            SettingsSectionMatches.step(for: command, cursor: cursor, count: count, onLastRow: onLastRow)
        }
        #expect(step(.moveDown, nil) == .move(0))
        #expect(step(.moveDown, nil, onLastRow: false) == nil)
        #expect(step(.moveDown, nil, count: 0) == nil)
        #expect(step(.moveDown, 0) == .move(1))
        #expect(step(.moveDown, 1) == .move(1))
        #expect(step(.moveUp, 1) == .move(0))
        #expect(step(.moveUp, 0) == .move(nil))
        #expect(step(.activate, 1) == .open(1))
        #expect(step(.activate, nil) == nil)
        #expect(step(.escape, 1) == nil)
        // A model's own menu and keys never act on a model the cursor has left.
        #expect(step(.itemMenu, 0) == .leave)
    }

    @Test("A search finds rows by label in page order, and a heading or page match shows its whole section")
    func searchMatches() {
        let micro = SettingsSearchIndex.sections("micro")
        #expect(Array(micro.prefix(3).map(\.entry.destination)) == [.pane(.meetings), .pane(.dictation), .pane(.notifications)])
        #expect(Array(micro.prefix(3).map { $0.rows.map(\.title) }) == [["Microphone", "Filter speaker bleed from microphone lines", "Microphone bleed overlap threshold"], ["Microphone"], ["Auto-detected meetings"]])
        #expect(Array(micro.prefix(3).map(\.entry.anchor)) == [SettingsSearchIndex.anchor("During a meeting"),
                                                              SettingsSearchIndex.anchor("While you speak"),
                                                              SettingsSearchIndex.anchor("When a meeting starts")])
        // A description counts too: auto-detection names the microphone in its description.
        #expect(micro.contains { $0.rows.map(\.title).contains("Auto-detected meetings") })

        for (query, heading) in [("speaker", "During a meeting"), ("voices", "During a meeting"), ("ocr", "While you speak"),
                                 ("timeout", "After a meeting"), ("idle", "Recording indicator")] {
            #expect(SettingsSearchIndex.sections(query).first?.entry.heading == heading, "\(query)")
        }

        // Every word must match; the page name counts, so a shared heading can be told apart,
        // and a section the words name shows every row under it.
        let duringMeeting = SettingsSearchIndex.sections("during meetings")
        #expect(duringMeeting.map(\.entry.destination) == [.pane(.meetings)])
        #expect(duringMeeting.first?.rows == duringMeeting.first?.entry.rows)

        // A Models category opens at its top, with no heading to scroll to.
        let parakeet = SettingsSearchIndex.sections("parakeet")
        #expect(parakeet.map(\.entry.destination) == [.models(.dictation)])
        #expect(parakeet.first?.entry.anchor == nil)
    }

    @Test("A setting is found by its definition's label and by its description, with only the matching rows")
    func settingLevelMatches() {
        let labels = ["show_floating_indicator": "Always show floating indicator"]
        let floating = SettingsSearchIndex.sections("floating", settingLabels: labels)
        #expect(floating.map(\.entry.heading) == ["Recording indicator"])
        #expect(floating.first?.rows.map(\.title) == ["Keep visible when idle"])
        // Without the definition's label, nothing on the page says "floating".
        #expect(SettingsSearchIndex.sections("floating").isEmpty)
        // The row shows the label that matched as its gray line, so the reader sees why it is listed.
        let row = try? #require(floating.first?.rows.first)
        #expect(row.flatMap { SettingsSearchIndex.detail(for: $0, query: "floating", settingLabels: labels) }
                == "Always show floating indicator")
        let described = SettingsSearchRow("Microphone", detail: "Automatic uses system input", setting: "dictation_microphone")
        #expect(SettingsSearchIndex.detail(for: described, query: "micro", settingLabels: ["dictation_microphone": "Input"])
                == "Automatic uses system input")

        let airpods = SettingsSearchIndex.sections("airpods")
        #expect(airpods.map(\.entry.destination) == [.pane(.dictation)])
        #expect(airpods.first?.rows.map(\.settingID) == ["dictation_microphone"])
    }

    @Test("An empty or unmatched query lists nothing, and a hidden heading never matches")
    func searchEdges() {
        #expect(SettingsSearchIndex.sections("   ").isEmpty)
        #expect(SettingsSearchIndex.sections("zzzz").isEmpty)
        #expect(SettingsSearchIndex.sections("computer").count == 1)
        #expect(SettingsSearchIndex.sections("computer", hiding: ["Computer Use"]).isEmpty)
    }

    @Test("Every setting id in the index names a definition the app offers")
    func indexSettingsExist() throws {
        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-settings-search-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: support) }
        _ = NSApplication.shared
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: support, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store,
            configStore: makeTestConfigStore(supportDirectory: support)
        )
        let offered = Set(controller.settingsDefinitions().map(\.id) + controller.cleanupModelDefinitions().map(\.id))
        let indexed = Set(SettingsSearchIndex.entries.flatMap(\.rows).compactMap(\.settingID))
        #expect(indexed.count >= 60)
        #expect(indexed.subtracting(offered).isEmpty, "Unknown setting ids: \(indexed.subtracting(offered).sorted())")
        // The floating indicator row finds "floating" through its definition's label.
        let labels = Dictionary(controller.settingsDefinitions().map { ($0.id, $0.label) }, uniquingKeysWith: { a, _ in a })
        let floating = SettingsSearchIndex.sections("floating", settingLabels: labels)
        #expect(floating.map(\.entry.heading) == ["Recording indicator"])
        #expect(floating.first?.rows.map(\.title).first == "Keep visible when idle")
    }

    // Fails when the index keeps its own wording of a row, so the found row reads differently.
    @Test("the chat default hit reads as its row does")
    func chatDefaultSharesCopy() {
        let row = SettingsSearchIndex.entries.flatMap(\.rows).first { $0.title == "Chat default model" }
        #expect(row?.detail == ChatCopy.ChatDefaultSettingsCopy.description)
    }

    @Test("the call-end rows share plain copy and the class override stays out of Settings")
    func callEndRowsSharePlainCopy() {
        let rows = SettingsSearchIndex.entries.flatMap(\.rows)
        let stopRow = rows.first { $0.title == "Stop recording automatically" }
        #expect(stopRow?.detail == SettingsCopy.Row.stopRecordingWhenMeetingEnds)
        let stopDetail = stopRow?.detail ?? ""
        #expect(!stopDetail.contains("10 "))
        #expect(!stopDetail.lowercased().contains("corroborated"))
        let callEndTitles = rows.map(\.title).filter { title in
            ["Countdown before stopping", "Silence safety net", "Wait before stopping", "Merge short gaps",
             "Start a new meeting after a gap"].contains(title)
        }
        #expect(Set(callEndTitles) == Set([
            "Countdown before stopping", "Silence safety net", "Wait before stopping", "Merge short gaps",
            "Start a new meeting after a gap",
        ]))
        #expect(!rows.contains { $0.title == "Call-end class override" })
        for detail in [SettingsCopy.Row.stopRecordingWhenMeetingEnds, SettingsCopy.Row.callEndCountdown,
                       SettingsCopy.Row.callEndGrace, SettingsCopy.Row.callEndMergeFloor,
                       SettingsCopy.Row.callEndSplitThreshold, SettingsCopy.Row.silenceSafetyNet] {
            #expect(!detail.lowercased().contains("corroborated"))
            #expect(!detail.lowercased().contains("observed class"))
            #expect(!detail.lowercased().contains("tracked input"))
        }
    }

    @Test("Opening a result lands on its section and heading of the Settings page and keeps section history")
    func openDestinations() {
        let state = AppState()
        state.selectedTab = .people
        var presented = 0
        state.settingsPagePresenter = { presented += 1 }
        let anchor = SettingsSearchIndex.anchor("Recording")
        SettingsSearchIndex.open(.pane(.meetings), anchor: anchor, appState: state)
        #expect(state.selectedTab == .settings)
        #expect(state.selectedSettingsTab == .meetings)
        #expect(state.selectedSettingsPane == .meetings)
        #expect(state.settingsSearchAnchor == anchor)
        #expect(state.settingsSectionHistory.canGoBack)

        SettingsSearchIndex.open(.models(.postProcessing), source: "Chat", appState: state)
        #expect(state.selectedSettingsTab == .models)
        #expect(state.selectedModelsCategory == .postProcessing)
        #expect(state.settingsOpenedFrom == "Chat")
        #expect(state.selectedTab == .settings)
        #expect(presented == 2)
        #expect(state.settingsPageBack())
        #expect(state.selectedSettingsTab == .meetings)
        #expect(state.settingsPageForward())
        #expect(state.selectedSettingsTab == .models)
    }

    /// The index is hand-written beside hand-written panes, so it is checked against the source:
    /// every heading and every visible row label must be findable, and every label it offers
    /// must still be a string on a page.
    @Test("The search index names every Settings heading and row label, and every label it offers exists")
    func indexMatchesSource() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
        func source(_ name: String) throws -> String {
            try String(contentsOf: root.appendingPathComponent(name), encoding: .utf8)
        }
        let settings = try source("settings-view.swift")
        let settingsCopy = try source("settings-copy.swift")
        // The Mistral section draws in its own file, from copy the index shares.
        let mistral = try source("mistral-connection-settings.swift")
        let calendarCards = try source("calendar-integration-views.swift")
        let about = try source("about-view.swift")
        let pages = [settings, settingsCopy, mistral, try source("models-view.swift"),
                     try source("local-storage-usage-view.swift"),
                     calendarCards, try source("calendar-event-editing.swift"),
                     try source("calendar-copy.swift"),
                     try source("settings-options.swift"), try source("dictation-sound-settings-view.swift"),
                     try source("dictations-copy.swift"), about, try source("about-copy.swift")]
        // Resolve the copy constants of the settings page so the words still stand on a page.
        func copyStrings(_ text: String) -> [String: String] {
            var values: [String: String] = [:]
            var group = ""
            for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
                let raw = String(line)
                if raw.hasPrefix("    enum ") && raw.hasSuffix(" {") {
                    group = String(raw.dropFirst("    enum ".count).dropLast(2))
                }
                let trimmed = raw.trimmingCharacters(in: .whitespaces)
                guard trimmed.hasPrefix("static let "),
                      let marker = trimmed.range(of: " = \""),
                      trimmed.hasSuffix("\"") else { continue }
                let name = String(trimmed[trimmed.index(trimmed.startIndex, offsetBy: 11)..<marker.lowerBound])
                let value = String(trimmed[marker.upperBound..<trimmed.index(before: trimmed.endIndex)])
                values["\(group).\(name)"] = value
            }
            return values
        }
        let constants = copyStrings(settingsCopy)
        func strings(_ pattern: String, in texts: [String]) throws -> Set<String> {
            let regex = try NSRegularExpression(pattern: pattern)
            var found = Set<String>()
            for text in texts {
                for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                    let raw = String(text[Range(match.range(at: 1), in: text)!]).trimmingCharacters(in: .whitespacesAndNewlines)
                    if raw.hasPrefix("\"") && raw.hasSuffix("\"") {
                        found.insert(String(raw.dropFirst().dropLast()))
                    } else if raw.hasPrefix("SettingsCopy.") {
                        let path = String(raw.dropFirst("SettingsCopy.".count))
                        if let value = constants[path] { found.insert(value) }
                    }
                }
            }
            return found
        }

        var headings = try strings(#"(?:settingsSection\(|SettingsSectionHeading\(title:\s*|\bsection\()([^,\n)]+)"#, in: [settings])
        // The Marauder's Map section is a hidden extra, unlocked rather than looked up.
        headings = headings.filter { !$0.contains("Marauder") }
        if settings.contains("MistralConnectionSettings(") { headings.insert(SettingsCopy.Mistral.heading) }
        #expect(headings.count >= 20)
        let paneEntries = SettingsSearchIndex.entries.filter { if case .pane = $0.destination { true } else { false } }
        let indexed = Set(paneEntries.map(\.heading))
        #expect(headings.subtracting(indexed).isEmpty, "Add these headings to SettingsSearchIndex: \(headings.subtracting(indexed).sorted())")
        #expect(indexed.subtracting(headings).isEmpty, "These index headings are no longer on a page: \(indexed.subtracting(headings).sorted())")

        // Rows that only a chosen provider shows repeat under every provider; the heading and
        // the provider row find them.
        let providerOnly: Set<String> = [
            "", "Account", "Model", "API key", "Custom model ID", "Workspace ID", "Ollama URL", "LM Studio URL",
            "Thinking", "Model preset", "Meeting countdown audio",
        ]
        let rowPattern = #"(?:settings(?:Compact)?Row|SettingsRow|screenContextRow)\(\s*(?:label:\s*)?([^,\n)]+)"#
        let labels = try strings(rowPattern, in: [settings]).subtracting(providerOnly)
        let offered = Set(paneEntries.flatMap(\.keywords).map { $0.lowercased() })
        let missing = labels.filter { !offered.contains($0.lowercased()) }
        #expect(labels.count >= 80)
        #expect(missing.isEmpty, "Add these row labels to SettingsSearchIndex: \(missing.sorted())")

        // Buttons, card titles, disclosure rows and the About groups stand on the pages too, so
        // the search must find their words. Each word a person reads is asked of the index
        // directly, the way a query of that word runs; a word that is a state, a placeholder or
        // a navigation chip rather than a row stays out, and the rows they stand on are found
        // by their own names.
        var copyValues: [String: String] = [:]
        for text in [settingsCopy, try source("calendar-copy.swift"), try source("about-copy.swift"),
                     try source("models-copy.swift"), try source("meetings-copy.swift")] {
            var root = "", group = ""
            for line in text.split(separator: "\n", omittingEmptySubsequences: false) {
                let raw = String(line)
                if raw.hasPrefix("enum ") && raw.hasSuffix(" {") {
                    root = String(raw.dropFirst(5).dropLast(2)); group = ""
                } else if raw.hasPrefix("    enum ") && raw.hasSuffix(" {") {
                    group = String(raw.dropFirst(9).dropLast(2))
                } else {
                    let trimmed = raw.trimmingCharacters(in: .whitespaces)
                    guard trimmed.hasPrefix("static let "),
                          let marker = trimmed.range(of: " = \""),
                          trimmed.hasSuffix("\"") else { continue }
                    let name = String(trimmed[trimmed.index(trimmed.startIndex, offsetBy: 11)..<marker.lowerBound])
                    let value = String(trimmed[marker.upperBound..<trimmed.index(before: trimmed.endIndex)])
                    copyValues[[root, group, name].filter { !$0.isEmpty }.joined(separator: ".")] = value
                }
            }
        }
        func word(_ raw: String) -> String? {
            let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
            if trimmed.hasPrefix("\"") && trimmed.hasSuffix("\"") {
                return String(trimmed.dropFirst().dropLast())
            }
            if let value = copyValues[trimmed] { return value }
            return copyValues.first { $0.key.hasSuffix("." + trimmed) }?.value
        }
        func captured(_ pattern: String, in texts: [String]) -> [String] {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
            var found: [String] = []
            for text in texts {
                for match in regex.matches(in: text, range: NSRange(text.startIndex..., in: text)) {
                    if let range = Range(match.range(at: 1), in: text) { found.append(String(text[range])) }
                }
            }
            return found
        }
        let staticWord = #"("[^"]*"|[A-Za-z]+Copy\.[A-Za-z.]+)"#
        let walks: [(String, [String])] = [
            (#"formButton\(\s*"# + staticWord, [settings, mistral, calendarCards]),
            (#"TranscriberButtonLabel\(\s*"# + staticWord, [settings, mistral, calendarCards]),
            (#"settingsDetails\(\s*"# + staticWord, [settings]),
            (#"CalendarCard\(title:\s*"# + staticWord, [calendarCards]),
            (#"CalendarFormRow\(label:\s*"# + staticWord, [calendarCards]),
            (#"CalendarCheck\(title:\s*"# + staticWord, [calendarCards]),
            (#"SettingsGroup\(title:\s*"# + staticWord, [about]),
            (#"SettingsRow\(label:\s*"# + staticWord, [about]),
            (#"aboutLinkRow\(\s*"# + staticWord, [about]),
            (#"actionButton\(\s*"# + staticWord, [about]),
            (#"Text\(\s*(AboutCopy\.[A-Za-z.]+)\s*\)"#, [about]),
        ]
        let notRows: Set<String> = [
            // Progress, error and consent states, placeholders and the jump chip are not rows a
            // person looks up; the rows they stand on answer by their own names.
            "Checking", "Working", "Testing", "Signing in", "Try again", "Cancel", "Grant",
            "Clear search", "Show fewer", "Choose a folder", "Choose a script", "Jump to section",
        ]
        var walked = 0
        var unfound: [String] = []
        for (pattern, texts) in walks {
            for raw in captured(pattern, in: texts) {
                guard var word = word(raw), !word.contains("\\(") else { continue }
                // A trailing ellipsis is the button's punctuation, not a word of the query.
                while word.hasSuffix("…") || word.hasSuffix("...") {
                    word = String(word.dropLast(word.hasSuffix("…") ? 1 : 3))
                }
                guard !word.isEmpty, !notRows.contains(word), !word.contains("Marauder") else { continue }
                walked += 1
                if SettingsSearchIndex.sections(word).isEmpty { unfound.append(word) }
            }
        }
        #expect(walked >= 40)
        #expect(unfound.isEmpty, "The search finds none of these words read on the pages: \(unfound.sorted())")

        // A label must be the start of a string literal on a page, not a word in a comment.
        // Expand the app-name interpolation the way the running app resolves it.
        let literals = pages.joined().lowercased()
            .replacingOccurrences(of: "\\(appidentity.displayname)", with: AppIdentity.displayName.lowercased())
        for entry in SettingsSearchIndex.entries {
            for keyword in entry.keywords {
                #expect(literals.contains("\"" + keyword.lowercased()), "\(entry.heading): \(keyword) is not on a page")
            }
            if case .models(let category) = entry.destination {
                #expect(entry.heading == category.title)
            }
        }
        #expect(Set(SettingsSearchIndex.entries.compactMap { entry -> ModelsCategory? in
            if case .models(let category) = entry.destination { return category }
            return nil
        }) == Set(ModelsCategory.allCases))
    }

    // Fails when the restart line or its search row goes behind a reading of the grants again.
    @Test("Restart app always stands on General and in search")
    func restartAlwaysShows() throws {
        let root = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
        for name in ["settings-view.swift", "settings-page.swift"] {
            let source = try String(contentsOf: root.appendingPathComponent(name), encoding: .utf8)
            #expect(!source.contains("showsRestart"), "\(name)")
        }
    }

    // Fails when the found restart row ends in words again where its form line has a button.
    @Test("A found Restart app row carries the form's button and its question")
    func restartRowCarriesTheButton() throws {
        let rows = SettingsSearchIndex.entries.filter { $0.heading == "Permissions" }.flatMap(\.rows)
        #expect(rows.contains { $0.title == SettingsSearchIndex.restartRow })
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/settings-section-list.swift")
        let list = try String(contentsOf: url, encoding: .utf8)
        let copy = try String(contentsOf: url.deletingLastPathComponent().appendingPathComponent("settings-copy.swift"),
                              encoding: .utf8)
        #expect(list.contains("controller.confirmPermissionRestart()"))
        #expect(list.contains("TranscriberButtonLabel(SettingsCopy.Common.restartApp)"))
        #expect(copy.contains("static let restartApp = \"Restart app…\""))
        #expect(SettingsCopy.Common.restartApp == "Restart app…")
    }

    // Fails when a found history row loses its title's history and ends in a chevron again.
    @Test("Every Your history row a search finds is a history it can clear")
    func dataRowsClear() throws {
        let data = try #require(SettingsSearchIndex.entries.first { $0.heading == "Your history" })
        #expect(data.rows.map(\.title) == SettingsHistory.allCases.map(\.rawValue))
    }

    // Fails when Appearance opens on themes again or its remaining sections move out of order.
    @Test("Appearance starts with the menu bar and keeps its section order")
    func appearanceOrder() throws {
        let headings = SettingsSearchIndex.entries.filter { $0.destination == .pane(.appearance) }.map(\.heading)
        #expect(headings == ["Menu bar and sounds", "Recording indicator", "Themes"])
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/settings-view.swift")
        let view = try String(contentsOf: url, encoding: .utf8)
        #expect(view.contains("showsTitle: false"))
    }
}

// MARK: - 2. FORM STYLE
@Suite("Settings form style")
@MainActor
struct SettingsFormStyleTests {
    private func height(_ style: SettingsGroupStyle, stacked: Bool = false, controlWidth: CGFloat? = nil) -> CGFloat {
        let row = SettingsRow(label: "Launch at login", controlWidth: controlWidth) {
            Color.clear.frame(width: 30, height: 18)
        }
        .environment(\.settingsGroupStyle, style)
        .environment(\.settingsStacksControls, stacked)
        .frame(width: 520)
        let host = NSHostingView(rootView: row)
        host.layoutSubtreeIfNeeded()
        return host.fittingSize.height
    }

    @Test("A form row and its hairline make one 46 point line; a card row keeps its 36")
    func rowHeights() {
        #expect(abs(height(.form) + 1 - SettingsFormMetrics.rowHeight) < 0.5)
        #expect(abs(height(.card) - 36) < 0.5)
    }

    @Test("A row with one line of description and its hairline make 60 points")
    func describedRowHeight() {
        let row = SettingsRow(label: "Launch at login", description: "Starts with this Mac.", controlWidth: nil) {
            Color.clear.frame(width: 36, height: 20)
        }
        .environment(\.settingsGroupStyle, .form)
        .frame(width: 520)
        let host = NSHostingView(rootView: row)
        host.layoutSubtreeIfNeeded()
        #expect(abs(host.fittingSize.height + 1 - SettingsFormMetrics.describedRowHeight) < 1.5)
    }

    // Fails when a tall row adds its control's rise on top of its own padding again, so more room
    // stands above the words than under them.
    @Test("A row of three lines or more grows by its words alone")
    func tallRowRoom() {
        func height(_ description: String) -> CGFloat {
            let row = SettingsRow(label: "Launch at login", description: description, controlWidth: nil) {
                Color.clear.frame(width: 36, height: 20)
            }
            .environment(\.settingsGroupStyle, .form)
            .frame(width: 520)
            let host = NSHostingView(rootView: row)
            host.layoutSubtreeIfNeeded()
            return host.fittingSize.height
        }
        let two = height("One."), three = height("One.\nTwo."), four = height("One.\nTwo.\nThree.")
        // The rise would add 5.5 points to the first step alone.
        #expect(abs((three - two) - (four - three)) < 3)
        #expect(SettingsRowPlacement.rise(controlTop: -5.5, labelHeight: 52, tallHeight: 46, rowPadding: 12) == 0)
        // A card row has less padding than the control rises, so it grows by the rest alone.
        #expect(SettingsRowPlacement.rise(controlTop: -5.5, labelHeight: 52, tallHeight: 46, rowPadding: 4) == 1.5)
        // A control taller than a short label keeps the whole rise, the same room as under it.
        #expect(SettingsRowPlacement.rise(controlTop: -13, labelHeight: 36, tallHeight: 46, rowPadding: 12) == 13)
    }

    // Fails when a flat form row squeezes its padding, so its words or its control stand on the
    // hairline, or when a described row leaves the 60 point form height.
    @Test("A flat form row keeps the form heights with and without a description")
    func formRowHeights() {
        func height(_ description: String?) -> CGFloat {
            let row = SettingsRow(label: "Launch at login", description: description, controlWidth: nil) {
                Color.clear.frame(width: 36, height: 20)
            }
            .environment(\.settingsGroupStyle, .form)
            .frame(width: 520)
            let host = NSHostingView(rootView: row)
            host.layoutSubtreeIfNeeded()
            return host.fittingSize.height
        }
        #expect(abs(height(nil) + 1 - SettingsFormMetrics.rowHeight) < 1.5, "plain form row")
        #expect(abs(height("Starts with this Mac.") + 1 - SettingsFormMetrics.describedRowHeight) < 1.5,
                "described form row")
    }

    @Test("A bounded control still stacks under its label in a narrow form")
    func formStacks() {
        let stacked = height(.form, stacked: true, controlWidth: SettingsLayout.controlWidth)
        #expect(stacked > SettingsFormMetrics.rowHeight + 10)
        // A switch keeps its width and never stacks.
        #expect(abs(height(.form, stacked: true, controlWidth: nil) + 1 - SettingsFormMetrics.rowHeight) < 0.5)
    }

    // Fails when a notice, a picker or a grid sits against the rows around it again.
    @Test("Content that is not a row keeps a row's space above and below among the rows")
    func cardBlockPadding() {
        func height(_ style: SettingsGroupStyle) -> CGFloat {
            let block = SettingsCardBlock { Color.clear.frame(width: 30, height: 40) }
                .environment(\.settingsGroupStyle, style)
                .frame(width: 520)
            let host = NSHostingView(rootView: block)
            host.layoutSubtreeIfNeeded()
            return host.fittingSize.height
        }
        #expect(abs(height(.form) - (40 + 2 * rem(SettingsFormMetrics.cardBlockInset))) < 0.5)
        #expect(abs(height(.card) - (40 + 2 * rem(SettingsFormMetrics.cardBlockInset))) < 0.5)
    }

    private func source(_ name: String) throws -> String {
        let url = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/" + name)
        return try String(contentsOf: url, encoding: .utf8)
    }

    // Fails when the heading stops wearing the row name style, when its capitals are typed in
    // copy, or when VoiceOver and search stop meeting the words as they stand in copy.
    @Test("The section heading wears the row name style and draws its capitals")
    func headingStyleEqualsItemStyle() throws {
        let row = try source("design-system/organisms/setting-row.swift")
        let heading = try #require(row.range(of: "struct SettingsSectionHeading"))
        let headingText = row[heading.lowerBound...]
        #expect(headingText.contains(".font(titleFont ?? TranscriberTheme.headline())"))
        // The row name itself stands in the same style call.
        #expect(row.contains("Text(label)\n                        .font(TranscriberTheme.headline())"))
        #expect(headingText.contains("Text(title.uppercased())"))
        #expect(headingText.contains(".accessibilityLabel(title)"))
        #expect(headingText.contains(".foregroundStyle(TranscriberTheme.textTertiary)"))
        // Copy keeps the normal words, so search still finds a heading as typed.
        for entry in SettingsSearchIndex.entries where entry.heading.contains(" ") {
            #expect(entry.heading != entry.heading.uppercased(), "\(entry.heading)")
        }
        #expect(SettingsSearchIndex.sections("stop recording when a meeting ends")
            .contains { $0.entry.heading == "Recording" })
    }

    // Fails when a settings surface draws its groups in cards again.
    @Test("No settings surface keeps the card form style")
    func noCardStyleLeft() throws {
        for name in ["design-system/organisms/setting-row.swift", "settings-view.swift",
                     "about-view.swift", "settings-section-list.swift", "settings-page.swift",
                     "shortcuts-view.swift"] {
            let text = try source(name)
            #expect(!text.contains("formCard"), "\(name)")
        }
        #expect(try source("settings-view.swift").contains(".environment(\\.settingsGroupStyle, .form)"))
        #expect(try source("about-view.swift").contains(".environment(\\.settingsGroupStyle, .form)"))
        #expect(try source("settings-section-list.swift").contains("inSettingsColumn ? .form : hostStyle"))
        // Shortcuts heads its areas with the same heading, in its row name size.
        let shortcuts = try source("shortcuts-view.swift")
        #expect(shortcuts.contains("SettingsSectionHeading(title: section.area.rawValue"))
        #expect(shortcuts.contains("titleFont: TranscriberTheme.font(size: TranscriberListMetrics.titleSize, weight: .semibold)"))
        #expect(shortcuts.contains("TranscriberTheme.font(size: TranscriberListMetrics.titleSize, weight: .semibold)"))
    }

    // Fails when the panes and Shortcuts drift to different heading space, when Find fills
    // again, when the bar stops naming its page, or when a settings block draws as a card.
    @Test("The panes and Shortcuts share one heading space, a quiet Find and no raised blocks")
    func sharedFormRhythm() throws {
        #expect(SettingsFormMetrics.headingTopSpacing == TranscriberTheme.spacing32)
        #expect(SettingsFormMetrics.headingBottomSpacing == TranscriberTheme.spacing8)
        let shortcuts = try source("shortcuts-view.swift")
        #expect(shortcuts.contains("rem(SettingsFormMetrics.headingTopSpacing)"))
        #expect(!shortcuts.contains("prominentTopInset"))
        let page = try source("settings-page.swift")
        #expect(page.contains("primaryProminence: .quiet"))
        #expect(!page.contains("primaryProminence: section == nil ? .filled"))
        #expect(page.contains("Settings / \\(appState.selectedSettingsTab.title)"))
        for name in ["calendar-integration-views.swift", "about-view.swift",
                     "design-system/organisms/recording-indicator-picker.swift"] {
            let text = try source(name)
            #expect(!text.contains("TranscriberCard(style: .raised"), "\(name)")
            #expect(!text.contains("surfacePrimary, in: shape"), "\(name)")
        }
        let picker = try source("design-system/organisms/recording-indicator-picker.swift")
        #expect(picker.contains("SettingsDivider()"))
        #expect(!picker.contains("selectedBorderWidth"))
    }

    // Fails when a loading row has nothing where its control will appear, or a bar taller than
    // a control pushes the rows apart.
    @Test("Every loading row ends in a switch or a menu bar no taller than a control")
    func skeletonControls() {
        let rows = SettingsFormSkeleton.groups.flatMap(\.rows)
        #expect(rows.allSatisfy { [36, 275].contains($0.control.width) && $0.control.height <= 28 })
        #expect(Set(rows.map(\.control)) == [.toggle, .menu])
    }

    // Fails when a narrow loading form keeps its menu bars beside crushed label bars, where the
    // loaded rows stack them, or stacks a switch.
    @Test("A narrow loading form stacks each menu bar under its label bar")
    func skeletonStacks() {
        func height(stacked: Bool) -> CGFloat {
            let skeleton = SettingsFormSkeleton()
                .environment(\.settingsStacksControls, stacked)
                .frame(width: 400)
            let host = NSHostingView(rootView: skeleton)
            host.layoutSubtreeIfNeeded()
            return host.fittingSize.height
        }
        let menus = SettingsFormSkeleton.groups.flatMap(\.rows).filter { $0.control == .menu }.count
        let stackedRow = 2 * SettingsFormMetrics.rowVerticalPadding + 2 * SettingsLayout.firstLineHeight
            + TranscriberTheme.spacing8
        let extra = CGFloat(menus) * (stackedRow - rem(TranscriberRowHeight.twoLine.height))
        #expect(abs(height(stacked: true) - height(stacked: false) - extra) < 1)
    }

    // Fails when Granted and Grant take different widths, so the mark before them leaves its column.
    @Test("A permission's two states take one width")
    func permissionStatusWidth() {
        func width(granted: Bool) -> CGFloat {
            let host = NSHostingView(rootView: SettingsPermissionStatus(granted: granted) {})
            host.layoutSubtreeIfNeeded()
            return host.fittingSize.width
        }
        #expect(abs(width(granted: true) - width(granted: false)) < 0.5)
    }

    // Fails when the switch or menu of a found row of one or two lines hangs at its top again, or
    // drops to the middle of a tall one.
    @Test("A found row centres its accessory up to two lines and keeps it on the first line after")
    func foundRowAccessory() {
        let line = SettingsLayout.firstLineHeight
        let two = rem(SettingsFormMetrics.tallLabelHeight) - 1
        let three = rem(SettingsFormMetrics.tallLabelHeight) + rem(16)
        #expect(SettingsResultColumns.accessoryTop(labelHeight: line, accessoryHeight: line) == 0)
        #expect(SettingsResultColumns.accessoryTop(labelHeight: two, accessoryHeight: line) == (two - line) / 2)
        #expect(SettingsResultColumns.accessoryTop(labelHeight: three, accessoryHeight: line) == 0)
        // A described name is a bare line of text, so from three lines on the accessory is centred
        // on the middle of that line.
        let centre = rem(SettingsFormMetrics.labelLineHeight) / 2
        #expect(SettingsResultColumns.accessoryTop(labelHeight: three, accessoryHeight: line,
                                                   firstLineCentre: centre) == centre - line / 2)
        // In a card the accessory centres on the text at three lines too, as the card row does.
        #expect(SettingsResultColumns.accessoryTop(labelHeight: three, accessoryHeight: line,
                                                   firstLineCentre: centre, centresAccessory: true)
                == (three - line) / 2)
    }

    @Test("The form column stacks below 540 points and not at 540")
    func breakpoint() {
        #expect(SettingsLayout.stacksControls(contentWidth: 539))
        #expect(!SettingsLayout.stacksControls(contentWidth: 540))
    }
}

// MARK: - 3. CALENDAR READER
@Suite("Calendar reader")
@MainActor
struct CalendarReaderTests {
    @Test("Settings lists the calendars its reader returns, so the harness draws only invented ones")
    func readerFeedsSettings() async throws {
        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("transcriber-calendar-reader-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: support) }
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: support)
        configStore.save(AppConfig())
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: support, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store,
            configStore: configStore
        )
        controller.calendarReader = Fixture.calendarReader
        await controller.refreshAvailableEventKitCalendars()
        #expect(controller.appState.availableEventKitCalendars.map(\.title) == ["Work", "Team", "Holidays"])
        #expect(Set(controller.appState.availableEventKitCalendars.map(\.sourceTitle))
                == ["Jordan Vale", "Subscribed Calendars"])
    }

    @Test("The harness reader offers no events, whatever window it is asked for")
    func harnessHasNoEvents() {
        #expect(Fixture.calendarReader.upcomingEvents(30, nil, [], Date()).isEmpty)
        #expect(Fixture.calendarReader.upcomingEvents(1, 2, ["fixture-work"], .distantPast).isEmpty)
    }
}
