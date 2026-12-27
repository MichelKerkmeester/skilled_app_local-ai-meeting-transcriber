// ───────────────────────────────────────────────────────────────
// MODULE: Models Compare Run
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

// MARK: - 1. COLUMN STATE
/// Which column of the comparison a pass belongs to.
enum ModelsCompareSide: CaseIterable, Equatable {
    case left, right
}

/// Whether one column waits, was stopped, runs, is done or failed. A done
/// column holds the text of its pass and the seconds the pass measured
/// without loading.
enum ModelsCompareColumnState: Equatable {
    case waiting
    case stopped
    case running
    case done(text: String, seconds: Double)
    case failed(message: String)

    var isDone: Bool {
        if case .done = self { return true }
        return false
    }
}

// MARK: - 2. RUNNER
/// One comparison of one minute: two passes in one task, one after the
/// other. Every step of a pass is handed in, so a test drives the run with
/// made up texts and a made up clock and never loads a model. The run holds
/// the texts in memory only. Nothing it does reaches the library, the
/// settings or the stored measurements of a model.
///
/// One task owns a run from its first pass to the end of the reload that
/// follows it, so nothing loads a model beside the reload. While that task
/// winds down after a cancel the run still counts as running: a meeting or
/// a dictation cancels it without waiting, and re-transcription, import and
/// model file changes wait until the memory is free again.
@MainActor
final class ModelsCompareRunner: ObservableObject {
    typealias Prepare = @MainActor (BackendOption) async throws -> Void
    typealias Transcribe = @MainActor (BackendOption, URL) async throws -> String
    typealias Release = @MainActor (BackendOption) async -> Void
    typealias ReloadInUse = @MainActor () async -> Void
    typealias ApplyDictionary = @MainActor (String) async -> String
    typealias Cleanup = @MainActor (URL) -> Void
    typealias Clock = @MainActor () -> TimeInterval
    typealias BusyCheck = @MainActor () -> Bool

    @Published private(set) var leftState: ModelsCompareColumnState = .waiting
    @Published private(set) var rightState: ModelsCompareColumnState = .waiting
    @Published private(set) var alignment: ModelsCompareAlignment?
    /// True from the first pass until the reload at the end of the run has
    /// finished, however the run ended.
    @Published private(set) var isRunning = false
    /// Called at the end of every run, after the reload. The controller
    /// uses it to let go of a runner its view already closed.
    var onBecameIdle: (@MainActor () -> Void)?

    private let prepareModel: Prepare
    private let transcribeClip: Transcribe
    private let releaseModel: Release
    private let reloadInUse: ReloadInUse
    private let applyDictionary: ApplyDictionary
    private let cleanupClip: Cleanup
    private let clock: Clock
    private let isBusy: BusyCheck

    private var task: Task<Void, Never>?
    private var generation = 0
    private var cleanedUp = true
    private var loadedModels: [BackendOption] = []
    private var releasedModels: [BackendOption] = []
    private var startedLeft: BackendOption?
    private var startedRight: BackendOption?
    private var startedClip: URL?
    private var startedInUse: Set<String> = []
    private var startedDictionary: [String] = []

    init(prepare: @escaping Prepare = { _ in },
         transcribe: @escaping Transcribe,
         release: @escaping Release = { _ in },
         reloadInUse: @escaping ReloadInUse = {},
         applyDictionary: @escaping ApplyDictionary = { $0 },
         cleanup: @escaping Cleanup = { _ in },
         clock: @escaping Clock = { ProcessInfo.processInfo.systemUptime },
         isBusy: @escaping BusyCheck = { false }) {
        self.prepareModel = prepare
        self.transcribeClip = transcribe
        self.releaseModel = release
        self.reloadInUse = reloadInUse
        self.applyDictionary = applyDictionary
        self.cleanupClip = cleanup
        self.clock = clock
        self.isBusy = isBusy
    }

    /// Starts both passes over one clip. A run refuses while another runs,
    /// while the handed in busy check holds, and when both columns hold the
    /// same model.
    func start(left: BackendOption, right: BackendOption, clip: URL,
               inUseModelIDs: Set<String>, dictionaryNames: [String]) {
        guard !isRunning, task == nil, left != right, !isBusy() else { return }
        startedLeft = left
        startedRight = right
        startedClip = clip
        startedInUse = inUseModelIDs
        startedDictionary = dictionaryNames
        leftState = .waiting
        rightState = .waiting
        begin { generation in
            await self.runBoth(generation: generation, left: left, right: right, clip: clip,
                               inUse: inUseModelIDs, dictionaryNames: dictionaryNames)
        }
    }

