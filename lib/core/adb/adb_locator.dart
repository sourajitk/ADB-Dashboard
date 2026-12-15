import 'dart:io';

/// Finds the adb executable. Desktop apps started from the file manager often
/// lack the shell's PATH, so common SDK locations are checked too.
String? locateAdb({
  required Map<String, String> environment,
  required bool isWindows,
  required bool Function(String path) exists,
}) {
  final separator = isWindows ? r'\' : '/';
  final name = isWindows ? 'adb.exe' : 'adb';
  String join(List<String> parts) => parts.join(separator);

  final home = environment[isWindows ? 'USERPROFILE' : 'HOME'];
  final localData = environment['LOCALAPPDATA'];
  final sdkRoots = [
    ?environment['ANDROID_HOME'],
    ?environment['ANDROID_SDK_ROOT'],
    if (home != null) join([home, 'Library', 'Android', 'sdk']),
    if (home != null) join([home, 'Android', 'Sdk']),
    if (localData != null) join([localData, 'Android', 'Sdk']),
  ];
  final pathEntries = (environment['PATH'] ?? '').split(isWindows ? ';' : ':');
  final candidates = [
    for (final root in sdkRoots) join([root, 'platform-tools', name]),
    for (final entry in pathEntries)
      if (entry.isNotEmpty) join([entry, name]),
    if (!isWindows) '/opt/homebrew/bin/adb',
    if (!isWindows) '/usr/local/bin/adb',
    if (!isWindows) '/usr/bin/adb',
  ];
  for (final candidate in candidates) {
    if (exists(candidate)) {
      return candidate;
    }
  }
  return null;
}

/// [locateAdb] applied to this computer.
String? locateSystemAdb() => locateAdb(
  environment: Platform.environment,
  isWindows: Platform.isWindows,
  exists: (path) => File(path).existsSync(),
);
