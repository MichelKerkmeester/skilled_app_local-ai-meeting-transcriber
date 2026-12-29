// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Media View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import AVKit
import TranscriberCore

// MARK: - 1. MEDIA LOGIC
enum MeetingScreenMedia {
    /// The screen recordings of one meeting, in the order they were made.
    static func clips(of meetingID: Int64, in items: [MeetingVideoClip]) -> [MeetingVideoClip] {
        items.filter { $0.meetingID == meetingID && $0.kind == .meetingVideo }.sorted { $0.capturedAt < $1.capturedAt }
    }

    /// "12:04" for one recording and "3 parts" for several. A clip without a stored length says nothing.
    static func detail(_ clips: [MeetingVideoClip]) -> String? {
        if clips.count > 1 { return MeetingPlayerCopy.Media.parts(clips.count) }
        guard let seconds = clips.first?.duration, seconds.isFinite, seconds >= 1 else { return nil }
        return ProgressStatusRow.clock(seconds)
    }
}

// MARK: - 2. VIDEO CARD
/// The screen recording of a finished meeting: one row under the audio player, and the player
/// under it on request. It starts closed, because an open video leaves the notes little room.
/// A short page draws the closed recording as `MeetingScreenVideoLine` in its head instead.
struct MeetingScreenVideoCard: View {
    let clips: [MeetingVideoClip]
    let mediaURL: (MeetingVideoClip) -> URL?
    /// The audio player of the page. Starting one of the two pauses the other.
    @ObservedObject var playback: MeetingPlaybackModel
    var startsOpen = false
    /// Show video and Hide video, for a page that places the recording by whether it is open.
    var onOpen: () -> Void = {}
    var onClose: () -> Void = {}

    @State private var isOpen = false
    @State private var selectedID: String?
    @State private var player: AVPlayer?
    @State private var isMissing = false

    private var selected: MeetingVideoClip? { clips.first { $0.id == selectedID } ?? clips.first }

    var body: some View {
        TranscriberCard(style: .inset, inset: 0) {
            VStack(alignment: .leading, spacing: 0) {
                // A narrow card gives the button a line of its own before it cuts the title.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        heading
                        Spacer(minLength: TranscriberTheme.spacing8)
                        videoButton(hangs: [])
                    }
                    VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                        HStack(spacing: TranscriberTheme.spacing8) { heading }
                        videoButton(hangs: .leading)
                    }
                    .padding(.vertical, TranscriberTheme.spacing8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, rem(MeetingPageMetrics.playerCardPadding))
                .frame(minHeight: rem(MeetingPageMetrics.videoRowHeight))
                if isOpen { video }
            }
        }
        // A page can ask for the video after the card is already on screen, while it is still measured.
        .onChange(of: startsOpen, initial: true) { _, opens in if opens { isOpen = true } }
        .task(id: "\(isOpen)-\(selected?.id ?? "")") { load() }
        .onChange(of: playback.isPlaying) { _, isPlaying in
            if isPlaying { player?.pause() }
        }
        .onDisappear { player?.pause(); player = nil }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("meeting.screenRecording")
    }

    @ViewBuilder
    private var heading: some View {
        TranscriberStoredIcon(symbol: "video", size: TranscriberTheme.glyphMedium)
            .foregroundStyle(TranscriberTheme.textTertiary)
            .accessibilityHidden(true)
        Text(MeetingPlayerCopy.Media.screenRecording)
            .font(TranscriberTheme.callout())
            .foregroundStyle(TranscriberTheme.textPrimary)
            .transcriberCut(MeetingPlayerCopy.Media.screenRecording)
            .fixedSize()
        if let detail = MeetingScreenMedia.detail(clips) {
            Text(detail)
                .font(TranscriberTheme.caption())
                .monospacedDigit()
                .foregroundStyle(TranscriberTheme.textRow)
                .transcriberCut(detail)
                .fixedSize()
        }
    }

    private func videoButton(hangs: Edge.Set) -> some View {
        Button {
            isOpen.toggle()
            if isOpen { onOpen() } else { onClose() }
        } label: {
            TranscriberButtonLabel(isOpen ? MeetingPlayerCopy.Media.hideVideo : MeetingPlayerCopy.Media.showVideo)
        }
        .buttonStyle(.transcriber(.quiet, hangs: hangs))
        .fixedSize()
    }

    private var video: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
            if clips.count > 1 {
                TranscriberPopUpButton(
                    itemID: "meeting.media.recording", label: MeetingPlayerCopy.Media.part,
                    choices: clips.enumerated().map { index, clip in
                        TranscriberAction(
                            id: clip.id,
                            title: MeetingPlayerCopy.Media.partTitle(
                                index + 1,
                                time: clip.capturedAt.formatted(date: .omitted, time: .shortened)),
                            symbol: "video")
                    },
                    selectedIndex: clips.firstIndex { $0.id == selected?.id }, width: MeetingPageMetrics.videoPartWidth
                ) { index in
                    if clips.indices.contains(index) { selectedID = clips[index].id }
                }
            }
            if let player {
                MeetingVideoPlayerView(player: player)
                    .frame(height: rem(MeetingPageMetrics.videoHeight))
                    .onReceive(player.publisher(for: \.timeControlStatus)) { status in
                        if status == .playing, playback.isPlaying { playback.toggle() }
                    }
            } else if isMissing {
                Text(MeetingPlayerCopy.Media.missing)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textRow)
            }
        }
        .padding(.horizontal, rem(MeetingPageMetrics.playerCardPadding))
        .padding(.bottom, rem(MeetingPageMetrics.playerCardPadding))
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func load() {
        player?.pause()
        player = nil
        isMissing = false
        guard isOpen, let selected else { return }
        guard let url = mediaURL(selected), FileManager.default.fileExists(atPath: url.path) else {
            isMissing = true
            return
        }
        player = AVPlayer(url: url)
    }
}

