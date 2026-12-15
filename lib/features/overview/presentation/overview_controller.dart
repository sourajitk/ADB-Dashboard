import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../../../core/transfer.dart';
import '../../apps/data/app_repository.dart';
import '../../files/data/file_repository.dart';
import '../data/device_info_repository.dart';
import '../data/screen_mirror.dart';
import '../domain/device_info.dart';

/// State of the overview page for one device.
final class OverviewController extends SafeChangeNotifier {
  OverviewController(
    this.serial, {
    required this._device,
    required this._apps,
    required this._files,
    required this._mirror,
  });

  static const String uploadFolder = '/sdcard/Download';
  static const int _historyLimit = 50;

  final String serial;
  final DeviceInfoRepository _device;
  final AppRepository _apps;
  final FileRepository _files;
  final ScreenMirror _mirror;

  DeviceInfo? _info;
  AdbException? _error;
  List<ShellEntry> _history = const [];
  bool _isLoading = false;
  bool _isBusy = false;
  Transfer? _transfer;

  DeviceInfo? get info => _info;
  AdbException? get error => _error;

  /// Commands run in the quick shell, oldest first.
  List<ShellEntry> get history => _history;
  bool get isLoading => _isLoading;
  bool get isBusy => _isBusy;

  /// The file being sent, or null when none is.
  Transfer? get transfer => _transfer;

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _info = await _device.info(serial);
    } on AdbException catch (error) {
      _error = error;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> mirror() => _mirror.start(serial);

  Future<AdbException?> screenshot(String directory) =>
      _act(() => _device.screenshot(serial, directory));

  Future<AdbException?> reboot() => _act(() => _device.reboot(serial));

  Future<AdbException?> install(String apkPath) =>
      _act(() => _apps.install(serial, apkPath));

  Future<AdbException?> upload(String localPath) async {
    final sending = Transfer(localPath.split(RegExp(r'[/\\]')).last);
    _transfer = sending;
    final error = await _act(
      () => _files.push(
        serial,
        localPath,
        uploadFolder,
        onProgress: (stats) {
          _transfer = sending.withStats(stats);
          notifyListeners();
        },
      ),
    );
    _transfer = null;
    notifyListeners();
    return error;
  }

  Future<AdbException?> runCommand(String command) => _act(() async {
    final output = await _device.runCommand(serial, command);
    final entry = ShellEntry(command: command, output: output);
    _history = List.unmodifiable(
      [..._history, entry].skip(_history.length >= _historyLimit ? 1 : 0),
    );
  });

  Future<AdbException?> _act(Future<void> Function() action) async {
    _isBusy = true;
    notifyListeners();
    final error = await attempt(action);
    _isBusy = false;
    notifyListeners();
    return error;
  }
}
