import 'dart:async';

import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../../../core/transfer.dart';
import '../data/device_info_repository.dart';

/// A screen recording that is running or being saved.
final class Recording {
  const Recording({this.elapsed = Duration.zero, this.saving});

  /// How long it has been recording.
  final Duration elapsed;

  /// The copy of the video to this computer, once recording has ended.
  final Transfer? saving;
}

/// Tracks screen recordings. It outlives the pages, so that a recording can
/// still be stopped after navigating away and back.
final class ScreenRecorder extends SafeChangeNotifier {
  ScreenRecorder(this._device);

  static const Duration _tick = Duration(seconds: 1);

  final DeviceInfoRepository _device;
  final Map<String, Recording> _active = {};

  /// The recording of this device, or null when there is none.
  Recording? of(String serial) => _active[serial];

  bool isRecording(String serial) => _active.containsKey(serial);

  /// Completes once the recording has ended and been saved.
  Future<AdbException?> record(String serial, String directory) async {
    if (isRecording(serial)) {
      return null;
    }
    _show(serial, const Recording());
    final timer = Timer.periodic(
      _tick,
      (timer) => _show(serial, Recording(elapsed: _tick * timer.tick)),
    );
    final error = await attempt(
      () => _device.record(
        serial,
        directory,
        onSaving: (transfer) {
          timer.cancel();
          _show(serial, Recording(saving: transfer));
        },
      ),
    );
    timer.cancel();
    _active.remove(serial);
    notifyListeners();
    return error;
  }

  Future<AdbException?> stop(String serial) =>
      attempt(() => _device.stopRecording(serial));

  void _show(String serial, Recording recording) {
    _active[serial] = recording;
    notifyListeners();
  }
}
