// ───────────────────────────────────────────────────────────────
// MODULE: Chat Page Layout Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import Foundation
import QuartzCore
import SwiftUI
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Chat page layout")
struct ChatPageLayoutTests {
    private var day: Date { Date(timeIntervalSince1970: 1_767_200_000) }

    private func choice(_ id: Int64, _ title: String, daysAgo: Double, folderID: Int64? = nil, minutes: Double? = 25) -> MeetingChatSourceChoice {
        MeetingChatSourceChoice(id: id, title: title, startDate: day.addingTimeInterval(-daysAgo * 86_400),
                                folderID: folderID, meetingLengthSeconds: minutes.map { $0 * 60 })
    }

    private func citation(_ key: String, meetingID: Int64, kind: MeetingChatSourceKind = .transcript, timestamp: String? = "00:00:31") -> MeetingChatCitation {
        MeetingChatCitation(sourceKey: key, meetingID: meetingID, title: "Meeting \(meetingID)",
                            startDate: day, kind: kind, excerpt: "[00:00:31] Avery Quinn: We keep the old path.",
                            range: .init(location: 0, length: 10), timestamp: timestamp, revision: "r\(meetingID)")
    }

    private func record(startTime: String, transcript: String, duration: Double = 1500) -> MeetingRecord {
        MeetingRecord(id: 7, title: "Zorvane quarterly planning", startTime: startTime, durationSeconds: duration,
                      rawTranscript: transcript, formattedNotes: "", wordCount: 10, folderID: nil)
    }

    // MARK: Columns and folds

