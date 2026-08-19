import AppKit
import GlidewheelCore
import SwiftUI

/// Small helper so both panels share the same window behaviour: floating, closable,
/// and never adding a Dock icon.
@MainActor
private func makePanelWindow(title: String, size: NSSize, content: some View) -> NSWindow {
    let window = NSWindow(
        contentRect: NSRect(origin: .zero, size: size),
        styleMask: [.titled, .closable, .fullSizeContentView],
        backing: .buffered,
        defer: false
    )
    window.title = title
    window.contentView = NSHostingView(rootView: AnyView(content))
    window.isReleasedWhenClosed = false
    window.center()
    return window
}

@MainActor
final class SettingsWindowController: NSWindowController {
    init(settings: SettingsStore, permissions: PermissionManager, interceptor: ScrollInterceptor) {
        let view = SettingsView(
            settings: settings,
            permissions: permissions,
            isInterceptionActive: { [weak interceptor] in interceptor?.isHealthy ?? false }
        )
        let window = makePanelWindow(title: "Glidewheel Settings", size: NSSize(width: 460, height: 320), content: view)
        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }
}

@MainActor
final class AboutWindowController: NSWindowController {
    init() {
        let window = makePanelWindow(title: "About Glidewheel", size: NSSize(width: 340, height: 280), content: AboutView())
        super.init(window: window)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }
}
