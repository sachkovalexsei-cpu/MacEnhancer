# MacEnhancer

A safe, transparent, and reversible macOS utility for advanced preferences. Compatible with macOS 12 (Monterey) through macOS 27+.

## Features

- **Safe & Reversible**: Every tweak is fully documented and can be undone with one click
- **Transparent**: See exactly what commands are being executed
- **Automatic Backups**: Changes are backed up before applying
- **Risk Levels**: Clear warnings for tweaks that require extra caution
- **Simple & Advanced Modes**: Choose your experience level

## Categories

### Finder Tweaks
- Show hidden files
- Show path bar and status bar
- Show filename extensions
- Open folders in tabs
- Show Library folder

### Dock Tweaks
- Auto-hide Dock
- Reduce Dock delay
- Enable magnification
- Minimize into app icon
- Show recent applications
- Mission Control settings

### Screenshot Tweaks
- Change save location
- Change file format (PNG, JPG, PDF, TIFF, BMP)
- Disable thumbnail preview
- Disable drop shadow
- Custom filename prefix

## Safety Promise

MacEnhancer:
- ✅ Only uses documented macOS APIs
- ✅ Never modifies system files
- ✅ Never disables security features (SIP, Gatekeeper, FileVault)
- ✅ Creates backups before changes
- ✅ Provides full command transparency
- ✅ Allows instant undo of all changes

## System Requirements

- macOS 12 (Monterey) or later
- Compatible with Intel and Apple Silicon Macs
- Tested on macOS 12, 13, 14, 15

## Installation

```bash
git clone https://github.com/yourusername/macenhancer.git
cd macenhancer
swift build
```

## Usage

1. Launch the app
2. Complete the onboarding to choose Simple or Advanced mode
3. Browse categories in the sidebar
4. Toggle tweaks on/off - changes are applied immediately
5. Use "Undo All" to revert everything at once

## Project Structure

```
MacEnhancer/
├── Package.swift           # Swift package manifest
├── Sources/
│   ├── App/
│   │   └── MacEnhancerApp.swift    # Main app entry point
│   ├── Models/
│   │   ├── Models.swift            # Core data models
│   │   ├── FinderTweaks.swift      # Finder-related tweaks
│   │   ├── DockTweaks.swift        # Dock/Mission Control tweaks
│   │   └── ScreenshotTweaks.swift  # Screenshot tweaks
│   ├── Services/
│   │   ├── AppState.swift          # Global app state
│   │   ├── TweakManager.swift      # Tweak management
│   │   ├── BackupManager.swift     # Backup/restore
│   │   ├── LogManager.swift        # Activity logging
│   │   └── CommandRunner.swift     # Safe command execution
│   ├── Views/
│   │   ├── ContentView.swift       # Main UI layout
│   │   ├── DashboardView.swift     # Home dashboard
│   │   ├── CategoryView.swift      # Category listings
│   │   ├── TweakCardView.swift     # Individual tweak cards
│   │   ├── OnboardingView.swift    # First-time user flow
│   │   ├── BackupView.swift        # Backup management
│   │   ├── LogsView.swift          # Activity logs
│   │   ├── TroubleshootingView.swift # Help & FAQ
│   │   └── ComingSoonView.swift    # Placeholder view
│   └── Components/
│       └── TweakCardView.swift     # Reusable components
├── Resources/                      # App resources
└── Tests/                          # Unit tests
```

## Architecture

- **MVVM Pattern**: Clean separation of concerns
- **SwiftUI**: Modern declarative UI
- **Async/Await**: Modern concurrency
- **Protocol-Oriented**: Flexible tweak system

## Security

All commands are validated before execution:
- Dangerous patterns are blocked
- Commands are logged
- User confirmation required for risky operations
- No sudo/admin access needed for most tweaks

## Contributing

Contributions welcome! Please ensure:
- All tweaks are reversible
- Commands are documented
- Risk levels are appropriate
- Testing on multiple macOS versions

## License

MIT License - see LICENSE file for details

## Disclaimer

Use at your own risk. While MacEnhancer is designed to be safe, always create a Time Machine backup before making system changes.

## Support

For issues and questions:
- Check the Troubleshooting section in-app
- View activity logs for error details
- Contact support via the app

---

Built with ❤️ for the Mac community
