// ───────────────────────────────────────────────────────────────
// MODULE: Bot Mode
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// A hidden mode of the app itself, started by `transcriber-cli bot start` on a throwaway home
// with invented meetings. The mode verifies before opening anything that its home, support
// folder and database all live inside that home and that the home carries this session's
// marker, sets the activation policy to prohibited, hosts the real dashboard in a window that
// is never ordered in, and answers only requests that carry the session token on the
// per-session notice name. No port is opened; replies go to reply.json in a folder only the
// user can read. A session with no command for five minutes ends itself and removes its home.
// Debug builds only: the whole file compiles out of Release.
#if DEBUG
import AppKit
import CoreGraphics
import Foundation
import ObjectiveC
import QuartzCore
import SwiftUI
import TranscriberCore

// MARK: - 1. ENTRY
@MainActor
enum BotMode {
    static var isRequested: Bool {
        ProcessInfo.processInfo.environment[BotSession.modeEnvironmentKey] == "1"
    }

    /// Set when the session starts, so the runner stays alive while the run loop serves notices.
    private static var retainedRunner: BotSessionRunner?

    static func run() {
        do {
            // Identity first: the home must be the process home, not the account home, not the
            // real library area, and carry this session's marker. Only reads happen here.
            let verified = try BotHomeGuard.verifyIdentity(BotHomeGuard.liveIdentityInputs())
            // Then every folder the app resolves for itself is moved inside that home, before
            // any path is computed and before anything is written. Both redirects prove their
            // result; a failed swizzle is a refusal, never a fall-back to the account's store.
            try redirectTemporaryFolder(into: verified.home)
            try redirectPreferences(into: verified.home)
            try BotHomeGuard.verifyPaths(home: verified.home,
                                         accountHome: BotHomeGuard.liveAccountHome(),
                                         supportRoot: TranscriberPaths.applicationSupportRoot.path,
                                         supportDirectory: AppIdentity.supportDirectoryURL.path,
                                         databasePath: AppIdentity.supportDirectoryURL.appendingPathComponent("transcriber.db").path)
            BotSafetyCore.isActive = true
            try BotSafetyGate.install()
            let app = NSApplication.shared
            app.setActivationPolicy(.prohibited)
            // A closed terminal or a gone caller must not take the session down without cleanup.
            signal(SIGHUP, SIG_IGN)
            signal(SIGPIPE, SIG_IGN)
            Task { @MainActor in
                do {
                    let runner = BotSessionRunner(verified: verified)
                    retainedRunner = runner
                    try runner.start()
                } catch let refusal as BotRefusal {
                    FileHandle.standardError.write(Data("bot: \(refusal.message)\n".utf8))
                    exit(refusal.exitCode)
                } catch {
                    FileHandle.standardError.write(Data("bot: \(error)\n".utf8))
                    exit(1)
                }
            }
            app.run()
        } catch let refusal as BotRefusal {
            FileHandle.standardError.write(Data("bot: \(refusal.message)\n".utf8))
            exit(refusal.exitCode)
        } catch {
            FileHandle.standardError.write(Data("bot: \(error)\n".utf8))
            exit(13)
        }
    }

    /// Foundation answers the temporary folder from the account, not from TMPDIR, so an
    /// unpackaged process would resolve its support root outside its home. The folder is moved
    /// inside the home, the way the test host moves it, before any path is computed.
    static func redirectTemporaryFolder(into home: URL) throws {
        let folder = home.appendingPathComponent("tmp", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        } catch {
            throw BotRefusal("the bot temporary folder could not be created inside \(home.path): \(error.localizedDescription)")
        }
        let url = folder as NSURL
        typealias Block = @convention(block) (AnyObject) -> Unmanaged<NSURL>
        let block: Block = { _ in Unmanaged.passUnretained(url) }
        let selector = NSSelectorFromString("temporaryDirectory")
        guard let method = class_getInstanceMethod(FileManager.self, selector) else {
            throw BotRefusal("the temporary-folder redirect is unavailable; the session refuses to use the account folder")
        }
        method_setImplementation(method, imp_implementationWithBlock(unsafeBitCast(block, to: AnyObject.self)))
        try proveTemporaryFolder(home: home, actual: FileManager.default.temporaryDirectory)
    }

    static func proveTemporaryFolder(home: URL, actual: URL) throws {
        let home = home.resolvingSymlinksInPath()
        let actual = actual.resolvingSymlinksInPath()
        guard actual.path != home.path, actual.path.hasPrefix(home.path + "/") else {
            throw BotRefusal("the temporary folder \(actual.path) does not lie inside the bot home \(home.path)")
        }
    }

