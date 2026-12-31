// ───────────────────────────────────────────────────────────────
// MODULE: Bot Session
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The shared contract of `transcriber-cli bot`: the command line posts one request as a
// distributed notice on a per-session name, the session app answers reply.json in a private
// folder the command line made. Every request carries the session token, so a process that
// does not hold it is dropped unanswered. Debug builds only: the whole file compiles out of
// Release, so what ships has no bot channel at all.
#if DEBUG
import Darwin
import Foundation

// MARK: - 1. CHANNEL
public enum BotSession {
    /// Launch switches the command line sets for its child; the app reads them once at launch.
    public static let modeEnvironmentKey = "TRANSCRIBER_BOT_MODE"
    public static let homeEnvironmentKey = "TRANSCRIBER_BOT_HOME"
    public static let sessionEnvironmentKey = "TRANSCRIBER_BOT_SESSION"
    public static let noticeEnvironmentKey = "TRANSCRIBER_BOT_NOTICE"
    public static let launcherEnvironmentKey = "TRANSCRIBER_BOT_LAUNCHER"
    public static let idleEnvironmentKey = "TRANSCRIBER_BOT_IDLE_SECONDS"
    /// Whether an automatic end keeps the home; an explicit stop still decides for itself.
    public static let keepEnvironmentKey = "TRANSCRIBER_BOT_KEEP"
    /// A reopened home is kept on automatic ends unless an explicit stop removes it.
    public static let reopenedEnvironmentKey = "TRANSCRIBER_BOT_REOPENED"
    /// Where the command line finds the app executable to launch; it has no default on purpose.
    public static let appEnvironmentKey = "TRANSCRIBER_BOT_APP"
    /// The launch proof the CLI looks for in the executable and the app checks at identity time.
    public static let markerEnvironmentKey = "TRANSCRIBER_BOT_MARKER"
    public static let binaryMarker = "com.skilled.transcriber.bot.debug-marker-v1"

    /// The identity the bot process answers to. It is not the owner's bundle id, and the mode
    /// refuses to run inside a process that carries that id.
    public static let bundleIdentifier = "com.skilled.transcriber.bot"
    public static let ownerBundleIdentifier = "com.skilled.transcriber"

    /// The notice name of one session. The running app never listens on this prefix, and the
    /// bot never posts on the shared names, so the two cannot talk to each other. The token
    /// travels in this distributed notice, which other processes of the same user can read:
    /// it keeps sessions apart, not secrets out. Only the invented library makes that acceptable.
    public static let noticePrefix = "com.skilled.transcriber.bot."
    public static let payloadKey = "payload"

    /// The folder name prefix and file names of the channel, all inside the session's own home
    /// or the command line's private reply folders.
    public static let replyFolderPrefix = "transcriber-bot-"
    public static let replyFileName = "reply.json"
    public static let sessionFileName = "session.json"
    public static let startedFileName = "started.json"
    public static let pointerFileName = "transcriber-bot-session.json"
    public static let logFileName = "bot.log"

    /// A session with no command for this long ends itself and removes its home.
    public static let defaultIdleSeconds: TimeInterval = 300

    public static func noticeName(session: String) -> Notification.Name {
        Notification.Name(noticePrefix + session)
    }

    /// A reply path the session app accepts: absolute, named `reply.json`, inside an existing
    /// folder whose name starts with the bot prefix and that is a real folder, not a link.
    public static func isAcceptableReplyPath(_ path: String, fileManager: FileManager = .default) -> Bool {
        guard path.hasPrefix("/") else { return false }
        let url = URL(fileURLWithPath: path).standardizedFileURL
        guard url.lastPathComponent == replyFileName else { return false }
        let folder = url.deletingLastPathComponent()
        guard folder.lastPathComponent.hasPrefix(replyFolderPrefix),
              let attributes = try? fileManager.attributesOfItem(atPath: folder.path),
              attributes[.type] as? FileAttributeType == .typeDirectory else { return false }
        return true
    }

    public struct HomeRefusal: Sendable {
        public let message: String
        public let fix: String
    }

    public enum HomeRemovalStatus: String, Sendable {
        case removed, alreadyAbsent, refused
    }

    /// The result of the only home-removal path. A refused result never removes anything.
    public struct HomeRemovalResult: Sendable {
        public let status: HomeRemovalStatus
        public let reason: String?

        public var removed: Bool { status == .removed }
        public var isSatisfied: Bool { status != .refused }
    }

