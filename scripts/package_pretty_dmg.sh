#!/bin/zsh
set -euo pipefail

# Create a "pretty" DMG (Finder window layout + Applications shortcut) using create-dmg.
# Requires: https://github.com/create-dmg/create-dmg
#
# Install (Homebrew):
#   brew install create-dmg
#
# Usage:
#   ./scripts/package_app.sh
#   ./scripts/package_pretty_dmg.sh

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

if ! command -v create-dmg >/dev/null 2>&1; then
  echo "ERROR: create-dmg is not installed." >&2
  echo "" >&2
  echo "Install it with:" >&2
  echo "  brew install create-dmg" >&2
  exit 1
fi

echo "[1/4] Preparing staging folder..."
STAGING_DIR="$(mktemp -d)"
trap 'rm -rf "$STAGING_DIR"' EXIT

cp -R "$APP_PATH" "$STAGING_DIR/"

echo "[2/4] Removing any existing DMG..."
rm -f "$DMG_PATH"

echo "[3/4] Creating pretty DMG..."
# Notes:
# - --app-drop-link creates an Applications shortcut in the DMG window.
# - This only improves UX; it does NOT remove Gatekeeper warnings (requires signing + notarization).
create-dmg \
  --volname "$VOL_NAME" \
  --window-pos 200 120 \
  --window-size 640 420 \
  --icon-size 128 \
  --icon "${APP_NAME}.app" 170 210 \
  --app-drop-link 470 210 \
  "$DMG_PATH" \
  "$STAGING_DIR" >/dev/null

echo "[4/4] Done:"
echo "  $DMG_PATH"
echo "Test it with: open \"$DMG_PATH\""

