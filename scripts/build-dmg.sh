#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."

APP_NAME="rightNova"
VERSION=$(/usr/libexec/PlistBuddy -c "Print :CFBundleShortVersionString" rightNova/Info.plist 2>/dev/null || echo "1.0")
DMG_NAME="${APP_NAME}.dmg"

BUILD_DIR="build"
DERIVED="${BUILD_DIR}/DerivedData"
STAGING="${BUILD_DIR}/dmg-staging"

echo "==> Cleaning previous build artifacts..."
rm -rf "$DERIVED" "$STAGING" "$DMG_NAME"
mkdir -p "$BUILD_DIR"

echo "==> Building Release (ad-hoc signed)..."
xcodebuild -project rightNova.xcodeproj \
  -scheme "$APP_NAME" \
  -configuration Release \
  -destination 'platform=macOS' \
  -derivedDataPath "$DERIVED" \
  CODE_SIGN_IDENTITY="-" \
  CODE_SIGN_STYLE=Manual \
  DEVELOPMENT_TEAM="" \
  CODE_SIGNING_REQUIRED=YES \
  CODE_SIGNING_ALLOWED=YES \
  build | tail -8

APP_PATH="${DERIVED}/Build/Products/Release/${APP_NAME}.app"

if [[ ! -d "$APP_PATH" ]]; then
  echo "ERROR: ${APP_NAME}.app not found at $APP_PATH"
  exit 1
fi

echo "==> Verifying signatures..."
codesign --verify --deep --strict "$APP_PATH"
codesign --verify --deep --strict "$APP_PATH/Contents/PlugIns/${APP_NAME}FinderExtension.appex"
echo "    OK"

echo "==> Staging DMG contents..."
mkdir -p "$STAGING"
cp -R "$APP_PATH" "$STAGING/"
ln -sf /Applications "$STAGING/Applications"

echo "==> Creating DMG..."
hdiutil create \
  -volname "$APP_NAME" \
  -srcfolder "$STAGING" \
  -ov \
  -format UDZO \
  "$DMG_NAME" >/dev/null

rm -rf "$STAGING"

echo ""
echo "✓ Created: $DMG_NAME"
ls -lh "$DMG_NAME"
echo ""
echo "Test:  open $DMG_NAME"
