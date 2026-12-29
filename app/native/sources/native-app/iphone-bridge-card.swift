// ───────────────────────────────────────────────────────────────
// MODULE: IPhone Bridge Card
// ───────────────────────────────────────────────────────────────
// SPDX-License-Identifier: Apache-2.0
// MARK: - 1. IMPORTS
import AppKit
import CoreImage.CIFilterBuiltins
import SwiftUI

// MARK: - 3. ICLOUD SYNC ENABLE ACTION
enum ICloudSyncEnableAction: Equatable {
    case beginActivation
    case performSync
    case ignore
}

// MARK: - 4. ICLOUD SYNC ACTIVATION POLICY
enum ICloudSyncActivationPolicy {
    static func action(isEnabled: Bool, isActivationPending: Bool) -> ICloudSyncEnableAction {
        if isActivationPending {
            return .ignore
        }
        return isEnabled ? .performSync : .beginActivation
    }
}

// MARK: - 5. ICLOUD SYNC AUTOMATIC RECOVERY POLICY
enum ICloudSyncAutomaticRecoveryPolicy {
    static func shouldRecover(
        state: ICloudBridgeState,
        isEnabled: Bool,
        isSyncInProgress: Bool,
        isActivationPending: Bool,
        isSetupInProgress: Bool
    ) -> Bool {
        guard case .error = state else { return false }
        return isEnabled
            && !isSyncInProgress
            && !isActivationPending
            && !isSetupInProgress
    }
}

// MARK: - 6. ICLOUD SYNC RECOVERY ACTION
enum ICloudSyncRecoveryAction: Equatable {
    case reconnectLegacyLibrary
    case resetAccountLink
}

// MARK: - 7. ICLOUD SYNC RECOVERY POLICY
enum ICloudSyncRecoveryPolicy {
    static func action(
        for state: ICloudBridgeState,
        supportsLegacyReconnect: Bool = TranscriberICloudSyncEngine.cloudKitEnvironmentKeyComponent == "production"
    ) -> ICloudSyncRecoveryAction? {
        switch state {
        case .needsReconnection:
            return supportsLegacyReconnect ? .reconnectLegacyLibrary : .resetAccountLink
        case .needsAccountReplacement:
            return .resetAccountLink
        default:
            return nil
        }
    }
}

// MARK: - 8. ICLOUD SYNC FLOW ACTION
enum ICloudSyncFlowAction: Equatable {
    case setUp
    case continueSetup
    case connectDevice
    case waitingForDevice
    case syncNow
    case reconnect
    case reset
    case retry
    case working
}

// MARK: - 9. ICLOUD SYNC FLOW POLICY
enum ICloudSyncFlowPolicy {
    static func action(
        for state: ICloudBridgeState,
        isEnabled: Bool,
        hasCompanionDevice: Bool,
        companionDiscoveryState: ICloudBridgeCompanionDiscoveryState = .idle
    ) -> ICloudSyncFlowAction {
        switch ICloudSyncRecoveryPolicy.action(for: state) {
        case .reconnectLegacyLibrary:
            return .reconnect
        case .resetAccountLink:
            return .reset
        case nil:
            break
        }

        switch state {
        case .checkingICloud, .syncing:
            return .working
        case .notConfigured:
            return .setUp
        case .active:
            guard isEnabled else { return .setUp }
            if hasCompanionDevice { return .syncNow }
            return companionDiscoveryState == .waiting ? .waitingForDevice : .connectDevice
        case .needsICloud:
            return .retry
        case .error:
            return hasCompanionDevice ? .retry : .continueSetup
        case .needsReconnection, .needsAccountReplacement:
            return .reset
        }
    }
}

// MARK: - 10. ICLOUD BRIDGE ACTIVATION SYNC ACTION
enum ICloudBridgeActivationSyncAction: Equatable {
    case waitForCompanion
    case startSync
}

// MARK: - 11. ICLOUD BRIDGE ACTIVATION SYNC POLICY
enum ICloudBridgeActivationSyncPolicy {
    static func action(
        isActivationPending: Bool,
        hasCompanionDevice: Bool
    ) -> ICloudBridgeActivationSyncAction {
        isActivationPending && !hasCompanionDevice
            ? .waitForCompanion
            : .startSync
    }