    /// The account's own home, because HOME may point elsewhere in a calling script.
    public static func accountHome() -> URL {
        URL(fileURLWithPath: String(cString: getpwuid(getuid()).pointee.pw_dir), isDirectory: true)
            .resolvingSymlinksInPath()
    }

    /// The real-library refusal shared by launch, stop and the app-side ending.
    public static func homeRefusal(home: URL, accountHome: URL) -> HomeRefusal? {
        let home = home.resolvingSymlinksInPath()
        let accountHome = accountHome.resolvingSymlinksInPath()
        let realSupport = accountHome.appendingPathComponent("Library/Application Support", isDirectory: true).path
        guard home.path != accountHome.path, home.path != realSupport,
              !home.path.hasPrefix(realSupport + "/") else {
            return HomeRefusal(
                message: "The home \(home.path) lies in the real library area.",
                fix: "Run `transcriber-cli bot start` without --home; the throwaway home stays under the temporary folder.")
        }
        return nil
    }

    /// Remove one verified throwaway home, and no other path. The caller's pointer is never
    /// trusted as authority: the folder, its temporary parent and its session marker must all
    /// agree first. A missing home is refused unless the caller explicitly allows an already
    /// completed removal, as stop does after the app removed its own home.
    public static func removeHome(home: URL, token: String, session: String? = nil,
                                  accountHome: URL? = nil, temporaryDirectory: URL? = nil,
                                  allowAbsent: Bool = false,
                                  fileManager: FileManager = .default) -> HomeRemovalResult {
        let candidate = home.standardizedFileURL
        func refused(_ reason: String) -> HomeRemovalResult {
            HomeRemovalResult(status: .refused, reason: reason)
        }
        guard candidate.path.hasPrefix("/"),
              candidate.lastPathComponent.hasPrefix(replyFolderPrefix) else {
            return refused("the home name does not start with \(replyFolderPrefix)")
        }
        let temporary = (temporaryDirectory ?? fileManager.temporaryDirectory).standardizedFileURL
        let resolvedCandidate = candidate.resolvingSymlinksInPath()
        let resolvedTemporary = temporary.resolvingSymlinksInPath()
        guard resolvedCandidate.path != resolvedTemporary.path,
              resolvedCandidate.path.hasPrefix(resolvedTemporary.path + "/") else {
            return refused("the home \(candidate.path) lies outside the temporary folder \(temporary.path)")
        }
        if let refusal = homeRefusal(home: candidate, accountHome: accountHome ?? Self.accountHome()) {
            return refused(refusal.message)
        }
        var info = stat()
        guard lstat(candidate.path, &info) == 0 else {
            if allowAbsent && errno == ENOENT {
                return HomeRemovalResult(status: .alreadyAbsent, reason: "the home is already absent")
            }
            return refused("the home is not a real folder")
        }
        // lstat, rather than a resolved URL, is what rejects a link at the final component.
        guard info.st_mode & S_IFMT == S_IFDIR else {
            return refused("the home is a link or not a real folder")
        }
        let marker = candidate.appendingPathComponent(sessionFileName)
        var markerInfo = stat()
        guard lstat(marker.path, &markerInfo) == 0,
              markerInfo.st_mode & S_IFMT == S_IFREG else {
            return refused("the home holds no regular session file")
        }
        guard let data = try? Data(contentsOf: marker),
              let file = try? JSONDecoder().decode(BotSessionFile.self, from: data),
              file.token == token,
              session == nil || file.session == session else {
            return refused("the session file does not hold this session's token")
        }
        do {
            try fileManager.removeItem(at: candidate)
            return HomeRemovalResult(status: .removed, reason: nil)
        } catch {
            return refused("the home could not be removed: \(error.localizedDescription)")
        }
    }

    /// The exit status of each failure code, so a script can tell a refused call from a
    /// session that is gone.
    public static func exitCode(for code: String) -> Int32 {
        switch code {
        case "not_found": return 3
        case "invalid_input": return 4
        case "app_unavailable": return 9
        case "bot_failed": return 11
        case "do_not_share": return 12
        case "safety_refused": return 13
        case "timeout": return 14
        default: return 11
        }
    }
}

// MARK: - 1A. EXTERNAL-EFFECT RECORD
/// Every way the app can reach outside its throwaway home. The recorder holds descriptions
/// only, never credentials, meeting content or a live external object.
public enum BotSafetyKind: String, CaseIterable, Codable, Sendable {
    case microphone, systemAudio, screenCapture, recording, dictation, globalShortcuts
    case paste, clipboard, link, browser, systemSettings, filePanel, notification
    case keychain, google, microsoft, iCloud, calendarRead, calendarWrite, export
    case modelDownload, network, hook, shell, terminal, appleScript
    case loginItems, dock, menuBar, unknown
}

