// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Transcript Player View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The player at the foot of the transcript page. It stays in view while the rows scroll, shows
// the waveform in one line and a lane per speaker in the next, and carries the speed, the
// silence choice and the lane choice beside the length. The notes page keeps its own player in
// the details pane, and both drive the one shared playback model.
import AppKit
import Combine
import SwiftUI

// MARK: - 1. FOOT PLAYER METRICS

/// The sizes of the foot player row in plain points. The wave stands taller than the controls
/// beside it, because the reader follows sound with the eye as well as the ear. The waveform
/// and the lanes start on the words column of the rows above. That column is play 28, time 40
/// and speaker 84 as their base, with an 8 point gap between each column. A caller whose shown
/// names grow the speaker column hands in the wider start it measured for the rows.
enum MeetingTranscriptPlayerMetrics {
    static let waveHeight: CGFloat = 28
    static let wordsColumn: CGFloat = 176
}

// MARK: - 2. MEETING TRANSCRIPT PLAYER VIEW

/// Lets a caller hand in the playback model it already drives, and otherwise gives the foot
/// player a model of its own, so a page that builds only a picture still draws the player.
struct MeetingTranscriptPlayerView: View {
    let recordingPath: String
    private let sharedPlayback: MeetingPlaybackModel?
    private let lanes: [MeetingSpeakerLane]
    private let talkTimes: [String: TimeInterval]
    private let onlySpeakerLabel: String?
    private let laneName: (String) -> String
    private let onPickSpeaker: (String) -> Void
    private let isMissing: Bool
    private let isActive: Bool
    private let preferences: MeetingPlaybackPreferences
    private let onRead: (String, Bool) -> Void
    private let audioHold: () -> MeetingAudioHold?
    private let wordsColumn: CGFloat
    private let laneRowLimit: Int
    private let onLaneChrome: (CGFloat) -> Void
    private let waveformLoader: @Sendable (URL) async throws -> RecordingWaveformData
    private let silenceLoader: @Sendable (URL) async throws -> [MeetingSilenceGap]

    @StateObject private var ownPlayback = MeetingPlaybackModel()

    /// `audioHold` keeps the audio clean up off the recording while it is read and loaded.
    init(recordingPath: String, playback: MeetingPlaybackModel? = nil,
         lanes: [MeetingSpeakerLane] = [], talkTimes: [String: TimeInterval] = [:],
         onlySpeakerLabel: String? = nil, laneName: @escaping (String) -> String = { $0 },
         onPickSpeaker: @escaping (String) -> Void = { _ in },
         isMissing: Bool = false, isActive: Bool = true,
         preferences: MeetingPlaybackPreferences = MeetingPlaybackPreferences(),
         onRead: @escaping (String, Bool) -> Void = { _, _ in },
         audioHold: @escaping () -> MeetingAudioHold? = { nil },
         wordsColumn: CGFloat = MeetingTranscriptPlayerMetrics.wordsColumn,
         laneRowLimit: Int = MeetingSpeakerLaneMetrics.visibleRows,
         onLaneChrome: @escaping (CGFloat) -> Void = { _ in },
         waveformLoader: @escaping @Sendable (URL) async throws -> RecordingWaveformData = {
             try await RecordingWaveformCache.shared.waveform(for: $0)
         },
         silenceLoader: @escaping @Sendable (URL) async throws -> [MeetingSilenceGap] = {
             try await MeetingSilencePlaybackCache.shared.gaps(for: $0)
         }) {
        self.laneRowLimit = laneRowLimit
        self.onLaneChrome = onLaneChrome
        self.recordingPath = recordingPath
        self.sharedPlayback = playback
        self.lanes = lanes
        self.talkTimes = talkTimes
        self.onlySpeakerLabel = onlySpeakerLabel
        self.laneName = laneName
        self.onPickSpeaker = onPickSpeaker
        self.isMissing = isMissing
        self.isActive = isActive
        self.preferences = preferences
        self.onRead = onRead
        self.audioHold = audioHold
        self.wordsColumn = wordsColumn
        self.waveformLoader = waveformLoader
        self.silenceLoader = silenceLoader
    }

