// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Page Shells
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import SwiftUI
import TranscriberCore

// MARK: - 1. PAGE WIDTH

private struct MeetingPageWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// The exact width of the open meeting page container. The page publishes it from its own
    /// measured size so a width follower can read it where it is needed, without the whole page
    /// being described again on every step of a resize.
    var meetingPageWidth: CGFloat {
        get { self[MeetingPageWidthKey.self] }
        set { self[MeetingPageWidthKey.self] = newValue }
    }
}

private struct MeetingRailChosenWidthKey: EnvironmentKey {
    static let defaultValue: CGFloat? = nil
}

extension EnvironmentValues {
    /// The chosen width of the meeting page's right column in unzoomed points: the width a pull
    /// stands at, else the stored one. The page publishes it so every width follower lays out
    /// the same rail while the edge is pulled.
    var meetingRailChosenWidth: CGFloat? {
        get { self[MeetingRailChosenWidthKey.self] }
        set { self[MeetingRailChosenWidthKey.self] = newValue }
    }
}

/// The width class of the meeting page: the breakpoints the page's own value reads. A resize step
/// inside one class changes none of them, so a finished page is described again only when one is
/// crossed.
struct MeetingPageWidthClass: Equatable {
    let hasPageWidth: Bool
    let isNarrow: Bool
    let headerLineWraps: Bool
    let showsSavedStatus: Bool
    let isRoomyRecordingBar: Bool

    init(width: CGFloat, factor: CGFloat) {
        hasPageWidth = width > 0
        isNarrow = width > 0 && MeetingPageLayout.isNarrow(width: width, factor: factor)
        headerLineWraps = MeetingPageLayout.headerLineWraps(width: width, factor: factor)
        showsSavedStatus = MeetingPageLayout.showsSavedStatus(width: width, factor: factor)
        isRoomyRecordingBar = width >= MeetingPageMetrics.recordingBarRoomyWidth * factor
    }
}

/// The size of the pane that holds a meeting page, from the host that lays the page out. Zero where
/// no host says it.
private struct MeetingPageHostSizeKey: EnvironmentKey {
    static let defaultValue: CGSize = .zero
}

extension EnvironmentValues {
    var meetingPageHostSize: CGSize {
        get { self[MeetingPageHostSizeKey.self] }
        set { self[MeetingPageHostSizeKey.self] = newValue }
    }
}

/// One description of the page by its host. Every new description makes a new one.
final class MeetingPagePass {}

/// Holds the meeting page inside the reader that measures its pane. The reader runs for every width,
/// and it would create the whole page again each time. The page is created again only when the host
/// itself was described again, and it learns its width from the environment.
struct MeetingPageSlot<Page: View>: View, Equatable {
    let pass: MeetingPagePass
    /// Only for the first drawing of a page. Later sizes come through the environment.
    let size: CGSize
    @ViewBuilder let page: (CGSize) -> Page

    static func == (lhs: Self, rhs: Self) -> Bool { lhs.pass === rhs.pass }

    var body: some View { page(size) }
}

/// A measured width that no view observes.
@MainActor
private final class MeetingPageMeasuredWidth {
    var value: CGFloat
    init(_ value: CGFloat) { self.value = value }
}

/// Measures the page container and publishes its exact width through the environment. The width
/// starts at the size the page was created with, so the first drawing lays out at the right width,
/// as it did when the page kept that size in its own state. The exact width is reported back only
/// for the pages that still read it in their body. Every page gets its width class and height here.
/// A host that already knows the page's size hands it over, so the parts get the new width in the
/// same layout pass. Without one the measured width follows a pass later.
struct MeetingPageWidthPublisher: ViewModifier {
    let initialWidth: CGFloat
    let status: MeetingStatus
    let onWidth: (CGFloat) -> Void
    let onHeight: (CGFloat) -> Void
    let onWidthClass: (MeetingPageWidthClass) -> Void
    @Environment(\.meetingPageHostSize) private var hostSize
    @State private var width: CGFloat
    /// The last measured width, kept beside the drawing so that writing it draws nothing.
    @State private var measuredWidth: MeetingPageMeasuredWidth

