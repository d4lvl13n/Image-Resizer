# Building the .app Without Xcode

This directory contains scripts to package `ImageBatchWebPConverter` as a standalone macOS `.app` bundle using only SwiftPM (no Xcode required).

## Quick Start

```bash
# Build and package the app
./scripts/package_app.sh

# Launch the app
open dist/ImageBatchWebPConverter.app
```

## What the Script Does

1. **Builds** the release executable via `swift build -c release --arch arm64`
2. **Creates** the app bundle structure (`Contents/MacOS`, `Contents/Resources`)
3. **Copies** the executable, Info.plist, AppIcon.icns, and bundled `cwebp` binary
4. **Sets** executable permissions on the main binary and `cwebp`
5. **Signs** the app with an ad-hoc signature for local use
6. **Validates** the bundle structure

## Output

The packaged app is created at:
```
dist/ImageBatchWebPConverter.app
```

## Distribution

For distribution outside your Mac:

1. **Sign with Developer ID:**
   ```bash
   codesign --force --deep --options runtime \
     -s "Developer ID Application: Your Name (TEAMID)" \
     dist/ImageBatchWebPConverter.app
   ```

2. **Notarize** (required for distribution):
   ```bash
   # Create a DMG or ZIP
   ditto -c -k --keepParent dist/ImageBatchWebPConverter.app ImageBatchWebPConverter.zip
   
   # Submit for notarization
   xcrun notarytool submit ImageBatchWebPConverter.zip \
     --apple-id your@email.com \
     --team-id TEAMID \
     --wait
   
   # Staple the ticket
   xcrun stapler staple dist/ImageBatchWebPConverter.app
   ```

## Requirements

- macOS with Swift toolchain installed
- Xcode Command Line Tools (for `codesign`)
- The bundled `cwebp` binary in `Sources/ImageBatchWebPConverter/Resources/`

## Troubleshooting

**"The application cannot be opened"**
- Right-click the app → Open (first time only)
- Or: `xattr -cr dist/ImageBatchWebPConverter.app`

**"cwebp not found" error**
- Ensure `Sources/ImageBatchWebPConverter/Resources/cwebp` exists and is executable
- Or install WebP tools: `brew install webp`

**Missing icon**
- Check that `AppIcon.icns` is in `Sources/ImageBatchWebPConverter/Resources/`

