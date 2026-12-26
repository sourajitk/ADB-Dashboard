import '../../apps/domain/apk_install.dart';

/// What a batch run does on each selected device.
enum BatchAction { installApk, runCommand, screenshot, reboot }

enum BatchStatus { running, succeeded, failed }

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

  bool get isFinished => status != BatchStatus.running;

  /// How much of the installing is done, from 0 to 1, or null for the other
  /// actions, which cannot be measured.
  double? get fraction => installs.isEmpty
      ? null
      : installs.fold<double>(0, (sum, i) => sum + i.fraction) /
            installs.length;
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
