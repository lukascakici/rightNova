<div align="center">

<img src="docs/icon.png" width="140" alt="rightNova" />

# rightNova

</div>

**rightNova** is a lightweight macOS Finder extension that adds a "create new file" submenu to the Finder right-click context menu.

By default, macOS Finder doesn't have a quick "New File" option — you have to open an app, save it, and navigate back. rightNova lives in your menu bar and adds a `rightNova ▸` submenu with 16 file types (HTML, Python, JSON, Markdown, Swift, …) that get created instantly with starter content right where you clicked.

## Features

- **Native right-click integration**: built on Apple's `FIFinderSync` API.
- **16 file types with templates**: HTML5 skeleton, Python `__main__` guard, executable shell scripts, etc.
- **Menu bar app**: no Dock clutter, runs silently.
- **Universal binary**: Apple Silicon + Intel.
- **Sandboxed**: respects macOS App Sandbox permissions.

## Installation

You can easily download and install the app from here:

### ⬇️ [Download rightNova.dmg](https://github.com/lukascakici/rightNova/releases/latest/download/rightNova.dmg)

1. Download the `rightNova.dmg` file from the link above.
2. Open the `.dmg` file and drag **rightNova.app** into your **Applications** folder.
3. Launch rightNova from your Applications.
4. The ✨ rightNova icon appears in your menu bar.
5. Enable the Finder extension: **System Settings → General → Login Items & Extensions → Extensions → Added Extensions** → toggle **rightNova** on.
6. Right-click in any Finder folder → **rightNova ▸ ...**

## ⚠️ Note on macOS Gatekeeper

Because this is an open-source app and not distributed via the Mac App Store, macOS Gatekeeper might show a warning stating *"Apple could not verify 'rightNova' is free of malware..."*.

To bypass this in one command, run:

```bash
xattr -cr /Applications/rightNova.app
```

You only need to do this once. After this, launch rightNova normally from Launchpad.

## Requirements

- macOS 13.0 or later
- Apple Silicon or Intel

## Building from Source

```bash
brew install xcodegen
git clone https://github.com/lukascakici/rightNova
cd rightNova
xcodegen generate
open rightNova.xcodeproj
```

In Xcode, set your Team under **Signing & Capabilities** for both targets, then ⌘R.

To produce a fresh DMG:

```bash
scripts/build-dmg.sh
```
