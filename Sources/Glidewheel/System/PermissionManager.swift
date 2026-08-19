import AppKit
import ApplicationServices
import Observation
import os

/// Tracks the Accessibility permission Glidewheel needs in order to modify scroll
/// events, and helps the user grant it.
///
/// Glidewheel asks for nothing else: it reads scroll wheel events only, processes
/// them in-process, and never records or transmits anything.
@MainActor
@Observable
public final class PermissionManager {
    private let logger = Logger(subsystem: "com.maskedsyntax.Glidewheel", category: "permissions")
    private var watchTimer: Timer?

    public private(set) var isTrusted: Bool = AXIsProcessTrusted()

    /// Called when permission transitions from missing to granted.
    public var onGranted: (() -> Void)?

    public init() {
        if !isTrusted {
            logger.notice("Accessibility permission missing")
            startWatching()
        }
    }

    @discardableResult
    public func refresh() -> Bool {
        let trusted = AXIsProcessTrusted()
        if trusted != isTrusted {
            isTrusted = trusted
            if trusted {
                logger.notice("Accessibility permission granted")
                stopWatching()
                onGranted?()
            } else {
                logger.notice("Accessibility permission revoked")
                startWatching()
            }
        }
        return trusted
    }

    /// Shows the system prompt that offers to open System Settings.
    public func requestPermission() {
        // The key is a global in a C header, so it is read through a local copy.
        let promptKey = "AXTrustedCheckOptionPrompt"
        _ = AXIsProcessTrustedWithOptions([promptKey: true] as CFDictionary)
        startWatching()
    }

    public func openSystemSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
        startWatching()
    }

    /// Only runs while permission is missing, so the app stays idle once granted.
    private func startWatching() {
        guard watchTimer == nil else { return }
        let timer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { _ = self?.refresh() }
        }
        timer.tolerance = 1.0
        RunLoop.main.add(timer, forMode: .common)
        watchTimer = timer
    }

    private func stopWatching() {
        watchTimer?.invalidate()
        watchTimer = nil
    }
}
