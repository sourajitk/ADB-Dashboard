import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/services.dart';
import 'core/adb/command_log.dart';
import 'core/adb/process_adb_client.dart';
import 'features/about/link_opener.dart';
import 'features/apps/data/helper_file.dart';
import 'features/apps/data/icon_cache.dart';
import 'features/batch/data/saved_command_store.dart';
import 'features/overview/data/screen_mirror.dart';
import 'features/settings/data/settings_store.dart';
import 'features/settings/presentation/app_settings.dart';
import 'shared/file_dialogs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = AppSettings(
    PreferencesSettingsStore(SharedPreferencesAsync()),
  );
  await settings.load();
  final commandLog = CommandLog();
  final cache = userCacheDirectory();
  final services = AppServices(
    adb: ProcessAdbClient(
      executable: () => settings.adbPath,
      onCommand: commandLog.record,
    ),
    commandLog: commandLog,
    dialogs: const NativeFileDialogs(),
    settings: settings,
    links: const SystemLinkOpener(),
    iconCache: DiskIconCache(Directory('${cache.path}/icons')),
    appHelper: () => extractDeviceHelper(cache),
    mirror: ScrcpyMirror(adbPath: () => settings.adbPath),
    savedCommands: PreferencesCommandStore(SharedPreferencesAsync()),
  );
  runApp(AdbDashboardApp(services: services));
}
