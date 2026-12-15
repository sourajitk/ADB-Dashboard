import 'dart:io';
import 'dart:typed_data';

/// Keeps app icons between launches. Entries are grouped by a [folder] per
/// Android build and named `package@versionCode`, so that an app update or a
/// system update fetches a fresh icon. An empty entry means "has no icon".
///
/// A cache that cannot be read or written only makes loading slower, so
/// implementations do not report such failures.
abstract interface class IconCache {
  Future<Uint8List?> read(String folder, String key);

  Future<void> write(String folder, String key, Uint8List bytes);

  /// Drops other versions of the packages in [keys].
  Future<void> removeOlder(String folder, Set<String> keys);

  Future<void> clear();
}

final class DiskIconCache implements IconCache {
  const DiskIconCache(this._root);

  final Directory _root;

  File _file(String folder, String key) =>
      File('${_root.path}/$folder/$key.png');

  @override
  Future<Uint8List?> read(String folder, String key) async {
    try {
      return await _file(folder, key).readAsBytes();
    } on FileSystemException {
      return null;
    }
  }

  @override
  Future<void> write(String folder, String key, Uint8List bytes) async {
    try {
      final file = _file(folder, key);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes);
    } on FileSystemException {
      return;
    }
  }

  @override
  Future<void> removeOlder(String folder, Set<String> keys) async {
    final packages = {for (final key in keys) key.split('@').first};
    try {
      await for (final entry in Directory('${_root.path}/$folder').list()) {
        final name = entry.uri.pathSegments.last;
        final key = name.replaceFirst(RegExp(r'\.png$'), '');
        if (packages.contains(key.split('@').first) && !keys.contains(key)) {
          await entry.delete();
        }
      }
    } on FileSystemException {
      return;
    }
  }

  @override
  Future<void> clear() async {
    try {
      await _root.delete(recursive: true);
    } on PathNotFoundException {
      return;
    }
  }
}
