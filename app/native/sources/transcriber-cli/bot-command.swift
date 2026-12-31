// ───────────────────────────────────────────────────────────────
// MODULE: Bot Command
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// `transcriber-cli bot` drives a headless session of the app itself on a throwaway home with
// invented meetings. `start` launches a named Debug build as a child process with the bot
// environment, `tree`, `find`, `click`, `snapshot` and `navigate` post one request each on the
// per-session notice name, and `stop` ends the session and removes the home. The group never
// touches the real library and compiles out of Release builds.
#if DEBUG
import ArgumentParser
import Darwin
import Foundation
import TranscriberCore

// MARK: - 1. GROUP
struct BotCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "bot",
        abstract: "Drive a headless bot session of the app on a throwaway library (Debug builds only).",
        subcommands: [BotStartCommand.self, BotStatusCommand.self, BotStopCommand.self, BotTreeCommand.self,
                      BotFindCommand.self, BotClickCommand.self, BotSnapshotCommand.self, BotNavigateCommand.self]
    )
}

// MARK: - 2. FAILURE
struct BotCLIFailure: Error {
    let code: String
    let message: String
    let fix: String?

    init(code: String, message: String, fix: String? = nil) {
        self.code = code
        self.message = message
        self.fix = fix
    }

    var exitCode: Int32 { BotSession.exitCode(for: code) }
    var body: ErrorBody { ErrorBody(code: code, message: message, fix: fix) }
}

// MARK: - 3. CLIENT
enum BotCLI {
    static func pointerURL(fileManager: FileManager = .default) -> URL {
        fileManager.temporaryDirectory.appendingPathComponent(BotSession.pointerFileName)
    }

    static func readPointer(_ url: URL? = nil) throws -> BotPointer {
        guard let data = try? Data(contentsOf: url ?? pointerURL()),
              let pointer = try? JSONDecoder().decode(BotPointer.self, from: data) else {
            throw BotCLIFailure(code: BotReply.unavailableCode, message: "No bot session is running.",
                                fix: "Run `transcriber-cli bot start` first.")
        }
        return pointer
    }

    static func processAlive(_ pid: Int) -> Bool {
        guard pid > 1 else { return false }
        return kill(pid_t(pid), 0) == 0 || errno != ESRCH
    }

    /// The account's own home, because HOME may point elsewhere in a calling script.
    static func accountHome() -> URL {
        BotSession.accountHome()
    }

    /// A home the real library area holds is refused before anything launches. Kept apart from
    /// the launch so a test can point it at the real paths without touching them.
    static func homeRefusal(home: URL, accountHome: URL) -> BotCLIFailure? {
        guard let refusal = BotSession.homeRefusal(home: home, accountHome: accountHome) else { return nil }
        return BotCLIFailure(code: BotReply.safetyCode, message: refusal.message, fix: refusal.fix)
    }

    static func removeHome(home: URL, token: String, session: String? = nil,
                           allowAbsent: Bool = false, fileManager: FileManager = .default) -> BotSession.HomeRemovalResult {
        BotSession.removeHome(home: home, token: token, session: session,
                              accountHome: accountHome(), temporaryDirectory: fileManager.temporaryDirectory,
                              allowAbsent: allowAbsent, fileManager: fileManager)
    }

    static func removalNote(_ result: BotSession.HomeRemovalResult) -> String {
        switch result.status {
        case .removed: return "home removed"
        case .alreadyAbsent: return "home already absent"
        case .refused: return "home not removed: \(result.reason ?? "the home failed verification")"
        }
    }

