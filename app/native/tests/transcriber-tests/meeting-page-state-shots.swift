// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Page State Shots
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The pictures of the states of a meeting page and its recording, for the screenshot reference. Every
// name, title and address in them is invented. A shot without a zoom of its own follows the run's,
// so its pictures at 100 and 150 percent differ, and a state that only exists at 150 declares it.
import AppKit
import SwiftUI
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
enum MeetingPageStateShots {
    typealias Shot = ScreenshotReferenceRenderTests.Shot

    static func screens() -> [Shot] { finished() + transcript() + recording() }

    static func components() -> [Shot] {
        [
            Shot(name: "recording-bar-states", state: "The recording bar from wide to narrow: speech with its pauses, ten quiet seconds, paused, a refused mode with Try again, and the glyphs that stay at 520 points",
                 fitWidth: 1_100) { _ in
                AnyView(VStack(alignment: .leading, spacing: TranscriberTheme.spacing12) {
                    bar(levels: TranscriberRecordingBarLogic.sampleSpeech)
                    bar(levels: Array(repeating: 0, count: 100))
                    bar(isPaused: true, levels: TranscriberRecordingBarLogic.sampleSpeech)
                    bar(mode: .inPerson, refused: true, levels: TranscriberRecordingBarLogic.sampleSpeech)
                    bar(levels: TranscriberRecordingBarLogic.sampleSpeech).frame(width: rem(620))
                    bar(levels: TranscriberRecordingBarLogic.sampleSpeech).frame(width: rem(520))
                }.background(TranscriberTheme.backgroundBase))
            },
        ]
    }

    // MARK: - 1. FINISHED MEETING

    /// Faces at rest carry no menu trigger, so the card opens through the action VoiceOver offers on each face.
    private static func showPersonCard(in window: NSWindow) {
        NSApp.accessibilitySetValue(true, forAttribute: NSAccessibility.Attribute(rawValue: "AXEnhancedUserInterface"))
        Task { @MainActor in
            for _ in 0..<60 {
                for face in window.contentView.map(RenderedAccessibilityNode.all) ?? []
                where face.runAction(named: TranscriberAvatarStackLogic.cardActionName) { return }
                try? await Task.sleep(for: .milliseconds(20))
            }
            Issue.record("the title row has no face that shows its card")
        }
    }