    var body: some View {
        MeetingTranscriptPlayerContent(
            recordingPath: recordingPath, playback: sharedPlayback ?? ownPlayback,
            lanes: lanes, talkTimes: talkTimes, onlySpeakerLabel: onlySpeakerLabel,
            laneName: laneName, onPickSpeaker: onPickSpeaker, isMissing: isMissing,
            isActive: isActive, preferences: preferences, onRead: onRead, audioHold: audioHold,
            wordsColumn: wordsColumn, laneRowLimit: laneRowLimit, onLaneChrome: onLaneChrome,
            waveformLoader: waveformLoader, silenceLoader: silenceLoader)
    }
}

private struct MeetingTranscriptPlayerContent: View {
    let recordingPath: String
    @ObservedObject var playback: MeetingPlaybackModel
    let lanes: [MeetingSpeakerLane]
    let talkTimes: [String: TimeInterval]
    let onlySpeakerLabel: String?
    let laneName: (String) -> String
    let onPickSpeaker: (String) -> Void
    let isMissing: Bool
    let isActive: Bool
    let preferences: MeetingPlaybackPreferences
    let onRead: (String, Bool) -> Void
    let audioHold: () -> MeetingAudioHold?
    let wordsColumn: CGFloat
    let laneRowLimit: Int
    let onLaneChrome: (CGFloat) -> Void
    let waveformLoader: @Sendable (URL) async throws -> RecordingWaveformData
    let silenceLoader: @Sendable (URL) async throws -> [MeetingSilenceGap]

    @State private var controlsHeight: CGFloat = 0
    @Environment(\.meetingPlayerRenderPreview) private var pinned: MeetingPlayerRenderPreview?
    @StateObject private var laneChoice = MeetingPlayerChoice()
    @StateObject private var silenceChoice = MeetingPlayerChoice()

    @State private var waveform: RecordingWaveformData?
    @State private var silenceGaps: [MeetingSilenceGap] = []
    @State private var loadFailed = false
    @State private var spaceMonitor: Any?
    @State private var didSeedChoices = false

    /// A missing recording has no position to pin.
    private var preview: MeetingPlayerRenderPreview? { isMissing ? nil : pinned }
    private var shownIsPlaying: Bool { preview?.isPlaying ?? playback.isPlaying }
    private var shownIsEnabled: Bool { !isMissing && (preview != nil || playback.isLoaded) }
    private var shownCurrentTime: TimeInterval { preview?.currentTime ?? playback.currentTime }
    private var shownRate: Float { preview?.rate ?? playback.rate }
    private var shownDuration: TimeInterval { preview?.duration ?? duration }
    private var shownPeaks: [UInt8] { preview?.peaks ?? waveform?.peaks ?? [] }
    private var showsWaveform: Bool { !isMissing && (preview != nil || waveform != nil) }
    private var isUnavailable: Bool { isMissing || loadFailed }

    /// The lane choice stands open only from the remembered choice or a pinned picture,
    /// because the words keep the most room until a person asks for lanes.
    private var lanesShown: Bool {
        if let pinned = preview?.lanesShown { return pinned }
        return laneChoice.isOn
    }

    /// The silence choice stands off only until a person turns it on, because playback must
    /// leave nothing out unasked.
    private var skipSilenceOn: Bool {
        if let pinned = preview?.skipSilence { return pinned }
        return silenceChoice.isOn
    }

    private var duration: TimeInterval {
        waveform?.duration ?? playback.duration
    }

