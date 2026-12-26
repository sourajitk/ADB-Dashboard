@TestOn('!windows')
library;

import 'dart:async';
import 'dart:io';

import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/core/adb/process_adb_client.dart';
import 'package:flutter_test/flutter_test.dart';

/// Stands in for adb: logs what it is asked, and for `logcat` never ends.
const String _script = r'''
#!/bin/sh
echo "$1" >> "$(dirname "$0")/log"
if [ "$1" = logcat ]; then
  echo started
  exec sleep 60
fi
if [ "$1" = sideload ]; then
  printf '\r(~1%%)'
  sleep 0.3
  printf '\r(~2%%)'
fi
''';

void main() {
  late Directory temp;
  late File log;
  late ProcessAdbClient adb;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('adb_client_test');
    log = File('${temp.path}/log');
    final script = File('${temp.path}/adb');
    await script.writeAsString(_script);
    await Process.run('chmod', ['755', script.path]);
    adb = ProcessAdbClient(executable: () => script.path);
  });

  tearDown(() => temp.delete(recursive: true));

  test('closing ends running commands, then stops the server', () async {
    final started = Completer<void>();
    final ended = Completer<void>();
    final lines = adb
        .lines(['logcat'])
        .listen((_) => started.complete(), onDone: ended.complete);
    await started.future;

    await adb.close();

    await ended.future.timeout(const Duration(seconds: 5));
    expect(await log.readAsLines(), ['logcat', 'kill-server']);
    await lines.cancel();
  });

  test('passes on output while the command runs', () async {
    final pieces = <String>[];
    var isDone = false;
    final result = await adb.run(
      ['sideload'],
      onOutput: (text) {
        expect(isDone, isFalse);
        pieces.add(text);
      },
    );
    isDone = true;

    expect(pieces, ['\r(~1%)', '\r(~2%)']);
    expect(result.stdout, pieces.join());
  });

  test('runs nothing after closing, which would restart the server', () async {
    await adb.close();
    await adb.close();

    await expectLater(adb.run(['devices']), throwsA(isA<AdbException>()));
    expect(await log.readAsLines(), ['kill-server']);
  });

  test('a command being started while closing is refused', () async {
    final command = expectLater(
      adb.run(['devices']),
      throwsA(isA<AdbException>()),
    );
    await adb.close();
    await command;
  });

  test('closes without an adb that can run', () async {
    await ProcessAdbClient(executable: () => null).close();
    await ProcessAdbClient(executable: () => '/no/such/adb').close();
  });
}
