import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/core/adb/adb_locator.dart';
import 'package:adb_dashboard/core/adb/process_adb_client.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_adb_client.dart';

void main() {
  test('shellQuote keeps hostile names as one word', () {
    expect(shellQuote('a b'), "'a b'");
    expect(shellQuote("x'; reboot; '"), r"'x'\''; reboot; '\'''");
  });

  test('describeCommand hides the pairing code', () {
    expect(
      describeCommand(['pair', '10.0.0.2:37000', '123456']),
      'adb pair 10.0.0.2:37000 ••••••',
    );
    expect(describeCommand(['devices', '-l']), 'adb devices -l');
  });

  test('output throws with adb message on a failed command', () async {
    final adb = FakeAdbClient(
      (_) => const AdbOutput(exitCode: 1, stderr: 'device offline\n'),
    );

    await expectLater(
      adb.output(['shell']),
      throwsA(
        isA<AdbException>().having((e) => e.detail, 'detail', 'device offline'),
      ),
    );
  });

  group('locateAdb', () {
    test('prefers ANDROID_HOME over PATH', () {
      final found = locateAdb(
        environment: {'ANDROID_HOME': '/sdk', 'PATH': '/bin'},
        isWindows: false,
        exists: (_) => true,
      );

      expect(found, '/sdk/platform-tools/adb');
    });

    test('uses the Windows SDK folder and file name', () {
      const expected = r'C:\L\Android\Sdk\platform-tools\adb.exe';

      final found = locateAdb(
        environment: {'LOCALAPPDATA': r'C:\L'},
        isWindows: true,
        exists: (path) => path == expected,
      );

      expect(found, expected);
    });

    test('returns null when nothing exists', () {
      final found = locateAdb(
        environment: {},
        isWindows: false,
        exists: (_) => false,
      );

      expect(found, isNull);
    });
  });
}