    static func shouldStartAfterCompanionDiscovery(
        foundCompanion: Bool,
        previousDiscoveryState: ICloudBridgeCompanionDiscoveryState,
        isActivationPending: Bool,
        isSyncEnabled: Bool
    ) -> Bool {
        foundCompanion
            && previousDiscoveryState == .waiting
            && isActivationPending
            && isSyncEnabled
    }
}

// MARK: - 12. ICLOUD SYNC QR CODE PRESENTATION PHASE
enum ICloudSyncQRCodePresentationPhase: Equatable {
    case hidden
    case readyToScan
    case dismiss
}

// MARK: - 13. ICLOUD SYNC QR CODE PRESENTATION POLICY
enum ICloudSyncQRCodePresentationPolicy {
    static func phase(
        isPresented: Bool,
        hasCompanionDevice: Bool
    ) -> ICloudSyncQRCodePresentationPhase {
        guard isPresented else { return .hidden }
        return hasCompanionDevice ? .dismiss : .readyToScan
    }
}

// MARK: - 13b. PAIRING WAIT STATUS
/// The waiting line of the pairing sheet is a timed status: it counts down and says when setup has
/// expired instead of spinning forever. The way to retry stands on the covered code, so the line does
/// not repeat it.
enum IPhoneBridgeWaitingLogic {
    static let timeoutSeconds = 60

    static func remainingSeconds(elapsed: Int) -> Int {
        max(0, timeoutSeconds - max(0, elapsed))
    }

    static func isExpired(elapsed: Int) -> Bool {
        elapsed >= timeoutSeconds
    }

    static func statusText(elapsed: Int) -> String {
        if isExpired(elapsed: elapsed) { return SetupGuideCopy.IPhoneBridge.setupExpired }
        return SetupGuideCopy.IPhoneBridge.waitingStatus(seconds: remainingSeconds(elapsed: elapsed))
    }
}

/// What the pairing sheet says about the link and how it covers a code that no longer pairs.
enum IPhoneBridgeSheetLogic {
    static let copyTitle = SetupGuideCopy.IPhoneBridge.copySetupLink
    static let copiedTitle = SetupGuideCopy.IPhoneBridge.copied
    static let copiedAnnouncement = SetupGuideCopy.IPhoneBridge.setupLinkCopied
    static let linkHeading = SetupGuideCopy.IPhoneBridge.noCameraHeading
    static let copiedDuration: Duration = .seconds(2)

    static func coversCode(isWaitingForDevice: Bool, elapsed: Int) -> Bool {
        isWaitingForDevice && IPhoneBridgeWaitingLogic.isExpired(elapsed: elapsed)
    }

    /// The line under the copy button. An expired code leaves one way on, so the line names it
    /// instead of a second step with the dead link.
    static func linkHint(isExpired: Bool) -> String {
        isExpired ? SetupGuideCopy.IPhoneBridge.retryForNewCode : SetupGuideCopy.IPhoneBridge.openCopiedLink
    }
}

// MARK: - 14. IPHONE BRIDGE CARD
struct IPhoneBridgeCard: View {
    let appState: AppState
    let controller: TranscriberController
    /// One line for the action bar: the icon, the title, the action and the close button.
    var compact = false

    @State private var promptSeen = false
    @State private var isQRCodePresented = false
    @State private var isReconnectConfirmationPresented = false
    @State private var isResetConfirmationPresented = false

