# Perde

<img src="Resources/icon.png" width="96" alt="">

**Hide your private things before you share your screen, and bring them all back with the same key.**

[Türkçe](README.tr.md)

![Pressing the shortcut hides the desktop files, the wallpaper and a private chat. The presentation stays.](demo/demo.en.gif)

<sub>An illustration, not a recording.</sub>

Perde (Turkish for "curtain") is a small menu bar app for macOS 14 and later. Press ⌃⌥⌘P and it:

- covers desktop icons, widgets and, if you like, the wallpaper
- hides the apps you chose, and hides them again if they pop up
- silences notifications, after a one-time setup

Press it again and everything returns. Apps you had already hidden stay hidden.

## Install

1. Download the zip from the [latest release](https://github.com/gencaykete/perde/releases/latest), open it, and move Perde to Applications.
2. Open Perde. macOS warns that it cannot check the app, because it is not notarized by Apple. Close the warning.
3. Go to System Settings > Privacy & Security, scroll down, and choose **Open Anyway** next to Perde. This is needed once.

If you would rather not, build it yourself. It runs on Apple silicon and Intel.

## Build

Needs only the Xcode Command Line Tools.

```bash
./scripts/build-app.sh
open build/Perde.app
```

## Silencing notifications

macOS lets only the Shortcuts app turn on Do Not Disturb. Create two shortcuts with the "Set Focus" action: `Perde On` turns Do Not Disturb on until turned off, and `Perde Off` turns it off. If you already had it on, bringing everything back turns it off.

If silencing fails, the menu bar icon becomes a warning triangle.

## Good to know

- Perde does not change your files, desktop settings or wallpaper. It places a window in front of them, so if it quits, they are simply visible again.
- It can offer to hide things when an app starts sharing the screen. macOS has no official way to detect this, so do not rely on it alone.
- It hides whole apps, not single windows or browser tabs.
- It makes no network requests and asks for no screen recording or accessibility permission.

## Test

```bash
./scripts/test.sh
```

## License

MIT
