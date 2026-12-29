// ───────────────────────────────────────────────────────────────
// MODULE: Models Compare View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. OFFERED MODELS
/// One downloaded model of this Mac that can write a meeting transcript.
/// Hosted models never stand here, because a comparison runs on this Mac.
struct ModelsCompareModel: Identifiable, Equatable {
    let option: BackendOption
    let name: String
    let maker: String?

    var id: String { "\(option.backend):\(option.model)" }

    /// The choices of the compare columns from the rows of the Meetings
    /// job: downloaded local models that write a final transcript.
    static func offered(from rows: [ModelsJobRow]) -> [ModelsCompareModel] {
        rows.compactMap { row in
            guard case .entry(let entry) = row, let option = entry.option else { return nil }
            if case .hosted = entry.kind { return nil }
            guard option.supportsMeetingTranscription else { return nil }
            guard entry.status.isDownloaded || option.isSystemManaged else { return nil }
            return ModelsCompareModel(option: option, name: entry.title, maker: entry.maker)
        }
    }
}

/// One meeting with a saved recording that the player title can choose.
struct ModelsCompareMeetingOption: Identifiable, Equatable {
    let id: Int64
    let title: String
    let dateText: String
}

/// What is missing for a comparison. The page names the case instead of
/// starting a run that cannot finish.
enum ModelsCompareMissing: Equatable {
    case noRecording
    case oneModel
    case noSpeech
    case busy
    case recordingGone
    case clipFailed

    var message: String {
        switch self {
        case .noRecording:
            return ModelsCopy.Compare.noRecording
        case .oneModel:
            return ModelsCopy.Compare.oneModel
        case .noSpeech:
            return ModelsCopy.Compare.noSpeech
        case .busy:
            return ModelsCopy.Compare.busy
        case .recordingGone:
            return ModelsCopy.Compare.recordingGone
        case .clipFailed:
            return ModelsCopy.Compare.clipFailed
        }
    }
}

// MARK: - 2. PREVIEW
/// A state the screenshot reference draws the comparison in. The running
/// app never sets one, so a picture loads no model and plays no sound.
struct ModelsCompareRenderPreview: Equatable {
    var meetings: [ModelsCompareMeetingOption] = []
    var selectedMeetingIndex = 0
    var offered: [ModelsCompareModel] = []
    var leftModelID: String = ""
    var rightModelID: String = ""
    var inUseModelID: String? = nil
    var leftState: ModelsCompareColumnState = .waiting
    var rightState: ModelsCompareColumnState = .waiting
    var missing: ModelsCompareMissing? = nil
    var minuteStart: TimeInterval = 240
    var clipSeconds: Double = 60
    var isPlaying = false
    var fraction: Double = 0
    var peaks: [UInt8] = []
    var dictionaryNames: [String] = []
}

// MARK: - 3. KEYS
/// What a key press does on the comparison page.
enum ModelsCompareKeyAction: Equatable {
    case exit
    case togglePlayback
    case seek(Double)
}

/// The keys of the comparison page: Escape goes back and stops the run,
/// Space plays or pauses, and the side arrows move inside the minute.
enum ModelsCompareKeys {
    /// How far one arrow press moves inside the minute.
    static let seekSeconds: Double = 5

    static func action(for command: TranscriberListCommand) -> ModelsCompareKeyAction? {
        switch command {
        case .escape:
            return .exit
        case .shortcut(let shortcut) where shortcut == TranscriberShortcut(" "):
            return .togglePlayback
        case .shortcut(let shortcut) where shortcut == TranscriberShortcut.leftArrow:
            return .seek(-seekSeconds)
        case .shortcut(let shortcut) where shortcut == TranscriberShortcut.rightArrow:
            return .seek(seekSeconds)
        default:
            return nil
        }
    }
}

// MARK: - 4. PAGE
/// The comparison of two models on one minute of a saved recording. The
/// player plays the minute, both columns read as the models wrote it with
/// the differing words marked, and Use hands one model to Meetings. The
/// texts stay in memory: closing the view drops the clip and the run.
struct ModelsCompareView: View {
    let appState: AppState
    let controller: TranscriberController
    private let offeredModels: [ModelsCompareModel]
    private let standingInUse: ModelsCompareModel?
    private let onUseModel: (BackendOption) -> Void
    private let onExit: () -> Void
    private let preview: ModelsCompareRenderPreview?

    @StateObject private var runner: ModelsCompareRunner
    @StateObject private var owner: ModelsCompareOwner
    @State private var clipStore: ModelsCompareClipStore
    @StateObject private var playback = MeetingPlaybackModel()
    @Environment(\.settingsKeyOwner) private var keyOwner
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var selectedLeftID: String
    @State private var selectedRightID: String
    @State private var peaks: [UInt8] = []
    @State private var previewPlaying = false
    @State private var previewFraction: Double = 0

    private let timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect()

    init(appState: AppState, controller: TranscriberController,
         offered: [ModelsCompareModel], inUse: ModelsCompareModel?,
         onUseModel: @escaping (BackendOption) -> Void, onExit: @escaping () -> Void,
         preview: ModelsCompareRenderPreview? = nil) {
        self.appState = appState
        self.controller = controller
        self.offeredModels = offered
        self.standingInUse = inUse
        self.onUseModel = onUseModel
        self.onExit = onExit
        self.preview = preview
        let store = ModelsCompareClipStore()
        _clipStore = State(initialValue: store)
        let madeRunner = Self.makeRunner(controller: controller, clipStore: store)
        _runner = StateObject(wrappedValue: madeRunner)
        let visible = preview?.offered ?? offered
        let inUseID = preview?.inUseModelID ?? inUse?.id
        let leftDefault = visible.first(where: { $0.id == inUseID }) ?? visible.first
        let rightDefault = visible.first(where: { $0.id != leftDefault?.id }) ?? visible.last
        let leftID = preview?.leftModelID.isEmpty == false
            ? preview!.leftModelID : (leftDefault?.id ?? "")
        let rightID = preview?.rightModelID.isEmpty == false
            ? preview!.rightModelID : (rightDefault?.id ?? "")
        _selectedLeftID = State(initialValue: leftID)
        _selectedRightID = State(initialValue: rightID)
        _previewPlaying = State(initialValue: preview?.isPlaying ?? false)
        _previewFraction = State(initialValue: preview?.fraction ?? 0)
        let firstMeetingID = preview == nil
            ? appState.meetingRows.first(where: { $0.savedRecordingPath?.isEmpty == false })?.id
            : nil
        let initialChoice = ModelsCompareChoice(
            meetingID: firstMeetingID, minuteStart: 0,
            left: visible.first(where: { $0.id == leftID })?.option ?? leftDefault?.option,
            right: visible.first(where: { $0.id == rightID })?.option ?? rightDefault?.option)
        _owner = StateObject(wrappedValue: Self.makeOwner(
            appState: appState, controller: controller, runner: madeRunner,
            clipStore: store, standingInUse: inUse, choice: initialChoice))
    }

