// ───────────────────────────────────────────────────────────────
// MODULE: Shortcuts Table Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import SwiftUI
import TranscriberCore
import Testing
@testable import TranscriberApp

@Suite("Shortcuts table", .serialized)
@MainActor
struct ShortcutsTableTests {
    private let menu = AppDelegate().standardMenus().mainMenu

    // MARK: Page end

    @Test("Scrolled to its end the small page keeps the computer use delay whole in sight")
    func pageEndInSight() async throws {
        try await expectShortcutsPageEndInSight()
    }

    // Fails when the table scroll is a plain scroll view again, so the Options heading and
    // its delay rows slice under the cue band at the top when the page rests at its end.
    @Test("the table scroll fades whole rows under its cue, Options included")
    func tableScrollFadesWholeRows() throws {
        let view = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/shortcuts-view.swift"), encoding: .utf8)
        let scroll = try #require(view.components(separatedBy: "private func tableScroll").last?
            .components(separatedBy: "private func tableBlock").first)
        #expect(scroll.contains("SidebarFadingScroll(surface: TranscriberTheme.backgroundBase,"))
        #expect(scroll.contains("keepsSystemScroller: true, cuesAbove: true)"))
        #expect(scroll.contains("(width - SettingsPageMetrics.formWidth) / 2"))
        #expect(!scroll.contains("            ScrollView {"))
        let options = try #require(view.components(separatedBy: "private func optionsSection").last?
            .components(separatedBy: "private struct ActivationDelay").first)
        #expect(options.contains("SidebarWholeRow(room:"))
        let row = try #require(view.components(separatedBy: "private func optionRow").last?
            .components(separatedBy: "private func thresholdInput").first)
        #expect(row.contains(".modifier(SidebarWholeRow())"))
    }

    // MARK: Rows

    @Test("each key names the place it works in")
    func screenKeyScopes() {
        func scope(_ title: String, _ area: ShortcutsArea) -> String? {
            ShortcutsTableLogic.screenEntries.first { $0.title == title && $0.area == area }?.scope
        }
        #expect(scope(TranscriberCreationActions.newMeetingTitle, .meetings) == ShortcutsScope.inApp)
        #expect(scope("Find in chat", .chat) == ShortcutsScope.chat)
        #expect(scope("Choose the chat model", .chat) == ShortcutsScope.chat)
        #expect(scope("Show chat settings", .chat) == ShortcutsScope.chat)
        #expect(scope("Join next meeting", .meetings) == ShortcutsScope.lists)
        // Return edits a contact's email too, so the row names both. Fails when it says name alone.
        #expect(scope("Edit the selected name or email", .people) == ShortcutsScope.lists)
    }

    @Test("The page's one bar carries the count, Record and Reset all, and Clear while recording")
    func publishedBar() {
        let resting = ShortcutsTableLogic.sectionBar(count: 64, isRecording: false, offersClear: false,
                                                     offersReset: true, resetEnabled: false,
                                                     primaryLabel: "Record shortcut", toast: nil) { _ in }
        #expect(resting.title == "Shortcuts")
        #expect(resting.count == "64 shortcuts")
        #expect(resting.primary?.label == "Record shortcut")
        #expect(resting.primary?.shortcut == .returnKey)
        // Fails when Reset all shows enabled at the defaults, or carries a key a capture would take.
        #expect(resting.secondary?.label == "Reset all")
        #expect(resting.secondary?.isEnabled == false)
        #expect(resting.secondary?.shortcut == nil)
        #expect(!resting.isRecordingKeys)
        // Fails when a filtered table reads like the whole one, or counts one row as several.
        let filtered = ShortcutsTableLogic.sectionBar(count: 3, total: 64, isRecording: false, offersClear: false,
                                                      offersReset: true, resetEnabled: true,
                                                      primaryLabel: nil, toast: nil) { _ in }
        #expect(filtered.secondary?.isEnabled == true)
        #expect(filtered.count == "3 of 64 shortcuts")
        #expect(ShortcutsTableLogic.countLabel(1) == "1 shortcut")
        let recording = ShortcutsTableLogic.sectionBar(count: 64, isRecording: true, offersClear: true,
                                                       primaryLabel: nil, toast: "Saved") { _ in }
        #expect(recording.count == "Recording: press the new keys")
        #expect(recording.secondary?.label == "Clear")
        #expect(recording.secondary?.shortcut == TranscriberShortcut(key: .delete))
        #expect(recording.toast == "Saved")
        // Fails when Actions keeps its key cap while the capture takes Command-K.
        #expect(recording.isRecordingKeys)
        // Fails when the recorder state does not reach the page, which would keep the old bar.
        #expect(resting != recording)
    }

    @Test("The compact page sets the keys and buttons under the text of a row")
    func compactColumns() throws {
        // 520 points of window at 150 percent are below the breakpoint, and 930 at 150 percent are above it.
        #expect(TranscriberPageGrid.isBelow(ShortcutsTableMetrics.compactBreakpoint, width: 451 * 1.5, factor: 1.5))
        #expect(!TranscriberPageGrid.isBelow(ShortcutsTableMetrics.compactBreakpoint, width: 930, factor: 1.5))
        #expect(ShortcutsTableMetrics.rowHeight == TranscriberRowHeight.twoLine.height)
        #expect(ShortcutsTableMetrics.recorderHeight == TranscriberControlSize.regular.height)
        let view = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/shortcuts-view.swift"), encoding: .utf8)
        // Fails when a compact page keeps the keys beside the text and cuts one of them.
        #expect(view.contains("textBlock\n                    trailing()"))
    }

    @Test("A blocked row with one grant missing does not say it again under the row")
    func oneMissingGrantIsSaidOnce() throws {
        func repeats(accessibility: Bool, inputMonitoring: Bool, kind: ShortcutAvailabilityKind = .blocked,
                     recovery: String? = "Review access", message: String? = nil) throws -> Bool {
            let permissions = OnboardingPermissionSnapshot(
                microphone: true, accessibility: accessibility, inputMonitoring: inputMonitoring,
                systemAudio: true, screenRecording: true)
            let gate = ShortcutPermissionGate.standard(feature: "meeting recording")
            let state = ShortcutRowState(availability: "Accessibility access needed", kind: kind, reason: nil,
                                         recoveryTitle: recovery, conflictNote: nil, replacementTitle: nil)
            let sentence = try #require(message ?? ShortcutFeatureEnablementPolicy.missingPermissionsMessage(
                for: permissions, grants: gate.grants))
            return ShortcutsRowDetail.repeatsBlockedWord(sentence, state: state, gate: gate, permissions: permissions)
        }
        #expect(try repeats(accessibility: false, inputMonitoring: true))
        // The word names one grant, so the sentence is all that names the second.
        #expect(try !repeats(accessibility: false, inputMonitoring: false))
        // An off row reads "Off", and a row without Review access says nothing about a grant.
        #expect(try !repeats(accessibility: false, inputMonitoring: true, kind: .off))
        #expect(try !repeats(accessibility: false, inputMonitoring: true, recovery: nil))
        // Any other message is about something else.
        #expect(try !repeats(accessibility: false, inputMonitoring: true, message: "Push to Talk is turned off."))
    }

    @Test("The two scrolls of the page go through the shared motion, which Reduce Motion stops")
    func scrollsHonourReduceMotion() throws {
        #expect(TranscriberMotion.animation(TranscriberMotion.navigation, reduceMotion: true) == nil)
        #expect(TranscriberMotion.animation(TranscriberMotion.reveal, reduceMotion: true) == nil)
        let view = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/shortcuts-view.swift"), encoding: .utf8)
        // Fails when a scroll animates with its own curve, which ignores Reduce Motion. The one
        // easeInOut a scroll may never take is the recording caret blink, which its own guard
        // stops under Reduce Motion.
        #expect(view.components(separatedBy: ".easeInOut").count - 1 == 1)
        #expect(view.contains("guard isLiveRecording, !reduceMotion else { return }"))
        #expect(view.components(separatedBy: "reduceMotion: reduceMotion").count == 4)
        // Fails when the caret blinks under Reduce Motion, or holds still in a live recording.
        #expect(ShortcutRecorderCell.caretOpacity(isLive: true, reduceMotion: true, visible: false) == 1)
        #expect(ShortcutRecorderCell.caretOpacity(isLive: true, reduceMotion: false, visible: false) == 0)
        #expect(ShortcutRecorderCell.caretOpacity(isLive: false, reduceMotion: false, visible: false) == 1)
    }

    @Test("The page rows stand together in sidebar order and carry the note about the sidebar")
    func pageNumberRows() throws {
        let config = AppConfig()
        let entries = ShortcutsTableLogic.entries(config: config, menu: menu)
        let navigation = try #require(ShortcutsTableLogic.sections(entries, query: "", config: config)
            .first { $0.area == .navigation })
        let pages = navigation.entries.filter(ShortcutsTableLogic.isPageRow)
        let numbered = SidebarShortcuts.destinations(
            in: SidebarLayout(stored: UserDefaults.standard.string(forKey: SidebarLayout.preferenceKey) ?? ""))
        #expect(pages.map(\.binding) == numbered.map { ShortcutsTableEntry.Binding.fixed($0.shortcut) })
        let start = try #require(navigation.entries.firstIndex(where: ShortcutsTableLogic.isPageRow))
        // Fails when another row stands between two page rows.
        #expect(Array(navigation.entries[start..<(start + pages.count)]) == pages)
        #expect(ShortcutsTableLogic.showsPageNumberNote(navigation))
        // Zoom's Command-0 is no page, so a list without a page number drops the line.
        let zoom = ShortcutsTableSection(area: .navigation,
                                         entries: navigation.entries.filter { !ShortcutsTableLogic.isPageRow($0) })
        #expect(!ShortcutsTableLogic.showsPageNumberNote(zoom))
        let second = try #require(numbered.dropFirst().first)
        guard case .character(let key) = second.shortcut.key else {
            Issue.record("A page key is a digit")
            return
        }
        let found = ShortcutsTableLogic.sections(entries, query: "command \(key)", config: config).flatMap(\.entries)
        #expect(found.contains { $0.binding == .fixed(second.shortcut) })
    }

    @Test("The recorder shows its prompt until a modifier is held, then the caps alone")
    func recordingPromptGivesWayToTheCaps() {
        #expect(ShortcutRecorderCell.showsRecordingPrompt(held: []))
        // Fails when the prompt stays beside the caps, where the column cut it to "Pre...".
        #expect(!ShortcutRecorderCell.showsRecordingPrompt(held: [.command]))
        #expect(!ShortcutRecorderCell.showsRecordingPrompt(held: .function))
        // Fails when five caps stand side by side and overflow the field.
        #expect(ShortcutRecorderCell.heldCaps([.command, .shift]) == ["⇧", "⌘"])
        #expect(ShortcutRecorderCell.heldCaps([.function, .control, .option, .shift, .command]) == ["fn ⌃⌥⇧⌘"])
    }

    @Test("Fixed stands on a fixed row and editable caps carry no caret")
    func fixedRowWord() throws {
        let view = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/shortcuts-view.swift"), encoding: .utf8)
        let copy = try String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/shortcuts-copy.swift"), encoding: .utf8)
        #expect(view.contains("Text(ShortcutsCopy.Row.fixed)"))
        #expect(copy.contains("static let fixed = \"Fixed\""))
        // Fails when a caretDown marks the editable caps again beside their Edit button.
        #expect(!view.contains("TranscriberIcon(.caretDown"))
    }

    @Test("Every menu key and every global shortcut is a row, the menu keys fixed")
    func completeReference() {
        let entries = ShortcutsTableLogic.entries(config: AppConfig(), menu: menu)
        #expect(Set(entries.map(\.id)).count == entries.count)
        #expect(entries.compactMap(\.assignment) == ShortcutAssignment.tableOrder)
        #expect(Set(ShortcutAssignment.tableOrder) == Set(ShortcutAssignment.allCases))
        for top in menu.items {
            for item in top.submenu?.items ?? [] where !item.isHidden && !item.keyEquivalent.isEmpty {
                let shortcut = ShortcutsTableLogic.shortcut(of: item)
                #expect(entries.contains { $0.isFixed && $0.binding == .fixed(shortcut!) }, "no row for \(item.title)")
            }
        }
        let area = { (title: String) in entries.first { $0.title == title }?.area }
        #expect(area("Undo") == .editing && area("Find") == .navigation && area("Settings") == .navigation)
        #expect(area("Stop recording") == .recording && area("Minimize") == .appAndWindow && area("Zoom in") == .navigation)
        #expect(area("Select all") == .editing && area("Close window") == .appAndWindow)
        // The key is named with the words of the button that runs it.
        #expect(area(MeetingTabAction.regenerate.title(hasTemplateChange: false)) == .meetingPage)
        // The hidden plain Command = of Zoom In repeats the visible Command + item.
        #expect(!entries.contains { $0.binding == .fixed(TranscriberShortcut("=", .command)) })
    }

    @Test("The keys the list screens answer stay free of the menu bar")
    func screenKeysAvoidTheMenuBar() throws {
        for shortcut in ShortcutsTableLogic.screenShortcuts {
            #expect(!shortcut.isOwned(by: menu), "\(shortcut.label) belongs to a menu item")
        }
        for item in menu.items.flatMap({ $0.submenu?.items ?? [] }) where !item.keyEquivalent.isEmpty {
            let shortcut = try #require(ShortcutsTableLogic.shortcut(of: item))
            #expect(shortcut.isOwned(by: menu))
            #expect(ShortcutsTableLogic.menuItem(owning: shortcut, in: menu) != nil)
        }
    }

    @Test("A global shortcut's key cap lists modifiers in the macOS order")
    func capText() {
        #expect(HotkeyConfig.meetingRecordingDefault.capText == "⇧⌘R")
        #expect(HotkeyConfig.combination(modifiers: [.command], keyCode: 49).capText == "⌘Space")
        #expect(HotkeyConfig.meetingRecordingDefault.listShortcut == TranscriberShortcut("r", [.command, .shift]))
        #expect(MeetingDetailShortcuts.resume.label == "⌥⌘R")
    }

    @Test("Fresh default keys have no conflict and Resume recording alone owns Option-Command-R")
    func defaultKeysAvoidConflicts() {
        let fresh = AppConfig()
        #expect(ShortcutConflictLogic.conflicting(config: fresh, menu: menu).isEmpty)
        var enabled = fresh
        enabled.enableMeetingRecordingHotkey = true
        #expect(ShortcutConflictLogic.conflicting(config: enabled, menu: menu).isEmpty)
        let config = enabled
        #expect(MeetingDetailShortcuts.resume == TranscriberShortcut("r", [.command, .option]))
        #expect(MeetingDetailShortcuts.pageShortcuts.filter { $0 == MeetingDetailShortcuts.resume }.count == 1)
        #expect(ShortcutsTableLogic.screenShortcuts.filter { $0 == MeetingDetailShortcuts.resume }.count == 1)
        #expect(ShortcutAssignment.tableOrder.allSatisfy {
            config[keyPath: $0.keyPath].listShortcut != MeetingDetailShortcuts.resume
        })
        #expect(ShortcutHotkeyPolicy.commonGlobalShortcutWarning(
            for: .combination(modifiers: [.command, .option], keyCode: 15)
        ) == ShortcutHotkeyPolicy.commonGlobalShortcutWarning)
    }

    @Test("The keys stand in three straight columns and the capture field keeps its width")
    func columns() {
        #expect(ShortcutsTableMetrics.keysWidth == 128)
        #expect(ShortcutsTableMetrics.keyCapWidth == 24)
        #expect(ShortcutsTableMetrics.captureWidth == 160)
        #expect(ShortcutsTableMetrics.buttonsWidth == 64)
        let view = (try? String(contentsOf: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/shortcuts-view.swift"), encoding: .utf8)) ?? ""
        #expect(view.contains("rem(ShortcutsTableMetrics.keysWidth)"))
        #expect(view.contains("rem(ShortcutsTableMetrics.captureWidth)"))
        // Fails when the Scope and Availability headings return over the rows.
        #expect(!view.contains("ShortcutsColumnHeader"))
    }

    // MARK: Search

    @Test("Search filters by action name, area, scope or key and keeps the area order")
    func search() {
        let config = AppConfig()
        let entries = ShortcutsTableLogic.entries(config: config, menu: menu)
        let titles = { (query: String) in
            ShortcutsTableLogic.sections(entries, query: query, config: config).flatMap { $0.entries.map(\.title) }
        }
        #expect(titles("dictate") == ["Hold to dictate"])
        #expect(titles("⌘J") == ["Ask about meetings"])
        #expect(titles("⌘K") == ["Open actions"])
        #expect(titles("command j") == ["Ask about meetings"])
        #expect(titles("shift cmd m") == ["Mark this moment", "Move to folder", "Merge with another person"])
        #expect(ShortcutsTableLogic.spelledChord(["opt", "ctrl", "r"]) == "⌃⌥R")
        #expect(ShortcutsTableLogic.spelledChord(["command", "jump"]) == nil)
        #expect(titles("zzqx").isEmpty)
        let meetingPage = entries.filter { $0.area == .meetingPage }.map(\.title)
        #expect(!meetingPage.isEmpty)
        #expect(titles("meeting page") == meetingPage)
        #expect(titles("global").count == ShortcutAssignment.tableOrder.count)
        let areas = ShortcutsTableLogic.sections(entries, query: "", config: config).map(\.area)
        #expect(areas == ShortcutsArea.allCases.filter(areas.contains))
        #expect(areas.first == .recording)
    }

    @Test("A row the screen reveals keeps its selection when the search clears; a typed edit drops it")
    func selectionAfterSearchEdit() {
        let held = "global-computerUse"
        #expect(ShortcutsTableLogic.selectionAfterSearchEdit(current: "global-dictation", held: held, capturing: false) == held)
        #expect(ShortcutsTableLogic.selectionAfterSearchEdit(current: "global-dictation", held: nil, capturing: true) == "global-dictation")
        #expect(ShortcutsTableLogic.selectionAfterSearchEdit(current: "global-dictation", held: nil, capturing: false) == nil)
    }

    // MARK: Conflicts

    @Test("A chord a menu item owns gets a note naming that item")
    func menuConflict() {
        var config = AppConfig()
        config.enableComputerUseHotkey = true
        config.computerUseHotkey = .combination(modifiers: [.command], keyCode: 4)
        #expect(ShortcutConflictLogic.note(for: .computerUse, config: config, menu: menu)
                == "Conflicts with Hide \(AppIdentity.displayName) in the menu")
        #expect(ShortcutConflictLogic.conflicting(config: config, menu: menu) == [.computerUse])
    }

    @Test("Overlapping global shortcuts and list keys conflict; a shortcut that is off never does")
    func otherConflicts() {
        var config = AppConfig()
        #expect(ShortcutConflictLogic.conflicting(config: config, menu: menu).isEmpty)

        config.enableMeetingRecordingHotkey = true
        config.meetingRecordingHotkey = .combination(modifiers: [.control, .option], keyCode: 2)
        #expect(ShortcutConflictLogic.note(for: .meetingRecording, config: config, menu: menu) == "Conflicts with Hold to dictate")
        #expect(ShortcutConflictLogic.note(for: .dictation, config: config, menu: menu)
                == "Conflicts with Start or stop meeting recording")

        config.meetingRecordingHotkey = .combination(modifiers: [.command], keyCode: 45)
        #expect(ShortcutConflictLogic.note(for: .meetingRecording, config: config, menu: menu) == "Conflicts with Start meeting in Meetings")

        config.enableMeetingRecordingHotkey = false
        #expect(ShortcutConflictLogic.note(for: .meetingRecording, config: config, menu: menu) == nil)

        config.dictationHotkey = .combination(modifiers: [.command], keyCode: 49)
        #expect(ShortcutConflictLogic.note(for: .dictation, config: config, menu: menu) == "Conflicts with Spotlight")
        #expect(ShortcutConflictLogic.sentence(for: .dictation, config: config, menu: menu)?.contains("opens Spotlight") == true)
    }

    @Test("Two conflicts are visited in table order and the last wraps to the first")
    func nextConflictOrder() {
        let conflicts: [ShortcutAssignment] = [.computerUse, .meetingRecording]
        #expect(ShortcutConflictLogic.nextConflict(after: nil, in: conflicts) == .meetingRecording)
        #expect(ShortcutConflictLogic.nextConflict(after: .meetingRecording, in: conflicts) == .computerUse)
        #expect(ShortcutConflictLogic.nextConflict(after: .computerUse, in: conflicts) == .meetingRecording)
        #expect(ShortcutConflictLogic.nextConflict(after: .dictation, in: conflicts) == .meetingRecording)
        #expect(ShortcutConflictLogic.nextConflict(after: nil, in: []) == nil)
    }

    @Test("One conflict starts Replace shortcut when its row is already selected and in view")
    func singleConflictStartsRecording() async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("shortcut-conflict-\(UUID())")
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
        // The page reads its settings from the app state, which a controller fills only once it starts.
        controller.publishConfig()
        let query = Binding<String>(get: { "" }, set: { _ in })
        let preview = ShortcutsRenderPreview(selection: "global-computerUse")
        let probe = RenderedViewProbe(
            ShortcutsView(appState: controller.appState, controller: controller, pageQuery: query)
                .environment(\.settingsPageQuery, query)
                .environment(\.shortcutsRenderPreview, preview),
            width: 1225, height: 800)
        defer { probe.close() }
        await probe.settle()

        let selected = try #require(probe.nodes.first { node in
            node.isSelected && RenderedAccessibilityNode.all(node.node).contains {
                $0.text.contains("Hold for a computer use command")
            }
        })
        #expect(selected.frame.intersects(probe.window.frame))
        let chip = try #require(probe.nodes.first { ($0.label ?? "").hasPrefix("Replace shortcut") })
        #expect(chip.help == "Replace shortcut for Hold for a computer use command")
        #expect(chip.press())
        await probe.settle(12)
        #expect(controller.isCapturingShortcut)
        // The recorder speaks its state as its value, which stands in for the words it draws.
        #expect(probe.nodes.contains { $0.label == "Press new keys" })

        let escape = try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: [], timestamp: 0,
            windowNumber: probe.window.windowNumber, context: nil, characters: "\u{1B}",
            charactersIgnoringModifiers: "\u{1B}", isARepeat: false, keyCode: 53))
        NSApplication.shared.sendEvent(escape)
        await probe.settle(12)
        #expect(!controller.isCapturingShortcut)
        #expect(controller.appState.config.computerUseHotkey == config.computerUseHotkey)
    }

    // MARK: Recording

    @Test("Delete alone clears while recording; Escape cancels; held modifiers show live")
    func recorderClearAndHeldKeys() throws {
        var handler: ((NSEvent) -> NSEvent?)?
        var saved: [HotkeyConfig] = []
        var cleared = 0
        var releases = 0
        let recorder = HotkeyShortcutRecorder(addMonitor: { handler = $0; return NSObject() }, removeMonitor: { _ in }, keyWindow: { nil })
        _ = recorder.start(.meetingRecording, acquire: { true }, release: { releases += 1 },
                           clear: { cleared += 1 }, commit: { saved.append($0) })
        _ = handler?(try event(.flagsChanged, key: 59, flags: .control))
        #expect(recorder.heldModifiers == .control)
        _ = handler?(try event(.flagsChanged, key: 58, flags: [.control, .option]))
        #expect(recorder.heldModifiers == [.control, .option])
        _ = handler?(try event(.flagsChanged, key: 58, flags: .control))
        _ = handler?(try event(.flagsChanged, key: 59))
        #expect(recorder.heldModifiers.isEmpty)

        // Delete with a modifier is a chord attempt, not a clear.
        _ = handler?(try event(.keyDown, key: 51, flags: .control))
        #expect(cleared == 0 && recorder.target == .meetingRecording)

        #expect(handler?(try event(.keyDown, key: 51)) == nil)
        #expect(cleared == 1 && saved.isEmpty)
        #expect(recorder.target == nil && releases == 1 && recorder.heldModifiers.isEmpty)

        _ = recorder.start(.meetingRecording, acquire: { true }, release: { releases += 1 },
                           clear: { cleared += 1 }, commit: { saved.append($0) })
        _ = handler?(try event(.keyDown, key: 53))
        #expect(recorder.target == nil && cleared == 1 && saved.isEmpty && releases == 2)
    }

    @Test("Without a clear action Delete stays an ordinary key, as before")
    func recorderWithoutClear() throws {
        var handler: ((NSEvent) -> NSEvent?)?
        let recorder = HotkeyShortcutRecorder(addMonitor: { handler = $0; return NSObject() }, removeMonitor: { _ in }, keyWindow: { nil })
        defer { recorder.cancel() }
        _ = recorder.start(.dictation, requiresCombination: true, acquire: { true }, release: {}, commit: { _ in })
        _ = handler?(try event(.keyDown, key: 51))
        #expect(recorder.target == .dictation)
    }

    @Test("The recorder cell draws held modifiers in the macOS order")
    func heldGlyphs() {
        #expect(ShortcutRecorderCell.glyphs([.command, .control, .shift]) == ["⌃", "⇧", "⌘"])
        #expect(ShortcutRecorderCell.glyphs(.function) == ["fn"])
    }

    private func event(_ type: NSEvent.EventType, key: UInt16, flags: NSEvent.ModifierFlags = []) throws -> NSEvent {
        try #require(NSEvent.keyEvent(with: type, location: .zero, modifierFlags: flags, timestamp: 0,
            windowNumber: 0, context: nil, characters: "", charactersIgnoringModifiers: "", isARepeat: false, keyCode: key))
    }
}

