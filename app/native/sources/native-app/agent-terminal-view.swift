// ───────────────────────────────────────────────────────────────
// MODULE: Agent Terminal View
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Darwin
import TranscriberCore
import Observation
import SwiftTerm
import SwiftUI

/// Owns the one shell of the Agent terminal. The dashboard builds a fresh screen each time the
/// operator switches tabs, so the terminal view lives here and the screen only hosts it. The
/// session holds no terminal and no process until `start` runs, and `start` runs only from a click.
@MainActor @Observable
final class AgentTerminalSession: NSObject, LocalProcessTerminalViewDelegate {
    enum State: Equatable {
        case idle
        case running
        case exited(Int32?)
    }

    static let shared = AgentTerminalSession()

    private(set) var state: State = .idle
    /// Set when private mode had to escalate past SIGHUP to end a stubborn shell.
    private(set) var shellWasStillRunning = false
    /// The surface showing this session's terminal view, such as the Terminal page or the chat
    /// window. One terminal view can stand in one place at a time, so the surface that shows it
    /// keeps it and the other surface says where it is instead of taking it.
    private(set) var hostSurfaceName: String?
    /// Bumped when the host changes, so a surface showing the notice re-reads the host.
    private(set) var hostRevision = 0
    @ObservationIgnored private(set) var terminalView: LocalProcessTerminalView?
    /// The font SwiftTerm picked for the current view at 100%, the base every zoom scales from.
    @ObservationIgnored private var baseFont: NSFont?
    /// The policy whose private mode ends this session. Passing one in keeps a test off the shared policy.
    @ObservationIgnored private let privacyPolicy: ContentPrivacy
    @ObservationIgnored private let notificationCenter: NotificationCenter
    @ObservationIgnored private var observerTokens: [NSObjectProtocol] = []
    /// The delayed kill that follows SIGHUP when a shell ignores it.
    @ObservationIgnored private var privateModeKillTask: Task<Void, Never>?
    @ObservationIgnored private var privateModeForegroundGroup: pid_t?
    @ObservationIgnored private var privateModeShellPid: pid_t?
    /// How long private mode waits after SIGHUP before force-ending a shell.
    static let privateModeHangupGraceMilliseconds = 500