    /// Runs one failed pass again. A left pass that succeeds lets the right
    /// pass follow, so the pair completes as it would have at the start.
    func retry(_ side: ModelsCompareSide, clip: URL) {
        guard !isRunning, task == nil,
              let left = startedLeft, let right = startedRight, !isBusy() else { return }
        startedClip = clip
        let inUse = startedInUse
        let dictionaryNames = startedDictionary
        // The failed pass runs again. A left pass carries the right pass
        // behind it, so the right column waits again with it.
        if side == .left {
            leftState = .waiting
            rightState = .waiting
        } else {
            rightState = .waiting
        }
        begin { generation in
            await self.runPasses(generation: generation,
                                 sides: side == .left ? [.left, .right] : [.right],
                                 left: left, right: right, clip: clip,
                                 inUse: inUse, dictionaryNames: dictionaryNames)
        }
    }

    /// Stops the run because the view changes its choice, a meeting or a
    /// dictation starts, or the view closes. A running pass keeps its model
    /// until the task ends every pass and duty, and the columns say the
    /// comparison stopped. A finished run keeps its texts and its clip, so
    /// the player still holds the minute it played.
    func cancel() {
        guard isRunning, task != nil else { return }
        generation += 1
        task?.cancel()
        if !leftState.isDone { leftState = .stopped }
        if !rightState.isDone { rightState = .stopped }
        if !(leftState.isDone && rightState.isDone) { alignment = nil }
    }

    /// Clears the columns at once when the choice behind them changes. The
    /// pass in flight loses its say over the columns, so words written for
    /// one choice never stand under another.
    func clearResults() {
        generation += 1
        if isRunning, task != nil { task?.cancel() }
        alignment = nil
        leftState = .waiting
        rightState = .waiting
    }

    /// Waits until the current task has ended every pass and duty.
    func waitUntilIdle() async {
        while let running = task {
            await running.value
        }
    }

    private func begin(_ body: @escaping @MainActor (Int) async -> Void) {
        generation += 1
        let current = generation
        cleanedUp = false
        loadedModels = []
        releasedModels = []
        alignment = nil
        isRunning = true
        task = Task { [weak self] in
            guard let self else { return }
            await body(current)
        }
    }

    private func runBoth(generation current: Int, left: BackendOption, right: BackendOption,
                         clip: URL, inUse: Set<String>, dictionaryNames: [String]) async {
        await runPasses(generation: current, sides: [.left, .right], left: left, right: right,
                        clip: clip, inUse: inUse, dictionaryNames: dictionaryNames)
    }

    /// Runs the passes in order. The first model is released before the
    /// second loads unless a job uses it. A failure stops the run, a cancel
    /// stops it the same way, and every ending releases what the run loaded
    /// and no job uses and reloads the models in use.
    private func runPasses(generation current: Int, sides: [ModelsCompareSide],
                           left: BackendOption, right: BackendOption, clip: URL,
                           inUse: Set<String>, dictionaryNames: [String]) async {
        var stopped = false
        for side in sides {
            if Task.isCancelled || current != generation {
                stopped = true
                break
            }
            let option = side == .left ? left : right
            setState(.running, for: side)
            loadedModels.append(option)
            do {
                try await prepareModel(option)
                try Task.checkCancellation()
                let startedAt = clock()
                let rawText = try await transcribeClip(option, clip)
                let seconds = max(0, clock() - startedAt)
                try Task.checkCancellation()
                let text = await applyDictionary(rawText)
                try Task.checkCancellation()
                guard current == generation else { stopped = true; break }
                setState(.done(text: text, seconds: seconds), for: side)
                await releaseLoaded(option, inUse: inUse)
            } catch is CancellationError {
                stopped = true
                break
            } catch {
                if Task.isCancelled || current != generation {
                    stopped = true
                    break
                }
                setState(.failed(message: error.localizedDescription), for: side)
                await releaseLoaded(option, inUse: inUse)
                stopped = true
                break
            }
        }
        if !stopped, current == generation, !Task.isCancelled {
            if leftState.isDone, rightState.isDone {
                let aligned = await alignedTexts(left: leftState, right: rightState,
                                                 dictionaryNames: dictionaryNames)
                if current == generation, !Task.isCancelled {
                    alignment = aligned
                }
            }
        }
        let bothDone = leftState.isDone && rightState.isDone
        let wasStopped = stopped || (current != generation && !bothDone)
        await releaseRemainingLoaded(inUse: inUse)
        // A stopped run drops its clip. A finished run keeps it for the
        // player while the view stands, and the view drops it on closing.
        if wasStopped {
            performCleanupOnce()
        }
        await reloadInUse()
        isRunning = false
        task = nil
        onBecameIdle?()
    }

    /// Releases one model this run loaded, unless a job uses it. A model
    /// released here is not released again at the end of the run.
    private func releaseLoaded(_ option: BackendOption, inUse: Set<String>) async {
        guard !inUse.contains(option.model), !releasedModels.contains(option) else { return }
        releasedModels.append(option)
        await releaseModel(option)
    }

