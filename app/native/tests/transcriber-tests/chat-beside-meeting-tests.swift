// ───────────────────────────────────────────────────────────────
// MODULE: Chat Beside Meeting Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The column beside a meeting and the line that waits in its note: routes,
// widths, suggestion states and the words a kept line carries. Every store
// here stands in a temporary folder and holds invented content only.
import AppKit
import Foundation
import Testing
@testable import TranscriberCore
@testable import TranscriberApp

@Suite("Chat beside a meeting")
struct ChatBesideMeetingTests {
    // MARK: - Fixture

    private func fixture() throws -> (DictationStore, MeetingChatStore, Int64) {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("beside-\(UUID()).db")
        let meetings = DictationStore(databaseURL: url)
        try meetings.migrateIfNeeded()
        let id = try meetings.insertMeeting(title: "Planning", calendarEventID: nil,
            startTime: Date(timeIntervalSince1970: 1_000), endTime: Date(timeIntervalSince1970: 1_060),
            rawTranscript: "[00:06:52] Jordan Vale: It has to stay until the migration is through.",
            formattedNotes: "## Decisions\nShip Friday.",
            micAudioPath: nil, systemAudioPath: nil)
        return (meetings, MeetingChatStore(databaseURL: url), id)
    }

    private func citation(meetingID: Int64, key: String = "S1", stamp: String? = "00:06:52", revision: String) -> MeetingChatCitation {
        MeetingChatCitation(sourceKey: key, meetingID: meetingID, title: "Planning",
                            startDate: Date(timeIntervalSince1970: 1_000), kind: .transcript,
                            excerpt: "[00:06:52] Jordan Vale: It has to stay until the migration is through.",
                            range: .init(location: 0, length: 10), timestamp: stamp, revision: revision)
    }

