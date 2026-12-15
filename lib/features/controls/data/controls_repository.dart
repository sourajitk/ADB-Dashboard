import '../../../core/adb/adb_client.dart';
import '../domain/controls.dart';

/// Parses `adb forward --list` or `adb reverse --list`. The last two words of
/// each line are the listening and target sockets.
List<PortRule> parsePortRules(String output, {required bool isReverse}) => [
  for (final line in output.split('\n'))
    if (line.trim().split(RegExp(r'\s+')) case [_, final from, final to])
      PortRule(isReverse: isReverse, from: from, to: to),
];

const List<String> _animationScales = [
  'window_animation_scale',
  'transition_animation_scale',
  'animator_duration_scale',
];

/// The shell command that switches [setting].
String settingCommand(DeviceSetting setting, {required bool isOn}) =>
    switch (setting) {
      DeviceSetting.darkTheme => 'cmd uimode night ${isOn ? 'yes' : 'no'}',
      // The service call asks running apps to re-read system properties.
      DeviceSetting.layoutBounds =>
        'setprop debug.layout $isOn; service call activity 1599295570',
      DeviceSetting.showTaps =>
        'settings put system show_touches ${isOn ? 1 : 0}',
      DeviceSetting.stayAwake => 'svc power stayon $isOn',
      DeviceSetting.noAnimations => [
        for (final scale in _animationScales)
          'settings put global $scale ${isOn ? 0 : 1}',
      ].join('; '),
      // Android refuses this while the device is charging.
      DeviceSetting.batterySaver => 'cmd power set-mode ${isOn ? 1 : 0}',
    };

/// Changes settings, simulated hardware and port rules on a device.
final class ControlsRepository {
  const ControlsRepository(this._adb);

  final AdbClient _adb;

  Future<Map<DeviceSetting, bool>> settings(String serial) async {
    final values = await Future.wait([
      for (final setting in DeviceSetting.values) _isOn(serial, setting),
    ]);
    return Map.fromIterables(DeviceSetting.values, values);
  }

  Future<void> setSetting(
    String serial,
    DeviceSetting setting, {
    required bool isOn,
  }) => _adb.shell(serial, settingCommand(setting, isOn: isOn), announce: true);

  Future<void> setDisplay(
    String serial, {
    required String size,
    required int density,
  }) async {
    if (!RegExp(r'^\d{2,5}x\d{2,5}$').hasMatch(size) ||
        density < 72 ||
        density > 1000) {
      throw const AdbException(AdbFailure.commandFailed, 'Invalid display');
    }
    await _adb.shell(
      serial,
      'wm size $size; wm density $density',
      announce: true,
    );
  }

  Future<void> resetDisplay(String serial) =>
      _adb.shell(serial, 'wm size reset; wm density reset', announce: true);

  /// Makes the device report a fake battery state until [resetBattery].
  Future<void> fakeBattery(
    String serial, {
    required int level,
    required bool isUnplugged,
  }) => _adb.shell(
    serial,
    [
      'dumpsys battery set level ${level.clamp(0, 100)}',
      if (isUnplugged) 'dumpsys battery unplug',
    ].join('; '),
    announce: true,
  );

  Future<void> resetBattery(String serial) =>
      _adb.shell(serial, 'dumpsys battery reset', announce: true);

  Future<List<PortRule>> portRules(String serial) async {
    final forward = await _adb.output(['-s', serial, 'forward', '--list']);
    final reverse = await _adb.output(['-s', serial, 'reverse', '--list']);
    return [
      // `forward --list` reports every device, so filter by serial.
      ...parsePortRules(
        forward.split('\n').where((l) => l.startsWith('$serial ')).join('\n'),
        isReverse: false,
      ),
      ...parsePortRules(reverse, isReverse: true),
    ];
  }

  Future<void> addPortRule(String serial, PortRule rule) {
    _check(rule.from);
    _check(rule.to);
    final direction = rule.isReverse ? 'reverse' : 'forward';
    return _adb.output([
      '-s',
      serial,
      direction,
      rule.from,
      rule.to,
    ], announce: true);
  }

  Future<void> removePortRule(String serial, PortRule rule) {
    final direction = rule.isReverse ? 'reverse' : 'forward';
    return _adb.output([
      '-s',
      serial,
      direction,
      '--remove',
      rule.from,
    ], announce: true);
  }

  Future<bool> _isOn(String serial, DeviceSetting setting) async {
    final output = (await _adb.shell(serial, switch (setting) {
      DeviceSetting.darkTheme => 'cmd uimode night',
      DeviceSetting.layoutBounds => 'getprop debug.layout',
      DeviceSetting.showTaps => 'settings get system show_touches',
      DeviceSetting.stayAwake => 'settings get global stay_on_while_plugged_in',
      DeviceSetting.noAnimations =>
        'settings get global animator_duration_scale',
      DeviceSetting.batterySaver => 'settings get global low_power',
    })).trim();
    return switch (setting) {
      DeviceSetting.darkTheme => output.endsWith('yes'),
      DeviceSetting.layoutBounds => output == 'true',
      DeviceSetting.showTaps => output == '1',
      DeviceSetting.stayAwake => (int.tryParse(output) ?? 0) > 0,
      // "null" means the default scale of 1.
      DeviceSetting.noAnimations => double.tryParse(output) == 0,
      DeviceSetting.batterySaver => output == '1',
    };
  }

  void _check(String socket) {
    if (!isValidSocket(socket)) {
      throw AdbException(AdbFailure.commandFailed, 'Invalid socket: $socket');
    }
  }
}
