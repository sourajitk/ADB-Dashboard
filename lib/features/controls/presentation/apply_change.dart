import '../../../core/adb/adb_client.dart';

/// Runs a change on the controls page and tells the user how it went.
typedef ApplyChange = Future<void> Function(
  Future<AdbException?> Function() change,
);
