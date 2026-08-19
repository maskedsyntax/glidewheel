# Security Policy

Glidewheel processes system input events, so trust matters more than usual.

## What Glidewheel does

- Installs a session-level `CGEventTap` limited to `scrollWheel` events
- Negates scroll deltas on events classified as coming from a mouse
- Stores three booleans in `UserDefaults`

## What Glidewheel does not do

- Read, store, or log keyboard input
- Store or log raw input events or application content
- Make network requests (there is no networking code in the repository)
- Collect analytics or crash reports
- Request any permission other than Accessibility

## Reporting a vulnerability

Please open a private security advisory on GitHub, or email the maintainer listed
in the repository profile. Include reproduction steps and macOS version. Expect an
initial response within a week.
