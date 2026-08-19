#!/bin/bash
# Builds Glidewheel.app (universal), optionally signs it, and optionally installs it.
#
#   ./scripts/build-app.sh                       # build + ad-hoc sign
#   SIGN_IDENTITY="Apple Development: ..." ./scripts/build-app.sh
#   INSTALL=1 ./scripts/build-app.sh             # also copy to /Applications
set -euo pipefail

cd "$(dirname "$0")/.."

VERSION="0.1.0"
BUILD="1"
BUNDLE_ID="com.maskedsyntax.Glidewheel"
APP="build/Glidewheel.app"
SIGN_IDENTITY="${SIGN_IDENTITY:--}"   # "-" means ad-hoc

echo "==> Building universal release binary"
swift build -c release --arch arm64 --arch x86_64

echo "==> Assembling $APP"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp ".build/apple/Products/Release/Glidewheel" "$APP/Contents/MacOS/Glidewheel"
[ -f assets/AppIcon.icns ] && cp assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key><string>Glidewheel</string>
    <key>CFBundleDisplayName</key><string>Glidewheel</string>
    <key>CFBundleExecutable</key><string>Glidewheel</string>
    <key>CFBundleIdentifier</key><string>${BUNDLE_ID}</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>${VERSION}</string>
    <key>CFBundleVersion</key><string>${BUILD}</string>
    <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSUIElement</key><true/>
    <key>NSHumanReadableCopyright</key><string>MIT Licensed. No telemetry, no network access.</string>
    <key>NSSupportsAutomaticTermination</key><false/>
    <key>NSSupportsSuddenTermination</key><false/>
</dict>
</plist>
PLIST

echo "==> Signing with identity: ${SIGN_IDENTITY}"
codesign --force --deep --options runtime --sign "${SIGN_IDENTITY}" "$APP"
codesign --verify --strict --verbose=2 "$APP"

if [ "${INSTALL:-0}" = "1" ]; then
    echo "==> Installing to /Applications"
    pkill -x Glidewheel 2>/dev/null || true
    rm -rf "/Applications/Glidewheel.app"
    cp -R "$APP" "/Applications/Glidewheel.app"
    echo "Installed /Applications/Glidewheel.app"
fi

echo "==> Done: $APP"
