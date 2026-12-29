// ───────────────────────────────────────────────────────────────
// MODULE: Chat Docked Column
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The chat beside an open meeting: a column at the right of the page that hosts
// the same conversation and composer as the Chat page, at the side panel width.
// The note stays editable beside it, and the meeting rail folds away before the
// note column gives up its least width.
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. PLACEMENT LOGIC
/// Which way into chat an entry on a meeting page leads.
enum ChatBesideMeetingRoute: Equatable {
    /// The column beside the note.
    case column
    /// The floating panel over the page corner, as lists draw chat.
    case panel
    /// The separate chat window.
    case window
}

/// The two entries on a meeting page that ask in place.
enum ChatAskEntry: Equatable {
    case commandJ, askButton
}

/// Gives the keyboard back to the page when the floating composer folds away.
enum MeetingChatComposerFocus {
    /// Resigns the folded composer's editor while its view, draft and undo history stay mounted.
    @MainActor
    static func relinquish(_ editor: NSView) {
        guard let window = editor.window, window.firstResponder === editor else { return }
        window.makeFirstResponder(nil)
    }
}

/// Where the keyboard goes when the column closes.
enum ChatColumnCloseFocus: Equatable {
    /// The notes editor of the notes page.
    case notesEditor
    /// The transcript page keeps its own keys, because its notes editor stands hidden.
    case transcriptPage
}

/// The width and fold rules of the column beside a meeting. The column takes
/// the side panel fluid length. It stands only on a page past the narrow
/// breakpoint whose leading room keeps the note column at its least width,
/// and the rail folds first when both cannot stand.
enum ChatBesideMeetingLayout {
    /// The two prompts an empty column offers over its composer. A press puts
    /// the words in the field and sends nothing.
    static let emptyPrompts = ChatCopy.DockedColumn.emptyPrompts

    /// The column width for a page width: the side panel upper bound wherever the
    /// note beside it keeps its least width, and less only below that room, down
    /// to the side panel lower bound. The result is scaled already.
    static func columnWidth(pageWidth: CGFloat, factor: CGFloat) -> CGFloat {
        let role = TranscriberFluidLength.sidePanel
        guard pageWidth > 0 else { return role.maximum * factor }
        let available = pageWidth - minimumLeadingWidth(factor: factor)
        return TranscriberFluidLength.clamp(role.minimum, available / factor, role.maximum) * factor
    }

    /// The least leading room the note column needs beside the trailing panes:
    /// its least text width with its inset on both sides.
    static func minimumLeadingWidth(factor: CGFloat) -> CGFloat {
        MeetingNotesLayoutRules.minimumNoteWidth(factor: factor)
            + 2 * MeetingNotesLayoutRules.columnInset(factor: factor)
    }

    /// Whether the column stands beside the note at this page width. A narrow
    /// page keeps its single column layout, and a page whose remaining room
    /// falls under the note's least width sends chat to the floating panel.
    static func fitsColumn(pageWidth: CGFloat, factor: CGFloat) -> Bool {
        guard pageWidth > 0, !MeetingPageLayout.isNarrow(width: pageWidth, factor: factor) else { return false }
        return pageWidth - columnWidth(pageWidth: pageWidth, factor: factor) >= minimumLeadingWidth(factor: factor)
    }

    /// Whether the rail stands beside the column and still leaves the note its
    /// least width. The rail folds first, so a false answer folds it away.
    static func railFits(pageWidth: CGFloat, railWidth: CGFloat, factor: CGFloat) -> Bool {
        // A rail cut to exactly this room must not fold over a rounding remainder.
        pageWidth - columnWidth(pageWidth: pageWidth, factor: factor) - railWidth + 0.01
            >= minimumLeadingWidth(factor: factor)
    }

    /// The route for an entry. A finished meeting opens the column where it
    /// fits and the floating panel where it does not. A live meeting keeps the
    /// paths it has today, with the key opening the window and the button the
    /// panel. Every other page keeps its own path for each entry too.
    static func route(entry: ChatAskEntry, status: MeetingStatus, pageWidth: CGFloat, factor: CGFloat) -> ChatBesideMeetingRoute {
        if status == .completed {
            return fitsColumn(pageWidth: pageWidth, factor: factor) ? .column : .panel
        }
        return entry == .commandJ ? .window : .panel
    }