    init(privacyPolicy: ContentPrivacy = .shared, notificationCenter: NotificationCenter = .default) {
        self.privacyPolicy = privacyPolicy
        self.notificationCenter = notificationCenter
        super.init()
        // Quitting the app hangs the shell up, so an agent never outlives the window that showed it.
        observerTokens.append(notificationCenter.addObserver(
            forName: NSApplication.willTerminateNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.hangUp() }
        })
        // Private mode turns the terminal off, so a running shell ends in the same turn the
        // mode changes, wherever its window is. The session observes the policy itself, so
        // the end does not depend on the terminal screen being visible.
        observerTokens.append(notificationCenter.addObserver(
            forName: ContentPrivacy.didChangeNotification, object: nil, queue: .main
        ) { [weak self] notification in
            MainActor.assumeIsolated {
                guard let policy = notification.object as? ContentPrivacy,
                      let self, policy === self.privacyPolicy else { return }
                self.endForPrivateMode(privateMode: policy.isEnabled)
            }
        })
    }

    isolated deinit {
        for token in observerTokens { notificationCenter.removeObserver(token) }
    }

    func dispose() {
        for token in observerTokens { notificationCenter.removeObserver(token) }
        observerTokens.removeAll()
        privateModeKillTask?.cancel()
        privateModeKillTask = nil
    }

    /// Starts the shell of the plan in a new terminal view, replacing one that has exited.
    func start(plan: AgentTerminalLaunchPlan) {
        guard state != .running else { return }
        #if DEBUG
        // Terminal choke point: the shell process is never started in bot mode; the click
        // classifier answers the stand-in, and this guard covers every other entry.
        if BotSafetyCore.isActive {
            _ = BotSafetyCore.record(.terminal, plan.executable,
                                     action: "would start the terminal shell \(plan.executable); no process was started",
                                     refused: false)
            return
        }
        #endif
        privateModeKillTask?.cancel()
        privateModeKillTask = nil
        privateModeForegroundGroup = nil
        privateModeShellPid = nil
        shellWasStillRunning = false
        let view = LocalProcessTerminalView(frame: NSRect(x: 0, y: 0, width: 800, height: 500))
        view.processDelegate = self
        terminalView = view
        baseFont = view.font
        applyZoom(TranscriberTheme.zoom.factor)
        state = .running
        view.startProcess(
            executable: plan.executable, args: plan.arguments,
            environment: plan.childEnvironment, currentDirectory: plan.workingDirectory)
    }

    /// Claims this surface as the one showing the terminal view. False while another surface shows
    /// it, so the caller leaves its container empty and says where the shell is.
    func beginHosting(surface: String) -> Bool {
        guard hostSurfaceName == nil || hostSurfaceName == surface else { return false }
        if hostSurfaceName != surface {
            hostSurfaceName = surface
            hostRevision += 1
        }
        return true
    }

    /// Gives the terminal view up when its surface leaves, so the other surface can show it next.
    func releaseHosting(surface: String) {
        guard hostSurfaceName == surface else { return }
        hostSurfaceName = nil
        hostRevision += 1
    }

    /// Sends one meeting's number or quoted title to the running process, exactly as typed words
    /// would arrive and never with a newline. The text is made by the one drop rule, and it goes
    /// inside bracketed paste when the program asked for it. False while nothing runs, so a drop
    /// on an idle or ended shell inserts nothing.
    func insertMeetingText(choice: TerminalInsertChoice, id: Int64, title: String,
                           sharing: MeetingSharingState = .unknown) -> Bool {
        guard state == .running, let view = terminalView else { return false }
        let bracketed = view.terminalStateSnapshot().bracketedPasteMode
        view.send(TerminalDropText.insertionBytes(for: choice, id: id, title: title, bracketedPaste: bracketed,
                                                  sharing: sharing))
        return true
    }

    /// Gives the keyboard to the terminal view, so the person can press Return themselves after
    /// an insert from the list. A view without a window keeps the focus where it is.
    func focusTerminal() {
        guard let view = terminalView, let window = view.window else { return }
        window.makeFirstResponder(view)
    }

    /// Sizes the terminal font to the zoom. Only the font changes: the view and its process stay, and
    /// SwiftTerm recomputes the cell grid and tells the shell its new size, so the output reflows.
    /// The font setter clears any selection, so it runs only when the font really differs.
    func applyZoom(_ factor: CGFloat) {
        guard let view = terminalView, let baseFont else { return }
        let size = TranscriberTheme.textSize(baseFont.pointSize, factor: factor)
        let target = size == baseFont.pointSize
            ? baseFont
            : NSFont(descriptor: baseFont.fontDescriptor, size: size) ?? baseFont
        if view.font != target {
            view.font = target
        }
    }

    /// Sends the hangup a closing terminal window would send. An interactive shell ignores SIGTERM
    /// and exits on SIGHUP, taking its jobs with it.
    func hangUp() {
        guard state == .running, let pid = terminalView?.process.shellPid, pid > 0 else { return }
        kill(pid, SIGHUP)
    }

    /// Ends a running shell when private mode turns on. The flag comes from the privacy
    /// policy at the call site, so a turn-off notification never ends a shell by mistake
    /// and a test passes the flag without touching the shared policy. A shell that ignores
    /// the hangup is force-ended after a short wait so private mode leaves no live shell.
    func endForPrivateMode(privateMode: Bool) {
        guard privateMode else {
            privateModeKillTask?.cancel()
            privateModeKillTask = nil
            privateModeForegroundGroup = nil
            privateModeShellPid = nil
            shellWasStillRunning = false
            return
        }
        guard state == .running else { return }
        guard let pid = terminalView?.process.shellPid, pid > 0 else { return }
        let foregroundGroup = foregroundProcessGroup()
        privateModeShellPid = pid
        privateModeForegroundGroup = foregroundGroup
        hangUp()
        privateModeKillTask?.cancel()
        privateModeKillTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(Self.privateModeHangupGraceMilliseconds))
            guard !Task.isCancelled, let self else { return }
            self.privateModeKillTask = nil
            self.privateModeForegroundGroup = nil
            self.privateModeShellPid = nil
            if self.endPrivateModeTargets(shellPid: pid, foregroundGroup: foregroundGroup) {
                self.shellWasStillRunning = true
            }
        }
    }

    /// The terminal's foreground process group from the pseudo terminal. An interactive shell
    /// with job control puts its foreground job in a group of its own, outside the shell group.
    private func foregroundProcessGroup() -> pid_t? {
        guard let process = terminalView?.process,
              case .success(let descriptor?) = process.duplicatePrimaryDescriptor() else { return nil }
        defer { close(descriptor) }
        let group = tcgetpgrp(descriptor)
        return group > 0 ? group : nil
    }

    /// Sends SIGKILL to the shell's own group and to its foreground job group. The shell may
    /// already have exited from the hangup while the foreground job kept the terminal open, so
    /// the saved process id and foreground group are used without requiring a live shell id.
    private func endPrivateModeTargets(shellPid: pid_t, foregroundGroup: pid_t?) -> Bool {
        var groups: Set<pid_t> = [shellPid]
        if let foregroundGroup, foregroundGroup > 0 {
            groups.insert(foregroundGroup)
        }
        var signaled = false
        for group in groups {
            if kill(-group, SIGKILL) == 0 {
                signaled = true
            } else if kill(group, SIGKILL) == 0 {
                signaled = true
            }
        }
        return signaled
    }

    func sizeChanged(source: LocalProcessTerminalView, newCols: Int, newRows: Int) {}

    func setTerminalTitle(source: LocalProcessTerminalView, title: String) {}

    func hostCurrentDirectoryUpdate(source: TerminalView, directory: String?) {}

    func processTerminated(source: TerminalView, exitCode: Int32?) {
        guard source === terminalView else { return }
        if privacyPolicy.isEnabled,
           let foreground = privateModeForegroundGroup,
           let shell = privateModeShellPid, foreground != shell {
            // The shell ended from the hangup and its foreground job may not have, so the pending
            // escalation stays. The exit code says nothing about the job: zsh answers a hangup
            // with exit code 1, where sh ends by the signal and gives none.
        } else if exitCode != nil || !privacyPolicy.isEnabled {
            privateModeKillTask?.cancel()
            privateModeKillTask = nil
            privateModeForegroundGroup = nil
            privateModeShellPid = nil
            shellWasStillRunning = false
        } else {
            privateModeKillTask?.cancel()
            privateModeKillTask = nil
            privateModeForegroundGroup = nil
            privateModeShellPid = nil
        }
        state = .exited(exitCode)
    }

    func processFailedToStart(source: TerminalView, error: LocalProcessError) {
        guard source === terminalView else { return }
        state = .exited(nil)
    }
}

