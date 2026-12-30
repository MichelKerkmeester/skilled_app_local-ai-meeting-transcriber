// ───────────────────────────────────────────────────────────────
// MODULE: Terminal Meeting Files Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore
import Testing
@testable import TranscriberApp

/// The Terminal page as pure rules and wiring: the drop text a shell can only read as words, the
/// recorded list it drags from, the tabs that hold one session each and the width fold. No test
/// here starts a shell or reads the person's library: sessions stay idle, and the two shells that
/// read a quoted title run in a temporary home of their own.
@MainActor
@Suite("Terminal meeting files")
struct TerminalMeetingFilesTests {
    // MARK: - Drop text

    @Test("The number is digits only, without the hash the list draws")
    func numberIsDigitsOnly() {
        #expect(TerminalDropText.numberText(id: 411) == "411")
        #expect(TerminalDropText.numberText(id: 0) == "0")
        #expect(TerminalDropText.text(for: .number, id: 404, title: "Quillet weekly sync") == "404")
    }

    @Test("A title becomes one quoted word in zsh and sh, whatever it holds")
    func quotedTitleReadsBackInShells() throws {
        let home = FileManager.default.temporaryDirectory
            .appendingPathComponent("terminal-quoting-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: home) }
        let titles = [
            "Zorvane quarterly planning",
            "o'clock in the 'quoted' word",
            "costs $5 `now`; run & hide | pipe !bang * #hash",
            "double \"quotes\" stay inside",
            "-n looks like a flag",
            "back\\slash stays written",
            "emoji 🎉 and مرحبا text",
            "",
        ]
        for title in titles {
            let quoted = TerminalDropText.quotedTitle(title)
            #expect(quoted.hasPrefix("'") && quoted.hasSuffix("'"), "\(quoted)")
            for shell in ["/bin/zsh", "/bin/sh"] {
                let read = try shellReads(shell, quoted: quoted, home: home)
                #expect(read == title, "\(shell) read \(read.debugDescription) for \(title.debugDescription)")
            }
        }
    }

    /// Runs one shell command that prints the quoted word, in the temporary home, and returns what
    /// it printed. The word is the only shell input: nothing here opens a login shell or an agent.
    private func shellReads(_ shell: String, quoted: String, home: URL) throws -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: shell)
        process.arguments = ["-c", "printf %s \(quoted)"]
        process.currentDirectoryURL = home
        var environment = ProcessInfo.processInfo.environment
        environment["HOME"] = home.path
        environment["CFFIXED_USER_HOME"] = home.path
        process.environment = environment
        let output = Pipe()
        process.standardOutput = output
        process.standardError = Pipe()
        try process.run()
        process.waitUntilExit()
        let data = output.fileHandleForReading.readDataToEndOfFile()
        try #require(process.terminationStatus == 0, "\(shell) refused \(quoted)")
        return String(decoding: data, as: UTF8.self)
    }

    @Test("Every control character becomes a space before a title is quoted")
    func controlCharactersBecomeSpaces() {
        let hostile = "line\nbreak\rcarriage\ttab\u{1B}[31mred\u{7F}del\u{85}next\u{0}nul"
        let sanitized = TerminalDropText.sanitized(hostile)
        #expect(sanitized == "line break carriage tab [31mred del next nul")
        #expect(sanitized.count == hostile.count)
        #expect(TerminalDropText.quotedTitle(hostile) == "'line break carriage tab [31mred del next nul'")
        for scalar in sanitized.unicodeScalars {
            #expect(!TerminalDropText.isControlScalar(scalar))
        }
    }

    @Test("An empty title inserts two single quotes")
    func emptyTitleQuotes() {
        #expect(TerminalDropText.quotedTitle("") == "''")
        #expect(TerminalDropText.text(for: .title, id: 9, title: "") == "''")
    }

    @Test("Inserted bytes hold no newline and no control byte but the paste brackets")
    func insertionBytesAreSafe() {
        let hostile = "run\nrm -rf\u{1B}[200~now"
        for choice in [TerminalInsertChoice.number, .title] {
            let plain = TerminalDropText.insertionBytes(for: choice, id: 411, title: hostile, bracketedPaste: false)
            #expect(!plain.contains(0x0A))
            #expect(!plain.contains(0x1B))
            #expect(plain.last != 0x0A)
            let bracketed = TerminalDropText.insertionBytes(for: choice, id: 411, title: hostile, bracketedPaste: true)
            #expect(Array(bracketed.prefix(6)) == [0x1B, 0x5B, 0x32, 0x30, 0x30, 0x7E])
            #expect(Array(bracketed.suffix(6)) == [0x1B, 0x5B, 0x32, 0x30, 0x31, 0x7E])
            #expect(!Array(bracketed.dropFirst(6).dropLast(6)).contains(0x0A))
            #expect(!Array(bracketed.dropFirst(6).dropLast(6)).contains(0x1B))
        }
        #expect(TerminalDropText.text(for: .title, id: 411, title: "Zorvane quarterly planning")
            == "'Zorvane quarterly planning'")
    }

    @Test("A drag payload carries only the choice and the number, and foreign text decodes to nothing")
    func dragPayloadRoundTrips() {
        #expect(TerminalDragSession.decode("number|411")?.choice == .number)
        #expect(TerminalDragSession.decode("number|411")?.meetingID == 411)
        #expect(TerminalDragSession.decode("title|404")?.choice == .title)
        #expect(TerminalDragSession.decode("title|404")?.meetingID == 404)
        #expect(TerminalDragSession.decode("/Users/someone/a file.txt") == nil)
        #expect(TerminalDragSession.decode("https://example.invalid/x") == nil)
        #expect(TerminalDragSession.decode("number|not-a-number") == nil)
        #expect(TerminalDragSession.decode("title|411|extra") == nil)
        _ = TerminalDragSession.begin(choice: .title, meetingID: 409)
        #expect(TerminalDragSession.choice == .title)
        #expect(TerminalDragSession.meetingID == 409)
        TerminalDragSession.clear()
        #expect(TerminalDragSession.choice == nil)
        #expect(TerminalDragSession.meetingID == nil)
    }

    // MARK: - List logic

    private func row(_ id: Int64, _ title: String, _ start: String, recorded: Bool = true,
                     duration: Double = 1_500) -> FolderMeetingRow {
        FolderMeetingRow(id: id, title: title, startTime: start, durationSeconds: duration,
                         folderID: nil, hasRecording: recorded)
    }

    private func decemberRows() -> [FolderMeetingRow] {
        [
            row(412, "Halvik launch standup", "2026-12-10T11:03:00Z"),
            row(411, "Zorvane quarterly planning", "2026-12-10T09:53:00Z"),
            row(409, "Vantor budget review", "2026-12-09T14:00:00Z"),
            row(410, "Quillet design review", "2026-12-09T09:53:00Z"),
            row(408, "Brennix Labs onboarding", "2026-11-08T10:30:00Z"),
            // A meeting whose audio was not kept was recorded too: its length stands, its stored
            // audio does not, and the meeting pages list it.
            row(405, "Audio gone review", "2026-11-06T16:45:00Z", recorded: false),
            // A meeting that was never recorded has neither length nor stored audio.
            row(407, "Telodo roadmap sync", "2026-11-07T16:45:00Z", recorded: false, duration: 0),
            row(406, "Fen-Karu launch retro", "not-a-date"),
        ]
    }

    @Test("The list holds recorded meetings newest first, and a row without a readable start stays out")
    func recordedItemsNewestFirst() {
        let items = TerminalMeetingListLogic.recordedItems(from: decemberRows())
        #expect(items.map(\.id) == [412, 411, 409, 410, 408, 405])
    }

    @Test("Sections stand under their month headings with the count of shown recordings")
    func sectionsGroupByMonth() {
        let items = TerminalMeetingListLogic.recordedItems(from: decemberRows())
        let sections = TerminalMeetingListLogic.sections(of: items, query: "")
        #expect(sections.map(\.title) == ["December 2026", "November 2026"])
        #expect(sections.map(\.recordingsText) == ["4 recordings", "2 recordings"])
        #expect(sections.first?.items.map(\.id) == [412, 411, 409, 410])
        let searched = TerminalMeetingListLogic.sections(of: items, query: "zorvane")
        #expect(searched.count == 1)
        #expect(searched.first?.recordingsText == "1 recording")
        #expect(searched.first?.items.map(\.id) == [411])
    }

    @Test("The find field narrows by title, whatever its case")
    func matchingByTitle() {
        let items = TerminalMeetingListLogic.recordedItems(from: [
            row(1, "Café planning", "2026-12-10T11:03:00Z"),
            row(2, "Budget review", "2026-12-09T11:03:00Z"),
        ])
        #expect(TerminalMeetingListLogic.matching(items, query: " café ").map(\.id) == [1])
        #expect(TerminalMeetingListLogic.matching(items, query: "CAFÉ").map(\.id) == [1])
        #expect(TerminalMeetingListLogic.matching(items, query: "").map(\.id) == [1, 2])
        #expect(TerminalMeetingListLogic.matching(items, query: "absent").isEmpty)
    }

    @Test("The kept items stand while the rows stand and rebuild when one title changes")
    @MainActor func recordedItemsCacheByRows() {
        let cache = TerminalRecordedItemsCache()
        let rows = decemberRows()
        #expect(cache.items(from: rows).map(\.id) == [412, 411, 409, 410, 408, 405])
        #expect(cache.items(from: rows) == TerminalMeetingListLogic.recordedItems(from: rows))

        // A rename keeps the count and both ends of the list, so only the rows themselves
        // can tell that the kept items are old.
        var renamed = rows
        let middle = rows.count / 2
        let old = rows[middle]
        renamed[middle] = row(old.id, "Renamed synthetic", old.startTime)
        #expect(cache.items(from: renamed) == TerminalMeetingListLogic.recordedItems(from: renamed))
        #expect(cache.items(from: renamed).contains { $0.title == "Renamed synthetic" })
    }

    @Test("The kept items rebuild when a start, a length or stored audio changes")
    @MainActor func recordedItemsCacheRebuildsOnRowChanges() {
        let cache = TerminalRecordedItemsCache()
        let rows = [
            row(1, "Alpha", "2026-12-10T11:03:00Z"),
            row(2, "Beta", "2026-12-09T11:03:00Z", recorded: false, duration: 0),
        ]
        #expect(cache.items(from: rows).map(\.id) == [1])
        var moved = rows
        moved[0] = row(1, "Alpha", "2026-11-10T11:03:00Z")
        let movedItems = cache.items(from: moved)
        #expect(movedItems == TerminalMeetingListLogic.recordedItems(from: moved))
        #expect(movedItems.first?.monthTitle == "November 2026")
        var recorded = moved
        recorded[1] = row(2, "Beta", "2026-12-09T11:03:00Z")
        #expect(cache.items(from: recorded).map(\.id) == [2, 1])
        var unrecorded = recorded
        unrecorded[1] = row(2, "Beta", "2026-12-09T11:03:00Z", recorded: false, duration: 0)
        #expect(cache.items(from: unrecorded).map(\.id) == [1])
    }

    @Test("The kept items key holds the locale and calendar the titles and headings read")
    func recordedItemsCacheKeyHoldsLocaleAndCalendar() {
        let rows = decemberRows()
        let key = TerminalRecordedItemsCache.key(for: rows)
        #expect(key.rows == rows)
        #expect(key.localeID == Locale.current.identifier)
        #expect(key.calendarID == Calendar.current.identifier)
        #expect(key.timeZoneID == Calendar.current.timeZone.identifier)
        let otherLocale = TerminalRecordedItemsCache.CacheKey(
            rows: rows, localeID: "fr_FR", calendarID: key.calendarID, timeZoneID: key.timeZoneID)
        #expect(otherLocale != key)
        let otherZone = TerminalRecordedItemsCache.CacheKey(
            rows: rows, localeID: key.localeID, calendarID: key.calendarID, timeZoneID: "Pacific/Kiritimati")
        #expect(otherZone != key)
    }

    @Test("The find field folds capitals and accents, in either accent form, and reads other scripts whole")
    func matchingFoldsAccentsAndScripts() {
        let items = TerminalMeetingListLogic.recordedItems(from: [
            row(1, "Caf\u{00E9} planning", "2026-12-10T11:03:00Z"),
            row(2, "Cafe\u{0301} sync", "2026-12-09T11:03:00Z"),
            row(3, "\u{4F1A}\u{8B70}\u{306E}\u{8A08}\u{753B}", "2026-12-08T11:03:00Z"),
            row(4, "Launch \u{1F389} party", "2026-12-07T11:03:00Z"),
        ])
        #expect(TerminalMeetingListLogic.matching(items, query: "cafe").map(\.id) == [1, 2])
        #expect(TerminalMeetingListLogic.matching(items, query: "CAFE").map(\.id) == [1, 2])
        #expect(TerminalMeetingListLogic.matching(items, query: "caf\u{00E9}").map(\.id) == [1, 2])
        #expect(TerminalMeetingListLogic.matching(items, query: "cafe\u{0301}").map(\.id) == [1, 2])
        #expect(TerminalMeetingListLogic.matching(items, query: "\u{4F1A}\u{8B70}").map(\.id) == [3])
        #expect(TerminalMeetingListLogic.matching(items, query: "\u{8A08}\u{753B}").map(\.id) == [3])
        #expect(TerminalMeetingListLogic.matching(items, query: "\u{1F389}").map(\.id) == [4])
        #expect(TerminalMeetingListLogic.matching(items, query: "launch").map(\.id) == [4])
    }

    @Test("The Terminal drawing meetings read one time in the list, the shell lines and the meeting page")
    func drawingMeetingsReadOneTime() throws {
        let fixture = try Fixture.make()
        fixture.showTerminalDrawingMeetings()
        let items = TerminalMeetingListLogic.recordedItems(from: fixture.appState.folderBrowserMeetings)
        #expect(items.count == 9)
        for item in items where [412, 411, 409].contains(item.id) {
            let line = try #require(Fixture.terminalDrawingLines.first { $0.hasPrefix("\(item.id) ") })
            let parts = line.split(separator: " ").map(String.init)
            let shellDate = try #require(parts.count > 2 ? parts[1] : nil)
            let shellTime = try #require(parts.count > 2 ? parts[2] : nil)
            let listText = TranscriberDateFormatting.listDateTime(item.date)
            #expect(listText.contains(shellDate), "\(item.id): list \(listText), shell \(line)")
            #expect(listText.contains(shellTime), "\(item.id): list \(listText), shell \(line)")
            let headerText = MeetingHeaderText.dateAndTime(startTime: item.row.startTime)
            #expect(headerText.contains(shellTime) || headerText.contains("0" + shellTime),
                    "\(item.id): header \(headerText), shell \(line)")
        }
    }

    @Test("No recorded meetings and no match say different words")
    func emptyTextsDiffer() {
        #expect(TerminalMeetingListLogic.emptyText(recordedCount: 0, matchedCount: 0, query: "")
            == .noRecordings)
        #expect(TerminalMeetingListLogic.emptyText(recordedCount: 0, matchedCount: 0, query: "x")
            == .noRecordings)
        #expect(TerminalMeetingListLogic.emptyText(recordedCount: 3, matchedCount: 0, query: " quillet ")
            == .noMatches("quillet"))
        #expect(TerminalMeetingListLogic.emptyText(recordedCount: 3, matchedCount: 1, query: "quillet") == nil)
        #expect(TerminalMeetingListLogic.EmptyText.noRecordings.title != TerminalMeetingListLogic.EmptyText.noMatches("x").title)
        #expect(TerminalMeetingListLogic.EmptyText.noRecordings.detail.contains("recording"))
    }

    @Test("Arrow keys clamp at both ends of the shown rows")
    func siblingClamps() {
        let items = TerminalMeetingListLogic.recordedItems(from: decemberRows())
        #expect(TerminalMeetingListLogic.sibling(of: 412, in: items, offset: 1)?.id == 411)
        #expect(TerminalMeetingListLogic.sibling(of: 412, in: items, offset: -1)?.id == 412)
        #expect(TerminalMeetingListLogic.sibling(of: 405, in: items, offset: 1)?.id == 405)
        #expect(TerminalMeetingListLogic.sibling(of: nil, in: items, offset: 1)?.id == 412)
        #expect(TerminalMeetingListLogic.sibling(of: nil, in: items, offset: -1)?.id == 405)
        #expect(TerminalMeetingListLogic.sibling(of: 999, in: items, offset: 1)?.id == 412)
        #expect(TerminalMeetingListLogic.sibling(of: 411, in: [], offset: 1) == nil)
    }

    @Test("Ten thousand rows search and group without losing a match")
    func tenThousandRows() {
        var rows: [FolderMeetingRow] = []
        rows.reserveCapacity(10_000)
        for index in 0..<10_000 {
            let month = 1 + (index % 12)
            let day = 1 + (index % 28)
            rows.append(row(Int64(index + 1), "Invented meeting \(index)",
                            String(format: "2026-%02d-%02dT11:03:00Z", month, day)))
        }
        let items = TerminalMeetingListLogic.recordedItems(from: rows)
        #expect(items.count == 10_000)
        #expect(TerminalMeetingListLogic.matching(items, query: "meeting 9999").map(\.id) == [10_000])
        let sections = TerminalMeetingListLogic.sections(of: items, query: "")
        #expect(sections.reduce(0) { $0 + $1.items.count } == 10_000)
        #expect(sections.count == 12)
    }

    // MARK: - Tabs and sessions

    @Test("The page starts with a Shell tab and an Agent tab, and neither holds a process")
    func defaultTabsHoldNoProcess() {
        let store = TerminalTabStore(agentSession: AgentTerminalSession(), shellSession: AgentTerminalSession())
        #expect(store.tabs.map(\.kind) == [.shell, .agent])
        #expect(store.selectedTab?.kind == .shell)
        for tab in store.tabs {
            #expect(tab.session.state == .idle)
            #expect(tab.session.terminalView == nil)
        }
    }

    @Test("Opening the page and adding a tab start no process")
    func addingATabStartsNothing() {
        let store = TerminalTabStore(agentSession: AgentTerminalSession(), shellSession: AgentTerminalSession())
        let added = store.addTab(kind: .agent)
        #expect(store.tabs.count == 3)
        #expect(store.selectedTab?.id == added.id)
        #expect(added.kind == .agent)
        #expect(added.session.state == .idle)
        #expect(added.session.terminalView == nil)
        let plain = store.addTab(kind: .shell)
        #expect(plain.kind == .shell)
        #expect(plain.session.state == .idle)
    }

    @Test("Each tab keeps its own session when the shown tab changes")
    func tabsKeepOwnSessions() {
        let agent = AgentTerminalSession()
        let shell = AgentTerminalSession()
        let store = TerminalTabStore(agentSession: agent, shellSession: shell)
        let shellTab = store.tabs.first { $0.kind == .shell }
        store.select(id: store.tabs.first { $0.kind == .agent }?.id ?? UUID())
        #expect(store.selectedTab?.session === agent)
        if let shellTab { store.select(id: shellTab.id) }
        #expect(store.selectedTab?.session === shell)
        #expect(store.windowAgentSession === agent)
    }

    @Test("Closing a tab shows its neighbour, refuses the last tab and asks only while a shell runs")
    func closingTabs() {
        #expect(TerminalTabCloseDecision.decide(running: false, isLast: false) == .close)
        #expect(TerminalTabCloseDecision.decide(running: true, isLast: false) == .confirm)
        #expect(TerminalTabCloseDecision.decide(running: true, isLast: true) == .refusedLast)
        #expect(TerminalTabCloseDecision.decide(running: false, isLast: true) == .refusedLast)
        let store = TerminalTabStore(agentSession: AgentTerminalSession(), shellSession: AgentTerminalSession())
        let extra = store.addTab(kind: .shell)
        #expect(store.selectedTab?.id == extra.id)
        store.closeTab(id: extra.id)
        #expect(store.tabs.count == 2)
        #expect(store.selectedTab?.kind == .agent)
        let agentID = store.tabs.first { $0.kind == .agent }?.id
        if let agentID { store.closeTab(id: agentID) }
        #expect(store.tabs.count == 1)
        #expect(store.selectedTab?.kind == .shell)
        if let only = store.selectedTab { store.closeTab(id: only.id) }
        #expect(store.tabs.count == 1)
    }

    @Test("The chat window shows the page Agent shell, and the shared session after its tab closes")
    func windowAgentSessionFallsBack() {
        let agent = AgentTerminalSession()
        let store = TerminalTabStore(agentSession: agent, shellSession: AgentTerminalSession())
        #expect(store.windowAgentSession === agent)
        if let agentTab = store.tabs.first(where: { $0.kind == .agent }) {
            store.closeTab(id: agentTab.id)
        }
        #expect(store.windowAgentSession === AgentTerminalSession.shared)
    }

    @Test("Private mode turns every tab's face off, and ending idle sessions starts nothing")
    func privateModeCoversEveryTab() {
        let store = TerminalTabStore(agentSession: AgentTerminalSession(), shellSession: AgentTerminalSession())
        _ = store.addTab(kind: .shell)
        #expect(store.tabs.count == 3)
        for tab in store.tabs {
            #expect(AgentTerminalScreenPolicy.face(privateMode: true, sessionRunning: tab.session.state == .running, sessionExited: false)
                == .disabledPrivateMode)
            tab.session.endForPrivateMode(privateMode: true)
            #expect(tab.session.state == .idle)
            #expect(tab.session.terminalView == nil)
        }
    }

    @Test("One surface keeps the terminal view and the other is told where it is")
    func hostingIsExclusive() {
        let session = AgentTerminalSession()
        #expect(session.beginHosting(surface: "Terminal page"))
        #expect(session.hostSurfaceName == "Terminal page")
        #expect(!session.beginHosting(surface: "Chat window"))
        #expect(session.beginHosting(surface: "Terminal page"))
        session.releaseHosting(surface: "Chat window")
        #expect(session.hostSurfaceName == "Terminal page")
        session.releaseHosting(surface: "Terminal page")
        #expect(session.hostSurfaceName == nil)
        #expect(session.beginHosting(surface: "Chat window"))
    }

    @Test("An insert while nothing runs sends nothing and starts nothing")
    func insertWhileIdleSendsNothing() {
        let session = AgentTerminalSession()
        #expect(!session.insertMeetingText(choice: .number, id: 411, title: "Zorvane quarterly planning"))
        #expect(!session.insertMeetingText(choice: .title, id: 411, title: "Zorvane quarterly planning"))
        #expect(session.state == .idle)
        #expect(session.terminalView == nil)
    }

    @Test("A plain shell plan opens a login shell in the home folder with no folder setup")
    func plainShellPlan() {
        let home = "/private/tmp/terminal-home-fixture"
        let plan = AgentTerminalLaunchPlan.makePlainShell(
            environment: ["SHELL": "/bin/zsh", "PATH": "/usr/bin:/bin"],
            appExecutableFolder: "/fixture/app",
            homeDirectory: home)
        #expect(plan.workingDirectory == home)
        #expect(plan.executable == "/bin/zsh")
        #expect(plan.arguments == ["-l", "-i"])
        #expect(plan.childEnvironment.contains("PATH=/fixture/app:/usr/bin:/bin"))
        #expect(plan.childEnvironment.contains("TRANSCRIBER_CLI=/fixture/app/transcriber-cli"))
    }

    // MARK: - Layout

    @Test("The list folds below 704 unzoomed points at every zoom step")
    func foldWidths() {
        #expect(TerminalPageLayoutLogic.showsListInline(contentWidth: 704, zoomFactor: 1))
        #expect(!TerminalPageLayoutLogic.showsListInline(contentWidth: 703, zoomFactor: 1))
        #expect(TerminalPageLayoutLogic.showsListInline(contentWidth: 1056, zoomFactor: 1.5))
        #expect(!TerminalPageLayoutLogic.showsListInline(contentWidth: 1055, zoomFactor: 1.5))
        #expect(TerminalPageLayoutLogic.showsListInline(contentWidth: 1408, zoomFactor: 2))
        #expect(!TerminalPageLayoutLogic.showsListInline(contentWidth: 1000, zoomFactor: 2))
        #expect(TerminalPageLayoutLogic.showsListInline(contentWidth: 1920, zoomFactor: 1))
        #expect(TerminalPageLayoutLogic.showsListInline(contentWidth: 1920, zoomFactor: 2))
    }

    @Test("The folded list leaves the terminal its least width once its own titles can be read")
    func overlayKeepsTerminalWidth() {
        for content: CGFloat in stride(from: 660, through: 1920, by: 20) {
            let overlay = TerminalPageLayoutLogic.overlayListWidthUnzoomed(contentWidthUnzoomed: content)
            #expect(content - overlay >= TerminalPageLayoutLogic.minimumTerminalUnzoomed - 0.5)
            #expect(overlay <= TerminalPageLayoutLogic.sidePanelUnzoomed(contentWidthUnzoomed: content) + 0.5)
        }
        for content: CGFloat in stride(from: 260, to: 660, by: 20) {
            #expect(TerminalPageLayoutLogic.overlayListWidthUnzoomed(contentWidthUnzoomed: content)
                    == TerminalPageLayoutLogic.minimumOverlayListUnzoomed)
        }
        #expect(TerminalPageLayoutLogic.overlayListWidthUnzoomed(contentWidthUnzoomed: 200) == 200)
        #expect(TerminalPageLayoutLogic.sidePanelUnzoomed(contentWidthUnzoomed: 900) == 284)
        #expect(TerminalPageLayoutLogic.sidePanelUnzoomed(contentWidthUnzoomed: 1000) == 300)
        #expect(TerminalPageLayoutLogic.sidePanelUnzoomed(contentWidthUnzoomed: 1200) == 344)
    }

    // MARK: - Wiring

    @Test("The sidebar Terminal row opens the page, the dashboard hosts it and the bar names its keys")
    func pageWiring() throws {
        let page = try Self.appSource("terminal-page-view.swift")
        let copy = try Self.appSource("terminal-copy.swift")
        #expect(page.contains("TranscriberActionBar("))
        #expect(page.contains("title: TerminalCopy.Page.title"))
        #expect(page.contains("secondaryLabel: appState.privateMode ? nil : TerminalCopy.Page.newTab"))
        #expect(page.contains("secondaryEnabled: !appState.privateMode"))
        #expect(copy.contains("static let title = \"Terminal\""))
        #expect(copy.contains("static let newTab = \"New tab\""))
        #expect(page.contains("onActions: openActionsMenu"))
        #expect(page.contains("placement: .headerWithRule"))
        #expect(page.contains("barHeight: TranscriberPageGrid.pageBarHeight"))
        #expect(page.contains(".keyboardShortcut(\"t\", modifiers: .command)"))
        #expect(page.contains(".keyboardShortcut(\"k\", modifiers: .command)"))
        #expect(page.contains("TranscriberUnderlineTabs("))
        #expect(page.contains("accessibilityTitle:"))
        #expect(page.contains("TerminalCopy.Page.tabAccessibilityTitle("))
        #expect(copy.contains(", running"))
        #expect(copy.contains(", not running"))
        #expect(page.contains(".onDrop(of: [terminalMeetingDragType], delegate: dropDelegate(for: tab.session))"))
        #expect(page.contains("TerminalPageLayoutLogic.showsListInline"))
        #expect(page.contains("TranscriberButtonLabel(TerminalCopy.Page.meetings)"))
        #expect(copy.contains("static let meetings = \"Meetings\""))
        #expect(page.contains("listOverlayOpen.toggle()"))
        #expect(page.contains(".transcriberDialog(isPresented: $confirmCloseTab, title: TerminalCopy.Page.closeRunningTitle"))
        #expect(copy.contains("static let closeRunningTitle = \"Close this running shell?\""))
        #expect(page.contains("privateFace"))
        #expect(page.contains("TerminalCopy.Page.privateTitle"))
        #expect(!page.contains("startProcess"))

        let list = try Self.appSource("terminal-meeting-list.swift")
        #expect(list.contains("\"Find a meeting…\""))
        #expect(list.contains("Drag into the shell to insert an ID or text."))
        #expect(list.contains(".onDrag {"))
        #expect(list.contains("NSEvent.modifierFlags.contains(.option)"))
        #expect(list.contains(".onKeyPress(keys: [.return])"))
        #expect(list.contains(".onKeyPress(.upArrow)"))
        #expect(list.contains(".onKeyPress(.downArrow)"))
        #expect(list.contains("accessibilityAction(named: \"Insert number\")"))
        #expect(list.contains("accessibilityAction(named: \"Insert title\")"))
        #expect(list.contains("TranscriberListSectionHeader(title: section.title, facts: section.recordingsText)"))
        #expect(list.contains("foldedSearchText"))
        #expect(list.contains(".diacriticInsensitive"))
        #expect(list.contains("row.durationSeconds > 0"))
        #expect(list.contains("TranscriberTheme.captionMedium()"))
        #expect(list.contains(".transcriberHelp(item.title)"))
        #expect(!list.contains(".animation("))

        let sidebar = try Self.appSource("design-system/organisms/sidebar-view.swift")
        #expect(sidebar.contains("sidebarItem(tab: tab"))
        #expect(sidebar.contains("collapsedItem(tab: tab"))
        #expect(!sidebar.contains("sidebarWindowItem(mode: .terminal"))
        #expect(!sidebar.contains("collapsedWindowItem(mode: .terminal"))
        #expect(sidebar.contains("SidebarFixedRows.tabs(privateMode:"))
        let order = try Self.appSource("sidebar-order.swift")
        #expect(order.contains("[.meetingChat, .terminal]"))
        #expect(order.contains("AgentTerminalScreenPolicy.sidebarItemVisible"))

        let dashboard = try Self.appSource("dashboard-root-view.swift")
        #expect(dashboard.contains("case .terminal:"))
        #expect(dashboard.contains("TerminalPageView(appState: appState, controller: controller)"))

        let state = try Self.appSource("app-state.swift")
        #expect(state.contains("case terminal"))
        #expect(state.contains("var terminalTabs = TerminalTabStore()"))

        let window = try Self.appSource("chat-window-controller.swift")
        #expect(window.contains("terminalTabs.windowAgentSession"))
        #expect(window.contains("kind: .agent, surface: \"Chat window\""))

        let screen = try Self.appSource("agent-terminal-screen.swift")
        #expect(screen.contains("TerminalShellIdleView(notice: notice, onStart: start)"))
        #expect(screen.contains("makePlainShell"))
        #expect(screen.contains("hostedElsewhere"))
        #expect(screen.contains("terminalPageInset"))
        #expect(screen.contains("TerminalCopy.Screen.shownOnTerminalPage"))
        #expect(screen.contains("TerminalCopy.Screen.shownInChatWindow"))
        #expect(copy.contains("static let shownOnTerminalPage = \"The shell is shown on the Terminal page.\""))
        #expect(copy.contains("static let shownInChatWindow = \"The shell is shown in the chat window.\""))

        let view = try Self.appSource("agent-terminal-view.swift")
        #expect(view.contains("terminalStateSnapshot().bracketedPasteMode"))
        #expect(view.contains("TerminalDropText.insertionBytes"))
        #expect(view.contains("beginHosting(surface: surface)"))
    }

    @Test("The row date text stands on the item, and the row draws once per changed input")
    func rowTextAndRedrawGuards() throws {
        let rows = decemberRows()
        let items = TerminalMeetingListLogic.recordedItems(from: rows)
        for item in items {
            #expect(item.dateTimeText == TranscriberDateFormatting.listDateTime(item.date),
                    "the stored date text must read as the row always read it")
        }
        let list = try Self.appSource("terminal-meeting-list.swift")
        // The row stacks the words the item carries, so no draw formats a date again.
        #expect(list.contains("Text(item.dateTimeText)"))
        #expect(list.contains("let dateTimeText"))
        // A row handed the same item, plate and insert state draws nothing new.
        #expect(list.contains("extension TerminalMeetingRow: Equatable"))
        #expect(list.contains(".equatable()"))
        // The insert menu builds its sections when it opens, not on every row draw.
        #expect(list.contains("lazySections:"))
        // A menu region standing at the same frame in the same window registers once.
        let menu = try Self.appSource("design-system/organisms/item-context-menu.swift")
        #expect(menu.contains("registeredFrame == frame"))
    }

    @Test("A foreign drag is refused by the drop target and decodes to no meeting")
    func foreignDropCase() throws {
        #expect(TerminalDragSession.decode("public.file-url") == nil)
        #expect(TerminalDragSession.decode("plain text dropped here") == nil)
        let page = try Self.appSource("terminal-page-view.swift")
        #expect(page.contains("info.hasItemsConforming(to: [terminalMeetingDragType])"))
        #expect(page.contains("session.state == .running"))
        #expect(page.contains("guard let item = lookup(id) else { return }"))
    }

    @Test("closing Terminal tabs returns the notification observers to their baseline")
    @MainActor
    func closingTabsRemovesNotificationObservers() async throws {
        let center = ObserverCountingCenter()
        let store = TerminalTabStore(notificationCenter: center)
        let baseline = center.activeCount
        #expect(baseline > 0)
        for _ in 0..<1_000 {
            weak var released: AgentTerminalSession?
            do {
                let tab = store.addTab(kind: .shell)
                released = tab.session
                store.closeTab(id: tab.id)
            }
            #expect(released == nil)
        }
        #expect(center.activeCount == baseline)
    }

    // MARK: - Helpers

    /// The package root of the running test bundle, so a source scan reads the same tree the
    /// tests were built from, in the clone and in the gate's cache copy alike.
    private static var packageRoot: URL {
        URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .deletingLastPathComponent()
    }

    private static func appSource(_ name: String) throws -> String {
        try String(
            contentsOf: packageRoot.appendingPathComponent("sources/native-app").appendingPathComponent(name),
            encoding: .utf8
        )
    }
}

private final class ObserverCountingCenter: NotificationCenter, @unchecked Sendable {
    private let lock = NSLock()
    private var active: Set<ObjectIdentifier> = []

    var activeCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return active.count
    }

    override func addObserver(forName name: NSNotification.Name?, object obj: Any?, queue: OperationQueue?,
                              using block: @escaping @Sendable (Notification) -> Void) -> any NSObjectProtocol {
        let token = super.addObserver(forName: name, object: obj, queue: queue, using: block)
        lock.lock()
        active.insert(ObjectIdentifier(token as AnyObject))
        lock.unlock()
        return token
    }

    override func removeObserver(_ observer: Any) {
        lock.lock()
        active.remove(ObjectIdentifier(observer as AnyObject))
        lock.unlock()
        super.removeObserver(observer)
    }
}
