# ACrawler - macOS DMG Build Instructions

This document provides step-by-step instructions for building a macOS DMG file from the ACrawler Python application.

## Prerequisites

Before building the DMG, you need:
- **macOS computer** (required for building DMG files)
- **Python 3.8+** installed
- **Xcode Command Line Tools**

## Overview

Building a macOS application from Python requires two main steps:
1. **Package the app** using py2app (creates the `.app` bundle)
2. **Create the DMG** (disk image for easy distribution)

---

## Step-by-Step Instructions

### Step 1: Install Required Tools on macOS

First, ensure you have Homebrew installed, then install Python and required packages:

```bash
# Install Homebrew (if not installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install Python
brew install python3

# Install required Python packages
pip3 install py2app requests beautifulsoup4 tldextract lxml
```

### Step 2: Copy Project Files

Transfer the following files to your macOS machine:
- `acrawler.py` - The main application
- `setup.py` - py2app configuration
- `README_DMG_BUILD.md` - This file

### Step 3: Build the Application

Navigate to the project directory and run the build:

```bash
cd /path/to/acrawler-app

# Build the macOS application
python3 setup.py py2app
```

This will create a `dist/` folder containing the `ACrawler.app` application bundle.

### Step 4: Create the DMG File

Once the app is built, create a DMG file for distribution:

#### Option A: Using create-dmg (Recommended)

```bash
# Install create-dmg tool
brew install create-dmg

# Create the DMG
create-dmg \
  --volname "ACrawler" \
  --window-pos 200 400 \
  --window-size 540 400 \
  --icon-size 100 \
  --icon "ACrawler.app" 140 210 \
  --hide-extension "ACrawler.app" \
  --app-drop-link 380 185 \
  "dist/ACrawler.dmg" \
  "dist/ACrawler.app"
```

#### Option B: Using Disk Utility

1. Open **Disk Utility** (Applications > Utilities)
2. Click **File > New Image > Blank Image**
3. Configure:
   - **Name**: `ACrawler`
   - **Size**: 500 MB
   - **Format**: Compressed (ZIP)
4. Mount the DMG
5. Drag `ACrawler.app` into the mounted DMG
6. Optionally add a shortcut link to `/Applications`
7. Unmount the DMG

#### Option C: Using hdiutil (Command Line)

```bash
# Create a temporary folder for the DMG contents
mkdir -p dist/dmg_temp
cp -R dist/ACrawler.app dist/dmg_temp/

# Create the DMG
hdiutil create -volname "ACrawler" -srcfolder dist/dmg_temp -ov -format UDZO dist/ACrawler.dmg

# Clean up
rm -rf dist/dmg_temp
```

---

## Post-Build Verification

After creating the DMG, verify it works:

1. Double-click the DMG to mount it
2. Verify `ACrawler.app` appears in the mounted volume
3. (Optional) Drag to Applications folder for installation
4. Run the app to verify functionality

---

## Troubleshooting

### Issue: "py2app: command not found"
**Solution**: Reinstall py2app
```bash
pip3 install --upgrade py2app
```

### Issue: "ModuleNotFoundError" when running the app
**Solution**: The app needs all dependencies bundled. Edit `setup.py`:
```python
OPTIONS = {
    ...
    'packages': ['requests', 'bs4', 'tldextract', 'urllib3'],
    ...
}
```

### Issue: App crashes on launch with "Unknown Developer"
**Solution**: This is normal for unsigned apps. Right-click the DMG and select "Open" to bypass Gatekeeper, or run:
```bash
xattr -rd com.apple.quarantine dist/ACrawler.app
```

### Issue: Build fails with "Python framework not found"
**Solution**: Ensure you're using the correct Python version:
```bash
which python3
python3 --version
```

---

## Advanced Configuration

### Custom App Icon

To add a custom icon to your app:

1. Create an `.icns` file (1024x1024 PNG converted using `iconutil`)
2. Place it as `ACrawler.icns` in the project folder
3. Update `setup.py`:
```python
INFOFILE = {
    'CFBundleIconFile': 'ACrawler.icns',
}
```

### Code Signing (Optional)

For distribution within an organization, you can code sign the app:

```bash
# Create a signing certificate in Xcode > Preferences > Accounts
# Then sign the app:
codesign --force --deep --sign "Developer ID Application: Your Name" dist/ACrawler.app
```

### Notarization (Required for wide distribution)

For distribution outside your organization:
1. Sign the app with Developer ID
2. Submit to Apple for notarization:
```bash
xcrun stapler staple dist/ACrawler.app
xcrun notarytool submit dist/ACrawler.dmg --apple-id "your@email.com" --password "app-password"
```

---

## File Structure

```
acrawler-app/
├── acrawler.py          # Main Python application
├── setup.py             # py2app configuration
├── README_DMG_BUILD.md  # This file
└── dist/                # (Created after build)
    ├── ACrawler.app/    # Standalone macOS application
    └── ACrawler.dmg     # Distributable disk image
```

---

## Dependencies

The following Python packages are required:
- `requests` - HTTP library
- `beautifulsoup4` (bs4) - HTML parsing
- `tldextract` - Domain extraction
- `lxml` - XML/HTML parser

These are bundled with the application and don't need to be pre-installed by end users.

---

## Support

If you encounter issues during the build process:
1. Check macOS version compatibility (requires macOS 10.15+)
2. Ensure Xcode Command Line Tools are installed: `xcode-select --install`
3. Verify Python path: `which python3`

---

*Last updated: April 2026*