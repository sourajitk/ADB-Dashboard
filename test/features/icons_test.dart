import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/core/atomic_write.dart';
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

/// A device whose helper answers [draw] for the packages it is asked for.
FakeAdbClient _drawing(AdbOutput Function(List<String> names) draw) =>
    FakeAdbClient(
      (command) => command.contains('AppHelper icons')
          ? draw(command.split(' icons 96 ').last.split(' '))
          : const AdbOutput(stdout: 'build/1'),
    );

String _lines(Iterable<String> names) => [
  for (final name in names) '$name\t${base64.encode([1])}\n',
].join();

/// Which of [count] apps get an icon.
Future<Set<String>> _packages(FakeAdbClient adb, int count) async {
  final apps = [
    for (var i = 0; i < count; i++) AppInfo(packageName: 'p.app$i'),
  ];
  final icons = _repository(adb, MemoryIconCache()).icons('s1', apps);
  return {await for (final found in icons) ...found.keys};
}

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
    // One that could not be drawn is tried again, and only that one.
    final again = adb.commands.where((c) => c.contains('AppHelper')).single;
    expect(again, endsWith('AppHelper icons 96 b.blank'));
  });

  test('skips an app that crashes the helper, and goes on', () async {
    final adb = _drawing((names) {
      final crash = names.indexOf('p.app5');
      return crash < 0
          ? AdbOutput(stdout: _lines(names))
          : AdbOutput(exitCode: 134, stdout: _lines(names.take(crash)));
    });

    final found = await _packages(adb, 100);

    expect(found, hasLength(99));
    expect(found, isNot(contains('p.app5')));
  });

  test('asks for fewer at a time when the device is slow', () async {
    final adb = _drawing(
      (names) => names.length > 10
          ? throw const AdbException(AdbFailure.timedOut)
          : AdbOutput(stdout: _lines(names)),
    );

    expect(await _packages(adb, 45), hasLength(45));
  });

  test('gives up soon on a device that is gone', () async {
    final adb = _drawing(
      (_) => const AdbOutput(exitCode: 1, stderr: 'error: device not found'),
    );

    await expectLater(_packages(adb, 100), throwsA(isA<AdbException>()));
    expect(adb.commands.where((c) => c.contains('AppHelper')), hasLength(3));
  });

  test('replaces a file whole and leaves nothing behind', () async {
    final root = Directory.systemTemp.createTempSync('atomic');
    addTearDown(() => root.deleteSync(recursive: true));
    final file = File('${root.path}/sub/icon.png');

    await writeAtomically(file, [1, 2]);
    await writeAtomically(file, [3]);

    expect(await file.readAsBytes(), [3]);
    expect(file.parent.listSync(), hasLength(1));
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