    /// Every preference of the session lives at a path inside its home: a suite name that is an
    /// absolute path is stored at that path, so the standard domain starts empty and no read or
    /// write reaches the account's own preferences. The swizzle answers the one shared instance
    /// the whole app reads; it is installed before the application object exists.
    static func redirectPreferences(into home: URL) throws {
        let folder = home.appendingPathComponent("preferences", isDirectory: true)
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        } catch {
            throw BotRefusal("the bot preference folder could not be created inside \(home.path): \(error.localizedDescription)")
        }
        guard let isolated = UserDefaults(suiteName: folder.appendingPathComponent("standard").path) else {
            throw BotRefusal("the isolated preference store could not be created inside \(home.path)")
        }
        typealias Block = @convention(block) (AnyObject) -> Unmanaged<UserDefaults>
        let block: Block = { _ in Unmanaged.passUnretained(isolated) }
        let selector = NSSelectorFromString("standardUserDefaults")
        guard let method = class_getClassMethod(UserDefaults.self, selector) else {
            throw BotRefusal("the preference redirect is unavailable; the session refuses to use the account preferences")
        }
        method_setImplementation(method, imp_implementationWithBlock(unsafeBitCast(block, to: AnyObject.self)))
        try provePreferences(home: home, isolated: isolated, standard: UserDefaults.standard)
    }

    static func provePreferences(home: URL, isolated: UserDefaults, standard: UserDefaults) throws {
        guard standard === isolated else {
            throw BotRefusal("UserDefaults.standard is not the isolated store inside \(home.path)")
        }
    }
}

// MARK: - 2. REFUSAL
struct BotRefusal: Error, CustomStringConvertible {
    let message: String
    let exitCode: Int32

    init(_ message: String, exitCode: Int32 = 13) {
        self.message = message
        self.exitCode = exitCode
    }

    var description: String { message }
}

// MARK: - 3. HOME GUARD
/// The checks behind everything the mode opens. The identity check runs before anything is
/// written and only reads; the path check runs after the app's own folders were moved inside
/// the home. All inputs are given, so a test can point the guard at the real home and at a
/// foreign library without touching either.
enum BotHomeGuard {
    struct IdentityInputs {
        var environment: [String: String]
        var accountHome: String
        var processHome: String
        var bundleIdentifier: String?
        var markerToken: String?
        var markerIsRegularFile: Bool
    }

    struct Verified {
        let home: URL
        let session: String
        let token: String
        let notice: String
    }

    /// The home must be the process home, must not be the account home or the real library
    /// area, must carry this session's marker, and must not wear the owner's bundle id.
    static func verifyIdentity(_ inputs: IdentityInputs) throws -> Verified {
        let environment = inputs.environment
        guard environment[BotSession.modeEnvironmentKey] == "1" else {
            throw BotRefusal("the bot mode was not requested")
        }
        guard let homePath = environment[BotSession.homeEnvironmentKey], !homePath.isEmpty,
              let token = environment[BotSession.sessionEnvironmentKey], !token.isEmpty,
              let notice = environment[BotSession.noticeEnvironmentKey], !notice.isEmpty else {
            throw BotRefusal("the bot home, session token or notice name is missing")
        }
        guard environment[BotSession.markerEnvironmentKey] == BotSession.binaryMarker else {
            throw BotRefusal("the Debug bot binary marker is missing; launch the bot build through transcriber-cli")
        }
        guard notice.hasPrefix(BotSession.noticePrefix) else {
            throw BotRefusal("the notice name \(notice) is not a bot session name")
        }
        let home = URL(fileURLWithPath: homePath, isDirectory: true).resolvingSymlinksInPath()
        let processHome = URL(fileURLWithPath: inputs.processHome, isDirectory: true).resolvingSymlinksInPath()
        guard home.path == processHome.path else {
            throw BotRefusal("the process home \(processHome.path) is not the bot home \(home.path)")
        }
        let accountHome = URL(fileURLWithPath: inputs.accountHome, isDirectory: true).resolvingSymlinksInPath()
        let realSupport = accountHome.appendingPathComponent("Library/Application Support", isDirectory: true).path
        guard home.path != accountHome.path else {
            throw BotRefusal("the bot home is the account home \(accountHome.path)")
        }
        guard home.path != realSupport && !home.path.hasPrefix(realSupport + "/") else {
            throw BotRefusal("the bot home \(home.path) lies under the real Library/Application Support")
        }
        // The home must be one this session made: its marker is a regular file carrying this
        // session's token. A library the session did not make has no such marker.
        guard inputs.markerIsRegularFile, let markerToken = inputs.markerToken, markerToken == token else {
            throw BotRefusal("the bot home holds no session marker with this session's token; the mode runs only on a home the command line made")
        }
        // The mode never runs inside the owner's own bundle identity, so the two processes can
        // never be confused for one another.
        if let bundle = inputs.bundleIdentifier, bundle == BotSession.ownerBundleIdentifier {
            throw BotRefusal("the bot mode refuses the owner's bundle id \(bundle); launch a copy with its own identity")
        }
        let session = String(notice.dropFirst(BotSession.noticePrefix.count))
        return Verified(home: home, session: session, token: token, notice: notice)
    }

