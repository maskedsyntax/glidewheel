import SwiftUI

struct AboutView: View {
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "computermouse")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(.tint)

            Text(AppInfo.name)
                .font(.title2.weight(.semibold))

            Text("Natural trackpad. Normal mouse.")
                .foregroundStyle(.secondary)

            Text("Version \(AppInfo.version) (\(AppInfo.build))")
                .font(.caption)
                .foregroundStyle(.secondary)

            Link("github.com/maskedsyntax/glidewheel", destination: AppInfo.repositoryURL)
                .font(.callout)

            Text("MIT Licensed · No telemetry · No network access")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