    /// Read an executable in bounded chunks and look for the Debug bot marker. No process is
    /// started to answer this question, so an installed or Release app is never launched here.
    static func executableCarriesBotMarker(_ url: URL, marker: String = BotSession.binaryMarker) -> Bool {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return false }
        defer { try? handle.close() }
        let needle = Data(marker.utf8)
        guard !needle.isEmpty else { return false }
        var carried = Data()
        while true {
            let chunk: Data
            do {
                chunk = try handle.read(upToCount: 1024 * 1024) ?? Data()
            } catch {
                return false
            }
            if chunk.isEmpty { return false }
            let data = carried + chunk
            if data.range(of: needle) != nil { return true }
            carried = data.suffix(max(0, needle.count - 1))
        }
    }

    /// Validate the named program before a home or a child process is made. The path and bundle
    /// checks use the resolved executable, so a symlink cannot disguise an installed app.
    static func validateAppExecutable(_ named: String, accountHome: URL = BotCLI.accountHome(),
                                      fileManager: FileManager = .default) throws -> URL {
        let expanded = (named as NSString).expandingTildeInPath
        let absolute = expanded.hasPrefix("/")
            ? expanded
            : fileManager.currentDirectoryPath + "/" + expanded
        let candidate = URL(fileURLWithPath: absolute).standardizedFileURL
        let applications = ["/Applications", accountHome.appendingPathComponent("Applications", isDirectory: true).path]
        func refusalIfUnderApplications(_ path: String) -> BotCLIFailure? {
            for root in applications {
                let root = URL(fileURLWithPath: root, isDirectory: true).standardizedFileURL.resolvingSymlinksInPath().path
                if path == root || path.hasPrefix(root + "/") {
                    return BotCLIFailure(code: BotReply.safetyCode,
                        message: "The executable \(path) lies under \(root); installed apps are never launched.",
                        fix: "Pass the Debug executable from a lane build folder.")
                }
            }
            return nil
        }
        // The roots refuse before anything is looked at, so even a name that does not exist
        // yet is refused as an installed app rather than read as a missing file.
        if let refusal = refusalIfUnderApplications(candidate.path) { throw refusal }
        let resolved = candidate.resolvingSymlinksInPath()
        var info = stat()
        guard lstat(resolved.path, &info) == 0, info.st_mode & S_IFMT == S_IFREG,
              fileManager.isExecutableFile(atPath: resolved.path) else {
            throw BotCLIFailure(code: BotReply.invalidCode, message: "No app executable was named.",
                fix: "Pass --app <path to the Debug app executable>, or set \(BotSession.appEnvironmentKey). The owner's installed app is never launched by this command.")
        }
        // The resolved path catches a symlink outside the roots that points into them.
        if let refusal = refusalIfUnderApplications(resolved.path) { throw refusal }
        var enclosing = resolved.deletingLastPathComponent()
        while enclosing.path != "/" {
            if enclosing.pathExtension == "app" {
                let infoURL = enclosing.appendingPathComponent("Contents/Info.plist")
                guard let data = try? Data(contentsOf: infoURL),
                      let propertyList = try? PropertyListSerialization.propertyList(from: data, options: [], format: nil),
                      let dictionary = propertyList as? [String: Any],
                      let bundleIdentifier = dictionary["CFBundleIdentifier"] as? String else {
                    throw BotCLIFailure(code: BotReply.safetyCode,
                        message: "The enclosing app \(enclosing.path) has no readable bundle identity.",
                        fix: "Pass a loose Debug executable from a lane build folder.")
                }
                if bundleIdentifier == BotSession.ownerBundleIdentifier {
                    throw BotCLIFailure(code: BotReply.safetyCode,
                        message: "The enclosing app carries the owner's bundle id \(bundleIdentifier).",
                        fix: "Pass a Debug bot copy with its own identity, never the owner's app.")
                }
                break
            }
            enclosing.deleteLastPathComponent()
        }
        guard executableCarriesBotMarker(resolved) else {
            throw BotCLIFailure(code: BotReply.safetyCode,
                message: "The executable \(resolved.path) does not carry the Debug bot mode marker.",
                fix: "Pass a Debug build containing the bot mode; a Release build would open a visible ordinary app.")
        }
        return resolved
    }

    /// The picture path a snapshot may write: a .png inside the session's own folder, not an
    /// existing file unless --force. The session checks the same rule again before drawing.
    static func picturePath(_ out: String, home: URL, force: Bool,
                            currentDirectory: String = FileManager.default.currentDirectoryPath) throws -> URL {
        let expanded = (out as NSString).expandingTildeInPath
        let url = (expanded.hasPrefix("/")
            ? URL(fileURLWithPath: expanded)
            : URL(fileURLWithPath: currentDirectory).appendingPathComponent(expanded)
        ).standardizedFileURL
        guard url.path.lowercased().hasSuffix(".png") else {
            throw BotCLIFailure(code: BotReply.invalidCode, message: "--out must end in .png.")
        }
        let home = home.standardizedFileURL
        guard url.path == home.path || url.path.hasPrefix(home.path + "/") else {
            throw BotCLIFailure(code: BotReply.safetyCode,
                                message: "The picture path \(url.path) lies outside the session's own folder \(home.path).",
                                fix: "Write the picture inside the session home.")
        }
        if !force, FileManager.default.fileExists(atPath: url.path) {
            throw BotCLIFailure(code: BotReply.invalidCode, message: "\(url.path) exists.",
                                fix: "Pass --force to replace it, or choose a new path.")
        }
        return url
    }

    /// Posts one request on the session's notice name and waits for its reply file in a folder
    /// only this user can read. No port is opened on either side.
    static func send(_ pointer: BotPointer, timeout: TimeInterval = 10,
                     _ build: (String) -> BotRequest) throws -> BotReply {
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent(BotSession.replyFolderPrefix + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: false,
                                                attributes: [.posixPermissions: 0o700])
        defer { try? FileManager.default.removeItem(at: folder) }
        let replyURL = folder.appendingPathComponent(BotSession.replyFileName)
        let request = build(replyURL.path)
        DistributedNotificationCenter.default().postNotificationName(
            Notification.Name(pointer.notice), object: nil,
            userInfo: try request.userInfo(), deliverImmediately: true)
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if let data = try? Data(contentsOf: replyURL),
               let reply = try? JSONDecoder().decode(BotReply.self, from: data), reply.id == request.id {
                if let failure = reply.failure, !reply.ok {
                    throw BotCLIFailure(code: failure.code, message: failure.message, fix: failure.fix)
                }
                return reply
            }
            if !processAlive(pointer.pid) {
                throw BotCLIFailure(code: BotReply.unavailableCode, message: "The bot session is gone.",
                                    fix: "Run `transcriber-cli bot start` to open a new one.")
            }
            Thread.sleep(forTimeInterval: 0.05)
        }
        throw BotCLIFailure(code: BotReply.timeoutCode,
                            message: "The session did not answer within \(Int(timeout)) seconds.",
                            fix: "Run `transcriber-cli bot status`, then `transcriber-cli bot tree`.")
    }

    static func fail(_ command: String, _ failure: BotCLIFailure) -> Never {
        emitFailure(command: command, error: failure.body, dbPath: nil)
        Foundation.exit(failure.exitCode)
    }
}

