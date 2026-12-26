import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/features/files/data/file_arranger.dart';
import 'package:adb_dashboard/features/files/data/file_repository.dart';
import 'package:adb_dashboard/features/files/domain/locations.dart';
import 'package:adb_dashboard/features/files/presentation/files_controller.dart';
import 'package:adb_dashboard/features/files/presentation/widgets/file_format.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';
import '../support/fake_adb_client.dart';

AdbOutput _device(String command) {
  if (command.endsWith('AppHelper info')) {
    return AdbOutput(
      stdout: [
        helperInfo('com.debug', label: 'Debug', isDebuggable: true),
        helperInfo('com.release', label: 'Release'),
      ].join('\n'),
    );
  }
  if (command.contains('ls -lA')) {
    return const AdbOutput(
      stdout:
          'drwxrwx--- 2 root root 3452 2026-12-14 11:02 Camera\n'
          '-rw-rw---- 1 root root 14336 2026-12-14 12:04 report.txt',
    );
  }
  return respondWithFixtures(command);
}

Future<List<String>> _openFiles(WidgetTester tester) async {
  final commands = <String>[];
  await pumpApp(
    tester,
    respond: (command) {
      commands.add(command);
      return _device(command);
    },
  );
  await openPage(tester, 'Apps & files', section: 'Files');
  return commands;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump();
}

