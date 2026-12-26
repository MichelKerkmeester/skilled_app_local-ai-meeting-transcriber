// ───────────────────────────────────────────────────────────────
// MODULE: Onboarding Flow
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

enum OnboardingFlow {
    struct UseCaseSelectionState: Equatable {
        let selectedUseCase: OnboardingUseCase
        let selectionBeforeEverything: OnboardingUseCase?
    }

    enum PermissionAdvanceAction: Equatable {
        case restartForDictationTest
        case finish
        case next
    }

    enum DictationTestMonitorAction: Equatable {
        case start
        case stop(cancelTestDictation: Bool)
        case none
    }

    enum ViewKind: Equatable {
        case welcome
        case model
        case hotkey
        case access
        case tryIt
        case calendar
        case finish
    }

    enum Step: Int, CaseIterable {
        case welcome = 0
        case model = 1
        case hotkey = 2
        case permissions = 3
        case meetings = 4
        case dictationTest = 5
        case calendar = 6
        case finish = 7
    }

    static let modelStep = Step.model.rawValue
    static let permissionsStep = Step.permissions.rawValue
    static let meetingsStep = Step.meetings.rawValue
    static let dictationTestStep = Step.dictationTest.rawValue
    static let calendarStep = Step.calendar.rawValue
    static let finishStep = Step.finish.rawValue

    /// Reconfirm a restored model whenever sanitization replaces it, without skipping
    /// earlier setup steps or discarding the permission gate for unchanged selections.
    static func modelGatedResumeStep(
        requestedStep: Int,
        initialBackend: BackendOption,
        resolvedBackend: BackendOption,
        currentOSVersion: OperatingSystemVersion = BackendOption.currentOSVersion
    ) -> Int {
        let mustChooseModel = resolvedBackend != initialBackend
            || !initialBackend.isCompatible(currentOSVersion: currentOSVersion)
        return mustChooseModel && requestedStep > Step.model.rawValue
            ? Step.model.rawValue : requestedStep
    }

    static func hasCompletedPermissionsStep(resumingAt step: Int) -> Bool {
        step > Step.meetings.rawValue
    }

    static func toggling(
        _ capability: OnboardingCapability,
        in state: UseCaseSelectionState
    ) -> UseCaseSelectionState {
        UseCaseSelectionState(
            selectedUseCase: state.selectedUseCase.toggling(capability),
            selectionBeforeEverything: nil
        )
    }

    static func togglingEverything(in state: UseCaseSelectionState) -> UseCaseSelectionState {
        if state.selectedUseCase == .everything {
            guard let previousSelection = state.selectionBeforeEverything else { return state }
            return UseCaseSelectionState(
                selectedUseCase: previousSelection,
                selectionBeforeEverything: nil
            )
        }
        return UseCaseSelectionState(
            selectedUseCase: .everything,
            selectionBeforeEverything: state.selectedUseCase
        )
    }

    static func permissionAdvanceAction(
        for useCase: OnboardingUseCase,
        currentStepIndex: Int,
        orderedStepCount: Int,
        hasCompletedPermissionsStep: Bool = false
    ) -> PermissionAdvanceAction {
        if hasCompletedPermissionsStep {
            return currentStepIndex == orderedStepCount - 1 ? .finish : .next
        }
        if useCase.includesPushToTalk { return .restartForDictationTest }
        if currentStepIndex == orderedStepCount - 1 { return .finish }
        return .next
    }

    static func shouldReclassifyVoiceNotesAsDictation(
        previousUseCase: OnboardingUseCase,
        permissions: OnboardingPermissionSnapshot
    ) -> Bool {
        previousUseCase == .voiceNotes
            && OnboardingPermissionGate.hasRequiredDictationPermissions(permissions)
    }

    static func shouldStartDictationTestMonitor(
        currentStep: Int,
        dictationTestStep: Int,
        modelReady: Bool
    ) -> Bool {
        modelReady && currentStep >= dictationTestStep
    }

    static func dictationTestMonitorAction(
        currentStep: Int,
        dictationTestStep: Int,
        modelReady: Bool,
        monitorActive: Bool,
        dictationTesting: Bool
    ) -> DictationTestMonitorAction {
        guard currentStep >= dictationTestStep else { return .none }
        guard currentStep == dictationTestStep else {
            return monitorActive ? .stop(cancelTestDictation: dictationTesting) : .none
        }
        guard modelReady else {
            return .stop(cancelTestDictation: dictationTesting)
        }
        return monitorActive ? .none : .start
    }

