// ───────────────────────────────────────────────────────────────
// MODULE: Calendar Day Columns
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import Foundation

/// How many day columns a grid can show without squeezing one below the least width.
enum CalendarDayColumns {
    static let leastWidth: Double = 88

    /// The days to show of `wanted`, for a grid `width` unzoomed points wide with its hour
    /// gutter. One day always shows.
    static func count(width: Double, gutter: Double, wanted: Int) -> Int {
        let fitting = max(0, (width - gutter) / leastWidth)
        return max(1, min(wanted, Int(fitting)))
    }
}