// MARK: - PAGE END AT ZOOM
/// The same walk to the end of the page under the larger zoom. It changes the process-wide zoom,
/// so it runs only in a process of its own.
@MainActor
@Suite("Shortcuts page end at zoom", .serialized,
       .enabled(if: ProcessInfo.processInfo.environment["TRANSCRIBER_ZOOM_GLOBAL_TESTS"] == "1"))
struct ShortcutsScrollZoomTests {
    @Test("At 150 percent the small page keeps the computer use delay whole below the conflict chip")
    func pageEndInSight() async throws {
        func setZoom(_ step: TranscriberZoomStep) {
            TranscriberTheme.zoom.set(step)
            UserDefaults.standard.removeObject(forKey: TranscriberZoom.preferenceKey)
        }
        setZoom(.percent150)
        defer { setZoom(.percent100) }
        try await expectShortcutsPageEndInSight()
    }
}

/// Hosts the page in a hidden window, takes its scroll view to the end as a jump does, and checks
/// what stands in the window there. It prints the measures, so a failure says where the page stood.
@MainActor
private func expectShortcutsPageEndInSight() async throws {
    let directory = FileManager.default.temporaryDirectory.appendingPathComponent("shortcuts-end-\(UUID())")
    try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try? FileManager.default.removeItem(at: directory) }
    let database = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
    try database.migrateIfNeeded()
    let configStore = makeTestConfigStore(supportDirectory: directory)
    var config = AppConfig()
    config.enableMeetingRecordingHotkey = true
    config.enableComputerUseHotkey = true
    config.meetingRecordingHotkey = .combination(modifiers: [.command], keyCode: 45)
    config.dictationHotkey = .combination(modifiers: [.command], keyCode: 49)
    config.computerUseHotkey = .combination(modifiers: [.control, .option], keyCode: 15)
    configStore.save(config)
    let controller = TranscriberController(runtime: .init(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
                                           dictationStore: database, configStore: configStore)
    // The page reads its settings from the app state, which a controller fills only once it starts.
    controller.publishConfig()

    let clock = ContinuousClock()
    let start = clock.now
    let query = Binding<String>(get: { "" }, set: { _ in })
    let probe = RenderedViewProbe(
        ShortcutsView(appState: controller.appState, controller: controller, pageQuery: query)
            .environment(\.settingsPageQuery, query),
        width: 520, height: 600)
    let firstLayout = start.duration(to: clock.now)
    defer { probe.close() }
    await probe.settle()

    let scroll = try #require(probe.scrollViews.max {
        ($0.documentView?.frame.height ?? 0) < ($1.documentView?.frame.height ?? 0)
    })
    let document = try #require(scroll.documentView)
    let clip = scroll.contentView
    // Every row is built at once, so one jump lands. The repeats only let the run loop turn.
    for _ in 0..<4 {
        let end = document.isFlipped ? max(0, document.frame.height - clip.bounds.height) : 0
        clip.scroll(to: NSPoint(x: clip.bounds.origin.x, y: end))
        scroll.reflectScrolledClipView(clip)
        await probe.settle(4)
    }

    let window = probe.window.convertToScreen(clip.convert(clip.bounds, to: nil))
    let inSight = probe.nodes.filter { node in
        !node.text.isEmpty && node.frame.height > 0
            && node.frame.minY >= window.minY - 1 && node.frame.maxY <= window.maxY + 1
    }.flatMap(\.text)
    print("SHORTCUTS-END document \(document.frame.height) clip \(clip.bounds.height) offset \(clip.bounds.origin.y)")
    print("SHORTCUTS-END first layout \(firstLayout)")
    print("SHORTCUTS-END in sight \(inSight)")

    #expect(document.frame.height > clip.bounds.height, "the page has to overflow for its end to be a jump")
    #expect(inSight.contains { $0.contains("Reset all shortcuts to defaults") })

    // The delay row and its field stay whole below the fixed chip, not cut by its lower edge.
    let command = try #require(probe.nodes.first { $0.text.contains("Computer use command") })
    let conflictChip = try #require(probe.nodes.first {
        ($0.label ?? "").hasPrefix("Show next conflict,")
    })
    let delayFields = probe.nodes.filter { $0.label == "Activation delay in milliseconds" }
    let commandField = try #require(delayFields.min {
        abs($0.frame.midY - command.frame.midY) < abs($1.frame.midY - command.frame.midY)
    })
    #expect(commandField.text.contains("250"))
    #expect(commandField.frame.minY < command.frame.maxY && commandField.frame.maxY > command.frame.minY)
    #expect(command.frame.minY >= window.minY - 1 && command.frame.maxY <= window.maxY + 1)
    #expect(commandField.frame.minY >= window.minY - 1 && commandField.frame.maxY <= window.maxY + 1)
    // The chip stands in the fixed head over the scroll, clear of every row it jumps between.
    #expect(conflictChip.frame.height > 0)

    // The tree can name a row that was never drawn, so the pixels are read as well: a blank page
    // holds no light ink at all.
    let content = try #require(probe.window.contentView)
    let region = clip.convert(clip.bounds, to: content)
    let bitmap = try #require(content.bitmapImageRepForCachingDisplay(in: region))
    content.cacheDisplay(in: region, to: bitmap)
    var ink = 0
    for x in stride(from: 0, to: bitmap.pixelsWide, by: 3) {
        for y in stride(from: 0, to: bitmap.pixelsHigh, by: 3) {
            if let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB), color.brightnessComponent > 0.6 {
                ink += 1
            }
        }
    }
    print("SHORTCUTS-END light pixels \(ink)")
    #expect(ink > 100, "the window at the end of the page is blank")

    // A ceiling for the first layout, which builds every row. It catches a page that stalls on
    // opening, not a small change in cost.
    #expect(firstLayout < .seconds(8))
}

