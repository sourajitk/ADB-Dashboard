import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../data/app_repository.dart';
import '../data/icon_repository.dart';
import '../domain/app_info.dart';

/// State of the app manager for one device.
final class AppsController extends SafeChangeNotifier {
  AppsController(this._repository, this.serial, {required this._icons});

  final AppRepository _repository;
  final AppIconRepository _icons;
  final String serial;

  List<AppInfo> _apps = const [];
  Map<String, Uint8List> _iconsByName = const {};
  AppDetails? _details;
  AdbException? _error;
  String? _selected;
  String _query = '';
  bool _showSystem = false;
  bool _isLoading = false;
  bool _isBusy = false;
  int _loadRequest = 0;
  int _detailsRequest = 0;

  List<AppInfo> get apps => [
    for (final app in _apps)
      if (app.packageName.toLowerCase().contains(_query)) app,
  ];

  /// The app's icon, once it has been loaded.
  Uint8List? icon(String name) => _iconsByName[name];

  AppDetails? get details => _details;
  AdbException? get error => _error;
  String? get selected => _selected;
  bool get showSystem => _showSystem;
  bool get isLoading => _isLoading;

  /// True while an action such as an install is running.
  bool get isBusy => _isBusy;

  Future<void> load() async {
    final request = ++_loadRequest;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final apps = await _repository.apps(serial, system: _showSystem);
      if (request != _loadRequest) {
        return;
      }
      _apps = List.unmodifiable(apps);
      unawaited(_loadIcons(_apps, request));
    } on AdbException catch (error) {
      if (request != _loadRequest) {
        return;
      }
      _apps = const [];
      _error = error;
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _loadIcons(List<AppInfo> apps, int request) async {
    try {
      await for (final found in _icons.icons(serial, apps)) {
        // Leaving the loop also stops the remaining batches.
        if (request != _loadRequest || isDisposed) {
          return;
        }
        _iconsByName = {..._iconsByName, ...found};
        notifyListeners();
      }
    } on AdbException {
      // Icons are decoration; the list works without them.
    } on IOException {
      // The same applies if the helper cannot be written on this computer.
    }
  }

  Future<void> setShowSystem({required bool value}) {
    _showSystem = value;
    _selected = null;
    _details = null;
    return load();
  }

  void search(String query) {
    _query = query.trim().toLowerCase();
    notifyListeners();
  }

  Future<AdbException?> select(String name) async {
    final request = ++_detailsRequest;
    _selected = name;
    _details = null;
    notifyListeners();
    return attempt(() async {
      final details = await _repository.details(serial, name);
      if (request == _detailsRequest) {
        _details = details;
        notifyListeners();
      }
    });
  }

  Future<AdbException?> launch(String name) =>
      _act(() => _repository.launch(serial, name));

  Future<AdbException?> forceStop(String name) =>
      _act(() => _repository.forceStop(serial, name));

  Future<AdbException?> clearData(String name) =>
      _act(() => _repository.clearData(serial, name));

  Future<AdbException?> saveApks(String name, String directory) =>
      _act(() => _repository.saveApks(serial, name, directory));

  Future<AdbException?> openLink(String name, String link) =>
      _act(() => _repository.openLink(serial, name, link));

  Future<AdbException?> install(String apkPath) async {
    final error = await _act(() => _repository.install(serial, apkPath));
    await load();
    return error;
  }

  Future<AdbException?> uninstall(String name) async {
    final error = await _act(() => _repository.uninstall(serial, name));
    if (error == null && _selected == name) {
      _selected = null;
      _details = null;
    }
    await load();
    return error;
  }

  Future<AdbException?> setPermission(
    String name,
    String permission, {
    required bool granted,
  }) async {
    final error = await _act(
      () =>
          _repository.setPermission(serial, name, permission, granted: granted),
    );
    if (_selected == name) {
      await select(name);
    }
    return error;
  }

  Future<AdbException?> _act(Future<void> Function() action) async {
    _isBusy = true;
    notifyListeners();
    final error = await attempt(action);
    _isBusy = false;
    notifyListeners();
    return error;
  }
}