    private static func finished() -> [Shot] {
        [
            notes("04y-meeting-people-panel", "A finished meeting with the card of one person open from the faces in the title row") { _ in }
                .opening { _, window in showPersonCard(in: window) },
            Shot(name: "04y2-meeting-people-sheet", state: "The People sheet: everyone in the meeting with a way to remove them, Add person, Find participants and Done",
                 size: NSSize(width: 480, height: 460), prepare: { _ = try? $0.prepareBoardNotesMeeting() }, view: { fixture in
                AnyView(MeetingPeopleSheet(meetingID: fixture.appState.selectedMeetingID ?? 0, controller: fixture.controller))
            }, canvas: .sheet),
            page("04y3-meeting-people-empty", "A meeting nobody was added to: Add people stands where the faces do") { fixture in
                insert(fixture, title: "Quillet beta review", notes: Fixture.boardNotes, transcript: Fixture.boardTranscript,
                       recording: fixture.recordingPath)
                preview(fixture)
            },
            notes("04z-meeting-ai-notes", "The summary of a finished meeting, with the switch to the person's own notes above it") { ownNotes($0) },
            Shot(name: "04z2-meeting-my-notes", state: "The person's own notes of a finished meeting, behind the same switch",
                 size: standardSize, prepare: { fixture in
                     reset(fixture)
                     _ = try? fixture.prepareBoardNotesMeeting()
                     preview(fixture)
                     ownNotes(fixture)
                 }, view: { AnyView($0.dashboard.environment(\.meetingPageRenderShowsMyNotes, true)) }),
            page("04za-meeting-follow-up-line", "A follow-up meeting: the meeting before it and the one after it on one line under the date") { thread($0) },
            // Too narrow for the right column at both zooms, so the menu exists at each of them.
            Shot(name: "04zb-meeting-related-menu", state: "The transcript tab line without a right column: the Related menu at its trailing end, open, with the people first, then the meetings with the same people and the folder",
                 size: NSSize(width: 930, height: 790), prepare: { fixture in
                     reset(fixture)
                     _ = try? fixture.prepareBoardNotesMeeting()
                     preview(fixture)
                     fixture.meetingPageRenderDocumentMode = .transcript
                 }, view: { AnyView($0.dashboard) })
                .opening { _, window in
                    if !TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "meeting.links.related" }, in: window) {
                        Issue.record("no related menu trigger to open")
                    }
                },
            notes("06c-meeting-screen-recording", "A screen recording at rest: one row in the details pane under the recording, with Show video") { video($0) },
            Shot(name: "06c2-meeting-screen-recording-opened", state: "A short page after Show video: the recording stands in the details pane with Hide video",
                 size: operatorSize, zoom: .percent150, prepare: { fixture in
                     reset(fixture)
                     _ = try? fixture.prepareBoardNotesMeeting()
                     preview(fixture)
                     video(fixture)
                 }, view: { AnyView($0.dashboard.environment(\.meetingPageRenderShowsScreenVideo, true)) }),
            page("31-meeting-audio-removed", "A meeting whose audio the clean up deleted: the reason stands where the player stood") { fixture in
                let removedPath = fixture.support.appendingPathComponent("meeting-recordings")
                    .appendingPathComponent("removed.wav").path
                insert(fixture, title: "Quillet beta review", notes: Fixture.boardNotes, transcript: Fixture.boardTranscript,
                       recording: removedPath)
                guard let id = fixture.appState.selectedMeetingID else { return }
                try? fixture.store.recordMeetingAudioRemoval(
                    meetingID: id, path: removedPath,
                    removedAt: Date(timeIntervalSince1970: 1_796_000_000), sizeBytes: 42_000_000)
                fixture.controller.refreshMeetingAudioCleanupCaches()
                preview(fixture)
            },
            page("31-meeting-audio-kept", "A meeting marked to keep its audio: the keep button on the date line beside the folder chip") { fixture in
                insert(fixture, title: "Quillet beta review", notes: Fixture.boardNotes, transcript: Fixture.boardTranscript,
                       recording: fixture.recordingPath)
                guard let id = fixture.appState.selectedMeetingID else { return }
                try? fixture.store.setMeetingKeepAudio(id: id, keep: true)
                fixture.controller.refreshMeetingAudioCleanupCaches()
                preview(fixture)
            },
            page("31-meeting-without-summary", "A finished meeting without a summary: it opens on its transcript") { fixture in
                insert(fixture, title: "Quillet beta review", notes: "", transcript: Fixture.boardTranscript,
                       recording: fixture.recordingPath)
                preview(fixture)
            },
            page("10n-meeting-failed", "A meeting whose transcription failed: the saved recording, one button to transcribe it again and the notes below") { failed($0) },
            notes("04zc-meeting-retranscription-failed", "A second transcription that stopped: the reason with Try again and Dismiss, on the text column") { fixture in
                guard let id = fixture.appState.selectedMeetingID else { return }
                var job = MeetingRetranscriptionProgress()
                job.phase = .failed
                // An engine error that says nothing about the file: the recording still plays below it.
                job.message = "The transcription model could not be loaded."
                fixture.appState.meetingRetranscriptions[id] = job
                // As a failed second pass leaves it, which is what offers Retry.
                fixture.appState.meetingModels.retryModelIDs[id] = MeetingFinalModel.local(.parakeetUnified).id
            },
            notes("04-wide-meeting-notes", "A finished meeting in a wide window: the text column and the right column", size: NSSize(width: 1_920, height: 1_080)) { _ in },
            page("04-no-rail-meeting-notes", "A meeting with nobody, no chapters and no folder: the text stands in the middle without a right column",
                 size: NSSize(width: 1_440, height: 900)) { fixture in
                insert(fixture, title: "Quiet hour", notes: "## Summary\nThe room was measured and nothing else came up.\n",
                       transcript: "[00:05] Others: The room is quiet.")
            },
            page("04-long-meeting-title", "A title of 90 letters: it is cut at the people and moves nothing") { longTitle($0) },
            Shot(name: "04-focus-meeting-notes", state: "The keyboard ring on 4 people in a finished meeting, standing outside the count and clear of the +1 face",
                 size: standardSize, prepare: { fixture in
                     reset(fixture)
                     _ = try? fixture.prepareBoardNotesMeeting()
                     preview(fixture)
                 }, view: { AnyView($0.dashboard.environment(\.meetingPageRenderRingsPeople, true)) }),
            notes("04-520-meeting-notes", "A finished meeting in the smallest window", size: NSSize(width: 520, height: 600)) { _ in },
            notes("04-200-meeting-notes", "A finished meeting at 200 percent", zoom: .percent200, size: operatorSize) { _ in },
            notes("06-hours-meeting-player", "A recording of more than two hours: the time keeps the speed control in the card") { hours($0) },
            notes("06-hours-meeting-player-150", "The long recording at 150 percent, on the low card of a short page", zoom: .percent150, size: operatorSize) { hours($0) },
            page("06-gone-meeting-player", "A recording whose file is gone: the player says so and the chapters lose their play marks") { fixture in
                let gone = FileManager.default.temporaryDirectory.appendingPathComponent("gone-recording.wav")
                try? FileManager.default.removeItem(at: gone)
                insert(fixture, title: "Quillet beta review", notes: Fixture.boardNotes, transcript: Fixture.boardTranscript, recording: gone.path)
            },
            Shot(name: "04-notes-outline", state: "The finished notes at rest: the outline, the note with its times and the details pane with people, facts and recording",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "04-notes-proof", state: "A pressed time at 31 seconds: the proof pane with the lines around it stands in place of the details pane",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                 }, view: { AnyView($0.dashboard.environment(\.meetingProofRender, MeetingProofRender(seconds: 31))) }),
            Shot(name: "04-notes-no-times", state: "A finished note without times: no time stands in the text and the details pane stays",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture, withTimes: false)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "04-notes-narrow", state: "A narrow window: the outline folds to a menu over the note and the details pane stands below it",
                 size: NSSize(width: 700, height: 800), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "04-notes-1000", state: "The finished notes in a window 1000 points wide",
                 size: NSSize(width: 1_000, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "04-notes-1920", state: "The finished notes in a window 1920 points wide",
                 size: NSSize(width: 1_920, height: 1_080), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "chat-4", state: "Beside a finished meeting: the Ask column with its named messages, the quoted source with Play, Pending review beside Copy and Try again, the two follow-ups and the This meeting composer, and the line from chat waiting in the note with Keep and Discard",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                     besideChat(fixture, suggestions: 1)
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-empty", state: "The Ask column beside a meeting never asked about: the two standing prompts over the composer, and no other meeting's chat",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                     besideChat(fixture, suggestions: 0)
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-many", state: "Three lines from chat waiting in the note in the order they were made, under the same column",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                     besideChat(fixture, suggestions: 3)
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-narrow", state: "A narrow window beside a finished meeting: no room for the column, so the floating Ask panel stands over the corner as lists draw it",
                 size: NSSize(width: 700, height: 800), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                     besideChat(fixture, suggestions: 1)
                     fixture.openPanel = .chat
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-wide", state: "A wide window beside a finished meeting: the details pane and the Ask column stand together at the trailing edge",
                 size: NSSize(width: 1_920, height: 1_080), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                     besideChat(fixture, suggestions: 1)
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-transcript-1120", state: "The transcript tab with the Ask column open at the drawing size: rows, find line, foot player and lanes in the room beside the column",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                     besideChat(fixture, suggestions: 1)
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-transcript-1440", state: "The transcript tab with the Ask column open in a wide window: rows, find line, foot player and lanes in the room beside the column",
                 size: NSSize(width: 1_440, height: 900), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                     besideChat(fixture, suggestions: 1)
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-transcript-1920", state: "The transcript tab with the Ask column open in the widest window: rows, find line, foot player and lanes in the room beside the column",
                 size: NSSize(width: 1_920, height: 1_080), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                     besideChat(fixture, suggestions: 1)
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-transcript-1000", state: "The transcript tab in a 1000 point window: the column stands only where the rows keep their room beside it",
                 size: NSSize(width: 1_000, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                     besideChat(fixture, suggestions: 1)
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-narrow-proof", state: "A narrow window with a pressed time: the proof pane stands below the note, and the line from chat waits whole above it",
                 size: NSSize(width: 520, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture)
                     besideChat(fixture, suggestions: 1)
                 }, view: { AnyView($0.dashboard.environment(\.meetingProofRender, MeetingProofRender(seconds: 31))) })
                .opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-narrow-empty", state: "A narrow window with no notes: the empty block stands over the waiting line from chat, and the details pane below it",
                 size: NSSize(width: 520, height: 660), prepare: { fixture in
                     reset(fixture)
                     insert(fixture, title: "Zorvane quarterly planning", notes: "",
                            transcript: drawingTranscript)
                     besideChat(fixture, suggestions: 1)
                     fixture.meetingPageRenderDocumentMode = .notes
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
            Shot(name: "chat-4-transcript-narrow", state: "The transcript tab in the smallest window with a line waiting in the hidden note: rows and foot player stand as before",
                 size: NSSize(width: 520, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                     besideChat(fixture, suggestions: 1)
                 }, view: { AnyView($0.dashboard) }).opening { _, window in makeShotWindowActive(window) },
        ]
    }

    // MARK: - 2. TRANSCRIPT

    private static func transcript() -> [Shot] {
        [
            transcript("05n-meeting-transcript-clear-name", "The speaker picker of a named voice, with Clear name as its last row") { _ in }
                .opening { _, window in
                    // The picker opens from its trigger registry, so no synthesized press leaves a
                    // transcript row dimmed.
                    if !TranscriberMenuTriggerRegistry.shared.open(matching: { $0 == "transcript-speaker-1" }, in: window) {
                        Issue.record("no speaker picker trigger to open")
                    }
                },
            transcript("05o-meeting-transcript-suggestions", "Suggested names over the transcript, each with its whole name, Use and Not this person") { names($0, dropped: false) },
            transcript("05q-meeting-transcript-dropped-names", "Names a new transcription lost, in a warning block with Assign to and Dismiss, above a suggested name") { names($0, dropped: true) },
            transcript("05s-meeting-transcript-first-match", "The find bar while typing: 1 of 4, with the first match on its own surface") { fixture in
                fixture.meetingTranscriptRenderFind = MeetingTranscriptRenderFind(query: "exporter", matchIndex: 0)
            },
            Shot(name: "05-transcript-lanes-open", state: "The transcript with the lanes open in the foot player, playing the line at 48 seconds",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "05-transcript-lanes-closed", state: "The transcript with the lanes closed: the waveform stands in the foot player, and the search stands on the line at 48 seconds",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: false, findQuery: "release note")
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "05-transcript-one-speaker", state: "One speaker chosen: only their rows and their lane stand in the transcript",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 16, lanesShown: true, speakerLabel: "Speaker 2")
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "05-transcript-no-recording", state: "A meeting with no saved recording: rows and find stand without a player",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingNotes(fixture, transcript: drawingPlayerTranscript, usesRecording: false)
                     fixture.meetingPlayerPreview = nil
                     fixture.meetingPageRenderDocumentMode = .transcript
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "05-transcript-narrow", state: "The transcript in the smallest window, with the lanes open",
                 size: NSSize(width: 520, height: 600), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "05-transcript-1000", state: "The transcript in a window 1000 points wide, with the lanes open",
                 size: NSSize(width: 1_000, height: 660), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "05-transcript-1920", state: "The transcript in a window 1920 points wide, with the lanes open",
                 size: NSSize(width: 1_920, height: 1_080), prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "05-transcript-200", state: "The transcript at 200 percent, with the lanes open",
                 size: operatorSize, zoom: .percent200, prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "05-transcript-150", state: "The transcript at 150 percent, with the lanes open",
                 size: operatorSize, zoom: .percent150, prepare: { fixture in
                     reset(fixture)
                     drawingPlayer(fixture, at: 51, lanesShown: true)
                 }, view: { AnyView($0.dashboard) }),
            Shot(name: "05-transcript-missing-recording", state: "A stored recording whose file is gone: the foot player says Recording unavailable and the rows and find stand",
                 size: NSSize(width: 1_120, height: 660), prepare: { fixture in
                     reset(fixture)
                     let gone = FileManager.default.temporaryDirectory.appendingPathComponent("gone-transcript-recording.wav")
                     try? FileManager.default.removeItem(at: gone)
                     drawingNotes(fixture, transcript: drawingPlayerTranscript, recordingPath: gone.path)
                     fixture.meetingPlayerPreview = nil
                     fixture.meetingPageRenderDocumentMode = .transcript
                 }, view: { AnyView($0.dashboard) }),
        ]
    }

    // MARK: - 3. RECORDING

    private static func recording() -> [Shot] {
        [
            live("07x-meeting-recording-loud", "Live meeting with loud speech: dots in the pauses and tall bars where someone speaks in the low row, the mode as a menu, Mark, Pause and Stop, and the models in the date line",
                 levels: loudSpeech),
            live("07-meeting-recording-call-speaks", "The others speak in the call while the own microphone is quiet: the wave shows their speech and no words say that nothing is heard") { fixture in
                fixture.appState.liveMeetingTranscript = "[00:01] Others: Then the screenshots are the one open item.\n[00:06] Others: I will check them this afternoon."
            },
            live("07-meeting-recording-paused-wave", "A paused live meeting: Paused in amber, a standing wave of grey dots and Resume, in a row as low as while recording") { fixture in
                fixture.appState.isMeetingRecordingPaused = true
            },
            live("07p-meeting-recording-quiet", "The microphone and the call both quiet for ten seconds: No sound heard before grey dots", levels: Array(repeating: 0, count: 100)),
            live("07y-meeting-recording-provisional", "A live transcript with the first guess of who is talking, named provisional",
                 pane: .transcriptOnly) { fixture in
                guard let meeting = fixture.meeting(fixture.recordingMeetingID),
                      let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { return }
                let clock = DateFormatter()
                clock.locale = Locale(identifier: "en_US_POSIX")
                clock.dateFormat = "HH:mm:ss"
                func stamp(_ seconds: Double) -> String { clock.string(from: start.addingTimeInterval(seconds)) }
                LiveProvisionalSpeakerNames.shared.record(
                    segments: [SpeechSegment(start: 5, end: 9, text: "Friday works if the export path stays as it is.")],
                    meetingStart: start, customWords: [], name: "Jordan Vale")
                fixture.appState.liveMeetingTranscript = "[\(stamp(1))] You: Can we keep Friday?\n[\(stamp(5))] Others: Friday works if the export path stays as it is.\n[\(stamp(12))] Others: Then we have a date."
            },
            live("07w-meeting-recording-screen", "A screen recording during a meeting: what is recorded, Pause screen and Stop screen under the bar") { fixture in
                fixture.controller.meetingScreenRecording.recordingMeetingID = fixture.recordingMeetingID
                fixture.controller.meetingScreenRecording.sourceName = "Built-in display"
            },
            live("07-live-transcript", "The other pane: Live in a low header, and the bar with Copy follows the transcript",
                 zoom: .percent150, size: operatorSize, pane: .transcriptOnly) { lines($0, 30) },
            live("07-live-690-meeting-notes", "Live meeting in a low window at 150 percent: the compact head with speech in the wave", zoom: .percent150, size: NSSize(width: 1_410, height: 690)),
            live("07-two-notices", "A refused mode and a silent microphone together, with room left for the notes", zoom: .percent150, size: operatorSize) { fixture in
                fixture.liveCaptureMode(.call, refused: .inPerson)
                fixture.warnSilentMicrophone()
            },
            live("07-focus-meeting-recording", "The keyboard ring on Mark alone in a live meeting", ringsMark: true),
            focused(live("recording-focus-gallery", "A gallery of forced rings: every control of a live meeting drawn as if focused, which no keyboard can do",
                         ringsAllBarSlots: true)),
            live("07-520-meeting-recording", "The live page in the smallest window", size: NSSize(width: 520, height: 600)),
            live("07-200-meeting-recording", "The live page at 200 percent", zoom: .percent200, size: operatorSize),
        ]
    }

    // MARK: - 4. BUILDERS

    /// The sample speech half as loud again. The pauses stay, so the wave still shows both.
    private static let loudSpeech = TranscriberRecordingBarLogic.sampleSpeech.map {
        $0 < RecordingLevelHistory.quietLevel ? $0 : min($0 * 1.5, 1)
    }

    private static let standardSize = NSSize(width: 1_225, height: 790)
    /// The window the operator works in, at 150 percent.
    private static let operatorSize = NSSize(width: 1_225, height: 800)

    private static func focused(_ shot: Shot) -> Shot {
        var shot = shot
        shot.terms.forced = .focused
        return shot
    }

    private static func page(_ name: String, _ state: String, zoom: TranscriberZoomStep? = nil, size: NSSize = standardSize,
                             prepare: @escaping (Fixture) -> Void) -> Shot {
        Shot(name: name, state: state, size: size, zoom: zoom, prepare: { fixture in
            reset(fixture)
            prepare(fixture)
        }, view: { $0.dashboard })
    }

    private static func notes(_ name: String, _ state: String, zoom: TranscriberZoomStep? = nil, size: NSSize = standardSize,
                              prepare: @escaping (Fixture) -> Void) -> Shot {
        page(name, state, zoom: zoom, size: size) { fixture in
            _ = try? fixture.prepareBoardNotesMeeting()
            preview(fixture)
            prepare(fixture)
        }
    }

    /// The length the open meeting stores, so the date line and the player read one value.
    private static func storedLength(_ fixture: Fixture) -> TimeInterval {
        guard let id = fixture.appState.selectedMeetingID,
              let meeting = fixture.meeting(id) else { return 1_920 }
        return meeting.durationSeconds
    }

    /// The player shows the length the meeting stores, so one meeting never has two. A builder
    /// that names no duration gets the open meeting's own stored length.
    private static func preview(_ fixture: Fixture, duration: TimeInterval? = nil, at time: TimeInterval = 0) {
        fixture.meetingPlayerPreview = MeetingPlayerRenderPreview(duration: duration ?? storedLength(fixture), currentTime: time, rate: 1,
                                                                  isPlaying: false, peaks: SampleLibrary.waveformPeaks)
    }

    private static func transcript(_ name: String, _ state: String, zoom: TranscriberZoomStep? = nil,
                                   prepare: @escaping (Fixture) -> Void) -> Shot {
        page(name, state, zoom: zoom) { fixture in
            _ = try? fixture.prepareBoardNotesMeeting(transcript: Fixture.boardVoicesTranscript)
            preview(fixture)
            fixture.meetingPageRenderDocumentMode = .transcript
            prepare(fixture)
        }
    }

    private static func live(_ name: String, _ state: String, zoom: TranscriberZoomStep? = nil, size: NSSize = standardSize,
                             levels: [CGFloat] = TranscriberRecordingBarLogic.sampleSpeech,
                             pane: RecordingLayoutMode? = nil, ringsMark: Bool = false, ringsAllBarSlots: Bool = false,
                             prepare: @escaping (Fixture) -> Void = { _ in }) -> Shot {
        Shot(name: name, state: state, size: size, zoom: zoom, prepare: { fixture in
            reset(fixture)
            fixture.startRecording()
            fixture.meetingRecordingElapsedText = "21:09"
            seedRecordedTime(fixture)
            prepare(fixture)
        }, view: { AnyView($0.dashboard.environment(\.meetingRecordingRenderLevels, levels)
                                        .environment(\.meetingRecordingRenderRingsMark, ringsMark)
                                        .environment(\.meetingRecordingRenderPane, pane)
                                        .environment(\.meetingPageRenderRingsAllBarSlots, ringsAllBarSlots)) })
    }

    /// One clock for the whole live page: the recorded time starts at the meeting's own start and
    /// holds at the bar's pinned elapsed text, so the running row of the transcript reads what the
    /// bar reads at every render moment and two runs of the shot give equal bytes.
    private static func seedRecordedTime(_ fixture: Fixture) {
        guard let meeting = fixture.meeting(fixture.recordingMeetingID),
              let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { return }
        var recorded = MeetingRecordedTime(startedAt: start)
        recorded.setPaused(true, at: start.addingTimeInterval(pinnedElapsedSeconds(fixture.meetingRecordingElapsedText)))
        fixture.appState.meetingRecordedTime = recorded
    }

    /// The seconds a pinned elapsed text names, folded from its largest field, "21:09" or "1:02:09".
    private static func pinnedElapsedSeconds(_ text: String?) -> TimeInterval {
        guard let text else { return 1_269 }
        let parts = text.split(separator: ":").compactMap { Double($0) }
        guard !parts.isEmpty, parts.count <= 3 else { return 1_269 }
        return parts.reduce(0.0) { $0 * 60 + $1 }
    }

    /// The states these pictures share with nothing else, so no picture leaves one behind.
    private static func reset(_ fixture: Fixture) {
        fixture.controller.meetingScreenRecording.items = []
        fixture.controller.meetingScreenRecording.recordingMeetingID = nil
        fixture.appState.meetingRetranscriptions = [:]
        let database = fixture.store.resolvedDatabaseURL
        for id in threadIDs[database] ?? [] { try? fixture.store.deleteMeeting(id: id) }
        threadIDs[database] = []
        LiveProvisionalSpeakerNames.shared.clear()
    }

    private static func bar(mode: MeetingCaptureMode = .call, isPaused: Bool = false, refused: Bool = false,
                            levels: [CGFloat]) -> some View {
        TranscriberRecordingBar(
            elapsed: "21:09", isPaused: isPaused,
            captureMode: MeetingCaptureModeControl.segmentTitle(for: mode),
            captureSymbol: MeetingCaptureModeControl.symbol(for: mode),
            captureSections: [TranscriberActionSection(id: "mode", actions: [TranscriberAction(id: "mode", title: "Mode", symbol: "mic")])],
            refusal: refused ? .init(mode: MeetingCaptureModeControl.segmentTitle(for: .call), onRetry: {}) : nil,
            onMark: {}, onTogglePause: {}, onStop: {}
        )
        .environment(\.meetingRecordingRenderLevels, levels)
    }

    // MARK: - 5. STATES

    /// Meetings a prepare inserted, keyed by the store that inserted them and deleted again by
    /// `reset`. A run draws some shots on a second, empty fixture, and rowids coincide across the
    /// two stores, so an id is only ever deleted from the store that gave it.
    private static var threadIDs: [URL: [Int64]] = [:]

    /// A finished meeting of its own in no folder, deleted again by `reset`.
    private static func insert(_ fixture: Fixture, title: String, notes: String, transcript: String, recording: String? = nil) {
        let start = SampleLibrary.base
        guard let id = try? fixture.store.insertMeeting(
            title: title, calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_920),
            rawTranscript: transcript, formattedNotes: notes, micAudioPath: nil, systemAudioPath: nil,
            savedRecordingPath: recording) else { return }
        threadIDs[fixture.store.resolvedDatabaseURL, default: []].append(id)
        fixture.controller.syncAppState()
        fixture.open(meeting: id)
    }

    private static func longTitle(_ fixture: Fixture) {
        guard let id = try? fixture.prepareBoardNotesMeeting() else { return }
        fixture.controller.updateMeetingTitle(
            id: id, title: "Quillet beta review with the six design partners about export, import and the rollout plan")
        fixture.open(meeting: id)
        preview(fixture)
    }

    private static func hours(_ fixture: Fixture) {
        guard let id = fixture.appState.selectedMeetingID else { return }
        _ = try? fixture.store.raiseMeetingDuration(id: id, toRecordingLength: 7_800)
        fixture.controller.syncAppState()
        preview(fixture, duration: 7_800, at: 3_724)
    }

    /// `count` turns of two voices, with the words still being spoken after them.
    private static func lines(_ fixture: Fixture, _ count: Int) {
        guard let meeting = fixture.meeting(fixture.recordingMeetingID),
              let start = MeetingBrowserLogic.parseDate(meeting.startTime) else { return }
        let clock = DateFormatter()
        clock.locale = Locale(identifier: "en_US_POSIX")
        clock.dateFormat = "HH:mm:ss"
        fixture.appState.liveMeetingTranscript = (0..<count).map { index in
            let stamp = clock.string(from: start.addingTimeInterval(Double(index) * 9))
            return "[\(stamp)] " + (index % 2 == 0 ? "You: We keep the old exporter until the move is done."
                                                   : "Others: Then the partners can compare both files on Friday.")
        }.joined(separator: "\n")
        fixture.appState.liveMeetingPartialOthers = "Let's ask each team for one real project, so that we can compare the two exports side by side"
    }

    private static func ownNotes(_ fixture: Fixture) {
        guard let id = fixture.appState.selectedMeetingID else { return }
        try? fixture.store.updateMeetingManualNotes(id: id, manualNotes: longManualNotes)
        fixture.controller.syncAppState()
    }

    /// Enough lines that the notes run past the window, so the picture of their end differs.
    private static let longManualNotes = """
    Ask Jordan about the clean install.
    Bring the partner list on Thursday.
    Check that the old exporter stays on during the move.
    Riley wants one example file from each team.
    Note the two import errors from the last test run.
    Send the release note to the partners after the review.
    Confirm who answers questions on Friday.
    Sam books the room for the feedback review.
    Compare the word counts of both exports.
    Keep the rollout date until the tests are read.
    Ask the partners which fields they still miss.
    Write down what the dictionary import skips.
    Plan a short call for the two teams without a tester.
    Move the open points to the next review.
    Thank the testers for the early files.
    Read the feedback once more before 24 October.
    Ask whether the old files can be removed in November.
    """

    private static func thread(_ fixture: Fixture) {
        func followUp(_ title: String, of previous: Int64, days: Double) -> Int64? {
            let start = SampleLibrary.base.addingTimeInterval(days * 86_400)
            guard let id = try? fixture.store.createLiveMeeting(title: title, calendarEventID: nil, startTime: start,
                                                                followUpToID: previous) else { return nil }
            threadIDs[fixture.store.resolvedDatabaseURL, default: []].append(id)
            try? fixture.store.completeLiveMeeting(
                id: id, title: title, calendarEventID: nil, startTime: start, endTime: start.addingTimeInterval(1_920),
                rawTranscript: Fixture.boardTranscript, formattedNotes: Fixture.boardNotes, micAudioPath: nil, systemAudioPath: nil)
            return id
        }
        guard let id = followUp("Quillet beta follow-up", of: fixture.playerMeetingID, days: 1) else { return }
        _ = followUp("Quillet beta wrap-up", of: id, days: 2)
        fixture.controller.syncAppState()
        fixture.open(meeting: id)
    }

    private static func video(_ fixture: Fixture) {
        guard let id = fixture.appState.selectedMeetingID else { return }
        // The clip is dated from the meeting it belongs to, never from the render clock, so a part
        // list that names its capture time reads the meeting's own day.
        let capturedAt = fixture.meeting(id).flatMap { MeetingBrowserLogic.parseDate($0.startTime) } ?? SampleLibrary.base
        let clip = MeetingVideoClip(kind: .meetingVideo, meetingID: id, capturedAt: capturedAt,
                                    source: "Display", path: "synthetic.mp4", duration: 724)
        // The controller reloads its list from the store, so the clip is kept there too and a late
        // reload cannot empty the row. It leaves the store with its meeting.
        try? MeetingVideoStore(databaseURL: fixture.store.resolvedDatabaseURL,
                               root: fixture.support.appendingPathComponent("meeting-recordings/videos"))
            .save([clip])
        fixture.controller.meetingScreenRecording.items = [clip]
    }

    /// The invented meeting of the approved transcript drawings in the transcript tab: the
    /// same people and length, playing at a pinned place with the lane and silence choices
    /// the picture states.
    private static func drawingPlayer(_ fixture: Fixture, at time: TimeInterval, lanesShown: Bool,
                                      speakerLabel: String? = nil, findQuery: String? = nil) {
        drawingNotes(fixture, transcript: drawingPlayerTranscript)
        fixture.meetingPlayerPreview = MeetingPlayerRenderPreview(
            duration: 1_504, currentTime: time, rate: 1.25, isPlaying: true,
            peaks: SampleLibrary.waveformPeaks, lanesShown: lanesShown, skipSilence: true)
        fixture.meetingPageRenderDocumentMode = .transcript
        if let speakerLabel {
            fixture.meetingTranscriptRenderFind = MeetingTranscriptRenderFind(query: "", speaker: speakerLabel)
        } else if let findQuery {
            fixture.meetingTranscriptRenderFind = MeetingTranscriptRenderFind(query: findQuery, matchIndex: 0)
        }
    }

    /// The invented meeting of the approved notes drawings: its title, date, folder, people
    /// with their talk times, notes sections and the transcript lines the proof pane reads.
    private static func drawingNotes(_ fixture: Fixture, withTimes: Bool = true,
                                     transcript: String? = nil, usesRecording: Bool = true,
                                     recordingPath: String? = nil) {
        // The library of the drawing: 37 meetings, 14 of them in Client projects, 7 dictionary
        // words and 8 dictations. The sample library holds 9 meetings, 2 in that folder and 6
        // words, so the drawing meeting and filler rows bring the counts to the drawn ones. The
        // meeting stands in the folder the library already has, never a second of the same name.
        if fixture.appState.config.customWords.count < 7 {
            fixture.controller.updateConfig {
                $0.customWords.append(CustomWord(id: SampleLibrary.fixedID(7), word: "Orvel",
                                                 replacement: nil, addedAt: SampleLibrary.base))
            }
        }
        let folderID = fixture.folderID("Client projects")
            ?? (try? fixture.store.createFolder(name: "Client projects", parentID: nil))
        let start = Calendar.current.date(from: DateComponents(year: 2026, month: 12, day: 10, hour: 9, minute: 53))
            ?? SampleLibrary.base
        let notes = withTimes ? drawingTimedNotes : drawingPlainNotes
        guard let id = try? fixture.store.insertMeeting(
            title: "Zorvane quarterly planning", calendarEventID: nil, startTime: start,
            endTime: start.addingTimeInterval(1_504),
            rawTranscript: transcript ?? drawingTranscript, formattedNotes: notes, micAudioPath: nil, systemAudioPath: nil,
            savedRecordingPath: recordingPath ?? (usesRecording ? fixture.recordingPath : nil), folderID: folderID) else { return }
        threadIDs[fixture.store.resolvedDatabaseURL, default: []].append(id)
        for index in 0..<27 {
            let fillerStart = SampleLibrary.base.addingTimeInterval(Double(-40 - index) * 86_400)
            guard let fillerID = try? fixture.store.insertMeeting(
                title: "Library meeting \(index + 1)", calendarEventID: nil, startTime: fillerStart,
                endTime: fillerStart.addingTimeInterval(1_500),
                rawTranscript: "", formattedNotes: "", micAudioPath: nil, systemAudioPath: nil,
                folderID: index < 11 ? folderID : nil) else { continue }
            threadIDs[fixture.store.resolvedDatabaseURL, default: []].append(fillerID)
        }
        attachDrawingPeople(fixture, meetingID: id)
        fixture.controller.syncAppState()
        fixture.open(meeting: id)
        preview(fixture)
    }

    /// Stands the shot window key, so its controls draw in their active look.
    private static func makeShotWindowActive(_ window: NSWindow) {
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
    }

    /// Opens the Ask column on the drawing meeting: its one meeting in draft scope,
    /// the drawn turn over it, and the given number of lines waiting in the note.
    private static func besideChat(_ fixture: Fixture, suggestions: Int) {
        guard let id = fixture.appState.selectedMeetingID else { return }
        fixture.chatPreviewChoices = [MeetingChatSourceChoice(
            id: id, title: "Zorvane quarterly planning",
            startDate: fixture.decemberDate(day: 10, hour: 9, minute: 53),
            folderID: fixture.folderID("Client projects"), meetingLengthSeconds: 1_504)]
        fixture.controller.meetingChatCoordinator.reload()
        fixture.controller.meetingChatCoordinator.startDraft(scope: .init(selection: .meetings([id])))
        fixture.chatBesideRenderOpen = true
        guard suggestions > 0 else { return }
        var turn = fixture.besidePreviewTurn(meetingID: id)
        if suggestions == 1 {
            fixture.saveBesidePendingSuggestion(
                meetingID: id,
                text: "Two partners lose their weekly file if we switch early.",
                kind: "Risk", timestamp: "06:52", seconds: 412)
            turn.suggestion = MeetingChatSuggestion(
                turnID: turn.id, meetingID: id,
                text: "Two partners lose their weekly file if we switch early.",
                kind: "Risk", timestamp: "06:52", sourceSeconds: 412, state: .pending)
        } else {
            fixture.saveBesidePendingSuggestion(
                meetingID: id,
                text: "Two partners lose their weekly file if we switch early.",
                kind: "Risk", timestamp: "06:52", seconds: 412)
            fixture.saveBesidePendingSuggestion(
                meetingID: id,
                text: "Sam will draft the release note on Friday.",
                kind: "Decision", timestamp: "00:48", seconds: 48)
            fixture.saveBesidePendingSuggestion(
                meetingID: id,
                text: "Jordan will test the dictionary import on a clean machine.",
                timestamp: "01:15", seconds: 75)
            turn.suggestion = MeetingChatSuggestion(
                turnID: turn.id, meetingID: id,
                text: "Two partners lose their weekly file if we switch early.",
                kind: "Risk", timestamp: "06:52", sourceSeconds: 412, state: .pending)
        }
        fixture.chatPreviewTurns = [turn]
    }

    private static func attachDrawingPeople(_ fixture: Fixture, meetingID: Int64) {
        let people: [(name: String, seconds: Double)] = [
            ("Avery Quinn", 680), ("Jordan Vale", 485), ("Sam Ortega", 339),
        ]
        for (index, person) in people.enumerated() {
            let identifier = "contact:board-" + person.name.lowercased().replacingOccurrences(of: " ", with: "-")
            let existing = try? fixture.store.searchMeetingPeople(query: person.name)
                .first { $0.displayName.localizedCaseInsensitiveCompare(person.name) == .orderedSame }
            let draft = MeetingParticipantDraft(participantIdentifier: identifier, displayName: person.name,
                                                personID: existing?.personID)
            try? fixture.store.attachMeetingParticipant(meetingID: meetingID, participant: draft)
            guard let resolved = try? fixture.store.searchMeetingPeople(query: person.name)
                    .first(where: { $0.displayName.localizedCaseInsensitiveCompare(person.name) == .orderedSame }),
                  let personID = resolved.personID else { continue }
            _ = try? fixture.store.insertSpeakerVoiceprints([
                SpeakerVoiceprint(
                    meetingID: meetingID, route: .system, speakerLabel: "Speaker \(index + 1)",
                    speakerKey: "system:\(index + 1)", personID: nil, confirmed: false,
                    embedding: [Float](repeating: 0.2 + Float(index) * 0.05, count: SpeakerVoiceprintModel.dimension),
                    modelKey: SpeakerVoiceprintModel.currentKey, speechSeconds: person.seconds,
                    sampleStart: 1, sampleEnd: 9)
            ])
            try? fixture.store.confirmSpeaker(meetingID: meetingID, route: .system,
                                              label: "Speaker \(index + 1)", personID: personID)
        }
    }

    private static let drawingTranscript = """
    [00:05] Speaker 1: Thanks for joining. The goal today is to agree on the beta date.
    [00:14] Speaker 2: Friday works if the export path stays as it is.
    [00:22] Speaker 1: Then the design partners get the build first.
    [00:31] Speaker 1: We keep the old path until the migration finishes.
    [00:48] Speaker 3: I will draft the release note and send it around.
    [01:02] Speaker 1: Great. Who checks the dictionary import on a clean install?
    [01:15] Speaker 2: I can take that one, I still have a clean machine from last week.
    [01:36] Speaker 3: Only that the partner list needs a final check.
    """

    /// The lines of the approved transcript drawings, with the later lines of the second
    /// speaker that only their chosen view shows.
    private static let drawingPlayerTranscript = """
    [00:05] Speaker 1: Thanks for joining. The goal today is to agree on the beta date.
    [00:14] Speaker 2: Friday works if the export path stays as it is.
    [00:22] Speaker 1: Then the design partners get the build first.
    [00:31] Speaker 1: We keep the old path until the migration finishes.
    [00:48] Speaker 3: I will draft the release note and send it around.
    [01:02] Speaker 1: Great. Who checks the dictionary import on a clean install?
    [01:15] Speaker 2: I can take that one, I still have a clean machine from last week.
    [01:29] Speaker 1: Perfect. Anything else before we close?
    [01:36] Speaker 3: Feedback goes into one list for two weeks, I keep it.
    [06:52] Speaker 2: It has to stay until the migration is through, otherwise two partners lose their weekly file.
    [07:20] Speaker 2: End of January. I would not promise anything earlier.
    [11:48] Speaker 2: The import takes two minutes on a clean machine.
    [12:04] Speaker 2: I ran it twice and both runs looked the same.
    [12:40] Speaker 2: Nothing else on the import from my side.
    [15:31] Speaker 2: The export screen can stay as it is for now.
    [16:10] Speaker 2: Two weeks of feedback sounds right to me.
    [19:28] Speaker 2: The design partners know the old path well.
    [20:05] Speaker 2: One list is easier to read than three threads.
    [22:41] Speaker 2: Friday still works for me.
    """

    private static let drawingTimedNotes = """
    ## Summary
    Friday works for the beta. [00:14](#t=14)

    ## Beta date
    Friday works if the export path stays the same. [00:14](#t=14) Design partners get the build first. [00:22](#t=22)

    ## Migration
    The old export path stays until migration ends. [00:31](#t=31) Jordan will test the dictionary import on a clean machine. [01:15](#t=75)

    ## Feedback
    Sam will collect feedback in one list for two weeks. [01:36](#t=96)

    ## Decisions
    1. Ship to design partners first. [00:22](#t=22)
    2. Keep the old export path during migration. [00:31](#t=31)

    ## Action items
    - [ ] Draft the release note @owner(sam-ortega) @due(2026-12-11) [00:48](#t=48)
    - [ ] Final check of the partner list @owner(avery-quinn)
    - [x] Check the dictionary import @owner(jordan-vale) [01:15](#t=75)
    """

    private static let drawingPlainNotes = """
    ## Summary
    Friday works for the beta.

    ## Beta date
    Friday works if the export path stays the same. Design partners get the build first.

    ## Migration
    The old export path stays until migration ends. Jordan will test the dictionary import on a clean machine.

    ## Feedback
    Sam will collect feedback in one list for two weeks.

    ## Decisions
    1. Ship to design partners first.
    2. Keep the old export path during migration.

    ## Action items
    - [ ] Draft the release note @owner(sam-ortega) @due(2026-12-11)
    - [ ] Final check of the partner list @owner(avery-quinn)
    - [x] Check the dictionary import @owner(jordan-vale)
    """

    private static func failed(_ fixture: Fixture) {
        guard let id = try? fixture.prepareBoardNotesMeeting(notes: "", transcript: "") else { return }
        try? fixture.store.updateMeetingStatus(id: id, status: .failed)
        try? fixture.store.updateMeetingManualNotes(id: id, manualNotes: "Partner feedback first, then the rollout date.\n")
        fixture.controller.syncAppState()
        preview(fixture)
    }

    private static func names(_ fixture: Fixture, dropped: Bool) {
        guard let id = fixture.appState.selectedMeetingID else { return }
        func person(_ name: String) -> String? {
            try? fixture.store.searchMeetingPeople(query: name).first { $0.displayName == name }?.personID
        }
        guard let suggested = person("Avery Quinn"), let lost = person("Riley Park") else { return }
        // The People rail lists the voices that have a print, so each speaker of the transcript needs one.
        let prints = [642.0, 418, 301, 187].enumerated().map { index, seconds in
            var embedding = [Float](repeating: 0, count: SpeakerVoiceprintModel.dimension)
            embedding[index] = 1
            let label = "Speaker \(index + 1)"
            return SpeakerVoiceprint(meetingID: id, route: .system, speakerLabel: label, speakerKey: "system:\(label)",
                                     personID: nil, confirmed: false, embedding: embedding,
                                     modelKey: SpeakerVoiceprintModel.currentKey, speechSeconds: seconds)
        }
        try? fixture.store.replaceSpeakerRows(
            meetingID: id,
            prints: prints,
            assignments: [SpeakerAssignment(meetingID: id, route: .system, speakerLabel: "Speaker 1", personID: suggested,
                                            source: .voice, state: .suggested)],
            rejections: [], droppedPersonIDs: dropped ? [lost] : []
        )
    }
}