void main() {
  // In the app, the localization delegates do this.
  setUpAll(initializeDateFormatting);

  test('splits a path into steps from its base folder', () {
    List<String> steps(String path) => [
      for (final crumb in breadcrumbs(path)) '${crumb.label}=${crumb.path}',
    ];

    expect(steps('/sdcard/DCIM/Camera'), [
      '/sdcard=/sdcard',
      'DCIM=/sdcard/DCIM',
      'Camera=/sdcard/DCIM/Camera',
    ]);
    expect(steps('/data/data/com.a/files'), [
      '/data/data=/data/data',
      'com.a=/data/data/com.a',
      'files=/data/data/com.a/files',
    ]);
    expect(steps('/sdcardx'), ['/=/', 'sdcardx=/sdcardx']);
    expect(steps('/'), ['/=/']);
  });

  test('writes the year only when it is not this one', () {
    final now = DateTime(2026, 12, 14);

    expect(formatModified('2026-12-13 18:40', 'en', now: now), 'Dec 13, 18:40');
    expect(
      formatModified('2025-01-02 09:05', 'en', now: now),
      'Jan 2, 2025, 09:05',
    );
    expect(formatModified('yesterday', 'en', now: now), 'yesterday');
  });

  test('reads private folders through run-as', () async {
    final adb = FakeAdbClient();
    final repository = FileRepository(adb);

    await repository.list('s1', '/data/data/com.a/files');
    await repository.delete('s1', ['/data/data/com.a/files/x']);
    await repository.list('s1', '/sdcard');

    expect(adb.commands, [
      "-s s1 shell run-as com.a ls -lA '/data/data/com.a/files/'",
      "-s s1 shell run-as com.a rm -rf '/data/data/com.a/files/x'",
      "-s s1 shell ls -lA '/sdcard/'",
    ]);
  });

  test('copies out of a private folder by way of a temporary one', () async {
    final adb = FakeAdbClient();

    await FileRepository(adb).pull('s1', '/data/data/com.a/a b', '/tmp/out');

    final commands = adb.commands;
    expect(commands[0], startsWith('-s s1 shell umask 077; mkdir /data/loc'));
    expect(
      commands[1],
      contains("run-as com.a tar -cf - -C '/data/data/com.a' 'a b' | cat > "),
    );
    expect(commands[2], contains('rm -f /data/local/tmp/'));
    expect(commands[3], contains('pull /data/local/tmp/'));
    expect(commands[3], endsWith('/a b /tmp/out'));
    expect(commands.last, contains('rm -rf /data/local/tmp/'));
  });

  test('copies into a private folder and cleans up after a failure', () async {
    final adb = FakeAdbClient(
      (command) => command.contains('run-as')
          ? const AdbOutput(exitCode: 1, stderr: 'not debuggable')
          : const AdbOutput(),
    );

    await expectLater(
      FileRepository(adb).push('s1', '/tmp/a.db', '/data/data/com.a/files'),
      throwsA(isA<AdbException>()),
    );

    expect(adb.commands[1], startsWith('-s s1 push /tmp/a.db /data/local/'));
    expect(
      adb.commands[2],
      contains("| run-as com.a tar -xf - -C '/data/data/com.a/files'"),
    );
    expect(adb.commands.last, contains('rm -rf /data/local/tmp/'));
  });

  test('lists debuggable apps and adds nothing there', () async {
    final adb = FakeAdbClient();
    final files = FilesController(
      FileRepository(adb),
      's1',
      arranger: FileArranger(adb, FileRepository(adb)),
      debuggableApps: () async => ['com.a'],
    );

    await files.open('/data/data');
    expect(files.entries.single.name, 'com.a');
    expect(files.entries.single.isBrowsable, isTrue);
    await files.push(['/tmp/a']);
    expect(adb.commands, isEmpty);

    await files.up();
    expect(files.path, '/sdcard');
    files.dispose();
  });

  testWidgets('jumps to a shortcut and back by the path', (tester) async {
    final commands = await _openFiles(tester);
    expect(find.text('2 items'), findsOneWidget);
    expect(find.text('14 KB'), findsOneWidget);

    await _tap(tester, find.widgetWithText(ListTile, 'Pictures'));
    expect(commands.last, contains("ls -lA '/sdcard/Pictures/'"));

    await _tap(tester, find.widgetWithText(TextButton, '/sdcard'));
    expect(commands.last, contains("ls -lA '/sdcard/'"));
    await closeApp(tester);
  });

  testWidgets('shows debuggable apps under app data', (tester) async {
    await _openFiles(tester);

    await _tap(tester, find.text('App data (debuggable)'));

    expect(find.text('com.debug'), findsOneWidget);
    expect(find.text('com.release'), findsNothing);
    expect(find.byIcon(Icons.more_vert), findsNothing);
    final upload = tester.widget<ButtonStyleButton>(
      find.ancestor(
        of: find.text('Upload'),
        matching: find.bySubtype<ButtonStyleButton>(),
      ),
    );
    expect(upload.onPressed, isNull);
    await closeApp(tester);
  });

  testWidgets('deletes from the menu after asking', (tester) async {
    final commands = await _openFiles(tester);

    await tester.tap(find.byTooltip('More actions for report.txt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(commands, contains(endsWith("rm -rf '/sdcard/report.txt'")));
    await closeApp(tester);
  });

  testWidgets('deletes what is ticked after asking', (tester) async {
    final commands = await _openFiles(tester);

    await _tap(tester, find.byType(Checkbox).at(1));
    // A click on a file ticks it, too.
    await _tap(tester, find.text('report.txt'));
    expect(find.text('2 selected'), findsOneWidget);

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete 2 items?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(
      commands,
      contains(endsWith("rm -rf '/sdcard/Camera' '/sdcard/report.txt'")),
    );
    await closeApp(tester);
  });

  testWidgets('renames from the right-click menu', (tester) async {
    final commands = await _openFiles(tester);

    await tester.tap(find.text('report.txt'), buttons: kSecondaryButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rename'));
    await tester.pumpAndSettle();
    final field = find.byType(TextFormField);
    final text = tester.widget<TextFormField>(field).controller!;
    expect(text.selection.textInside(text.text), 'report');

    await tester.enterText(field, 'camera');
    await tester.tap(find.widgetWithText(FilledButton, 'Rename'));
    await tester.pumpAndSettle();
    expect(
      find.text('That name is already used in this folder.'),
      findsOneWidget,
    );

    await tester.enterText(field, 'notes.txt');
    await tester.tap(find.widgetWithText(FilledButton, 'Rename'));
    await tester.pumpAndSettle();
    expect(
      commands,
      contains(endsWith("mv '/sdcard/report.txt' '/sdcard/notes.txt'")),
    );
    await closeApp(tester);
  });

  testWidgets('works with the keyboard', (tester) async {
    final commands = await _openFiles(tester);
    Future<void> control(LogicalKeyboardKey key) async {
      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(key);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      await tester.pump();
    }

    await control(LogicalKeyboardKey.keyA);
    expect(find.text('2 selected'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.text('2 selected'), findsNothing);

    await _tap(tester, find.text('report.txt'));
    await control(LogicalKeyboardKey.keyC);
    await control(LogicalKeyboardKey.keyV);
    await tester.pumpAndSettle();
    expect(
      commands,
      contains(endsWith("cp -R '/sdcard/report.txt' '/sdcard/report (1).txt'")),
    );

    // Typing in the filter is left alone.
    await tester.tap(find.byType(TextField).last);
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    await closeApp(tester);
  });

  testWidgets('asks before an upload replaces a file', (tester) async {
    final commands = <String>[];
    await pumpApp(
      tester,
      dialogs: FakeDialogs(pickedFiles: ['/x/Report.txt', '/x/new.txt']),
      respond: (command) {
        commands.add(command);
        return _device(command);
      },
    );
    await openPage(tester, 'Apps & files', section: 'Files');

    await tester.tap(find.text('Upload'));
    await tester.pumpAndSettle();
    expect(find.text('Replace 1 item?'), findsOneWidget);
    expect(find.text('Already in this folder: Report.txt'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(commands.where((c) => c.contains(' push /x/')), isEmpty);
    await closeApp(tester);
  });
}
