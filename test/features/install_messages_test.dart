import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/apps/domain/install_problem.dart';
import 'package:adb_dashboard/features/apps/presentation/widgets/install_messages.dart';
import 'package:adb_dashboard/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

AdbException _refusal(String detail) =>
    AdbException(AdbFailure.commandFailed, detail);

void main() {
  test('recognizes why an installation failed', () {
    const expected = {
      'Failure [INSTALL_FAILED_VERSION_DOWNGRADE: Downgrade detected]':
          InstallProblem.downgrade,
      'Failure [INSTALL_FAILED_UPDATE_INCOMPATIBLE: signatures do not match]':
          InstallProblem.differentSignature,
      'Failure [INSTALL_PARSE_FAILED_NO_CERTIFICATES: no signature]':
          InstallProblem.unsigned,
      'Failure [INSTALL_FAILED_USER_RESTRICTED: Install canceled by user]':
          InstallProblem.notAllowed,
      'Failure [INSTALL_FAILED_DEXOPT]': InstallProblem.refused,
      'adb: error: failed to copy: remote No space left on device':
          InstallProblem.noSpace,
      "adb: device 'R52W90' not found": InstallProblem.disconnected,
      'error: device offline': InstallProblem.disconnected,
      'cannot stat: No such file or directory': InstallProblem.other,
    };
    for (final MapEntry(key: detail, value: problem) in expected.entries) {
      expect(problemOf(_refusal(detail)), problem, reason: detail);
    }
    expect(
      problemOf(const AdbException(AdbFailure.timedOut)),
      InstallProblem.noAnswer,
    );
  });

  test('explains a failure and keeps Android’s own words', () {
    expect(
      describeInstallError(
        AppLocalizationsEn(),
        _refusal('\tpkg: x\nFailure [INSTALL_FAILED_OLDER_SDK: needs #33]'),
      ),
      'This app needs a newer version of Android than the device has. '
      '(INSTALL_FAILED_OLDER_SDK: needs #33)',
    );
  });

  for (final (answer, message) in [
    ('Success', 'new.apk is installed on the device.'),
    ('Failure [INSTALL_FAILED_TEST_ONLY]', 'new.apk was not installed'),
  ]) {
    testWidgets('says how an installation ended: $answer', (tester) async {
      // A path that does not exist needs no size, and so no real file IO.
      await pumpApp(
        tester,
        dialogs: FakeDialogs(pickedFile: '/none/new.apk'),
        respond: (command) => command.contains('pm install')
            ? AdbOutput(stdout: answer)
            : respondWithFixtures(command),
      );
      await openPage(tester, 'Overview');
      await tester.runAsync(() async {
        await tester.tap(find.widgetWithText(FilledButton, 'Install APK'));
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text(message), findsOneWidget);
      expect(
        find.byType(AlertDialog),
        answer == 'Success' ? findsNothing : findsOneWidget,
      );
      await closeApp(tester);
    });
  }
}
