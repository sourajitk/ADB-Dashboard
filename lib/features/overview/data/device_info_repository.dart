import '../../../core/adb/adb_client.dart';
import '../../../core/transfer.dart';
import '../../files/data/file_repository.dart';
import '../domain/device_info.dart';
import 'info_parsers.dart';

/// Reads a device's state and performs whole-device actions.
final class DeviceInfoRepository {
  DeviceInfoRepository(this._adb, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      _files = FileRepository(_adb);

  /// `screenrecord` stops by itself after three minutes.
  static const Duration _recordTimeout = Duration(minutes: 4);

  final AdbClient _adb;
  final FileRepository _files;
  final DateTime Function() _clock;

  Future<DeviceInfo> info(String serial) async {
    final [
      battery,
      storage,
      memory,
      size,
      density,
      properties,
    ] = await Future.wait([
      _adb.shell(serial, 'dumpsys battery'),
      _adb.shell(serial, 'df -k /data'),
      _adb.shell(serial, 'cat /proc/meminfo'),
      _adb.shell(serial, 'wm size'),
      _adb.shell(serial, 'wm density'),
      _adb.shell(
        serial,
        'getprop ro.build.version.release; '
        'getprop ro.build.version.sdk; getprop ro.product.cpu.abi',
      ),
    ]);
    final power = parseBattery(battery);
    final disk = parseStorage(storage);
    final ram = parseMemory(memory);
    final lines = properties.trim().split('\n').map((l) => l.trim()).toList();
    return DeviceInfo(
      batteryLevel: power.level,
      isCharging: power.isCharging,
      batteryCelsius: power.celsius,
      storageFreeKb: disk.freeKb,
      storageTotalKb: disk.totalKb,
      ramFreeKb: ram.freeKb,
      ramTotalKb: ram.totalKb,
      androidVersion: lines.elementAtOrNull(0),
      apiLevel: lines.elementAtOrNull(1),
      abi: lines.elementAtOrNull(2),
      resolution: parseWindowManager(size),
      density: int.tryParse(parseWindowManager(density) ?? ''),
    );
  }

  /// Saves the screen into [directory]. A [tag] tells apart files taken from
  /// several devices at once.
  Future<void> screenshot(
    String serial,
    String directory, {
    String tag = '',
  }) async {
    final safeTag = tag.replaceAll(RegExp('[^A-Za-z0-9_-]'), '_');
    final suffix = safeTag.isEmpty ? '' : '-$safeTag';
    final name = 'screenshot$suffix-${_stamp()}.png';
    final remote = '/sdcard/$name';
    await _adb.shell(serial, 'screencap -p $remote', announce: true);
    await _collect(serial, remote, '$directory/$name');
  }

  /// Records until [stopRecording] is called or the device's time limit, then
  /// saves the video into [directory], telling [onSaving] how far that is.
  Future<void> record(
    String serial,
    String directory, {
    required void Function(Transfer transfer) onSaving,
  }) async {
    final name = 'recording-${_stamp()}.mp4';
    final remote = '/sdcard/$name';
    // The exit status after being interrupted varies between devices, so the
    // pull below is what reveals a failed recording.
    await _adb.run(
      ['-s', serial, 'shell', 'screenrecord $remote'],
      timeout: _recordTimeout,
      announce: true,
    );
    final saving = Transfer(name);
    onSaving(saving);
    // Give the encoder a moment to finish writing the file.
    await Future<void>.delayed(const Duration(seconds: 1));
    await _collect(
      serial,
      remote,
      '$directory/$name',
      onProgress: (stats) => onSaving(saving.withStats(stats)),
    );
  }

  Future<void> stopRecording(String serial) =>
      _adb.shell(serial, 'pkill -INT screenrecord', announce: true);

  Future<void> reboot(String serial) =>
      _adb.output(['-s', serial, 'reboot'], announce: true);

  /// Runs a command the user typed, returning everything it printed.
  Future<String> runCommand(String serial, String command) async {
    final result = await _adb.run([
      '-s',
      serial,
      'shell',
      command,
    ], announce: true);
    return '${result.stdout}${result.stderr}'.trimRight();
  }

  Future<void> _collect(
    String serial,
    String remote,
    String local, {
    CopyListener? onProgress,
  }) async {
    await _files.pullTo(serial, remote, local, onProgress: onProgress);
    await _adb.shell(serial, 'rm -f ${shellQuote(remote)}');
  }

  String _stamp() => _clock()
      .toIso8601String()
      .substring(0, 19)
      .replaceAll(RegExp('[:T]'), '-');
}