// MARK: - WIDTH DECISIONS
extension ShortcutsTableTests {
    @Test("96 steps inside one class and one whole point decide nothing new")
    func widthDecisionsHoldOver96Widths() {
        let factor: CGFloat = 1.5
        let held = ShortcutsTableWidthDecisions.decided(width: 1_500, factor: factor)
        var changes = 0
        var current = held
        // 96 widths within the same whole point, the jitter a drag produces between two points.
        for step in 0..<96 {
            let next = ShortcutsTableWidthDecisions.decided(width: 1_500 + CGFloat(step) / 100, factor: factor)
            if next != current {
                changes += 1
                current = next
            }
        }
        #expect(changes == 0)
        #expect(current == held)
    }

    @Test("the compact class steps at the compact breakpoint, and the width rounds down")
    func widthDecisionsStepAtTheBreakpoint() {
        let factor: CGFloat = 1.5
        let compactAt = ShortcutsTableMetrics.compactBreakpoint * factor
        // Above the breakpoint the wide row holds. On it, the compact row has stepped in.
        #expect(!ShortcutsTableWidthDecisions.decided(width: compactAt, factor: factor).compact)
        #expect(ShortcutsTableWidthDecisions.decided(width: compactAt - 1, factor: factor).compact)
        for width in [200, 400, 559, 560, 759, 760, 1_100, 1_500].map({ CGFloat($0) * factor }) {
            let decisions = ShortcutsTableWidthDecisions.decided(width: width, factor: factor)
            #expect(decisions.compact == TranscriberPageGrid.isBelow(ShortcutsTableMetrics.compactBreakpoint,
                                                                     width: width, factor: factor))
        }
        #expect(ShortcutsTableWidthDecisions.decided(width: 1_500.75, factor: factor).width == 1_500)
        // An unmeasured width holds the wide class, as the fluid lengths hold theirs.
        let unmeasured = ShortcutsTableWidthDecisions.decided(width: 0, factor: factor)
        #expect(!unmeasured.compact)
    }

    @Test("the selectable rows are the ones that can change, and a move walks over the fixed ones")
    func selectableRowsSkipFixed() {
        let config = AppConfig()
        let entries = ShortcutsTableLogic.entries(config: config, menu: menu)
        let sections = ShortcutsTableLogic.sections(entries, query: "", config: config)
        let all = sections.flatMap { $0.entries.map(\.id) }
        let selectable = ShortcutsTableLogic.selectableRowIDs(in: sections)
        // Only the three global rows can change; every menu and screen row is fixed.
        #expect(selectable == ShortcutAssignment.tableOrder.map { "global-\($0.rawValue)" })
        #expect(selectable.count < all.count)
        #expect(Set(selectable).isSubset(of: Set(all)))
        // A move stays inside the selectable rows, so the arrows walk over the fixed ones.
        #expect(TranscriberListSelection.moved(selectable.first, in: selectable, by: 1) == selectable[1])
        #expect(TranscriberListSelection.moved(selectable.last, in: selectable, by: 1) == selectable.last)
        #expect(TranscriberListSelection.moved(nil as String?, in: selectable, by: 1) == selectable.first)
        #expect(TranscriberListSelection.moved(nil as String?, in: selectable, by: -1) == selectable.last)
        // A search that matches only fixed rows leaves no selectable row.
        let fixedOnly = ShortcutsTableLogic.sections(entries, query: "Mark this moment", config: config)
        #expect(ShortcutsTableLogic.selectableRowIDs(in: fixedOnly).isEmpty)
        #expect(!fixedOnly.isEmpty)
    }
}