public struct BotSafetyEvent: Codable, Equatable, Sendable {
    public let kind: BotSafetyKind
    public let detail: String
    public let action: String
    public let refused: Bool

    public init(kind: BotSafetyKind, detail: String, action: String, refused: Bool = false) {
        self.kind = kind
        self.detail = detail
        self.action = action
        self.refused = refused
    }
}

public struct BotSafetyError: Error, CustomStringConvertible, Equatable, Sendable {
    public let kind: BotSafetyKind
    public let message: String

    public init(kind: BotSafetyKind, message: String) {
        self.kind = kind
        self.message = message
    }

    public var description: String { message }
}

public final class BotSafetyRecorder: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: [BotSafetyEvent] = []

    public var events: [BotSafetyEvent] {
        lock.lock()
        defer { lock.unlock() }
        return stored
    }

    public func append(_ event: BotSafetyEvent) {
        lock.lock()
        stored.append(event)
        lock.unlock()
    }

    public func removeAll() {
        lock.lock()
        stored.removeAll()
        lock.unlock()
    }
}

public final class BotSafetyState: @unchecked Sendable {
    private let lock = NSLock()
    private var active = false

    public var isActive: Bool {
        get {
            lock.lock()
            defer { lock.unlock() }
            return active
        }
        set {
            lock.lock()
            active = newValue
            lock.unlock()
        }
    }
}

/// The process-wide gate shared with Core, so a credential or download cannot bypass the app.
public enum BotSafetyCore {
    public static let recorder = BotSafetyRecorder()
    public static let state = BotSafetyState()

    public static var isActive: Bool {
        get { state.isActive }
        set { state.isActive = newValue }
    }

    @discardableResult
    public static func record(_ kind: BotSafetyKind, _ detail: String,
                              action: String? = nil, refused: Bool = false) -> BotSafetyEvent {
        let event = BotSafetyEvent(kind: kind, detail: detail,
                                   action: action ?? "would \(detail)", refused: refused)
        recorder.append(event)
        return event
    }

    public static func refuse(_ kind: BotSafetyKind, _ detail: String,
                              reason: String? = nil) -> BotSafetyError {
        let message = reason ?? "Bot mode refuses \(kind.rawValue): \(detail). Nothing external was touched."
        _ = record(kind, detail, action: message, refused: true)
        return BotSafetyError(kind: kind, message: message)
    }

    /// Tests use this between cases; a session never needs to reset its recorder while alive.
    public static func reset() {
        isActive = false
        recorder.removeAll()
    }
}

// MARK: - 2. FILES
public struct BotSessionFile: Codable, Sendable {
    public let version: Int
    public let session: String
    public let token: String
    public let notice: String
    public let created: String

    public init(version: Int = 1, session: String, token: String, notice: String, created: String) {
        self.version = version
        self.session = session
        self.token = token
        self.notice = notice
        self.created = created
    }
}

/// What the session app writes once its guards, fixture and first hiddenness proof hold.
public struct BotStarted: Codable, Sendable {
    public let session: String
    public let home: String
    public let pid: Int
    public let library: BotReply.Library
    public let hidden: BotReply.Hidden

    public init(session: String, home: String, pid: Int, library: BotReply.Library, hidden: BotReply.Hidden) {
        self.session = session
        self.home = home
        self.pid = pid
        self.library = library
        self.hidden = hidden
    }
}

/// What later command line calls read to find the running session.
public struct BotPointer: Codable, Sendable {
    public let session: String
    public let token: String
    public let home: String
    public let notice: String
    public let pid: Int

    public init(session: String, token: String, home: String, notice: String, pid: Int) {
        self.session = session
        self.token = token
        self.home = home
        self.notice = notice
        self.pid = pid
    }
}

// MARK: - 3. REQUEST
public struct BotRequest: Codable, Sendable {
    public enum Command: String, Codable, Sendable, CaseIterable {
        case status, tree, find, click, snapshot, navigate, stop
    }

    public var id: String
    public var command: Command
    public var token: String
    public var replyPath: String
    public var identifier: String?
    public var text: String?
    public var screen: String?
    public var out: String?
    public var overwrite: Bool?
    public var keep: Bool?