    private var showsLanes: Bool { lanesShown && !isUnavailable && !lanes.isEmpty }
    /// At twice the zoom the open lanes leave the words little room, so the player closes up.
    private var isTight: Bool { showsLanes && TranscriberTheme.zoom.factor >= MeetingPageLayout.tightZoomFactor }
    private var partGap: CGFloat { isTight ? TranscriberTheme.spacing4 : TranscriberTheme.spacing8 }
    private var edgePadding: CGFloat { isTight ? TranscriberTheme.spacing4 : TranscriberTheme.spacing12 }
    /// What the player takes besides its lanes, zero while no lanes stand.
    private var laneChrome: CGFloat {
        showsLanes && controlsHeight > 0 ? controlsHeight + partGap + 2 * edgePadding : 0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: partGap) {
            controls
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { controlsHeight = $0 }
            if showsLanes {
                MeetingSpeakerLanesView(
                    lanes: visibleLanes, duration: shownDuration, currentTime: shownCurrentTime,
                    talkTimes: talkTimes, onlySpeakerLabel: onlySpeakerLabel,
                    displayName: laneName,
                    onSeek: { playback.seek(toTime: $0) },
                    onPickSpeaker: onPickSpeaker,
                    wordsColumn: wordsColumn,
                    rowLimit: laneRowLimit)
            }
        }
        .onChange(of: laneChrome, initial: true) { _, height in onLaneChrome(height) }
        .padding(.vertical, edgePadding)
        .background(TranscriberTheme.backgroundBase)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(TranscriberTheme.listHairline)
                .frame(height: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .task(id: "\(isMissing)|\(recordingPath)") {
            seedChoices()
            guard preview == nil else { return }
            guard !isMissing else {
                loadFailed = true
                waveform = nil
                silenceGaps = []
                return
            }
            await loadRecording()
        }
        .task(id: playback.isPlaying) {
            guard playback.isPlaying else { return }
            while !Task.isCancelled {
                do { try await Task.sleep(for: .milliseconds(100)) } catch { return }
                guard playback.isPlaying, !Task.isCancelled else { return }
                playback.tick()
            }
        }
        .onAppear {
            seedChoices()
            installSpaceMonitor()
            publishSkipSpans()
        }
        .onChange(of: playback.isLoaded) { _, _ in
            installSpaceMonitor()
            publishSkipSpans()
        }
        .onChange(of: playback.duration) { _, _ in publishSkipSpans() }
        .onChange(of: silenceChoice.isOn) { _, _ in publishSkipSpans() }
        .onChange(of: onlySpeakerLabel) { _, _ in publishSkipSpans() }
        .onChange(of: lanes) { _, _ in publishSkipSpans() }
        .onChange(of: silenceGaps) { _, _ in publishSkipSpans() }
        .onChange(of: isActive) { _, active in
            if active { publishSkipSpans() } else { playback.skipSpans = [] }
        }
        .onDisappear {
            removeSpaceMonitor()
            playback.skipSpans = []
        }
    }

    /// With one speaker chosen only that lane and their rows stand, so the player holds the
    /// lane the reader hears.
    private var visibleLanes: [MeetingSpeakerLane] {
        guard let onlySpeakerLabel else { return lanes }
        return lanes.filter { $0.label == onlySpeakerLabel }
    }

    private func seedChoices() {
        guard !didSeedChoices else { return }
        didSeedChoices = true
        laneChoice.isOn = preferences.lanesShown
        silenceChoice.isOn = preferences.skipSilence
    }

    // MARK: - 3. CONTROLS ROW

    private var controls: some View {
        ViewThatFits(in: .horizontal) {
            oneLineControls
            wrappedControls
        }
    }

