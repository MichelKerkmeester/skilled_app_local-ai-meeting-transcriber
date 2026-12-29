// ───────────────────────────────────────────────────────────────
// MODULE: Icon Button Words Tests
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Every button that draws a glyph and no word says what its press does. The shared icon button
// takes the words as an argument, so the compiler holds that part.
// The tests here hold the rest: a glyph drawn by a button of another style.
import Foundation
import Testing

extension DesignSystemAtomTests {
    private static let glyphs = #"(TranscriberIcon|TranscriberPhosphorIcon|TranscriberStoredIcon|TranscriberTriggerCaret|TranscriberGripDots|NotesTickFace|ZoomedCheckboxStyle\.Face|(^|[^A-Za-z])Image)\("#
    /// A label with one of these draws a word, or a part that draws one.
    private static let words = #"(Text|Label|TagFace)\(|(Button|Menu)\("|(Button|Menu)\([A-Za-z]*(Copy|Words)\."#
    private static let tooltips = #"\.transcriber(Help|WholeHelp)\(|\.transcriberIconButton\("#

    /// The line numbers of every `Button` and `Menu` that shows a glyph alone and has no tooltip.
    /// The block of a button runs to its closing brace and the modifiers that follow. A label built
    /// by a helper is not seen here.
    static func wordlessIconButtonLines(in source: String) -> [Int] {
        // Comment lines and empty ones would end a chain of modifiers early.
        let numbered = source.components(separatedBy: "\n").enumerated().filter { _, line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            return !trimmed.isEmpty && !trimmed.hasPrefix("//")
        }
        let lines = numbered.map(\.element)
        var found: [Int] = []
        for (index, line) in lines.enumerated() {
            guard let start = line.range(of: #"(?<![A-Za-z0-9_.])(Button|Menu)(?=\s*[({])"#,
                                         options: .regularExpression)
            else { continue }
            var depth = 0
            var block: [String] = []
            var text = String(line[start.lowerBound...])
            var cursor = index
            while true {
                block.append(text)
                for character in text {
                    if character == "(" || character == "{" { depth += 1 }
                    if character == ")" || character == "}" { depth -= 1 }
                }
                let next = cursor + 1 < lines.count ? lines[cursor + 1].trimmingCharacters(in: .whitespaces) : ""
                // A button inside a row ends where the braces around it close.
                if depth < 0 || (depth == 0 && !next.hasPrefix(".") && !next.hasPrefix("label:")) { break }
                cursor += 1
                if cursor >= lines.count || cursor - index > 60 { break }
                text = lines[cursor]
            }
            let whole = block.joined(separator: "\n")
            let label = whole.range(of: "label:").map { String(whole[$0.upperBound...]) } ?? whole
            guard label.range(of: glyphs, options: .regularExpression) != nil,
                  label.range(of: words, options: .regularExpression) == nil,
                  whole.range(of: tooltips, options: .regularExpression) == nil
            else { continue }
            found.append(numbered[index].offset + 1)
        }
        return found
    }

    @Test("a button that shows only a glyph has a tooltip")
    func iconButtonsHaveWords() throws {
        let sources = try DesignSystemConventionTests.allSources()
        #expect(!sources.isEmpty)
        var findings: [String] = []
        for (file, source) in sources.sorted(by: { $0.key < $1.key }) {
            let lines = Self.wordlessIconButtonLines(in: source)
            if !lines.isEmpty { findings.append("\(file) at \(lines)") }
        }
        #expect(findings.isEmpty, "\(findings.joined(separator: "; "))")
    }

    @Test("the icon button checker finds a planted bare glyph and passes the ones with words")
    func wordlessIconButtonCheckerWorks() {
        let planted = """
        Button(action: close) { TranscriberIcon(.x, size: 12) }
            .buttonStyle(.transcriber(.quiet))
        HStack {
            Button {
                open()
            } label: {
                Image(systemName: "gear")
            }
        }
        """
        #expect(Self.wordlessIconButtonLines(in: planted) == [1, 4])
        let fine = """
        Button(action: close) { TranscriberIcon(.x, size: 12) }
            .transcriberIconButton(help: "Close")
        Button(action: open) { TranscriberIcon(.gearSix, size: 12) }
            .buttonStyle(.transcriberPlain)
            .transcriberHelp("Open settings")
        Button(action: add) {
            HStack { TranscriberIcon(.plus, size: 12); Text("Add") }
        }
        """
        #expect(Self.wordlessIconButtonLines(in: fine).isEmpty)
    }
}
