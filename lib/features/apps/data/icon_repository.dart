import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import '../../../core/adb/adb_client.dart';
import '../domain/app_info.dart';
import 'device_helper.dart';
import 'icon_cache.dart';

/// Gets app icons from the cache, or else from the device, which draws them
/// through the [DeviceHelper].
final class AppIconRepository {
  AppIconRepository(this._adb, this._cache, this._helper);

  static const int _pixels = 96;
  static const int _batchSize = 40;
  static const Duration _batchTimeout = Duration(seconds: 60);

  /// Failures in a row, without an icon between them, after which the device
  /// is taken to be gone.
  static const int _maxFailures = 3;
  static final RegExp _safeName = RegExp(r'^[A-Za-z0-9_.]+$');

  final AdbClient _adb;
  final IconCache _cache;
  final DeviceHelper _helper;

  /// Icons by package name: first the cached ones, then the rest in batches.
  Stream<Map<String, Uint8List>> icons(
    String serial,
    List<AppInfo> apps,
  ) async* {
    final folder = await _folder(serial);
    final cached = <String, Uint8List>{};
    final missing = <String, String>{};
    for (final app in apps) {
      final name = app.packageName;
      if (!_safeName.hasMatch(name)) {
        continue;
      }
      final key = '$name@${int.tryParse(app.versionCode ?? '') ?? 0}';
      final bytes = await _cache.read(folder, key);
      if (bytes == null || bytes.isEmpty) {
        missing[name] = key;
      } else {
        cached[name] = bytes;
      }
    }
    yield cached;
    if (missing.isNotEmpty) {
      yield* _fetch(serial, folder, missing);
    }
  }

  Future<void> clear() => _cache.clear();

  Stream<Map<String, Uint8List>> _fetch(
    String serial,
    String folder,
    Map<String, String> keys,
  ) async* {
    final session = await _helper.open(serial);
    try {
      yield* _batches(
        session,
        keys.keys.toList(),
      ).asyncMap((output) => _store(folder, keys, output));
      await _cache.removeOlder(folder, keys.values.toSet());
    } finally {
      await session.close();
    }
  }

  /// The helper's output for all [names]. One app whose icon crashes or stalls
  /// the helper is skipped, so that the others still get theirs.
  Stream<String> _batches(HelperSession session, List<String> names) async* {
    var size = _batchSize;
    var failures = 0;
    var next = 0;
    while (next < names.length) {
      final batch = names.skip(next).take(size).toList();
      final AdbOutput output;
      try {
        output = await session.runPartly([
          'icons',
          '$_pixels',
          ...batch,
        ], timeout: _batchTimeout);
      } on AdbException catch (error) {
        if (error.failure != AdbFailure.timedOut ||
            ++failures >= _maxFailures) {
          rethrow;
        }
        // Too slow for this many, unless it was a single app that stalled.
        next += size == 1 ? 1 : 0;
        size = max(1, size ~/ 4);
        continue;
      }
      if (output.exitCode == 0) {
        next += batch.length;
        failures = 0;
        yield output.stdout;
        continue;
      }
      // Icons come in order, so the one after the last is what crashed it.
      final drawn = _countDrawn(batch, output.stdout);
      failures = drawn == 0 ? failures + 1 : 0;
      if (failures >= _maxFailures) {
        throw AdbException(AdbFailure.commandFailed, output.message);
      }
      next += min(drawn + 1, batch.length);
      yield output.stdout;
    }
  }

  int _countDrawn(List<String> batch, String output) {
    final lines = const LineSplitter().convert(output);
    return batch
        .takeWhile((name) => lines.any((line) => line.startsWith('$name\t')))
        .length;
  }

  /// Saves the icons in the helper's output and returns them. One that could
  /// not be drawn is not saved, so that it is tried again next time.
  Future<Map<String, Uint8List>> _store(
    String folder,
    Map<String, String> keys,
    String output,
  ) async {
    final found = <String, Uint8List>{};
    for (final line in const LineSplitter().convert(output)) {
      final [name, ...rest] = line.split('\t');
      final key = keys[name];
      if (key == null || rest.length != 1) {
        continue;
      }
      try {
        final bytes = base64.decode(rest.single.trim());
        if (bytes.isNotEmpty) {
          await _cache.write(folder, key, bytes);
          found[name] = bytes;
        }
      } on FormatException {
        continue;
      }
    }
    return found;
  }

  /// Identifies the Android build, whose theme shapes how icons look. FNV-1a
  /// is enough here, as this only names a folder.
  Future<String> _folder(String serial) async {
    final build = await _adb.shell(serial, 'getprop ro.build.fingerprint');
    var hash = 0x811c9dc5;
    for (final unit in build.trim().codeUnits) {
      hash = ((hash ^ unit) * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16);
  }
}
