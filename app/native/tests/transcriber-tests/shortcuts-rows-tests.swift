// ───────────────────────────────────────────────────────────────
// MODULE: Shortcuts Rows Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("Shortcuts rows", .serialized)
@MainActor
struct ShortcutsRowsTests {
    private let menu = AppDelegate().standardMenus().mainMenu

    private func source(_ name: String) throws -> String {
        try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/\(name)"), encoding: .utf8)
    }

    // MARK: Help lines

    @Test("every row carries its one line of help, word for word")
    func helpLines() throws {
        let entries = ShortcutsTableLogic.entries(config: AppConfig(), menu: menu)
        func help(_ assignment: ShortcutAssignment) -> String? {
            entries.first { $0.assignment == assignment }?.help
        }
        #expect(help(.meetingRecording) == "Start or stop recording from any app.")
        #expect(help(.dictation) == "Speak and insert text where you type.")
        #expect(help(.computerUse) == "Say a task for the computer to carry out.")
        func screenHelp(_ title: String, _ area: ShortcutsArea) -> String? {
            ShortcutsTableLogic.screenEntries.first { $0.title == title && $0.area == area }?.help
        }
        #expect(screenHelp("Mark this moment", .recording) == "Bookmark this point in the meeting.")
        #expect(screenHelp("Switch Live meeting or In person", .recording) == "Change how this meeting is captured.")
        #expect(screenHelp("Switch Live meeting or In person", .meetings) == "Change how the next recording is captured.")
        #expect(screenHelp(TranscriberCreationActions.newMeetingTitle, .meetings) == "Create a meeting.")
        #expect(screenHelp("Copy notes", .meetingPage) == "Copy the meeting notes.")
        #expect(screenHelp("Resume recording", .meetingPage) == "Continue the same recording.")
        #expect(screenHelp("Merge with another person", .people) == "Join two entries of one person.")
        // Fails when a present row falls back to the generic line instead of its own.
        #expect(entries.allSatisfy { !$0.help.isEmpty && $0.help != "Use the key for this action." && $0.help.hasSuffix(".") })
        #expect(ShortcutsTableLogic.screenEntries.count == 36)
    }

    @Test("menu rows carry the help of the action their title names")
    func menuHelpLines() {
        func menuHelp(_ title: String) -> String? {
            ShortcutsTableLogic.menuEntries(menu).first { $0.title == title }?.help
        }
        #expect(menuHelp("Settings") == "Open the settings.")
        #expect(menuHelp("Hide others") == "Hide every other app.")
        #expect(menuHelp("Stop and discard recording") == "Stop without keeping the meeting.")
        #expect(menuHelp("Close window") == "Close the front window.")
        #expect(menuHelp(DashboardSidebarCommand.tableTitle) == "Make more or less room for the page.")
        // The app name after Hide and Quit keeps the title's spelling and names the act.
        let hide = ShortcutsTableLogic.menuEntries(menu).first { $0.title.hasPrefix("Hide ") && $0.title != "Hide others" }
        #expect(hide?.help == "Hide the app.")
        let quit = ShortcutsTableLogic.menuEntries(menu).first { $0.title.hasPrefix("Quit ") }
        #expect(quit?.help == "Close the app.")
        let pages = ShortcutsTableLogic.menuEntries(menu)
            .filter { ShortcutsTableLogic.isPageRow($0) }
        #expect(!pages.isEmpty && pages.allSatisfy { $0.help == "Go to that page." })
    }

    // MARK: Filters

