// ───────────────────────────────────────────────────────────────
// MODULE: Meeting Preview Text
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation
import TranscriberCore

enum MeetingPreviewText {
    static func snippet(from source: String, limit: Int = 88) -> String {
        let compact = plainText(from: source)
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")

        guard !compact.isEmpty else { return MeetingCopy.Preview.noNotesYet }
        guard compact.count > limit else { return compact }

        let prefixCount = max(0, limit - MeetingCopy.Preview.ellipsis.count)
        return String(compact.prefix(prefixCount)) + MeetingCopy.Preview.ellipsis
    }

    static func plainText(from markdown: String) -> String {
        var lines: [String] = []
        let sourceLines = NotesColorMarkup.removing(from: markdown)
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")
            .split(separator: "\n", omittingEmptySubsequences: false)
            .map(String.init)
        let codeMask = NotesDividerLine.codeLineMask(sourceLines)

        for (index, rawLine) in sourceLines.enumerated() {
            guard !codeMask[index] else { continue }
            var line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty else { continue }
            guard !NotesDividerLine.isDividerLine(line) else { continue }

            line = line.replacingOccurrences(
                of: #"^\s{0,3}#{1,6}\s*"#,
                with: "",
                options: .regularExpression
            )
            line = line.replacingOccurrences(
                of: #"^\s*>+\s*"#,
                with: "",
                options: .regularExpression
            )
            line = line.replacingOccurrences(
                of: #"^\s*(?:[-+*]|\d+[.)])\s+"#,
                with: "",
                options: .regularExpression
            )
            line = line.replacingOccurrences(
                of: #"^\s*\[[ xX]\]\s+"#,
                with: "",
                options: .regularExpression
            )
            line = line.replacingOccurrences(
                of: #"!\[([^\]]*)\]\([^)]+\)"#,
                with: "$1",
                options: .regularExpression
            )
            line = line.replacingOccurrences(
                of: #"\[([^\]]+)\]\([^)]+\)"#,
                with: "$1",
                options: .regularExpression
            )
            line = line.replacingOccurrences(
                of: #"`([^`\n]+)`"#,
                with: "$1",
                options: .regularExpression
            )
            line = line.replacingOccurrences(
                of: #"</?u>|<a id="[^"]*"></a>"#,
                with: "",
                options: .regularExpression
            )
            line = stripMarkdownDelimiters(from: line)
            line = line.trimmingCharacters(in: .whitespacesAndNewlines)

            if !line.isEmpty {
                lines.append(line)
            }
        }

        return lines.joined(separator: " ")
    }

    private static func stripMarkdownDelimiters(from text: String) -> String {
        var result = text
        let replacements = [
            (#"\*\*([^*\n]+)\*\*"#, "$1"),
            (#"__([^_\n]+)__"#, "$1"),
            (#"~~([^~\n]+)~~"#, "$1"),
            (#"(^|[\s(\[{])\*([^*\n]+)\*($|[\s)\]}.,;:!?])"#, "$1$2$3"),
            (#"(^|[\s(\[{])_([^_\n]+)_($|[\s)\]}.,;:!?])"#, "$1$2$3")
        ]

        for (pattern, replacement) in replacements {
            result = result.replacingOccurrences(
                of: pattern,
                with: replacement,
                options: .regularExpression
            )
        }

        return result
    }
}
