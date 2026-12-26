import 'dart:async';

import '../../../core/adb/adb_client.dart';
import '../../../core/copy_reporter.dart';
import '../../../core/transfer.dart';
import '../../files/data/local_size.dart';
import '../domain/device.dart';
import '../domain/mdns_service.dart';
import 'device_parsers.dart';

/// Device discovery and connection operations.
final class DeviceRepository {
  DeviceRepository(this._adb, {this._localSize = localSize});

  final AdbClient _adb;

  /// Measures a file on this computer.
  final Future<int?> Function(String path) _localSize;
  final Map<String, _Details> _details = {};

  Future<List<Device>> devices() async {
    final output = await _adb.output(['devices', '-l']);
    final listed = parseDeviceList(output);
    // An address can be reused, so nothing is kept for a device that left.
    final serials = {for (final device in listed) device.serial};
    _details.removeWhere((serial, _) => !serials.contains(serial));
    return Future.wait(listed.map(_withDetails));
  }

  Future<List<MdnsService>> services() async =>
      parseMdnsServices(await _adb.output(['mdns', 'services']));

  /// `adb connect` exits successfully even when it fails, so the message is
  /// what decides.
  Future<void> connect(String address) async {
    final result = await _adb.run(['connect', address], announce: true);
    final message = result.message;
    if (!message.startsWith('connected to') &&
        !message.startsWith('already connected')) {
      throw AdbException(AdbFailure.commandFailed, message);
    }
  }

  Future<void> disconnect(String serial) =>
      _adb.output(['disconnect', serial], announce: true);

  Future<void> pair(String address, String code) async {
    final result = await _adb.run(['pair', address, code], announce: true);
    if (!result.stdout.contains('Successfully paired')) {
      throw AdbException(AdbFailure.commandFailed, result.message);
    }
  }

  /// Moves a USB device to adb over Wi-Fi on port 5555 and returns the
  /// address it is now connected at.
  Future<String> switchToWifi(String serial) async {
    final addresses = await _adb.shell(serial, 'ip -f inet addr show wlan0');
    final ip = RegExp(r'inet (\d+\.\d+\.\d+\.\d+)').firstMatch(addresses)?[1];
    if (ip == null) {
      throw const AdbException(AdbFailure.commandFailed, 'No Wi-Fi address');
    }
    await _adb.output(['-s', serial, 'tcpip', '5555'], announce: true);
    // adbd restarts after `tcpip`; give it a moment before connecting.
    await Future<void>.delayed(const Duration(seconds: 2));
    await connect('$ip:5555');
    return '$ip:5555';
  }

  /// Restarts the device normally, which also takes it out of recovery.
  Future<void> reboot(String serial) =>
      _adb.output(['-s', serial, 'reboot'], announce: true);

  /// Sends an update package to a device waiting in sideload mode, which
  /// reads it as it installs.
  Future<void> sideload(
    String serial,
    String path, {
    required CopyListener onProgress,
  }) async {
    int? size;
    unawaited(_localSize(path).then((found) => size = found));
    final reporter = CopyReporter(onProgress, isEstimate: true);
    final result = await _adb.run(
      ['-s', serial, 'sideload', path],
      timeout: const Duration(minutes: 30),
      announce: true,
      onOutput: (text) {
        final percent = parseSideloadPercent(text);
        if (percent != null) {
          _reportSideload(percent, size, reporter, onProgress);
        }
      },
    );
    if (result.exitCode != 0) {
      // With this summary adb did its part, but the device reported failure.
      final isRefused = result.stdout.contains('Total xfer');
      throw AdbException(
        AdbFailure.commandFailed,
        isRefused ? 'The device could not install it.' : result.message,
      );
    }
  }

  void _reportSideload(
    int percent,
    int? size,
    CopyReporter reporter,
    CopyListener onProgress,
  ) {
    if (size == null) {
      onProgress(CopyStats(copied: percent, total: 100, isEstimate: true));
      return;
    }
    // adb counts sending the whole package once as 47%, as the device reads
    // it about twice: to verify it and to install it.
    reporter.add(percent * size ~/ 47, 100 * size ~/ 47);
  }

  Future<void> restartServer() async {
    await _adb.output(['kill-server'], announce: true);
    await _adb.output(['start-server'], announce: true);
  }

  Future<Device> _withDetails(Device device) async {
    if (!device.isOnline) {
      _details.remove(device.serial);
      return device;
    }
    final details = _details[device.serial] ?? await _readDetails(device);
    return device.withDetails(
      androidVersion: details?.release,
      apiLevel: details?.api,
      hardwareSerial: details?.serialNumber,
      isTablet: details?.isTablet ?? false,
    );
  }

  Future<_Details?> _readDetails(Device device) async {
    try {
      final output = await _adb.shell(
        device.serial,
        'getprop ro.build.version.release; getprop ro.build.version.sdk; '
        'getprop ro.serialno; getprop ro.build.characteristics',
      );
      final lines = [for (final line in output.trim().split('\n')) line.trim()];
      if (lines.length < 2) {
        return null;
      }
      return _details[device.serial] = (
        release: lines[0],
        api: lines[1],
        serialNumber: lines.elementAtOrNull(2),
        // A comma-separated list, for example `tablet,nosdcard`.
        isTablet: lines.elementAtOrNull(3)?.contains('tablet') ?? false,
      );
    } on AdbException {
      // These details are optional; the device is still listed.
      return null;
    }
  }
}

typedef _Details = ({
  String release,
  String api,
  String? serialNumber,
  bool isTablet,
});