    /// The keyboard's way back on close: the notes editor on the notes page, and
    /// nothing on the transcript page, whose editor stands hidden behind it.
    static func closeFocus(documentMode: MeetingDocumentMode) -> ChatColumnCloseFocus {
        documentMode == .transcript ? .transcriptPage : .notesEditor
    }
}

/// What the finished page draws at its trailing edge for one width: the column
/// where it fits, and the rail beside it only while the note keeps its width.
struct ChatBesideMeetingPlan: Equatable {
    var showsColumn: Bool
    var columnWidth: CGFloat
    var showsRail: Bool
    /// The width the rail returns to and the most its pulled edge reaches, scaled already.
    var railStandard: CGFloat = 0
    var railMaximum: CGFloat = 0
}

/// The exact page width last measured, held unobserved so writing it runs no
/// view body. The page reads it when Ask is pressed, at the width of then.
@MainActor
final class ChatBesideMeetingMeasuredWidth {
    var value: CGFloat = 0
}

// MARK: - 2. COLUMN WIDTH ENVIRONMENT
/// The width the docked column takes from the finished page, published to the
/// width followers inside the leading column so their room ends where the
/// column begins. Zero leaves every follower's math as it stands without chat.
private struct ChatBesideMeetingWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    var meetingChatBesideWidth: CGFloat {
        get { self[ChatBesideMeetingWidthKey.self] }
        set { self[ChatBesideMeetingWidthKey.self] = newValue }
    }
}

/// The render pin that opens the column for a picture. The running app never sets it.
struct ChatBesideMeetingRender: Equatable {
    var isOpen: Bool
}

private struct ChatBesideMeetingRenderKey: EnvironmentKey {
    static let defaultValue: ChatBesideMeetingRender? = nil
}

extension EnvironmentValues {
    var chatBesideMeetingRender: ChatBesideMeetingRender? {
        get { self[ChatBesideMeetingRenderKey.self] }
        set { self[ChatBesideMeetingRenderKey.self] = newValue }
    }
}

// MARK: - 3. PAGE SLOT
/// Reads the page width for the finished page and hands its trailing plan to
/// the page: the column, its width, and whether the rail stands beside it. The
/// plan travels through the environment width the followers already read, so a
/// resize step only recomputes this slot and the panes inside it.
struct ChatBesideMeetingSlot<Content: View>: View {
    @Environment(\.meetingPageWidth) private var pageWidth
    @Environment(\.meetingRailChosenWidth) private var railChosenWidth
    let isOpen: Bool
    /// Whether the rail model is known empty for the shown document.
    let railIsKnownEmpty: Bool
    let content: (ChatBesideMeetingPlan) -> Content

    init(isOpen: Bool, railIsKnownEmpty: Bool, @ViewBuilder content: @escaping (ChatBesideMeetingPlan) -> Content) {
        self.isOpen = isOpen
        self.railIsKnownEmpty = railIsKnownEmpty
        self.content = content
    }

    var body: some View {
        let factor = TranscriberTheme.zoom.factor
        let block = MeetingPageLayout.blockWidth(page: pageWidth, factor: factor)
        let showsColumn = isOpen && ChatBesideMeetingLayout.fitsColumn(pageWidth: pageWidth, factor: factor)
        let columnWidth = showsColumn ? ChatBesideMeetingLayout.columnWidth(pageWidth: pageWidth, factor: factor) : 0
        let railStandard = MeetingPageLayout.contextRailWidth(width: block, status: .completed,
                                                              isKnownEmpty: railIsKnownEmpty, factor: factor)
        let railRoom = MeetingPageLayout.railRoom(width: block, factor: factor, chatWidth: columnWidth)
        // Beside the column a pulled rail gives way first, so the note keeps its least width.
        let railChosen = showsColumn ? railChosenWidth.map { min($0, railRoom) } : railChosenWidth
        let railWidth = MeetingPageLayout.contextRailWidth(width: block, status: .completed,
                                                           isKnownEmpty: railIsKnownEmpty, factor: factor,
                                                           chosenWidth: railChosen)
        let showsRail = railWidth > 0
            && (!showsColumn || ChatBesideMeetingLayout.railFits(pageWidth: pageWidth, railWidth: railWidth, factor: factor))
        let plan = ChatBesideMeetingPlan(
            showsColumn: showsColumn,
            columnWidth: columnWidth,
            showsRail: showsRail,
            railStandard: railStandard,
            railMaximum: showsColumn ? railRoom * factor : max(railStandard, railRoom * factor))
        content(plan)
            .environment(\.meetingRailChosenWidth, railChosen)
            .environment(\.meetingChatBesideWidth, plan.columnWidth)
    }
}

