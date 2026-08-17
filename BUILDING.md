# Building and Distributing MacEnhancer

This guide covers building, code signing, notarization, and distribution for MacEnhancer.

## Prerequisites

- macOS 12+ with Xcode Command Line Tools installed
- Swift 5.9 or later (`swift --version`)
- Apple Developer ID (for signing/notarization)
- GitHub CLI `gh` (optional, for uploading releases)

## Quick Build (Development)

```bash
# Build debug version
swift build

# Binary location: .build/debug/MacEnhancer
```

## Release Build

### Option A: Using the Build Script

```bash
# Edit release.sh to add your Team ID and Signing Identity if needed
nano release.sh

# Run the script
./release.sh
```

This will:
1. Clean previous builds
2. Build universal binary (arm64 + x86_64)
3. Create .app bundle structure
4. Code sign (if credentials provided)
5. Create ZIP archive
6. Generate checksums

Output: `build/release/MacEnhancer_1.0.0.zip`

### Option B: Manual Build

```bash
# Build release universal binary
swift build -c release --arch arm64 --arch x86_64

# Create app bundle manually
mkdir -p MacEnhancer.app/Contents/MacOS
cp .build/release/MacEnhancer MacEnhancer.app/Contents/MacOS/
cp Info.plist MacEnhancer.app/Contents/

# Test the app
open MacEnhancer.app
```

## Code Signing (Required for Distribution)

### 1. Get Your Developer ID

1. Go to [Apple Developer Portal](https://developer.apple.com/account)
2. Create a "Developer ID Application" certificate
3. Install it in your Keychain

### 2. Find Your Identity

```bash
# List available signing identities
security find-identity -v -s "Developer ID Application"
```

Example output:
```
  1) ABCDEF123456789... "Developer ID Application: Your Name (TEAM123456)"
```

### 3. Update Entitlements.plist

Ensure `Entitlements.plist` has appropriate permissions:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>com.apple.security.app-sandbox</key>
    <false/>
    <key>com.apple.security.files.user-selected.read-write</key>
    <true/>
    <key>com.apple.security.network.client</key>
    <true/>
</dict>
</plist>
```

### 4. Sign the App

```bash
IDENTITY="Developer ID Application: Your Name (TEAM123456)"

# Sign the binary
codesign --force --options runtime \
  --entitlements Entitlements.plist \
  --sign "$IDENTITY" \
  MacEnhancer.app/Contents/MacOS/MacEnhancer

# Sign the bundle
codesign --force --options runtime \
  --entitlements Entitlements.plist \
  --sign "$IDENTITY" \
  MacEnhancer.app
```

### 5. Verify Signature

```bash
codesign --verify --verbose MacEnhancer.app
```

## Notarization (Required for macOS 14+)

Notarization is Apple's security review process for apps distributed outside the Mac App Store.

### 1. Create App-Specific Password

1. Go to [appleid.apple.com](https://appleid.apple.com)
2. Sign in with your Apple ID
3. Security > App-Specific Passwords
4. Generate a new password for "MacEnhancer Notarization"

### 2. Submit for Notarization

```bash
xcrun notarytool submit MacEnhancer.app \
  --apple-id "your@email.com" \
  --team-id "YOUR_TEAM_ID" \
  --password "app-specific-password" \
  --wait
```

### 3. Staple the Ticket

Once approved:

```bash
xcrun stapler staple MacEnhancer.app
```

### 4. Verify Notarization

```bash
spctl --assess --type execute --verbose MacEnhancer.app
```

Should return: `MacEnhancer.app: accepted`

## Creating DMG Installer (Optional)

For a more professional distribution:

```bash
# Install create-dmg (requires Homebrew)
brew install create-dmg

# Create DMG
create-dmg \
  --volname "MacEnhancer" \
  --window-pos 200 120 \
  --window-size 600 400 \
  --icon-size 100 \
  --app-drop-link 400 200 \
  "MacEnhancer_1.0.0.dmg" \
  "MacEnhancer.app"
```

Or manually:
1. Open Disk Utility
2. File > New Image > Blank Image
3. Format: Mac OS Extended (Journaled)
4. Copy MacEnhancer.app into mounted volume
5. Create alias to Applications folder
6. Eject and convert to compressed DMG

## GitHub Release

### Using the Upload Script

```bash
# Edit upload_release.sh with your GitHub username
nano upload_release.sh

# Run the script
./upload_release.sh
```

### Manual Upload

```bash
# Authenticate with GitHub
gh auth login

# Create release
gh release create v1.0.0 \
  build/release/MacEnhancer_1.0.0.zip \
  --title "MacEnhancer v1.0.0" \
  --notes "Release notes here" \
  --draft
```

Then go to GitHub to publish the draft release.

## Testing Before Release

### 1. Test on Clean macOS

Use a VM or secondary Mac without your developer tools:

```bash
# Download the ZIP from GitHub
# Extract and move to Applications
# Try to open - should work without warnings if properly signed/notarized
```

### 2. Gatekeeper Test

```bash
# Remove quarantine attribute (simulates fresh download)
xattr -d com.apple.quarantine MacEnhancer.app

# Or test with quarantine
xattr -w com.apple.quarantine "test" MacEnhancer.app
spctl --assess --type execute MacEnhancer.app
```

### 3. Functionality Testing

Test all major features:
- [ ] Finder tweaks apply and revert
- [ ] Dock changes visible
- [ ] Screenshot settings work
- [ ] Backup created successfully
- [ ] Restore from backup works
- [ ] Undo All Changes functions
- [ ] Logs recorded properly

## Troubleshooting

### "App can't be opened because it's from an unidentified developer"

**Solution**: Right-click > Open, or go to System Settings > Privacy & Security > Allow.

For distribution: Ensure proper code signing and notarization.

### "The app is damaged and can't be opened"

Usually means signature is invalid or notarization failed.

**Solution**:
```bash
# Re-sign and notarize
codesign --force --options runtime --sign "$IDENTITY" MacEnhancer.app
xcrun notarytool submit MacEnhancer.app --apple-id "..." --team-id "..." --password "..." --wait
xcrun stapler staple MacEnhancer.app
```

### Notarization Rejected

Check the detailed report:

```bash
xcrun notarytool log <submission-id> \
  --apple-id "..." \
  --team-id "..." \
  --password "..."
```

Common issues:
- Missing entitlements
- Hardened runtime issues
- Private API usage (not applicable here)

## Distribution Checklist

Before publishing:

- [ ] Build succeeds without errors
- [ ] App runs locally
- [ ] Code signed with Developer ID
- [ ] Notarization successful
- [ ] Ticket stapled
- [ ] Tested on clean macOS installation
- [ ] All tweaks tested and working
- [ ] Backup/restore tested
- [ ] README updated
- [ ] CHANGELOG updated
- [ ] Version number incremented
- [ ] GitHub release created
- [ ] DMG or ZIP created
- [ ] Checksums generated

## Automated CI/CD (Future Enhancement)

Consider using GitHub Actions for automated builds:

```yaml
# .github/workflows/build.yml
name: Build Release

on:
  push:
    tags: ['v*']

jobs:
  build:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v3
      - name: Build
        run: ./release.sh
      - name: Upload
        uses: softprops/action-gh-release@v1
        with:
          files: build/release/*.zip
```

## Support

For issues:
- Check logs in the app
- Review troubleshooting section in README
- Open GitHub issue with macOS version and error details

---

**Happy Building! 🚀**
