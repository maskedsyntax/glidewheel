import SwiftUI

struct PermissionsView: View {
    @Bindable var permissions: PermissionManager
    let isInterceptionActive: () -> Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: permissions.isTrusted ? "checkmark.circle.fill" : "exclamationmark.triangle.fill")
                    .foregroundStyle(permissions.isTrusted ? Color.green : Color.orange)
                Text(statusText)
                    .font(.headline)
            }

            Text("""
                 Glidewheel needs Accessibility permission to modify scroll events \
                 before apps receive them.

                 • Scroll events are processed locally, in memory
                 • Keyboard input is never read
                 • Nothing is recorded, stored, or transmitted
                 • No analytics, no network access
                 """)
                .font(.callout)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            HStack {
                if !permissions.isTrusted {
                    Button("Grant Permission…") { permissions.requestPermission() }
                        .buttonStyle(.borderedProminent)
                }
                Button("Open System Settings") { permissions.openSystemSettings() }
                Spacer()
            }

            Spacer()
        }
        .padding(20)
        .onAppear { permissions.refresh() }
    }

    private var statusText: String {
        if !permissions.isTrusted { return "Accessibility permission required" }
        return isInterceptionActive() ? "Interception active" : "Permission granted — starting"
    }
}
