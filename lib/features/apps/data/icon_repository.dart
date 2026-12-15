import 'dart:convert';
import 'dart:typed_data';

import '../../../core/adb/adb_client.dart';
import '../domain/app_info.dart';
import 'icon_cache.dart';

/// Gets app icons from the cache, or else from the device. adb has no command
/// for icons, so a small helper is pushed to the device and run there; see
/// `tool/icon_dumper/IconDumper.java`.
final class AppIconRepository {
  AppIconRepository(this._adb, this._cache, this._helper);

  static const int _pixels = 96;
  static const int _batchSize = 40;
  static const String _helperClass =
      'io.github.sourajitk.adbdashboard.IconDumper';
  static final RegExp _safeName = RegExp(r'^[A-Za-z0-9_.]+$');

  final AdbClient _adb;
  final IconCache _cache;

  /// The path of the helper on this computer.
  final Future<String> Function() _helper;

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
      if (bytes == null) {
        missing[name] = key;
      } else if (bytes.isNotEmpty) {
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
    // A unique name lets two loads run without removing each other's helper.
    final remote =
        '/data/local/tmp/adb_dashboard_icons_'
        '${DateTime.now().microsecondsSinceEpoch}.jar';
    await _adb.output(['-s', serial, 'push', await _helper(), remote]);
    try {
      final names = keys.keys.toList();
      for (var start = 0; start < names.length; start += _batchSize) {
        final batch = names.skip(start).take(_batchSize);
        final output = await _adb.shell(
          serial,
          'CLASSPATH=$remote app_process /system/bin '
          '$_helperClass $_pixels ${batch.join(' ')}',
        );
        yield await _store(folder, keys, output);
      }
      await _cache.removeOlder(folder, keys.values.toSet());
    } finally {
      await _adb.run(['-s', serial, 'shell', 'rm -f $remote']);
    }
  }

  /// Saves the icons in the helper's output and returns them.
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
        await _cache.write(folder, key, bytes);
        if (bytes.isNotEmpty) {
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
