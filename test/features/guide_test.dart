import 'package:adb_dashboard/features/settings/presentation/app_settings.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';

Future<void> _openSettingsGuide(WidgetTester tester) async {
  await openPage(tester, 'Settings');
  await tester.scrollUntilVisible(
    find.text('Show the guide'),
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Show the guide'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  test('the guide is due until it has been shown', () async {
    final store = MemorySettingsStore();
    AppSettings build() => AppSettings(store, detectAdb: () => null);
    final settings = build();
    expect(settings.isGuideDue, isFalse, reason: 'before loading');

    await settings.load();
    expect(settings.isGuideDue, isTrue);
    await settings.markGuideSeen();
    expect(settings.isGuideDue, isFalse);

    final reloaded = build();
    await reloaded.load();
    expect(reloaded.isGuideDue, isFalse);
  });

  testWidgets('shows the guide on the first launch only', (tester) async {
    final store = MemorySettingsStore();
    await pumpApp(tester, settingsStore: store);
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('Welcome! Let’s connect your first device.'),
      findsOneWidget,
    );
    expect(find.textContaining('Build number'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(
      find.text('Welcome! Let’s connect your first device.'),
      findsNothing,
    );
    await closeApp(tester);

    await pumpApp(tester, settingsStore: store);
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      find.text('Welcome! Let’s connect your first device.'),
      findsNothing,
    );
    await closeApp(tester);
  });

  testWidgets('looks for devices only after the guide is closed', (
    tester,
  ) async {
    final commands = <String>[];
    await pumpApp(
      tester,
      settingsStore: MemorySettingsStore(),
      respond: (command) {
        commands.add(command);
        return respondWithFixtures(command);
      },
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Welcome! Let’s connect your first device.'), findsOne);
    expect(commands, isEmpty, reason: 'nothing runs behind the guide');
    expect(find.text('Test Phone'), findsNothing);
    expect(find.text('Checking for devices on your network…'), findsNothing);

    await tester.tap(find.text('Got it'));
    await tester.pump();
    await tester.pump();

    expect(commands, contains('devices -l'));
    expect(find.text('Test Phone'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('goes from the guide to pairing', (tester) async {
    await pumpApp(tester, settingsStore: MemorySettingsStore());
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.widgetWithText(FilledButton, 'Pair device'),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('Welcome! Let’s connect your first device.'),
      findsNothing,
    );
    expect(find.text('Pair a new device'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('can be shown again from the settings', (tester) async {
    final store = MemorySettingsStore();
    await pumpApp(tester, settingsStore: store);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    await _openSettingsGuide(tester);

    expect(
      find.text('Welcome! Let’s connect your first device.'),
      findsOneWidget,
    );
    await closeApp(tester);
  });

  testWidgets('keeps the buttons clear of the scrolling content', (
    tester,
  ) async {
    await pumpApp(
      tester,
      size: const Size(900, 600),
      settingsStore: MemorySettingsStore(),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final dialog = find.byType(AlertDialog);
    final content = tester.getRect(
      find
          .descendant(of: dialog, matching: find.byType(SingleChildScrollView))
          .first,
    );
    final button = tester.getRect(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(FilledButton, 'Pair device'),
      ),
    );
    expect(button.top - content.bottom, greaterThanOrEqualTo(16));
    await closeApp(tester);
  });

  testWidgets('fits the minimum window', (tester) async {
    await pumpApp(
      tester,
      size: const Size(900, 600),
      settingsStore: MemorySettingsStore(),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.text('Welcome! Let’s connect your first device.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await closeApp(tester);
  });
}
