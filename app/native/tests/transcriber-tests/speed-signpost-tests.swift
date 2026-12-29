// ───────────────────────────────────────────────────────────────
// MODULE: Speed Signpost Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

@Suite("Speed signposts")
struct SpeedSignpostTests {
    @Test("the ten actions carry the ten fixed labels")
    func actionsAreTheTenLabels() {
        let expected = [
            "go to Meetings", "back to the list", "open a folder", "open a meeting",
            "open the longest meeting", "open Chat", "open a long chat",
            "a letter in the list search", "one step of dragging a panel edge",
            "one step of resizing the window",
        ]
        #expect(SpeedAction.allCases.map(\.rawValue) == expected)
        #expect(SpeedAction.allCases.count == 10)
    }

    @Test("a mark records input to first frame and ready with only numbers")
    @MainActor
    func markRecordsTwoIntervals() async throws {
        SpeedMarks.frameMilliseconds = 10
        SpeedMarks.begin(.openMeeting)
        try await Task.sleep(for: .milliseconds(3))
        let first = try #require(SpeedMarks.firstFrame())
        try await Task.sleep(for: .milliseconds(4))
        let sample = try #require(SpeedMarks.ready())
        #expect(first >= 0)
        #expect(sample.readyMs >= sample.firstFrameMs)
        #expect(sample.framesToFirstFrame >= 1)
        #expect(sample.framesToReady >= sample.framesToFirstFrame)
        #expect(sample.action == .openMeeting)
        #expect(SpeedMarks.ready() == nil)

        let data = try JSONEncoder().encode(sample)
        let object = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
        let keys = Set(object.keys)
        #expect(keys == Set([
            "action", "firstFrameMs", "readyMs", "framesToFirstFrame", "framesToReady",
        ]))
        #expect(!keys.contains("title"))
        #expect(!keys.contains("name"))
        #expect(!keys.contains("text"))
    }

    @Test("the goal of a one-frame step follows the display refresh")
    func goalFollowsRefresh() {
        #expect(SpeedAction.openMeeting.goalMilliseconds(frameMilliseconds: 8.33) == 100)
        #expect(SpeedAction.openFolder.goalMilliseconds(frameMilliseconds: 8.33) == 50)
        #expect(SpeedAction.letterInListSearch.goalMilliseconds(frameMilliseconds: 8.33) == 33)
        #expect(SpeedAction.dragPanelEdgeStep.goalMilliseconds(frameMilliseconds: 8.33) == 8.33)
        #expect(SpeedAction.openMeeting.visibleGoalMilliseconds == 50)
    }
}
