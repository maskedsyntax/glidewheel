import XCTest
@testable import GlidewheelCore

@MainActor
final class SettingsTests: XCTestCase {
    private func makeDefaults() -> UserDefaults {
        let suite = "com.maskedsyntax.Glidewheel.tests.\(UUID().uuidString)"
        return UserDefaults(suiteName: suite)!
    }

    func testDefaults() {
        let store = SettingsStore(defaults: makeDefaults())

        XCTAssertTrue(store.reverseMouseVertical)
        XCTAssertFalse(store.reverseMouseHorizontal)
        XCTAssertFalse(store.launchAtLogin)
    }

    func testPersistenceAcrossInstances() {
        let defaults = makeDefaults()
        let store = SettingsStore(defaults: defaults)
        store.reverseMouseVertical = false
        store.reverseMouseHorizontal = true

        let reloaded = SettingsStore(defaults: defaults)
        XCTAssertFalse(reloaded.reverseMouseVertical)
        XCTAssertTrue(reloaded.reverseMouseHorizontal)
    }

    func testBehaviorBoxTracksChanges() {
        let store = SettingsStore(defaults: makeDefaults())
        XCTAssertEqual(store.behaviorBox.value, ScrollBehavior(reverseMouseVertical: true, reverseMouseHorizontal: false))

        store.reverseMouseHorizontal = true
        XCTAssertEqual(store.behaviorBox.value, ScrollBehavior(reverseMouseVertical: true, reverseMouseHorizontal: true))
    }

    func testPassthroughWhenNothingEnabled() {
        XCTAssertTrue(ScrollBehavior(reverseMouseVertical: false, reverseMouseHorizontal: false).isPassthrough)
        XCTAssertFalse(ScrollBehavior(reverseMouseVertical: true, reverseMouseHorizontal: false).isPassthrough)
    }

    func testMigrationStampsCurrentVersion() {
        let defaults = makeDefaults()
        _ = SettingsStore(defaults: defaults)
        XCTAssertEqual(defaults.integer(forKey: SettingsStore.Key.settingsVersion), SettingsStore.currentSettingsVersion)
    }
}