// MARK: - 3. HEAD LINE
/// The closed screen recording of a short page, as one line of the head. A card under the audio
/// player would take the height the first notes heading needs, so it comes only with the video.
struct MeetingScreenVideoLine: View {
    let clips: [MeetingVideoClip]
    let onShow: () -> Void

    var body: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            TranscriberStoredIcon(symbol: "video", size: TranscriberTheme.glyphMedium)
                .foregroundStyle(TranscriberTheme.textTertiary)
                .accessibilityHidden(true)
            Text(MeetingPlayerCopy.Media.screenRecording)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textRow)
                .transcriberCut(MeetingPlayerCopy.Media.screenRecording)
            if let detail = MeetingScreenMedia.detail(clips) {
                Text(detail)
                    .font(TranscriberTheme.caption())
                    .monospacedDigit()
                    .foregroundStyle(TranscriberTheme.textRow)
                    .transcriberCut(detail)
            }
            Button(action: onShow) {
                TranscriberButtonLabel(MeetingPlayerCopy.Media.showVideo)
            }
            // Drawn compact, so the line is no taller than the links beside it, with the hit area of a
            // regular button.
            .buttonStyle(.transcriber(.quiet, size: .compact, extendsHitArea: true))
        }
        .frame(minHeight: rem(MeetingPageMetrics.linksLineHeight))
        .fixedSize()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("meeting.screenRecording")
    }
}

// MARK: - 4. RECORDING ROW
/// The screen recording of the running meeting: what is recorded, with Pause and Stop. It draws
/// nothing while there is nothing to say, and starting one stays in the action panel.
struct MeetingScreenRecordingRow: View {
    let meetingID: Int64
    let controller: TranscriberController
    let appState: AppState

    private var recording: MeetingScreenRecordingController { controller.meetingScreenRecording }
    private var isRecording: Bool { recording.recordingMeetingID == meetingID }
    private var message: String? { recording.messageMeetingID == meetingID ? recording.message : nil }
    private var needsPermission: Bool { recording.messageMeetingID == meetingID && recording.recordingNeedsScreenPermission }

    private var progress: String? {
        if recording.isFinalizing { return MeetingPlayerCopy.Media.savingScreenRecording }
        guard recording.isPreparing else { return nil }
        return recording.isAwaitingConfirmation
            ? MeetingPlayerCopy.Media.choosingScreen
            : MeetingPlayerCopy.Media.preparingScreenRecording
    }

