import 'dart:io';

/// Shows a device's screen on the computer.
abstract interface class ScreenMirror {
  /// Returns false when no mirroring program is installed.
  Future<bool> start(String serial);
}

/// Launches [scrcpy](https://github.com/Genymobile/scrcpy) in its own window.
final class ScrcpyMirror implements ScreenMirror {
  const ScrcpyMirror({required this.adbPath, required this.downloadedPath});

  /// The adb that scrcpy should use, so that both talk to one server.
  final String? Function() adbPath;

  /// The scrcpy the app downloaded, which is preferred, or null if none.
  final String? Function() downloadedPath;

  @override
  Future<bool> start(String serial) async {
    final program = _locate();
    if (program == null) {
      return false;
    }
    final adb = adbPath();
    try {
      await Process.start(
        program,
        ['-s', serial],
        environment: {'ADB': ?adb},
        mode: ProcessStartMode.detached,
      );
    } on ProcessException {
      return false;
    }
    return true;
  }

  String? _locate() {
    final downloaded = downloadedPath();
    if (downloaded != null && File(downloaded).existsSync()) {
      return downloaded;
    }
    final isWindows = Platform.isWindows;
    final name = isWindows ? 'scrcpy.exe' : 'scrcpy';
    final folders = [
      ...(Platform.environment['PATH'] ?? '').split(isWindows ? ';' : ':'),
      if (!isWindows) ...['/opt/homebrew/bin', '/usr/local/bin', '/usr/bin'],
    ];
    return folders
        .where((folder) => folder.isNotEmpty)
        .map((folder) => '$folder${Platform.pathSeparator}$name')
        .where((path) => File(path).existsSync())
        .firstOrNull;
  }
}
