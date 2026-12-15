# ADB Dashboard

Connect, inspect and control your Android devices from your computer.

It is a desktop app for macOS, Windows and Linux, built with Flutter and
Material 3.

## Features

- **Devices:** live list with connection state and serial number (right-click
  to copy it), nearby wireless-debugging devices, connect by IP, restart the
  adb server.
- **Pairing:** QR code, six-digit code, or USB to Wi-Fi.
- **Overview:** battery, free storage and RAM, Android version, screenshot,
  screen recording, reboot, screen mirroring, file sending and a quick shell.
  Open it from the rail or by clicking a device name.
  - **Controls:** dark theme, layout bounds, taps, stay awake, animations,
    battery saver, fake resolution, density and battery level, port
    forwarding.
- **Apps & files**
  - **Apps:** names, icons as the device draws them, versions and APK sizes;
    filter by user, system, debuggable or running; install, launch, force
    stop, restart, clear data, uninstall, save APKs, toggle runtime
    permissions, test deep links.
  - **Files:** shortcuts to the usual folders and to the private data of
    debuggable apps; browse by the path, upload by button or drag and drop,
    download, create folders, delete. Copies show how far they are and how
    fast.
- **Monitor**
  - **Logcat:** live log with level and text filters, pause and clear.
  - **Performance:** CPU, plus memory and frame rate of the app on screen, over
    the last minute, and the busiest processes.
- **Batch:** install an APK, run a command, take screenshots or reboot across
  several devices, with saved commands.
- **First launch:** a guide to getting a phone ready and connected, with a
  section for downloading adb and scrcpy. Settings can show it again.
- **Tools:** downloads the latest adb and scrcpy and checks for newer
  versions when asked (see [Downloaded tools](#downloaded-tools)).
- **Settings:** light, dark or system theme, six Material You color schemes,
  an OLED black mode, which adb program to use, and the version, author and
  open source licenses.

## Requirements

- Flutter 3.50 or newer.
- Android platform-tools (`adb`) and, for screen mirroring,
  [scrcpy](https://github.com/Genymobile/scrcpy). The app can download both
  (Settings, Tools). adb is taken from, in this order: the program you
  located, the one the app downloaded, then `ANDROID_HOME`, `ANDROID_SDK_ROOT`,
  the default SDK folders and `PATH`. scrcpy is the downloaded one, else the
  one on `PATH`.

## Development
Compile yourself using the following commands:

```bash
flutter pub get
flutter run -d macos   # or windows, linux
flutter analyze --fatal-infos --fatal-warnings
flutter test
```

## Device helper

adb cannot return app names, icons or sizes. The app pushes
`assets/app_helper.jar` to `/data/local/tmp`, runs it there to read them, and
removes it. It only reads. Icons are cached in the user's cache folder, keyed
by Android build, package and version code; **Settings** can clear them.

The jar is committed, so building the app needs no Android SDK. After changing
`tool/app_helper/AppHelper.java`, rebuild it (needs a JDK):

```bash
ANDROID_HOME=~/Library/Android/sdk ./tool/build_app_helper.sh
```

## App icon

The source is `tool/app_icon/app_icon.svg`. After changing it, redraw the files
for all three platforms on a Mac:

```bash
swift tool/app_icon/make_icons.swift
```

## Downloaded tools

Nothing is downloaded until you ask for it, and the app never checks for
updates by itself. adb comes from Google's Android SDK Platform-Tools
(`dl.google.com`, found through its repository manifest) and scrcpy from the
latest [GitHub release](https://github.com/Genymobile/scrcpy/releases). Both
are fetched over HTTPS and checked against the checksum their publisher gives
(SHA-1 for Google, SHA-256 for GitHub); a download with no checksum, or one
that does not match, is refused and deleted.

Each version is unpacked into its own folder under `adb_dashboard/tools` in the
user's data folder (`~/Library/Application Support` on macOS, `%LOCALAPPDATA%`
on Windows, `$XDG_DATA_HOME` or `~/.local/share` on Linux), and a `current`
file names the one in use, so an update never replaces a running program.
Updating adb restarts its background server. There is no build for Linux on
arm64 (Google makes no platform-tools for it, and scrcpy no release); there the
tools on the computer are used. Both programs keep their own licenses (Apache
2.0 for scrcpy; the Android SDK License for platform-tools).

## AI use disclaimer
This app was made using assistance provided by AI tools like Claude Code using models such as Sonnet 5.5 and Opus 5.5.

## Future plans

- Drag and drop for APKs and files.
- Percentage progress for file transfers.
- Filtering logcat by app.
- App sizes and a "running" filter in the app list.
- Tray popover.
- Recording system traces.
- Batch results are not kept after leaving the page.