    var body: some View {
        Group {
            if compact {
                compactCard
            } else {
                card
            }
        }
        .onAppear {
            guard !promptSeen else { return }
            promptSeen = true
        }
        .sheet(isPresented: $isQRCodePresented, onDismiss: {
            controller.cancelIPhoneBridgeDeviceDiscovery()
        }) {
            IPhoneBridgeQRCodeSheet(
                deepLinkURL: IPhoneBridgeLinks.iOSSyncDeepLinkURL,
                isWaitingForDevice: appState.iCloudBridgeCompanionDiscoveryState == .waiting,
                onRetry: { controller.beginIPhoneBridgeDeviceDiscovery() }
            )
        }
        .onChange(of: qrCodePresentationPhase) { _, phase in
            guard phase == .dismiss else { return }
            isQRCodePresented = false
        }
        .alert(SetupGuideCopy.IPhoneBridge.reconnectQuestion, isPresented: $isReconnectConfirmationPresented) {
            Button(SetupGuideCopy.IPhoneBridge.cancel, role: .cancel) {}
            Button(SetupGuideCopy.IPhoneBridge.reconnectICloudSync) {
                controller.reconnectICloudSyncToCurrentAccount()
            }
        } message: {
            Text("\(AppIdentity.displayName) will reconnect this Mac to the currently signed-in iCloud account and resync eligible text. Local history and audio stay on this Mac.")
        }
        .alert(SetupGuideCopy.IPhoneBridge.resetQuestion, isPresented: $isResetConfirmationPresented) {
            Button(SetupGuideCopy.IPhoneBridge.cancel, role: .cancel) {}
            Button(SetupGuideCopy.IPhoneBridge.resetICloudSync, role: .destructive) {
                controller.resetICloudSync()
            }
        } message: {
            Text("\(AppIdentity.displayName) will turn off sync and clear this Mac's local iCloud sync state. Local history and audio stay on this Mac, and CloudKit data is not deleted. Turn sync on afterward to set up the currently signed-in iCloud account.")
        }
    }

    private var compactCard: some View {
        HStack(spacing: TranscriberTheme.spacing6) {
            RotatingSyncIcon(
                systemName: bridgeIcon,
                isAnimating: bridgeSyncIconIsAnimating,
                size: TranscriberTheme.glyphSmall
            )
            .foregroundStyle(bridgeIconColor)
            .accessibilityHidden(true)
            Text(bridgeTitle)
                .font(TranscriberTheme.callout())
                .foregroundStyle(TranscriberTheme.textSecondary)
                .transcriberCut(bridgeTitle)
                .transcriberHelp(bridgeSubtitle)
            Button(action: primaryAction) { TranscriberButtonLabel(buttonTitle, size: .compact) }
                .buttonStyle(.transcriber(.quiet, size: .compact, extendsHitArea: true))
                .font(TranscriberTheme.captionSemibold())
                .fixedSize()
                .disabled(actionDisabled)
                .transcriberHelp(buttonHelp)
            ActivityNoticeCloseButton(help: SetupGuideCopy.IPhoneBridge.hideCompanionPrompt) {
                controller.updateConfig { $0.showIOSCompanionPrompt = false }
            }
        }
    }

