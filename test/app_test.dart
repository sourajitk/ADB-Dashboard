import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:adb_dashboard/app/dimensions.dart';
import 'package:adb_dashboard/app/theme.dart';
import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/about/about_info.dart';
import 'package:adb_dashboard/features/pairing/presentation/pairing_dialog.dart';
import 'package:adb_dashboard/features/pairing/presentation/qr_pane.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fake_adb_client.dart';

void main() {
  testWidgets('lists devices and explains an unauthorized one', (tester) async {
    await pumpApp(tester);

    expect(find.text('Test Phone'), findsOneWidget);
    expect(find.text('Android 16 · API 36'), findsOneWidget);
    expect(find.text('Unauthorized'), findsOneWidget);

    await tester.ensureVisible(find.text('How to fix'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('How to fix'));
    await tester.pumpAndSettle();
    expect(find.text('Approve this computer'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('offers to reboot a device in recovery, after asking', (
    tester,
  ) async {
    final commands = <String>[];
    await pumpApp(
      tester,
      respond: (command) {
        commands.add(command);
        return command == 'devices -l'
            ? const AdbOutput(stdout: 'R52W90 recovery transport_id:1\n')
            : respondWithFixtures(command);
      },
    );

    expect(find.text('Recovery'), findsOneWidget);
    expect(find.text('Not ready'), findsNothing);
    expect(find.text('How to fix'), findsNothing);

    await tester.tap(find.widgetWithText(FilledButton, 'Reboot'));
    await tester.pumpAndSettle();
    expect(find.text('Reboot R52W90 to Android?'), findsOneWidget);
    expect(commands, isNot(contains('-s R52W90 reboot')), reason: 'asks first');

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(commands, isNot(contains('-s R52W90 reboot')));

    await tester.tap(find.widgetWithText(FilledButton, 'Reboot'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Reboot'),
      ),
    );
    await tester.pumpAndSettle();
    expect(commands, contains('-s R52W90 reboot'));
    await closeApp(tester);
  });

  testWidgets('sends an update package to a device in sideload mode', (
    tester,
  ) async {
    final commands = <String>[];
    await pumpApp(
      tester,
      dialogs: FakeDialogs(pickedFile: '/home/me/update.zip'),
      respond: (command) {
        commands.add(command);
        return command == 'devices -l'
            ? const AdbOutput(stdout: 'R52W90 sideload transport_id:1\n')
            : respondWithFixtures(command);
      },
    );

    expect(find.text('Sideload'), findsNWidgets(2), reason: 'chip and button');
    expect(find.text('Recovery'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Reboot'), findsNothing);

    final chip = find.ancestor(
      of: find.text('Sideload').first,
      matching: find.byType(Container),
    );
    final colors = Theme.of(tester.element(chip.first))
        .extension<StatusColors>()!;
    final decoration = tester.widget<Container>(chip.first).decoration!;
    expect((decoration as BoxDecoration).color, colors.info);

    await tester.tap(find.widgetWithText(FilledButton, 'Sideload'));
    await tester.pumpAndSettle();
    expect(find.text('Install update.zip on R52W90?'), findsOneWidget);
    expect(commands.where((c) => c.contains('sideload')), isEmpty);

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Sideload'),
      ),
    );
    await tester.pumpAndSettle();
    expect(commands, contains('-s R52W90 sideload /home/me/update.zip'));
    await closeApp(tester);
  });

  testWidgets('stops adb before the app exits', (tester) async {
    final adb = FakeAdbClient(respondWithFixtures);
    await pumpApp(tester, adb: adb);
    expect(adb.isClosed, isFalse);

    final response = await tester.binding.handleRequestAppExit();

    expect(response, AppExitResponse.exit);
    expect(adb.isClosed, isTrue);
    await closeApp(tester);
  });

  testWidgets('highlights only the pill of Settings on hover', (tester) async {
    await pumpApp(tester);
    final label = find.text('Settings');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(label));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final pill = tester.getRect(
      find.ancestor(
        of: find.byIcon(Icons.settings_outlined),
        matching: find.byType(Ink),
      ),
    );
    final colors = Theme.of(tester.element(label)).colorScheme;
    final hover = colors.primary.withValues(alpha: 0.04);
    final ink = Material.of(tester.element(label)) as RenderBox;
    expect(ink, paints..rrect(rrect: appRadius.toRRect(pill), color: hover));
    expect(ink, isNot(paints..circle(color: hover)));

    await tester.tap(label);
    await tester.pump();
    expect(find.text('Appearance'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('looks for devices again on request', (tester) async {
    var list = '';
    await pumpApp(
      tester,
      respond: (command) => command == 'devices -l'
          ? AdbOutput(stdout: list)
          : respondWithFixtures(command),
    );
    expect(find.text('Test Phone'), findsNothing);

    // Well within the three seconds between polls.
    list = 'emulator-5554 device model:Test_Phone\n';
    await tester.tap(find.byTooltip('Refresh'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Test Phone'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('offers to locate adb when it is missing', (tester) async {
    await pumpApp(
      tester,
      respond: (_) => throw const AdbException(AdbFailure.notFound),
    );

    expect(find.text('ADB not found'), findsOneWidget);
    expect(find.text('Locate adb'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('opens each per-device page', (tester) async {
    await pumpApp(tester);

    for (final (page, section, content) in [
      ('Overview', null, 'Quick shell'),
      ('Overview', null, 'Port forwarding'),
      ('Apps & files', 'Apps', 'com.example.app'),
      ('Apps & files', 'Files', 'Backups'),
      ('Monitor', 'Logcat', 'Waiting for log lines…'),
      ('Monitor', 'Performance', 'Top processes'),
      ('Batch', null, '1. Choose devices'),
    ]) {
      await openPage(tester, page, section: section);
      expect(find.text(content), findsOneWidget, reason: '$page $section');
    }
    await closeApp(tester);
  });

  testWidgets('opens the overview from a device name', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('Test Phone'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Quick shell'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('returns to the section last used on a page', (tester) async {
    await pumpApp(tester);

    await openPage(tester, 'Apps & files', section: 'Files');
    await openPage(tester, 'Devices');
    await openPage(tester, 'Apps & files');

    expect(find.text('Backups'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('says how much storage and RAM is free', (tester) async {
    await pumpApp(
      tester,
      respond: (command) => switch (command) {
        _ when command.contains('df -k') => const AdbOutput(
          stdout: '/dev/block/dm-5 251658240 188743680 62914560 75% /data\n',
        ),
        _ when command.contains('meminfo') => const AdbOutput(
          stdout: 'MemTotal: 8388608 kB\nMemAvailable: 3145728 kB\n',
        ),
        _ => respondWithFixtures(command),
      },
    );
    await tester.tap(find.text('Test Phone'));
    await tester.pumpAndSettle();

    expect(find.text('60.0 GB free'), findsOneWidget);
    expect(find.text('25% free of 240 GB'), findsOneWidget);
    expect(find.text('3.0 GB free'), findsOneWidget);
    expect(find.text('37% free of 8.0 GB'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('opens the log from the overview', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Monitor', section: 'Performance');
    await openPage(tester, 'Overview');

    await tester.ensureVisible(find.text('Open logcat'));
    await tester.pump();
    await tester.tap(find.text('Open logcat'));
    await tester.pump();
    await tester.pump();

    expect(find.text('Minimum level'), findsWidgets);
    await closeApp(tester);
  });

  testWidgets('updates the cards after a control changes', (tester) async {
    var level = 50;
    await pumpApp(
      tester,
      respond: (command) {
        if (command.contains('uimode night yes')) {
          level = 42;
        }
        return command.contains('dumpsys battery')
            ? AdbOutput(stdout: '  level: $level\n')
            : respondWithFixtures(command);
      },
    );
    await openPage(tester, 'Overview');
    expect(find.text('50%'), findsOneWidget);

    await tester.ensureVisible(find.text('Dark theme'));
    await tester.pump();
    await tester.tap(find.text('Dark theme'));
    await tester.pump();
    await tester.pump();

    expect(find.text('42%'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('shows no popup while an icon button is hovered', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Apps & files', section: 'Files');
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);

    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byIcon(Icons.refresh)));
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Refresh'), findsNothing);
    // The button is still named for screen readers.
    expect(find.byTooltip('Refresh'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('applies the theme chosen in settings', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Settings');

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Appearance'));
    expect(Theme.of(context).brightness, Brightness.dark);
    await tester.scrollUntilVisible(
      find.text('/sdk/platform-tools/adb'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('/sdk/platform-tools/adb'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('fills cards with a light surface, not the heaviest one', (
    tester,
  ) async {
    await pumpApp(tester);
    await openPage(tester, 'Settings');

    final context = tester.element(find.text('Appearance'));
    final colors = Theme.of(context).colorScheme;
    final card = tester.widget<Material>(
      find
          .ancestor(
            of: find.text('Appearance'),
            matching: find.byType(Material),
          )
          .first,
    );
    expect(card.color, colors.surfaceContainer);
    expect(card.color, isNot(colors.surfaceContainerHighest));
    await closeApp(tester);
  });

  testWidgets('switches color scheme and OLED black', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await pumpApp(tester);
    await openPage(tester, 'Settings');
    ColorScheme colors() =>
        Theme.of(tester.element(find.text('Appearance'))).colorScheme;
    final before = colors().primary;

    await tester.tap(find.text('Rose'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OLED black'));
    await tester.pumpAndSettle();

    expect(colors().primary, isNot(before));
    expect(colors().surface, Colors.black);
    await closeApp(tester);
  });

  testWidgets('shows the author and opens the portfolio', (tester) async {
    final links = RecordingLinkOpener();
    await pumpApp(tester, links: links);
    await openPage(tester, 'Settings');

    await tester.scrollUntilVisible(
      find.text('Portfolio'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Sourajit Karmakar'), findsOneWidget);
    expect(find.byTooltip('Copy link'), findsNothing);
    await tester.tap(find.text('Portfolio'));
    await tester.tap(find.text('Donate'));
    await tester.tap(find.text('Source code'));
    await tester.pump();
    expect(links.opened, [
      Uri.parse('https://sourajitk.github.io'),
      Uri.parse('https://paypal.me/androbotsdev'),
      Uri.parse('https://github.com/sourajitk/ADB-Dashboard'),
    ]);
    expect(find.text('sourajitk.github.io'), findsNothing);
    // Tests have no network, so the initials stand in for the picture.
    expect(find.text('SK'), findsOneWidget);
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    final picture = (avatar.foregroundImage! as ResizeImage).imageProvider;
    expect((picture as NetworkImage).url, AboutInfo.picture.toString());
    await closeApp(tester);
  });

  testWidgets('shows the progress of an install from the overview', (
    tester,
  ) async {
    final install = Completer<void>();
    final adb =
        FakeAdbClient(
            (command) => command.contains('pm install')
                ? const AdbOutput(stdout: 'Success')
                : respondWithFixtures(command),
          )
          ..hold = (command) =>
              command.contains('pm install') ? install.future : null;
    await pumpApp(
      tester,
      adb: adb,
      dialogs: FakeDialogs(pickedFile: '/x/a.apk'),
    );
    await openPage(tester, 'Overview');
    Future<void> settle() async {
      // Measuring the chosen file is real file access.
      for (var i = 0; i < 10; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 5)),
        );
        await tester.pump();
      }
    }

    await tester.tap(find.text('Install APK'));
    await settle();
    expect(find.text('a.apk'), findsOneWidget);
    expect(find.textContaining('Step 2 of 2'), findsOneWidget);

    install.complete();
    await settle();
    expect(find.text('a.apk'), findsNothing);
    expect(find.text('a.apk is installed on the device.'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('tells tablets and unauthorized devices apart', (tester) async {
    await pumpApp(
      tester,
      respond: (command) => switch (command) {
        'devices -l' => const AdbOutput(
          stdout: 'R92Y device model:Tab\na1b2 unauthorized usb:1\n',
        ),
        _ when command.contains('ro.build.characteristics') => const AdbOutput(
          stdout: '16\n36\nR92Y\ntablet,nosdcard\n',
        ),
        _ => respondWithFixtures(command),
      },
    );

    expect(find.byIcon(Icons.tablet_android), findsOneWidget);
    expect(find.text('Unauthorized device'), findsOneWidget);
    expect(find.text('a1b2'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('puts the parts of a log line in columns', (tester) async {
    final adb = FakeAdbClient(respondWithFixtures);
    await pumpApp(tester, adb: adb);
    await openPage(tester, 'Monitor');

    adb.streams.last
      ..add('12-22 10:24:25.247  1482  1482 W Sync: slow network')
      ..add('--------- beginning of crash');
    await tester.pump(const Duration(milliseconds: 200));

    for (final part in ['12-22 10:24:25.247', 'W', 'Sync', 'slow network']) {
      expect(find.text(part), findsOneWidget, reason: part);
    }
    expect(find.text('--------- beginning of crash'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('installs several chosen APKs', (tester) async {
    final dialogs = FakeDialogs(pickedFiles: ['/x/a.apk', '/x/b.apk']);
    final adb = FakeAdbClient(
      (command) => switch (command) {
        _ when !command.contains('pm install') => respondWithFixtures(command),
        _ when command.contains('c.apk') => const AdbOutput(
          exitCode: 1,
          stderr: 'too old',
        ),
        _ => const AdbOutput(stdout: 'Success'),
      },
    );
    await pumpApp(
      tester,
      dialogs: dialogs,
      adb: adb,
      size: const Size(900, 600),
    );
    await openPage(tester, 'Batch');

    await tester.tap(find.text('Choose APKs'));
    await tester.pump();
    // A second pick adds to the first, without repeating a file.
    dialogs.pickedFiles = ['/x/b.apk', '/y/c.apk'];
    await tester.tap(find.text('Choose APKs'));
    await tester.pump();
    expect(find.byType(InputChip), findsNWidgets(3));

    await tester.tap(find.byTooltip('Remove a.apk'));
    await tester.pumpAndSettle();
    expect(find.text('a.apk'), findsNothing);

    await tester.ensureVisible(find.text('Run on 1 device'));
    await tester.tap(find.text('Run on 1 device'));
    // Measuring the chosen files is real file access.
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 5)),
      );
      await tester.pump();
    }
    expect(adb.commands.where((c) => c.contains(' push ')), [
      contains('/x/b.apk'),
      contains('/y/c.apk'),
    ]);
    expect(find.text('1 installed, 1 failed'), findsOneWidget);
    expect(find.textContaining('ready to open'), findsOneWidget);
    expect(find.textContaining('too old'), findsOneWidget);

    // A small window scrolls down to it.
    final outcome = tester.getRect(find.text('1 installed, 1 failed'));
    expect(outcome.bottom, lessThan(600));

    // The outcome is still there after looking at another page.
    await openPage(tester, 'Devices');
    await openPage(tester, 'Batch');
    expect(find.text('1 installed, 1 failed'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('fits a long APK name in the minimum window', (tester) async {
    final name = '${'long-name-' * 20}.apk';
    await pumpApp(
      tester,
      size: const Size(900, 600),
      dialogs: FakeDialogs(pickedFiles: ['/x/$name']),
    );
    await openPage(tester, 'Batch');

    await tester.ensureVisible(find.text('Choose APKs'));
    await tester.tap(find.text('Choose APKs'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final chip = tester.getRect(find.byType(InputChip));
    expect(chip.right, lessThan(900));
    expect(chip.height, lessThanOrEqualTo(48));
    await closeApp(tester);
  });

  testWidgets('saves a command for batch use', (tester) async {
    await pumpApp(tester);
    await openPage(tester, 'Batch');

    await tester.ensureVisible(find.text('New saved command'));
    await tester.pump();
    await tester.tap(find.text('New saved command'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Up');
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Command'),
      'uptime',
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('uptime'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('shows the pairing dialog with its three methods', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Pair device'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Scan this code'), findsOneWidget);

    await tester.tap(find.text('Pairing code'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Pair and connect'));
    await tester.pump();
    expect(find.text('Enter six digits.'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('centers the contents of the pairing dialog', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Pair device'));
    await tester.pump(const Duration(milliseconds: 500));
    final middle = tester.getCenter(find.byType(AlertDialog)).dx;

    for (final finder in [
      find.text('Pair a new device'),
      find.byType(SegmentedButton<PairingMethod>),
      find.byType(QrPane),
    ]) {
      expect(tester.getCenter(finder).dx, moreOrLessEquals(middle, epsilon: 1));
    }
    await closeApp(tester);
  });

  testWidgets('keeps the bottom of the pairing dialog compact', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Pair device'));
    await tester.pump(const Duration(milliseconds: 500));

    final pane = tester.getRect(find.byType(QrPane));
    final note = tester.getRect(find.textContaining('same network'));
    final close = tester.getRect(find.widgetWithText(TextButton, 'Close'));
    final dialog = tester.getRect(
      find
          .descendant(of: find.byType(Dialog), matching: find.byType(Material))
          .first,
    );

    expect(note.top - pane.bottom, lessThanOrEqualTo(16));
    expect(close.top - note.bottom, lessThanOrEqualTo(8));
    expect(dialog.bottom - close.bottom, lessThanOrEqualTo(12));
    await closeApp(tester);
  });

  testWidgets('fits the minimum window in every page', (tester) async {
    // The native runners stop the window from shrinking below this.
    await pumpApp(tester, size: const Size(900, 600));

    for (final (page, section) in [
      ('Overview', null),
      ('Apps & files', 'Apps'),
      ('Apps & files', 'Files'),
      ('Monitor', 'Logcat'),
      ('Monitor', 'Performance'),
      ('Batch', null),
      ('Settings', null),
      ('Devices', null),
    ]) {
      await openPage(tester, page, section: section);
      expect(tester.takeException(), isNull, reason: '$page $section');
    }
    await tester.tap(find.text('Pair device'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull, reason: 'pairing dialog');
    await closeApp(tester);
  });
}