    /// The owner of the current choice. Making the clip holds the meeting
    /// from the handed in choice until the clip stands written, and runs
    /// the scan and the write off the main actor.
    private static func makeOwner(appState: AppState, controller: TranscriberController,
                                  runner: ModelsCompareRunner,
                                  clipStore: ModelsCompareClipStore,
                                  standingInUse: ModelsCompareModel?,
                                  choice: ModelsCompareChoice) -> ModelsCompareOwner {
        ModelsCompareOwner(
            choice: choice,
            makeClip: { choice, held, starts, duration in
                guard let meetingID = choice.meetingID,
                      let row = appState.meetingRows.first(where: { $0.id == meetingID }),
                      let path = row.savedRecordingPath, !path.isEmpty else {
                    return .recordingGone
                }
                let source = URL(fileURLWithPath: path)
                let store = clipStore
                let existing = held.flatMap { candidate in
                    candidate.meetingID == meetingID && candidate.start == choice.minuteStart
                        ? candidate.url : nil
                }
                let minuteStart = choice.minuteStart
                return await withRecordingHold(controller: controller, meetingID: meetingID) {
                    await Task.detached(priority: .userInitiated) {
                        clipForChoice(source: source, meetingID: meetingID,
                                      minuteStart: minuteStart, existing: existing,
                                      starts: starts, duration: duration, store: store)
                    }.value
                }
            },
            startRun: { choice, clip in
                guard let left = choice.left, let right = choice.right, left != right,
                      controller.canStartModelsCompare() else { return false }
                runner.start(left: left, right: right, clip: clip,
                             inUseModelIDs: liveInUseModelIDs(appState: appState,
                                                              standingInUse: standingInUse),
                             dictionaryNames: MeetingVocabulary.hintTerms(
                                 from: appState.config.customWords))
                return runner.isRunning
            },
            retryRun: { side, _, clip in
                guard controller.canStartModelsCompare() else { return false }
                runner.retry(side, clip: clip)
                return runner.isRunning
            },
            waitIdle: { await runner.waitUntilIdle() },
            clearResults: { runner.clearResults() },
            removeClip: { clipStore.removeClip($0) })
    }

    /// The models a job uses, which a comparison keeps loaded.
    private static func liveInUseModelIDs(appState: AppState,
                                          standingInUse: ModelsCompareModel?) -> Set<String> {
        var ids: Set<String> = []
        if let standingInUse { ids.insert(standingInUse.option.model) }
        let snapshot = ModelsJobSnapshot.from(config: appState.config)
        if let resolved = MeetingFinalModel(id: snapshot.meetingsModelID),
           case .local(let option) = resolved {
            ids.insert(option.model)
        }
        if let liveFinal = snapshot.liveFinalModel, case .local(let option) = liveFinal {
            ids.insert(option.model)
        }
        if let dictation = BackendOption.resolve(backend: appState.config.sttBackend,
                                                 model: appState.config.sttModel) {
            ids.insert(dictation.model)
        }
        return ids
    }

    /// The production runner of the app. Preparation loads a model untimed,
    /// the pass transcribes the clip with no meeting count and no stored
    /// speed, and the dictionary of the config applies to the text.
    private static func makeRunner(controller: TranscriberController,
                                   clipStore: ModelsCompareClipStore) -> ModelsCompareRunner {
        ModelsCompareRunner(
            prepare: { option in
                try await controller.transcriptionCoordinator.preloadRequired(
                    backend: option, includeMeetingHelpers: false)
            },
            transcribe: { option, clip in
                let config = controller.config
                await controller.transcriptionCoordinator.setMeetingVocabularyTerms(
                    MeetingVocabulary.hintTerms(from: config.customWords))
                return try await controller.transcriptionCoordinator.transcribeRecordedAudio(
                    at: clip, backend: option,
                    cohereLanguage: config.resolvedCohereLanguage,
                    bodhanLanguage: config.resolvedBodhanLanguage,
                    bodhanOutputMode: config.resolvedBodhanOutputMode,
                    whisperLanguage: config.resolvedWhisperLanguage,
                    qwen3AsrLanguage: config.resolvedQwen3AsrLanguage,
                    parakeetLanguage: config.resolvedParakeetLanguage,
                    appleSpeechLanguage: config.resolvedAppleSpeechLanguage,
                    countsAsMeetingTranscription: false,
                    recordsSpeed: false).text
            },
            release: { option in
                await controller.transcriptionCoordinator.unloadTranscriber(for: option)
            },
            reloadInUse: {
                try? await controller.transcriptionCoordinator.preloadRequired(
                    backend: controller.selectedMeetingTranscriptionBackend,
                    includeMeetingHelpers: false)
                try? await controller.transcriptionCoordinator.preloadRequired(
                    backend: controller.selectedBackend, includeMeetingHelpers: false)
            },
            applyDictionary: { text in
                await MeetingVocabulary.applyOffMain(
                    to: text, customWords: controller.config.customWords).text
            },
            cleanup: { clip in clipStore.removeClip(clip) },
            isBusy: { !controller.canStartModelsCompare() }
        )
    }