// MARK: - 4. COLUMN
/// The column beside the meeting: its head names the surface, offers the way
/// to the Chat page with the same conversation and draft, and closes back to
/// the note. Under the head the conversation host draws its thread and composer.
struct ChatDockedColumnView: View {
    let appState: AppState
    let controller: TranscriberController
    let onOpenInChat: () -> Void
    let onClose: () -> Void

    @State private var focusSerial = 0

    var body: some View {
        VStack(spacing: 0) {
            head
            MeetingChatView(
                appState: appState,
                controller: controller,
                coordinator: controller.meetingChatCoordinator,
                docked: false,
                focusRequest: focusSerial,
                onEscape: onClose,
                surface: .docked)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(TranscriberTheme.backgroundBase)
        .overlay(alignment: .leading) {
            TranscriberDivider(orientation: .vertical)
                .allowsHitTesting(false)
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(ChatCopy.DockedColumn.ask)
        .onAppear { focusSerial += 1 }
    }

    private var head: some View {
        HStack(spacing: TranscriberTheme.spacing8) {
            Text(ChatCopy.DockedColumn.ask)
                .font(TranscriberTheme.headline())
                .foregroundStyle(TranscriberTheme.textPrimary)
                .transcriberCut(ChatCopy.DockedColumn.ask)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: TranscriberTheme.spacing8)
            Button(action: onOpenInChat) {
                TranscriberButtonLabel(ChatCopy.DockedColumn.openInChat, leading: .arrowUpRight)
            }
            .buttonStyle(.transcriber(.secondary, size: .regular))
            .transcriberHelp(ChatCopy.DockedColumn.openInChat)
            .accessibilityLabel(ChatCopy.DockedColumn.openInChat)
            Button(action: onClose) {
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                    .accessibilityHidden(true)
            }
            .buttonStyle(.transcriberIcon(size: .regular))
            .transcriberHelp(ChatCopy.DockedColumn.closeAsk)
            .accessibilityLabel(ChatCopy.DockedColumn.closeAsk)
        }
        .padding(.horizontal, TranscriberTheme.spacing12)
        .padding(.vertical, TranscriberTheme.spacing2)
    }
}

// MARK: - 5. QUOTED SOURCE
/// The passage under the newest answer in the column: its speaker, its place
/// in the recording and its words, with Play from that place where a recording
/// file stands. A source that changed since the answer was written says so.
struct ChatDockedQuoteView: View {
    let appState: AppState
    let citation: MeetingChatCitation
    let record: MeetingRecord?
    let lengthSeconds: Double?
    let coordinator: MeetingChatCoordinator
    /// Keeps the audio clean up off the recording of the passage that plays.
    var audioHold: (Int64) -> MeetingAudioHold? = { _ in nil }

    /// What one press of the play button does, from the player's loaded state.
    enum PressAction: Equatable {
        case loadSeekPlay, pause, resume
    }

    /// A press while the passage plays pauses it. A press after that goes on
    /// from the place it paused at. Only an unloaded recording seeks to the passage.
    static func pressAction(isLoaded: Bool, isPlaying: Bool) -> PressAction {
        guard isLoaded else { return .loadSeekPlay }
        return isPlaying ? .pause : .resume
    }

    @StateObject private var playback = MeetingPlaybackModel()
    @State private var loadedMeetingID: Int64?
    @State private var changed = false
    @State private var loadFailed = false
    @State private var shownExcerpt: String?

    private var sourceSeconds: Double? {
        citation.timestamp.flatMap { TranscriptTimeBase.seconds(ofStamp: $0).map(Double.init) }
    }

    private var timeLabel: String? {
        sourceSeconds.map { ContextRailModel.clockLabel(seconds: $0, padMinutes: true) }
    }

    private var spoken: (name: String?, quote: String) {
        ChatPageSourceLogic.speakerAndQuote(shownExcerpt ?? citation.excerpt)
    }

    private var showsPlay: Bool {
        ChatPageSourceLogic.showsPlay(of: citation, lengthSeconds: lengthSeconds, hasRecordingFile: hasRecordingFile)
    }

