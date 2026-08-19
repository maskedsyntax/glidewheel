# Contributing to Glidewheel

Thanks for helping out. Glidewheel is deliberately small; the goal is to fix one
macOS annoyance extremely well.

## Getting started

Requires macOS 14+ and Xcode 15+ (Swift 6 toolchain).

```sh
swift build              # debug build
swift test               # unit tests
./scripts/build-app.sh   # universal build + ad-hoc sign to build/Glidewheel.app

# Sign with your own identity and install to /Applications:
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" INSTALL=1 ./scripts/build-app.sh
```

`scripts/make-icon.swift` regenerates `assets/AppIcon.icns`.
See [docs/permissions.md](docs/permissions.md) for the Accessibility grant.

## Where things live

| Path | Purpose |
| --- | --- |
| `Sources/GlidewheelCore/Input/` | Event tap, classification, transformation |
| `Sources/GlidewheelCore/Settings/` | Persisted settings and the event-path snapshot |
| `Sources/Glidewheel/App/` | Entry point and app delegate |
| `Sources/Glidewheel/UI/` | Menu bar, settings, permissions, about |
| `Sources/Glidewheel/System/` | Accessibility permission, launch at login |
| `Tests/GlidewheelTests/` | Unit tests for the pure logic |

`GlidewheelCore` holds everything testable and AppKit-free-ish; the executable
target holds the UI.

## Ground rules

- Keep the event callback tiny. No allocations, no logging, no dispatch on the
  scroll path.
- Never modify trackpad or unknown input. Failing safe beats reversing everything.
- No network calls, no analytics, no telemetry — ever.
- New device heuristics belong in `InputClassifier`, with a fixture test.

## Device reports

If Glidewheel misclassifies your mouse or trackpad, open an issue with the device
name, connection type (USB/Bluetooth), and what you observed. Classifier coverage
is the most valuable contribution right now.
