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
- **Settings:** light, dark or system theme, six Material You color schemes,
  an OLED black mode, which adb program to use, and the version, author and
  open source licenses.

## Requirements

- Flutter 3.50 or newer.
- Android platform-tools (`adb`). The app looks in `ANDROID_HOME`,
  `ANDROID_SDK_ROOT`, the default SDK folders and `PATH`; otherwise it asks you
  to locate the program.
- Optional: [scrcpy](https://github.com/Genymobile/scrcpy) for screen
  mirroring.

## Development

```bash
flutter pub get
flutter run -d macos   # or windows, linux
flutter analyze --fatal-infos --fatal-warnings
flutter test
```

User-facing text lives in `lib/l10n/app_en.arb`. Engineering rules are in
`CLAUDE.md`.

Code is grouped by feature under `lib/features/`, each split into `domain`,
`data` and `presentation`. All adb access goes through the `AdbClient`
interface in `lib/core/adb/`, which tests replace with a fake.

## Releases

`.github/workflows/release.yml` builds macOS, Windows and Linux, each for arm64
and x86_64. To publish a release, set `version` in `pubspec.yaml` (and in
`lib/features/about/about_info.dart`), then push a matching tag:

```bash
git tag v1.0.0
git push origin v1.0.0
```

Running the workflow by hand from the Actions tab builds everything without
publishing. The builds are not signed with a developer certificate.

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

## Platform notes

- **Window size:** the minimum is 900 × 600, set separately in each native
  runner (`MainFlutterWindow.swift`, `win32_window.cpp`, `my_application.cc`).
- **Network:** Settings loads the author's picture from GitHub. Without a
  connection, initials are shown instead.
- **macOS:** the App Sandbox is turned off in both entitlement files, because a
  sandboxed app cannot run the user's `adb`. The app therefore cannot ship
  through the Mac App Store in this form.
- Windows and Linux builds have not been verified yet.

## Not built yet

- Drag and drop for APKs and files.
- Percentage progress for file transfers.
- Filtering logcat by app.
- App sizes and a "running" filter in the app list.
- Tray popover.
- Recording system traces.
- Batch results are not kept after leaving the page.