    private var card: some View {
        TranscriberCard(style: .inset, inset: TranscriberTheme.spacing12) {
        HStack(alignment: .center, spacing: TranscriberTheme.spacing12) {
            RotatingSyncIcon(
                systemName: bridgeIcon,
                isAnimating: bridgeSyncIconIsAnimating,
                size: TranscriberTheme.glyphLarge
            )
            .foregroundStyle(bridgeIconColor)
            .frame(width: IPhoneBridgeMetrics.leadingColumn)

            VStack(alignment: .leading, spacing: TranscriberTheme.spacing2) {
                Text(bridgeTitle)
                    .font(TranscriberTheme.body())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                Text(bridgeSubtitle)
                    .font(TranscriberTheme.caption())
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .transcriberCut(bridgeSubtitle, lines: 2)
            }

            Spacer(minLength: TranscriberTheme.spacing12)

            Button(action: primaryAction) {
                HStack(spacing: TranscriberTheme.spacing6) {
                    Text(buttonTitle)
                    RotatingSyncIcon(
                        systemName: buttonIcon,
                        isAnimating: buttonIconIsAnimating,
                        size: TranscriberTheme.glyphSmall
                    )
                }
                .font(TranscriberTheme.captionSemibold())
                .foregroundStyle(TranscriberTheme.accentText)
                .padding(.horizontal, TranscriberTheme.spacing12)
                .frame(height: TranscriberTheme.controlHeight)
                .background(TranscriberTheme.accentSubtle)
                .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))
            }
            .buttonStyle(.transcriberPlain)
            .disabled(actionDisabled)
            .transcriberHelp(buttonHelp)

            Button {
                controller.updateConfig { $0.showIOSCompanionPrompt = false }
            } label: {
                TranscriberIcon(.x, size: TranscriberTheme.glyphSmall)
                    .foregroundStyle(TranscriberTheme.textTertiary)
                    .frame(width: TranscriberTheme.controlHeight, height: TranscriberTheme.controlHeight)
            }
            .buttonStyle(.transcriber(.quiet))
            .transcriberHelp(SetupGuideCopy.IPhoneBridge.hideCompanionPrompt)
        }
        }
    }

    private var bridgeState: ICloudBridgeState {
        appState.iCloudBridgeState
    }

    private var qrCodePresentationPhase: ICloudSyncQRCodePresentationPhase {
        ICloudSyncQRCodePresentationPolicy.phase(
            isPresented: isQRCodePresented,
            hasCompanionDevice: appState.iCloudBridgeCompanionDeviceName != nil
        )
    }

    private var flowAction: ICloudSyncFlowAction {
        ICloudSyncFlowPolicy.action(
            for: bridgeState,
            isEnabled: appState.config.iCloudSyncEnabled,
            hasCompanionDevice: appState.iCloudBridgeCompanionDeviceName != nil,
            companionDiscoveryState: appState.iCloudBridgeCompanionDiscoveryState
        )
    }

    private var bridgeSyncIconIsAnimating: Bool {
        isSyncWorking && bridgeIcon == "arrow.triangle.2.circlepath"
    }

    private var buttonIconIsAnimating: Bool {
        isSyncWorking && buttonIcon == "arrow.triangle.2.circlepath"
    }

    private var isSyncWorking: Bool {
        bridgeState == .checkingICloud
            || bridgeState == .syncing
            || flowAction == .waitingForDevice
    }

    private var bridgeIcon: String {
        if flowAction == .waitingForDevice {
            return "arrow.triangle.2.circlepath"
        }
        switch bridgeState {
        case .active: return "checkmark.icloud"
        case .checkingICloud, .syncing: return "arrow.triangle.2.circlepath"
        case .needsICloud, .needsReconnection, .needsAccountReplacement, .error:
            return "exclamationmark.icloud"
        case .notConfigured: return "iphone.gen3"
        }
    }

    private var bridgeIconColor: Color {
        switch bridgeState {
        case .active: return TranscriberTheme.success
        case .needsICloud, .needsReconnection, .needsAccountReplacement, .error:
            return TranscriberTheme.transcribing
        default: return TranscriberTheme.accent
        }
    }

    private var bridgeTitle: String {
        switch bridgeState {
        case .active:
            guard let deviceName = appState.iCloudBridgeCompanionDeviceName else {
                if appState.iCloudBridgeCompanionDiscoveryState == .waiting {
                    return SetupGuideCopy.IPhoneBridge.finishingDeviceSetup
                }
                if let lastSyncedAt = appState.iCloudLastSyncedAt {
                    return "iCloud sync active · \(relativeSyncTime(lastSyncedAt))"
                }
                return SetupGuideCopy.IPhoneBridge.iCloudSyncActive
            }
            if let lastSyncedAt = appState.iCloudLastSyncedAt {
                return "Synced with \(deviceName) · \(relativeSyncTime(lastSyncedAt))"
            }
            return "Synced with \(deviceName)"
        case .checkingICloud:
            return SetupGuideCopy.IPhoneBridge.settingUpSync
        case .syncing:
            return SetupGuideCopy.IPhoneBridge.title(
                isActivationPending: appState.isICloudBridgeActivationPending
            )
        case .needsICloud:
            return SetupGuideCopy.IPhoneBridge.signInToICloud
        case .needsReconnection:
            switch ICloudSyncRecoveryPolicy.action(for: bridgeState) {
            case .reconnectLegacyLibrary:
                return SetupGuideCopy.IPhoneBridge.reconnectICloudSync
            case .resetAccountLink:
                return SetupGuideCopy.IPhoneBridge.resetICloudSync
            case nil:
                return SetupGuideCopy.IPhoneBridge.syncNeedsAttention
            }
        case .needsAccountReplacement:
            return SetupGuideCopy.IPhoneBridge.resetICloudSync
        case .error:
            return SetupGuideCopy.IPhoneBridge.syncCouldNotFinish
        case .notConfigured:
            return SetupGuideCopy.IPhoneBridge.syncWithDevice
        }
    }

    private var bridgeSubtitle: String {
        switch bridgeState {
        case .active:
            if let deviceName = appState.iCloudBridgeCompanionDeviceName {
                return "Connected to \(deviceName)."
            }
            if appState.iCloudBridgeCompanionDiscoveryState == .waiting {
                return StatusCopy.Sync.waitingForIPhoneOrIPad
            }
            if appState.iCloudBridgeCompanionDiscoveryState == .timedOut {
                return "Couldn't find your device. Open \(AppIdentity.displayName) there, then try again."
            }
            return SetupGuideCopy.IPhoneBridge.connectAnotherDevice
        case .checkingICloud:
            return StatusCopy.Sync.checkingICloud
        case .syncing:
            return SetupGuideCopy.IPhoneBridge.subtitle(
                isActivationPending: appState.isICloudBridgeActivationPending
            )
        case .needsICloud:
            return SetupGuideCopy.IPhoneBridge.signInOnThisMac
        case .needsReconnection:
            switch ICloudSyncRecoveryPolicy.action(for: bridgeState) {
            case .reconnectLegacyLibrary:
                return SetupGuideCopy.IPhoneBridge.reconnectToKeepSyncing
            case .resetAccountLink:
                return SetupGuideCopy.IPhoneBridge.resetSyncToStartAgain
            case nil:
                return SetupGuideCopy.IPhoneBridge.tryAgainFromSyncSettings
            }
        case .needsAccountReplacement:
            return SetupGuideCopy.IPhoneBridge.resetSyncForAccount
        case .error:
            return SetupGuideCopy.IPhoneBridge.tryAgainWithPeriod
        case .notConfigured:
            return SetupGuideCopy.IPhoneBridge.turnOnSyncToStart
        }
    }

    private var buttonTitle: String {
        switch flowAction {
        case .setUp: return SetupGuideCopy.IPhoneBridge.setUpSync
        case .continueSetup: return SetupGuideCopy.IPhoneBridge.continueSetup
        case .connectDevice: return SetupGuideCopy.IPhoneBridge.connectDevice
        case .waitingForDevice: return SetupGuideCopy.IPhoneBridge.checking
        case .syncNow: return SetupGuideCopy.IPhoneBridge.syncNow
        case .reconnect: return SetupGuideCopy.IPhoneBridge.reconnect
        case .reset: return SetupGuideCopy.IPhoneBridge.reset
        case .retry: return SetupGuideCopy.IPhoneBridge.tryAgain
        case .working: return SetupGuideCopy.IPhoneBridge.working
        }
    }

    private var buttonIcon: String {
        switch flowAction {
        case .setUp: return "icloud"
        case .continueSetup, .connectDevice: return "qrcode"
        case .reset: return "arrow.counterclockwise.icloud"
        default: return "arrow.triangle.2.circlepath"
        }
    }

    private var actionDisabled: Bool {
        flowAction == .working || flowAction == .waitingForDevice
    }

    private var buttonHelp: String {
        switch ICloudSyncRecoveryPolicy.action(for: bridgeState) {
        case .reconnectLegacyLibrary:
            return SetupGuideCopy.IPhoneBridge.reconnectLegacyHelp
        case .resetAccountLink:
            return SetupGuideCopy.IPhoneBridge.resetLocalStateHelp
        case nil:
            break
        }
        if flowAction == .waitingForDevice {
            return "Waiting for \(AppIdentity.displayName) on your other device"
        }
        switch bridgeState {
        case .active:
            return SetupGuideCopy.IPhoneBridge.syncTextWithICloud
        case .checkingICloud:
            return SetupGuideCopy.IPhoneBridge.syncSetupInProgress
        case .syncing:
            return SetupGuideCopy.IPhoneBridge.buttonHelp(
                isActivationPending: appState.isICloudBridgeActivationPending
            )
        case .needsReconnection, .needsAccountReplacement:
            return SetupGuideCopy.IPhoneBridge.repairPrivateSync
        default:
            return SetupGuideCopy.IPhoneBridge.setUpPrivateSync
        }
    }

    private func primaryAction() {
        switch flowAction {
        case .setUp, .continueSetup:
            isQRCodePresented = true
            controller.beginIPhoneBridgeDeviceDiscovery()
            controller.enableIPhoneBridgeSync()
        case .connectDevice:
            isQRCodePresented = true
            controller.beginIPhoneBridgeDeviceDiscovery()
        case .waitingForDevice:
            break
        case .syncNow:
            controller.performICloudSync()
        case .reconnect:
            isReconnectConfirmationPresented = true
        case .reset:
            isResetConfirmationPresented = true
        case .retry:
            controller.enableIPhoneBridgeSync()
        case .working:
            break
        }
    }

    private func relativeSyncTime(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}