    /// Every path the app is about to open must lie inside the verified home and outside the
    /// real library area.
    static func verifyPaths(home: URL, accountHome: String, supportRoot: String,
                            supportDirectory: String, databasePath: String) throws {
        let accountHome = URL(fileURLWithPath: accountHome, isDirectory: true).resolvingSymlinksInPath()
        let realSupport = accountHome.appendingPathComponent("Library/Application Support", isDirectory: true).path
        let opened = [("support root", resolved(supportRoot)),
                      ("support folder", resolved(supportDirectory)),
                      ("database", resolved(databasePath))]
        for (label, path) in opened {
            guard path != realSupport && !path.hasPrefix(realSupport + "/") else {
                throw BotRefusal("the bot \(label) \(path) lies under the real Library/Application Support")
            }
            guard path == home.path || path.hasPrefix(home.path + "/") else {
                throw BotRefusal("the bot \(label) \(path) lies outside the bot home \(home.path)")
            }
        }
    }

    static func liveAccountHome() -> String {
        String(cString: getpwuid(getuid()).pointee.pw_dir)
    }

    static func liveIdentityInputs(environment: [String: String] = ProcessInfo.processInfo.environment) -> IdentityInputs {
        let homePath = environment[BotSession.homeEnvironmentKey] ?? ""
        let home = URL(fileURLWithPath: homePath, isDirectory: true).resolvingSymlinksInPath()
        let markerURL = home.appendingPathComponent(BotSession.sessionFileName)
        var markerToken: String?
        var markerRegular = false
        if let attributes = try? FileManager.default.attributesOfItem(atPath: markerURL.path) {
            markerRegular = attributes[.type] as? FileAttributeType == .typeRegular
            if markerRegular, let data = try? Data(contentsOf: markerURL),
               let file = try? JSONDecoder().decode(BotSessionFile.self, from: data) {
                markerToken = file.token
            }
        }
        return IdentityInputs(environment: environment,
                              accountHome: liveAccountHome(),
                              processHome: NSHomeDirectory(),
                              bundleIdentifier: Bundle.main.bundleIdentifier,
                              markerToken: markerToken,
                              markerIsRegularFile: markerRegular)
    }

    private static func resolved(_ path: String) -> String {
        URL(fileURLWithPath: path).resolvingSymlinksInPath().path
    }
}

// MARK: - 4. CREDENTIALS
/// Keeps the invented home free of the login Keychain: credentials live in memory only.
private final class BotCredentialVault: CredentialVault, @unchecked Sendable {
    private let lock = NSLock()
    private var values: [String: Data] = [:]

    func read(_ account: String) throws -> Data? {
        _ = BotSafetyCore.record(.keychain, "read", action: "would read Keychain; the in-memory vault answered", refused: false)
        lock.lock()
        defer { lock.unlock() }
        return values[account]
    }

    func write(_ data: Data, account: String) throws {
        _ = BotSafetyCore.record(.keychain, "write", action: "would write Keychain; the in-memory vault answered", refused: false)
        lock.lock()
        defer { lock.unlock() }
        values[account] = data
    }

    func remove(_ account: String) throws {
        _ = BotSafetyCore.record(.keychain, "remove", action: "would remove a Keychain item; the in-memory vault answered", refused: false)
        lock.lock()
        defer { lock.unlock() }
        values.removeValue(forKey: account)
    }
}

// MARK: - 5. HIDDENNESS
/// The proof that no window reached the screen, the app never came forward and the pointer did
/// not move, measured the way the hidden walk measures it.
enum BotHiddenProof {
    struct State {
        let windowsOnScreen: Int
        let windowVisible: Bool
        let appActive: Bool
        let frontmostIsSelf: Bool
        let frontmostUnchanged: Bool
        let pointerMoved: Bool
    }

    static func check(_ state: State) throws -> BotReply.Hidden {
        guard state.windowsOnScreen == 0, !state.windowVisible, !state.appActive, !state.frontmostIsSelf else {
            throw BotRefusal("a bot window reached the screen or the app came forward; the session stops")
        }
        // The pointer is reported, never refused here. Input is posted inside this process and
        // never through the WindowServer, so the hardware pointer can only be moved by the person
        // at the Mac; a movement between two samples is theirs, and the proof must hold while they
        // work. A refusal across any span was measured to false-fire: the accessibility runtime
        // can make the span long enough for a hand. What the process posts is measured instead,
        // in the host, across the input calls themselves.
        return BotReply.Hidden(windowsOnScreen: state.windowsOnScreen, windowVisible: state.windowVisible,
                               appActive: state.appActive, frontmostIsSelf: state.frontmostIsSelf,
                               pointerMoved: state.pointerMoved, frontmostUnchanged: state.frontmostUnchanged)
    }

    /// Whether the hardware pointer moved between two samples, beyond sub-point jitter.
    static func pointerMoved(from before: NSPoint, to after: NSPoint) -> Bool {
        abs(after.x - before.x) > 0.5 || abs(after.y - before.y) > 0.5
    }

