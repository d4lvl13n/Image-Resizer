#!/bin/zsh
set -euo pipefail

# Prepare app for distribution (removes quarantine, creates ZIP)

SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
APP_PATH="$REPO_ROOT/dist/SmartWebP.app"
OUTPUT_DIR="$REPO_ROOT/dist"
ZIP_NAME="SmartWebP.zip"

if [[ ! -d "$APP_PATH" ]]; then
  echo "ERROR: App not found at $APP_PATH"
  echo "Please run ./scripts/package_app.sh first"
  exit 1
fi

echo "[1/4] Removing quarantine attributes..."
xattr -cr "$APP_PATH"

echo "[2/4] Verifying app structure..."
if [[ ! -f "$APP_PATH/Contents/MacOS/SmartWebP" ]]; then
  echo "ERROR: Main executable not found"
  exit 1
fi

if [[ ! -f "$APP_PATH/Contents/Resources/cwebp" ]]; then
  echo "WARNING: cwebp binary not found - app may not work properly"
fi

echo "[3/4] Creating ZIP archive..."
cd "$OUTPUT_DIR"
rm -f "$ZIP_NAME"
zip -r -q "$ZIP_NAME" ImageBatchWebPConverter.app

echo "[4/4] Done!"
echo ""
echo "✅ Distribution package ready:"
echo "   $OUTPUT_DIR/$ZIP_NAME"
echo ""
echo "📦 Size: $(du -h "$ZIP_NAME" | cut -f1)"
echo ""
echo "⚠️  IMPORTANT - Instructions pour l'utilisateur:"
echo "   1. Décompresser le ZIP"
echo "   2. Clic droit sur SmartWebP.app → Ouvrir"
echo "   3. Confirmer 'Ouvrir' dans le dialogue de sécurité"
echo "   4. L'app fonctionnera normalement après"
echo ""
echo "💡 Pour une distribution professionnelle (sans avertissement):"
echo "   - Obtenir un certificat Developer ID d'Apple"
echo "   - Signer et notariser l'app (voir BUILD_GUIDE.md)"

