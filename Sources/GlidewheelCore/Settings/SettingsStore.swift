import Foundation
import Observation
import os

/// Persisted user preferences.
///
/// Everything lives in `UserDefaults` in the app's own domain. No input data is
/// ever stored, and nothing leaves the machine.
@MainActor
@Observable
public final class SettingsStore {
    public enum Key {
        public static let reverseMouseVertical = "reverseMouseVertical"
        public static let reverseMouseHorizontal = "reverseMouseHorizontal"
        public static let launchAtLogin = "launchAtLogin"
        public static let settingsVersion = "settingsVersion"
    }

    /// Bumped when the stored format changes so migrations have something to key off.
    public static let currentSettingsVersion = 1

    private let defaults: UserDefaults
    private let logger = Logger(subsystem: "com.maskedsyntax.Glidewheel", category: "settings")

    /// Snapshot handed to the event tap. Updated whenever a scroll setting changes.
    public let behaviorBox: ScrollBehaviorBox

    public var reverseMouseVertical: Bool {
        didSet {
            guard oldValue != reverseMouseVertical else { return }
            defaults.set(reverseMouseVertical, forKey: Key.reverseMouseVertical)
            publishBehavior()
            logger.info("Settings changed: reverseMouseVertical=\(self.reverseMouseVertical, privacy: .public)")
        }
    }

    public var reverseMouseHorizontal: Bool {
        didSet {
            guard oldValue != reverseMouseHorizontal else { return }
            defaults.set(reverseMouseHorizontal, forKey: Key.reverseMouseHorizontal)
            publishBehavior()
            logger.info("Settings changed: reverseMouseHorizontal=\(self.reverseMouseHorizontal, privacy: .public)")
        }
    }

    /// Mirrors the ServiceManagement registration state; the manager owns the truth.
    public var launchAtLogin: Bool {
        didSet {
            guard oldValue != launchAtLogin else { return }
            defaults.set(launchAtLogin, forKey: Key.launchAtLogin)
            logger.info("Settings changed: launchAtLogin=\(self.launchAtLogin, privacy: .public)")
        }
    }

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        Self.migrateIfNeeded(defaults)

        // v0.1 defaults: reverse vertical only.
        let vertical = defaults.object(forKey: Key.reverseMouseVertical) as? Bool ?? true
        let horizontal = defaults.object(forKey: Key.reverseMouseHorizontal) as? Bool ?? false

        self.reverseMouseVertical = vertical
        self.reverseMouseHorizontal = horizontal
        self.launchAtLogin = defaults.object(forKey: Key.launchAtLogin) as? Bool ?? false
        self.behaviorBox = ScrollBehaviorBox(
            ScrollBehavior(reverseMouseVertical: vertical, reverseMouseHorizontal: horizontal)
        )
    }

    public var behavior: ScrollBehavior {
        ScrollBehavior(
            reverseMouseVertical: reverseMouseVertical,
            reverseMouseHorizontal: reverseMouseHorizontal
        )
    }

    private func publishBehavior() {
        behaviorBox.value = behavior
    }

    /// Brings older stored formats forward. Nothing to do for the first version,
    /// but the hook exists so later changes have a defined place to live.
    private static func migrateIfNeeded(_ defaults: UserDefaults) {
        let stored = defaults.object(forKey: Key.settingsVersion) as? Int ?? 0
        guard stored < currentSettingsVersion else { return }
        defaults.set(currentSettingsVersion, forKey: Key.settingsVersion)
    }
}