    static func collect(window: NSWindow, pointerBefore: NSPoint, frontmostBefore: String) -> State {
        let info = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID)
            as? [[String: Any]] ?? []
        let ownPID = getpid()
        let ownVisible = info.filter {
            ($0[kCGWindowOwnerPID as String] as? pid_t) == ownPID
                && (($0[kCGWindowAlpha as String] as? Double) ?? 1) > 0
        }.count
        let front = NSWorkspace.shared.frontmostApplication
        let pointer = NSEvent.mouseLocation
        let moved = pointerMoved(from: pointerBefore, to: pointer)
        return State(windowsOnScreen: ownVisible, windowVisible: window.isVisible,
                     appActive: NSApp.isActive, frontmostIsSelf: front?.processIdentifier == ownPID,
                     frontmostUnchanged: (front?.bundleIdentifier ?? "") == frontmostBefore,
                     pointerMoved: moved)
    }
}

// MARK: - 6. WATCHDOG
/// When a session ends itself: no command for the idle span, or the calling command line gone
/// before the session finished starting. Both remove the home; no process stays behind.
enum BotWatchdog {
    static func reason(lastCommandAt: Date, now: Date, idleSeconds: TimeInterval,
                       startCompleted: Bool, launcherAlive: Bool) -> String? {
        if now.timeIntervalSince(lastCommandAt) > idleSeconds {
            return "no command for \(Int(idleSeconds)) seconds"
        }
        if !startCompleted && !launcherAlive {
            return "the calling command line went away before the session started"
        }
        return nil
    }

    static func processAlive(_ pid: pid_t) -> Bool {
        guard pid > 1 else { return true }
        return kill(pid, 0) == 0 || errno != ESRCH
    }
}

// MARK: - 7. SERVER
/// Listens on the one per-session notice name and answers requests that carry the session
/// token. A request with a wrong token or an unacceptable reply path is dropped unanswered, so
/// a process that does not hold the token gets nothing and learns nothing.
@MainActor
final class BotSessionServer {
    private let session: String
    private let token: String
    private let distributed: DistributedNotificationCenter
    private var observer: NSObjectProtocol?
    var answer: (@MainActor (BotRequest) -> BotReply)?

    init(session: String, token: String, distributed: DistributedNotificationCenter = .default()) {
        self.session = session
        self.token = token
        self.distributed = distributed
        observer = distributed.addObserver(forName: BotSession.noticeName(session: session), object: nil, queue: .main) { [weak self] note in
            let request = BotRequest.decode(userInfo: note.userInfo)
            MainActor.assumeIsolated {
                guard let self, let request else { return }
                _ = self.handle(request)
            }
        }
    }

    /// Answers one request and writes its reply, or drops it unanswered and returns nil.
    @discardableResult
    func handle(_ request: BotRequest) -> BotReply? {
        guard BotSession.isAcceptableReplyPath(request.replyPath) else { return nil }
        guard request.token == token else { return nil }
        let reply = answer?(request) ?? BotReply(id: request.id, failure: .init(
            code: BotReply.failedCode, message: "The session has no answer for this request."))
        Self.write(reply, to: request.replyPath)
        return reply
    }

    /// Writes the reply beside its final name and renames it, so the waiting command never reads
    /// half a file and never over a reply already there. The file is readable by the user alone.
    @discardableResult
    static func write(_ reply: BotReply, to path: String) -> Bool {
        guard BotSession.isAcceptableReplyPath(path) else { return false }
        guard let data = try? JSONEncoder().encode(reply) else { return false }
        let temporary = path + "." + UUID().uuidString + ".partial"
        guard FileManager.default.createFile(atPath: temporary, contents: data, attributes: [.posixPermissions: 0o600]) else { return false }
        guard renamex_np(temporary, path, UInt32(RENAME_EXCL)) == 0 else {
            unlink(temporary)
            return false
        }
        return true
    }

    func stop() {
        if let observer {
            distributed.removeObserver(observer)
            self.observer = nil
        }
    }
}

// MARK: - 8. RUNNER
@MainActor
final class BotSessionRunner {
    let verified: BotHomeGuard.Verified
    private(set) var controller: TranscriberController!
    var store: DictationStore!
    var window: NSWindow!
    var host: NSHostingView<AnyView>!
    private var server: BotSessionServer?
    private var watchdog: Timer?
    private var pointerBefore = NSPoint.zero
    private var frontmostBefore = ""
    private var lastCommandAt = Date()
    private var startCompleted = false
    private let idleSeconds: TimeInterval
    private let launcherPID: pid_t
    private let automaticKeepHome: Bool
    private(set) var lastHomeRemoval: BotSession.HomeRemovalResult?
    private var library = BotReply.Library(meetings: 0, folders: 0, dictations: 0, invented: true)
    /// Tests replace the ending, because a test host must not exit under a session of its own.
    var onEndSession: (@MainActor (Bool) -> Void)?
    /// Tests replace the proof, because a test host cannot promise the app is inactive.
    var hiddenProof: (@MainActor () throws -> BotReply.Hidden)?

