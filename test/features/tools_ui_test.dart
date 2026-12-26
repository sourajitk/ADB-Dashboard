import 'package:adb_dashboard/core/transfer.dart';
import 'package:adb_dashboard/features/settings/presentation/app_settings.dart';
import 'package:adb_dashboard/features/tools/domain/tool.dart';
import 'package:adb_dashboard/features/tools/presentation/tools_controller.dart';
import 'package:adb_dashboard/features/tools/presentation/widgets/tool_row.dart';
import 'package:adb_dashboard/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/app_harness.dart';
import '../support/fake_tools.dart';

Future<void> _showInSettings(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(
    find.text(text),
    200,
    scrollable: find
        .descendant(
          of: find.byType(ListView),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

void main() {
  test(
    'prefers the user’s adb, then the downloaded one, then the system',
    () async {
      final settings = AppSettings(
        MemorySettingsStore(),
        detectAdb: () => '/system/adb',
      );
      expect(settings.adbPath, '/system/adb');
      expect(settings.adbSource, AdbSource.system);

      settings.setDownloadedAdb('/downloaded/adb');
      expect(settings.adbPath, '/downloaded/adb');
      expect(settings.adbSource, AdbSource.downloaded);

      await settings.chooseAdb('/mine/adb');
      expect(settings.adbPath, '/mine/adb');
      expect(settings.adbSource, AdbSource.chosen);

      await settings.useDetectedAdb();
      expect(settings.adbPath, '/downloaded/adb');
      settings.setDownloadedAdb(null);
      expect(settings.adbPath, '/system/adb');
    },
  );

  testWidgets('downloads a tool from Settings and starts using it', (
    tester,
  ) async {
    final tools = fakeTools();
    await tools.load();
    await pumpApp(tester, tools: tools);
    await openPage(tester, 'Settings');
    await _showInSettings(tester, 'Tools');

    expect(find.text('Not downloaded yet'), findsNWidgets(2));
    await tester.tap(find.text('Download all'));
    await tester.pumpAndSettle();

    expect(find.text('Version 37.0.4 · Up to date'), findsOneWidget);
    expect(find.text('Version 5.1 · Up to date'), findsOneWidget);
    expect(find.text('Download all'), findsNothing);
    await _showInSettings(tester, 'Downloaded by this app.');
    expect(find.text('/data/tools/adb/37.0.4/run'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('shows the share, size and speed of a download', (tester) async {
    const megabyte = 1024 * 1024;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: ToolRow(
            tool: Tool.adb,
            state: const ToolState(
              phase: ToolPhase.downloading,
              download: CopyStats(
                copied: 6 * megabyte,
                total: 12 * megabyte,
                bytesPerSecond: 3.0 * megabyte,
              ),
            ),
            onInstall: () {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(
      find.text('Downloading · 50% · 6.0 MB of 12 MB · 3.0 MB/s'),
      findsOneWidget,
    );
    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, 0.5);
  });

  testWidgets('offers an update after checking', (tester) async {
    final tools = fakeTools(
      store: MemoryToolStore([
        const InstalledTool(
          tool: Tool.adb,
          version: '36.0.0',
          executable: '/old/adb',
        ),
        const InstalledTool(
          tool: Tool.scrcpy,
          version: '5.1',
          executable: '/old/scrcpy',
        ),
      ]),
    );
    await tools.load();
    await pumpApp(tester, tools: tools);
    await openPage(tester, 'Settings');
    await _showInSettings(tester, 'Check for updates');

    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();

    expect(
      find.text('Version 36.0.0 · Version 37.0.4 is available'),
      findsOneWidget,
    );
    expect(find.text('Version 5.1 · Up to date'), findsOneWidget);
    expect(find.text('Update all'), findsOneWidget);
    await closeApp(tester);
  });

  testWidgets('says so when a check cannot reach the network', (tester) async {
    final tools = fakeTools(
      catalog: FakeToolCatalog({}, failure: ToolFailure.network),
    );
    await tools.load();
    await pumpApp(tester, tools: tools);
    await openPage(tester, 'Settings');
    await _showInSettings(tester, 'Check for updates');

    await tester.tap(find.text('Check for updates'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'The download site could not be reached. Check your connection and '
        'try again.',
      ),
      findsNWidgets(2),
    );
    await closeApp(tester);
  });

  testWidgets('offers the tools in the first-launch guide', (tester) async {
    final tools = fakeTools();
    await tools.load();
    await pumpApp(tester, settingsStore: MemorySettingsStore(), tools: tools);
    await tester.pump(const Duration(milliseconds: 500));

    final dialog = find.byType(AlertDialog);
    expect(find.text('On this computer'), findsOneWidget);
    expect(find.text('On the phone'), findsOneWidget);

    await tester.tap(
      find.descendant(of: dialog, matching: find.text('Download all')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Version 37.0.4 · Up to date'), findsOneWidget);
    expect(tools.pathOf(Tool.scrcpy), isNotNull);
    await closeApp(tester);
  });
}
