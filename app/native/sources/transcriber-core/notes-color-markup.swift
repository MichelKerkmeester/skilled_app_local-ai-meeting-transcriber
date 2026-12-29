// ───────────────────────────────────────────────────────────────
// MODULE: Notes Color Markup
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// Notes keep a text color as a tag around the words. Whatever reads notes as plain text takes
// the tag away here, so no list, search row, export or prompt ever shows it.
import Foundation

public enum NotesColorMarkup {
    private static let span = try! NSRegularExpression(
        pattern: #"<span data-color="[^"<>\n]*">((?:(?!<span data-color=|</span>)[\s\S])*)</span>"#)
    private static let tag = try! NSRegularExpression(pattern: #"<[^<>\n]*>"#)

    /// The notes without their color tags, with the words and every other mark kept. A tag inside
    /// a code block is text someone wrote, and stays.
    public static func removing(from markdown: String) -> String {
        guard markdown.contains("data-color") else { return markdown }
        var parts: [String] = []
        var prose: [Substring] = []
        var fence: Substring?

        func flush() {
            guard !prose.isEmpty else { return }
            parts.append(unwrapping(prose.joined(separator: "\n")))
            prose = []
        }

        for line in markdown.split(separator: "\n", omittingEmptySubsequences: false) {
            let mark = line.drop(while: { $0 == " " }).prefix(while: { $0 == "`" || $0 == "~" })
            if let open = fence {
                parts.append(String(line))
                if mark.count >= open.count, mark.first == open.first { fence = nil }
            } else if mark.count >= 3 {
                flush()
                parts.append(String(line))
                fence = mark
            } else {
                prose.append(line)
            }
        }
        flush()
        return parts.joined(separator: "\n")
    }

    private static func unwrapping(_ text: String) -> String {
        var result = text
        while true {
            let next = span.stringByReplacingMatches(
                in: result, range: NSRange(result.startIndex..., in: result), withTemplate: "$1")
            if next == result { return result }
            result = next
        }
    }

    /// The same for text the search index has marked: a match inside a tag leaves with the tag,
    /// so it is neither shown nor counted.
    static func removingMarked(from text: String) -> String {
        guard text.contains("span") else { return text }
        let source = text as NSString
        var result = ""
        var end = 0
        var openSpans = 0
        for match in tag.matches(in: text, range: NSRange(location: 0, length: source.length)) {
            let bare = source.substring(with: match.range)
                .filter { $0 != GlobalSearchMatchText.open && $0 != GlobalSearchMatchText.close }
            let opens = bare.hasPrefix("<span data-color=\"")
            guard opens || (bare == "</span>" && openSpans > 0) else { continue }
            openSpans += opens ? 1 : -1
            result += source.substring(with: NSRange(location: end, length: match.range.location - end))
            end = NSMaxRange(match.range)
        }
        return result + source.substring(from: end)
    }
}
