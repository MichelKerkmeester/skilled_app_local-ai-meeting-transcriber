// ───────────────────────────────────────────────────────────────
// MODULE: Setup Checklist Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@Suite("SetupChecklist")
struct SetupChecklistTests {
    private func facts(
        modelReady: Bool = false,
        microphone: Bool = false,
        accessibility: Bool = false,
        inputMonitoring: Bool = false,
        systemAudio: Bool = false,
        screenRecording: Bool = false,
        useCoreAudioTap: Bool = true,
        voiceTestPassed: Bool = false,
        calendarGranted: Bool = false
    ) -> SetupChecklistFacts {
        SetupChecklistFacts(
            modelReady: modelReady,
            permissions: OnboardingPermissionSnapshot(
                microphone: microphone,
                accessibility: accessibility,
                inputMonitoring: inputMonitoring,
                systemAudio: systemAudio,
                screenRecording: screenRecording
            ),
            useCoreAudioTap: useCoreAudioTap,
            voiceTestPassed: voiceTestPassed,
            calendarGranted: calendarGranted
        )
    }

    @Test("everything lists the seven drawn steps in order")
    func everythingListsSevenSteps() {
        #expect(SetupChecklistLogic.steps(for: .everything) == [
            .speechModel, .microphone, .tryVoice, .soundOfCall, .dictationKey, .writeInApps, .calendar,
        ])
        #expect(SetupChecklistLogic.steps(for: .dictationAndMeetings).count == 7)
    }

    @Test("each use lists only the steps it needs")
    func stepsPerUseCase() {
        #expect(SetupChecklistLogic.steps(for: .dictation) == [
            .speechModel, .microphone, .tryVoice, .dictationKey, .writeInApps,
        ])
        #expect(SetupChecklistLogic.steps(for: .meetings) == [
            .speechModel, .microphone, .soundOfCall, .calendar,
        ])
        #expect(SetupChecklistLogic.steps(for: .voiceNotes) == [
            .speechModel, .microphone, .tryVoice, .dictationKey,
        ])
        #expect(SetupChecklistLogic.steps(for: .voiceNotesAndDictation) == [
            .speechModel, .microphone, .tryVoice, .dictationKey, .writeInApps,
        ])
        #expect(SetupChecklistLogic.steps(for: .voiceNotesAndMeetings) == [
            .speechModel, .microphone, .tryVoice, .soundOfCall, .dictationKey, .calendar,
        ])
    }

    @Test("done follows the live facts for each step")
    func derivedDoneFollowsFacts() {
        let all = facts(modelReady: true, microphone: true, accessibility: true,
                        inputMonitoring: true, systemAudio: true,
                        voiceTestPassed: true, calendarGranted: true)
        #expect(SetupChecklistLogic.derivedDoneSteps(for: .everything, facts: all)
            == Set(TranscriberSetupChecklistStep.allCases))
        #expect(SetupChecklistLogic.derivedDoneSteps(for: .everything, facts: facts()).isEmpty)
        let screenRecording = facts(screenRecording: true, useCoreAudioTap: false)
        #expect(SetupChecklistLogic.derivedDoneSteps(for: .everything, facts: screenRecording) == [.soundOfCall])
        let tapOff = facts(systemAudio: true, useCoreAudioTap: false)
        #expect(SetupChecklistLogic.derivedDoneSteps(for: .everything, facts: tapOff).isEmpty)
    }

    @Test("a skipped step is not counted as done and a stored done mark stands beside the facts")
    func skippedIsNotDone() {
        let done = SetupChecklistLogic.effectiveDoneSteps(
            stored: [.tryVoice], derived: [.speechModel], for: .everything
        )
        #expect(done == [.tryVoice, .speechModel])
        let skipped = SetupChecklistLogic.effectiveSkippedSteps(
            stored: [.microphone, .tryVoice], done: done, for: .everything
        )
        #expect(skipped == [.microphone])
        #expect(SetupChecklistLogic.countLabel(done: done.count, of: 7) == "2 of 7 done")
        #expect(SetupChecklistLogic.countLabel(done: 7, of: 7) == "7 of 7 done")
        #expect(SetupChecklistLogic.fraction(done: 1, of: 7) == 1.0 / 7.0)
        #expect(SetupChecklistLogic.fraction(done: 0, of: 0) == 0)
    }

    @Test("opening follows the first step that waits")
    func pendingNavigation() {
        let steps = SetupChecklistLogic.steps(for: .everything)
        #expect(SetupChecklistLogic.firstPendingStep(
            steps: steps, done: [.speechModel], skipped: []
        ) == .microphone)
        #expect(SetupChecklistLogic.nextPendingStep(
            after: .speechModel, steps: steps, done: [.speechModel], skipped: [.microphone]
        ) == .tryVoice)
        #expect(SetupChecklistLogic.nextPendingStep(
            after: .calendar, steps: steps,
            done: Set(steps).subtracting([.microphone]), skipped: []
        ) == .microphone)
        #expect(SetupChecklistLogic.firstPendingStep(
            steps: steps, done: Set(steps), skipped: []
        ) == nil)
    }

    @Test("checklist steps keep the stored step the restart and the practice monitor expect")
    func legacyMapping() {
        #expect(SetupChecklistLogic.legacyStep(for: .speechModel) == OnboardingFlow.Step.model.rawValue)
        #expect(SetupChecklistLogic.legacyStep(for: .microphone) == OnboardingFlow.Step.permissions.rawValue)
        #expect(SetupChecklistLogic.legacyStep(for: .tryVoice) == OnboardingFlow.dictationTestStep)
        #expect(SetupChecklistLogic.legacyStep(for: .soundOfCall) == OnboardingFlow.Step.meetings.rawValue)
        #expect(SetupChecklistLogic.legacyStep(for: .dictationKey) == OnboardingFlow.Step.hotkey.rawValue)
        #expect(SetupChecklistLogic.legacyStep(for: .calendar) == OnboardingFlow.calendarStep)
        #expect(SetupChecklistLogic.checklistStep(
            forLegacyStep: OnboardingFlow.Step.meetings.rawValue, useCase: .everything
        ) == .soundOfCall)
        #expect(SetupChecklistLogic.checklistStep(
            forLegacyStep: OnboardingFlow.Step.permissions.rawValue, useCase: .everything
        ) == .microphone)
        #expect(SetupChecklistLogic.checklistStep(
            forLegacyStep: OnboardingFlow.finishStep, useCase: .everything
        ) == nil)
    }

    @Test("a passed stored walk marks its checklist steps done")
    func migratedDoneSteps() {
        #expect(SetupChecklistLogic.migratedDoneSteps(
            fromLegacyStep: OnboardingFlow.Step.model.rawValue, useCase: .everything
        ).isEmpty)
        #expect(SetupChecklistLogic.migratedDoneSteps(
            fromLegacyStep: OnboardingFlow.dictationTestStep, useCase: .dictationAndMeetings
        ) == [.speechModel, .microphone, .soundOfCall, .dictationKey, .writeInApps])
        #expect(SetupChecklistLogic.migratedDoneSteps(
            fromLegacyStep: OnboardingFlow.finishStep, useCase: .everything
        ) == Set(TranscriberSetupChecklistStep.allCases))
        #expect(SetupChecklistLogic.migratedDoneSteps(
            fromLegacyStep: OnboardingFlow.calendarStep, useCase: .meetings
        ) == [.speechModel, .microphone, .soundOfCall])
    }

    @Test("the practice step names the step that grants what it needs")
    func missingStepBeforePractice() {
        #expect(SetupChecklistLogic.missingStepBeforePractice(
            for: .everything, facts: facts()
        ) == .microphone)
        #expect(SetupChecklistLogic.missingStepBeforePractice(
            for: .everything, facts: facts(microphone: true)
        ) == .dictationKey)
        #expect(SetupChecklistLogic.missingStepBeforePractice(
            for: .everything, facts: facts(microphone: true, inputMonitoring: true)
        ) == .writeInApps)
        #expect(SetupChecklistLogic.missingStepBeforePractice(
            for: .everything,
            facts: facts(microphone: true, accessibility: true, inputMonitoring: true)
        ) == nil)
        #expect(SetupChecklistLogic.missingStepBeforePractice(
            for: .meetings, facts: facts(microphone: true)
        ) == nil)
    }

    @Test("closed rows say their result, their wait or that they were skipped")
    func rowDetailText() {
        func detail(
            _ step: TranscriberSetupChecklistStep,
            done: Bool = false,
            skipped: Bool = false,
            downloading: Bool = false,
            failed: Bool = false
        ) -> String {
            OnboardingSetupState.checklistRowDetail(
                step: step,
                isDone: done,
                isSkipped: skipped,
                modelLabel: "Parakeet Unified",
                modelIsDownloading: downloading,
                modelDownloadFailed: failed,
                hotkeyName: "Right Option"
            )
        }
        #expect(detail(.speechModel, done: true) == "Parakeet Unified is ready. Other models are optional.")
        #expect(detail(.speechModel, downloading: true) == "Downloading Parakeet Unified…")
        #expect(detail(.speechModel, failed: true) == "Download failed. Open to retry.")
        #expect(detail(.microphone, done: true) == "Microphone access allowed")
        #expect(detail(.microphone) == "Record your side of the meeting")
        #expect(detail(.tryVoice) == "Say one sentence to check the microphone")
        #expect(detail(.tryVoice, done: true) == "Voice test passed")
        #expect(detail(.soundOfCall, done: true) == "Call audio enabled")
        #expect(detail(.dictationKey) == "Hold right Option to dictate")
        #expect(detail(.writeInApps) == "Insert text at the cursor")
        #expect(detail(.calendar) == "Add meeting titles and participants")
        #expect(detail(.microphone, skipped: true) == "Skipped")
    }

    @Test("the window opens at its base size and resizes down to the narrowest setup width")
    func windowSizes() throws {
        #expect(OnboardingWindowController.baseContentSize == CGSize(width: 800, height: 560))
        #expect(OnboardingWindowController.minimumContentSize.width == 520)
        let source = try sourceFile("onboarding-window-controller.swift")
        #expect(source.contains("styleMask: [.titled, .closable, .resizable]"))
        #expect(source.contains("minimumContentSize"))
    }

    @Test("reopening setup writes per step and never runs the first-run write")
    @MainActor
    func reopenWritesPerStepOnly() throws {
        // Leaving a reopened setup closes it without the first-run write. The leave path
        // is private to the view, so its routing is pinned where it stands; the writes it
        // must never make are checked by running the per-step writes themselves.
        let view = try sourceFile("onboarding-view.swift")
        let leave = try slice(view, from: "private func leaveSetup(", to: "            return\n        }")
        #expect(leave.contains("closeReopenedOnboarding"))
        #expect(!leave.contains("completeOnboarding"))
        let controllerSource = try sourceFile("controller.swift")
        #expect(controllerSource.contains("func showOnboardingAgain()"))

        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("setup-reopen-writes-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: support) }
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        var seeded = AppConfig()
        seeded.userName = "Fixture Person"
        seeded.hasCompletedOnboarding = true
        seeded.dictationHotkey = HotkeyConfig(keyCode: 58, label: "Left Option")
        seeded.computerUseHotkey = HotkeyConfig(keyCode: 55, label: "Left Cmd")
        seeded.enableComputerUseHotkey = true
        seeded.enableComputerUsePlanner = false
        seeded.enablePushToTalk = false
        seeded.onboardingUseCase = OnboardingUseCase.everything.rawValue
        seeded.showMeetingDetectionNotification = false
        seeded.meetingSummaryBackend = MeetingSummaryBackendOption.openAI.backend
        seeded.cohereLanguage = CohereTranscribeLanguage.german.rawValue
        let configStore = makeTestConfigStore(supportDirectory: support)
        configStore.save(seeded)
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: support, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: configStore,
            downloadedBackendOptions: { [.parakeetUnified, .whisperSmall] })
        let before = controller.config
        #expect(before.userName == "Fixture Person")
        #expect(before.dictationHotkey == seeded.dictationHotkey)
        #expect(before.meetingSummaryBackend == seeded.meetingSummaryBackend)

        controller.applyReopenedOnboardingModel(.whisperSmall)
        var after = controller.config
        #expect(after.sttBackend == BackendOption.whisperSmall.backend)
        #expect(after.sttModel == BackendOption.whisperSmall.model)
        #expect(after.meetingTranscriptionBackend == BackendOption.whisperSmall.backend)
        #expect(after.meetingTranscriptionModel == BackendOption.whisperSmall.model)
        #expect(after.userName == before.userName)
        #expect(after.hasCompletedOnboarding == before.hasCompletedOnboarding)
        #expect(after.dictationHotkey == before.dictationHotkey)
        #expect(after.computerUseHotkey == before.computerUseHotkey)
        #expect(after.enableComputerUseHotkey == before.enableComputerUseHotkey)
        #expect(after.enableComputerUsePlanner == before.enableComputerUsePlanner)
        #expect(after.enablePushToTalk == before.enablePushToTalk)
        #expect(after.onboardingUseCase == before.onboardingUseCase)
        #expect(after.showMeetingDetectionNotification == before.showMeetingDetectionNotification)
        #expect(after.meetingSummaryBackend == before.meetingSummaryBackend)
        #expect(after.cohereLanguage == before.cohereLanguage)

        let newHotkey = HotkeyConfig(keyCode: 61, label: "Right Option")
        controller.applyReopenedOnboardingHotkey(newHotkey)
        after = controller.config
        #expect(after.dictationHotkey == newHotkey)
        #expect(after.sttBackend == BackendOption.whisperSmall.backend)
        #expect(after.meetingTranscriptionBackend == BackendOption.whisperSmall.backend)
        #expect(after.userName == before.userName)
        #expect(after.computerUseHotkey == before.computerUseHotkey)
        #expect(after.enableComputerUseHotkey == before.enableComputerUseHotkey)
        #expect(after.enableComputerUsePlanner == before.enableComputerUsePlanner)
        #expect(after.onboardingUseCase == before.onboardingUseCase)
        #expect(after.meetingSummaryBackend == before.meetingSummaryBackend)
        #expect(after.cohereLanguage == before.cohereLanguage)
    }

    @Test("setup opens again from Settings, General and its search index")
    func reopenEntriesExist() throws {
        let settings = try sourceFile("settings-view.swift")
        #expect(settings.contains("settingsCompactRow(SettingsCopy.General.setUpAgain,"))
        #expect(settings.contains("controller.showOnboardingAgain()"))
        let index = try sourceFile("settings-section-list.swift")
        #expect(index.contains(".init(\"Set up again\""))
        #expect(SetupChecklistLogic.reopenActionTitle == "Set up again")
        #expect(SettingsSearchIndex.entriesNamingModels(for: "dictation")
            .contains { $0.rows.contains { $0.title == "Set up again" } })
    }

    @Test("keys run the page, Escape closes the card and Command-W finishes later")
    func keyboardContract() throws {
        let view = try sourceFile("onboarding-view.swift")
        #expect(view.contains(".onKeyPress(.escape)"))
        #expect(view.contains("closeOpenStep()"))
        #expect(view.contains(".onKeyPress(.return)"))
        #expect(view.contains("runPrimaryActionForOpenStep()"))
        #expect(view.contains(".keyboardShortcut(\"w\", modifiers: .command)"))
        #expect(view.contains("TranscriberButtonLabel(OnboardingCopy.Checklist.finishSetupLater)"))
        #expect(OnboardingCopy.Checklist.finishSetupLater == "Finish setup later")
    }

    @Test("rows read their number, name, state and line, and hints move under the name when narrow")
    func rowAccessibilityAndNarrowLayout() throws {
        let steps = try sourceFile("design-system/molecules/setup-steps.swift")
        #expect(steps.contains("struct TranscriberSetupChecklistRow"))
        #expect(steps.contains("Step \\(number), \\(title), \\(stateWord)"))
        #expect(steps.contains("ViewThatFits(in: .horizontal)"))
    }

    @Test("a card opens without movement when Reduce Motion is on")
    func reducedMotionPath() throws {
        let view = try sourceFile("onboarding-view.swift")
        #expect(view.contains("TranscriberMotion.animation(TranscriberMotion.navigation, reduceMotion: reduceMotion)"))
        #expect(view.contains("TranscriberMotion.perform(TranscriberMotion.navigation)"))
    }

    @Test("a reopened setup keeps a live model outside the offered models, a first run offers the default")
    func reopenedModelStaysChosen() {
        #expect(OnboardingSetupState.resolvedOnboardingModel(.whisperTiny, keepsLiveSelection: true) == .whisperTiny)
        #expect(OnboardingSetupState.resolvedOnboardingModel(.whisperTiny) == .onboardingDefault)
        #expect(OnboardingSetupState.resolvedOnboardingModel(.parakeetMultilingual) == .parakeetMultilingual)
    }

    @Test("opening a step starts no model work on a reopened setup until a model is chosen in the sitting")
    func autoStartRules() {
        #expect(!SetupChecklistLogic.autoStartsModelDownload(isReopening: true, choseModelInThisSitting: false))
        #expect(SetupChecklistLogic.autoStartsModelDownload(isReopening: true, choseModelInThisSitting: true))
        #expect(SetupChecklistLogic.autoStartsModelDownload(isReopening: false, choseModelInThisSitting: false))
    }

    @Test("the permission restart is offered only for a permission granted in this sitting that practice needs")
    func permissionRestartOfferRules() {
        #expect(!SetupChecklistLogic.shouldOfferPermissionRestart(
            grantedInThisSitting: false, includesPushToTalk: true, requiredPermissionsGranted: true))
        #expect(SetupChecklistLogic.shouldOfferPermissionRestart(
            grantedInThisSitting: true, includesPushToTalk: true, requiredPermissionsGranted: true))
        #expect(!SetupChecklistLogic.shouldOfferPermissionRestart(
            grantedInThisSitting: true, includesPushToTalk: true, requiredPermissionsGranted: false))
        #expect(!SetupChecklistLogic.shouldOfferPermissionRestart(
            grantedInThisSitting: true, includesPushToTalk: false, requiredPermissionsGranted: true))
    }

    @Test("a key name inside a sentence lowers its first word, a standing key name keeps its form")
    func sentenceKeyNames() {
        #expect(OnboardingSetupState.sentenceShortcutName(of: .default) == "right Option")
        #expect(OnboardingSetupState.sentenceShortcutName(
            of: HotkeyConfig(keyCode: 58, label: "Left Option")) == "left Option")
        #expect(OnboardingSetupState.sentenceShortcutName(
            of: HotkeyConfig(keyCode: 63, label: "Fn")) == "fn")
        #expect(OnboardingSetupState.shortcutName(of: .default) == "Right Option")
        #expect(OnboardingSetupState.practiceSubtitle(for: .default)
            == "Hold right Option and say a sentence. Release the key to finish.")
    }

    @Test("a finished setup hands the view the live settings and takes only done and skipped steps from progress")
    func finishedSetupReadsLiveSettings() throws {
        let source = try sourceFile("onboarding-window-controller.swift")
        let finished = try slice(source, from: "if controller.config.hasCompletedOnboarding {", to: "} else if let progress = resumeProgress {")
        #expect(finished.contains("controller.selectedBackend"))
        #expect(finished.contains("controller.config.dictationHotkey"))
        #expect(finished.contains("controller.config.userName"))
        #expect(finished.contains("resumeProgress?.doneSteps"))
        #expect(finished.contains("resumeProgress?.skippedSteps"))
        #expect(!finished.contains("progress.selectedBackendKey"))
        #expect(!finished.contains("progress.hotkey"))
        let view = try sourceFile("onboarding-view.swift")
        #expect(view.contains("autoStartsModelDownload("))
        #expect(view.contains("grantedPermissionInThisSitting = true"))
        #expect(view.contains("keepsLiveSelection: keepsLiveSelection"))
    }

    @Test("the shared Command-K sections carry Set up again only when the page hands over what runs it")
    func panelSectionsCarrySetupAgain() throws {
        let presentation = makeSidebarPresentation()
        var ran = false
        let sections = DashboardSidebarCommand.panelSections(presentation, setUpAgain: { ran = true })
        let action = sections.flatMap(\.actions).first { $0.title == SetupChecklistLogic.reopenActionTitle }
        #expect(action != nil)
        action?.perform()
        #expect(ran)
        #expect(!DashboardSidebarCommand.panelSections(presentation)
            .flatMap(\.actions).contains { $0.title == SetupChecklistLogic.reopenActionTitle })
        #expect(DashboardSidebarCommand.panelSections(nil, setUpAgain: {})
            .flatMap(\.actions).contains { $0.title == SetupChecklistLogic.reopenActionTitle })
        // Models has two menus, the full list and the job cards. Each page hands the row over
        // in every menu it draws, so no page leaves the person without it.
        for (file, menus) in [("models-view.swift", 2), ("folders-page.swift", 1)] {
            let source = try sourceFile(file)
            #expect(source.components(separatedBy: "panelSections(dashboardSidebar, setUpAgain:").count - 1 == menus, "\(file)")
            #expect(!source.contains("panelSections(dashboardSidebar))"), "\(file)")
        }
        // The Calendar page hands the row over in the one menu its Actions button draws.
        let calendar = try sourceFile("calendar-screen.swift")
        #expect(calendar.components(separatedBy: "panelSections(sidebar, setUpAgain:").count - 1 == 1)
    }

    @Test("checklist rows draw their edges, faces and done mark as drawn")
    func checklistRowDrawing() throws {
        let steps = try sourceFile("design-system/molecules/setup-steps.swift")
        #expect(steps.contains(".padding(.leading, TranscriberTheme.spacing8)"))
        #expect(steps.contains("TranscriberTheme.spacing32 + TranscriberTheme.spacing2"))
        #expect(steps.contains("TranscriberTheme.bodyMedium()"))
        #expect(steps.contains("TranscriberTheme.caption()"))
        #expect(steps.contains("TranscriberStatusTone.success.fill"))
        #expect(steps.contains("TranscriberStatusTone.success.ink"))
        #expect(steps.contains("var showsSeparator = true"))
        let view = try sourceFile("onboarding-view.swift")
        #expect(view.contains("tint: TranscriberTheme.success"))
        #expect(view.contains("TranscriberButtonLabel(OnboardingCopy.Checklist.openTranscriber, leading: .caretRight)"))
        #expect(view.contains("weight: .semibold"))
        let card = try slice(view, from: "if openChecklistStep == step {", to: ".modifier(SidebarWholeRow())")
        #expect(!card.contains(".padding(.trailing, TranscriberTheme.spacing8)"))
    }

    @Test("a reopened setup names its live model and key in its rows")
    @MainActor
    func reopenedSetupNamesLiveValues() throws {
        var fixture = OnboardingRenderFixture()
        fixture.useCase = .everything
        fixture.checklistDoneSteps = Set(TranscriberSetupChecklistStep.allCases)
        fixture.isReopening = true
        fixture.backend = .whisperTiny
        fixture.hotkey = HotkeyConfig(keyCode: 58, label: "Left Option")
        fixture.permissions = OnboardingPermissionSnapshot(
            microphone: true, accessibility: true, inputMonitoring: true,
            systemAudio: true, screenRecording: false)
        fixture.modelReady = true
        fixture.calendarGranted = true
        fixture.practicePhase = .success("Avery sends the notes to Jordan on Friday.")
        let strings = try drawnChecklistStrings(fixture: fixture)
        #expect(strings.contains { $0.contains("Whisper Tiny Multilingual is ready. Other models are optional.") })
        #expect(strings.contains { $0.contains("Hold left Option to dictate") })
        #expect(!strings.contains { $0.contains("Parakeet Unified is ready") })
    }

    @MainActor
    private func drawnChecklistStrings(fixture: OnboardingRenderFixture) throws -> [String] {
        let support = FileManager.default.temporaryDirectory
            .appendingPathComponent("setup-checklist-render-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: support) }
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: support, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: support)
        )
        let probe = RenderedViewProbe(
            OnboardingView(controller: controller, appState: controller.appState,
                           initialStep: OnboardingFlow.finishStep, initialUserName: fixture.userName,
                           initialUseCase: fixture.useCase, fixture: fixture),
            width: 1120, height: 660
        )
        defer { probe.close() }
        return probe.strings
    }

    private func sourceFile(_ name: String) throws -> String {
        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app").appendingPathComponent(name)
        return try String(contentsOf: file, encoding: .utf8)
    }

    private func slice(_ source: String, from start: String, to end: String) throws -> String {
        let lower = try #require(source.range(of: start))
        let upper = try #require(source.range(of: end, range: lower.upperBound..<source.endIndex))
        return String(source[lower.lowerBound..<upper.lowerBound])
    }
}
