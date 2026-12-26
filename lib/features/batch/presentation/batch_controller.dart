import '../../../core/adb/adb_client.dart';
import '../../../core/safe_change_notifier.dart';
import '../../../core/transfer.dart';
import '../../../shared/file_name.dart';
import '../../apps/data/apk_installer.dart';
import '../../apps/domain/apk_install.dart';
import '../../devices/domain/device.dart';
import '../../overview/data/device_info_repository.dart';
import '../data/saved_command_store.dart';
import '../domain/batch.dart';

/// Runs one action across several devices and keeps saved commands.
final class BatchController extends SafeChangeNotifier {
  BatchController({
    required this._installer,
    required this._device,
    required this._store,
  });

  final ApkInstaller _installer;
  final DeviceInfoRepository _device;
  final SavedCommandStore _store;

  Set<String> _excluded = const {};
  List<SavedCommand> _saved = const [];
  Map<String, BatchResult> _results = const {};
  bool _isRunning = false;

  List<SavedCommand> get saved => _saved;
  List<BatchResult> get results => List.unmodifiable(_results.values);
  bool get isRunning => _isRunning;

  /// How much of the run is done on all devices together, from 0 to 1, or
  /// null while there is nothing to tell. A device whose action cannot be
  /// measured counts once it has finished.
  double? get fraction {
    var done = 0.0;
    for (final result in _results.values) {
      done += result.fraction ?? (result.isFinished ? 1 : 0);
    }
    return done == 0 ? null : done / _results.length;
  }

  int get finishedCount => _results.values.where((r) => r.isFinished).length;

  /// Online devices take part unless the user unticks them.
  bool isSelected(Device device) =>
      device.isOnline && !_excluded.contains(device.serial);

  void toggle(Device device) {
    _excluded = isSelected(device)
        ? {..._excluded, device.serial}
        : _excluded.difference({device.serial});
    notifyListeners();
  }

  Future<void> load() async {
    _saved = List.unmodifiable(await _store.load());
    notifyListeners();
  }

  Future<void> addCommand(SavedCommand command) => _keep([..._saved, command]);

  Future<void> removeCommand(SavedCommand command) =>
      _keep([..._saved]..remove(command));

  /// Runs [action] on [devices] side by side. [argument] is the shell command
  /// or the screenshot folder, and [apks] the files to install, as the action
  /// requires.
  Future<void> run(
    BatchAction action,
    List<Device> devices, {
    String argument = '',
    List<String> apks = const [],
  }) async {
    if (_isRunning || devices.isEmpty) {
      return;
    }
    _isRunning = true;
    _results = {
      for (final device in devices)
        device.serial: _result(device, BatchStatus.running),
    };
    notifyListeners();
    await Future.wait([
      for (final device in devices) _runOn(device, action, argument, apks),
    ]);
    _isRunning = false;
    notifyListeners();
  }

  Future<void> _runOn(
    Device device,
    BatchAction action,
    String argument,
    List<String> apks,
  ) async {
    BatchResult result;
    try {
      result = await _perform(device, action, argument, apks);
    } on AdbException catch (error) {
      result = _result(device, BatchStatus.failed, error.detail);
    }
    _show(result);
  }

  /// Installs one after another, as a device installs one at a time anyway.
  /// An APK that fails does not stop the ones after it.
  Future<BatchResult> _install(Device device, List<String> apks) async {
    final installs = [for (final apk in apks) ApkInstall(fileName(apk))];
    void update(
      int index,
      ApkPhase phase, {
      CopyStats? stats,
      AdbException? error,
    }) {
      installs[index] = ApkInstall(
        installs[index].fileName,
        phase: phase,
        stats: stats,
        error: error,
      );
      _show(_installResult(device, BatchStatus.running, installs));
    }

    for (final (index, apk) in apks.indexed) {
      try {
        await _installer.install(
          device.serial,
          apk,
          onProgress: (phase, [stats]) => update(index, phase, stats: stats),
        );
        update(index, ApkPhase.done);
      } on AdbException catch (error) {
        update(index, ApkPhase.failed, error: error);
      }
    }
    final hasFailed = installs.any((i) => i.phase == ApkPhase.failed);
    return _installResult(
      device,
      hasFailed ? BatchStatus.failed : BatchStatus.succeeded,
      installs,
    );
  }

  BatchResult _installResult(
    Device device,
    BatchStatus status,
    List<ApkInstall> installs,
  ) => BatchResult(
    serial: device.serial,
    deviceName: device.name,
    status: status,
    installs: List.unmodifiable(installs),
  );

  void _show(BatchResult result) {
    _results = {..._results, result.serial: result};
    notifyListeners();
  }

  Future<BatchResult> _perform(
    Device device,
    BatchAction action,
    String argument,
    List<String> apks,
  ) async {
    final serial = device.serial;
    var output = '';
    switch (action) {
      case BatchAction.installApk:
        return _install(device, apks);
      case BatchAction.runCommand:
        output = await _device.runCommand(serial, argument);
      case BatchAction.screenshot:
        await _device.screenshot(serial, argument, tag: serial);
      case BatchAction.reboot:
        await _device.reboot(serial);
    }
    return _result(device, BatchStatus.succeeded, output);
  }

  BatchResult _result(Device device, BatchStatus status, [String text = '']) =>
      BatchResult(
        serial: device.serial,
        deviceName: device.name,
        status: status,
        message: text,
      );

  Future<void> _keep(List<SavedCommand> commands) async {
    _saved = List.unmodifiable(commands);
    notifyListeners();
    await _store.save(commands);
  }
}
