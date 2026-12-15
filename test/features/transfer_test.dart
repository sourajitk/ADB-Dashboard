import 'dart:async';

import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/core/copy_meter.dart';
import 'package:adb_dashboard/core/transfer.dart';
import 'package:adb_dashboard/features/files/data/file_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_adb_client.dart';

const _second = Duration(seconds: 1);

void main() {
  testWidgets('reports size and speed while a copy runs', (tester) async {
    final copy = Completer<void>();
    final seen = <CopyStats>[];
    var size = 0;
    final done = measureCopy(
      copy: () => copy.future,
      total: () async => 100,
      copied: () async => size,
      onProgress: seen.add,
    );
    await tester.pump();

    size = 20;
    await tester.pump(_second);
    size = 60;
    await tester.pump(_second);

    expect(seen.map((s) => s.copied), [0, 20, 60]);
    expect(seen.map((s) => s.bytesPerSecond), [null, 20, 30]);
    expect(seen.last.fraction, 0.6);

    copy.complete();
    await done;
    await tester.pump(_second * 3);
    expect(seen, hasLength(3));
  });

  testWidgets('stops measuring when a copy fails', (tester) async {
    final copy = Completer<void>();
    var measured = 0;
    final done = measureCopy(
      copy: () => copy.future,
      total: () async => null,
      copied: () async => ++measured,
      onProgress: (_) {},
    );
    final failure = expectLater(done, throwsA(isA<AdbException>()));
    await tester.pump(_second);

    copy.completeError(const AdbException(AdbFailure.commandFailed));
    await failure;
    await tester.pump(_second * 3);

    expect(measured, 1);
  });

  test('adds up the sizes of the files on the device', () async {
    final adb = FakeAdbClient(
      (_) => const AdbOutput(stdout: '10\r\n32\nfind: warning\n'),
    );

    expect(await FileRepository(adb).remoteSize('s1', "/sdcard/a b's"), 42);
    expect(
      adb.commands.single,
      "-s s1 shell find -H '/sdcard/a b'\\''s' -type f -exec stat -c %s {} +",
    );
  });

  test('a push measures the local source and the remote copy', () async {
    final adb = FakeAdbClient();
    final measured = <String>[];
    final repository = FileRepository(
      adb,
      localSize: (path) async {
        measured.add(path);
        return 7;
      },
    );
    final seen = <CopyStats>[];

    await repository.push('s1', '/tmp/a.txt', '/sdcard', onProgress: seen.add);

    expect(measured, ['/tmp/a.txt']);
    expect(seen.single.total, 7);
    expect(adb.commands, ['-s s1 push /tmp/a.txt /sdcard/']);
  });
}
