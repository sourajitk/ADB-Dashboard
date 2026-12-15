import 'dart:io';

Directory _under(String? base) =>
    Directory('${base ?? Directory.systemTemp.path}/adb_dashboard');

/// Where this user's disposable files for the app belong.
Directory userCacheDirectory() {
  final environment = Platform.environment;
  final home = environment['HOME'];
  return _under(switch (Platform.operatingSystem) {
    'macos' when home != null => '$home/Library/Caches',
    'windows' => environment['LOCALAPPDATA'],
    _ =>
      environment['XDG_CACHE_HOME'] ?? (home == null ? null : '$home/.cache'),
  });
}

/// Where files that must be kept, such as downloaded tools, belong.
Directory userDataDirectory() {
  final environment = Platform.environment;
  final home = environment['HOME'];
  return _under(switch (Platform.operatingSystem) {
    'macos' when home != null => '$home/Library/Application Support',
    'windows' => environment['LOCALAPPDATA'],
    _ =>
      environment['XDG_DATA_HOME'] ??
          (home == null ? null : '$home/.local/share'),
  });
}
