import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../../../core/transfer.dart';
import '../../../shared/file_name.dart';
import '../data/app_data.dart';
import '../data/file_arranger.dart';
import '../data/file_repository.dart';
import '../domain/file_clipboard.dart';
import '../domain/remote_entry.dart';
import 'folder_history.dart';

/// The folder shown on one device, and the changes made to what is in it.
final class FilesController extends SafeChangeNotifier {
  FilesController(
    this._repository,
    this.serial, {
    required this._arranger,
    required this._debuggableApps,
  });

  static const String home = '/sdcard';

  final FileRepository _repository;
  final FileArranger _arranger;

  /// The packages listed under [appDataRoot].
  final Future<List<String>> Function() _debuggableApps;
  final String serial;

  final FolderHistory _history = FolderHistory(home);
  List<RemoteEntry> _entries = const [];
  AdbException? _error;
  bool _isLoading = false;
  bool _isBusy = false;
  Transfer? _transfer;
  FileClipboard? _clipboard;
  int _request = 0;

  /// The folder that [entries] are from.
  String? _listedPath;

  String get path => _history.current;
  List<RemoteEntry> get entries => _entries;
  AdbException? get error => _error;
  bool get isLoading => _isLoading;

  /// True while files are being copied or changed, when nothing else may
  /// change them.
  bool get isBusy => _isBusy;

  bool get canGoBack => _history.canGoBack;
  bool get canGoForward => _history.canGoForward;

  /// True where the list is of apps, which nothing can be added to.
  bool get isAppList => path == appDataRoot;

  /// The copy that is running, or null when idle.
  Transfer? get transfer => _transfer;

  /// What was copied or cut, or null.
  FileClipboard? get clipboard => _clipboard;

  bool get canPaste =>
      !_isBusy && !isAppList && (_clipboard?.fits(path) ?? false);

  Future<void> open(String path) {
    _history.visit(path);
    return reload();
  }

  Future<void> back() {
    _history.goBack();
    return reload();
  }

  Future<void> forward() {
    _history.goForward();
    return reload();
  }

  /// The list of apps is a place of its own: the folder above it on the
  /// device cannot be read.
  Future<void> up() => open(isAppList ? home : parentOfRemote(path));

  Future<void> reload() async {
    final request = ++_request;
    _isLoading = true;
    _error = null;
    if (_listedPath != path) {
      // What was in the last folder must not be acted on in this one.
      _entries = const [];
    }
    notifyListeners();
    var entries = const <RemoteEntry>[];
    AdbException? failure;
    try {
      entries = isAppList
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
    _listedPath = path;
    _error = failure;
    _isLoading = false;
    notifyListeners();
  }

  /// The bytes in [entry], for a folder those of everything inside.
  Future<int?> sizeOf(RemoteEntry entry) async => entry.isDirectory
      ? _repository.remoteSize(serial, joinRemote(path, entry.name))
      : entry.size;

  /// Downloads [entries] of the folder [from], which need not be the one
  /// shown any more once the user has chosen [localDirectory].
  Future<AdbException?> pull(
    List<RemoteEntry> entries,
    String localDirectory, {
    required String from,
  }) => _transferAll(
    [for (final entry in entries) entry.name],
    (index, onProgress) => _repository.pull(
      serial,
      joinRemote(from, entries[index].name),
      localDirectory,
      onProgress: onProgress,
    ),
  );

  Future<AdbException?> push(List<String> localPaths) async {
    final destination = path;
    if (isAppList) {
      return null;
    }
    return _changing(
      () => _transferAll(
        localPaths.map(fileName).toList(),
        (index, onProgress) => _repository.push(
          serial,
          localPaths[index],
          destination,
          onProgress: onProgress,
        ),
      ),
    );
  }

  void copy(List<RemoteEntry> entries) => _keep(entries, isMove: false);

  void cut(List<RemoteEntry> entries) => _keep(entries, isMove: true);

  void clearClipboard() {
    _clipboard = null;
    notifyListeners();
  }

  void _keep(List<RemoteEntry> entries, {required bool isMove}) {
    _clipboard = FileClipboard(
      folder: path,
      entries: List.unmodifiable(entries),
      isMove: isMove,
    );
    notifyListeners();
  }

  /// Copies or moves what is on the clipboard to the folder shown. Where a
  /// name is taken, the new file gets another one: nothing is replaced.
  Future<AdbException?> paste() async {
    final clipboard = _clipboard;
    if (clipboard == null || !canPaste) {
      return null;
    }
    final destination = path;
    final FileClipboard(:entries, :folder, :isMove) = clipboard;
    final put = isMove ? _arranger.move : _arranger.copy;
    final taken = <String>{};
    final error = await _changing(
      () => _transferAll([for (final entry in entries) entry.name], (
        index,
        onProgress,
      ) async {
        if (index == 0) {
          final present = await _repository.list(serial, destination);
          taken.addAll(present.map((entry) => entry.name));
        }
        final name = freeName(entries[index].name, taken);
        final source = joinRemote(folder, entries[index].name);
        final target = joinRemote(destination, name);
        await put(serial, source, target, onProgress: onProgress);
        taken.add(name);
      }),
    );
    if (isMove && identical(_clipboard, clipboard)) {
      clearClipboard();
    }
    return error;
  }

  Future<AdbException?> createFolder(String name) =>
      _change(() => _repository.makeDirectory(serial, joinRemote(path, name)));

  /// Fails if [name] is taken, also by a file that came since the folder was
  /// read, as the device would replace it.
  Future<AdbException?> rename(RemoteEntry entry, String name) {
    final folder = path;
    return _change(() async {
      final others = [
        for (final other in await _repository.list(serial, folder))
          if (other.name != entry.name) other.name,
      ];
      if (isNameTaken(name, others)) {
        throw AdbException(AdbFailure.commandFailed, 'File exists: $name');
      }
      await _arranger.move(
        serial,
        joinRemote(folder, entry.name),
        joinRemote(folder, name),
      );
    });
  }

  Future<AdbException?> delete(List<RemoteEntry> entries) => _change(
    () => _repository.delete(serial, [
      for (final entry in entries) joinRemote(path, entry.name),
    ]),
  );

  Future<AdbException?> _change(Future<void> Function() action) async {
    if (_isBusy) {
      return null;
    }
    _isBusy = true;
    notifyListeners();
    final error = await attempt(action);
    _isBusy = false;
    await reload();
    return error;
  }

  Future<AdbException?> _changing(
    Future<AdbException?> Function() action,
  ) async {
    // Dropped files can arrive while another copy runs.
    if (_isBusy) {
      return null;
    }
    final error = await action();
    await reload();
    return error;
  }

  /// Copies [names] one after another and stops at the first failure.
  Future<AdbException?> _transferAll(
    List<String> names,
    Future<void> Function(int index, CopyListener onProgress) copy,
  ) async {
    if (_isBusy) {
      return null;
    }
    _isBusy = true;
    final error = await attempt(() async {
      for (final (index, name) in names.indexed) {
        final transfer = Transfer(name, index: index + 1, count: names.length);
        _transfer = transfer;
        notifyListeners();
        await copy(index, (stats) {
          _transfer = transfer.withStats(stats);
          notifyListeners();
        });
      }
    });
    _transfer = null;
    _isBusy = false;
    notifyListeners();
    return error;
  }
}
