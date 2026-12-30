// ───────────────────────────────────────────────────────────────
// MODULE: Inline Cost Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import Testing
@testable import TranscriberApp

/// An edit of a marked line rebuilds its runs in one walk when the marks stand in order, and the
/// walk gives exactly the runs the full union gives. Overlapping marks still take the union.
@Suite("Inline cost")
struct InlineCostTests {
    private static func content(runs count: Int, gap: Bool) -> NotesInlineContent {
        var runs: [NotesInlineRun] = []
        for index in 0..<count {
            runs.append(NotesInlineRun(text: "ab cd ", styles: index % 2 == 0 ? .bold : .italic,
                                       link: index % 5 == 0 ? "https://example.invalid/\(index)" : nil,
                                       color: index % 3 == 0 ? "blue" : nil))
            if gap { runs.append(NotesInlineRun(text: " plain ", styles: [], link: nil, color: nil)) }
        }
        return NotesInlineContent(runs: runs, anchors: [])
    }

    /// The runs the full union makes from the marks of the edited line. Equal runs mean every
    /// gap is plain, every mark keeps its own styles, and no boundary was lost or added.
    private static func reference(_ content: NotesInlineContent, editedTo text: String) -> NotesInlineContent {
        var walked = content.edited(to: text)
        let spans = walked.derivedSpans
        walked.runs = NotesInlineContent.unionRuns(spans, in: text as NSString)
        return walked
    }

    @Test("Touching runs: an insert, a replace and a delete inside 64, 256 and 512 runs match the union")
    func linear() {
        for count in [64, 256, 512] {
            for gap in [false, true] {
                let content = Self.content(runs: count, gap: gap)
                let text = content.plainText as NSString
                let middle = text.length / 2
                let edits = [
                    text.replacingCharacters(in: NSRange(location: middle, length: 0), with: "x"),
                    text.replacingCharacters(in: NSRange(location: middle - 4, length: 9), with: "new words"),
                    text.replacingCharacters(in: NSRange(location: 3, length: 20), with: ""),
                    text.replacingCharacters(in: NSRange(location: 0, length: 0), with: "start "),
                    text.replacingCharacters(in: NSRange(location: text.length, length: 0), with: " end"),
                ]
                for edit in edits {
                    let edited = content.edited(to: edit)
                    #expect(edited.plainText == edit)
                    #expect(edited.runs == Self.reference(content, editedTo: edit).runs, "\(count) runs, gaps \(gap)")
                }
            }
        }
    }

    @Test("The walk gives the union's runs for ordered spans and steps aside for overlapping ones")
    func ordered() {
        let text = String(repeating: "abcdefghij", count: 60) as NSString
        var ordered: [NotesInlineSpan] = []
        for index in 0..<50 {
            ordered.append(NotesInlineSpan(contentRange: NSRange(location: index * 12, length: index % 4 == 0 ? 12 : 7),
                                           styles: index % 2 == 0 ? .underline : .strikethrough,
                                           link: nil, color: index % 7 == 0 ? "red" : nil))
        }
        #expect(NotesInlineContent.orderedRuns(ordered, in: text) == NotesInlineContent.unionRuns(ordered, in: text))
        for count in [64, 512] {
            let dense = Self.content(runs: count, gap: false)
            let plain = dense.plainText as NSString
            #expect(NotesInlineContent.orderedRuns(dense.derivedSpans, in: plain)
                    == NotesInlineContent.unionRuns(dense.derivedSpans, in: plain))
        }
        let overlapping = ordered + [NotesInlineSpan(contentRange: NSRange(location: 5, length: 30), styles: .bold,
                                                     link: nil, color: nil)]
        #expect(NotesInlineContent.orderedRuns(overlapping, in: text) == nil)
        let outside = [NotesInlineSpan(contentRange: NSRange(location: 590, length: 20), styles: .bold, link: nil, color: nil)]
        #expect(NotesInlineContent.orderedRuns(outside, in: text) == nil)
    }
}