    var body: some View {
        content
            .background(TranscriberTheme.backgroundBase)
            .settingsSectionBar(sectionBar)
            .settingsSectionActions(sectionActions)
            .transcriberKeyMonitor(isActive: preview != nil || keyOwner == .section,
                                   takesSideArrows: true) { command, _ in
                handleKey(command)
            }
            .onReceive(timer) { _ in
                guard preview == nil else { return }
                playback.tick()
            }
            .onAppear {
                guard preview == nil else { return }
                controller.registerModelsCompare(runner: runner, playback: playback)
                if owner.choice.meetingID == nil, let first = selectedMeeting {
                    owner.choose(ModelsCompareChoice(
                        meetingID: first.id, minuteStart: owner.choice.minuteStart,
                        left: owner.choice.left, right: owner.choice.right))
                } else {
                    owner.begin()
                }
            }
            .onDisappear {
                guard preview == nil else { return }
                owner.close()
                playback.unload()
                clipStore.cleanup()
                controller.modelsCompareViewDisappeared(runner: runner, playback: playback)
            }
            .onChange(of: owner.heldClip) { _, held in
                guard preview == nil else { return }
                guard let held else {
                    peaks = []
                    return
                }
                loadPlayback(clip: held.url)
                peaks = []
                Task { await loadPeaks(clip: held.url) }
            }
            .onChange(of: meetings.map(\.id)) { _, _ in
                guard preview == nil, owner.choice.meetingID == nil,
                      let first = meetings.first else { return }
                owner.choose(ModelsCompareChoice(
                    meetingID: first.id, minuteStart: owner.choice.minuteStart,
                    left: owner.choice.left, right: owner.choice.right))
            }
    }

    private var sectionBar: SettingsSectionBar {
        SettingsSectionBar(
            title: ModelsCopy.models, count: nil,
            primary: SettingsSectionBar.Button(label: ModelsCopy.Compare.backToModels, shortcut: .escape),
            secondary: nil, toast: nil, perform: { command in
                if command == .primary { exit() }
            })
    }

    private var sectionActions: [TranscriberActionSection] {
        [TranscriberActionSection(id: "compare", title: ModelsCopy.Compare.sectionTitle, actions: [
            TranscriberAction(id: "compare.back", title: ModelsCopy.Compare.backToModels, symbol: "chevron.left",
                              shortcut: .escape) { exit() },
            TranscriberAction(id: "compare.other-minute", title: ModelsCopy.Compare.otherMinute, symbol: "waveform",
                              isEnabled: canOtherMinute) {
                otherMinute()
            },
        ])]
    }


    private var meetings: [ModelsCompareMeetingOption] {
        if let preview { return preview.meetings }
        return appState.meetingRows
            .filter { $0.savedRecordingPath?.isEmpty == false }
            .map { row in
                let dateText = MeetingBrowserLogic.parseDate(row.startTime)
                    .map { TranscriberDateFormatting.listDate($0) } ?? row.startTime
                return ModelsCompareMeetingOption(id: row.id, title: row.title, dateText: dateText)
            }
    }

    private var offered: [ModelsCompareModel] { preview?.offered ?? offeredModels }

    private var selectedMeeting: ModelsCompareMeetingOption? {
        if let preview {
            let index = min(max(preview.selectedMeetingIndex, 0), max(preview.meetings.count - 1, 0))
            return preview.meetings.indices.contains(index) ? preview.meetings[index] : nil
        }
        return meetings.first(where: { $0.id == owner.choice.meetingID }) ?? meetings.first
    }

    private var leftModel: ModelsCompareModel? {
        offered.first(where: { $0.id == selectedLeftID }) ?? offered.first
    }

    private var rightModel: ModelsCompareModel? {
        offered.first(where: { $0.id == selectedRightID })
            ?? offered.first(where: { $0.id != leftModel?.id })
    }

    private var inUseModel: ModelsCompareModel? {
        if let preview {
            return offered.first(where: { $0.id == preview.inUseModelID }) ?? standingInUse
        }
        if let standingInUse, offered.contains(standingInUse) { return standingInUse }
        return offered.first(where: { $0.id == standingInUse?.id })
    }

    private var missing: ModelsCompareMissing? {
        if let preview { return preview.missing }
        if let ownerMissing = owner.missing { return ownerMissing }
        if meetings.isEmpty { return .noRecording }
        if offered.count < 2 { return .oneModel }
        return nil
    }

    /// The missing cases that take the whole page. A busy transcription, a
    /// recording that went away and a minute that could not be read stand
    /// in place over the player and columns, so the page keeps its way on.
    private var pageMissing: ModelsCompareMissing? {
        guard let missing, missing != .busy, missing != .recordingGone,
              missing != .clipFailed else { return nil }
        return missing
    }

    private var noticeMissing: ModelsCompareMissing? {
        guard let missing, missing == .busy || missing == .recordingGone || missing == .clipFailed else { return nil }
        return missing
    }

    private var leftColumnState: ModelsCompareColumnState {
        preview?.leftState ?? runner.leftState
    }

    private var rightColumnState: ModelsCompareColumnState {
        preview?.rightState ?? runner.rightState
    }

    private var dictionaryNames: [String] {
        preview?.dictionaryNames ?? MeetingVocabulary.hintTerms(from: appState.config.customWords)
    }

    private var alignment: ModelsCompareAlignment? {
        if let preview {
            guard case .done(let leftText, _) = preview.leftState,
                  case .done(let rightText, _) = preview.rightState else { return nil }
            return ModelsCompareDiff.align(left: leftText, right: rightText,
                                           dictionaryNames: dictionaryNames)
        }
        return runner.alignment
    }

    private var shownMinuteStart: TimeInterval {
        preview?.minuteStart ?? owner.heldClip?.start ?? owner.choice.minuteStart
    }

    private var shownClipSeconds: Double {
        preview?.clipSeconds ?? owner.heldClip?.seconds ?? ModelsCompareMinutes.minuteSeconds
    }

    private var subtitle: String {
        let label = ModelsCompareMinutes.label(start: shownMinuteStart, clipSeconds: shownClipSeconds)
        guard let meeting = selectedMeeting else { return label }
        return "\(meeting.dateText) · \(label)"
    }

