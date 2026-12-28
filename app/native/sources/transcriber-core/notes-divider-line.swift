// ───────────────────────────────────────────────────────────────
// MODULE: Notes Divider Line
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
/// A line that only divides the text around it, such as three stars in a row.
/// Spaces between the marks do not stop a line from only dividing.
/// Short plain text drops such a line, because its marks carry no words.
/// A line that holds words beside its marks is no divider.
public enum NotesDividerLine {
    public static func isDividerLine(_ line: String) -> Bool {
        var marker: Character?
        var count = 0
        for character in line {
            if character == " " || character == "\t" { continue }
            guard character == "*" || character == "-" || character == "_" || character == "=" else { return false }
            if let marker {
                guard character == marker else { return false }
            } else {
                marker = character
            }
            count += 1
        }
        return count >= 3
    }

    /// Whether each line is part of a fenced or indented code block. A fence line counts as
    /// code, and so does a line that starts with four spaces or a tab outside a fence. A fence
    /// opens with three or more backticks or tildes and closes on a line of its own mark at
    /// least as long with nothing but spaces after.
    public static func codeLineMask(_ lines: [String]) -> [Bool] {
        var mask = Array(repeating: false, count: lines.count)
        var fence: (character: Character, length: Int)?
        for (index, raw) in lines.enumerated() {
            let line = raw.hasSuffix("\r") ? String(raw.dropLast()) : raw
            if let open = fence {
                mask[index] = true
                if let marker = fenceMarker(line), marker.character == open.character,
                   marker.length >= open.length, marker.closes {
                    fence = nil
                }
                continue
            }
            if let marker = fenceMarker(line) {
                mask[index] = true
                fence = (marker.character, marker.length)
                continue
            }
            if isIndentedCodeLine(line) {
                mask[index] = true
            }
        }
        return mask
    }

    /// The lines without the divider lines that stand outside code blocks.
    public static func proseLines(_ lines: [String]) -> [String] {
        let mask = codeLineMask(lines)
        return lines.enumerated().compactMap { index, line in
            mask[index] || !isDividerLine(line) ? line : nil
        }
    }

    /// The text without the divider lines that stand outside code blocks.
    public static func removingDividerLines(_ text: String) -> String {
        proseLines(text.components(separatedBy: "\n")).joined(separator: "\n")
    }

    private static func isIndentedCodeLine(_ line: String) -> Bool {
        if line.hasPrefix("\t") { return true }
        var spaces = 0
        for character in line {
            if character == " " { spaces += 1 } else { break }
        }
        return spaces >= 4
    }

    /// A fence marker at the start of a line, past up to three spaces of indentation and any
    /// quote markers, and whether the line holds nothing else so it can close a fence.
    private static func fenceMarker(_ line: String) -> (character: Character, length: Int, closes: Bool)? {
        var text = Substring(line)
        var spaces = 0
        while let first = text.first, first == " " {
            spaces += 1
            text = text.dropFirst()
        }
        guard spaces <= 3 else { return nil }
        while let first = text.first, first == ">" {
            text = text.dropFirst()
            if text.first == " " { text = text.dropFirst() }
        }
        guard let first = text.first, first == "`" || first == "~" else { return nil }
        let run = text.prefix { $0 == first }
        guard run.count >= 3 else { return nil }
        let info = text.dropFirst(run.count)
        if first == "`", info.contains("`") { return nil }
        return (first, run.count, info.allSatisfy { $0 == " " || $0 == "\t" })
    }
}
