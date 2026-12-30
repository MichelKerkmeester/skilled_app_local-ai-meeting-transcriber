// ───────────────────────────────────────────────────────────────
// MODULE: Onboarding Window Controller
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
import AppKit
import SwiftUI
import TranscriberCore

enum OnboardingSystemSettingsYieldBehavior: Equatable {
    case orderedBehind
    case guideControlled
}

extension Notification.Name {
    /// Posted when the setup window closes, so the page leaves setup as Finish setup later does.
    static let transcriberOnboardingWindowWillClose = Notification.Name("transcriberOnboardingWindowWillClose")
}

enum OnboardingSystemSettingsYieldPolicy {
    static func behavior(
        for guidePermission: PermissionDragGuidePermission?
    ) -> OnboardingSystemSettingsYieldBehavior {
        switch guidePermission {
        case .some:
            return .guideControlled
        case nil:
            return .orderedBehind
        }
    }
}

@MainActor
final class OnboardingWindowController: NSObject, NSWindowDelegate {
    func window(_ window: NSWindow, willPositionSheet sheet: NSWindow, using rect: NSRect) -> NSRect {
        TranscriberDialogPlacement.sheetRect(for: sheet, in: window, proposed: rect)
    }

    /// Unzoomed. The window opens at this size at 100% and grows with the zoom, clamped to the screen.
    nonisolated static let baseContentSize = CGSize(width: 800, height: 560)
    /// Unzoomed. The narrowest the resizable window goes, so the column keeps its insets.
    nonisolated static let minimumContentSize = CGSize(width: 520, height: 420)
    private let controller: TranscriberController
    private let resumeProgress: OnboardingProgress?
    private var window: NSWindow?

    var presentationWindow: NSWindow? { window }

    init(controller: TranscriberController, resumeProgress: OnboardingProgress? = nil) {
        self.controller = controller
        self.resumeProgress = resumeProgress
        super.init()
        // Onboarding reads the same zoom as the main window, so its window follows a zoom change
        // while it is open. The object filter keeps isolated test models from triggering it.
        NotificationCenter.default.addObserver(
            self, selector: #selector(zoomDidChange(_:)),
            name: TranscriberZoom.didChangeNotification, object: TranscriberTheme.zoom
        )
    }

    isolated deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func windowDidChangeScreen(_ notification: Notification) {
        applyZoom()
    }

    @objc private func zoomDidChange(_ notification: Notification) {
        applyZoom()
    }

    private func applyZoom() {
        guard let window else { return }
        // The opening size grows with the zoom, but the floor stays the narrowest setup width,
        // scaled by the zoom step alone, because the page reflows below its column width.
        window.contentMinSize = TranscriberZoomWindowSizing.contentSize(
            base: Self.minimumContentSize,
            factor: TranscriberTheme.zoom.step.factor,
            visible: (NSScreen.main?.visibleFrame.size)
        )
        let content = window.contentRect(forFrameRect: window.frame)
        if content.width < window.contentMinSize.width || content.height < window.contentMinSize.height {
            var grown = content
            grown.size = CGSize(width: max(content.width, window.contentMinSize.width),
                                height: max(content.height, window.contentMinSize.height))
            grown.origin.y = content.maxY - grown.height
            window.setFrame(window.frameRect(forContentRect: grown), display: true, animate: false)
        }
    }

    func windowWillClose(_ notification: Notification) {
        NotificationCenter.default.post(
            name: .transcriberOnboardingWindowWillClose,
            object: controller
        )
    }

    func show() {
        if window == nil { buildWindow() }
        window?.center()
        bringToFront()
    }

