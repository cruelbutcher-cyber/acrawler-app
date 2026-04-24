# Complete Guide: Building macOS DMG on Linux Using GitHub Actions

**Beginner-Friendly Tutorial** | No Mac Required

---

## Table of Contents

1. [What This Guide Covers](#what-this-guide-covers)
2. [Understanding the Process](#understanding-the-process)
3. [Prerequisites](#prerequisites)
4. [Step 1: Create a GitHub Account](#step-1-create-a-github-account)
5. [Step 2: Create a New Repository](#step-2-create-a-new-repository)
6. [Step 3: Upload Your Project Files](#step-3-upload-your-project-files)
7. [Step 4: Enable GitHub Actions](#step-4-enable-github-actions)
8. [Step 5: Trigger the Build](#step-5-trigger-the-build)
9. [Step 6: Download Your DMG](#step-6-download-your-dmg)
10. [Understanding the Workflow File](#understanding-the-workflow-file)
11. [Advanced: Auto-Release on Tags](#advanced-auto-release-on-tags)
12. [Troubleshooting](#troubleshooting)
13. [FAQ](#faq)

---

## What This Guide Covers

This guide will show you how to:
- Use GitHub Actions (free service) to build macOS applications
- Create a DMG file from your Python script
- Download the DMG to share with your teammates
- **All from a Linux computer** - no Mac required

---

## Understanding the Process

Here's what happens when you follow this guide:

```
Your Linux PC  →  GitHub Website  →  GitHub's Mac Server (Free!)  →  Your DMG
     |                  |                      |                         |
  You upload      You enable         GitHub runs the build        You download
  the files       Actions            script automatically        the DMG file
```

**GitHub provides free Mac computer time** (up to 2000 minutes/month) to run builds for open-source projects. You don't need to own a Mac!

---

## Prerequisites

Before starting, you need:

- [ ] A **GitHub account** (free)
- [ ] Your project files ready (I've already prepared these)
- [ ] An internet connection

That's it! No special software needed.

---

## Step 1: Create a GitHub Account

If you don't have a GitHub account yet:

1. Go to **https://github.com**
2. Click **"Sign up"** (top right corner)
3. Follow the steps:
   - Enter your email address
   - Create a password
   - Choose a username
   - Verify your email
4. You're done! You now have a GitHub account.

---

## Step 2: Create a New Repository

A "repository" is like a folder that stores your project.

### 2.1: Create the Repository

1. After logging into GitHub, click the **"+"** icon (top right)
2. Select **"New repository"**
3. Fill in the details:

```
Repository name: acrawler-app
Description: Enhanced Web Crawler for macOS
Visibility: Public (or Private if you prefer)
```

4. Click **"Create repository"**

### 2.2: Important - Save Your Repository URL

After creating the repository, you'll see a page with your repository URL. It will look like:

```
https://github.com/YOURUSERNAME/acrawler-app
```

**Write this down!** You'll need it later.

---

## Step 3: Upload Your Project Files

Now you need to upload the project files to your new repository.

### Method A: Upload Directly on GitHub (Easiest for Beginners)

1. On your new repository page, click the **"uploading an existing file"** link
2. You need to upload these files I created for you:

   ```
   acrawler-app/
   ├── .github/
   │   └── workflows/
   │       └── build-dmg.yml    ← The build instructions
   ├── acrawler.py              ← Your Python app
   └── setup.py                 ← Build configuration
   ```

3. **Download the files** from your workspace (the folder I created):
   - Navigate to `/workspace/acrawler-app/` in this chat
   - Download each file

4. **Drag and drop** all files onto the GitHub upload area
5. Click **"Commit changes"**

### Method B: Using Git Command Line (Advanced)

If you're comfortable with command line:

```bash
# Clone the empty repository
git clone https://github.com/YOURUSERNAME/acrawler-app.git
cd acrawler-app

# Copy the project files
cp /path/to/acrawler-app/* .

# Push to GitHub
git add .
git commit -m "Add project files"
git push origin main
```

---

## Step 4: Enable GitHub Actions

GitHub Actions is already enabled by default. The workflow file I created (`.github/workflows/build-dmg.yml`) will be detected automatically.

**You don't need to do anything to "enable" it** - just having the file in your repository is enough!

However, let me show you where to find it:

1. Go to your repository page
2. Click the **"Actions"** tab (near the top)
3. You'll see the workflow I created listed there

---

## Step 5: Trigger the Build

### Option A: Automatic (Push to Main)

Every time you push code to the `main` branch, the build runs automatically.

1. Make any small change to any file
2. Commit and push
3. The build starts automatically!

### Option B: Manual Trigger (Recommended)

1. Go to the **Actions** tab
2. Click on **"Build macOS DMG"** (the workflow name)
3. Click the **"Run workflow"** button (right side)
4. Select **"main"** from the dropdown
5. Click **"Run workflow"**

A new build will start. You'll see a spinning icon while it's running.

---

## Step 6: Download Your DMG

### Watching the Build Progress

1. Click on the running workflow (the one with the spinning icon)
2. You'll see the build steps running in real-time:
   - ✓ Checkout code
   - ✓ Set up Python
   - ✓ Install Python packages
   - ... (takes about 5-10 minutes)

### Downloading the Result

1. Wait for the build to complete (green checkmark)
2. Click on the completed workflow run
3. Look for **"ACrawler-DMG"** in the artifacts section
4. Click the **Download** button

You now have your `ACrawler.dmg` file!

---

## Understanding the Workflow File

The workflow file (`.github/workflows/build-dmg.yml`) contains instructions for GitHub. Here's what each part does:

```yaml
name: Build macOS DMG          # Name shown in Actions tab
```

```yaml
on:
  push:
    branches:
      - main
```

↑ This means: "Run automatically when code is pushed to main branch"

```yaml
jobs:
  build-macos-dmg:
    runs-on: macos-latest      # Use a Mac computer (free!)
```

↑ This says: "Run on GitHub's Mac" (they provide this for free!)

```yaml
    steps:
      - name: Checkout code
        uses: actions/checkout@v4
```

↑ Download your code from the repository

```yaml
      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.11'
```

↑ Install Python on the Mac

```yaml
      - name: Install Python packages
        run: |
          pip install py2app requests beautifulsoup4 tldextract lxml
```

↑ Install the tools needed to build your app

```yaml
      - name: Build macOS application
        run: |
          python setup.py py2app
```

↑ Build the macOS app from Python

```yaml
      - name: Upload DMG artifact
        uses: actions/upload-artifact@v4
        with:
          name: ACrawler-DMG
          path: dist/ACrawler.dmg
```

↑ Save the DMG so you can download it

---

## Advanced: Auto-Release on Tags

You can set up automatic releases when you create a version tag:

### Creating a Release

1. Go to the **Actions** tab
2. Click on **"Create Release"** workflow (or create one)
3. Or push a tag:

```bash
git tag v1.0.0
git push origin v1.0.0
```

### Adding Release Step

I've already included release functionality in the workflow file. When you push a tag like `v1.0.0`, it will:
1. Build the DMG
2. Create a GitHub Release
3. Attach the DMG to the release

To create a release:
1. Go to your repository
2. Click **"Releases"** (right side)
3. Click **"Draft a new release"**
4. Fill in version number (e.g., v1.0.0)
5. Click **"Publish release"**

---

## Troubleshooting

### "Permission denied" error

This usually means the workflow failed. Check:
- Python syntax errors in your files
- Missing dependencies in setup.py

### Build takes too long

The first build may take 10-15 minutes. Subsequent builds are faster.

### Upload fails

Make sure you're in the correct repository and have push permissions.

### Can't find the download

Look in the **Artifacts** section of the workflow run page. Click the artifact name to download.

---

## FAQ

### Q: Is this really free?

**A:** Yes! GitHub provides 2000 minutes of Mac build time per month for free. For personal projects, this is more than enough.

### Q: Can I keep my repository private?

**A:** Yes! Change visibility to "Private" when creating the repository. GitHub Actions works with private repos too.

### Q: How long does the build take?

**A:** Usually 5-10 minutes for a Python app like this one.

### Q: Can I build for multiple platforms?

**A:** Yes! You can add separate jobs for Windows (.exe) and Linux builds in the same workflow file.

### Q: What if I exceed the free minutes?

**A:** For most personal projects, you won't exceed 2000 minutes. If you do, GitHub charges $0.08/minute for macOS builds.

### Q: Can teammates download the DMG without an account?

**A:** Yes! If the repo is public, anyone can download. If private, they'll need to be added as collaborators.

---

## Quick Reference: Important Links

| Purpose | Link |
|---------|------|
| GitHub Sign Up | https://github.com |
| Your Repository | https://github.com/YOURUSERNAME/acrawler-app |
| Actions Tab | https://github.com/YOURUSERNAME/acrawler-app/actions |
| GitHub Actions Docs | https://docs.github.com/en/actions |

---

## Summary: Complete Workflow

```
1. Create GitHub account
       ↓
2. Create new repository (acrawler-app)
       ↓
3. Upload project files (acrawler.py, setup.py, .github/workflows/build-dmg.yml)
       ↓
4. Go to Actions tab
       ↓
5. Click "Run workflow"
       ↓
6. Wait 5-10 minutes for build
       ↓
7. Download ACrawler.dmg from Artifacts
       ↓
8. Share DMG with teammates!
```

---

## Files Included

| File | Purpose |
|------|---------|
| `acrawler.py` | Your Python web crawler application |
| `setup.py` | py2app configuration (tells how to build the app) |
| `.github/workflows/build-dmg.yml` | GitHub Actions instructions |
| `README_GITHUB_ACTIONS.md` | This guide |

---

*Last updated: April 2026*