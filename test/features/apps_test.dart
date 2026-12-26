import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

/// Three user apps: a running one, a debuggable one and a plain one.
AdbOutput _device(String command) {
  if (command.contains('pm list packages -3')) {
    return const AdbOutput(
      stdout:
          'package:com.a.zebra versionCode:3\n'
          'package:com.b.apple versionCode:1\n'
          'package:com.c.mango versionCode:2\n',
    );
  }
  if (command.endsWith('AppHelper info')) {
    return AdbOutput(
      stdout: [
        helperInfo('com.a.zebra', label: 'Zebra', bytes: 3 << 20),
        helperInfo('com.b.apple', label: 'Apple', isDebuggable: true),
        helperInfo('com.c.mango', label: 'Mango'),
      ].join('\n'),
    );
  }
  if (command.contains('ps -A')) {
    return const AdbOutput(stdout: 'NAME\ncom.c.mango:push\n');
  }
  return respondWithFixtures(command);
}

Future<List<String>> _openApps(
  WidgetTester tester, {
  AdbOutput Function(String) respond = _device,
  Size size = const Size(1280, 800),
}) async {
  final commands = <String>[];
  await pumpApp(
    tester,
    size: size,
    respond: (command) {
      commands.add(command);
      return respond(command);
    },
  );
  await openPage(tester, 'Apps & files', section: 'Apps');
  await tester.pump();
  return commands;
}

double _top(WidgetTester tester, String text) =>
    tester.getTopLeft(find.text(text).first).dy;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('lists apps by name with their details', (tester) async {
    await _openApps(tester);

    expect(find.text('3 user apps'), findsOneWidget);
    expect(_top(tester, 'Apple'), lessThan(_top(tester, 'Mango')));
    expect(_top(tester, 'Mango'), lessThan(_top(tester, 'Zebra')));
    expect(find.text('3.0 MB'), findsOneWidget);
    // The first app is selected, so the panel is filled.
    expect(find.text('com.b.apple · debuggable'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('narrows the list with the chips', (tester) async {
    await _openApps(tester);
    Finder chip(String label) => find.widgetWithText(FilterChip, label);

    await _tap(tester, chip('Running'));
    expect(find.text('com.c.mango'), findsOneWidget);
    expect(find.text('com.a.zebra'), findsNothing);

    await _tap(tester, chip('Running'));
    await _tap(tester, chip('Debuggable'));
    expect(find.text('com.a.zebra'), findsNothing);
    expect(find.text('com.c.mango'), findsNothing);
    expect(find.text('com.b.apple'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('restarts the selected app', (tester) async {
    final commands = await _openApps(tester);
    commands.clear();

    await _tap(tester, find.text('Restart'));

    expect(commands[0], endsWith('am force-stop com.b.apple'));
    expect(commands[1], contains('monkey -p com.b.apple'));
    expect(commands[2], endsWith('ps -A -o NAME'));
    await closeApp(tester);
  });

  testWidgets('runs a row action on that row', (tester) async {
    final commands = await _openApps(tester);
    commands.clear();

    await _tap(tester, find.byTooltip('Launch Zebra'));

    expect(commands.first, contains('monkey -p com.a.zebra'));
    await closeApp(tester);
  });

  testWidgets('stops and uninstalls from the panel', (tester) async {
    final commands = await _openApps(tester);
    await _tap(tester, find.text('Zebra'));
    commands.clear();

    await _tap(tester, find.text('Force stop'));
    expect(commands.first, endsWith('am force-stop com.a.zebra'));

    await tester.tap(find.text('Uninstall'));
    await tester.pumpAndSettle();
    expect(commands, isNot(contains(contains('uninstall'))));
    await tester.tap(find.widgetWithText(FilledButton, 'Uninstall'));
    await tester.pumpAndSettle();
    expect(commands, contains(endsWith('uninstall com.a.zebra')));
    await closeApp(tester);
  });

  testWidgets('falls back to package names without the helper', (tester) async {
    await _openApps(
      tester,
      respond: (command) => command.contains('app_process')
          ? const AdbOutput(exitCode: 1, stderr: 'no app_process')
          : _device(command),
    );

    expect(find.text('com.a.zebra'), findsWidgets);
    expect(find.text('Zebra'), findsNothing);
    final debuggable = tester.widget<FilterChip>(
      find.widgetWithText(FilterChip, 'Debuggable'),
    );
    expect(debuggable.onSelected, isNull);
    await closeApp(tester);
  });

  testWidgets('keeps version and size in a narrow window', (tester) async {
    await _openApps(tester, size: const Size(900, 600));

    expect(find.text('Version'), findsNothing);
    expect(find.text('1.0 · 3.0 MB'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await closeApp(tester);
  });
}