    @Test("Changed lists a global shortcut whose key or on state differs, Free lists one that is off")
    func filters() {
        var config = AppConfig()
        let entries = ShortcutsTableLogic.entries(config: config, menu: menu)
        func passes(_ assignment: ShortcutAssignment, _ filter: ShortcutsFilter) -> Bool {
            let entry = entries.first { $0.assignment == assignment }!
            return ShortcutsTableLogic.filterMatches(entry, filter: filter, config: config)
        }
        // A fresh install is at its defaults, and dictation alone starts on.
        #expect(ShortcutAssignment.tableOrder.allSatisfy { !ShortcutsTableLogic.isChanged($0, config: config) })
        #expect(passes(.dictation, .free) == false)
        #expect(passes(.meetingRecording, .free) && passes(.computerUse, .free))
        // Fails when a fixed row counts as changed or free.
        let fixed = entries.first(where: { $0.isFixed })!
        #expect(!ShortcutsTableLogic.filterMatches(fixed, filter: .changed, config: config))
        #expect(!ShortcutsTableLogic.filterMatches(fixed, filter: .free, config: config))

        config.enableComputerUseHotkey = true
        #expect(passes(.computerUse, .changed) && !passes(.computerUse, .free))
        config.meetingRecordingHotkey = .combination(modifiers: [.control], keyCode: 2)
        #expect(passes(.meetingRecording, .changed))
        // Turning dictation off is a change from its starting on state.
        config.enablePushToTalk = false
        #expect(passes(.dictation, .changed) && passes(.dictation, .free))
    }

    @Test("the filters narrow together with the search and keep the area order")
    func filtersWithSearch() {
        var config = AppConfig()
        config.enableComputerUseHotkey = true
        let entries = ShortcutsTableLogic.entries(config: config, menu: menu)
        func titles(_ query: String, _ filter: ShortcutsFilter) -> [String] {
            ShortcutsTableLogic.sections(entries, query: query, config: config, filter: filter).flatMap { $0.entries.map(\.title) }
        }
        #expect(titles("computer", .changed) == ["Hold for a computer use command"])
        #expect(titles("computer", .free) == [])
        #expect(titles("", .changed) == ["Hold for a computer use command"])
        #expect(!titles("", .free).isEmpty)
        #expect(titles("zzqx", .all).isEmpty)
    }

    // MARK: Key columns

    @Test("a shortcut splits into one part per key, with a bare modifier as one wide part")
    func capParts() {
        #expect(HotkeyConfig.meetingRecordingDefault.capParts == ["⇧", "⌘", "R"])
        #expect(HotkeyConfig.default.capParts == ["Right ⌥"])
        #expect(HotkeyConfig.combination(modifiers: [.command], keyCode: 49).capParts == ["⌘", "Space"])
        #expect(HotkeyConfig.combination(modifiers: [.control, .option], keyCode: 15).capParts == ["⌃", "⌥", "R"])
    }

    @Test("more parts than columns join their leading modifiers into one cap")
    func keyColumns() {
        #expect(ShortcutsTableLogic.keyColumns(["⌘", "R"]) == ["⌘", "R"])
        #expect(ShortcutsTableLogic.keyColumns(["⇧", "⌘", "R"]) == ["⇧", "⌘", "R"])
        // Fails when the key or its last modifier leaves the last columns for a longer row.
        #expect(ShortcutsTableLogic.keyColumns(["⌃", "⌥", "⇧", "⌘", "R"]) == ["⌃ ⌥ ⇧", "⌘", "R"])
        #expect(ShortcutsTableLogic.keyColumns(["fn"]) == ["fn"])
    }

    // MARK: Row actions

    @Test("a fixed row holds no button, and the buttons stand only on a global row")
    func fixedRowsHaveNoButtons() throws {
        let view = try source("shortcuts-view.swift")
        let copy = try source("shortcuts-copy.swift")
        let trailingStart = try #require(view.range(of: "private func trailing"))
        let editableStart = try #require(view.range(of: "case .editable(let assignment):", range: trailingStart.upperBound..<view.endIndex))
        let fixedPart = view[trailingStart.lowerBound..<editableStart.lowerBound]
        #expect(fixedPart.contains("Text(ShortcutsCopy.Row.fixed)"))
        #expect(copy.contains("static let fixed = \"Fixed\""))
        // Fails when a fixed key gains an Edit or Clear button beside its Fixed word.
        #expect(!fixedPart.contains("Button"))
        #expect(view.contains("accessibilityLabel(ShortcutsCopy.Row.edit(entry.title))"))
        #expect(view.contains("accessibilityLabel(ShortcutsCopy.Row.clear(entry.title))"))
        #expect(view.contains("accessibilityLabel(ShortcutsCopy.Row.addLabel(entry.title))"))
        #expect(copy.contains("turns the shortcut off"))
    }

