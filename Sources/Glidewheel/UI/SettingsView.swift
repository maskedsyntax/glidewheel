import GlidewheelCore
import SwiftUI

struct SettingsView: View {
    @Bindable var settings: SettingsStore
    @Bindable var permissions: PermissionManager
    let isInterceptionActive: () -> Bool

    var body: some View {
        TabView {
            scrolling
                .tabItem { Label("Scrolling", systemImage: "computermouse") }
            general
                .tabItem { Label("General", systemImage: "gearshape") }
            PermissionsView(permissions: permissions, isInterceptionActive: isInterceptionActive)
                .tabItem { Label("Permissions", systemImage: "lock.shield") }
            AboutView()
                .tabItem { Label("About", systemImage: "info.circle") }
        }
        .frame(width: 460, height: 320)
    }

    private var scrolling: some View {
        Form {
            Section {
                Toggle("Reverse mouse vertical scrolling", isOn: $settings.reverseMouseVertical)
                Toggle("Reverse mouse horizontal scrolling", isOn: $settings.reverseMouseHorizontal)
            } footer: {
                Text("Trackpad scrolling is never modified. Leave macOS Natural Scrolling on and your mouse will scroll traditionally.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.top, 6)
            }
        }
        .formStyle(.grouped)
    }

    private var general: some View {
        Form {
            Toggle("Launch Glidewheel at login", isOn: Binding(
                get: { settings.launchAtLogin },
                set: { settings.launchAtLogin = LaunchAtLoginManager.setEnabled($0) }
            ))
        }
        .formStyle(.grouped)
    }
}