    init(verified: BotHomeGuard.Verified,
         idleSeconds: TimeInterval? = nil,
         launcherPID: pid_t? = nil,
         automaticKeepHome: Bool? = nil) {
        self.verified = verified
        let environment = ProcessInfo.processInfo.environment
        self.idleSeconds = idleSeconds
            ?? Double(environment[BotSession.idleEnvironmentKey] ?? "")
            ?? BotSession.defaultIdleSeconds
        self.launcherPID = launcherPID
            ?? pid_t(environment[BotSession.launcherEnvironmentKey] ?? "")
            ?? getppid()
        self.automaticKeepHome = automaticKeepHome
            ?? (environment[BotSession.keepEnvironmentKey] == "1"
                || environment[BotSession.reopenedEnvironmentKey] == "1")
    }

    func start() throws {
        BotSafetyCore.isActive = true
        try BotSafetyGate.install()
        pointerBefore = NSEvent.mouseLocation
        frontmostBefore = NSWorkspace.shared.frontmostApplication?.bundleIdentifier ?? ""
        try prepare()
        controller.syncAppState()
        draw()
        settle(0.3)
        let hidden = try proveHidden()
        try writeStarted(hidden)
        startCompleted = true
        lastCommandAt = Date()
        let server = BotSessionServer(session: verified.session, token: verified.token)
        server.answer = { [weak self] request in
            self?.answer(request) ?? BotReply(id: request.id, failure: .init(
                code: BotReply.failedCode, message: "The session is gone."))
        }
        self.server = server
        startWatchdog()
    }

    // MARK: - 8.1 FIXTURE
    /// The invented library: meetings, folders, people and dictations on the session's own
    /// store, an in-memory credential vault, stub calendars, and the hook, auto-export and
    /// iCloud switch off in the config. Nothing here reads the account's library or Keychain.
    /// A test passes its own support folder; the session always uses the app's own, which the
    /// home guard has already verified to lie inside the session home.
    func prepare(support givenSupport: URL? = nil) throws {
        // The recorder answers every external effect before the controller or any view exists.
        // Fixture tests call prepare directly, without run()'s process-wide swizzles, so the
        // core activates here as well; the gate's backstops stay uninstalled in the test host.
        BotSafetyCore.isActive = true
        let home = verified.home
        let support = givenSupport ?? AppIdentity.supportDirectoryURL
        try FileManager.default.createDirectory(at: support, withIntermediateDirectories: true)
        let runtime = try RuntimePaths.resolve()
        AppFonts.registerIfNeeded(runtime: runtime)
        let store = DictationStore(databaseURL: support.appendingPathComponent("transcriber.db"))
        try store.migrateIfNeeded()
        self.store = store
        var folderIDs: [Int64] = []
        for index in 0..<3 {
            folderIDs.append(try store.createFolder(name: "Invented folder \(index + 1)"))
        }
        let people = ["Ada Example", "Bram Sample", "Cleo Invented"]
        let start = Date(timeIntervalSince1970: 1_750_000_000)
        var meetingIDs: [Int64] = []
        for index in 0..<6 {
            let when = start.addingTimeInterval(-Double(index) * 5_400)
            let id = try store.insertMeeting(
                title: "Invented meeting \(index + 1)", calendarEventID: nil,
                startTime: when, endTime: when.addingTimeInterval(1_800),
                rawTranscript: Self.transcript(index: index),
                formattedNotes: "## Summary\n\nInvented notes \(index + 1).\n\n- [ ] An invented task",
                micAudioPath: nil, systemAudioPath: nil, savedRecordingPath: nil,
                folderID: index % 2 == 0 ? folderIDs[index % folderIDs.count] : nil
            )
            meetingIDs.append(id)
            try store.attachMeetingParticipant(meetingID: id, participant: MeetingParticipantDraft(
                participantIdentifier: "manual:\(index % people.count)",
                displayName: people[index % people.count]
            ))
        }
        for index in 0..<3 {
            let when = start.addingTimeInterval(-Double(index) * 1_800)
            try store.insertDictation(
                text: "Invented dictation \(index + 1) about the agenda and the plan.",
                durationSeconds: 12, startedAt: when, endedAt: when.addingTimeInterval(12)
            )
        }
        MainThreadReads.shared.keep(store.resolvedDatabaseURL)
        library = BotReply.Library(meetings: meetingIDs.count, folders: folderIDs.count, dictations: 3, invented: true)

        let configStore = ConfigStore(supportDirectory: support, vault: BotCredentialVault())
        var config = AppConfig()
        config.hasCompletedOnboarding = true
        config.meetingHookEnabled = false
        config.autoExportMarkdownEnabled = false
        config.iCloudSyncEnabled = false
        _ = configStore.save(config)
        let controller = TranscriberController(
            runtime: runtime, dictationStore: store, configStore: configStore,
            downloadedBackendOptions: { [] }
        )
        // The calendar reader keeps the controller's factory default: with the safety core
        // active that is the stand-in holding one invented event with an invented meeting URL,
        // so the calendar page offers a join control whose click answers the link stand-in.
        controller.calendarAccountStore = CalendarAccountStore(defaults: nil, initialAccounts: [])
        controller.calendarWriteConsentStore = CalendarWriteConsentStore(defaults: nil)
        self.controller = controller

        // The dashboard is hosted in a window parked far off screen and never ordered in, the
        // way the hidden walk hosts it; the sidebar store lives inside the session home. The
        // fallback to the account's standard store is a refusal, never a silent hand-over.
        let sidebarPath = home.appendingPathComponent("preferences/sidebar").path
        guard let sidebarDefaults = UserDefaults(suiteName: sidebarPath) else {
            throw BotRefusal("the isolated sidebar store could not be created inside \(home.path); the session refuses the account's standard store")
        }
        guard sidebarDefaults !== UserDefaults.standard else {
            throw BotRefusal("the sidebar store resolved to the account's standard store; the session refuses it")
        }
        let size = NSSize(width: 1440, height: 900)
        host = NSHostingView(rootView: AnyView(DashboardRootView(
            appState: controller.appState, controller: controller,
            sidebarPresentation: DashboardSidebarPresentation(store: sidebarDefaults)
        )))
        host.frame = NSRect(origin: .zero, size: size)
        window = NSWindow(
            contentRect: NSRect(origin: NSPoint(x: -100_000, y: -100_000), size: size),
            styleMask: [.titled, .resizable, .fullSizeContentView],
            backing: .buffered, defer: false
        )
        window.isReleasedWhenClosed = false
        // The app's own window has a see-through title bar, and pages draw their first line there.
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.contentView = host
        window.setFrameOrigin(NSPoint(x: -100_000, y: -100_000))
        // SwiftUI exposes its content tree only to a client that asks for the enhanced user
        // interface. The session asks in its own process, which reaches no other app, and the
        // window stays never ordered in, so the hiddenness proof is untouched.
        NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
    }