// MARK: - 15. IPHONE BRIDGE QR CODE SHEET
struct IPhoneBridgeQRCodeSheet: View {
    let deepLinkURL: URL
    let isWaitingForDevice: Bool
    var onRetry: (() -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var didCopySetupLink: Bool
    /// Each click restarts the two seconds, so an earlier click cannot clear a later one.
    @State private var copyCount = 0
    @State private var elapsedSeconds: Int
    private let initialElapsedSeconds: Int
    /// Bumped on Retry, where the discovery state can stay `.waiting`, so the countdown task's
    /// identity changes even when `isWaitingForDevice` does not.
    @State private var retryCount = 0

    private struct CountdownKey: Equatable {
        let isWaitingForDevice: Bool
        let retryCount: Int
    }

    init(deepLinkURL: URL, isWaitingForDevice: Bool, onRetry: (() -> Void)? = nil, initialCopied: Bool = false,
         initialElapsedSeconds: Int = 0) {
        self.deepLinkURL = deepLinkURL
        self.isWaitingForDevice = isWaitingForDevice
        self.onRetry = onRetry
        self.initialElapsedSeconds = initialElapsedSeconds
        _didCopySetupLink = State(initialValue: initialCopied)
        _elapsedSeconds = State(initialValue: initialElapsedSeconds)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TranscriberTheme.spacing16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing4) {
                    Text(SetupGuideCopy.IPhoneBridge.connectIPhoneOrIPad)
                        .font(TranscriberTheme.title2())
                        .foregroundStyle(TranscriberTheme.textPrimary)
                    Text(SetupGuideCopy.IPhoneBridge.scanCodeDetail)
                        .font(TranscriberTheme.callout())
                        .foregroundStyle(TranscriberTheme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                TranscriberCloseButton { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }

            HStack(alignment: .center, spacing: TranscriberTheme.spacing16) {
                QRCodeImage(payload: deepLinkURL.absoluteString)
                    .frame(width: IPhoneBridgeMetrics.codeSide, height: IPhoneBridgeMetrics.codeSide)
                    .padding(TranscriberTheme.spacing8)
                    // The scannable code needs a pure white plate, which textPrimary carries.
                    .background(TranscriberTheme.textPrimary)
                    .accessibilityHidden(codeIsExpired)
                    .overlay {
                        if codeIsExpired { expiredCover }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: TranscriberTheme.cornerSmall))

                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    Label { Text(SetupGuideCopy.IPhoneBridge.sameICloudAccount) } icon: { TranscriberIcon(.cloud, size: TranscriberTheme.glyphMedium) }
                    Label { Text(SetupGuideCopy.IPhoneBridge.textSyncOnly) } icon: { TranscriberIcon(.listChecks, size: TranscriberTheme.glyphMedium, badge: .check) }
                    Label { Text(SetupGuideCopy.IPhoneBridge.audioStaysLocal) } icon: { TranscriberIcon(.lockSimple, size: TranscriberTheme.glyphMedium) }
                }
                .font(TranscriberTheme.caption())
                .foregroundStyle(TranscriberTheme.textSecondary)
            }

            if isWaitingForDevice {
                TranscriberDivider(tone: .surface)
                VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                    HStack(spacing: TranscriberTheme.spacing8) {
                        if !IPhoneBridgeWaitingLogic.isExpired(elapsed: elapsedSeconds) {
                            ProgressView()
                                .transcriberSpinner()
                        }
                        Text(IPhoneBridgeWaitingLogic.statusText(elapsed: elapsedSeconds))
                            .font(TranscriberTheme.caption())
                            .foregroundStyle(TranscriberTheme.textSecondary)
                            .monospacedDigit()
                    }
                }
            }

