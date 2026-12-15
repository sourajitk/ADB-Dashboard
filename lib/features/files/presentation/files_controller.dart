import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../../../core/transfer.dart';
import '../data/app_data.dart';
import '../data/file_repository.dart';
import '../domain/remote_entry.dart';

/// State of the file explorer for one device.
final class FilesController extends SafeChangeNotifier {
  FilesController(
    this._repository,
    this.serial, {
    required this._debuggableApps,
  });

  static const String home = '/sdcard';

  final FileRepository _repository;

  /// The packages listed under [appDataRoot].
  final Future<List<String>> Function() _debuggableApps;
  final String serial;

  String _path = home;
  List<RemoteEntry> _entries = const [];
  AdbException? _error;
  bool _isLoading = false;
  Transfer? _transfer;
  int _request = 0;

  String get path => _path;
  List<RemoteEntry> get entries => _entries;
  AdbException? get error => _error;
  bool get isLoading => _isLoading;

  /// True where the list is of apps, which nothing can be added to.
  bool get isAppList => _path == appDataRoot;

  /// The copy that is running, or null when idle.
  Transfer? get transfer => _transfer;

  Future<void> open(String path) async {
    final request = ++_request;
    _path = path;
    _isLoading = true;
    _error = null;
    notifyListeners();
    var entries = const <RemoteEntry>[];
    AdbException? failure;
    try {
      entries = path == appDataRoot
          ? [
              for (final package in await _debuggableApps())
                RemoteEntry.app(package),
            ]
          : await _repository.list(serial, path);
    } on AdbException catch (error) {
      failure = error;
    }
    if (request != _request) {
      return;
    }
    _entries = List.unmodifiable(entries);
    _error = failure;
    _isLoading = false;
    notifyListeners();
  }

  /// The list of apps is a place of its own: the folder above it on the
  /// device cannot be read.
  Future<void> up() => open(isAppList ? home : parentOfRemote(_path));

  Future<void> reload() => open(_path);

  Future<AdbException?> pull(RemoteEntry entry, String localDirectory) =>
      _transferring(
        Transfer(entry.name),
        (onProgress) => _repository.pull(
          serial,
          joinRemote(_path, entry.name),
          localDirectory,
          onProgress: onProgress,
        ),
      );

  Future<AdbException?> push(List<String> localPaths) async {
    final destination = _path;
    // Dropped files can arrive while another copy runs.
    if (destination == appDataRoot || _transfer != null) {
      return null;
    }
    AdbException? failure;
    for (final (index, local) in localPaths.indexed) {
      final name = local.split(RegExp(r'[/\\]')).last;
      failure = await _transferring(
        Transfer(name, index: index + 1, count: localPaths.length),
        (onProgress) => _repository.push(
          serial,
          local,
          destination,
          onProgress: onProgress,
        ),
      );
      if (failure != null) {
        break;
      }
    }
    await reload();
    return failure;
  }

  Future<AdbException?> createFolder(String name) =>
      _change(() => _repository.makeDirectory(serial, joinRemote(_path, name)));

  Future<AdbException?> delete(RemoteEntry entry) =>
      _change(() => _repository.delete(serial, joinRemote(_path, entry.name)));

  Future<AdbException?> _change(Future<void> Function() action) async {
    final error = await attempt(action);
    await reload();
    return error;
  }

  Future<AdbException?> _transferring(
    Transfer transfer,
    Future<void> Function(CopyListener onProgress) action,
  ) async {
    _transfer = transfer;
    notifyListeners();
    final error = await attempt(
      () => action((stats) {
        _transfer = transfer.withStats(stats);
        notifyListeners();
      }),
    );
    _transfer = null;
    notifyListeners();
    return error;
  }
}
