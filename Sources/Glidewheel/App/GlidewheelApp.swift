import AppKit

/// Entry point. Glidewheel is an accessory app: it has no Dock icon and no main
/// window, so it drives `NSApplication` directly rather than through a SwiftUI
/// `App` scene.
@main
enum GlidewheelApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.accessory)
        app.run()
    }
}

enum AppInfo {
    static let name = "Glidewheel"
    static let bundleIdentifier = "com.maskedsyntax.Glidewheel"
    static let repositoryURL = URL(string: "https://github.com/maskedsyntax/glidewheel")!

    static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.1.0"
    }

    static var build: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    }
}