/// Shows the session's terminal view inside SwiftUI. The terminal view is the session's and not
/// this wrapper's, so leaving the tab and coming back shows the same shell. The wrapper names its
/// surface, because the page and the chat window can both want the one view: the first surface
/// keeps it, and the other leaves its container empty for the screen's notice to explain.
struct AgentTerminalView: NSViewRepresentable {
    let session: AgentTerminalSession
    /// The surface this wrapper stands in, such as the Terminal page or the chat window.
    var surface: String = "Terminal page"
    // A stored property, read when the parent builds this value, so a zoom change reaches
    // updateNSView. A read inside updateNSView alone would not be tracked.
    var zoom: CGFloat = TranscriberTheme.zoom.factor

    final class Coordinator {
        var session: AgentTerminalSession
        var surface: String

        init(session: AgentTerminalSession, surface: String) {
            self.session = session
            self.surface = surface
        }

        /// Takes a new session and surface over from a reused container, giving the old
        /// session up first so no shell believes this surface still shows it.
        @MainActor func adopt(session: AgentTerminalSession, surface: String) {
            guard self.session !== session || self.surface != surface else { return }
            self.session.releaseHosting(surface: self.surface)
            self.session = session
            self.surface = surface
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(session: session, surface: surface)
    }

    static func dismantleNSView(_ nsView: NSView, coordinator: Coordinator) {
        coordinator.session.releaseHosting(surface: coordinator.surface)
    }

    func makeNSView(context: Context) -> NSView {
        let container = NSView()
        attach(to: container)
        session.applyZoom(zoom)
        return container
    }

    func updateNSView(_ container: NSView, context: Context) {
        // A reused container keeps its coordinator, so a different session handed to it
        // gives the old session up before the new one claims this surface.
        context.coordinator.adopt(session: session, surface: surface)
        attach(to: container)
        session.applyZoom(zoom)
    }

    /// Removes every view in the container except the one kept, or every view when nothing
    /// is kept. A container holds one terminal at a time, so nothing else may stand in it.
    static func clearTerminals(in container: NSView, keeping kept: NSView? = nil) {
        for subview in container.subviews where subview !== kept {
            subview.removeFromSuperview()
        }
    }

    private func attach(to container: NSView) {
        guard session.beginHosting(surface: surface) else {
            Self.clearTerminals(in: container)
            return
        }
        guard let terminal = session.terminalView else {
            Self.clearTerminals(in: container)
            return
        }
        // The shown session's terminal is the only view that may stand in the container,
        // even when it already stands there under another session's terminal.
        Self.clearTerminals(in: container, keeping: terminal)
        guard terminal.superview !== container else { return }
        terminal.removeFromSuperview()
        terminal.frame = container.bounds
        terminal.autoresizingMask = [.width, .height]
        container.addSubview(terminal)
        DispatchQueue.main.async { terminal.window?.makeFirstResponder(terminal) }
    }
}

// MARK: - 1. RENDER PREVIEW
/// The invented terminal lines, list selection and folded list a picture draws in place of a
/// running shell. The running app never sets it, so no picture starts a process to draw one.
struct TerminalRenderPreview: Equatable {
    var lines: [String] = []
    var selectedMeetingID: Int64? = nil
    var showsListOverlay = false
}

private struct TerminalRenderPreviewKey: EnvironmentKey {
    static let defaultValue: TerminalRenderPreview? = nil
}

extension EnvironmentValues {
    /// The picture-only terminal state. Nil draws the real session.
    var terminalRenderPreview: TerminalRenderPreview? {
        get { self[TerminalRenderPreviewKey.self] }
        set { self[TerminalRenderPreviewKey.self] = newValue }
    }
}
