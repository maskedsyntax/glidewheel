import Foundation
import ServiceManagement
import os

/// Thin wrapper around `SMAppService` for the "Launch at Login" toggle.
@MainActor
public struct LaunchAtLoginManager {
    private static let logger = Logger(subsystem: "com.maskedsyntax.Glidewheel", category: "launchatlogin")

    public static var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    /// Returns the resulting state, which may differ from `enabled` if the user has
    /// disabled the item in System Settings > General > Login Items.
    @discardableResult
    public static func setEnabled(_ enabled: Bool) -> Bool {
        do {
            if enabled {
                if SMAppService.mainApp.status != .enabled {
                    try SMAppService.mainApp.register()
                }
            } else {
                if SMAppService.mainApp.status == .enabled {
                    try SMAppService.mainApp.unregister()
                }
            }
            logger.info("Launch at login set to \(enabled, privacy: .public)")
        } catch {
            logger.error("Launch at login change failed: \(error.localizedDescription, privacy: .public)")
        }
        return isEnabled
    }
}
