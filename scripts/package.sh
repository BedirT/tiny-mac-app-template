#!/bin/bash

set -euo pipefail

if [[ $# -ne 0 ]]; then
  printf 'Usage: %s\n' "$0" >&2
  exit 2
fi

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
# shellcheck source=lib.sh
source "$SCRIPT_DIR/lib.sh"

ROOT="$(repo_root)"
configure_swift_caches
CONFIG="$ROOT/app.conf"
APP="$(config_value APP_NAME)"
DISPLAY_NAME="$(config_value DISPLAY_NAME)"
BUNDLE_ID="$(config_value BUNDLE_ID)"
MINIMUM_SYSTEM_VERSION="$(config_value MINIMUM_SYSTEM_VERSION)"

if [[ ! "$APP" =~ ^[A-Za-z][A-Za-z0-9]*$ || ! "$DISPLAY_NAME" =~ ^[A-Za-z][A-Za-z0-9[:space:]-]*$ ||
  ! "$BUNDLE_ID" =~ ^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$ ||
  ! "$MINIMUM_SYSTEM_VERSION" =~ ^[0-9]+\.[0-9]+$ ]]; then
  printf 'Invalid app metadata: %s\n' "$CONFIG" >&2
  exit 1
fi

VERSION="${VERSION:-0.1.0}"
BUILD="${BUILD:-1}"
IDENTITY="${CODE_SIGN_IDENTITY:--}"
OUTPUT_DIR="$ROOT/dist"
APP_BUNDLE="$OUTPUT_DIR/$DISPLAY_NAME.app"

if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ || ! "$BUILD" =~ ^[1-9][0-9]*$ ]]; then
  printf 'VERSION must be x.y.z and BUILD must be a positive integer.\n' >&2
  exit 2
fi

rm -rf "$OUTPUT_DIR"
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"

swift build --disable-sandbox --package-path "$ROOT" -c release --product "$APP"
BIN_DIR="$(swift build --disable-sandbox --package-path "$ROOT" -c release --show-bin-path)"
install -m 755 "$BIN_DIR/$APP" "$APP_BUNDLE/Contents/MacOS/$APP"

cat > "$APP_BUNDLE/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleDisplayName</key><string>$DISPLAY_NAME</string>
  <key>CFBundleExecutable</key><string>$APP</string>
  <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleName</key><string>$DISPLAY_NAME</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$BUILD</string>
  <key>LSMinimumSystemVersion</key><string>$MINIMUM_SYSTEM_VERSION</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
EOF

if [[ -d "$ROOT/Resources/AppIcon.icon" ]]; then
  ACTOOL="$(xcrun --find actool)"
  ICON_BUILD_DIR="$OUTPUT_DIR/icon-build"
  mkdir -p "$ICON_BUILD_DIR"
  "$ACTOOL" "$ROOT/Resources/AppIcon.icon" \
    --compile "$ICON_BUILD_DIR" \
    --platform macosx \
    --target-device mac \
    --minimum-deployment-target "$MINIMUM_SYSTEM_VERSION" \
    --app-icon AppIcon \
    --output-partial-info-plist "$ICON_BUILD_DIR/partial.plist" \
    --warnings \
    --notices >/dev/null
  install -m 644 "$ICON_BUILD_DIR/AppIcon.icns" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
  install -m 644 "$ICON_BUILD_DIR/Assets.car" "$APP_BUNDLE/Contents/Resources/Assets.car"
  /usr/libexec/PlistBuddy -c 'Add :CFBundleIconFile string AppIcon' "$APP_BUNDLE/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c 'Add :CFBundleIconName string AppIcon' "$APP_BUNDLE/Contents/Info.plist"
elif [[ -f "$ROOT/Resources/AppIcon.icns" ]]; then
  cp "$ROOT/Resources/AppIcon.icns" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
  /usr/libexec/PlistBuddy -c 'Add :CFBundleIconFile string AppIcon' "$APP_BUNDLE/Contents/Info.plist"
fi

plutil -lint "$APP_BUNDLE/Contents/Info.plist" >/dev/null
if [[ "$IDENTITY" == '-' ]]; then
  codesign --force --sign - --timestamp=none "$APP_BUNDLE"
else
  codesign --force --sign "$IDENTITY" --options runtime --timestamp "$APP_BUNDLE"
fi
codesign --verify --deep --strict "$APP_BUNDLE"

ARCHIVE="$OUTPUT_DIR/${APP}-${VERSION}.zip"
ditto -c -k --sequesterRsrc --keepParent "$APP_BUNDLE" "$ARCHIVE"
(
  cd "$OUTPUT_DIR"
  shasum -a 256 "$(basename "$ARCHIVE")" > "$(basename "$ARCHIVE").sha256"
)

printf 'package: %s\n' "$ARCHIVE"
printf 'signature: %s\n' "$IDENTITY"
