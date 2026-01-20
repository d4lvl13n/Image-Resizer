#!/bin/zsh
set -euo pipefail

# Package a standalone .app from the SwiftPM executable (no Xcode required)

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
PRODUCT_NAME="SmartWebP"
APP_DIR="$REPO_ROOT/dist/${PRODUCT_NAME}.app"
CONTENTS="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS/MacOS"
RES_DIR="$CONTENTS/Resources"

echo "[1/6] Building release executable via SwiftPM..."
BIN_PATH=$(swift build -c release --show-bin-path)
EXECUTABLE="$BIN_PATH/$PRODUCT_NAME"

if [[ ! -x "$EXECUTABLE" ]]; then
  echo "ERROR: Built executable not found at: $EXECUTABLE" >&2
  exit 1
fi

echo "[2/6] Preparing app bundle structure..."
rm -rf "$APP_DIR"
mkdir -p "$MACOS_DIR" "$RES_DIR"

echo "[3/6] Copying executable and resources..."
cp "$EXECUTABLE" "$MACOS_DIR/$PRODUCT_NAME"
chmod +x "$MACOS_DIR/$PRODUCT_NAME"

# Info.plist (still in ImageBatchWebPConverter folder)
SPM_PLIST="$REPO_ROOT/Sources/ImageBatchWebPConverter/Resources/Info.plist"
if [[ -f "$SPM_PLIST" ]]; then
  cp "$SPM_PLIST" "$CONTENTS/Info.plist"
else
  echo "ERROR: Info.plist not found at $SPM_PLIST" >&2
  exit 1
fi

# SwiftPM creates a resource bundle - copy resources from there
RESOURCE_BUNDLE="$BIN_PATH/SmartWebP_SmartWebP.bundle"
if [[ -d "$RESOURCE_BUNDLE" ]]; then
  echo "   Copying resources from bundle: $RESOURCE_BUNDLE"
  
  # App icon
  if [[ -f "$RESOURCE_BUNDLE/AppIcon.icns" ]]; then
    cp "$RESOURCE_BUNDLE/AppIcon.icns" "$RES_DIR/AppIcon.icns"
  fi
  
  # cwebp binary (bundled)
  if [[ -f "$RESOURCE_BUNDLE/cwebp" ]]; then
    cp "$RESOURCE_BUNDLE/cwebp" "$RES_DIR/cwebp"
    chmod +x "$RES_DIR/cwebp"
    echo "   ✓ Bundled cwebp"
  else
    echo "   WARNING: cwebp not found in bundle. App will fall back to system cwebp."
  fi
else
  echo "   WARNING: Resource bundle not found at $RESOURCE_BUNDLE"
fi

echo "[4/6] Ad-hoc code signing (optional)..."
if command -v codesign >/dev/null 2>&1; then
  # Ad-hoc sign to reduce launch warnings locally. For distribution, sign with a Developer ID cert.
  codesign --force --deep -s - "$APP_DIR" || true
fi

echo "[5/6] Validating bundle..."
if [[ ! -f "$CONTENTS/Info.plist" ]]; then
  echo "ERROR: Missing Info.plist in app bundle." >&2
  exit 1
fi
if [[ ! -x "$MACOS_DIR/$PRODUCT_NAME" ]]; then
  echo "ERROR: Missing main executable in app bundle." >&2
  exit 1
fi

echo "[6/6] Done. App created at: $APP_DIR"
echo "You can run it with: open \"$APP_DIR\""