// MARK: - 4. START
struct BotStartCommand: ParsableCommand {
    static let configuration = CommandConfiguration(
        commandName: "start",
        abstract: "Open a headless bot session on a throwaway home with invented meetings.")

    @Option(name: .long, help: "The app executable to launch, such as the Debug build in a lane cache. Also read from \(BotSession.appEnvironmentKey). No default: the owner's installed app is never launched by this command.")
    var app: String?
    @Option(name: .long, help: "Reopen a home this command line made earlier and kept.")
    var home: String?
    @Flag(name: .long, help: "Keep the throwaway home when the session ends.")
    var keep = false
    @Flag(name: .long, help: "Print the JSON envelope instead of text.")
    var json = false

    func run() {
        do {
            try start()
        } catch let failure as BotCLIFailure {
            BotCLI.fail("transcriber-cli bot start", failure)
        } catch {
            BotCLI.fail("transcriber-cli bot start", BotCLIFailure(
                code: BotReply.failedCode, message: error.localizedDescription, fix: nil))
        }
    }

    func start() throws {
        let fileManager = FileManager.default
        let named = app ?? ProcessInfo.processInfo.environment[BotSession.appEnvironmentKey]
        guard let named else {
            throw BotCLIFailure(code: BotReply.invalidCode, message: "No app executable was named.",
                                fix: "Pass --app <path to the Debug app executable>, or set \(BotSession.appEnvironmentKey). The owner's installed app is never launched by this command.")
        }
        let accountHome = BotCLI.accountHome()
        let appPath = try BotCLI.validateAppExecutable(named, accountHome: accountHome, fileManager: fileManager)
        if let existing = try? BotCLI.readPointer(), BotCLI.processAlive(existing.pid) {
            throw BotCLIFailure(code: BotReply.invalidCode,
                                message: "A bot session is already running (\(existing.session)).",
                                fix: "Run `transcriber-cli bot stop` first.")
        }
        let reopening = home != nil
        let sessionFile: BotSessionFile
        let homeURL: URL
        if let given = home {
            homeURL = URL(fileURLWithPath: given, isDirectory: true).resolvingSymlinksInPath()
            guard let data = try? Data(contentsOf: homeURL.appendingPathComponent(BotSession.sessionFileName)),
                  let file = try? JSONDecoder().decode(BotSessionFile.self, from: data) else {
                throw BotCLIFailure(code: BotReply.safetyCode,
                                    message: "\(homeURL.path) holds no session file; the bot runs only on a home this command line made.",
                                    fix: "Run `transcriber-cli bot start` without --home to make a fresh throwaway home.")
            }
            sessionFile = file
        } else {
            let session = "s-" + String(UUID().uuidString.replacingOccurrences(of: "-", with: "").prefix(6))
            homeURL = fileManager.temporaryDirectory
                .appendingPathComponent("transcriber-bot-\(session)", isDirectory: true)
                .resolvingSymlinksInPath()
            try fileManager.createDirectory(at: homeURL, withIntermediateDirectories: false,
                                            attributes: [.posixPermissions: 0o700])
            sessionFile = BotSessionFile(session: session, token: UUID().uuidString,
                                         notice: BotSession.noticeName(session: session).rawValue,
                                         created: ISO8601DateFormatter().string(from: Date()))
            let markerURL = homeURL.appendingPathComponent(BotSession.sessionFileName)
            try JSONEncoder().encode(sessionFile).write(to: markerURL, options: .atomic)
            try fileManager.setAttributes([.posixPermissions: 0o600], ofItemAtPath: markerURL.path)
        }
        // The real library area is refused before anything launches.
        if let refusal = BotCLI.homeRefusal(home: homeURL, accountHome: accountHome) {
            if !reopening {
                let result = BotCLI.removeHome(home: homeURL, token: sessionFile.token,
                                               session: sessionFile.session, fileManager: fileManager)
                FileHandle.standardError.write(Data("bot: \(BotCLI.removalNote(result))\n".utf8))
            }
            throw refusal
        }
        try launch(appPath: appPath, home: homeURL, sessionFile: sessionFile,
                   fresh: !reopening, automaticKeep: keep || reopening)
    }

