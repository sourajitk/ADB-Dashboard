# ADB Dashboard

Connect, inspect and control your Android devices from your computer.

It is a desktop app for macOS, Windows and Linux, built with Flutter and
Material 3.

## Screenshots

See what each screen looks like in [screenshots](screenshots/README.md).

## Features

- **Devices:** live list with connection state and serial number (right-click
  to copy it), nearby wireless-debugging devices, connect by IP, restart the
  adb server. Closing the app stops the server.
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
  - **Files:** a file manager for shared storage and the private data of
    debuggable apps. Tick files, or use Shift, Ctrl or Command and a click,
    to download, copy, move or delete several at once; rename, sort, filter,
    go back and forward, hide hidden files, see details and folder sizes.
    Upload by button or drag and drop. Copies show how far they are and how
    fast. See [File manager](#file-manager).
- **Monitor**
  - **Logcat:** live log with level and text filters, pause and clear.
  - **Performance:** CPU, plus memory and frame rate of the app on screen, over
    the last minute, and the busiest processes.
- **Batch:** install one or more APKs, run a command, take screenshots or
  reboot across several devices, with saved commands. Shows how far each APK
  is, and when the phone waits for you to confirm.
- **Progress:** installs, file copies, saved APKs and recordings, and tool
  downloads show their percentage, size and speed. Sideloading shows adb’s
  own estimate. When an APK is refused, the app says why and what to do.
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

### Windows downloads

- **Setup EXE:** installs ADB Dashboard for the current user or for all users,
  adds a Start menu shortcut, and supports removal in Settings > Apps. Setup
  includes the Visual C++ runtime alongside the installed app. The wizard is
  adapted from Uptime.
- **Portable ZIP:** extract the entire archive and run `adb_dashboard.exe`.
  The portable build requires the Microsoft Visual C++ Redistributable.

Both downloads are available for x64 and ARM64. To build the setup EXE locally
with PowerShell 7 and the .NET 10 SDK, run the commands below after
`flutter pub get`. Use `x64` for an x64 Flutter build and `arm64` for an
ARM64 build. Set the version to match `pubspec.yaml`.

```powershell
$arch = 'arm64'
$version = '1.0.5'
flutter build windows --release
New-Item -ItemType Directory -Force dist | Out-Null
Compress-Archive -Path "build/windows/$arch/runner/Release/*" -DestinationPath "dist/adb-dashboard-$version-windows-$arch.zip" -Force
./tool/package_windows_setup.ps1 -Architecture $arch -Version $version -PortableZip "dist/adb-dashboard-$version-windows-$arch.zip"
```

### Releasing

All release files can be built on one Apple Silicon Mac, into `dist/<version>`:

```bash
tool/release/build.sh            # builds the last commit
tool/release/publish.sh 1.0.5    # tags it and uploads the files to GitHub
```

- **Linux** and the checks run in containers (OrbStack or Docker), so nothing
  is installed on the Mac. `docker rmi adb-dashboard-release:arm64
  adb-dashboard-release:amd64` removes the images.
- **Windows** is built in a Parallels VM with Windows 11 on ARM and the Visual
  Studio Build Tools (C++ for x64 and ARM64). Set `WINDOWS_VM` if yours has
  another name. The other tools are portable copies in
  `C:\adb-dashboard-release`; delete that folder to remove them.
- **macOS** uses the Mac's own Flutter, which must be the version that the
  Release workflow names, and Xcode. The apps are signed with
  `CODESIGN_IDENTITY`, else the certificate "ADB Dashboard Self-Signed" if the
  keychain has it, else ad hoc.
- `tool/release/publish.sh login` signs in to GitHub, once.

The Release workflow on GitHub builds the same files when started by hand.

## File manager

Click a folder to open it and a file to tick it. A right click, or the menu at
the end of a row, has the rest; on a ticked row it acts on everything ticked.
These keys work after a click in the list:

| Action | macOS | Windows, Linux |
| --- | --- | --- |
| Select all, clear | Cmd+A, Esc | Ctrl+A, Esc |
| Copy, cut, paste | Cmd+C, Cmd+X, Cmd+V | Ctrl+C, Ctrl+X, Ctrl+V |
| Rename | F2 | F2 |
| Delete | Cmd+Backspace | Delete |
| Up one folder | Cmd+Up | Alt+Up |
| Refresh | F5 | F5 |

Pasting never replaces anything: a name that is taken becomes `name (1)`.
Uploading asks before it replaces something. Deleting asks first and cannot be
undone, as Android has no trash for this.

## App updates

**Check for app updates** in Settings asks GitHub for the latest release of
this app. If it is newer, a button opens its page in the browser, where it can
be downloaded; the app does not replace itself.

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
- Filtering logcat by app.
- App sizes and a "running" filter in the app list.
- Tray popover.
- Recording system traces.
- Batch results are not kept after leaving the page.
