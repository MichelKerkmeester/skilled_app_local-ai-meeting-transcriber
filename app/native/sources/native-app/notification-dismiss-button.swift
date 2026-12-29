// ───────────────────────────────────────────────────────────────
// MODULE: Notification Dismiss Button
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit

/// Shared close control for correction prompts and meeting notifications.
@MainActor
enum NotificationDismissButton {
    static let size: CGFloat = 22

    static func make(target: AnyObject?, action: Selector?) -> NSButton {
        let button = NSButton(frame: NSRect(x: 0, y: 0, width: size, height: size))
        button.target = target
        button.action = action
        button.title = ""
        // An image-only button centers the mark without a text baseline offset.
        button.image = TranscriberGlyphImage.image(.x, size: 14)
        button.imagePosition = .imageOnly
        button.imageScaling = .scaleNone
        button.isBordered = false
        button.focusRingType = .none
        button.contentTintColor = TranscriberTheme.appKitWhite.withAlphaComponent(TranscriberTheme.dismissGlyphAlpha)
        button.wantsLayer = true
        button.layer?.backgroundColor = TranscriberTheme.appKitBlack.withAlphaComponent(TranscriberTheme.dismissFillAlpha).cgColor
        button.layer?.borderWidth = TranscriberTheme.fixed.hairline
        button.layer?.borderColor = TranscriberTheme.appKitWhite.withAlphaComponent(TranscriberTheme.dismissEdgeAlpha).cgColor
        button.layer?.cornerRadius = size / 2
        button.transcriberClickHelp("Dismiss")
        button.setAccessibilityLabel("Dismiss")
        return button
    }
}
