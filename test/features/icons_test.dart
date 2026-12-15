import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/apps/data/device_helper.dart';
import 'package:adb_dashboard/features/apps/data/icon_cache.dart';
import 'package:adb_dashboard/features/apps/data/icon_repository.dart';
import 'package:adb_dashboard/features/apps/domain/app_info.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/app_harness.dart';
import '../support/fake_adb_client.dart';

const _apps = [
  AppInfo(packageName: 'a.drawn', versionCode: '3'),
  AppInfo(packageName: 'b.blank', versionCode: '1'),
  AppInfo(packageName: 'c; reboot'),
];

/// Answers the helper with one icon and one app it could not draw.
AdbOutput _device(String command) => AdbOutput(
  stdout: command.contains('AppHelper icons')
      ? 'a.drawn\t${base64.encode([1, 2, 3])}\r\nb.blank\t\nWARNING: x\n'
      : 'build/1',
);

AppIconRepository _repository(FakeAdbClient adb, IconCache cache) =>
    AppIconRepository(adb, cache, DeviceHelper(adb, () async => '/helper.jar'));

Future<Map<String, Uint8List>> _collect(AppIconRepository repository) async => {
  await for (final found in repository.icons('s1', _apps)) ...found,
};

void main() {
  test('fetches once, then answers from the cache', () async {
    final adb = FakeAdbClient(_device);
    final cache = MemoryIconCache();
    final repository = _repository(adb, cache);

    final first = await _collect(repository);
    expect(first.keys, ['a.drawn']);
    expect(first['a.drawn'], [1, 2, 3]);
    final helper = adb.commands.where((c) => c.contains('AppHelper')).single;
    expect(helper, endsWith('AppHelper icons 96 a.drawn b.blank'));
    expect(adb.commands.last, contains('rm -f /data/local/tmp/'));

    adb.commands.clear();
    final second = await _collect(repository);
    expect(second.keys, ['a.drawn']);
    expect(adb.commands, ['-s s1 shell getprop ro.build.fingerprint']);
  });

  test('removes the helper when loading stops early', () async {
    final adb = FakeAdbClient(_device);
    final repository = _repository(adb, MemoryIconCache());

    // The first event holds the cached icons, the second the first batch.
    await repository.icons('s1', _apps).take(2).drain<void>();

    expect(adb.commands.last, contains('rm -f /data/local/tmp/'));
  });

  test('the disk cache replaces older versions and can be cleared', () async {
    final root = Directory.systemTemp.createTempSync('icons');
    addTearDown(() {
      if (root.existsSync()) {
        root.deleteSync(recursive: true);
      }
    });
    final cache = DiskIconCache(root);
    await cache.write('f', 'a.b@1', Uint8List.fromList([1]));
    await cache.write('f', 'a.b@2', Uint8List.fromList([2]));
    await cache.write('f', 'c.d@1', Uint8List.fromList([3]));

    await cache.removeOlder('f', {'a.b@2'});

    expect(await cache.read('f', 'a.b@1'), isNull);
    expect(await cache.read('f', 'a.b@2'), [2]);
    expect(await cache.read('f', 'c.d@1'), [3]);
    await cache.clear();
    expect(await cache.read('f', 'a.b@2'), isNull);
    await cache.clear();
  });
}