    /// Releases every model the run loaded that no job uses and no earlier
    /// step released, however the run ended.
    private func releaseRemainingLoaded(inUse: Set<String>) async {
        for option in loadedModels {
            await releaseLoaded(option, inUse: inUse)
        }
    }

    private func setState(_ state: ModelsCompareColumnState, for side: ModelsCompareSide) {
        switch side {
        case .left: leftState = state
        case .right: rightState = state
        }
    }

    /// Aligns the two finished texts off the main thread. The page stays
    /// responsive while the words line up.
    private func alignedTexts(left: ModelsCompareColumnState, right: ModelsCompareColumnState,
                              dictionaryNames: [String]) async -> ModelsCompareAlignment? {
        guard case .done(let leftText, _) = left, case .done(let rightText, _) = right else { return nil }
        return await Task.detached(priority: .userInitiated) {
            ModelsCompareDiff.align(left: leftText, right: rightText, dictionaryNames: dictionaryNames)
        }.value
    }

    /// Removes the temporary clip once per run. Repeating the call after
    /// the view closed, a cancel and a failure costs nothing.
    private func performCleanupOnce() {
        guard !cleanedUp, let clip = startedClip else { return }
        cleanedUp = true
        cleanupClip(clip)
    }
}

// MARK: - 3. CHOICE OWNER
/// The choice the comparison page stands on: one meeting, one minute of
/// it and the two models from its columns. Every change to the page goes
/// through one owner, so the newest choice always wins.
struct ModelsCompareChoice: Equatable {
    var meetingID: Int64?
    var minuteStart: TimeInterval
    var left: BackendOption?
    var right: BackendOption?
}

/// The clip of one meeting at one start, held as one value. A clip never
/// belongs to another meeting or another minute, because the three stand
/// or fall together.
struct ModelsCompareHeldClip: Equatable {
    let meetingID: Int64
    let start: TimeInterval
    let url: URL
    let seconds: Double
}

/// How making the clip for one choice ended. A ready clip from a scan
/// names the start the scan chose, which stands in place of the asked
/// start. A ready clip from a known minute keeps the asked start.
enum ModelsCompareClipOutcome {
    case ready(clip: ModelsCompareHeldClip, starts: [TimeInterval],
               duration: TimeInterval, scanned: Bool)
    case noSpeech
    case recordingGone
    case clipFailed
}

/// Owns the current choice and the one task that prepares its clip and
/// starts its run. A new choice cancels the task of the choice before it
/// and starts the next, and after every wait the task compares the choice
/// it serves with the current one before anything starts. Closing the
/// owner ends the task for good: nothing starts after it and a clip made
/// while closing is removed again, so no minute stays in the temporary
/// folder. Every step is handed in, so tests drive the owner with made
/// up steps and never touch a recording or a model.
@MainActor
final class ModelsCompareOwner: ObservableObject {
    typealias MakeClip = @MainActor (ModelsCompareChoice, ModelsCompareHeldClip?,
                                     [TimeInterval], TimeInterval) async -> ModelsCompareClipOutcome
    typealias StartRun = @MainActor (ModelsCompareChoice, URL) -> Bool
    typealias RetryRun = @MainActor (ModelsCompareSide, ModelsCompareChoice, URL) -> Bool
    typealias WaitIdle = @MainActor () async -> Void
    typealias ClearResults = @MainActor () -> Void
    typealias RemoveClip = @MainActor (URL) -> Void

    @Published private(set) var choice: ModelsCompareChoice
    @Published private(set) var heldClip: ModelsCompareHeldClip?
    @Published private(set) var minuteStarts: [TimeInterval] = []
    @Published private(set) var recordingDuration: TimeInterval = 0
    @Published private(set) var isPreparing = false
    @Published private(set) var missing: ModelsCompareMissing?
    private(set) var hasBegun = false

    private let makeClipStep: MakeClip
    private let startRunStep: StartRun
    private let retryRunStep: RetryRun
    private let waitIdleStep: WaitIdle
    private let clearResultsStep: ClearResults
    private let removeClipStep: RemoveClip

    private var task: Task<Void, Never>?
    private var generation = 0
    private var taskGeneration = 0
    private var preparingGeneration: Int?
    private var closed = false

    init(choice: ModelsCompareChoice,
         makeClip: @escaping MakeClip,
         startRun: @escaping StartRun,
         retryRun: @escaping RetryRun,
         waitIdle: @escaping WaitIdle,
         clearResults: @escaping ClearResults,
         removeClip: @escaping RemoveClip) {
        self.choice = choice
        self.makeClipStep = makeClip
        self.startRunStep = startRun
        self.retryRunStep = retryRun
        self.waitIdleStep = waitIdle
        self.clearResultsStep = clearResults
        self.removeClipStep = removeClip
    }