    init(initialWidth: CGFloat,
         status: MeetingStatus,
         onWidth: @escaping (CGFloat) -> Void,
         onHeight: @escaping (CGFloat) -> Void,
         onWidthClass: @escaping (MeetingPageWidthClass) -> Void) {
        self.initialWidth = initialWidth
        self.status = status
        self.onWidth = onWidth
        self.onHeight = onHeight
        self.onWidthClass = onWidthClass
        _width = State(initialValue: initialWidth)
        _measuredWidth = State(initialValue: MeetingPageMeasuredWidth(initialWidth))
    }

    func body(content: Content) -> some View {
        let factor = TranscriberTheme.zoom.factor
        return content
            .environment(\.meetingPageWidth, hostSize.width > 0 ? hostSize.width : width)
            .onGeometryChange(for: CGSize.self) { geometry in
                geometry.size
            } action: { size in
                if abs(measuredWidth.value - size.width) > 0.5 {
                    measuredWidth.value = size.width
                    // Only a page without a host draws again for the measured width.
                    if hostSize.width <= 0 { width = size.width }
                }
                // Also for a step too small to keep, because it can cross a breakpoint.
                onWidthClass(MeetingPageWidthClass(width: size.width, factor: TranscriberTheme.zoom.factor))
                onWidth(size.width)
                onHeight(size.height)
            }
            // A finished page does not keep the exact width. When its recording resumes, the page
            // that does needs it, and the size itself does not change then.
            .onChange(of: status) { _, _ in onWidth(measuredWidth.value) }
            .onChange(of: factor, initial: true) { _, newFactor in
                onWidthClass(MeetingPageWidthClass(width: measuredWidth.value, factor: newFactor))
            }
    }
}

// MARK: - 2. PAGE WIDTHS AND FOLLOWERS

/// The widths of one meeting page at one page width. The formulas are the layout helpers' own, so a
/// width follower lays a part out exactly as the page did when it computed them in its body.
struct MeetingPageWidths {
    let blockWidth: CGFloat
    let railWidth: CGFloat
    let documentInset: CGFloat
    let documentColumn: CGFloat
    let finishedColumn: CGFloat
    let finishedTrailing: CGFloat
    /// The width the docked chat column takes beside the page, zero while it stands closed.
    let chatWidth: CGFloat

    init(pageWidth: CGFloat, status: MeetingStatus, railIsKnownEmpty: Bool, factor: CGFloat,
         chosenRailWidth: CGFloat? = nil, chatWidth: CGFloat = 0) {
        let block = MeetingPageLayout.blockWidth(page: pageWidth, factor: factor)
        let rail = MeetingPageLayout.contextRailWidth(width: block, status: status,
                                                      isKnownEmpty: railIsKnownEmpty, factor: factor,
                                                      chosenWidth: chosenRailWidth)
        // The room beside the trailing panes ends where the chat column begins, so the
        // document keeps its inset from the column as it keeps it from the rail.
        let trailing = rail + chatWidth
        let room = MeetingPageLayout.documentRoom(width: block, railWidth: trailing, factor: factor)
        let inset = MeetingPageLayout.titleLeadingInset(status: status, width: block, railWidth: trailing, factor: factor)
        blockWidth = block
        railWidth = rail
        documentInset = inset
        documentColumn = max(room - 2 * inset, 0)
        finishedColumn = MeetingPageLayout.finishedColumnWidth(pageWidth: block, railWidth: trailing, factor: factor)
        finishedTrailing = max(block - trailing, 0) - room
        self.chatWidth = chatWidth
    }
}

/// The column widths the document needs. A width step inside one layout class runs this follower
/// and the views it describes, and not the shell around them.
struct MeetingDocumentColumnWidths {
    let columnWidth: CGFloat
    let isCompact: Bool
    let isNarrow: Bool
    let handleRoom: CGFloat
    let railHidden: Bool
    /// Whether the finished notes page draws its three columns: outline, note and details pane.
    let isFinishedNotes: Bool
    /// Whether the outline pane stands beside the note.
    let showsOutline: Bool
    /// The width of the outline pane, or zero while it folds away as a menu over the note.
    let outlineWidth: CGFloat
    /// The width of the note column beside the outline and the details pane.
    let noteColumnWidth: CGFloat
    /// The width of the whole leading column beside the details pane.
    let leadingWidth: CGFloat
}

