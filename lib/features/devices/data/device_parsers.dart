import 'dart:math' as math;

import '../domain/device.dart';
import '../domain/mdns_service.dart';

final RegExp _deviceLine = RegExp(
  r'^(.+?)\s+(device|offline|unauthorized|authorizing|connecting|recovery|'
  r'sideload|bootloader|no permissions|host|detached)\b(.*)$',
);
final RegExp _model = RegExp(r'\bmodel:(\S+)');
final RegExp _mdnsLine = RegExp(r'^(.+?)\s+(_adb[\w-]*\._tcp)\.?\s+(\S+:\d+)$');

/// Parses the output of `adb devices -l`.
List<Device> parseDeviceList(String output) => [
  for (final line in output.split('\n'))
    if (_deviceLine.firstMatch(line.trimRight()) case final match?)
      Device(
        serial: match[1]!,
        state: _stateFor(match[2]!),
        model: _model.firstMatch(match[3]!)?[1]?.replaceAll('_', ' '),
      ),
];

DeviceState _stateFor(String word) => switch (word) {
  'device' => DeviceState.online,
  'unauthorized' || 'authorizing' => DeviceState.unauthorized,
  'offline' || 'connecting' => DeviceState.offline,
  'no permissions' => DeviceState.noPermissions,
  'recovery' => DeviceState.recovery,
  'sideload' => DeviceState.sideload,
  _ => DeviceState.other,
};

/// Parses the output of `adb mdns services`.
List<MdnsService> parseMdnsServices(String output) => [
  for (final line in output.split('\n'))
    if (_mdnsLine.firstMatch(line.trim()) case final match?)
      MdnsService(name: match[1]!, type: match[2]!, address: match[3]!),
];

/// adb's progress, as in `serving: 'update.zip'  (~47%)`, or `  47%` to old
/// recoveries.
final RegExp _sideloadPercent = RegExp(r'(?:\(~| )(\d{1,3})%');

/// The latest percentage in what `adb sideload` printed, or null if there is
/// none.
int? parseSideloadPercent(String output) {
  final last = _sideloadPercent.allMatches(output).lastOrNull;
  return last == null ? null : math.min(100, int.parse(last[1]!));
}
