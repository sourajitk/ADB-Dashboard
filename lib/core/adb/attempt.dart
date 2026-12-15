import 'adb_client.dart';

/// Runs a user action and returns its adb failure, or null on success.
Future<AdbException?> attempt(Future<void> Function() action) async {
  try {
    await action();
    return null;
  } on AdbException catch (error) {
    return error;
  }
}