    private var oneLineControls: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            if !isUnavailable {
                transportAndTime
                middle
                    .layoutPriority(1)
                lengthText
                speedMenu
                skipSilenceButton
                lanesButton
            } else {
                transport
                middle
                    .layoutPriority(1)
            }
        }
    }

    /// The transport and the current time in the room the words column leaves them, so the
    /// waveform or the lane hint beside them starts on the words column of the rows above.
    /// The two skip buttons stand beside play inside that room, and the time stands right
    /// of them. A longer time than the room holds runs over its edge into the gap.
    private var transportAndTime: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            transport
            currentTimeText
        }
        .frame(width: rem(wordsColumn - TranscriberStep.space8), alignment: .leading)
    }

    /// Under the width of one line the choices take a second line under the wave, so no
    /// control is cut and the wave keeps its width.
    private var wrappedControls: some View {
        VStack(alignment: .leading, spacing: partGap) {
            HStack(spacing: TranscriberTheme.spacing8) {
                transport
                currentTimeText
                middle
                    .layoutPriority(1)
                if !isUnavailable { lengthText }
            }
            if !isUnavailable {
                HStack(spacing: TranscriberTheme.spacing8) {
                    speedMenu
                    skipSilenceButton
                    lanesButton
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var transport: some View {
        TranscriberPlayerControls(
            isPlaying: shownIsPlaying,
            isEnabled: shownIsEnabled,
            onTogglePlayback: { playback.toggle() },
            onSkipBack: { playback.skip(by: -15) },
            onSkipForward: { playback.skip(by: 15) }
        )
    }

    /// Where the sound stands, with a hidden copy at the full length reserving the widest
    /// readout, so the wave never shifts when the time gains a digit.
    private var currentTimeText: some View {
        ZStack(alignment: .trailing) {
            Text(MeetingPlayerLayout.paddedTime(shownDuration))
                .font(TranscriberTheme.font(size: MeetingPageMetrics.playerTimeSize, weight: .semibold))
                .hidden()
                .accessibilityHidden(true)
            Text(MeetingPlayerLayout.paddedTime(shownCurrentTime))
                .font(TranscriberTheme.font(size: MeetingPageMetrics.playerTimeSize, weight: .semibold))
                .foregroundStyle(shownIsEnabled ? TranscriberTheme.textPrimary : TranscriberTheme.textTertiary)
        }
        .monospacedDigit()
        .lineLimit(1)
        .fixedSize()
    }

    private var lengthText: some View {
        Text(MeetingPlayerLayout.paddedTime(shownDuration))
            .font(TranscriberTheme.font(size: MeetingPageMetrics.playerTimeSize, weight: .medium))
            .monospacedDigit()
            .foregroundStyle(TranscriberTheme.textTertiary)
            .transcriberCut(MeetingPlayerLayout.paddedTime(shownDuration))
            .fixedSize()
    }

    @ViewBuilder
    private var middle: some View {
        if isUnavailable {
            Text(MeetingPlayerCopy.TranscriptPlayer.unavailable)
                .font(TranscriberTheme.captionMedium())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(MeetingPlayerCopy.TranscriptPlayer.unavailable)
                .fixedSize()
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if lanesShown {
            Text(hintText)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(hintText)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else if showsWaveform {
            RecordingWaveformView(
                peaks: shownPeaks,
                progress: progress,
                duration: shownDuration,
                onSeek: { playback.seek(toFraction: $0) }
            )
            .frame(height: rem(MeetingTranscriptPlayerMetrics.waveHeight))
        } else {
            HStack(spacing: TranscriberTheme.spacing8) {
                ProgressView()
                    .transcriberSpinner()
                Text(MeetingPlayerCopy.TranscriptPlayer.loading)
                    .font(TranscriberTheme.captionMedium())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(MeetingPlayerCopy.TranscriptPlayer.loading)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var hintText: String {
        if let onlySpeakerLabel {
            return MeetingPlayerCopy.TranscriptPlayer.playingOnly(laneName(onlySpeakerLabel))
        }
        return MeetingPlayerCopy.TranscriptPlayer.selectLaneHint
    }

    private var progress: CGFloat {
        MeetingSpeakerLanes.fraction(at: shownCurrentTime, duration: shownDuration)
    }

    private var speedMenu: some View {
        let sections = [TranscriberActionSection(id: "playback-speed", actions: MeetingPlaybackModel.rates.map { value in
            TranscriberAction(id: "rate-\(value)", title: MeetingPlaybackModel.rateLabel(value), symbol: "gauge",
                         mark: value == shownRate ? .on : .off) {
                playback.setRate(value)
            }
        }, kind: .radio)]
        return TranscriberMenuTrigger(itemID: "transcript-player.speed",
                                 title: MeetingPlayerCopy.TranscriptPlayer.playbackSpeed,
                                 sections: sections, keepsSectionTitles: true,
                                 help: MeetingPlayerCopy.TranscriptPlayer.playbackSpeed, variant: .list) {
            TranscriberScopeChipLabel(title: MeetingPlaybackModel.rateLabel(shownRate))
                .monospacedDigit()
                .transcriberScopeChip(size: .compact)
        }
        .disabled(!shownIsEnabled)
        .accessibilityLabel(MeetingPlayerCopy.TranscriptPlayer.playbackSpeed)
    }

    /// The silence choice as a pill with a check while it stands on, so the state reads at
    /// rest and in VoiceOver.
    private var skipSilenceButton: some View {
        Button {
            silenceChoice.isOn.toggle()
            preferences.skipSilence = silenceChoice.isOn
            publishSkipSpans()
        } label: {
            HStack(spacing: TranscriberTheme.spacing4) {
                if skipSilenceOn {
                    TranscriberIcon(.check, size: TranscriberTheme.glyphSmall)
                        .foregroundStyle(TranscriberTheme.successText)
                }
                Text(MeetingPlayerCopy.TranscriptPlayer.skipSilence)
                    .font(TranscriberTheme.font(size: MeetingPageMetrics.transcriptFindCounterSize, weight: .medium))
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(height: TranscriberTheme.controlHeight)
            .fixedSize()
        }
        .buttonStyle(.transcriber(.quiet, disabledPlate: false))
        .background(TranscriberTheme.surfacePrimary,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .disabled(!shownIsEnabled)
        .transcriberHelp(MeetingPlayerCopy.TranscriptPlayer.skipSilenceHelp)
        .accessibilityLabel(MeetingPlayerCopy.TranscriptPlayer.skipSilence)
        .accessibilityValue(skipSilenceOn ? MeetingPlayerCopy.TranscriptPlayer.on
            : MeetingPlayerCopy.TranscriptPlayer.off)
        .accessibilityAddTraits(skipSilenceOn ? .isSelected : [])
    }

    private var lanesButton: some View {
        Button {
            laneChoice.isOn.toggle()
            preferences.lanesShown = laneChoice.isOn
        } label: {
            HStack(spacing: TranscriberTheme.spacing4) {
                TranscriberIcon(lanesShown ? .caretDown : .users, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                Text(lanesShown ? MeetingPlayerCopy.TranscriptPlayer.hideLanes
                    : MeetingPlayerCopy.TranscriptPlayer.showLanes)
                    .font(TranscriberTheme.font(size: MeetingPageMetrics.transcriptFindCounterSize, weight: .medium))
                    .foregroundStyle(TranscriberTheme.textSecondary)
            }
            .padding(.horizontal, TranscriberTheme.spacing8)
            .frame(height: TranscriberTheme.controlHeight)
            .fixedSize()
        }
        .buttonStyle(.transcriber(.quiet, disabledPlate: false))
        .background(TranscriberTheme.surfacePrimary,
                    in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
        .overlay {
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall)
                .strokeBorder(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false)
        }
        .disabled(!shownIsEnabled)
        .transcriberHelp(lanesShown ? MeetingPlayerCopy.TranscriptPlayer.hideLanesHelp
            : MeetingPlayerCopy.TranscriptPlayer.showLanesHelp)
        .accessibilityLabel(lanesShown ? MeetingPlayerCopy.TranscriptPlayer.hideLanes
            : MeetingPlayerCopy.TranscriptPlayer.showLanes)
        .accessibilityAddTraits(lanesShown ? .isSelected : [])
    }

    // MARK: - 4. LOADING AND SKIP SPANS

    @MainActor
    private func loadRecording() async {
        let expectedPath = recordingPath
        let url = URL(fileURLWithPath: expectedPath)
        // A shared playback already loaded with this file keeps its place and speed, so the
        // foot player only reads the wave and the quiet runs.
        let alreadyLoaded = playback.isLoaded && playback.loadedPath == expectedPath
        // Taken before the first read and kept to the last, so the clean up never removes a
        // file that the wave or the quiet runs are still read from.
        let hold = audioHold()
        defer { withExtendedLifetime(hold) {} }
        waveform = nil
        loadFailed = false

        do {
            let loadedWaveform = try await Task.detached(priority: .utility) { [waveformLoader] in
                try await waveformLoader(url)
            }.value
            guard !Task.isCancelled, recordingPath == expectedPath else { return }
            if !alreadyLoaded { try playback.load(url: url, hold: hold) }
            guard !Task.isCancelled, recordingPath == expectedPath else { return }
            waveform = loadedWaveform
            onRead(expectedPath, true)
            let gaps = (try? await Task.detached(priority: .utility) { [silenceLoader] in
                try await silenceLoader(url)
            }.value) ?? []
            guard !Task.isCancelled, recordingPath == expectedPath else { return }
            silenceGaps = gaps
        } catch {
            guard !Task.isCancelled, recordingPath == expectedPath else { return }
            loadFailed = true
            onRead(expectedPath, false)
        }
    }

    /// The spans playback passes over: the quiet runs while silence is skipped, and every
    /// turn but the chosen speaker turns while one speaker is chosen. A hidden transcript
    /// page passes over nothing, because the notes player then owns the sound.
    private func publishSkipSpans() {
        guard isActive, preview == nil else {
            if preview != nil { return }
            playback.skipSpans = []
            return
        }
        var spans: [MeetingPlaybackSpan] = []
        if skipSilenceOn {
            spans += MeetingSpeakerLanes.silenceSpans(gaps: silenceGaps)
        }
        if let onlySpeakerLabel {
            spans += MeetingSpeakerLanes.otherSpeakerSpans(
                lanes: lanes, onlySpeaker: onlySpeakerLabel, duration: shownDuration)
        }
        // A speaker chosen while sound runs takes over at once from the place it stands.
        playback.setSkipSpans(MeetingSpeakerLanes.merged(spans))
    }

    // MARK: - 5. SPACE KEY

    /// Space is free for the transport only while the player is on screen with a recording
    /// loaded and no text view owns the keystroke. A local monitor is used because the player
    /// has no key focus of its own to receive one.
    private func installSpaceMonitor() {
        removeSpaceMonitor()
        guard playback.isLoaded, isActive else { return }
        spaceMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            let blocked: NSEvent.ModifierFlags = [.command, .option, .control, .shift]
            guard event.keyCode == 49,
                  event.modifierFlags.intersection(blocked).isEmpty else { return event }
            // The window is compared by identity value so no AppKit object is handed across
            // the boundary into the main actor work below.
            let eventWindow = event.window.map(ObjectIdentifier.init)
            let consumed = MainActor.assumeIsolated { () -> Bool in
                guard eventWindow == NSApp.keyWindow.map(ObjectIdentifier.init),
                      MeetingPlaybackModel.spaceTogglesPlayback(firstResponder: NSApp.keyWindow?.firstResponder)
                else { return false }
                playback.toggle()
                return true
            }
            return consumed ? nil : event
        }
    }

    private func removeSpaceMonitor() {
        guard let spaceMonitor else { return }
        NSEvent.removeMonitor(spaceMonitor)
        self.spaceMonitor = nil
    }
}

/// One remembered choice of the player, held apart so a toggle redraws the player alone.
private final class MeetingPlayerChoice: ObservableObject {
    @Published var isOn = false
}
