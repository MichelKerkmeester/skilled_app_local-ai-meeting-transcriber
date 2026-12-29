// ───────────────────────────────────────────────────────────────
// MODULE: Floating Recorder Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// The line and the card of a recording meeting. Every name and note here is invented.
import AppKit
import Foundation
import Testing
import TranscriberCore
@testable import TranscriberApp

@MainActor
@Suite("Floating recorder", .serialized)
struct FloatingRecorderTests {
    private typealias Layout = MeetingRecorderLayout
    private typealias Placement = MeetingRecorderPlacement

    private let visible = NSRect(x: 0, y: 0, width: 1440, height: 875)
    private let screenFrame = NSRect(x: 0, y: 0, width: 1440, height: 900)

    private struct Surface {
        let indicator: FloatingIndicatorController
        let store: ConfigStore
        let directory: URL
        var config: AppConfig

        @MainActor
        func close() {
            indicator.close()
            try? FileManager.default.removeItem(at: directory)
        }

        @MainActor var panel: MeetingRecorderPanel? {
            // A panel that was just taken down can still stand in the window list until the
            // turn ends, so only a visible one is the recorder.
            NSApp.windows.filter { $0.isVisible }.compactMap { $0 as? MeetingRecorderPanel }.first { window in
                (window.contentView?.subviews.first { $0 is HoverIndicatorView } as? HoverIndicatorView)?.owner === indicator
            }
        }
    }

    private func makeSurface(anchor: IndicatorAnchor = .bottomLeading, transcript: Bool = false,
                             pointer: @escaping () -> NSPoint = { NSPoint(x: -100_000, y: -100_000) },
                             configure: (inout AppConfig) -> Void = { _ in }) -> Surface {
        _ = NSApplication.shared
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let store = makeTestConfigStore(supportDirectory: directory)
        var config = AppConfig()
        config.indicatorAnchor = anchor
        config.showMeetingTranscriptOnIndicatorHover = transcript
        configure(&config)
        store.save(config)
        let indicator = FloatingIndicatorController(configStore: store, pointerLocation: pointer)
        indicator.meetingContext = { (7, "Halvik launch standup") }
        return Surface(indicator: indicator, store: store, directory: directory, config: config)
    }

    private func started(_ surface: Surface) {
        surface.indicator.powerProvider = { -24 }
        surface.indicator.setMeetingRecording(true, config: surface.config)
    }

    // MARK: Line

    @Test("The line stands as dot, time, sound, Pause and Stop at 416 by 48")
    func lineParts() throws {
        let surface = makeSurface()
        defer { surface.close() }
        started(surface)
        #expect(surface.indicator.showsMeetingRecorder)
        #expect(surface.indicator.currentFrame?.size == NSSize(width: 416, height: 48))
        let pause = try #require(Layout.frame(of: .pause, width: 416, expanded: false, upward: true, noteOpen: false))
        let stop = try #require(Layout.frame(of: .stop, width: 416, expanded: false, upward: true, noteOpen: false))
        #expect(pause == CGRect(x: 416 - 17 - 52 - 8 - 76, y: 10, width: 76, height: 28))
        #expect(stop == CGRect(x: 416 - 17 - 52, y: 10, width: 52, height: 28))
        for hidden: MeetingRecorderControl in [.open, .mark, .note] {
            #expect(Layout.frame(of: hidden, width: 416, expanded: false, upward: true, noteOpen: false) == nil)
        }
    }

    @Test("The time counts without pauses and gains hours when it needs them")
    func recordedClock() {
        let model = MeetingRecorderModel()
        let start = Date(timeIntervalSince1970: 1_000_000)
        var time = MeetingRecordedTime(startedAt: start)
        time.setPaused(true, at: start.addingTimeInterval(600))
        time.setPaused(false, at: start.addingTimeInterval(700))
        model.recordedTime = { time }
        #expect(model.clock(at: start.addingTimeInterval(1_369)) == "21:09")
        time.setPaused(true, at: start.addingTimeInterval(1_369))
        #expect(model.clock(at: start.addingTimeInterval(9_000)) == "21:09")
        time.setPaused(false, at: start.addingTimeInterval(1_369))
        #expect(model.clock(at: start.addingTimeInterval(36_100)) == "10:00:00")
    }

    // MARK: Pause and stop

    @Test("One press each pauses and stops through the calls of the menu bar")
    func pauseAndStop() {
        let surface = makeSurface()
        defer { surface.close() }
        var pauses = 0, stops = 0, discards = 0
        surface.indicator.onToggleMeetingPause = { pauses += 1 }
        surface.indicator.onStopMeeting = { stops += 1 }
        surface.indicator.onDiscardMeeting = { discards += 1 }
        started(surface)
        let model = surface.indicator.recorderModel
        model.perform(.pause)
        #expect(pauses == 1 && stops == 0 && discards == 0)
        surface.indicator.setMeetingRecordingPaused(true, config: surface.config)
        #expect(model.isPaused)
        model.perform(.stop)
        #expect(stops == 1 && discards == 0)
        surface.indicator.handleClick(atX: 50)
        #expect(stops == 1 && discards == 0)
    }

    @Test("The bars rest while paused and draw nothing in settled silence")
    func bars() {
        let view = MeetingRecorderWaveView(frame: NSRect(x: 0, y: 0, width: 168, height: 24))
        var power: Float = -20
        view.configure(power: { power }, isResting: false, reduceMotion: false, frozenLevels: nil)
        for _ in 0..<60 { view.tick() }
        #expect(view.barFrames.count == MeetingRecorderWaveView.barCount(width: 168))
        #expect(view.barFrames.contains { $0.height > 3 })
        power = -160
        for _ in 0..<120 { view.tick() }
        let settled = PerformanceCounters.value(.recorderBarDrawings, scope: view.counterScope)
        for _ in 0..<60 { view.tick() }
        #expect(PerformanceCounters.value(.recorderBarDrawings, scope: view.counterScope) == settled)
        power = -20
        view.tick()
        #expect(PerformanceCounters.value(.recorderBarDrawings, scope: view.counterScope) == settled + 1)
        view.configure(power: { power }, isResting: true, reduceMotion: false, frozenLevels: nil)
        #expect(view.barFrames.allSatisfy { $0.height == 3 })
        #expect(!view.isRunning)
    }

