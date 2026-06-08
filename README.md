# SmartWebP

A powerful macOS application for batch converting and optimizing images to WebP format with AI-powered quality optimization.

> 🌐 Official website: **[smartwebp.com](https://smartwebp.com)**

![App Screenshot](screenshots/main-window.png)

## Features

- **Smart Optimization**: AI-powered image analysis for optimal quality settings
- **Batch Processing**: Convert multiple images at once
- **Side-by-Side Comparison**: Compare original and optimized images
- **Quality Presets**: Choose from multiple optimization presets
  - Maximum Quality (1MB target)
  - Balanced (500KB target)
  - Aggressive Compression (200KB target)
  - Custom size target
- **Content-Aware**: Automatically adjusts settings based on image content type
- **Real-Time Preview**: See the results immediately
- **Progress Tracking**: Monitor conversion progress and results
- **History**: Keep track of processed images and their optimization results
- **Self-Contained**: Includes bundled cwebp binary (no Homebrew required)

## Requirements

- macOS 13.0 or later
- Apple Silicon (M1/M2/M3) or Intel Mac

## Installation

### Option 1: Download Pre-built App (Easiest)

1. Download `SmartWebP.zip` from [smartwebp.com](https://smartwebp.com)
2. Unzip the file
3. **Right-click** on `SmartWebP.app` → Click **"Open"**
4. Confirm "Open" in the security dialog
5. The app will launch!

> ⚠️ **Important**: Use "Right-click → Open" for first launch to bypass Gatekeeper.

### Option 2: Build from Source

```bash
# Clone the repository
git clone https://github.com/yourusername/SmartWebP.git
cd SmartWebP

# Build with Swift Package Manager
swift build -c release

# Package the app
./scripts/package_app.sh

# Your app is ready at: dist/SmartWebP.app
```

## Usage

1. Launch SmartWebP
2. Drag and drop images or select a folder
3. Choose output folder (optional)
4. Configure optimization settings:
   - Enable Smart Optimization for AI-powered quality
   - Choose a preset or set custom target size
   - Adjust target width if needed
5. Click "Convert to .webp" to start
6. Review results in the comparison view

## Building & Distribution

### Quick Build
```bash
./scripts/package_app.sh
```

### Distribution Package
```bash
./scripts/prepare_for_distribution.sh
```

See [BUILD_GUIDE.md](BUILD_GUIDE.md) for detailed build instructions and [GUIDE_VENTE.md](GUIDE_VENTE.md) for distribution options.

## Why WebP?

- 📉 **25-35% smaller** than JPG/PNG
- ⚡ **Faster** website loading
- 🎯 **Better SEO** (Google Core Web Vitals)
- 🖼️ **Same quality** with modern compression

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Uses [cwebp](https://developers.google.com/speed/webp/docs/cwebp) for WebP conversion
- Built with SwiftUI and Vision framework
- Powered by Apple's Vision framework for AI image analysis