    @Test("a fixed row answers no click, shows no toast and takes no active look")
    func fixedRowAnswersNothing() throws {
        let view = try source("shortcuts-view.swift")
        let copy = try source("shortcuts-copy.swift")
        // Fails when the fixed toast comes back: a fixed row answers nothing at all.
        #expect(!copy.contains("fixedToast"))
        let primaryStart = try #require(view.range(of: "private func runPrimary"))
        let primaryEnd = try #require(view.range(of: "private func actionSections", range: primaryStart.upperBound..<view.endIndex))
        let primary = view[primaryStart.lowerBound..<primaryEnd.lowerBound]
        #expect(!primary.contains("showToast"))
        let rowStart = try #require(view.range(of: "struct ShortcutsTableRow"))
        let rowEnd = try #require(view.range(of: "// MARK: - 2c.", range: rowStart.upperBound..<view.endIndex))
        let row = view[rowStart.lowerBound..<rowEnd.lowerBound]
        #expect(row.contains("isFixed: Bool = false"))
        // The plate, the hand and both clicks stand down on a fixed row.
        #expect(row.contains("isSelected && !isFixed"))
        #expect(row.contains("(isHovering || forceHover) && !isFixed"))
        #expect(row.contains("if !isFixed { onActivate() }"))
        #expect(row.contains("if !isFixed { onSelect() }"))
        #expect(row.contains(".transcriberPointer(isFixed ? .arrow : .hand)"))
    }

