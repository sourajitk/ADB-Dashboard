import 'package:shared_preferences/shared_preferences.dart';

/// Persists single text preferences.
abstract interface class SettingsStore {
  Future<String?> read(String key);

  /// Removes the preference when [value] is null.
  Future<void> write(String key, String? value);
}

final class PreferencesSettingsStore implements SettingsStore {
  const PreferencesSettingsStore(this._preferences);

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String? value) => value == null
      ? _preferences.remove(key)
      : _preferences.setString(key, value);
}