    /// A finished turn on its own store, citing the fixture meeting once.
    private func finishedTurn(_ chat: MeetingChatStore, meetingID: Int64,
                              answer: String = "Two partners lose their weekly file if we switch early. [[S1]]") throws -> (MeetingChatSession, MeetingChatTurn) {
        let session = try chat.createSession(scope: .init(selection: .meetings([meetingID])), title: "Launch",
                                             anchorMeetingID: meetingID)
        let turn = try chat.beginTurn(sessionID: session.id, question: "Which risk did we name?",
                                      scope: .init(selection: .meetings([meetingID])), provider: "test", model: "test")
        let source = try #require(chat.sourceSnapshots(scope: .init(selection: .meetings([meetingID]))).first)
        let deps = [MeetingChatDependency(meetingID: meetingID, revision: source.revision)]
        try chat.attachEvidence(turnID: turn.id, dependencies: deps)
        let cite = citation(meetingID: meetingID, revision: source.revision)
        #expect(try chat.finishTurn(turnID: turn.id, answer: answer, citations: [cite], dependencies: deps, kind: "Risk"))
        return (session, try #require(chat.turns(sessionID: session.id).first))
    }

    private func plainTurn(answer: String?, citations: [MeetingChatCitation], kind: String? = nil,
                           state: MeetingChatTurnState = .completed) -> MeetingChatTurn {
        var turn = MeetingChatTurn(id: UUID(), sessionID: UUID(), ordinal: 0, question: "Question?",
                                   scope: .init(selection: .meetings([7])), state: state,
                                   originalAnswer: answer, citations: citations, provider: "test", model: "test")
        turn.answerKind = kind
        return turn
    }

    private func choice(_ id: Int64) -> MeetingChatSourceChoice {
        MeetingChatSourceChoice(id: id, title: "Meeting \(id)", startDate: Date(timeIntervalSince1970: 1_000),
                                folderID: nil, meetingLengthSeconds: 1_500)
    }

    // MARK: - Routes

    @Test("Ask and Command-J open the column on a finished meeting with room")
    func columnRoutes() {
        #expect(ChatBesideMeetingLayout.route(entry: .commandJ, status: .completed, pageWidth: 1_240, factor: 1) == .column)
        #expect(ChatBesideMeetingLayout.route(entry: .askButton, status: .completed, pageWidth: 1_240, factor: 1) == .column)
        #expect(ChatBesideMeetingLayout.route(entry: .commandJ, status: .completed, pageWidth: 936, factor: 1) == .column)
    }

    @Test("A narrow page sends both entries to the floating panel")
    func narrowRoutesToPanel() {
        #expect(ChatBesideMeetingLayout.route(entry: .commandJ, status: .completed, pageWidth: 700, factor: 1) == .panel)
        #expect(ChatBesideMeetingLayout.route(entry: .askButton, status: .completed, pageWidth: 760, factor: 1) == .column)
        #expect(ChatBesideMeetingLayout.route(entry: .commandJ, status: .completed, pageWidth: 1_400, factor: 2) == .panel)
        #expect(ChatBesideMeetingLayout.route(entry: .commandJ, status: .completed, pageWidth: 1_520, factor: 2) == .column)
    }

    @Test("A live meeting keeps the window key and the panel button of today")
    func liveRoutesAsToday() {
        #expect(ChatBesideMeetingLayout.route(entry: .commandJ, status: .recording, pageWidth: 1_240, factor: 1) == .window)
        #expect(ChatBesideMeetingLayout.route(entry: .askButton, status: .recording, pageWidth: 1_240, factor: 1) == .panel)
        #expect(ChatBesideMeetingLayout.route(entry: .commandJ, status: .processing, pageWidth: 1_240, factor: 1) == .window)
        #expect(ChatBesideMeetingLayout.route(entry: .askButton, status: .noteOnly, pageWidth: 1_240, factor: 1) == .panel)
    }

    // MARK: - Widths

    @Test("The column takes the side panel upper bound while the note keeps its least width")
    func columnWidthSteps() {
        #expect(ChatBesideMeetingLayout.columnWidth(pageWidth: 1_120, factor: 1) == 344)
        #expect(ChatBesideMeetingLayout.columnWidth(pageWidth: 936, factor: 1) == 344)
        #expect(ChatBesideMeetingLayout.columnWidth(pageWidth: 1_920, factor: 1) == 344)
        #expect(ChatBesideMeetingLayout.columnWidth(pageWidth: 2_240, factor: 2) == 688)
        // Below the room for the upper bound the column shrinks toward the lower
        // bound and the note keeps its least width exactly.
        #expect(ChatBesideMeetingLayout.columnWidth(pageWidth: 760, factor: 1) == 320)
        #expect(ChatBesideMeetingLayout.columnWidth(pageWidth: 1_520, factor: 2) == 640)
    }

    @Test("The rail folds first and the note keeps its least width")
    func railFoldRule() {
        #expect(ChatBesideMeetingLayout.minimumLeadingWidth(factor: 1) == 440)
        #expect(ChatBesideMeetingLayout.railFits(pageWidth: 1_240, railWidth: 344, factor: 1))
        #expect(!ChatBesideMeetingLayout.railFits(pageWidth: 936, railWidth: 344, factor: 1))
        #expect(ChatBesideMeetingLayout.fitsColumn(pageWidth: 760, factor: 1))
        #expect(!ChatBesideMeetingLayout.fitsColumn(pageWidth: 759, factor: 1))
    }

    @Test("Page widths beside the column keep the rail width and give the room to the column")
    func pageWidthsWithColumn() {
        let plain = MeetingPageWidths(pageWidth: 1_240, status: .completed, railIsKnownEmpty: false, factor: 1)
        let withChat = MeetingPageWidths(pageWidth: 1_240, status: .completed, railIsKnownEmpty: false, factor: 1, chatWidth: 344)
        #expect(withChat.railWidth == plain.railWidth)
        #expect(withChat.chatWidth == 344)
        #expect(withChat.finishedColumn < plain.finishedColumn)
        #expect(withChat.documentColumn < plain.documentColumn)
    }

    @Test("A pulled rail gives way before the note falls under its least width", arguments: [1.0, 1.1, 1.5, 2.0] as [CGFloat])
    func pulledRailLeavesTheNoteItsWidth(factor: CGFloat) {
        let least = ChatBesideMeetingLayout.minimumLeadingWidth(factor: factor)
        // Without chat the rail reaches its own limit on a wide page and the room on a small one.
        func rail(_ page: CGFloat, _ chosen: CGFloat) -> CGFloat {
            MeetingPageLayout.contextRailWidth(width: page * factor, status: .completed, isKnownEmpty: false,
                                               factor: factor, chosenWidth: chosen)
        }
        #expect(abs(rail(1_240, 560) - 560 * factor) < 0.01)
        #expect(abs(rail(900, 560) - 460 * factor) < 0.01)
        // The limit read back through the zoom factor is still the limit, not the standard width.
        #expect(abs(rail(1_240, 560 * factor / factor) - 560 * factor) < 0.01)
        #expect(abs(rail(1_240, 240 * factor / factor) - 240 * factor) < 0.01)
        // Beside the chat column the room is smaller by that column, and the cut rail still stands.
        let page = 1_240 * factor
        let column = ChatBesideMeetingLayout.columnWidth(pageWidth: page, factor: factor)
        let room = MeetingPageLayout.railRoom(width: page, factor: factor, chatWidth: column) * factor
        #expect(abs(page - column - room - least) < 0.01)
        #expect(ChatBesideMeetingLayout.railFits(pageWidth: page, railWidth: room, factor: factor))
        #expect(!ChatBesideMeetingLayout.railFits(pageWidth: page, railWidth: room + 1, factor: factor))
    }

    // MARK: - Suggestion words

    @Test("Plan text drops citation marks and link targets")
    func planTextStripsMarks() {
        let text = ChatNoteSuggestionLogic.planText(from: "Two partners lose their file. [[S1]]\n\n- Keep the [old path](https://example.invalid) open. [[S2]]")
        #expect(!text.contains("[["))
        #expect(!text.contains("example.invalid"))
        #expect(text.contains("Two partners lose their file."))
        #expect(text.contains("Keep the old path open."))
    }

    @Test("A suggestion carries the answer words, its kind and its source time")
    func suggestionCarriesWords() throws {
        let turn = plainTurn(answer: "Two partners lose their weekly file if we switch early. [[S1]]",
                             citations: [citation(meetingID: 7, revision: "r")], kind: "Risk")
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: 7))
        #expect(suggestion.text == "Two partners lose their weekly file if we switch early.")
        #expect(suggestion.kind == "Risk")
        #expect(suggestion.timestamp == "06:52")
        #expect(suggestion.sourceSeconds == 412)
        #expect(suggestion.state == .pending)
        #expect(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: 8) == nil)
    }

    @Test("A suggestion without a timed source carries no time and no link")
    func suggestionWithoutTime() throws {
        let turn = plainTurn(answer: "Ship on Friday.", citations: [citation(meetingID: 7, stamp: nil, revision: "r")])
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: 7))
        #expect(suggestion.timestamp == nil)
        #expect(suggestion.sourceSeconds == nil)
        #expect(ChatNoteSuggestionLogic.noteLine(suggestion) == "Ship on Friday.")
    }

    @Test("The kept line joins the notes below the words already there")
    func keptLineJoinsNotes() throws {
        let turn = plainTurn(answer: "Two partners lose their weekly file if we switch early. [[S1]]",
                             citations: [citation(meetingID: 7, revision: "r")], kind: "Risk")
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: 7))
        #expect(ChatNoteSuggestionLogic.noteLine(suggestion)
            == "**Risk** · Two partners lose their weekly file if we switch early. [06:52](#t=412)")
        let draft = "Ask Jordan about the clean install"
        let joined = ChatNoteSuggestionLogic.appending(line: ChatNoteSuggestionLogic.noteLine(suggestion), to: draft)
        #expect(joined.hasPrefix(draft + "\n\n"))
        #expect(ChatNoteSuggestionLogic.alreadyInNotes(line: ChatNoteSuggestionLogic.noteLine(suggestion), in: joined))
        #expect(!ChatNoteSuggestionLogic.alreadyInNotes(line: ChatNoteSuggestionLogic.noteLine(suggestion), in: draft))
        #expect(ChatNoteSuggestionLogic.appending(line: "Line", to: "") == "Line\n")
        #expect(ChatNoteSuggestionLogic.appending(line: "Line", to: "Draft\n\n") == "Draft\n\nLine\n")
    }

    @Test("A kept line counts only as whole lines of the notes")
    func keptLineWholeLines() {
        #expect(!ChatNoteSuggestionLogic.alreadyInNotes(line: "Yes", in: "Yesterday we shipped"))
        #expect(ChatNoteSuggestionLogic.alreadyInNotes(line: "Yes", in: "Notes\nYes\nMore"))
        #expect(!ChatNoteSuggestionLogic.alreadyInNotes(line: "", in: "Yes"))
        #expect(!ChatNoteSuggestionLogic.alreadyInNotes(line: "First para.\n\nSecond para.", in: "First para."))
        #expect(ChatNoteSuggestionLogic.alreadyInNotes(line: "First para.\n\nSecond para.",
                                                       in: "Draft\n\nFirst para.\n\nSecond para.\n"))
    }

    @Test("The quoted source press pauses, then goes on from there")
    func quotePressActions() {
        #expect(ChatDockedQuoteView.pressAction(isLoaded: false, isPlaying: false) == .loadSeekPlay)
        #expect(ChatDockedQuoteView.pressAction(isLoaded: true, isPlaying: true) == .pause)
        #expect(ChatDockedQuoteView.pressAction(isLoaded: true, isPlaying: false) == .resume)
    }

    @Test("Closing the column on the transcript leaves the keyboard with the transcript page")
    func closeFocusRule() {
        #expect(ChatBesideMeetingLayout.closeFocus(documentMode: .transcript) == .transcriptPage)
        #expect(ChatBesideMeetingLayout.closeFocus(documentMode: .notes) == .notesEditor)
    }

    @Test("The suggestion signature ignores a streaming answer and reads a state change")
    @MainActor
    func suggestionSignatureRule() {
        var turn = plainTurn(answer: "Streaming words", citations: [citation(meetingID: 7, revision: "r")])
        let streaming = MeetingChatCoordinator.suggestionSignature(of: [turn])
        turn.originalAnswer = "Streaming words, then more of the answer"
        #expect(MeetingChatCoordinator.suggestionSignature(of: [turn]) == streaming)
        turn.suggestion = MeetingChatSuggestion(turnID: turn.id, meetingID: 7, text: "Streaming words", state: .pending)
        #expect(MeetingChatCoordinator.suggestionSignature(of: [turn]) != streaming)
        turn.suggestion?.state = .kept
        #expect(MeetingChatCoordinator.suggestionSignature(of: [turn]) != streaming)
    }

    @Test("Spoken words name the origin, the state and the line")
    func spokenWords() throws {
        let turn = plainTurn(answer: "Two partners lose their weekly file. [[S1]]",
                             citations: [citation(meetingID: 7, revision: "r")], kind: "Risk")
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: 7))
        #expect(ChatNoteSuggestionLogic.spoken(suggestion).contains(ChatCopy.NoteSuggestion.spokenOrigin))
        #expect(ChatNoteSuggestionLogic.spoken(suggestion).contains("Risk:"))
        #expect(ChatNoteSuggestionLogic.spoken(suggestion).contains("06:52"))
        #expect(ChatNoteSuggestionLogic.keepLabel(suggestion).contains("Two partners lose their weekly file."))
        #expect(ChatNoteSuggestionLogic.discardLabel(suggestion).contains("Two partners lose their weekly file."))
    }

    // MARK: - Keep through the open editor

    /// What the open My notes editor writes back for one kept line shape, and that
    /// keeping again adds nothing. The draft word stands for typing the store has
    /// not taken yet when the editor appends below it.
    @Test("Every kept line shape comes back from the editor and keeps once")
    @MainActor
    func editorWriteBackShapes() throws {
        let shapes: [(text: String, phrase: String)] = [
            ("First para holds the zephyr plan.\n\nSecond para holds the falcon plan.", "First para holds the zephyr plan."),
            ("- First item holds the zephyr plan.\n- Second item holds the falcon plan.", "First item holds the zephyr plan."),
            ("## Heading holds the zephyr plan.\nBody words hold the falcon plan.", "Heading holds the zephyr plan."),
            ("[ ] Call the zephyr desk on Friday.", "Call the zephyr desk on Friday."),
            ("> Quoted zephyr words stay quoted.", "Quoted zephyr words stay quoted."),
            ("Left zephyr | right falcon | holds the plan.", "Left zephyr | right falcon | holds the plan."),
        ]
        for shape in shapes {
            let suggestion = MeetingChatSuggestion(turnID: UUID(), meetingID: 7, text: shape.text, state: .pending)
            let line = ChatNoteSuggestionLogic.noteLine(suggestion)
            let session = NotesBlockEditorSession(markdown: "Typed draft words", width: 720, hidesChapterLines: false)
            var saved: [String] = []
            session.onMarkdownChange = { saved.append($0) }
            session.appendLine(line)
            let written = try #require(saved.last)
            #expect(written.contains("Typed draft words"))
            #expect(ChatNoteSuggestionLogic.alreadyInNotes(line: line, in: written))
            // A second keep reads the written notes back and writes nothing again.
            if !ChatNoteSuggestionLogic.alreadyInNotes(line: line, in: written) {
                session.appendLine(line)
            }
            let kept = try #require(saved.last)
            #expect(kept.components(separatedBy: shape.phrase).count == 2)
            #expect(kept.contains("Typed draft words"))
        }
    }

    @Test("Undo after a keep through the editor takes only the kept line back")
    @MainActor
    func undoAfterKeepKeepsTypedWords() throws {
        let suggestion = MeetingChatSuggestion(turnID: UUID(), meetingID: 7,
                                               text: "Two partners lose their weekly file if we switch early.",
                                               kind: "Risk", timestamp: "06:52", sourceSeconds: 412, state: .pending)
        let line = ChatNoteSuggestionLogic.noteLine(suggestion)
        let session = NotesBlockEditorSession(markdown: "Typed and unsaved words", width: 720, hidesChapterLines: false)
        var saved: [String] = []
        session.onMarkdownChange = { saved.append($0) }
        session.controller.textView.setSelectedRange(NSRange(location: 3, length: 0))
        session.appendLine(line)
        let kept = try #require(saved.last)
        #expect(kept.contains("Typed and unsaved words"))
        #expect(ChatNoteSuggestionLogic.alreadyInNotes(line: line, in: kept))
        session.controller.undo()
        let undone = try #require(saved.last)
        #expect(undone.contains("Typed and unsaved words"))
        #expect(!ChatNoteSuggestionLogic.alreadyInNotes(line: line, in: undone))
    }

    // MARK: - Button states and meeting choice

    @Test("The button waits, offers, or hides by the answer and its meetings")
    func buttonStates() {
        let cite = citation(meetingID: 7, revision: "r")
        let other = citation(meetingID: 9, key: "S2", revision: "r")
        #expect(ChatNoteSuggestionLogic.buttonState(of: plainTurn(answer: nil, citations: []), choices: []) == .hidden)
        #expect(ChatNoteSuggestionLogic.buttonState(of: plainTurn(answer: "Text.", citations: []), choices: []) == .hidden)
        #expect(ChatNoteSuggestionLogic.buttonState(of: plainTurn(answer: "Text.", citations: [cite]), choices: [choice(7)]) == .available)
        #expect(ChatNoteSuggestionLogic.buttonState(of: plainTurn(answer: "Text.", citations: [cite], state: .writing), choices: [choice(7)]) == .hidden)
        var pending = plainTurn(answer: "Text.", citations: [cite])
        pending.suggestion = MeetingChatSuggestion(turnID: pending.id, meetingID: 7, text: "Text.", state: .pending)
        #expect(ChatNoteSuggestionLogic.buttonState(of: pending, choices: [choice(7)]) == .pending)
        var decided = pending
        decided.suggestion?.state = .kept
        #expect(ChatNoteSuggestionLogic.buttonState(of: decided, choices: [choice(7)]) == .available)
        #expect(ChatNoteSuggestionLogic.targetMeetings(of: plainTurn(answer: "Text.", citations: [cite, other, cite]), choices: [choice(9)]).map(\.id) == [7, 9])
    }

    @Test("An empty column offers the two standing prompts")
    func emptyPrompts() {
        #expect(ChatBesideMeetingLayout.emptyPrompts == [ChatCopy.DockedColumn.followUpPrompt, ChatCopy.DockedColumn.openQuestionsPrompt])
        #expect(ChatPageStepLogic.followUpsShown(ChatBesideMeetingLayout.emptyPrompts).count == 2)
    }

    // MARK: - Answer kind schema

    @Test("An answer kind rides the schema and never fails an answer")
    func answerKindSchema() throws {
        let evidence = MeetingChatEvidence(scope: .init(), passages: [], dependencies: [], coverage: .init(eligibleMeetingCount: 0, evidenceMeetingCount: 0, isPartialRecap: false))
        // Small talk needs something to answer to, so the fixture brings an attachment.
        let withKind = try MeetingChatClient.validateResponse(#"{"status":"conversation","markdown":"Hello.","kind":"Risk"}"#, evidence: evidence, hasAttachmentContext: true)
        #expect(withKind.kind == "Risk")
        let without = try MeetingChatClient.validateResponse(#"{"status":"conversation","markdown":"Hello."}"#, evidence: evidence, hasAttachmentContext: true)
        #expect(without.kind == nil)
        let wrongType = try MeetingChatClient.validateResponse(#"{"status":"conversation","markdown":"Hello.","kind":7}"#, evidence: evidence, hasAttachmentContext: true)
        #expect(wrongType.kind == nil)
        #expect(MeetingChatClient.sanitizedKind("  Decision and risk  ") == "Decision and risk")
        #expect(MeetingChatClient.sanitizedKind("") == nil)
    }

    // MARK: - Storage

    @Test("A stored turn without a suggestion or kind decodes as before")
    func legacyTurnDecodes() throws {
        let (_, chat, id) = try fixture()
        let (session, turn) = try finishedTurn(chat, meetingID: id)
        let data = try JSONEncoder().encode(turn)
        var legacy = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        legacy.removeValue(forKey: "suggestion")
        legacy.removeValue(forKey: "answerKind")
        let decoded = try JSONDecoder().decode(MeetingChatTurn.self, from: JSONSerialization.data(withJSONObject: legacy))
        #expect(decoded.suggestion == nil)
        #expect(decoded.answerKind == nil)
        #expect(decoded.originalAnswer != nil)
        #expect(try chat.turns(sessionID: session.id).first?.answerKind == "Risk")
    }

    @Test("One press makes one pending line and the note text stays untouched")
    func createOnePending() throws {
        let (meetings, chat, id) = try fixture()
        let (_, turn) = try finishedTurn(chat, meetingID: id)
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: id))
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        #expect(try chat.pendingSuggestions(meetingID: id) == [suggestion])
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id) == false)
        #expect(try chat.pendingSuggestions(meetingID: id).count == 1)
        #expect(try meetings.meeting(id: id)?.manualNotes.isEmpty != false)
        #expect(try meetings.meeting(id: id)?.formattedNotes == "## Decisions\nShip Friday.")
    }

    @Test("Discard frees the line and a new press may wait again")
    func discardThenCreateAgain() throws {
        let (_, chat, id) = try fixture()
        let (session, turn) = try finishedTurn(chat, meetingID: id)
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: id))
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        #expect(try chat.setSuggestionState(.discarded, turnID: turn.id))
        #expect(try chat.pendingSuggestions(meetingID: id).isEmpty)
        #expect(try chat.turns(sessionID: session.id).first?.suggestion?.state == .discarded)
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        #expect(try chat.pendingSuggestions(meetingID: id).count == 1)
    }

    @Test("Keeping twice decides once")
    func keepTwiceDecidesOnce() throws {
        let (_, chat, id) = try fixture()
        let (session, turn) = try finishedTurn(chat, meetingID: id)
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: id))
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        #expect(try chat.setSuggestionState(.kept, turnID: turn.id))
        #expect(try chat.setSuggestionState(.kept, turnID: turn.id) == false)
        #expect(try chat.pendingSuggestions(meetingID: id).isEmpty)
        #expect(try chat.turns(sessionID: session.id).first?.suggestion?.state == .kept)
    }

    @Test("A retried answer takes its pending line with it")
    func retryRemovesPending() throws {
        let (_, chat, id) = try fixture()
        let (_, turn) = try finishedTurn(chat, meetingID: id)
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: id))
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        let retried = try #require(try chat.restartTurn(id: turn.id, provider: "test", model: "other"))
        #expect(retried.suggestion == nil)
        #expect(try chat.pendingSuggestions(meetingID: id).isEmpty)
    }

    @Test("Deleting the chat or its meeting removes the pending line")
    func deletionsRemovePending() throws {
        let (_, chat, id) = try fixture()
        let (session, turn) = try finishedTurn(chat, meetingID: id)
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: id))
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        try chat.deleteSession(id: session.id)
        #expect(try chat.pendingSuggestions(meetingID: id).isEmpty)

        let (meetings2, chat2, id2) = try fixture()
        let (_, turn2) = try finishedTurn(chat2, meetingID: id2)
        let suggestion2 = try #require(ChatNoteSuggestionLogic.suggestion(for: turn2, meetingID: id2))
        #expect(try chat2.setSuggestion(suggestion2, turnID: turn2.id))
        #expect(try chat2.pendingSuggestions(meetingID: id2).count == 1)
        try meetings2.deleteMeeting(id: id2)
        #expect(try chat2.pendingSuggestions(meetingID: id2).isEmpty)
    }

    @Test("Several pending lines stack in the order they were made")
    func pendingLinesStackInOrder() throws {
        let (_, chat, id) = try fixture()
        let (session, first) = try finishedTurn(chat, meetingID: id, answer: "First line. [[S1]]")
        let firstSuggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: first, meetingID: id))
        #expect(try chat.setSuggestion(firstSuggestion, turnID: first.id))
        let second = try chat.beginTurn(sessionID: session.id, question: "And the other?",
                                        scope: .init(selection: .meetings([id])), provider: "test", model: "test")
        let source = try #require(chat.sourceSnapshots(scope: .init(selection: .meetings([id]))).first)
        let deps = [MeetingChatDependency(meetingID: id, revision: source.revision)]
        try chat.attachEvidence(turnID: second.id, dependencies: deps)
        let cite = citation(meetingID: id, revision: source.revision)
        #expect(try chat.finishTurn(turnID: second.id, answer: "Second line. [[S1]]", citations: [cite], dependencies: deps))
        let storedSecond = try #require(chat.turns(sessionID: session.id).first { $0.id == second.id })
        let secondSuggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: storedSecond, meetingID: id))
        #expect(try chat.setSuggestion(secondSuggestion, turnID: second.id))
        #expect(try chat.pendingSuggestions(meetingID: id).map(\.text) == ["First line.", "Second line."])
    }

    @Test("A pending line carries no time into a meeting without a recording")
    func pendingWithoutTime() throws {
        let (_, chat, id) = try fixture()
        let (session, turn) = try finishedTurn(chat, meetingID: id)
        var suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: id))
        suggestion.timestamp = nil
        suggestion.sourceSeconds = nil
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        #expect(try chat.pendingSuggestions(meetingID: id).first?.timestamp == nil)
        _ = session
    }

    // MARK: - Copy, export and search

    @Test("Copy of the notes never holds the waiting line")
    @MainActor
    func copyNeverHoldsTheWaitingLine() throws {
        let (meetings, chat, id) = try fixture()
        let (_, turn) = try finishedTurn(chat, meetingID: id, answer: "The zephyrfalcon risk loses the weekly file. [[S1]]")
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: id))
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        let session = NotesBlockEditorSession(markdown: try #require(try meetings.meeting(id: id)?.formattedNotes),
                                              width: 720, hidesChapterLines: false)
        #expect(!session.controller.document.serialized().contains("zephyrfalcon"))
        #expect(session.controller.document.serialized().contains("## Decisions"))
        #expect(session.controller.document.serialized().contains("Ship Friday."))
    }

    @Test("Export of the notes never holds the waiting line")
    func exportNeverHoldsTheWaitingLine() throws {
        let (meetings, chat, id) = try fixture()
        let (_, turn) = try finishedTurn(chat, meetingID: id, answer: "The zephyrfalcon risk loses the weekly file. [[S1]]")
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: id))
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        #expect(try chat.pendingSuggestions(meetingID: id).count == 1)
        #expect(try meetings.meeting(id: id)?.manualNotes == "")
        #expect(try meetings.meeting(id: id)?.formattedNotes == "## Decisions\nShip Friday.")
    }

    @Test("Search never finds the waiting line")
    func searchNeverFindsTheWaitingLine() throws {
        let (meetings, chat, id) = try fixture()
        let (_, turn) = try finishedTurn(chat, meetingID: id, answer: "The zephyrfalcon risk loses the weekly file. [[S1]]")
        let suggestion = try #require(ChatNoteSuggestionLogic.suggestion(for: turn, meetingID: id))
        #expect(try chat.setSuggestion(suggestion, turnID: turn.id))
        #expect(try meetings.searchMeetings(query: "zephyrfalcon").isEmpty)
        // Once kept into My notes the same words are found there.
        let line = ChatNoteSuggestionLogic.noteLine(suggestion)
        try meetings.updateMeetingManualNotes(id: id, manualNotes: ChatNoteSuggestionLogic.appending(line: line, to: ""))
        #expect(try meetings.searchMeetings(query: "zephyrfalcon").map(\.id) == [id])
    }

    // MARK: - Sources

    @Test("The column and card sources move nothing on their own")
    func noSlideSources() throws {
        let folder = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app")
        for name in ["chat-docked-column.swift", "chat-note-suggestion.swift"] {
            let source = try String(contentsOf: folder.appendingPathComponent(name), encoding: .utf8)
            #expect(!source.contains(".slide"), "\(name) slides")
            #expect(!source.contains("Color.blue"), "\(name) draws blue")
            #expect(!source.contains(".blue"), "\(name) draws blue")
        }
        let column = try String(contentsOf: folder.appendingPathComponent("chat-docked-column.swift"), encoding: .utf8)
        #expect(column.contains("TranscriberFluidLength.sidePanel"))
    }
}