    private func launch(appPath: URL, home: URL, sessionFile: BotSessionFile, fresh: Bool,
                        automaticKeep: Bool) throws {
        let fileManager = FileManager.default
        func cleanupFreshHome() {
            guard fresh, !keep else { return }
            let result = BotCLI.removeHome(home: home, token: sessionFile.token,
                                           session: sessionFile.session, fileManager: fileManager)
            FileHandle.standardError.write(Data("bot: \(BotCLI.removalNote(result))\n".utf8))
        }
        let temporary = home.appendingPathComponent("tmp", isDirectory: true)
        try fileManager.createDirectory(at: temporary, withIntermediateDirectories: true)
        let logURL = home.appendingPathComponent(BotSession.logFileName)
        fileManager.createFile(atPath: logURL.path, contents: nil, attributes: [.posixPermissions: 0o600])
        let process = Process()
        process.executableURL = appPath
        process.currentDirectoryURL = appPath.deletingLastPathComponent()
        var environment = ProcessInfo.processInfo.environment
        environment["HOME"] = home.path
        environment["CFFIXED_USER_HOME"] = home.path
        environment["TMPDIR"] = temporary.path
        environment[BotSession.modeEnvironmentKey] = "1"
        environment[BotSession.homeEnvironmentKey] = home.path
        environment[BotSession.sessionEnvironmentKey] = sessionFile.token
        environment[BotSession.noticeEnvironmentKey] = sessionFile.notice
        environment[BotSession.launcherEnvironmentKey] = String(getpid())
        environment[BotSession.keepEnvironmentKey] = automaticKeep ? "1" : "0"
        environment[BotSession.reopenedEnvironmentKey] = fresh ? "0" : "1"
        environment[BotSession.markerEnvironmentKey] = BotSession.binaryMarker
        if let idle = ProcessInfo.processInfo.environment[BotSession.idleEnvironmentKey] {
            environment[BotSession.idleEnvironmentKey] = idle
        }
        process.environment = environment
        let log = try FileHandle(forWritingTo: logURL)
        let errors = try FileHandle(forWritingTo: logURL)
        process.standardOutput = log
        process.standardError = errors
        do {
            try process.run()
        } catch {
            cleanupFreshHome()
            throw BotCLIFailure(code: BotReply.failedCode,
                                message: "The app could not be launched: \(error.localizedDescription)",
                                fix: "Check that --app names the Debug build of the app executable.")
        }
        let childPID = Int(process.processIdentifier)
        let startedURL = home.appendingPathComponent(BotSession.startedFileName)
        let deadline = Date().addingTimeInterval(120)
        var started: BotStarted?
        var exitStatus: Int32?
        while Date() < deadline {
            if let data = try? Data(contentsOf: startedURL),
               let value = try? JSONDecoder().decode(BotStarted.self, from: data) {
                started = value
                break
            }
            if !BotCLI.processAlive(childPID) {
                process.waitUntilExit()
                exitStatus = process.terminationStatus
                break
            }
            Thread.sleep(forTimeInterval: 0.1)
        }
        guard let started else {
            // The child is ours: stop it when it still runs, and take a fresh home back down.
            if exitStatus == nil, BotCLI.processAlive(childPID) {
                kill(pid_t(childPID), SIGTERM)
                process.waitUntilExit()
            }
            let log = (try? String(contentsOf: logURL, encoding: .utf8)) ?? ""
            let reason = log.split(separator: "\n").last.map(String.init) ?? "no reason given"
            cleanupFreshHome()
            let refused = exitStatus == 13
            throw BotCLIFailure(code: refused ? BotReply.safetyCode : BotReply.failedCode,
                                message: "The session did not start: \(reason)",
                                fix: "Run `transcriber-cli bot start` without --home for a fresh throwaway home, and check that --app names a Debug build.")
        }
        let pointer = BotPointer(session: started.session, token: sessionFile.token, home: home.path,
                                 notice: sessionFile.notice, pid: started.pid)
        let pointerURL = BotCLI.pointerURL()
        try JSONEncoder().encode(pointer).write(to: pointerURL, options: .atomic)
        try fileManager.setAttributes([.posixPermissions: 0o600], ofItemAtPath: pointerURL.path)
        if json {
            emitSuccess(command: "transcriber-cli bot start", data: started, dbPath: nil)
        } else {
            let hidden = started.hidden
            print("ok: session \(started.session) running (pid \(started.pid))")
            print("home: \(home.path) (throwaway, invented meetings only)")
            print("library: \(started.library.meetings) meetings, \(started.library.folders) folders, \(started.library.dictations) dictations, invented: \(started.library.invented)")
            print("hidden: windows on screen \(hidden.windowsOnScreen), window visible \(hidden.windowVisible), app active \(hidden.appActive), frontmost is self \(hidden.frontmostIsSelf), pointer moved \(hidden.pointerMoved), frontmost unchanged \(hidden.frontmostUnchanged)")
        }
    }
}

