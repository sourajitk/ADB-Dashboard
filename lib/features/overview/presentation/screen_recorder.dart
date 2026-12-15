import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../data/device_info_repository.dart';

/// Tracks screen recordings. It outlives the pages, so that a recording can
/// still be stopped after navigating away and back.
final class ScreenRecorder extends SafeChangeNotifier {
  ScreenRecorder(this._device);

  final DeviceInfoRepository _device;
  final Set<String> _active = {};

  bool isRecording(String serial) => _active.contains(serial);

  /// Completes once the recording has ended and been saved.
  Future<AdbException?> record(String serial, String directory) async {
    if (!_active.add(serial)) {
      return null;
    }
    notifyListeners();
    final error = await attempt(() => _device.record(serial, directory));
    _active.remove(serial);
    notifyListeners();
    return error;
  }

  Future<AdbException?> stop(String serial) =>
      attempt(() => _device.stopRecording(serial));
}
