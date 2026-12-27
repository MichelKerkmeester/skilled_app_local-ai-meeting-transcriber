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
}