            VStack(alignment: .leading, spacing: TranscriberTheme.spacing8) {
                Text(IPhoneBridgeSheetLogic.linkHeading)
                    .font(TranscriberTheme.captionSemibold())
                    .foregroundStyle(TranscriberTheme.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                // The link is the same as the covered code, so it waits for the new try as well.
                copyButton
                    .disabled(codeIsExpired)
                Text(IPhoneBridgeSheetLogic.linkHint(isExpired: codeIsExpired))
                    .font(TranscriberTheme.callout())
                    .foregroundStyle(TranscriberTheme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(TranscriberTheme.spacing20)
        .frame(width: IPhoneBridgeMetrics.sheetWidth)
        .background(TranscriberTheme.backgroundBase)
        .task(id: copyCount) {
            guard copyCount > 0 else { return }
            try? await Task.sleep(for: IPhoneBridgeSheetLogic.copiedDuration)
            guard !Task.isCancelled else { return }
            didCopySetupLink = false
        }
        .task(id: CountdownKey(isWaitingForDevice: isWaitingForDevice, retryCount: retryCount)) {
            elapsedSeconds = retryCount == 0 ? initialElapsedSeconds : 0
            guard isWaitingForDevice, onRetry != nil else { return }
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                guard !Task.isCancelled else { return }
                if elapsedSeconds < IPhoneBridgeWaitingLogic.timeoutSeconds {
                    elapsedSeconds += 1
                } else {
                    return
                }
            }
        }
    }

    private var codeIsExpired: Bool {
        IPhoneBridgeSheetLogic.coversCode(isWaitingForDevice: isWaitingForDevice, elapsed: elapsedSeconds)
    }

    /// An expired code must not look scannable, so it is covered and offers the way on.
    private var expiredCover: some View {
        ZStack {
            TranscriberTheme.backgroundRaised.opacity(TranscriberTheme.expiredCodeCoverAlpha)
            Button {
                elapsedSeconds = 0
                retryCount += 1
                onRetry?()
            } label: {
                TranscriberSheetActionLabel(SetupGuideCopy.IPhoneBridge.tryAgain)
            }
            .buttonStyle(.transcriber(.primary))
            .keyboardShortcut(.defaultAction)
        }
    }

    /// The button keeps the width of its longer title, so it does not jump when it says Copied.
    private var copyButton: some View {
        Button {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(deepLinkURL.absoluteString, forType: .string)
            didCopySetupLink = true
            copyCount += 1
            AccessibilityNotification.Announcement(IPhoneBridgeSheetLogic.copiedAnnouncement).post()
        } label: {
            ZStack {
                TranscriberSheetActionLabel(IPhoneBridgeSheetLogic.copyTitle)
                    .opacity(didCopySetupLink ? 0 : 1)
                TranscriberSheetActionLabel(IPhoneBridgeSheetLogic.copiedTitle, symbol: .check)
                    .opacity(didCopySetupLink ? 1 : 0)
            }
        }
        .buttonStyle(.transcriber(.secondary))
        .accessibilityLabel(didCopySetupLink ? IPhoneBridgeSheetLogic.copiedAnnouncement : IPhoneBridgeSheetLogic.copyTitle)
    }
}

// MARK: - 16. QR CODE IMAGE
private struct QRCodeImage: View {
    let payload: String
    @State private var cachedImage: NSImage?