    private var hasRecordingFile: Bool {
        guard let path = record?.savedRecordingPath?.trimmingCharacters(in: .whitespacesAndNewlines),
              !path.isEmpty else { return false }
        return FileManager.default.fileExists(atPath: path)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
            HStack(alignment: .center, spacing: TranscriberTheme.spacing8) {
                if let name = spoken.name {
                    TranscriberAvatar(name: name)
                    Text(name)
                        .font(TranscriberTheme.calloutMedium())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                        .transcriberCut(name)
                        .transcriberHelp(name)
                } else {
                    Text(citation.kind.label)
                        .font(TranscriberTheme.calloutMedium())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .transcriberCut(citation.kind.label)
                }
                if let timeLabel {
                    Text(ChatCopy.DockedColumn.at(timeLabel))
                        .font(TranscriberTheme.metadata())
                        .monospacedDigit()
                        .foregroundStyle(TranscriberTheme.textTertiary)
                        .transcriberCut(ChatCopy.DockedColumn.at(timeLabel))
                }
                Spacer(minLength: TranscriberTheme.spacing8)
                if showsPlay {
                    Button { play() } label: {
                        TranscriberIcon(playback.isPlaying && loadedMeetingID == citation.meetingID ? .pause : .play,
                                        size: TranscriberTheme.glyphSmall)
                            .accessibilityHidden(true)
                    }
                    .buttonStyle(.transcriberIcon(size: .regular))
                    .transcriberHelp(playback.isPlaying ? ChatCopy.DockedColumn.pause : ChatCopy.DockedColumn.playFromPassage)
                    .accessibilityLabel(playback.isPlaying && loadedMeetingID == citation.meetingID ? ChatCopy.DockedColumn.pause : ChatCopy.DockedColumn.play)
                }
            }
            Text(spoken.quote)
                .font(TranscriberTheme.callout())
                .lineSpacing(TranscriberTheme.spacing4)
                .foregroundStyle(TranscriberTheme.textPrimary)
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(spoken.name ?? citation.kind.label)\(timeLabel.map { ", \($0)" } ?? ""): \(spoken.quote)")
            if changed {
                Text(ChatCopy.Common.sourceChanged)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.warningText)
            }
            if loadFailed {
                Text(ChatCopy.DockedColumn.recordingUnreadable)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.warningText)
            }
        }
        .padding(TranscriberTheme.spacing8)
        .background(TranscriberTheme.surfacePrimary, in: RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium))
        .overlay(
            RoundedRectangle(cornerRadius: TranscriberTheme.cornerMedium)
                .stroke(TranscriberTheme.surfaceBorder, lineWidth: TranscriberTheme.hairline)
                .allowsHitTesting(false))
        .accessibilityElement(children: .contain)
        .task(id: "\(citation.sourceKey)|\(coordinator.sourceMutationVersion)") {
            loadFailed = false
            let source = await coordinator.source(citation.meetingID)
            changed = source?.revision != citation.revision
            await SpeakerNameCitationText.followShownExcerpts(for: [citation], databaseURL: coordinator.store.databaseURL) { shown in
                shownExcerpt = shown[citation.sourceKey]
            }
        }
        .onChange(of: appState.isMeetingRecording) { _, recording in
            if recording {
                playback.unload()
                loadedMeetingID = nil
                loadFailed = false
            }
        }
        .onDisappear {
            playback.unload()
            loadedMeetingID = nil
        }
    }

    /// Plays or pauses the recording from the passage's place, through the same
    /// place math the transcript and the source pane use. A file that cannot be
    /// read says so under the passage instead of pressing nothing.
    private func play() {
        guard let record, let place = ChatPageSourceLogic.recordingPlace(of: citation, in: record),
              let path = record.savedRecordingPath?.trimmingCharacters(in: .whitespacesAndNewlines),
              !path.isEmpty else { return }
        switch Self.pressAction(isLoaded: loadedMeetingID == citation.meetingID, isPlaying: playback.isPlaying) {
        case .pause, .resume:
            playback.toggle()
        case .loadSeekPlay:
            do {
                try playback.load(url: URL(fileURLWithPath: path), hold: audioHold(citation.meetingID))
                loadedMeetingID = citation.meetingID
                loadFailed = false
            } catch {
                loadedMeetingID = nil
                loadFailed = true
                return
            }
            playback.seek(toTime: place)
            if !playback.isPlaying { playback.toggle() }
        }
    }
}