    @Test("the page folds the pane below 904 and the list below 620 unzoomed points")
    func foldWidths() {
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 1920, paneRequested: false, listRequested: false) == .init(showsList: true, showsPane: true, paneOverlays: false))
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 904, paneRequested: false, listRequested: false).showsPane)
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 903, paneRequested: false, listRequested: false) == .init(showsList: true, showsPane: false, paneOverlays: false))
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 620, paneRequested: false, listRequested: false).showsList)
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 619, paneRequested: false, listRequested: false) == .init(showsList: false, showsPane: false, paneOverlays: false))
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 320, paneRequested: false, listRequested: false).showsList == false)
    }

    @Test("a requested pane overlays below the fold and an unmeasured width keeps every part")
    func requestedPaneOverlays() {
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 800, paneRequested: true, listRequested: false) == .init(showsList: true, showsPane: true, paneOverlays: true))
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 1200, paneRequested: true, listRequested: false).paneOverlays == false)
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 500, paneRequested: false, listRequested: true).showsList)
        #expect(ChatPageLayoutPlan.plan(unzoomedWidth: 0, paneRequested: false, listRequested: false) == .init(showsList: true, showsPane: true, paneOverlays: false))
    }

    @Test("the fold thresholds hold at the zoom steps as drawing widths")
    func foldsAtZoomSteps() {
        for factor in [CGFloat(1), 1.5, 2] {
            let atPane = (ChatPageLayoutPlan.paneFoldWidth * factor) / factor
            let belowPane = ((ChatPageLayoutPlan.paneFoldWidth - 1) * factor) / factor
            #expect(ChatPageLayoutPlan.plan(unzoomedWidth: atPane, paneRequested: false, listRequested: false).showsPane)
            #expect(!ChatPageLayoutPlan.plan(unzoomedWidth: belowPane, paneRequested: false, listRequested: false).showsPane)
        }
    }

    // MARK: Starting scope

    @Test("before any scope was used a new chat starts with all meetings of the last 30 days")
    func startingScopeDefault() {
        let scope = ChatPageScopeLogic.startingScope(lastUsed: nil, now: day)
        #expect(scope.selection == .all)
        #expect(scope.isLast30Days == true)
        #expect(ChatPageScopeLogic.isLast30Days(scope, now: day))
        let tomorrow = day.addingTimeInterval(86_400)
        // The flag keeps it a moving range on the next day, and the starting scope rebases it.
        #expect(ChatPageScopeLogic.isLast30Days(scope, now: tomorrow))
        #expect(ChatPageScopeLogic.startingScope(lastUsed: scope, now: tomorrow).startDate == ChatPageScopeLogic.last30Days(now: tomorrow).start)
    }

    @Test("a new chat starts with the scope used last and a fixed range stays fixed")
    func startingScopeLastUsed() {
        let fixed = MeetingChatScope(selection: .folder(3), startDate: day.addingTimeInterval(-86_400 * 5), endDateExclusive: day)
        #expect(ChatPageScopeLogic.startingScope(lastUsed: fixed, now: day.addingTimeInterval(86_400 * 9)) == fixed)
        let meetings = MeetingChatScope(selection: .meetings([4, 9]))
        #expect(ChatPageScopeLogic.startingScope(lastUsed: meetings, now: day) == meetings)
    }

    @Test("a remembered last 30 days range moves with the day and keeps its selection")
    func startingScopeRebases() {
        var scope = MeetingChatScope(selection: .folder(2))
        let window = ChatPageScopeLogic.last30Days(now: day)
        scope.startDate = window.start; scope.endDateExclusive = window.end; scope.isLast30Days = true
        let next = day.addingTimeInterval(86_400 * 4)
        let rebased = ChatPageScopeLogic.startingScope(lastUsed: scope, now: next)
        #expect(rebased.selection == .folder(2))
        #expect(rebased.startDate == ChatPageScopeLogic.last30Days(now: next).start)
        #expect(rebased.endDateExclusive == ChatPageScopeLogic.last30Days(now: next).end)
        // Without the flag, a range spelling that window for its own last day also moves.
        var legacy = scope; legacy.isLast30Days = nil
        #expect(ChatPageScopeLogic.startingScope(lastUsed: legacy, now: next).startDate == ChatPageScopeLogic.last30Days(now: next).start)
    }

    // MARK: Scope chips

    @Test("chips name one limit each: folder and last 30 days, all meetings, or chosen meetings")
    func scopeChips() {
        let window = ChatPageScopeLogic.last30Days(now: day)
        let folderScope = MeetingChatScope(selection: .folder(5), startDate: window.start, endDateExclusive: window.end, isLast30Days: true)
        let chipped = ChatPageScopeLogic.chips(scope: folderScope, folderName: { _ in "Client projects" }, meetingTitle: { _ in nil }, now: day)
        #expect(chipped.map(\.title) == ["Client projects", "Last 30 days"])
        #expect(ChatPageScopeLogic.chips(scope: .init(selection: .all), folderName: { _ in nil }, meetingTitle: { _ in nil }, now: day).map(\.title) == ["All saved meetings"])
        let chosen = ChatPageScopeLogic.chips(scope: .init(selection: .meetings([1, 2])), folderName: { _ in nil }, meetingTitle: { "Meeting \($0)" }, now: day)
        #expect(chosen.map(\.title) == ["Meeting 1", "Meeting 2"])
        #expect(chosen.allSatisfy { $0.spokenRemove.hasPrefix("Remove ") })
    }

    @Test("removing a chip widens the scope and the count follows")
    func removingChips() {
        let window = ChatPageScopeLogic.last30Days(now: day)
        let folderScope = MeetingChatScope(selection: .folder(5), startDate: window.start, endDateExclusive: window.end, isLast30Days: true)
        let folderChip = ChatPageScopeLogic.Chip(kind: .folder(5), title: "Client projects")
        let widened = ChatPageScopeLogic.removing(folderChip, from: folderScope)
        #expect(widened.selection == .all)
        #expect(widened.startDate == window.start)
        #expect(ChatPageScopeLogic.chips(scope: widened, folderName: { _ in nil }, meetingTitle: { _ in nil }, now: day).map(\.title) == ["All saved meetings", "Last 30 days"])
        let undated = ChatPageScopeLogic.removing(.init(kind: .dateRange, title: "Last 30 days"), from: widened)
        #expect(undated.startDate == nil && undated.endDateExclusive == nil && undated.isLast30Days == nil)
        let meetingScope = MeetingChatScope(selection: .meetings([1, 2]))
        #expect(ChatPageScopeLogic.removing(.init(kind: .meeting(1), title: "A"), from: meetingScope).selection == .meetings([2]))
        #expect(ChatPageScopeLogic.removing(.init(kind: .meeting(2), title: "B"), from: ChatPageScopeLogic.removing(.init(kind: .meeting(1), title: "A"), from: meetingScope)).selection == .meetings([]))
        #expect(ChatPageScopeLogic.removing(.init(kind: .all, title: "All saved meetings"), from: widened) == .init(selection: .meetings([])))
    }

    @Test("the count and the scope cards follow the selection and the dates")
    func matchingScope() {
        let choices = [
            choice(1, "Zorvane quarterly planning", daysAgo: 0, folderID: 5),
            choice(2, "Vantor budget review", daysAgo: 1, folderID: 5),
            choice(3, "Unfiled notes", daysAgo: 2),
            choice(4, "Old meeting", daysAgo: 40, folderID: 5),
        ]
        let window = ChatPageScopeLogic.last30Days(now: day)
        let folderScope = MeetingChatScope(selection: .folder(5), startDate: window.start, endDateExclusive: window.end, isLast30Days: true)
        #expect(ChatPageScopeLogic.matchingChoices(scope: folderScope, choices: choices).map(\.id) == [1, 2])
        #expect(ChatPageScopeLogic.countLabel(0) == "0 meetings")
        #expect(ChatPageScopeLogic.countLabel(1) == "1 meeting")
        #expect(ChatPageScopeLogic.countLabel(6) == "6 meetings")
        #expect(ChatPageScopeLogic.matchingChoices(scope: .init(selection: .meetings([])), choices: choices).isEmpty)
        #expect(ChatPageScopeLogic.cardSubline(choices[0]).contains(ChatCopy.SourcePane.minutes(25)))
        #expect(ChatPageScopeLogic.cardSubline(choices[0]).contains(choices[0].title) == false)
    }

    @Test("a date range that is not the last 30 days shows its dates in the chip")
    func fixedDateChip() {
        let scope = MeetingChatScope(selection: .all, startDate: day.addingTimeInterval(-86_400 * 5), endDateExclusive: day.addingTimeInterval(-86_400 * 2))
        let title = ChatPageScopeLogic.dateTitle(scope, now: day)
        #expect(!title.contains("Last 30 days"))
        #expect(title.contains("–"))
        #expect(title.split(separator: "–").count == 2)
    }

    // MARK: Suggestions

    @Test("the suggestions are the four prepared questions, read as questions")
    func suggestionTitles() {
        let titles = MeetingChatQuickAction.allCases.map {
            ChatPageSuggestions.title(for: $0, scope: .init(selection: .all), now: day, userName: "Ada Example")
        }
        #expect(titles.count == 4)
        #expect(titles.allSatisfy { !$0.isEmpty && !$0.contains("\n") })
        #expect(titles[1].hasPrefix("What decisions"))
        #expect(titles[3].hasPrefix("Summarize meetings from"))
    }

    // MARK: Steps

    private func activity(_ title: String, _ detail: String, _ state: MeetingChatActivity.State, output: String? = nil) -> MeetingChatActivity {
        .init(title: title, detail: detail, state: state, output: output)
    }

    @Test("only real steps show, in order, with the writing step while an answer streams")
    func stepList() {
        let activities = [
            activity("Search history", "export", .completed, output: "6 meetings matched"),
            activity("Read history", "S1", .completed),
        ]
        let running = ChatPageStepLogic.steps(fromActivities: activities, coverage: nil, isPending: true)
        #expect(running.map(\.title) == [ChatCopy.AnswerParts.searchedMeetingsPlain, ChatCopy.AnswerParts.readMeetingsPlain, ChatCopy.AnswerParts.writingTitle])
        #expect(running.map(\.state) == [.done, .done, .running])
        #expect(running[0].detail?.contains("6 meetings matched") == true)
        let finished = ChatPageStepLogic.steps(fromActivities: activities, coverage: .init(eligibleMeetingCount: 6, evidenceMeetingCount: 3, isPartialRecap: false), isPending: false)
        #expect(finished.count == 2)
        #expect(ChatPageStepLogic.steps(fromActivities: [], coverage: nil, isPending: false).isEmpty)
    }

    @Test("a finished turn shows its stored steps and an older one shows none")
    func storedSteps() {
        var turn = MeetingChatTurn(id: UUID(), sessionID: UUID(), ordinal: 0, question: "Q", scope: .init(),
                                   state: .completed, originalAnswer: "A", citations: [], provider: "p", model: "m")
        #expect(ChatPageStepLogic.steps(for: turn, activities: [], isActivityTurn: false).isEmpty)
        turn.steps = [.init(title: ChatCopy.AnswerParts.searchedMeetingsPlain, detail: "6 meetings", state: .done)]
        #expect(ChatPageStepLogic.steps(for: turn, activities: [], isActivityTurn: false).map(\.title) == [ChatCopy.AnswerParts.searchedMeetingsPlain])
        let spoken = ChatPageStepLogic.spoken(.init(title: ChatCopy.AnswerParts.writingTitle, state: .running))
        #expect(spoken == "\(ChatCopy.AnswerParts.writingTitle), \(ChatCopy.AnswerParts.stateRunning)")
    }

    @Test("the newest finished answer carries the actions, older ones do not")
    func newestActions() {
        func turn(_ state: MeetingChatTurnState, answer: String? = "A") -> MeetingChatTurn {
            MeetingChatTurn(id: UUID(), sessionID: UUID(), ordinal: 0, question: "Q", scope: .init(),
                            state: state, originalAnswer: answer, citations: [], provider: "p", model: "m")
        }
        #expect(ChatPageStepLogic.showsNewestActions(turn: turn(.completed), isNewest: true))
        #expect(!ChatPageStepLogic.showsNewestActions(turn: turn(.completed), isNewest: false))
        #expect(!ChatPageStepLogic.showsNewestActions(turn: turn(.writing, answer: nil), isNewest: true))
        #expect(ChatPageStepLogic.showsNewestActions(turn: turn(.stopped, answer: nil), isNewest: true))
        #expect(ChatPageStepLogic.showsNewestActions(turn: turn(.failed, answer: nil), isNewest: true))
        var withDraft = turn(.completed); withDraft.editableDraft = "Edited"
        #expect(ChatPageStepLogic.needsConfirmation(turn: withDraft))
        #expect(!ChatPageStepLogic.needsConfirmation(turn: turn(.completed)))
    }

    // MARK: Follow-ups

    @Test("follow-ups cap at two non-empty lines and a wrong type reads as none")
    func followUpsSanitized() {
        #expect(MeetingChatClient.sanitizedFollowUps([" One? ", "Two?", "Three?"]) == ["One?", "Two?"])
        #expect(MeetingChatClient.sanitizedFollowUps("One?") == [])
        #expect(MeetingChatClient.sanitizedFollowUps([1, ""]) == [])
        #expect(MeetingChatClient.sanitizedFollowUps(nil) == [])
        #expect(ChatPageStepLogic.followUpsShown(["A", "B", "C"]) == ["A", "B"])
        #expect(ChatPageStepLogic.followUpsShown(nil) == [])
    }

    private func evidence() -> MeetingChatEvidence {
        let passage = MeetingChatPassage(id: "p1", sourceKey: "S1", meetingID: 1, title: "Planning",
            startDate: Date(timeIntervalSince1970: 1_000), kind: .transcript, excerpt: "[00:00:05] You: Ship Friday.",
            range: .init(location: 0, length: 34), timestamp: "00:00:05", revision: "r1")
        return .init(scope: .init(), passages: [passage], dependencies: [.init(meetingID: 1, revision: "r1")],
                     coverage: .init(eligibleMeetingCount: 1, evidenceMeetingCount: 1, isPartialRecap: false))
    }

    @Test("an answer may carry follow-ups, lose them, or still pass without them")
    func followUpsInAnswers() throws {
        let withTwo = try MeetingChatClient.validateResponse(
            #"{"status":"answered","markdown":"Friday [[S1]]","followUps":["When?","Who owns it?","Third?"]}"#, evidence: evidence())
        #expect(withTwo.followUps == ["When?", "Who owns it?"])
        let without = try MeetingChatClient.validateResponse(
            #"{"status":"answered","markdown":"Friday [[S1]]"}"#, evidence: evidence())
        #expect(without.followUps == [])
        let wrongType = try MeetingChatClient.validateResponse(
            #"{"status":"answered","markdown":"Friday [[S1]]","followUps":"When?"}"#, evidence: evidence())
        #expect(wrongType.followUps == [])
        #expect(throws: MeetingChatError.self) {
            try MeetingChatClient.validateResponse(#"{"status":"answered","markdown":"Friday [[S1]]","extra":[]}"#, evidence: evidence())
        }
        #expect(throws: MeetingChatError.self) {
            try MeetingChatClient.validateResponse(#"{"status":"answered","markdown":"Friday","followUps":["When?"]}"#, evidence: evidence())
        }
    }

    // MARK: Sources

    @Test("a source time is its place in the recording, for clock stamps and zero based alike")
    func sourcePlaces() throws {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: day)
        components.hour = 9; components.minute = 53; components.second = 0
        let start = try #require(calendar.date(from: components))
        let formatter = DateFormatter(); formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"; formatter.locale = Locale(identifier: "en_US_POSIX")
        let startTime = formatter.string(from: start)
        let clockSeconds = 9 * 3600 + 53 * 60 + 31
        let clockStamp = String(format: "%02d:%02d:%02d", clockSeconds / 3600, clockSeconds / 60 % 60, clockSeconds % 60)
        let clockMeeting = record(startTime: startTime, transcript: "[09:53:31] You: Ship it.")
        let clockCitation = citation("S1", meetingID: 7, timestamp: clockStamp)
        #expect(ChatPageSourceLogic.recordingPlace(of: clockCitation, in: clockMeeting) == 31)
        let zeroMeeting = record(startTime: startTime, transcript: "[00:00:31] You: Ship it.")
        #expect(ChatPageSourceLogic.recordingPlace(of: citation("S1", meetingID: 7, timestamp: "00:00:31"), in: zeroMeeting) == 31)
        #expect(ChatPageSourceLogic.timeLabel(of: clockCitation, in: clockMeeting) == "00:31")
    }

    @Test("notes and title sources and meetings without a recording show no time and no Play")
    func sourceTimeAbsence() {
        let meeting = record(startTime: "2026-12-10 09:53:00", transcript: "[00:00:31] You: Ship it.")
        #expect(ChatPageSourceLogic.recordingPlace(of: citation("S1", meetingID: 7, kind: .manualNotes, timestamp: nil), in: meeting) == nil)
        #expect(ChatPageSourceLogic.recordingPlace(of: citation("S1", meetingID: 7, kind: .title, timestamp: nil), in: meeting) == nil)
        #expect(ChatPageSourceLogic.recordingPlace(of: citation("S1", meetingID: 7), in: nil) == nil)
        #expect(!ChatPageSourceLogic.showsPlay(of: citation("S1", meetingID: 7, kind: .manualNotes, timestamp: nil), lengthSeconds: 1500, hasRecordingFile: true))
        #expect(!ChatPageSourceLogic.showsPlay(of: citation("S1", meetingID: 7), lengthSeconds: nil, hasRecordingFile: true))
        #expect(!ChatPageSourceLogic.showsPlay(of: citation("S1", meetingID: 7), lengthSeconds: 1500, hasRecordingFile: false))
        #expect(ChatPageSourceLogic.showsPlay(of: citation("S1", meetingID: 7), lengthSeconds: 1500, hasRecordingFile: true))
        #expect(!ChatPageSourceLogic.showsTime(of: citation("S1", meetingID: 7), lengthSeconds: nil, in: meeting))
    }

    @Test("the speaker stands before the quote and arrow keys walk the passages")
    func speakerAndKeys() {
        let spoken = ChatPageSourceLogic.speakerAndQuote("[00:00:31] Avery Quinn: We keep the old path.")
        #expect(spoken.name == "Avery Quinn")
        #expect(spoken.quote == "We keep the old path.")
        #expect(ChatPageSourceLogic.speakerAndQuote("Ship on Friday.").name == nil)
        let citations = [citation("S1", meetingID: 1), citation("S2", meetingID: 1), citation("S3", meetingID: 2)]
        #expect(ChatPageSourceLogic.movedKey(current: nil, in: citations, down: true) == "S2")
        #expect(ChatPageSourceLogic.movedKey(current: "S3", in: citations, down: true) == "S3")
        #expect(ChatPageSourceLogic.movedKey(current: "S1", in: citations, down: false) == "S1")
        let groups = MeetingChatSourceGroup.grouped(citations)
        #expect(groups.map(\.id) == [1, 2])
        #expect(groups[0].passages.map(\.number) == [1, 2])
        #expect(ChatPageSourceLogic.lengthLabel(seconds: 1500) == ChatCopy.SourcePane.minutes(25))
        #expect(ChatPageSourceLogic.lengthLabel(seconds: nil) == nil)
    }

    // MARK: Rows, keys and stored chats

    @Test("a chat row shows its time and names its message count aloud")
    func rowWords() {
        let meta = ChatIndexLogic.metaLine(messages: 4, updatedAt: day, pending: nil, showsMessageCount: false)
        #expect(!meta.contains("message"))
        #expect(meta.contains(":"))
        let spoken = ChatIndexLogic.rowSpoken(title: "Export path", messages: 4, updatedAt: day, pending: nil)
        #expect(spoken.contains("Export path"))
        #expect(spoken.contains("4 messages"))
        #expect(ChatIndexLogic.metaLine(messages: 4, updatedAt: day, pending: nil).contains("4 messages"))
    }

    @Test("stored chats from before open with no follow-ups and no steps")
    func legacyDecode() throws {
        let turn = MeetingChatTurn(id: UUID(), sessionID: UUID(), ordinal: 0, question: "Q", scope: .init(),
                                   state: .completed, originalAnswer: "A", citations: [], provider: "p", model: "m")
        let data = try JSONEncoder().encode(turn)
        var legacy = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        legacy.removeValue(forKey: "followUps")
        legacy.removeValue(forKey: "steps")
        let decoded = try JSONDecoder().decode(MeetingChatTurn.self, from: JSONSerialization.data(withJSONObject: legacy))
        #expect(decoded.followUps == nil && decoded.steps == nil)
        var scopeData = try JSONEncoder().encode(MeetingChatScope(selection: .all))
        var legacyScope = try #require(JSONSerialization.jsonObject(with: scopeData) as? [String: Any])
        legacyScope.removeValue(forKey: "isLast30Days")
        scopeData = try JSONSerialization.data(withJSONObject: legacyScope)
        #expect(try JSONDecoder().decode(MeetingChatScope.self, from: scopeData).isLast30Days == nil)
        let choice = MeetingChatSourceChoice(id: 1, title: "T", startDate: day, folderID: nil)
        #expect(choice.meetingLengthSeconds == nil)
    }

    @Test("a finished turn stores its follow-ups and steps, and a retry clears them")
    func finishStoresAnswerParts() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("chat-page-\(UUID()).db")
        let meetings = DictationStore(databaseURL: url)
        try meetings.migrateIfNeeded()
        let store = MeetingChatStore(databaseURL: url)
        let session = try store.createSession(scope: .init(), title: "Export path")
        let turn = try store.beginTurn(sessionID: session.id, question: "What did we decide?", scope: .init(), provider: "p", model: "m")
        let steps = [MeetingChatStep(title: ChatCopy.AnswerParts.searchedMeetingsPlain, detail: "6 meetings", state: .done)]
        #expect(try store.finishTurn(turnID: turn.id, answer: "Keep it.", citations: [], dependencies: [], attemptID: turn.attemptID, followUps: ["When?"], steps: steps))
        let saved = try #require(store.turns(sessionID: session.id).first)
        #expect(saved.followUps == ["When?"])
        #expect(saved.steps == steps)
        let retry = try #require(try store.restartTurn(id: turn.id, provider: "p", model: "m2"))
        #expect(retry.followUps == nil && retry.steps == nil)
    }

    @Test("New chat takes Shift-Command-O and Command-N still starts a meeting")
    func pageKeys() {
        #expect(ChatPageKeys.newChat == TranscriberShortcut("o", [.command, .shift]))
        #expect(TranscriberCreationActions.newMeetingShortcut == TranscriberShortcut("n", .command))
        #expect(ChatPageKeys.newChat != TranscriberCreationActions.newMeetingShortcut)
        #expect(SidebarShortcuts.search(on: .meetingChat) == nil)
        #expect(SidebarShortcuts.findsInChat(on: .meetingChat))
        #expect(ChatPageKeys.settings == ChatPopoverKeys.chatSettings)
    }

    // MARK: Coordinator draft scope

    private func coordinatorFixture() throws -> (MeetingChatCoordinator, URL) {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("chat-page-coordinator-\(UUID()).db")
        let meetings = DictationStore(databaseURL: url)
        try meetings.migrateIfNeeded()
        return (MeetingChatCoordinator(databaseURL: url), url)
    }

    private func pageFixture() throws -> (controller: TranscriberController, directory: URL) {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("chat-page-host-\(UUID())")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let store = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: directory))
        return (controller, directory)
    }

    @Test("a scope chosen on a new draft from the page settings keeps it a draft")
    func pickedScopeOnDraftCreatesNoChat() async throws {
        let (controller, directory) = try pageFixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let coordinator = controller.meetingChatCoordinator
        await coordinator.waitForIdle()
        coordinator.startDraft(scope: .init(selection: .all))
        let page = ChatPageView(appState: controller.appState, controller: controller)
        let scope = MeetingChatScope(selection: .meetings([42]))
        _ = page.applyPickedScope(scope)
        for _ in 0..<100 where coordinator.selectedSessionID == nil && coordinator.sessions.isEmpty {
            try? await Task.sleep(for: .milliseconds(20))
        }
        #expect(coordinator.selectedSessionID == nil)
        #expect(coordinator.sessions.isEmpty)
        #expect(coordinator.scope == scope)
    }

    @Test("New chat closes the right pane that Settings left open on the start page")
    func newChatClearsPaneRequest() async throws {
        let (controller, directory) = try pageFixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let coordinator = controller.meetingChatCoordinator
        await coordinator.waitForIdle()
        let view = ChatPageView(appState: controller.appState, controller: controller)
            .environment(\.chatPageStartHistoryOpen, false)
        let probe = RenderedViewProbe(AnyView(view), width: 520, height: 600)
        defer { probe.close() }
        await probe.settle(20)
        let settings = try #require(
            probe.nodes.first { ($0.label ?? "") == "Chat settings" && $0.role == NSAccessibility.Role.button.rawValue },
            "no Settings on the page bar: \(probe.strings)")
        #expect(settings.press())
        await probe.settle()
        #expect(probe.node(label: "Chat details") != nil)
        let newChat = try #require(
            probe.nodes.first { ($0.label ?? "").hasPrefix("New chat") && $0.role == NSAccessibility.Role.button.rawValue },
            "no New chat on the page bar: \(probe.strings)")
        #expect(newChat.press())
        await probe.settle()
        #expect(probe.node(label: "Chat details") == nil)
        #expect(!probe.nodes.contains { $0.label == "Sources" })
    }

    @Test("Escape closes the start page scope chooser when a row has the keyboard")
    func scopeChooserEscapeClosesFromRow() async throws {
        let (controller, directory) = try pageFixture()
        defer { try? FileManager.default.removeItem(at: directory) }
        let coordinator = controller.meetingChatCoordinator
        await coordinator.waitForIdle()
        let view = ChatPageView(appState: controller.appState, controller: controller)
            .environment(\.chatPageStartHistoryOpen, false)
            .environment(\.chatStartChooserOpen, true)
        let probe = RenderedViewProbe(AnyView(view), width: 900, height: 700)
        defer { probe.close() }
        await probe.settle(20)
        let chooser = ChatCopy.ScopePicker.scopeChooser
        #expect(probe.node(label: chooser) != nil)
        _ = probe.window.makeFirstResponder(nil)
        #expect(TranscriberKeyRouting.focus(of: probe.window.firstResponder) == .none)
        for type in [NSEvent.EventType.keyDown, .keyUp] {
            let event = try #require(NSEvent.keyEvent(
                with: type, location: .zero, modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime, windowNumber: probe.window.windowNumber,
                context: nil, characters: "\u{1B}", charactersIgnoringModifiers: "\u{1B}",
                isARepeat: false, keyCode: 53))
            NSApp.sendEvent(event)
        }
        await probe.settle()
        #expect(probe.node(label: chooser) == nil)
    }

    @Test("a draft scope change creates no chat and keeps the typed question")
    func draftScopeChange() throws {
        let (chat, url) = try coordinatorFixture()
        defer { try? FileManager.default.removeItem(at: url) }
        var remembered: [MeetingChatScope] = []
        chat.scopeDidChange = { remembered.append($0) }
        chat.startDraft(scope: .init(selection: .all))
        chat.composerDraft = "Unfinished question"
        chat.setDraftScope(.init(selection: .meetings([7])))
        #expect(chat.selectedSessionID == nil)
        #expect(chat.scope.selection == .meetings([7]))
        #expect(chat.composerDraft == "Unfinished question")
        #expect(remembered.last?.selection == .meetings([7]))
    }

    @Test("the page draft takes the starting scope once and a meeting draft keeps its scope")
    func pageDraftScope() throws {
        let (chat, url) = try coordinatorFixture()
        defer { try? FileManager.default.removeItem(at: url) }
        chat.prepareMeetingDraft(id: 42)
        chat.preparePageDraft(scope: .init(selection: .all))
        #expect(chat.scope.selection == .meetings([42]))
        let (fresh, freshURL) = try coordinatorFixture()
        defer { try? FileManager.default.removeItem(at: freshURL) }
        fresh.preparePageDraft(scope: .init(selection: .folder(3)))
        #expect(fresh.scope.selection == .folder(3))
        fresh.preparePageDraft(scope: .init(selection: .all))
        #expect(fresh.scope.selection == .folder(3))
        fresh.startDraft(scope: .init(selection: .meetings([1])))
        #expect(fresh.scope.selection == .meetings([1]))
        #expect(fresh.selectedSourceKey == nil)
    }

    @Test("an untouched last 30 days page draft takes the dates handed in on the next visit")
    func pageDraftRebasesLast30Days() throws {
        let (chat, url) = try coordinatorFixture()
        defer { try? FileManager.default.removeItem(at: url) }
        let firstDay = ChatPageScopeLogic.startingScope(lastUsed: nil, now: day)
        chat.preparePageDraft(scope: firstDay)
        #expect(chat.scope.startDate == ChatPageScopeLogic.last30Days(now: day).start)

        let nextDay = day.addingTimeInterval(86_400)
        let handedIn = ChatPageScopeLogic.startingScope(lastUsed: firstDay, now: nextDay)
        chat.preparePageDraft(scope: handedIn)
        #expect(chat.scope.startDate == ChatPageScopeLogic.last30Days(now: nextDay).start)
        #expect(chat.scope.endDateExclusive == ChatPageScopeLogic.last30Days(now: nextDay).end)
        #expect(ChatPageScopeLogic.isLast30Days(chat.scope, now: nextDay))

        // A fixed range the person chose stays fixed on a later visit.
        let fixed = MeetingChatScope(selection: .folder(3), startDate: day.addingTimeInterval(-86_400 * 5),
                                     endDateExclusive: day)
        chat.setDraftScope(fixed)
        let later = ChatPageScopeLogic.startingScope(lastUsed: firstDay, now: day.addingTimeInterval(86_400 * 9))
        chat.preparePageDraft(scope: later)
        #expect(chat.scope == fixed)
    }

    @Test("choosing a source by its mark stores its key for the pane")
    func selectSourceKey() throws {
        let (chat, url) = try coordinatorFixture()
        defer { try? FileManager.default.removeItem(at: url) }
        chat.selectSource(citation("S2", meetingID: 1))
        #expect(chat.selectedSourceKey == "S2")
        chat.startDraft()
        #expect(chat.selectedSourceKey == nil)
    }

    @Test("the pill marks keep their numbers and drop their underline")
    func pillMarks() {
        let attributed = MeetingChatView.attributedAnswer("Ship Friday [[S1]]", citations: [citation("S1", meetingID: 1)])
        let marked = MeetingChatAnswerView.pillMarks(attributed)
        let linkRuns = marked.runs.filter { $0.link != nil }
        #expect(!linkRuns.isEmpty)
        #expect(linkRuns.allSatisfy { marked[$0.range].underlineStyle == nil })
        #expect(linkRuns.allSatisfy { marked[$0.range].backgroundColor != nil })
        #expect(String(marked.characters).contains("1"))
    }

    @Test("Reduce Motion stills the step spinner by the same rule the fade uses")
    func reduceMotionRule() {
        #expect(!ChatPopoverStreaming.shouldFade(isStreaming: true, reduceMotion: true))
        #expect(ChatPopoverStreaming.shouldFade(isStreaming: true, reduceMotion: false))
    }

    // MARK: Day titles, clock times and the rest line

    @Test("an earlier day reads as its weekday and numbered date, and the clock reads without a leading zero")
    func dayTitleAndClock() throws {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: day)
        components.year = 2026; components.month = 12; components.day = 7
        let monday = try #require(calendar.date(from: components))
        let title = ChatIndexLogic.dayTitle(monday, now: monday.addingTimeInterval(3 * 86_400), calendar: calendar)
        #expect(title == "Monday 07.12.2026")
        #expect(ChatIndexLogic.dayTitle(monday, now: monday, calendar: calendar) == "Today")
        #expect(ChatIndexLogic.dayTitle(monday, now: monday.addingTimeInterval(86_400), calendar: calendar) == "Yesterday")
        var clock = calendar.dateComponents([.year, .month, .day], from: day)
        clock.year = 2026; clock.month = 12; clock.day = 10; clock.hour = 9; clock.minute = 20
        let nineTwenty = try #require(calendar.date(from: clock))
        let trailing = ChatIndexLogic.trailingWord(updatedAt: nineTwenty, pending: nil, locale: Locale(identifier: "en_GB"))
        #expect(trailing == "9:20")
        #expect(!ChatIndexLogic.metaLine(messages: 2, updatedAt: nineTwenty, pending: nil, locale: Locale(identifier: "en_GB")).contains("09:20"))
    }

    @Test("the rest line names its month when the hidden meetings share one")
    func restLineMonth() {
        let calendar = Calendar.current
        func november(_ id: Int64, _ dayOfMonth: Int) -> MeetingChatSourceChoice {
            var components = calendar.dateComponents([.year, .month, .day], from: day)
            components.year = 2026; components.month = 11; components.day = dayOfMonth
            return MeetingChatSourceChoice(id: id, title: "Meeting \(id)",
                                           startDate: calendar.date(from: components) ?? day, folderID: nil)
        }
        let label = ChatPageScopeLogic.restLabel(remaining: [november(5, 27), november(6, 24)],
                                                 locale: Locale(identifier: "en_US"), calendar: calendar)
        #expect(label == "2 more from November")
        let mixed = ChatPageScopeLogic.restLabel(remaining: [november(5, 27), choice(6, "December meeting", daysAgo: 0)],
                                                 locale: Locale(identifier: "en_US"), calendar: calendar)
        #expect(mixed == "2 more")
    }

    @Test("suggestions and scope cards take two columns exactly where two least columns fit")
    func twoColumnRule() {
        #expect(ChatTwoColumnLayout.columns(width: 412, spacing: 12, minimumColumnWidth: 200) == 2)
        #expect(ChatTwoColumnLayout.columns(width: 700, spacing: 12, minimumColumnWidth: 200) == 2)
        #expect(ChatTwoColumnLayout.columns(width: 411, spacing: 12, minimumColumnWidth: 200) == 1)
        #expect(TranscriberRowHeight.menu.height == 32)
    }

    @Test("a turn stores when it was asked and answered, and older turns decode without times")
    func turnTimes() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("chat-page-times-\(UUID()).db")
        let meetings = DictationStore(databaseURL: url)
        try meetings.migrateIfNeeded()
        let store = MeetingChatStore(databaseURL: url)
        let session = try store.createSession(scope: .init(), title: "Times")
        let turn = try store.beginTurn(sessionID: session.id, question: "When?", scope: .init(), provider: "p", model: "m")
        #expect(turn.askedAt != nil)
        #expect(try store.finishTurn(turnID: turn.id, answer: "Now.", citations: [], dependencies: [], attemptID: turn.attemptID))
        #expect(try #require(store.turns(sessionID: session.id).first).answeredAt != nil)
        var legacy = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(turn)) as? [String: Any])
        legacy.removeValue(forKey: "askedAt")
        legacy.removeValue(forKey: "answeredAt")
        let decoded = try JSONDecoder().decode(MeetingChatTurn.self, from: JSONSerialization.data(withJSONObject: legacy))
        #expect(decoded.askedAt == nil && decoded.answeredAt == nil)
    }

    @Test("only the chosen citation mark stands on the selected step")
    func pillMarksChosenOnly() {
        let attributed = MeetingChatView.attributedAnswer("One [[S1]] two [[S2]]", citations: [citation("S1", meetingID: 1), citation("S2", meetingID: 2)])
        let marked = MeetingChatAnswerView.pillMarks(attributed, selectedKey: "S2")
        let runs = marked.runs.filter { $0.link != nil }
        #expect(runs.count == 2)
        func background(of run: AttributedString.Runs.Run) -> Color? { marked[run.range].backgroundColor }
        #expect(background(of: runs[0]) == TranscriberTheme.surfacePrimary)
        #expect(background(of: runs[1]) == TranscriberTheme.surfaceSelected)
        #expect(marked[runs[0].range].foregroundColor == TranscriberTheme.textRow)
        #expect(marked[runs[1].range].foregroundColor == TranscriberTheme.textPrimary)
    }

    @Test("a Next steps line on its own stands bold and every other line stands as written")
    func nextStepsPromotion() {
        let drawn = MeetingChatAnswerView.displayText("Keep it.\n\nNext steps\n\n- Sam drafts it.\nNext steps are below.")
        #expect(drawn.contains("**Next steps**\n"))
        #expect(drawn.contains("- Sam drafts it."))
        #expect(drawn.contains("Next steps are below."))
        #expect(!drawn.contains("**Next steps are below.**"))
    }

    // MARK: Counted steps, read meetings, marks and card titles

    @Test("step titles carry the counts the coverage holds, and stay plain without one")
    func countedStepTitles() {
        let coverage = MeetingChatCoverage(eligibleMeetingCount: 6, evidenceMeetingCount: 3, isPartialRecap: false)
        let activities = [
            activity("Search history", "Client projects, last 30 days", .completed),
            activity("Read history", "3 of the 6 talk about export", .completed),
        ]
        let steps = ChatPageStepLogic.steps(fromActivities: activities, coverage: coverage, isPending: true)
        #expect(steps.map(\.title) == [ChatCopy.AnswerParts.searchedMeetings(6), ChatCopy.AnswerParts.readMeetings(3), ChatCopy.AnswerParts.writingTitle])
        let plain = ChatPageStepLogic.steps(fromActivities: activities, coverage: nil, isPending: false)
        #expect(plain.map(\.title) == [ChatCopy.AnswerParts.searchedMeetingsPlain, ChatCopy.AnswerParts.readMeetingsPlain])
    }

    @Test("only the meetings a tool result newly reads join the read list, once")
    func readCitationsDiff() {
        func passage(_ id: String, _ meeting: Int64) -> MeetingChatPassage {
            MeetingChatPassage(id: id, sourceKey: "S\(meeting)", meetingID: meeting, title: "Meeting \(meeting)",
                               startDate: day, kind: .transcript, excerpt: "Words.", range: .init(location: 0, length: 6),
                               timestamp: "00:00:31", revision: "r\(meeting)")
        }
        let before = MeetingChatEvidence(scope: .init(), passages: [passage("p1", 1)], dependencies: [],
                                         coverage: .init(eligibleMeetingCount: 6, evidenceMeetingCount: 3, isPartialRecap: false))
        let after = MeetingChatEvidence(scope: .init(), passages: [passage("p1", 1), passage("p2", 2), passage("p3", 3)], dependencies: [],
                                        coverage: .init(eligibleMeetingCount: 6, evidenceMeetingCount: 3, isPartialRecap: false))
        let added = ChatPageStepLogic.readCitations(addedBy: after, before: before, recorded: [])
        #expect(added.citations.map(\.meetingID) == [2, 3])
        #expect(added.passageIDs == ["p2", "p3"])
        let again = ChatPageStepLogic.readCitations(addedBy: after, before: after, recorded: added.passageIDs)
        #expect(again.citations.isEmpty)
        let stayed = ChatPageStepLogic.readCitations(addedBy: after, before: before, recorded: ["p2"])
        #expect(stayed.citations.map(\.meetingID) == [3])
    }

    @Test("a scope card of today reads Today with its clock time, other days their date")
    func cardSublineToday() {
        let today = choice(1, "Zorvane quarterly planning", daysAgo: 0)
        #expect(ChatPageScopeLogic.cardSubline(today, now: day).hasPrefix("Today "))
        #expect(ChatPageScopeLogic.cardSubline(today, now: day).contains("· \(ChatCopy.SourcePane.minutes(25))"))
        let earlier = choice(2, "Vantor budget review", daysAgo: 1)
        #expect(ChatPageScopeLogic.cardSubline(earlier, now: day).hasPrefix(TranscriberDateFormatting.listDate(earlier.startDate)))
    }

    @Test("a citation mark draws its number without brackets, padded by its plate, and reads only that number")
    func pillMarkNumber() {
        let attributed = MeetingChatView.attributedAnswer("Ship Friday [[S2]] now", citations: [citation("S1", meetingID: 1), citation("S2", meetingID: 2)])
        let marked = MeetingChatAnswerView.pillMarks(attributed, selectedKey: "S2")
        #expect(!String(marked.characters).contains("[2]"))
        #expect(String(marked.characters).contains(" 2 "))
        let linkRuns = marked.runs.filter { $0.link != nil }
        #expect(linkRuns.count == 1)
        if let run = linkRuns.first {
            #expect(String(marked[run.range].characters) == "2")
        }
        #expect(MeetingChatAnswerView.markNumber(in: "[12]") == "12")
        #expect(MeetingChatAnswerView.markNumber(in: "12") == "12")
        // The stored text keeps its brackets: only the displayed run changes.
        #expect(attributedAnswerText().contains("[1]"))
    }

    private func attributedAnswerText() -> String {
        String(MeetingChatView.attributedAnswer("Ship [[S1]]", citations: [citation("S1", meetingID: 1)]).characters)
    }

    @Test("the longest source titles stand whole in a card of the narrow pane")
    func sourceTitlesFit() {
        // The card the pane draws at a 1120 point window: the 284 point pane less its side padding.
        let cardWidth: CGFloat = 252
        for title in ["Zorvane quarterly planning", "Brennix Labs onboarding", "Fen-Karu launch retro"] {
            #expect(ChatPageSourceLogic.titleFits(title, cardWidth: cardWidth, scale: 1), "\(title) must stand whole")
        }
        #expect(ChatPageSourceLogic.cardTitleSize == 13)
        #expect(ChatRecordingFileGlyph.outlineSize == CGSize(width: 26, height: 32))
    }

    @Test("the page steps its exchange and composer gaps to the nearest ladder steps")
    func pageGaps() {
        #expect(ChatPopoverMetrics.fixed.pageMessageSpacing == 12)
        #expect(ChatPopoverMetrics.fixed.pageComposerTopPadding == 4)
        #expect(ChatPopoverMetrics.fixed.messageSpacing == 28)
        #expect(ChatPopoverMetrics.fixed.composerTopPadding == 8)
    }

    @Test("model, Attach and Shortcuts at their natural widths fit one tools line")
    func toolsRowNaturalWidths() {
        func textWidth(_ text: String, size: CGFloat, weight: NSFont.Weight) -> CGFloat {
            (text as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: size, weight: weight)]).width
        }
        let glyph: CGFloat = 16
        let modelChip = glyph + 3 + textWidth("GPT-6.1 Sol · Medium", size: 11, weight: .medium) + 3 + glyph + 8
        let attach = 20 + glyph + 6 + textWidth("Attach", size: 12, weight: .medium)
        let shortcuts = 20 + glyph + 6 + textWidth("Shortcuts", size: 12, weight: .medium)
        let row = modelChip + shortcuts + attach + 8 + 8 + 8
        #expect(row <= 383, "the whole tools row measures \(row) points at natural widths")
    }

    // MARK: Hosted views, measured

    @Test("the recording glyph draws its outline at 26 by 32 with five bars")
    func recordingGlyphDrawn() throws {
        let host = ChatDrawnHost(AnyView(ChatRecordingFileGlyph().background(Color.black)), width: 90, height: 90)
        defer { host.close() }
        host.draw()
        let bitmap = try #require(host.bitmap())
        let factor = TranscriberTheme.zoom.factor
        var minX = Int.max, maxX = 0, minY = Int.max, maxY = 0
        var middleRowRuns = 0
        var inRun = false
        // The host stands in the dark appearance, so the glyph ink is the light secondary
        // ink: it stands out from the black ground, not from white.
        let isInk: (Int, Int) -> Bool = { x, y in
            guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { return false }
            return color.redComponent + color.greenComponent + color.blueComponent > 1.0
        }
        for y in 0..<bitmap.pixelsHigh {
            for x in 0..<bitmap.pixelsWide where isInk(x, y) {
                minX = min(minX, x); maxX = max(maxX, x); minY = min(minY, y); maxY = max(maxY, y)
            }
        }
        #expect(maxX - minX + 1 >= Int(24 * factor), "ink width \(maxX - minX + 1) factor \(factor) bitmap \(bitmap.pixelsWide)x\(bitmap.pixelsHigh)")
        #expect(maxY - minY + 1 >= Int(30 * factor), "ink height \(maxY - minY + 1)")
        let middleY = (minY + maxY) / 2
        for x in 0..<bitmap.pixelsWide {
            if isInk(x, middleY) {
                if !inRun { middleRowRuns += 1; inRun = true }
            } else { inRun = false }
        }
        #expect(middleRowRuns >= 6, "outline sides and five bars cross the glyph middle")
    }

    @Test("the step list draws counted titles, green rings and the running step last")
    func stepListDrawn() throws {
        let steps = [
            MeetingChatStep(title: ChatCopy.AnswerParts.searchedMeetings(6), detail: "Client projects, last 30 days", state: .done),
            MeetingChatStep(title: ChatCopy.AnswerParts.readMeetings(3), detail: "3 of the 6 talk about export", state: .done),
            MeetingChatStep(title: ChatCopy.AnswerParts.writingTitle, state: .running),
        ]
        let host = ChatDrawnHost(AnyView(ChatStepListView(steps: steps, framed: true).background(Color.black)), width: 400, height: 240)
        defer { host.close() }
        host.draw()
        let labels = host.nodes.compactMap(\.label)
        #expect(labels.contains { $0.contains("\(ChatCopy.AnswerParts.searchedMeetings(6)), \(ChatCopy.AnswerParts.stateDone)") })
        #expect(labels.contains { $0.contains("\(ChatCopy.AnswerParts.readMeetings(3)), \(ChatCopy.AnswerParts.stateDone)") })
        #expect(labels.contains { $0.contains("\(ChatCopy.AnswerParts.writingTitle), \(ChatCopy.AnswerParts.stateRunning)") })
        let frames = host.nodes.filter { ($0.label ?? "").contains("meetings, done") || ($0.label ?? "").contains(ChatCopy.AnswerParts.writingTitle) }.map(\.frame)
        #expect(frames.count >= 3)
        if frames.count >= 3 {
            let ordered = frames.sorted { $0.minY < $1.minY }
            #expect(ordered[2].minY > ordered[0].maxY)
        }
        let bitmap = try #require(host.bitmap())
        var green = 0
        var greenRows = Set<Int>()
        for y in 0..<bitmap.pixelsHigh {
            for x in 0..<bitmap.pixelsWide {
                guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.deviceRGB) else { continue }
                if color.greenComponent > color.redComponent + 0.06, color.greenComponent > color.blueComponent + 0.03, color.redComponent < 0.75 {
                    green += 1
                    greenRows.insert(y)
                }
            }
        }
        #expect(green >= 15, "done steps wear green checks in rings")
        #expect(greenRows.count >= 10)
    }

    @Test("the scope row stands on one line from the chips to the count")
    @MainActor
    func scopeRowDrawn() async throws {
        let chips = [
            ChatPageScopeLogic.Chip(kind: .folder(5), title: "Client projects"),
            ChatPageScopeLogic.Chip(kind: .dateRange, title: "Last 30 days"),
        ]
        // The shared rendered probe, not the bitmap host: the count is a plain text, and
        // only the rendered probe exposes plain texts in its accessibility tree.
        let probe = RenderedViewProbe(
            ChatScopeChipsView(chips: chips, countLabel: "6 meetings", onRemove: { _ in }, onPlus: {})
                .background(Color.black),
            width: 560, height: 80)
        defer { probe.close() }
        await probe.settle()
        func node(_ label: String) -> RenderedAccessibilityNode? { probe.node(label: label) }
        let first = try #require(node("Remove Client projects"))
        let plus = try #require(node(ChatCopy.ChatPopoverCopy.chooseMeetings))
        // The count text carries its words as its value, so it is found by containing.
        let count = try #require(probe.node(containing: "6 meetings"), "scope labels: \(probe.strings)")
        #expect(abs(count.frame.midY - first.frame.midY) <= 2)
        #expect(abs(plus.frame.midY - first.frame.midY) <= 2)
        #expect(plus.frame.minX >= first.frame.maxX - 2)
        #expect(count.frame.minX >= plus.frame.maxX - 2)
        #expect(plus.frame.width <= 30)
    }

    @Test("the question stands on one line at the column width less the mark room")
    @MainActor
    func questionOneLine() async throws {
        // The shared rendered probe: it settles the view until its container width lands,
        // which the one-draw bitmap host never exposed.
        let probe = RenderedViewProbe(
            ChatMessageView(role: .user, headerName: "You", headerTime: "13:34",
                            userPillWidthCap: { width in width - rem(TranscriberAvatarSize.face.side) - TranscriberTheme.spacing12 }) {
                Text("What did we decide about the export path?")
                    .font(TranscriberTheme.callout())
            }
            .background(Color.black),
            width: 359, height: 140)
        defer { probe.close() }
        await probe.settle()
        let question = try #require(probe.node(containing: "What did we decide about the export path?"),
                                    "question labels: \(probe.strings)")
        #expect(question.frame.height <= 24, "the question took \(question.frame.height) points, more than one line")
    }

    @Test("Stop stands inside its one plate")
    func stopPlateDrawn() throws {
        let host = ChatDrawnHost(AnyView(
            ChatComposerBar(isFocused: false, isBusy: true, canSend: false, showsPlaceholder: false,
                            drawsField: true, showsLeading: false, onSend: {}, onStop: {},
                            leading: { EmptyView() },
                            editor: { Color.clear.frame(height: 34) })
                .background(Color.black)
        ), width: 430, height: 90)
        defer { host.close() }
        host.draw()
        // The button is one accessibility element: its spoken name carries the word, and
        // no separate word element stands inside it. The plate is measured instead by
        // its frame against the width its contents take, and by its selected-step fill.
        let button = try #require(host.nodes.first { ($0.label ?? "").contains(ChatCopy.ChatPopoverCopy.stopLabel) })
        #expect(button.label == ChatCopy.ChatPopoverCopy.stopLabel)
        let factor = TranscriberTheme.zoom.factor
        let stopFont = NSFont.systemFont(ofSize: 12 * factor, weight: .medium)
        let stopWidth = (ChatCopy.ChatPopoverCopy.stopTitle as NSString).size(withAttributes: [.font: stopFont]).width
        let contentWidth = TranscriberTheme.glyphSmall + TranscriberTheme.spacing6
            + stopWidth + 2 * TranscriberTheme.spacing8
        #expect(button.frame.width >= contentWidth - 1 && button.frame.width <= contentWidth + 4 * factor,
                "plate width \(button.frame.width) for contents \(contentWidth)")
        #expect(button.frame.width > 44)
        #expect(button.frame.height >= ChatPopoverMetrics.live.sendButtonSize - 1,
                "plate height \(button.frame.height)")
        let bitmap = try #require(host.bitmap())
        var plate = 0
        for y in 0..<bitmap.pixelsHigh {
            for x in 0..<bitmap.pixelsWide {
                guard let color = bitmap.colorAt(x: x, y: y)?.usingColorSpace(.sRGB) else { continue }
                if abs(color.redComponent - 0.149) < 0.04 && abs(color.greenComponent - 0.133) < 0.04
                    && abs(color.blueComponent - 0.122) < 0.04 { plate += 1 }
            }
        }
        #expect(plate > 400, "selected-step plate pixels \(plate)")
    }

    @Test("the pane lists the meetings read while answering, checked, with its sentence")
    @MainActor
    func pendingPaneDrawn() async throws {
        let (coordinator, url) = try coordinatorFixture()
        defer { try? FileManager.default.removeItem(at: url) }
        func drawnCitation(_ key: String, _ id: Int64, _ title: String, _ stamp: String) -> MeetingChatCitation {
            MeetingChatCitation(sourceKey: key, meetingID: id, title: title, startDate: day, kind: .transcript,
                                excerpt: "[00:00:31] Avery Quinn: We keep the old path.",
                                range: .init(location: 0, length: 10), timestamp: stamp, revision: "r\(id)")
        }
        let citations = [
            drawnCitation("S1", 1, "Zorvane quarterly planning", "00:00:31"),
            drawnCitation("S2", 2, "Brennix Labs onboarding", "00:12:07"),
            drawnCitation("S3", 3, "Fen-Karu launch retro", "00:18:40"),
        ]
        // The shared rendered probe: the pending sentence is a plain text, which only
        // that probe exposes in this harness.
        let probe = RenderedViewProbe(
            ChatSourcePane(citations: citations,
                           selectedKey: Binding(get: { nil }, set: { _ in }),
                           choices: [], meeting: { _ in nil }, coordinator: coordinator,
                           onOpen: { _ in },
                           pendingNote: "Source numbers appear when the answer is ready.",
                           showsPendingChecks: true)
                .background(Color.black),
            width: 304, height: 520)
        defer { probe.close() }
        await probe.settle()
        let labels = probe.strings
        #expect(labels.contains { $0.contains("Zorvane quarterly planning") })
        #expect(labels.contains { $0.contains("Brennix Labs onboarding") })
        #expect(labels.contains { $0.contains("Fen-Karu launch retro") })
        #expect(labels.contains { $0.contains("Source numbers appear when the answer is ready.") },
                "pending labels: \(labels)")
        #expect(!labels.contains { $0.contains(ChatCopy.SourcePane.source(1)) })
        let cardFrames = probe.nodes.filter { ($0.label ?? "").contains(" quarterly planning") || ($0.label ?? "").contains("Labs onboarding") || ($0.label ?? "").contains("launch retro") }.map(\.frame)
        #expect(cardFrames.count >= 3)
    }

    @Test("the page parts stand in the shared chat views, not in copies on the page")
    func sharedPageParts() throws {
        let folder = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
        func source(_ name: String) throws -> String {
            try String(contentsOf: folder.appendingPathComponent(name), encoding: .utf8)
        }
        let chrome = try source("chat-popover-chrome.swift")
        #expect(chrome.contains("struct ChatComposerCard"))
        #expect(chrome.contains("struct ChatDayDividerView"))
        #expect(chrome.contains("headerName"))
        #expect(chrome.contains("showsAssistantMark"))
        let view = try source("meeting-chat-view.swift")
        #expect(view.contains("ChatComposerCard("))
        #expect(view.contains("ChatTwoColumnLayout("))
        #expect(view.contains("framed: surface == .page"))
        #expect(view.contains(".caretRight"))
        let response = try source("meeting-chat-response-view.swift")
        #expect(response.contains("selectedSourceKey"))
    }

    // MARK: Start page scope row and chooser

    @Test("the chooser height never leaves the window it stands in")
    func chooserHeightInsideWindow() {
        for surface in [420.0, 660.0, 900.0] {
            for bottom in [60.0, 200.0, 380.0] {
                let height = ChatPageScopeLogic.chooserHeight(
                    surfaceHeight: surface, scopeRowBottom: bottom, margin: 12, maximum: 520)
                #expect(height >= 0)
                #expect(bottom + height + 12 <= surface + 0.5)
                #expect(height <= 520)
            }
        }
        // At 150 percent the smallest window holds 630 drawn points: the room under
        // a low scope row is short, and the chooser takes only that room.
        let small = ChatPageScopeLogic.chooserHeight(surfaceHeight: 630, scopeRowBottom: 520, margin: 18, maximum: 780)
        #expect(small == 92)
        let unmeasured = ChatPageScopeLogic.chooserHeight(surfaceHeight: 0, scopeRowBottom: 0, margin: 12, maximum: 520)
        #expect(unmeasured == 520)
    }

    @Test("the sheet list and width give way as the window closes in")
    func sheetFitsWindow() {
        #expect(ChatPageScopeLogic.sheetListHeight(windowHeight: nil, scale: 1) == 240)
        #expect(ChatPageScopeLogic.sheetListHeight(windowHeight: 900, scale: 1) == 240)
        let smallList = ChatPageScopeLogic.sheetListHeight(windowHeight: 630, scale: 1.5)
        #expect(smallList == 88)
        #expect(ChatPageScopeLogic.sheetWidth(windowWidth: nil, scale: 1) == 580)
        #expect(ChatPageScopeLogic.sheetWidth(windowWidth: 1680, scale: 1) == 580)
        #expect(ChatPageScopeLogic.sheetWidth(windowWidth: 780, scale: 1.5) == 488)
    }

    @Test("forty chosen chips stand on two lines and fold the rest into the overflow count")
    func startChipsFoldIntoOverflow() {
        let widths = Array(repeating: CGFloat(170), count: 40)
        let plan = ChatPageScopeLogic.startChipPlan(widths: widths, availableWidth: 720, spacing: 6, overflowWidth: 40)
        #expect(plan.lines <= 2)
        #expect(plan.shown + plan.hidden == 40)
        #expect(plan.hidden > 0)
        #expect(plan.shown == 7)
        #expect(plan.hidden == 33)
        let few = ChatPageScopeLogic.startChipPlan(widths: [120, 140, 160], availableWidth: 720, spacing: 6, overflowWidth: 40)
        #expect(few == .init(shown: 3, hidden: 0, lines: 1))
        let none = ChatPageScopeLogic.startChipPlan(widths: [], availableWidth: 720, spacing: 6, overflowWidth: 40)
        #expect(none == .init(shown: 0, hidden: 0, lines: 0))
    }

    @Test("the start scope row hides the default chip and the trigger counts the choice")
    func startTriggerAndChips() {
        let all = ChatPageScopeLogic.startChips(scope: .init(selection: .all), folderName: { _ in nil }, meetingTitle: { _ in nil }, now: day)
        #expect(all.isEmpty)
        let chosen = ChatPageScopeLogic.startChips(scope: .init(selection: .meetings([1, 2])), folderName: { _ in nil }, meetingTitle: { "Meeting \($0)" }, now: day)
        #expect(chosen.map(\.title) == ["Meeting 1", "Meeting 2"])
        #expect(ChatPageScopeLogic.triggerLabel(scope: .init(selection: .all), matched: 37).label == "All meetings")
        #expect(ChatPageScopeLogic.triggerLabel(scope: .init(selection: .all), matched: 37).count == "37")
        #expect(ChatPageScopeLogic.triggerLabel(scope: .init(selection: .meetings([1, 2, 3])), matched: 3).label == "3 selected")
        #expect(ChatPageScopeLogic.triggerLabel(scope: .init(selection: .meetings([])), matched: 0).label == "No meetings selected")
    }

    @Test("the start page without meetings shows plain starters and an empty choice")
    func startPageWithoutMeetings() {
        let suggestions = ChatStartSuggestions.suggestions(scope: .init(selection: .all), choices: [])
        #expect(suggestions.count == 4)
        #expect(suggestions.allSatisfy { $0.action != nil && $0.subtitle == nil && !$0.title.isEmpty })
        let toggled = ChatPageScopeLogic.togglingMeeting(1, scope: .init(selection: .all), choices: [])
        #expect(toggled.selection == .meetings([1]))
        #expect(ChatPageScopeLogic.chooserSelectionCount(scope: .init(selection: .all), choices: []) == 0)
        #expect(ChatPageScopeLogic.peopleByMeeting([:]).isEmpty)
    }

    @Test("the start page list follows the remembered choice and a conversation keeps the width rule")
    func startListPlan() {
        let folded = ChatPageLayoutPlan.plan(unzoomedWidth: 1920, paneRequested: false, listRequested: false,
                                             isStartPage: true, startListOpen: false)
        #expect(!folded.showsList)
        #expect(folded.showsPane)
        let open = ChatPageLayoutPlan.plan(unzoomedWidth: 1920, paneRequested: false, listRequested: false,
                                           isStartPage: true, startListOpen: true)
        #expect(open.showsList)
        let narrowOpen = ChatPageLayoutPlan.plan(unzoomedWidth: 500, paneRequested: false, listRequested: false,
                                                 isStartPage: true, startListOpen: true)
        #expect(narrowOpen.showsList)
        #expect(!narrowOpen.showsPane)
        #expect(narrowOpen.paneOverlays == false)
        let conversation = ChatPageLayoutPlan.plan(unzoomedWidth: 1920, paneRequested: false, listRequested: false,
                                                   isStartPage: false, startListOpen: false)
        #expect(conversation.showsList)
        let conversationNarrow = ChatPageLayoutPlan.plan(unzoomedWidth: 500, paneRequested: false, listRequested: false,
                                                         isStartPage: false, startListOpen: true)
        #expect(!conversationNarrow.showsList)
    }

    @Test("suggestions come from the last meetings by title and never from a model")
    func suggestionsFromLastMeetings() {
        let choices = [
            choice(1, "Halvik launch standup", daysAgo: 0, folderID: 5),
            choice(2, "Zorvane quarterly planning", daysAgo: 0, folderID: 5),
            choice(3, "Quillet design review", daysAgo: 1, folderID: 5),
            choice(4, "Orvel budget review", daysAgo: 1, folderID: 5),
            choice(5, "Old meeting", daysAgo: 40, folderID: 5),
            choice(6, "Outside the folder", daysAgo: 0),
        ]
        let window = ChatPageScopeLogic.last30Days(now: day)
        let folderScope = MeetingChatScope(selection: .folder(5), startDate: window.start, endDateExclusive: window.end, isLast30Days: true)
        let suggestions = ChatStartSuggestions.suggestions(scope: folderScope, choices: choices)
        #expect(suggestions.count == 4)
        #expect(suggestions.map(\.subtitle) == ["Halvik launch standup", "Zorvane quarterly planning", "Quillet design review", "Orvel budget review"])
        #expect(suggestions.map(\.title) == ["What was decided?", "What is still open?", "Who owns the next steps?", "Summarize this meeting"])
        #expect(suggestions.allSatisfy { $0.action == nil && $0.fieldText.contains($0.subtitle ?? "") })
    }

    @Test("the chooser resolves meetings, folders and people to the stored scope")
    func chooserMapping() {
        let choices = [
            choice(1, "One", daysAgo: 0, folderID: 5),
            choice(2, "Two", daysAgo: 1, folderID: 5),
            choice(3, "Three", daysAgo: 2, folderID: 9),
        ]
        let allScope = MeetingChatScope(selection: .all)
        #expect(ChatPageScopeLogic.togglingMeeting(3, scope: allScope, choices: choices).selection == .meetings([3]))
        let folderScope = ChatPageScopeLogic.togglingFolder(5, scope: allScope, choices: choices)
        #expect(folderScope.selection == .folder(5))
        #expect(ChatPageScopeLogic.isFolderChecked(5, scope: folderScope, choices: choices))
        #expect(ChatPageScopeLogic.togglingFolder(5, scope: folderScope, choices: choices).selection == .all)
        #expect(ChatPageScopeLogic.togglingMeeting(3, scope: folderScope, choices: choices).selection == .meetings([3]))
        let withPerson = ChatPageScopeLogic.togglingPerson(meetingIDs: [1, 3], scope: allScope, choices: choices)
        #expect(withPerson.selection == .meetings([1, 3]))
        #expect(ChatPageScopeLogic.isPersonChecked(meetingIDs: [1, 3], scope: withPerson, choices: choices))
        #expect(ChatPageScopeLogic.togglingPerson(meetingIDs: [1, 3], scope: withPerson, choices: choices).selection == .all)
        let people = ChatPageScopeLogic.peopleByMeeting([1: ["Sam", "Avery"], 2: ["Sam"], 3: ["Avery"]])
        #expect(people.map(\.name) == ["Avery", "Sam"])
        #expect(people.first { $0.name == "Sam" }?.meetingIDs == [1, 2])
        #expect(ChatPageScopeLogic.chooserSelectionCount(scope: withPerson, choices: choices) == 2)
    }

    @Test("a chat selection redraw reuses the unchanged list sections")
    func selectionReusesChatListSections() async throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("chat-sections-\(UUID()).db")
        defer { try? FileManager.default.removeItem(at: url) }
        let meetings = DictationStore(databaseURL: url)
        try meetings.migrateIfNeeded()
        let chats = MeetingChatStore(databaseURL: url)
        for title in ["First chat", "Second chat", "Third chat"] {
            _ = try chats.createSession(scope: .init(), title: title)
        }
        let coordinator = MeetingChatCoordinator(databaseURL: url)
        await coordinator.waitForIdle()
        coordinator.reload()
        let view = ChatHistorySidebar(coordinator: coordinator)
            .frame(width: 320, height: 480)
        let probe = RenderedViewProbe(AnyView(view), width: 320, height: 480)
        defer { probe.close() }
        await probe.settle(12, milliseconds: 20)
        let before = PerformanceCounters.value(.chatIndexSections)
        try #require(before > 0, "grouping the chat list into day sections is not counted")
        let second = try #require(coordinator.sessions.first { $0.title == "Second chat" })
        coordinator.selectChat(id: second.id)
        await probe.settle(12, milliseconds: 20)
        #expect(coordinator.selectedSessionID == second.id)
        #expect(PerformanceCounters.value(.chatIndexSections) == before,
                "selecting a chat grouped the unchanged chats into sections again")
    }

    @Test("a chat selection redraw describes only the row whose selection changed")
    func selectionRunsOnlyChangedChatRow() async throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("chat-rows-\(UUID()).db")
        defer { try? FileManager.default.removeItem(at: url) }
        let meetings = DictationStore(databaseURL: url)
        try meetings.migrateIfNeeded()
        let chats = MeetingChatStore(databaseURL: url)
        for title in ["First chat", "Second chat", "Third chat"] {
            _ = try chats.createSession(scope: .init(), title: title)
        }
        let coordinator = MeetingChatCoordinator(databaseURL: url)
        await coordinator.waitForIdle()
        coordinator.reload()
        let view = ChatHistorySidebar(coordinator: coordinator)
            .frame(width: 320, height: 480)
        let probe = RenderedViewProbe(AnyView(view), width: 320, height: 480)
        defer { probe.close() }
        await probe.settle(30, milliseconds: 20)
        let second = try #require(coordinator.sessions.first { $0.title == "Second chat" })
        let before = PerformanceCounters.value(.chatHistoryRowBodyRuns)
        coordinator.selectChat(id: second.id)
        await probe.settle(30, milliseconds: 20)
        #expect(PerformanceCounters.value(.chatHistoryRowBodyRuns) == before + 1,
                "selecting a chat described unchanged history rows again")
    }
}

