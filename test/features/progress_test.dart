import 'dart:async';

import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/core/copy_reporter.dart';
import 'package:adb_dashboard/core/transfer.dart';
import 'package:adb_dashboard/features/apps/data/apk_saver.dart';
import 'package:adb_dashboard/features/apps/data/app_repository.dart';
import 'package:adb_dashboard/features/devices/data/device_parsers.dart';
import 'package:adb_dashboard/features/devices/data/device_repository.dart';
import 'package:adb_dashboard/features/files/data/file_repository.dart';
import 'package:adb_dashboard/features/overview/data/device_info_repository.dart';
import 'package:adb_dashboard/features/overview/presentation/screen_recorder.dart';
import 'package:adb_dashboard/l10n/app_localizations_en.dart';
import 'package:adb_dashboard/shared/transfer_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';
import '../support/fake_adb_client.dart';

const _megabyte = 1024 * 1024;

void main() {
  final l10n = AppLocalizationsEn();

  group('describing a copy', () {
    test('gives the share, the amount and the speed', () {
      expect(
        describeCopy(
          l10n,
          const CopyStats(
            copied: 24 * _megabyte,
            total: 38 * _megabyte,
            bytesPerSecond: 11.0 * _megabyte,
          ),
        ),
        '63% · 24 MB of 38 MB · 11 MB/s',
      );
    });

    test('leaves out what is not known', () {
      expect(describeCopy(l10n, const CopyStats(copied: 512)), '512 B');
      expect(
        describeCopy(
          l10n,
          const CopyStats(copied: 47, total: 100, isEstimate: true),
        ),
        'About 47%',
      );
    });

    test('says 100% only at the end', () {
      expect(wholePercent(0.9999), 99);
      expect(wholePercent(1), 100);
    });
  });

  test('reports at a readable pace, and always the end', () {
    var now = Duration.zero;
    final seen = <CopyStats>[];
    final reporter = CopyReporter(seen.add, elapsed: () => now);
    for (final (ms, bytes) in [(0, 1), (100, 10), (500, 50), (900, 100)]) {
      now = Duration(milliseconds: ms);
      reporter.add(bytes, 100);
    }

    expect(seen.map((s) => s.copied), [1, 50, 100]);
    expect(seen.first.bytesPerSecond, isNull, reason: 'too early to tell');
    expect(seen[1].bytesPerSecond, 100);
  });

  group('sideloading', () {
    test('reads the latest percentage adb printed', () {
      expect(parseSideloadPercent("\rserving: 'a 5% b.zip'  (~7%)   "), 7);
      expect(parseSideloadPercent('(~7%)   \rserving: (~8%)'), 8);
      expect(parseSideloadPercent("sending: 'a.zip'   47%    \r"), 47);
      expect(parseSideloadPercent('(~104%)'), 100);
      expect(parseSideloadPercent('Total xfer: 2.01x'), isNull);
    });

    test('fails when the device reports a failure', () async {
      final repository = DeviceRepository(
        FakeAdbClient(
          (_) => const AdbOutput(exitCode: 1, stdout: '\rTotal xfer: 1.00x\n'),
        ),
        localSize: (_) async => 100,
      );

      await expectLater(
        repository.sideload('r1', '/x/a.zip', onProgress: (_) {}),
        throwsA(isA<AdbException>()),
      );
    });

    testWidgets('shows how far the device is', (tester) async {
      const command = '-s r1 sideload /x/a.zip';
      final end = Completer<void>();
      final adb = FakeAdbClient(
        (command) => command == 'devices -l'
            ? const AdbOutput(stdout: 'r1 sideload transport_id:1\n')
            : respondWithFixtures(command),
      )..hold = (given) => given == command ? end.future : null;
      await pumpApp(
        tester,
        adb: adb,
        dialogs: FakeDialogs(pickedFile: '/x/a.zip'),
      );
      final button = find.widgetWithText(FilledButton, 'Sideload');
      await tester.tap(button);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(AlertDialog), matching: button),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      adb.outputs[command]!("\rserving: '/x/a.zip'  (~40%)    ");
      await tester.pump();

      expect(find.text('Installing a.zip on r1…'), findsOneWidget);
      expect(find.text('About 40%'), findsOneWidget);
      expect(tester.widget<FilledButton>(button).onPressed, isNull);

      end.complete();
      await tester.pumpAndSettle();
      expect(find.text('Installing a.zip on r1…'), findsNothing);
      await closeApp(tester);
    });
  });

  test('saves every part of an app, counting them', () async {
    final adb = FakeAdbClient(
      (command) => AdbOutput(
        stdout: command.contains('pm path')
            ? 'package:/data/app/x/base.apk\npackage:/data/app/x/split.apk\n'
            : '100\n',
      ),
    );
    final seen = <Transfer>[];
    await ApkSaver(
      AppRepository(adb),
      FileRepository(adb, localSize: (_) async => 0),
    ).save('s1', 'a.b', '/tmp', onProgress: seen.add);

    expect(adb.commands.where((c) => c.contains(' pull ')), [
      '-s s1 pull /data/app/x/base.apk /tmp/a.b-base.apk',
      '-s s1 pull /data/app/x/split.apk /tmp/a.b-split.apk',
    ]);
    expect(
      {for (final t in seen) (t.name, t.index, t.count)},
      {('a.b-base.apk', 1, 2), ('a.b-split.apk', 2, 2)},
    );
    expect(seen.last.stats?.total, 100);
  });

  testWidgets('counts the time of a recording, then its saving', (
    tester,
  ) async {
    final end = Completer<void>();
    final pull = Completer<void>();
    final adb = FakeAdbClient((_) => const AdbOutput(stdout: '100\n'))
      ..hold = (command) => command.contains('shell screenrecord')
          ? end.future
          : command.contains(' pull ')
          ? pull.future
          : null;
    final recorder = ScreenRecorder(DeviceInfoRepository(adb));
    final done = recorder.record('s1', '/tmp');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(recorder.of('s1')?.elapsed, const Duration(seconds: 2));
    expect(recorder.of('s1')?.saving, isNull);

    end.complete();
    await tester.pump();
    expect(recorder.of('s1')?.saving?.name, startsWith('recording-'));
    await tester.pump(const Duration(seconds: 1));
    expect(recorder.of('s1')?.saving?.stats?.total, 100);

    pull.complete();
    expect(await done, isNull);
    expect(recorder.of('s1'), isNull);
    recorder.dispose();
  });
}
