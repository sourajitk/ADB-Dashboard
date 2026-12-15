import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../../overview/data/device_info_repository.dart';
import '../data/controls_repository.dart';
import '../domain/controls.dart';

/// State of the controls page for one device.
final class ControlsController extends SafeChangeNotifier {
  ControlsController(
    this.serial, {
    required this._controls,
    required this._device,
  });

  final String serial;
  final ControlsRepository _controls;
  final DeviceInfoRepository _device;

  Map<DeviceSetting, bool> _settings = const {};
  List<PortRule> _rules = const [];
  String? _resolution;
  int? _density;
  AdbException? _error;
  bool _isLoading = false;
  bool _isBusy = false;

  Map<DeviceSetting, bool> get settings => _settings;
  List<PortRule> get rules => _rules;
  String? get resolution => _resolution;
  int? get density => _density;
  AdbException? get error => _error;
  bool get isLoading => _isLoading;

  /// True while a change is being applied.
  bool get isBusy => _isBusy;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _read();
    } on AdbException catch (error) {
      _error = error;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<AdbException?> setSetting(
    DeviceSetting setting, {
    required bool isOn,
  }) => _change(() => _controls.setSetting(serial, setting, isOn: isOn));

  Future<AdbException?> setDisplay(String size, int density) =>
      _change(() => _controls.setDisplay(serial, size: size, density: density));

  Future<AdbException?> resetDisplay() =>
      _change(() => _controls.resetDisplay(serial));

  Future<AdbException?> fakeBattery({
    required int level,
    required bool isUnplugged,
  }) => _change(
    () => _controls.fakeBattery(serial, level: level, isUnplugged: isUnplugged),
  );

  Future<AdbException?> resetBattery() =>
      _change(() => _controls.resetBattery(serial));

  Future<AdbException?> addRule(PortRule rule) =>
      _change(() => _controls.addPortRule(serial, rule));

  Future<AdbException?> removeRule(PortRule rule) =>
      _change(() => _controls.removePortRule(serial, rule));

  /// Applies a change, then re-reads the device so the page shows what it
  /// actually did.
  Future<AdbException?> _change(Future<void> Function() action) async {
    if (_isBusy) {
      return null;
    }
    _isBusy = true;
    notifyListeners();
    final error = await attempt(action);
    final readError = await attempt(_read);
    _isBusy = false;
    notifyListeners();
    return error ?? readError;
  }

  Future<void> _read() async {
    final settings = await _controls.settings(serial);
    final info = await _device.info(serial);
    final rules = await _controls.portRules(serial);
    _settings = Map.unmodifiable(settings);
    _rules = List.unmodifiable(rules);
    _resolution = info.resolution;
    _density = info.density;
  }
}
