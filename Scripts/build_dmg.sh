#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="PureRate"
VERSION="1.0.0"
DIST_DIR="$PROJECT_DIR/dist"
APP_BUNDLE="$DIST_DIR/$APP_NAME.app"
DMG_STAGING="$DIST_DIR/dmg_staging"
DMG_OUTPUT="$DIST_DIR/$APP_NAME-$VERSION.dmg"

SOURCES=(
    "$PROJECT_DIR/Sources/Models/Currency.swift"
    "$PROJECT_DIR/Sources/Models/ExchangeModels.swift"
    "$PROJECT_DIR/Sources/Services/RateCalculator.swift"
    "$PROJECT_DIR/Sources/Services/ExchangeRateService.swift"
    "$PROJECT_DIR/Sources/ViewModels/ConverterViewModel.swift"
    "$PROJECT_DIR/Sources/Views/PureTheme.swift"
    "$PROJECT_DIR/Sources/Views/HeaderBarView.swift"
    "$PROJECT_DIR/Sources/Views/ConverterCardView.swift"
    "$PROJECT_DIR/Sources/Views/TrendSparklineView.swift"
    "$PROJECT_DIR/Sources/Views/WatchlistView.swift"
    "$PROJECT_DIR/Sources/Views/CurrencyPickerSheet.swift"
    "$PROJECT_DIR/Sources/Views/ContentView.swift"
    "$PROJECT_DIR/Sources/PureRateApp.swift"
)

echo "==> Cleaning dist directory..."
rm -rf "$DIST_DIR"
mkdir -p "$APP_BUNDLE/Contents/MacOS" "$APP_BUNDLE/Contents/Resources"

echo "==> Compiling $APP_NAME (arm64)..."
swiftc \
    -O \
    -parse-as-library \
    -target arm64-apple-macosx14.0 \
    -framework SwiftUI \
    -framework AppKit \
    -framework Combine \
    -framework Foundation \
    "${SOURCES[@]}" \
    -o "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

echo "==> Bundling Info.plist & AppIcon.icns..."
cp "$PROJECT_DIR/Resources/Info.plist" "$APP_BUNDLE/Contents/Info.plist"
cp "$PROJECT_DIR/Resources/AppIcon.icns" "$APP_BUNDLE/Contents/Resources/AppIcon.icns"
printf "APPL????" > "$APP_BUNDLE/Contents/PkgInfo"

echo "==> Ad-hoc code signing $APP_NAME.app..."
codesign --force --deep --sign - "$APP_BUNDLE"

echo "==> Preparing DMG staging directory..."
mkdir -p "$DMG_STAGING"
cp -R "$APP_BUNDLE" "$DMG_STAGING/"
ln -s /Applications "$DMG_STAGING/Applications"
cp "$PROJECT_DIR/Resources/AppIcon.icns" "$DMG_STAGING/.VolumeIcon.icns"

echo "==> Building compressed DMG ($DMG_OUTPUT)..."
hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$DMG_STAGING" \
    -ov \
    -format UDZO \
    -imagekey zlib-level=9 \
    "$DMG_OUTPUT"

rm -rf "$DMG_STAGING"

echo "==> Done!"
ls -lh "$DMG_OUTPUT"
