/// What a batch run does on each selected device.
enum BatchAction { installApk, runCommand, screenshot, reboot }

enum BatchStatus { running, succeeded, failed }

/// How installing one APK on one device went.
final class ApkInstall {
  const ApkInstall(this.fileName, {this.error});

  final String fileName;

  /// adb's message if it failed, else null.
  final String? error;
}

final class BatchResult {
  const BatchResult({
    required this.serial,
    required this.deviceName,
    required this.status,
    this.message = '',
    this.installs = const [],
  });

  final String serial;
  final String deviceName;
  final BatchStatus status;

  /// Output or error text from adb.
  final String message;

  /// One entry per APK, for [BatchAction.installApk].
  final List<ApkInstall> installs;
}

/// A shell command the user keeps for reuse.
final class SavedCommand {
  const SavedCommand({required this.name, required this.command});

  final String name;
  final String command;

  @override
  bool operator ==(Object other) =>
      other is SavedCommand && other.name == name && other.command == command;

  @override
  int get hashCode => Object.hash(name, command);
}
