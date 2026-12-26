import '../core/adb/adb_client.dart';
import '../core/adb/command_log.dart';
import '../features/about/app_updates.dart';
import '../features/about/link_opener.dart';
import '../features/apps/data/apk_installer.dart';
import '../features/apps/data/apk_saver.dart';
import '../features/apps/data/app_catalog.dart';
import '../features/apps/data/app_repository.dart';
import '../features/apps/data/device_helper.dart';
import '../features/apps/data/icon_cache.dart';
import '../features/apps/data/icon_repository.dart';
import '../features/batch/data/saved_command_store.dart';
import '../features/batch/presentation/batch_controller.dart';
import '../features/controls/data/controls_repository.dart';
import '../features/devices/data/device_repository.dart';
import '../features/files/data/file_arranger.dart';
import '../features/files/data/file_repository.dart';
import '../features/overview/data/device_info_repository.dart';
import '../features/overview/data/screen_mirror.dart';
import '../features/overview/presentation/screen_recorder.dart';
import '../features/performance/data/performance_repository.dart';
import '../features/settings/presentation/app_settings.dart';
import '../features/tools/domain/tool.dart';
import '../features/tools/presentation/tools_controller.dart';
import '../shared/file_dialogs.dart';

/// The objects the screens depend on, assembled once at startup.
final class AppServices {
  AppServices({
    required this.adb,
    required this.commandLog,
    required this.dialogs,
    required this.settings,
    required this.links,
    required IconCache iconCache,
    required Future<String> Function() appHelper,
    required this.mirror,
    required this.savedCommands,
    required this.tools,
    required this.appUpdates,
  }) : devices = DeviceRepository(adb),
       apps = AppRepository(adb),
       catalog = AppCatalog(AppRepository(adb), DeviceHelper(adb, appHelper)),
       icons = AppIconRepository(adb, iconCache, DeviceHelper(adb, appHelper)),
       files = FileRepository(adb),
       deviceInfo = DeviceInfoRepository(adb),
       controls = ControlsRepository(adb),
       performance = PerformanceRepository(adb) {
    recorder = ScreenRecorder(deviceInfo);
    installer = ApkInstaller(adb, files);
    saver = ApkSaver(apps, files);
    arranger = FileArranger(adb, files);
    batch = BatchController(
      installer: installer,
      device: deviceInfo,
      store: savedCommands,
    );
    _useDownloadedAdb();
    tools.addListener(_useDownloadedAdb);
  }

  /// Makes adb follow what has been downloaded. Lives as long as the app.
  void _useDownloadedAdb() => settings.setDownloadedAdb(tools.pathOf(Tool.adb));

  final AdbClient adb;
  final CommandLog commandLog;
  final FileDialogs dialogs;

  final AppSettings settings;
  final LinkOpener links;

  final ScreenMirror mirror;
  final SavedCommandStore savedCommands;
  final ToolsController tools;
  final AppUpdates appUpdates;

  final DeviceRepository devices;
  final AppRepository apps;
  final AppCatalog catalog;
  final AppIconRepository icons;
  final FileRepository files;
  late final FileArranger arranger;
  late final ApkInstaller installer;
  late final ApkSaver saver;
  final DeviceInfoRepository deviceInfo;
  final ControlsRepository controls;
  final PerformanceRepository performance;

  /// Lives as long as the app, so recordings survive page changes.
  late final ScreenRecorder recorder;

  /// Likewise, so that a run and its progress survive page changes.
  late final BatchController batch;
}
