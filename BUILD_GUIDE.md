# Build Guide: Creating a Standalone .app

## ✅ Completed Setup

Your app is now configured to build as a **double-clickable .app bundle** without requiring Xcode!

### What Was Changed

1. **Bundle-aware cwebp lookup** (`Sources/ImageBatchWebPConverter/Views/ContentView.swift`)
   - Searches `Bundle.main` (for .app bundles)
   - Searches `Bundle.module` (for SwiftPM resource bundles)
   - Falls back to system paths (`/opt/homebrew/bin/cwebp`, `/usr/local/bin/cwebp`, etc.)

2. **Updated Info.plist** (`Sources/ImageBatchWebPConverter/Resources/Info.plist`)
   - Added `CFBundleExecutable` key pointing to the main executable
   - Added `NSPrincipalClass` to specify `NSApplication` as the app class

3. **Packaging script** (`scripts/package_app.sh`)
   - Builds release binary via SwiftPM
   - Assembles proper `.app` bundle structure
   - Copies resources from SwiftPM resource bundle
   - Sets executable permissions
   - Ad-hoc signs for local use

## 🚀 Building the App

### One-Command Build

```bash
./scripts/package_app.sh
```

This will:
- Compile the release build
- Package everything into `dist/ImageBatchWebPConverter.app`
- Sign it for local use

### Launch the App

```bash
open dist/ImageBatchWebPConverter.app
```

Or just **double-click** `ImageBatchWebPConverter.app` in Finder!

## 📦 Distribution

### For Local Testing
The ad-hoc signed app works on your Mac. If Gatekeeper warns on first launch:
- Right-click → Open
- Or: `xattr -cr dist/ImageBatchWebPConverter.app`

### For Public Distribution

1. **Get a Developer ID certificate** from Apple Developer Portal

2. **Sign with Developer ID:**
   ```bash
   codesign --force --deep --options runtime \
     -s "Developer ID Application: Your Name (TEAMID)" \
     dist/ImageBatchWebPConverter.app
   ```

3. **Create distributable archive:**
   ```bash
   # DMG (recommended)
   hdiutil create -volname "ImageBatchWebPConverter" \
     -srcfolder dist/ImageBatchWebPConverter.app \
     -ov -format UDZO ImageBatchWebPConverter.dmg
   
   # Or ZIP
   ditto -c -k --keepParent dist/ImageBatchWebPConverter.app ImageBatchWebPConverter.zip
   ```

4. **Notarize** (required for distribution):
   ```bash
   xcrun notarytool submit ImageBatchWebPConverter.dmg \
     --apple-id your@email.com \
     --team-id TEAMID \
     --password <app-specific-password> \
     --wait
   
   # Staple the notarization ticket
   xcrun stapler staple ImageBatchWebPConverter.dmg
   ```

## 🔧 Development Workflow

### Using SwiftPM (command line)
```bash
swift run ImageBatchWebPConverter
```

### Using Xcode
Open `ImageBatchWebPConverter.xcodeproj` and build normally. The Xcode project has its own setup and doesn't use the packaging script.

### Updating the Icon
Replace `Sources/ImageBatchWebPConverter/Resources/AppIcon.icns` and rebuild.

### Updating cwebp
Replace `Sources/ImageBatchWebPConverter/Resources/cwebp` with a newer version and rebuild.

## 📂 Bundle Structure

```
ImageBatchWebPConverter.app/
├── Contents/
│   ├── Info.plist
│   ├── MacOS/
│   │   └── ImageBatchWebPConverter (executable)
│   ├── Resources/
│   │   ├── AppIcon.icns
│   │   └── cwebp (WebP encoder binary)
│   └── _CodeSignature/
│       └── CodeResources
```

## 🐛 Troubleshooting

### App won't open
```bash
# Check code signature
codesign -dv dist/ImageBatchWebPConverter.app

# Remove quarantine attribute
xattr -cr dist/ImageBatchWebPConverter.app
```

### "cwebp not found" error
The bundled `cwebp` should be copied automatically. If missing:
1. Check `Sources/ImageBatchWebPConverter/Resources/cwebp` exists
2. Ensure it has execute permissions: `chmod +x Sources/ImageBatchWebPConverter/Resources/cwebp`
3. Rebuild: `./scripts/package_app.sh`

### Swift build fails
```bash
# Clean build artifacts
swift package clean

# Rebuild
swift build -c release --arch arm64
```

## 🎯 Next Steps

- **Test the app** on your Mac
- **Share the .app** with others (after signing/notarizing for wider distribution)
- **Create a DMG** for professional distribution
- **Submit to Mac App Store** (requires additional setup)

---

**Note:** You can now distribute your app to others without them needing to install Swift, Xcode, or run terminal commands!

