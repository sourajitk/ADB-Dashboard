import 'dart:convert';
import 'dart:typed_data';

import 'package:adb_dashboard/app/app.dart';
import 'package:adb_dashboard/app/services.dart';
import 'package:adb_dashboard/core/adb/adb_client.dart';
import 'package:adb_dashboard/core/adb/command_log.dart';
import 'package:adb_dashboard/features/about/app_updates.dart';
import 'package:adb_dashboard/features/about/link_opener.dart';
import 'package:adb_dashboard/features/apps/data/icon_cache.dart';
import 'package:adb_dashboard/features/batch/data/saved_command_store.dart';
import 'package:adb_dashboard/features/batch/domain/batch.dart';
import 'package:adb_dashboard/features/overview/data/screen_mirror.dart';
import 'package:adb_dashboard/features/settings/data/settings_store.dart';
import 'package:adb_dashboard/features/settings/presentation/app_settings.dart';
import 'package:adb_dashboard/features/tools/presentation/tools_controller.dart';
import 'package:adb_dashboard/shared/file_dialogs.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_adb_client.dart';
import 'fake_tools.dart';

/// Dialogs that pick nothing, or [pickedFile] and [pickedFiles] when given.
final class FakeDialogs implements FileDialogs {
  FakeDialogs({this.pickedFile, this.pickedFiles = const []});

  final String? pickedFile;

  /// What choosing several files gives; a test may change it between picks.
  List<String> pickedFiles;

  @override
  Future<String?> pickDirectory() async => null;

  @override
  Future<String?> pickFile({List<String> extensions = const []}) async =>
      pickedFile;

  @override
  Future<List<String>> pickFiles({List<String> extensions = const []}) async =>
      pickedFiles;
}

final class _NoMirror implements ScreenMirror {
  @override
  Future<bool> start(String serial) async => false;
}

final class MemoryCommandStore implements SavedCommandStore {
  List<SavedCommand> commands = const [];

  @override
  Future<List<SavedCommand>> load() async => commands;

  @override
  Future<void> save(List<SavedCommand> commands) async =>
      this.commands = [...commands];
}

final class MemorySettingsStore implements SettingsStore {
  final Map<String, String> values = {};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String? value) async =>
      value == null ? values.remove(key) : values[key] = value;
}

final class RecordingLinkOpener implements LinkOpener {
  final List<Uri> opened = [];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return true;
  }
}

final class MemoryIconCache implements IconCache {
  final Map<String, Uint8List> entries = {};

  @override
  Future<Uint8List?> read(String folder, String key) async =>
      entries['$folder/$key'];

  @override
  Future<void> write(String folder, String key, Uint8List bytes) async =>
      entries['$folder/$key'] = bytes;

  @override
  Future<void> removeOlder(String folder, Set<String> keys) async {}

  @override
  Future<void> clear() async => entries.clear();
}

/// One line of the device helper's answer to `info`.
String helperInfo(
  String package, {
  required String label,
  String version = '1.0',
  int bytes = 0,
  bool isDebuggable = false,
}) => [
  package,
  base64.encode(utf8.encode(label)),
  base64.encode(utf8.encode(version)),
  '$bytes',
  if (isDebuggable) '1' else '0',
].join('\t');

AdbOutput respondWithFixtures(String command) => AdbOutput(
  stdout: switch (command) {
    'devices -l' =>
      'emulator-5554 device model:Test_Phone\n'
          'a1b2 unauthorized usb:1\n',
    _ when command.contains('getprop') => '16\n36\n',
    _ when command.endsWith('AppHelper info') => helperInfo(
      'com.example.app',
      label: 'Example App',
      version: '2.4.0',
      bytes: 48 * 1024 * 1024,
      isDebuggable: true,
    ),
    _ when command.contains('pm list packages') =>
      'package:com.example.app versionCode:7',
    _ when command.contains('ls -lA') =>
      'drwxrwx--- 2 root root 3452 2026-12-14 11:02 Backups',
    _ => '',
  },
);

Future<void> pumpApp(
  WidgetTester tester, {
  AdbOutput Function(String) respond = respondWithFixtures,
  Size size = const Size(1280, 800),
  LinkOpener? links,
  IconCache? iconCache,

  /// A store to load the settings from, as the real app does at startup. Its
  /// being empty means this is the first launch. Without one, settings are
  /// not loaded, so no first-launch guide is shown.
  MemorySettingsStore? settingsStore,
  ToolsController? tools,
  AppUpdates? appUpdates,
  FileDialogs? dialogs,
  FakeAdbClient? adb,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final settings = AppSettings(
    settingsStore ?? MemorySettingsStore(),
    detectAdb: () => '/sdk/platform-tools/adb',
  );
  if (settingsStore != null) {
    await settings.load();
  }
  await tester.pumpWidget(
    AdbDashboardApp(
      services: AppServices(
        adb: adb ?? FakeAdbClient(respond),
        commandLog: CommandLog(),
        dialogs: dialogs ?? FakeDialogs(),
        settings: settings,
        links: links ?? RecordingLinkOpener(),
        iconCache: iconCache ?? MemoryIconCache(),
        appHelper: () async => '/helper.jar',
        mirror: _NoMirror(),
        savedCommands: MemoryCommandStore(),
        tools: tools ?? fakeTools(),
        appUpdates: appUpdates ?? AppUpdates((_) async => '{}'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

/// Disposes the app so that its polling timers stop.
Future<void> closeApp(WidgetTester tester) =>
    tester.pumpWidget(const SizedBox.shrink());

/// Selects a destination, scrolling the navigation rail if needed, and then
/// the [section] of that page.
Future<void> openPage(
  WidgetTester tester,
  String label, {
  String? section,
}) async {
  await _tapVisible(tester, find.text(label).first);
  if (section != null) {
    await _tapVisible(tester, find.text(section).first);
  }
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
  await tester.pump();
}
