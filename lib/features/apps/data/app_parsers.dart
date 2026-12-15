import '../domain/app_info.dart';

final RegExp _package = RegExp(r'^package:(\S+)(?:\s+versionCode:(\d+))?');
final RegExp _versionName = RegExp(r'versionName=(\S+)');
final RegExp _debuggable = RegExp(r'[fF]lags=\[[^\]]*\bDEBUGGABLE\b');
final RegExp _permission = RegExp(r'^\s*([\w.]+): granted=(true|false)');

/// Parses `pm list packages --show-versioncode`, sorted by name.
List<AppInfo> parsePackageList(String output) => [
  for (final line in output.split('\n'))
    if (_package.firstMatch(line.trim()) case final match?)
      AppInfo(packageName: match[1]!, versionCode: match[2]),
]..sort((a, b) => a.packageName.compareTo(b.packageName));

/// Parses `dumpsys package <name>`.
AppDetails parseAppDetails(String output) => AppDetails(
  versionName: _versionName.firstMatch(output)?[1],
  isDebuggable: _debuggable.hasMatch(output),
  permissions: _runtimePermissions(output),
);

/// Reads the first "runtime permissions:" block, which is the primary user's.
List<AppPermission> _runtimePermissions(String output) {
  final lines = output.split('\n');
  final start = lines.indexWhere((l) => l.trim() == 'runtime permissions:');
  if (start < 0) {
    return const [];
  }
  final permissions = <AppPermission>[];
  for (final line in lines.skip(start + 1)) {
    final match = _permission.firstMatch(line);
    if (match == null) {
      break;
    }
    permissions.add(
      AppPermission(name: match[1]!, isGranted: match[2] == 'true'),
    );
  }
  return List.unmodifiable(permissions);
}
