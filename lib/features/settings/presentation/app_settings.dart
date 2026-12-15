import 'package:material_ui/material_ui.dart';

import '../../../app/palettes.dart';
import '../../../core/adb/adb_locator.dart';
import '../../../core/safe_change_notifier.dart';
import '../data/settings_store.dart';

/// Where the adb program in use comes from.
enum AdbSource { chosen, downloaded, system, none }

/// The user's preferences: which adb program to use and how the app looks.
final class AppSettings extends SafeChangeNotifier {
  AppSettings(this._store, {this._detectAdb = locateSystemAdb});

  static const String _adbKey = 'adbPath';
  static const String _themeKey = 'themeMode';
  static const String _paletteKey = 'palette';
  static const String _oledKey = 'oledBlack';
  static const String _guideKey = 'guideSeen';

  final SettingsStore _store;
  final String? Function() _detectAdb;
  String? _chosenAdb;
  String? _downloadedAdb;
  String? _detectedAdb;
  ThemeMode _themeMode = ThemeMode.system;
  AppPalette _palette = AppPalette.ocean;
  bool _isOled = false;
  bool _isGuideDue = false;

  /// The adb program in use: the user's choice, else the one the app
  /// downloaded, else one found on the computer.
  String? get adbPath =>
      _chosenAdb ?? _downloadedAdb ?? (_detectedAdb ??= _detectAdb());

  /// Where [adbPath] comes from.
  AdbSource get adbSource {
    if (_chosenAdb != null) {
      return AdbSource.chosen;
    }
    if (_downloadedAdb != null) {
      return AdbSource.downloaded;
    }
    return adbPath == null ? AdbSource.none : AdbSource.system;
  }

  bool get isAdbChosen => _chosenAdb != null;

  /// Sets the adb program the app downloaded, or null when it has none.
  void setDownloadedAdb(String? path) {
    if (path == _downloadedAdb) {
      return;
    }
    _downloadedAdb = path;
    notifyListeners();
  }

  ThemeMode get themeMode => _themeMode;

  AppPalette get palette => _palette;

  /// Whether the dark theme uses pure black backgrounds.
  bool get isOled => _isOled;

  /// Whether the guide to connecting a phone has yet to be shown. False until
  /// [load] has found that it never was.
  bool get isGuideDue => _isGuideDue;

  Future<void> load() async {
    _chosenAdb = await _store.read(_adbKey);
    final theme = await _store.read(_themeKey);
    _themeMode = ThemeMode.values.asNameMap()[theme] ?? ThemeMode.system;
    final palette = await _store.read(_paletteKey);
    _palette = AppPalette.values.asNameMap()[palette] ?? AppPalette.ocean;
    _isOled = await _store.read(_oledKey) == 'true';
    _isGuideDue = await _store.read(_guideKey) != 'true';
    notifyListeners();
  }

  /// Remembers that the guide was shown, so that it is not shown again.
  Future<void> markGuideSeen() async {
    _isGuideDue = false;
    await _store.write(_guideKey, 'true');
  }

  Future<void> chooseAdb(String path) async {
    _chosenAdb = path;
    notifyListeners();
    await _store.write(_adbKey, path);
  }

  /// Forgets the chosen program and searches for one again.
  Future<void> useDetectedAdb() async {
    _chosenAdb = null;
    _detectedAdb = null;
    notifyListeners();
    await _store.write(_adbKey, null);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _store.write(_themeKey, mode.name);
  }

  Future<void> setPalette(AppPalette palette) async {
    _palette = palette;
    notifyListeners();
    await _store.write(_paletteKey, palette.name);
  }

  Future<void> setOled({required bool value}) async {
    _isOled = value;
    notifyListeners();
    await _store.write(_oledKey, '$value');
  }
}
