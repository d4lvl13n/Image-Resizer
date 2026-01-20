#!/bin/zsh
set -euo pipefail

# Create a simple distributable DMG from the packaged .app (no Xcode required)

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)

APP_NAME="SmartWebP"
APP_PATH="$REPO_ROOT/dist/${APP_NAME}.app"
DIST_DIR="$REPO_ROOT/dist"
DMG_PATH="$DIST_DIR/${APP_NAME}.dmg"
VOL_NAME="$APP_NAME"

if [[ ! -d "$APP_PATH" ]]; then
  echo "ERROR: App not found at: $APP_PATH" >&2
  echo "Run ./scripts/package_app.sh first." >&2
  exit 1
fi

echo "[1/3] Removing any existing DMG..."
rm -f "$DMG_PATH"

echo "[2/3] Creating DMG (drag-to-Applications style container)..."
# This produces a basic DMG containing the .app. For a fancy DMG layout (icon positions, Applications shortcut),
# use create-dmg (requires Homebrew) + notarization for production distribution.
hdiutil create \
  -volname "$VOL_NAME" \
  -srcfolder "$APP_PATH" \
  -ov \
  -format UDZO \
  "$DMG_PATH" >/dev/null

echo "[3/3] Done:"
echo "  $DMG_PATH"
echo "You can test-mount it with: open \"$DMG_PATH\""

