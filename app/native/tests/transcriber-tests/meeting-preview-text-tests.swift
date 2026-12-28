// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Preview Text Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Testing
@testable import TranscriberApp

@Suite("Meeting preview text")
struct MeetingPreviewTextTests {

    @Test("removes markdown structure from meeting previews")
    func removesMarkdownStructure() {
        let preview = MeetingPreviewText.snippet(from: """
        # Customer Sync

        ## Decisions
        - **Ship** pause controls
        - [ ] Follow up with [Rishab](https://example.com)
        - _Polish_ __meeting__ previews
        """, limit: 120)

        #expect(preview == "Customer Sync Decisions Ship pause controls Follow up with Rishab Polish meeting previews")
    }

    @Test("removes divider lines with spaces between the marks")
    func removesSpacedDividerLines() {
        let preview = MeetingPreviewText.snippet(from: """
        * * *
        The team met to align.
        - - -
        Second part here.
        _ _ _
        Third part here.
        """, limit: 120)

        #expect(preview == "The team met to align. Second part here. Third part here.")
    }

    @Test("keeps a bold line and a list line as words")
    func keepsBoldAndListLines() {
        let preview = MeetingPreviewText.snippet(from: """
        **The team** met to align.
        - Second part here.
        """, limit: 120)

        #expect(preview == "The team met to align. Second part here.")
    }

    @Test("preserves non-markdown underscores and tildes")
    func preservesIdentifierCharacters() {
        let preview = MeetingPreviewText.snippet(from: """
        ## Implementation Notes
        Use `my_function` for ~50 rows before _polishing_ the summary.
        """, limit: 120)

        #expect(preview == "Implementation Notes Use my_function for ~50 rows before polishing the summary.")
    }

    @Test("a longer fence keeps its contents hidden until its own closing run")
    func longerFenceRulesTheCodeBlock() {
        let preview = MeetingPreviewText.snippet(from: """
        ````
        ```
        ---
        ````
        After the block.
        """, limit: 120)
        #expect(preview == "After the block.")
    }

    @Test("falls back when source is empty after cleanup")
    func emptyPreviewFallback() {
        let preview = MeetingPreviewText.snippet(from: """
        ```swift
        let hidden = true
        ```
        """)

        #expect(preview == MeetingCopy.Preview.noNotesYet)
    }
}