    /// Starts the first preparation, for the choice the owner was made
    /// with. A later call changes nothing.
    func begin() {
        guard !closed, !hasBegun else { return }
        hasBegun = true
        startFresh()
    }

    /// Takes a new choice at once. A held clip of another meeting or
    /// another minute falls with the choice and its file goes with it, so
    /// no minute stays in the temporary folder. The columns clear before
    /// any new pass runs, and the task of the choice before it ends.
    func choose(_ newChoice: ModelsCompareChoice) {
        guard !closed else { return }
        hasBegun = true
        let meetingChanged = newChoice.meetingID != choice.meetingID
        choice = newChoice
        missing = nil
        if let heldClip, heldClip.meetingID != newChoice.meetingID
            || heldClip.start != newChoice.minuteStart {
            removeClipStep(heldClip.url)
            self.heldClip = nil
        }
        if meetingChanged {
            minuteStarts = []
            recordingDuration = 0
        }
        clearResultsStep()
        startFresh()
    }

    /// Runs one failed pass of the current choice again, on the clip of
    /// that choice made again when the failed run removed its file.
    func retry(_ side: ModelsCompareSide) {
        guard !closed else { return }
        startTask { generation, snapshot in
            await self.waitIdleStep()
            guard self.isCurrent(generation, snapshot) else { return }
            await self.makeClipAndStart(generation, snapshot, retrySide: side)
        }
    }

    /// Ends the owner because the page closed. The task ends, the held
    /// clip goes and the run in flight is cancelled through the handed
    /// in step. Nothing starts after this call.
    func close() {
        guard !closed else { return }
        closed = true
        generation += 1
        preparingGeneration = nil
        isPreparing = false
        if let heldClip {
            removeClipStep(heldClip.url)
            self.heldClip = nil
        }
        task?.cancel()
        clearResultsStep()
    }

    /// Waits until the current task has ended every step and duty.
    func waitUntilIdle() async {
        while let running = task {
            await running.value
        }
    }

    private func startFresh() {
        startTask { generation, snapshot in
            await self.waitIdleStep()
            guard self.isCurrent(generation, snapshot) else { return }
            await self.makeClipAndStart(generation, snapshot, retrySide: nil)
        }
    }

    /// Starts the one task of a choice, ending the task of the choice
    /// before it. Only the task that owns the preparation may end the
    /// preparing state, so an older task finishing late leaves a newer
    /// preparation preparing.
    private func startTask(_ body: @escaping @MainActor (Int, ModelsCompareChoice) async -> Void) {
        task?.cancel()
        generation += 1
        let current = generation
        let snapshot = choice
        preparingGeneration = current
        isPreparing = true
        taskGeneration = current
        task = Task { [weak self] in
            guard let self else { return }
            await body(current, snapshot)
            self.finish(current)
        }
    }

    private func finish(_ current: Int) {
        if preparingGeneration == current {
            preparingGeneration = nil
            isPreparing = false
        }
        if taskGeneration == current {
            taskGeneration = 0
            task = nil
        }
    }

    private func isCurrent(_ current: Int, _ snapshot: ModelsCompareChoice) -> Bool {
        !closed && current == generation && choice == snapshot
    }

    /// Makes the clip of the choice and starts its run or its retry. A
    /// clip that arrives for a choice that is no longer current, or for
    /// another meeting or minute than the current choice holds, is
    /// removed and never starts a run.
    private func makeClipAndStart(_ current: Int, _ snapshot: ModelsCompareChoice,
                                  retrySide: ModelsCompareSide?) async {
        guard snapshot.meetingID != nil, let left = snapshot.left,
              let right = snapshot.right, left != right else { return }
        let outcome = await makeClipStep(snapshot, heldClip, minuteStarts, recordingDuration)
        guard isCurrent(current, snapshot) else {
            if case .ready(let clip, _, _, _) = outcome {
                removeClipStep(clip.url)
            }
            return
        }
        switch outcome {
        case .ready(let clip, let starts, let duration, let scanned):
            guard clip.meetingID == snapshot.meetingID,
                  scanned || clip.start == snapshot.minuteStart else {
                removeClipStep(clip.url)
                return
            }
            heldClip = clip
            minuteStarts = starts
            recordingDuration = duration
            if scanned { choice.minuteStart = clip.start }
            missing = nil
            let started = retrySide.map { retryRunStep($0, choice, clip.url) }
                ?? startRunStep(choice, clip.url)
            if !started, retrySide == nil { missing = .busy }
        case .noSpeech:
            missing = .noSpeech
            heldClip = nil
            minuteStarts = []
            recordingDuration = 0
        case .recordingGone:
            missing = .recordingGone
            heldClip = nil
            minuteStarts = []
        case .clipFailed:
            missing = .clipFailed
            heldClip = nil
        }
    }
}