/// Reads the page width for the document, its notes editor and the column widths that follow it.
struct MeetingDocumentColumn<Content: View>: View {
    @Environment(\.meetingPageWidth) private var pageWidth
    @Environment(\.meetingRailChosenWidth) private var railChosenWidth
    @Environment(\.meetingChatBesideWidth) private var chatWidth
    let status: MeetingStatus
    let railIsKnownEmpty: Bool
    /// Whether the document is the finished notes page, which draws the outline beside the note.
    let isFinishedNotes: Bool
    /// Whether the document is the finished transcript page, whose rows take the whole page
    /// width between the page edges instead of the reading column.
    let isTranscript: Bool
    /// Whether the shown note has outline entries at all.
    let hasOutlineEntries: Bool
    let content: (MeetingDocumentColumnWidths) -> Content

    init(status: MeetingStatus, railIsKnownEmpty: Bool, isFinishedNotes: Bool = false,
         isTranscript: Bool = false, hasOutlineEntries: Bool = false,
         @ViewBuilder content: @escaping (MeetingDocumentColumnWidths) -> Content) {
        self.status = status
        self.railIsKnownEmpty = railIsKnownEmpty
        self.isFinishedNotes = isFinishedNotes
        self.isTranscript = isTranscript
        self.hasOutlineEntries = hasOutlineEntries
        self.content = content
    }

    var body: some View {
        let factor = TranscriberTheme.zoom.factor
        let widths = MeetingPageWidths(pageWidth: pageWidth, status: status,
                                       railIsKnownEmpty: railIsKnownEmpty, factor: factor,
                                       chosenRailWidth: railChosenWidth, chatWidth: chatWidth)
        let column = widths.finishedColumn
        let narrow = pageWidth > 0 && MeetingPageLayout.isNarrow(width: pageWidth, factor: factor)
        let finishedNotes = isFinishedNotes && !narrow
        let leading = max(widths.blockWidth - widths.railWidth - widths.chatWidth - widths.finishedTrailing, 0)
        let showsOutline = finishedNotes && MeetingNotesLayoutRules.showsOutline(
            pageWidth: leading, railWidth: 0,
            hasEntries: hasOutlineEntries, factor: factor)
        let outlineWidth = showsOutline ? MeetingNotesLayoutRules.outlineWidth(
            pageWidth: leading, railWidth: 0, factor: factor) : 0
        let noteWidth = finishedNotes ? MeetingNotesLayoutRules.noteWidth(
            pageWidth: leading, railWidth: 0,
            outlineWidth: outlineWidth, showsOutline: showsOutline, factor: factor) : column
        // On a narrow page the note column stands centred, so it gives up the page inset on
        // both sides instead of the narrower fluid gutter.
        let narrowColumn = isFinishedNotes && narrow
            ? min(column, max(pageWidth - 2 * MeetingNotesLayoutRules.columnInset(factor: factor), 0))
            : column
        // The transcript takes the whole page width between the page edges, so its column
        // follows the block the title row stands in and not the reading column the notes use.
        let documentWidth = isTranscript
            ? MeetingPageLayout.transcriptColumnWidth(pageWidth: pageWidth, factor: factor, chatWidth: chatWidth)
            : narrowColumn
        let widthsForDocument = MeetingDocumentColumnWidths(
            columnWidth: documentWidth,
            isCompact: narrow || column <= NotesEditorMetrics.narrowContentWidth * factor,
            isNarrow: narrow,
            handleRoom: MeetingPageLayout.handleRoom(inset: widths.documentInset, factor: factor),
            railHidden: widths.railWidth == 0,
            isFinishedNotes: finishedNotes,
            showsOutline: showsOutline,
            outlineWidth: outlineWidth,
            noteColumnWidth: noteWidth,
            leadingWidth: leading
        )
        content(widthsForDocument)
    }
}

/// Puts the header on its leading inset and its trailing page gutter as the page width changes.
struct MeetingHeaderColumn<Content: View>: View {
    @Environment(\.meetingPageWidth) private var pageWidth
    @Environment(\.meetingRailChosenWidth) private var railChosenWidth
    let status: MeetingStatus
    let railIsKnownEmpty: Bool
    let content: Content

    init(status: MeetingStatus, railIsKnownEmpty: Bool, @ViewBuilder content: () -> Content) {
        self.status = status
        self.railIsKnownEmpty = railIsKnownEmpty
        self.content = content()
    }