    static func orderedSteps(for useCase: OnboardingUseCase) -> [Int] {
        var steps = [Step.welcome.rawValue, Step.model.rawValue]
        if useCase.includesPushToTalk {
            steps.append(Step.hotkey.rawValue)
        }
        if useCase.includesPushToTalk || useCase.includesMeetings {
            steps.append(Step.permissions.rawValue)
            if useCase.includesMeetings {
                steps.append(Step.meetings.rawValue)
            }
        }
        if useCase.includesPushToTalk {
            steps.append(Step.dictationTest.rawValue)
        }
        // After Try it, because the permission restart returns to that step.
        if useCase.includesMeetings {
            steps.append(Step.calendar.rawValue)
        }
        steps.append(Step.finish.rawValue)
        return steps
    }

    static func normalizedStep(_ step: Int, for useCase: OnboardingUseCase) -> Int {
        let steps = orderedSteps(for: useCase)
        if steps.contains(step) { return step }
        return steps.first { $0 > step } ?? steps.last ?? Step.welcome.rawValue
    }

    static func stepIndex(_ step: Int, for useCase: OnboardingUseCase) -> Int {
        orderedSteps(for: useCase).firstIndex(of: step) ?? 0
    }

    static func view(for step: Int) -> ViewKind {
        switch Step(rawValue: step) {
        case .welcome: return .welcome
        case .model: return .model
        case .hotkey: return .hotkey
        case .permissions, .meetings: return .access
        case .dictationTest: return .tryIt
        case .calendar: return .calendar
        case .finish: return .finish
        case nil: return .welcome
        }
    }

    static func setupStep(for step: Int) -> TranscriberSetupStep {
        switch Step(rawValue: step) {
        case .welcome: return .welcome
        case .model: return .model
        case .hotkey: return .shortcut
        case .permissions: return .permissions
        case .meetings: return .meetings
        case .dictationTest: return .dictationTest
        case .calendar: return .calendar
        case .finish: return .finish
        case nil: return .welcome
        }
    }

    static func setupSteps(for useCase: OnboardingUseCase) -> [TranscriberSetupStep] {
        orderedSteps(for: useCase).map(setupStep(for:))
    }

    static func setupStepsModel(for useCase: OnboardingUseCase, currentStep: Int) -> TranscriberSetupStepsModel {
        let normalized = normalizedStep(currentStep, for: useCase)
        return TranscriberSetupStepsModel(
            activeSteps: setupSteps(for: useCase),
            currentStep: setupStep(for: normalized)
        )
    }

    static func nextStep(after step: Int, for useCase: OnboardingUseCase) -> Int? {
        let steps = orderedSteps(for: useCase)
        if view(for: step) == .access {
            return steps.first { $0 > Step.meetings.rawValue }
        }
        guard let index = steps.firstIndex(of: step), index + 1 < steps.count else { return nil }
        return steps[index + 1]
    }

    static func previousStep(before step: Int, for useCase: OnboardingUseCase) -> Int? {
        let steps = orderedSteps(for: useCase)
        guard let index = steps.firstIndex(of: step), index > 0 else { return nil }
        let currentView = view(for: step)
        return steps[..<index].last { view(for: $0) != currentView }
    }

    static func setUpLaterDestination(from step: Int, for useCase: OnboardingUseCase) -> Int {
        let steps = orderedSteps(for: useCase)
        return steps.first { $0 > Step.meetings.rawValue } ?? Step.finish.rawValue
    }

    /// Meetings, which carries every activity in its scope menu, and Dictations when the use
    /// case records no meetings, so the first page holds what was set up.
    static func completionTab(for useCase: OnboardingUseCase) -> DashboardTab {
        useCase.includesMeetings ? .meetings : .dictations
    }
}

// MARK: - 2. CHECKLIST
/// The live facts one checklist step reads to call itself done. A step the person finished in an
/// earlier sitting keeps its stored mark when the fact no longer proves it, such as a voice
/// test that passed before a restart.
struct SetupChecklistFacts: Equatable {
    var modelReady: Bool
    var permissions: OnboardingPermissionSnapshot
    var useCoreAudioTap: Bool
    var voiceTestPassed: Bool
    var calendarGranted: Bool
}