    @Test("Clear turns a global shortcut off and keeps its stored key in its row")
    func clearKeepsTheKey() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("shortcut-clear-\(UUID())")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let database = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try database.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: directory)
        var config = AppConfig()
        config.enableComputerUseHotkey = true
        config.computerUseHotkey = .combination(modifiers: [.command], keyCode: 38)
        configStore.save(config)
        let controller = TranscriberController(runtime: .init(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
                                               dictationStore: database, configStore: configStore)
        controller.publishConfig()
        let query = Binding<String>(get: { "" }, set: { _ in })
        let probe = RenderedViewProbe(
            ShortcutsView(appState: controller.appState, controller: controller, pageQuery: query)
                .environment(\.settingsPageQuery, query)
                .environment(\.shortcutsRenderPreview, ShortcutsRenderPreview(selection: "global-computerUse")),
            width: 1225, height: 800)
        defer { probe.close() }
        await probe.settle()

        let clear = try #require(probe.nodes.first { $0.label == "Clear Hold for a computer use command" })
        #expect(clear.press())
        await probe.settle(40)
        // Fails when Clear erases the stored key instead of turning the shortcut off.
        #expect(controller.appState.config.enableComputerUseHotkey == false)
        #expect(controller.appState.config.computerUseHotkey == config.computerUseHotkey)
        #expect(probe.nodes.contains { $0.label == "Add shortcut for Hold for a computer use command" })
    }

    @Test("the arrows walk over the fixed rows, which read as fixed and never take the selection")
    func arrowsWalkOverFixedRows() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("shortcut-arrows-\(UUID())")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let database = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try database.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: directory)
        let controller = TranscriberController(runtime: .init(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
                                               dictationStore: database, configStore: configStore)
        controller.publishConfig()
        let query = Binding<String>(get: { "" }, set: { _ in })
        let probe = RenderedViewProbe(
            ShortcutsView(appState: controller.appState, controller: controller, pageQuery: query)
                .environment(\.settingsPageQuery, query),
            width: 1225, height: 800)
        defer { probe.close() }
        await probe.settle()

        let globals = ["Start or stop meeting recording", "Hold to dictate", "Hold for a computer use command"]
        /// The selected row's title, read from every selected node so a filter chip beside the
        /// table never hides the row.
        func selectedTitle() -> String? {
            let words = probe.nodes.filter { $0.isSelected }
                .flatMap { RenderedAccessibilityNode.all($0.node).flatMap { $0.text } }
            return globals.first { words.contains($0) }
        }
        func press(_ code: UInt16) async throws {
            NSApp.sendEvent(try #require(NSEvent.keyEvent(with: .keyDown, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, characters: "", charactersIgnoringModifiers: "",
                isARepeat: false, keyCode: code)))
            await probe.settle(4)
        }
        // The selection starts on the first row that can change and walks only over those.
        #expect(selectedTitle() == "Start or stop meeting recording")
        try await press(125)
        #expect(selectedTitle() == "Hold to dictate")
        try await press(125)
        #expect(selectedTitle() == "Hold for a computer use command")
        // At the last row that can change the arrows stop there, never on a fixed row.
        try await press(125)
        #expect(selectedTitle() == "Hold for a computer use command")
        try await press(126)
        #expect(selectedTitle() == "Hold to dictate")
        // A fixed row stays readable for VoiceOver as fixed and never carries the selection.
        #expect(probe.nodes.contains { $0.text.contains("Fixed") })
        #expect(probe.nodes.contains { $0.text.contains { $0.hasSuffix(", fixed") } })
        #expect(probe.nodes.contains { $0.text.contains("Mark this moment") })
        for node in probe.nodes where node.isSelected {
            let words = RenderedAccessibilityNode.all(node.node).flatMap { $0.text }
            #expect(!words.contains { $0 == "Fixed" || $0.hasSuffix(", fixed") }, "a fixed row took the selection: \(words)")
        }
    }

    @Test("Add shortcut asks for a missing permission before it records, and turns on with the saved key")
    func addShortcutAsksFirst() throws {
        let view = try source("shortcuts-view.swift")
        let addStart = try #require(view.range(of: "private func addShortcut"))
        let blockedStart = try #require(view.range(of: "private func turnOnBlocked", range: addStart.upperBound..<view.endIndex))
        let addPart = view[addStart.lowerBound..<blockedStart.lowerBound]
        // Fails when the row records first and the permission check never runs.
        #expect(addPart.contains("turnOnBlocked"))
        #expect(addPart.contains("startRecording(target, turnOnAfterCommit: true)"))
        #expect(view.contains("setEnabled(target, true)"))
        // A refused chord keeps its reason in the row while the capture listens.
        #expect(view.contains("ShortcutHotkeyPolicy.dictationShortcutMessage"))
    }

    // MARK: Reset all

    @Test("Reset all is disabled only at the defaults, and a pending save holds it")
    func resetDisabledAtDefaults() {
        var config = AppConfig()
        #expect(ShortcutsTableLogic.isResetAllDisabled(config: config, isPending: false))
        #expect(ShortcutsTableLogic.isResetAllDisabled(config: config, isPending: true))
        config.computerUseHotkey = .combination(modifiers: [.command], keyCode: 38)
        #expect(!ShortcutsTableLogic.isResetAllDisabled(config: config, isPending: false))
        config = AppConfig()
        config.hotkeyTriggerThresholdMS += 1
        #expect(!ShortcutsTableLogic.isResetAllDisabled(config: config, isPending: false))
    }

    @Test("confirming Reset all restores exactly the values the present reset restores")
    func resetAllRestoresThePresentDefaults() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("shortcut-reset-\(UUID())")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let database = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try database.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: directory)
        var config = AppConfig()
        config.enableComputerUseHotkey = true
        config.enableMeetingRecordingHotkey = true
        config.computerUseHotkey = .combination(modifiers: [.command], keyCode: 38)
        config.meetingRecordingHotkey = .combination(modifiers: [.control], keyCode: 2)
        config.dictationCombinationActivation = .toggle
        config.hotkeyTriggerThresholdMS = 999
        configStore.save(config)
        let controller = TranscriberController(runtime: .init(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
                                               dictationStore: database, configStore: configStore)
        controller.publishConfig()
        #expect(!ShortcutsTableLogic.isResetAllDisabled(config: controller.appState.config, isPending: false))

        controller.resetShortcutDefaults()
        let restored = controller.appState.config
        #expect(restored.dictationHotkey == .default)
        #expect(restored.dictationCombinationActivation == HotkeyMonitor.CombinationActivation.pushToTalk)
        #expect(restored.computerUseHotkey == HotkeyConfig.computerUseDefault && !restored.enableComputerUseHotkey)
        #expect(restored.meetingRecordingHotkey == HotkeyConfig.meetingRecordingDefault && !restored.enableMeetingRecordingHotkey)
        #expect(restored.hotkeyTriggerThresholdMS == HotkeyTriggerTiming.defaultThresholdMilliseconds)
        #expect(restored.computerUseHotkeyTriggerThresholdMS == HotkeyTriggerTiming.defaultThresholdMilliseconds)
        #expect(restored.meetingRecordingHotkeyTriggerThresholdMS == HotkeyTriggerTiming.defaultMeetingThresholdMilliseconds)
        #expect(ShortcutsTableLogic.isResetAllDisabled(config: restored, isPending: false))
    }

    @Test("Reset all asks first from the bar, the Options row and Command-K, and Cancel sends nothing")
    func resetAsksFirst() throws {
        let view = try source("shortcuts-view.swift")
        let copy = try source("shortcuts-copy.swift")
        #expect(view.contains(".transcriberDialog(isPresented: $confirmsResetAll, title: ShortcutsCopy.Reset.dialogTitle"))
        #expect(view.contains("message: ShortcutsCopy.Reset.message"))
        #expect(copy.contains("static let dialogTitle = \"Reset all shortcuts?\""))
        #expect(copy.contains("static let message = \"Shortcuts, delays and options go back to their defaults.\""))
        #expect(view.contains(".init(title: ShortcutsCopy.Reset.resetAll, role: .destructive) { resetAll() }"))
        #expect(view.contains(".cancel(ShortcutsCopy.cancel),"))
        #expect(view.contains("Button(action: askResetAll)"))
        #expect(view.contains("perform: askResetAll"))
        // Fails when a surface still resets at once on its press.
        #expect(!view.contains("perform: resetAll"))
        #expect(!view.contains("Button(action: resetAll)"))
    }

    // MARK: Filters in the page

    @Test("Changed with nothing changed says so and Show all brings every row back")
    func changedFilterEmptyState() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("shortcut-filter-\(UUID())")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let database = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try database.migrateIfNeeded()
        let configStore = makeTestConfigStore(supportDirectory: directory)
        configStore.save(AppConfig())
        let controller = TranscriberController(runtime: .init(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
                                               dictationStore: database, configStore: configStore)
        controller.publishConfig()
        let query = Binding<String>(get: { "" }, set: { _ in })
        let probe = RenderedViewProbe(
            ShortcutsView(appState: controller.appState, controller: controller, pageQuery: query)
                .environment(\.settingsPageQuery, query),
            width: 1225, height: 800)
        defer { probe.close() }
        await probe.settle()

        let chip = try #require(probe.nodes.first { $0.label == "Changed" })
        #expect(chip.press())
        await probe.settle(12)
        #expect(probe.strings.contains { $0.contains("No changed shortcuts") })
        let showAll = try #require(probe.nodes.first { $0.label == "Show all" })
        #expect(showAll.press())
        await probe.settle(12)
        #expect(probe.strings.contains { $0.contains("Hold to dictate") })
    }

    // MARK: Page and options

    @Test("the head carries the filters and the conflict count beside them")
    func headCarriesFiltersAndChip() throws {
        let view = try source("shortcuts-view.swift")
        let copy = try source("shortcuts-copy.swift")
        #expect(view.contains("TranscriberPageBarTitle(title: ShortcutsCopy.title, facts: nil)"))
        #expect(copy.contains("static let title = \"Shortcuts\""))
        #expect(view.contains("TranscriberChoiceChip(title: option.title"))
        #expect(view.contains("accessibilityIdentifier(\"shortcuts.conflicts\")"))
        #expect(view.contains("accessibilityIdentifier(\"shortcuts.filter."))
    }

    @Test("the Options rows and their search words stay on the page")
    func optionsStay() throws {
        let view = try source("shortcuts-view.swift")
        let copy = try source("shortcuts-copy.swift")
        #expect(view.contains("optionRow(ShortcutsCopy.Options.recordingMode, detail: ShortcutsCopy.Options.dictationModeDetail)"))
        #expect(view.contains("optionRow(ShortcutsCopy.Options.handsFreeMode, detail: ShortcutsCopy.Options.handsFreeDetail)"))
        #expect(view.contains("optionRow(ShortcutsCopy.Options.activationDelay, detail: delay.title)"))
        #expect(view.contains("optionRow(ShortcutsCopy.Options.resetTitle, detail: nil)"))
        #expect(copy.contains("static let resetTitle = \"Reset all shortcuts to defaults\""))
    }

    @Test("at every width the trailing end fits the smallest page and the filters take a second line")
    func widthsHold() {
        for factor: CGFloat in [1, 1.5, 2] {
            for width: CGFloat in [278, 451, 560, 680, 1000, 1920] {
                let decisions = ShortcutsTableWidthDecisions.decided(width: width * factor, factor: factor)
                #expect(decisions.width == (width * factor).rounded(.down))
                #expect(decisions.compact == (width < ShortcutsTableMetrics.compactBreakpoint))
            }
        }
        // Keys, their gap and both buttons inside the smallest page with its insets.
        let trailing = ShortcutsTableMetrics.captureWidth + 8 + ShortcutsTableMetrics.buttonsWidth
        #expect(trailing <= 278 - 2 * 16)
        // The shared page bar wraps its controls once the title has less than its least room.
        let least = TranscriberPageBarMetrics.titleMinimum
        #expect(TranscriberPageBarPlan.plan(available: 680, least: least, controls: 300, gap: 12).wraps == false)
        #expect(TranscriberPageBarPlan.plan(available: 500, least: least, controls: 300, gap: 12).wraps == true)
    }

    // MARK: Column edges and dividers

    // Fails when a row of a group stands without its hairline, when a hairline closes a group,
    // or when the title, a group name, a row title, Fixed and the buttons leave the form column.
    @Test("rows of a group carry a hairline between them, and title and rows share the form column edges")
    func rowDividersAndColumnEdges() async throws {
        for width: CGFloat in [1225, 1920] {
            let directory = FileManager.default.temporaryDirectory.appendingPathComponent("shortcut-edges-\(UUID())")
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let database = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
            try database.migrateIfNeeded()
            let configStore = makeTestConfigStore(supportDirectory: directory)
            var config = AppConfig()
            config.enableMeetingRecordingHotkey = true
            configStore.save(config)
            let controller = TranscriberController(runtime: .init(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
                                                   dictationStore: database, configStore: configStore)
            controller.publishConfig()
            let query = Binding<String>(get: { "" }, set: { _ in })
            let probe = RenderedViewProbe(
                ShortcutsView(appState: controller.appState, controller: controller, pageQuery: query)
                    .environment(\.settingsPageQuery, query),
                width: width, height: 800)
            await probe.settle()
            func textNode(_ label: String) throws -> RenderedAccessibilityNode {
                // A row title stands as static text in the value, under the recorder cell that
                // shares the name, so the shortest match is the text and never the cell.
                let matches = probe.nodes.filter { ($0.label ?? $0.value ?? "") == label }
                return try #require(matches.min { $0.frame.height < $1.frame.height }, "no \(label) text")
            }
            func topmost(_ label: String) throws -> RenderedAccessibilityNode {
                let matches = probe.nodes.filter { ($0.label ?? $0.value ?? "") == label }
                let shortest = try #require(matches.map(\.frame.height).min(), "no \(label) text")
                let lines = matches.filter { abs($0.frame.height - shortest) <= 1 }
                return try #require(lines.max { $0.frame.maxY < $1.frame.maxY }, "no \(label) text")
            }
            let title = try textNode("Shortcuts")
            // The heading words stand on the row text line. The table column starts the form
            // text inset before them.
            let heading = try textNode("Recording")
            let firstRow = try textNode("Start or stop meeting recording")
            let secondRow = try textNode("Stop recording")
            let thirdRow = try textNode("Stop and discard recording")
            let lastRow = try topmost("Switch Live meeting or In person")
            let nextHeading = try textNode("Dictation")
            let nextHeadingRow = try #require(
                probe.nodes.first { $0.label == "Dictation" && $0.role == "AXHeading" },
                "no Dictation heading row")
            let nextRow = try textNode("Hold to dictate")
            let fixedMatches = probe.nodes.filter { ($0.label ?? $0.value ?? "") == "Fixed" }
            let fixed = try #require(fixedMatches.max { $0.frame.maxY < $1.frame.maxY }, "no Fixed word")
            let clear = try #require(probe.nodes.first { $0.label == "Clear Start or stop meeting recording" },
                                     "no Clear button")
            let tableLeading = heading.frame.minX - TranscriberTheme.spacing20
            // The title stands one page bar inset inside the head column. The head takes the
            // scroll bar room, so its column centres in the width the scroll view leaves the
            // table, less the scroll bar. The group names and row titles stand on the same
            // text line inside that column.
            let headLeading = (width - SettingsWindowResults.scrollerRoom()
                - SettingsPageMetrics.formWidth) / 2
            #expect(abs(title.frame.minX - (headLeading + TranscriberTheme.spacing20)) <= 1,
                    "title \(title.frame.minX) head \(headLeading) at \(width)")
            #expect(abs(firstRow.frame.minX - (tableLeading + TranscriberTheme.spacing20)) <= 1,
                    "row \(firstRow.frame.minX) table \(tableLeading) at \(width)")
            #expect(abs(nextHeading.frame.minX - (tableLeading + TranscriberTheme.spacing20)) <= 1,
                    "heading \(nextHeading.frame.minX) table \(tableLeading) at \(width)")
            // Fixed and Clear end on the column's trailing edge, one page bar inset inside it.
            #expect(abs(clear.frame.maxX - fixed.frame.maxX) <= 1,
                    "clear \(clear.frame.maxX) fixed \(fixed.frame.maxX) at \(width)")
            let columnWidth = fixed.frame.maxX + TranscriberTheme.spacing20 - tableLeading
            #expect(abs(columnWidth - SettingsPageMetrics.formWidth) <= 1,
                    "column \(columnWidth) at \(width)")
            // Two rows of a group stand one hairline past a row height apart. The pitch reads
            // on plain rows, clear of the blocked first row and its access word.
            let withinPitch = secondRow.frame.minY - thirdRow.frame.minY
            let wantedPitch = rem(ShortcutsTableMetrics.rowHeight) + TranscriberTheme.hairline
            #expect(abs(withinPitch - wantedPitch) <= 0.5,
                    "within \(withinPitch) wanted \(wantedPitch) at \(width)")
            // Across a group the pitch takes the within group pitch, the heading space over
            // and under the heading, and the heading line. The hairline stands over the
            // heading.
            let acrossPitch = lastRow.frame.minY - nextRow.frame.minY
            let wantedAcross = withinPitch + rem(SettingsFormMetrics.headingTopSpacing)
                + nextHeading.frame.height + rem(SettingsFormMetrics.headingBottomSpacing)
            #expect(abs(acrossPitch - wantedAcross) <= 1,
                    "across \(acrossPitch) wanted \(wantedAcross) heading \(nextHeadingRow.frame.height) text \(nextHeading.frame.height) rows \(lastRow.frame.height)/\(nextRow.frame.height) at \(width)")
            probe.close()
            try? FileManager.default.removeItem(at: directory)
        }
    }
}
