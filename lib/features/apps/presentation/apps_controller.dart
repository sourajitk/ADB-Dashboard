import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import '../../../core/adb/adb_client.dart';
import '../../../core/adb/attempt.dart';
import '../../../core/safe_change_notifier.dart';
import '../../../core/transfer.dart';
import '../../../shared/file_name.dart';
import '../data/apk_installer.dart';
import '../data/apk_saver.dart';
import '../data/app_catalog.dart';
import '../data/app_repository.dart';
import '../data/icon_repository.dart';
import '../domain/apk_install.dart';
import '../domain/app_filter.dart';
import '../domain/app_info.dart';

/// State of the app manager for one device.
final class AppsController extends SafeChangeNotifier {
  AppsController(
    this._repository,
    this.serial, {
    required this._catalog,
    required this._icons,
    required this._installer,
    required this._saver,
  });

  final AppRepository _repository;
  final AppCatalog _catalog;
  final AppIconRepository _icons;
  final ApkInstaller _installer;
  final ApkSaver _saver;
  final String serial;

  AppListing _listing = const AppListing(apps: []);
  Map<String, Uint8List> _iconsByName = const {};
  List<AppPermission>? _permissions;
  AdbException? _error;
  String? _selected;
  AppFilter _filter = const AppFilter();
  bool _showSystem = false;
  bool _isLoading = false;
  bool _isBusy = false;
  ApkInstall? _install;
  Transfer? _saving;
  int _loadRequest = 0;
  int _permissionsRequest = 0;

  /// The apps that pass the filter.
  List<AppInfo> get apps => [
    for (final app in _listing.apps)
      if (_filter.matches(
        app,
        running: _listing.running,
        hasMetadata: _listing.hasMetadata,
      ))
        app,
  ];

  /// How many apps there are before filtering.
  int get total => _listing.apps.length;

  /// The app's icon, once it has been loaded.
  Uint8List? icon(String package) => _iconsByName[package];

  AppInfo? get selected {
    for (final app in _listing.apps) {
      if (app.packageName == _selected) {
        return app;
      }
    }
    return null;
  }

  /// The selected app's permissions, or null until they are read.
  List<AppPermission>? get permissions => _permissions;
  AdbException? get error => _error;
  AppFilter get filter => _filter;
  bool get showSystem => _showSystem;
  bool get isLoading => _isLoading;
  bool get canFilterDebuggable => _listing.hasMetadata;
  bool get canFilterRunning => _listing.running != null;

  /// True while an action such as an install is running.
  bool get isBusy => _isBusy;

  /// The APK being installed, or null when none is.
  ApkInstall? get installing => _install;

  /// The APK being saved to this computer, or null when none is.
  Transfer? get saving => _saving;

  Future<void> load() async {
    final request = ++_loadRequest;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final listing = await _catalog.list(serial, system: _showSystem);
      if (request != _loadRequest) {
        return;
      }
      _listing = listing;
      unawaited(_loadIcons(listing.apps, request));
      _keepSelection();
    } on AdbException catch (error) {
      if (request != _loadRequest) {
        return;
      }
      _listing = const AppListing(apps: []);
      _error = error;
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Keeps the selected app, or else selects the first one, so that the
  /// details are never empty while there are apps.
  void _keepSelection() {
    final visible = apps;
    final next =
        selected?.packageName ??
        (visible.isEmpty ? null : visible.first.packageName);
    if (next == null) {
      _selected = null;
      _permissions = null;
    } else {
      unawaited(select(next));
    }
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
    _permissions = null;
    return load();
  }

  void search(String query) =>
      _setFilter(_filter.copyWith(query: query.trim().toLowerCase()));

  void setDebuggableOnly({required bool value}) =>
      _setFilter(_filter.copyWith(debuggableOnly: value));

  Future<void> setRunningOnly({required bool value}) async {
    _setFilter(_filter.copyWith(runningOnly: value));
    if (value) {
      await _refreshRunning();
      notifyListeners();
    }
  }

  void _setFilter(AppFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<AdbException?> select(String package) async {
    final request = ++_permissionsRequest;
    if (_selected != package) {
      _selected = package;
      _permissions = null;
      notifyListeners();
    }
    return attempt(() async {
      final permissions = await _repository.permissions(serial, package);
      if (request == _permissionsRequest) {
        _permissions = permissions;
        notifyListeners();
      }
    });
  }

  Future<AdbException?> launch(String package) =>
      _act(() => _repository.launch(serial, package));

  Future<AdbException?> forceStop(String package) =>
      _act(() => _repository.forceStop(serial, package));

  Future<AdbException?> restart(String package) => _act(() async {
    await _repository.forceStop(serial, package);
    await _repository.launch(serial, package);
  });

  Future<AdbException?> clearData(String package) =>
      _act(() => _repository.clearData(serial, package));

  Future<AdbException?> saveApks(String package, String directory) async {
    final error = await _act(
      () => _saver.save(
        serial,
        package,
        directory,
        onProgress: (transfer) {
          _saving = transfer;
          notifyListeners();
        },
      ),
    );
    _saving = null;
    notifyListeners();
    return error;
  }

  Future<AdbException?> openLink(String package, String link) =>
      _act(() => _repository.openLink(serial, package, link));

  Future<AdbException?> install(String apkPath) async {
    final name = fileName(apkPath);
    _install = ApkInstall(name);
    final error = await _act(
      () => _installer.install(
        serial,
        apkPath,
        onProgress: (phase, [stats]) {
          _install = ApkInstall(name, phase: phase, stats: stats);
          notifyListeners();
        },
      ),
    );
    _install = null;
    await load();
    return error;
  }

  Future<AdbException?> uninstall(String package) async {
    final error = await _act(() => _repository.uninstall(serial, package));
    await load();
    return error;
  }

  Future<AdbException?> setPermission(
    String package,
    String permission, {
    required bool granted,
  }) async {
    final error = await _act(
      () => _repository.setPermission(
        serial,
        package,
        permission,
        granted: granted,
      ),
    );
    if (_selected == package) {
      await select(package);
    }
    return error;
  }

  Future<AdbException?> _act(Future<void> Function() action) async {
    _isBusy = true;
    notifyListeners();
    final error = await attempt(action);
    // Most actions start or stop a process.
    await _refreshRunning();
    _isBusy = false;
    notifyListeners();
    return error;
  }

  Future<void> _refreshRunning() async {
    final request = _loadRequest;
    final running = await _catalog.running(serial);
    if (request == _loadRequest && running != null) {
      _listing = AppListing(
        apps: _listing.apps,
        running: running,
        hasMetadata: _listing.hasMetadata,
      );
    }
  }
}
