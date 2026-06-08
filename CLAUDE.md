# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

ImageBatchWebPConverter is a macOS SwiftUI application for batch converting images to WebP format with AI-powered quality optimization using Apple's Vision framework. The app bundles its own `cwebp` binary and requires no external dependencies.

**Stack**: Swift 5.9, SwiftUI, macOS 13+, Vision framework, SwiftPM

## Build Commands

```bash
# Debug build
swift build

# Release build
swift build -c release --arch arm64

# Run from CLI
swift run ImageBatchWebPConverter

# Package as standalone .app bundle (outputs to dist/)
./scripts/package_app.sh

# Launch packaged app
open dist/ImageBatchWebPConverter.app

# Clean build
swift package clean
```

If Gatekeeper blocks the app: `xattr -cr dist/ImageBatchWebPConverter.app`

## Architecture

### Module Structure (Package.swift)

The project uses SwiftPM with modular targets:
- **Models** → Pure data types (OptimizationPreset, ImageContentType, ComparisonMode, OutputConflictPolicy)
- **Utils** → Business logic depending on Models (ImageAnalyzer, ColorAnalyzer, LicenseManager, WindowManager)
- **Components** → Reusable UI components depending on Utils and Models
- **ImageBatchWebPConverter** (executable) → Main app, Views, entry point

Dependency chain: Models ← Utils ← Components ← Main app

### Source Layout

```
Sources/ImageBatchWebPConverter/
├── App.swift              # @main SwiftUI entry point
├── AppDelegate.swift      # Window lifecycle
├── Models/                # Data models (4 files)
├── Utils/                 # Business logic, Vision integration
├── Components/            # Reusable UI (ImageView, StatCard, etc.)
├── Views/                 # Main screens (~23 files)
├── Comparison/            # Comparison window views
├── Statistics/            # Statistics panel
└── Resources/             # cwebp binary, AppIcon.icns, Info.plist
```

### Key Files

- **ContentView.swift** - Main orchestrator, image conversion logic, state management (~900 lines)
- **ImageAnalyzer.swift** - Vision framework integration for content-aware quality analysis
- **LicenseManager.swift** - Trial/license system with keychain storage
- **WindowManager.swift** - Manages comparison window lifecycle

### State Management

- `@State` for local UI state
- `@StateObject` for singletons (LicenseManager, WindowManager)
- `@AppStorage` for persistent user preferences
- No ViewModels yet - business logic lives in Views

### Concurrency Pattern

Uses Swift async/await throughout:
- `Task { }` for async operations
- `DispatchQueue` for heavy image processing
- `@MainActor` for UI updates
- `Sendable` conformance for thread safety

## WebP Conversion

The app uses a bundled `cwebp` binary (not Homebrew). Binary lookup order:
1. `Bundle.main` (for .app bundles)
2. `Bundle.module` (for SwiftPM resource bundles)
3. System paths (`/opt/homebrew/bin/cwebp`, `/usr/local/bin/cwebp`)

## SwiftUI Notes

### Material Handling

Materials (`regularMaterial`, `ultraThinMaterial`) require `AnyShapeStyle` pattern for conditional usage:
```swift
RoundedRectangle(cornerRadius: 12).fill(AnyShapeStyle(.regularMaterial))
```

### Window Management

Comparison window is created after first image processes via `WindowManager.shared`. Uses `NSWindow` directly for multi-window support.

## Known Technical Debt

- ContentView contains significant business logic that could move to a ViewModel
- No test infrastructure (Tests/ directory doesn't exist)
- Some component duplication between Components/ and Views/
