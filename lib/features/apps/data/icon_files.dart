import 'dart:io';

import 'package:flutter/services.dart';

/// Where this user's disposable files for the app belong.
Directory userCacheDirectory() {
  final environment = Platform.environment;
  final home = environment['HOME'];
  final base = switch (Platform.operatingSystem) {
    'macos' when home != null => '$home/Library/Caches',
    'windows' => environment['LOCALAPPDATA'],
    _ =>
      environment['XDG_CACHE_HOME'] ?? (home == null ? null : '$home/.cache'),
  };
  return Directory('${base ?? Directory.systemTemp.path}/adb_dashboard');
}

/// Copies the bundled device helper to a real file, which adb needs in order
/// to push it.
Future<String> extractIconHelper(Directory cache) async {
  final data = await rootBundle.load('assets/icon_dumper.jar');
  final file = File('${cache.path}/icon_dumper.jar');
  await file.parent.create(recursive: true);
  await file.writeAsBytes(
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
  return file.path;
}
