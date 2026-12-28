#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

echo "=== 1. Building offline content pack ==="
python3 "$ROOT/scripts/build_content_pack.py"

echo "=== 2. Building Septem (Release) ==="
if [ -z "${SDKROOT:-}" ] && [ -d "/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk" ]; then
  export SDKROOT="/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk"
  echo "Using SDKROOT=$SDKROOT (avoids CLT 27.3 missing SwiftUIMacros)"
fi
swift build -c release

BIN_PATH="$(swift build -c release --show-bin-path)/Septem"
APP_DIR="$ROOT/build/Septem.app"
rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources/ContentPack"

cp "$BIN_PATH" "$APP_DIR/Contents/MacOS/Septem"
chmod +x "$APP_DIR/Contents/MacOS/Septem"
cp "$ROOT/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"
cp "$ROOT/Resources/PrivacyInfo.xcprivacy" "$APP_DIR/Contents/Resources/PrivacyInfo.xcprivacy"
cp "$ROOT/Resources/AppIcon.icns" "$APP_DIR/Contents/Resources/AppIcon.icns"
cp "$ROOT/Resources/ContentPack/content.septemcontent" "$APP_DIR/Contents/Resources/ContentPack/"
cp "$ROOT/Resources/ContentPack/manifest.json" "$APP_DIR/Contents/Resources/ContentPack/"

echo "=== 3. Ad-hoc signing Septem.app ==="
codesign --force --deep --sign - "$APP_DIR"
codesign --verify --verbose "$APP_DIR"

echo "=== DONE: $APP_DIR ==="
ls -lh "$APP_DIR/Contents/MacOS/Septem"