// MARK: - 5. STATUS
struct BotStatusCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "status", abstract: "Show the running bot session.")
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func run() {
        do {
            let pointer = try BotCLI.readPointer()
            let alive = BotCLI.processAlive(pointer.pid)
            if json {
                emitSuccess(command: "transcriber-cli bot status",
                            data: ["session": pointer.session, "home": pointer.home,
                                   "pid": String(pointer.pid), "running": String(alive)], dbPath: nil)
            } else {
                print("session \(pointer.session) pid \(pointer.pid) \(alive ? "running" : "gone")")
                print("home: \(pointer.home)")
            }
            if !alive {
                Foundation.exit(BotSession.exitCode(for: BotReply.unavailableCode))
            }
        } catch let failure as BotCLIFailure {
            BotCLI.fail("transcriber-cli bot status", failure)
        } catch {
            BotCLI.fail("transcriber-cli bot status", BotCLIFailure(code: BotReply.failedCode, message: error.localizedDescription, fix: nil))
        }
    }
}

// MARK: - 6. STOP
struct BotStopCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "stop", abstract: "End the bot session and remove its throwaway home.")
    @Flag(name: .long, help: "Keep the throwaway home.") var keep = false
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func run() {
        do {
            let pointer = try BotCLI.readPointer()
            if BotCLI.processAlive(pointer.pid) {
                _ = try BotCLI.send(pointer, timeout: 10) {
                    BotRequest(command: .stop, token: pointer.token, replyPath: $0, keep: keep)
                }
                // The session removes its own home and exits; give it a moment to do both.
                let deadline = Date().addingTimeInterval(5)
                while BotCLI.processAlive(pointer.pid) && Date() < deadline {
                    Thread.sleep(forTimeInterval: 0.1)
                }
            }
            guard !BotCLI.processAlive(pointer.pid) else {
                throw BotCLIFailure(code: BotReply.failedCode,
                                    message: "The bot session is still running; its home was not removed.",
                                    fix: "Run `transcriber-cli bot status`, then stop the session by its literal pid if it is yours.")
            }
            var note = "throwaway home kept at \(pointer.home)"
            var removalRefusal: BotSession.HomeRemovalResult?
            if !keep {
                let result = BotCLI.removeHome(home: URL(fileURLWithPath: pointer.home, isDirectory: true),
                                               token: pointer.token, session: pointer.session,
                                               allowAbsent: true)
                note = BotCLI.removalNote(result)
                if result.status == .refused { removalRefusal = result }
            }
            try? FileManager.default.removeItem(at: BotCLI.pointerURL())
            if let removalRefusal {
                throw BotCLIFailure(code: BotReply.safetyCode,
                                    message: BotCLI.removalNote(removalRefusal),
                                    fix: "The pointer was not trusted. Start a fresh throwaway session; no folder was removed.")
            }
            if json {
                emitSuccess(command: "transcriber-cli bot stop",
                            data: ["session": pointer.session, "kept": String(keep), "home": note], dbPath: nil)
            } else {
                print("ok: session \(pointer.session) ended; \(note)")
            }
        } catch let failure as BotCLIFailure {
            BotCLI.fail("transcriber-cli bot stop", failure)
        } catch {
            BotCLI.fail("transcriber-cli bot stop", BotCLIFailure(code: BotReply.failedCode, message: error.localizedDescription, fix: nil))
        }
    }
}