/// Which checklist steps a use case lists, which of them the live facts already satisfy, and
/// where a stored step opens next. Kept free of views so every use case can be proven without
/// a window.
enum SetupChecklistLogic {
    /// The reopen entry the Settings row and the action panels share.
    static let reopenActionTitle = "Set up again"

    static func steps(for useCase: OnboardingUseCase) -> [TranscriberSetupChecklistStep] {
        var steps: [TranscriberSetupChecklistStep] = [.speechModel, .microphone]
        if useCase.includesPushToTalk {
            steps.append(.tryVoice)
        }
        if useCase.includesMeetings {
            steps.append(.soundOfCall)
        }
        if useCase.includesPushToTalk {
            steps.append(.dictationKey)
        }
        if useCase.includesDictation {
            steps.append(.writeInApps)
        }
        if useCase.includesMeetings {
            steps.append(.calendar)
        }
        return steps
    }

    /// The steps that grant a permission, in list order, for a use case.
    static func accessSteps(for useCase: OnboardingUseCase) -> [TranscriberSetupChecklistStep] {
        steps(for: useCase).filter { step in
            switch step {
            case .microphone: return true
            case .soundOfCall: return useCase.includesMeetings
            case .dictationKey: return useCase.includesPushToTalk
            case .writeInApps: return useCase.includesDictation
            case .speechModel, .tryVoice, .calendar: return false
            }
        }
    }

    static func derivedDoneSteps(
        for useCase: OnboardingUseCase,
        facts: SetupChecklistFacts
    ) -> Set<TranscriberSetupChecklistStep> {
        var done: Set<TranscriberSetupChecklistStep> = []
        if facts.modelReady { done.insert(.speechModel) }
        if facts.permissions.microphone { done.insert(.microphone) }
        if facts.voiceTestPassed { done.insert(.tryVoice) }
        let callAudioGranted = facts.useCoreAudioTap
            ? facts.permissions.systemAudio
            : facts.permissions.screenRecording
        if callAudioGranted { done.insert(.soundOfCall) }
        if facts.permissions.inputMonitoring { done.insert(.dictationKey) }
        if facts.permissions.accessibility { done.insert(.writeInApps) }
        if facts.calendarGranted { done.insert(.calendar) }
        return done.intersection(steps(for: useCase))
    }

    /// A stored done mark stands beside the live facts, never under a step the use case dropped.
    static func effectiveDoneSteps(
        stored: Set<TranscriberSetupChecklistStep>,
        derived: Set<TranscriberSetupChecklistStep>,
        for useCase: OnboardingUseCase
    ) -> Set<TranscriberSetupChecklistStep> {
        stored.union(derived).intersection(steps(for: useCase))
    }

    static func effectiveSkippedSteps(
        stored: Set<TranscriberSetupChecklistStep>,
        done: Set<TranscriberSetupChecklistStep>,
        for useCase: OnboardingUseCase
    ) -> Set<TranscriberSetupChecklistStep> {
        stored.subtracting(done).intersection(steps(for: useCase))
    }

    static func countLabel(done: Int, of total: Int) -> String {
        "\(max(done, 0)) of \(max(total, 1)) done"
    }

    static func fraction(done: Int, of total: Int) -> Double {
        guard total > 0 else { return 0 }
        return min(max(Double(done) / Double(total), 0), 1)
    }

    static func firstPendingStep(
        steps: [TranscriberSetupChecklistStep],
        done: Set<TranscriberSetupChecklistStep>,
        skipped: Set<TranscriberSetupChecklistStep>
    ) -> TranscriberSetupChecklistStep? {
        steps.first { !done.contains($0) && !skipped.contains($0) }
    }

    static func nextPendingStep(
        after step: TranscriberSetupChecklistStep,
        steps: [TranscriberSetupChecklistStep],
        done: Set<TranscriberSetupChecklistStep>,
        skipped: Set<TranscriberSetupChecklistStep>
    ) -> TranscriberSetupChecklistStep? {
        guard let index = steps.firstIndex(of: step) else {
            return firstPendingStep(steps: steps, done: done, skipped: skipped)
        }
        if let next = steps[(index + 1)...].first(where: { !done.contains($0) && !skipped.contains($0) }) {
            return next
        }
        return firstPendingStep(steps: steps, done: done, skipped: skipped)
    }

