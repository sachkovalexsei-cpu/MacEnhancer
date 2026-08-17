#!/bin/bash

# ==============================================================================
# MacEnhancer Release Builder
# Builds, Signs (optional), Packages, and Prepares for GitHub Release
# ==============================================================================

set -e # Exit immediately if a command exits with a non-zero status

# --- Configuration ---
APP_NAME="MacEnhancer"
BUNDLE_ID="com.local.MacEnhancer"
VERSION="1.0.0"
BUILD_DIR="./build/release"
ARCHIVE_NAME="${APP_NAME}_${VERSION}.zip"
TEAM_ID="" # Set your Apple Team ID here if signing (e.g., "A1B2C3D4E5")
SIGN_IDENTITY="" # Set your Developer ID Application identity here if signing

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}🚀 Starting MacEnhancer Release Build...${NC}"

# 1. Clean previous builds
echo -e "${YELLOW}🧹 Cleaning build directory...${NC}"
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# 2. Build the Swift Package
# Note: Requires Swift 5.9+ and macOS SDK
echo -e "${YELLOW}🔨 Building Swift Package (Release Mode)...${NC}"
swift build -c release --arch arm64 --arch x86_64

# Determine the binary path based on architecture (universal or specific)
# For simplicity in this script, we assume the binary is in the default release location
# If building universal, swift might output to .build/release/MacEnhancer
BIN_PATH=".build/release/$APP_NAME"

if [ ! -f "$BIN_PATH" ]; then
    echo -e "${RED}❌ Error: Binary not found at $BIN_PATH${NC}"
    echo "Ensure you have run 'swift build -c release' successfully."
    exit 1
fi

# 3. Create App Bundle Structure
echo -e "${YELLOW}📦 Creating .app bundle structure...${NC}"
APP_BUNDLE="$BUILD_DIR/${APP_NAME}.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

mkdir -p "$MACOS_DIR"
mkdir -p "$RESOURCES_DIR"

# Copy Binary
cp "$BIN_PATH" "$MACOS_DIR/$APP_NAME"
chmod +x "$MACOS_DIR/$APP_NAME"

# Copy Info.plist (Assuming it exists in root or created below)
if [ -f "./Info.plist" ]; then
    cp "./Info.plist" "$CONTENTS_DIR/"
else
    echo -e "${YELLOW}⚠️ Info.plist not found in root. Creating a basic one...${NC}"
    cat > "$CONTENTS_DIR/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleVersion</key>
    <string>$VERSION</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF
fi

# Copy Entitlements (if exists)
if [ -f "./Entitlements.plist" ]; then
    cp "./Entitlements.plist" "$RESOURCES_DIR/"
fi

# 4. Code Signing (Optional)
if [ -n "$SIGN_IDENTITY" ] && [ -n "$TEAM_ID" ]; then
    echo -e "${YELLOW}🔐 Code Signing with Identity: $SIGN_IDENTITY${NC}"
    
    # Sign the binary
    codesign --force --options runtime --entitlements "./Entitlements.plist" \
        --sign "$SIGN_IDENTITY" "$MACOS_DIR/$APP_NAME"
    
    # Sign the bundle
    codesign --force --options runtime --entitlements "./Entitlements.plist" \
        --sign "$SIGN_IDENTITY" "$APP_BUNDLE"
    
    echo -e "${GREEN}✅ Code Signing Complete.${NC}"
else
    echo -e "${YELLOW}⚠️ Skipping Code Signing (No Identity/Team ID provided).${NC}"
    echo "   The app will run locally but may warn users on other machines."
fi

# 5. Create ZIP Archive
echo -e "${YELLOW}🗜️ Creating ZIP archive: $ARCHIVE_NAME${NC}"
cd "$BUILD_DIR"
zip -r --symlinks "$ARCHIVE_NAME" "${APP_NAME}.app"
cd - > /dev/null

# 6. Generate Checksums
echo -e "${YELLOW}🔑 Generating SHA256 checksum...${NC}"
shasum -a 256 "$BUILD_DIR/$ARCHIVE_NAME" > "$BUILD_DIR/checksums.txt"

# 7. Output Summary
echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}✅ BUILD SUCCESSFUL${NC}"
echo -e "${GREEN}============================================${NC}"
echo "App Location: $APP_BUNDLE"
echo "Release Zip:  $BUILD_DIR/$ARCHIVE_NAME"
echo "Checksums:    $BUILD_DIR/checksums.txt"
echo ""
echo -e "${YELLOW}Next Steps:${NC}"
echo "1. Test the app in $APP_BUNDLE by double-clicking it."
echo "2. If testing passes, upload '$ARCHIVE_NAME' to GitHub Releases."
echo "3. Command: gh release create v$VERSION $BUILD_DIR/$ARCHIVE_NAME --title \"v$VERSION\" --notes \"Release notes here\""
echo ""