// MARK: - Hosted views

/// One node of a hosted view's accessibility tree, read through the selectors the
/// rendered view probe uses.
@MainActor
private struct ChatDrawnNode {
    let node: NSObject

    private func object(_ name: String) -> Any? {
        let selector = NSSelectorFromString(name)
        return node.responds(to: selector) ? node.perform(selector)?.takeUnretainedValue() : nil
    }

    var label: String? { object("accessibilityLabel") as? String }

    var children: [Any] { object("accessibilityChildren") as? [Any] ?? [] }

    /// The element's frame in screen coordinates, so frames of one window compare directly.
    var frame: CGRect {
        let selector = NSSelectorFromString("accessibilityFrame")
        guard node.responds(to: selector) else { return .null }
        let method = unsafeBitCast(node.method(for: selector), to: (@convention(c) (AnyObject, Selector) -> CGRect).self)
        return method(node, selector)
    }

    static func all(_ node: Any) -> [ChatDrawnNode] {
        guard let node = node as? NSObject else { return [] }
        let element = ChatDrawnNode(node: node)
        return [element] + element.children.flatMap { all($0) }
    }
}

/// One view hosted in a window far outside every screen, never ordered in, so its frames
/// and its bitmap can be measured.
@MainActor
private final class ChatDrawnHost {
    let window: NSWindow
    let host: NSHostingView<AnyView>

    init(_ view: AnyView, width: CGFloat, height: CGFloat) {
        _ = NSApplication.shared
        NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
        host = NSHostingView(rootView: view)
        window = NSWindow(contentRect: NSRect(x: -20_000, y: -20_000, width: width, height: height),
                          styleMask: [.borderless], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        window.contentView = host
        host.frame = NSRect(origin: .zero, size: NSSize(width: width, height: height))
    }

    func draw() {
        host.layoutSubtreeIfNeeded()
        window.displayIfNeeded()
        CATransaction.flush()
    }

    var nodes: [ChatDrawnNode] {
        NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
        return ChatDrawnNode.all(host)
    }

    func bitmap() -> NSBitmapImageRep? {
        host.layoutSubtreeIfNeeded()
        guard let bitmap = host.bitmapImageRepForCachingDisplay(in: host.bounds) else { return nil }
        host.cacheDisplay(in: host.bounds, to: bitmap)
        return bitmap
    }

    func close() {
        window.contentView = nil
        window.close()
    }
}