    var body: some View {
        Group {
            if let cachedImage {
                Image(nsImage: cachedImage)
                    .interpolation(.none)
                    .resizable()
                    .scaledToFit()
            } else {
                TranscriberIcon(.qrCode, size: TranscriberTheme.glyphDisplay, weight: .display)
                    .foregroundStyle(TranscriberTheme.textTertiary)
            }
        }
        .accessibilityLabel(SetupGuideCopy.IPhoneBridge.qrCodeAccessibilityLabel)
        .onAppear {
            if cachedImage == nil {
                cachedImage = makeQRCodeImage(payload: payload)
            }
        }
    }

    private func makeQRCodeImage(payload: String) -> NSImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(payload.utf8)
        filter.correctionLevel = "M"
        guard let outputImage = filter.outputImage?
            .transformed(by: CGAffineTransform(scaleX: 8, y: 8)) else {
            return nil
        }

        let representation = NSCIImageRep(ciImage: outputImage)
        let image = NSImage(size: representation.size)
        image.addRepresentation(representation)
        return image
    }
}

// MARK: - BRIDGE METRICS
private enum IPhoneBridgeMetrics {
    static var leadingColumn: CGFloat { rem(28) }
    static var codeSide: CGFloat { rem(148) }
    static var sheetWidth: CGFloat { rem(430) }
}