    private var isPlayingShown: Bool { preview != nil ? previewPlaying : playback.isPlaying }
    private var fractionShown: Double {
        if preview != nil { return previewFraction }
        let duration = playback.duration
        guard duration > 0 else { return 0 }
        return min(max(playback.currentTime / duration, 0), 1)
    }

    private var peaksShown: [UInt8] { preview?.peaks ?? peaks }

    private var canOtherMinute: Bool {
        guard pageMissing == nil, missing != .busy, !runner.isRunning,
              !owner.isPreparing else { return false }
        if preview != nil { return true }
        return owner.minuteStarts.count > 1
    }

    private var snapshot: ModelsJobSnapshot { ModelsJobSnapshot.from(config: appState.config) }

    private var meetingsBlockedByLive: Bool {
        ModelsJobsLogic.meetingsBlockedByLiveCaptions(snapshot)
    }

    private var effectLine: String? {
        guard pageMissing == nil, let right = rightModel else { return nil }
        return ModelsJobsLogic.effectLine(job: .meetings, candidateModelID: right.option.model,
                                          candidateName: right.name, snapshot: snapshot)
    }


    private var content: some View {
        GeometryReader { proxy in
            let stacks = ModelsCompareMetrics.stacks(contentWidth: proxy.size.width)
            ScrollView {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    header
                    if let pageMissing {
                        missingCard(pageMissing)
                    } else {
                        if let noticeMissing {
                            noticeRow(noticeMissing)
                        }
                        playerCard(stacks: stacks)
                        columns(stacks: stacks)
                        if let effectLine {
                            Text(effectLine)
                                .font(TranscriberTheme.caption())
                                .foregroundStyle(TranscriberTheme.textRow)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .padding(TranscriberTheme.spacing16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(maxWidth: rem(TranscriberPageGrid.wideColumn))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    /// Whether both passes have finished. The right hand words take the
    /// past tense only then, because before that nothing has run yet.
    private var bothDone: Bool {
        leftColumnState.isDone && rightColumnState.isDone
    }

    private var ranOnThisMacText: String {
        bothDone ? ModelsCopy.Compare.bothRan : ModelsCopy.Compare.bothRun
    }

    /// The fact stands at the right of the way back, or under it where one line has no room for both.
    private var header: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: TranscriberTheme.spacing8) {
                crumbs
                Spacer(minLength: TranscriberTheme.spacing12)
                ranOnThisMacFact
            }
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                crumbs
                ranOnThisMacFact
            }
        }
    }

    private var crumbs: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Button { exit() } label: {
                HStack(spacing: TranscriberTheme.spacing4) {
                    TranscriberIcon(.caretLeft, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.textRow)
                        .accessibilityHidden(true)
                    Text(ModelsCopy.models)
                        .font(TranscriberTheme.calloutMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.transcriber(.quiet))
            .fixedSize()
            .accessibilityLabel(ModelsCopy.Compare.modelsBackLabel)
            .accessibilityIdentifier("models.compare.back")
            TranscriberIcon(.caretRight, size: TranscriberTheme.glyphSmall)
                .foregroundStyle(TranscriberTheme.textRow)
                .accessibilityHidden(true)
            Text(ModelsCopy.Compare.heading)
                .font(TranscriberTheme.paneTitle())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(ModelsCopy.Compare.heading, lines: 2)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("Compare for meetings. \(ranOnThisMacText)")
        }
    }

    private var ranOnThisMacFact: some View {
        Text(ranOnThisMacText)
            .font(TranscriberTheme.caption())
            .foregroundStyle(TranscriberTheme.textTertiary)
            .transcriberCut(ranOnThisMacText)
            .accessibilityHidden(true)
    }

    private func missingCard(_ missing: ModelsCompareMissing) -> some View {
        TranscriberCard(style: .inset, inset: TranscriberTheme.spacing16) {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                Text(missing.message)
                    .font(TranscriberTheme.body())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
                Button { exit() } label: { TranscriberButtonLabel(ModelsCopy.Compare.backToModels) }
                    .buttonStyle(.transcriber(.secondary, size: .regular))
                    .accessibilityIdentifier("models.compare.missing.back")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// A case that stands over the player and columns without taking them
    /// away. Try again asks again, so the page moves on when the other
    /// transcription has finished.
    private func noticeRow(_ missing: ModelsCompareMissing) -> some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            Text(missing.message)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: TranscriberTheme.spacing12)
            Button {
                tryNoticeAgain()
            } label: {
                TranscriberButtonLabel(ModelsCopy.tryAgain)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .accessibilityIdentifier("models.compare.notice.retry")
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }


    private func playerCard(stacks: Bool) -> some View {
        TranscriberCard(style: .inset, inset: TranscriberTheme.spacing16) {
            Group {
                if stacks { stackedPlayer } else { rowPlayer }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel("Player, \(selectedMeeting?.title ?? ""), \(subtitle)")
        }
    }

    private var rowPlayer: some View {
        HStack(spacing: TranscriberTheme.spacing12) {
            playButton
            titleBlock(menuWidth: rem(ModelsCompareMetrics.titleWidth))
                .layoutPriority(1)
            waveform
            otherMinuteButton
        }
    }

    private var stackedPlayer: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
            HStack(spacing: TranscriberTheme.spacing12) {
                playButton
                titleBlock(menuWidth: .infinity)
            }
            waveform
            HStack {
                Spacer(minLength: 0)
                otherMinuteButton
            }
        }
    }

    private var playButton: some View {
        Button { togglePlayback() } label: {
            TranscriberIcon(isPlayingShown ? .pause : .play,
                            size: TranscriberTheme.glyphSmall)
        }
        .buttonStyle(.transcriberIcon(size: .regular, tone: .secondary))
        .disabled(pageMissing != nil || (preview == nil && owner.heldClip == nil))
        .transcriberHelp(isPlayingShown ? ModelsCopy.pause : ModelsCopy.Compare.play)
        .accessibilityLabel(isPlayingShown ? ModelsCopy.pause : ModelsCopy.Compare.play)
        .accessibilityValue(subtitle)
        .accessibilityIdentifier("models.compare.play")
    }

    /// The date and minute always read whole, on a second line where the card is too narrow,
    /// and the waveform takes what is left.
    private func titleBlock(menuWidth: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            meetingMenu
                .frame(maxWidth: menuWidth, alignment: .leading)
            Text(subtitle)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .fixedSize(horizontal: false, vertical: true)
            if let words = progressWords {
                Text(words)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .transcriberCut(words)
            }
        }
    }

    /// With Reduce Motion the playhead stays still and the progress stands
    /// in words under the title instead.
    private var progressWords: String? {
        guard reduceMotion else { return nil }
        let current = preview != nil
            ? previewFraction * shownClipSeconds
            : playback.currentTime
        guard shownClipSeconds > 0 else { return nil }
        return "\(Int(current.rounded())) of \(Int(shownClipSeconds.rounded())) seconds"
    }

    private var meetingMenu: some View {
        let sections = [TranscriberActionSection(id: "compare-meetings", actions:
            meetings.map { meeting in
                TranscriberAction(id: "meeting-\(meeting.id)", title: meeting.title,
                                  symbol: "rectangle.on.rectangle",
                                  isChosen: meeting.id == selectedMeeting?.id,
                                  subtitle: meeting.dateText,
                                  mark: meeting.id == selectedMeeting?.id ? .on : .off) {
                    selectMeeting(meeting.id)
                }
            }, kind: .radio)]
        return TranscriberMenuTrigger(
            itemID: "models.compare.meeting",
            title: "Meeting, \(selectedMeeting?.title ?? "")",
            sections: sections, keepsSectionTitles: false,
            placeholder: ModelsCopy.Compare.searchMeetingsPlaceholder, variant: .list) {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(selectedMeeting?.title ?? ModelsCopy.Compare.noMeeting)
                    .font(TranscriberTheme.bodyMedium())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(selectedMeeting?.title ?? ModelsCopy.Compare.noMeeting)
                TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityIdentifier("models.compare.meeting")
    }

    private var waveform: some View {
        RecordingWaveformView(peaks: peaksShown,
                              progress: CGFloat(reduceMotion ? 0 : fractionShown),
                              duration: shownClipSeconds) { fraction in
            seek(toFraction: fraction)
        }
        .frame(height: rem(ModelsCompareMetrics.waveHeight))
        .disabled(pageMissing != nil || (preview == nil && owner.heldClip == nil))
        .accessibilityLabel("Minute waveform, \(subtitle)")
    }

    private var otherMinuteButton: some View {
        Button {
            otherMinute()
        } label: {
            TranscriberButtonLabel(ModelsCopy.Compare.otherMinute)
        }
        .buttonStyle(.transcriber(.secondary, size: .regular))
        .disabled(!canOtherMinute)
        .accessibilityIdentifier("models.compare.other-minute")
    }


    private func columns(stacks: Bool) -> some View {
        Group {
            if stacks {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    column(.left)
                    column(.right)
                }
            } else {
                HStack(spacing: TranscriberTheme.spacing12) {
                    column(.left)
                    column(.right)
                }
            }
        }
    }

    /// The hairline that rules the sample text off from the maker line
    /// above and the evidence below.
    private func sampleDivider(top: CGFloat, bottom: CGFloat) -> some View {
        Rectangle()
            .fill(TranscriberTheme.listHairline)
            .frame(height: 1)
            .accessibilityHidden(true)
            .padding(.top, top)
            .padding(.bottom, bottom)
    }

    private func model(for side: ModelsCompareSide) -> ModelsCompareModel? {
        side == .left ? leftModel : rightModel
    }

    private func column(_ side: ModelsCompareSide) -> some View {
        let model = model(for: side)
        let state = side == .left ? leftColumnState : rightColumnState
        let isInUse = model != nil && model?.id == inUseModel?.id
        return TranscriberCard(style: .inset, inset: TranscriberTheme.spacing16) {
            VStack(alignment: .leading, spacing: 0) {
                if let model {
                    columnHeader(model, side: side, isInUse: isInUse)
                    sampleDivider(top: TranscriberTheme.spacing12, bottom: TranscriberTheme.spacing12)
                    columnBody(side: side, model: model, state: state)
                    if alignment != nil {
                        sampleDivider(top: TranscriberTheme.spacing16, bottom: TranscriberTheme.spacing12)
                    }
                    Spacer(minLength: TranscriberTheme.spacing12)
                    if showsEvidence(state) {
                        evidenceLine(side: side, model: model, state: state)
                    }
                    if alignment != nil {
                        columnButton(side: side, model: model, isInUse: isInUse)
                            .padding(.top, TranscriberTheme.spacing12)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
        .frame(maxHeight: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(columnAccessibilityLabel(side: side, model: model, state: state))
    }

    private func columnHeader(_ model: ModelsCompareModel, side: ModelsCompareSide,
                              isInUse: Bool) -> some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
            HStack(spacing: TranscriberTheme.spacing8) {
                modelMenu(model, side: side)
                Spacer(minLength: TranscriberTheme.spacing8)
                if isInUse {
                    Text(ModelsCopy.Compare.inUseForMeetings)
                        .font(TranscriberTheme.caption())
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(ModelsCopy.Compare.inUseForMeetings)
                }
            }
            if let maker = model.maker, !maker.isEmpty {
                Text(maker)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(maker)
            }
        }
    }

    private func modelMenu(_ model: ModelsCompareModel, side: ModelsCompareSide) -> some View {
        let otherID = side == .left ? rightModel?.id : leftModel?.id
        let sections = [TranscriberActionSection(id: "compare-models-\(side == .left ? "left" : "right")",
                                                 actions:
            offered.filter { $0.id != otherID }.map { candidate in
                TranscriberAction(id: "model-\(candidate.id)", title: candidate.name,
                                  symbol: "waveform",
                                  isChosen: candidate.id == model.id,
                                  subtitle: candidate.maker,
                                  mark: candidate.id == model.id ? .on : .off) {
                    selectModel(candidate.id, side: side)
                }
            }, kind: .radio)]
        let sideName = side == .left ? "left" : "right"
        return TranscriberMenuTrigger(itemID: "models.compare.model.\(sideName)",
                                      title: "\(model.name), \(sideName) model",
                                      sections: sections, keepsSectionTitles: false,
                                      placeholder: ModelsCopy.searchModelsPlaceholder, variant: .list) {
            HStack(spacing: TranscriberTheme.spacing4) {
                Text(model.name)
                    .font(TranscriberTheme.paneTitle())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .transcriberCut(model.name)
                TranscriberTriggerCaret(size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textRow)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityIdentifier("models.compare.model.\(sideName)")
    }

    @ViewBuilder
    private func columnBody(side: ModelsCompareSide, model: ModelsCompareModel,
                            state: ModelsCompareColumnState) -> some View {
        switch state {
        case .waiting:
            Text(owner.isPreparing || preview == nil && !runner.isRunning && owner.heldClip != nil
                 ? ModelsCopy.Compare.waitingForThisMinute : ModelsCopy.Compare.waiting)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .frame(minHeight: rem(ModelsCompareMetrics.waveHeight))
        case .stopped:
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                Text(ModelsCopy.Compare.comparisonStopped)
                    .font(TranscriberTheme.body())
                    .foregroundStyle(TranscriberTheme.textRow)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    runAgain()
                } label: {
                    TranscriberButtonLabel(ModelsCopy.Compare.runAgain)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .accessibilityIdentifier("models.compare.run-again.\(side == .left ? "left" : "right")")
            }
        case .running:
            HStack(spacing: TranscriberTheme.spacing8) {
                ProgressView()
                    .controlSize(.small)
                Text(ModelsCopy.Compare.transcribingThisMinute)
                    .font(TranscriberTheme.body())
                    .foregroundStyle(TranscriberTheme.textRow)
            }
            .frame(minHeight: rem(ModelsCompareMetrics.waveHeight))
        case .done:
            if let alignment {
                let runs = side == .left ? alignment.leftRuns : alignment.rightRuns
                VStack(alignment: .leading, spacing: rem(ModelsCompareMetrics.paragraphSpacing)) {
                    ForEach(Array(paragraphRuns(runs).enumerated()), id: \.offset) { _, paragraph in
                        Text(attributed(paragraph))
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .lineSpacing(rem(ModelsCompareMetrics.textLineSpacing))
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: rem(ModelsCompareMetrics.paragraphSpacing)) {
                    ForEach(Array(doneText(state).components(separatedBy: "\n\n").enumerated()), id: \.offset) { _, paragraph in
                        Text(paragraph)
                            .font(TranscriberTheme.callout())
                            .foregroundStyle(TranscriberTheme.textPrimary)
                            .lineSpacing(rem(ModelsCompareMetrics.textLineSpacing))
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }
        case .failed(let message):
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                Text(message.isEmpty ? ModelsCopy.Compare.couldNotTranscribe : message)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.destructiveText)
                    .fixedSize(horizontal: false, vertical: true)
                Button {
                    retry(side)
                } label: {
                    TranscriberButtonLabel(ModelsCopy.tryAgain)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .accessibilityIdentifier("models.compare.retry.\(side == .left ? "left" : "right")")
            }
        }
    }

    /// Splits the runs at the blank lines between paragraphs, so each
    /// paragraph stands under the next with the drawn gap between them
    /// instead of a whole empty line.
    private func paragraphRuns(_ runs: [ModelsCompareRun]) -> [[ModelsCompareRun]] {
        var paragraphs: [[ModelsCompareRun]] = [[]]
        for run in runs {
            guard !run.isDiffering else {
                paragraphs[paragraphs.count - 1].append(run)
                continue
            }
            let segments = run.text.components(separatedBy: "\n\n")
            for (index, segment) in segments.enumerated() {
                if index > 0 { paragraphs.append([]) }
                if !segment.isEmpty {
                    paragraphs[paragraphs.count - 1].append(ModelsCompareRun(segment))
                }
            }
        }
        return paragraphs.filter { !$0.isEmpty }
    }

    private func doneText(_ state: ModelsCompareColumnState) -> String {
        if case .done(let text, _) = state { return text }
        return ""
    }

    /// The seconds and the count stand only when both texts stand beside
    /// each other, because a difference needs the other column to exist.
    private func showsEvidence(_ state: ModelsCompareColumnState) -> Bool {
        if case .done = state { return alignment != nil }
        return false
    }

    private func evidenceLine(side: ModelsCompareSide, model: ModelsCompareModel,
                              state: ModelsCompareColumnState) -> some View {
        let seconds: Double
        if case .done(_, let value) = state { seconds = value } else { seconds = 0 }
        let count = differenceCount(side: side)
        let dictionaryCount = dictionaryCount(side: side)
        return VStack(alignment: .trailing, spacing: TranscriberTheme.spacing2) {
            HStack(spacing: TranscriberTheme.spacing6) {
                TranscriberIcon(.clock, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .accessibilityHidden(true)
                Text("\(secondsText(seconds)) for this minute")
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut("\(secondsText(seconds)) for this minute")
                Spacer(minLength: TranscriberTheme.spacing8)
                Text(evidenceText(count: count))
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(evidenceText(count: count))
            }
            // The line stands in both columns whether a dictionary name
            // differs or not, so the seconds and buttons keep one line.
            Text(dictionaryText(count: max(dictionaryCount, 1)))
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .opacity(dictionaryCount > 0 ? 1 : 0)
                .accessibilityHidden(dictionaryCount == 0)
        }
        .frame(maxWidth: .infinity, alignment: .trailing)
    }

    private func differenceCount(side: ModelsCompareSide) -> Int {
        guard let alignment else { return 0 }
        return side == .left ? alignment.leftDifferenceCount : alignment.rightDifferenceCount
    }

    private func dictionaryCount(side: ModelsCompareSide) -> Int {
        guard let alignment else { return 0 }
        return side == .left ? alignment.leftDictionaryNameCount : alignment.rightDictionaryNameCount
    }

    /// The differing words of one column in words.
    private func evidenceText(count: Int) -> String {
        count == 1 ? ModelsCopy.Compare.oneDifferingWord : "\(count) differing words"
    }

    /// The dictionary names among the differing words, named as dictionary
    /// names and never judged.
    private func dictionaryText(count: Int) -> String {
        count == 1
            ? ModelsCopy.Compare.oneDictionaryNameDiffers
            : "\(count) names from your dictionary differ"
    }

    private func secondsText(_ seconds: Double) -> String {
        let value = seconds.formatted(.number.precision(.fractionLength(0...1)))
        return value == "1" ? ModelsCopy.Compare.oneSecond : "\(value) seconds"
    }

    private func columnButton(side: ModelsCompareSide, model: ModelsCompareModel,
                              isInUse: Bool) -> some View {
        Group {
            if isInUse {
                Button { } label: {
                    TranscriberButtonLabel("Keep \(model.name)", leading: .check)
                }
                .buttonStyle(.transcriber(.secondary, size: .regular))
                .accessibilityHint("\(model.name) already transcribes meetings")
            } else {
                Button { onUseModel(model.option) } label: {
                    TranscriberButtonLabel("Use \(model.name) for meetings", leading: .check)
                }
                .buttonStyle(.transcriber(.primary, size: .regular))
                .disabled(meetingsBlockedByLive)
            }
        }
        .accessibilityIdentifier("models.compare.\(side == .left ? "left" : "right").choice")
    }

    private func columnAccessibilityLabel(side: ModelsCompareSide, model: ModelsCompareModel?,
                                          state: ModelsCompareColumnState) -> String {
        let name = model?.name ?? ModelsCopy.Compare.modelFallback
        let sideName = side == .left ? ModelsCopy.Compare.leftColumn : ModelsCopy.Compare.rightColumn
        switch state {
        case .waiting:
            return "\(name), \(sideName), waiting"
        case .stopped:
            return "\(name), \(sideName), comparison stopped"
        case .running:
            return "\(name), \(sideName), transcribing this minute"
        case .failed(let message):
            return "\(name), \(sideName), failed. \(message)"
        case .done(let text, let seconds):
            if let alignment {
                let runs = side == .left ? alignment.leftRuns : alignment.rightRuns
                return ModelsCompareAlignment.spokenLabel(side: sideName, modelName: name,
                                                          runs: runs, seconds: seconds)
            }
            return "\(name), \(sideName), \(secondsText(seconds)) for this minute: \(text)"
        }
    }

    /// Builds the reading text of one column. A differing run takes the
    /// neutral plate under a single underline. The mark says a difference,
    /// never a verdict, and the underline carries it without colour alone,
    /// dictionary names included.
    private func attributed(_ runs: [ModelsCompareRun]) -> AttributedString {
        var result = AttributedString()
        for run in runs {
            var piece = AttributedString(run.text)
            if run.isDiffering {
                piece.backgroundColor = TranscriberTheme.textSelection
                piece.underlineStyle = .single
            }
            result += piece
        }
        return result
    }


    private func exit() {
        guard preview == nil else { onExit(); return }
        owner.close()
        onExit()
    }

    private func handleKey(_ command: TranscriberListCommand) -> Bool {
        guard let action = ModelsCompareKeys.action(for: command) else { return false }
        switch action {
        case .exit:
            exit()
        case .togglePlayback:
            togglePlayback()
        case .seek(let seconds):
            seek(bySeconds: seconds)
        }
        return true
    }

    private func togglePlayback() {
        if preview != nil {
            previewPlaying.toggle()
            return
        }
        guard owner.heldClip != nil else { return }
        playback.toggle()
    }

    private func seek(toFraction fraction: Double) {
        if preview != nil {
            previewFraction = min(max(fraction, 0), 1)
            return
        }
        playback.seek(toFraction: CGFloat(fraction))
    }

    private func seek(bySeconds seconds: Double) {
        if preview != nil {
            guard shownClipSeconds > 0 else { return }
            previewFraction = min(max(previewFraction + seconds / shownClipSeconds, 0), 1)
            return
        }
        playback.skip(by: seconds)
    }

    /// The choice the menus name now, from the menu selections.
    private func currentChoice(meetingID: Int64?, minuteStart: TimeInterval) -> ModelsCompareChoice {
        ModelsCompareChoice(meetingID: meetingID, minuteStart: minuteStart,
                            left: leftModel?.option, right: rightModel?.option)
    }

    private func selectMeeting(_ id: Int64) {
        guard preview == nil, id != owner.choice.meetingID else { return }
        playback.stop()
        owner.choose(currentChoice(meetingID: id, minuteStart: 0))
    }

    private func selectModel(_ id: String, side: ModelsCompareSide) {
        if preview != nil {
            if side == .left { selectedLeftID = id } else { selectedRightID = id }
            return
        }
        switch side {
        case .left: selectedLeftID = id
        case .right: selectedRightID = id
        }
        playback.stop()
        owner.choose(currentChoice(meetingID: owner.choice.meetingID,
                                   minuteStart: owner.choice.minuteStart))
    }

    private func retry(_ side: ModelsCompareSide) {
        guard preview == nil else { return }
        owner.retry(side)
    }

    private func runAgain() {
        guard preview == nil else { return }
        playback.stop()
        owner.choose(owner.choice)
    }

    private func otherMinute() {
        guard preview == nil else { return }
        guard let next = ModelsCompareMinutes.next(after: owner.choice.minuteStart,
                                                   in: owner.minuteStarts) else { return }
        playback.stop()
        owner.choose(currentChoice(meetingID: owner.choice.meetingID, minuteStart: next))
    }

    /// Holds the meeting from the first read of its recording until the
    /// clip is written, so the audio clean up keeps the file while the
    /// scan and the clip writer work on it.
    private static func withRecordingHold<T>(controller: TranscriberController,
                                             meetingID: Int64,
                                             _ body: () async -> T) async -> T {
        let hold = controller.meetingAudioHold(for: meetingID)
        let result = await body()
        _ = hold
        return result
    }

    /// Makes the clip of one meeting at one minute off the main actor. A
    /// held clip only stands for its own meeting at its own minute, a
    /// known minute is written from the scanned duration, and anything
    /// else scans the recording for its minutes with speech.
    private nonisolated static func clipForChoice(source: URL, meetingID: Int64,
                                                  minuteStart: TimeInterval, existing: URL?,
                                                  starts: [TimeInterval], duration: TimeInterval,
                                                  store: ModelsCompareClipStore) -> ModelsCompareClipOutcome {
        if let existing {
            switch clipStep(source: source, meetingID: meetingID, startSeconds: minuteStart,
                            duration: duration, existing: existing, store: store) {
            case .ready(let clip, let knownStarts, let knownDuration, _):
                return .ready(clip: clip, starts: knownStarts.isEmpty ? starts : knownStarts,
                              duration: knownDuration, scanned: false)
            case .noSpeech:
                return .noSpeech
            case .recordingGone:
                return .recordingGone
            case .clipFailed:
                return .clipFailed
            }
        }
        if duration > 0, starts.contains(minuteStart) {
            switch clipStep(source: source, meetingID: meetingID,
                            startSeconds: minuteStart, duration: duration,
                            existing: nil, store: store) {
            case .ready(let clip, _, let knownDuration, _):
                return .ready(clip: clip, starts: starts, duration: knownDuration,
                              scanned: false)
            case .noSpeech:
                return .noSpeech
            case .recordingGone:
                return .recordingGone
            case .clipFailed:
                return .clipFailed
            }
        }
        return scanAndClip(source: source, meetingID: meetingID,
                           preferredStart: minuteStart, store: store)
    }

    /// Tries the notice case again with the current choice: a busy
    /// transcription may have ended, and a recording that could not be
    /// read may be readable the next time.
    private func tryNoticeAgain() {
        guard preview == nil else { return }
        owner.choose(owner.choice)
    }

    /// Scans one recording and writes the chosen minute from it. Runs off
    /// the main actor, so reading and writing the audio never holds a frame.
    private nonisolated static func scanAndClip(source: URL, meetingID: Int64,
                                                preferredStart: TimeInterval,
                                                store: ModelsCompareClipStore) -> ModelsCompareClipOutcome {
        guard FileManager.default.fileExists(atPath: source.path) else { return .recordingGone }
        let scanner = MeetingSilenceScanner()
        let scan: MeetingSilenceScanResult
        do {
            scan = try scanner.scan(url: source, minimumSilence: 0, minimumSegment: 0)
        } catch {
            return .clipFailed
        }
        let duration = scan.duration
        guard duration > 0 else { return .clipFailed }
        let starts = ModelsCompareMinutes.starts(duration: duration, gaps: scan.gaps)
        guard !starts.isEmpty else { return .noSpeech }
        let chosen = starts.contains(preferredStart) ? preferredStart : starts[0]
        let seconds = max(0, min(ModelsCompareMinutes.minuteSeconds, duration - chosen))
        do {
            let url = try store.makeClip(source: source, startSeconds: chosen,
                                         seconds: max(seconds, 0.1))
            let clip = ModelsCompareHeldClip(meetingID: meetingID, start: chosen,
                                             url: url, seconds: seconds)
            return .ready(clip: clip, starts: starts, duration: duration, scanned: true)
        } catch {
            return .clipFailed
        }
    }

    /// Writes the minute at one start of one recording, or hands back the
    /// clip that already stands for it. Runs off the main actor.
    private nonisolated static func clipStep(source: URL, meetingID: Int64,
                                             startSeconds: TimeInterval,
                                             duration: TimeInterval, existing: URL?,
                                             store: ModelsCompareClipStore) -> ModelsCompareClipOutcome {
        let seconds = duration > 0
            ? max(0, min(ModelsCompareMinutes.minuteSeconds, duration - startSeconds))
            : ModelsCompareMinutes.minuteSeconds
        if let existing, FileManager.default.fileExists(atPath: existing.path) {
            let clip = ModelsCompareHeldClip(meetingID: meetingID, start: startSeconds,
                                             url: existing, seconds: seconds)
            return .ready(clip: clip, starts: [], duration: duration, scanned: false)
        }
        guard FileManager.default.fileExists(atPath: source.path) else { return .recordingGone }
        do {
            let url = try store.makeClip(source: source, startSeconds: startSeconds,
                                         seconds: max(seconds, 0.1))
            let clip = ModelsCompareHeldClip(meetingID: meetingID, start: startSeconds,
                                             url: url, seconds: seconds)
            return .ready(clip: clip, starts: [], duration: duration, scanned: false)
        } catch {
            return .clipFailed
        }
    }

    private func loadPlayback(clip: URL) {
        do {
            try playback.load(url: clip)
        } catch {
            playback.unload()
        }
    }

    private func loadPeaks(clip: URL) async {
        let loaded = await Task.detached(priority: .userInitiated) {
            (try? RecordingWaveformData.load(from: clip))?.peaks ?? []
        }.value
        if owner.heldClip?.url == clip {
            peaks = loaded
        }
    }
}

// MARK: - 5. METRICS
/// The lengths of the comparison page in unzoomed points. The theme applies
/// the window zoom when a length is read.
enum ModelsCompareMetrics {
    /// Below this content width the two columns stack one under the other.
    /// A column narrower than this wraps the reading text into short lines
    /// that cost more to read than the scroll down to the second column.
    static let stackWidth: CGFloat = 640

    /// Whether the content width stacks the columns and folds the player.
    static func stacks(contentWidth: CGFloat) -> Bool {
        contentWidth < rem(stackWidth)
    }
    /// The height of the waveform inside the player card.
    static let waveHeight: CGFloat = 44
    /// The room the meeting title takes before it gives up its end.
    static let titleWidth: CGFloat = 220
    /// The space between the paragraph boxes of a column text: 12 points
    /// between the boxes plus the leading the last line box trims.
    static let paragraphSpacing: CGFloat = TranscriberStep.space16
    /// The extra space that lifts a 13 point line's natural 16 point box
    /// to lines 20 points apart.
    static let textLineSpacing: CGFloat = 4
}
