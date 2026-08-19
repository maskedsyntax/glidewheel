import AppKit
import GlidewheelCore

/// The menu bar item and its menu. Toggles take effect immediately.
@MainActor
final class MenuBarController: NSObject, NSMenuDelegate {
    private let statusItem: NSStatusItem
    private let settings: SettingsStore
    private let permissions: PermissionManager
    private let interceptor: ScrollInterceptor
    private let openSettings: () -> Void
    private let openAbout: () -> Void

    private let statusMenuItem = NSMenuItem(title: "", action: nil, keyEquivalent: "")
    private let verticalItem = NSMenuItem(title: "Reverse Mouse Scrolling", action: #selector(toggleVertical), keyEquivalent: "")
    private let horizontalItem = NSMenuItem(title: "Reverse Horizontal Scrolling", action: #selector(toggleHorizontal), keyEquivalent: "")
    private let launchItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
    private let permissionItem = NSMenuItem(title: "Grant Accessibility Permission…", action: #selector(grantPermission), keyEquivalent: "")

    init(
        settings: SettingsStore,
        permissions: PermissionManager,
        interceptor: ScrollInterceptor,
        openSettings: @escaping () -> Void,
        openAbout: @escaping () -> Void
    ) {
        self.settings = settings
        self.permissions = permissions
        self.interceptor = interceptor
        self.openSettings = openSettings
        self.openAbout = openAbout
        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        super.init()

        configureButton()
        configureMenu()
        refresh()
    }

    private func configureButton() {
        guard let button = statusItem.button else { return }
        let image = NSImage(systemSymbolName: "computermouse", accessibilityDescription: "Glidewheel")
            ?? NSImage(systemSymbolName: "arrow.up.arrow.down", accessibilityDescription: "Glidewheel")
        image?.isTemplate = true
        button.image = image
        button.toolTip = "Glidewheel"
    }

    private func configureMenu() {
        let menu = NSMenu()
        menu.delegate = self

        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)
        menu.addItem(.separator())

        for item in [verticalItem, horizontalItem] {
            item.target = self
            menu.addItem(item)
        }

        permissionItem.target = self
        menu.addItem(permissionItem)

        menu.addItem(.separator())

        launchItem.target = self
        menu.addItem(launchItem)

        let settingsItem = NSMenuItem(title: "Open Settings…", action: #selector(showSettings), keyEquivalent: ",")
        settingsItem.target = self
        menu.addItem(settingsItem)

        let aboutItem = NSMenuItem(title: "About Glidewheel", action: #selector(showAbout), keyEquivalent: "")
        aboutItem.target = self
        menu.addItem(aboutItem)

        menu.addItem(.separator())

        let quitItem = NSMenuItem(title: "Quit Glidewheel", action: #selector(quit), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        statusItem.menu = menu
    }

    /// Repaints the menu from current state. Called on open and on state changes.
    func refresh() {
        let trusted = permissions.isTrusted
        let active = trusted && interceptor.isHealthy

        statusMenuItem.title = active
            ? "Interception active"
            : (trusted ? "Interception inactive" : "Accessibility permission required")

        verticalItem.state = settings.reverseMouseVertical ? .on : .off
        horizontalItem.state = settings.reverseMouseHorizontal ? .on : .off
        launchItem.state = settings.launchAtLogin ? .on : .off

        permissionItem.isHidden = trusted

        statusItem.button?.appearsDisabled = !active
        statusItem.button?.toolTip = active ? "Glidewheel — active" : "Glidewheel — inactive"
    }

    func menuWillOpen(_ menu: NSMenu) {
        permissions.refresh()
        refresh()
    }

    // MARK: - Actions

    @objc private func toggleVertical() {
        settings.reverseMouseVertical.toggle()
        refresh()
    }

    @objc private func toggleHorizontal() {
        settings.reverseMouseHorizontal.toggle()
        refresh()
    }

    @objc private func toggleLaunchAtLogin() {
        let desired = !settings.launchAtLogin
        settings.launchAtLogin = LaunchAtLoginManager.setEnabled(desired)
        refresh()
    }

    @objc private func grantPermission() {
        permissions.requestPermission()
    }

    @objc private func showSettings() {
        openSettings()
    }

    @objc private func showAbout() {
        openAbout()
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}
