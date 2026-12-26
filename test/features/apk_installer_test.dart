import 'dart:async';

import 'package:adb_dashboard/app/theme.dart';
import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/apps/data/apk_installer.dart';
import 'package:adb_dashboard/features/apps/domain/apk_install.dart';
import 'package:adb_dashboard/features/batch/domain/batch.dart';
import 'package:adb_dashboard/features/batch/presentation/widgets/results_card.dart';
import 'package:adb_dashboard/features/files/data/file_repository.dart';
import 'package:adb_dashboard/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/fake_adb_client.dart';

const _home = 'mCurrentFocus=Window{1a u0 com.sec.android.launcher/.Home}';
const _playProtect =
    'mCurrentFocus=Window{2b u0 com.android.vending/com.google.Verify}';
const _check = Duration(seconds: 2);

void main() {
  test('recognizes screens that ask about an installation', () {
    expect(showsInstallPrompt(_playProtect), isTrue);
    expect(
      showsInstallPrompt(
        'mCurrentFocus=Window{3c u0 com.google.android.packageinstaller/.A}',
      ),
      isTrue,
    );
    expect(showsInstallPrompt(_home), isFalse);
    expect(showsInstallPrompt('mCurrentFocus=null'), isFalse);
  });

  /// Starts an installation that lasts until [end] completes.
  (List<ApkPhase>, Future<void>) start(
    Completer<void> end,
    String Function() focus,
  ) {
    final adb = FakeAdbClient(
      (command) => AdbOutput(
        stdout: command.contains('pm install') ? 'Success' : focus(),
      ),
    )..hold = (command) => command.contains('pm install') ? end.future : null;
    final phases = <ApkPhase>[];
    final done =
        ApkInstaller(
          adb,
          FileRepository(adb, localSize: (_) async => 100),
        ).install(
          's1',
          "/x/it's.apk",
          onProgress: (phase, [_]) {
            if (phases.lastOrNull != phase) {
              phases.add(phase);
            }
          },
        );
    return (phases, done);
  }

  testWidgets('tells when the phone asks to confirm', (tester) async {
    final end = Completer<void>();
    var focus = _home;
    final (phases, done) = start(end, () => focus);
    await tester.pump();
    expect(phases, [ApkPhase.copying, ApkPhase.installing]);

    focus = _playProtect;
    await tester.pump(_check);
    expect(phases.last, ApkPhase.confirming);
    focus = _home;
    await tester.pump(_check);
    expect(phases.last, ApkPhase.installing);

    end.complete();
    await done;
    await tester.pump(_check * 3);
    expect(phases, hasLength(4), reason: 'stops looking when done');
  });

  testWidgets('says so when an installation takes long', (tester) async {
    final end = Completer<void>();
    // The store was open before, so it is not asking about this app.
    final (phases, done) = start(end, () => _playProtect);
    for (var i = 0; i < 4; i++) {
      await tester.pump(_check);
    }
    expect(phases.last, ApkPhase.installing);
    await tester.pump(_check);
    expect(phases.last, ApkPhase.takingLong);
    end.complete();
    await done;
  });

  testWidgets('shows each APK and the request to confirm', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: const Scaffold(
          body: ResultsCard(
            results: [
              BatchResult(
                serial: 's1',
                deviceName: 'Phone',
                status: BatchStatus.running,
                installs: [
                  ApkInstall('a.apk', phase: ApkPhase.done),
                  ApkInstall('b.apk', phase: ApkPhase.confirming),
                  ApkInstall('c.apk'),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.text('Installing 2 of 3 · 50%'), findsOneWidget);
    expect(
      find.textContaining('confirm the installation on its screen'),
      findsOneWidget,
    );
    expect(find.text('Waiting for its turn'), findsOneWidget);
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.5);
  });
}
