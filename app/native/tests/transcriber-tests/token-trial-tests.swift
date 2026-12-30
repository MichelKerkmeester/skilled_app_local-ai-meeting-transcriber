// ───────────────────────────────────────────────────────────────
// MODULE: Token Trial Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// A changed token family must move its own values and no other. Run as it is, this reads the
// app's values. Run with `TRANSCRIBER_TOKEN_TRIAL` set, the same test reads the changed ones,
// and the screenshot reference drawn with that setting shows the pages under them.
import Foundation
import SwiftUI
import Testing
@testable import TranscriberApp

extension DesignSystemAtomTests {
    @Test("a token trial moves its own family and leaves the others")
    @MainActor
    func tokenTrialMovesOneFamily() {
        let trial = TranscriberTokenTrial.values(ProcessInfo.processInfo.environment["TRANSCRIBER_TOKEN_TRIAL"] ?? "")
        func factor(_ name: String) -> CGFloat { TranscriberTokenTrial.scaled(1, by: trial[name]) }
        let metrics = TranscriberMetrics.fixed

        #expect(metrics.spacing8 == 8 * factor("spacing"))
        #expect(metrics.spacing24 == 24 * factor("spacing"))
        #expect(MeetingPageMetrics.metadataGap == 8 * factor("spacing"))
        #expect(metrics.cornerSmall == min(6 * factor("corner"), TranscriberControlSize.compact.height / 2))
        #expect(NotesEditorMetrics.toolbarCorner == 8 * factor("corner"))
        #expect(TranscriberStep.text13 == 13 * factor("type"))
        #expect(metrics.controlHeight == TranscriberTokenTrial.added(28, trial["control"]))
        #expect(TranscriberControlSize.compact.height == TranscriberTokenTrial.added(22, trial["control"]))
        #expect(TranscriberTheme.defaultAccentHex == TranscriberTokenTrial.color(TranscriberPalette.mistHex, as: trial["accent"]))
        #expect(TranscriberTheme.listHairlineHex
                == TranscriberTokenTrial.color(TranscriberPalette.warmListHairlineHex, as: trial["hairline"]))
        // Rows stand on the control heights.
        #expect(TranscriberRowHeight.sidebar.height == TranscriberControlSize.regular.height)
        #expect(TranscriberRowHeight.list.height == TranscriberControlSize.large.height)
        // A width that holds words grows with them.
        #expect(TranscriberStep.roomFor(130) == 130 * factor("type"))
        // Floating surfaces take their own type sizes from the same steps.
        #expect(RecordingIslandLayout.titleSize == 11 * factor("type"))
        #expect(TranscriberTheme.fixed.controlHeight == metrics.controlHeight)
        // No family moves a rule's thickness.
        #expect(metrics.hairline == 1)
    }

    @Test("a token trial reads its settings and ignores what it cannot read")
    func tokenTrialReadsItsSettings() {
        let values = TranscriberTokenTrial.values("spacing=1.5,accent=FF7A00,broken,control=x")
        #expect(values == ["spacing": "1.5", "accent": "FF7A00", "control": "x"])
        #expect(TranscriberTokenTrial.scaled(8, by: values["spacing"]) == 12)
        #expect(TranscriberTokenTrial.scaled(8, by: nil) == 8)
        #expect(TranscriberTokenTrial.added(28, values["control"]) == 28)
        #expect(TranscriberTokenTrial.color(0, as: values["accent"]) == 0xFF7A00)
    }
}
