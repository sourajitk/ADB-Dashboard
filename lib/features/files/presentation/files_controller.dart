import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../data/file_repository.dart';
import '../domain/remote_entry.dart';

/// State of the file explorer for one device.
final class FilesController extends SafeChangeNotifier {
  FilesController(this._repository, this.serial);

  static const String home = '/sdcard';

  final FileRepository _repository;
  final String serial;

  String _path = home;
  List<RemoteEntry> _entries = const [];
  AdbException? _error;
  bool _isLoading = false;
  String? _transfer;
  int _request = 0;

  String get path => _path;
  List<RemoteEntry> get entries => _entries;
  AdbException? get error => _error;
  bool get isLoading => _isLoading;

  /// Name of the file being copied, or null when idle.
  String? get transfer => _transfer;

  Future<void> open(String path) async {
    final request = ++_request;
    _path = path;
    _isLoading = true;
    _error = null;
    notifyListeners();
    var entries = const <RemoteEntry>[];
    AdbException? failure;
    try {
      entries = await _repository.list(serial, path);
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

  Future<void> up() => open(parentOfRemote(_path));

  Future<void> reload() => open(_path);

  Future<AdbException?> pull(RemoteEntry entry, String localDirectory) =>
      _transferring(
        entry.name,
        () => _repository.pull(
          serial,
          joinRemote(_path, entry.name),
          localDirectory,
        ),
      );

  Future<AdbException?> push(List<String> localPaths) async {
    final destination = _path;
    AdbException? failure;
    for (final local in localPaths) {
      final name = local.split(RegExp(r'[/\\]')).last;
      failure = await _transferring(
        name,
        () => _repository.push(serial, local, destination),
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
    String name,
    Future<void> Function() action,
  ) async {
    _transfer = name;
    notifyListeners();
    final error = await attempt(action);
    _transfer = null;
    notifyListeners();
    return error;
  }
}
