/// What a batch run does on each selected device.
enum BatchAction { installApk, runCommand, screenshot, reboot }

enum BatchStatus { running, succeeded, failed }

final class BatchResult {
  const BatchResult({
    required this.serial,
    required this.deviceName,
    required this.status,
    this.message = '',
  });

  final String serial;
  final String deviceName;
  final BatchStatus status;

  /// Output or error text from adb.
  final String message;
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