// MARK: - 7. TREE
struct BotTreeCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "tree", abstract: "Print the session's page as a compact text tree with ids.")
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func run() {
        do {
            let pointer = try BotCLI.readPointer()
            let reply = try BotCLI.send(pointer) {
                BotRequest(command: .tree, token: pointer.token, replyPath: $0)
            }
            if json {
                emitSuccess(command: "transcriber-cli bot tree", data: reply, dbPath: nil)
            } else {
                print((reply.lines ?? []).joined(separator: "\n"))
            }
        } catch let failure as BotCLIFailure {
            BotCLI.fail("transcriber-cli bot tree", failure)
        } catch {
            BotCLI.fail("transcriber-cli bot tree", BotCLIFailure(code: BotReply.failedCode, message: error.localizedDescription, fix: nil))
        }
    }
}

// MARK: - 8. FIND
struct BotFindCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "find", abstract: "List the ids whose name or value contains the text.")
    @Argument(help: "The text to look for in names, values and ids.") var text: String
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func run() {
        do {
            let pointer = try BotCLI.readPointer()
            let reply = try BotCLI.send(pointer) {
                BotRequest(command: .find, token: pointer.token, replyPath: $0, text: text)
            }
            if json {
                emitSuccess(command: "transcriber-cli bot find", data: reply, dbPath: nil)
            } else {
                print((reply.lines ?? []).joined(separator: "\n"))
            }
        } catch let failure as BotCLIFailure {
            BotCLI.fail("transcriber-cli bot find", failure)
        } catch {
            BotCLI.fail("transcriber-cli bot find", BotCLIFailure(code: BotReply.failedCode, message: error.localizedDescription, fix: nil))
        }
    }
}

