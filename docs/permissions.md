# Permissions

Glidewheel needs exactly one macOS permission:

**System Settings → Privacy & Security → Accessibility**

It is required to modify scroll events before applications receive them. Nothing
else is requested.

Glidewheel picks the grant up within a couple of seconds — no relaunch needed.

## What it does with it

- Processes scroll wheel events locally, in memory
- Never reads keyboard input
- Never records, stores, or transmits input data
- No analytics, no telemetry, no network requests

## Note on signing

macOS ties the Accessibility grant to the app's code signature. Re-signing with a
different identity resets it, so the app has to be re-approved after switching
certificates.
