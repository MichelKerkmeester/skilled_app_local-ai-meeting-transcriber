// ───────────────────────────────────────────────────────────────
// MODULE: Speed Signposts
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import os

/// The ten interactions the release walk marks. The raw value is a fixed label and never holds a
/// title, a name or typed text.
enum SpeedAction: String, CaseIterable, Codable, Sendable {
    case goToMeetings = "go to Meetings"
    case backToList = "back to the list"
    case openFolder = "open a folder"
    case openMeeting = "open a meeting"
    case openLongestMeeting = "open the longest meeting"
    case openChat = "open Chat"
    case openLongChat = "open a long chat"
    case letterInListSearch = "a letter in the list search"
    case searchBurst = "six letters in the list search"
    case dragPanelEdgeStep = "one step of dragging a panel edge"
    case dragPanelEdgeSteps = "twenty one-point steps of dragging a panel edge"
    case resizeWindowStep = "one step of resizing the window"
    case resizeWindowSteps = "twenty one-point steps of resizing the window"

    /// The interaction budget in milliseconds. A one-frame step follows the display refresh.
    func goalMilliseconds(frameMilliseconds: Double) -> Double {
        switch self {
        case .goToMeetings, .backToList, .openFolder: 50
        case .openMeeting, .openLongestMeeting, .openChat, .openLongChat: 100
        case .letterInListSearch, .searchBurst: 33
        case .dragPanelEdgeStep, .dragPanelEdgeSteps,
             .resizeWindowStep, .resizeWindowSteps: frameMilliseconds
        }
    }

    /// The visible response budget in milliseconds.
    var visibleGoalMilliseconds: Double {
        switch self {
        case .goToMeetings, .backToList, .openFolder: 50
        case .openMeeting, .openLongestMeeting, .openChat, .openLongChat: 50
        case .letterInListSearch, .searchBurst: 33
        case .dragPanelEdgeStep, .dragPanelEdgeSteps,
             .resizeWindowStep, .resizeWindowSteps: 16.7
        }
    }

    /// Whether one sample is a single one-point gesture step.
    var isOnePointStep: Bool { self == .dragPanelEdgeSteps || self == .resizeWindowSteps }

    /// The ten marked actions of the walk. The widened probes stand beside them.
    static var allCases: [SpeedAction] {
        [.goToMeetings, .backToList, .openFolder, .openMeeting, .openLongestMeeting,
         .openChat, .openLongChat, .letterInListSearch, .dragPanelEdgeStep, .resizeWindowStep]
    }

    /// The widened hidden probes: a six-letter burst with its counts and twenty one-point steps.
    static var widenedCases: [SpeedAction] {
        [.searchBurst, .dragPanelEdgeSteps, .resizeWindowSteps]
    }
}

/// One measured repeat. Only numbers and the fixed action label are kept.
struct SpeedSample: Codable, Equatable, Sendable {
    let action: SpeedAction
    let firstFrameMs: Double
    let readyMs: Double
    let framesToFirstFrame: Int
    let framesToReady: Int
}

/// Emits an input-to-first-frame and an input-to-ready interval for each action. The interval
/// names are fixed literals, so a mark carries no meeting content. `OSSignposter` costs nothing
/// measurable in a release build when nobody records.
@MainActor
enum SpeedMarks {
    private static let signposter = OSSignposter(
        subsystem: "com.skilled.transcriber.speed", category: "Actions"
    )

    /// The display frame period used to turn a duration into elapsed frame intervals.
    static var frameMilliseconds: Double = 1000.0 / 60.0

    private struct Active {
        let action: SpeedAction
        let startedAt: UInt64
        let firstState: OSSignpostIntervalState
        let firstName: StaticString
        let readyState: OSSignpostIntervalState
        let readyName: StaticString
        var firstFrameMs: Double?
        var framesToFirstFrame: Int?
    }

    private static var active: Active?

    static func begin(_ action: SpeedAction) {
        let pair = intervals(for: action)
        active = Active(
            action: action,
            startedAt: DispatchTime.now().uptimeNanoseconds,
            firstState: pair.first.state, firstName: pair.first.name,
            readyState: pair.ready.state, readyName: pair.ready.name
        )
    }

    @discardableResult
    static func firstFrame() -> Double? {
        guard var current = active else { return nil }
        guard current.firstFrameMs == nil else { return current.firstFrameMs }
        let milliseconds = elapsed(since: current.startedAt)
        signposter.endInterval(current.firstName, current.firstState)
        current.firstFrameMs = milliseconds
        current.framesToFirstFrame = frames(for: milliseconds)
        active = current
        return milliseconds
    }

    @discardableResult
    static func ready() -> SpeedSample? {
        guard var current = active else { return nil }
        let milliseconds = elapsed(since: current.startedAt)
        if current.firstFrameMs == nil {
            signposter.endInterval(current.firstName, current.firstState)
            current.firstFrameMs = milliseconds
            current.framesToFirstFrame = frames(for: milliseconds)
        }
        signposter.endInterval(current.readyName, current.readyState)
        active = nil
        return SpeedSample(
            action: current.action,
            firstFrameMs: current.firstFrameMs ?? milliseconds,
            readyMs: milliseconds,
            framesToFirstFrame: current.framesToFirstFrame ?? frames(for: milliseconds),
            framesToReady: frames(for: milliseconds)
        )
    }

    private static func elapsed(since start: UInt64) -> Double {
        Double(DispatchTime.now().uptimeNanoseconds - start) / 1_000_000
    }

    private static func frames(for milliseconds: Double) -> Int {
        max(1, Int((milliseconds / max(frameMilliseconds, 0.1)).rounded(.up)))
    }

    private static func intervals(
        for action: SpeedAction
    ) -> (first: (state: OSSignpostIntervalState, name: StaticString),
          ready: (state: OSSignpostIntervalState, name: StaticString)) {
        let first: StaticString
        let ready: StaticString
        switch action {
        case .goToMeetings:
            first = "go to Meetings to first frame"
            ready = "go to Meetings to ready"
        case .backToList:
            first = "back to the list to first frame"
            ready = "back to the list to ready"
        case .openFolder:
            first = "open a folder to first frame"
            ready = "open a folder to ready"
        case .openMeeting:
            first = "open a meeting to first frame"
            ready = "open a meeting to ready"
        case .openLongestMeeting:
            first = "open the longest meeting to first frame"
            ready = "open the longest meeting to ready"
        case .openChat:
            first = "open Chat to first frame"
            ready = "open Chat to ready"
        case .openLongChat:
            first = "open a long chat to first frame"
            ready = "open a long chat to ready"
        case .letterInListSearch:
            first = "a letter in the list search to first frame"
            ready = "a letter in the list search to ready"
        case .searchBurst:
            first = "six letters in the list search to first frame"
            ready = "six letters in the list search to ready"
        case .dragPanelEdgeStep:
            first = "a panel edge drag step to first frame"
            ready = "a panel edge drag step to ready"
        case .dragPanelEdgeSteps:
            first = "a panel edge one-point drag step to first frame"
            ready = "a panel edge one-point drag step to ready"
        case .resizeWindowStep:
            first = "a window resize step to first frame"
            ready = "a window resize step to ready"
        case .resizeWindowSteps:
            first = "a window one-point resize step to first frame"
            ready = "a window one-point resize step to ready"
        }
        return ((signposter.beginInterval(first), first),
                (signposter.beginInterval(ready), ready))
    }
}