    @Test("With Reduce Motion the bars stand in place and follow the sound")
    func reduceMotion() {
        let view = MeetingRecorderWaveView(frame: NSRect(x: 0, y: 0, width: 168, height: 24))
        view.configure(power: { -20 }, isResting: false, reduceMotion: true, frozenLevels: nil)
        view.tick()
        let first = view.barFrames
        // Nothing travels: the two halves mirror each other at every step.
        #expect(abs(first[0].height - first[first.count - 1].height) < 0.001)
    }

    // MARK: Hover

    @Test("Hover opens the card, Pause and Stop keep their screen place, and leaving closes it",
          arguments: IndicatorAnchor.allCases.filter { $0 != .custom })
    func hoverKeepsTransport(anchor: IndicatorAnchor) throws {
        let line = Placement.lineFrame(anchor: anchor, savedCenter: nil, visibleFrame: visible,
                                       screenFrame: screenFrame, topInset: anchor == .notch ? 32 : 0)
        let upward = Placement.opensUpward(line: line, visibleFrame: visible)
        for noteOpen in [false, true] {
            let card = Placement.cardFrame(line: line, noteOpen: noteOpen, upward: upward)
            #expect(visible.contains(card), "\(anchor) \(card)")
            for control: MeetingRecorderControl in [.pause, .stop] {
                let onLine = try #require(Layout.frame(of: control, width: line.width, expanded: false,
                                                       upward: upward, noteOpen: false))
                let onCard = try #require(Layout.frame(of: control, width: card.width, expanded: true,
                                                       upward: upward, noteOpen: noteOpen))
                #expect(line.minX + onLine.minX == card.minX + onCard.minX)
                #expect(line.maxY - onLine.minY == card.maxY - onCard.minY, "\(anchor) \(control)")
            }
        }
    }

    @Test("The window grows to the card on hover and returns to the line after the exit delay")
    func hover() async throws {
        let surface = makeSurface()
        defer { surface.close() }
        started(surface)
        let line = try #require(surface.indicator.currentFrame)
        surface.indicator.setHovered(true)
        #expect(surface.indicator.recorderModel.isExpanded)
        #expect(surface.indicator.recorderModel.title == "Halvik launch standup")
        #expect(surface.indicator.currentFrame?.size == NSSize(width: 416, height: 148))
        surface.indicator.scheduleHoverExit()
        #expect(surface.indicator.recorderModel.isExpanded, "the card waits the exit delay")
        try await Task.sleep(for: .milliseconds(400))
        #expect(!surface.indicator.recorderModel.isExpanded)
        #expect(surface.indicator.currentFrame == line)
    }

    @Test("The live transcript opens under the card under the same setting as before")
    func transcriptUnderCard() throws {
        let surface = makeSurface(anchor: .topCenter, transcript: true)
        defer { surface.close() }
        started(surface)
        surface.indicator.setHovered(true)
        let pill = try #require(surface.panel?.contentView?.subviews.first { $0 is HoverIndicatorView })
        let root = try #require(pill.superview)
        let transcript = try #require(root.subviews.first { $0 !== pill })
        #expect(transcript.frame.maxY == pill.frame.minY)
        #expect(transcript.frame.width == pill.frame.width)
        surface.indicator.setHovered(false)
        #expect(transcript.superview == nil)
    }

    // MARK: Placement

    @Test("Each place keeps the whole line on screen, and the notch place stands under the menu bar")
    func places() {
        for anchor in IndicatorAnchor.allCases {
            let line = Placement.lineFrame(anchor: anchor, savedCenter: CGPoint(x: 1430, y: 4), visibleFrame: visible,
                                           screenFrame: screenFrame, topInset: anchor == .notch ? 32 : 0)
            #expect(visible.insetBy(dx: 8, dy: 8).contains(line), "\(anchor) \(line)")
        }
        let notch = Placement.lineFrame(anchor: .notch, savedCenter: nil, visibleFrame: visible,
                                        screenFrame: screenFrame, topInset: 32)
        #expect(notch.midX == screenFrame.midX)
        #expect(notch.maxY == screenFrame.maxY - 32 - Placement.notchGap)
        let dragged = Placement.lineFrame(anchor: .custom, savedCenter: CGPoint(x: 600, y: 400), visibleFrame: visible,
                                          screenFrame: screenFrame, topInset: 0)
        #expect(CGPoint(x: dragged.midX, y: dragged.midY) == CGPoint(x: 600, y: 400))
        let left = NSRect(x: -1920, y: 0, width: 1920, height: 1055)
        let other = Placement.lineFrame(anchor: .custom, savedCenter: CGPoint(x: -900, y: 500), visibleFrame: left,
                                        screenFrame: left, topInset: 0)
        #expect(CGPoint(x: other.midX, y: other.midY) == CGPoint(x: -900, y: 500))
    }

    @Test("A drag saves the middle of the line, closes the card and keeps the place after a restart")
    func drag() throws {
        let surface = makeSurface(anchor: .midTrailing)
        defer { surface.close() }
        var saved: CGPoint?
        surface.indicator.onPositionSaved = { saved = $0 }
        started(surface)
        surface.indicator.setHovered(true)
        surface.indicator.pointerInteractionBegan()
        _ = surface.indicator.pointerDragBegan()
        #expect(!surface.indicator.recorderModel.isExpanded)
        let panel = try #require(surface.panel)
        let screen = try #require(NSScreen.main?.visibleFrame)
        panel.setFrameOrigin(NSPoint(x: screen.minX + 100, y: screen.minY + 100))
        surface.indicator.savePosition()
        surface.indicator.pointerInteractionEnded()
        #expect(saved == CGPoint(x: screen.minX + 100 + 208, y: screen.minY + 124))

        var config = surface.config
        config.indicatorAnchor = .custom
        config.indicatorOrigin = CGPointCodable(x: try #require(saved).x, y: try #require(saved).y)
        let again = makeSurface(anchor: .custom) { $0 = config }
        defer { again.close() }
        started(again)
        #expect(again.indicator.currentFrame?.origin == NSPoint(x: screen.minX + 100, y: screen.minY + 100))
    }

    @Test("The notch style is Line by default, is stored, and Wings brings the island back")
    func notchStyle() throws {
        #expect(AppConfig().notchMeetingStyle == .line)
        var config = AppConfig()
        config.notchMeetingStyle = .wings
        let data = try JSONEncoder().encode(config)
        #expect(try JSONDecoder().decode(AppConfig.self, from: data).notchMeetingStyle == .wings)

        for style in NotchMeetingStyle.allCases {
            let surface = makeSurface(anchor: .notch) { $0.notchMeetingStyle = style }
            defer { surface.close() }
            started(surface)
            #expect(surface.indicator.showsMeetingRecorder == (style == .line))
        }
    }

    @Test("A screen narrower than the line shrinks the sound and keeps the dot, time, Pause and Stop")
    func narrowScreen() throws {
        let narrow = NSRect(x: 0, y: 0, width: 320, height: 640)
        let line = Placement.lineFrame(anchor: .topCenter, savedCenter: nil, visibleFrame: narrow,
                                       screenFrame: narrow, topInset: 0)
        #expect(line.width == 304)
        #expect(narrow.contains(line))
        let pause = try #require(Layout.frame(of: .pause, width: line.width, expanded: false, upward: true,
                                              noteOpen: false))
        // The dot, the time and their insets end before Pause begins.
        #expect(pause.minX >= Layout.padding + Layout.dotSide + Layout.gap + Layout.timeWidth + Layout.partGap)
    }

    // MARK: Dictation, notices, starting and leaving

    @Test("Dictation brings the small form with Finish and Cancel, and the line returns after it")
    func dictationOverlap() {
        let surface = makeSurface()
        defer { surface.close() }
        var finished = 0, cancelled = 0
        surface.indicator.onStopToggleDictation = { finished += 1 }
        surface.indicator.onCancelDictation = { cancelled += 1 }
        started(surface)
        surface.indicator.setHovered(true)
        surface.indicator.setDictationState(.recording, config: surface.config)
        #expect(!surface.indicator.showsMeetingRecorder)
        #expect(surface.panel == nil)
        let buttons = NSApp.windows.filter { $0.isVisible }.flatMap { $0.contentView?.subviews ?? [] }
            .compactMap { $0 as? HoverIndicatorView }.first { $0.owner === surface.indicator }?
            .subviews.compactMap { $0 as? NSButton }.filter { !$0.isHidden } ?? []
        #expect(Set(buttons.compactMap { $0.accessibilityLabel() })
            == [FloatingCopy.Shared.cancelDictation, FloatingCopy.Shared.finishDictation])
        // performClick runs an event loop of its own, whose late stop would end the run loop of the test process.
        for button in buttons { #expect(button.sendAction(button.action, to: button.target)) }
        #expect(finished == 1 && cancelled == 1)
        surface.indicator.setDictationState(.idle, config: surface.config)
        #expect(surface.indicator.showsMeetingRecorder)
        #expect(!surface.indicator.recorderModel.isExpanded)
    }

    @Test("A notice stands on the line without resizing it")
    func notice() {
        let surface = makeSurface()
        defer { surface.close() }
        started(surface)
        let line = surface.indicator.currentFrame
        surface.indicator.showWarning("Dictation wasn't pasted. Find it in Dictations.", duration: 60)
        #expect(surface.indicator.recorderModel.notice == "Dictation wasn't pasted. Find it in Dictations.")
        #expect(surface.indicator.currentFrame == line)
        surface.indicator.hideLoading()
        #expect(surface.indicator.recorderModel.notice == nil)
        #expect(surface.indicator.currentFrame == line)
    }

    @Test("A warning about lost sound stands on the line until it clears, and a passing notice goes first")
    func lostSound() throws {
        let surface = makeSurface()
        defer { surface.close() }
        started(surface)
        let line = surface.indicator.currentFrame
        var notices = MeetingCaptureNotices()
        notices.raise(.callAudioLost)
        let audio = ActiveMeetingAudioWarning(meetingID: 7, message: try #require(notices.message(microphone: nil)),
                                              short: notices.shortMessage(microphone: (nil, nil)))
        let warning = MeetingRecorderWarning.current(audio: audio, status: MeetingCaptureStatus(), isPaused: false)
        surface.indicator.setMeetingWarning(warning, config: surface.config)
        let model = surface.indicator.recorderModel
        #expect(model.notice == "Call audio is lost")
        #expect(model.noticeDetail == MeetingCaptureNotice.callAudioLost.message)
        #expect(surface.indicator.currentFrame == line)
        surface.indicator.showWarning("Dictation wasn't pasted. Find it in Dictations.", duration: 60)
        #expect(model.notice == "Dictation wasn't pasted. Find it in Dictations.")
        #expect(model.noticeDetail == nil)
        surface.indicator.hideLoading()
        #expect(model.notice == "Call audio is lost")
        for control: MeetingRecorderControl in [.pause, .stop, .mark, .note] { #expect(model.isEnabled(control)) }
        notices.clear(.callAudioLost)
        #expect(notices.shortMessage(microphone: (nil, nil)) == nil)
        surface.indicator.setMeetingWarning(nil, config: surface.config)
        #expect(model.notice == nil && model.noticeDetail == nil)
    }

    @Test("A call side that macOS refused or that gives no sound warns outside the window too")
    func callSideNeverArrived() {
        func warning(_ state: MeetingSystemAudioState) -> MeetingRecorderWarning? {
            MeetingRecorderWarning.current(audio: nil, status: MeetingCaptureStatus(systemAudio: state), isPaused: false)
        }
        #expect(warning(.unavailable)?.short == "Call audio not recorded")
        #expect(warning(.silent)?.short == "No call audio heard")
        #expect(warning(.silent)?.full.hasPrefix("No system audio heard yet. ") == true)
        for state: MeetingSystemAudioState in [.notUsed, .starting, .joined] { #expect(warning(state) == nil) }
    }

    @Test("The microphone's short line goes with its full words")
    func microphoneWarningWords() {
        var notices = MeetingCaptureNotices()
        notices.raise(.lowDiskSpace)
        let state = MeetingMicHealthState.micAllZeroWhileSystemActive
        #expect(notices.shortMessage(microphone: (state.userMessage, state.shortMessage)) == "Microphone is silent")
        #expect(notices.shortMessage(microphone: (nil, nil)) == "Disk almost full")
    }

    @Test("A note left open over a dictation takes typing again and keeps its draft")
    func noteAfterDictation() throws {
        let surface = makeSurface()
        defer { surface.close() }
        started(surface)
        surface.indicator.setHovered(true)
        let model = surface.indicator.recorderModel
        model.perform(.note)
        model.draft = "Ask Jordan about the"
        surface.indicator.setDictationState(.recording, config: surface.config)
        #expect(surface.panel == nil)
        surface.indicator.setDictationState(.idle, config: surface.config)
        let panel = try #require(surface.panel)
        #expect(panel.canBecomeKey)
        #expect(!panel.isKeyWindow)
        #expect(model.isNoteOpen && model.draft == "Ask Jordan about the")
    }

    @Test("A line dragged to a screen edge keeps its place through a notice, and a drag moves that place")
    func draggedPlaceAfterANotice() throws {
        let screen = try #require(NSScreen.main?.visibleFrame)
        let surface = makeSurface(anchor: .custom) {
            $0.indicatorOrigin = CGPointCodable(x: screen.maxX - 40, y: screen.midY)
        }
        defer { surface.close() }
        started(surface)
        let edge = try #require(surface.indicator.currentFrame)
        #expect(edge.size == NSSize(width: 416, height: 48) && edge.maxX <= screen.maxX && edge.midX > screen.midX)
        func notice(keeps place: NSRect) {
            surface.indicator.showWarning("Dictation wasn't pasted. Find it in Dictations.", duration: 60)
            #expect(surface.indicator.recorderModel.notice != nil && surface.indicator.currentFrame == place)
            surface.indicator.hideLoading()
            #expect(surface.indicator.recorderModel.notice == nil && surface.indicator.currentFrame == place)
        }
        for _ in 0..<2 { notice(keeps: edge) }
        surface.indicator.pointerInteractionBegan()
        _ = surface.indicator.pointerDragBegan()
        try #require(surface.panel).setFrameOrigin(NSPoint(x: screen.minX + 100, y: edge.minY))
        surface.indicator.savePosition()
        surface.indicator.pointerInteractionEnded()
        let dropped = try #require(surface.indicator.currentFrame)
        #expect(dropped.minX == screen.minX + 100)
        notice(keeps: dropped)
    }

    @Test("While a meeting starts the line says so, without bars or live controls")
    func starting() {
        let surface = makeSurface()
        defer { surface.close() }
        var stops = 0
        surface.indicator.onStopMeeting = { stops += 1 }
        surface.indicator.meetingStartupPending = true
        surface.indicator.setState(.preparing, config: surface.config)
        let model = surface.indicator.recorderModel
        #expect(surface.indicator.showsMeetingRecorder && model.isStarting)
        #expect(!model.isEnabled(.stop) && !model.isEnabled(.pause))
        model.perform(.stop)
        #expect(stops == 0)
        #expect(surface.indicator.recorderMenuSections().isEmpty)
        surface.indicator.meetingStartupPending = false
        started(surface)
        #expect(!model.isStarting)
    }

    @Test("A long title stays on one line at the same width")
    func longTitle() {
        let surface = makeSurface()
        defer { surface.close() }
        surface.indicator.meetingContext = { (7, String(repeating: "Halvik northern region launch review ", count: 8)) }
        started(surface)
        surface.indicator.setHovered(true)
        #expect(surface.indicator.currentFrame?.size == NSSize(width: 416, height: 148))
    }

    // MARK: Focus, keys and words

    @Test("The window takes no keyboard until the note field is open and never activates the app")
    func focus() throws {
        let surface = makeSurface()
        defer { surface.close() }
        started(surface)
        let panel = try #require(surface.panel)
        #expect(panel.styleMask.contains(.nonactivatingPanel))
        #expect(!panel.canBecomeKey && !panel.isKeyWindow)
        surface.indicator.setHovered(true)
        #expect(!panel.canBecomeKey)
        surface.indicator.recorderModel.perform(.note)
        #expect(panel.canBecomeKey)
        surface.indicator.recorderModel.closeNote()
        #expect(!panel.canBecomeKey)
    }

    @Test("A press beside the buttons opens the app and a press on a button does not")
    func pressOnLine() throws {
        let surface = makeSurface()
        defer { surface.close() }
        var opened = 0
        surface.indicator.onOpenHome = { opened += 1 }
        started(surface)
        let pill = try #require(surface.panel?.contentView?.subviews.first as? HoverIndicatorView)
        #expect(surface.indicator.recorderControlContains(NSPoint(x: 300, y: 24), in: pill))
        #expect(!surface.indicator.recorderControlContains(NSPoint(x: 120, y: 24), in: pill))
        surface.indicator.handleClick()
        #expect(opened == 1)
    }

    @Test("Tab walks Open, Mark, Note, Pause and Stop, Return acts and Escape closes")
    func keyboard() {
        let model = MeetingRecorderModel()
        var opened = 0, paused = 0, closed = 0
        model.meetingID = { 7 }
        model.onOpen = { opened += 1 }
        model.onPause = { paused += 1 }
        model.onClose = { closed += 1 }
        var walked: [MeetingRecorderControl?] = []
        for _ in 0..<6 {
            _ = model.handle(.tab)
            walked.append(model.focus)
        }
        #expect(walked == [.open, .hide, .mark, .note, .pause, .stop])
        _ = model.handle(.tab)
        #expect(model.focus == .open)
        _ = model.handle(.activate)
        #expect(opened == 1)
        _ = model.handle(.backTab)
        _ = model.handle(.backTab)
        #expect(model.focus == .pause)
        _ = model.handle(.activate)
        #expect(paused == 1)
        _ = model.handle(.escape)
        #expect(closed == 1 && model.focus == nil)
        model.openNote()
        _ = model.handle(.escape)
        #expect(!model.isNoteOpen && closed == 1)
    }

    @Test("Each control and state has a spoken name")
    func spokenNames() {
        #expect(LiveTranscriptCopy.Recorder.spokenLine(time: "21:09")
            == "\(LiveTranscriptCopy.Recorder.lineLabel), 21:09")
        #expect(LiveTranscriptCopy.Recorder.spokenLine(time: "") == LiveTranscriptCopy.Recorder.lineLabel)
    }

    // MARK: Zoom

    @Test("The recorder keeps its size at every zoom step")
    func zoom() {
        let before = TranscriberTheme.zoom.step
        defer { TranscriberTheme.zoom.set(before) }
        for step in [TranscriberZoomStep.percent67, .percent100, .percent200] {
            TranscriberTheme.zoom.set(step)
            let surface = makeSurface()
            defer { surface.close() }
            started(surface)
            #expect(surface.indicator.currentFrame?.size == NSSize(width: 416, height: 48))
            surface.indicator.setHovered(true)
            #expect(surface.indicator.currentFrame?.size == NSSize(width: 416, height: 148))
        }
    }

    // MARK: Line middle, heading gap, plates and panel release

    private func sourceFile(_ name: String) throws -> String {
        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("sources/native-app/\(name)")
        return try String(contentsOf: file, encoding: .utf8)
    }

    @Test("The row stands in the middle of the line plate while the card stands on its edge")
    func lineRowCentred() throws {
        for control: MeetingRecorderControl in [.pause, .stop] {
            let frame = try #require(Layout.frame(of: control, width: 416, expanded: false, upward: true,
                                                  noteOpen: false))
            #expect(frame.midY == Layout.lineHeight / 2)
        }
        let downward = try #require(Layout.frame(of: .pause, width: 416, expanded: false, upward: false,
                                                 noteOpen: false))
        #expect(downward.midY == Layout.lineHeight / 2)
        #expect(try sourceFile("meeting-recorder-view.swift")
            .contains("model.isExpanded ? (model.opensUpward ? .bottom : .top) : .center"))
    }

    @Test("The state line stands under the title at the drawn gap and the card keeps its height")
    func headingGap() throws {
        #expect(Layout.headingGap == 5)
        #expect(Layout.headingHeight == 38)
        #expect(Layout.cardHeight == 148)
        #expect(try sourceFile("meeting-recorder-view.swift")
            .contains("VStack(alignment: .leading, spacing: Layout.headingGap)"))
    }

    @Test("Pause and Open draw an outline with no filled plate, and Pause keeps the recording bar glyph")
    func outlineButtons() throws {
        let source = try sourceFile("meeting-recorder-view.swift")
        #expect(source.contains("button(.pause, width: Layout.pauseWidth, kind: .quiet, bordered: true"))
        #expect(source.contains("button(.open, width: Layout.openWidth, kind: .quiet, bordered: true"))
        #expect(source.contains("icon: model.isPaused ? .play : .pause, weight: .state"))
        #expect(!source.contains("kind: .secondary"))
    }

    @Test("Mark and Note keep the glyphs the app uses for them")
    func keptGlyphs() throws {
        let source = try sourceFile("meeting-recorder-view.swift")
        #expect(source.contains("model.isMarked ? .check : .bookmarkSimple"))
        #expect(source.contains("label(LiveTranscriptCopy.Recorder.note, icon: .pencilSimple)"))
    }

    @Test("A panel that makes room for the other leaves the screen, and its close does not release it")
    func retiredPanels() throws {
        let surface = makeSurface()
        defer { surface.close() }
        func shown() -> NSWindow? {
            NSApp.windows.first { window in
                window.isVisible && (window.contentView?.subviews ?? [])
                    .contains { ($0 as? HoverIndicatorView)?.owner === surface.indicator }
            }
        }
        started(surface)
        let line = try #require(shown())
        #expect(line is MeetingRecorderPanel)
        surface.indicator.setDictationState(.recording, config: surface.config)
        let capsule = try #require(shown())
        #expect(capsule !== line && !(capsule is MeetingRecorderPanel))
        surface.indicator.setDictationState(.idle, config: surface.config)
        let again = try #require(shown())
        #expect(again is MeetingRecorderPanel && again !== line)
        #expect(!line.isVisible && !capsule.isVisible)
        // The controller owns each panel. A panel that its own close released as well would be let go
        // twice, which ends the app when the turn is over.
        for panel in [line, capsule, again] { #expect(!panel.isReleasedWhenClosed) }
    }

    // MARK: Menu and discard

    @Test("Discard stands in the recorder's menu and on Option-click, with the recording modes while the transcript is off")
    func menu() {
        let surface = makeSurface(transcript: false)
        defer { surface.close() }
        var discards = 0
        var modes: [MeetingCaptureMode] = []
        surface.indicator.onDiscardMeeting = { discards += 1 }
        surface.indicator.onSetMeetingCaptureMode = { modes.append($0) }
        started(surface)
        surface.indicator.setMeetingCaptureMode(.init(mode: .call))
        let sections = surface.indicator.recorderMenuSections()
        #expect(sections.map(\.id) == ["recorder.capture", "recorder.window", "recorder.discard"])
        sections[0].actions.forEach { $0.perform() }
        #expect(modes == [.inPerson])
        sections.last?.actions.first?.perform()
        surface.indicator.handleOptionClick()
        #expect(discards == 2)
    }

    @Test("A right-click and an Option-click on Pause open the menu and discard, without pausing")
    func menuClicksOnButtons() throws {
        let surface = makeSurface(pointer: { NSPoint(x: 400, y: 400) })
        defer { surface.close() }
        var pauses = 0, discards = 0
        surface.indicator.onToggleMeetingPause = { pauses += 1 }
        surface.indicator.onDiscardMeeting = { discards += 1 }
        started(surface)
        let window = try #require(surface.panel)
        let pause = try #require(Layout.frame(of: .pause, width: 416, expanded: false, upward: true, noteOpen: false))
        let point = NSPoint(x: pause.midX, y: (window.contentView?.bounds.height ?? 48) - pause.midY)
        func mouse(_ type: NSEvent.EventType, _ flags: NSEvent.ModifierFlags) throws -> NSEvent {
            try #require(NSEvent.mouseEvent(with: type, location: point, modifierFlags: flags,
                                            timestamp: 0, windowNumber: window.windowNumber, context: nil,
                                            eventNumber: 1, clickCount: 1, pressure: 1))
        }
        window.sendEvent(try mouse(.rightMouseDown, []))
        #expect(NSApp.windows.contains { $0 is TranscriberMenuPanelWindow })
        window.sendEvent(try mouse(.rightMouseUp, []))
        TranscriberMenuPanelHost.shared.close(notify: false)
        #expect(pauses == 0 && discards == 0)
        window.sendEvent(try mouse(.leftMouseUp, .option))
        #expect(pauses == 0 && discards == 1)
    }

    // MARK: Hidden window

    private final class Pointer {
        var point = NSPoint(x: -100_000, y: -100_000)
    }

    private func hidden(anchor: IndicatorAnchor = .bottomLeading, transcript: Bool = false,
                        pointer: Pointer = Pointer()) -> Surface {
        makeSurface(anchor: anchor, transcript: transcript, pointer: { pointer.point }) {
            $0.meetingWindowStyle = .dot
        }
    }

    private func middle(of surface: Surface) -> NSPoint {
        let frame = surface.indicator.currentFrame ?? .zero
        return NSPoint(x: frame.midX, y: frame.midY)
    }

    private var dot: NSSize { NSSize(width: 28, height: 28) }

    @Test("Hiding lasts for this meeting and the next one starts from the setting")
    func hidingLastsOneMeeting() {
        let surface = makeSurface()
        defer { surface.close() }
        started(surface)
        surface.indicator.recorderModel.perform(.hide)
        #expect(surface.indicator.isRecorderHidden)
        #expect(surface.indicator.recorderModel.form == .dot)
        #expect(surface.indicator.currentFrame?.size == dot)
        surface.indicator.setMeetingRecording(false, config: surface.config)
        started(surface)
        #expect(surface.indicator.recorderModel.form == .line)
        #expect(surface.indicator.currentFrame?.size == NSSize(width: 416, height: 48))

        let small = hidden()
        defer { small.close() }
        started(small)
        #expect(small.indicator.recorderModel.form == .dot)
        small.indicator.setRecorderHidden(false)
        #expect(small.indicator.recorderModel.form == .line)
        small.indicator.setMeetingRecording(false, config: small.config)
        started(small)
        #expect(small.indicator.recorderModel.form == .dot)
    }

    @Test("Changing the setting during a meeting acts at once, over the choice made for it")
    func settingActsAtOnce() {
        let surface = makeSurface()
        defer { surface.close() }
        started(surface)
        var config = surface.config
        config.meetingWindowStyle = .dot
        surface.indicator.ensureVisible(config: config)
        #expect(surface.indicator.currentFrame?.size == dot)
        surface.indicator.setRecorderHidden(false)
        config.meetingWindowStyle = .dot
        surface.indicator.ensureVisible(config: config)
        #expect(surface.indicator.recorderModel.form == .line, "the same setting leaves the choice")
        config.meetingWindowStyle = .window
        surface.indicator.ensureVisible(config: config)
        config.meetingWindowStyle = .dot
        surface.indicator.ensureVisible(config: config)
        #expect(surface.indicator.recorderModel.form == .dot)
    }

    @Test("A click on the dot opens the card at once, and Pause and Stop act from there")
    func pauseAndStopFromTheDot() throws {
        let surface = hidden()
        defer { surface.close() }
        var pauses = 0, stops = 0, opened = 0
        surface.indicator.onToggleMeetingPause = { pauses += 1 }
        surface.indicator.onStopMeeting = { stops += 1 }
        surface.indicator.onOpenHome = { opened += 1 }
        started(surface)
        surface.indicator.handleClick()
        #expect(surface.indicator.recorderModel.form == .card && opened == 0)
        surface.indicator.recorderModel.perform(.pause)
        surface.indicator.setMeetingRecordingPaused(true, config: surface.config)
        #expect(surface.indicator.recorderModel.isPaused && surface.indicator.recorderModel.isHidden)
        surface.indicator.recorderModel.perform(.stop)
        #expect(pauses == 1 && stops == 1)
    }

    @Test("The dot opens after a short stay, ignores a passing pointer and returns to the dot on leaving")
    func hoverOnTheDot() async throws {
        let pointer = Pointer()
        let surface = hidden(pointer: pointer)
        defer { surface.close() }
        started(surface)
        let place = try #require(surface.indicator.currentFrame)
        pointer.point = middle(of: surface)
        surface.indicator.setHovered(true)
        #expect(surface.indicator.recorderModel.form == .dot)
        surface.indicator.scheduleHoverExit()
        pointer.point = NSPoint(x: -100_000, y: -100_000)
        try await Task.sleep(for: .milliseconds(400))
        #expect(surface.indicator.recorderModel.form == .dot, "a passing pointer opens nothing")

        pointer.point = middle(of: surface)
        surface.indicator.setHovered(true)
        try await Task.sleep(for: .milliseconds(400))
        #expect(surface.indicator.recorderModel.form == .card)
        #expect(surface.indicator.currentFrame?.contains(NSPoint(x: place.midX, y: place.midY)) == true)
        pointer.point = NSPoint(x: -100_000, y: -100_000)
        surface.indicator.scheduleHoverExit()
        try await Task.sleep(for: .milliseconds(400))
        #expect(surface.indicator.recorderModel.form == .dot)
        #expect(surface.indicator.currentFrame == place)
    }

    @Test("The window round the dot is the dot, and its corners let a click through")
    func clicksBesideTheDot() throws {
        let surface = hidden()
        defer { surface.close() }
        started(surface)
        let pill = try #require(surface.panel?.contentView?.subviews.first as? HoverIndicatorView)
        #expect(surface.panel?.frame.size == dot)
        #expect(pill.hitTest(NSPoint(x: 14, y: 14)) != nil)
        for corner in [NSPoint(x: 1, y: 1), NSPoint(x: 27, y: 1), NSPoint(x: 1, y: 27), NSPoint(x: 27, y: 27)] {
            #expect(pill.hitTest(corner) == nil, "\(corner)")
        }
        #expect(surface.indicator.recorderCursor(at: NSPoint(x: 14, y: 14), in: pill) == .pointingHand)
        #expect(surface.indicator.recorderCursor(at: NSPoint(x: 1, y: 1), in: pill) == .arrow)
        let panel = try #require(surface.panel)
        #expect(!panel.canBecomeKey && !panel.isKeyWindow)
    }

    @Test("The card of a hidden window keeps it shown, and leaving then brings the line")
    func keepShown() {
        let surface = hidden()
        defer { surface.close() }
        started(surface)
        surface.indicator.handleClick()
        let model = surface.indicator.recorderModel
        #expect(model.isHidden)
        model.perform(.hide)
        #expect(!surface.indicator.isRecorderHidden && model.form == .card)
        surface.indicator.setHovered(false)
        #expect(model.form == .line)
    }

    @Test("Lost sound, a full disk, a silent microphone and a notice open the card, and the dot returns")
    func warningsShowWhileHidden() throws {
        var notices = MeetingCaptureNotices()
        let surface = hidden()
        defer { surface.close() }
        started(surface)
        let model = surface.indicator.recorderModel
        let silent = MeetingMicHealthState.micAllZeroWhileSystemActive
        for (notice, microphone) in [(MeetingCaptureNotice.callAudioLost, nil), (.lowDiskSpace, nil),
                                     (.recordingFull, nil), (nil, silent)] as [(MeetingCaptureNotice?, MeetingMicHealthState?)] {
            notices = MeetingCaptureNotices()
            if let notice { notices.raise(notice) }
            let words = (microphone?.userMessage, microphone?.shortMessage)
            let audio = ActiveMeetingAudioWarning(meetingID: 7, message: try #require(notices.message(microphone: words.0)),
                                                  short: notices.shortMessage(microphone: words))
            surface.indicator.setMeetingWarning(
                MeetingRecorderWarning.current(audio: audio, status: MeetingCaptureStatus(), isPaused: false),
                config: surface.config)
            #expect(model.form == .card && model.notice != nil, "\(String(describing: notice))")
            surface.indicator.setMeetingWarning(nil, config: surface.config)
            #expect(model.form == .dot)
        }
        surface.indicator.showWarning("Dictation wasn't pasted. Find it in Dictations.", duration: 60)
        #expect(model.form == .card)
        surface.indicator.hideLoading()
        #expect(model.form == .dot)
        surface.indicator.setMeetingWarning(MeetingRecorderWarning(short: "Call audio is lost", full: "Lost"),
                                            config: surface.config)
        surface.indicator.setHovered(false)
        #expect(model.form == .dot, "a warning the pointer has left lets the card go")
    }

    @Test("The transcript of a hidden window opens only by its button")
    func hiddenTranscript() throws {
        let surface = hidden(anchor: .topCenter, transcript: true)
        defer { surface.close() }
        started(surface)
        surface.indicator.handleClick()
        let pill = try #require(surface.panel?.contentView?.subviews.first { $0 is HoverIndicatorView })
        let root = try #require(pill.superview)
        let model = surface.indicator.recorderModel
        #expect(root.subviews.count == 1 && model.offersTranscript)
        model.perform(.transcript)
        #expect(root.subviews.count == 2 && !model.offersTranscript)
        surface.indicator.setHovered(false)
        surface.indicator.handleClick()
        #expect(root.subviews.count == 1 && model.offersTranscript)
    }

    @Test("A transcript that was open before hiding comes back only through the button")
    func transcriptAfterHiding() throws {
        let surface = makeSurface(anchor: .topCenter, transcript: true)
        defer { surface.close() }
        started(surface)
        surface.indicator.setHovered(true)
        let root = try #require(surface.panel?.contentView)
        #expect(root.subviews.count == 2)
        surface.indicator.recorderModel.perform(.hide)
        surface.indicator.handleClick()
        #expect(root.subviews.count == 1)
    }

    @Test("Each place keeps the dot under the card it opens, and the notch dot stands in the middle")
    func dotPlaces() {
        for anchor in IndicatorAnchor.allCases {
            let inset: CGFloat = anchor == .notch ? 32 : 0
            let saved = CGPoint(x: 1430, y: 4)
            let dot = Placement.dotFrame(anchor: anchor, savedCenter: saved, visibleFrame: visible,
                                         screenFrame: screenFrame, topInset: inset)
            let line = Placement.lineFrame(anchor: anchor, savedCenter: saved, visibleFrame: visible,
                                           screenFrame: screenFrame, topInset: inset)
            let card = Placement.cardFrame(line: line, noteOpen: false,
                                           upward: Placement.opensUpward(line: line, visibleFrame: visible))
            #expect(visible.contains(dot), "\(anchor) \(dot)")
            #expect(card.contains(dot), "\(anchor) \(dot) \(card)")
        }
        let notch = Placement.dotFrame(anchor: .notch, savedCenter: nil, visibleFrame: visible,
                                       screenFrame: screenFrame, topInset: 32)
        #expect(notch.midX == screenFrame.midX && notch.maxY == screenFrame.maxY - 32 - Placement.notchGap)
        let dragged = Placement.dotFrame(anchor: .custom, savedCenter: CGPoint(x: 600, y: 400), visibleFrame: visible,
                                         screenFrame: screenFrame, topInset: 0)
        #expect(CGPoint(x: dragged.midX, y: dragged.midY) == CGPoint(x: 600, y: 400))
    }

    @Test("A dragged dot saves its own middle as the window's place")
    func draggedDot() throws {
        let screen = try #require(NSScreen.main?.visibleFrame)
        let surface = hidden()
        defer { surface.close() }
        var saved: CGPoint?
        surface.indicator.onPositionSaved = { saved = $0 }
        started(surface)
        surface.indicator.pointerInteractionBegan()
        _ = surface.indicator.pointerDragBegan()
        try #require(surface.panel).setFrameOrigin(NSPoint(x: screen.minX + 300, y: screen.minY + 200))
        surface.indicator.savePosition()
        surface.indicator.pointerInteractionEnded()
        #expect(saved == CGPoint(x: screen.minX + 314, y: screen.minY + 214))
        #expect(surface.indicator.recorderModel.form == .dot)
    }

    @Test("Hiding takes the notch wings away and the dot stands under the camera, showing brings them back")
    func wingsHidden() {
        let surface = makeSurface(anchor: .notch) { $0.notchMeetingStyle = .wings }
        defer { surface.close() }
        started(surface)
        #expect(!surface.indicator.showsMeetingRecorder)
        surface.indicator.setRecorderHidden(true)
        #expect(surface.indicator.showsMeetingRecorder && surface.indicator.recorderModel.form == .dot)
        surface.indicator.setRecorderHidden(false)
        #expect(!surface.indicator.showsMeetingRecorder)
    }

    @Test("A starting meeting can be hidden, and a warning during a dictation opens the card after it")
    func hiddenBeforeAndUnderOtherWork() {
        let starting = makeSurface()
        defer { starting.close() }
        starting.indicator.meetingStartupPending = true
        starting.indicator.setState(.preparing, config: starting.config)
        starting.indicator.recorderModel.perform(.hide)
        #expect(starting.indicator.recorderModel.form == .dot)
        starting.indicator.meetingStartupPending = false
        started(starting)
        #expect(starting.indicator.recorderModel.form == .dot)

        let surface = hidden()
        defer { surface.close() }
        started(surface)
        surface.indicator.setDictationState(.recording, config: surface.config)
        surface.indicator.setMeetingWarning(MeetingRecorderWarning(short: "Call audio is lost", full: "Lost"),
                                            config: surface.config)
        surface.indicator.setDictationState(.idle, config: surface.config)
        #expect(surface.indicator.recorderModel.form == .card)
    }

    @Test("The menus offer Hide or Show while a meeting records, and tell the pages")
    func menuRows() throws {
        let surface = makeSurface()
        defer { surface.close() }
        var told: [Bool] = []
        surface.indicator.onRecorderHiddenChanged = { told.append($0) }
        started(surface)
        func window() -> TranscriberAction? {
            surface.indicator.recorderMenuSections().first { $0.id == "recorder.window" }?.actions.first
        }
        #expect(window()?.title == "Hide recording window")
        window()?.perform()
        #expect(window()?.title == "Show recording window")
        window()?.perform()
        #expect(told == [true, false])
        let rows = StatusBarRecordingRow.rows(isRecording: true, isPaused: false, isCallEndCountdownActive: false,
                                              screen: .idle(preparing: false), canDiscardProcessing: false,
                                              isWindowHidden: true)
        #expect(rows.contains(.showWindow) && !rows.contains(.hideWindow))
        #expect(StatusBarRecordingRow.hideWindow.title == "Hide recording window")
        #expect(MeetingsMeetingActionLayout.sections(isLive: true, hasCaptureMode: false, canDiscardProcessing: false,
                                                     canHideWindow: true)[1].actionIDs.contains("recording-window"))
    }

    @Test("The setting is stored as meeting_window_style and stands in the command line's table")
    func storedSetting() throws {
        #expect(AppConfig().meetingWindowStyle == .window)
        var config = AppConfig()
        config.meetingWindowStyle = .dot
        let data = try JSONEncoder().encode(config)
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(object["meeting_window_style"] as? String == "dot")
        #expect(try JSONDecoder().decode(AppConfig.self, from: data).meetingWindowStyle == .dot)
        let entry = try #require(SettingsCatalog.entry(id: "during_meeting"))
        #expect(entry.configKey == "meeting_window_style")
        #expect(entry.choices.map(\.label) == ["Show window", "Small dot"])
    }

    // MARK: Mark and Note

    @Test("Mark stores a line, Note stores one line of text and an empty field adds nothing")
    func markAndNote() {
        let model = MeetingRecorderModel()
        var added: [String?] = []
        var accepts = true
        model.meetingID = { 7 }
        model.addNote = { _, text, _ in
            if accepts { added.append(text) }
            return accepts
        }
        model.perform(.mark)
        model.perform(.note)
        model.submitNote()
        #expect(added == [nil] && !model.isNoteOpen)
        model.perform(.note)
        model.draft = "Ask Jordan about the pilot\nbefore Friday"
        accepts = false
        model.submitNote()
        #expect(model.noteFailed && model.isNoteOpen && !model.draft.isEmpty)
        accepts = true
        model.submitNote()
        #expect(added == [nil, "Ask Jordan about the pilot before Friday"] && !model.isNoteOpen)
    }

    @Test("A note still in the field reaches its meeting before the stop, even when another is current")
    func noteBeforeStop() {
        let surface = makeSurface()
        defer { surface.close() }
        var calls: [String] = []
        surface.indicator.onAddMeetingNote = { id, text, _ in
            calls.append("note \(id) \(text ?? "")")
            return true
        }
        surface.indicator.onStopMeeting = { calls.append("stop") }
        started(surface)
        let model = surface.indicator.recorderModel
        surface.indicator.setHovered(true)
        model.perform(.note)
        model.draft = "Ship on Friday"
        model.perform(.stop)
        #expect(calls == ["note 7 Ship on Friday", "stop"])

        surface.indicator.setHovered(true)
        model.perform(.note)
        model.draft = "Second thought"
        surface.indicator.meetingContext = { nil }
        surface.indicator.setMeetingRecording(false, config: surface.config)
        #expect(calls.last == "note 7 Second thought")
    }

    private func makeController() throws -> (TranscriberController, DictationStore, URL) {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent("floating-recorder-\(UUID())")
        let store = DictationStore(databaseURL: directory.appendingPathComponent("test.db"))
        try store.migrateIfNeeded()
        let controller = TranscriberController(
            runtime: RuntimePaths(repoRoot: directory, menuIcon: nil, appIcon: nil, bundlePath: nil),
            dictationStore: store, configStore: makeTestConfigStore(supportDirectory: directory))
        return (controller, store, directory)
    }

    @Test("Without an open page the lines join the stored notes once, after text that still waits")
    func storedNotes() throws {
        let (controller, store, directory) = try makeController()
        defer { try? FileManager.default.removeItem(at: directory) }
        let id = try store.createLiveMeeting(title: "Halvik launch standup", calendarEventID: nil, startTime: Date())
        controller.cacheMeetingManualNotes(id: id, notes: "Agenda")
        let now = Date(timeIntervalSince1970: 1_000_000)
        let prefix = MeetingMark.prefix(for: now, timeZone: .current)
        #expect(controller.addRecordingNote(meetingID: id, text: nil, now: now))
        #expect(controller.addRecordingNote(meetingID: id, text: "Ship on Friday", now: now))
        #expect(try store.meeting(id: id)?.manualNotes == "Agenda\n\(prefix)\n\(prefix)Ship on Friday")
        #expect(!controller.addRecordingNote(meetingID: id + 100, text: "Nowhere"))
    }

    @Test("An open page takes the line into the text it holds")
    func openPage() throws {
        let (controller, store, directory) = try makeController()
        defer { try? FileManager.default.removeItem(at: directory) }
        let id = try store.createLiveMeeting(title: "Halvik launch standup", calendarEventID: nil, startTime: Date())
        let session = NotesBlockEditorSession(markdown: "Agenda\nTyped and unsaved", width: 720, hidesChapterLines: false)
        var saved: [String] = []
        session.onMarkdownChange = { saved.append($0) }
        session.controller.textView.setSelectedRange(NSRange(location: 3, length: 0))
        let key = UUID()
        controller.setMeetingNoteWriter(key, meetingID: id) { line in
            session.appendLine(line)
            return true
        }
        #expect(controller.addRecordingNote(meetingID: id, text: "Ship on Friday"))
        let notes = try #require(saved.last)
        #expect(notes.components(separatedBy: "Typed and unsaved").count == 2)
        #expect(notes.components(separatedBy: "Ship on Friday").count == 2)
        #expect(session.controller.textView.selectedRange() == NSRange(location: 3, length: 0))
        controller.removeMeetingNoteWriter(key)
    }
}
