import 'dart:io';

/// The bytes in the file or folder at [path] on this computer, or null if
/// there is nothing there to read.
Future<int?> localSize(String path) async {
  try {
    switch (await FileSystemEntity.type(path)) {
      case FileSystemEntityType.file:
        return await File(path).length();
      case FileSystemEntityType.directory:
        var total = 0;
        final entries = Directory(path)
            .list(recursive: true, followLinks: false);
        await for (final entry in entries) {
          if (entry is File) {
            total += await entry.length();
          }
        }
        return total;
      default:
        return null;
    }
  } on FileSystemException {
    return null;
  }
}