// MARK: - 9. CLICK
struct BotClickCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "click", abstract: "Act on one control by its id and print what changed.")
    @Argument(help: "The id of the control, as `bot tree` prints it, with or without the leading #.") var id: String
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func run() {
        do {
            let pointer = try BotCLI.readPointer()
            let identifier = id.hasPrefix("#") ? String(id.dropFirst()) : id
            let reply = try BotCLI.send(pointer) {
                BotRequest(command: .click, token: pointer.token, replyPath: $0, identifier: identifier)
            }
            if json {
                emitSuccess(command: "transcriber-cli bot click", data: reply, dbPath: nil)
            } else {
                if let action = reply.action { print("ok: \(action)") }
                for line in reply.lines ?? [] { print(line) }
                if (reply.lines ?? []).isEmpty { print("(no visible change)") }
            }
        } catch let failure as BotCLIFailure {
            BotCLI.fail("transcriber-cli bot click", failure)
        } catch {
            BotCLI.fail("transcriber-cli bot click", BotCLIFailure(code: BotReply.failedCode, message: error.localizedDescription, fix: nil))
        }
    }
}

// MARK: - 10. SNAPSHOT
struct BotSnapshotCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "snapshot", abstract: "Draw the session's window into a PNG inside the session home.")
    @Option(name: .long, help: "The PNG file to write, inside the session home. Readable by you alone.") var out: String
    @Flag(name: .long, help: "Replace a file that already exists.") var force = false
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func run() {
        do {
            let pointer = try BotCLI.readPointer()
            let url = try BotCLI.picturePath(out, home: URL(fileURLWithPath: pointer.home), force: force)
            let reply = try BotCLI.send(pointer) {
                BotRequest(command: .snapshot, token: pointer.token, replyPath: $0,
                           out: url.path, overwrite: force)
            }
            if json {
                emitSuccess(command: "transcriber-cli bot snapshot", data: reply, dbPath: nil)
            } else if let shot = reply.snapshot {
                print("wrote \(shot.path)")
                print("size: \(shot.pixelWidth)x\(shot.pixelHeight) px")
            }
        } catch let failure as BotCLIFailure {
            BotCLI.fail("transcriber-cli bot snapshot", failure)
        } catch {
            BotCLI.fail("transcriber-cli bot snapshot", BotCLIFailure(code: BotReply.failedCode, message: error.localizedDescription, fix: nil))
        }
    }
}

// MARK: - 11. NAVIGATE
struct BotNavigateCommand: ParsableCommand {
    static let configuration = CommandConfiguration(commandName: "navigate", abstract: "Open a sidebar destination, as `ui navigate` names them.")
    @Argument(help: "One of \(UIInspectionScreen.allCases.map(\.rawValue).joined(separator: ", ")).") var screen: String
    @Flag(name: .long, help: "Print the JSON envelope instead of text.") var json = false

    func run() {
        do {
            guard let parsed = UIInspectionScreen.parse(screen) else {
                throw BotCLIFailure(code: BotReply.invalidCode, message: "Unknown screen \(screen).",
                                    fix: "Use one of \(UIInspectionScreen.allCases.map(\.rawValue).joined(separator: ", ")).")
            }
            let pointer = try BotCLI.readPointer()
            let reply = try BotCLI.send(pointer) {
                BotRequest(command: .navigate, token: pointer.token, replyPath: $0, screen: parsed.rawValue)
            }
            if json {
                emitSuccess(command: "transcriber-cli bot navigate", data: reply, dbPath: nil)
            } else {
                print("ok: \(reply.action ?? "navigate \(parsed.rawValue)")")
            }
        } catch let failure as BotCLIFailure {
            BotCLI.fail("transcriber-cli bot navigate", failure)
        } catch {
            BotCLI.fail("transcriber-cli bot navigate", BotCLIFailure(code: BotReply.failedCode, message: error.localizedDescription, fix: nil))
        }
    }
}
#endif