    func bringToFront() {
        // token-exempt(alpha): the onboarding window stands fully opaque while shown
        window?.alphaValue = 1
        window?.ignoresMouseEvents = false
        window?.level = TranscriberWindowLevel.floating.level
        window?.makeKeyAndOrderFront(nil)
        window?.orderFrontRegardless()
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    func yieldFocusToSystemSettings(using behavior: OnboardingSystemSettingsYieldBehavior) {
        guard let window else { return }
        switch behavior {
        case .orderedBehind:
            // Preserve the original onboarding behavior for permissions without
            // a floating guide, such as Microphone. The user can return to the
            // still-visible, interactive onboarding window without first
            // granting the permission.
            // token-exempt(alpha): the onboarding window stands fully opaque while shown
            window.alphaValue = 1
            window.ignoresMouseEvents = false
            // token-exempt(layer): the onboarding window takes the ordinary main window level
            window.level = .normal
            window.orderBack(nil)
        case .guideControlled:
            // Keep onboarding mounted and recoverable behind System Settings
            // while the guide validates the target window. The guide controller
            // only suppresses it after usable overlay frames are available.
            // token-exempt(layer): the onboarding window takes the ordinary main window level
            window.level = .normal
            // token-exempt(alpha): the onboarding window stands fully opaque while shown
            window.alphaValue = 1
            window.ignoresMouseEvents = false
            window.orderBack(nil)
        }
    }

    func applySystemSettingsGuidePresentation(
        _ presentation: AccessibilityPermissionGuideOnboardingPresentation
    ) {
        guard let window else { return }
        switch presentation {
        case .suppressed:
            // Keep the SwiftUI hierarchy mounted while the guide is attached to
            // System Settings. Ordering the window out fires OnboardingView's
            // onDisappear, which intentionally dismisses the permission guide.
            // token-exempt(layer): the onboarding window takes the ordinary main window level
            window.level = .normal
            window.alphaValue = 0
            window.ignoresMouseEvents = true
        case .restoredWithoutActivation:
            // Leaving System Settings must make onboarding recoverable without
            // activating Transcriber over the application the user chose.
            // token-exempt(layer): the onboarding window takes the ordinary main window level
            window.level = .normal
            // token-exempt(alpha): the onboarding window stands fully opaque while shown
            window.alphaValue = 1
            window.ignoresMouseEvents = false
            window.orderFrontRegardless()
        case .restoredAndActive:
            bringToFront()
        }
    }

    func prepareForNativePermissionPrompt() {
        guard let window else { return }
        // token-exempt(alpha): the onboarding window stands fully opaque while shown
        window.alphaValue = 1
        window.ignoresMouseEvents = false
        // token-exempt(layer): the onboarding window takes the ordinary main window level
        window.level = .normal
        window.makeKeyAndOrderFront(nil)
        NSApplication.shared.activate(ignoringOtherApps: true)
    }

    func close() {
        window?.close()
        window = nil
    }

    private func buildWindow() {
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.baseContentSize),
            styleMask: [.titled, .closable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Welcome to \(AppIdentity.displayName)"
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.level = TranscriberWindowLevel.floating.level
        window.collectionBehavior = [.moveToActiveSpace]
        window.backgroundColor = TranscriberTheme.backgroundRaisedNSColor
        // OnboardingView forces .preferredColorScheme(.dark), so pin the window to the dark
        // appearance rather than inheriting it. Without this the window follows whatever
        // NSApp.appearance happens to be, and AppKit chrome the SwiftUI color scheme cannot
        // reach (focus rings, panels, menus) renders light around permanently dark content.
        window.appearance = NSAppearance(named: .darkAqua)

        let rootView: OnboardingView
        if controller.config.hasCompletedOnboarding {
            // A finished setup reads the live settings, because each step writes only what the
            // person changes. The progress file contributes only its done and skipped steps.
            rootView = OnboardingView(
                controller: controller,
                appState: controller.appState,
                initialUserName: controller.config.userName,
                initialBackend: controller.selectedBackend,
                initialCohereLanguage: controller.config.resolvedCohereLanguage,
                initialHotkey: controller.config.dictationHotkey,
                initialUseCase: controller.config.resolvedOnboardingUseCase,
                initialMeetingStartChoice: controller.config.showMeetingDetectionNotification ? .askMe : .manual,
                initialDoneSteps: resumeProgress?.doneSteps ?? [],
                initialSkippedSteps: resumeProgress?.skippedSteps ?? []
            )
        } else if let progress = resumeProgress {
            let backend = BackendOption.all.first(where: {
                $0.backend == progress.selectedBackendKey && $0.model == progress.selectedModelKey
            }) ?? BackendOption.onboardingDefault
            let cohereLanguage = CohereTranscribeLanguage.resolved(progress.selectedCohereLanguageCode)
            let hotkey = progress.hotkey
            rootView = OnboardingView(
                controller: controller,
                appState: controller.appState,
                initialStep: progress.currentStep,
                initialUserName: progress.userName,
                initialBackend: backend,
                initialCohereLanguage: cohereLanguage,
                initialHotkey: hotkey,
                initialSystemAudioRequested: progress.systemAudioRequested,
                initialUseCase: OnboardingUseCase.resolved(progress.onboardingUseCaseRawValue),
                initialMeetingStartChoice: progress.meetingStartChoice,
                initialModelDownloadProgress: progress.modelDownloadProgress,
                initialModelDownloadStatus: progress.modelDownloadStatus,
                initialDoneSteps: progress.doneSteps,
                initialSkippedSteps: progress.skippedSteps
            )
        } else {
            rootView = OnboardingView(
                controller: controller,
                appState: controller.appState,
                initialCohereLanguage: controller.config.resolvedCohereLanguage,
                initialUseCase: controller.config.resolvedOnboardingUseCase,
                initialMeetingStartChoice: controller.config.showMeetingDetectionNotification ? .askMe : .manual
            )
        }
        window.contentView = NSHostingView(rootView: rootView)
        self.window = window
        window.setContentSize(TranscriberZoomWindowSizing.contentSize(
            base: Self.baseContentSize,
            factor: TranscriberTheme.zoom.step.factor,
            visible: NSScreen.main?.visibleFrame.size
        ))
        applyZoom()
    }
}