    private static func transcript(index: Int) -> String {
        var text = ""
        for line in 0..<40 {
            let speaker = line % 2 == 0 ? "You" : "Others"
            text += String(format: "[%02d:%02d] ", line / 60, line % 60)
                + "\(speaker): an invented sentence about the agenda, meeting \(index + 1), line \(line).\n"
        }
        return text
    }

    // MARK: - 8.2 PROOF AND START FILE
    func proveHidden() throws -> BotReply.Hidden {
        if let hiddenProof { return try hiddenProof() }
        return try BotHiddenProof.check(BotHiddenProof.collect(
            window: window, pointerBefore: pointerBefore, frontmostBefore: frontmostBefore))
    }

    private func writeStarted(_ hidden: BotReply.Hidden) throws {
        let started = BotStarted(session: verified.session, home: verified.home.path,
                                 pid: Int(getpid()), library: library, hidden: hidden)
        let url = verified.home.appendingPathComponent(BotSession.startedFileName)
        try JSONEncoder().encode(started).write(to: url, options: .atomic)
        try FileManager.default.setAttributes([.posixPermissions: 0o600], ofItemAtPath: url.path)
    }

    // MARK: - 8.3 ANSWERS
    func answer(_ request: BotRequest) -> BotReply {
        lastCommandAt = Date()
        let id = request.id
        switch request.command {
        case .status:
            do {
                return BotReply(id: id, session: verified.session, home: verified.home.path,
                                pid: Int(getpid()), hidden: try proveHidden())
            } catch let refusal as BotRefusal {
                return BotReply(id: id, failure: .init(code: BotReply.safetyCode, message: refusal.message))
            } catch {
                return BotReply(id: id, failure: .init(code: BotReply.failedCode, message: error.localizedDescription))
            }
        case .tree:
            if let failure = sharingFailure(id) { return failure }
            let tree = UIInspector.tree(of: window)
            return BotReply(id: id, tree: tree, lines: tree.textLines())
        case .find:
            if let failure = sharingFailure(id) { return failure }
            guard let text = request.text, !text.isEmpty else {
                return BotReply(id: id, failure: .init(code: BotReply.invalidCode, message: "find needs a text.",
                    fix: "Run `transcriber-cli bot find <text>`."))
            }
            let needle = text.lowercased()
            let hits = UIInspector.tree(of: window).flattened.filter { node in
                [node.label, node.title, node.value, node.identifier].compactMap { $0 }
                    .contains { $0.lowercased().contains(needle) }
            }
            return BotReply(id: id, lines: hits.map { $0.textLines().first ?? $0.role })
        case .click:
            if let failure = sharingFailure(id) { return failure }
            return click(request, id: id)
        case .snapshot:
            if let failure = sharingFailure(id) { return failure }
            return snapshot(request, id: id)
        case .navigate:
            return navigate(request, id: id)
        case .stop:
            let keep = request.keep == true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
                MainActor.assumeIsolated { self?.endSession(removeHome: !keep) }
            }
            return BotReply(id: id, action: keep ? "stop (home kept)" : "stop (home removed)")
        }
    }

    private func sharingFailure(_ id: String) -> BotReply? {
        guard let store else { return nil }
        guard MeetingSharing.decide(.bot, state: store.librarySharingState()) == .allow else {
            return BotReply(id: id, failure: .init(
                code: BotReply.doNotShareCode,
                message: "A meeting is marked \(MeetingSharing.label), so the session gives no tree, picture or driven input.",
                fix: "Only the person removes the mark, in the app. \(MeetingSharing.rule)"))
        }
        return nil
    }

    /// Headless SwiftUI elements answer the press selector itself while the shared reader's
    /// checks miss them: they cast to no accessibility protocol and list no action names.
    /// Asking the selector fires the control's action with no window on screen (measured).
    static func pressHeadlessElement(_ element: Any) -> Bool {
        guard let object = element as? NSObject else { return false }
        let selector = NSSelectorFromString("accessibilityPerformPress")
        guard object.responds(to: selector) else { return false }
        _ = object.perform(selector)
        return true
    }

    private func click(_ request: BotRequest, id: String) -> BotReply {
        guard let identifier = request.identifier, !identifier.isEmpty else {
            return BotReply(id: id, failure: .init(code: BotReply.invalidCode, message: "click needs an id.",
                fix: "Run `transcriber-cli bot tree` to list the ids."))
        }
        let before = UIInspector.tree(of: window).textLines()
        let element = UIInspector.find(in: window, identifier: identifier, label: nil)
            ?? UIInspector.find(in: window, identifier: nil, label: identifier)
        guard let element else {
            return BotReply(id: id, failure: .init(
                code: BotReply.notFoundCode, message: "No element #\(identifier) on this page.",
                fix: "Run `transcriber-cli bot tree` to list the ids, or `transcriber-cli bot find <text>`."))
        }
        let target = UIInspector.describe(element, in: window)
        // Classify before looking for a press route: a control with no stand-in is refused
        // here, so no press, mouse event or selector ever reaches it.
        let decision = BotSafetyGate.decision(
            identifier: target.identifier ?? identifier,
            label: target.label ?? target.title,
            value: target.value)
        if let reply = BotSafetyGate.reply(for: decision, id: id) {
            return reply
        }
        let recordedBefore = BotSafetyCore.recorder.events.count
        let method: String
        if AXReader.canPress(element) {
            _ = AXReader.press(element)
            method = "accessibility press"
        } else if Self.pressHeadlessElement(element) {
            method = "accessibility press"
        } else if let frame = target.frame {
            let point = UIPoint(x: frame.x + frame.width / 2, y: frame.y + frame.height / 2)
            for event in UIInspector.mouseEvents(at: point, in: window) {
                window.sendEvent(event)
            }
            method = "mouse events at the element's center"
        } else {
            return BotReply(id: id, failure: .init(
                code: BotReply.failedCode, message: "The element #\(identifier) has no press action and no frame."))
        }
        settle(0.25)
        draw()
        // An allowed press may still have reached a backstop (a link inside a detail page, a
        // clipboard write). Any newly recorded refusal answers instead of the plain diff.
        let newEvents = BotSafetyCore.recorder.events.dropFirst(recordedBefore)
        if let refused = newEvents.first(where: { $0.refused }) {
            return BotReply(id: id, ok: false, failure: .init(
                code: BotReply.safetyCode, message: refused.action,
                fix: "The control reached a refused external effect. Nothing external was touched."),
                safetyEvent: refused)
        }
        do {
            _ = try proveHidden()
        } catch let refusal as BotRefusal {
            return BotReply(id: id, failure: .init(code: BotReply.safetyCode, message: refusal.message))
        } catch {
            return BotReply(id: id, failure: .init(code: BotReply.failedCode, message: error.localizedDescription))
        }
        let diff = BotDiff.lines(before: before, after: UIInspector.tree(of: window).textLines())
        return BotReply(id: id, lines: diff, action: "click #\(identifier) (\(method))")
    }

    private func snapshot(_ request: BotRequest, id: String) -> BotReply {
        guard let out = request.out else {
            return BotReply(id: id, failure: .init(code: BotReply.invalidCode, message: "snapshot needs --out <path.png>."))
        }
        let url = URL(fileURLWithPath: out).standardizedFileURL
        let home = verified.home
        // A picture never leaves the session's own folder.
        guard url.path == home.path || url.path.hasPrefix(home.path + "/") else {
            return BotReply(id: id, failure: .init(
                code: BotReply.safetyCode,
                message: "The picture path \(url.path) lies outside the session's own folder \(home.path).",
                fix: "Write the picture inside the session home."))
        }
        do {
            let result = try UIInspector.snapshot(window, to: url.path, overwrite: request.overwrite == true)
            return BotReply(id: id, action: "wrote \(result.path)", snapshot: result)
        } catch let failure as UIInspector.Failure {
            switch failure {
            case .invalid(let message):
                return BotReply(id: id, failure: .init(code: BotReply.invalidCode, message: message))
            case .notFound(let message, let fix):
                return BotReply(id: id, failure: .init(code: BotReply.notFoundCode, message: message, fix: fix))
            case .failed(let message):
                return BotReply(id: id, failure: .init(code: BotReply.failedCode, message: message))
            }
        } catch {
            return BotReply(id: id, failure: .init(code: BotReply.failedCode, message: error.localizedDescription))
        }
    }

    private func navigate(_ request: BotRequest, id: String) -> BotReply {
        guard let screen = request.screen.flatMap(UIInspectionScreen.parse) else {
            return BotReply(id: id, failure: .init(
                code: BotReply.invalidCode, message: "Unknown screen \(request.screen ?? "").",
                fix: "Use one of \(UIInspectionScreen.allCases.map(\.rawValue).joined(separator: ", "))."))
        }
        // A destination whose appearance reaches outside the home refuses until its stand-in
        // exists; the local pages stay reachable because their external controls are refused
        // at click time and by the process-wide backstops.
        let refusal: BotSafetyEvent?
        switch screen {
        case .chat:
            refusal = BotSafetyEvent(kind: .network, detail: "chat",
                action: "The chat page reaches its backend and accounts; bot mode refuses it because no stand-in exists. Nothing external was touched.",
                refused: true)
        case .models:
            refusal = BotSafetyEvent(kind: .modelDownload, detail: "models",
                action: "The models page downloads and updates models; bot mode refuses it. Nothing external was touched.",
                refused: true)
        case .shortcuts:
            refusal = BotSafetyEvent(kind: .globalShortcuts, detail: "shortcuts",
                action: "The shortcuts page registers global shortcuts; bot mode refuses it. No event tap was created.",
                refused: true)
        default:
            refusal = nil
        }
        if let refusal {
            BotSafetyCore.recorder.append(refusal)
            return BotReply(id: id, ok: false, failure: .init(
                code: BotReply.safetyCode, message: refusal.action,
                fix: "The destination was not opened. Use a local page or a documented stand-in."),
                safetyEvent: refusal)
        }
        controller.openSidebarDestination(DashboardTab(inspectionScreen: screen))
        settle(0.25)
        draw()
        do {
            _ = try proveHidden()
        } catch let refusal as BotRefusal {
            return BotReply(id: id, failure: .init(code: BotReply.safetyCode, message: refusal.message))
        } catch {
            return BotReply(id: id, failure: .init(code: BotReply.failedCode, message: error.localizedDescription))
        }
        return BotReply(id: id, action: "navigate \(screen.rawValue)")
    }

    // MARK: - 8.4 ENDING
    func startWatchdog() {
        let timer = Timer(timeInterval: 2, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.watchdogTick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        watchdog = timer
    }

    func watchdogTick() {
        let reason = BotWatchdog.reason(lastCommandAt: lastCommandAt, now: Date(), idleSeconds: idleSeconds,
                                        startCompleted: startCompleted,
                                        launcherAlive: BotWatchdog.processAlive(launcherPID))
        guard let reason else { return }
        FileHandle.standardError.write(Data("bot: session ends: \(reason)\n".utf8))
        // An idle end or a lost caller is automatic: a home the caller asked to keep, or one
        // reopened with --home, stays. Only an explicit stop without --keep removes it.
        endSession(removeHome: !automaticKeepHome)
    }

    /// Every ending removes its home through the one guarded remover, never by a direct
    /// FileManager call: the folder must be a real transcriber-bot- directory inside the
    /// temporary folder, pass the real-library refusal and hold this session's token.
    func endSession(removeHome: Bool) {
        server?.stop()
        watchdog?.invalidate()
        watchdog = nil
        var removed = false
        if removeHome {
            let result = BotSession.removeHome(home: verified.home, token: verified.token,
                                               session: verified.session, allowAbsent: true)
            lastHomeRemoval = result
            removed = result.removed
            switch result.status {
            case .removed:
                FileHandle.standardError.write(Data("bot: home removed: \(verified.home.path)\n".utf8))
            case .alreadyAbsent:
                FileHandle.standardError.write(Data("bot: home already absent: \(verified.home.path)\n".utf8))
            case .refused:
                FileHandle.standardError.write(Data("bot: home NOT removed: \(result.reason ?? "refused") (\(verified.home.path))\n".utf8))
            }
        }
        if let onEndSession {
            onEndSession(removed)
        } else {
            exit(0)
        }
    }

    // MARK: - 8.5 DRAWING
    func draw() {
        guard let host, let window else { return }
        host.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        CATransaction.flush()
    }

    /// Lets pending layout and animation work run before the next read, without a window on screen.
    func settle(_ seconds: TimeInterval) {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline {
            RunLoop.current.run(until: min(deadline, Date().addingTimeInterval(0.05)))
        }
    }
}
#endif
