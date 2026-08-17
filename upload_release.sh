#!/bin/bash

# ==============================================================================
# GitHub Release Uploader
# Creates a release on GitHub and uploads the built artifact
# ==============================================================================

set -e

APP_NAME="MacEnhancer"
VERSION="1.0.0"
BUILD_DIR="./build/release"
ARCHIVE_NAME="${APP_NAME}_${VERSION}.zip"
REPO_OWNER="" # Set your GitHub username
REPO_NAME="MacEnhancer" # Set your repo name

echo "🚀 Creating GitHub Release for $APP_NAME v$VERSION..."

# Check if gh CLI is installed
if ! command -v gh &> /dev/null; then
    echo "❌ GitHub CLI (gh) not found. Please install it:"
    echo "   brew install gh"
    exit 1
fi

# Check if archive exists
if [ ! -f "$BUILD_DIR/$ARCHIVE_NAME" ]; then
    echo "❌ Archive not found: $BUILD_DIR/$ARCHIVE_NAME"
    echo "   Please run ./release.sh first."
    exit 1
fi

# Check if logged in to GitHub
if ! gh auth status &> /dev/null; then
    echo "⚠️ Not logged in to GitHub. Authenticating..."
    gh auth login
fi

# Create Release
echo "📝 Creating release v$VERSION..."
gh release create "v$VERSION" \
    "$BUILD_DIR/$ARCHIVE_NAME" \
    --repo "$REPO_OWNER/$REPO_NAME" \
    --title "MacEnhancer v$VERSION" \
    --notes "## What's New in v$VERSION

### Features
- ✅ Safe Finder enhancements (show hidden files, path bar, status bar)
- ✅ Dock customization (auto-hide delay, magnification)
- ✅ Screenshot settings (format, location, shadows)
- ✅ Keyboard and trackpad improvements
- ✅ Accessibility toggles (dark mode, reduce motion)
- ✅ System health dashboard
- ✅ Backup and restore system
- ✅ Activity logging

### Safety Features
- All tweaks are fully reversible
- Automatic backups before changes
- Risk level indicators
- Command preview before execution
- No destructive operations

### Compatibility
- macOS 12 Monterey
- macOS 13 Ventura  
- macOS 14 Sonoma
- macOS 15 Sequoia
- Future macOS versions

### Installation
1. Download MacEnhancer_${VERSION}.zip
2. Extract the archive
3. Move MacEnhancer.app to Applications folder
4. Right-click > Open (first time only due to unsigned app)

**Note**: This is an unsigned build for testing. For production, code signing and notarization are required.

### Feedback
Report issues on GitHub Issues." \
    --draft \
    --verify-tag

echo ""
echo "✅ Release created successfully!"
echo "🔗 View at: https://github.com/$REPO_OWNER/$REPO_NAME/releases/tag/v$VERSION"
echo ""
echo "⚠️ Release is in DRAFT mode. Go to GitHub to publish it."
