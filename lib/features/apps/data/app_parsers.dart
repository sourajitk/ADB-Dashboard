import 'dart:convert';

import '../domain/app_info.dart';

final RegExp _package = RegExp(r'^package:(\S+)(?:\s+versionCode:(\d+))?');
final RegExp _permission = RegExp(r'^\s*([\w.]+): granted=(true|false)');

/// Parses `pm list packages --show-versioncode`, sorted by name.
List<AppInfo> parsePackageList(String output) => [
  for (final line in output.split('\n'))
    if (_package.firstMatch(line.trim()) case final match?)
      AppInfo(packageName: match[1]!, versionCode: match[2]),
]..sort((a, b) => a.packageName.compareTo(b.packageName));

/// Parses the helper's `info` output, by package name.
Map<String, AppMetadata> parseAppMetadata(String output) {
  final found = <String, AppMetadata>{};
  for (final line in const LineSplitter().convert(output)) {
    if (line.split('\t') case [
      final name,
      final label,
      final version,
      final size,
      final debuggable,
    ]) {
      try {
        final bytes = int.tryParse(size) ?? 0;
        found[name] = AppMetadata(
          label: _text(label),
          versionName: _text(version),
          sizeBytes: bytes > 0 ? bytes : null,
          isDebuggable: debuggable == '1',
        );
      } on FormatException {
        continue;
      }
    }
  }
  return found;
}

/// Decodes one base64 text of the helper; an empty one is no text.
String? _text(String encoded) {
  final text = utf8.decode(base64.decode(encoded), allowMalformed: true).trim();
  return text.isEmpty ? null : text;
}

/// Parses `ps -A -o NAME` into the packages that have a process. An app's
/// extra processes are named `package:suffix`.
Set<String> parseProcessPackages(String output) => {
  for (final line in const LineSplitter().convert(output))
    if (line.trim() case final name when name.isNotEmpty && name != 'NAME')
      name.split(':').first,
};

/// Reads the runtime permissions from `dumpsys package <name>`: those in the
/// first such block, which is the primary user's.
List<AppPermission> parsePermissions(String output) {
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
