#!/bin/bash
#
# build_dmg.sh - Automated DMG build script for ACrawler
#
# This script automates the process of building a macOS DMG from the Python application.
#
# Usage: ./build_dmg.sh
#
# Requirements:
#   - macOS with Python 3.8+
#   - Xcode Command Line Tools
#   - Homebrew (for create-dmg tool)
#
# Author: MiniMax Agent
# Date: April 2026
#

set -e  # Exit on error

# Configuration
APP_NAME="ACrawler"
APP_VERSION="1.0.0"
DMG_NAME="${APP_NAME}-${APP_VERSION}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Print functions
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if running on macOS
check_macos() {
    if [[ "$(uname)" != "Darwin" ]]; then
        print_error "This script must be run on macOS!"
        exit 1
    fi
    print_info "Running on macOS - OK"
}

# Check for required tools
check_tools() {
    print_info "Checking required tools..."

    # Check Python
    if ! command -v python3 &> /dev/null; then
        print_error "Python 3 not found. Please install Python 3.8+"
        exit 1
    fi
    print_info "Python 3 found: $(python3 --version)"

    # Check Xcode Command Line Tools
    if ! command -v xcode-select &> /dev/null; then
        print_error "Xcode Command Line Tools not found"
        exit 1
    fi
    print_info "Xcode Command Line Tools found"

    # Check for py2app
    if ! python3 -c "import py2app" 2>/dev/null; then
        print_warning "py2app not installed. Installing..."
        python3 -m pip install py2app requests beautifulsoup4 tldextract lxml
    fi
    print_info "py2app installed - OK"

    # Check for create-dmg
    if ! command -v create-dmg &> /dev/null; then
        print_warning "create-dmg not installed. Installing via Homebrew..."
        if command -v brew &> /dev/null; then
            brew install create-dmg
        else
            print_warning "Homebrew not found. Will use hdiutil instead."
            USE_HDIUTIL=1
        fi
    else
        print_info "create-dmg found - OK"
    fi
}

# Clean previous builds
clean_build() {
    print_info "Cleaning previous builds..."
    rm -rf build dist __pycache__ .py2app
    print_info "Clean complete"
}

# Build the application
build_app() {
    print_info "Building ${APP_NAME} application..."
    python3 setup.py py2app

    if [ ! -d "dist/${APP_NAME}.app" ]; then
        print_error "Build failed - app not found in dist/"
        exit 1
    fi

    print_info "Application built successfully: dist/${APP_NAME}.app"
}

# Create DMG file
create_dmg() {
    print_info "Creating DMG file..."

    # Create temp directory for DMG contents
    TEMP_DIR="dist/dmg_temp"
    rm -rf "$TEMP_DIR"
    mkdir -p "$TEMP_DIR"

    # Copy app to temp directory
    cp -R "dist/${APP_NAME}.app" "$TEMP_DIR/"

    # Create DMG using create-dmg or hdiutil
    if command -v create-dmg &> /dev/null && [ -z "$USE_HDIUTIL" ]; then
        print_info "Using create-dmg..."
        create-dmg \
            --volname "${APP_NAME}" \
            --window-pos 200 400 \
            --window-size 540 400 \
            --icon-size 100 \
            --icon "${APP_NAME}.app" 140 210 \
            --app-drop-link 380 185 \
            --hide-extension "${APP_NAME}.app" \
            "dist/${DMG_NAME}.dmg" \
            "$TEMP_DIR"
    else
        print_info "Using hdiutil..."
        hdiutil create -volname "${APP_NAME}" -srcfolder "$TEMP_DIR" -ov -format UDZO "dist/${DMG_NAME}.dmg"
    fi

    # Clean up temp directory
    rm -rf "$TEMP_DIR"

    if [ ! -f "dist/${DMG_NAME}.dmg" ]; then
        print_error "DMG creation failed"
        exit 1
    fi

    # Get DMG size
    DMG_SIZE=$(du -h "dist/${DMG_NAME}.dmg" | cut -f1)
    print_info "DMG created successfully: dist/${DMG_NAME}.dmg (${DMG_SIZE})"
}

# Main execution
main() {
    echo ""
    echo "=========================================="
    echo "  ${APP_NAME} DMG Build Script"
    echo "  Version ${APP_VERSION}"
    echo "=========================================="
    echo ""

    check_macos
    check_tools
    clean_build
    build_app
    create_dmg

    echo ""
    echo "=========================================="
    echo "  Build Complete!"
    echo "=========================================="
    echo ""
    echo "Output files:"
    echo "  - Application: dist/${APP_NAME}.app"
    echo "  - DMG installer: dist/${DMG_NAME}.dmg"
    echo ""
    echo "To distribute:"
    echo "  1. Share the DMG file with your teammates"
    echo "  2. Recipients double-click the DMG to mount it"
    echo "  3. Drag ACrawler.app to Applications (optional)"
    echo ""
}

# Run main function
main "$@"