    var body: some View {
        if isRecording || progress != nil || message != nil || needsPermission {
            VStack(alignment: .leading, spacing: TranscriberTheme.spacing6) {
                if let progress {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        ProgressView().transcriberSpinner().accessibilityHidden(true)
                        Text(progress)
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textTertiary)
                    }
                    .frame(minHeight: TranscriberTheme.controlHeight)
                } else if isRecording {
                    controls
                }
                if message != nil || needsPermission { notice }
            }
            .transcriberPageGutter()
            .padding(.vertical, TranscriberTheme.spacing6)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .bottom) { TranscriberDivider(tone: .list) }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("meeting.screenRecording.live")
        }
    }

    private var controls: some View {
        let isPaused = recording.pauseState.isPaused
        return HStack(spacing: TranscriberTheme.spacing8) {
            TranscriberIcon(.record, size: TranscriberTheme.glyphMedium)
                .foregroundStyle(isPaused ? TranscriberTheme.textRow : TranscriberTheme.destructiveText)
                .accessibilityHidden(true)
            Text(isPaused ? MeetingPlayerCopy.Media.screenPaused : MeetingPlayerCopy.Media.recordingScreen)
                .font(TranscriberTheme.callout())
                .foregroundStyle(isPaused ? TranscriberTheme.textTertiary : TranscriberTheme.textPrimary)
                .transcriberCut(isPaused ? MeetingPlayerCopy.Media.screenPaused : MeetingPlayerCopy.Media.recordingScreen)
                .fixedSize()
            Text(recording.sourceName)
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textTertiary)
                .transcriberCut(recording.sourceName)
            Spacer(minLength: 0)
            Button { controller.toggleMeetingScreenPause() } label: {
                TranscriberButtonLabel(
                    recording.pauseState.userPaused ? MeetingPlayerCopy.Media.resumeScreen : MeetingPlayerCopy.Media.pauseScreen,
                    size: MeetingPageMetrics.recordingControlSize)
            }
            .buttonStyle(.transcriber(.secondary, size: MeetingPageMetrics.recordingControlSize, extendsHitArea: true))
            .fixedSize()
            // A paused meeting pauses its screen as well, so there is nothing to choose then.
            .disabled(appState.isMeetingRecordingPaused)
            // The coral stop glyph before the words tells Stop apart from Pause, as on a Today card.
            // The plate stays secondary, because Stop is filled red only in the recording bar.
            Button { controller.stopMeetingScreenRecording() } label: {
                HStack(spacing: TranscriberTheme.spacing6) {
                    TranscriberIcon(.stop, size: TranscriberTheme.glyphSmall, weight: .state)
                        .foregroundStyle(TranscriberTheme.destructiveText)
                        .accessibilityHidden(true)
                    Text(MeetingPlayerCopy.Media.stopScreen)
                        .transcriberCut(MeetingPlayerCopy.Media.stopScreen)
                }
                .font(MeetingPageMetrics.recordingControlSize.font())
                .padding(.horizontal, rem(MeetingPageMetrics.recordingControlSize.sidePadding))
            }
            .buttonStyle(.transcriber(.secondary, size: MeetingPageMetrics.recordingControlSize, extendsHitArea: true))
            .fixedSize()
        }
    }

    private var notice: some View {
        TranscriberNotice(style: .warning, message: message ?? MeetingPlayerCopy.Media.permissionNeeded,
                          actionTitle: needsPermission ? MeetingPlayerCopy.Media.reviewPermissions : MeetingPlayerCopy.Media.dismiss,
                          action: needsPermission ? { controller.showPermissionsSettings() } : { recording.message = nil })
    }
}

// MARK: - 5. VIDEO PLAYER
/// Avoid the system _AVKit_SwiftUI VideoPlayer metadata crash on macOS 26.6.2.
/// AppKit owns the transport controls while SwiftUI only hosts the native view.
struct MeetingVideoPlayerView: NSViewRepresentable {
    let player: AVPlayer

    func makeNSView(context: Context) -> AVPlayerView {
        let view = AVPlayerView()
        view.controlsStyle = .inline
        view.showsFullScreenToggleButton = true
        view.videoGravity = .resizeAspect
        view.player = player
        return view
    }

    func updateNSView(_ view: AVPlayerView, context: Context) {
        if view.player !== player { view.player = player }
    }

    static func dismantleNSView(_ view: AVPlayerView, coordinator: ()) {
        view.player?.pause()
        view.player = nil
    }
}
