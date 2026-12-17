// ───────────────────────────────────────────────────────────────
// MODULE: Main
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import TranscriberNativeApp

@main
@MainActor
enum TranscriberMain {
    static func main() {
        TranscriberAppEntry.run()
    }
}
