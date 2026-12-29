// ───────────────────────────────────────────────────────────────
// MODULE: Folder Drag Views
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// How the pages and the sidebar take part in a drag of a meeting or folder: the start of a drag
// on a row, the one place where rows register their frame, the plate and line over the window and
// the words of the bar.
import AppKit
import SwiftUI
import TranscriberCore

// MARK: - 1. SOURCE
private struct FolderDragSourceModifier: ViewModifier {
    let source: FolderDragSession.Source
    let title: String
    let session: FolderDragSession
    let onBegin: () -> Void

    func body(content: Content) -> some View {
        content
            .opacity(session.heldMark(source.item).isHeld ? TranscriberTheme.opacityMedium : 1)
            // Simultaneous, so the row's own click, double click and menu work as before.
            .simultaneousGesture(DragGesture(minimumDistance: FolderDragMetrics.startDistance)
                .onChanged { _ in
                    if session.begin(source, title: title) { onBegin() }
                })
    }
}

extension View {
    /// The row can be picked up and dragged, and draws faint while it is.
    func folderDragSource(_ source: FolderDragSession.Source, title: String, session: FolderDragSession,
                          onBegin: @escaping () -> Void = {}) -> some View {
        modifier(FolderDragSourceModifier(source: source, title: title, session: session, onBegin: onBegin))
    }

    /// Registers this row's frame with a running drag. Nothing is added to a row while no drag
    /// runs, so a list at rest costs what it did.
    func folderDropPlate(session: FolderDragSession, _ plate: @escaping () -> FolderDropPlate) -> some View {
        background { FolderDropPlateGate(session: session, plate: plate) }
    }
}

private struct FolderDropPlateGate: View {
    let session: FolderDragSession
    let plate: () -> FolderDropPlate

    var body: some View {
        if session.isHeld {
            FolderDropAnchor(session: session, plate: plate())
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - 2. ANCHOR
/// An empty view behind a row. Its frame and visible part, read from AppKit, are where the drag
/// finds the row, also after a scroll.
final class FolderDropAnchorView: NSView {
    var plate: FolderDropPlate
    private weak var session: FolderDragSession?

    init(session: FolderDragSession, plate: FolderDropPlate) {
        self.session = session
        self.plate = plate
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not used") }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if window == nil { session?.unregister(self) } else { session?.register(self) }
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        session?.setNeedsResolve()
    }

    override func setFrameOrigin(_ newOrigin: NSPoint) {
        super.setFrameOrigin(newOrigin)
        session?.setNeedsResolve()
    }
}

private struct FolderDropAnchor: NSViewRepresentable {
    let session: FolderDragSession
    let plate: FolderDropPlate

    func makeNSView(context: Context) -> FolderDropAnchorView {
        FolderDropAnchorView(session: session, plate: plate)
    }

    func updateNSView(_ view: FolderDropAnchorView, context: Context) {
        view.plate = plate
    }
}

// MARK: - 3. OVER THE WINDOW
/// The plate under the pointer and the line of a new folder order, above every part of the window.
struct FolderDragOverlay: View {
    let session: FolderDragSession

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                FolderDragCanvas(session: session)
                if let held = session.held, let canvas = session.canvas {
                    if let line = session.line {
                        let start = canvas.convert(line.origin, from: nil)
                        TranscriberDropLine()
                            .frame(width: line.width)
                            .offset(x: start.x, y: start.y - rem(TranscriberListMetrics.dropLineHeight) / 2)
                    }
                    plate(held, at: canvas.convert(session.pointer, from: nil), in: proxy.size)
                }
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func plate(_ held: FolderDragSession.Held, at point: CGPoint, in size: CGSize) -> some View {
        let glyph: TranscriberPhosphorName
        if case .folder = held.source { glyph = .folderSimple } else { glyph = .waveform }
        let reach = FolderDragMetrics.plateReach
        let inset = TranscriberTheme.spacing8
        let words = detail
        // A plate with words about a row hangs under the pointer, clear of the row it names.
        let drop = words == nil ? nil : TranscriberTheme.spacing16
        return TranscriberDragPlate(title: held.title, glyph: glyph, detail: words)
            .alignmentGuide(.leading) { dimensions in
                -max(inset, min(point.x + reach - dimensions.width, size.width - dimensions.width - inset))
            }
            .alignmentGuide(.top) { dimensions in
                -max(0, min(point.y + (drop ?? -dimensions.height / 2), size.height - dimensions.height))
            }
    }

    /// A sidebar row and the free room of an empty folder have no cells for the words, so the
    /// plate carries them.
    private var detail: String? {
        guard let target = session.target, target.surface != .page else { return nil }
        return FolderDragRules.spoken(session.verdict, spot: target, folders: session.library?.folders() ?? [])
    }
}

/// The view whose own coordinates the overlay draws in.
private struct FolderDragCanvas: NSViewRepresentable {
    let session: FolderDragSession

    func makeNSView(context: Context) -> CanvasView {
        let view = CanvasView()
        session.canvas = view
        return view
    }

    func updateNSView(_ view: CanvasView, context: Context) { session.canvas = view }

    final class CanvasView: NSView {
        override var isFlipped: Bool { true }
        override func hitTest(_ point: NSPoint) -> NSView? { nil }
    }
}

// MARK: - 4. LIFE OF THE PAGE
/// Gives the drag the library of this window and ends it when what it came from leaves the screen.
private struct FolderDragLifeModifier: ViewModifier {
    let appState: AppState
    let controller: TranscriberController

    private var place: [String] {
        ["\(appState.selectedTab)", "\(appState.meetingsNavigationState)", "\(appState.showsMeetingDocument)",
         "\(appState.isSearchActive)"]
    }

    func body(content: Content) -> some View {
        content
            .onAppear { appState.folderDrag.connect(appState: appState, controller: controller) }
            .onDisappear { appState.folderDrag.end(.viewGone) }
            .onChange(of: place) { appState.folderDrag.end(.viewGone) }
            .onChange(of: appState.folders) { appState.folderDrag.checkHeld() }
            .onChange(of: appState.folderBrowserMeetings) { appState.folderDrag.checkHeld() }
    }
}

extension View {
    /// The window's own part of a drag: its overlay and the endings the window causes.
    func folderDragWindow(appState: AppState, controller: TranscriberController) -> some View {
        overlay { FolderDragOverlay(session: appState.folderDrag) }
            .modifier(FolderDragLifeModifier(appState: appState, controller: controller))
    }
}

extension FolderDragSession {
    func connect(appState: AppState, controller: TranscriberController) {
        library = FolderDragLibrary(
            folders: { [weak appState] in appState?.folders ?? [] },
            meetings: { [weak appState] in appState?.folderBrowserMeetings ?? [] },
            move: { [weak controller] in controller?.moveMeeting(id: $0, toFolder: $1) },
            reorder: { [weak controller] in controller?.reorderFolders(ids: $0, moved: $1) })
    }
}

// MARK: - 5. BAR
/// The words of the action bar while a drag runs, in place of its own actions.
struct FolderDragBar<Content: View>: View {
    let session: FolderDragSession
    let title: String
    var titleSymbol: TranscriberPhosphorName? = nil
    @ViewBuilder let content: () -> Content

    var body: some View {
        if session.isHeld {
            // The close slot stands last with its Escape key, after what a release does.
            TranscriberActionBar(title: title, titleSymbol: titleSymbol, hintLabel: "Drop to move",
                                 hintIsNote: true, showsActions: false,
                                 onClose: { session.cancelForEscape() }, closeLabel: "Cancel")
                .transcriberWindowDragArea()
        } else {
            content()
        }
    }
}
