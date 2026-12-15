import '../../../core/adb/adb_client.dart';
import '../../../core/safe_change_notifier.dart';
import '../../apps/data/app_repository.dart';
import '../../devices/domain/device.dart';
import '../../overview/data/device_info_repository.dart';
import '../data/saved_command_store.dart';
import '../domain/batch.dart';

/// Runs one action across several devices and keeps saved commands.
final class BatchController extends SafeChangeNotifier {
  BatchController({
    required this._apps,
    required this._device,
    required this._store,
  });

  final AppRepository _apps;
  final DeviceInfoRepository _device;
  final SavedCommandStore _store;

  Set<String> _excluded = const {};
  List<SavedCommand> _saved = const [];
  Map<String, BatchResult> _results = const {};
  bool _isRunning = false;

  List<SavedCommand> get saved => _saved;
  List<BatchResult> get results => List.unmodifiable(_results.values);
  bool get isRunning => _isRunning;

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

  /// Runs [action] on [devices] side by side. [argument] is the APK path, the
  /// shell command or the screenshot folder, as the action requires.
  Future<void> run(
    BatchAction action,
    List<Device> devices, {
    String argument = '',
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
      for (final device in devices) _runOn(device, action, argument),
    ]);
    _isRunning = false;
    notifyListeners();
  }

  Future<void> _runOn(
    Device device,
    BatchAction action,
    String argument,
  ) async {
    BatchResult result;
    try {
      final output = await _perform(device.serial, action, argument);
      result = _result(device, BatchStatus.succeeded, output);
    } on AdbException catch (error) {
      result = _result(device, BatchStatus.failed, error.detail);
    }
    _results = {..._results, device.serial: result};
    notifyListeners();
  }

  /// Returns any output worth showing.
  Future<String> _perform(
    String serial,
    BatchAction action,
    String argument,
  ) async {
    switch (action) {
      case BatchAction.installApk:
        await _apps.install(serial, argument);
      case BatchAction.runCommand:
        return _device.runCommand(serial, argument);
      case BatchAction.screenshot:
        await _device.screenshot(serial, argument, tag: serial);
      case BatchAction.reboot:
        await _device.reboot(serial);
    }
    return '';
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
