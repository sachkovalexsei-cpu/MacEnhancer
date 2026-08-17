# MacEnhancer

[![macOS](https://img.shields.io/badge/macOS-12+-blue.svg)](https://developer.apple.com/macos/)
[![Swift](https://img.shields.io/badge/Swift-5.9-orange.svg)](https://swift.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Build](https://github.com/YOUR_USERNAME/MacEnhancer/actions/workflows/swift-test.yml/badge.svg)](https://github.com/YOUR_USERNAME/MacEnhancer/actions)

**MacEnhancer** is a safe, transparent macOS utility that helps you customize hidden system preferences through a beautiful, reversible GUI. No hacking, no security bypasses—just legitimate system tweaks with full control.

![macOS 12 Monterey](https://img.shields.io/badge/-Monterey-lightgrey) 
![macOS 13 Ventura](https://img.shields.io/badge/-Ventura-lightgrey) 
![macOS 14 Sonoma](https://img.shields.io/badge/-Sonoma-lightgrey) 
![macOS 15 Sequoia](https://img.shields.io/badge/-Sequoia-lightgrey)

## ✨ Features

### 📁 Finder Enhancements
- Show/hide hidden files (`AppleShowAllFiles`)
- Show/hide filename extensions
- Toggle path bar and status bar
- Show Library folder
- Open folders in tabs vs new windows
- Disable extension change warnings
- Desktop icon visibility (disks, external drives, servers)

### 🚀 Dock & Mission Control
- Auto-hide Dock toggle
- Adjust auto-hide delay (advanced)
- Magnification on/off
- Minimize animation styles
- Show/hide recent apps
- Mission Control grouping options

### 📸 Screenshots
- Change save location (custom folder picker)
- Format selection: PNG, JPG, PDF, TIFF, BMP
- Toggle thumbnail preview
- Enable/disable shadows
- Custom filename prefix

### ⌨️ Keyboard & Input
- Key repeat rate adjustment
- Delay until repeat
- Full keyboard access toggle
- Function key behavior

### ♿ Accessibility & Visual
- Dark mode toggle
- Reduce motion
- Reduce transparency
- Increase contrast
- Cursor size adjustment

### 🔋 System Health Dashboard
- macOS version
- Chip type (Apple Silicon/Intel)
- RAM amount
- Disk space
- Battery cycle count (if available)
- Uptime

### 🛡️ Safety First
- **All tweaks are reversible** with one click
- **Automatic backups** before every change
- **Risk level badges** (Safe / Low / Moderate / Advanced)
- **Command preview** shows exact terminal command
- **Undo All Changes** button for emergency reset
- **No destructive operations** (no `rm -rf`, no SIP disabling)

## 📥 Installation

### Option 1: Download Release (Recommended)

1. Go to [Releases](https://github.com/YOUR_USERNAME/MacEnhancer/releases)
2. Download `MacEnhancer_1.0.0.zip`
3. Extract the archive
4. Move `MacEnhancer.app` to your Applications folder
5. **First launch**: Right-click > Open (to bypass unsigned app warning)

### Option 2: Build from Source

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/MacEnhancer.git
cd MacEnhancer

# Build release binary
swift build -c release --arch arm64 --arch x86_64

# Create app bundle
mkdir -p MacEnhancer.app/Contents/MacOS
cp .build/release/MacEnhancer MacEnhancer.app/Contents/MacOS/
cp Info.plist MacEnhancer.app/Contents/

# Run the app
open MacEnhancer.app
```

## 🚀 Quick Start

1. **Launch MacEnhancer**
2. **Complete Onboarding** (choose Simple or Advanced mode)
3. **Browse Categories** in the sidebar
4. **Toggle Features** - each card explains what it does
5. **Create Backup** - automatic before changes, manual anytime
6. **Undo if Needed** - revert any tweak instantly

## 🔧 Available Tweaks

| Category | Count | Risk Level |
|----------|-------|------------|
| Finder | 7 | Safe |
| Dock | 7 | Safe-Low |
| Screenshots | 6 | Safe |
| Keyboard | 5 | Safe-Low |
| Accessibility | 6 | Safe |
| System Info | 8 | Safe |

*See full list in the app's Dashboard.*

## ⚠️ Important Notes

### Security & Permissions
- This app does **NOT** require Administrator privileges for most features
- Some advanced tweaks may show the command for you to run manually in Terminal
- The app respects macOS security (SIP, Gatekeeper, TCC)
- No telemetry, analytics, or data collection

### Compatibility
- ✅ macOS 12 Monterey
- ✅ macOS 13 Ventura
- ✅ macOS 14 Sonoma
- ✅ macOS 15 Sequoia
- ⚠️ Some features may not work on future macOS versions (graceful degradation)

### Code Signing
The pre-built releases are **unsigned** for testing purposes. For production use:
1. Obtain an Apple Developer ID
2. Code sign the app
3. Notarize with Apple
4. Staple the ticket

See [`BUILDING.md`](BUILDING.md) for detailed signing instructions.

## 🆘 Troubleshooting

### App won't open
- Right-click > Open to bypass Gatekeeper
- Go to System Settings > Privacy & Security > Allow

### Tweak doesn't apply
- Check if feature is supported on your macOS version
- Some tweaks require Finder restart (app will prompt)
- Check Logs tab for error details

### Want to undo everything?
- Click **"Undo All Changes"** in the toolbar
- Or go to Backup tab and restore latest snapshot

## 🏗️ Building for Release

```bash
# Quick build
./release.sh

# Upload to GitHub (configure first)
./upload_release.sh
```

See [`BUILDING.md`](BUILDING.md) for complete build, signing, and notarization instructions.

## 📁 Project Structure

```
MacEnhancer/
├── .github/workflows/     # CI/CD actions
├── MacEnhancer/
│   ├── Sources/
│   │   ├── Models.swift          # Core data models
│   │   ├── FinderTweaks.swift    # Finder-related tweaks
│   │   ├── DockTweaks.swift      # Dock tweaks
│   │   ├── ScreenshotTweaks.swift # Screenshot settings
│   │   ├── CommandRunner.swift   # Safe command execution
│   │   ├── TweakManager.swift    # Central management
│   │   ├── BackupManager.swift   # Backup/restore system
│   │   ├── AppState.swift        # Global state
│   │   └── Views/                # SwiftUI views
│   └── Package.swift             # Swift package manifest
├── BUILDING.md              # Build instructions
├── Info.plist               # App metadata
├── Entitlements.plist       # Security entitlements
├── release.sh               # Build script
├── upload_release.sh        # GitHub release script
├── README.md                # This file
└── LICENSE                  # MIT License
```

## 🤝 Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Ensure all tweaks are safe and reversible
4. Add tests where applicable
5. Submit a Pull Request

## 📄 License

MIT License - See [LICENSE](LICENSE) file.

## ⚖️ Disclaimer

This software is provided "as is" without warranty. While all efforts are made to ensure safety:
- Always create backups before making system changes
- Understand what each tweak does before applying
- The authors are not responsible for any issues arising from use
- Do not use in production environments without thorough testing

## 🙏 Acknowledgments

Built with Swift and SwiftUI. Inspired by the need for transparent, safe macOS customization tools.

---

**Made with ❤️ for the Mac community**

[Report Issue](https://github.com/YOUR_USERNAME/MacEnhancer/issues) • [Request Feature](https://github.com/YOUR_USERNAME/MacEnhancer/issues)
