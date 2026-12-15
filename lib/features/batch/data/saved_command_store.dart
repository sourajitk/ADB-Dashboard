import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/batch.dart';

/// Persists the user's saved commands.
abstract interface class SavedCommandStore {
  Future<List<SavedCommand>> load();

  Future<void> save(List<SavedCommand> commands);
}

final class PreferencesCommandStore implements SavedCommandStore {
  const PreferencesCommandStore(this._preferences);

  static const String _key = 'savedCommands';

  final SharedPreferencesAsync _preferences;

  @override
  Future<List<SavedCommand>> load() async {
    final entries = await _preferences.getStringList(_key) ?? const [];
    return [for (final entry in entries) ?_decode(entry)];
  }

  @override
  Future<void> save(List<SavedCommand> commands) =>
      _preferences.setStringList(_key, [
        for (final command in commands)
          jsonEncode([command.name, command.command]),
      ]);

  /// Stored data may have been edited by hand, so bad entries are skipped.
  SavedCommand? _decode(String entry) {
    try {
      if (jsonDecode(entry) case [final String name, final String command]) {
        return SavedCommand(name: name, command: command);
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}
