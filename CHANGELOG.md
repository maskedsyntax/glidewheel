# Changelog

All notable changes to this project are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [0.1.0] - 2026-08-19

### Added
- Menu bar app with instant toggles for reverse mouse vertical/horizontal scrolling
- `CGEventTap`-based scroll interception with mouse/trackpad/unknown classification
- Trackpad and unknown input always passed through unchanged
- Reversal applied to line, point, and fixed-point delta representations
- Accessibility permission detection, prompting, and automatic start once granted
- Automatic recovery from disabled event taps, sleep/wake, and session changes
- Launch at Login via `ServiceManagement`
- Settings window (Scrolling, General, Permissions, About)
- Unit tests for the classifier, transformer, and settings store