    public init(id: String = UUID().uuidString, command: Command, token: String, replyPath: String,
                identifier: String? = nil, text: String? = nil, screen: String? = nil,
                out: String? = nil, overwrite: Bool? = nil, keep: Bool? = nil) {
        self.id = id
        self.command = command
        self.token = token
        self.replyPath = replyPath
        self.identifier = identifier
        self.text = text
        self.screen = screen
        self.out = out
        self.overwrite = overwrite
        self.keep = keep
    }

    public func userInfo() throws -> [String: String] {
        let data = try JSONEncoder().encode(self)
        return [BotSession.payloadKey: String(decoding: data, as: UTF8.self)]
    }

    public static func decode(userInfo: [AnyHashable: Any]?) -> BotRequest? {
        guard let text = userInfo?[BotSession.payloadKey] as? String else { return nil }
        return try? JSONDecoder().decode(BotRequest.self, from: Data(text.utf8))
    }
}

// MARK: - 4. REPLY
public struct BotReply: Codable, Sendable {
    public struct Failure: Codable, Sendable {
        public let code: String
        public let message: String
        public let fix: String?

        public init(code: String, message: String, fix: String? = nil) {
            self.code = code
            self.message = message
            self.fix = fix
        }
    }

    /// The hiddenness proof, measured the way the hidden walk measures it: no own window on
    /// screen, the app neither active nor frontmost, the pointer unmoved.
    public struct Hidden: Codable, Sendable {
        public let windowsOnScreen: Int
        public let windowVisible: Bool
        public let appActive: Bool
        public let frontmostIsSelf: Bool
        public let pointerMoved: Bool
        public let frontmostUnchanged: Bool

        public init(windowsOnScreen: Int, windowVisible: Bool, appActive: Bool, frontmostIsSelf: Bool,
                    pointerMoved: Bool, frontmostUnchanged: Bool) {
            self.windowsOnScreen = windowsOnScreen
            self.windowVisible = windowVisible
            self.appActive = appActive
            self.frontmostIsSelf = frontmostIsSelf
            self.pointerMoved = pointerMoved
            self.frontmostUnchanged = frontmostUnchanged
        }
    }

    public struct Library: Codable, Sendable {
        public let meetings: Int
        public let folders: Int
        public let dictations: Int
        public let invented: Bool

        public init(meetings: Int, folders: Int, dictations: Int, invented: Bool) {
            self.meetings = meetings
            self.folders = folders
            self.dictations = dictations
            self.invented = invented
        }
    }

    public let id: String
    public let ok: Bool
    public let failure: Failure?
    public let session: String?
    public let home: String?
    public let pid: Int?
    public let library: Library?
    public let hidden: Hidden?
    public let tree: UITreeNode?
    public let lines: [String]?
    public let action: String?
    public let snapshot: UISnapshotResult?
    /// The recorded stand-in or refusal, when this reply answered an external-effect attempt.
    public let safetyEvent: BotSafetyEvent?

    public init(id: String, failure: Failure) {
        self.init(id: id, ok: false, failure: failure)
    }

    public init(id: String, ok: Bool = true, failure: Failure? = nil, session: String? = nil,
                home: String? = nil, pid: Int? = nil, library: Library? = nil, hidden: Hidden? = nil,
                tree: UITreeNode? = nil, lines: [String]? = nil, action: String? = nil,
                snapshot: UISnapshotResult? = nil, safetyEvent: BotSafetyEvent? = nil) {
        self.id = id
        self.ok = ok
        self.failure = failure
        self.session = session
        self.home = home
        self.pid = pid
        self.library = library
        self.hidden = hidden
        self.tree = tree
        self.lines = lines
        self.action = action
        self.snapshot = snapshot
        self.safetyEvent = safetyEvent
    }

    public static let notFoundCode = "not_found"
    public static let invalidCode = "invalid_input"
    public static let unavailableCode = "app_unavailable"
    public static let failedCode = "bot_failed"
    public static let doNotShareCode = "do_not_share"
    public static let safetyCode = "safety_refused"
    public static let timeoutCode = "timeout"
}

// MARK: - 5. DIFF
/// What changed after an action, as lines of the compact tree: `+` appeared, `-` disappeared.
/// A changed line shows as its old form removed and its new form added.
public enum BotDiff {
    public static func lines(before: [String], after: [String]) -> [String] {
        var removed = before
        var added: [String] = []
        for line in after {
            if let index = removed.firstIndex(of: line) {
                removed.remove(at: index)
            } else {
                added.append(line)
            }
        }
        return added.map { "+ " + $0 } + removed.map { "- " + $0 }
    }
}
#endif