    var body: some View {
        let factor = TranscriberTheme.zoom.factor
        let widths = MeetingPageWidths(pageWidth: pageWidth, status: status,
                                       railIsKnownEmpty: railIsKnownEmpty, factor: factor, chosenRailWidth: railChosenWidth)
        content
            .padding(.leading, widths.documentInset)
            .padding(.trailing, MeetingPageLayout.headerHorizontalPadding(width: widths.blockWidth, factor: factor))
    }
}

/// Keeps a notice on the document column and its leading inset as the page width changes.
struct MeetingNoticeColumn<Content: View>: View {
    @Environment(\.meetingPageWidth) private var pageWidth
    @Environment(\.meetingRailChosenWidth) private var railChosenWidth
    let status: MeetingStatus
    let railIsKnownEmpty: Bool
    let content: Content

    init(status: MeetingStatus, railIsKnownEmpty: Bool, @ViewBuilder content: () -> Content) {
        self.status = status
        self.railIsKnownEmpty = railIsKnownEmpty
        self.content = content()
    }

    var body: some View {
        let widths = MeetingPageWidths(pageWidth: pageWidth, status: status,
                                       railIsKnownEmpty: railIsKnownEmpty,
                                       factor: TranscriberTheme.zoom.factor, chosenRailWidth: railChosenWidth)
        content
            .frame(width: widths.documentColumn, alignment: .leading)
            .padding(.leading, widths.documentInset)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Gives the media column its centred width as the page width changes. Over the transcript
/// the column is the transcript width, so a recording part choice stands over the rows it
/// belongs to instead of over the narrower reading column.
struct MeetingMediaColumnFrame: ViewModifier {
    @Environment(\.meetingPageWidth) private var pageWidth
    @Environment(\.meetingRailChosenWidth) private var railChosenWidth
    @Environment(\.meetingChatBesideWidth) private var chatWidth
    let status: MeetingStatus
    let railIsKnownEmpty: Bool
    let usesTranscriptColumn: Bool

    init(status: MeetingStatus, railIsKnownEmpty: Bool, usesTranscriptColumn: Bool = false) {
        self.status = status
        self.railIsKnownEmpty = railIsKnownEmpty
        self.usesTranscriptColumn = usesTranscriptColumn
    }

    func body(content: Content) -> some View {
        let widths = MeetingPageWidths(pageWidth: pageWidth, status: status,
                                       railIsKnownEmpty: railIsKnownEmpty,
                                       factor: TranscriberTheme.zoom.factor,
                                       chosenRailWidth: railChosenWidth, chatWidth: chatWidth)
        let width = usesTranscriptColumn
            ? MeetingPageLayout.transcriptColumnWidth(pageWidth: pageWidth,
                                                      factor: TranscriberTheme.zoom.factor, chatWidth: chatWidth)
            : widths.finishedColumn
        content
            .frame(width: width)
            .frame(maxWidth: .infinity, alignment: .center)
    }
}

/// Keeps the document tab row on the document column as the page width changes.
struct MeetingTabsRowColumn: View {
    @Environment(\.meetingPageWidth) private var pageWidth
    @Environment(\.meetingRailChosenWidth) private var railChosenWidth
    @Environment(\.meetingChatBesideWidth) private var chatWidth
    @Binding var selection: MeetingDocumentMode
    let isTabsDisabled: Bool
    let isTight: Bool
    let status: MeetingStatus
    let railIsKnownEmpty: Bool
    let actions: (MeetingDocumentMode) -> [TranscriberPageAction]

    init(selection: Binding<MeetingDocumentMode>, isTabsDisabled: Bool, isTight: Bool,
         status: MeetingStatus, railIsKnownEmpty: Bool,
         actions: @escaping (MeetingDocumentMode) -> [TranscriberPageAction]) {
        _selection = selection
        self.isTabsDisabled = isTabsDisabled
        self.isTight = isTight
        self.status = status
        self.railIsKnownEmpty = railIsKnownEmpty
        self.actions = actions
    }

    var body: some View {
        let widths = MeetingPageWidths(pageWidth: pageWidth, status: status,
                                       railIsKnownEmpty: railIsKnownEmpty,
                                       factor: TranscriberTheme.zoom.factor,
                                       chosenRailWidth: railChosenWidth, chatWidth: chatWidth)
        MeetingDocumentTabsRow(
            selection: $selection,
            columnWidth: widths.finishedColumn,
            isTabsDisabled: isTabsDisabled,
            isTight: isTight,
            actions: actions
        )
    }
}

/// Leaves the finished page its trailing room beside the right column.
struct MeetingFinishedPageColumn: ViewModifier {
    @Environment(\.meetingPageWidth) private var pageWidth
    @Environment(\.meetingRailChosenWidth) private var railChosenWidth
    @Environment(\.meetingChatBesideWidth) private var chatWidth
    let status: MeetingStatus
    let railIsKnownEmpty: Bool

    init(status: MeetingStatus, railIsKnownEmpty: Bool) {
        self.status = status
        self.railIsKnownEmpty = railIsKnownEmpty
    }

    func body(content: Content) -> some View {
        let widths = MeetingPageWidths(pageWidth: pageWidth, status: status,
                                       railIsKnownEmpty: railIsKnownEmpty,
                                       factor: TranscriberTheme.zoom.factor,
                                       chosenRailWidth: railChosenWidth, chatWidth: chatWidth)
        content.padding(.trailing, widths.finishedTrailing)
    }
}

/// Reads the width of the finished page's right column for the pane that stands in it, so
/// the pane takes exactly the frame width instead of its own fluid width.
struct MeetingFinishedPaneWidth<Content: View>: View {
    @Environment(\.meetingPageWidth) private var pageWidth
    @Environment(\.meetingRailChosenWidth) private var railChosenWidth
    let status: MeetingStatus
    let railIsKnownEmpty: Bool
    let content: (CGFloat) -> Content

    init(status: MeetingStatus, railIsKnownEmpty: Bool, @ViewBuilder content: @escaping (CGFloat) -> Content) {
        self.status = status
        self.railIsKnownEmpty = railIsKnownEmpty
        self.content = content
    }

    var body: some View {
        let widths = MeetingPageWidths(pageWidth: pageWidth, status: status,
                                       railIsKnownEmpty: railIsKnownEmpty,
                                       factor: TranscriberTheme.zoom.factor, chosenRailWidth: railChosenWidth)
        content(widths.railWidth)
    }
}

/// Gives the finished page's right column its width as the page width changes.
struct MeetingFinishedRailFrame: ViewModifier {
    @Environment(\.meetingPageWidth) private var pageWidth
    @Environment(\.meetingRailChosenWidth) private var railChosenWidth
    let status: MeetingStatus
    let railIsKnownEmpty: Bool

    init(status: MeetingStatus, railIsKnownEmpty: Bool) {
        self.status = status
        self.railIsKnownEmpty = railIsKnownEmpty
    }

    func body(content: Content) -> some View {
        let widths = MeetingPageWidths(pageWidth: pageWidth, status: status,
                                       railIsKnownEmpty: railIsKnownEmpty,
                                       factor: TranscriberTheme.zoom.factor, chosenRailWidth: railChosenWidth)
        content
            .frame(width: widths.railWidth)
            .frame(maxHeight: .infinity, alignment: .top)
    }
}

/// The scroll viewport of the page. The viewport's height still comes from a geometry reader, so
/// the first drawing already has the height the page fits in. The page's content is handed in
/// ready made, so a width step only lays it out again and does not describe the parts once more.
struct MeetingScrollFrame<Content: View>: View {
    let content: Content
    let scrollsAsWhole: Bool
    let coordinateSpace: String
    let onViewportHeight: (CGFloat) -> Void

    var body: some View {
        GeometryReader { viewport in
            ScrollView {
                content
                    // Exactly the window's height, so the document scrolls inside, until the page
                    // scrolls as a whole and every part takes the height it asks for.
                    // The width is the one the scroll view offers, never a fixed one: with scroll bars set
                    // to always show, a fixed width and the bar together stand wider than the window.
                    .frame(height: scrollsAsWhole ? nil : viewport.size.height, alignment: .topLeading)
                    .frame(minWidth: 0, maxWidth: .infinity, minHeight: viewport.size.height, alignment: .topLeading)
                    .coordinateSpace(name: coordinateSpace)
                    .background(MeetingPageWheelPass())
                    .background(TranscriberOverlayScroller())
            }
            .scrollBounceBehavior(.basedOnSize)
            .onChange(of: viewport.size.height, initial: true) { _, height in onViewportHeight(height) }
        }
    }
}

/// The recording layout switch in the path bar. It follows the page width itself, so a width step
/// never describes the path bar's shell again.
struct MeetingPathBarRecordingControls: View {
    @Environment(\.meetingPageWidth) private var pageWidth
    let meeting: MeetingRecord
    @Binding var recordingLayout: RecordingLayoutMode
    @Binding var narrowPane: RecordingLayoutMode?

    init(meeting: MeetingRecord, recordingLayout: Binding<RecordingLayoutMode>,
         narrowPane: Binding<RecordingLayoutMode?>) {
        self.meeting = meeting
        _recordingLayout = recordingLayout
        _narrowPane = narrowPane
    }

    private var shownLayout: RecordingLayoutMode {
        let factor = TranscriberTheme.zoom.factor
        if MeetingPageLayout.recordingFallsBackToSinglePane(width: pageWidth, factor: factor),
           let narrowPane {
            return narrowPane
        }
        return RecordingLayoutMode.effective(recordingLayout, width: pageWidth, factor: factor)
    }

    var body: some View {
        let factor = TranscriberTheme.zoom.factor
        let narrow = MeetingPageLayout.recordingFallsBackToSinglePane(width: pageWidth, factor: factor)
        TranscriberSegmentedControl(
            options: RecordingLayoutMode.choices(width: pageWidth, factor: factor),
            selection: Binding(
                get: { shownLayout },
                set: { picked in
                    if narrow {
                        narrowPane = picked
                    } else {
                        narrowPane = nil
                        recordingLayout = picked
                    }
                }
            ),
            accessibilityLabel: "Recording layout",
            size: .compact,
            title: { narrow ? $0.paneTitle : "" },
            symbol: { narrow ? nil : $0.symbol },
            accessibilityTitle: { narrow ? $0.paneTitle : $0.title }
        )
        .fixedSize()
    }
}

// MARK: - 3. PART SHELLS

/// One part of the meeting page, described again only when its inputs change. A step of a resize
/// changes no input of the parts that stand still, so their bodies and closure trees are not run
/// again. What follows the width is applied outside this shell or by a small follower view. The
/// closure runs in this shell's own body, which is how it reads the page's observable sources live.
struct MeetingPartShell<Inputs: Equatable, Content: View>: View, Equatable {
    let part: PerformanceCounters.Name
    let inputs: Inputs
    let counterScope: String
    @ViewBuilder let content: (Inputs) -> Content

    nonisolated static func == (left: Self, right: Self) -> Bool {
        return left.inputs == right.inputs
    }

    var body: some View {
        let _ = PerformanceCounters.count(part, scope: counterScope)
        let _ = PerformanceCounters.count(.meetingPartRuns, scope: counterScope)
        content(inputs)
    }
}

extension PerformanceCounters.Name {
    /// The whole meeting page was described again.
    static let meetingPageRuns = PerformanceCounters.Name(rawValue: "meetingPageRuns")
    /// The tab row over a meeting document was described again.
    static let meetingTabsRuns = PerformanceCounters.Name(rawValue: "meetingTabsRuns")
    /// A shell of the meeting page was described again.
    static let meetingPartRuns = PerformanceCounters.Name(rawValue: "meetingPartRuns")
    /// The document of the meeting page, with the notes editor or the transcript, was described again.
    static let meetingDocumentRuns = PerformanceCounters.Name(rawValue: "meetingDocumentRuns")
    /// The header of the meeting page was described again.
    static let meetingHeaderRuns = PerformanceCounters.Name(rawValue: "meetingHeaderRuns")
    /// The media of the finished meeting page, with the tabs row, was described again.
    static let meetingMediaRuns = PerformanceCounters.Name(rawValue: "meetingMediaRuns")
    /// The path bar of the meeting page was described again.
    static let meetingPathBarRuns = PerformanceCounters.Name(rawValue: "meetingPathBarRuns")
}

// MARK: - 4. INPUTS

/// The chosen recording parts of the open meeting, as a value two page descriptions compare.
struct MeetingRecordingSelection: Equatable {
    let meetingID: Int64?
    let parts: [MeetingRecordingPart]
    let chosenPart: String?

    init(recordingParts: (meetingID: Int64, parts: [MeetingRecordingPart])?, chosenPart: String?) {
        meetingID = recordingParts?.meetingID
        parts = recordingParts?.parts ?? []
        self.chosenPart = chosenPart
    }
}

/// The header of the finished or live meeting page, with the people control, the folder chip and
/// the linked meetings line.
struct MeetingHeaderInputs: Equatable {
    /// How often the library let its pages draw again with equal rows, because something beside the
    /// rows changed that no page can observe, such as whether a meeting can be transcribed again.
    let announcements: Int
    let meeting: MeetingRecord
    let editableTitle: String
    let meetingLinks: MeetingLinks
    let contextRail: ContextRailModel
    let contextRailMeetingID: Int64?
    let peopleNames: [String]
    let peopleLoaded: Bool
    let showsPeopleSheet: Bool
    let showNewFolderPrompt: Bool
    let newFolderName: String
    let openScreenVideoMeetingID: Int64?
    let pageContentHeight: CGFloat
    let recordingSelection: MeetingRecordingSelection
    let showsMyNotes: Bool
    let hasPageWidth: Bool
    let isNarrow: Bool
    let headerLineWraps: Bool
    let savedRecordingPath: String?
    /// Whether the person asked to keep this meeting's audio, for the control on the date line.
    let keepsAudio: Bool
    /// Goes up when a keep choice changes, so the header redraws its keep control.
    let audioCleanupRevision: Int
}

/// The media above the finished meeting's document: the audio player, the screen recording card
/// and the docked player's parts, with the tabs row.
struct MeetingMediaInputs: Equatable {
    let announcements: Int
    let meeting: MeetingRecord
    let playback: MeetingPlaybackModel
    let recordingSelection: MeetingRecordingSelection
    let unreadableRecordingPath: String?
    let pageContentHeight: CGFloat
    let documentMode: MeetingDocumentMode
    let isEditingTranscript: Bool
    let showsMyNotes: Bool
    let quoteTurn: TranscriptQuoteTurn?
    let isSummarizing: Bool
    let isSplitting: Bool
    let pendingTemplateID: String
    let openScreenVideoMeetingID: Int64?
    let railIsKnownEmpty: Bool
    /// The recording while its file is on disk. A file that appears or goes away changes no record,
    /// so the page looks each time it is described.
    let savedRecordingPath: String?

    nonisolated static func == (left: Self, right: Self) -> Bool {
        left.announcements == right.announcements
            && left.meeting == right.meeting
            && left.playback === right.playback
            && left.recordingSelection == right.recordingSelection
            && left.unreadableRecordingPath == right.unreadableRecordingPath
            && left.pageContentHeight == right.pageContentHeight
            && left.documentMode == right.documentMode
            && left.isEditingTranscript == right.isEditingTranscript
            && left.showsMyNotes == right.showsMyNotes
            && left.quoteTurn == right.quoteTurn
            && left.isSummarizing == right.isSummarizing
            && left.isSplitting == right.isSplitting
            && left.pendingTemplateID == right.pendingTemplateID
            && left.openScreenVideoMeetingID == right.openScreenVideoMeetingID
            && left.railIsKnownEmpty == right.railIsKnownEmpty
            && left.savedRecordingPath == right.savedRecordingPath
    }
}

/// The document of the finished meeting: the notes editor or the transcript pane, with their
/// editing state, find bar, speaker names and context.
struct MeetingDocumentInputs: Equatable {
    let announcements: Int
    let meeting: MeetingRecord
    let documentMode: MeetingDocumentMode
    let showsMyNotes: Bool
    let summaryEdited: Bool
    let addingNotes: Bool
    let isSummarizing: Bool
    let showsImportedNotes: Bool
    let notesSearchTerms: [String]
    let notesSaveStatus: NotesSavedStatus
    let editableNotes: String
    let editableTranscript: String
    let transcriptEditorTextHeight: CGFloat
    let pageContentHeight: CGFloat
    let pageViewportHeight: CGFloat
    let documentTop: CGFloat
    /// The height the transcript with its open speaker lanes asks for under the tabs.
    let transcriptNeed: CGFloat
    let speakerNames: MeetingSpeakerNamesModel?
    let droppedSpeakerNames: MeetingDroppedSpeakerNamesModel?
    let transcriptBuiltFor: Int64?
    let transcriptSeekRequest: TranscriptSeekRequest?
    let searchFindQuery: String?
    let transcriptFindFocus: Int
    let transcriptEdit: TranscriptEdit?
    let isSplitting: Bool
    let manualNotesEditor: NotesEditorHandle
    let summaryEditor: NotesEditorHandle
    let contextRail: ContextRailModel
    let contextRailMeetingID: Int64?
    let recordingSelection: MeetingRecordingSelection
    let unreadableRecordingPath: String?
    let playback: MeetingPlaybackModel
    let playerRenderPreview: MeetingPlayerRenderPreview?
    let notesEditorRender: NotesEditorRenderState?
    let peopleNames: [String]
    let railIsKnownEmpty: Bool
    let savedRecordingPath: String?
    /// The notes to show, with an edit the store refused or has not written yet. The controller that
    /// keeps those edits cannot be observed.
    let shownNotes: String
    /// The seconds of the open proof pane, whose time the editor draws marked while it stands.
    let proofSeconds: Int?
    /// The line of the heading the editor reports at the top of its view, for the
    /// outline beside it. The line names the heading itself among repeated headings.
    let outlineCurrentHeadingLine: Int?
    /// The latest request to bring an outline entry to the top of the notes.
    let outlineScrollRequest: MeetingOutlineScrollRequest?
    /// The lines from chat still waiting in this meeting's notes.
    let noteSuggestions: [MeetingChatSuggestion]
    /// Why a keep failed to save, by the turn of the card it belongs to.
    let suggestionErrors: [UUID: String]

    nonisolated static func == (left: Self, right: Self) -> Bool {
        left.announcements == right.announcements
            && left.meeting == right.meeting
            && left.documentMode == right.documentMode
            && left.showsMyNotes == right.showsMyNotes
            && left.summaryEdited == right.summaryEdited
            && left.addingNotes == right.addingNotes
            && left.isSummarizing == right.isSummarizing
            && left.showsImportedNotes == right.showsImportedNotes
            && left.notesSearchTerms == right.notesSearchTerms
            && left.notesSaveStatus == right.notesSaveStatus
            && left.editableNotes == right.editableNotes
            && left.editableTranscript == right.editableTranscript
            && left.transcriptEditorTextHeight == right.transcriptEditorTextHeight
            && left.pageContentHeight == right.pageContentHeight
            && left.pageViewportHeight == right.pageViewportHeight
            && left.documentTop == right.documentTop
            && left.transcriptNeed == right.transcriptNeed
            && left.speakerNames === right.speakerNames
            && left.droppedSpeakerNames === right.droppedSpeakerNames
            && left.transcriptBuiltFor == right.transcriptBuiltFor
            && left.transcriptSeekRequest == right.transcriptSeekRequest
            && left.searchFindQuery == right.searchFindQuery
            && left.transcriptFindFocus == right.transcriptFindFocus
            && left.transcriptEdit === right.transcriptEdit
            && left.isSplitting == right.isSplitting
            && left.manualNotesEditor === right.manualNotesEditor
            && left.summaryEditor === right.summaryEditor
            && left.contextRail == right.contextRail
            && left.contextRailMeetingID == right.contextRailMeetingID
            && left.recordingSelection == right.recordingSelection
            && left.unreadableRecordingPath == right.unreadableRecordingPath
            && left.playback === right.playback
            && left.playerRenderPreview == right.playerRenderPreview
            && left.notesEditorRender == right.notesEditorRender
            && left.peopleNames == right.peopleNames
            && left.railIsKnownEmpty == right.railIsKnownEmpty
            && left.savedRecordingPath == right.savedRecordingPath
            && left.shownNotes == right.shownNotes
            && left.proofSeconds == right.proofSeconds
            && left.noteSuggestions == right.noteSuggestions
            && left.suggestionErrors == right.suggestionErrors
            // The current heading line is left out on purpose: the outline beside the
            // document reads it as page state, so a heading change while scrolling
            // redraws the pane and not the whole document shell.
            && left.outlineScrollRequest == right.outlineScrollRequest
    }
}

/// The path bar above the meeting page, with its neighbour buttons or its recording layout switch.
struct MeetingPathBarInputs: Equatable {
    let announcements: Int
    let meeting: MeetingRecord
    let isEditingTranscript: Bool
    let recordingLayout: RecordingLayoutMode
    let narrowPane: RecordingLayoutMode?
}
