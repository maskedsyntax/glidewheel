import AppKit
import GlidewheelCore
import os

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let logger = Logger(subsystem: AppInfo.bundleIdentifier, category: "app")

    let settings = SettingsStore()
    let permissions = PermissionManager()
    private(set) lazy var interceptor = ScrollInterceptor(behaviorBox: settings.behaviorBox)

    private var menuBarController: MenuBarController?
    private var settingsWindow: SettingsWindowController?
    private var aboutWindow: AboutWindowController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Keep the persisted flag in sync with what the system actually reports.
        settings.launchAtLogin = LaunchAtLoginManager.isEnabled

        menuBarController = MenuBarController(
            settings: settings,
            permissions: permissions,
            interceptor: interceptor,
            openSettings: { [weak self] in self?.showSettings() },
            openAbout: { [weak self] in self?.showAbout() }
        )

        permissions.onGranted = { [weak self] in
            guard let self else { return }
            self.startInterception()
            self.menuBarController?.refresh()
        }

        startInterception()
        observeSystemEvents()
    }

    func applicationWillTerminate(_ notification: Notification) {
        interceptor.stop()
    }

    private func startInterception() {
        guard permissions.refresh() else {
            logger.notice("Interception not started: permission missing")
            return
        }
        if !interceptor.start() {
            // Creation can fail right after a permission change; the recovery path
            // below picks it up without needing a relaunch.
            logger.error("Event tap failed to start despite permission being granted")
        }
        menuBarController?.refresh()
    }

    /// Sleep/wake and session changes can silently kill an event tap. Rather than
    /// polling, react to the notifications macOS already sends.
    private func observeSystemEvents() {
        let workspaceCenter = NSWorkspace.shared.notificationCenter
        for name in [
            NSWorkspace.didWakeNotification,
            NSWorkspace.sessionDidBecomeActiveNotification,
            NSWorkspace.screensDidWakeNotification,
        ] {
            workspaceCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.recover() }
            }
        }

        // Cheap safety net for cases macOS does not notify about (permission
        // revoked while running, tap invalidated by another process).
        let timer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.recover() }
        }
        timer.tolerance = 10
    }

    private func recover() {
        guard permissions.refresh() else {
            interceptor.stop()
            menuBarController?.refresh()
            return
        }
        if interceptor.isActive {
            interceptor.recoverIfNeeded()
        } else {
            interceptor.start()
        }
        menuBarController?.refresh()
    }

    // MARK: - Windows

    func showSettings() {
        if settingsWindow == nil {
            settingsWindow = SettingsWindowController(settings: settings, permissions: permissions, interceptor: interceptor)
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.showWindow(nil)
    }

    func showAbout() {
        if aboutWindow == nil {
            aboutWindow = AboutWindowController()
        }
        NSApp.activate(ignoringOtherApps: true)
        aboutWindow?.showWindow(nil)
    }
}