    /// The stored step number a checklist step writes to progress, because the permission
    /// restart recovery and the practice monitor read that numbering.
    static func legacyStep(for step: TranscriberSetupChecklistStep) -> Int {
        switch step {
        case .speechModel: return OnboardingFlow.Step.model.rawValue
        case .microphone: return OnboardingFlow.Step.permissions.rawValue
        case .tryVoice: return OnboardingFlow.Step.dictationTest.rawValue
        case .soundOfCall: return OnboardingFlow.Step.meetings.rawValue
        case .dictationKey: return OnboardingFlow.Step.hotkey.rawValue
        case .writeInApps: return OnboardingFlow.Step.permissions.rawValue
        case .calendar: return OnboardingFlow.Step.calendar.rawValue
        }
    }

    /// The checklist step a stored step opens. A stored step that covers several checklist
    /// steps opens at its first one, and the finish step opens at the done state.
    static func checklistStep(
        forLegacyStep step: Int,
        useCase: OnboardingUseCase
    ) -> TranscriberSetupChecklistStep? {
        let applicable = steps(for: useCase)
        switch OnboardingFlow.Step(rawValue: step) {
        case .welcome:
            return applicable.first
        case .model:
            return .speechModel
        case .hotkey:
            return applicable.contains(.dictationKey) ? .dictationKey : applicable.first
        case .permissions:
            return .microphone
        case .meetings:
            return applicable.contains(.soundOfCall) ? .soundOfCall : .microphone
        case .dictationTest:
            return applicable.contains(.tryVoice) ? .tryVoice : applicable.first
        case .calendar:
            return applicable.contains(.calendar) ? .calendar : applicable.last
        case .finish:
            return nil
        case nil:
            return applicable.first
        }
    }

    /// The checklist steps a stored step had already passed when a saved walk resumes. A stored
    /// step past the permission steps accounts for every permission step the use case lists.
    static func migratedDoneSteps(
        fromLegacyStep step: Int,
        useCase: OnboardingUseCase
    ) -> Set<TranscriberSetupChecklistStep> {
        let ordered = OnboardingFlow.orderedSteps(for: useCase)
        guard let resumeIndex = ordered.firstIndex(of: step) else { return [] }
        var done: Set<TranscriberSetupChecklistStep> = []
        for legacy in ordered[..<resumeIndex] {
            switch OnboardingFlow.Step(rawValue: legacy) {
            case .model:
                done.insert(.speechModel)
            case .hotkey:
                done.insert(.dictationKey)
            case .permissions, .meetings:
                done.formUnion(accessSteps(for: useCase))
            case .dictationTest:
                done.insert(.tryVoice)
            case .calendar:
                done.insert(.calendar)
            case .welcome, .finish, nil:
                break
            }
        }
        return done.intersection(steps(for: useCase))
    }

    /// Whether the practice step can run for this use case, and which step grants what it lacks.
    static func missingStepBeforePractice(
        for useCase: OnboardingUseCase,
        facts: SetupChecklistFacts
    ) -> TranscriberSetupChecklistStep? {
        if !facts.permissions.microphone { return .microphone }
        if useCase.includesPushToTalk, !facts.permissions.inputMonitoring { return .dictationKey }
        if useCase.includesDictation, !facts.permissions.accessibility { return .writeInApps }
        return nil
    }

    /// Whether opening a step may start model work by itself. A reopened setup starts work
    /// only for a model the person chose in this sitting, because the model already chosen
    /// serves the app and opening a step changes nothing by itself.
    static func autoStartsModelDownload(isReopening: Bool, choseModelInThisSitting: Bool) -> Bool {
        !isReopening || choseModelInThisSitting
    }

    /// Whether the practice test needs the permission restart. The restart applies a
    /// permission granted in this sitting, so a sitting that granted nothing has nothing
    /// for it to apply.
    static func shouldOfferPermissionRestart(
        grantedInThisSitting: Bool,
        includesPushToTalk: Bool,
        requiredPermissionsGranted: Bool
    ) -> Bool {
        grantedInThisSitting && includesPushToTalk && requiredPermissionsGranted
    }
}
